import SwiftUI
import GeneralaKit

/// Pantalla final: resultado, motivo, clasificación y acceso a una nueva partida.
struct ResultView: View {
    let game: Game

    @Environment(GameController.self) private var controller
    @State private var showScoreboard = false

    private var winnerNames: [String] {
        game.winners.map { game.players[$0].name }
    }

    private var isServida: Bool {
        if case .generalaServida = game.outcome { return true }
        return false
    }

    private var title: String {
        if isServida { return "¡Ganó \(winnerNames.spanishList)!" }
        if game.isTie { return "¡Empate!" }
        return "¡Ganó \(winnerNames.spanishList)!"
    }

    private var reason: String {
        if isServida {
            return "Victoria por Generala servida: cinco dados iguales en la primera tirada. Gana al instante, sin importar los puntos."
        }
        let best = game.standings.first?.total ?? 0
        if game.isTie {
            return "Ganan \(winnerNames.spanishList), empatados con \(Scoring.pointsText(best))."
        }
        return "Victoria por más puntos: \(Scoring.pointsText(best))."
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                VStack(spacing: 10) {
                    Image(systemName: isServida ? "crown.fill" : "trophy.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(Theme.winner)
                        .accessibilityHidden(true)
                    Text(title)
                        .font(.largeTitle.weight(.bold))
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                    Text(reason)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 24)

                VStack(spacing: 8) {
                    Text("Clasificación")
                        .font(.title3.weight(.semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(Array(game.standings.enumerated()), id: \.element.playerIndex) { offset, standing in
                        standingRow(position: position(at: offset), standing: standing)
                    }
                }

                VStack(spacing: 12) {
                    Button {
                        controller.beginNewGameSetup()
                    } label: {
                        WideButtonLabel(title: "Nueva partida", systemImage: "plus")
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)

                    Button {
                        showScoreboard = true
                    } label: {
                        WideButtonLabel(title: "Ver planillas", systemImage: "list.number")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)

                    Button {
                        controller.goHome()
                    } label: {
                        WideButtonLabel(title: "Volver al inicio", systemImage: "house")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                }
            }
            .padding()
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("Fin de la partida")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .sheet(isPresented: $showScoreboard) {
            ScoreboardView(game: game)
        }
    }

    /// Puesto con empates compartidos («1, 1, 3»). Con Generala servida, el ganador es 1.º
    /// y los demás se ordenan por puntos a continuación.
    private func position(at offset: Int) -> Int {
        let standings = game.standings
        if isServida {
            guard offset > 0 else { return 1 }
            let total = standings[offset].total
            return 2 + standings.dropFirst().filter { $0.total > total }.count
        }
        let total = standings[offset].total
        return 1 + standings.filter { $0.total > total }.count
    }

    private func standingRow(position: Int, standing: Standing) -> some View {
        HStack(spacing: 12) {
            Text("\(position).")
                .font(.headline)
                .monospacedDigit()
                .frame(minWidth: 28, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(standing.name)
                    .font(.headline)
                if standing.isWinner {
                    Label(isServida ? "Ganador · Generala servida" : "Ganador", systemImage: "crown.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.winner)
                }
            }
            Spacer()
            Text(Scoring.pointsText(standing.total))
                .font(.headline)
                .monospacedDigit()
        }
        .padding(12)
        .frame(minHeight: 44)
        .background(
            RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
                .fill(standing.isWinner ? Theme.winner.opacity(0.14) : Theme.card)
        )
        .accessibilityElement(children: .combine)
    }
}
