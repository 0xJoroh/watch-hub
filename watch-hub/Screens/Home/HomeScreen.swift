import SwiftUI

struct HomeScreen: View {
    @EnvironmentObject var store: WatchlistStore
    @EnvironmentObject var mediaVM: MediaViewModel

    var body: some View {
        NavigationStack {
            Group {
                if mediaVM.isLoadingHome && mediaVM.trending.isEmpty {
                    loadingView
                } else {
                    contentScroll
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("WatchHub")
            .navigationBarTitleDisplayMode(.large)
            .task { await mediaVM.loadHome() }
        }
    }

    private var loadingView: some View {
        VStack(spacing: 16) {
            Spacer()
            ProgressView().scaleEffect(1.4)
            Text("Fetching latest titles…")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private var contentScroll: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 24) {
                HeroCarouselSection(items: mediaVM.trending)
                QuickFilterBar()
                UpcomingReleasesSection(items: mediaVM.upcoming)
                TrendingNowSection(items: mediaVM.trending)
                ContinueWatchingSection(items: store.watchlist)
                Spacer(minLength: 40)
            }
            .padding(.top, 8)
        }
    }
}
