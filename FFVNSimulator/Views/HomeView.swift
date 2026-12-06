import SwiftUI

struct HomeView: View {
    @Binding var selectedTab: AppTab
    @EnvironmentObject var engine: SimulationEngine

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("FFVN TRAINING SUITE")
                            .font(.system(size: 28, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                        Text("Standalone iOS Aim & Visible-Only ESP Simulator")
                            .font(.subheadline)
                            .foregroundColor(GamingTheme.textSecondary)
                    }
                    .padding(.top, 8)

                    HStack(spacing: 12) {
                        statTile(title: "ACCURACY", value: String(format: "%.1f%%", engine.stats.accuracyPercent))
                        statTile(title: "HEADSHOTS", value: "\(engine.stats.headshots)")
                        statTile(title: "REACTION", value: String(format: "%.0fms", engine.stats.averageReactionMs))
                    }

                    VStack(spacing: 12) {
                        launchButton(
                            title: "AIM TRAINER",
                            subtitle: "Head targets, moving tracking, FOV & live stats",
                            icon: "scope"
                        ) { selectedTab = .aim }

                        launchButton(
                            title: "ESP SIMULATOR",
                            subtitle: "Box, Head, Health, Skeleton, Name & Occlusion Filter",
                            icon: "eye.fill"
                        ) { selectedTab = .esp }

                        launchButton(
                            title: "SETTINGS",
                            subtitle: "Save/Load configs, presets & performance options",
                            icon: "slider.horizontal.3"
                        ) { selectedTab = .settings }
                    }
                }
                .padding()
            }
            .background(GamingTheme.bgPrimary.ignoresSafeArea())
        }
    }

    private func statTile(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(.title3, design: .monospaced).bold())
                .foregroundColor(GamingTheme.accentRed)
            Text(title)
                .font(.caption2.bold())
                .foregroundColor(GamingTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .gamingCard()
    }

    private func launchButton(title: String, subtitle: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(GamingTheme.accentRed)
                    .frame(width: 44, height: 44)
                    .background(GamingTheme.accentRed.opacity(0.15))
                    .cornerRadius(10)

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.headline.bold())
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(GamingTheme.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(GamingTheme.accentRed)
            }
            .gamingCard()
        }
    }
}
