# Spec Delta

## Purpose

Describe las pantallas de la app y los requisitos de presentación, accesibilidad y apariencia para anotar cómodamente una partida en un iPhone compartido.

## ADDED Requirements

### Requirement: Idioma y funcionamiento sin conexión
Todos los textos de la app SHALL estar en español y la app MUST funcionar sin conexión, sin cuentas ni servidores.

#### Scenario: Modo avión
- **WHEN** el iPhone está en modo avión
- **THEN** se puede crear, anotar, guardar y continuar una partida

### Requirement: Pantalla de bienvenida
Al abrir la app, el sistema SHALL mostrar a pantalla completa el mensaje «AGUANTE ARGENTINA!!!» en letras grandes, con los colores celeste y blanco y un sol. SHALL desaparecer sola a los 2 segundos o al tocarla, y luego mostrar el inicio.

#### Scenario: Abrir la app
- **WHEN** se abre la app
- **THEN** aparece «AGUANTE ARGENTINA!!!» y, a los 2 segundos, el inicio

#### Scenario: Saltar la bienvenida
- **WHEN** el usuario toca la bienvenida antes de 2 segundos
- **THEN** se muestra el inicio de inmediato

### Requirement: Pantalla de inicio
La pantalla de inicio SHALL mostrar «Nueva partida» y, si hay una partida en curso, «Continuar partida», además de acceso a las reglas.

#### Scenario: Continuar desde el inicio
- **WHEN** hay una partida en curso y el usuario pulsa «Continuar partida»
- **THEN** se abre la planilla en el estado guardado

### Requirement: Planilla legible
La planilla SHALL mostrar las filas 1 a 6 con un dado dibujado con esa cara y las jugadas especiales con un icono. Las casillas vacías muestran «+», las tachadas una cruz (no solo color), la Generala servida una corona y las anotadas sus puntos. Con 5 o 6 jugadores, la tabla SHALL poder desplazarse en horizontal.

#### Scenario: Casilla tachada
- **WHEN** una casilla está tachada
- **THEN** muestra una cruz roja

### Requirement: Accesibilidad
Cada casilla SHALL tener una etiqueta de VoiceOver con el jugador, la categoría y lo anotado, usando las descripciones de `scoring`. Los textos SHALL adaptarse al tamaño de letra del sistema y las casillas SHALL tener al menos 44 puntos de alto.

#### Scenario: Etiqueta de una casilla
- **WHEN** VoiceOver enfoca la casilla de la fila 4 de «Ana», que tiene 12
- **THEN** lee «Ana, Al 4: 3 dados de 4 · 12 puntos» y una indicación de que se puede corregir

#### Scenario: Texto grande
- **WHEN** el usuario usa un tamaño de texto accesible grande
- **THEN** las columnas se ensanchan y la tabla sigue siendo legible y desplazable

### Requirement: Reglas accesibles durante la partida
El sistema SHALL ofrecer una pantalla breve de reglas desde el inicio y desde la planilla, sin perder el estado de la partida.

#### Scenario: Consultar las reglas
- **WHEN** el usuario abre las reglas desde la planilla y las cierra
- **THEN** vuelve a la misma planilla

### Requirement: Pantalla final
Al terminar la partida, el sistema SHALL mostrar el resultado, los ganadores, la clasificación con los puntos y el motivo de la victoria («Generala servida» o «Más puntos»), con acceso a una nueva partida y a volver a la planilla para corregirla.

#### Scenario: Resultado con empate
- **WHEN** la partida termina con empate en el primer puesto
- **THEN** la pantalla final muestra a todos los ganadores e indica el empate

### Requirement: Apariencia y animación
La app SHALL admitir modo claro y oscuro con una paleta breve. Los cambios de puntos SHALL animarse brevemente (menos de un segundo). Si está activado «Reducir movimiento», la bienvenida MUST mostrarse sin giros ni escalados.

#### Scenario: Modo oscuro
- **WHEN** el sistema está en modo oscuro
- **THEN** todas las pantallas usan colores legibles en modo oscuro
