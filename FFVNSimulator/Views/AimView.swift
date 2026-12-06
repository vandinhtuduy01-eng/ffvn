import SwiftUI

struct AimView: View {
    @EnvironmentObject var config: ConfigManager
    @EnvironmentObject var engine: SimulationEngine
    @State private var showControls = false

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .topLeading) {
                ArenaViewportView(
                    engine: engine,
                    mode: .aimTrainer,
                    preferredFPS: config.appSettings.preferredFPS
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(String(format: "ACC: %.1f%%  |  TRACK: %.0f%%", engine.stats.accuracyPercent, engine.stats.trackingPerformancePercent))
                        Text(String(format: "HS SCORE: %d  |  REACT: %.0fms", engine.stats.headshotScore, engine.stats.averageReactionMs))
                        if config.appSettings.showPerformanceHUD {
                            Text("FPS: \(engine.currentFPS)  |  VISIBLE: \(engine.visibleCount)")
                                .foregroundColor(GamingTheme.accentRed)
                        }
                    }
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .padding(8)
                    .background(.black.opacity(0.65))
                    .cornerRadius(8)

                    Spacer()

                    Button("RESET") { engine.resetSession() }
                        .font(.caption.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(GamingTheme.accentRed)
                        .foregroundColor(.white)
                        .cornerRadius(8)

                    Button(showControls ? "HIDE" : "CONFIG") {
                        withAnimation { showControls.toggle() }
                    }
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(GamingTheme.bgCard)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
                .padding(10)
            }

            if showControls {
                ScrollView {
                    VStack(spacing: 12) {
                        Toggle("Head Target Training", isOn: $config.aimConfig.headTrainingEnabled)
                        Toggle("Moving Target Tracking", isOn: $config.aimConfig.trackingModeEnabled)
                        Toggle("Movement Prediction Lead", isOn: $config.aimConfig.showPredictionLead)
                        Toggle("Show FOV Circle", isOn: $config.aimConfig.showFOVCircle)

                        Picker("Target Priority", selection: $config.aimConfig.targetPriority) {
                            ForEach(TargetPriority.allCases) { p in Text(p.rawValue).tag(p) }
                        }
                        .pickerStyle(.segmented)

                        Picker("Difficulty", selection: $config.aimConfig.difficulty) {
                            ForEach(TrainingDifficulty.allCases) { d in Text(d.rawValue).tag(d) }
                        }
                        .pickerStyle(.segmented)

                        sliderRow("Sensitivity", value: $config.aimConfig.sensitivity, range: 0.2...3.0)
                        sliderRow("Tracking Speed", value: $config.aimConfig.trackingSpeed, range: 0.3...2.5)
                        sliderRow("Target Size", value: $config.aimConfig.targetSize, range: 0.6...1.6)
                        sliderRow("Camera FOV (°)", value: $config.aimConfig.fovDegrees, range: 45...105)
                        sliderRow("FOV Circle Radius", value: $config.aimConfig.fovCircleRadius, range: 40...160)
                    }
                    .padding()
                }
                .frame(maxHeight: 300)
                .background(GamingTheme.bgPrimary)
            }
        }
        .onChange(of: config.aimConfig) { newValue in
            engine.apply(aim: newValue, esp: config.espConfig)
        }
    }

    private func sliderRow(_ title: String, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(title).font(.caption.bold())
                Spacer()
                Text(String(format: "%.2f", value.wrappedValue)).font(.caption.monospaced())
            }
            Slider(value: value, in: range).tint(GamingTheme.accentRed)
        }
    }
}
