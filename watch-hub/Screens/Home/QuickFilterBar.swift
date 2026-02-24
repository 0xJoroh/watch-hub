import SwiftUI

struct QuickFilterBar: View {
    @State private var selected: MediaType? = nil

    private let filters: [(String, MediaType?, String)] = [
        ("All", nil, "sparkles"),
        ("Movies", .movie, "film"),
        ("TV Shows", .tvShow, "tv"),
        ("Anime", .anime, "sparkles.tv"),
    ]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(filters, id: \.0) { label, type, icon in
                    FilterChip(
                        label: label,
                        icon: icon,
                        isSelected: selected == type
                    ) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selected = type
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

struct FilterChip: View {
    let label: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.caption)
                Text(label)
                    .font(.subheadline).fontWeight(.medium)
            }
            .foregroundStyle(isSelected ? .white : .primary)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                isSelected ? AnyShapeStyle(LinearGradient.accentGradient) : AnyShapeStyle(Color(.secondarySystemGroupedBackground))
            )
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
