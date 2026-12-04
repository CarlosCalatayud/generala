# Tasks

## 1. Estructura del proyecto

- [x] 1.1 Crear el paquete `GeneralaKit` (Package.swift, Sources, Tests) y verificar que `swift build` compila con Swift 6.0 en Linux
- [x] 1.2 Crear `.gitignore` para Xcode/SwiftPM y verificar que `git status` no muestra `.build/` ni `xcuserdata/`

## 2. Modelo y puntuación (`scoring`)

- [x] 2.1 Definir `Category` (11 categorías, nombres en español), `ScoreEntry` y `ScoreSheet` con total y verificar con pruebas de planilla inicial
- [x] 2.2 Implementar `Scoring` (numéricas, Escalera, Full, Póker, Generala, Doble Generala, bonos de primera tirada) y verificar con pruebas de todos los escenarios de `specs/scoring`
- [x] 2.3 Implementar las descripciones («3 dados de 4 · 12 puntos», singular, «Tachada · 0 puntos», «Pendiente», jugadas especiales) y verificar con pruebas

## 3. Flujo de turno y fin de partida (`turn-flow`, `game-end`, `game-setup`)

- [x] 3.1 Implementar `DiceRoller`, `RandomDiceRoller` y `ScriptedDiceRoller` y verificar que el generador guionizado reproduce la secuencia
- [x] 3.2 Implementar `Game` (creación con validación de 2 a 6 jugadores y de nombres, tirada, conservar, límite de tiradas, anotar, tachar y rotación) y verificar con pruebas de `specs/turn-flow` y `specs/game-setup`
- [x] 3.3 Implementar el fin de partida (Generala servida, planillas completas, empate, clasificación y bloqueo de acciones) y verificar con pruebas de `specs/game-end`

## 4. Persistencia (`game-persistence`)

- [x] 4.1 Implementar `GameRepository` y `FileGameRepository` (JSON atómico, versión y validación) y verificar con una prueba de ida y vuelta a mitad de turno
- [x] 4.2 Verificar con pruebas que un archivo dañado o incoherente se descarta y que una partida terminada no cuenta como «en curso»

## 5. App SwiftUI (`game-interface`)

- [x] 5.1 Crear `Generala.xcodeproj` (grupos sincronizados, dependencia del paquete local, Info.plist generado, AppIcon/AccentColor) con el esquema compartido `Generala` y verificar que el pbxproj y el xcscheme se analizan sin errores
- [x] 5.2 Implementar `GameController` (@Observable) con guardado tras cada acción y verificar por revisión que cada acción llama a `save()`
- [x] 5.3 Implementar el inicio (Nueva/Continuar con confirmación de reemplazo) y el alta rápida de jugadores (añadir, quitar, reordenar y validar) y verificar con la revisión de la spec
- [x] 5.4 Implementar la pantalla de juego (dados grandes con puntos, candado y borde al conservar, VoiceOver, animación con Reducir movimiento, lista de categorías en tres estados y confirmación al tachar) y verificar con la revisión de la spec
- [x] 5.5 Implementar el marcador, las reglas (hojas) y la pantalla final (ganadores, empate, motivo y clasificación) y verificar con la revisión de la spec

## 6. Documentación e integración

- [x] 6.1 Escribir el README (requisitos, abrir en Xcode, ejecutar las pruebas en Xcode y con `swift test`, estructura y verificación pendiente) y verificar que los comandos documentados para Linux se ejecutan tal como están
- [x] 6.2 Ejecutar `openspec validate generala-ios --strict` y la batería completa de `swift test` y verificar que ambos pasan
- [ ] 6.3 En macOS con Xcode 16: compilar el esquema `Generala` para el simulador de iPhone, ejecutar ⌘U y revisar a mano los escenarios de `specs/game-interface` (modo oscuro, texto grande, VoiceOver, Reducir movimiento, reabrir a mitad de turno), y verificar que la compilación y las pruebas pasan antes de archivar
