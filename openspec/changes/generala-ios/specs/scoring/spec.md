# Spec Delta

## Purpose

Define los puntos de cada una de las 11 categorías de la Generala a partir de cinco dados, del número de tirada y de lo que el jugador ya ha anotado.

## ADDED Requirements

### Requirement: Categorías de la planilla
Cada jugador SHALL tener exactamente 11 categorías: 1, 2, 3, 4, 5, 6, Escalera, Full, Póker, Generala y Doble Generala. El total del jugador es la suma de los puntos registrados.

#### Scenario: Planilla inicial
- **WHEN** empieza una partida
- **THEN** cada jugador tiene las 11 categorías pendientes y 0 puntos

### Requirement: Categorías numéricas
Para cada cara del 1 al 6, la categoría SHALL valer el número de dados con esa cara multiplicado por la cara. Si ningún dado muestra esa cara, la categoría solo puede registrarse tachándola.

#### Scenario: Tres dados de 4
- **WHEN** los dados son 4, 4, 4, 2 y 6
- **THEN** la categoría 4 vale 12 puntos y se describe como «3 dados de 4 · 12 puntos», la categoría 2 vale 2 puntos y la categoría 6 vale 6 puntos

#### Scenario: Cara ausente
- **WHEN** los dados son 4, 4, 4, 2 y 6
- **THEN** las categorías 1, 3 y 5 no tienen jugada válida

#### Scenario: Cinco dados iguales en una categoría numérica
- **WHEN** en la tirada 2 los dados son 3, 3, 3, 3 y 3
- **THEN** la categoría 3 vale 15 puntos

### Requirement: Escalera
Escalera SHALL ser válida cuando los cinco dados forman 1-2-3-4-5 o 2-3-4-5-6 en cualquier orden. Vale 20 puntos, o 25 si se anota con el resultado de la primera tirada del turno.

#### Scenario: Escalera en la segunda tirada
- **WHEN** en la tirada 2 los dados son 3, 5, 2, 6 y 4
- **THEN** Escalera vale 20 puntos

#### Scenario: Escalera servida
- **WHEN** en la tirada 1 los dados son 5, 4, 3, 2 y 1
- **THEN** Escalera vale 25 puntos

#### Scenario: Sin escalera
- **WHEN** los dados son 1, 2, 3, 4 y 6
- **THEN** Escalera no tiene jugada válida

### Requirement: Full
Full SHALL ser válido cuando hay exactamente tres dados de una cara y dos de otra cara distinta. Vale 30 puntos, o 35 en la primera tirada.

#### Scenario: Full en la tercera tirada
- **WHEN** en la tirada 3 los dados son 2, 2, 5, 5 y 5
- **THEN** Full vale 30 puntos

#### Scenario: Full servido
- **WHEN** en la tirada 1 los dados son 6, 1, 6, 1 y 6
- **THEN** Full vale 35 puntos

#### Scenario: Cinco iguales no es Full
- **WHEN** en la tirada 2 los dados son 4, 4, 4, 4 y 4
- **THEN** Full no tiene jugada válida

### Requirement: Póker
Póker SHALL ser válido cuando hay exactamente cuatro dados de una cara y un quinto distinto. Vale 40 puntos, o 45 en la primera tirada.

#### Scenario: Póker en la segunda tirada
- **WHEN** en la tirada 2 los dados son 3, 3, 3, 3 y 6
- **THEN** Póker vale 40 puntos

#### Scenario: Póker servido
- **WHEN** en la tirada 1 los dados son 1, 5, 5, 5 y 5
- **THEN** Póker vale 45 puntos

#### Scenario: Cinco iguales no es Póker
- **WHEN** en la tirada 3 los dados son 2, 2, 2, 2 y 2
- **THEN** Póker no tiene jugada válida

### Requirement: Generala
Generala SHALL ser válida cuando los cinco dados son iguales en la tirada 2 o 3 del turno y la categoría está libre. Vale 50 puntos.

#### Scenario: Generala en la tercera tirada
- **WHEN** en la tirada 3 los dados son 6, 6, 6, 6 y 6 y la categoría Generala está libre
- **THEN** Generala vale 50 puntos

#### Scenario: Generala ya usada
- **WHEN** en la tirada 2 salen cinco iguales y el jugador ya registró Generala
- **THEN** Generala no puede volver a anotarse

### Requirement: Doble Generala
Doble Generala SHALL ser válida cuando los cinco dados son iguales en la tirada 2 o 3 de un turno posterior a aquel en que el jugador anotó 50 puntos en Generala, y la categoría está libre. Vale 100 puntos y se anota una sola vez. Una Generala tachada MUST NOT habilitar la Doble Generala.

#### Scenario: Doble Generala válida
- **WHEN** el jugador anotó 50 en Generala en un turno anterior y en la tirada 2 de este turno salen 5, 5, 5, 5 y 5
- **THEN** Doble Generala vale 100 puntos

#### Scenario: Generala tachada
- **WHEN** el jugador tachó Generala y en la tirada 3 salen cinco iguales
- **THEN** Doble Generala no tiene jugada válida

#### Scenario: Generala pendiente
- **WHEN** la Generala del jugador está pendiente y en la tirada 2 salen cinco iguales
- **THEN** Generala vale 50 y Doble Generala no tiene jugada válida

#### Scenario: Doble Generala ya anotada
- **WHEN** el jugador ya anotó la Doble Generala y vuelve a sacar cinco iguales en la tirada 2
- **THEN** Doble Generala no puede volver a anotarse

### Requirement: Descripción de lo anotado
El sistema SHALL describir cada categoría de la planilla así: «Pendiente» si no se ha registrado; «Tachada · 0 puntos» si se tachó; para las numéricas anotadas, la cantidad de dados, la cara y los puntos, como «3 dados de 4 · 12 puntos» (en singular, «1 dado de 2 · 2 puntos»); y para las jugadas especiales, el nombre de la jugada y sus puntos, como «Full · 35 puntos».

#### Scenario: Numérica en singular
- **WHEN** el jugador anota la categoría 2 con un solo dado de 2
- **THEN** se describe como «1 dado de 2 · 2 puntos»

#### Scenario: Jugada especial
- **WHEN** el jugador anota Póker en la tirada 1
- **THEN** se describe como «Póker · 45 puntos»

#### Scenario: Tachada frente a pendiente
- **WHEN** un jugador tachó Escalera y aún no registró Full
- **THEN** Escalera se describe como «Tachada · 0 puntos» y Full como «Pendiente»
