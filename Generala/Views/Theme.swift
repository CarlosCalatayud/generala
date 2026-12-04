import SwiftUI
import GeneralaKit

/// Paleta breve: el color de acento (verde tapete, definido en Assets), superficies del sistema
/// y rojo para tachar. Todos se adaptan al modo claro y oscuro.
enum Theme {
    static let background = Color(uiColor: .systemGroupedBackground)
    static let card = Color(uiColor: .secondarySystemGroupedBackground)
    static let dieFace = Color(uiColor: .systemBackground)
    static let dieBorder = Color(uiColor: .separator)
    static let scratch = Color.red
    static let winner = Color.orange

    static let cornerRadius: CGFloat = 16
}

/// Botón principal a lo ancho, con al menos 44 pt de alto.
struct WideButtonLabel: View {
    let title: String
    let systemImage: String

    var body: some View {
        Label(title, systemImage: systemImage)
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: 44)
    }
}

extension ScoreCategory {
    /// Símbolo para la insignia de la categoría.
    var symbolName: String? {
        switch self {
        case .straight: return "stairs"
        case .fullHouse: return "house.fill"
        case .poker: return "square.grid.2x2.fill"
        case .generala: return "crown.fill"
        case .doubleGenerala: return "sparkles"
        default: return nil
        }
    }
}

/// Insignia redonda con la cara (1…6) o el símbolo de la jugada.
struct CategoryBadge: View {
    let category: ScoreCategory
    var dimmed = false
    var size: CGFloat = 40

    var body: some View {
        ZStack {
            Circle()
                .fill(dimmed ? Color.secondary.opacity(0.15) : Color.accentColor.opacity(0.15))
            if let face = category.face {
                Text("\(face)")
                    .font(.system(size: size * 0.45, weight: .bold))
                    .monospacedDigit()
            } else if let symbol = category.symbolName {
                Image(systemName: symbol)
                    .font(.system(size: size * 0.42, weight: .semibold))
            }
        }
        .foregroundStyle(dimmed ? Color.secondary : Color.accentColor)
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

extension Array where Element == String {
    /// «Ana», «Ana y Beto», «Ana, Beto y Caro».
    var spanishList: String {
        switch count {
        case 0: return ""
        case 1: return self[0]
        default: return dropLast().joined(separator: ", ") + " y " + self[count - 1]
        }
    }
}
