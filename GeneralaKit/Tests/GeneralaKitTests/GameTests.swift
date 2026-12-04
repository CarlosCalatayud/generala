import XCTest
@testable import GeneralaKit

final class GameTests: XCTestCase {
    private func dice(_ count: Int, _ face: Int) -> ScoreEntry { .scored(points: count * face, diceCount: count) }
    private func points(_ value: Int) -> ScoreEntry { .scored(points: value, diceCount: nil) }

    /// Rellena todas las casillas libres de un jugador con tachado.
    private func scratchAll(_ game: inout Game, player: Int) throws {
        for category in ScoreCategory.allCases where game.players[player].sheet.isOpen(category) {
            try game.set(.scratched, for: category, player: player)
        }
    }

    // MARK: - Alta

    func testCreatesGameWithEmptySheets() throws {
        let game = try Game(playerNames: [" Ana ", "Beto"])
        XCTAssertEqual(game.players.map(\.name), ["Ana", "Beto"])
        XCTAssertEqual(game.players.map(\.total), [0, 0])
        XCTAssertEqual(game.totalCells, 22)
        XCTAssertEqual(game.filledCells, 0)
        XCTAssertNil(game.outcome)
    }

    func testDefaultNamesAreValid() throws {
        XCTAssertNil(Game.validate(names: ["Anita que hasés", "Meme la combativa"]))
    }

    func testPlayerCountLimits() {
        XCTAssertEqual(Game.validate(names: ["Ana"]), .invalidPlayerCount)
        XCTAssertNil(Game.validate(names: (1...6).map { "J\($0)" }))
        XCTAssertEqual(Game.validate(names: (1...7).map { "J\($0)" }), .invalidPlayerCount)
    }

    func testEmptyAndDuplicateNames() {
        XCTAssertEqual(Game.validate(names: ["Ana", "   "]), .emptyName(index: 1))
        XCTAssertEqual(Game.validate(names: ["ana", "Ana"]), .duplicateName(index: 1))
        XCTAssertThrowsError(try Game(playerNames: ["Ana", "ANA"]))
    }

    // MARK: - Anotar en la tabla

    func testAnyCellInAnyOrder() throws {
        var game = try Game(playerNames: ["Ana", "Beto"])
        try game.set(dice(3, 4), for: .fours, player: 1)
        try game.set(points(30), for: .fullHouse, player: 0)
        try game.set(dice(2, 1), for: .ones, player: 1)
        XCTAssertEqual(game.players[0].total, 30)
        XCTAssertEqual(game.players[1].total, 14)
        XCTAssertEqual(game.players[1].sheet.summary(for: .fours), "3 dados de 4 · 12 puntos")
        XCTAssertEqual(game.filledCells, 3)
    }

    func testCorrectAndClearCell() throws {
        var game = try Game(playerNames: ["Ana", "Beto"])
        try game.set(dice(3, 4), for: .fours, player: 0)
        try game.set(dice(4, 4), for: .fours, player: 0)
        XCTAssertEqual(game.players[0].total, 16)
        try game.set(nil, for: .fours, player: 0)
        XCTAssertEqual(game.players[0].sheet.summary(for: .fours), "Pendiente")
        XCTAssertEqual(game.players[0].total, 0)
    }

    func testScratch() throws {
        var game = try Game(playerNames: ["Ana", "Beto"])
        try game.set(.scratched, for: .poker, player: 0)
        XCTAssertEqual(game.players[0].sheet.summary(for: .poker), "Tachada · 0 puntos")
        XCTAssertEqual(game.players[0].total, 0)
    }

    func testRejectsInvalidValues() throws {
        var game = try Game(playerNames: ["Ana", "Beto"])
        XCTAssertThrowsError(try game.set(.scored(points: 13, diceCount: 3), for: .fours, player: 0)) {
            XCTAssertEqual($0 as? GameError, .invalidPlay)
        }
        XCTAssertThrowsError(try game.set(points(20), for: .fours, player: 2)) {
            XCTAssertEqual($0 as? GameError, .invalidPlayer)
        }
    }

