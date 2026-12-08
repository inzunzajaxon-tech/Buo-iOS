import SwiftUI

struct UpdatesView: View {
    @ObservedObject var store: BuoStore
    @State private var automaticChecks = true
    @State private var updateAlerts = false
    @State private var lastAction: String?

    private let ink = Color(red: 0.05, green: 0.06, blue: 0.09)
    private let panel = Color(red: 0.09, green: 0.10, blue: 0.14)

    var body: some View {
        NavigationStack {
            ZStack {
                ink.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        HStack(alignment: .center) {
                            VStack(alignment: .leading, spacing: 5) {
                                Text("WHAT’S NEW").font(.caption.weight(.bold)).tracking(1.6).foregroundStyle(.cyan)
                                Text("Updates & News").font(.largeTitle.bold()).foregroundStyle(.white)
                                Text("Fresh releases from your sources.").font(.subheadline).foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 8)
                            Image(systemName: "arrow.down.circle.fill").font(.system(size: 38)).foregroundStyle(.cyan)
                        }
                        settingsCard {
                            HStack {
                                Label("Automatic checks", systemImage: "arrow.clockwise")
                                    .font(.headline).foregroundStyle(.white)
                                Spacer()
                                Toggle("Automatic checks", isOn: $automaticChecks).labelsHidden().tint(.cyan)
                            }
                            Divider().overlay(.white.opacity(0.12))
                            HStack(alignment: .center) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Update notifications").font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                                    Text("Visual preference only — no alerts are scheduled.").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer(minLength: 8)
                                Toggle("Update notifications", isOn: $updateAlerts).labelsHidden().tint(.cyan)
                            }
                            if automaticChecks {
                                Label("Checks happen automatically in this demo", systemImage: "checkmark.circle.fill")
                                    .font(.caption).foregroundStyle(.green)
                            }
                        }
                        HStack {
                            Text("AVAILABLE UPDATES").font(.caption.weight(.bold)).tracking(1.3).foregroundStyle(.secondary)
                            Spacer()
                            Button { lastAction = "Sample updates refreshed." } label: {
                                Label("Check", systemImage: "arrow.clockwise").font(.caption.weight(.semibold))
                            }.tint(.cyan)
                        }
                        if store.availableUpdates.isEmpty {
                            settingsCard {
                                Label("You’re all caught up", systemImage: "checkmark.seal.fill")
                                    .font(.headline).foregroundStyle(.green)
                                Text("New versions from your sources will appear here.").font(.subheadline).foregroundStyle(.secondary)
                            }
                        } else {
                            ForEach(store.availableUpdates, id: \.installed.id) { pair in
                                settingsCard {
                                    HStack(spacing: 14) {
                                        Image(systemName: pair.latest.iconSystemName)
                                            .font(.title2).foregroundStyle(.cyan).frame(width: 48, height: 48)
                                            .background(.cyan.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
                                        VStack(alignment: .leading, spacing: 5) {
                                            Text(pair.installed.name).font(.headline).foregroundStyle(.white)
                                            Text("v\(pair.installed.version)  →  v\(pair.latest.version)")
                                                .font(.caption.monospaced()).foregroundStyle(.cyan)
                                            Text(pair.latest.developer).font(.caption).foregroundStyle(.secondary)
                                        }
                                        Spacer(minLength: 4)
                                        Button("Update") {
                                            store.installFromCatalog(pair.latest, as: pair.installed.installType)
                                            lastAction = "\(pair.installed.name) updated in sample data."
                                        }
                                        .font(.caption.weight(.bold)).foregroundStyle(ink)
                                        .padding(.horizontal, 13).padding(.vertical, 9)
                                        .background(.cyan, in: Capsule())
                                    }
                                    Text(pair.latest.description).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                        VStack(alignment: .leading, spacing: 12) {
                            Text("FROM YOUR SOURCES").font(.caption.weight(.bold)).tracking(1.3).foregroundStyle(.secondary)
                            newsRow("Buo Official Hub", detail: "Source is up to date", symbol: "building.2.crop.circle", tint: .cyan)
                            newsRow("Community highlights", detail: "Discover the latest additions", symbol: "sparkles", tint: .orange)
                        }
                        if let lastAction {
                            Text(lastAction).font(.caption).foregroundStyle(.green).accessibilityLiveRegion(.polite)
                        }
                        Text("Prototype UI • checking and notifications are not connected to background services.")
                            .font(.caption2).foregroundStyle(.tertiary).frame(maxWidth: .infinity, alignment: .center)
                    }
                    .frame(maxWidth: 760, alignment: .leading).padding(.horizontal, 20).padding(.vertical, 24)
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("Updates")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private func settingsCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14, content: content)
            .padding(16).frame(maxWidth: .infinity, alignment: .leading)
            .background(panel, in: RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.06), lineWidth: 1))
    }

    private func newsRow(_ title: String, detail: String, symbol: String, tint: Color) -> some View {
        HStack(spacing: 13) {
            Image(systemName: symbol).font(.title3).foregroundStyle(tint).frame(width: 42, height: 42)
                .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 13))
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                Text(detail).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.tertiary)
        }
        .padding(14).background(panel, in: RoundedRectangle(cornerRadius: 17))
    }
}

