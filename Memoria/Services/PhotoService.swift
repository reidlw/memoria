//
//  PhotoService.swift
//  Memoria
//
//  Service for accessing Apple Photos library via PhotoKit
//

import Foundation
import Photos
import SwiftUI
import Combine

/// Manages access to the Apple Photos library
class PhotoService: ObservableObject {
    @Published var photos: [PhotoItem] = []
    @Published var authorizationStatus: PHAuthorizationStatus = .notDetermined
    @Published var isLoading = false
    @Published var errorMessage: String?

    private var allAssets: PHFetchResult<PHAsset>?
    private let imageManager = PHCachingImageManager()

    init() {
        checkAuthorizationStatus()
    }

    // MARK: - Authorization

    func checkAuthorizationStatus() {
        authorizationStatus = PHPhotoLibrary.authorizationStatus(for: .readWrite)
    }

    func requestAuthorization() async {
        let status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        authorizationStatus = status

        if status == .authorized || status == .limited {
            await loadPhotos()
        }
    }

    // MARK: - Photo Loading

    func loadPhotos(limit: Int? = nil) async {
        isLoading = true
        errorMessage = nil

        let fetchOptions = PHFetchOptions()
        fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]

        if let limit = limit {
            fetchOptions.fetchLimit = limit
        }

        // Fetch all photos and videos
        fetchOptions.predicate = NSPredicate(format: "mediaType == %d OR mediaType == %d",
                                            PHAssetMediaType.image.rawValue,
                                            PHAssetMediaType.video.rawValue)

        allAssets = PHAsset.fetchAssets(with: fetchOptions)

        guard let assets = allAssets else {
            errorMessage = "Failed to fetch assets"
            isLoading = false
            return
        }

        // Convert to PhotoItem array
        var items: [PhotoItem] = []
        assets.enumerateObjects { asset, _, _ in
            items.append(PhotoItem(asset: asset))
        }

        photos = items

        // Start caching images for better performance
        startCachingImages(for: items)

        isLoading = false
    }

    // MARK: - Image Loading

    func loadImage(for item: PhotoItem, targetSize: CGSize = CGSize(width: 300, height: 300)) async -> NSImage? {
        await withCheckedContinuation { continuation in
            let options = PHImageRequestOptions()
            options.deliveryMode = .opportunistic
            options.isNetworkAccessAllowed = true // Allow iCloud downloads
            options.progressHandler = { progress, error, stop, info in
                if let error = error {
                    print("Error loading image: \(error.localizedDescription)")
                }
            }

            imageManager.requestImage(
                for: item.asset,
                targetSize: targetSize,
                contentMode: .aspectFill,
                options: options
            ) { image, info in
                #if os(macOS)
                continuation.resume(returning: image)
                #else
                continuation.resume(returning: image.map { NSImage(cgImage: $0.cgImage!, size: .zero) })
                #endif
            }
        }
    }

    func loadFullResolutionImage(for item: PhotoItem) async -> NSImage? {
        await withCheckedContinuation { continuation in
            let options = PHImageRequestOptions()
            options.deliveryMode = .highQualityFormat
            options.isNetworkAccessAllowed = true
            options.isSynchronous = false

            imageManager.requestImage(
                for: item.asset,
                targetSize: PHImageManagerMaximumSize,
                contentMode: .default,
                options: options
            ) { image, info in
                #if os(macOS)
                continuation.resume(returning: image)
                #else
                continuation.resume(returning: image.map { NSImage(cgImage: $0.cgImage!, size: .zero) })
                #endif
            }
        }
    }

    // MARK: - Performance Optimization

    private func startCachingImages(for items: [PhotoItem]) {
        let assets = items.map { $0.asset }
        imageManager.startCachingImages(
            for: assets,
            targetSize: CGSize(width: 300, height: 300),
            contentMode: .aspectFill,
            options: nil
        )
    }

    func stopCachingAllImages() {
        imageManager.stopCachingImagesForAllAssets()
    }
}
