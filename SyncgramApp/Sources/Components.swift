import SwiftUI
import UIKit

// MARK: - Button

/// Syncthekey `Btn.qml`: 32 pt high, radius 5, 1 px border, press scale 0.96.
struct SGButtonStyle: ButtonStyle {
    var primary: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        SGBody(configuration: configuration, primary: primary)
    }

    private struct SGBody: View {
        let configuration: ButtonStyleConfiguration
        let primary: Bool
        @EnvironmentObject private var state: AppState
        @State private var hovered = false

        private var fill: Color {
            if primary {
                if configuration.isPressed || hovered { return state.accentHover }
                return state.accent
            }
            return configuration.isPressed ? SG.accentSoft : (hovered ? SG.surfaceHover : SG.input)
        }

        private var stroke: Color {
            if primary { return .clear }
            return configuration.isPressed || hovered ? state.accent : SG.border
        }

        var body: some View {
            configuration.label
                .font(.sg(14, semibold: true))
                .foregroundStyle(primary ? Color.white : SG.textSoft)
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity)
                .frame(height: 32)
                .background(
                    RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                        .fill(fill)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                        .strokeBorder(stroke, lineWidth: 1)
                )
                .scaleEffect(configuration.isPressed ? 0.96 : 1)
                .animation(.sgPress, value: configuration.isPressed)
                .animation(.sgColor, value: hovered)
                .onHover { hovered = $0 }
        }
    }
}

/// Small square icon button (header actions).
struct SGIconButton: View {
    let systemName: String
    var size: CGFloat = 36
    let action: () -> Void

    var body: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred(intensity: 0.7)
            action()
        } label: {
            Image(systemName: systemName)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(SG.textSoft)
                .frame(width: size, height: size)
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
    }
}

struct SGIconButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.sgPress, value: configuration.isPressed)
    }
}

// MARK: - Switch

/// Syncthekey `Switch.qml`: track 40x22, radius 11, thumb 18, 220 ms slide.
struct SGSwitch: View {
    @Binding var isOn: Bool
    @EnvironmentObject private var state: AppState

    var body: some View {
        ZStack(alignment: isOn ? .trailing : .leading) {
            Capsule()
                .fill(isOn ? state.accent : SG.switchTrack)
                .overlay(
                    Capsule().strokeBorder(isOn ? Color.clear : SG.border, lineWidth: 1)
                )
            Circle()
                .fill(isOn ? Color.white : SG.muted)
                .frame(width: 18, height: 18)
                .padding(2)
                .shadow(color: isOn ? state.accent.opacity(0.45) : .clear, radius: 4, x: 0, y: 1)
        }
        .frame(width: 40, height: 22)
        .contentShape(Rectangle())
        .onTapGesture {
            UIImpactFeedbackGenerator(style: .light).impactOccurred(intensity: 0.6)
            withAnimation(.sgToggle) { isOn.toggle() }
        }
        .animation(.sgToggle, value: isOn)
    }
}

// MARK: - Field

/// Syncthekey `Field.qml`: input fill, 1 px border, accent border + soft ring on focus.
struct SGField: View {
    let placeholder: String
    @Binding var text: String
    var systemImage: String = "magnifyingglass"
    var focused: FocusState<Bool>.Binding? = nil
    var onSubmit: (() -> Void)? = nil

    private var isFocused: Bool { focused?.wrappedValue ?? false }

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(isFocused ? state.accent : state.accent.opacity(0.72))
                .frame(width: 16)

            Group {
                if let focused {
                    TextField("", text: $text, prompt: Text(placeholder).foregroundColor(SG.dim))
                        .focused(focused)
                } else {
                    TextField("", text: $text, prompt: Text(placeholder).foregroundColor(SG.dim))
                }
            }
            .font(.sg(14))
            .foregroundStyle(SG.text)
            .tint(state.accent)
            .submitLabel(.send)
            .onSubmit { onSubmit?() }

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(SG.muted)
                }
                .buttonStyle(.plain)
                .transition(.opacity.combined(with: .scale(scale: 0.6)))
            }
        }
        .padding(.horizontal, 12)
        .frame(height: 42)
        .background(
            RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                .fill(SG.input)
        )
        .overlay(
            RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                .strokeBorder(isFocused ? state.accent : SG.border, lineWidth: 1)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .strokeBorder(state.accent.opacity(isFocused ? 0.22 : 0), lineWidth: 3)
                .padding(-3)
        )
        .animation(.sgColor, value: isFocused)
        .animation(.sgColor, value: text.isEmpty)
    }

    @EnvironmentObject private var state: AppState
}

// MARK: - Card

struct SGCard<Content: View>: View {
    var padding: CGFloat = 14
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                    .fill(SG.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                    .strokeBorder(SG.border, lineWidth: 1)
            )
    }
}

// MARK: - Caption / section label

struct SGCaption: View {
    let text: String
    var body: some View {
        Text(text.uppercased())
            .font(.sg(11, semibold: true))
            .kerning(0.7)
            .foregroundStyle(SG.dim)
            .padding(.horizontal, 4)
    }
}

// MARK: - Pulsing dot

