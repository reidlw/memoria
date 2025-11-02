//
//  PhotoGridView.swift
//  Memoria
//
//  Grid view displaying photos from the library
//

import SwiftUI
import Photos

struct PhotoGridView: View {
    @EnvironmentObject var photoService: PhotoService
    @State private var selectedPhoto: PhotoItem?

    private let columns = [
        GridItem(.adaptive(minimum: 150, maximum: 200), spacing: 8)
    ]

    var body: some View {
        Group {
            switch photoService.authorizationStatus {
            case .notDetermined:
                AuthorizationPromptView()

            case .restricted, .denied:
                AuthorizationDeniedView()

            case .authorized, .limited:
                photoGridContent

            @unknown default:
                AuthorizationPromptView()
            }
        }
        .task {
            if photoService.authorizationStatus == .authorized || photoService.authorizationStatus == .limited {
                await photoService.loadPhotos(limit: 100) // Start with 100 photos for testing
            }
        }
    }

    private var photoGridContent: some View {
        Group {
            if photoService.isLoading {
                ProgressView("Loading photos...")
            } else if photoService.photos.isEmpty {
                ContentUnavailableView(
                    "No Photos",
                    systemImage: "photo.on.rectangle.angled",
                    description: Text("Your photo library appears to be empty")
                )
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 8) {
                        ForEach(photoService.photos) { photo in
                            PhotoThumbnailView(photo: photo)
                                .onTapGesture {
                                    selectedPhoto = photo
                                }
                        }
                    }
                    .padding()
                }
            }
        }
        .sheet(item: $selectedPhoto) { photo in
            PhotoDetailView(photo: photo)
        }
    }
}

struct AuthorizationPromptView: View {
    @EnvironmentObject var photoService: PhotoService

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)

            Text("Access Your Photos")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Memoria needs access to your photo library to analyze and search your photos.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .frame(maxWidth: 400)

            Button("Grant Access") {
                Task {
                    await photoService.requestAuthorization()
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding()
    }
}

struct AuthorizationDeniedView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 60))
                .foregroundStyle(.orange)

            Text("Photos Access Denied")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Please grant photos access in System Settings to use this app.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .frame(maxWidth: 400)

            Button("Open System Settings") {
                #if os(macOS)
                NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Photos")!)
                #endif
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

#Preview {
    PhotoGridView()
        .environmentObject(PhotoService())
}
