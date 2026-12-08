import SwiftUI
import Combine

@MainActor
class BuoStore: ObservableObject {
    @Published var apps: [BuoAppItem] = [
        BuoAppItem(
            id: UUID(),
            name: "DolphiniOS",
            bundleID: "me.oatmealdome.DolphiniOS",
            version: "4.0.0",
            iconSystemName: "gamecontroller.fill",
            accentHex: "#26A6FF",
            category: "Games",
            installType: .container,
            status: .active,
            daysRemaining: 6,
            dataProfiles: ["Main Save", "Alt Account"],
            activeProfile: "Main Save",
            enabledTweaks: ["60FPSUnlock.dylib"]
        ),
        BuoAppItem(
            id: UUID(),
            name: "YouTube Plus",
            bundleID: "com.google.ios.youtube.plus",
            version: "19.45.2",
            iconSystemName: "play.rectangle.fill",
            accentHex: "#2EEB7A",
            category: "Utilities",
            installType: .homescreen,
            status: .active,
            daysRemaining: 5,
            dataProfiles: ["Default"],
            activeProfile: "Default",
            enabledTweaks: []
        ),
        BuoAppItem(
            id: UUID(),
            name: "Spotify Eevee",
            bundleID: "com.spotify.client.eevee",
            version: "8.9.80",
            iconSystemName: "music.note",
            accentHex: "#FF3847",
            category: "Utilities",
            installType: .container,
            status: .expired,
            daysRemaining: 0,
            dataProfiles: ["Main"],
            activeProfile: "Main",
            enabledTweaks: []
        ),
        BuoAppItem(
            id: UUID(),
            name: "RetroArch",
            bundleID: "com.libretro.RetroArch",
            version: "1.19.1",
            iconSystemName: "arcade.stick",
            accentHex: "#FFFFFF",
            category: "Games",
            installType: .container,
            status: .deactivated,
            daysRemaining: 7,
            dataProfiles: ["Default"],
            activeProfile: "Default",
            enabledTweaks: []
        )
    ]

    @Published var repos: [AltSourceRepo] = [
        AltSourceRepo(
            id: UUID(),
            name: "Buo Official Hub",
            url: "https://githubusercontent.com",
            appCount: 4
        )
    ]

    @Published var catalogApps: [RepoAppListing] = [
        RepoAppListing(
            name: "DolphiniOS",
            bundleID: "me.oatmealdome.DolphiniOS",
            version: "4.1.0",
            developer: "OatmealDome",
            category: "Games",
            iconSystemName: "gamecontroller.fill",
            description: "GameCube and Wii emulator with JIT & iRAM+ support."
        ),
        RepoAppListing(
            name: "MeloNX",
            bundleID: "com.melonx.emu",
            version: "1.2.0",
            developer: "MeloNX Team",
            category: "Games",
            iconSystemName: "cpu.fill",
            description: "High-performance emulator requiring Increased Memory Limit."
        ),
        RepoAppListing(
            name: "uYouEnhanced",
            bundleID: "com.google.ios.youtube.plus",
            version: "19.47.1",
            developer: "arichornlover",
            category: "Utilities",
            iconSystemName: "play.rectangle.fill",
            description: "Ad-free video client with SponsorBlock and PiP."
        ),
        RepoAppListing(
            name: "a-Shell",
            bundleID: "AsheKube.app.a-Shell",
            version: "1.15.0",
            developer: "Nicolas Holzschuch",
            category: "Utilities",
            iconSystemName: "terminal.fill",
            description: "Local iOS terminal environment for siboot & CLI scripts."
        ),
        RepoAppListing(name: "Geode", bundleID: "com.geode.launcher", version: "1.6.1", developer: "Geode Team", category: "Games", iconSystemName: "puzzlepiece.extension.fill", description: "A community mod loader and extension manager for Geometry Dash."),
        RepoAppListing(name: "Delta", bundleID: "com.rileytestut.Delta", version: "1.6.2", developer: "AltStore Team", category: "Emulators", iconSystemName: "gamecontroller.fill", description: "A multi-system emulator for classic games."),
        RepoAppListing(name: "AngelAuraMC", bundleID: "com.angelaura.minecraft", version: "1.0.0", developer: "AngelAura", category: "Mods", iconSystemName: "sparkles", description: "A customized Minecraft experience from the community."),
        RepoAppListing(name: "RetroArch", bundleID: "com.retroarch.ios", version: "1.19.1", developer: "Libretro", category: "Emulators", iconSystemName: "arcade.stick.console.fill", description: "A multi-system emulation frontend."),
        RepoAppListing(name: "Geode Extension Pack", bundleID: "com.geode.extensions.demo", version: "1.0.0", developer: "Buo Community", category: "Tweaks", iconSystemName: "puzzlepiece.extension.fill", description: "A mock collection of visual tweaks for contained games.")
    ]

