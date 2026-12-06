import SwiftUI
@main
struct BuoCompanionApp: App {
@State private var statusText = "Ready for Bidirectional JIT & Secondary Container"
var body: some Scene {
WindowGroup {
ZStack {
Color(red: 0.05, green: 0.06, blue: 0.09).ignoresSafeArea()
VStack(spacing: 22) {
Text("Buo+ Companion")
.font(.largeTitle.bold())
.foregroundColor(.cyan)
Text(statusText)
.font(.subheadline)
.foregroundColor(.gray)
.multilineTextAlignment(.center)
.padding(.horizontal)
Button {
statusText = "Attaching JIT to Buo via Shared App Group..."
} label: {
Label("Enable JIT for Buo", systemImage: "bolt.fill")
.font(.headline.bold())
.foregroundColor(.black)
.frame(maxWidth: .infinity)
.padding()
.background(Color.cyan)
.clipShape(RoundedRectangle(cornerRadius: 14))
}
Button {
statusText = "Launching Secondary Container (Ask Buo for JIT)..."
} label: {
Label("Launch Secondary Container", systemImage: "square.stack.3d.up.fill")
.font(.headline.bold())
.foregroundColor(.white)
.frame(maxWidth: .infinity)
.padding()
.background(Color.white.opacity(0.12))
.clipShape(RoundedRectangle(cornerRadius: 14))
}

Button {
statusText = "Re-signing & Restoring Buo via Built-in VPN..."
} label: {
Label("Rescue / Reinstall Buo", systemImage: "wrench.and.screwdriver.fill")
.font(.subheadline.bold())
.foregroundColor(.orange)
.frame(maxWidth: .infinity)
.padding()
.background(Color.orange.opacity(0.15))
.clipShape(RoundedRectangle(cornerRadius: 14))
}
}
.padding()
}
.preferredColorScheme(.dark)
.onOpenURL { url in
statusText = "Received handoff: (url.absoluteString)"
}
}
}
}
