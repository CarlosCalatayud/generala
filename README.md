# Generala

App nativa para iPhone, en español, que hace de planilla para jugar a la Generala con dados de verdad, de 2 a 6 jugadores. Al abrirla saluda con «AGUANTE ARGENTINA!!!». La partida se anota en una tabla con una columna por jugador y una fila por categoría; cada casilla abre un desplegable con sus valores posibles (cuántos dados salieron de ese número, jugada armada o servida, o tachar). Funciona sin conexión y sin cuentas ni servidores. Está hecha con Swift y SwiftUI, sin dependencias de terceros.

## Requisitos

- macOS con **Xcode 16** o posterior (el proyecto usa grupos sincronizados con el sistema de archivos, `objectVersion 77`).
- iOS **17.0** o posterior (simulador o dispositivo).

## Abrir y ejecutar

1. Abre `Generala.xcodeproj` en Xcode.
2. Elige el esquema compartido **Generala** y un simulador de iPhone (por ejemplo, iPhone 16).
3. Pulsa **Run** (⌘R).

Para un dispositivo físico, selecciona tu equipo en *Signing & Capabilities* y, si hace falta, cambia el identificador `com.example.generala` por uno propio.

Desde la terminal:

```sh
xcodebuild -project Generala.xcodeproj -scheme Generala \
  -destination 'platform=iOS Simulator,name=iPhone 16' build
```

## Pruebas

Las reglas, la puntuación y la persistencia están en el paquete local `GeneralaKit`, que se prueba con XCTest.

- **En Xcode:** abre la carpeta `GeneralaKit` (o `Package.swift`) y pulsa **Test** (⌘U).
- **Desde la terminal en macOS:**
  ```sh
  cd GeneralaKit && swift test
  ```
- **En Linux:** con un toolchain de Swift 5.9 o posterior, ejecuta `cd GeneralaKit && swift test`. El paquete solo usa `Foundation`.

Las pruebas cubren los valores de cada casilla (1 a 5 dados, armada o servida), el tachado, la corrección y el borrado, la Generala servida, la Doble Generala, el empate, la clasificación y la restauración de una partida guardada, incluidos los archivos dañados o de otra versión.

### Empezar sin partida guardada

En las compilaciones Debug, el esquema incluye la variable de entorno `GENERALA_BORRAR_PARTIDA=1`, desactivada. Si la activas en *Edit Scheme › Run › Arguments*, la app borra la partida guardada al arrancar.

## Compilar y probar sin Mac (GitHub Actions + Appetize.io)

El workflow `.github/workflows/ios.yml` se ejecuta en un Mac de GitHub (`macos-15`, Xcode 16) con cada `push`. También se puede lanzar a mano desde la pestaña **Actions**. El workflow:

1. Compila la app para el simulador, sin firma, y la publica como artefacto **Generala-simulador**.
2. Ejecuta las pruebas de `GeneralaKit` con `swift test`.

