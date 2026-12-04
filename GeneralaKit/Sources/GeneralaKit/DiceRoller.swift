import Foundation

/// Fuente de valores de dados. Se inyecta en `Game.roll(using:)` para poder
/// probar el juego de forma determinista.
public protocol DiceRoller: AnyObject {
    /// Devuelve un valor entre 1 y 6.
    func nextValue() -> Int
}

/// Dados aleatorios reales.
public final class RandomDiceRoller: DiceRoller {
    private var generator = SystemRandomNumberGenerator()

    public init() {}

    public func nextValue() -> Int {
        Int.random(in: 1...6, using: &generator)
    }
}

/// Dados guionizados: devuelve los valores indicados en orden.
/// Si se agotan, vuelve a empezar por el principio.
public final class ScriptedDiceRoller: DiceRoller {
    private let values: [Int]
    private var index = 0

    public init(_ values: [Int]) {
        precondition(!values.isEmpty, "Hace falta al menos un valor")
        precondition(values.allSatisfy { (1...6).contains($0) }, "Los dados van de 1 a 6")
        self.values = values
    }

    public func nextValue() -> Int {
        defer { index = (index + 1) % values.count }
        return values[index]
    }
}
