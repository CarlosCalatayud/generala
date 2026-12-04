import Foundation
import Observation
import GeneralaKit

/// Pantallas a las que se navega desde el inicio.
enum Route: Hashable {
    case setup
    case game
}

/// Puente entre las reglas (`GeneralaKit`) y las vistas. Cada cambio en la planilla
/// se guarda inmediatamente en el almacenamiento local.
@MainActor
@Observable
final class GameController {
    private(set) var game: Game?
    var path: [Route] = []
    /// Se activa cuando una anotación termina la partida, para mostrar el resultado.
    var showResult = false
    var errorMessage: String?

    @ObservationIgnored private let repository: GameRepository

    init(repository: GameRepository) {
        self.repository = repository
        self.game = repository.load()
    }

    /// Configuración real: archivo en Application Support.
    /// En Debug, `GENERALA_BORRAR_PARTIDA=1` borra la partida guardada al arrancar.
    static func makeDefault() -> GameController {
        let repository = FileGameRepository(fileURL: FileGameRepository.defaultFileURL())
        #if DEBUG
        if ProcessInfo.processInfo.environment["GENERALA_BORRAR_PARTIDA"] == "1" {
            try? repository.clear()
        }
        #endif
        return GameController(repository: repository)
    }

    // MARK: - Navegación y partida

    func continueGame() {
        guard game != nil else { return }
        showResult = false
        path = [.game]
    }

    /// Descarta la partida guardada (ya confirmado por el usuario si estaba en curso) y abre el alta.
    func beginNewGameSetup() {
        game = nil
        showResult = false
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
            showResult = false
            save()
            path = [.game]
        } catch let error as GameError {
            errorMessage = error.message
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func goHome() {
        showResult = false
        path = []
    }

    // MARK: - Planilla

    /// Anota, cambia o borra (`nil`) una casilla. Si con ello termina la partida, muestra el resultado.
    func set(_ entry: ScoreEntry?, for category: ScoreCategory, player: Int) {
        guard var updated = game else { return }
        let wasOver = updated.isOver
        do {
            try updated.set(entry, for: category, player: player)
            game = updated
            save()
            if !wasOver && updated.isOver {
                showResult = true
            }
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
