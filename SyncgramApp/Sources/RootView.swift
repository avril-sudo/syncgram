import SwiftUI

/// Root shell: tab pages, Syncthekey toast overlay, and the chat cover.
struct RootView: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        ZStack(alignment: .top) {
            SG.bg.ignoresSafeArea()

            VStack(spacing: 0) {
                ZStack {
                    page
                        .id(state.tab)
                        .transition(
                            .asymmetric(
                                insertion: .opacity.combined(with: .offset(x: 14, y: 0)),
                                removal: .opacity
                            )
                        )
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()

                SGTabBar()
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)

            if state.activeChat != nil {
                ChatView()
                    .transition(.move(edge: .trailing))
                    .zIndex(3)
            }

            ToastOverlay()
                .zIndex(4)
        }
        .animation(.easeOut(duration: 0.24), value: state.tab)
        .animation(.easeOut(duration: 0.28), value: state.selectedChatId)
        .onAppear {
            if ProcessInfo.processInfo.arguments.contains("-showToast") {
                state.showToast("Connected — 42 ms to the nearest DC", kind: .success)
            }
        }
    }

    @ViewBuilder
    private var page: some View {
        switch state.tab {
        case .chats:
            ChatsView()
        case .sync:
            SyncView()
        case .settings:
            SettingsView()
        }
    }
}

// MARK: - Tab bar

struct SGTabBar: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppState.Tab.allCases, id: \.rawValue) { tab in
                Button {
                    guard state.tab != tab else { return }
                    state.lightTap()
                    withAnimation(.easeOut(duration: 0.22)) {
                        state.tab = tab
                    }
                } label: {
                    VStack(spacing: 4) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: tab.icon)
                                .font(.system(size: 19, weight: .semibold))
                                .frame(height: 22)

                            if tab == .chats && state.unreadTotal > 0 {
                                Text("\(state.unreadTotal)")
                                    .font(.sg(9, semibold: true))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 4)
                                    .frame(minWidth: 15, minHeight: 15)
                                    .background(Capsule().fill(SG.warn))
                                    .offset(x: 12, y: -5)
                            }
                        }
                        Text(tab.title)
                            .font(.sg(10.5, semibold: state.tab == tab))
                    }
                    .foregroundStyle(state.tab == tab ? state.accent : SG.muted)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .contentShape(Rectangle())
                }
                .buttonStyle(SGIconButtonStyle())
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 6)
        .background(
            SG.surface
                .overlay(alignment: .top) {
                    Rectangle().fill(SG.border).frame(height: 1)
                }
                .ignoresSafeArea(edges: .bottom)
        )
    }
}

// MARK: - Toast overlay

struct ToastOverlay: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        VStack(spacing: 8) {
            Spacer(minLength: 0)
            ForEach(state.toasts) { toast in
                SGToastView(toast: toast)
                    .transition(
                        .asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .opacity.combined(with: .offset(x: 26, y: 0))
                        )
                    )
            }
        }
        .padding(.horizontal, 14)
        .padding(.bottom, state.activeChat != nil ? 76 : 86)
        .allowsHitTesting(false)
    }
}

/// Rounded app mark drawn in code from the Syncgram icon's palette.
struct SGAppMark: View {
    var size: CGFloat = 38

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0x7089FA), Color(hex: 0x566FEF)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Image(systemName: "paperplane.fill")
                .font(.system(size: size * 0.42, weight: .bold))
                .foregroundStyle(.white)
                .rotationEffect(.degrees(8))
        }
        .frame(width: size, height: size)
        .shadow(color: SG.accent.opacity(0.35), radius: size * 0.22, x: 0, y: size * 0.08)
    }
}

// MARK: - Shared small pieces

/// Card press like Syncthekey's AccountCard: scale 0.99 in 90 ms.
struct SGCardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.99 : 1)
            .animation(.sgPress, value: configuration.isPressed)
    }
}

/// Page title block with optional trailing accessory.
struct SGPageHeader<Trailing: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder var trailing: () -> Trailing

    init(title: String, subtitle: String, @ViewBuilder trailing: @escaping () -> Trailing) {
        self.title = title
        self.subtitle = subtitle
        self.trailing = trailing
    }

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.sg(24, semibold: true))
                    .foregroundStyle(SG.text)
                Text(subtitle)
                    .font(.sg(12.5))
                    .foregroundStyle(SG.muted)
            }
            Spacer(minLength: 8)
            trailing()
        }
    }
}

extension SGPageHeader where Trailing == EmptyView {
    init(title: String, subtitle: String) {
        self.init(title: title, subtitle: subtitle) { EmptyView() }
    }
}

/// Standard scrolling page skeleton: header, content, comfortable bottom pad.
struct SGPage<Content: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder var content: () -> Content

    init(title: String, subtitle: String, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.subtitle = subtitle
        self.content = content
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                SGPageHeader(title: title, subtitle: subtitle)
                content()
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 28)
        }
    }
}
