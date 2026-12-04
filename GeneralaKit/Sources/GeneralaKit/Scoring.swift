import Foundation

/// Reglas de puntuación puras, sin estado.
public enum Scoring {
    public static let straightPoints = 20
    public static let fullHousePoints = 30
    public static let pokerPoints = 40
    public static let firstRollBonus = 5
    public static let generalaPoints = 50
    public static let doubleGeneralaPoints = 100

    /// Cuántos dados muestran cada cara (índice 1…6; el índice 0 no se usa).
    public static func counts(_ dice: [Int]) -> [Int] {
        var counts = Array(repeating: 0, count: 7)
        for value in dice where (1...6).contains(value) {
            counts[value] += 1
        }
        return counts
    }

    public static func isStraight(_ dice: [Int]) -> Bool {
        let sorted = dice.sorted()
        return sorted == [1, 2, 3, 4, 5] || sorted == [2, 3, 4, 5, 6]
    }

    public static func isFullHouse(_ dice: [Int]) -> Bool {
        guard dice.count == 5 else { return false }
        return counts(dice).filter { $0 > 0 }.sorted() == [2, 3]
    }

    public static func isPoker(_ dice: [Int]) -> Bool {
        guard dice.count == 5 else { return false }
        return counts(dice).filter { $0 > 0 }.sorted() == [1, 4]
    }

    public static func isFiveOfAKind(_ dice: [Int]) -> Bool {
        guard dice.count == 5, let first = dice.first, (1...6).contains(first) else { return false }
        return dice.allSatisfy { $0 == first }
    }

    /// Cinco iguales en la primera tirada del turno: victoria inmediata.
    public static func isGeneralaServida(dice: [Int], rollNumber: Int) -> Bool {
        rollNumber == 1 && isFiveOfAKind(dice)
    }

    /// Puntos que se anotarían en `category` con los dados actuales.
    /// Devuelve `nil` si la categoría está cerrada o la jugada no es válida
    /// (en ese caso solo puede tacharse).
    public static func evaluate(
        _ category: ScoreCategory,
        dice: [Int],
        rollNumber: Int,
        sheet: ScoreSheet
    ) -> ScoreEntry? {
        guard sheet.isOpen(category), (1...3).contains(rollNumber), dice.count == 5 else { return nil }
        let firstRoll = rollNumber == 1
        let bonus = firstRoll ? firstRollBonus : 0

        if let face = category.face {
            let count = counts(dice)[face]
            return count > 0 ? .scored(points: count * face, diceCount: count) : nil
        }

        switch category {
        case .straight:
            return isStraight(dice) ? .scored(points: straightPoints + bonus, diceCount: nil) : nil
        case .fullHouse:
            return isFullHouse(dice) ? .scored(points: fullHousePoints + bonus, diceCount: nil) : nil
        case .poker:
            return isPoker(dice) ? .scored(points: pokerPoints + bonus, diceCount: nil) : nil
        case .generala:
            guard !firstRoll, isFiveOfAKind(dice) else { return nil }
            return .scored(points: generalaPoints, diceCount: nil)
        case .doubleGenerala:
            guard !firstRoll, isFiveOfAKind(dice), hasScoredGenerala(sheet) else { return nil }
            return .scored(points: doubleGeneralaPoints, diceCount: nil)
        default:
            return nil
        }
    }

    /// La Doble Generala solo se habilita si la Generala se anotó con 50 (no tachada).
    public static func hasScoredGenerala(_ sheet: ScoreSheet) -> Bool {
        sheet[.generala] == .scored(points: generalaPoints, diceCount: nil)
    }

    /// Todas las categorías válidas para anotar con la tirada actual.
    public static func options(dice: [Int], rollNumber: Int, sheet: ScoreSheet) -> [ScoreCategory: ScoreEntry] {
        var result: [ScoreCategory: ScoreEntry] = [:]
        for category in ScoreCategory.allCases {
            if let entry = evaluate(category, dice: dice, rollNumber: rollNumber, sheet: sheet) {
                result[category] = entry
            }
        }
        return result
    }

    // MARK: - Textos

    public static func pointsText(_ points: Int) -> String {
        points == 1 ? "1 punto" : "\(points) puntos"
    }

    public static func diceText(count: Int, face: Int) -> String {
        count == 1 ? "1 dado de \(face)" : "\(count) dados de \(face)"
    }

    /// Descripción de una entrada de la planilla.
    public static func describe(_ entry: ScoreEntry?, for category: ScoreCategory) -> String {
        guard let entry else { return "Pendiente" }
        switch entry {
        case .scratched:
            return "Tachada · 0 puntos"
        case let .scored(points, diceCount):
            if let face = category.face {
                let count = diceCount ?? (points / face)
                return "\(diceText(count: count, face: face)) · \(pointsText(points))"
            }
            return "\(category.name) · \(pointsText(points))"
        }
    }
}