Para jugar desde el navegador, descarga ese artefacto y descomprímelo una vez: dentro aparece `Generala-appetize.zip`. Sube ese archivo, sin descomprimirlo, a [appetize.io](https://appetize.io) eligiendo la plataforma iOS.

## Versión web instalable (gratis)

En `web/` hay una versión web de la app (PWA) con la misma planilla, reglas, bienvenida y bandera. Es la forma gratuita de compartirla: se instala desde Safari, funciona sin conexión y no caduca.

**Publicarla (una sola vez):**
1. El repositorio debe ser **público** (GitHub Pages gratis no publica repositorios privados): *Settings › General › Change visibility*.
2. *Settings › Pages › Build and deployment › Source*: **GitHub Actions**.
3. Haz `git push` (o lanza **Actions › Web › Run workflow**). El workflow `pages.yml` ejecuta las pruebas y publica `web/` en `https://TU_USUARIO.github.io/generala/`.

**Instalarla en un iPhone:** abre el enlace en **Safari**, toca **Compartir** › **Añadir a pantalla de inicio** › **Añadir**. Aparece el icono con la bandera; ábrela desde ahí (no desde Safari) para que se guarde la partida y funcione sin conexión.

**Probar en local:** `cd web && python3 -m http.server 8000` y abre `http://localhost:8000`. Pruebas de la lógica: `cd web && npm test` (Node 18 o posterior).

Al publicar cambios en la web, sube el número de `CACHE` en `web/sw.js` para que los iPhone descarguen la versión nueva (se aplica al volver a abrir la app).

## Instalar en un iPhone desde Windows (Sideloadly)

El workflow también publica el artefacto **Generala-iphone**, que contiene `Generala.ipa`: la app compilada para iPhone, sin firmar. Para instalarla, Sideloadly la firma con tu Apple ID gratuito:

1. Instala **iTunes** (versión web de apple.com, no la de Microsoft Store) y **Sideloadly** (sideloadly.io).
2. Conecta el iPhone por cable y acepta «Confiar en este ordenador».
3. Abre Sideloadly, arrastra `Generala.ipa`, escribe tu Apple ID y pulsa **Start**.
4. En el iPhone: *Ajustes › General › VPN y gestión de dispositivos* › tu Apple ID › **Confiar**.
5. En iOS 16 o posterior, activa *Ajustes › Privacidad y seguridad › Modo de desarrollador* y reinicia.

Con un Apple ID gratuito, la firma caduca a los 7 días: vuelve a pasar el `.ipa` por Sideloadly para renovarla (la partida guardada se conserva). Con una cuenta de Apple Developer de pago dura un año, y se podría distribuir con TestFlight.

## Distribuir con TestFlight

El workflow `.github/workflows/testflight.yml` (se lanza a mano en **Actions › TestFlight › Run workflow**) compila la app en Release, la firma y la sube a App Store Connect. Necesita una cuenta de Apple Developer de pago y siete secretos en *GitHub › Settings › Secrets and variables › Actions*:

| Secreto | Contenido |
|---|---|
| `BUILD_CERTIFICATE_BASE64` | Certificado «Apple Distribution» (.p12) en base64 |
| `P12_PASSWORD` | Contraseña del .p12 |
| `BUILD_PROVISION_PROFILE_BASE64` | Perfil «App Store Connect» (.mobileprovision) en base64 |
| `KEYCHAIN_PASSWORD` | Cualquier contraseña inventada (llavero temporal de CI) |
| `APPSTORE_KEY_ID` | ID de la clave de la API de App Store Connect |
| `APPSTORE_ISSUER_ID` | Issuer ID de la API de App Store Connect |
| `APPSTORE_API_PRIVATE_KEY` | Contenido completo del archivo `AuthKey_XXXX.p8` |

El equipo, el identificador de la app y el perfil se leen del propio perfil; `ci/configurar_firma.py` los aplica solo en CI, así que el proyecto del repositorio sigue con firma automática. El número de compilación es 100 + el número de ejecución del workflow. `ci/certificado.sh` crea la solicitud y el .p12 desde Linux/WSL, sin Mac, y los guarda en `~/generala-firma` (fuera del repositorio).

## Estructura

```
Generala.xcodeproj/          Proyecto y esquema compartido «Generala»
Generala/                    App SwiftUI (vistas finas)
  GeneralaApp.swift
  GameController.swift       Estado observable; guarda tras cada cambio de casilla
  Views/                     Bienvenida, inicio, alta, planilla, reglas y pantalla final
  Assets.xcassets            Icono y color de acento (modo claro y oscuro)
GeneralaKit/                 Paquete Swift con la lógica, sin dependencias de UI
  Sources/GeneralaKit/
    ScoreCategory.swift      Las 11 categorías
    ScoreSheet.swift         Planilla y descripciones («3 dados de 4 · 12 puntos»)
    Scoring.swift            Valores válidos de cada casilla y textos
    Game.swift               Planilla, correcciones, fin de partida y clasificación
    GameRepository.swift     Guardado JSON local y validación al restaurar
  Tests/GeneralaKitTests/
openspec/                    Especificación (OpenSpec): propuesta, diseño, specs y tareas
```

La partida se guarda en `Application Support/Generala/partida.json` tras cada anotación, corrección o borrado. Al reabrir la app, «Continuar partida» restaura la tabla completa.

## Especificación

El cambio de OpenSpec `generala-ios` está en `openspec/changes/generala-ios/`. Contiene la propuesta, el diseño, las especificaciones y las tareas. Se puede validar con:

```sh
openspec validate generala-ios --strict
```

Queda pendiente la tarea 6.3: compilar en GitHub Actions y revisar la interfaz en Appetize.io. Cuando esté hecha, archiva el cambio con `openspec archive generala-ios`, que pasa las especificaciones a `openspec/specs/`.

## Verificación pendiente

El proyecto se escribe desde Linux (WSL), sin macOS. Las pruebas de `GeneralaKit` se ejecutan con Swift 6.0.3 y la comprobación de tipos de `GameController.swift` contra el paquete; las vistas SwiftUI se compilan en GitHub Actions. Falta revisar a mano en Appetize.io o en un simulador: la bienvenida, los desplegables de cada casilla, corregir y borrar, el final de partida (por puntos, empate y Generala servida), el modo claro y oscuro, los tamaños de texto accesibles y VoiceOver.
