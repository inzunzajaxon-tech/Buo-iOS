import SwiftUI
@main
struct BuoApp: App {
@StateObject private var store = BuoStore()
init() {
UIApplication.shared.shortcutItems = [
UIApplicationShortcutItem(
type: "com.jxdev.buo.restoreCompanion",
localizedTitle: "Restore Companion Mode",
localizedSubtitle: "Back up swapped app & restore Buo+",
icon: UIApplicationShortcutIcon(systemImageName: "arrow.triangle.2.circlepath")
)
]
}
