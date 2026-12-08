import SwiftUI

@main
struct BuoApp: App {
    @StateObject private var store = BuoStore()

    var body: some Scene {
        WindowGroup {
            BuoRootView(store: store)
                .preferredColorScheme(.dark)
        }
    }
}

struct BuoRootView: View {
    @ObservedObject var store: BuoStore
    @State private var selection: MainTab = .apps

    var body: some View {
        NavigationStack {
            Group {
                switch selection {
                case .apps: MyAppsView(store: store, selection: $selection)
                case .store: SourcesView(store: store)
                case .tweaks: TweaksView(store: store)
                case .news: UpdatesView(store: store)
                case .vpn: VPNView(store: store)
                case .settings: SettingsView(store: store)
                }
            }
        }
        .preferredColorScheme(.dark)
        .tint(.cyan)
    }
}

enum MainTab: Hashable {
    case apps, store, tweaks, news, vpn, settings
}
