import SwiftUI
import Combine
import UIKit

/// Accent presets offered in Settings, mirroring Syncthekey's accent picker.
struct AccentChoice: Identifiable, Equatable {
    let id: Int
    let name: String
    let color: Color
    let hover: Color
    /// Darker step for outgoing bubbles so white text keeps its contrast
    /// (mirrors Telegram's `ae8e5d` outgoing bubble vs `cfab73` accent).
    let bubble: Color

    static let all: [AccentChoice] = [
        AccentChoice(id: 0, name: "Periwinkle", color: SG.accent, hover: SG.accentHover, bubble: Color(hex: 0x3D56C4)),
        AccentChoice(id: 1, name: "Mint", color: SG.ok, hover: Color(hex: 0x79DCAB), bubble: Color(hex: 0x2C8A5E)),
        AccentChoice(id: 2, name: "Coral", color: SG.warn, hover: Color(hex: 0xF0787B), bubble: Color(hex: 0xA63D40)),
        AccentChoice(id: 3, name: "Amber", color: Color(hex: 0xE7B55A), hover: Color(hex: 0xF2C878), bubble: Color(hex: 0x9C7430)),
    ]
}

/// Local demo state for the Syncgram showcase build.
/// The fork in `Nicegram-iOS-master` carries the same palette and components
/// on top of the real MTProto stack; this target keeps everything local so the
/// interface can be built and judged without an account or API keys.
final class AppState: ObservableObject {
    // MARK: Navigation

    enum Tab: Int, CaseIterable {
        case chats = 0
        case sync = 1
        case settings = 2

        var title: String {
            switch self {
            case .chats: return "Chats"
            case .sync: return "Sync"
            case .settings: return "Settings"
            }
        }

        var icon: String {
            switch self {
            case .chats: return "bubble.left.and.bubble.right.fill"
            case .sync: return "bolt.horizontal.circle.fill"
            case .settings: return "gearshape.fill"
            }
        }
    }

    static let folders = ["All", "Unread", "Groups", "Personal"]

    // MARK: Model

    struct Message: Identifiable, Equatable {
        let id: UUID
        let text: String
        let isOutgoing: Bool
        let time: String
    }

    struct Chat: Identifiable {
        let id: Int
        let name: String
        let handle: String
        let isGroup: Bool
        let online: Bool
        let tintHex: UInt32
        let preview: String
        let time: String
        var unread: Int
        var pinned: Bool
        var muted: Bool
        var messages: [Message]

        var tint: Color { Color(hex: tintHex) }

        var initials: String {
            let letters = name
                .split(separator: " ")
                .prefix(2)
                .compactMap { $0.first }
                .map { String($0) }
                .joined()
            return letters.isEmpty ? "?" : letters.uppercased()
        }
    }

    // MARK: Published state

    @Published var tab: Tab = .chats
    @Published var chats: [Chat]
    @Published var selectedChatId: Int?
    @Published var accentIndex: Int = 0
    @Published var toasts: [SGToast] = []
    @Published var searchText: String = ""
    @Published var folderIndex: Int = 0

    // Sync screen
    @Published var syncEnabled: Bool = true
    @Published var pingMs: Int = 42
    @Published var messagesSynced: Int = 128_406
    @Published var activeSessions: Int = 3
    @Published var uptimeSeconds: Int = 903_420

    // Settings
    @Published var notificationsEnabled: Bool = true
    @Published var hapticsEnabled: Bool = true
    @Published var animationsEnabled: Bool = true
    @Published var autoDownloadEnabled: Bool = false
    @Published var roundVideosEnabled: Bool = false
    @Published var saveGalleryEnabled: Bool = false

    // Chat screen
    @Published var activeChatTyping: Bool = false

    let accentChoices: [AccentChoice] = AccentChoice.all

    private var toastWorkItems: [UUID: DispatchWorkItem] = [:]
    private var typingWorkItem: DispatchWorkItem?
    private var ticker: Timer?
    private var replyIndex = 0

    // MARK: Derived

    var accent: Color { accentChoices[accentIndex].color }
    var accentHover: Color { accentChoices[accentIndex].hover }
    var bubbleFill: Color { accentChoices[accentIndex].bubble }

    var activeChat: Chat? {
        guard let id = selectedChatId else { return nil }
        return chats.first { $0.id == id }
    }

