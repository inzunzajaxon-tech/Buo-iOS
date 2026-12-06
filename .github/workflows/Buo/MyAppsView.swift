import SwiftUI

struct MyAppsView: View {
    @ObservedObject var store: BuoStore
    @State private var selectedCategory: AppCategory = .all
    @State private var selectedContainerApp: BuoAppItem?
    @State private var expiredAlertApp: BuoAppItem?
    @State private var toastMessage: String?

    var filteredApps: [BuoAppItem] {
        store.apps.filter { app in
            switch selectedCategory {
            case .all:
                return true
            case .blue:
                return app.status == .active && app.installType == .container
            case .green:
                return app.status == .active && app.installType == .homescreen
            case .white:
                return app.status == .deactivated
            case .red:
                return app.status == .expired
            case .games:
                return app.category == "Games"
            case .utilities:
                return app.category == "Utilities"
            }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.06, blue: 0.09).ignoresSafeArea()

                VStack(spacing: 14) {
                    HStack(spacing: 12) {
                        Button {
                            withAnimation(.spring()) {
                                store.refreshAllApps()
                                showToast("All active apps refreshed via Built-in VPN")
                            }
                        } label: {
                            Label("Refresh Manually", systemImage: "arrow.clockwise.circle.fill")
                                .font(.subheadline.bold())
                                .foregroundColor(.black)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(Color(red: 0.18, green: 0.92, blue: 0.48))
                                .clipShape(Capsule())
                                .shadow(color: Color(red: 0.18, green: 0.92, blue: 0.48).opacity(0.45), radius: 8)
                        }

                        Spacer()

                        Menu {
                            ForEach(AppCategory.allCases, id: \.self) { category in
                                Button {
                                    selectedCategory = category
                                } label: {
                                    HStack {
                                        Text(category.rawValue)
                                        if selectedCategory == category {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "line.3.horizontal.decrease.circle.fill")
                                Text(selectedCategory == .all ? "Filter" : selectedCategory.rawValue)
                                    .lineLimit(1)
                            }
                            .font(.subheadline.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(Color.white.opacity(0.1))
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(Color.white.opacity(0.2), lineWidth: 1))
                        }
                    }
                    .padding(.horizontal)

                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(filteredApps) { app in
                                NeonAppCard(app: app)
                                    .onTapGesture {
                                        handleTap(on: app)
                                    }
                                    .contextMenu {
                                        Button {
                                            withAnimation {
                                                store.toggleDeactivate(app)
                                                showToast(app.status == .deactivated ? "Reactivated \(app.name)" : "Deactivated \(app.name)")
                                            }
                                        } label: {
                                            Label(
                                                app.status == .deactivated ? "Reactivate App" : "Deactivate App",
                                                systemImage: app.status == .deactivated ? "bolt.fill" : "moon.zzz.fill"
                                            )
                                        }

                                        Button {
                                            store.resignApp(app)
                                            showToast("Re-signed \(app.name)")
                                        } label: {
                                            Label("Re-sign Now", systemImage: "signature")
                                        }
                                    }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 4)
                        .padding(.bottom, 24)
                    }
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
                            .overlay(Capsule().stroke(Color.cyan.opacity(0.6), lineWidth: 1))
                            .padding(.bottom, 16)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle("My Apps")
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(item: $selectedContainerApp) { app in
                ContainerLaunchSheet(app: app, store: store) { message in
                    showToast(message)
                }
            }
            .alert("App Expired or Revoked", isPresented: Binding(
                get: { expiredAlertApp != nil },
                set: { if !$0 { expiredAlertApp = nil } }
            )) {
                Button("Re-sign & Fix Now") {
                    if let app = expiredAlertApp {
                        store.resignApp(app)
                        showToast("Fixed & re-signed \(app.name)")
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("\(expiredAlertApp?.name ?? "This app") needs a fresh signature before launching.")
            }
        }
    }

    private func handleTap(on app: BuoAppItem) {
        if app.status == .expired {
            expiredAlertApp = app
        } else if app.status == .deactivated {
            showToast("Hold card to Reactivate \(app.name)")
        } else if app.installType == .container {
            selectedContainerApp = app
        } else {
            showToast("Launching \(app.name) natively...")
        }
    }

    private func showToast(_ text: String) {
        withAnimation { toastMessage = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.3) {
            withAnimation {
                if toastMessage == text { toastMessage = nil }
            }
        }
    }
}

struct NeonAppCard: View {
    let app: BuoAppItem

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(app.glowColor.opacity(0.18))
                    .frame(width: 54, height: 54)
                Image(systemName: app.iconSystemName)
                    .font(.title2.bold())
                    .foregroundColor(app.glowColor)
            }

            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text(app.name)
                        .font(.headline.bold())
                        .foregroundColor(.white)
                    Text("v\(app.version)")
                        .font(.caption.monospaced())
                        .foregroundColor(.gray)
                }

                Text(app.statusBadgeText)
                    .font(.caption2.bold())
                    .foregroundColor(app.glowColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(app.glowColor.opacity(0.15))
                    .clipShape(Capsule())
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.subheadline.bold())
                .foregroundColor(app.glowColor.opacity(0.8))
        }
        .padding(14)
        .background(Color(red: 0.09, green: 0.10, blue: 0.14))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(app.glowColor, lineWidth: 1.8)
        )
        .shadow(color: app.glowColor.opacity(0.45), radius: 10, x: 0, y: 0)
    }
}

