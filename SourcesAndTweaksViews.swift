import SwiftUI
import UIKit

struct SourcesView: View {
    @ObservedObject var store: BuoStore
    @State private var category = StoreCategory.games
    @State private var searchText = ""
    @State private var newRepoURL = ""
    @State private var showAddRepo = false
    @State private var showInstallChoices = false
    @State private var showNormalOptions = false
    @State private var showImportSheet = false
    @State private var selectedListing: RepoAppListing?
    @State private var toastMessage: String?
    @State private var importFileName: String?

    private let ink = Color(red: 0.035, green: 0.04, blue: 0.075)
    private var filteredCatalog: [RepoAppListing] {
        let candidates = store.catalogApps
        return candidates.filter { item in
            let matchesText = searchText.isEmpty || item.name.localizedCaseInsensitiveContains(searchText) || item.developer.localizedCaseInsensitiveContains(searchText)
            let matchesCategory = category == .search || item.category.localizedCaseInsensitiveContains(category.rawValue)
            return matchesText && matchesCategory
        }
    }

    private var featuredListing: RepoAppListing? {
        let preferred: String
        switch category {
        case .games: preferred = "Geode"
        case .emulators: preferred = "Delta"
        case .mods: preferred = "AngelAuraMC"
        default: return filteredCatalog.first
        }
        return filteredCatalog.first(where: { $0.name == preferred }) ?? filteredCatalog.first
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [Color(red: 0.035, green: 0.03, blue: 0.08), ink, Color(red: 0.015, green: 0.04, blue: 0.12)], startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        header
                        categoryPicker
                        actionBar
                        if category == .sources { sourcesContent }
                        else if category == .search { searchContent }
                        else { discoverContent }
                    }
                    .frame(maxWidth: 920, alignment: .leading)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, horizontalPadding)
                    .padding(.top, 8)
                    .padding(.bottom, 34)
                }
                if let toastMessage {
                    VStack { Spacer(); Text(toastMessage).font(.footnote.weight(.semibold)).foregroundStyle(.white).padding(.horizontal, 16).padding(.vertical, 11).background(.ultraThinMaterial, in: Capsule()).overlay(Capsule().stroke(.white.opacity(0.16))).padding(.bottom, 18) }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationBarHidden(true)
            .confirmationDialog("Add \(selectedListing?.name ?? "app")", isPresented: $showInstallChoices, titleVisibility: .visible) {
                Button("Install Normally") { showNormalOptions = true }
                Button("Install in Container") { installSelected(as: .container) }
                Button("Install Both") { installBoth() }
                Button("Cancel", role: .cancel) { selectedListing = nil }
            } message: { Text("Preview only. No app is installed or signed.") }
            .confirmationDialog("Normal Install Options", isPresented: $showNormalOptions, titleVisibility: .visible) {
                Button("Bundle app IDs") { finishMockInstall("Normal · bundled app IDs") }
                Button("Keep all extensions") { finishMockInstall("Normal · all extensions kept") }
                Button("Cancel", role: .cancel) { selectedListing = nil }
            } message: { Text("Choose how the normal-install flow would handle app IDs.") }
            .sheet(isPresented: $showImportSheet) { importSheet }
            .alert("Add Source", isPresented: $showAddRepo) {
                TextField("https://source.example/apps.json", text: $newRepoURL)
                    .textInputAutocapitalization(.never).keyboardType(.URL)
                Button("Add") { addRepository() }
                Button("Cancel", role: .cancel) { newRepoURL = "" }
            } message: { Text("Add a mock AltSource URL. Nothing is fetched.") }
        }
        .tint(Color.cyan)
    }

    private var horizontalPadding: CGFloat { UIDevice.current.userInterfaceIdiom == .pad ? 32 : 18 }
    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("BuoStore").font(.system(size: 32, weight: .bold, design: .rounded)).foregroundStyle(.white)
                Text("Discover apps, games, tweaks and more").font(.subheadline).foregroundStyle(.white.opacity(0.62))
            }
            Spacer(minLength: 12)
            Button { showImportSheet = true } label: { Label("Import IPA", systemImage: "square.and.arrow.down").font(.subheadline.weight(.semibold)).padding(.horizontal, 14).padding(.vertical, 11).background(.ultraThinMaterial, in: Capsule()).overlay(Capsule().stroke(.white.opacity(0.18))) }
                .accessibilityHint("Opens a preview-only custom IPA import flow")
        }
        .padding(.top, 8)
    }

    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(StoreCategory.allCases) { item in
                    Button { withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) { category = item; searchText = "" } } label: {
                        Text(item.title).font(.subheadline.weight(category == item ? .semibold : .medium))
                            .foregroundStyle(category == item ? .white : .white.opacity(0.68))
                            .padding(.horizontal, 15).padding(.vertical, 10)
                            .background {
                                if category == item { Capsule().fill(.ultraThinMaterial).overlay(Capsule().fill(LinearGradient(colors: [.cyan.opacity(0.2), .blue.opacity(0.1), .white.opacity(0.04)], startPoint: .topLeading, endPoint: .bottomTrailing))).overlay(Capsule().stroke(.white.opacity(0.28))) }
                            }
                    }.buttonStyle(.plain)
                }
            }
        }
        .padding(.vertical, 3)
        .overlay(alignment: .bottom) { Rectangle().fill(.white.opacity(0.09)).frame(height: 1).offset(y: 8) }
    }

    private var actionBar: some View {
        HStack(spacing: 10) {
            Label("From your sources", systemImage: "sparkles").font(.caption.weight(.medium)).foregroundStyle(.white.opacity(0.65))
            Spacer()
            Text("MOCK CATALOG").font(.system(size: 9, weight: .bold, design: .rounded)).tracking(1.2).foregroundStyle(.cyan.opacity(0.9))
        }.padding(.top, 2)
    }

    private var discoverContent: some View {
        VStack(alignment: .leading, spacing: 22) {
            featuredCard
            sectionHeader(category == .tweaks ? "Featured Tweaks" : "Featured \(category.title)", subtitle: "Picks from the Buo community")
            LazyVGrid(columns: gridColumns, alignment: .leading, spacing: 14) {
                ForEach(filteredCatalog) { item in storeTile(item) }
            }
            if category == .games || category == .emulators {
                sectionHeader("Popular right now", subtitle: "Browse more from your sources")
                LazyVGrid(columns: gridColumns, alignment: .leading, spacing: 14) {
                    ForEach(filteredCatalog.reversed()) { item in storeTile(item) }
                }
            }
        }
    }

    private var featuredCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack {
                LinearGradient(colors: [Color.blue.opacity(0.9), Color(red: 0.02, green: 0.18, blue: 0.62), Color.purple.opacity(0.75)], startPoint: .topLeading, endPoint: .bottomTrailing)
                Circle().fill(.cyan.opacity(0.28)).frame(width: 180).blur(radius: 42).offset(x: 100, y: -28)
                VStack(spacing: 7) {
                    Image(systemName: category.featureIcon).font(.system(size: 56, weight: .medium)).foregroundStyle(.white).shadow(color: .cyan.opacity(0.8), radius: 22)
                    Text(category.featureName).font(.system(size: 27, weight: .heavy, design: .rounded)).foregroundStyle(.white).shadow(color: .black.opacity(0.35), radius: 12)
                }
                .frame(maxWidth: .infinity).frame(height: UIDevice.current.userInterfaceIdiom == .pad ? 250 : 184)
            }
            VStack(alignment: .leading, spacing: 7) {
                Text("BUOSTORE FEATURED").font(.caption2.weight(.bold)).tracking(1.6).foregroundStyle(.cyan.opacity(0.92))
                Text(category.featureHeadline).font(.system(size: 23, weight: .bold, design: .rounded)).foregroundStyle(.white)
                Text(category.featureDescription).font(.subheadline).foregroundStyle(.white.opacity(0.72))
            }.padding(16).frame(maxWidth: .infinity, alignment: .leading).background(.black.opacity(0.2))
            if let item = featuredListing {
                HStack(spacing: 12) {
                    appIcon(item).frame(width: 48, height: 48)
                    VStack(alignment: .leading, spacing: 3) { Text(item.name).font(.headline.weight(.semibold)); Text(item.description).font(.caption).foregroundStyle(.white.opacity(0.7)).lineLimit(1) }
                    Spacer(minLength: 4)
                    Button("GET") { selectedListing = item; showInstallChoices = true }.font(.subheadline.bold()).padding(.horizontal, 15).padding(.vertical, 8).background(.white.opacity(0.18), in: Capsule()).overlay(Capsule().stroke(.white.opacity(0.22)))
                }.padding(13).foregroundStyle(.white).background(.black.opacity(0.22))
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(.white.opacity(0.18)))
        .shadow(color: .blue.opacity(0.23), radius: 22, y: 10)
    }

    private var searchContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Search apps, games, tweaks…", text: $searchText).textInputAutocapitalization(.never)
            }.padding(13).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 15)).overlay(RoundedRectangle(cornerRadius: 15).stroke(.white.opacity(0.12)))
            sectionHeader("Search results", subtitle: "Across your mock catalog")
            LazyVGrid(columns: gridColumns, spacing: 14) { ForEach(filteredCatalog) { storeTile($0) } }
            if filteredCatalog.isEmpty { ContentUnavailableView("No Results", systemImage: "magnifyingglass", description: Text("Try another search term.")) }
        }
    }

    private var sourcesContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 3) { Text("Your Sources").font(.title3.bold()); Text("Repositories shown here are demo entries.").font(.caption).foregroundStyle(.secondary) }
                Spacer()
                Button { showAddRepo = true } label: { Label("Add", systemImage: "plus").font(.subheadline.weight(.semibold)).padding(.horizontal, 14).padding(.vertical, 9).background(.ultraThinMaterial, in: Capsule()) }
            }
            ForEach(store.repos) { repo in
                HStack(spacing: 13) {
                    Image(systemName: "globe.americas.fill").font(.title3).foregroundStyle(.cyan).frame(width: 46, height: 46).background(.cyan.opacity(0.13), in: RoundedRectangle(cornerRadius: 14))
                    VStack(alignment: .leading, spacing: 4) { Text(repo.name).font(.headline); Text(repo.url).font(.caption).foregroundStyle(.secondary).lineLimit(1); Text("\(repo.appCount) apps • mock source").font(.caption2).foregroundStyle(.white.opacity(0.5)) }
                    Spacer()
                    Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.tertiary)
                }.padding(14).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18)).overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.12)))
            }
            Text("Sources are local mock entries. No repositories are contacted.").font(.caption).foregroundStyle(.secondary)
        }
    }

    private func storeTile(_ item: RepoAppListing) -> some View {
        let tint = Color(hex: item.accentForStore)
        return Button { selectedListing = item; showInstallChoices = true } label: {
            HStack(spacing: 13) {
                appIcon(item).frame(width: 54, height: 54)
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.name).font(.headline.weight(.semibold)).foregroundStyle(.white)
                    Text(item.developer).font(.caption).foregroundStyle(.white.opacity(0.7)).lineLimit(1)
                    Text(item.description).font(.caption2).foregroundStyle(.white.opacity(0.6)).lineLimit(2)
                }
                Spacer(minLength: 4)
                Text("GET").font(.subheadline.weight(.bold)).foregroundStyle(.white).padding(.horizontal, 13).padding(.vertical, 7).background(.white.opacity(0.16), in: Capsule()).overlay(Capsule().stroke(.white.opacity(0.2)))
            }
            .padding(13).frame(maxWidth: .infinity, alignment: .leading)
            .background(LinearGradient(colors: [tint.opacity(0.42), tint.opacity(0.24)], startPoint: .leading, endPoint: .trailing), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(tint.opacity(0.65), lineWidth: 1))
            .shadow(color: tint.opacity(0.16), radius: 12, y: 5)
        }.buttonStyle(.plain)
    }

    private func appIcon(_ item: RepoAppListing) -> some View {
        Image(systemName: item.iconSystemName).font(.title2.weight(.semibold)).foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(LinearGradient(colors: [Color(hex: item.accentForStore).opacity(0.95), Color(hex: item.accentForStore).opacity(0.45)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(.white.opacity(0.25)))
    }

    private var importSheet: some View {
        NavigationStack {
            VStack(spacing: 18) {
                Image(systemName: "square.and.arrow.down.on.square").font(.system(size: 42)).foregroundStyle(.cyan).padding(20).background(.cyan.opacity(0.12), in: RoundedRectangle(cornerRadius: 22))
                Text("Import Custom IPA").font(.title2.bold())
                Text(importFileName ?? "Choose an IPA file to preview the import flow.").font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                Button { importFileName = "No file picker connected — preview only" } label: { Label("Choose IPA File", systemImage: "folder").frame(maxWidth: .infinity).padding() }.buttonStyle(.bordered).tint(.cyan)
                Text("This UI preview does not read, install, sign, or modify files.").font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                Spacer()
            }.padding(24).frame(maxWidth: 460).frame(maxWidth: .infinity)
                .navigationTitle("Import IPA").navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showImportSheet = false } } }
        }.presentationDetents([.medium, .large]).presentationDragIndicator(.visible)
    }

    private var gridColumns: [GridItem] {
        UIDevice.current.userInterfaceIdiom == .pad ? [GridItem(.adaptive(minimum: 300), spacing: 14)] : [GridItem(.flexible(), spacing: 12)]
    }

    private func sectionHeader(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) { Text(title).font(.title3.bold()).foregroundStyle(.white); Text(subtitle).font(.caption).foregroundStyle(.white.opacity(0.55)) }
    }

    private func installSelected(as type: AppInstallType) {
        guard let selectedListing else { return }
        store.installFromCatalog(selectedListing, as: type)
        finishMockInstall("\(type.rawValue) selected")
    }

    private func installBoth() {
        guard let selectedListing else { return }
        store.installFromCatalog(selectedListing, as: .container)
        finishMockInstall("Both install modes selected")
    }

    private func finishMockInstall(_ mode: String) {
        selectedListing = nil
        showToast("Preview only · \(mode)")
    }

    private func addRepository() {
        let url = newRepoURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !url.isEmpty else { showToast("Enter a source URL"); return }
        store.repos.append(AltSourceRepo(id: UUID(), name: "Custom Source", url: url, appCount: 0))
        newRepoURL = ""
        showToast("Source added · mock only")
    }

    private func showToast(_ text: String) {
        withAnimation(.easeInOut(duration: 0.2)) { toastMessage = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { if toastMessage == text { withAnimation { toastMessage = nil } } }
    }
}

