import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var config: ConfigManager
    @EnvironmentObject var engine: SimulationEngine

    var body: some View {
        NavigationStack {
            Form {
                Section("Performance") {
                    Picker("Target Frame Rate", selection: $config.appSettings.preferredFPS) {
                        Text("30 FPS (Battery)").tag(30)
                        Text("60 FPS (Standard)").tag(60)
                        Text("120 FPS (ProMotion)").tag(120)
                    }
                    Toggle("Show Performance HUD", isOn: $config.appSettings.showPerformanceHUD)
                }

                Section("Configuration") {
                    Button("Save Configuration") { config.saveAll() }
                    Button("Load Saved Configuration") {
                        config.loadAll()
                        engine.apply(aim: config.aimConfig, esp: config.espConfig)
                    }
                    Button("Reset Defaults", role: .destructive) {
                        config.resetDefaults()
                        engine.apply(aim: config.aimConfig, esp: config.espConfig)
                    }
                }

                if !config.statusMessage.isEmpty {
                    Section("Status") {
                        Text(config.statusMessage)
                            .foregroundColor(GamingTheme.accentRed)
                    }
                }
            }
            .navigationTitle("SETTINGS")
        }
    }
}
