import SwiftUI

struct HomeScreen: View {
    @EnvironmentObject var store: WatchlistStore

    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 24) {
                    HeroCarouselSection(items: SampleData.trending)
                    QuickFilterBar()
                    UpcomingReleasesSection(items: SampleData.upcoming)
                    TrendingNowSection(items: SampleData.trending)
                    ContinueWatchingSection(items: SampleData.continueWatching)
                    Spacer(minLength: 40)
                }
                .padding(.top, 8)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("WatchHub")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}
