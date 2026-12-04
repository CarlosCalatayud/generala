import Foundation

/// Almacenamiento de la partida en curso.
public protocol GameRepository: AnyObject {
    /// Devuelve la partida guardada, o `nil` si no hay ninguna o no es válida.
    func load() -> Game?
    func save(_ game: Game) throws
    func clear() throws
}

public extension GameRepository {
    /// Partida guardada que aún no ha terminado (la que se ofrece como «Continuar partida»).
    func loadInProgress() -> Game? {
        guard let game = load(), !game.isOver else { return nil }
        return game
    }
}

/// Guarda la partida como JSON en un archivo local, con escritura atómica.
public final class FileGameRepository: GameRepository {
    public let fileURL: URL
    private let fileManager: FileManager

    public init(fileURL: URL, fileManager: FileManager = .default) {
        self.fileURL = fileURL
        self.fileManager = fileManager
    }

    /// `Application Support/Generala/partida.json`.
    public static func defaultFileURL(fileManager: FileManager = .default) -> URL {
        let base = (try? fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )) ?? fileManager.temporaryDirectory
        return base
            .appendingPathComponent("Generala", isDirectory: true)
            .appendingPathComponent("partida.json", isDirectory: false)
    }

    public func load() -> Game? {
        guard fileManager.fileExists(atPath: fileURL.path) else { return nil }
        guard
            let data = try? Data(contentsOf: fileURL),
            let game = try? GameCoding.decode(data),
            game.isConsistent
        else {
            // Datos dañados o incoherentes: se descartan sin cerrar la app.
            try? clear()
            return nil
        }
        return game
    }

    public func save(_ game: Game) throws {
        let directory = fileURL.deletingLastPathComponent()
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        try GameCoding.encode(game).write(to: fileURL, options: .atomic)
    }

    public func clear() throws {
        if fileManager.fileExists(atPath: fileURL.path) {
            try fileManager.removeItem(at: fileURL)
        }
    }
}

/// Repositorio en memoria, útil para previsualizaciones y pruebas.
public final class InMemoryGameRepository: GameRepository {
    public private(set) var storedData: Data?

    public init(game: Game? = nil) {
        storedData = game.flatMap { try? GameCoding.encode($0) }
    }

    public func load() -> Game? {
        guard let storedData, let game = try? GameCoding.decode(storedData), game.isConsistent else { return nil }
        return game
    }

    public func save(_ game: Game) throws {
        storedData = try GameCoding.encode(game)
    }

    public func clear() throws {
        storedData = nil
    }
}

/// Codificación JSON estable de la partida.
public enum GameCoding {
    public static func encode(_ game: Game) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .prettyPrinted]
        return try encoder.encode(game)
    }

    public static func decode(_ data: Data) throws -> Game {
        try JSONDecoder().decode(Game.self, from: data)
    }
}
