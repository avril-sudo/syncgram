import SwiftUI

/// Syncthekey Qt palette (qt/Theme.qml), ported 1:1 to SwiftUI.
enum SG {
    static let bg = Color(hex: 0x090B10)
    static let surface = Color(hex: 0x12151C)
    static let surfaceHover = Color(hex: 0x171B23)
    static let input = Color(hex: 0x0C0F14)
    static let border = Color(hex: 0x1F252F)
    static let hairline = Color(hex: 0x191E27)

    static let accent = Color(hex: 0x4E6CEC)
    static let accentHover = Color(hex: 0x6480F8)
    static let accentSoft = Color(hex: 0x1E284A)

    static let text = Color(hex: 0xF2F4F8)
    static let textSoft = Color(hex: 0xD8DEE9)
    static let muted = Color(hex: 0x878F9E)
    static let dim = Color(hex: 0x5C6472)
    static let warn = Color(hex: 0xE4585B)
    static let ok = Color(hex: 0x55C98A)

    /// One rounding everywhere, like Theme.qml's `radius`.
    static let radius: CGFloat = 5
    /// Unchecked switch track (Switch.qml `#232933`).
    static let switchTrack = Color(hex: 0x232933)

    /// Toast and chip tones (Toast.qml toneBg).
    static let infoToneBg = Color(hex: 0x1B2547)
    static let okToneBg = Color(hex: 0x163026)
    static let warnToneBg = Color(hex: 0x3A1D22)

    static let accentChoices: [Color] = [
        Color(hex: 0x4E6CEC),
        Color(hex: 0x55C98A),
        Color(hex: 0xE4585B),
        Color(hex: 0xE7B55A),
    ]
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: alpha
        )
    }
}

extension Font {
    /// PostScript names from the bundled Rubik-Regular.ttf / Rubik-SemiBold.ttf.
    static func sg(_ size: CGFloat, semibold: Bool = false) -> Font {
        .custom(semibold ? "Rubik-SemiBold" : "Rubik-Regular", size: size)
    }
}

extension Animation {
    /// Qt: `NumberAnimation { duration: 90; easing.type: Easing.OutCubic }`.
    static let sgPress = Animation.easeOut(duration: 0.09)
    /// Qt: `ColorAnimation { duration: 160 }`.
    static let sgColor = Animation.easeOut(duration: 0.16)
    /// Qt: `NumberAnimation { duration: 220; easing.type: Easing.OutCubic }`.
    static let sgToggle = Animation.easeOut(duration: 0.22)
    /// Qt: toast slide / fade.
    static let sgToastIn = Animation.easeOut(duration: 0.26)
    static let sgToastOut = Animation.easeOut(duration: 0.2)
    /// Bouncy spring for message bubbles and tab selection.
    static let sgSpring = Animation.spring(response: 0.42, dampingFraction: 0.78)
    static let sgSnappy = Animation.spring(response: 0.3, dampingFraction: 0.82)
}
