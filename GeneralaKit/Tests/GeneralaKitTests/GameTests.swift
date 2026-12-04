import XCTest
@testable import GeneralaKit

/// Ayudas para jugar turnos de forma determinista.
extension Game {
    mutating func rollDice(_ values: [Int]) throws {
        try roll(using: ScriptedDiceRoller(values))
    }

    /// Tira una vez con `values` y registra `category` (anotándola si `score` es true, o tachándola).
    mutating func playTurn(_ values: [Int], _ category: ScoreCategory, score: Bool = false) throws {
        try rollDice(values)
        if score { try self.score(category) } else { try scratch(category) }
    }
}

final class GameSetupTests: XCTestCase {
    func testCreatesGameWithTwoPlayers() throws {
        let game = try Game(playerNames: ["Ana", "Beto"])
        XCTAssertEqual(game.players.map(\.name), ["Ana", "Beto"])
        XCTAssertEqual(game.players.map(\.total), [0, 0])
        XCTAssertTrue(game.players.allSatisfy { $0.sheet.openCategories.count == 11 })
        XCTAssertEqual(game.currentPlayer.name, "Ana")
        XCTAssertEqual(game.rollsUsed, 0)
        XCTAssertFalse(game.isOver)
    }

    func testPlayerCountLimits() {
        XCTAssertThrowsError(try Game(playerNames: ["Ana"])) { XCTAssertEqual($0 as? GameError, .invalidPlayerCount) }
        XCTAssertThrowsError(try Game(playerNames: (1...7).map { "J\($0)" })) { XCTAssertEqual($0 as? GameError, .invalidPlayerCount) }
        XCTAssertNoThrow(try Game(playerNames: (1...6).map { "J\($0)" }))
    }

    func testNameValidation() throws {
        XCTAssertEqual(Game.validate(names: ["Ana", "   "]), .emptyName(index: 1))
        XCTAssertEqual(Game.validate(names: ["ana", "Ana"]), .duplicateName(index: 1))
        XCTAssertEqual(Game.validate(names: [" Ana ", "Beto"]), nil)
        let game = try Game(playerNames: ["  Ana ", "Beto"])
        XCTAssertEqual(game.players[0].name, "Ana")
    }

    func testTurnOrderRotates() throws {
        var game = try Game(playerNames: ["Ana", "Beto", "Caro"])
        XCTAssertEqual(game.currentPlayer.name, "Ana")
        try game.playTurn([1, 2, 3, 4, 6], .ones)
        XCTAssertEqual(game.currentPlayer.name, "Beto")
        try game.playTurn([1, 2, 3, 4, 6], .ones)
        XCTAssertEqual(game.currentPlayer.name, "Caro")
        try game.playTurn([1, 2, 3, 4, 6], .ones)
        XCTAssertEqual(game.currentPlayer.name, "Ana")
        XCTAssertEqual(game.turnNumber, 4)
    }
}

final class TurnFlowTests: XCTestCase {
    private func newGame() throws -> Game { try Game(playerNames: ["Ana", "Beto"]) }

    func testCannotRecordOrHoldBeforeFirstRoll() throws {
        var game = try newGame()
        XCTAssertTrue(game.canRoll)
        XCTAssertFalse(game.canRecord)
        XCTAssertFalse(game.canToggleHold)
        XCTAssertTrue(game.scoreOptions.isEmpty)
        XCTAssertThrowsError(try game.score(.ones)) { XCTAssertEqual($0 as? GameError, .notRolledYet) }
        XCTAssertThrowsError(try game.scratch(.ones)) { XCTAssertEqual($0 as? GameError, .notRolledYet) }
        XCTAssertThrowsError(try game.toggleHold(at: 0)) { XCTAssertEqual($0 as? GameError, .notRolledYet) }
    }

    func testFirstRollThrowsAllFiveDice() throws {
        var game = try newGame()
        let rolled = try game.roll(using: ScriptedDiceRoller([4, 4, 4, 2, 6]))
        XCTAssertEqual(rolled, [0, 1, 2, 3, 4])
        XCTAssertEqual(game.dice, [4, 4, 4, 2, 6])
        XCTAssertEqual(game.rollsUsed, 1)
        XCTAssertEqual(game.rollsLeft, 2)
    }

    func testHeldDiceDoNotChange() throws {
        var game = try newGame()
        try game.rollDice([4, 4, 4, 2, 6])
        try game.toggleHold(at: 0)
        try game.toggleHold(at: 1)
        try game.toggleHold(at: 2)
        let rolled = try game.roll(using: ScriptedDiceRoller([1, 3]))
        XCTAssertEqual(rolled, [3, 4])
        XCTAssertEqual(game.dice, [4, 4, 4, 1, 3])
        XCTAssertEqual(game.held, [true, true, true, false, false])
        XCTAssertEqual(game.rollsUsed, 2)
    }

