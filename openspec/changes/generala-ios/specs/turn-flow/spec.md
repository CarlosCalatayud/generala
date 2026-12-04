# Spec Delta

## Purpose

Define cómo transcurre el turno de un jugador: las tiradas, los dados que conserva, cuándo puede anotar o tachar una categoría y cómo pasa el turno al siguiente.

## ADDED Requirements

### Requirement: Inicio del turno
Al empezar cada turno, el sistema SHALL poner a cero el contador de tiradas, liberar los cinco dados y esperar a que el jugador pulse «Tirar dados». Antes de la primera tirada, el jugador MUST NOT poder anotar ni tachar categorías.

#### Scenario: Turno nuevo
- **WHEN** el jugador anterior registra una categoría
- **THEN** el turno del siguiente empieza con 0 tiradas hechas, ningún dado conservado y las categorías sin opción de anotar

### Requirement: Tiradas
Cada tirada SHALL generar un valor de 1 a 6 para cada dado no conservado y dejar igual los dados conservados. Un turno SHALL tener como máximo 3 tiradas. La primera tirada del turno lanza los cinco dados.

#### Scenario: Primera tirada
- **WHEN** el jugador pulsa «Tirar dados» al comienzo del turno y los dados salen 4, 4, 4, 2 y 6
- **THEN** los dados muestran 4, 4, 4, 2 y 6 y el contador indica la tirada 1 de 3

#### Scenario: Volver a tirar con dados conservados
- **WHEN** los dados son 4, 4, 4, 2 y 6, el jugador conserva los tres 4 y vuelve a tirar, y salen 1 y 3
- **THEN** los dados son 4, 4, 4, 1 y 3 y el contador indica la tirada 2 de 3

### Requirement: Conservar y liberar dados
Entre tiradas, el jugador SHALL poder tocar cualquier dado para conservarlo o liberarlo. Antes de la primera tirada y después de la tercera, los dados MUST NOT poder conservarse.

#### Scenario: Alternar la conservación
- **WHEN** el jugador toca un dado libre y luego lo vuelve a tocar
- **THEN** el dado queda conservado tras el primer toque y libre tras el segundo

#### Scenario: Sin tiradas restantes
- **WHEN** ya se han hecho tres tiradas
- **THEN** tocar un dado no cambia su estado

### Requirement: Botón de tirada deshabilitado
El sistema SHALL deshabilitar «Tirar dados» cuando el jugador ya ha hecho 3 tiradas en el turno o tiene los cinco dados conservados.

#### Scenario: Tres tiradas hechas
- **WHEN** el jugador ha hecho su tercera tirada
- **THEN** «Tirar dados» está deshabilitado y un nuevo intento de tirar no cambia los dados

#### Scenario: Cinco dados conservados
- **WHEN** el jugador ha hecho una tirada y conserva los cinco dados
- **THEN** «Tirar dados» está deshabilitado hasta que libere al menos un dado

### Requirement: Anotar una categoría
Tras cualquiera de las tres tiradas, el jugador SHALL poder anotar el resultado actual en una categoría libre cuya jugada sea válida con los dados. La puntuación anotada es la que calcula la capacidad `scoring`. Una categoría sin jugada válida MUST NOT poder anotarse con puntos.

#### Scenario: Anotar una jugada válida
- **WHEN** los dados son 4, 4, 4, 2 y 6 en la tirada 2 y el jugador anota el 4
- **THEN** su categoría 4 queda cerrada con 12 puntos y el turno pasa al siguiente jugador

#### Scenario: Categoría sin jugada
- **WHEN** los dados son 4, 4, 4, 2 y 6 y la categoría 1 está libre
- **THEN** la categoría 1 no se ofrece para anotar puntos, solo para tachar

### Requirement: Tachar una categoría
Tras cualquiera de las tres tiradas, el jugador SHALL poder tachar cualquier categoría libre y registrar 0 puntos, aunque tenga una jugada válida en ella. El sistema MUST pedir confirmación antes de tachar.

#### Scenario: Tachar con confirmación
- **WHEN** el jugador elige tachar Escalera y confirma
- **THEN** Escalera queda cerrada con 0 puntos marcada como tachada y el turno pasa al siguiente jugador

#### Scenario: Cancelar el tachado
- **WHEN** el jugador elige tachar Escalera y cancela
- **THEN** Escalera sigue libre y el turno continúa igual

#### Scenario: Tachar una categoría con jugada válida
- **WHEN** los dados forman un Full y el jugador tacha Full y confirma
- **THEN** Full queda cerrada con 0 puntos

### Requirement: Una categoría por turno y categorías cerradas
Cada turno SHALL terminar al registrar exactamente una categoría, anotada o tachada. Una categoría registrada MUST quedar cerrada para ese jugador durante el resto de la partida, y las categorías cerradas de cada jugador se conservan entre turnos.

#### Scenario: Categoría ya usada
- **WHEN** un jugador ya registró la categoría 4 y en un turno posterior saca 4, 4, 4, 4 y 1
- **THEN** la categoría 4 aparece como usada y no puede volver a registrarse

#### Scenario: Categorías de otro jugador
- **WHEN** «Ana» registró la categoría 4
- **THEN** la categoría 4 de «Beto» sigue libre
