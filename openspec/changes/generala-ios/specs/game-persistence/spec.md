# Spec Delta

## Purpose

Garantiza que una partida en curso sobreviva al cierre de la app, guardándola localmente sin conexión y restaurándola exactamente donde quedó.

## ADDED Requirements

### Requirement: Guardado automático
El sistema SHALL guardar la partida en el almacenamiento local del dispositivo tras cada cambio relevante: inicio de partida, tirada, conservación o liberación de un dado, registro de una categoría y fin de partida. El guardado MUST funcionar sin conexión.

#### Scenario: Guardado tras conservar un dado
- **WHEN** el jugador conserva el segundo dado
- **THEN** la partida guardada refleja que ese dado está conservado

### Requirement: Restauración a mitad de turno
Al reabrir la app con una partida en curso guardada, el sistema SHALL restaurar los jugadores y su orden, las categorías registradas con sus puntos, el jugador activo, los valores de los dados, los dados conservados, el número de tiradas hechas y si la Generala se anotó en un turno anterior.

#### Scenario: Reabrir a mitad de turno
- **WHEN** «Beto» está en la tirada 2 con los dados 3, 3, 5, 3 y 1, conserva los tres 3, y la app se cierra y se vuelve a abrir
- **THEN** «Continuar partida» lleva a «Beto» en la tirada 2 con los dados 3, 3, 5, 3 y 1, los tres 3 conservados y una tirada restante

#### Scenario: Continuar tras restaurar
- **WHEN** se restaura la partida anterior y «Beto» vuelve a tirar
- **THEN** solo cambian los dados 5 y 1 y el contador indica la tirada 3 de 3

### Requirement: Inicio con o sin partida guardada
La pantalla de inicio SHALL ofrecer «Continuar partida» solo cuando hay una partida guardada sin terminar.

#### Scenario: Sin partida guardada
- **WHEN** la app se abre por primera vez
- **THEN** el inicio muestra solo «Nueva partida»

#### Scenario: Partida guardada en curso
- **WHEN** la app se abre con una partida sin terminar guardada
- **THEN** el inicio muestra «Nueva partida» y «Continuar partida»

### Requirement: Datos guardados no válidos
Si los datos guardados no se pueden leer o son incoherentes, el sistema SHALL descartarlos sin cerrarse y SHALL tratar la app como si no hubiera partida guardada.

#### Scenario: Archivo dañado
- **WHEN** el archivo de partida guardada contiene datos no válidos
- **THEN** la app abre el inicio solo con «Nueva partida»
