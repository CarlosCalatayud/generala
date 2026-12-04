import SwiftUI

/// Bandera argentina: franjas celeste, blanca y celeste con el Sol de Mayo.
struct ArgentinaFlag: View {
    static let celeste = Color(red: 0.45, green: 0.67, blue: 0.87)
    static let sun = Color(red: 0.96, green: 0.71, blue: 0.05)

    var body: some View {
        VStack(spacing: 0) {
            Self.celeste
            Color.white
                .overlay {
                    GeometryReader { geometry in
                        Image(systemName: "sun.max.fill")
                            .resizable()
                            .scaledToFit()
                            .foregroundStyle(Self.sun)
                            .padding(geometry.size.height * 0.1)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
            Self.celeste
        }
        .aspectRatio(3 / 2, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(Color.black.opacity(0.12), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.15), radius: 4, y: 2)
        .accessibilityElement()
        .accessibilityLabel("Bandera de Argentina")
    }
}

#Preview {
    ArgentinaFlag().frame(width: 150).padding()
}
