import SwiftUI

// MARK: - Color Palette
extension Color {
    // Primary accent — electric violet
    static let accentIndigo  = Color(red: 0.47, green: 0.27, blue: 1.00)
    static let accentPurple  = Color(red: 0.62, green: 0.20, blue: 0.95)
    static let accentCyan    = Color(red: 0.18, green: 0.92, blue: 0.82)
    static let accentRose    = Color(red: 1.00, green: 0.25, blue: 0.55)

    // Surfaces
    static let surfacePrimary   = Color(red: 0.05, green: 0.05, blue: 0.10)
    static let surfaceCard      = Color(red: 0.11, green: 0.11, blue: 0.18)
    static let subtitleGray     = Color(red: 0.55, green: 0.55, blue: 0.65)

    // Gradients helpers
    static let gradientStart    = Color(red: 0.47, green: 0.27, blue: 1.00)
    static let gradientMid      = Color(red: 0.62, green: 0.20, blue: 0.95)
    static let gradientEnd      = Color(red: 0.18, green: 0.92, blue: 0.82)
}

extension LinearGradient {
    static let accentGradient = LinearGradient(
        colors: [.gradientStart, .gradientEnd],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let purpleCyan = LinearGradient(
        colors: [.accentPurple, .accentCyan],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let cardGradient = LinearGradient(
        colors: [Color.white.opacity(0.07), Color.white.opacity(0.02)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Theme Constants
struct AppTheme {
    static let cornerRadius: CGFloat       = 20
    static let cardCornerRadius: CGFloat   = 16
    static let smallCornerRadius: CGFloat  = 10
    static let spacing: CGFloat            = 18
    static let compactSpacing: CGFloat     = 10
}

// MARK: - Glass Card Modifier
struct GlassCardModifier: ViewModifier {
    var cornerRadius: CGFloat = AppTheme.cardCornerRadius
    var padding: CGFloat = 0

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
