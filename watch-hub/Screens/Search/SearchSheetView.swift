import SwiftUI

struct SearchSheetView: View {
    @EnvironmentObject var store: WatchlistStore
    @EnvironmentObject var mediaVM: MediaViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.05, blue: 0.10).ignoresSafeArea()
                VStack(spacing: 0) {
                    searchBar
                    Divider().background(Color.white.opacity(0.08))
                    searchBody
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.accentGold)
                }
            }
        }
        .onAppear { focused = true }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color.subtitleGray)
            TextField("Search movies, shows, anime…", text: $searchText)
                .foregroundStyle(.white)
                .tint(Color.accentGold)
                .focused($focused)
                .submitLabel(.search)
                .onChange(of: searchText) { _, q in mediaVM.search(query: q) }
            if !searchText.isEmpty {
                Button { searchText = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.subtitleGray)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.06))
    }

    @ViewBuilder
    private var searchBody: some View {
        if searchText.isEmpty {
            recentHint
        } else if mediaVM.isLoadingSearch {
            loadingView
        } else if mediaVM.searchResults.isEmpty {
            noResults
        } else {
            resultsList
        }
    }

    private var recentHint: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "film.stack")
                .font(.system(size: 48))
                .foregroundStyle(Color.subtitleGray.opacity(0.5))
            Text("Search for anything")
                .font(.subheadline).foregroundStyle(Color.subtitleGray)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private var loadingView: some View {
        VStack { Spacer(); ProgressView().tint(Color.accentCyan); Spacer() }
    }

    private var noResults: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "film.slash")
                .font(.system(size: 52)).foregroundStyle(Color.subtitleGray)
            Text("No results for \"\(searchText)\"")
                .font(.subheadline).foregroundStyle(Color.subtitleGray)
            Spacer()
        }
    }

    private var resultsList: some View {
        ScrollView {
            LazyVStack(spacing: 10) {
                ForEach(mediaVM.searchResults) { item in
                    NavigationLink(destination: DetailScreen(item: item)) {
                        SearchResultRow(item: item)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .padding(.bottom, 40)
        }
    }
}