    @Published var tweaks: [DylibTweak] = [
        DylibTweak(id: UUID(), name: "60FPS Unlock", fileName: "60FPSUnlock.dylib", targetBundleIDs: ["me.oatmealdome.DolphiniOS"]),
        DylibTweak(id: UUID(), name: "No Ads Overlay", fileName: "NoAds.dylib", targetBundleIDs: []),
        DylibTweak(id: UUID(), name: "Custom HUD", fileName: "CustomHUD.dylib", targetBundleIDs: [])
    ]

    // VPN State
    @Published var isVPNConnected: Bool = true
    @Published var autoConnectVPN: Bool = true

    // Settings & iRAM+ State
    @Published var appleIDEmail: String = "demo@example.invalid"
    @Published var isSignedIn: Bool = true
    @Published var autoRefreshDays: Int = 5
    @Published var hasPairingFile: Bool = true
    @Published var selectedIRAMAppBundleID: String = "com.jxdev.buo"
    @Published var increasedMemoryEnabled: Bool = true
    @Published var extendedVirtualAddressingEnabled: Bool = true

    // Slot Counter (Buo + Buo+ take 2 slots, leaving 1 free Green slot)
    var activeHomeScreenSlotsUsed: Int {
        apps.filter { $0.installType == .homescreen && $0.status == .active }.count
    }

    var availableUpdates: [(installed: BuoAppItem, latest: RepoAppListing)] {
        apps.compactMap { installed in
            if let match = catalogApps.first(where: { $0.bundleID == installed.bundleID && $0.version != installed.version }) {
                return (installed, match)
            }
            return nil
        }
    }

    func refreshAllApps() {
        if autoConnectVPN && !isVPNConnected {
            isVPNConnected = true
        }
        for index in apps.indices {
            if apps[index].status != .deactivated {
                apps[index].status = .active
                apps[index].daysRemaining = 7
            }
        }
    }

    func resignApp(_ app: BuoAppItem) {
        if autoConnectVPN && !isVPNConnected {
            isVPNConnected = true
        }
        if let idx = apps.firstIndex(where: { $0.id == app.id }) {
            apps[idx].status = .active
            apps[idx].daysRemaining = 7
        }
    }

    func toggleDeactivate(_ app: BuoAppItem) {
        if let idx = apps.firstIndex(where: { $0.id == app.id }) {
            if apps[idx].status == .deactivated {
                apps[idx].status = .active
                apps[idx].daysRemaining = 7
            } else {
                apps[idx].status = .deactivated
            }
        }
    }

    func addDataProfile(to app: BuoAppItem, profileName: String) {
        guard !profileName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        if let idx = apps.firstIndex(where: { $0.id == app.id }) {
            apps[idx].dataProfiles.append(profileName)
            apps[idx].activeProfile = profileName
        }
    }

    func selectDataProfile(for app: BuoAppItem, profile: String) {
        if let idx = apps.firstIndex(where: { $0.id == app.id }) {
            apps[idx].activeProfile = profile
        }
    }

    func installFromCatalog(_ listing: RepoAppListing, as type: AppInstallType) {
        if autoConnectVPN && !isVPNConnected {
            isVPNConnected = true
        }
        let newApp = BuoAppItem(
            id: UUID(),
            name: listing.name,
            bundleID: listing.bundleID,
            version: listing.version,
            iconSystemName: listing.iconSystemName,
            accentHex: type == .container ? "#26A6FF" : "#2EEB7A",
            category: listing.category,
            installType: type,
            status: .active,
            daysRemaining: 7,
            dataProfiles: ["Main"],
            activeProfile: "Main",
            enabledTweaks: []
        )
        if let existingIdx = apps.firstIndex(where: { $0.bundleID == listing.bundleID }) {
            apps[existingIdx].version = listing.version
            apps[existingIdx].status = .active
            apps[existingIdx].daysRemaining = 7
        } else {
            apps.append(newApp)
        }
    }

    func toggleTweak(_ tweak: DylibTweak, for bundleID: String) {
        guard let tIdx = tweaks.firstIndex(where: { $0.id == tweak.id }) else { return }
        if tweaks[tIdx].targetBundleIDs.contains(bundleID) {
            tweaks[tIdx].targetBundleIDs.removeAll { $0 == bundleID }
        } else {
            tweaks[tIdx].targetBundleIDs.append(bundleID)
        }
    }
}
