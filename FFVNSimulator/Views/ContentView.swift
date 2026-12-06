import SwiftUI

enum AppTab: String, CaseIterable, Identifiable {
    case home = "HOME"
    case aim = "AIM"
    case esp = "ESP"
    case settings = "SETTINGS"
    case about = "ABOUT"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .aim: return "scope"
        case .esp: return "eye.fill"
        case .settings: return "slider.horizontal.3"
        case .about: return "info.circle.fill"
        }
    }
}

struct ContentView: View {
    @State private var selectedTab: AppTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab)
                .tabItem { Label(AppTab.home.rawValue, systemImage: AppTab.home.icon) }
                .tag(AppTab.home)

            AimView()
                .tabItem { Label(AppTab.aim.rawValue, systemImage: AppTab.aim.icon) }
                .tag(AppTab.aim)

            ESPView()
                .tabItem { Label(AppTab.esp.rawValue, systemImage: AppTab.esp.icon) }
                .tag(AppTab.esp)

            SettingsView()
                .tabItem { Label(AppTab.settings.rawValue, systemImage: AppTab.settings.icon) }
                .tag(AppTab.settings)

            AboutView()
                .tabItem { Label(AppTab.about.rawValue, systemImage: AppTab.about.icon) }
                .tag(AppTab.about)
        }
        .tint(GamingTheme.accentRed)
    }
}
