# Generala

App nativa para iPhone, en español, para jugar a la Generala con entre 2 y 6 jugadores en el mismo dispositivo. Funciona sin conexión y sin cuentas ni servidores. Está hecha con Swift y SwiftUI, sin dependencias de terceros.

## Requisitos

- macOS con **Xcode 16** o posterior (el proyecto usa grupos sincronizados con el sistema de archivos, `objectVersion 77`).
- iOS **17.0** o posterior (simulador o dispositivo).

## Abrir y ejecutar

1. Abre `Generala.xcodeproj` en Xcode.
2. Elige el esquema compartido **Generala** y un simulador de iPhone (por ejemplo, iPhone 16).
3. Pulsa **Run** (⌘R).

Para un dispositivo físico, selecciona tu equipo en *Signing & Capabilities* y, si hace falta, cambia el identificador `com.example.generala` por uno propio.

Desde la terminal:

```sh
xcodebuild -project Generala.xcodeproj -scheme Generala \
  -destination 'platform=iOS Simulator,name=iPhone 16' build
```

## Pruebas

Las reglas, la puntuación y la persistencia están en el paquete local `GeneralaKit`, que se prueba con XCTest.

- **En Xcode:** con el esquema **Generala**, pulsa **Test** (⌘U). Ejecuta `GeneralaKitTests`.
- **Desde la terminal en macOS:**
  ```sh
  xcodebuild -project Generala.xcodeproj -scheme Generala \
    -destination 'platform=iOS Simulator,name=iPhone 16' test
  # o, sin simulador:
  cd GeneralaKit && swift test
  ```
- **En Linux:** con un toolchain de Swift 5.9 o posterior, ejecuta `cd GeneralaKit && swift test`. El paquete solo usa `Foundation`.

Las pruebas cubren el conteo y el cálculo de puntos de las 11 categorías, las categorías usadas, el tachado, la conservación de dados, el límite de tres tiradas, los bonos por primera tirada, la Generala servida, la Doble Generala, el empate, la clasificación y la restauración de una partida guardada a mitad de turno, incluidos los archivos dañados.

### Dados deterministas en el simulador

Los dados se inyectan mediante el protocolo `DiceRoller`. En las compilaciones Debug, el esquema incluye dos variables de entorno desactivadas. Puedes activarlas en *Edit Scheme › Run › Arguments*:

- `GENERALA_DADOS=4,4,4,2,6,1,3`: los dados salen siempre en ese orden y la secuencia se repite al acabarse.
- `GENERALA_BORRAR_PARTIDA=1`: borra la partida guardada al arrancar.

## Compilar y probar sin Mac (GitHub Actions + Appetize.io)

El workflow `.github/workflows/ios.yml` se ejecuta en un Mac de GitHub (`macos-15`, Xcode 16) con cada `push`. También se puede lanzar a mano desde la pestaña **Actions**. El workflow:

1. Compila la app para el simulador, sin firma, y la publica como artefacto **Generala-simulador**.
2. Ejecuta las pruebas de `GeneralaKit` con `swift test`.

Para jugar desde el navegador, descarga ese artefacto y descomprímelo una vez: dentro aparece `Generala-appetize.zip`. Sube ese archivo, sin descomprimirlo, a [appetize.io](https://appetize.io) eligiendo la plataforma iOS.

## Estructura

```
Generala.xcodeproj/          Proyecto y esquema compartido «Generala»
Generala/                    App SwiftUI (vistas finas)
  GeneralaApp.swift
  GameController.swift       Estado observable; guarda tras cada acción
  Views/                     Inicio, alta, juego, dados, marcador, reglas y pantalla final
  Assets.xcassets            Icono y color de acento (modo claro y oscuro)
GeneralaKit/                 Paquete Swift con la lógica, sin dependencias de UI
  Sources/GeneralaKit/
    ScoreCategory.swift      Las 11 categorías
    ScoreSheet.swift         Planilla y descripciones («3 dados de 4 · 12 puntos»)
    Scoring.swift            Cálculo de puntos
    Game.swift               Turnos, tiradas, fin de partida y clasificación
    DiceRoller.swift         Dados aleatorios o guionizados
    GameRepository.swift     Guardado JSON local y validación al restaurar
  Tests/GeneralaKitTests/
openspec/                    Especificación (OpenSpec): propuesta, diseño, specs y tareas
```

La partida se guarda en `Application Support/Generala/partida.json` tras cada tirada, cada cambio en los dados conservados y cada registro. Al reabrir la app, «Continuar partida» restaura a los jugadores, las puntuaciones, el turno, los dados, los dados conservados y el número de tiradas.

## Especificación

El cambio de OpenSpec `generala-ios` está en `openspec/changes/generala-ios/`. Contiene la propuesta, el diseño, las especificaciones y las tareas. Se puede validar con:

```sh
openspec validate generala-ios --strict
```

Queda pendiente la tarea 6.3: compilar y verificar la interfaz en Xcode. Cuando esté hecha, archiva el cambio con `openspec archive generala-ios`, que pasa las especificaciones a `openspec/specs/`.

## Verificación pendiente con Xcode

El proyecto se creó desde Linux (WSL), sin acceso a macOS. Allí se comprobaron la compilación y las pruebas de `GeneralaKit` con Swift 6.0.3, la comprobación de tipos de `GameController.swift` y la sintaxis del proyecto de Xcode y del esquema. En un Mac falta:

1. Abrir el proyecto y compilar la app para el simulador (`xcodebuild … build`). Las vistas SwiftUI no se han compilado todavía.
2. Ejecutar ⌘U para correr las pruebas desde el esquema compartido.
3. Revisar a mano en el simulador: modo claro y oscuro, tamaños de texto accesibles, VoiceOver en los dados y en las categorías, «Reducir movimiento», y cerrar y reabrir la app a mitad de turno.
