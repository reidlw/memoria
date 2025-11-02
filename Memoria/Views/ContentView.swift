//
//  ContentView.swift
//  Memoria
//
//  Main view with photo grid and search
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var photoService: PhotoService
    @State private var searchText = ""

    var body: some View {
        NavigationSplitView {
            // Sidebar - could add albums, filters, etc.
            VStack(alignment: .leading, spacing: 12) {
                Text("Memoria")
                    .font(.headline)
                    .padding(.horizontal)

                Divider()

                VStack(alignment: .leading, spacing: 8) {
                    Label("All Photos", systemImage: "photo.on.rectangle.angled")
                    Label("Analyzed", systemImage: "sparkles")
                        .foregroundStyle(.secondary)
                    Label("Not Analyzed", systemImage: "hourglass")
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal)

                Spacer()

            }
            .frame(minWidth: 200)
            .navigationSplitViewColumnWidth(min: 200, ideal: 220)
        } detail: {
            VStack(spacing: 0) {
                // Search bar
                SearchBar(text: $searchText)
                    .padding()

                // Photo grid
                PhotoGridView()
            }
        }
    }
}

struct SearchBar: View {
    @Binding var text: String

    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)

            TextField("Search photos with natural language...", text: $text)
                .textFieldStyle(.plain)
                .font(.body)

            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(10)
        .background(Color(.textBackgroundColor))
        .cornerRadius(10)
    }
}

#Preview {
    ContentView()
        .environmentObject(PhotoService())
}
