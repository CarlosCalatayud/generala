# Spec Delta

## Purpose

Define la planilla de la partida: una tabla con una fila por categoría y una columna por jugador, donde se anota con desplegables lo que sale en los dados reales.

## ADDED Requirements

### Requirement: Tabla de la partida
Al empezar una partida, el sistema SHALL mostrar una tabla con una columna por jugador, en el orden del alta, y una fila por categoría en este orden: 1, 2, 3, 4, 5, 6, Escalera, Full, Póker, Generala y Doble Generala. Debajo SHALL mostrar una fila «Total» con la suma de cada jugador.

#### Scenario: Tabla inicial
- **WHEN** se empieza una partida con «Anita que hasés» y «Meme la combativa»
- **THEN** aparece una tabla con dos columnas con esos nombres, las 11 filas vacías y los totales a 0

### Requirement: Desplegable de cada casilla
Al tocar la casilla de un jugador, el sistema SHALL abrir un desplegable con los valores posibles de esa fila, además de «Tachar» (0 puntos, con confirmación):
- Filas 1 a 6: de «1 dado» a «5 dados», cada uno con sus puntos (cantidad × cara).
- Escalera, Full y Póker: «Armada/Armado» (20, 30 y 40) y «Servida/Servido» (25, 35 y 45).
- Generala: «Armada · 50 puntos» y «Servida · gana la partida», con confirmación.
- Doble Generala: «100 puntos», solo si ese jugador tiene la Generala anotada con 50.

#### Scenario: Fila del 4
- **WHEN** se toca la casilla de la fila 4 de «Anita que hasés» y se elige «3 dados · 12 puntos»
- **THEN** la casilla muestra 12 y el total de «Anita que hasés» aumenta en 12

#### Scenario: Fila del 1
- **WHEN** se toca la casilla de la fila 1 de un jugador
- **THEN** el desplegable ofrece de «1 dado · 1 punto» a «5 dados · 5 puntos» y «Tachar»

#### Scenario: Full servido
- **WHEN** se elige «Servido · 35 puntos» en la fila Full
- **THEN** la casilla muestra 35

#### Scenario: Tachar
- **WHEN** se elige «Tachar» en una casilla y se confirma
- **THEN** la casilla muestra una cruz y suma 0 puntos

#### Scenario: Doble Generala bloqueada
- **WHEN** un jugador tiene la Generala pendiente o tachada y se toca su Doble Generala
- **THEN** el desplegable solo permite tachar e indica que primero hay que anotar 50 en Generala

### Requirement: Anotación libre y corrección
Cualquier casilla de cualquier jugador SHALL poder anotarse en cualquier orden. Una casilla ya anotada SHALL poder cambiarse o borrarse desde su desplegable. El sistema MUST NOT permitir cambiar la Generala de un jugador mientras tenga la Doble Generala anotada con 100.

#### Scenario: Corregir un error
- **WHEN** la fila 4 de un jugador tiene 12 y se elige «4 dados · 16 puntos»
- **THEN** la casilla pasa a 16 y el total se actualiza

#### Scenario: Borrar
- **WHEN** se elige «Borrar» en una casilla anotada
- **THEN** la casilla queda vacía y su valor deja de sumar

#### Scenario: Generala con Doble anotada
- **WHEN** un jugador tiene Generala 50 y Doble Generala 100 y se intenta tachar la Generala
- **THEN** el cambio se rechaza con un aviso para borrar antes la Doble Generala
