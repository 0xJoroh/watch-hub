import SwiftUI

struct SearchScreen: View {
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()
                emptyStateView
                Spacer()
            }
            .frame(maxWidth: .infinity)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Discover")
            .searchable(text: $searchText, prompt: "Search movies, shows, anime...")
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 48))
                .foregroundStyle(Color.accentIndigo.opacity(0.5))
            Text("Find Something to Watch")
                .font(.title3).fontWeight(.semibold)
            Text("Search for movies, TV shows, or anime\nand add them to your watchlist.")
                .font(.subheadline)
                .foregroundStyle(Color.subtitleGray)
                .multilineTextAlignment(.center)
        }
        .padding(32)
    }
}