struct VPNView: View {
    @ObservedObject var store: BuoStore
    @State private var pulse = false

    private var activeColor: Color { store.isVPNConnected ? Color(red: 0.35, green: 1, blue: 0.56) : Color(red: 1, green: 0.20, blue: 0.24) }
    private let ink = Color(red: 0.035, green: 0.04, blue: 0.06)

    var body: some View {
        NavigationStack {
            ZStack {
                ink.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 0) {
                        Text("PRIVATE CONNECTION")
                            .font(.caption.weight(.bold)).tracking(2).foregroundStyle(.secondary).padding(.top, 14)
                        GeometryReader { proxy in
                            let side = min(proxy.size.width * 0.48, 300)
                            ZStack {
                                VPNBranchLines().stroke(activeColor.opacity(store.isVPNConnected ? 0.65 : 0.22),
                                                       style: StrokeStyle(lineWidth: 5, lineCap: .square, lineJoin: .miter))
                                Button {
                                    withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
                                        store.isVPNConnected.toggle()
                                    }
                                } label: {
                                    VStack(spacing: 11) {
                                        Image(systemName: "power").font(.system(size: 44, weight: .medium))
                                        Text(store.isVPNConnected ? "CONNECTED" : "STANDBY")
                                            .font(.caption.weight(.heavy)).tracking(1.4)
                                        Text("TAP TO \(store.isVPNConnected ? "DISCONNECT" : "CONNECT")")
                                            .font(.system(size: 9, weight: .bold)).tracking(1.1).opacity(0.72)
                                    }
                                    .foregroundStyle(activeColor)
                                    .frame(width: side, height: side)
                                    .background(Color(red: 0.11, green: 0.035, blue: 0.045), in: Circle())
                                    .overlay(Circle().stroke(activeColor.opacity(store.isVPNConnected ? 0.88 : 0.45), lineWidth: 2))
                                    .shadow(color: activeColor.opacity(store.isVPNConnected ? (pulse ? 0.7 : 0.28) : 0.1), radius: pulse ? 36 : 16)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(store.isVPNConnected ? "Disconnect simulated VPN" : "Connect simulated VPN")
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .animation(.easeInOut(duration: 1.25).repeatForever(autoreverses: true), value: pulse)
                        }
                        .frame(height: 340)
                        .onAppear { pulse = store.isVPNConnected }
                        .onChange(of: store.isVPNConnected) { _, connected in pulse = connected }
                        Text(store.isVPNConnected ? "Your demo route is active" : "Your demo route is paused")
                            .font(.subheadline.weight(.medium)).foregroundStyle(store.isVPNConnected ? activeColor : .secondary)
                            .padding(.top, 4).padding(.bottom, 22)
                        VStack(spacing: 0) {
                            vpnInfoRow("Connection", value: store.isVPNConnected ? "Simulated" : "Disconnected", icon: "point.3.connected.trianglepath.dotted")
                            Divider().overlay(.white.opacity(0.1)).padding(.leading, 48)
                            vpnInfoRow("Demo address", value: store.isVPNConnected ? "10.7.0.1" : "—", icon: "network")
                            Divider().overlay(.white.opacity(0.1)).padding(.leading, 48)
                            HStack(spacing: 12) {
                                Image(systemName: "arrow.triangle.2.circlepath").foregroundStyle(.cyan).frame(width: 30)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("Auto-connect").font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                                    Text("Preference only — no network tunnel").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Toggle("Auto-connect preference", isOn: $store.autoConnectVPN).labelsHidden().tint(.cyan)
                            }.padding(.vertical, 15)
                        }
                        .padding(.horizontal, 16).background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 20))
                        .frame(maxWidth: 620).padding(.horizontal, 20)
                        Text("UI simulation only • no VPN profile or traffic routing is created.")
                            .font(.caption2).foregroundStyle(.tertiary).multilineTextAlignment(.center)
                            .padding(.horizontal, 20).padding(.top, 17).padding(.bottom, 24)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("VPN")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private func vpnInfoRow(_ title: String, value: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundStyle(.cyan).frame(width: 30)
            Text(title).font(.subheadline).foregroundStyle(.secondary)
            Spacer()
            Text(value).font(.subheadline.monospaced().weight(.semibold)).foregroundStyle(.white)
        }.padding(.vertical, 15)
    }
}

private struct VPNBranchLines: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width * 0.24, 150)
        var path = Path()
        // Distinct quadrants and staggered elbows keep branches orthogonal and non-crossing.
        let routes: [(CGPoint, CGPoint, CGPoint)] = [
            (CGPoint(x: center.x - radius * 0.72, y: center.y - radius * 0.72), CGPoint(x: rect.minX + 12, y: center.y - radius * 0.72), CGPoint(x: rect.minX + 12, y: rect.minY + 22)),
            (CGPoint(x: center.x + radius * 0.72, y: center.y - radius * 0.72), CGPoint(x: rect.maxX - 12, y: center.y - radius * 0.72), CGPoint(x: rect.maxX - 12, y: rect.minY + 22)),
            (CGPoint(x: center.x - radius * 0.72, y: center.y + radius * 0.72), CGPoint(x: rect.minX + 12, y: center.y + radius * 0.72), CGPoint(x: rect.minX + 12, y: rect.maxY - 22)),
            (CGPoint(x: center.x + radius * 0.72, y: center.y + radius * 0.72), CGPoint(x: rect.maxX - 12, y: center.y + radius * 0.72), CGPoint(x: rect.maxX - 12, y: rect.maxY - 22))
        ]
        for (start, elbow, edge) in routes {
            path.move(to: start)
            path.addLine(to: elbow)
            path.addLine(to: edge)
        }
        return path
    }
}

