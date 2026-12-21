import SwiftUI

struct ChatsView: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        VStack(spacing: 0) {
            header

            VStack(spacing: 12) {
                statusStrip
                SGField(
                    placeholder: "Search chats",
                    text: $state.searchText,
                    systemImage: "magnifyingglass"
                )
                folderChips
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)

            HStack {
                SGCaption(text: state.folderIndex == 0 ? "All chats" : AppState.folders[state.folderIndex])
                Spacer()
                SGCaption(text: "\(state.filteredChats.count) shown · \(state.unreadTotal) unread")
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 8)

            if state.filteredChats.isEmpty {
                emptyState
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 8) {
                        ForEach(state.filteredChats) { chat in
                            ChatRow(chat: chat)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                }
            }
        }
        .background(SG.bg)
    }

    // MARK: Header

    private var header: some View {
        HStack(spacing: 12) {
            appMark
            VStack(alignment: .leading, spacing: 2) {
                Text("Syncgram")
                    .font(.sg(24, semibold: true))
                    .foregroundStyle(SG.text)
                Text("Syncthekey edition · 2.6.9")
                    .font(.sg(12.5))
                    .foregroundStyle(SG.muted)
            }
            Spacer(minLength: 8)
            SGIconButton(systemName: "square.and.pencil") {
                state.showToast("New chat composer lives in the full fork", kind: .info)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 4)
    }

    private var appMark: some View {
        SGAppMark(size: 38)
    }

    // MARK: Status strip

    private var statusStrip: some View {
        SGCard(padding: 10) {
            HStack(spacing: 10) {
                PulseDot(color: state.syncEnabled ? SG.ok : SG.warn, size: 8, active: state.syncEnabled)
                VStack(alignment: .leading, spacing: 1) {
                    Text(state.syncEnabled ? "Connected" : "Sync paused")
                        .font(.sg(13, semibold: true))
                        .foregroundStyle(SG.text)
                    Text(state.syncEnabled ? "MTProto bridge · TLS 1.3" : "Tap Sync to resume")
                        .font(.sg(11))
                        .foregroundStyle(SG.muted)
                }
                Spacer(minLength: 6)
                SGWaveform(color: state.accent, active: state.syncEnabled, amplitude: 8)
                    .frame(width: 62, height: 22)
                Text("\(state.pingMs) ms")
                    .font(.sg(12, semibold: true))
                    .foregroundStyle(state.accentHover)
                    .monospacedDigit()
                    .frame(minWidth: 48, alignment: .trailing)
            }
        }
    }

    // MARK: Folder chips

    private var folderChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(AppState.folders.indices, id: \.self) { index in
                    let selected = state.folderIndex == index
                    Button {
                        guard !selected else { return }
                        state.lightTap()
                        withAnimation(.sgColor) {
                            state.folderIndex = index
                        }
                    } label: {
                        Text(AppState.folders[index])
                            .font(.sg(13, semibold: true))
                            .foregroundStyle(selected ? SG.text : SG.textSoft)
                            .padding(.horizontal, 13)
                            .frame(height: 30)
                            .background(
                                RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                                    .fill(selected ? state.accent : SG.surface)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                                    .strokeBorder(selected ? state.accent : SG.border, lineWidth: 1)
                            )
                    }
                    .buttonStyle(SGIconButtonStyle())
                }
            }
            .padding(.vertical, 2)
        }
    }

    // MARK: Empty

    private var emptyState: some View {
        VStack(spacing: 10) {
            Spacer()
            Image(systemName: "magnifyingglass")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(SG.dim)
            Text("Nothing here")
                .font(.sg(16, semibold: true))
                .foregroundStyle(SG.textSoft)
            Text("No chats match this folder or search.")
                .font(.sg(13))
                .foregroundStyle(SG.muted)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Chat row

struct ChatRow: View {
    let chat: AppState.Chat
    @EnvironmentObject private var state: AppState

    var body: some View {
        Button {
            state.lightTap()
            state.openChat(chat.id)
        } label: {
            HStack(alignment: .center, spacing: 12) {
                SGAvatar(chat: chat, size: 46)

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 5) {
                        Text(chat.name)
                            .font(.sg(15, semibold: true))
                            .foregroundStyle(SG.text)
                            .lineLimit(1)

                        if chat.isGroup {
                            Image(systemName: "person.2.fill")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(SG.muted)
                        }
                        if chat.muted {
                            Image(systemName: "bell.slash.fill")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(SG.dim)
                        }
                        Spacer(minLength: 4)
                        if chat.pinned {
                            Image(systemName: "pin.fill")
                                .font(.system(size: 9.5, weight: .semibold))
                                .foregroundStyle(SG.dim)
                        }
                        Text(chat.time)
                            .font(.sg(11))
                            .foregroundStyle(chat.unread > 0 ? state.accentHover : SG.dim)
                    }

                    HStack(spacing: 8) {
                        Text(chat.preview)
                            .font(.sg(13))
                            .foregroundStyle(chat.unread > 0 ? SG.textSoft : SG.muted)
                            .lineLimit(1)

                        Spacer(minLength: 4)

                        if chat.unread > 0 {
                            Text("\(chat.unread)")
                                .font(.sg(11, semibold: true))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6)
                                .frame(minWidth: 20, minHeight: 20)
                                .background(
                                    Capsule().fill(chat.muted ? SG.dim : state.accent)
                                )
                        }
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
            .background(
                RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                    .fill(chat.unread > 0 ? SG.surfaceHover : SG.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                    .strokeBorder(
                        chat.unread > 0 ? state.accent.opacity(0.45) : SG.hairline,
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(SGCardButtonStyle())
    }
}
