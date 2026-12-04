import SwiftUI
import GeneralaKit

/// Marcador consultable durante la partida: totales y detalle por categoría.
struct ScoreboardView: View {
    let game: Game
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(game.players.indices, id: \.self) { index in
                        let player = game.players[index]
                        NavigationLink(value: index) {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack(spacing: 6) {
                                        Text(player.name)
                                            .font(.headline)
                                        if index == game.currentPlayerIndex && !game.isOver {
                                            Text("Juega")
                                                .font(.caption.weight(.semibold))
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(Capsule().fill(Color.accentColor.opacity(0.18)))
                                                .foregroundStyle(Color.accentColor)
                                        }
                                    }
                                    Text("\(player.sheet.filledCount) de \(ScoreCategory.allCases.count) categorías")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text("\(player.total)")
                                    .font(.title2.weight(.bold))
                                    .monospacedDigit()
                            }
                            .frame(minHeight: 44)
                            .accessibilityElement(children: .combine)
                            .accessibilityLabel("\(player.name), \(Scoring.pointsText(player.total)), \(player.sheet.filledCount) de \(ScoreCategory.allCases.count) categorías")
                        }
                    }
                } header: {
                    Text("Totales")
                } footer: {
                    Text("Toca un jugador para ver su planilla.")
                }
            }
            .navigationTitle("Marcador")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Int.self) { index in
                if game.players.indices.contains(index) {
                    PlayerSheetView(player: game.players[index])
                }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
    }
}

/// Planilla de un jugador, categoría por categoría.
struct PlayerSheetView: View {
    let player: Player

    var body: some View {
        List {
            Section {
                ForEach(ScoreCategory.allCases) { category in
                    let entry = player.sheet[category]
                    LabeledContent {
                        Text(Scoring.describe(entry, for: category))
                            .foregroundStyle(color(for: entry))
                            .multilineTextAlignment(.trailing)
                    } label: {
                        HStack(spacing: 10) {
                            CategoryBadge(category: category, dimmed: entry == nil)
                                .scaleEffect(0.8)
                            Text(category.longName)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            Section {
                LabeledContent("Total") {
                    Text(Scoring.pointsText(player.total))
                        .font(.headline)
                        .monospacedDigit()
                }
            }
        }
        .navigationTitle(player.name)
    }

    private func color(for entry: ScoreEntry?) -> Color {
        switch entry {
        case .none: return .secondary
        case .some(.scratched): return Theme.scratch
        case .some(.scored): return .primary
        }
    }
}
