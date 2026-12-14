import SwiftUI

struct WatchHomeView: View {
  @EnvironmentObject private var connectivity: WatchConnectivityStore

  var body: some View {
    NavigationStack {
      Group {
        if let profile = connectivity.profile {
          profileContent(profile)
        } else {
          ContentUnavailableView(
            "Abre Aperture en tu iPhone",
            systemImage: "iphone",
            description: Text("Inicia sesión para sincronizar tu perfil.")
          )
        }
      }
      .navigationTitle("Aperture")
    }
  }

  private func profileContent(_ profile: ApertureProfile) -> some View {
    ScrollView {
      VStack(spacing: 8) {
        avatar(for: profile)
          .frame(width: 56, height: 56)

        Text(profile.fullName)
          .font(.headline)
          .lineLimit(1)

        Text("@\(profile.username)")
          .font(.caption)
          .foregroundStyle(.secondary)
          .lineLimit(1)

        HStack(spacing: 16) {
          stat(value: profile.posts, label: "Posts")
          stat(value: profile.followers, label: "Seguidores")
        }
        .padding(.vertical, 4)

        NavigationLink {
          ProfileQRCodeView(profile: profile)
        } label: {
          Label("Mi QR", systemImage: "qrcode")
        }
      }
      .padding(.horizontal, 8)
    }
  }

  @ViewBuilder
  private func avatar(for profile: ApertureProfile) -> some View {
    if let url = URL(string: profile.avatarUrl), !profile.avatarUrl.isEmpty {
      AsyncImage(url: url) { image in
        image.resizable().scaledToFill()
      } placeholder: {
        avatarPlaceholder(for: profile)
      }
      .clipShape(Circle())
    } else {
      avatarPlaceholder(for: profile)
    }
  }

  private func avatarPlaceholder(for profile: ApertureProfile) -> some View {
    Circle()
      .fill(Color.gray.opacity(0.35))
      .overlay {
        Text(String(profile.username.prefix(1)).uppercased())
          .font(.title2.bold())
      }
  }

  private func stat(value: Int, label: String) -> some View {
    VStack(spacing: 2) {
      Text(value.formatted())
        .font(.caption.bold())
      Text(label)
        .font(.caption2)
        .foregroundStyle(.secondary)
    }
  }
}
