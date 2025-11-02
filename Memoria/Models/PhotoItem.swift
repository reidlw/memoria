//
//  PhotoItem.swift
//  Memoria
//
//  Model representing a photo from the library
//

import Foundation
import Photos
import SwiftUI

/// Represents a photo from the Apple Photos library with its metadata
struct PhotoItem: Identifiable {
    let id: String // PHAsset localIdentifier
    let asset: PHAsset
    let creationDate: Date?
    let location: CLLocation?

    // AI-generated fields (populated after analysis)
    var description: String?
    var embedding: [Float]?
    var analyzedAt: Date?

    init(asset: PHAsset) {
        self.id = asset.localIdentifier
        self.asset = asset
        self.creationDate = asset.creationDate
        self.location = asset.location
    }

    var isInCloud: Bool {
        let resources = PHAssetResource.assetResources(for: asset)
        return resources.contains { $0.value(forKey: "locallyAvailable") as? Bool == false }
    }

    var mediaType: PHAssetMediaType {
        asset.mediaType
    }

    var isAnalyzed: Bool {
        description != nil && embedding != nil
    }
}

// MARK: - Display helpers
extension PhotoItem {
    var displayDate: String {
        guard let date = creationDate else { return "Unknown date" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    var statusBadge: String {
        if isInCloud {
            return "☁️"
        } else if isAnalyzed {
            return "✓"
        }
        return ""
    }
}
