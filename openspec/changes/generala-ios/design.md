# Design

## Context

El repositorio estaba vacío. La primera versión tenía dados virtuales; tras probarla, el usuario pidió un anotador para dados reales en forma de tabla. La app es greenfield, solo para iPhone, y debe funcionar sin red. El desarrollo inicial se hace desde Linux (WSL), sin Xcode. Por eso conviene que la lógica del juego se pueda compilar y probar fuera de Xcode y que el proyecto de Xcode sea lo más pequeño y robusto posible. Motivación y alcance: ver `proposal.md`. Requisitos: ver `specs/`.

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

### 2. Planilla como tipo valor `Codable`
`Game` es un `struct` con la versión del esquema y los jugadores, cada uno con su `ScoreSheet`. Ofrece `options(for:player:)`, `canEdit(_:player:)` y `set(_:for:player:)`, que anota, cambia o borra (`nil`) una casilla y devuelve un error tipado si el valor no es válido.
- *Por qué*: un único valor serializable es justo lo que hay que guardar y restaurar, y las pruebas son simples.
- La planilla guarda por categoría un `ScoreEntry`: `.scored(points, diceCount)`, `.scratched` o `.servida` (solo en Generala). `diceCount` conserva la cantidad de dados de las numéricas para describir «3 dados de 4 · 12 puntos».
- `outcome` se calcula a partir de la planilla en lugar de guardarse: así, corregir una casilla (por ejemplo, la Generala servida) reabre la partida sin estados incoherentes.
- La Doble Generala exige la Generala anotada con 50 en la misma planilla. Como la anotación es libre, `set` impide cambiar la Generala mientras la Doble esté anotada.

### 3. Dados reales y anotación libre
Se juega con dados físicos: la app no tira dados ni lleva el turno. Cualquier casilla se puede anotar en cualquier orden, como en la planilla de papel.
- *Alternativa descartada*: imponer el turno por columnas. Complica corregir errores y no aporta en una mesa donde todos ven la planilla.

### 4. Valores por casilla como funciones puras
`Scoring.options(for:sheet:)` devuelve los valores del desplegable: de 1 a 5 dados para el 1 al 6; armada o servida (+5) para Escalera, Full y Póker; 50 o servida para Generala; 100 para Doble Generala si procede. Tachar siempre es válido. `Scoring.isValid` se usa al anotar y al validar una partida restaurada.

### 5. Persistencia JSON en un archivo
`GameRepository` (protocolo) y `FileGameRepository` guardan `Game` como JSON en `Application Support/Generala/partida.json`, con escritura atómica. Incluye un campo `version` del esquema. Si la lectura o la validación fallan (versión distinta, de 2 a 6 jugadores, nombres válidos, cada casilla con un valor admitido y como mucho una Generala servida), se descarta el archivo. La versión 2 del esquema corresponde a la planilla; los archivos de la versión 1 (dados virtuales) se descartan.
- *Alternativas descartadas*: SwiftData o Core Data son excesivos para un único documento y no se pueden probar en Linux. `UserDefaults` sirve para valores pequeños, pero no está pensado para documentos.
- Una partida terminada se sigue guardando, porque la pantalla final debe sobrevivir a un cierre, pero no se ofrece como «Continuar».

### 6. Estado de la app con `@Observable`
`GameController` (en la app, `@MainActor @Observable`) envuelve `Game` y el repositorio. Cada cambio de casilla muta el juego y llama a `save()`; si la partida acaba de terminar, activa `showResult`. Las vistas solo leen el estado y llaman a acciones. Por eso el objetivo es iOS 17.

### 7. Proyecto de Xcode con grupos sincronizados
`Generala.xcodeproj` usa `PBXFileSystemSynchronizedRootGroup` (formato de Xcode 16, `objectVersion = 77`). Así el `.pbxproj` no enumera cada archivo y es fácil de mantener a mano desde fuera de Xcode. El esquema compartido `Generala.xcscheme` compila la app. Las pruebas de `GeneralaKit` se ejecutan con `swift test` (en CI y en local): desde el esquema de la app, `xcodebuild test` no encontraba el paquete de pruebas.
- *Alternativa descartada*: XcodeGen o Tuist. Exigirían instalar una herramienta antes de abrir el proyecto.

### 8. Interfaz
- Bienvenida a pantalla completa (`SplashView`) superpuesta en `RootView`, con 2 segundos de duración o hasta que se toque.
- Navegación: `NavigationStack` desde el inicio. La planilla (`ScoreTableView`) es la pantalla de juego; el resultado aparece en una hoja al terminar y se puede cerrar para corregir. Las reglas también se muestran en una hoja.
- Tabla con `Grid`: columna fija de categorías y columnas de jugadores de ancho repartido (mínimo 68 pt; más con texto accesible), dentro de un `ScrollView` horizontal para 5 o 6 jugadores.
- Cada casilla es un `Menu` de SwiftUI (el desplegable nativo de iOS), con secciones de valores, «Tachar» y «Borrar». «Tachar» y la Generala servida piden confirmación.
- Paleta: acento verde tapete, superficies del sistema y rojo para tachar; la bienvenida usa colores fijos de la bandera.

## Risks / Trade-offs

- [El `.pbxproj` escrito a mano no se puede abrir en Linux] → Se usa el formato mínimo con grupos sincronizados, se comprueba su sintaxis con `plutil` si existe o con un analizador de plist ASCII, y el README indica cómo regenerarlo si Xcode lo rechazara.
- [Las vistas SwiftUI no se compilan en Linux] → Toda la lógica comprobable está en `GeneralaKit`. Las vistas son finas, y la compilación para el simulador queda pendiente para macOS, como se indica en el README.
- [Cambios futuros del formato JSON] → Campo `version` del esquema. Si no se reconoce, se descarta la partida en lugar de cerrar la app.
- [Con 6 jugadores la tabla no cabe a lo ancho] → Desplazamiento horizontal y nombres en hasta 3 líneas.
- [Anotar en la casilla de otro jugador por error] → Toda casilla se puede corregir o borrar.

## Migration Plan

No hay usuarios previos. Las partidas guardadas con la versión 1 del esquema (dados virtuales) se descartan al abrir la app.
