import Foundation

final class ConfigManager: ObservableObject {
    @Published var aimConfig: AimConfig = AimConfig()
    @Published var espConfig: ESPConfig = ESPConfig()
    @Published var appSettings: AppSettings = AppSettings()
    @Published var espPresets: [ESPPreset] = []
    @Published var statusMessage: String = ""

    private let aimKey = "ffvn.aim.config"
    private let espKey = "ffvn.esp.config"
    private let settingsKey = "ffvn.app.settings"
    private let presetsKey = "ffvn.esp.presets"

    init() {
        loadAll()
    }

    func saveAll() {
        let defaults = UserDefaults.standard
        if let data = try? JSONEncoder().encode(aimConfig) { defaults.set(data, forKey: aimKey) }
        if let data = try? JSONEncoder().encode(espConfig) { defaults.set(data, forKey: espKey) }
        if let data = try? JSONEncoder().encode(appSettings) { defaults.set(data, forKey: settingsKey) }
        if let data = try? JSONEncoder().encode(espPresets) { defaults.set(data, forKey: presetsKey) }
        statusMessage = "Configuration saved."
    }

    func loadAll() {
        let defaults = UserDefaults.standard
        if let data = defaults.data(forKey: aimKey),
           let decoded = try? JSONDecoder().decode(AimConfig.self, from: data) {
            aimConfig = decoded
        }
        if let data = defaults.data(forKey: espKey),
           let decoded = try? JSONDecoder().decode(ESPConfig.self, from: data) {
            espConfig = decoded
        }
        if let data = defaults.data(forKey: settingsKey),
           let decoded = try? JSONDecoder().decode(AppSettings.self, from: data) {
            appSettings = decoded
        }
        if let data = defaults.data(forKey: presetsKey),
           let decoded = try? JSONDecoder().decode([ESPPreset].self, from: data) {
            espPresets = decoded
        }
        statusMessage = "Configuration loaded."
    }

    func resetDefaults() {
        aimConfig = AimConfig()
        espConfig = ESPConfig()
        appSettings = AppSettings()
        saveAll()
        statusMessage = "Defaults restored."
    }

    func savePreset(named name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        espPresets.append(ESPPreset(name: trimmed, config: espConfig))
        saveAll()
    }

    func applyPreset(_ preset: ESPPreset) {
        espConfig = preset.config
        statusMessage = "Applied preset: \(preset.name)"
    }

    func deletePreset(_ preset: ESPPreset) {
        espPresets.removeAll { $0.id == preset.id }
        saveAll()
    }
}