/// The Syncthekey dashboard's live dot: soft halo that breathes.
struct PulseDot: View {
    var color: Color = SG.ok
    var size: CGFloat = 8
    var active: Bool = true

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: !active)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let pulse: Double = active ? (0.5 + 0.5 * sin(t * 3.2)) : 0.0
            let halo = size + 10 + CGFloat(6.0 * pulse)
            ZStack {
                Circle()
                    .fill(color.opacity(0.18 + 0.22 * pulse))
                    .frame(width: halo, height: halo)
                Circle()
                    .fill(color)
                    .frame(width: size, height: size)
                    .shadow(color: color.opacity(0.7), radius: 4)
            }
            .frame(width: size + 18, height: size + 18)
        }
    }
}

// MARK: - Avatar

struct SGAvatar: View {
    let chat: AppState.Chat
    var size: CGFloat = 40

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [chat.tint, chat.tint.opacity(0.55)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text(chat.initials)
                .font(.sg(size * 0.36, semibold: true))
                .foregroundStyle(SG.text)
        }
        .frame(width: size, height: size)
        .overlay(
            Circle().strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
        )
        .overlay(alignment: .bottomTrailing) {
            if chat.online {
                Circle()
                    .fill(SG.ok)
                    .frame(width: size * 0.28, height: size * 0.28)
                    .overlay(Circle().strokeBorder(SG.bg, lineWidth: 2))
                    .offset(x: 1, y: 1)
            }
        }
    }
}

// MARK: - Toast

struct SGToast: Identifiable, Equatable {
    enum Kind: Int { case info, success, error }
    let id = UUID()
    let text: String
    let kind: Kind

    static func == (lhs: SGToast, rhs: SGToast) -> Bool { lhs.id == rhs.id }
}

/// Syncthekey `Toast.qml`: 48 pt card, 28 pt tone chip, slides from the right.
struct SGToastView: View {
    let toast: SGToast
    @EnvironmentObject private var state: AppState

    private var tone: Color {
        switch toast.kind {
        case .info: return state.accent
        case .success: return SG.ok
        case .error: return SG.warn
        }
    }

    private var toneBg: Color {
        switch toast.kind {
        case .info: return SG.infoToneBg
        case .success: return SG.okToneBg
        case .error: return SG.warnToneBg
        }
    }

    private var icon: String {
        switch toast.kind {
        case .info: return "bolt.fill"
        case .success: return "checkmark"
        case .error: return "exclamationmark"
        }
    }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(tone)
                .frame(width: 28, height: 28)
                .background(Circle().fill(tone.opacity(0.16)))
                .overlay(Circle().strokeBorder(tone.opacity(0.75), lineWidth: 1.5))

            Text(toast.text)
                .font(.sg(13.5))
                .foregroundStyle(SG.text)
                .lineLimit(2)

            Spacer(minLength: 4)
        }
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity, minHeight: 48)
        .background(
            RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                .fill(toneBg)
        )
        .overlay(
            RoundedRectangle(cornerRadius: SG.radius, style: .continuous)
                .strokeBorder(tone.opacity(0.55), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.55), radius: 18, x: 0, y: 10)
    }
}

// MARK: - Waveform (Sync dashboard)

/// Live sine trace, the Syncthekey dashboard's little heartbeat.
struct SGWaveform: View {
    var color: Color
    var active: Bool = true
    var amplitude: Double = 14

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: !active)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            Canvas { ctx, size in
                var path = Path()
                let mid = size.height / 2
                let steps = 64
                for i in 0...steps {
                    let x = size.width * CGFloat(i) / CGFloat(steps)
                    let p = Double(i) / Double(steps) * .pi * 2
                    let envelope = 0.35 + 0.65 * abs(sin(p * 0.5 + t * 0.9))
                    let y = mid + CGFloat(sin(p * 3.0 - t * 5.2) * envelope) * CGFloat(active ? amplitude : amplitude * 0.15)
                    if i == 0 { path.move(to: CGPoint(x: x, y: y)) }
                    else { path.addLine(to: CGPoint(x: x, y: y)) }
                }
                ctx.stroke(
                    path,
                    with: .linearGradient(
                        Gradient(colors: [color.opacity(0), color, color.opacity(0)]),
                        startPoint: .zero,
                        endPoint: CGPoint(x: size.width, y: 0)
                    ),
                    style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
                )
            }
        }
    }
}

// MARK: - Wave text

/// Per-character sine wave used on status labels ("подключение…").
struct SGWaveText: View {
    let text: String
    var size: CGFloat = 15
    var color: Color = SG.text
    var amplitude: CGFloat = 2.2
    var frequency: Double = 6
    var phaseStep: Double = 0.42

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let chars = Array(text)
            HStack(spacing: 0) {
                ForEach(chars.indices, id: \.self) { i in
                    Text(String(chars[i]))
                        .font(.sg(size))
                        .foregroundStyle(color)
                        .offset(y: amplitude * CGFloat(sin(t * frequency + Double(i) * phaseStep)))
                }
            }
        }
    }
}

// MARK: - Haptics

enum SGHaptic {
    static func tap() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred(intensity: 0.7)
    }

    static func medium() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}
