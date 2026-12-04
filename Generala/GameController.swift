import Foundation
import Observation
import GeneralaKit

/// Pantallas a las que se navega desde el inicio.
enum Route: Hashable {
    case setup
    case game
}

/// Puente entre las reglas (`GeneralaKit`) y las vistas. Cada acción que cambia
/// la partida la guarda inmediatamente en el almacenamiento local.
@MainActor
@Observable
final class GameController {
    private(set) var game: Game?
    var path: [Route] = []
    /// Giros acumulados por dado; cambia solo en los dados que se tiran y sirve para animarlos.
    private(set) var spins: [Int] = Array(repeating: 0, count: Game.diceCount)
    var errorMessage: String?

    @ObservationIgnored private let repository: GameRepository
    @ObservationIgnored private let roller: DiceRoller

    init(repository: GameRepository, roller: DiceRoller) {
        self.repository = repository
        self.roller = roller
        self.game = repository.load()
    }

    /// Configuración real: archivo en Application Support y dados aleatorios.
    /// En Debug, la variable de entorno `GENERALA_DADOS` (p. ej. «4,4,4,2,6,1,3») fija los dados.
    static func makeDefault() -> GameController {
        let repository = FileGameRepository(fileURL: FileGameRepository.defaultFileURL())
        var roller: DiceRoller = RandomDiceRoller()
        #if DEBUG
        let environment = ProcessInfo.processInfo.environment
        if environment["GENERALA_BORRAR_PARTIDA"] == "1" {
            try? repository.clear()
        }
        if let script = environment["GENERALA_DADOS"] {
            let values = script.split(separator: ",").compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }
            if !values.isEmpty, values.allSatisfy({ (1...6).contains($0) }) {
                roller = ScriptedDiceRoller(values)
            }
        }
        #endif
        return GameController(repository: repository, roller: roller)
    }

    // MARK: - Estado

    var hasGameInProgress: Bool {
        guard let game else { return false }
        return !game.isOver
    }

    // MARK: - Navegación y partida

    func continueGame() {
        guard game != nil else { return }
        path = [.game]
    }

    /// Descarta la partida guardada (ya confirmado por el usuario si estaba en curso) y abre el alta.
    func beginNewGameSetup() {
        game = nil
        spins = Array(repeating: 0, count: Game.diceCount)
        do {
            try repository.clear()
        } catch {
            errorMessage = "No se pudo borrar la partida anterior."
        }
        path = [.setup]
    }

    func startGame(names: [String]) {
        do {
            game = try Game(playerNames: names)
            spins = Array(repeating: 0, count: Game.diceCount)
            save()
            path = [.game]
        } catch let error as GameError {
            errorMessage = error.message
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func goHome() {
        path = []
    }

    // MARK: - Acciones del turno

    func roll() {
        perform { game in
            let rolled = try game.roll(using: roller)
            for index in rolled { spins[index] += 1 }
        }
    }

    func toggleHold(at index: Int) {
        perform { try $0.toggleHold(at: index) }
    }

    func score(_ category: ScoreCategory) {
        perform { try $0.score(category) }
    }

    func scratch(_ category: ScoreCategory) {
        perform { try $0.scratch(category) }
    }

    /// Aplica una acción sobre una copia; si es válida, la publica y la guarda.
    private func perform(_ action: (inout Game) throws -> Void) {
        guard var updated = game else { return }
        do {
            try action(&updated)
            game = updated
            save()
        } catch let error as GameError {
            errorMessage = error.message
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func save() {
        guard let game else { return }
        do {
            try repository.save(game)
        } catch {
            errorMessage = "No se pudo guardar la partida en el dispositivo."
        }
    }
}
