import SwiftUI

struct DetailScreen: View {
    let item: MediaItem
    @StateObject private var vm = DetailViewModel()
    @EnvironmentObject var store: WatchlistStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()
            if vm.isLoading {
                loadingView
            } else if let detail = vm.detail {
                contentView(detail: detail)
            } else if vm.error != nil {
                errorView
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(false)
        .task { await vm.load(item: item) }
    }

    // MARK: - Loading
    private var loadingView: some View {
        VStack(spacing: 16) {
            // Backdrop shimmer placeholder
            Rectangle()
                .fill(Color(.systemFill))
                .frame(height: 260)
                .ignoresSafeArea(edges: .top)
            Spacer()
            ProgressView()
            Text("Loading…").font(.subheadline).foregroundStyle(.secondary)
            Spacer()
        }
    }

    // MARK: - Error
    private var errorView: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.largeTitle).foregroundStyle(.orange)
            Text(vm.error ?? "Unknown error").font(.subheadline).foregroundStyle(.secondary)
            Button("Try Again") { Task { await vm.reload(item: item) } }
                .buttonStyle(.borderedProminent)
        }
        .padding(32)
    }

    // MARK: - Main Content
    private func contentView(detail: MediaDetail) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 0) {
                DetailHeroSection(detail: detail)
                    .environmentObject(store)
                VStack(spacing: 24) {
                    DetailInfoBar(detail: detail)
                    if !detail.item.overview.isEmpty {
                        DetailOverviewSection(overview: detail.item.overview, tagline: detail.tagline)
                    }
                    if !detail.cast.isEmpty {
                        DetailCastSection(cast: detail.cast)
                    }
                    if !detail.seasons.isEmpty {
                        DetailSeasonsSection(seasons: detail.seasons)
                    }
                    Spacer(minLength: 40)
                }
                .padding(.top, 20)
            }
        }
        .ignoresSafeArea(edges: .top)
    }
}
