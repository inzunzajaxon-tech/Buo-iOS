import SwiftUI

@main
struct BuoCompanionApp: App {
    @State private var statusText = "UI prototype • no system actions are performed"

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                ZStack {
                    Color(red: 0.035, green: 0.04, blue: 0.06).ignoresSafeArea()
                    VStack(spacing: 22) {
                        Image(systemName: "bolt.horizontal.circle.fill")
                            .font(.system(size: 58))
                            .foregroundStyle(.cyan)
                            .shadow(color: .cyan.opacity(0.6), radius: 18)
                        Text("Buo+").font(.largeTitle.bold()).foregroundStyle(.white)
                        Text(statusText).font(.subheadline).foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                        companionButton("Enable JIT for Buo", icon: "bolt.fill", color: .cyan) {
                            statusText = "Demo only — JIT is not enabled."
                        }
                        companionButton("Launch Secondary Container", icon: "square.stack.3d.up.fill", color: .blue) {
                            statusText = "Demo only — no container was launched."
                        }
                        companionButton("Restore Buo+ Slot", icon: "arrow.uturn.backward", color: .orange) {
                            statusText = "Demo only — no app was swapped or restored."
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(24)
                }
                .navigationTitle("Companion")
            }
            .preferredColorScheme(.dark)
        }
    }

    private func companionButton(_ title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(16)
                .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(color.opacity(0.5), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}