    func testToggleHoldTwiceReleases() throws {
        var game = try newGame()
        try game.rollDice([1, 2, 3, 4, 5])
        try game.toggleHold(at: 3)
        XCTAssertTrue(game.held[3])
        try game.toggleHold(at: 3)
        XCTAssertFalse(game.held[3])
        XCTAssertThrowsError(try game.toggleHold(at: 5)) { XCTAssertEqual($0 as? GameError, .invalidDieIndex) }
    }

    func testRollLimitIsThree() throws {
        var game = try newGame()
        try game.rollDice([1, 2, 3, 4, 6])
        try game.rollDice([1, 2, 3, 4, 6])
        XCTAssertTrue(game.canRoll)
        try game.rollDice([1, 2, 3, 4, 6])
        XCTAssertEqual(game.rollsUsed, 3)
        XCTAssertFalse(game.canRoll)
        XCTAssertFalse(game.canToggleHold)
        let before = game.dice
        XCTAssertThrowsError(try game.rollDice([5, 5, 5, 5, 5])) { XCTAssertEqual($0 as? GameError, .noRollsLeft) }
        XCTAssertEqual(game.dice, before)
        XCTAssertThrowsError(try game.toggleHold(at: 0)) { XCTAssertEqual($0 as? GameError, .noRollsLeft) }
        XCTAssertTrue(game.canRecord, "Tras la tercera tirada todavía se puede anotar")
    }

    func testRollDisabledWhenAllFiveHeld() throws {
        var game = try newGame()
        try game.rollDice([1, 2, 3, 4, 6])
        for index in 0..<5 { try game.toggleHold(at: index) }
        XCTAssertFalse(game.canRoll)
        XCTAssertThrowsError(try game.rollDice([5])) { XCTAssertEqual($0 as? GameError, .allDiceHeld) }
        XCTAssertEqual(game.rollsUsed, 1)
        try game.toggleHold(at: 4)
        XCTAssertTrue(game.canRoll)
    }

    func testScoreValidCategoryAndPassTurn() throws {
        var game = try newGame()
        try game.rollDice([4, 4, 4, 2, 6])
        try game.rollDice([4, 4, 4, 2, 6])
        XCTAssertEqual(game.scoreOptions[.fours], .scored(points: 12, diceCount: 3))
        try game.score(.fours)
        XCTAssertEqual(game.players[0].sheet[.fours], .scored(points: 12, diceCount: 3))
        XCTAssertEqual(game.players[0].sheet.summary(for: .fours), "3 dados de 4 · 12 puntos")
        XCTAssertEqual(game.players[0].total, 12)
        // Nuevo turno: dados y selección reiniciados.
        XCTAssertEqual(game.currentPlayer.name, "Beto")
        XCTAssertEqual(game.rollsUsed, 0)
        XCTAssertEqual(game.held, [false, false, false, false, false])
        XCTAssertFalse(game.canRecord)
        XCTAssertEqual(game.lastEvent?.category, .fours)
    }

    func testCannotScoreInvalidPlay() throws {
        var game = try newGame()
        try game.rollDice([4, 4, 4, 2, 6])
        let before = game
        XCTAssertNil(game.option(for: .ones))
        XCTAssertThrowsError(try game.score(.ones)) { XCTAssertEqual($0 as? GameError, .invalidPlay) }
        XCTAssertEqual(game, before)
    }

    func testScratchEvenWithValidPlay() throws {
        var game = try newGame()
        try game.rollDice([2, 2, 5, 5, 5])
        XCTAssertNotNil(game.option(for: .fullHouse))
        try game.scratch(.fullHouse)
        XCTAssertEqual(game.players[0].sheet[.fullHouse], .scratched)
        XCTAssertEqual(game.players[0].sheet.summary(for: .fullHouse), "Tachada · 0 puntos")
        XCTAssertEqual(game.players[0].sheet.summary(for: .straight), "Pendiente")
        XCTAssertEqual(game.players[0].total, 0)
        XCTAssertEqual(game.currentPlayer.name, "Beto")
    }

    func testScratchCategoryWithoutPlay() throws {
        var game = try newGame()
        try game.rollDice([4, 4, 4, 2, 6])
        try game.scratch(.ones)
        XCTAssertEqual(game.players[0].sheet[.ones], .scratched)
    }