    func testDoubleGeneralaRequiresGeneralaWithFifty() throws {
        var game = try Game(playerNames: ["Ana", "Beto"])
        XCTAssertThrowsError(try game.set(points(100), for: .doubleGenerala, player: 0)) {
            XCTAssertEqual($0 as? GameError, .doubleGeneralaLocked)
        }
        try game.set(.scratched, for: .generala, player: 0)
        XCTAssertThrowsError(try game.set(points(100), for: .doubleGenerala, player: 0))
        try game.set(points(50), for: .generala, player: 0)
        try game.set(points(100), for: .doubleGenerala, player: 0)
        XCTAssertEqual(game.players[0].total, 150)
        // La Doble Generala tachada no depende de la Generala.
        try game.set(.scratched, for: .doubleGenerala, player: 1)
    }

    func testCannotChangeGeneralaWhileDoubleIsScored() throws {
        var game = try Game(playerNames: ["Ana", "Beto"])
        try game.set(points(50), for: .generala, player: 0)
        try game.set(points(100), for: .doubleGenerala, player: 0)
        XCTAssertThrowsError(try game.set(.scratched, for: .generala, player: 0)) {
            XCTAssertEqual($0 as? GameError, .generalaInUse)
        }
        XCTAssertThrowsError(try game.set(nil, for: .generala, player: 0))
        try game.set(nil, for: .doubleGenerala, player: 0)
        try game.set(.scratched, for: .generala, player: 0)
    }

    // MARK: - Fin de partida

    func testGeneralaServidaWinsImmediately() throws {
        var game = try Game(playerNames: ["Ana", "Beto"])
        try game.set(points(45), for: .poker, player: 0)
        try game.set(points(50), for: .generala, player: 0)
        try game.set(.servida, for: .generala, player: 1)
        XCTAssertEqual(game.outcome, .generalaServida(winner: 1))
        XCTAssertEqual(game.standings.map(\.name), ["Beto", "Ana"])
        XCTAssertTrue(game.standings[0].isWinner)
        XCTAssertFalse(game.isTie)
    }

    func testAfterEndOnlyFilledCellsCanBeCorrected() throws {
        var game = try Game(playerNames: ["Ana", "Beto"])
        try game.set(dice(2, 3), for: .threes, player: 0)
        try game.set(.servida, for: .generala, player: 1)
        XCTAssertFalse(game.canEdit(.fours, player: 0))
        XCTAssertThrowsError(try game.set(dice(1, 4), for: .fours, player: 0)) {
            XCTAssertEqual($0 as? GameError, .gameOver)
        }
        try game.set(dice(3, 3), for: .threes, player: 0)
        // Corregir la servida reabre la partida.
        try game.set(points(50), for: .generala, player: 1)
        XCTAssertNil(game.outcome)
        try game.set(dice(1, 4), for: .fours, player: 0)
    }

    func testEndsWhenAllCellsAreFilled() throws {
        var game = try Game(playerNames: ["Ana", "Beto"])
        try game.set(dice(5, 6), for: .sixes, player: 0)
        try scratchAll(&game, player: 0)
        XCTAssertNil(game.outcome, "Beto aún tiene casillas libres")
        try game.set(dice(4, 5), for: .fives, player: 1)
        try scratchAll(&game, player: 1)
        XCTAssertEqual(game.outcome, .completed(winners: [0]))
        XCTAssertEqual(game.filledCells, game.totalCells)
    }

    func testTieDeclaresAllWinners() throws {
        var game = try Game(playerNames: ["Ana", "Beto", "Caro"])
        try game.set(points(30), for: .fullHouse, player: 0)
        try game.set(points(30), for: .fullHouse, player: 1)
        try game.set(points(20), for: .straight, player: 2)
        for player in 0..<3 { try scratchAll(&game, player: player) }
        XCTAssertEqual(game.outcome, .completed(winners: [0, 1]))
        XCTAssertTrue(game.isTie)
        XCTAssertEqual(game.standings.map(\.name), ["Ana", "Beto", "Caro"])
    }

    func testStandingsByPoints() throws {
        var game = try Game(playerNames: ["Ana", "Beto", "Caro"])
        try game.set(points(20), for: .straight, player: 0)
        try game.set(points(45), for: .poker, player: 1)
        try game.set(points(35), for: .fullHouse, player: 2)
        XCTAssertEqual(game.standings.map(\.name), ["Beto", "Caro", "Ana"])
    }

    func testOnlyOneGeneralaServida() throws {
        var game = try Game(playerNames: ["Ana", "Beto"])
        try game.set(.servida, for: .generala, player: 0)
        XCTAssertThrowsError(try game.set(.servida, for: .generala, player: 1))
    }
}