private enum StoreCategory: String, CaseIterable, Identifiable {
    case sources = "Sources", tweaks = "Tweaks", games = "Games", mods = "Mods", emulators = "Emulators", search = "Search"
    var id: String { rawValue }
    var title: String { self == .search ? "⌕ Search" : rawValue }
    var featureIcon: String {
        switch self {
        case .sources: return "globe.americas.fill"
        case .tweaks: return "sparkles"
        case .games: return "gamecontroller.fill"
        case .mods: return "puzzlepiece.extension.fill"
        case .emulators: return "arcade.stick.console.fill"
        case .search: return "magnifyingglass"
        }
    }
    var featureName: String { self == .games ? "GEODE" : self == .emulators ? "DELTA" : self == .mods ? "ANGELAURA" : self == .sources ? "SOURCES" : self == .tweaks ? "TWEAKS" : "DISCOVER" }
    var featureHeadline: String { self == .games ? "Mods that make your games yours" : self == .emulators ? "Play across your favorite systems" : self == .sources ? "Your apps, from your sources" : self == .tweaks ? "Personalize your apps" : self == .mods ? "Make every game your own" : "Find your next favorite" }
    var featureDescription: String { self == .games ? "Explore community favorites like Geode and AngelAuraMC." : self == .sources ? "Add AltSources and browse their app catalogs." : "Discover hand-picked \(rawValue.lowercased()) from the Buo community." }
}

