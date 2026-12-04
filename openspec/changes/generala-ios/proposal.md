# Proposal

## Why

Queremos jugar a la Generala con dados de verdad, entre 2 y 6 personas, y usar el iPhone como planilla en lugar de papel. La app debe saber qué valores admite cada casilla, sumar los puntos y decidir quién gana, sin conexión.

## What Changes

- Nueva app nativa para iPhone llamada «Generala», en español, hecha con Swift y SwiftUI y sin dependencias externas.
- Pantalla de bienvenida con «AGUANTE ARGENTINA!!!».
- Alta rápida de 2 a 6 jugadores locales; por defecto, «Anita que hasés» y «Meme la combativa».
- Planilla en forma de tabla: una columna por jugador y una fila por categoría (1 a 6, Escalera, Full, Póker, Generala y Doble Generala). Cada casilla abre un desplegable con sus valores posibles: cuántos dados salieron de ese número, jugada armada o servida, o tachar.
- Anotación libre en cualquier orden, con corrección y borrado.
- Fin de partida por Generala servida o por planilla completa, con clasificación y empates.
- Guardado local automático tras cada cambio y restauración de la partida.
- Pantalla breve de reglas, modo claro y oscuro, texto adaptable y etiquetas de VoiceOver.
- Proyecto de Xcode con esquema compartido, un paquete Swift local con las reglas y sus pruebas, un workflow de GitHub Actions y un README.

Fuera de alcance: dados virtuales, cuentas, multijugador en línea, servidores y la versión para iPad o Mac.

## Capabilities

### New Capabilities
- `game-setup`: alta de jugadores, orden de las columnas y creación o sustitución de una partida.
- `score-table`: tabla de la partida, desplegables de cada casilla, anotación libre y corrección.
- `scoring`: valores válidos de cada categoría, Generala y Doble Generala, y descripciones.
- `game-end`: fin de partida por Generala servida o por planilla completa, clasificación y empates.
- `game-persistence`: guardado automático y restauración de la partida en curso.
- `game-interface`: bienvenida, inicio, planilla, reglas y final, con requisitos de accesibilidad y apariencia.

### Modified Capabilities
<!-- Ninguna: el proyecto parte de cero. -->

## Impact

- Código nuevo: `Generala.xcodeproj`, el objetivo de app `Generala/` (SwiftUI), el paquete local `GeneralaKit/` (reglas, puntuación, persistencia y pruebas) y `.github/workflows/ios.yml`.
- Requisitos: iOS 17 o posterior y Xcode 16 o posterior. No hay dependencias de terceros.
- Datos: un archivo JSON en el directorio de soporte de la app. No hay red.
