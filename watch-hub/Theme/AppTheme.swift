import SwiftUI

// MARK: - Color Palette — Warm Cinematic Gold
extension Color {
    // Primary accent — warm amber / gold
    static let accentGold    = Color(red: 1.00, green: 0.78, blue: 0.28)
    static let accentAmber   = Color(red: 0.96, green: 0.62, blue: 0.18)
    static let accentCoral   = Color(red: 1.00, green: 0.42, blue: 0.42)
    static let accentTeal    = Color(red: 0.30, green: 0.85, blue: 0.78)

    // Surfaces
    static let surfaceDark   = Color(red: 0.07, green: 0.07, blue: 0.09)
    static let surfaceCard   = Color(red: 0.12, green: 0.12, blue: 0.15)
    static let textSecondary = Color(red: 0.58, green: 0.58, blue: 0.65)

    // Legacy aliases so existing code doesn't break
    static let accentIndigo  = Color(red: 0.47, green: 0.27, blue: 1.00)
    static let accentPurple  = Color(red: 0.62, green: 0.20, blue: 0.95)
    static let accentCyan    = accentTeal
    static let accentRose    = accentCoral
    static let surfacePrimary = surfaceDark
    static let subtitleGray  = textSecondary
    static let gradientStart = accentGold
    static let gradientMid   = accentAmber
    static let gradientEnd   = accentTeal
}

extension LinearGradient {
    static let warmGlow = LinearGradient(
        colors: [.accentGold, .accentAmber],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let accentGradient = warmGlow
    static let purpleCyan = warmGlow
    static let cardGradient = LinearGradient(
        colors: [Color.white.opacity(0.06), Color.white.opacity(0.02)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let coralGlow = LinearGradient(
        colors: [.accentCoral, .accentAmber],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
}

// MARK: - Theme Constants
struct AppTheme {
    static let cornerRadius: CGFloat       = 22
    static let cardCornerRadius: CGFloat   = 18
    static let smallCornerRadius: CGFloat  = 12
    static let spacing: CGFloat            = 18
    static let compactSpacing: CGFloat     = 10
    static let bg = Color.surfaceDark
}

// MARK: - Glass Card Modifier
struct GlassCardModifier: ViewModifier {
    var cornerRadius: CGFloat = AppTheme.cardCornerRadius

    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(Color.white.opacity(0.10), lineWidth: 0.8)
                    }
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = AppTheme.cardCornerRadius) -> some View {
        modifier(GlassCardModifier(cornerRadius: cornerRadius))
    }
}
