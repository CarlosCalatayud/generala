import SwiftUI

/// Dado dibujado con puntos. Si está conservado se distingue también sin color:
/// borde grueso, candado y posición elevada.
struct DieView: View {
    let value: Int
    let isHeld: Bool
    /// Antes de la primera tirada del turno el dado se muestra vacío.
    let isBlank: Bool
    /// Cambia cada vez que el dado se tira; anima el giro.
    let spin: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: isHeld ? 12 : 16, style: .continuous)
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            shape
                .fill(isHeld ? Theme.heldFill : Theme.dieFace)
                .overlay {
                    shape.strokeBorder(
                        isHeld ? Color.accentColor : Theme.dieBorder,
                        style: StrokeStyle(lineWidth: isHeld ? 3.5 : 1.5)
                    )
                }
                .overlay {
                    face
                        .id("\(value)-\(spin)")
                        .transition(.opacity)
                }
                .shadow(color: .black.opacity(isHeld ? 0.05 : 0.15), radius: isHeld ? 1 : 3, y: isHeld ? 0 : 2)

            if isHeld {
                Image(systemName: "lock.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(5)
                    .background(Circle().fill(Color.accentColor))
                    .offset(x: 6, y: -6)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .rotationEffect(.degrees(reduceMotion ? 0 : Double(spin) * 360))
        .offset(y: isHeld ? -8 : 0)
    }

    @ViewBuilder
    private var face: some View {
        if isBlank {
            Image(systemName: "questionmark")
                .font(.title2.weight(.semibold))
                .foregroundStyle(.tertiary)
        } else {
            Canvas { context, size in
                let side = min(size.width, size.height)
                let radius = side * 0.095
                for point in DieView.pipPositions(for: value) {
                    let center = CGPoint(x: point.x * size.width, y: point.y * size.height)
                    let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
                    context.fill(Path(ellipseIn: rect), with: .foreground)
                }
            }
            .foregroundStyle(isHeld ? Color.accentColor : Color.primary)
            .padding(4)
        }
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
        DieView(value: 4, isHeld: false, isBlank: false, spin: 0)
        DieView(value: 4, isHeld: true, isBlank: false, spin: 0)
        DieView(value: 1, isHeld: false, isBlank: true, spin: 0)
    }
    .padding()
}
