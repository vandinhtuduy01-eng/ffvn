import SwiftUI

@main
struct FFVNSimulatorApp: App {
    @StateObject private var configManager = ConfigManager()
    @StateObject private var engine = SimulationEngine()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(configManager)
                .environmentObject(engine)
                .preferredColorScheme(.dark)
                .onAppear {
                    engine.apply(aim: configManager.aimConfig, esp: configManager.espConfig)
                }
        }
    }
}