struct SettingsView: View {
    @ObservedObject var store: BuoStore
    @State private var selected = 0
    @State private var jit = false
    @State private var buoPlus = false
    @State private var anisetteURL = "https://anisette.example"
    @State private var status: String?
    @State private var showMockSheet = false
    private let blue = Color(red: 0.2, green: 0.65, blue: 1)
    private let red = Color(red: 1, green: 0.19, blue: 0.28)
    private let titles = ["Apple Account", "Anisette Server", "Increased Memory", "JIT", "Buo+", "Auto Refresh", "Advanced Settings"]
    private let icons = ["person.crop.circle", "server.rack", "memorychip", "bolt.fill", "arrow.triangle.2.circlepath", "clock.arrow.circlepath", "slider.horizontal.3"]

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                let wide = geo.size.width >= 720
                ZStack {
                    Color(red: 0.025, green: 0.03, blue: 0.045).ignoresSafeArea()
                    VStack(alignment: .leading, spacing: 18) {
                        header
                        if wide {
                            HStack(alignment: .top, spacing: 18) {
                                menu.frame(width: min(geo.size.width * 0.32, 300))
                                detail.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                            }
                        } else {
                            menu
                            detail.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        }
                    }.padding(.horizontal, wide ? 26 : 18).padding(.vertical, 18)
                }
            }
            .navigationTitle("Settings").navigationBarTitleDisplayMode(.inline).toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(isPresented: $showMockSheet) { mockSheet.presentationDetents([.medium]).preferredColorScheme(.dark) }
        }
    }
    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text("PREFERENCES").font(.caption.weight(.heavy)).tracking(1.8).foregroundStyle(red)
                Text("Settings").font(.largeTitle.bold()).foregroundStyle(.white)
                Text("Tune your Buo experience.").font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "gearshape.2.fill").font(.system(size: 30)).foregroundStyle(blue)
                .padding(15).background(blue.opacity(0.12), in: RoundedRectangle(cornerRadius: 18))
        }
    }
    private var menu: some View {
        VStack(spacing: 7) {
            ForEach(titles.indices, id: \.self) { i in
                Button { withAnimation(.easeInOut(duration: 0.18)) { selected = i } } label: {
                    HStack(spacing: 12) {
                        Image(systemName: icons[i]).frame(width: 23).foregroundStyle(selected == i ? blue : .secondary)
                        Text(titles[i]).font(.subheadline.weight(selected == i ? .semibold : .medium)).foregroundStyle(.white)
                        Spacer(minLength: 2)
                        if selected == i { Image(systemName: "chevron.right").font(.caption2.bold()).foregroundStyle(blue) }
                    }.padding(.horizontal, 14).padding(.vertical, 12)
                        .background(selected == i ? blue.opacity(0.14) : Color.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(selected == i ? blue.opacity(0.35) : .white.opacity(0.05), lineWidth: 1))
                }.buttonStyle(.plain)
            }
        }.padding(10).background(.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 20))
    }
    private var detail: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 12) {
                    Image(systemName: icons[selected]).font(.title2).foregroundStyle(blue).frame(width: 46, height: 46).background(blue.opacity(0.13), in: RoundedRectangle(cornerRadius: 15))
                    VStack(alignment: .leading, spacing: 3) { Text(titles[selected]).font(.title3.bold()).foregroundStyle(.white); Text("UI preview • changes are local mock state").font(.caption).foregroundStyle(.secondary) }
                }
                Group {
                    switch selected {
                    case 0: account
                    case 1: anisette
                    case 2: memory
                    case 3: jitPanel
                    case 4: plusPanel
                    case 5: refresh
                    default: AdvancedSettingsView(status: $status)
                    }
                }
                if let status { Label(status, systemImage: "checkmark.circle.fill").font(.caption).foregroundStyle(.green).accessibilityLiveRegion(.polite) }
                Text("Prototype only. No credentials, files, entitlements, JIT, swap, or background services are changed.").font(.caption2).foregroundStyle(.tertiary).fixedSize(horizontal: false, vertical: true)
            }.padding(18).frame(maxWidth: .infinity, alignment: .leading)
                .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 22))
                .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(0.07), lineWidth: 1))
        }
    }
    private var account: some View {
        VStack(alignment: .leading, spacing: 14) {
            row("Apple Account", detail: store.isSignedIn ? store.appleIDEmail : "Not signed in", icon: "person.crop.circle.fill")
            Button { status = store.isSignedIn ? "Signed out in this preview." : "Sign-in preview opened (no credentials requested)."; store.isSignedIn.toggle() } label: { Label(store.isSignedIn ? "Sign Out" : "Sign In", systemImage: "person.badge.key.fill").frame(maxWidth: .infinity) }.buttonStyle(primaryButton)
            row("Pairing file", detail: store.hasPairingFile ? "Available • mock status" : "Not configured", icon: "doc.badge.gearshape")
            Button { status = "Pairing-file selection is a UI-only preview." } label: { Label("Manage pairing files & certificates", systemImage: "folder.badge.gearshape").frame(maxWidth: .infinity) }.buttonStyle(secondaryButton)
        }
    }
    private var anisette: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Server URL").font(.subheadline.weight(.semibold)).foregroundStyle(.white)
            TextField("https://server.example", text: $anisetteURL).textInputAutocapitalization(.never).keyboardType(.URL).autocorrectionDisabled().padding(13).background(.black.opacity(0.3), in: RoundedRectangle(cornerRadius: 12)).foregroundStyle(.white)
            Text("Anisette service endpoint preference (sample only). Never enter account credentials here.").font(.caption).foregroundStyle(.secondary)
            Button { status = "Server connection test simulated." } label: { Label("Test server", systemImage: "network.badge.shield.half.filled").frame(maxWidth: .infinity) }.buttonStyle(primaryButton)
        }
    }
    private var memory: some View {
        VStack(alignment: .leading, spacing: 12) {
            row("Increased Memory Limit", detail: "Entitlement preview", icon: "memorychip")
            Text("Shows the preference surface only. This control does not apply entitlements.").font(.caption).foregroundStyle(.secondary)
            Toggle("Show enabled state", isOn: $store.increasedMemoryEnabled).tint(blue)
            Toggle("Extended virtual addressing", isOn: $store.extendedVirtualAddressingEnabled).tint(blue)
        }.foregroundStyle(.white)
    }
    private var jitPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            row("JIT status", detail: jit ? "Enabled in preview" : "Off in preview", icon: "bolt.fill")
            Toggle("JIT (mock only)", isOn: Binding(get: { jit }, set: { v in jit = v; if v { buoPlus = false }; status = "JIT preview updated." })).tint(blue)
            Toggle("Buo+ (mock only)", isOn: Binding(get: { buoPlus }, set: { v in buoPlus = v; if v { jit = false }; status = "Buo+ preview updated." })).tint(red)
            row("JITless control", detail: "Preview only • no process control", icon: "app.dashed")
            Button { status = "JITless control preview selected." } label: { Label("Configure JITless control", systemImage: "slider.horizontal.3").frame(maxWidth: .infinity) }.buttonStyle(secondaryButton)
        }.foregroundStyle(.white)
    }
    private var plusPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            row("Buo+ file", detail: "No file selected", icon: "doc.zipper")
            Button { status = "File selection is disabled in this mock screen." } label: { Label("Choose Buo+ file", systemImage: "folder").frame(maxWidth: .infinity) }.buttonStyle(secondaryButton)
            row("Swap / restore", detail: "No operation performed", icon: "arrow.left.arrow.right")
            Button { status = "Swap preview only — no files changed." } label: { Label("Preview swap / restore", systemImage: "arrow.triangle.swap").frame(maxWidth: .infinity) }.buttonStyle(primaryButton)
        }
    }
    private var refresh: some View {
        VStack(alignment: .leading, spacing: 12) {
            row("Automatic refresh", detail: "Renewal interval preference", icon: "clock")
            Picker("Refresh every", selection: $store.autoRefreshDays) { ForEach(1...6, id: \.self) { day in Text("\(day) day\(day == 1 ? "" : "s")").tag(day) } }.pickerStyle(.menu).tint(blue)
            Text("Selected: every \(store.autoRefreshDays) day\(store.autoRefreshDays == 1 ? "" : "s"). No refresh is scheduled.").font(.caption).foregroundStyle(.secondary)
        }
    }
    private var mockSheet: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Advanced Settings").font(.title2.bold()).foregroundStyle(.white)
            Text("Connection and diagnostics preferences, shown for preview only.").font(.subheadline).foregroundStyle(.secondary)
            Toggle("Diagnostic details (mock)", isOn: .constant(false)).tint(blue)
            Button("Done") { showMockSheet = false }.buttonStyle(primaryButton)
        }.padding(24).frame(maxWidth: .infinity, maxHeight: .infinity).background(Color(red: 0.04, green: 0.05, blue: 0.07))
    }
    private func row(_ title: String, detail: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundStyle(blue).frame(width: 34, height: 34).background(blue.opacity(0.12), in: RoundedRectangle(cornerRadius: 11))
            VStack(alignment: .leading, spacing: 3) { Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(.white); Text(detail).font(.caption).foregroundStyle(.secondary) }
            Spacer(minLength: 2)
        }.padding(13).background(.black.opacity(0.22), in: RoundedRectangle(cornerRadius: 15))
    }
    private var primaryButton: some ButtonStyle { SettingsButtonStyle(color: blue, foreground: .black) }
    private var secondaryButton: some ButtonStyle { SettingsButtonStyle(color: Color.white.opacity(0.09), foreground: .white) }
}

