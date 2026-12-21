import SwiftUI

/// Sync dashboard, modelled on Syncthekey's Dashboard.qml: live status card,
/// count-up stat tiles, quick actions and session list.
struct SyncView: View {
    @EnvironmentObject private var state: AppState
    @State private var reveal = false

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
    ]

    var body: some View {
        SGPage(title: "Sync", subtitle: "Syncthekey dashboard · live bridge") {
            statusCard
                .opacity(reveal ? 1 : 0)
                .offset(y: reveal ? 0 : 10)

            SGCaption(text: "Overview")
            LazyVGrid(columns: columns, spacing: 10) {
                StatCard(icon: "arrow.up.arrow.down", title: "Messages synced", value: Double(state.messagesSynced))
                StatCard(icon: "laptopcomputer.and.iphone", title: "Active sessions", value: Double(state.activeSessions))
                StatCard(icon: "wifi", title: "Average ping", value: Double(state.pingMs), suffix: " ms")
                StatCard(icon: "clock", title: "Uptime", text: state.uptimeText)
            }
            .opacity(reveal ? 1 : 0)
            .offset(y: reveal ? 0 : 12)

            SGCaption(text: "Quick actions")
            HStack(spacing: 10) {
                Button {
                    state.lightTap()
                    state.pingMs = Int.random(in: 28...46)
                    state.showToast("All sessions answered in \(state.pingMs) ms", kind: .success)
                } label: {
                    Label("Ping all", systemImage: "bolt.fill")
                }
                .buttonStyle(SGButtonStyle(primary: true))

                Button {
                    state.lightTap()
                    state.showToast("Download 94.2 Mbps · upload 38.6 Mbps", kind: .info)
                } label: {
                    Label("Speed test", systemImage: "speedometer")
                }
                .buttonStyle(SGButtonStyle(primary: false))
            }

            SGCaption(text: "Session")
            SGCard(padding: 0) {
                VStack(spacing: 0) {
                    SGSwitchRow(
                        title: "Background sync",
                        subtitle: "Keep the bridge alive while idle",
                        isOn: $state.syncEnabled
                    )
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)

                    Rectangle().fill(SG.hairline).frame(height: 1)

                    SGSwitchRow(
                        title: "Push notifications",
                        subtitle: "Deliver new messages instantly",
                        isOn: $state.notificationsEnabled
                    )
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)

                    Rectangle().fill(SG.hairline).frame(height: 1)

                    SGSwitchRow(
                        title: "Round videos",
                        subtitle: "Record and send circular messages",
                        isOn: $state.roundVideosEnabled
                    )
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                }
            }

            SGCaption(text: "Connected devices")
            SGCard(padding: 0) {
                VStack(spacing: 0) {
                    DeviceRow(name: "iPhone 16 Pro", detail: "this device · \(state.pingMs) ms", live: true)
                    Rectangle().fill(SG.hairline).frame(height: 1)
                    DeviceRow(name: "MacBook Air", detail: "Moscow · active 2 h ago", live: false)
                    Rectangle().fill(SG.hairline).frame(height: 1)
                    DeviceRow(name: "iPad mini", detail: "Berlin · active yesterday", live: false)
                }
            }

            Button {
                state.lightTap()
                state.showToast("Session terminated — other devices stay online", kind: .error)
            } label: {
                Text("Terminate all other sessions")
                    .foregroundStyle(SG.warn)
            }
            .buttonStyle(SGButtonStyle(primary: false))
            .padding(.top, 2)
        }
        .onAppear {
            reveal = false
            withAnimation(.easeOut(duration: 0.24)) {
                reveal = true
            }
        }
        .onChange(of: state.syncEnabled) { enabled in
            state.showToast(enabled ? "Background sync resumed" : "Background sync paused", kind: enabled ? .success : .info)
        }
    }

    // MARK: Status card

    private var statusCard: some View {
        SGCard(padding: 14) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    PulseDot(color: state.syncEnabled ? SG.ok : SG.warn, size: 10, active: state.syncEnabled)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(state.syncEnabled ? "Bridge online" : "Bridge paused")
                            .font(.sg(15, semibold: true))
                            .foregroundStyle(SG.text)
                        Text(state.syncEnabled ? "Syncgram · MTProto 2.0" : "Toggle background sync to reconnect")
                            .font(.sg(11.5))
                            .foregroundStyle(SG.muted)
                    }
                    Spacer(minLength: 6)
                    VStack(alignment: .trailing, spacing: 0) {
                        Text("\(state.pingMs)")
                            .font(.sg(24, semibold: true))
                            .foregroundStyle(state.syncEnabled ? state.accentHover : SG.dim)
                            .monospacedDigit()
                            .contentTransition(.numericText())
                        Text("ms")
                            .font(.sg(10.5, semibold: true))
                            .foregroundStyle(SG.dim)
                    }
                }

                SGWaveform(color: state.syncEnabled ? state.accent : SG.dim, active: state.syncEnabled, amplitude: 18)
                    .frame(height: 58)
                    .padding(.horizontal, -2)

                HStack(spacing: 8) {
                    tag("DC 2 · Amsterdam", tint: SG.muted)
                    tag("TLS 1.3", tint: SG.muted)
                    Spacer(minLength: 0)
                    Text("up \(state.uptimeText)")
                        .font(.sg(11.5, semibold: true))
                        .foregroundStyle(SG.textSoft)
                        .monospacedDigit()
                }
            }
        }
    }

    private func tag(_ text: String, tint: Color) -> some View {
        Text(text)
            .font(.sg(10.5, semibold: true))
            .foregroundStyle(tint)
            .padding(.horizontal, 8)
            .frame(height: 22)
            .background(
                RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                    .fill(SG.input)
            )
            .overlay(
                RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                    .strokeBorder(SG.border, lineWidth: 1)
            )
    }
}

