import SwiftUI

struct DetailSeasonsSection: View {
    let seasons: [TVSeason]
    @State private var selectedSeason: TVSeason?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Seasons", systemImage: "list.bullet.rectangle")
                .font(.headline)
                .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(seasons) { season in
                        SeasonCard(season: season, isSelected: selectedSeason?.id == season.id)
                            .onTapGesture {
                                withAnimation(.spring(response: 0.3)) {
                                    selectedSeason = selectedSeason?.id == season.id ? nil : season
                                }
                            }
                    }
                }
                .padding(.horizontal, 20)
            }

            if let season = selectedSeason {
                seasonDetail(season)
                    .padding(.horizontal, 20)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }

    private func seasonDetail(_ season: TVSeason) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(season.name)
                .font(.subheadline.bold())
            HStack(spacing: 16) {
                Label("\(season.episodeCount) episodes", systemImage: "play.rectangle.on.rectangle")
                    .font(.caption).foregroundStyle(.secondary)
                if let date = season.airDate {
                    Label(season.airDateFormatted, systemImage: "calendar")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius))
    }
}

struct SeasonCard: View {
    let season: TVSeason
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 6) {
            posterView
            Text(season.name)
                .font(.caption.bold())
                .lineLimit(1)
            Text("\(season.episodeCount) eps")
                .font(.caption2).foregroundStyle(.secondary)
        }
        .frame(width: 90)
        .padding(8)
        .background(isSelected ? Color.accentIndigo.opacity(0.12) : Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius)
                .strokeBorder(isSelected ? Color.accentIndigo : Color.clear, lineWidth: 1.5)
        )
    }

    private var posterView: some View {
        Group {
            if let url = season.posterURL.flatMap(URL.init) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let img):
                        img.resizable().scaledToFill()
                            .frame(width: 74, height: 100)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    default:
                        fallbackPoster
                    }
                }
            } else {
                fallbackPoster
            }
        }
    }

    private var fallbackPoster: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color(.systemFill))
            .frame(width: 74, height: 100)
            .overlay(
                Image(systemName: "tv").foregroundStyle(.secondary)
            )
    }
}