    func testUsedCategoryStaysClosedAndIsPerPlayer() throws {
        var game = try newGame()
        try game.playTurn([4, 4, 1, 2, 6], .fours, score: true)      // Ana: 8 en el 4
        XCTAssertTrue(game.currentPlayer.sheet.isOpen(.fours), "La categoría de Beto sigue libre")
        try game.playTurn([1, 2, 3, 4, 6], .ones)                      // Beto
        try game.rollDice([4, 4, 4, 4, 1])                               // Ana otra vez
        XCTAssertNil(game.scoreOptions[.fours])
        XCTAssertThrowsError(try game.score(.fours)) { XCTAssertEqual($0 as? GameError, .categoryClosed) }
        XCTAssertThrowsError(try game.scratch(.fours)) { XCTAssertEqual($0 as? GameError, .categoryClosed) }
        XCTAssertEqual(game.players[0].sheet[.fours], .scored(points: 8, diceCount: 2))
    }

    func testFirstRollBonuses() throws {
        var game = try Game(playerNames: ["Ana", "Beto"])
        try game.playTurn([5, 4, 3, 2, 1], .straight, score: true)   // Ana, tirada 1
        XCTAssertEqual(game.players[0].sheet[.straight]?.points, 25)

        try game.rollDice([6, 1, 6, 1, 6])                            // Beto, tirada 1
        try game.rollDice([6, 1, 6, 1, 6])                            // Beto, tirada 2
        try game.score(.fullHouse)
        XCTAssertEqual(game.players[1].sheet[.fullHouse]?.points, 30)

        try game.playTurn([1, 5, 5, 5, 5], .poker, score: true)      // Ana, tirada 1
        XCTAssertEqual(game.players[0].sheet[.poker]?.points, 45)
        XCTAssertEqual(game.players[0].sheet.summary(for: .poker), "Póker · 45 puntos")
    }
}

final class GameEndTests: XCTestCase {
    func testGeneralaServidaWinsImmediatelyEvenWithFewerPoints() throws {
        var game = try Game(playerNames: ["Ana", "Beto"])
        try game.playTurn([1, 5, 5, 5, 5], .poker, score: true)       // Ana 45
        try game.playTurn([1, 2, 3, 4, 6], .ones)                      // Beto 0
        try game.playTurn([1, 2, 3, 4, 6], .ones)                      // Ana
        try game.rollDice([2, 2, 2, 2, 2])                             // Beto: servida
        XCTAssertTrue(game.isOver)
        XCTAssertEqual(game.outcome, .generalaServida(winner: 1))
        XCTAssertEqual(game.winners, [1])
        XCTAssertEqual(game.standings.map(\.name), ["Beto", "Ana"])
        XCTAssertEqual(game.standings.first?.isWinner, true)
        XCTAssertFalse(game.canRoll)
        XCTAssertFalse(game.canRecord)
        XCTAssertThrowsError(try game.rollDice([1])) { XCTAssertEqual($0 as? GameError, .gameOver) }
        XCTAssertThrowsError(try game.score(.twos)) { XCTAssertEqual($0 as? GameError, .gameOver) }
    }

    func testGeneralaServidaEvenWithGeneralaCategoryUsed() throws {
        var game = try Game(playerNames: ["Ana", "Beto"])
        try game.rollDice([1, 2, 3, 4, 6])
        try game.scratch(.generala)                                    // Ana tacha Generala
        try game.playTurn([1, 2, 3, 4, 6], .ones)                      // Beto
        try game.rollDice([6, 6, 6, 6, 6])                             // Ana: servida
        XCTAssertEqual(game.outcome, .generalaServida(winner: 0))
    }

    func testFiveOfAKindOnSecondRollDoesNotEndGame() throws {
        var game = try Game(playerNames: ["Ana", "Beto"])
        try game.rollDice([3, 3, 3, 3, 1])
        for index in 0..<4 { try game.toggleHold(at: index) }
        try game.rollDice([3])
        XCTAssertEqual(game.dice, [3, 3, 3, 3, 3])
        XCTAssertFalse(game.isOver)
        XCTAssertEqual(game.scoreOptions[.generala]?.points, 50)
        XCTAssertNil(game.scoreOptions[.doubleGenerala])
    }

