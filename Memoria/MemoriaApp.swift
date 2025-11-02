//
//  MemoriaApp.swift
//  Memoria
//
//  Main app entry point
//

import SwiftUI

@main
struct MemoriaApp: App {
    @StateObject private var photoService = PhotoService()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(photoService)
                .frame(minWidth: 800, minHeight: 600)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)

        #if os(macOS)
        Settings {
            SettingsView()
        }
        #endif
    }
}
