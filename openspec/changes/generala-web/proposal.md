# Proposal

## Why

Instalar la app nativa en un iPhone sin pagar la cuenta de Apple Developer obliga a usar un ordenador y a reinstalarla cada 7 días. Queremos compartir Generala gratis con 2 o 3 personas, que la instalen directamente desde el iPhone y que no caduque.

## What Changes

- Versión web instalable (PWA) de Generala en `web/`, en HTML, CSS y JavaScript sin dependencias ni paso de compilación.
- Mismo comportamiento que la app nativa (`generala-ios`): bienvenida «AGUANTE ARGENTINA!!!», alta con «Anita que hasés» y «Meme la combativa», planilla con un desplegable por casilla, anotación libre con corrección, fin por Generala servida o planilla completa, empates, reglas, modo claro y oscuro.
- Instalable desde Safari con «Añadir a pantalla de inicio»: icono con la bandera argentina, pantalla completa y funcionamiento sin conexión mediante un service worker.
- Guardado en el almacenamiento local del navegador tras cada cambio.
- Publicación gratuita en GitHub Pages con un workflow que también ejecuta las pruebas de la lógica con Node.

Fuera de alcance: cuentas, sincronización entre dispositivos y servidor propio. La app nativa se mantiene.

## Capabilities

### New Capabilities
- `web-app`: versión web instalable, sin conexión, con la misma planilla y reglas que la app nativa.

### Modified Capabilities
<!-- Ninguna. -->

## Impact

- Código nuevo: `web/` (app y pruebas) y `.github/workflows/pages.yml`.
- Requisitos: Safari en iOS 16.4 o posterior. GitHub Pages gratis exige que el repositorio sea público.
- Datos: `localStorage` del dispositivo. No hay red salvo para cargar la app la primera vez.
