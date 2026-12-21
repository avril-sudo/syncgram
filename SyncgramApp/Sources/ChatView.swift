import SwiftUI

/// One-to-one conversation view. Slides over the tabs from the trailing edge.
struct ChatView: View {
    @EnvironmentObject private var state: AppState
    @State private var draft: String = ""
    @FocusState private var inputFocused: Bool

    private var chat: AppState.Chat? { state.activeChat }

    var body: some View {
        if let chat {
            VStack(spacing: 0) {
                header(chat)

                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 8) {
                            Text("Today")
                                .font(.sg(11, semibold: true))
                                .foregroundStyle(SG.muted)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule().fill(SG.surface)
                                )
                                .overlay(
                                    Capsule().strokeBorder(SG.hairline, lineWidth: 1)
                                )
                                .padding(.bottom, 4)

                            ForEach(chat.messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                                    .transition(.move(edge: .bottom).combined(with: .opacity))
                            }

                            if state.activeChatTyping {
                                TypingBubble()
                                    .id("typing")
                                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                            }

                            Color.clear
                                .frame(height: 2)
                                .id("bottom")
                        }
                        .padding(.horizontal, 14)
                        .padding(.top, 12)
                        .padding(.bottom, 10)
                    }
                    .onAppear {
                        proxy.scrollTo("bottom", anchor: .bottom)
                    }
                    .onTapGesture {
                        inputFocused = false
                    }
                    .onChange(of: chat.messages.count) { _ in
                        withAnimation(.easeOut(duration: 0.25)) {
                            proxy.scrollTo("bottom", anchor: .bottom)
                        }
                    }
                    .onChange(of: state.activeChatTyping) { _ in
                        withAnimation(.easeOut(duration: 0.25)) {
                            proxy.scrollTo("bottom", anchor: .bottom)
                        }
                    }
                }
                .animation(.sgSpring, value: chat.messages.count)

                inputBar
            }
            .background(SG.bg.ignoresSafeArea())
        }
    }

    // MARK: Header

    private func header(_ chat: AppState.Chat) -> some View {
        HStack(spacing: 10) {
            Button {
                state.lightTap()
                inputFocused = false
                state.closeChat()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(state.accentHover)
                    .frame(width: 36, height: 36)
                    .background(
                        RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                            .fill(SG.surface)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                            .strokeBorder(SG.border, lineWidth: 1)
                    )
            }
            .buttonStyle(SGIconButtonStyle())

            SGAvatar(chat: chat, size: 38)

            VStack(alignment: .leading, spacing: 1) {
                Text(chat.name)
                    .font(.sg(16, semibold: true))
                    .foregroundStyle(SG.text)
                    .lineLimit(1)

                if state.activeChatTyping {
                    SGWaveText(text: "typing…", size: 12, color: state.accentHover, amplitude: 1.8)
                        .frame(height: 15, alignment: .leading)
                } else {
                    Text(statusLine(chat))
                        .font(.sg(12))
                        .foregroundStyle(chat.online ? SG.ok : SG.muted)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 6)

            SGIconButton(systemName: "info.circle") {
                state.showToast(chat.handle, kind: .info)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            SG.surface
                .overlay(alignment: .bottom) {
                    Rectangle().fill(SG.border).frame(height: 1)
                }
                .ignoresSafeArea(edges: .top)
        )
    }

    private func statusLine(_ chat: AppState.Chat) -> String {
        if chat.isGroup {
            return "\(chat.messages.count) messages · group"
        }
        return chat.online ? "online" : "last seen recently"
    }

    // MARK: Input bar

    private var inputBar: some View {
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        return HStack(spacing: 8) {
            SGField(
                placeholder: "Message",
                text: $draft,
                systemImage: "face.smiling",
                focused: $inputFocused,
                onSubmit: send
            )

            Button(action: send) {
                Image(systemName: "arrow.up")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(
                        RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                            .fill(trimmed.isEmpty ? state.accent.opacity(0.4) : state.accent)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                            .strokeBorder(state.accentHover.opacity(trimmed.isEmpty ? 0.15 : 0.55), lineWidth: 1)
                    )
                    .animation(.sgColor, value: trimmed.isEmpty)
            }
            .buttonStyle(SGIconButtonStyle())
            .disabled(trimmed.isEmpty)
        }
        .padding(.horizontal, 12)
        .padding(.top, 9)
        .padding(.bottom, 8)
        .background(
            SG.surface
                .overlay(alignment: .top) {
                    Rectangle().fill(SG.border).frame(height: 1)
                }
                .ignoresSafeArea(edges: .bottom)
        )
    }

    private func send() {
        let text = draft
        draft = ""
        state.sendMessage(text)
    }
}

// MARK: - Bubble

struct MessageBubble: View {
    let message: AppState.Message
    @EnvironmentObject private var state: AppState

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            if message.isOutgoing {
                Spacer(minLength: 46)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(message.text)
                    .font(.sg(15))
                    .foregroundStyle(message.isOutgoing ? Color.white : SG.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)

                HStack(spacing: 4) {
                    Spacer(minLength: 0)
                    Text(message.time)
                        .font(.sg(10.5))
                        .foregroundStyle(message.isOutgoing ? Color.white.opacity(0.72) : SG.muted)
                        .monospacedDigit()
                    if message.isOutgoing {
                        Image(systemName: "checkmark")
                            .font(.system(size: 9, weight: .heavy))
                            .foregroundStyle(Color.white.opacity(0.88))
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(message.isOutgoing ? state.bubbleFill : SG.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(
                        message.isOutgoing ? Color.white.opacity(0.10) : SG.border,
                        lineWidth: 1
                    )
            )

            if !message.isOutgoing {
                Spacer(minLength: 46)
            }
        }
    }
}

// MARK: - Typing indicator

struct TypingBubble: View {
    var body: some View {
        HStack {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
                let t = context.date.timeIntervalSinceReferenceDate
                HStack(spacing: 5) {
                    ForEach(0..<3, id: \.self) { index in
                        let phase = t * 5.2 - Double(index) * 0.7
                        let bounce = max(0.0, sin(phase))
                        Circle()
                            .fill(SG.muted)
                            .frame(width: 7, height: 7)
                            .opacity(0.45 + 0.55 * bounce)
                            .offset(y: -3.5 * CGFloat(bounce))
                    }
                }
                .padding(.horizontal, 14)
                .frame(height: 36)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(SG.surface)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(SG.border, lineWidth: 1)
                )
            }

            Spacer(minLength: 46)
        }
    }
}
