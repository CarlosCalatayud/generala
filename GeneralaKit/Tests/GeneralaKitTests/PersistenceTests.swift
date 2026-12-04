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

    /// Partida a medias: Ana con 3 dados de 4 y Generala 50; Beto con la Escalera tachada.
    private func halfwayGame() throws -> Game {
        var game = try Game(playerNames: ["Ana", "Beto", "Caro"])
        try game.set(.scored(points: 12, diceCount: 3), for: .fours, player: 0)
        try game.set(.scored(points: 50, diceCount: nil), for: .generala, player: 0)
        try game.set(.scratched, for: .straight, player: 1)
        return game
    }

    private func writeJSON(_ json: [String: Any]) throws {
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONSerialization.data(withJSONObject: json).write(to: fileURL)
    }

    func testNoSavedGameAtFirstLaunch() {
        let repository = FileGameRepository(fileURL: fileURL)
        XCTAssertNil(repository.load())
        XCTAssertNil(repository.loadInProgress())
    }

    func testRestoresTable() throws {
        let game = try halfwayGame()
        try FileGameRepository(fileURL: fileURL).save(game)

        // «Reabrir la app»: un repositorio nuevo sobre el mismo archivo.
        let restored = try XCTUnwrap(FileGameRepository(fileURL: fileURL).loadInProgress())
        XCTAssertEqual(restored, game)
        XCTAssertEqual(restored.players.map(\.name), ["Ana", "Beto", "Caro"])
        XCTAssertEqual(restored.players[0].sheet.summary(for: .fours), "3 dados de 4 · 12 puntos")
        XCTAssertEqual(restored.players[1].sheet.summary(for: .straight), "Tachada · 0 puntos")
        XCTAssertEqual(restored.players[2].sheet.summary(for: .ones), "Pendiente")
        XCTAssertEqual(restored.players.map(\.total), [62, 0, 0])
    }

    func testRestoresScoredGeneralaForDouble() throws {
        let repository = FileGameRepository(fileURL: fileURL)
        try repository.save(try halfwayGame())
        var restored = try XCTUnwrap(repository.load())
        XCTAssertEqual(restored.options(for: .doubleGenerala, player: 0), [.scored(points: 100, diceCount: nil)])
        try restored.set(.scored(points: 100, diceCount: nil), for: .doubleGenerala, player: 0)
        XCTAssertEqual(restored.players[0].total, 162)
    }

    func testCorruptFileIsDiscarded() throws {
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("esto no es json".utf8).write(to: fileURL)
        let repository = FileGameRepository(fileURL: fileURL)
        XCTAssertNil(repository.load())
        XCTAssertFalse(FileManager.default.fileExists(atPath: fileURL.path))
    }

    func testInconsistentDataIsDiscarded() throws {
        let game = try halfwayGame()
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: GameCoding.encode(game)) as? [String: Any])

        var wrongVersion = json
        wrongVersion["version"] = 1
        try writeJSON(wrongVersion)
        XCTAssertNil(FileGameRepository(fileURL: fileURL).load())

        // Doble Generala sin Generala anotada con 50.
        var bad = try Game(playerNames: ["Ana", "Beto"])
        try bad.set(.scored(points: 50, diceCount: nil), for: .generala, player: 0)
        try bad.set(.scored(points: 100, diceCount: nil), for: .doubleGenerala, player: 0)
        var text = try XCTUnwrap(String(data: GameCoding.encode(bad), encoding: .utf8))
        text = text.replacingOccurrences(of: "\"points\" : 50", with: "\"points\" : 55")
        try Data(text.utf8).write(to: fileURL)
        XCTAssertNil(FileGameRepository(fileURL: fileURL).load())
    }

    func testFinishedGameIsNotOfferedToContinue() throws {
        var game = try Game(playerNames: ["Ana", "Beto"])
        try game.set(.servida, for: .generala, player: 0)
        XCTAssertTrue(game.isOver)
        let repository = FileGameRepository(fileURL: fileURL)
        try repository.save(game)
        XCTAssertEqual(repository.load()?.outcome, .generalaServida(winner: 0))
        XCTAssertNil(repository.loadInProgress())
    }

    func testClearRemovesSavedGame() throws {
        let repository = FileGameRepository(fileURL: fileURL)
        try repository.save(try halfwayGame())
        try repository.clear()
        XCTAssertNil(repository.load())
    }

    func testInMemoryRepositoryRoundTrip() throws {
        let game = try halfwayGame()
        let repository = InMemoryGameRepository()
        XCTAssertNil(repository.load())
        try repository.save(game)
        XCTAssertEqual(repository.load(), game)
    }
}
