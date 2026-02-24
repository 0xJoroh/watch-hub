import SwiftUI

struct DetailCastSection: View {
    let cast: [CastMember]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "person.2.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.accentCyan)
                Text("Cast")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
            }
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
        VStack(spacing: 7) {
            profileImage
            Text(member.name)
                .font(.caption.weight(.bold))
                .foregroundStyle(.white)
                .lineLimit(2)
                .multilineTextAlignment(.center)
            Text(member.character)
                .font(.caption2)
                .foregroundStyle(Color.subtitleGray)
                .lineLimit(1)
        }
        .frame(width: 76)
    }

    private var profileImage: some View {
        Group {
            if let url = member.profileURL.flatMap(URL.init) {
                AsyncImage(url: url) { phase in
                    if case .success(let img) = phase {
                        img.resizable().scaledToFill()
                            .frame(width: 72, height: 72)
                            .clipShape(Circle())
                    } else {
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
            .fill(LinearGradient.purpleCyan.opacity(0.3))
            .frame(width: 72, height: 72)
            .overlay(
                Image(systemName: "person.fill")
                    .foregroundStyle(.white.opacity(0.5))
                    .font(.title3)
            )
            .overlay(Circle().stroke(Color.white.opacity(0.08), lineWidth: 0.8))
    }
}
