import Foundation

/// Un jugador local y su planilla.
public struct Player: Codable, Equatable, Hashable, Identifiable, Sendable {
    public let id: UUID
    public let name: String
    public internal(set) var sheet: ScoreSheet

    public init(id: UUID = UUID(), name: String, sheet: ScoreSheet = ScoreSheet()) {
        self.id = id
        self.name = name
        self.sheet = sheet
    }

    public var total: Int { sheet.total }
}

/// Cómo terminó la partida.
public enum GameOutcome: Codable, Equatable, Hashable, Sendable {
    /// Alguien anotó Generala servida: gana el jugador con ese índice.
    case generalaServida(winner: Int)
    /// Todas las casillas están anotadas; ganan los de mayor total (puede haber empate).
    case completed(winners: [Int])

    public var winners: [Int] {
        switch self {
        case let .generalaServida(winner): return [winner]
        case let .completed(winners): return winners
        }
    }
}

/// Acciones no permitidas por las reglas.
public enum GameError: Error, Equatable, Sendable {
    case invalidPlayerCount
    case emptyName(index: Int)
    case duplicateName(index: Int)
    case invalidPlayer
    case gameOver
    case invalidPlay
    case doubleGeneralaLocked
    case generalaInUse

    /// Mensaje en español para la interfaz.
    public var message: String {
        switch self {
        case .invalidPlayerCount: return "La partida necesita entre 2 y 6 jugadores."
        case let .emptyName(index): return "Falta el nombre del jugador \(index + 1)."
        case let .duplicateName(index): return "El nombre del jugador \(index + 1) está repetido. Los nombres deben ser distintos."
        case .invalidPlayer: return "Ese jugador no existe."
        case .gameOver: return "La partida ya terminó. Solo se pueden corregir las casillas ya anotadas."
        case .invalidPlay: return "Ese valor no es válido para esta casilla."
        case .doubleGeneralaLocked: return "La Doble Generala solo se puede anotar después de anotar 50 en Generala."
        case .generalaInUse: return "Este jugador tiene anotada la Doble Generala. Bórrala antes de cambiar la Generala."
        }
    }
}

/// Clasificación de un jugador.
public struct Standing: Equatable, Hashable, Sendable {
    public let playerIndex: Int
    public let name: String
    public let total: Int
    public let isWinner: Bool
}

/// Planilla compartida de una partida de Generala jugada con dados reales.
/// Cualquier casilla se puede anotar, cambiar o borrar en cualquier orden.
/// Es un tipo valor `Codable`: guardarlo y restaurarlo reproduce exactamente la partida.
public struct Game: Codable, Equatable, Hashable, Sendable {
    public static let schemaVersion = 2
    public static let playerRange = 2...6

    public private(set) var version: Int
    public private(set) var players: [Player]

    // MARK: - Creación

    /// Crea una partida con los nombres en el orden de las columnas.
    public init(playerNames: [String]) throws {
        let names = playerNames.map(Game.cleanName)
        if let error = Game.validate(names: names) { throw error }
        version = Game.schemaVersion
        players = names.map { Player(name: $0) }
    }

