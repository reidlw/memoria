//
//  SettingsView.swift
//  Memoria
//
//  App settings and configuration
//

import SwiftUI

struct SettingsView: View {
    @AppStorage("anthropicApiKey") private var apiKey: String = ""
    @State private var showingApiKey = false

    var body: some View {
        TabView {
            GeneralSettingsView(apiKey: $apiKey, showingApiKey: $showingApiKey)
                .tabItem {
                    Label("General", systemImage: "gearshape")
                }

            AnalysisSettingsView()
                .tabItem {
                    Label("Analysis", systemImage: "sparkles")
                }
        }
        .frame(width: 500, height: 400)
    }
}

struct GeneralSettingsView: View {
    @Binding var apiKey: String
    @Binding var showingApiKey: Bool

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Anthropic API Key")
                        .font(.headline)

                    HStack {
                        Group {
                            if showingApiKey {
                                TextField("sk-ant-...", text: $apiKey)
                            } else {
                                SecureField("sk-ant-...", text: $apiKey)
                            }
                        }
                        .textFieldStyle(.roundedBorder)

                        Button(action: { showingApiKey.toggle() }) {
                            Image(systemName: showingApiKey ? "eye.slash" : "eye")
                        }
                    }

                    Text("Get your API key from [console.anthropic.com](https://console.anthropic.com)")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if apiKey.isEmpty {
                        Label("API key is required for image analysis", systemImage: "exclamationmark.triangle")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                }
            }

            Section {
                LabeledContent("Version", value: "1.0.0 (Phase 1)")
                LabeledContent("Build", value: "Development")
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}

struct AnalysisSettingsView: View {
    @AppStorage("analysisModel") private var model: String = "claude-3-5-sonnet-20241022"
    @AppStorage("maxTokens") private var maxTokens: Int = 500
    @AppStorage("batchSize") private var batchSize: Int = 10

    var body: some View {
        Form {
            Section("Claude Model") {
                Picker("Model", selection: $model) {
                    Text("Claude 3.5 Sonnet").tag("claude-3-5-sonnet-20241022")
                    Text("Claude 3 Haiku").tag("claude-3-haiku-20240307")
                }

                Text("Sonnet provides richer descriptions, Haiku is faster and cheaper")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Analysis Settings") {
                LabeledContent("Max Tokens") {
                    TextField("", value: $maxTokens, format: .number)
                        .frame(width: 100)
                        .multilineTextAlignment(.trailing)
                }

                LabeledContent("Batch Size") {
                    TextField("", value: $batchSize, format: .number)
                        .frame(width: 100)
                        .multilineTextAlignment(.trailing)
                }

                Text("Number of photos to analyze in parallel")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}

#Preview {
    SettingsView()
}
