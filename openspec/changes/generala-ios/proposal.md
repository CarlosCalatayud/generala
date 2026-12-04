# Proposal

## Why

Queremos jugar a la Generala en un solo iPhone, entre 2 y 6 personas, sin conexión y sin dados físicos ni planilla de papel. La app debe aplicar las reglas y los puntos de forma fiable, de modo que nadie tenga que calcularlos ni recordar qué categorías ha usado cada jugador.

## What Changes

- Nueva app nativa para iPhone llamada «Generala», en español, hecha con Swift y SwiftUI y sin dependencias externas.
- Alta rápida de 2 a 6 jugadores locales que juegan en el orden introducido.
- Turnos de hasta tres tiradas de cinco dados, con dados que se conservan o liberan tocándolos.
- Cálculo automático de puntos para las 11 categorías: del 1 al 6, Escalera, Full, Póker, Generala y Doble Generala. Incluye los bonos por primera tirada y la victoria inmediata por Generala servida.
- Tachado de categorías con confirmación, marcador consultable durante la partida y detalle por categoría.
- Pantalla final con clasificación, empates y el motivo de la victoria.
- Guardado local automático tras cada cambio relevante y restauración completa de la partida, incluso a mitad de turno.
- Pantalla breve de reglas, modo claro y oscuro, texto adaptable y etiquetas de VoiceOver.
- Proyecto de Xcode con esquema compartido, un paquete Swift local con las reglas y su batería de pruebas, y un README.

Fuera de alcance: cuentas, multijugador en línea, servidores, dados físicos como marcador y la versión para iPad o Mac.

## Capabilities

### New Capabilities
- `game-setup`: alta de jugadores, orden de juego y creación o sustitución de una partida.
- `turn-flow`: tiradas, conservación de dados, límite de tiradas, anotación y tachado, y avance de turno.
- `scoring`: cálculo de puntos de cada categoría, bonos de primera tirada, Generala y Doble Generala.
- `game-end`: fin de partida por Generala servida o por categorías completas, clasificación y empates.
- `game-persistence`: guardado automático y restauración de la partida en curso.
- `game-interface`: pantallas de inicio, juego, marcador, reglas y final, con requisitos de accesibilidad y apariencia.

### Modified Capabilities
<!-- Ninguna: el proyecto parte de cero. -->

## Impact

- Código nuevo: `Generala.xcodeproj`, el objetivo de app `Generala/` (SwiftUI) y el paquete local `GeneralaKit/` (reglas, puntuación, persistencia y pruebas).
- Requisitos: iOS 17 o posterior y Xcode 16 o posterior. No hay dependencias de terceros.
- Datos: un archivo JSON en el directorio de soporte de la app. No hay red.
