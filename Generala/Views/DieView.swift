import SwiftUI

/// Cara de dado dibujada con puntos (decorativa: inicio y cabeceras de la tabla).
struct DieView: View {
    let value: Int

    var body: some View {
        RoundedRectangle(cornerRadius: 6, style: .continuous)
            .fill(Theme.dieFace)
            .overlay {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .strokeBorder(Theme.dieBorder, lineWidth: 1)
            }
            .overlay {
                Canvas { context, size in
                    let radius = min(size.width, size.height) * 0.095
                    for point in DieView.pipPositions(for: value) {
                        let center = CGPoint(x: point.x * size.width, y: point.y * size.height)
                        let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
                        context.fill(Path(ellipseIn: rect), with: .foreground)
                    }
                }
                .foregroundStyle(Color.primary)
                .padding(2)
            }
            .shadow(color: .black.opacity(0.12), radius: 2, y: 1)
            .aspectRatio(1, contentMode: .fit)
            .accessibilityHidden(true)
    }

    /// Posiciones relativas (0…1) de los puntos de cada cara.
    static func pipPositions(for value: Int) -> [CGPoint] {
        let low = 0.25, mid = 0.5, high = 0.75
        switch value {
        case 1: return [CGPoint(x: mid, y: mid)]
        case 2: return [CGPoint(x: low, y: low), CGPoint(x: high, y: high)]
        case 3: return [CGPoint(x: low, y: low), CGPoint(x: mid, y: mid), CGPoint(x: high, y: high)]
        case 4: return [CGPoint(x: low, y: low), CGPoint(x: high, y: low),
                        CGPoint(x: low, y: high), CGPoint(x: high, y: high)]
        case 5: return [CGPoint(x: low, y: low), CGPoint(x: high, y: low), CGPoint(x: mid, y: mid),
                        CGPoint(x: low, y: high), CGPoint(x: high, y: high)]
        case 6: return [CGPoint(x: low, y: low), CGPoint(x: high, y: low),
                        CGPoint(x: low, y: mid), CGPoint(x: high, y: mid),
                        CGPoint(x: low, y: high), CGPoint(x: high, y: high)]
        default: return []
        }
    }
}

#Preview {
    HStack {
        ForEach(1...6, id: \.self) { DieView(value: $0).frame(width: 40) }
    }
    .padding()
}
