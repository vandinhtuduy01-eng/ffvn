import SwiftUI

struct ESPView: View {
    @EnvironmentObject var config: ConfigManager
    @EnvironmentObject var engine: SimulationEngine
    @State private var showControls = true
    @State private var newPresetName = ""

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .topTrailing) {
                ArenaViewportView(
                    engine: engine,
                    mode: .espSimulator,
                    preferredFPS: config.appSettings.preferredFPS
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                Button(showControls ? "HIDE ESP MENU" : "ESP MENU") {
                    withAnimation { showControls.toggle() }
                }
                .font(.caption.bold())
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(GamingTheme.accentRed)
                .foregroundColor(.white)
                .cornerRadius(8)
                .padding(10)
            }

            if showControls {
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("ESP FEATURES (VISIBLE ONLY)")
                            .font(.caption.bold())
                            .foregroundColor(GamingTheme.accentRed)

                        Toggle("Box ESP", isOn: $config.espConfig.enableBox)
                        Toggle("Head ESP", isOn: $config.espConfig.enableHead)
                        Toggle("Health Bar ESP", isOn: $config.espConfig.enableHealth)
                        Toggle("Distance ESP", isOn: $config.espConfig.enableDistance)
                        Toggle("Skeleton ESP", isOn: $config.espConfig.enableSkeleton)
                        Toggle("Name ESP", isOn: $config.espConfig.enableName)
                        Toggle("Visibility Filter (No Wallhack)", isOn: $config.espConfig.enableVisibilityFilter)

                        Divider()

                        colorPickerRow("Box Color", color: $config.espConfig.boxColor)
                        colorPickerRow("Head Marker Color", color: $config.espConfig.headColor)
                        colorPickerRow("Skeleton Color", color: $config.espConfig.skeletonColor)

                        HStack {
                            Text("Box Thickness").font(.caption)
                            Slider(value: $config.espConfig.boxThickness, in: 1...5).tint(GamingTheme.accentRed)
                        }
                        HStack {
                            Text("Head Marker Size").font(.caption)
                            Slider(value: $config.espConfig.headMarkerSize, in: 3...14).tint(GamingTheme.accentRed)
                        }
                        HStack {
                            Text("Distance Font").font(.caption)
                            Slider(value: $config.espConfig.distanceTextSize, in: 9...16).tint(GamingTheme.accentRed)
                        }

                        Picker("Name Position", selection: $config.espConfig.namePosition) {
                            ForEach(NamePosition.allCases) { pos in Text(pos.rawValue).tag(pos) }
                        }
                        .pickerStyle(.segmented)

                        Divider()

                        HStack {
                            TextField("New preset name", text: $newPresetName)
                                .textFieldStyle(.roundedBorder)
                            Button("Save") {
                                config.savePreset(named: newPresetName)
                                newPresetName = ""
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(GamingTheme.accentRed)
                        }

                        ForEach(config.espPresets) { preset in
                            HStack {
                                Text(preset.name).font(.subheadline)
                                Spacer()
                                Button("Apply") { config.applyPreset(preset) }
                                    .font(.caption.bold())
                                Button(role: .destructive) { config.deletePreset(preset) } label: {
                                    Image(systemName: "trash")
                                }
                            }
                        }
                    }
                    .padding()
                }
                .frame(maxHeight: 330)
                .background(GamingTheme.bgPrimary)
            }
        }
        .onChange(of: config.espConfig) { newValue in
            engine.apply(aim: config.aimConfig, esp: newValue)
        }
    }

    private func colorPickerRow(_ title: String, color: Binding<CodableColor>) -> some View {
        ColorPicker(title, selection: Binding(
            get: { color.wrappedValue.swiftUIColor },
            set: { color.wrappedValue = CodableColor($0) }
        ))
        .font(.caption.bold())
    }
}