struct ContainerLaunchSheet: View {
    let app: BuoAppItem
    @ObservedObject var store: BuoStore
    var onLaunch: (String) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var useCompanionContainer = false
    @State private var enableJIT = true
    @State private var newProfileName = ""
var currentApp: BuoAppItem {
store.apps.first(where: { $0.id == app.id }) ?? app
}
var body: some View {
NavigationStack {
ZStack {
Color(red: 0.06, green: 0.07, blue: 0.10).ignoresSafeArea()
ScrollView {
VStack(alignment: .leading, spacing: 18) {
Text("Open in Live App Container Mode?")
.font(.title3.bold())
.foregroundColor(.white)
VStack(alignment: .leading, spacing: 8) {
Text("CONTAINER HOST")
.font(.caption.bold())
.foregroundColor(.gray)
Picker("Container Host", selection: $useCompanionContainer) {
Text("Buo (Primary)").tag(false)
Text("Buo+ (Companion)").tag(true)
}
.pickerStyle(.segmented)
}
VStack(alignment: .leading, spacing: 8) {
Text("DATA CONTAINER PROFILE")
.font(.caption.bold())
.foregroundColor(.gray)
ScrollView(.horizontal, showsIndicators: false) {
HStack {
ForEach(currentApp.dataProfiles, id: .self) { profile in
Button {
store.selectDataProfile(for: currentApp, profile: profile)
} label: {
Text(profile)
.font(.caption.bold())
.foregroundColor(currentApp.activeProfile == profile ? .black : .white)
.padding(.horizontal, 12)
.padding(.vertical, 8)
.background(currentApp.activeProfile == profile ? Color.cyan : Color.white.opacity(0.1))
.clipShape(Capsule())
}
}
}
}
HStack {
TextField("New profile name (e.g. Alt 2)", text: $newProfileName)
.textFieldStyle(.roundedBorder)
Button("Add") {
store.addDataProfile(to: currentApp, profileName: newProfileName)
newProfileName = ""
}
.buttonStyle(.borderedProminent)
}
}
Toggle(isOn: $enableJIT) {
VStack(alignment: .leading, spacing: 2) {
Text("Enable Bidirectional JIT")
.font(.subheadline.bold())
.foregroundColor(.white)
Text(useCompanionContainer ? "Buo will attach JIT to Buo+" : "Buo+ will attach JIT to Buo")
.font(.caption)
.foregroundColor(.gray)
}
}
.tint(.cyan)
.padding()
.background(Color.white.opacity(0.06))
.clipShape(RoundedRectangle(cornerRadius: 12))
Button {
let host = useCompanionContainer ? "Buo+" : "Buo"
let jitText = enableJIT ? " with JIT" : ""
onLaunch("Launching (currentApp.name) ((currentApp.activeProfile)) in (host)(jitText)")
dismiss()
} label: {
Text("Launch in (useCompanionContainer ? "Buo+ Container" : "Buo Container")")
.font(.headline.bold())
.foregroundColor(.black)
.frame(maxWidth: .infinity)
.padding()
.background(Color.cyan)
.clipShape(RoundedRectangle(cornerRadius: 14))
}
Button {
onLaunch("Backing up Buo+ & swapping (currentApp.name) into Native Slot...")
dismiss()
} label: {
Label("Native Stealth Swap (Overwrite Companion Slot)", systemImage: "arrow.triangle.swap")
.font(.subheadline.bold())
.foregroundColor(.orange)
.frame(maxWidth: .infinity)
.padding()
.background(Color.orange.opacity(0.12))
.clipShape(RoundedRectangle(cornerRadius: 14))
}
}
.padding()
}
}
.navigationTitle(currentApp.name)
.navigationBarTitleDisplayMode(.inline)
.toolbar {
ToolbarItem(placement: .cancellationAction) {
Button("Close") { dismiss() }
}
}
}
.presentationDetents([.medium, .large])
}
}
