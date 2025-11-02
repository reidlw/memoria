//
//  PhotoDetailView.swift
//  Memoria
//
//  Detailed view of a single photo with AI analysis
//

import SwiftUI
import Photos

struct PhotoDetailView: View {
    let photo: PhotoItem
    @EnvironmentObject var photoService: PhotoService
    @State private var fullImage: NSImage?
    @State private var isLoadingImage = true
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text(photo.displayDate)
                    .font(.headline)

                Spacer()

                if photo.isInCloud {
                    Label("iCloud", systemImage: "icloud")
                        .foregroundStyle(.secondary)
                }

                Button("Close") {
                    dismiss()
                }
            }
            .padding()
            .background(Color(.windowBackgroundColor))

            Divider()

            // Content
            HStack(spacing: 0) {
                // Image viewer
                Group {
                    if let image = fullImage {
                        Image(nsImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } else if isLoadingImage {
                        ProgressView("Loading full resolution...")
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black.opacity(0.05))

                Divider()

                // Analysis panel
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        if let description = photo.description {
                            VStack(alignment: .leading, spacing: 8) {
                                Label("AI Description", systemImage: "sparkles")
                                    .font(.headline)

                                Text(description)
                                    .textSelection(.enabled)
                            }
                        } else {
                            VStack(alignment: .leading, spacing: 12) {
                                Label("Not Yet Analyzed", systemImage: "hourglass")
                                    .font(.headline)

                                Text("This photo hasn't been analyzed by Claude yet.")
                                    .foregroundStyle(.secondary)

                                Button("Analyze Now") {
                                    // TODO: Trigger analysis
                                }
                                .buttonStyle(.borderedProminent)
                            }
                        }

                        Divider()

                        // Metadata
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Metadata", systemImage: "info.circle")
                                .font(.headline)

                            MetadataRow(label: "Date", value: photo.displayDate)
                            MetadataRow(label: "Type", value: photo.mediaType == .image ? "Photo" : "Video")

                            if let location = photo.location {
                                MetadataRow(label: "Location", value: String(format: "%.4f, %.4f", location.coordinate.latitude, location.coordinate.longitude))
                            } else {
                                MetadataRow(label: "Location", value: "No location data")
                            }

                            MetadataRow(label: "Dimensions", value: "\(Int(photo.asset.pixelWidth)) × \(Int(photo.asset.pixelHeight))")
                        }
                    }
                    .padding()
                }
                .frame(width: 300)
                .background(Color(.windowBackgroundColor))
            }
        }
        .frame(width: 900, height: 700)
        .task {
            await loadFullImage()
        }
    }

    private func loadFullImage() async {
        isLoadingImage = true
        fullImage = await photoService.loadFullResolutionImage(for: photo)
        isLoadingImage = false
    }
}

struct MetadataRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack(alignment: .top) {
            Text(label)
                .foregroundStyle(.secondary)
                .frame(width: 80, alignment: .leading)
            Text(value)
                .textSelection(.enabled)
        }
        .font(.caption)
    }
}
