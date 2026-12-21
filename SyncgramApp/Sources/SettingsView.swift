import SwiftUI

/// Settings page: accent picker, behaviour switches, toast lab, about card.
struct SettingsView: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        SGPage(title: "Settings", subtitle: "Appearance · behaviour · about") {
            SGCaption(text: "Appearance")
            accentCard

            SGCaption(text: "Behaviour")
            behaviourCard

            SGCaption(text: "Toast lab")
            toastCard

            SGCaption(text: "About")
            aboutCard

            Button {
                state.lightTap()
                state.showToast("Logged out — local demo, nothing was sent", kind: .error)
            } label: {
                Text("Log out")
                    .foregroundStyle(SG.warn)
            }
            .buttonStyle(SGButtonStyle(primary: false))
        }
    }

    // MARK: Accent

    private var accentCard: some View {
        SGCard(padding: 14) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Accent color")
                            .font(.sg(14.5, semibold: true))
                            .foregroundStyle(SG.text)
                        Text(state.accentChoices[state.accentIndex].name)
                            .font(.sg(12))
                            .foregroundStyle(SG.muted)
                    }
                    Spacer(minLength: 8)
                    Circle()
                        .fill(state.accent)
                        .frame(width: 22, height: 22)
                        .overlay(Circle().strokeBorder(Color.white.opacity(0.2), lineWidth: 1))
                        .shadow(color: state.accent.opacity(0.5), radius: 6, y: 2)
                }

                HStack(spacing: 10) {
                    ForEach(state.accentChoices) { choice in
                        let selected = choice.id == state.accentIndex
                        Button {
                            state.setAccent(choice.id)
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                                    .fill(choice.color)
                                if selected {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 14, weight: .heavy))
                                        .foregroundStyle(.white)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 40)
                            .overlay(
                                RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                                    .strokeBorder(
                                        selected ? Color.white.opacity(0.78) : SG.border,
                                        lineWidth: selected ? 1.5 : 1
                                    )
                            )
                            .shadow(color: selected ? choice.color.opacity(0.45) : .clear, radius: 8, y: 3)
                        }
                        .buttonStyle(SGIconButtonStyle())
                        .accessibilityLabel(choice.name)
                    }
                }
            }
        }
    }

    // MARK: Behaviour

    private var behaviourCard: some View {
        SGCard(padding: 0) {
            VStack(spacing: 0) {
                SGSwitchRow(
                    title: "Haptic feedback",
                    subtitle: "Light tap on buttons, success on send",
                    isOn: $state.hapticsEnabled
                )
                .padding(.horizontal, 14)
                .padding(.vertical, 11)

                hairline

                SGSwitchRow(
                    title: "In-app animations",
                    subtitle: "Toast slides and ease timing",
                    isOn: $state.animationsEnabled
                )
                .padding(.horizontal, 14)
                .padding(.vertical, 11)

                hairline

                SGSwitchRow(
                    title: "Auto-download media",
                    subtitle: "Photos and videos on Wi-Fi only",
                    isOn: $state.autoDownloadEnabled
                )
                .padding(.horizontal, 14)
                .padding(.vertical, 11)

                hairline

                SGSwitchRow(
                    title: "Save to gallery",
                    subtitle: "Keep received media in Photos",
                    isOn: $state.saveGalleryEnabled
                )
                .padding(.horizontal, 14)
                .padding(.vertical, 11)
            }
        }
    }

    // MARK: Toast lab

    private var toastCard: some View {
        SGCard(padding: 12) {
            VStack(spacing: 8) {
                Button {
                    state.lightTap()
                    state.showToast("Bridge is up to date", kind: .info)
                } label: {
                    Label("Show info toast", systemImage: "bolt.fill")
                }
                .buttonStyle(SGButtonStyle(primary: true))

                Button {
                    state.successTap()
                    state.showToast("Message delivered to Syncgram", kind: .success)
                } label: {
                    Label("Show success toast", systemImage: "checkmark")
                }
                .buttonStyle(SGButtonStyle(primary: false))

                Button {
                    state.lightTap()
                    state.showToast("Upload failed — check the connection", kind: .error)
                } label: {
                    Label("Show error toast", systemImage: "exclamationmark")
                }
                .buttonStyle(SGButtonStyle(primary: false))
            }
        }
    }

    // MARK: About

    private var aboutCard: some View {
        SGCard(padding: 14) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    SGAppMark(size: 52)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Syncgram")
                            .font(.sg(18, semibold: true))
                            .foregroundStyle(SG.text)
                        Text("Version 2.6.9 · build 2609")
                            .font(.sg(12.5))
                            .foregroundStyle(SG.muted)
                        Text("Syncthekey edition")
                            .font(.sg(12, semibold: true))
                            .foregroundStyle(state.accentHover)
                    }
                    Spacer(minLength: 0)
                }

                hairline

                infoRow("Channel", "@syncgram")
                infoRow("Theme", "Syncgram Night")
                infoRow("Engine", "Telegram-iOS fork · Bazel")
                infoRow("Bundle", "app.syncgram")

                Text("Palette and motion ported 1:1 from Syncthekey's Theme.qml.")
                    .font(.sg(11.5))
                    .foregroundStyle(SG.dim)
                    .padding(.top, 2)
            }
        }
    }

    private func infoRow(_ key: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(key)
                .font(.sg(13))
                .foregroundStyle(SG.muted)
            Spacer(minLength: 10)
            Text(value)
                .font(.sg(13, semibold: true))
                .foregroundStyle(SG.textSoft)
                .multilineTextAlignment(.trailing)
        }
    }

    private var hairline: some View {
        Rectangle().fill(SG.hairline).frame(height: 1)
    }
}
