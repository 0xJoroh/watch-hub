import SwiftUI

struct MagicLinkScreen: View {
    @EnvironmentObject var auth: AuthManager
    @State private var pulse = false

    var body: some View {
        ZStack {
            AppTheme.bg.ignoresSafeArea()
            VStack(spacing: 32) {
                Spacer()
                iconArea
                textArea
                openMailButton
                skipButton
                Spacer()
                backButton
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 40)
        }
    }

    private var iconArea: some View {
        ZStack {
            Circle()
                .fill(Color.accentGold.opacity(0.08))
                .frame(width: 130, height: 130)
                .scaleEffect(pulse ? 1.12 : 1.0)
                .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: pulse)
            Circle()
                .fill(Color.accentGold.opacity(0.15))
                .frame(width: 90, height: 90)
            Image(systemName: "envelope.open.fill")
                .font(.system(size: 38))
                .foregroundStyle(LinearGradient.warmGlow)
        }
        .onAppear { pulse = true }
    }

    private var textArea: some View {
        VStack(spacing: 12) {
            Text("Check your inbox")
                .font(.system(size: 24, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            Text("We sent a magic link to")
                .font(.subheadline)
                .foregroundStyle(Color.textSecondary)
            Text(auth.email)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Color.accentGold)
        }
    }

    private var openMailButton: some View {
        Button {
            if let url = URL(string: "message://") {
                UIApplication.shared.open(url)
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "envelope.fill")
                Text("Open Mail App")
                    .font(.headline.weight(.bold))
            }
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(LinearGradient.warmGlow, in: Capsule())
        }
    }

    // For demo: skip right to authenticated
    private var skipButton: some View {
        Button(action: auth.confirmMagicLink) {
            HStack(spacing: 6) {
                if auth.isLoading { ProgressView().tint(.white).scaleEffect(0.7) }
                Text("I've confirmed (demo)")
                    .font(.subheadline.weight(.medium))
            }
            .foregroundStyle(Color.accentGold)
        }
    }

    private var backButton: some View {
        Button {
            withAnimation { auth.authState = .signIn; auth.magicLinkSent = false }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "arrow.left")
                Text("Back to Sign In")
            }
            .font(.subheadline)
            .foregroundStyle(Color.textSecondary)
        }
    }
}
