import XCTest
@testable import GeneralaKit

final class ScoringTests: XCTestCase {
    private let empty = ScoreSheet()

    private func eval(_ category: ScoreCategory, _ dice: [Int], roll: Int = 2, sheet: ScoreSheet = ScoreSheet()) -> ScoreEntry? {
        Scoring.evaluate(category, dice: dice, rollNumber: roll, sheet: sheet)
    }

    private func points(_ category: ScoreCategory, _ dice: [Int], roll: Int = 2, sheet: ScoreSheet = ScoreSheet()) -> Int? {
        eval(category, dice, roll: roll, sheet: sheet)?.points
    }

    // MARK: Planilla

    func testSheetHasElevenCategoriesAndStartsEmpty() {
        XCTAssertEqual(ScoreCategory.allCases.count, 11)
        XCTAssertEqual(empty.openCategories, ScoreCategory.allCases)
        XCTAssertEqual(empty.total, 0)
        XCTAssertFalse(empty.isComplete)
        XCTAssertEqual(ScoreCategory.allCases.map(\.name),
                       ["1", "2", "3", "4", "5", "6", "Escalera", "Full", "Póker", "Generala", "Doble Generala"])
    }

    // MARK: Conteo y numéricas

    func testCounts() {
        let counts = Scoring.counts([4, 4, 4, 2, 6])
        XCTAssertEqual(counts[4], 3)
        XCTAssertEqual(counts[2], 1)
        XCTAssertEqual(counts[6], 1)
        XCTAssertEqual(counts[1], 0)
    }

    func testNumericCategoriesFromExample() {
        let dice = [4, 4, 4, 2, 6]
        XCTAssertEqual(eval(.fours, dice), .scored(points: 12, diceCount: 3))
        XCTAssertEqual(points(.twos, dice), 2)
        XCTAssertEqual(points(.sixes, dice), 6)
        XCTAssertNil(eval(.ones, dice))
        XCTAssertNil(eval(.threes, dice))
        XCTAssertNil(eval(.fives, dice))
    }

    func testNumericHasNoFirstRollBonus() {
        XCTAssertEqual(points(.fours, [4, 4, 4, 2, 6], roll: 1), 12)
    }

    func testFiveOfAKindInNumericCategory() {
        XCTAssertEqual(eval(.threes, [3, 3, 3, 3, 3], roll: 2), .scored(points: 15, diceCount: 5))
    }

    // MARK: Escalera

    func testStraight() {
        XCTAssertEqual(points(.straight, [3, 5, 2, 6, 4], roll: 2), 20)
        XCTAssertEqual(points(.straight, [1, 2, 3, 4, 5], roll: 3), 20)
        XCTAssertEqual(points(.straight, [5, 4, 3, 2, 1], roll: 1), 25)
        XCTAssertNil(eval(.straight, [1, 2, 3, 4, 6]))
        XCTAssertNil(eval(.straight, [1, 2, 3, 4, 4]))
    }

    // MARK: Full

    func testFullHouse() {
        XCTAssertEqual(points(.fullHouse, [2, 2, 5, 5, 5], roll: 3), 30)
        XCTAssertEqual(points(.fullHouse, [6, 1, 6, 1, 6], roll: 1), 35)
        XCTAssertNil(eval(.fullHouse, [4, 4, 4, 4, 4]))
        XCTAssertNil(eval(.fullHouse, [4, 4, 4, 4, 2]))
        XCTAssertNil(eval(.fullHouse, [4, 4, 2, 2, 1]))
    }

    // MARK: Póker

    func testPoker() {
        XCTAssertEqual(points(.poker, [3, 3, 3, 3, 6], roll: 2), 40)
        XCTAssertEqual(points(.poker, [1, 5, 5, 5, 5], roll: 1), 45)
        XCTAssertNil(eval(.poker, [2, 2, 2, 2, 2], roll: 3))
        XCTAssertNil(eval(.poker, [2, 2, 2, 5, 5]))
    }

    // MARK: Generala y Doble

    func testGeneralaOnSecondOrThirdRoll() {
        XCTAssertEqual(points(.generala, [6, 6, 6, 6, 6], roll: 3), 50)
        XCTAssertEqual(points(.generala, [1, 1, 1, 1, 1], roll: 2), 50)
        XCTAssertNil(eval(.generala, [6, 6, 6, 6, 6], roll: 1), "En la primera tirada es Generala servida, no se anota")
        XCTAssertNil(eval(.generala, [6, 6, 6, 6, 5], roll: 2))
    }

