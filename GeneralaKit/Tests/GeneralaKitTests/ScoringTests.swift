import XCTest
@testable import GeneralaKit

final class ScoringTests: XCTestCase {
    private let empty = ScoreSheet()

    func testElevenCategoriesInOrder() {
        XCTAssertEqual(ScoreCategory.allCases.map(\.name),
                       ["1", "2", "3", "4", "5", "6", "Escalera", "Full", "Póker", "Generala", "Doble Generala"])
    }

    func testInitialSheet() {
        XCTAssertEqual(empty.total, 0)
        XCTAssertEqual(empty.filledCount, 0)
        XCTAssertFalse(empty.isComplete)
        XCTAssertEqual(empty.summary(for: .fours), "Pendiente")
    }

    // MARK: - Opciones del desplegable

    func testNumericOptionsAreOneToFiveDice() {
        let options = Scoring.options(for: .fours, sheet: empty)
        XCTAssertEqual(options, (1...5).map { .scored(points: $0 * 4, diceCount: $0) })
        XCTAssertEqual(options.map { Scoring.optionTitle($0, for: .fours) },
                       ["1 dado · 4 puntos", "2 dados · 8 puntos", "3 dados · 12 puntos",
                        "4 dados · 16 puntos", "5 dados · 20 puntos"])
    }

    func testOnesOptions() {
        XCTAssertEqual(Scoring.options(for: .ones, sheet: empty).map(\.points), [1, 2, 3, 4, 5])
        XCTAssertEqual(Scoring.optionTitle(.scored(points: 1, diceCount: 1), for: .ones), "1 dado · 1 punto")
    }

    func testSpecialOptionsArmadaAndServida() {
        XCTAssertEqual(Scoring.options(for: .straight, sheet: empty).map(\.points), [20, 25])
        XCTAssertEqual(Scoring.options(for: .fullHouse, sheet: empty).map(\.points), [30, 35])
        XCTAssertEqual(Scoring.options(for: .poker, sheet: empty).map(\.points), [40, 45])
        XCTAssertEqual(Scoring.options(for: .straight, sheet: empty).map { Scoring.optionTitle($0, for: .straight) },
                       ["Armada · 20 puntos", "Servida · 25 puntos"])
        XCTAssertEqual(Scoring.options(for: .fullHouse, sheet: empty).map { Scoring.optionTitle($0, for: .fullHouse) },
                       ["Armado · 30 puntos", "Servido · 35 puntos"])
    }

    func testGeneralaOptions() {
        XCTAssertEqual(Scoring.options(for: .generala, sheet: empty),
                       [.scored(points: 50, diceCount: nil), .servida])
        XCTAssertEqual(Scoring.optionTitle(.servida, for: .generala), "Servida · gana la partida")
    }

    func testDoubleGeneralaNeedsGeneralaWithFifty() {
        XCTAssertEqual(Scoring.options(for: .doubleGenerala, sheet: empty), [])
        let scratched = ScoreSheet(entries: [.generala: .scratched])
        XCTAssertEqual(Scoring.options(for: .doubleGenerala, sheet: scratched), [])
        let scored = ScoreSheet(entries: [.generala: .scored(points: 50, diceCount: nil)])
        XCTAssertEqual(Scoring.options(for: .doubleGenerala, sheet: scored), [.scored(points: 100, diceCount: nil)])
    }

    func testScratchIsAlwaysValid() {
        for category in ScoreCategory.allCases {
            XCTAssertTrue(Scoring.isValid(.scratched, for: category, sheet: empty), category.name)
        }
    }

    func testInvalidValues() {
        XCTAssertFalse(Scoring.isValid(.scored(points: 13, diceCount: 3), for: .fours, sheet: empty))
        XCTAssertFalse(Scoring.isValid(.scored(points: 24, diceCount: 6), for: .fours, sheet: empty))
        XCTAssertFalse(Scoring.isValid(.scored(points: 22, diceCount: nil), for: .straight, sheet: empty))
        XCTAssertFalse(Scoring.isValid(.servida, for: .poker, sheet: empty))
    }

    // MARK: - Descripciones

    func testDescriptions() {
        XCTAssertEqual(Scoring.describe(nil, for: .fours), "Pendiente")
        XCTAssertEqual(Scoring.describe(.scratched, for: .fours), "Tachada · 0 puntos")
        XCTAssertEqual(Scoring.describe(.scored(points: 12, diceCount: 3), for: .fours), "3 dados de 4 · 12 puntos")
        XCTAssertEqual(Scoring.describe(.scored(points: 2, diceCount: 1), for: .twos), "1 dado de 2 · 2 puntos")
        XCTAssertEqual(Scoring.describe(.scored(points: 20, diceCount: nil), for: .straight), "Escalera · 20 puntos")
        XCTAssertEqual(Scoring.describe(.scored(points: 35, diceCount: nil), for: .fullHouse), "Full servido · 35 puntos")
        XCTAssertEqual(Scoring.describe(.scored(points: 50, diceCount: nil), for: .generala), "Generala · 50 puntos")
        XCTAssertEqual(Scoring.describe(.servida, for: .generala), "Generala servida · gana la partida")
        XCTAssertEqual(Scoring.describe(.scored(points: 100, diceCount: nil), for: .doubleGenerala), "Doble Generala · 100 puntos")
    }

    func testPointsText() {
        XCTAssertEqual(Scoring.pointsText(1), "1 punto")
        XCTAssertEqual(Scoring.pointsText(0), "0 puntos")
    }
}
