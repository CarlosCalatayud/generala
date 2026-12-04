import Foundation

/// Reglas de puntuación del anotador, sin estado: qué se puede anotar en cada casilla.
public enum Scoring {
    public static let straightPoints = 20
    public static let fullHousePoints = 30
    public static let pokerPoints = 40
    /// Bono por formar la jugada en la primera tirada («servida»).
    public static let servidaBonus = 5
    public static let generalaPoints = 50
    public static let doubleGeneralaPoints = 100

    /// Puntos de una jugada especial armada (sin bono), o `nil` para las numéricas y la Generala.
    static func basePoints(_ category: ScoreCategory) -> Int? {
        switch category {
        case .straight: return straightPoints
        case .fullHouse: return fullHousePoints
        case .poker: return pokerPoints
        default: return nil
        }
    }

    /// Valores que ofrece el desplegable de una casilla, sin contar «Tachar».
    /// - Del 1 al 6: de 1 a 5 dados de esa cara.
    /// - Escalera, Full y Póker: armada o servida (+5).
    /// - Generala: armada (50) o servida (gana la partida).
    /// - Doble Generala: 100, solo si la Generala ya está anotada con 50.
    public static func options(for category: ScoreCategory, sheet: ScoreSheet) -> [ScoreEntry] {
        if let face = category.face {
            return (1...5).map { .scored(points: $0 * face, diceCount: $0) }
        }
        if let base = basePoints(category) {
            return [.scored(points: base, diceCount: nil), .scored(points: base + servidaBonus, diceCount: nil)]
        }
        switch category {
        case .generala:
            return [.scored(points: generalaPoints, diceCount: nil), .servida]
        case .doubleGenerala:
            return hasScoredGenerala(sheet) ? [.scored(points: doubleGeneralaPoints, diceCount: nil)] : []
        default:
            return []
        }
    }

    /// Tachar siempre es válido; el resto debe ser una de las opciones de la casilla.
    public static func isValid(_ entry: ScoreEntry, for category: ScoreCategory, sheet: ScoreSheet) -> Bool {
        entry == .scratched || options(for: category, sheet: sheet).contains(entry)
    }

    /// La Doble Generala solo se habilita si la Generala se anotó con 50 (no tachada).
    public static func hasScoredGenerala(_ sheet: ScoreSheet) -> Bool {
        sheet[.generala] == .scored(points: generalaPoints, diceCount: nil)
    }

    // MARK: - Textos

    public static func pointsText(_ points: Int) -> String {
        points == 1 ? "1 punto" : "\(points) puntos"
    }

    public static func diceText(count: Int, face: Int) -> String {
        count == 1 ? "1 dado de \(face)" : "\(count) dados de \(face)"
    }

    /// Si una jugada especial se anotó con el bono de primera tirada.
    static func isServida(_ entry: ScoreEntry, for category: ScoreCategory) -> Bool {
        if entry == .servida { return true }
        guard let base = basePoints(category) else { return false }
        return entry == .scored(points: base + servidaBonus, diceCount: nil)
    }

    /// Adjetivo «servida/servido» concordado con la jugada.
    static func servidaWord(_ category: ScoreCategory) -> String {
        switch category {
        case .fullHouse, .poker: return "servido"
        default: return "servida"
        }
    }

    /// Texto de una opción del desplegable: «3 dados · 12 puntos», «Servido · 35 puntos»…
    public static func optionTitle(_ entry: ScoreEntry, for category: ScoreCategory) -> String {
        switch entry {
        case .scratched:
            return "Tachar · 0 puntos"
        case .servida:
            return "Servida · gana la partida"
        case let .scored(points, diceCount):
            if category.face != nil, let diceCount {
                return "\(diceCount == 1 ? "1 dado" : "\(diceCount) dados") · \(pointsText(points))"
            }
            if isServida(entry, for: category) {
                return "\(servidaWord(category).capitalized) · \(pointsText(points))"
            }
            if category == .doubleGenerala { return pointsText(points) }
            return "\(category == .fullHouse || category == .poker ? "Armado" : "Armada") · \(pointsText(points))"
        }
    }

    /// Descripción de una casilla de la planilla.
    public static func describe(_ entry: ScoreEntry?, for category: ScoreCategory) -> String {
        guard let entry else { return "Pendiente" }
        switch entry {
        case .scratched:
            return "Tachada · 0 puntos"
        case .servida:
            return "Generala servida · gana la partida"
        case let .scored(points, diceCount):
            if let face = category.face {
                let count = diceCount ?? (points / face)
                return "\(diceText(count: count, face: face)) · \(pointsText(points))"
            }
            if isServida(entry, for: category) {
                return "\(category.name) \(servidaWord(category)) · \(pointsText(points))"
            }
            return "\(category.name) · \(pointsText(points))"
        }
    }
}
