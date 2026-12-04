import Foundation

/// Lo anotado en una casilla de la planilla.
public enum ScoreEntry: Codable, Equatable, Hashable, Sendable {
    /// Anotada con puntos. `diceCount` guarda cuántos dados de la cara salieron (solo numéricas).
    case scored(points: Int, diceCount: Int?)
    /// Tachada: 0 puntos.
    case scratched
    /// Generala servida (cinco iguales en la primera tirada): gana la partida.
    case servida

    public var points: Int {
        switch self {
        case let .scored(points, _): return points
        case .scratched: return 0
        case .servida: return Scoring.generalaPoints
        }
    }

    public var isScratched: Bool { self == .scratched }
}

/// Planilla de un jugador: qué casillas tiene anotadas y con cuántos puntos.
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

    public var isComplete: Bool {
        ScoreCategory.allCases.allSatisfy { entries[$0] != nil }
    }

    public var filledCount: Int { entries.count }

    public var total: Int {
        entries.values.reduce(0) { $0 + $1.points }
    }

    public var hasGeneralaServida: Bool { entries[.generala] == .servida }

    /// Anota, cambia o borra (`nil`) una casilla, sin validar las reglas.
    mutating func set(_ entry: ScoreEntry?, in category: ScoreCategory) {
        entries[category] = entry
    }

    /// Descripción para la planilla: «Pendiente», «Tachada · 0 puntos»,
    /// «3 dados de 4 · 12 puntos» o «Full servido · 35 puntos».
    public func summary(for category: ScoreCategory) -> String {
        Scoring.describe(entries[category], for: category)
    }
}
