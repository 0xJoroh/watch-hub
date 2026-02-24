import SwiftUI

extension Color {
    static let accentIndigo = Color(red: 0.38, green: 0.36, blue: 0.95)
    static let accentCyan = Color(red: 0.25, green: 0.82, blue: 0.88)
    static let surfacePrimary = Color("SurfacePrimary", bundle: nil)
    static let cardBackground = Color("CardBackground", bundle: nil)
    static let subtitleGray = Color(red: 0.55, green: 0.55, blue: 0.60)

    static let gradientStart = Color(red: 0.38, green: 0.36, blue: 0.95)
    static let gradientEnd = Color(red: 0.25, green: 0.82, blue: 0.88)
}

extension LinearGradient {
    static let accentGradient = LinearGradient(
        colors: [.gradientStart, .gradientEnd],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

struct AppTheme {
    static let cornerRadius: CGFloat = 16
    static let cardCornerRadius: CGFloat = 14
    static let smallCornerRadius: CGFloat = 10
    static let spacing: CGFloat = 16
    static let compactSpacing: CGFloat = 8
}
