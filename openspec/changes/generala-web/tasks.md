# Tasks

## 1. Lógica

- [x] 1.1 Implementar `web/generala.js` (categorías, opciones, puntos, descripciones, alta, `setCell`, resultado, clasificación y validación) y verificar con `node --test` los mismos casos que `GeneralaKitTests`

## 2. Interfaz

- [x] 2.1 Implementar `web/index.html`, `web/style.css` y `web/app.js` (bienvenida, inicio, alta, planilla con `<select>`, reglas y resultado, modo oscuro) y verificar en un navegador sin errores de consola
- [x] 2.2 Añadir el manifiesto, los iconos de la bandera (180, 192 y 512 px) y `sw.js` con precarga, y verificar que todos los archivos de la caché existen

## 3. Publicación

- [x] 3.1 Crear `.github/workflows/pages.yml` (pruebas y despliegue de `web/`) y verificar que el YAML es válido
- [x] 3.2 Documentar en el README la activación de Pages y la instalación en el iPhone, y verificar que `openspec validate generala-web --strict` pasa
- [ ] 3.3 Tras publicar, instalar desde Safari en un iPhone y revisar los escenarios de `specs/web-app` antes de archivar
