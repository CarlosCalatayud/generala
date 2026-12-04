import SwiftUI
import GeneralaKit

/// Estado de una categoría para el jugador activo con la tirada actual.
enum CategoryRowState: Equatable {
    /// Ya registrada (anotada o tachada).
    case used(ScoreEntry)
    /// Libre, pero aún no se ha tirado en este turno.
    case waiting
    /// Libre y válida: se puede anotar con estos puntos (o tachar).
    case valid(ScoreEntry)
    /// Libre sin jugada: solo se puede tachar.
    case scratchOnly
}

struct CategoryRow: View {
    let category: ScoreCategory
    let state: CategoryRowState
    let onScore: () -> Void
    let onScratch: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
            : AnyLayout(HStackLayout(spacing: 12))

        layout {
            HStack(spacing: 12) {
                CategoryBadge(category: category, dimmed: isUsed)
                VStack(alignment: .leading, spacing: 2) {
                    Text(category.longName)
                        .font(.headline)
                        .strikethrough(state == .used(.scratched))
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(subtitleColor)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .accessibilityElement(children: .combine)

            actions
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
                .fill(isValid ? Color.accentColor.opacity(0.10) : Theme.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
                .strokeBorder(isValid ? Color.accentColor.opacity(0.6) : .clear, lineWidth: 1.5)
        )
        .opacity(isUsed ? 0.75 : 1)
    }

    private var isUsed: Bool {
        if case .used = state { return true }
        return false
    }

    private var isValid: Bool {
        if case .valid = state { return true }
        return false
    }

    private var subtitle: String {
        switch state {
        case let .used(entry):
            return Scoring.describe(entry, for: category)
        case .waiting:
            return "Pendiente"
        case let .valid(entry):
            if case let .scored(points, diceCount) = entry, let face = category.face, let diceCount {
                return "\(Scoring.diceText(count: diceCount, face: face)) · \(Scoring.pointsText(points))"
            }
            return Scoring.pointsText(entry.points)
        case .scratchOnly:
            return "Sin jugada · solo se puede tachar"
        }
    }

    private var subtitleColor: Color {
        switch state {
        case .used(.scratched): return Theme.scratch
        case .valid: return .primary
        default: return .secondary
        }
    }

    @ViewBuilder
    private var actions: some View {
        switch state {
        case let .used(entry):
            Image(systemName: entry.isScratched ? "xmark.circle" : "checkmark.circle.fill")
                .font(.title3)
                .foregroundStyle(entry.isScratched ? Theme.scratch : Color.accentColor)
                .accessibilityLabel(entry.isScratched ? "Tachada" : "Anotada")
        case .waiting:
            EmptyView()
        case let .valid(entry):
            HStack(spacing: 8) {
                Button(action: onScore) {
                    Text("+\(entry.points)")
                        .font(.headline)
                        .monospacedDigit()
                        .frame(minWidth: 52, minHeight: 32)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .accessibilityLabel("Anotar \(Scoring.pointsText(entry.points)) en \(category.longName)")

                scratchButton(compact: true)
            }
        case .scratchOnly:
            scratchButton(compact: false)
        }
    }

    private func scratchButton(compact: Bool) -> some View {
        Button(action: onScratch) {
            Group {
                if compact {
                    Image(systemName: "xmark")
                        .font(.headline)
                } else {
                    Label("Tachar", systemImage: "xmark")
                        .font(.subheadline.weight(.semibold))
                }
            }
            .frame(minWidth: 32, minHeight: 32)
        }
        .buttonStyle(.bordered)
        .controlSize(.large)
        .tint(Theme.scratch)
        .accessibilityLabel("Tachar \(category.longName)")
        .accessibilityHint("Registra 0 puntos. Se pedirá confirmación.")
    }
}
