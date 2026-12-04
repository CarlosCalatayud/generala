import SwiftUI
import GeneralaKit

/// Planilla de la partida: una fila por categoría y una columna por jugador.
/// Al tocar una casilla se abre un desplegable con los valores posibles.
struct ScoreTableView: View {
    let game: Game

    @Environment(GameController.self) private var controller
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var showRules = false
    @State private var pendingScratch: Cell?
    @State private var pendingServida: Cell?

    /// Casilla de la tabla.
    struct Cell: Hashable {
        let category: ScoreCategory
        let player: Int
    }

    private var categoryColumnWidth: CGFloat { dynamicTypeSize.isAccessibilitySize ? 150 : 108 }
    private var minPlayerColumnWidth: CGFloat { dynamicTypeSize.isAccessibilitySize ? 110 : 68 }

    var body: some View {
        GeometryReader { geometry in
            let available = geometry.size.width - 32 - categoryColumnWidth
            let playerWidth = max(minPlayerColumnWidth, available / CGFloat(game.players.count))

            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: 16) {
                    if game.isOver { finishedBanner }

                    ScrollView(.horizontal, showsIndicators: false) {
                        table(playerWidth: playerWidth)
                            .background(
                                RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
                                    .fill(Theme.card)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous))
                    }

                    Text(game.isOver
                         ? "Puedes corregir las casillas ya anotadas tocándolas."
                         : "Toca una casilla para anotar. Toca una casilla anotada para corregirla o borrarla.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding()
            }
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("Planilla")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showRules = true
                } label: {
                    Label("Reglas", systemImage: "questionmark.circle")
                }
            }
        }
        .sheet(isPresented: $showRules) {
            RulesView()
        }
        .alert(
            scratchTitle,
            isPresented: Binding(get: { pendingScratch != nil }, set: { if !$0 { pendingScratch = nil } }),
            presenting: pendingScratch
        ) { cell in
            Button("Tachar", role: .destructive) { apply(.scratched, to: cell) }
            Button("Cancelar", role: .cancel) {}
        } message: { _ in
            Text("La casilla queda con 0 puntos. Podrás corregirla después.")
        }
        .alert(
            servidaTitle,
            isPresented: Binding(get: { pendingServida != nil }, set: { if !$0 { pendingServida = nil } }),
            presenting: pendingServida
        ) { cell in
            Button("¡Servida!") { apply(.servida, to: cell) }
            Button("Cancelar", role: .cancel) {}
        } message: { _ in
            Text("Cinco dados iguales en la primera tirada: gana la partida al instante.")
        }
    }

    private var scratchTitle: String {
        guard let cell = pendingScratch else { return "¿Tachar?" }
        return "¿Tachar \(cell.category.longName) de \(game.players[cell.player].name)?"
    }

    private var servidaTitle: String {
        guard let cell = pendingServida else { return "¿Generala servida?" }
        return "¿Generala servida de \(game.players[cell.player].name)?"
    }

    private func apply(_ entry: ScoreEntry?, to cell: Cell) {
        withAnimation(.easeInOut(duration: 0.2)) {
            controller.set(entry, for: cell.category, player: cell.player)
        }
    }

    // MARK: - Partida terminada

    private var finishedBanner: some View {
        Button {
            controller.showResult = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "trophy.fill")
                    .font(.title2)
                    .foregroundStyle(Theme.winner)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Partida terminada")
                        .font(.headline)
                    Text("Ver el resultado")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(.tertiary)
            }
            .padding(12)
            .frame(minHeight: 44)
            .background(
                RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
                    .fill(Theme.winner.opacity(0.14))
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Tabla

    private func table(playerWidth: CGFloat) -> some View {
        Grid(horizontalSpacing: 0, verticalSpacing: 0) {
            GridRow {
                Color.clear
                    .frame(width: categoryColumnWidth, height: 1)
                ForEach(game.players.indices, id: \.self) { index in
                    playerHeader(index)
                        .frame(width: playerWidth)
                }
            }

            ForEach(ScoreCategory.allCases) { category in
                Divider()
                GridRow {
                    rowHeader(category)
                        .frame(width: categoryColumnWidth, alignment: .leading)
                    ForEach(game.players.indices, id: \.self) { index in
                        cell(Cell(category: category, player: index))
                            .frame(width: playerWidth)
                    }
                }
            }

            Divider()
            GridRow {
                Text("Total")
                    .font(.headline)
                    .padding(.horizontal, 10)
                    .frame(width: categoryColumnWidth, alignment: .leading)
                ForEach(game.players.indices, id: \.self) { index in
                    totalCell(index)
                        .frame(width: playerWidth, height: 48)
                }
            }
        }
        // Bandas de cabecera y total, detrás de la cuadrícula.
        .background(alignment: .top) {
            Color.accentColor.opacity(0.12).frame(height: 52)
        }
        .background(alignment: .bottom) {
            Color.accentColor.opacity(0.12).frame(height: 48)
        }
    }

    private func playerHeader(_ index: Int) -> some View {
        let isWinner = game.winners.contains(index)
        return VStack(spacing: 2) {
            if isWinner {
                Image(systemName: "crown.fill")
                    .font(.caption)
                    .foregroundStyle(Theme.winner)
            }
            Text(game.players[index].name)
                .font(.subheadline.weight(.bold))
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.7)
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 8)
        .frame(minHeight: 52)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(isWinner ? "\(game.players[index].name), ganador" : game.players[index].name)
        .accessibilityAddTraits(.isHeader)
    }

    private func rowHeader(_ category: ScoreCategory) -> some View {
        HStack(spacing: 8) {
            if let face = category.face {
                DieView(value: face)
                    .frame(width: 26, height: 26)
            } else {
                CategoryBadge(category: category, size: 26)
            }
            Text(category.name)
                .font(.subheadline.weight(.semibold))
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .padding(.horizontal, 10)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(category.longName)
    }

    private func totalCell(_ index: Int) -> some View {
        Text("\(game.players[index].total)")
            .font(.title3.weight(.bold))
            .monospacedDigit()
            .contentTransition(.numericText())
            .accessibilityLabel("Total de \(game.players[index].name): \(Scoring.pointsText(game.players[index].total))")
    }

    // MARK: - Casilla con desplegable

    private func cell(_ cell: Cell) -> some View {
        let player = game.players[cell.player]
        let current = player.sheet[cell.category]
        let options = game.options(for: cell.category, player: cell.player)

        return Menu {
            Section("\(player.name) · \(cell.category.longName)") {
                ForEach(options, id: \.self) { entry in
                    Button {
                        if entry == .servida {
                            pendingServida = cell
                        } else {
                            apply(entry, to: cell)
                        }
                    } label: {
                        if current == entry {
                            Label(Scoring.optionTitle(entry, for: cell.category), systemImage: "checkmark")
                        } else {
                            Text(Scoring.optionTitle(entry, for: cell.category))
                        }
                    }
                }
                if cell.category == .doubleGenerala && options.isEmpty {
                    Text("Primero anota 50 en Generala")
                }
            }
            Section {
                Button(role: .destructive) {
                    pendingScratch = cell
                } label: {
                    Label(current == .scratched ? "Tachada" : "Tachar", systemImage: "xmark")
                }
                .disabled(current == .scratched)
                if current != nil {
                    Button {
                        apply(nil, to: cell)
                    } label: {
                        Label("Borrar", systemImage: "eraser")
                    }
                }
            }
        } label: {
            cellLabel(current)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .disabled(!game.canEdit(cell.category, player: cell.player))
        .accessibilityLabel("\(player.name), \(cell.category.longName): \(Scoring.describe(current, for: cell.category))")
        .accessibilityHint(current == nil ? "Toca para anotar" : "Toca para corregir")
    }

    @ViewBuilder
    private func cellLabel(_ entry: ScoreEntry?) -> some View {
        switch entry {
        case .none:
            Image(systemName: "plus")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color.accentColor.opacity(game.isOver ? 0.15 : 0.45))
        case .some(.scratched):
            Image(systemName: "xmark")
                .font(.headline.weight(.bold))
                .foregroundStyle(Theme.scratch)
        case .some(.servida):
            Label("Servida", systemImage: "crown.fill")
                .labelStyle(.iconOnly)
                .font(.title3)
                .foregroundStyle(Theme.winner)
        case let .some(entry):
            Text("\(entry.points)")
                .font(.title3.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(Color.primary)
        }
    }
}
