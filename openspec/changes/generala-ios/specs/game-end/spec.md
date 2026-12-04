# Spec Delta

## Purpose

Define cuándo termina una partida de Generala, quién gana, cómo se resuelven los empates y qué resultado se muestra.

## ADDED Requirements

### Requirement: Victoria por Generala servida
Si se anota «Servida» en la Generala de un jugador, el sistema SHALL terminar la partida con la victoria de ese jugador, aunque otro tenga más puntos. Solo puede haber una Generala servida por partida.

#### Scenario: Generala servida
- **WHEN** «Beto» tiene 10 puntos, «Ana» 80, y se anota Generala servida a «Beto»
- **THEN** la partida termina, «Beto» es el único ganador y el motivo indicado es «Generala servida»

### Requirement: Fin por planilla completa
Si nadie tiene Generala servida, el sistema SHALL terminar la partida cuando todas las casillas de todos los jugadores están anotadas o tachadas. Gana quien tenga más puntos.

#### Scenario: Última casilla
- **WHEN** se anota la última casilla libre y los totales son «Ana» 180 y «Beto» 150
- **THEN** la partida termina y «Ana» es la ganadora por puntos

#### Scenario: Planilla incompleta
- **WHEN** un jugador tiene sus 11 casillas anotadas pero otro no
- **THEN** la partida continúa

### Requirement: Empate en el primer puesto
Si varios jugadores comparten el total más alto, el sistema SHALL declarar ganadores a todos ellos.

#### Scenario: Empate entre dos
- **WHEN** termina la partida con «Ana» 150, «Beto» 150 y «Caro» 120
- **THEN** los ganadores son «Ana» y «Beto» y el resultado indica que hay empate

### Requirement: Clasificación final
Al terminar, el sistema SHALL mostrar a todos los jugadores ordenados por puntos de mayor a menor, conservando el orden de las columnas entre los empatados. Con victoria por Generala servida, el ganador SHALL aparecer primero aunque tenga menos puntos.

#### Scenario: Clasificación por puntos
- **WHEN** termina la partida con «Ana» 120, «Beto» 200 y «Caro» 160
- **THEN** la clasificación es «Beto», «Caro» y «Ana»

### Requirement: Partida terminada
Una partida terminada MUST NOT admitir anotaciones en casillas vacías, pero SHALL permitir corregir las ya anotadas; si la corrección deshace el final (por ejemplo, se cambia la Generala servida), la partida continúa. Una partida terminada SHALL dejar de ofrecerse como «Continuar partida».

#### Scenario: Casilla vacía tras el final
- **WHEN** la partida terminó por Generala servida
- **THEN** las casillas vacías no se pueden anotar y el inicio solo ofrece «Nueva partida»

#### Scenario: Corregir la servida
- **WHEN** la Generala servida se cambia a «Armada · 50 puntos»
- **THEN** la partida vuelve a estar en curso