    var filteredChats: [Chat] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return chats.filter { chat in
            let folderOK: Bool
            switch folderIndex {
            case 1: folderOK = chat.unread > 0
            case 2: folderOK = chat.isGroup
            case 3: folderOK = !chat.isGroup
            default: folderOK = true
            }
            guard folderOK else { return false }
            guard !query.isEmpty else { return true }
            return chat.name.lowercased().contains(query)
                || chat.handle.lowercased().contains(query)
                || chat.preview.lowercased().contains(query)
        }
    }

    var unreadTotal: Int {
        chats.reduce(0) { $0 + $1.unread }
    }

    var uptimeText: String {
        let days = uptimeSeconds / 86_400
        let hours = (uptimeSeconds % 86_400) / 3_600
        let minutes = (uptimeSeconds % 3_600) / 60
        if days > 0 { return "\(days)d \(hours)h \(minutes)m" }
        return "\(hours)h \(minutes)m"
    }

    var activeSessionCount: Int { activeSessions }

    // MARK: Init

    init() {
        self.chats = AppState.seedChats()
        startTicker()
    }

    deinit {
        ticker?.invalidate()
    }

    // MARK: Navigation actions

    func openChat(_ id: Int) {
        selectedChatId = id
        guard let index = chats.firstIndex(where: { $0.id == id }) else { return }
        chats[index].unread = 0
        activeChatTyping = false
    }

    func closeChat() {
        selectedChatId = nil
        activeChatTyping = false
        typingWorkItem?.cancel()
    }

    func setAccent(_ index: Int) {
        guard accentChoices.indices.contains(index) else { return }
        withAnimation(.sgColor) {
            accentIndex = index
        }
        lightTap()
        showToast("Accent set to \(accentChoices[index].name)", kind: .success)
    }

    // MARK: Haptics

    func lightTap() {
        guard hapticsEnabled else { return }
        SGHaptic.tap()
    }

    func successTap() {
        guard hapticsEnabled else { return }
        SGHaptic.success()
    }

    // MARK: Chat actions

    func sendMessage(_ raw: String) {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, let id = selectedChatId,
              let index = chats.firstIndex(where: { $0.id == id }) else { return }

        let message = Message(id: UUID(), text: text, isOutgoing: true, time: AppState.nowTime())
        chats[index].messages.append(message)
        successTap()
        scheduleAutoReply(chatId: id)
    }

    private func scheduleAutoReply(chatId: Int) {
        typingWorkItem?.cancel()
        activeChatTyping = true

        let replies = [
            "Synced. Anything else?",
            "Got it — delivered through the Syncgram bridge.",
            "Nice. The theme looks sharp on that one.",
            "Locked in. Latency is holding under 50 ms.",
        ]
        let reply = replies[replyIndex % replies.count]
        replyIndex += 1

        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.activeChatTyping = false
            guard let index = self.chats.firstIndex(where: { $0.id == chatId }) else { return }
            withAnimation(.sgSpring) {
                self.chats[index].messages.append(
                    Message(id: UUID(), text: reply, isOutgoing: false, time: AppState.nowTime())
                )
            }
        }
        typingWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4, execute: work)
    }

    // MARK: Toast

    func showToast(_ text: String, kind: SGToast.Kind = .info) {
        let toast = SGToast(text: text, kind: kind)
        if toasts.count >= 3 {
            toasts.removeFirst()
        }
        withAnimation(animationsEnabled ? .sgToastIn : nil) {
            toasts.append(toast)
        }

        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            withAnimation(self.animationsEnabled ? .sgToastOut : nil) {
                self.toasts.removeAll { $0.id == toast.id }
            }
            self.toastWorkItems[toast.id] = nil
        }
        toastWorkItems[toast.id] = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0, execute: work)
    }

    // MARK: Ticker

    private func startTicker() {
        let timer = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self else { return }
            self.uptimeSeconds += 1
            guard self.syncEnabled else { return }
            let jitter = Int.random(in: -4...4)
            self.pingMs = min(96, max(18, self.pingMs + jitter))
            if self.pingMs < 30 || self.pingMs > 70 {
                self.pingMs = 42 + jitter
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        ticker = timer
    }

    // MARK: Helpers

    static func nowTime() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: Date())
    }

    static func message(_ text: String, outgoing: Bool, time: String) -> Message {
        Message(id: UUID(), text: text, isOutgoing: outgoing, time: time)
    }
}
