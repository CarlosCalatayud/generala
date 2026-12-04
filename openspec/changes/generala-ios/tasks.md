# Tasks

## 1. Estructura del proyecto

- [x] 1.1 Crear el paquete `GeneralaKit` (Package.swift, Sources, Tests) y verificar que `swift build` compila con Swift 6.0 en Linux
- [x] 1.2 Crear `.gitignore` para Xcode/SwiftPM y verificar que `git status` no muestra `.build/` ni `xcuserdata/`

## 2. Modelo y puntuación (`scoring`)

- [x] 2.1 Definir `ScoreCategory` (11 categorías, nombres en español), `ScoreEntry` (anotada, tachada y servida) y `ScoreSheet` con total y verificar con pruebas de planilla inicial
- [x] 2.2 Implementar `Scoring.options` e `isValid` (1 a 5 dados, armada/servida, Generala 50 o servida, Doble Generala con Generala 50) y verificar con pruebas de `specs/scoring`
- [x] 2.3 Implementar las descripciones y los textos del desplegable («3 dados de 4 · 12 puntos», «Full servido · 35 puntos», «Tachada · 0 puntos», «Pendiente») y verificar con pruebas

## 3. Planilla y fin de partida (`score-table`, `game-end`, `game-setup`)

- [x] 3.1 Implementar `Game` (alta con validación de 2 a 6 jugadores y de nombres, `set` libre con corrección y borrado, bloqueo de la Generala con Doble anotada) y verificar con pruebas de `specs/score-table` y `specs/game-setup`
- [x] 3.2 Implementar el fin de partida calculado (Generala servida, planilla completa, empate, clasificación, solo corrección tras el final) y verificar con pruebas de `specs/game-end`

## 4. Persistencia (`game-persistence`)

- [x] 4.1 Implementar `GameRepository` y `FileGameRepository` (JSON atómico, versión 2 y validación de cada casilla) y verificar con una prueba de ida y vuelta
- [x] 4.2 Verificar con pruebas que un archivo dañado, de otra versión o incoherente se descarta y que una partida terminada no cuenta como «en curso»

## 5. App SwiftUI (`game-interface`)

- [x] 5.1 Crear `Generala.xcodeproj` (grupos sincronizados, dependencia del paquete local, Info.plist generado, AppIcon/AccentColor) con el esquema compartido `Generala` y verificar que el pbxproj y el xcscheme se analizan sin errores
- [x] 5.2 Implementar `GameController` (@Observable) con guardado tras cada cambio de casilla y verificar con `swiftc -typecheck` contra `GeneralaKit`
- [x] 5.3 Implementar la bienvenida «AGUANTE ARGENTINA!!!», el inicio (Nueva/Continuar con confirmación) y el alta con «Anita que hasés» y «Meme la combativa», y verificar con la revisión de la spec
- [x] 5.4 Implementar la planilla (`Grid` con dados en las filas 1 a 6, `Menu` por casilla, confirmación al tachar y en la servida, VoiceOver, desplazamiento horizontal) y verificar con la revisión de la spec
- [x] 5.5 Implementar las reglas y la pantalla final (ganadores, empate, motivo, clasificación y volver a la planilla) y verificar con la revisión de la spec

## 6. Documentación e integración

- [x] 6.1 Escribir el README y el workflow de GitHub Actions (compilar para el simulador, artefacto para Appetize.io y `swift test`) y verificar que los comandos de Linux se ejecutan tal como están
- [x] 6.2 Ejecutar `openspec validate generala-ios --strict` y la batería completa de `swift test` y verificar que ambos pasan
- [ ] 6.3 Compilar en GitHub Actions (Xcode 16) y revisar a mano en Appetize.io los escenarios de `specs/game-interface` y `specs/score-table` (bienvenida, desplegables, corrección, fin de partida, modo oscuro, texto grande), y verificar que la compilación y las pruebas pasan antes de archivar
