import SwiftUI

struct OnboardingScreen: View {
    @EnvironmentObject var auth: AuthManager
    @State private var page = 0

    private let pages: [(icon: String, title: String, sub: String)] = [
        ("film.stack.fill", "Discover", "Browse trending movies, TV shows,\nand anime all in one place."),
        ("bookmark.fill", "Track", "Build your personal watchlist\nand never miss a release."),
        ("bell.badge.fill", "Stay Notified", "Get alerts when new episodes\nof your favorites drop.")
    ]

    var body: some View {
        ZStack {
            AppTheme.bg.ignoresSafeArea()
            VStack(spacing: 0) {
                Spacer()
                cardContent
                Spacer()
                pageIndicator
                actionButton
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
        }
    }

    private var cardContent: some View {
        VStack(spacing: 28) {
            ZStack {
                Circle()
                    .fill(Color.accentGold.opacity(0.10))
                    .frame(width: 120, height: 120)
                Image(systemName: pages[page].icon)
                    .font(.system(size: 48))
                    .foregroundStyle(LinearGradient.warmGlow)
            }
            VStack(spacing: 12) {
                Text(pages[page].title)
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text(pages[page].sub)
                    .font(.body)
                    .foregroundStyle(Color.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: page)
    }

    private var pageIndicator: some View {
        HStack(spacing: 8) {
            ForEach(0..<pages.count, id: \.self) { i in
                Capsule()
                    .fill(i == page ? Color.accentGold : Color.white.opacity(0.18))
                    .frame(width: i == page ? 24 : 8, height: 8)
                    .animation(.spring(response: 0.3), value: page)
            }
        }
        .padding(.bottom, 32)
    }

    private var actionButton: some View {
        VStack(spacing: 12) {
            Button {
                if page < pages.count - 1 {
                    withAnimation { page += 1 }
                } else {
                    auth.finishOnboarding()
                }
            } label: {
                Text(page < pages.count - 1 ? "Next" : "Get Started")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(LinearGradient.warmGlow, in: Capsule())
            }

            if page == pages.count - 1 {
                Button(action: auth.continueAsGuest) {
                    HStack(spacing: 6) {
                        Image(systemName: "person.crop.circle.dashed").font(.subheadline)
                        Text("Continue as Guest").font(.subheadline.weight(.semibold))
                    }
                    .foregroundStyle(Color.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.white.opacity(0.05), in: Capsule())
                }
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .animation(.easeInOut(duration: 0.25), value: page)
    }
}
