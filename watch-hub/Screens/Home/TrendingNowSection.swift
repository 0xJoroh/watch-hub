import SwiftUI

// Kept for build compatibility — HomeScreen uses RankedRow inline
struct TrendingNowSection: View {
    let items: [MediaItem]
    var body: some View { EmptyView() }
}

struct TrendingRow: View {
    let item: MediaItem
    let rank: Int
    @EnvironmentObject var store: WatchlistStore
    var body: some View { EmptyView() }
}

struct TrendingRowNavigable: View {
    let item: MediaItem
    let rank: Int
    var body: some View { EmptyView() }
}
