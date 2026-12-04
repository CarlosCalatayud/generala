# Spec Delta

## Purpose

Describe las pantallas de la app y los requisitos de presentación, accesibilidad y apariencia que permiten jugar cómodamente en un iPhone compartido.

## ADDED Requirements

### Requirement: Idioma y funcionamiento sin conexión
Todos los textos de la app SHALL estar en español y la app MUST funcionar sin conexión, sin cuentas ni servidores.

#### Scenario: Modo avión
- **WHEN** el iPhone está en modo avión
- **THEN** se puede crear, jugar, guardar y continuar una partida

### Requirement: Pantalla de inicio
La pantalla de inicio SHALL mostrar «Nueva partida» y, si hay una partida en curso, «Continuar partida», además de acceso a las reglas.

#### Scenario: Continuar desde el inicio
- **WHEN** hay una partida en curso y el usuario pulsa «Continuar partida»
- **THEN** se abre la pantalla de juego en el estado guardado

### Requirement: Pantalla de juego
La pantalla de juego SHALL mostrar el nombre del jugador activo, la tirada actual sobre 3, cinco dados grandes dibujados con puntos y un botón «Tirar dados». SHALL listar las categorías del jugador activo y distinguir tres estados: válidas para anotar (con los puntos que se obtendrían), libres solo para tachar y ya usadas (con lo anotado).

#### Scenario: Puntos posibles
- **WHEN** el jugador activo tiene los dados 4, 4, 4, 2 y 6 en la tirada 1
- **THEN** la categoría 4 se ofrece con «12», la 2 con «2», la 6 con «6», y las categorías 1, 3 y 5 aparecen solo para tachar

#### Scenario: Categoría usada
- **WHEN** el jugador activo ya registró Full
- **THEN** Full aparece como usada, con lo anotado, y no se puede elegir

### Requirement: Dados conservados reconocibles
Un dado conservado SHALL distinguirse por un elemento que no dependa del color, como un candado y un cambio de borde o forma, además del color.

#### Scenario: Dado conservado
- **WHEN** el jugador conserva un dado
- **THEN** el dado muestra un icono de candado y un borde distinto al de los dados libres

### Requirement: Accesibilidad
Cada dado SHALL tener una etiqueta de VoiceOver con su posición, su valor y si está conservado. Los textos SHALL adaptarse al tamaño de letra del sistema y los controles principales SHALL tener al menos 44 puntos de lado.

#### Scenario: Etiqueta de un dado
- **WHEN** VoiceOver enfoca el tercer dado, que muestra un 5 y está conservado
- **THEN** lee «Dado 3: 5, conservado» y una indicación de que al tocarlo se libera

#### Scenario: Texto grande
- **WHEN** el usuario usa un tamaño de texto accesible grande
- **THEN** los textos crecen y las listas siguen siendo legibles y desplazables

### Requirement: Marcador durante la partida
Durante la partida, el usuario SHALL poder abrir un marcador con el total de cada jugador y el detalle por categoría, usando las descripciones definidas en `scoring`.

#### Scenario: Consultar el marcador
- **WHEN** el usuario abre el marcador a mitad de partida
- **THEN** ve el total de cada jugador y, al consultar a un jugador, cada categoría con su descripción, por ejemplo «3 dados de 4 · 12 puntos», «Tachada · 0 puntos» o «Pendiente»

### Requirement: Reglas accesibles durante la partida
El sistema SHALL ofrecer una pantalla breve de reglas desde el inicio y desde la pantalla de juego, sin perder el estado de la partida.

#### Scenario: Consultar las reglas
- **WHEN** el jugador abre las reglas en mitad de un turno y las cierra
- **THEN** vuelve al mismo turno con los mismos dados y tiradas

### Requirement: Pantalla final
Al terminar la partida, el sistema SHALL mostrar el resultado, los ganadores, la clasificación con los puntos y el motivo de la victoria («Generala servida» o «Más puntos»), además de acceso a una nueva partida.

#### Scenario: Resultado con empate
- **WHEN** la partida termina con empate en el primer puesto
- **THEN** la pantalla final muestra a todos los ganadores e indica el empate

### Requirement: Apariencia y animación
La app SHALL admitir modo claro y oscuro con una paleta breve y SHALL animar brevemente los dados que cambian al tirar, con una duración menor de un segundo. Si está activado «Reducir movimiento», la animación MUST sustituirse por una transición sin movimiento.

#### Scenario: Modo oscuro
- **WHEN** el sistema está en modo oscuro
- **THEN** todas las pantallas usan colores legibles en modo oscuro

#### Scenario: Animación de tirada
- **WHEN** el jugador tira con dos dados conservados
- **THEN** solo los tres dados libres se animan y la animación termina en menos de un segundo