private extension RepoAppListing {
    var accentForStore: String {
        if name.localizedCaseInsensitiveContains("geode") { return "#8952EF" }
        if name.localizedCaseInsensitiveContains("delta") { return "#315CE7" }
        if name.localizedCaseInsensitiveContains("angel") { return "#438D52" }
        if name.localizedCaseInsensitiveContains("retro") { return "#B9414D" }
        return "#267DBD"
    }
}

private extension Color {
    init(hex: String) {
        let value = UInt64(hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted), radix: 16) ?? 0
        self.init(.sRGB, red: Double((value >> 16) & 0xff) / 255, green: Double((value >> 8) & 0xff) / 255, blue: Double(value & 0xff) / 255, opacity: 1)
    }
}

struct TweaksView: View {
    @ObservedObject var store: BuoStore
    @State private var selectedBundleID = "me.oatmealdome.DolphiniOS"
    @State private var showingImport = false
    @State private var importName = ""
    @State private var importFileName = ""
    @State private var notice: String?

    private var containerApps: [BuoAppItem] { store.apps.filter { $0.installType == .container } }
    private var selectedApp: BuoAppItem? { containerApps.first { $0.bundleID == selectedBundleID } }
    private var enabledCount: Int { store.tweaks.filter { $0.targetBundleIDs.contains(selectedBundleID) }.count }
    private let blue = Color(red: 0.15, green: 0.65, blue: 1.0)

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [Color(red: 0.035, green: 0.03, blue: 0.08), Color(red: 0.035, green: 0.04, blue: 0.075), Color(red: 0.015, green: 0.04, blue: 0.12)], startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        header
                        if containerApps.isEmpty { emptyApps }
                        else {
                            targetCard
                            libraryHeader
                            if store.tweaks.isEmpty { emptyTweaks }
                            else {
                                LazyVGrid(columns: columns, alignment: .leading, spacing: 13) {
                                    ForEach(store.tweaks) { tweak in tweakCard(tweak) }
                                }
                            }
                            safetyNote
                        }
                    }
                    .frame(maxWidth: 940, alignment: .leading)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, UIDevice.current.userInterfaceIdiom == .pad ? 32 : 18)
                    .padding(.top, 10).padding(.bottom, 36)
                }
                if let notice {
                    VStack { Spacer(); Text(notice).font(.footnote.weight(.semibold)).foregroundStyle(.white).padding(.horizontal, 16).padding(.vertical, 11).background(.ultraThinMaterial, in: Capsule()).overlay(Capsule().stroke(.white.opacity(0.16))).padding(.bottom, 18) }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingImport) { importSheet }
            .onChange(of: containerApps.map(\.bundleID)) { _, ids in
                if !ids.contains(selectedBundleID) { selectedBundleID = ids.first ?? "" }
            }
        }
        .tint(blue)
    }

    private var columns: [GridItem] {
        [GridItem(.adaptive(minimum: UIDevice.current.userInterfaceIdiom == .pad ? 330 : 280), spacing: 13)]
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text("Tweaks").font(.system(size: 32, weight: .bold, design: .rounded)).foregroundStyle(.white)
                Text("Tune your contained apps").font(.subheadline).foregroundStyle(.white.opacity(0.62))
            }
            Spacer(minLength: 8)
            Button { showingImport = true } label: {
                Label("Import .dylib", systemImage: "plus")
                    .font(.subheadline.weight(.semibold)).padding(.horizontal, 14).padding(.vertical, 11)
                    .background(.ultraThinMaterial, in: Capsule()).overlay(Capsule().stroke(.white.opacity(0.2)))
            }
            .accessibilityHint("Opens a mock-only dylib import form")
        }
        .padding(.top, 6)
    }

    private var targetCard: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(spacing: 12) {
                Image(systemName: selectedApp?.iconSystemName ?? "shippingbox.fill")
                    .font(.title2.weight(.semibold)).foregroundStyle(blue).frame(width: 48, height: 48)
                    .background(blue.opacity(0.14), in: RoundedRectangle(cornerRadius: 15))
                    .overlay(RoundedRectangle(cornerRadius: 15).stroke(blue.opacity(0.34)))
                VStack(alignment: .leading, spacing: 3) {
                    Text("TARGET APP").font(.system(size: 10, weight: .bold, design: .rounded)).tracking(1.4).foregroundStyle(blue)
                    Text(selectedApp?.name ?? "Select an app").font(.headline.weight(.semibold)).foregroundStyle(.white)
                    if let app = selectedApp { Text(app.bundleID).font(.caption2.monospaced()).foregroundStyle(.white.opacity(0.54)).lineLimit(1) }
                }
                Spacer(minLength: 8)
                Menu {
                    ForEach(containerApps) { app in
                        Button { selectedBundleID = app.bundleID } label: {
                            if selectedBundleID == app.bundleID { Label(app.name, systemImage: "checkmark") } else { Text(app.name) }
                        }
                    }
                } label: {
                    Label("Choose", systemImage: "chevron.up.chevron.down").font(.caption.weight(.semibold))
                        .foregroundStyle(.white).padding(.horizontal, 12).padding(.vertical, 9)
                        .background(.white.opacity(0.1), in: Capsule())
                }
                .accessibilityLabel("Choose contained app")
            }
            Rectangle().fill(.white.opacity(0.1)).frame(height: 1)
            HStack(spacing: 8) {
                Image(systemName: "sparkles").foregroundStyle(blue)
                Text("\(enabledCount) of \(store.tweaks.count) enabled").font(.subheadline.weight(.medium)).foregroundStyle(.white.opacity(0.84))
                Spacer()
                Text("CONTAINER ONLY").font(.system(size: 9, weight: .bold, design: .rounded)).tracking(1).foregroundStyle(blue)
            }
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 21, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 21, style: .continuous).stroke(blue.opacity(0.3)))
    }

    private var libraryHeader: some View {
        HStack(alignment: .lastTextBaseline) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Tweak library").font(.title3.weight(.bold)).foregroundStyle(.white)
                Text("Choose what’s enabled for this app").font(.caption).foregroundStyle(.white.opacity(0.57))
            }
            Spacer()
            Text("MOCK LIBRARY").font(.system(size: 9, weight: .bold, design: .rounded)).tracking(1.15).foregroundStyle(blue.opacity(0.9))
        }
    }

    private func tweakCard(_ tweak: DylibTweak) -> some View {
        let enabled = tweak.targetBundleIDs.contains(selectedBundleID)
        return HStack(alignment: .center, spacing: 13) {
            Image(systemName: "puzzlepiece.extension.fill").font(.title3).foregroundStyle(enabled ? blue : .white.opacity(0.55))
                .frame(width: 44, height: 44).background((enabled ? blue : Color.white).opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
            VStack(alignment: .leading, spacing: 5) {
                Text(tweak.name).font(.headline.weight(.semibold)).foregroundStyle(.white).lineLimit(1)
                Text(tweak.fileName).font(.caption.monospaced()).foregroundStyle(blue.opacity(0.92)).lineLimit(1)
                Text(enabled ? "Enabled for this app" : "Not enabled for this app").font(.caption2).foregroundStyle(.white.opacity(0.52))
            }
            Spacer(minLength: 4)
            Toggle("Enable \(tweak.name)", isOn: Binding(get: { enabled }, set: { _ in store.toggleTweak(tweak, for: selectedBundleID) }))
                .labelsHidden().tint(blue).accessibilityLabel("Enable \(tweak.name) for selected app")
        }
        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient(colors: [blue.opacity(enabled ? 0.19 : 0.09), Color.white.opacity(0.055)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(enabled ? blue.opacity(0.48) : .white.opacity(0.12)))
    }

    private var emptyApps: some View {
        ContentUnavailableView("No contained apps", systemImage: "shippingbox", description: Text("Add a container app to choose where mock tweaks are enabled."))
            .foregroundStyle(.white.opacity(0.8)).padding(18)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }

    private var emptyTweaks: some View {
        ContentUnavailableView("No mock tweaks yet", systemImage: "puzzlepiece.extension", description: Text("Import a .dylib name to add it to this demo library."))
            .foregroundStyle(.white.opacity(0.8)).padding(18)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }

    private var safetyNote: some View {
        Label("Demo only — nothing is loaded, injected, signed, or changed on device.", systemImage: "info.circle.fill")
            .font(.caption).foregroundStyle(.white.opacity(0.58)).fixedSize(horizontal: false, vertical: true)
            .padding(13).frame(maxWidth: .infinity, alignment: .leading)
            .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 14))
    }

    private var importSheet: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 14) {
                    Image(systemName: "doc.badge.plus").font(.title2).foregroundStyle(blue).frame(width: 52, height: 52).background(blue.opacity(0.14), in: RoundedRectangle(cornerRadius: 16))
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Add to mock library").font(.headline)
                        Text("Enter a display name and filename.").font(.subheadline).foregroundStyle(.secondary)
                    }
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text("TWEAK NAME").font(.caption2.bold()).tracking(1).foregroundStyle(.secondary)
                    TextField("e.g. Compact HUD", text: $importName).textInputAutocapitalization(.words)
                        .padding(13).background(.thinMaterial, in: RoundedRectangle(cornerRadius: 13))
                    Text("FILENAME").font(.caption2.bold()).tracking(1).foregroundStyle(.secondary).padding(.top, 4)
                    TextField("Example.dylib", text: $importFileName).textInputAutocapitalization(.never).autocorrectionDisabled()
                        .padding(13).background(.thinMaterial, in: RoundedRectangle(cornerRadius: 13))
                }
                Label("Mock entry only. No file picker or file access is used.", systemImage: "hand.raised.fill")
                    .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(20)
            .frame(maxWidth: 560, alignment: .leading).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Color(red: 0.035, green: 0.04, blue: 0.075).ignoresSafeArea())
            .navigationTitle("Mock Import")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showingImport = false } }
                ToolbarItem(placement: .confirmationAction) { Button("Add") { addMockTweak() }.disabled(importName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .tint(blue)
    }

    private func addMockTweak() {
        let name = importName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        let raw = importFileName.trimmingCharacters(in: .whitespacesAndNewlines)
        var file = raw.isEmpty ? name.replacingOccurrences(of: " ", with: "") + ".dylib" : raw
        if !file.lowercased().hasSuffix(".dylib") { file += ".dylib" }
        store.tweaks.append(DylibTweak(id: UUID(), name: name, fileName: file, targetBundleIDs: []))
        importName = ""; importFileName = ""; showingImport = false
        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) { notice = "Added to mock library" }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { withAnimation { notice = nil } }
    }
}
