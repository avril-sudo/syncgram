import Foundation

extension AppState {
    /// Demo conversations shown in the showcase build.
    static func seedChats() -> [Chat] {
        [
            Chat(
                id: 1,
                name: "Syncgram",
                handle: "@syncgram",
                isGroup: false,
                online: true,
                tintHex: 0x4E6CEC,
                preview: "Try the Sync tab — live ping, sessions, uptime.",
                time: "now",
                unread: 2,
                pinned: true,
                muted: false,
                messages: [
                    AppState.message("Welcome to Syncgram 2.6.9.", outgoing: false, time: "09:41"),
                    AppState.message("This is the Telegram client rebuilt in the Syncthekey look: night surfaces, periwinkle accent, 5 pt corners.", outgoing: false, time: "09:41"),
                    AppState.message("Buttons squeeze to 0.96 on press, switches slide in 220 ms, toasts come in from the right and leave after 3 s.", outgoing: false, time: "09:42"),
                    AppState.message("And the real iOS fork in Nicegram-iOS-master got the same palette, icon and bundle id.", outgoing: true, time: "09:44"),
                    AppState.message("Try the Sync tab — live ping, sessions, uptime.", outgoing: false, time: "09:45"),
                ]
            ),
            Chat(
                id: 2,
                name: "Alina Morozova",
                handle: "@alinam",
                isGroup: false,
                online: true,
                tintHex: 0xE4585B,
                preview: "Sent the build to TestFlight, check it",
                time: "12:18",
                unread: 1,
                pinned: false,
                muted: false,
                messages: [
                    AppState.message("Did the new theme land in the nightly?", outgoing: false, time: "12:14"),
                    AppState.message("Yes — Syncgram Night is the default now, accent 4E6CEC.", outgoing: true, time: "12:15"),
                    AppState.message("The outgoing bubbles look so much better in periwinkle than in gold.", outgoing: false, time: "12:16"),
                    AppState.message("Sent the build to TestFlight, check it", outgoing: false, time: "12:18"),
                ]
            ),
            Chat(
                id: 3,
                name: "Design Crew",
                handle: "@designcrew",
                isGroup: true,
                online: false,
                tintHex: 0x55C98A,
                preview: "Max: icon reads well at 60 pt",
                time: "11:52",
                unread: 4,
                pinned: true,
                muted: false,
                messages: [
                    AppState.message("New app icon is up — periwinkle square, white plane, two sync arrows.", outgoing: false, time: "11:40"),
                    AppState.message("Checked it at 180, 120 and 60. Still reads.", outgoing: true, time: "11:44"),
                    AppState.message("Max: icon reads well at 60 pt", outgoing: false, time: "11:52"),
                ]
            ),
            Chat(
                id: 4,
                name: "Max Volkov",
                handle: "@mvolkov",
                isGroup: false,
                online: true,
                tintHex: 0x9B6CF2,
                preview: "Ping is 42 ms from Moscow, solid",
                time: "10:07",
                unread: 0,
                pinned: false,
                muted: false,
                messages: [
                    AppState.message("How is the latency on the new DC?", outgoing: false, time: "10:02"),
                    AppState.message("Ping is 42 ms from Moscow, solid", outgoing: false, time: "10:07"),
                    AppState.message("Upload stays green even on LTE.", outgoing: true, time: "10:08"),
                ]
            ),
            Chat(
                id: 5,
                name: "Kira Sokolova",
                handle: "@kira",
                isGroup: false,
                online: false,
                tintHex: 0x2AB7CA,
                preview: "You: the folder tabs are in",
                time: "Yesterday",
                unread: 0,
                pinned: false,
                muted: true,
                messages: [
                    AppState.message("Can we get folders on the main screen like the Qt dashboard?", outgoing: false, time: "18:20"),
                    AppState.message("Already there — All, Unread, Groups, Personal.", outgoing: true, time: "18:26"),
                    AppState.message("You: the folder tabs are in", outgoing: true, time: "18:27"),
                ]
            ),
            Chat(
                id: 6,
                name: "Dev Ops",
                handle: "@devops",
                isGroup: true,
                online: false,
                tintHex: 0xE7B55A,
                preview: "Build 2609 uploaded to TestFlight",
                time: "Yesterday",
                unread: 0,
                pinned: false,
                muted: false,
                messages: [
                    AppState.message("Build 2609 uploaded to TestFlight", outgoing: false, time: "21:02"),
                    AppState.message("Notes: Syncgram display name, new icon set, syncgram:// scheme.", outgoing: false, time: "21:02"),
                    AppState.message("Nice. Waiting on review now.", outgoing: true, time: "21:10"),
                ]
            ),
        ]
    }
}
