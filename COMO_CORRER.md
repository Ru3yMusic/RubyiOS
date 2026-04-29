# Cómo correr RubyTune

Este archivo es una guía rápida para abrir y ejecutar el proyecto en Xcode.

## Requisitos

- macOS con **Xcode 16 o superior** instalado
- iOS 17 SDK (viene con Xcode 16)

> ⚠️ **No se puede correr una app de iOS sin Xcode en macOS.** Si estás en Windows o Linux, no hay forma soportada de ejecutar esto.

## Pasos

1. **Abrí el proyecto**: hacé doble click en `RubyTune.xcodeproj` (en la raíz de esta carpeta).
   Xcode lo abrirá automáticamente y va a indexar todos los archivos por unos segundos.

2. **Elegí un simulador**: arriba a la izquierda en la barra de Xcode, al lado del nombre del esquema *RubyTune*, hay un selector de dispositivo. Elegí cualquier **iPhone 15** / **iPhone 16** (o el que tengas disponible) con iOS 17+.

3. **Corré la app**: presioná `⌘ + R` (o el botón ▶️). La primera compilación tarda algo más; las siguientes son rápidas.

   Vas a ver la pantalla de bienvenida con el slider de fondos. Como el catálogo de assets viene vacío, el slider muestra un fondo negro: es esperado y la app está programada para no romperse cuando faltan imágenes (ver `BackgroundSlider.swift`, `AppLogo.swift`).

4. **Correr los tests** (opcional): `⌘ + U` ejecuta el target `RubyTuneTests` con sus dos archivos.

## Lo que ya está armado por vos

- `RubyTune.xcodeproj` con dos targets: `RubyTune` (la app) y `RubyTuneTests` (los unit tests).
- Bundle ID `com.rubymusic.rubytune`, deployment target **iOS 17.0**, Swift 5, soporta iPhone y iPad en orientación retrato (iPhone) o todas (iPad).
- `Assets.xcassets` con `AppIcon` y `AccentColor` placeholder. Podés agregar `rubyTuneLogo`, `loginBackground`, `authBackground1..3`, `playlistVinyl` cuando tengas los PNGs (el código ya los detecta automáticamente).
- Esquema compartido `RubyTune.xcscheme` para que `⌘R` funcione apenas abrís el proyecto.
- El proyecto usa **PBXFileSystemSynchronizedRootGroup** (Xcode 16+): cualquier archivo `.swift` que pongas dentro de `App/`, `Core/` o `Presentation/` queda incluido automáticamente — no hay que tocar el `project.pbxproj` para agregar archivos.

## Si algo falla

- **"No such module 'RubyTune'"** en los tests: limpiá build (`⌘ + Shift + K`) y volvé a correr.
- **Mensaje de firma de código**: en *Signing & Capabilities* del target `RubyTune`, dejá *Automatically manage signing* activado y elegí tu Team de Apple Developer (gratis) o ninguno si solo vas a usar el simulador.
- **Xcode te pide actualizar el formato del proyecto**: aceptá; el formato `objectVersion = 77` es el que usa Xcode 16+.

---

*La lógica de la app no fue modificada. Lo único que se agregó respecto al repo original es el `RubyTune.xcodeproj`, el `Assets.xcassets` placeholder y este archivo.*