// MARK: - Stat tile

struct StatCard: View {
    let icon: String
    let title: String
    var value: Double? = nil
    var text: String? = nil
    var suffix: String = ""

    var body: some View {
        SGCard(padding: 12) {
            VStack(alignment: .leading, spacing: 9) {
                HStack(spacing: 7) {
                    Image(systemName: icon)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(SG.accent)
                        .frame(width: 24, height: 24)
                        .background(
                            RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                                .fill(SG.accentSoft.opacity(0.85))
                        )
                    Text(title)
                        .font(.sg(11.5, semibold: true))
                        .foregroundStyle(SG.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }

                if let value {
                    CountUpText(target: value, suffix: suffix)
                        .font(.sg(25, semibold: true))
                        .foregroundStyle(SG.text)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                } else {
                    Text(text ?? "—")
                        .font(.sg(25, semibold: true))
                        .foregroundStyle(SG.text)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
        }
    }
}

// MARK: - Count-up (480 ms OutCubic, like Dashboard.qml StatCard)

struct CountUpText: View {
    let target: Double
    var suffix: String = ""
    @State private var animate = false

    var body: some View {
        CounterText(value: animate ? target : 0, suffix: suffix)
            .onAppear {
                animate = false
                withAnimation(.easeOut(duration: 0.48)) {
                    animate = true
                }
            }
    }
}

private struct CounterText: View, Animatable {
    var value: Double
    let suffix: String

    var animatableData: Double {
        get { value }
        set { value = newValue }
    }

    var body: some View {
        Text(SGFormat.grouped(Int(value.rounded())) + suffix)
    }
}

enum SGFormat {
    static func grouped(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        formatter.usesGroupingSeparator = true
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }
}

// MARK: - Shared rows

struct SGSwitchRow: View {
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.sg(14.5, semibold: true))
                    .foregroundStyle(SG.text)
                Text(subtitle)
                    .font(.sg(12))
                    .foregroundStyle(SG.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            SGSwitch(isOn: $isOn)
        }
    }
}

struct DeviceRow: View {
    let name: String
    let detail: String
    var live: Bool

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: live ? "iphone.gen3" : "laptopcomputer")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(live ? SG.accentHover : SG.muted)
                .frame(width: 30, height: 30)
                .background(
                    RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                        .fill(SG.input)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                        .strokeBorder(SG.border, lineWidth: 1)
                )

            VStack(alignment: .leading, spacing: 1) {
                Text(name)
                    .font(.sg(13.5, semibold: true))
                    .foregroundStyle(SG.text)
                Text(detail)
                    .font(.sg(11.5))
                    .foregroundStyle(SG.muted)
            }

            Spacer(minLength: 6)

            if live {
                PulseDot(color: SG.ok, size: 6, active: true)
            } else {
                Text("offline")
                    .font(.sg(10.5, semibold: true))
                    .foregroundStyle(SG.dim)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }
}
