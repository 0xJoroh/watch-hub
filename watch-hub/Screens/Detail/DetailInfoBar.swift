import SwiftUI

struct DetailInfoBar: View {
    let detail: MediaDetail

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(chips, id: \.label) { chip in
                    infoChip(icon: chip.icon, label: chip.label, value: chip.value)
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private struct Chip { let icon: String; let label: String; let value: String }

    private var chips: [Chip] {
        var result: [Chip] = []
        if !detail.item.releaseDateFormatted.isEmpty, detail.item.releaseDateFormatted != "TBA" {
            result.append(.init(icon: "calendar", label: "Release", value: detail.item.releaseDateFormatted))
        }
        if let rt = detail.runtimeFormatted {
            result.append(.init(icon: "clock", label: "Runtime", value: rt))
        }
        if let seasons = detail.numberOfSeasons {
            result.append(.init(icon: "tv", label: "Seasons", value: "\(seasons)"))
        }
        if let eps = detail.numberOfEpisodes {
            result.append(.init(icon: "list.number", label: "Episodes", value: "\(eps)"))
        }
        for genre in detail.genres.prefix(3) {
            result.append(.init(icon: "tag", label: "Genre", value: genre))
        }
        return result
    }

    private func infoChip(icon: String, label: String, value: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(Color.accentIndigo)
            Text(value)
                .font(.caption.bold())
                .foregroundStyle(.primary)
                .lineLimit(1)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius))
    }
}