    func testGeneralaAlreadyUsed() {
        let sheet = ScoreSheet(entries: [.generala: .scored(points: 50, diceCount: nil)])
        XCTAssertNil(eval(.generala, [5, 5, 5, 5, 5], roll: 2, sheet: sheet))
    }

    func testDoubleGeneralaRequiresScoredGenerala() {
        let scored = ScoreSheet(entries: [.generala: .scored(points: 50, diceCount: nil)])
        XCTAssertEqual(points(.doubleGenerala, [5, 5, 5, 5, 5], roll: 2, sheet: scored), 100)
        XCTAssertEqual(points(.doubleGenerala, [5, 5, 5, 5, 5], roll: 3, sheet: scored), 100)
        XCTAssertNil(eval(.doubleGenerala, [5, 5, 5, 5, 5], roll: 1, sheet: scored))

        let scratched = ScoreSheet(entries: [.generala: .scratched])
        XCTAssertNil(eval(.doubleGenerala, [5, 5, 5, 5, 5], roll: 3, sheet: scratched))

        XCTAssertNil(eval(.doubleGenerala, [5, 5, 5, 5, 5], roll: 2, sheet: empty), "Con la Generala pendiente no hay Doble")
        XCTAssertEqual(points(.generala, [5, 5, 5, 5, 5], roll: 2, sheet: empty), 50)

        let both = ScoreSheet(entries: [.generala: .scored(points: 50, diceCount: nil),
                                        .doubleGenerala: .scored(points: 100, diceCount: nil)])
        XCTAssertNil(eval(.doubleGenerala, [5, 5, 5, 5, 5], roll: 2, sheet: both))
    }

    func testGeneralaServidaDetection() {
        XCTAssertTrue(Scoring.isGeneralaServida(dice: [2, 2, 2, 2, 2], rollNumber: 1))
        XCTAssertFalse(Scoring.isGeneralaServida(dice: [2, 2, 2, 2, 2], rollNumber: 2))
        XCTAssertFalse(Scoring.isGeneralaServida(dice: [2, 2, 2, 2, 3], rollNumber: 1))
    }

    // MARK: Categorías usadas y sin tirada

    func testClosedCategoryIsNotOffered() {
        let sheet = ScoreSheet(entries: [.fours: .scored(points: 8, diceCount: 2)])
        XCTAssertNil(eval(.fours, [4, 4, 4, 4, 1], sheet: sheet))
        let options = Scoring.options(dice: [4, 4, 4, 4, 1], rollNumber: 2, sheet: sheet)
        XCTAssertNil(options[.fours])
        XCTAssertEqual(options[.poker]?.points, 40)
        XCTAssertEqual(options[.ones]?.points, 1)
    }

    func testNoOptionsBeforeFirstRoll() {
        XCTAssertTrue(Scoring.options(dice: [4, 4, 4, 2, 6], rollNumber: 0, sheet: empty).isEmpty)
    }

    // MARK: Descripciones

    func testDescriptions() {
        XCTAssertEqual(Scoring.describe(nil, for: .fullHouse), "Pendiente")
        XCTAssertEqual(Scoring.describe(.scratched, for: .straight), "Tachada · 0 puntos")
        XCTAssertEqual(Scoring.describe(.scored(points: 12, diceCount: 3), for: .fours), "3 dados de 4 · 12 puntos")
        XCTAssertEqual(Scoring.describe(.scored(points: 2, diceCount: 1), for: .twos), "1 dado de 2 · 2 puntos")
        XCTAssertEqual(Scoring.describe(.scored(points: 1, diceCount: 1), for: .ones), "1 dado de 1 · 1 punto")
        XCTAssertEqual(Scoring.describe(.scored(points: 45, diceCount: nil), for: .poker), "Póker · 45 puntos")
        XCTAssertEqual(Scoring.describe(.scored(points: 35, diceCount: nil), for: .fullHouse), "Full · 35 puntos")
        XCTAssertEqual(Scoring.describe(.scored(points: 100, diceCount: nil), for: .doubleGenerala), "Doble Generala · 100 puntos")
    }
}
