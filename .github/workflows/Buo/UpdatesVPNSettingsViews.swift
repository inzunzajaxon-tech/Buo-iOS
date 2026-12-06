import SwiftUI

struct UpdatesView: View {
    @ObservedObject var store: BuoStore
    @State private var toastMessage: String?

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.06, blue: 0.09).ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        if store.availableUpdates.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "checkmark.seal.fill")
                                    .font(.largeTitle)
                                    .foregroundColor(.green)
                                Text("All Apps Are Up to Date")
                                    .font(.headline)
                                    .foregroundColor(.white)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 60)
                        } else {
                            ForEach(store.availableUpdates, id: \.installed.id) { pair in
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(pair.installed.name)
                                            .font(.headline.bold())
                                            .foregroundColor(.white)
                                        Text("v\(pair.installed.version) → v\(pair.latest.version)")
                                            .font(.caption.monospaced())
                                            .foregroundColor(.cyan)
                                    }
                                    Spacer()
                                    Button("Update") {
                                        store.installFromCatalog(pair.latest, as: pair.installed.installType)
                                        toastMessage = "Updated \(pair.installed.name) (Data preserved)"
                                    }
                                    .font(.subheadline.bold())
                                    .foregroundColor(.black)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(Color.cyan)
                                    .clipShape(Capsule())
                                }
                                .padding()
                                .background(Color(red: 0.09, green: 0.10, blue: 0.14))
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Updates")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

struct VPNView: View {
    @ObservedObject var store: BuoStore

    var glowColor: Color {
        store.isVPNConnected ? Color(red: 0.18, green: 0.92, blue: 0.48) : Color(red: 1.0, green: 0.22, blue: 0.28)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.06, blue: 0.09).ignoresSafeArea()

                VStack(spacing: 24) {
                    Button {
                        withAnimation(.spring()) {
                            store.isVPNConnected.toggle()
                        }
                    } label: {
                        VStack(spacing: 12) {
                            Image(systemName: "power")
                                .font(.system(size: 46, weight: .bold))
                                .foregroundColor(glowColor)
                            Text(store.isVPNConnected ? "VPN CONNECTED" : "VPN DISCONNECTED")
                                .font(.caption.bold())
                                .foregroundColor(glowColor)
                        }
                        .frame(width: 190, height: 190)
                        .background(Color(red: 0.09, green: 0.10, blue: 0.14))
                        .clipShape(Circle())
                        .overlay(Circle().stroke(glowColor, lineWidth: 3))
                        .shadow(color: glowColor.opacity(0.55), radius: 18)
                    }
                    .padding(.top, 20)

                    VStack(spacing: 12) {
                        HStack {
                            Text("Loopback IP")
                                .foregroundColor(.gray)
                            Spacer()
                            Text(store.isVPNConnected ? "10.7.0.1 (Active)" : "Offline")
                                .font(.subheadline.monospaced())
                                .foregroundColor(.white)
                        }
                        Divider().background(Color.white.opacity(0.15))
                        HStack {
                            Text("installd Bridge")
                                .foregroundColor(.gray)
                            Spacer()
                            Text(store.isVPNConnected ? "Ready" : "Waiting for VPN")
                                .font(.subheadline.bold())
                                .foregroundColor(glowColor)
                        }
                    }
                    .padding()
                    .background(Color(red: 0.09, green: 0.10, blue: 0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)

                    Toggle("Auto-Connect on Install & Refresh", isOn: $store.autoConnectVPN)
                        .tint(.cyan)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color(red: 0.09, green: 0.10, blue: 0.14))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal)

                    Spacer()
                }
            }
            .navigationTitle("VPN")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

struct SettingsView: View {
    @ObservedObject var store: BuoStore
    @State private var iramToast: String?

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.06, blue: 0.09).ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Apple ID Section
                        VStack(alignment: .leading, spacing: 10) {
                            Text("APPLE ACCOUNT")
                                .font(.caption.bold())
                                .foregroundColor(.gray)
                            HStack {
                                Image(systemName: "person.crop.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.cyan)
                                VStack(alignment: .leading) {
                                    Text(store.isSignedIn ? store.appleIDEmail : "Not Signed In")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    Text("Free Developer Cert • \(1 - store.activeHomeScreenSlotsUsed) Green Slot Open")
                                        .font(.caption)
                                        .foregroundColor(.green)
                                }
                                Spacer()
                            }
                            .padding()
                            .background(Color(red: 0.09, green: 0.10, blue: 0.14))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }

                        // iRAM+ Memory Boost (Right below Apple ID)
                        VStack(alignment: .leading, spacing: 12) {
                            Text("iRAM+ MEMORY BOOST")
                                .font(.caption.bold())
                                .foregroundColor(.cyan)

                            VStack(spacing: 12) {
                                Picker("Target App", selection: $store.selectedIRAMAppBundleID) {
                                    Text("Buo (All Blue Containers)").tag("com.jxdev.buo")
                                    Text("Buo+ (Companion)").tag("com.jxdev.buo.companion")
                                    ForEach(store.apps) { app in
                                        Text(app.name).tag(app.bundleID)
                                    }
                                }
                                .pickerStyle(.menu)
                                .frame(maxWidth: .infinity, alignment: .leading)

                                Toggle("Increased Memory Limit", isOn: $store.increasedMemoryEnabled)
                                    .tint(.cyan)
                                    .foregroundColor(.white)

                                Toggle("Extended Virtual Addressing", isOn: $store.extendedVirtualAddressingEnabled)
                                    .tint(.cyan)
                                    .foregroundColor(.white)

                                Button {
                                    iramToast = "Applied iRAM+ entitlements & re-signed!"
                                } label: {
                                    Text("Apply & Re-sign")
                                        .font(.subheadline.bold())
                                        .foregroundColor(.black)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(Color.cyan)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                }

if let msg = iramToast {
Text(msg)
.font(.caption.bold())
.foregroundColor(.green)
}
}
.padding()
.background(Color(red: 0.09, green: 0.10, blue: 0.14))
.clipShape(RoundedRectangle(cornerRadius: 16))
.overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.cyan.opacity(0.4), lineWidth: 1))
}
// Auto-Refresh Schedule
VStack(alignment: .leading, spacing: 10) {
Text("AUTO-REFRESH SCHEDULE")
.font(.caption.bold())
.foregroundColor(.gray)
Stepper(value: $store.autoRefreshDays, in: 1...6) {
Text("Refresh every (store.autoRefreshDays) days")
.foregroundColor(.white)
}
.padding()
.background(Color(red: 0.09, green: 0.10, blue: 0.14))
.clipShape(RoundedRectangle(cornerRadius: 16))
}
// Pairing File Setup
VStack(alignment: .leading, spacing: 10) {
Text("PAIRING FILE")
.font(.caption.bold())
.foregroundColor(.gray)
HStack {
Image(systemName: store.hasPairingFile ? "checkmark.shield.fill" : "exclamationmark.triangle.fill")
.foregroundColor(store.hasPairingFile ? .green : .red)
Text(store.hasPairingFile ? "Pairing File Active (siboot synced)" : "Missing Pairing File")
.foregroundColor(.white)
Spacer()
Button("Import") {
store.hasPairingFile = true
}
.buttonStyle(.bordered)
}
.padding()
.background(Color(red: 0.09, green: 0.10, blue: 0.14))
.clipShape(RoundedRectangle(cornerRadius: 16))
}
}
.padding()
}
}
.navigationTitle("Settings")
.toolbarColorScheme(.dark, for: .navigationBar)
}
}
}
