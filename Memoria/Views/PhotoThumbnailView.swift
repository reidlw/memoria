//
//  PhotoThumbnailView.swift
//  Memoria
//
//  Individual photo thumbnail in the grid
//

import SwiftUI
import Photos

struct PhotoThumbnailView: View {
    let photo: PhotoItem
    @EnvironmentObject var photoService: PhotoService
    @State private var image: NSImage?
    @State private var isLoading = true

    var body: some View {
        ZStack(alignment: .topTrailing) {
            // Photo thumbnail
            Group {
                if let image = image {
                    Image(nsImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else if isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color(.textBackgroundColor))
                } else {
                    Image(systemName: "photo")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color(.textBackgroundColor))
                }
            }
            .frame(width: 150, height: 150)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            // Status badges
            HStack(spacing: 4) {
                if photo.isInCloud {
                    Image(systemName: "icloud.and.arrow.down")
                        .font(.caption)
                        .padding(4)
                        .background(.ultraThinMaterial, in: Circle())
                }

                if photo.isAnalyzed {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.green)
                        .padding(4)
                        .background(.ultraThinMaterial, in: Circle())
                }

                if photo.mediaType == .video {
                    Image(systemName: "video.fill")
                        .font(.caption)
                        .padding(4)
                        .background(.ultraThinMaterial, in: Circle())
                }
            }
            .padding(6)
        }
        .task {
            await loadThumbnail()
        }
    }

    private func loadThumbnail() async {
        isLoading = true
        image = await photoService.loadImage(for: photo)
        isLoading = false
    }
}
