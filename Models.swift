import SwiftUI

enum AppInstallType: String, Codable, CaseIterable {
    case container = "Container"
    case homescreen = "Home Screen"
}

enum AppStatus: String, Codable {
    case active = "Active"
    case deactivated = "Deactivated"
    case expired = "Expired"
}

enum AppCategory: String, Codable, CaseIterable {
    case all = "All"
    case blue = "Blue (Container)"
    case green = "Green (Home Screen)"
    case white = "White (Deactivated)"
    case red = "Red (Expired)"
    case games = "Games"
    case mods = "Mods"
    case emulators = "Emulators"
    case utilities = "Utilities"
}

struct BuoAppItem: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var bundleID: String
    var version: String
    var iconSystemName: String
    var accentHex: String
    var category: String
    var installType: AppInstallType
    var status: AppStatus
    var daysRemaining: Int
    var dataProfiles: [String]
    var activeProfile: String
    var enabledTweaks: [String]

    var glowColor: Color {
        if status == .expired {
            return Color(red: 1.0, green: 0.22, blue: 0.28) // Neon Red
        }
        if status == .deactivated {
            return Color.white // Crisp White
        }
        switch installType {
        case .container:
            return Color(red: 0.15, green: 0.65, blue: 1.0) // Neon Blue
        case .homescreen:
            return Color(red: 0.18, green: 0.92, blue: 0.48) // Neon Green
        }
    }

    var statusBadgeText: String {
        if status == .expired { return "EXPIRED • TAP TO FIX" }
        if status == .deactivated { return "DEACTIVATED" }
        switch installType {
        case .container: return "CONTAINER • \(activeProfile.uppercased())"
        case .homescreen: return "HOME SCREEN • \(daysRemaining)D LEFT"
        }
    }
}

struct AltSourceRepo: Identifiable, Codable {
    let id: UUID
    var name: String
    var url: String
    var appCount: Int
}

struct RepoAppListing: Identifiable {
    let id = UUID()
    let name: String
    let bundleID: String
    let version: String
    let developer: String
    let category: String
    let iconSystemName: String
    let description: String
}

struct DylibTweak: Identifiable, Codable {
    let id: UUID
    var name: String
    var fileName: String
    var targetBundleIDs: [String]
}
