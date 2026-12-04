import Foundation

/// Las 11 categorías de la planilla de Generala, en el orden en que se muestran.
public enum ScoreCategory: String, CaseIterable, Codable, CodingKeyRepresentable, Hashable, Identifiable, Sendable {
    case ones
    case twos
    case threes
    case fours
    case fives
    case sixes
    case straight
    case fullHouse
    case poker
    case generala
    case doubleGenerala

    public var id: String { rawValue }

    /// Cara asociada a las categorías numéricas (1…6); `nil` para las jugadas especiales.
    public var face: Int? {
        switch self {
        case .ones: return 1
        case .twos: return 2
        case .threes: return 3
        case .fours: return 4
        case .fives: return 5
        case .sixes: return 6
        default: return nil
        }
    }

    public var isNumeric: Bool { face != nil }

    /// Nombre corto en español.
    public var name: String {
        if let face { return "\(face)" }
        switch self {
        case .straight: return "Escalera"
        case .fullHouse: return "Full"
        case .poker: return "Póker"
        case .generala: return "Generala"
        case .doubleGenerala: return "Doble Generala"
        default: return rawValue
        }
    }

    /// Nombre descriptivo, útil para VoiceOver y títulos.
    public var longName: String {
        if let face { return "Al \(face)" }
        return name
    }

    /// Categoría numérica para una cara dada.
    public static func numeric(_ face: Int) -> ScoreCategory? {
        allCases.first { $0.face == face }
    }
}
