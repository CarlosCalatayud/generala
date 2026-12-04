# Spec Delta

## Purpose

Permite crear una partida local de Generala con entre 2 y 6 jugadores, fijar su orden de juego y sustituir una partida en curso de forma segura.

## ADDED Requirements

### Requirement: Número de jugadores
El sistema SHALL permitir iniciar una partida solo con entre 2 y 6 jugadores, ambos incluidos.

#### Scenario: Menos de dos jugadores
- **WHEN** el formulario de alta tiene un solo jugador
- **THEN** la opción para empezar la partida está deshabilitada

#### Scenario: Límite de seis jugadores
- **WHEN** el formulario de alta ya tiene 6 jugadores
- **THEN** no se puede añadir un séptimo

#### Scenario: Partida con dos jugadores
- **WHEN** se inicia una partida con los nombres «Ana» y «Beto»
- **THEN** la partida tiene 2 jugadores, ambos con 0 puntos y las 11 categorías pendientes

### Requirement: Nombres de los jugadores
El sistema SHALL pedir un nombre por jugador, eliminar los espacios al principio y al final, y MUST rechazar nombres vacíos o repetidos (sin distinguir mayúsculas) antes de empezar. Para agilizar el alta, el formulario SHALL proponer nombres por defecto que se pueden editar.

#### Scenario: Nombre vacío
- **WHEN** uno de los nombres queda vacío o solo con espacios
- **THEN** no se puede empezar la partida y se indica qué nombre falta

#### Scenario: Nombres repetidos
- **WHEN** dos jugadores se llaman «ana» y «Ana»
- **THEN** no se puede empezar la partida y se indica que los nombres deben ser distintos

#### Scenario: Alta rápida
- **WHEN** se abre el alta de jugadores
- **THEN** aparecen dos jugadores con los nombres «Anita que hasés» y «Meme la combativa», listos para editar

#### Scenario: Jugador añadido
- **WHEN** se añade un tercer jugador
- **THEN** recibe el nombre por defecto «Jugador 3»

### Requirement: Orden de juego
El orden del alta SHALL ser el orden de las columnas de la planilla. El formulario SHALL permitir reordenar y quitar jugadores antes de empezar.

#### Scenario: Columnas en orden
- **WHEN** se inicia una partida con «Ana», «Beto» y «Caro», en ese orden
- **THEN** la planilla muestra las columnas «Ana», «Beto» y «Caro», de izquierda a derecha

### Requirement: Sustitución de una partida en curso
El sistema MUST pedir confirmación antes de reemplazar una partida en curso por una nueva.

#### Scenario: Confirmar el reemplazo
- **WHEN** hay una partida en curso, el usuario elige «Nueva partida» y confirma el reemplazo
- **THEN** la partida anterior se descarta y se abre el alta de jugadores

#### Scenario: Cancelar el reemplazo
- **WHEN** hay una partida en curso, el usuario elige «Nueva partida» y cancela
- **THEN** la partida en curso se conserva sin cambios
