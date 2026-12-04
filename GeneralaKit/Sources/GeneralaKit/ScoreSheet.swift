import Foundation

/// Lo registrado en una categoría.
public enum ScoreEntry: Codable, Equatable, Hashable, Sendable {
    /// Anotada con puntos. `diceCount` guarda cuántos dados de la cara se usaron (solo numéricas).
    case scored(points: Int, diceCount: Int?)
    /// Tachada: 0 puntos.
    case scratched

    public var points: Int {
        switch self {
        case let .scored(points, _): return points
        case .scratched: return 0
        }
    }

    public var isScratched: Bool { self == .scratched }
}

/// Planilla de un jugador: qué categorías tiene cerradas y con cuántos puntos.
public struct ScoreSheet: Codable, Equatable, Hashable, Sendable {
    public private(set) var entries: [ScoreCategory: ScoreEntry]

    public init(entries: [ScoreCategory: ScoreEntry] = [:]) {
        self.entries = entries
    }

    public subscript(category: ScoreCategory) -> ScoreEntry? {
        entries[category]
    }

    public func isOpen(_ category: ScoreCategory) -> Bool {
        entries[category] == nil
    }

    public var openCategories: [ScoreCategory] {
        ScoreCategory.allCases.filter(isOpen)
    }

    public var isComplete: Bool {
        ScoreCategory.allCases.allSatisfy { entries[$0] != nil }
    }

    public var filledCount: Int { entries.count }

    public var total: Int {
        entries.values.reduce(0) { $0 + $1.points }
    }

    /// Registra una categoría libre. Devuelve `false` si ya estaba cerrada.
    @discardableResult
    mutating func record(_ entry: ScoreEntry, in category: ScoreCategory) -> Bool {
        guard isOpen(category) else { return false }
        entries[category] = entry
        return true
    }

    /// Descripción para el marcador: «Pendiente», «Tachada · 0 puntos»,
    /// «3 dados de 4 · 12 puntos» o «Full · 35 puntos».
    public func summary(for category: ScoreCategory) -> String {
        Scoring.describe(entries[category], for: category)
    }
}
