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
    /// Cinco iguales en la primera tirada: gana el jugador con ese índice.
    case generalaServida(winner: Int)
    /// Todos completaron sus 11 categorías; ganan los de mayor total (puede haber empate).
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
    case gameOver
    case noRollsLeft
    case allDiceHeld
    case notRolledYet
    case invalidDieIndex
    case categoryClosed
    case invalidPlay

    /// Mensaje en español para la interfaz.
    public var message: String {
        switch self {
        case .invalidPlayerCount: return "La partida necesita entre 2 y 6 jugadores."
        case let .emptyName(index): return "Falta el nombre del jugador \(index + 1)."
        case let .duplicateName(index): return "El nombre del jugador \(index + 1) está repetido. Los nombres deben ser distintos."
        case .gameOver: return "La partida ya terminó."
        case .noRollsLeft: return "Ya hiciste las tres tiradas. Elige una categoría."
        case .allDiceHeld: return "Libera al menos un dado para volver a tirar."
        case .notRolledYet: return "Primero tira los dados."
        case .invalidDieIndex: return "Ese dado no existe."
        case .categoryClosed: return "Esa categoría ya está cerrada."
        case .invalidPlay: return "Los dados no forman esa jugada. Solo puedes tacharla."
        }
    }
}

/// Clasificación de un jugador al final (o en cualquier momento).
public struct Standing: Equatable, Hashable, Sendable {
    public let playerIndex: Int
    public let name: String
    public let total: Int
    public let isWinner: Bool
}

/// Estado completo de una partida de Generala. Es un tipo valor `Codable`:
/// guardarlo y restaurarlo reproduce exactamente la partida, incluso a mitad de turno.
public struct Game: Codable, Equatable, Hashable, Sendable {
    public static let schemaVersion = 1
    public static let playerRange = 2...6
    public static let diceCount = 5
    public static let maxRolls = 3

    public private(set) var version: Int
    public private(set) var players: [Player]
    public private(set) var currentPlayerIndex: Int
    /// Valores de los cinco dados (1…6). Antes de la primera tirada no tienen significado.
    public private(set) var dice: [Int]
    /// Qué dados están conservados.
    public private(set) var held: [Bool]
    /// Tiradas hechas en el turno actual (0…3).
    public private(set) var rollsUsed: Int
    /// Número de turno global, empezando en 1.
    public private(set) var turnNumber: Int
    public private(set) var outcome: GameOutcome?
    /// Último registro hecho, para mostrarlo al siguiente jugador.
    public private(set) var lastEvent: TurnEvent?

    /// Resumen del último registro de categoría.
    public struct TurnEvent: Codable, Equatable, Hashable, Sendable {
        public let playerIndex: Int
        public let category: ScoreCategory
        public let entry: ScoreEntry
    }

    // MARK: - Creación

