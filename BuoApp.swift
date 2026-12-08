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
            VStack(spacing: 0) {
                brandHeader
                LiquidGlassTabSlider(selection: $selection)
                    .padding(.horizontal, 18)
                    .padding(.top, 8)
                    .padding(.bottom, 13)
                Rectangle().fill(.white.opacity(0.08)).frame(height: 1)
                Group {
                    switch selection {
                    case .apps: MyAppsView(store: store)
                    case .store: SourcesView(store: store)
                    case .tweaks: TweaksView(store: store)
                    case .news: UpdatesView(store: store)
                    case .vpn: VPNView(store: store)
                    case .settings: SettingsView(store: store)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .background {
                ZStack {
                    Color(red: 0.025, green: 0.03, blue: 0.055)
                    RadialGradient(colors: [Color(red: 0.75, green: 0.015, blue: 0.12).opacity(0.22), .clear], center: .topLeading, startRadius: 5, endRadius: 620)
                    RadialGradient(colors: [Color(red: 0.02, green: 0.32, blue: 1).opacity(0.20), .clear], center: .topTrailing, startRadius: 10, endRadius: 700)
                }
                .ignoresSafeArea()
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
        .tint(.cyan)
    }

    private var brandHeader: some View {
        HStack(alignment: .center, spacing: 12) {
            Text("BUO")
                .font(.system(size: 27, weight: .black, design: .rounded))
                .tracking(4)
                .foregroundStyle(.white)
                .shadow(color: .cyan.opacity(0.22), radius: 15)
            Text("UI CONCEPT · MOCK MODE")
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .tracking(1.5)
                .foregroundStyle(.white.opacity(0.52))
            Spacer()
            Image(systemName: "sparkle")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white.opacity(0.9))
                .frame(width: 38, height: 38)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(.white.opacity(0.16)))
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 7)
    }
}

private struct LiquidTabItem: Identifiable {
    let title: String
    let tab: MainTab
    var id: MainTab { tab }
}

private struct LiquidGlassTabSlider: View {
    @Binding var selection: MainTab
    @Namespace private var sliderNamespace

    private let items: [LiquidTabItem] = [
        LiquidTabItem(title: "My Apps", tab: .apps), LiquidTabItem(title: "Store", tab: .store),
        LiquidTabItem(title: "Tweaks", tab: .tweaks), LiquidTabItem(title: "News", tab: .news),
        LiquidTabItem(title: "VPN", tab: .vpn), LiquidTabItem(title: "Settings", tab: .settings)
    ]

    var body: some View {
        GeometryReader { proxy in
            let fontSize: CGFloat = proxy.size.width >= 700 ? 16 : 12.5
            HStack(spacing: 2) {
                ForEach(items) { item in
                    Button {
                        withAnimation(.spring(response: 0.42, dampingFraction: 0.78)) {
                            selection = item.tab
                        }
                    } label: {
                        Text(item.title)
                            .font(.system(size: fontSize, weight: selection == item.tab ? .semibold : .medium, design: .rounded))
                            .lineLimit(1)
                            .minimumScaleFactor(0.78)
                            .foregroundStyle(selection == item.tab ? Color(red: 0.83, green: 0.35, blue: 1) : .white.opacity(0.88))
                            .frame(maxWidth: .infinity)
                            .frame(height: 42)
                            .background {
                                if selection == item.tab {
                                    Capsule()
                                        .fill(.ultraThinMaterial)
                                        .overlay(Capsule().fill(Color.black.opacity(0.35)))
                                        .overlay(Capsule().stroke(.white.opacity(0.16), lineWidth: 1))
                                        .shadow(color: .white.opacity(0.12), radius: 7, y: 1)
                                        .matchedGeometryEffect(id: "liquid-glass-selection", in: sliderNamespace)
                                }
                            }
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selection == item.tab ? .isSelected : [])
                }
            }
            .padding(5)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(Capsule().fill(LinearGradient(colors: [.white.opacity(0.11), .white.opacity(0.035)], startPoint: .topLeading, endPoint: .bottomTrailing)))
            .overlay(Capsule().stroke(.white.opacity(0.18), lineWidth: 1))
            .shadow(color: .black.opacity(0.32), radius: 12, y: 5)
        }
        .frame(height: 52)
    }
}

enum MainTab: Hashable, CaseIterable, Identifiable {
    case apps, store, tweaks, news, vpn, settings
    var id: Self { self }
}
