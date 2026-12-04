import SwiftUI
import GeneralaKit

struct GameView: View {
    let game: Game

    @Environment(GameController.self) private var controller
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showScoreboard = false
    @State private var showRules = false
    @State private var pendingScratch: ScoreCategory?

    private var player: Player { game.currentPlayer }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                turnHeader
                diceTray
                categories
            }
            .padding()
        }
        .background(Theme.background.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) { rollBar }
        .navigationTitle("Ronda \(game.currentRound) de \(ScoreCategory.allCases.count)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    showScoreboard = true
                } label: {
                    Label("Marcador", systemImage: "list.number")
                }
                Button {
                    showRules = true
                } label: {
                    Label("Reglas", systemImage: "questionmark.circle")
                }
            }
        }
        .sheet(isPresented: $showScoreboard) {
            ScoreboardView(game: game)
        }
        .sheet(isPresented: $showRules) {
            RulesView()
        }
        .alert(
            "¿Tachar \(pendingScratch?.longName ?? "la categoría")?",
            isPresented: Binding(
                get: { pendingScratch != nil },
                set: { if !$0 { pendingScratch = nil } }
            ),
            presenting: pendingScratch
        ) { category in
            Button("Tachar", role: .destructive) {
                withAnimation(.easeInOut(duration: 0.25)) {
                    controller.scratch(category)
                }
            }
            Button("Cancelar", role: .cancel) {}
        } message: { category in
            Text(scratchMessage(for: category))
        }
        .sensoryFeedback(.impact(weight: .light), trigger: controller.spins)
    }

    // MARK: - Cabecera

    private var turnHeader: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Turno de")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(player.name)
                .font(.largeTitle.weight(.bold))
                .lineLimit(2)
                .minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
                .accessibilityLabel("Turno de \(player.name)")

            HStack(spacing: 10) {
                RollIndicator(rollsUsed: game.rollsUsed)
                Text(rollText)
                    .font(.headline)
                Spacer()
                Text("\(player.total) puntos")
                    .font(.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)

            if let summary = lastEventSummary {
                Label(summary, systemImage: "arrow.uturn.backward.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.top, 2)
            }
        }
    }

    private var rollText: String {
        game.hasRolled ? "Tirada \(game.rollsUsed) de \(Game.maxRolls)" : "Sin tirar"
    }

    /// Qué hizo el jugador anterior, visible al comienzo del turno siguiente.
    private var lastEventSummary: String? {
        guard !game.hasRolled, let event = game.lastEvent, game.players.indices.contains(event.playerIndex) else { return nil }
        let name = game.players[event.playerIndex].name
        if event.entry.isScratched {
            return "\(name) tachó \(event.category.longName)"
        }
        if event.category.isNumeric {
            return "\(name) anotó \(event.category.longName.lowercased()): \(Scoring.describe(event.entry, for: event.category))"
        }
        return "\(name) anotó \(Scoring.describe(event.entry, for: event.category))"
    }

    // MARK: - Dados

    private var diceTray: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                ForEach(0..<Game.diceCount, id: \.self) { index in
                    Button {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                            controller.toggleHold(at: index)
                        }
                    } label: {
                        DieView(
                            value: game.dice[index],
                            isHeld: game.held[index],
                            isBlank: !game.hasRolled,
                            spin: controller.spins[index]
                        )
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                    .disabled(!game.canToggleHold)
                    .accessibilityLabel(dieLabel(index))
                    .accessibilityHint(dieHint(index))
                }
            }
            .padding(.top, 10)

            Text(trayHint)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: Theme.cornerRadius + 4, style: .continuous)
                .fill(Theme.card)
        )
    }

    private func dieLabel(_ index: Int) -> String {
        guard game.hasRolled else { return "Dado \(index + 1): sin tirar" }
        let value = game.dice[index]
        return game.held[index] ? "Dado \(index + 1): \(value), conservado" : "Dado \(index + 1): \(value)"
    }

    private func dieHint(_ index: Int) -> String {
        guard game.canToggleHold else { return "" }
        return game.held[index] ? "Toca para liberarlo" : "Toca para conservarlo"
    }

    private var trayHint: String {
        if !game.hasRolled { return "Pulsa «Tirar dados» para empezar el turno." }
        if game.rollsUsed >= Game.maxRolls { return "No quedan tiradas: anota o tacha una categoría." }
        if game.allHeld { return "Has conservado los cinco dados. Libera alguno para volver a tirar." }
        return "Toca un dado para conservarlo o liberarlo."
    }

    // MARK: - Categorías

    private var freeCategories: [ScoreCategory] {
        ScoreCategory.allCases.filter { player.sheet.isOpen($0) }
    }

    private var usedCategories: [ScoreCategory] {
        ScoreCategory.allCases.filter { !player.sheet.isOpen($0) }
    }

    private func rowState(for category: ScoreCategory) -> CategoryRowState {
        if let entry = player.sheet[category] { return .used(entry) }
        guard game.canRecord else { return .waiting }
        if let option = game.option(for: category) { return .valid(option) }
        return .scratchOnly
    }

    private var categories: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Categorías libres")
                .font(.title3.weight(.semibold))
                .accessibilityAddTraits(.isHeader)
            ForEach(freeCategories) { category in
                CategoryRow(
                    category: category,
                    state: rowState(for: category),
                    onScore: {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            controller.score(category)
                        }
                    },
                    onScratch: { pendingScratch = category }
                )
            }

            if !usedCategories.isEmpty {
                Text("Usadas (\(usedCategories.count))")
                    .font(.title3.weight(.semibold))
                    .padding(.top, 8)
                    .accessibilityAddTraits(.isHeader)
                ForEach(usedCategories) { category in
                    CategoryRow(
                        category: category,
                        state: rowState(for: category),
                        onScore: {},
                        onScratch: {}
                    )
                }
            }
        }
    }

    private func scratchMessage(for category: ScoreCategory) -> String {
        var text = "\(category.longName) quedará cerrada con 0 puntos y terminará tu turno."
        if let option = game.option(for: category) {
            text += " Con esta tirada podrías anotar \(Scoring.pointsText(option.points))."
        }
        return text
    }

    // MARK: - Tirar

    private var rollBar: some View {
        VStack(spacing: 6) {
            Button {
                withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : .easeOut(duration: 0.45)) {
                    controller.roll()
                }
            } label: {
                Label("Tirar dados", systemImage: "dice.fill")
                    .font(.title3.weight(.bold))
                    .frame(maxWidth: .infinity, minHeight: 48)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(!game.canRoll)
            .accessibilityHint(rollHint)

            Text(rollHint)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private var rollHint: String {
        if game.rollsLeft == 0 { return "Sin tiradas restantes" }
        if game.hasRolled && game.allHeld { return "Todos los dados están conservados" }
        return game.rollsLeft == 1 ? "Queda 1 tirada" : "Quedan \(game.rollsLeft) tiradas"
    }
}

/// Tres marcas que muestran cuántas tiradas se han hecho.
struct RollIndicator: View {
    let rollsUsed: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<Game.maxRolls, id: \.self) { index in
                Capsule()
                    .fill(index < rollsUsed ? Color.accentColor : Color.secondary.opacity(0.25))
                    .frame(width: 18, height: 6)
            }
        }
        .accessibilityHidden(true)
    }
}
