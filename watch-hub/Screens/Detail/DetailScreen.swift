import SwiftUI

struct DetailScreen: View {
    let item: MediaItem
    @StateObject private var vm = DetailViewModel()
    @EnvironmentObject var store: WatchlistStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color(red: 0.05, green: 0.05, blue: 0.10).ignoresSafeArea()
            Group {
                if vm.isLoading { loadingView }
                else if let detail = vm.detail { contentView(detail: detail) }
                else if vm.error != nil { errorView }
            }
            // Floating back button
            Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(.ultraThinMaterial, in: Circle())
            }
            .padding(.leading, 18)
            .padding(.top, 56)
        }
        .navigationBarHidden(true)
        .task { await vm.load(item: item) }
    }

    // MARK: - Loading
    private var loadingView: some View {
        VStack(spacing: 18) {
            Spacer()
            ProgressView().tint(Color.accentCyan).scaleEffect(1.3)
            Text("Loading…").font(.subheadline).foregroundStyle(Color.subtitleGray)
            Spacer()
        }
    }

    // MARK: - Error
    private var errorView: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.largeTitle).foregroundStyle(.orange)
            Text(vm.error ?? "Unknown error").font(.subheadline).foregroundStyle(Color.subtitleGray)
            Button("Try Again") { Task { await vm.reload(item: item) } }
                .buttonStyle(.borderedProminent)
                .tint(Color.accentIndigo)
        }
        .padding(32)
    }

    // MARK: - Content
    private func contentView(detail: MediaDetail) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                DetailHeroSection(detail: detail)
                    .environmentObject(store)
                VStack(alignment: .leading, spacing: 24) {
                    DetailInfoBar(detail: detail)
                    if !detail.item.overview.isEmpty {
                        DetailOverviewSection(overview: detail.item.overview, tagline: detail.tagline)
                            .padding(.horizontal, 20)
                    }
                    if !detail.cast.isEmpty {
                        DetailCastSection(cast: detail.cast)
                    }
                    if !detail.seasons.isEmpty {
                        DetailSeasonsSection(seasons: detail.seasons)
                            .padding(.horizontal, 20)
                    }
                    Spacer(minLength: 100)
                }
                .padding(.top, 20)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .ignoresSafeArea(edges: .top)
    }
}
