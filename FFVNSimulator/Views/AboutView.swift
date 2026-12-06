import SwiftUI

struct AboutView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("FFVN SIMULATOR")
                        .font(.title2.bold())
                        .foregroundColor(GamingTheme.accentRed)

                    Text("Standalone iOS 16+ Aim Trainer and Visible-Only ESP Visualization Simulator built with SwiftUI, SpriteKit, and SIMD 3D math.")
                        .foregroundColor(.white)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("ARCHITECTURE & SCOPE").font(.caption.bold()).foregroundColor(GamingTheme.accentRed)
                        Text("• Runs natively on stock iPhone and iPad (no jailbreak, no root, no private APIs).")
                        Text("• Operates strictly inside its own 3D arena—does not inspect, inject, or modify Free Fire VN.")
                        Text("• Visibility filter performs ray-AABB occlusion against arena obstacles and frustum culling.")
                    }
                    .font(.subheadline)
                    .foregroundColor(GamingTheme.textSecondary)
                    .gamingCard()
                }
                .padding()
            }
            .background(GamingTheme.bgPrimary.ignoresSafeArea())
            .navigationTitle("ABOUT")
        }
    }
}
