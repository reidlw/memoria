//
//  AnalysisService.swift
//  Memoria
//
//  Service for communicating with the Python backend for image analysis
//

import Foundation
import SwiftUI
import Combine

/// Manages communication with the Python analysis service
class AnalysisService: ObservableObject {
    private let baseURL: URL
    private let session: URLSession

    @Published var isAnalyzing = false
    @Published var errorMessage: String?
    @Published var serviceAvailable = false

    init(baseURL: String = "http://localhost:8000") {
        self.baseURL = URL(string: baseURL)!
        self.session = URLSession.shared
    }

    // MARK: - Health Check

    /// Check if the Python service is running
    func checkServiceHealth() async -> Bool {
        do {
            let url = baseURL.appendingPathComponent("/")
            let (data, response) = try await session.data(from: url)

            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                await MainActor.run {
                    serviceAvailable = false
                }
                return false
            }

            if let json = try? JSONDecoder().decode(HealthResponse.self, from: data) {
                await MainActor.run {
                    serviceAvailable = json.status == "running"
                }
                return json.status == "running"
            }

            return false
        } catch {
            await MainActor.run {
                serviceAvailable = false
                errorMessage = "Backend service not running. Start it with: cd backend && python main.py"
            }
            return false
        }
    }

    // MARK: - Configuration

    /// Configure the backend with an API key
    func configure(apiKey: String) async throws {
        let url = baseURL.appendingPathComponent("/configure")

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let configRequest = ConfigRequest(api_key: apiKey)
        request.httpBody = try JSONEncoder().encode(configRequest)

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AnalysisError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            if let errorData = try? JSONDecoder().decode(ErrorResponse.self, from: data) {
                throw AnalysisError.apiError(errorData.detail)
            }
            throw AnalysisError.configurationFailed
        }
    }

    // MARK: - Image Analysis

    /// Analyze an image and return a description
    func analyzeImage(_ image: NSImage, model: String = "claude-3-5-sonnet-20241022") async throws -> String {
        // Check service health first
        guard await checkServiceHealth() else {
            throw AnalysisError.serviceUnavailable
        }

        await MainActor.run {
            isAnalyzing = true
            errorMessage = nil
        }

        defer {
            Task { @MainActor in
                isAnalyzing = false
            }
        }

        // Convert image to base64
        guard let base64Image = image.toBase64JPEG() else {
            throw AnalysisError.imageConversionFailed
        }

        // Create request
        let url = baseURL.appendingPathComponent("/analyze")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 60 // Claude can take a while

        let analysisRequest = AnalysisRequest(
            image_base64: base64Image,
            model: model,
            max_tokens: 500
        )
        request.httpBody = try JSONEncoder().encode(analysisRequest)

        // Make request
        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AnalysisError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            if let errorData = try? JSONDecoder().decode(ErrorResponse.self, from: data) {
                throw AnalysisError.apiError(errorData.detail)
            }
            throw AnalysisError.analysisFailed
        }

        let analysisResponse = try JSONDecoder().decode(AnalysisResponse.self, from: data)
        return analysisResponse.description
    }
}

// MARK: - Request/Response Models

struct HealthResponse: Codable {
    let service: String
    let status: String
    let api_configured: Bool
}

struct ConfigRequest: Codable {
    let api_key: String
}

struct AnalysisRequest: Codable {
    let image_base64: String
    let model: String
    let max_tokens: Int
}

struct AnalysisResponse: Codable {
    let description: String
    let model_used: String
    let tokens_used: Int?
}

struct ErrorResponse: Codable {
    let detail: String
}

// MARK: - Errors

enum AnalysisError: LocalizedError {
    case serviceUnavailable
    case imageConversionFailed
    case invalidResponse
    case configurationFailed
    case analysisFailed
    case apiError(String)

    var errorDescription: String? {
        switch self {
        case .serviceUnavailable:
            return "Backend service is not running. Please start it with: cd backend && python main.py"
        case .imageConversionFailed:
            return "Failed to convert image to JPEG format."
        case .invalidResponse:
            return "Received invalid response from backend service."
        case .configurationFailed:
            return "Failed to configure API key. Please check your key and try again."
        case .analysisFailed:
            return "Image analysis failed. Please try again."
        case .apiError(let message):
            return "API Error: \(message)"
        }
    }
}

// MARK: - Image Conversion Extension

extension NSImage {
    /// Convert NSImage to base64 JPEG string
    func toBase64JPEG(compressionFactor: CGFloat = 0.8) -> String? {
        guard let tiffData = self.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiffData) else {
            return nil
        }

        // Convert to JPEG with compression
        guard let jpegData = bitmap.representation(using: .jpeg, properties: [.compressionFactor: compressionFactor]) else {
            return nil
        }

        return jpegData.base64EncodedString()
    }

    /// Resize image if it's too large (Claude has size limits)
    func resizedForAPI(maxDimension: CGFloat = 1568) -> NSImage {
        let width = self.size.width
        let height = self.size.height

        // Check if resize is needed
        guard width > maxDimension || height > maxDimension else {
            return self
        }

        // Calculate new size maintaining aspect ratio
        let ratio = width / height
        let newSize: NSSize
        if width > height {
            newSize = NSSize(width: maxDimension, height: maxDimension / ratio)
        } else {
            newSize = NSSize(width: maxDimension * ratio, height: maxDimension)
        }

        let newImage = NSImage(size: newSize)
        newImage.lockFocus()
        self.draw(in: NSRect(origin: .zero, size: newSize),
                  from: NSRect(origin: .zero, size: self.size),
                  operation: .copy,
                  fraction: 1.0)
        newImage.unlockFocus()

        return newImage
    }
}
