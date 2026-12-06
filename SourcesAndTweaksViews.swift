import SwiftUI

struct SourcesView: View {
    @ObservedObject var store: BuoStore
    @State private var searchText = ""
    @State private var newRepoURL = ""
    @State private var showAddRepo = false
    @State private var selectedListing: RepoAppListing?
    @State private var toastMessage: String?

    var filteredCatalog: [RepoAppListing] {
        if searchText.isEmpty { return store.catalogApps }
        return store.catalogApps.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.developer.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.06, blue: 0.09).ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("ACTIVE REPOS (\(store.repos.count))")
                                .font(.caption.bold())
                                .foregroundColor(.gray)
                            Spacer()
                            Button {
                                showAddRepo.toggle()
                            } label: {
                                Label("Add Source", systemImage: "plus.circle.fill")
                                    .font(.caption.bold())
                                    .foregroundColor(.cyan)
                            }
                        }

                        if showAddRepo {
                            HStack {
                                TextField("Paste AltSource JSON URL...", text: $newRepoURL)
                                    .textFieldStyle(.roundedBorder)
                                    .autocapitalization(.none)
                                Button("Add") {
                                    guard !newRepoURL.isEmpty else { return }
                                    store.repos.append(AltSourceRepo(id: UUID(), name: "Custom Repo", url: newRepoURL, appCount: 1))
                                    newRepoURL = ""
                                    showAddRepo = false
                                    showToast("Added AltSource repo")
                                }
                                .buttonStyle(.borderedProminent)
                            }
                        }

                        ForEach(filteredCatalog) { item in
                            HStack(spacing: 14) {
                                Image(systemName: item.iconSystemName)
                                    .font(.title2)
                                    .foregroundColor(.cyan)
                                    .frame(width: 48, height: 48)
                                    .background(Color.cyan.opacity(0.15))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.name)
                                        .font(.headline.bold())
                                        .foregroundColor(.white)
                                    Text("\(item.developer) • v\(item.version)")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                    Text(item.description)
                                        .font(.caption2)
                                        .foregroundColor(.white.opacity(0.75))
                                        .lineLimit(2)
                                }

                                Spacer()

                                Button("Get") {
                                    selectedListing = item
                                }
                                .font(.subheadline.bold())
                                .foregroundColor(.black)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 7)
                                .background(Color.cyan)
                                .clipShape(Capsule())
                            }
                            .padding(14)
                            .background(Color(red: 0.09, green: 0.10, blue: 0.14))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.cyan.opacity(0.35), lineWidth: 1))
                        }
                    }
                    .padding()
                }

                if let toast = toastMessage {
                    VStack {
                        Spacer()
                        Text(toast)
                            .font(.footnote.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(Color.black.opacity(0.85))
                            .clipShape(Capsule())
                            .padding(.bottom, 16)
                    }
                }
            }
            .navigationTitle("Sources")
            .searchable(text: $searchText, prompt: "Search all sources...")
            .toolbarColorScheme(.dark, for: .navigationBar)
            .confirmationDialog(
                "How do you want to install \(selectedListing?.name ?? "this app")?",
                isPresented: Binding(get: { selectedListing != nil }, set: { if !$0 { selectedListing = nil } }),
                titleVisibility: .visible
            ) {
                Button("Blue Glow — LiveContainer (Unlimited)") {
                    if let item = selectedListing {
                        store.installFromCatalog(item, as: .container)
                        showToast("Installed \(item.name) in Container Mode")
                    }
                }
                Button("Green Glow — Home Screen (\(1 - store.activeHomeScreenSlotsUsed) slot left)") {
                    if let item = selectedListing {
                        if store.activeHomeScreenSlotsUsed >= 1 {
                            store.installFromCatalog(item, as: .container)
                            showToast("Slots full — routed \(item.name) to Blue Container!")
                        } else {
                            store.installFromCatalog(item, as: .homescreen)
                            showToast("Installed \(item.name) to Home Screen")
                        }
                    }
                }
                Button("Native Stealth Swap (Overwrite Buo+ Slot)") {
                    if let item = selectedListing {
                        showToast("Swapping \(item.name) into Native Companion Slot...")
                    }
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private func showToast(_ text: String) {
        toastMessage = text
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.3) {
            if toastMessage == text { toastMessage = nil }
        }
    }
}

struct TweaksView: View {
    @ObservedObject var store: BuoStore
    @State private var selectedBundleID: String = "me.oatmealdome.DolphiniOS"

    var containerApps: [BuoAppItem] {
        store.apps.filter { $0.installType == .container }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.06, blue: 0.09).ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        Text("TARGET BLUE CONTAINER APP")
                            .font(.caption.bold())
                            .foregroundColor(.gray)

                        Picker("Target App", selection: $selectedBundleID) {
                            ForEach(containerApps) { app in
                                Text(app.name).tag(app.bundleID)
                            }
                        }
                        .pickerStyle(.menu)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(red: 0.09, green: 0.10, blue: 0.14))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.cyan.opacity(0.5), lineWidth: 1))

                        Text("AVAILABLE .DYLIB TWEAKS")
                            .font(.caption.bold())
                            .foregroundColor(.gray)

                        ForEach(store.tweaks) { tweak in
                            let isEnabled = tweak.targetBundleIDs.contains(selectedBundleID)
                            Toggle(isOn: Binding(
                                get: { isEnabled },
                                set: { _ in store.toggleTweak(tweak, for: selectedBundleID) }
                            )) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(tweak.name)
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    Text(tweak.fileName)
                                        .font(.caption.monospaced())
                                        .foregroundColor(.cyan)
                                }
                            }
                            .tint(.cyan)
                            .padding()
                            .background(Color(red: 0.09, green: 0.10, blue: 0.14))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Tweaks")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}
