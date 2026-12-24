import SwiftUI

enum KPTheme {
    static let obsidian = Color(red: 0.031, green: 0.031, blue: 0.047)
    static let charcoal = Color(red: 0.078, green: 0.078, blue: 0.102)
    static let elevated = Color(red: 0.118, green: 0.114, blue: 0.145)
    static let glass = Color.white.opacity(0.07)
    static let stroke = Color.white.opacity(0.12)
    static let gold = Color(red: 0.910, green: 0.816, blue: 0.580)
    static let goldDeep = Color(red: 0.780, green: 0.655, blue: 0.365)
    static let violet = Color(red: 0.620, green: 0.490, blue: 0.980)
    static let ice = Color(red: 0.780, green: 0.820, blue: 0.980)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.64)
    static let textMuted = Color.white.opacity(0.42)
    static let danger = Color(red: 0.95, green: 0.42, blue: 0.48)
    static let success = Color(red: 0.45, green: 0.82, blue: 0.62)

    static let backgroundGradient = LinearGradient(
        colors: [
            Color(red: 0.055, green: 0.047, blue: 0.078),
            obsidian,
            Color(red: 0.039, green: 0.035, blue: 0.055)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let goldGradient = LinearGradient(
        colors: [gold, goldDeep],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let accentGradient = LinearGradient(
        colors: [gold, violet],
        startPoint: .leading,
        endPoint: .trailing
    )
}

struct KPBackground: View {
    var body: some View {
        ZStack {
            KPTheme.backgroundGradient
            RadialGradient(
                colors: [KPTheme.violet.opacity(0.18), .clear],
                center: .topTrailing,
                startRadius: 20,
                endRadius: 420
            )
            RadialGradient(
                colors: [KPTheme.gold.opacity(0.10), .clear],
                center: .bottomLeading,
                startRadius: 10,
                endRadius: 380
            )
        }
        .ignoresSafeArea()
    }
}

struct GlassCard<Content: View>: View {
    var padding: CGFloat = 16
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(KPTheme.glass)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(KPTheme.stroke, lineWidth: 1)
                    )
            )
    }
}

struct GoldButtonStyle: ButtonStyle {
    var filled: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(filled ? KPTheme.obsidian : KPTheme.gold)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(filled ? AnyShapeStyle(KPTheme.goldGradient) : AnyShapeStyle(Color.clear))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(KPTheme.gold.opacity(filled ? 0 : 0.7), lineWidth: 1)
                    )
            )
            .opacity(configuration.isPressed ? 0.82 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct VioletButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Color.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(KPTheme.violet.opacity(0.92))
            )
            .opacity(configuration.isPressed ? 0.82 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

extension View {
    func kpScreen() -> some View {
        self
            .background(KPBackground())
            .preferredColorScheme(.dark)
            .tint(KPTheme.gold)
    }
}