    func testDoubleGeneralaAfterScoringGenerala() throws {
        var game = try Game(playerNames: ["Ana", "Beto"])
        // Ana: Generala en la segunda tirada.
        try game.rollDice([4, 4, 4, 4, 1])
        for index in 0..<4 { try game.toggleHold(at: index) }
        try game.rollDice([4])
        try game.score(.generala)
        XCTAssertEqual(game.players[0].sheet.summary(for: .generala), "Generala · 50 puntos")
        try game.playTurn([1, 2, 3, 4, 6], .ones)                      // Beto
        // Ana: cinco iguales en la tercera tirada de un turno posterior.
        try game.rollDice([5, 5, 1, 2, 3])
        try game.toggleHold(at: 0); try game.toggleHold(at: 1)
        try game.rollDice([5, 1, 1])
        try game.toggleHold(at: 2)
        try game.rollDice([5, 5])
        XCTAssertEqual(game.dice, [5, 5, 5, 5, 5])
        XCTAssertEqual(game.scoreOptions[.doubleGenerala]?.points, 100)
        try game.score(.doubleGenerala)
        XCTAssertEqual(game.players[0].total, 150)
        XCTAssertEqual(game.players[0].sheet.summary(for: .doubleGenerala), "Doble Generala · 100 puntos")
    }

    func testScratchedGeneralaDoesNotEnableDouble() throws {
        var game = try Game(playerNames: ["Ana", "Beto"])
        try game.playTurn([1, 2, 3, 4, 6], .generala)                  // Ana tacha Generala
        try game.playTurn([1, 2, 3, 4, 6], .ones)                      // Beto
        try game.rollDice([2, 2, 2, 2, 1])
        for index in 0..<4 { try game.toggleHold(at: index) }
        try game.rollDice([2])
        XCTAssertNil(game.scoreOptions[.doubleGenerala])
        XCTAssertThrowsError(try game.score(.doubleGenerala)) { XCTAssertEqual($0 as? GameError, .invalidPlay) }
        XCTAssertNoThrow(try game.scratch(.doubleGenerala))
    }

    /// Juega una partida completa: cada jugador registra sus 11 categorías en orden.
    /// `scoreOnes[i]` indica si el jugador i anota el 1 (con un dado de 1) en vez de tacharlo.
    private func playFullGame(names: [String], onesDice: [[Int]]) throws -> Game {
        var game = try Game(playerNames: names)
        for (round, category) in ScoreCategory.allCases.enumerated() {
            for player in names.indices {
                XCTAssertFalse(game.isOver, "La partida no debe terminar antes de tiempo (ronda \(round + 1))")
                XCTAssertEqual(game.currentPlayerIndex, player)
                if category == .ones {
                    try game.playTurn(onesDice[player], .ones, score: true)
                } else {
                    try game.playTurn([1, 2, 3, 4, 6], category)
                }
            }
        }
        return game
    }

    func testGameEndsWhenAllSheetsComplete() throws {
        let game = try playFullGame(names: ["Ana", "Beto", "Caro"],
                                    onesDice: [[1, 2, 3, 4, 6], [1, 1, 1, 4, 6], [1, 1, 3, 4, 6]])
        XCTAssertTrue(game.isOver)
        XCTAssertEqual(game.outcome, .completed(winners: [1]))
        XCTAssertFalse(game.isTie)
        XCTAssertEqual(game.standings.map(\.name), ["Beto", "Caro", "Ana"])
        XCTAssertEqual(game.standings.map(\.total), [3, 2, 1])
        XCTAssertTrue(game.players.allSatisfy { $0.sheet.isComplete })
    }

    func testTieShowsAllWinners() throws {
        let game = try playFullGame(names: ["Ana", "Beto", "Caro"],
                                    onesDice: [[1, 1, 3, 4, 6], [1, 1, 2, 4, 6], [1, 2, 3, 4, 6]])
        XCTAssertEqual(game.outcome, .completed(winners: [0, 1]))
        XCTAssertTrue(game.isTie)
        XCTAssertEqual(game.standings.filter(\.isWinner).map(\.name), ["Ana", "Beto"])
        XCTAssertEqual(game.standings.map(\.name), ["Ana", "Beto", "Caro"])
    }

    func testGameNotOverUntilLastPlayerCompletes() throws {
        var game = try Game(playerNames: ["Ana", "Beto"])
        for category in ScoreCategory.allCases {
            try game.playTurn([1, 2, 3, 4, 6], category)               // Ana
            if category == .doubleGenerala {
                XCTAssertTrue(game.players[0].sheet.isComplete)
                XCTAssertFalse(game.isOver)
                XCTAssertEqual(game.currentPlayer.name, "Beto")
            }
            try game.playTurn([1, 2, 3, 4, 6], category)               // Beto
        }
        XCTAssertTrue(game.isOver)
        XCTAssertTrue(game.isTie)
    }
}
