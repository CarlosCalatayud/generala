# Spec Delta

## Purpose

Versión web instalable de Generala para compartirla gratis con pocas personas, con la misma planilla y reglas que la app nativa.

## ADDED Requirements

### Requirement: Instalación desde Safari
La app SHALL poder instalarse desde Safari en iPhone con «Añadir a pantalla de inicio», con el nombre «Generala» y el icono de la bandera argentina, y SHALL abrirse a pantalla completa, sin la barra de Safari.

#### Scenario: Añadir a pantalla de inicio
- **WHEN** se abre el enlace en Safari y se elige Compartir › «Añadir a pantalla de inicio»
- **THEN** aparece el icono «Generala» con la bandera y, al tocarlo, la app se abre sin barras del navegador

### Requirement: Funcionamiento sin conexión
Tras abrirla una vez con conexión, la app SHALL funcionar sin conexión, incluido guardar y continuar partidas.

#### Scenario: Modo avión
- **WHEN** la app ya se abrió una vez y el iPhone está en modo avión
- **THEN** la app abre, permite anotar y conserva la partida

### Requirement: Paridad con la app nativa
La web SHALL comportarse como la app nativa: bienvenida «AGUANTE ARGENTINA!!!» durante 2 segundos o hasta tocarla; alta de 2 a 6 jugadores con «Anita que hasés» y «Meme la combativa» por defecto; planilla con una columna por jugador y una fila por categoría; los mismos valores por casilla, tachado con confirmación, corrección y borrado; y el mismo fin de partida, empates y clasificación.

#### Scenario: Desplegable de la fila 4
- **WHEN** se toca la casilla de la fila 4 de un jugador y se elige «3 dados · 12 puntos»
- **THEN** la casilla muestra 12 y el total del jugador aumenta en 12

#### Scenario: Doble Generala bloqueada
- **WHEN** la Generala del jugador no está anotada con 50
- **THEN** el desplegable de su Doble Generala solo ofrece tachar

#### Scenario: Generala servida
- **WHEN** se elige «Servida · gana la partida» en la Generala de un jugador y se confirma
- **THEN** la partida termina con ese jugador como ganador

### Requirement: Guardado local
La partida SHALL guardarse en el dispositivo tras cada cambio y restaurarse al volver a abrir la app. Los datos no válidos SHALL descartarse sin bloquear la app.

#### Scenario: Reabrir
- **WHEN** se anota una casilla, se cierra la app y se vuelve a abrir
- **THEN** el inicio ofrece «Continuar partida» y la planilla conserva lo anotado

### Requirement: Publicación gratuita
La web SHALL publicarse en GitHub Pages desde la rama `main` con un workflow que ejecute antes las pruebas de la lógica.

#### Scenario: Push a main
- **WHEN** se hace push a `main` y las pruebas pasan
- **THEN** la versión nueva queda publicada en la URL de GitHub Pages del repositorio