private struct SettingsButtonStyle: ButtonStyle {
    let color: Color
    let foreground: Color
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.subheadline.weight(.semibold)).foregroundStyle(foreground).padding(.vertical, 13).padding(.horizontal, 15)
            .background(color.opacity(configuration.isPressed ? 0.72 : 1), in: RoundedRectangle(cornerRadius: 13))
    }
}

struct AdvancedSettingsView: View {
    @Binding var status: String?
    @State private var diagnostics = false
    @State private var connectionMode = "Automatic"
    private let modes = ["Automatic", "Direct", "Relay"]
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: "network").foregroundStyle(.cyan)
                VStack(alignment: .leading, spacing: 3) { Text("Connection mode").font(.subheadline.weight(.semibold)).foregroundStyle(.white); Text("Preview selector • routing unchanged").font(.caption).foregroundStyle(.secondary) }
                Spacer()
            }.padding(13).background(.black.opacity(0.22), in: RoundedRectangle(cornerRadius: 14))
            Picker("Connection mode", selection: $connectionMode) { ForEach(modes, id: \.self) { Text($0).tag($0) } }.pickerStyle(.segmented).tint(.cyan)
            Toggle("Diagnostic details (mock)", isOn: $diagnostics).tint(.cyan).foregroundStyle(.white)
            Button { status = "Advanced settings preview saved locally." } label: { Label("Save preview", systemImage: "checkmark").frame(maxWidth: .infinity) }
                .buttonStyle(SettingsButtonStyle(color: Color(red: 0.2, green: 0.65, blue: 1), foreground: .black))
            Text("No connection, certificate, JIT or signing configuration is applied.").font(.caption).foregroundStyle(.secondary)
        }
    }
}
