import ImageIO
import SwiftUI

struct ProfileQRCodeView: View {
  let profile: ApertureProfile

  private var qrCode: CGImage? {
    guard let data = profile.profileQrImage,
          let source = CGImageSourceCreateWithData(data as CFData, nil)
    else {
      return nil
    }

    return CGImageSourceCreateImageAtIndex(source, 0, nil)
  }

  var body: some View {
    VStack(spacing: 8) {
      Text("@\(profile.username)")
        .font(.headline)
        .lineLimit(1)

      if let qrCode {
        Image(decorative: qrCode, scale: 1)
          .interpolation(.none)
          .resizable()
          .scaledToFit()
          .padding(8)
          .background(.white)
          .clipShape(RoundedRectangle(cornerRadius: 8))
      } else {
        Text("No se pudo crear el QR.")
          .font(.caption)
      }

      Text("Escanea para ver el perfil")
        .font(.caption2)
        .foregroundStyle(.secondary)
    }
    .padding()
    .navigationTitle("Mi perfil")
  }
}
