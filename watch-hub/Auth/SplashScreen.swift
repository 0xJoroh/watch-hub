import SwiftUI

struct SplashScreen: View {
    @EnvironmentObject var auth: AuthManager
    @State private var logoScale: CGFloat = 0.6
    @State private var logoOpacity: Double = 0
    @State private var ringRotation: Double = 0

    var body: some View {
        ZStack {
            AppTheme.bg.ignoresSafeArea()
            radialGlow
            VStack(spacing: 20) {
                logoArea
                Text("WatchHub")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundStyle(LinearGradient.warmGlow)
                    .opacity(logoOpacity)
            }
        }
        .onAppear { animateIn() }
    }

    private var radialGlow: some View {
        Circle()
            .fill(
                RadialGradient(colors: [Color.accentGold.opacity(0.15), .clear],
                               center: .center, startRadius: 20, endRadius: 200)
            )
            .frame(width: 400, height: 400)
            .blur(radius: 30)
    }

    private var logoArea: some View {
        ZStack {
            Circle()
                .stroke(
                    AngularGradient(colors: [.accentGold, .accentAmber, .accentCoral, .accentGold], center: .center),
                    lineWidth: 3
                )
                .frame(width: 100, height: 100)
                .rotationEffect(.degrees(ringRotation))
            Image(systemName: "play.rectangle.fill")
                .font(.system(size: 40))
                .foregroundStyle(LinearGradient.warmGlow)
        }
        .scaleEffect(logoScale)
        .opacity(logoOpacity)
    }

    private func animateIn() {
        withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
            logoScale = 1.0
            logoOpacity = 1.0
        }
        withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
            ringRotation = 360
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            auth.finishSplash()
        }
    }
}
