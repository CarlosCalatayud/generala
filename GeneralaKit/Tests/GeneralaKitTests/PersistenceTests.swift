import XCTest
@testable import GeneralaKit

final class PersistenceTests: XCTestCase {
    private var directory: URL!
    private var fileURL: URL { directory.appendingPathComponent("Generala/partida.json") }

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("GeneralaTests-\(UUID().uuidString)", isDirectory: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: directory)
    }

    /// Partida con Beto en la tirada 2, dados 3, 3, 5, 3, 1 y los tres 3 conservados.
    private func midTurnGame() throws -> Game {
        var game = try Game(playerNames: ["Ana", "Beto", "Caro"])
        try game.playTurn([4, 4, 4, 2, 6], .fours, score: true)       // Ana 12
        try game.rollDice([3, 3, 2, 3, 1])                             // Beto, tirada 1
        try game.toggleHold(at: 0)
        try game.toggleHold(at: 1)
        try game.toggleHold(at: 3)
        try game.rollDice([5, 1])                                      // Beto, tirada 2
        return game
    }

    func testNoSavedGameAtFirstLaunch() {
        let repository = FileGameRepository(fileURL: fileURL)
        XCTAssertNil(repository.load())
        XCTAssertNil(repository.loadInProgress())
    }

    func testRestoresMidTurnGame() throws {
        let game = try midTurnGame()
        XCTAssertEqual(game.dice, [3, 3, 5, 3, 1])
        try FileGameRepository(fileURL: fileURL).save(game)

        // «Reabrir la app»: un repositorio nuevo sobre el mismo archivo.
        let restored = try XCTUnwrap(FileGameRepository(fileURL: fileURL).loadInProgress())
        XCTAssertEqual(restored, game)
        XCTAssertEqual(restored.players.map(\.name), ["Ana", "Beto", "Caro"])
        XCTAssertEqual(restored.currentPlayer.name, "Beto")
        XCTAssertEqual(restored.dice, [3, 3, 5, 3, 1])
        XCTAssertEqual(restored.held, [true, true, false, true, false])
        XCTAssertEqual(restored.rollsUsed, 2)
        XCTAssertEqual(restored.rollsLeft, 1)
        XCTAssertEqual(restored.players[0].sheet.summary(for: .fours), "3 dados de 4 · 12 puntos")
        XCTAssertEqual(restored.lastEvent?.category, .fours)
    }

    func testContinuePlayingAfterRestore() throws {
        try FileGameRepository(fileURL: fileURL).save(try midTurnGame())
        var restored = try XCTUnwrap(FileGameRepository(fileURL: fileURL).load())
        let rolled = try restored.roll(using: ScriptedDiceRoller([3, 3]))
        XCTAssertEqual(rolled, [2, 4])
        XCTAssertEqual(restored.dice, [3, 3, 3, 3, 3])
        XCTAssertEqual(restored.rollsUsed, 3)
        XCTAssertFalse(restored.isOver)
        XCTAssertEqual(restored.scoreOptions[.generala]?.points, 50)
    }

    func testRestoresScoredGeneralaForDouble() throws {
        var game = try Game(playerNames: ["Ana", "Beto"])
        try game.rollDice([6, 6, 6, 6, 1])
        for index in 0..<4 { try game.toggleHold(at: index) }
        try game.rollDice([6])
        try game.score(.generala)
        try game.playTurn([1, 2, 3, 4, 6], .ones)
        let repository = FileGameRepository(fileURL: fileURL)
        try repository.save(game)
        var restored = try XCTUnwrap(repository.load())
        try restored.rollDice([2, 2, 2, 2, 3])
        for index in 0..<4 { try restored.toggleHold(at: index) }
        try restored.rollDice([2])
        XCTAssertEqual(restored.scoreOptions[.doubleGenerala]?.points, 100)
    }

    func testCorruptFileIsDiscarded() throws {
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("esto no es json".utf8).write(to: fileURL)
        let repository = FileGameRepository(fileURL: fileURL)
        XCTAssertNil(repository.load())
        XCTAssertFalse(FileManager.default.fileExists(atPath: fileURL.path))
    }

    func testInconsistentDataIsDiscarded() throws {
        let game = try midTurnGame()
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: GameCoding.encode(game)) as? [String: Any])
        json["dice"] = [7, 3, 5, 3, 1]
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONSerialization.data(withJSONObject: json).write(to: fileURL)
        XCTAssertNil(FileGameRepository(fileURL: fileURL).load())

        json["dice"] = [3, 3, 5, 3, 1]
        json["currentPlayerIndex"] = 9
        try JSONSerialization.data(withJSONObject: json).write(to: fileURL)
        XCTAssertNil(FileGameRepository(fileURL: fileURL).load())

        json["currentPlayerIndex"] = 1
        json["version"] = 99
        try JSONSerialization.data(withJSONObject: json).write(to: fileURL)
        XCTAssertNil(FileGameRepository(fileURL: fileURL).load())
    }

    func testFinishedGameIsNotOfferedToContinue() throws {
        var game = try Game(playerNames: ["Ana", "Beto"])
        try game.rollDice([4, 4, 4, 4, 4])
        XCTAssertTrue(game.isOver)
        let repository = FileGameRepository(fileURL: fileURL)
        try repository.save(game)
        XCTAssertEqual(repository.load()?.outcome, .generalaServida(winner: 0))
        XCTAssertNil(repository.loadInProgress())
    }

    func testClearRemovesSavedGame() throws {
        let repository = FileGameRepository(fileURL: fileURL)
        try repository.save(try midTurnGame())
        try repository.clear()
        XCTAssertNil(repository.load())
    }

    func testInMemoryRepositoryRoundTrip() throws {
        let game = try midTurnGame()
        let repository = InMemoryGameRepository()
        XCTAssertNil(repository.load())
        try repository.save(game)
        XCTAssertEqual(repository.load(), game)
    }

    func testScriptedRollerRepeatsSequence() {
        let roller = ScriptedDiceRoller([1, 6])
        XCTAssertEqual((0..<4).map { _ in roller.nextValue() }, [1, 6, 1, 6])
        let random = RandomDiceRoller()
        XCTAssertTrue((0..<200).allSatisfy { _ in (1...6).contains(random.nextValue()) })
    }
}
