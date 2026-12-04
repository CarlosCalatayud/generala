# Spec Delta

## Purpose

Define cuándo termina una partida de Generala, quién gana, cómo se resuelven los empates y qué resultado se muestra.

## ADDED Requirements

### Requirement: Victoria por Generala servida
Si en la primera tirada de un turno los cinco dados salen iguales, el sistema SHALL terminar la partida de inmediato con la victoria del jugador activo, aunque ya haya usado la categoría Generala o la Doble Generala y aunque otro jugador tenga más puntos.

#### Scenario: Generala servida
- **WHEN** «Beto» tiene 10 puntos, «Ana» tiene 80, y en la primera tirada de su turno «Beto» saca 2, 2, 2, 2 y 2
- **THEN** la partida termina, «Beto» es el único ganador y el motivo indicado es «Generala servida»

#### Scenario: Generala servida con la categoría usada
- **WHEN** el jugador activo ya registró Generala y saca cinco iguales en la primera tirada
- **THEN** la partida termina igualmente con su victoria por Generala servida

#### Scenario: Cinco iguales en la segunda tirada
- **WHEN** el jugador saca cinco iguales en la tirada 2
- **THEN** la partida continúa y el jugador puede anotar Generala o Doble Generala según `scoring`

### Requirement: Fin por planillas completas
Si nadie gana por Generala servida, el sistema SHALL terminar la partida cuando todos los jugadores han registrado sus 11 categorías. Gana quien tenga más puntos.

#### Scenario: Último registro de la partida
- **WHEN** el último jugador registra su undécima categoría y los totales son «Ana» 180 y «Beto» 150
- **THEN** la partida termina y «Ana» es la ganadora por puntos

#### Scenario: Partida sin terminar
- **WHEN** un jugador ha completado sus 11 categorías pero otro no
- **THEN** la partida continúa con el turno del jugador que aún tiene categorías libres

### Requirement: Empate en el primer puesto
Si varios jugadores comparten el total más alto, el sistema SHALL declarar ganadores a todos ellos.

#### Scenario: Empate entre dos
- **WHEN** termina la partida con «Ana» 150, «Beto» 150 y «Caro» 120
- **THEN** los ganadores son «Ana» y «Beto» y el resultado indica que hay empate

### Requirement: Clasificación final
Al terminar, el sistema SHALL mostrar a todos los jugadores ordenados por puntos de mayor a menor, conservando el orden de juego entre los empatados. Con victoria por Generala servida, el ganador SHALL aparecer primero aunque tenga menos puntos.

#### Scenario: Clasificación por puntos
- **WHEN** termina la partida con «Ana» 120, «Beto» 200 y «Caro» 160
- **THEN** la clasificación es «Beto», «Caro» y «Ana»

#### Scenario: Clasificación tras Generala servida
- **WHEN** «Caro» gana por Generala servida con 30 puntos y «Ana» tiene 90
- **THEN** «Caro» aparece primera, marcada como ganadora por Generala servida, y después «Ana»

### Requirement: Partida terminada
Una partida terminada MUST NOT admitir más tiradas ni registros, y SHALL dejar de ofrecerse como «Continuar partida».

#### Scenario: Acciones tras el final
- **WHEN** la partida ha terminado
- **THEN** no se puede tirar ni registrar categorías y el inicio solo ofrece «Nueva partida»
