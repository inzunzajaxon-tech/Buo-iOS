import SwiftUI

struct MyAppsView: View {
    @ObservedObject var store: BuoStore
    @Binding var selection: MainTab
    @State private var selectedCategory: AppCategory = .all
    @State private var searchText = ""
    @State private var toastMessage: String?

    private let cyan = Color(red: 0.24, green: 0.88, blue: 1.0)

    private var filteredApps: [BuoAppItem] {
        store.apps.filter { app in
            let matchesSearch = searchText.isEmpty || app.name.localizedCaseInsensitiveContains(searchText) || app.bundleID.localizedCaseInsensitiveContains(searchText)
            let matchesCategory: Bool
            switch selectedCategory {
            case .all: matchesCategory = true
            case .blue: matchesCategory = app.status == .active && app.installType == .container
            case .green: matchesCategory = app.status == .active && app.installType == .homescreen
            case .white: matchesCategory = app.status == .deactivated
            case .red: matchesCategory = app.status == .expired
            case .games: matchesCategory = app.category == "Games"
            case .mods: matchesCategory = app.category == "Mods"
            case .emulators: matchesCategory = app.category == "Emulators"
            case .utilities: matchesCategory = app.category == "Utilities"
            }
            return matchesSearch && matchesCategory
        }
    }

    var body: some View {
        GeometryReader { geometry in
            let wide = geometry.size.width >= 700
            ZStack {
                Color(red: 0.035, green: 0.045, blue: 0.075).ignoresSafeArea()
                VStack(spacing: wide ? 22 : 16) {
                    header(wide: wide)
                    controls(wide: wide)
                    ScrollView {
                        LazyVStack(spacing: wide ? 18 : 13) {
                            ForEach(filteredApps) { app in
                                Button { mockAction(app) } label: {
                                    NeonAppCard(app: app, wide: wide)
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button { showToast("Demo only — status controls are not connected") } label: {
                                        Label("Preview Status Action", systemImage: "bolt.fill")
                                    }
                                }
                            }
                            if filteredApps.isEmpty {
                                ContentUnavailableView("No Apps Found", systemImage: "magnifyingglass", description: Text("Try another search or filter."))
                                    .foregroundStyle(.white)
                                    .padding(.top, 36)
                            }
                        }
                        .frame(maxWidth: 880)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, wide ? 34 : 18)
                        .padding(.top, 4).padding(.bottom, 28)
                    }
                }
                .padding(.top, 8)
                if let toastMessage {
                    VStack { Spacer(); Text(toastMessage).font(.footnote.bold()).foregroundStyle(.white)
                        .padding(.horizontal, 16).padding(.vertical, 11)
                        .background(.ultraThinMaterial, in: Capsule())
                        .overlay(Capsule().stroke(cyan.opacity(0.65), lineWidth: 1))
                        .padding(.bottom, 22) }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .searchable(text: $searchText, prompt: "Search apps or bundle ID")
        .toolbar(.hidden, for: .navigationBar)
    }

    private func header(wide: Bool) -> some View {
        VStack(alignment: .leading, spacing: wide ? 22 : 16) {
            HStack(alignment: .firstTextBaseline) {
                Text("BUO").font(.system(size: wide ? 32 : 28, weight: .black, design: .rounded)).tracking(3).foregroundStyle(.white)
                Text("MY APPS").font(.caption.bold()).tracking(2).foregroundStyle(cyan)
                Spacer()
                Text("UI PREVIEW").font(.system(size: 9, weight: .bold, design: .monospaced)).tracking(1).foregroundStyle(.white.opacity(0.55))
                    .padding(.horizontal, 10).padding(.vertical, 7).background(.white.opacity(0.07), in: Capsule())
            }
            HStack(spacing: 4) {
                ForEach(Array(tabItems.enumerated()), id: \.offset) { _, item in
                    Button { selection = item.1 } label: {
                        VStack(spacing: 7) {
                            Image(systemName: item.2).font(.system(size: 16, weight: .semibold))
                            Text(item.0).font(.system(size: wide ? 11 : 10, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.75)
                        }
                        .foregroundStyle(selection == item.1 ? .white : .white.opacity(0.55))
                        .frame(maxWidth: .infinity).frame(height: wide ? 68 : 62)
                        .background {
                            if selection == item.1 {
                                RoundedRectangle(cornerRadius: 17, style: .continuous)
                                    .fill(.ultraThinMaterial)
                                    .overlay(RoundedRectangle(cornerRadius: 17).stroke(cyan.opacity(0.72), lineWidth: 1))
                                    .shadow(color: cyan.opacity(0.18), radius: 12)
                            }
                        }
                    }.buttonStyle(.plain)
                }
            }
            .padding(5)
            .background(Color.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 21, style: .continuous))
        }
        .padding(.horizontal, wide ? 34 : 18)
        .frame(maxWidth: 950).frame(maxWidth: .infinity)
    }

    private var tabItems: [(String, MainTab, String)] {
        [("My Apps", .apps, "square.grid.2x2.fill"), ("Store", .store, "bag.fill"), ("Tweaks", .tweaks, "slider.horizontal.3"), ("News", .news, "newspaper.fill"), ("VPN", .vpn, "network"), ("Settings", .settings, "gearshape.fill")]
    }

    private func controls(wide: Bool) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text("YOUR LIBRARY").font(.system(size: 10, weight: .bold, design: .monospaced)).tracking(1.5).foregroundStyle(.white.opacity(0.55))
                Text("\(filteredApps.count) apps").font(.title3.bold()).foregroundStyle(.white)
            }
            Spacer(minLength: 4)
            Menu {
                ForEach(AppCategory.allCases, id: \.self) { category in
                    Button { selectedCategory = category } label: {
                        if selectedCategory == category { Label(category.rawValue, systemImage: "checkmark") }
                        else { Text(category.rawValue) }
                    }
                }
            } label: {
                Label(selectedCategory == .all ? "Filter" : selectedCategory.rawValue, systemImage: "line.3.horizontal.decrease.circle")
                    .lineLimit(1).font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                    .padding(.horizontal, 14).padding(.vertical, 11)
                    .background(.white.opacity(0.08), in: Capsule())
            }
            Button { showToast("Demo refresh complete — no system changes") } label: {
                Image(systemName: "arrow.clockwise").font(.headline.weight(.semibold)).foregroundStyle(.black)
                    .frame(width: 42, height: 42).background(cyan, in: Circle())
            }.buttonStyle(.plain).accessibilityLabel("Refresh mock list")
        }
        .frame(maxWidth: 880).frame(maxWidth: .infinity)
        .padding(.horizontal, wide ? 34 : 22)
    }

    private func mockAction(_ app: BuoAppItem) {
        let action = app.status == .expired ? "Recovery" : (app.installType == .container ? "Container" : "Launch")
        showToast("\(action) preview for \(app.name) — no system action performed")
    }

    private func showToast(_ text: String) {
        withAnimation { toastMessage = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
            withAnimation { if toastMessage == text { toastMessage = nil } }
        }
    }
}