    /// Crea una partida con los nombres en el orden de juego.
    public init(playerNames: [String]) throws {
        let names = playerNames.map(Game.cleanName)
        if let error = Game.validate(names: names) { throw error }
        version = Game.schemaVersion
        players = names.map { Player(name: $0) }
        currentPlayerIndex = 0
        dice = Array(repeating: 1, count: Game.diceCount)
        held = Array(repeating: false, count: Game.diceCount)
        rollsUsed = 0
        turnNumber = 1
        outcome = nil
        lastEvent = nil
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

    public var currentPlayer: Player { players[currentPlayerIndex] }
    public var isOver: Bool { outcome != nil }
    public var hasRolled: Bool { rollsUsed > 0 }
    public var rollsLeft: Int { Game.maxRolls - rollsUsed }
    public var allHeld: Bool { held.allSatisfy { $0 } }

    public var canRoll: Bool {
        !isOver && rollsUsed < Game.maxRolls && !(hasRolled && allHeld)
    }

    public var canToggleHold: Bool {
        !isOver && hasRolled && rollsUsed < Game.maxRolls
    }

    /// Se puede anotar o tachar tras cualquiera de las tres tiradas.
    public var canRecord: Bool { !isOver && hasRolled }

    /// Ronda del jugador activo (1…11): cuántas categorías ha registrado más uno.
    public var currentRound: Int {
        min(currentPlayer.sheet.filledCount + 1, ScoreCategory.allCases.count)
    }

    /// Categorías válidas para anotar con la tirada actual y sus puntos.
    public var scoreOptions: [ScoreCategory: ScoreEntry] {
        guard canRecord else { return [:] }
        return Scoring.options(dice: dice, rollNumber: rollsUsed, sheet: currentPlayer.sheet)
    }

    public func option(for category: ScoreCategory) -> ScoreEntry? {
        guard canRecord else { return nil }
        return Scoring.evaluate(category, dice: dice, rollNumber: rollsUsed, sheet: currentPlayer.sheet)
    }

    /// Ganadores, si la partida terminó.
    public var winners: [Int] { outcome?.winners ?? [] }

    public var isTie: Bool {
        if case let .completed(winners) = outcome { return winners.count > 1 }
        return false
    }

    /// Jugadores ordenados por puntos (desc.), manteniendo el orden de juego en los empates.
    /// Con Generala servida, el ganador va primero aunque tenga menos puntos.
    public var standings: [Standing] {
        let winnerSet = Set(winners)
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

    // MARK: - Acciones

    /// Tira los dados no conservados. Devuelve los índices que cambiaron de valor o se volvieron a tirar.
    @discardableResult
    public mutating func roll(using roller: DiceRoller) throws -> [Int] {
        guard !isOver else { throw GameError.gameOver }
        guard rollsUsed < Game.maxRolls else { throw GameError.noRollsLeft }
        if hasRolled && allHeld { throw GameError.allDiceHeld }

        var rolled: [Int] = []
        for index in dice.indices where !held[index] {
            dice[index] = roller.nextValue()
            rolled.append(index)
        }
        rollsUsed += 1

        if Scoring.isGeneralaServida(dice: dice, rollNumber: rollsUsed) {
            outcome = .generalaServida(winner: currentPlayerIndex)
        }
        return rolled
    }

    /// Conserva o libera un dado entre tiradas.
    public mutating func toggleHold(at index: Int) throws {
        guard !isOver else { throw GameError.gameOver }
        guard dice.indices.contains(index) else { throw GameError.invalidDieIndex }
        guard hasRolled else { throw GameError.notRolledYet }
        guard rollsUsed < Game.maxRolls else { throw GameError.noRollsLeft }
        held[index].toggle()
    }

    /// Anota la tirada actual en una categoría libre con jugada válida.
    public mutating func score(_ category: ScoreCategory) throws {
        try checkCanRecord(category)
        guard let entry = option(for: category) else { throw GameError.invalidPlay }
        record(entry, in: category)
    }

    /// Tacha una categoría libre (0 puntos), aunque tenga jugada válida.
    public mutating func scratch(_ category: ScoreCategory) throws {
        try checkCanRecord(category)
        record(.scratched, in: category)
    }

    private func checkCanRecord(_ category: ScoreCategory) throws {
        guard !isOver else { throw GameError.gameOver }
        guard hasRolled else { throw GameError.notRolledYet }
        guard currentPlayer.sheet.isOpen(category) else { throw GameError.categoryClosed }
    }

    private mutating func record(_ entry: ScoreEntry, in category: ScoreCategory) {
        players[currentPlayerIndex].sheet.record(entry, in: category)
        lastEvent = TurnEvent(playerIndex: currentPlayerIndex, category: category, entry: entry)
        advanceTurn()
    }

    private mutating func advanceTurn() {
        if players.allSatisfy({ $0.sheet.isComplete }) {
            let best = players.map(\.total).max() ?? 0
            outcome = .completed(winners: players.indices.filter { players[$0].total == best })
            return
        }
        var next = currentPlayerIndex
        repeat {
            next = (next + 1) % players.count
        } while players[next].sheet.isComplete
        currentPlayerIndex = next
        turnNumber += 1
        startTurn()
    }

    private mutating func startTurn() {
        dice = Array(repeating: 1, count: Game.diceCount)
        held = Array(repeating: false, count: Game.diceCount)
        rollsUsed = 0
    }

    // MARK: - Validación al restaurar

    /// Comprueba que un estado restaurado sea coherente con las reglas.
    public var isConsistent: Bool {
        guard version == Game.schemaVersion,
              Game.playerRange.contains(players.count),
              players.indices.contains(currentPlayerIndex),
              dice.count == Game.diceCount,
              held.count == Game.diceCount,
              dice.allSatisfy({ (1...6).contains($0) }),
              (0...Game.maxRolls).contains(rollsUsed),
              turnNumber >= 1,
              Game.validate(names: players.map(\.name)) == nil
        else { return false }

        if rollsUsed == 0 && held.contains(true) { return false }

        for player in players {
            for (category, entry) in player.sheet.entries {
                guard case let .scored(points, diceCount) = entry else { continue }
                if points < 0 { return false }
                if let face = category.face {
                    guard let diceCount, (1...5).contains(diceCount), points == diceCount * face else { return false }
                }
            }
        }

        if let outcome {
            guard !outcome.winners.isEmpty, outcome.winners.allSatisfy(players.indices.contains) else { return false }
        } else if currentPlayer.sheet.isComplete {
            return false
        }
        return true
    }
}
