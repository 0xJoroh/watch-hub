import SwiftUI

struct DetailCastSection: View {
    let cast: [CastMember]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Cast", systemImage: "person.2.fill")
                .font(.headline)
                .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(cast) { member in
                        CastCard(member: member)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }
}

struct CastCard: View {
    let member: CastMember

    var body: some View {
        VStack(spacing: 6) {
            profileImage
            Text(member.name)
                .font(.caption.bold())
                .lineLimit(2)
                .multilineTextAlignment(.center)
            Text(member.character)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .frame(width: 76)
    }

    private var profileImage: some View {
        Group {
            if let url = member.profileURL.flatMap(URL.init) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let img):
                        img.resizable().scaledToFill()
                            .frame(width: 72, height: 72)
                            .clipShape(Circle())
                    default:
                        placeholderCircle
                    }
                }
            } else {
                placeholderCircle
            }
        }
    }

    private var placeholderCircle: some View {
        Circle()
            .fill(LinearGradient(colors: [Color.accentIndigo.opacity(0.4), Color.accentCyan.opacity(0.3)],
                                 startPoint: .topLeading, endPoint: .bottomTrailing))
            .frame(width: 72, height: 72)
            .overlay(
                Image(systemName: "person.fill")
                    .foregroundStyle(.white.opacity(0.6))
                    .font(.title3)
            )
    }
}