struct NeonAppCard: View {
    let app: BuoAppItem
    var wide = false

    var body: some View {
        HStack(spacing: wide ? 20 : 15) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous).fill(app.glowColor.opacity(0.17))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(app.glowColor.opacity(0.28), lineWidth: 1))
                Image(systemName: app.iconSystemName).font(.system(size: wide ? 28 : 24, weight: .semibold)).foregroundStyle(app.glowColor)
            }.frame(width: wide ? 66 : 56, height: wide ? 66 : 56)
            VStack(alignment: .leading, spacing: 7) {
                HStack(alignment: .firstTextBaseline, spacing: 9) {
                    Text(app.name).font(.system(size: wide ? 19 : 16, weight: .bold)).foregroundStyle(.white).lineLimit(1)
                    Text("v\(app.version)").font(.caption.monospaced()).foregroundStyle(.white.opacity(0.48)).lineLimit(1)
                }
                Text(app.bundleID).font(.system(size: 11, weight: .medium, design: .monospaced)).foregroundStyle(.white.opacity(0.48)).lineLimit(1)
                Text(app.statusBadgeText).font(.system(size: 10, weight: .bold, design: .rounded)).tracking(0.35).foregroundStyle(app.glowColor)
                    .padding(.horizontal, 9).padding(.vertical, 5).background(app.glowColor.opacity(0.11), in: Capsule())
            }
            Spacer(minLength: 4)
            Image(systemName: "chevron.right").font(.subheadline.bold()).foregroundStyle(app.glowColor.opacity(0.85))
        }
        .padding(wide ? 19 : 15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient(colors: [Color(red: 0.09, green: 0.105, blue: 0.15), Color(red: 0.06, green: 0.075, blue: 0.11)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 21, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 21, style: .continuous).stroke(app.glowColor.opacity(0.92), lineWidth: 1.5))
        .shadow(color: app.glowColor.opacity(0.19), radius: 11, y: 3)
        .contentShape(RoundedRectangle(cornerRadius: 21, style: .continuous))
    }
}