    public static func cleanName(_ name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Comprueba los nombres del alta. Devuelve el primer problema encontrado o `nil`.
    public static func validate(names rawNames: [String]) -> GameError? {
        let names = rawNames.map(cleanName)
        guard playerRange.contains(names.count) else { return .invalidPlayerCount }
        var seen = Set<String>()
        for (index, name) in names.enumerated() {
            if name.isEmpty { return .emptyName(index: index) }
            let key = name.lowercased()
            if seen.contains(key) { return .duplicateName(index: index) }
            seen.insert(key)
        }
        return nil
    }

    // MARK: - Consultas

    /// Casillas de toda la tabla (jugadores × 11).
    public var totalCells: Int { players.count * ScoreCategory.allCases.count }
    public var filledCells: Int { players.reduce(0) { $0 + $1.sheet.filledCount } }

    /// Resultado, calculado a partir de la planilla: Generala servida o todas las casillas anotadas.
    public var outcome: GameOutcome? {
        if let winner = players.firstIndex(where: { $0.sheet.hasGeneralaServida }) {
            return .generalaServida(winner: winner)
        }
        guard players.allSatisfy({ $0.sheet.isComplete }) else { return nil }
        let best = players.map(\.total).max() ?? 0
        return .completed(winners: players.indices.filter { players[$0].total == best })
    }

    public var isOver: Bool { outcome != nil }

    /// Ganadores, si la partida terminó.
    public var winners: [Int] { outcome?.winners ?? [] }

    public var isTie: Bool {
        if case let .completed(winners) = outcome { return winners.count > 1 }
        return false
    }

    /// Jugadores ordenados por puntos (desc.), manteniendo el orden de las columnas en los empates.
    /// Con Generala servida, el ganador va primero aunque tenga menos puntos.
    public var standings: [Standing] {
        let outcome = self.outcome
        let winnerSet = Set(outcome?.winners ?? [])
        let entries = players.enumerated().map { index, player in
            Standing(playerIndex: index, name: player.name, total: player.total, isWinner: winnerSet.contains(index))
        }
        return entries.sorted { lhs, rhs in
            if case .generalaServida = outcome, lhs.isWinner != rhs.isWinner {
                return lhs.isWinner
            }
            if lhs.total != rhs.total { return lhs.total > rhs.total }
            return lhs.playerIndex < rhs.playerIndex
        }
    }

    /// Opciones del desplegable de una casilla (sin «Tachar»).
    public func options(for category: ScoreCategory, player index: Int) -> [ScoreEntry] {
        guard players.indices.contains(index) else { return [] }
        return Scoring.options(for: category, sheet: players[index].sheet)
    }

    /// Si la casilla admite cambios: siempre mientras la partida sigue; al terminar, solo
    /// las casillas ya anotadas (para corregir errores).
    public func canEdit(_ category: ScoreCategory, player index: Int) -> Bool {
        guard players.indices.contains(index) else { return false }
        return !isOver || players[index].sheet[category] != nil
    }

    // MARK: - Acciones

    /// Anota, cambia o borra (`nil`) la casilla `category` del jugador `index`.
    public mutating func set(_ entry: ScoreEntry?, for category: ScoreCategory, player index: Int) throws {
        guard players.indices.contains(index) else { throw GameError.invalidPlayer }
        guard canEdit(category, player: index) else { throw GameError.gameOver }
        let sheet = players[index].sheet

        if let entry, !Scoring.isValid(entry, for: category, sheet: sheet) {
            if category == .doubleGenerala, !Scoring.hasScoredGenerala(sheet) {
                throw GameError.doubleGeneralaLocked
            }
            throw GameError.invalidPlay
        }
        if entry == .servida, players.indices.contains(where: { $0 != index && players[$0].sheet.hasGeneralaServida }) {
            throw GameError.gameOver
        }
        if category == .generala,
           entry != .scored(points: Scoring.generalaPoints, diceCount: nil),
           sheet[.doubleGenerala].map({ $0 != .scratched }) == true {
            throw GameError.generalaInUse
        }
        players[index].sheet.set(entry, in: category)
    }

    // MARK: - Validación al restaurar

    /// Comprueba que un estado restaurado sea coherente con las reglas.
    public var isConsistent: Bool {
        guard version == Game.schemaVersion,
              Game.playerRange.contains(players.count),
              Game.validate(names: players.map(\.name)) == nil,
              players.filter({ $0.sheet.hasGeneralaServida }).count <= 1
        else { return false }

        for player in players {
            for (category, entry) in player.sheet.entries {
                guard Scoring.isValid(entry, for: category, sheet: player.sheet) else { return false }
            }
        }
        return true
    }
}
