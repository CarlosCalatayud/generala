# Design

## Context

La app nativa (`generala-ios`) funciona, pero distribuirla gratis a 2 o 3 personas no es práctico. Una PWA se instala desde Safari sin cuenta de desarrollador y sin caducidad. Reglas y comportamiento: ver `openspec/changes/generala-ios/specs/`.

## Goals / Non-Goals

**Goals:**
- Paridad funcional con la app nativa.
- Sin dependencias ni compilación: archivos estáticos servidos tal cual.
- Lógica comprobable con `node --test`.

**Non-Goals:**
- Compartir código con Swift. La lógica es pequeña y se duplica, cubierta por pruebas equivalentes.
- Soporte de navegadores antiguos.

## Decisions

### 1. Módulo de lógica puro (`web/generala.js`)
Módulo ES sin acceso al DOM, con la misma API conceptual que `GeneralaKit`: `options`, `isValid`, `points`, `describe`, `optionTitle`, `createGame`, `setCell`, `outcome`, `standings`, `canEdit` e `isConsistent`. Cada casilla se guarda como un código corto (`d3` = 3 dados, `a` = armada, `s` = servida, `x` = tachada) y los puntos se calculan desde el código y la categoría, así no puede haber puntos incoherentes.

### 2. `<select>` nativo como desplegable
Cada casilla es un botón visual con un `<select>` transparente encima. En iOS abre la rueda nativa de selección, accesible con VoiceOver y sin código de menús propio. Tachar y la Generala servida piden confirmación con `confirm()`.

### 3. Persistencia en `localStorage`
La partida se guarda como JSON con `version: 2` tras cada cambio. Al leerla se valida con `isConsistent` y se descarta si no es válida. La app instalada en la pantalla de inicio tiene su propio almacenamiento, separado del de Safari.

### 4. Instalación y modo sin conexión
`manifest.webmanifest` con `display: standalone`, metadatos `apple-mobile-web-app-*` e icono `apple-touch-icon` de 180 px. El service worker precarga todos los archivos y responde primero desde la caché; al cambiar `CACHE` en `sw.js` se descarga la versión nueva.

### 5. GitHub Pages
`pages.yml` ejecuta `node --test` y publica `web/` con `actions/deploy-pages`. Es gratis para repositorios públicos.

## Risks / Trade-offs

- [El repositorio debe ser público para Pages gratis] → El README lo indica. No contiene datos privados.
- [Lógica duplicada en Swift y JavaScript] → Pruebas equivalentes en ambos lados.
- [iOS puede borrar el almacenamiento de webs que no se abren en semanas] → Las PWA añadidas a la pantalla de inicio quedan exentas de ese borrado.

## Migration Plan

No aplica: es una versión nueva, independiente de la app nativa.
