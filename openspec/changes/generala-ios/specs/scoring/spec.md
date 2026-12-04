# Spec Delta

## Purpose

Define los valores que se pueden anotar en cada una de las 11 categorías de la Generala y cómo se describen.

## ADDED Requirements

### Requirement: Categorías de la planilla
Cada jugador SHALL tener exactamente 11 categorías: 1, 2, 3, 4, 5, 6, Escalera, Full, Póker, Generala y Doble Generala. El total del jugador es la suma de los puntos anotados; una casilla tachada vale 0.

#### Scenario: Planilla inicial
- **WHEN** empieza una partida
- **THEN** cada jugador tiene las 11 categorías pendientes y 0 puntos

### Requirement: Categorías numéricas
Para cada cara del 1 al 6, la categoría SHALL valer el número de dados de esa cara (de 1 a 5) multiplicado por la cara. Cualquier otro valor MUST rechazarse.

#### Scenario: Tres dados de 4
- **WHEN** se anotan 3 dados en la categoría 4
- **THEN** vale 12 puntos y se describe como «3 dados de 4 · 12 puntos»

#### Scenario: Valor imposible
- **WHEN** se intenta anotar 13 puntos en la categoría 4
- **THEN** se rechaza

### Requirement: Jugadas especiales
Escalera SHALL valer 20 armada o 25 servida; Full, 30 o 35; Póker, 40 o 45. «Servida» significa formada en la primera tirada del turno.

#### Scenario: Escalera servida
- **WHEN** se anota Escalera servida
- **THEN** vale 25 puntos y se describe como «Escalera servida · 25 puntos»

### Requirement: Generala
Generala SHALL valer 50 puntos armada. La opción «Servida» registra una Generala servida, que termina la partida según `game-end`.

#### Scenario: Generala armada
- **WHEN** se anota Generala armada
- **THEN** vale 50 puntos

### Requirement: Doble Generala
Doble Generala SHALL valer 100 puntos y solo SHALL poder anotarse si el jugador tiene la Generala anotada con 50. Una Generala tachada o pendiente MUST NOT habilitarla. Tacharla siempre está permitido.

#### Scenario: Doble Generala válida
- **WHEN** el jugador tiene Generala 50 y anota Doble Generala
- **THEN** vale 100 puntos

#### Scenario: Generala tachada
- **WHEN** el jugador tachó Generala
- **THEN** Doble Generala solo se puede tachar

### Requirement: Descripción de lo anotado
El sistema SHALL describir cada casilla así: «Pendiente» si no se ha anotado; «Tachada · 0 puntos» si se tachó; para las numéricas, la cantidad de dados, la cara y los puntos, como «3 dados de 4 · 12 puntos» (en singular, «1 dado de 2 · 2 puntos»); y para las jugadas especiales, el nombre y los puntos, indicando si fue servida, como «Full servido · 35 puntos».

#### Scenario: Numérica en singular
- **WHEN** se anota la categoría 2 con un solo dado
- **THEN** se describe como «1 dado de 2 · 2 puntos»

#### Scenario: Tachada frente a pendiente
- **WHEN** un jugador tachó Escalera y aún no anotó Full
- **THEN** Escalera se describe como «Tachada · 0 puntos» y Full como «Pendiente»
