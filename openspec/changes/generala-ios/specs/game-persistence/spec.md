# Spec Delta

## Purpose

Garantiza que la planilla sobreviva al cierre de la app, guardándola localmente sin conexión y restaurándola exactamente como quedó.

## ADDED Requirements

### Requirement: Guardado automático
El sistema SHALL guardar la partida en el almacenamiento local del dispositivo al empezarla y tras cada anotación, corrección o borrado de una casilla. El guardado MUST funcionar sin conexión.

#### Scenario: Guardado tras anotar
- **WHEN** se anota «3 dados · 12 puntos» en la fila 4 de un jugador
- **THEN** la partida guardada refleja esa casilla

### Requirement: Restauración
Al reabrir la app con una partida en curso guardada, el sistema SHALL restaurar los jugadores y su orden y todas las casillas con lo anotado.

#### Scenario: Reabrir a mitad de partida
- **WHEN** «Ana» tiene 3 dados de 4 y Generala 50, «Beto» tiene la Escalera tachada, y la app se cierra y se vuelve a abrir
- **THEN** «Continuar partida» muestra la misma tabla, y «Ana» puede anotar la Doble Generala

### Requirement: Inicio con o sin partida guardada
La pantalla de inicio SHALL ofrecer «Continuar partida» solo cuando hay una partida guardada sin terminar.

#### Scenario: Sin partida guardada
- **WHEN** la app se abre por primera vez
- **THEN** el inicio muestra solo «Nueva partida»

#### Scenario: Partida guardada en curso
- **WHEN** la app se abre con una partida sin terminar guardada
- **THEN** el inicio muestra «Nueva partida» y «Continuar partida»

### Requirement: Datos guardados no válidos
Si los datos guardados no se pueden leer, son de una versión anterior o son incoherentes (por ejemplo, un valor imposible en una casilla), el sistema SHALL descartarlos sin cerrarse y SHALL tratar la app como si no hubiera partida guardada.

#### Scenario: Archivo dañado
- **WHEN** el archivo de partida guardada contiene datos no válidos
- **THEN** la app abre el inicio solo con «Nueva partida»
