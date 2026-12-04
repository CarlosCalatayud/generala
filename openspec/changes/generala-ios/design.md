# Design

## Context

El repositorio estaba vacío. La app es greenfield, solo para iPhone, y debe funcionar sin red. El desarrollo inicial se hace desde Linux (WSL), sin Xcode. Por eso conviene que la lógica del juego se pueda compilar y probar fuera de Xcode y que el proyecto de Xcode sea lo más pequeño y robusto posible. Motivación y alcance: ver `proposal.md`. Requisitos: ver `specs/`.

## Goals / Non-Goals

**Goals:**
- Reglas, puntuación y persistencia en código Swift puro (solo `Foundation`), independiente de SwiftUI y comprobable de forma determinista.
- Proyecto de Xcode que se pueda abrir y compilar sin pasos previos, con un esquema compartido que ejecute las pruebas.
- Poder ejecutar la batería de pruebas de la lógica también en Linux con `swift test`.

**Non-Goals:**
- Pruebas de interfaz automatizadas (XCUITest). La interfaz se verifica a mano en el simulador.
- Localización a otros idiomas, iPad, widgets, sonidos o haptics avanzados.

## Decisions

### 1. Paquete Swift local `GeneralaKit` + app SwiftUI fina
La lógica vive en `GeneralaKit/` (paquete SwiftPM con sus pruebas). La app `Generala/` depende de él mediante una referencia a paquete local del proyecto de Xcode.
- *Por qué*: separa las reglas de las vistas, como se pide, y permite ejecutar `swift test` en Linux o macOS sin simulador.
- *Alternativa descartada*: un objetivo de pruebas dentro de la app. Solo se podría ejecutar con Xcode.

### 2. Motor de juego como tipo valor `Codable`
`Game` es un `struct` con jugadores, planillas, jugador activo, `dice: [Int]` (5 valores), `held: [Bool]`, `rollsUsed` (0…3) y `outcome`. Expone operaciones que mutan el estado (`roll`, `toggleHold`, `score`, `scratch`) y devuelven un error tipado si la acción no está permitida.
- *Por qué*: un único valor serializable es justo lo que hay que guardar y restaurar. Las pruebas son simples: estado de entrada, acción y estado de salida.
- La planilla guarda por categoría un `ScoreEntry`: `.scored(points, detail)` o `.scratched`. El `detail` conserva la cantidad de dados de las numéricas para describir «3 dados de 4 · 12 puntos» sin volver a calcularlo.
- La Doble Generala comprueba que `Generala` esté anotada con 50. Como solo se registra una categoría por turno, Generala siempre se habrá anotado en un turno anterior.

### 3. Dados inyectables
El protocolo `DiceRoller` tiene el método `func roll() -> Int` (1…6). Hay dos implementaciones: `RandomDiceRoller` (usa `SystemRandomNumberGenerator`) y `ScriptedDiceRoller` (devuelve una secuencia fija y se usa en las pruebas). `Game.roll(using:)` recibe el generador, así que el estado guardado no depende de él.

### 4. Puntuación como funciones puras
`Scoring.evaluate(category:dice:rollNumber:sheet:) -> ScoreEntry?` devuelve `nil` si la jugada no es válida. `Scoring.isGeneralaServida(dice:rollNumber:)` detecta la victoria inmediata. El motor la comprueba justo después de cada tirada con `rollsUsed == 1`.

### 5. Persistencia JSON en un archivo
`GameRepository` (protocolo) y `FileGameRepository` guardan `Game` como JSON en `Application Support/Generala/partida.json`, con escritura atómica. Incluye un campo `version` del esquema. Si la lectura o la validación fallan (por ejemplo, 5 dados con valores de 1 a 6, de 2 a 6 jugadores o un jugador activo válido), se descarta el archivo.
- *Alternativas descartadas*: SwiftData o Core Data son excesivos para un único documento y no se pueden probar en Linux. `UserDefaults` sirve para valores pequeños, pero no está pensado para documentos.
- Una partida terminada se sigue guardando, porque la pantalla final debe sobrevivir a un cierre, pero no se ofrece como «Continuar».

### 6. Estado de la app con `@Observable`
`GameController` (en la app, `@MainActor @Observable`) envuelve `Game`, el `DiceRoller` y el repositorio. Cada acción muta el juego y llama a `save()`. Las vistas solo leen el estado y llaman a acciones. Por eso el objetivo es iOS 17.

### 7. Proyecto de Xcode con grupos sincronizados
`Generala.xcodeproj` usa `PBXFileSystemSynchronizedRootGroup` (formato de Xcode 16, `objectVersion = 77`). Así el `.pbxproj` no enumera cada archivo y es fácil de mantener a mano desde fuera de Xcode. El esquema compartido `Generala.xcscheme` compila la app y ejecuta `GeneralaKitTests` desde el paquete local.
- *Alternativa descartada*: XcodeGen o Tuist. Exigirían instalar una herramienta antes de abrir el proyecto.

### 8. Interfaz
- Navegación: `NavigationStack` desde el inicio. Pantalla de juego y pantalla final; marcador y reglas en hojas modales (`sheet`) para no perder el estado.
- Dados dibujados con `Canvas`/formas de SwiftUI (puntos), tamaño adaptable al ancho. Si un dado está conservado, se muestran un candado (`lock.fill`), un borde más grueso y continuo y una ligera elevación, además del color de acento.
- Paleta: un acento verde tapete, superficies del sistema (`.background`, `.secondarySystemBackground`) y un rojo para tachar. Todo funciona en modo claro y oscuro.
- Animación: rotación y escala durante 0,35 s en los dados no conservados; con «Reducir movimiento», solo un fundido.
- Categorías en una lista con tres estilos: «Anotar N» (acento), «Tachar» (secundario con icono) y usadas (atenuadas, con descripción).

## Risks / Trade-offs

- [El `.pbxproj` escrito a mano no se puede abrir en Linux] → Se usa el formato mínimo con grupos sincronizados, se comprueba su sintaxis con `plutil` si existe o con un analizador de plist ASCII, y el README indica cómo regenerarlo si Xcode lo rechazara.
- [Las vistas SwiftUI no se compilan en Linux] → Toda la lógica comprobable está en `GeneralaKit`. Las vistas son finas, y la compilación para el simulador queda pendiente para macOS, como se indica en el README.
- [Cambios futuros del formato JSON] → Campo `version` del esquema. Si no se reconoce, se descarta la partida en lugar de cerrar la app.
- [Generala servida con dados conservados] → No puede ocurrir, porque en la primera tirada no hay dados conservados (se liberan al empezar el turno).

## Migration Plan

No aplica: es la primera versión y no hay datos previos.
