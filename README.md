# RubyTune — iOS

> App de streaming de música para iOS. Actualmente: pantalla de login.

---

## ¿Qué es esto?

RubyTune es una app iOS de streaming musical construida con SwiftUI. En esta iteración inicial se implementa únicamente la **pantalla de login**, que sirve como la base arquitectónica sobre la que se construirán todas las pantallas futuras (player, catálogo, búsqueda, perfil).

El objetivo no es solo que "funcione" — es que sea un ejemplo sólido de Clean Architecture + Atomic Design en iOS, con código que se pueda extender por meses sin deuda técnica.

---

## Arquitectura

### Diagrama de capas

```
┌─────────────────────────────────────────────┐
│              Presentation Layer              │
│   SwiftUI Views · ViewModels · Design System │
└────────────────────┬────────────────────────┘
                     │ depende de ↓
┌────────────────────▼────────────────────────┐
│               Domain Layer                  │
│   Entities · Use Cases · Repository Protocol│
└────────────────────┬────────────────────────┘
                     │ implementado por ↓
┌────────────────────▼────────────────────────┐
│                Data Layer                   │
│       DTOs · Mock/Real Repositories         │
└─────────────────────────────────────────────┘
                     │ cableado por ↓
┌─────────────────────────────────────────────┐
│               DI Layer                      │
│           DependencyContainer               │
└─────────────────────────────────────────────┘
```

### ¿Qué tiene cada capa y por qué?

#### Domain (`Core/Domain/`)
El corazón de la app. **Sin dependencias de frameworks externos** — solo Foundation.

- **Entities** (`User`, `Session`): los datos que le importan al negocio
- **Errors** (`AuthError`): todos los errores posibles de autenticación, con mensajes en español
- **Repository Protocol** (`AuthRepository`): el contrato que define QUÉ se puede hacer, sin decir CÓMO
- **Use Cases** (`LoginWithGoogleUseCase`, etc.): cada operación de negocio en una sola clase. Hoy son passthroughs, mañana pueden tener validaciones, analytics, logging — sin tocar la UI

> La regla es simple: el dominio NO conoce SwiftUI. Nunca.

#### Data (`Core/Data/`)
Implementaciones concretas del contrato de dominio.

- **DTOs** (`AuthDTOs`): estructuras `Codable` que mapean 1:1 con el JSON del backend. Tienen método `toDomain()` para convertirse en entidades
- **Mocks** (`MockAuthRepository`): implementación falsa con delays simulados. Usada en development, Previews y tests unitarios

> Cuando el backend real esté listo, creás `RubyMusicAuthRepository` y lo enchufás en `DependencyContainer`. El resto de la app no se entera.

#### DI (`Core/DI/`)
- **DependencyContainer**: un struct simple que cablea implementaciones concretas con abstracciones. Tiene `DependencyContainer.live` (para la app real) y `DependencyContainer.preview` (para Previews y tests)

#### Presentation (`Presentation/`)
Todo lo visual. Se divide en dos partes: **Design System** y **Features**.

---

### Atomic Design para UI

```
Tokens → Atoms → Molecules → Organisms → Views
```

| Nivel | ¿Qué es? | Ejemplos en RubyTune |
|-------|----------|----------------------|
| **Tokens** | Constantes de diseño (colores, tipografía, espaciado, radios) | `AppColors`, `AppTypography`, `AppSpacing`, `AppRadius` |
| **Atoms** | El elemento más pequeño e indivisible | `PrimaryActionButton`, `SecondaryActionButton`, `AppLogo` |
| **Molecules** | Composición de 2+ átomos con un propósito claro | `SocialLoginButton`, `AuthFooterLinks` |
| **Organisms** | Sección completa de UI compuesta de moléculas | `LoginActionsBlock` |
| **Views** | Pantallas completas | `LoginView` |

> Si alguna vez tenés ganas de cambiar el color primario de todos los botones, cambiás **una línea** en `AppColors`. Eso es la arquitectura haciéndole el trabajo.

---

### Container / Presentational

Cada pantalla tiene DOS componentes:

| Componente | Archivo | Responsabilidad |
|------------|---------|-----------------|
| **Container** | `LoginContainer.swift` | Posee el ViewModel, maneja side effects (alerts, navegación), cablea callbacks |
| **Presentational** | `LoginView.swift` | Solo renderiza UI. Recibe props, dispara callbacks. Sin lógica. |

```swift
// LoginContainer → LoginView: datos y callbacks fluyen hacia abajo
LoginView(
    isLoading: viewModel.isLoading,
    onGoogleTap: { Task { await viewModel.signInWithGoogle() } },
    ...
)
```

`LoginView` no sabe que `LoginViewModel` existe. Podés renderizarla con cualquier dato en los Previews.

---

## Cómo abrirlo en Xcode

### Paso 1 — Crear el proyecto Xcode

1. Abrí Xcode 16+ en macOS
2. **File → New → Project...**
3. Seleccioná **iOS → App**
4. Configuración:
   - **Product Name**: `RubyTune`
   - **Team**: tu Apple Developer Team (o ninguno para simulador)
   - **Organization Identifier**: `com.tuorganizacion` (el que quieras)
   - **Interface**: `SwiftUI`
   - **Language**: `Swift`
   - **Use Core Data**: ❌
   - **Include Tests**: ✅ (necesario para los tests)
5. Guardalo en la carpeta padre de este proyecto (no dentro de `RubyTune/`)

### Paso 2 — Agregar los archivos Swift

1. En Xcode, hacé click derecho sobre el grupo `RubyTune` en el Project Navigator
2. Seleccioná **Add Files to "RubyTune"...**
3. Navegá hasta la carpeta `RubyTune/` de este repositorio
4. Seleccioná **todas las subcarpetas** (`App`, `Core`, `Presentation`, `Resources`)
5. Asegurate de marcar:
   - ✅ **Copy items if needed** (solo si los archivos están en otro disco)
   - ✅ **Create groups** (no "Create folder references")
   - ✅ Target membership: `RubyTune`

### Paso 3 — Agregar los Tests

1. En el Project Navigator, expandí el grupo `RubyTuneTests`
2. Seguí el mismo proceso de "Add Files..." para los archivos dentro de `Tests/RubyTuneTests/`
3. Asegurate que el target membership sea `RubyTuneTests` (no `RubyTune`)

### Paso 4 — Configurar el proyecto

En **Xcode → Project Settings (click en el ícono azul del proyecto)**:

**Target: RubyTune → General:**
- **Deployment Target**: `iOS 17.0`
- **Device Orientation**: Portrait (mínimo — agregar los demás si se desea)

**Target: RubyTune → Build Settings:**
- **Swift Language Version**: `Swift 5`

**Target: RubyTune → Info:**
- Si Xcode genera un `Info.plist` automático (Xcode 13+), no necesitás hacer nada extra
- Si te pide un `Info.plist` manual, agregá al menos:
  ```xml
  <key>UILaunchScreen</key>
  <dict/>
  ```

### Paso 5 — Eliminar el archivo generado por Xcode

Xcode genera `ContentView.swift` y modifica `[ProjectName]App.swift` automáticamente. Eliminá:
- `ContentView.swift` (ya tenemos `LoginContainer` como root view)
- El `App.swift` generado por Xcode (ya tenemos `RubyTuneApp.swift`)

---

## Cómo correr la app

1. Seleccioná un simulador **iOS 17+** en el selector de dispositivos (arriba a la izquierda en Xcode)
   - Recomendado: **iPhone 16** o **iPhone SE (3rd generation)** para probar ambos extremos de tamaño
2. Presioná **⌘R** o el botón ▶️
3. Deberías ver la pantalla de login con el gradiente oscuro, el logo (SF Symbol como placeholder), y los dos botones

> Los botones de Google y Email usan `MockAuthRepository` con delays simulados de 1-1.5 segundos. El botón de Google va a mostrar un spinner y luego "completar" (sin navegar a ningún lado por ahora).

---

## Mocks y cómo reemplazarlos

Todos los archivos con implementaciones mock están marcados con:

```swift
// TODO: Reemplazar con implementación real contra microservicios RubyMusic
```

| Archivo | Qué hace el mock | Cómo reemplazarlo |
|---------|------------------|--------------------|
| `Core/Data/Mocks/MockAuthRepository.swift` | Simula sign-in, OTP request y OTP verify con delays | Crear `RubyMusicAuthRepository` que implemente `AuthRepository` usando `URLSession` o un cliente HTTP |
| `Core/DI/DependencyContainer.swift` | Cablea `MockAuthRepository` como implementación | Cambiar `MockAuthRepository()` por `RubyMusicAuthRepository(baseURL: ...)` en `DependencyContainer.live` |
| `Core/Data/DTOs/AuthDTOs.swift` | Scaffolding de DTOs sin uso real | Conectar con el decoder JSON real cuando el backend esté disponible |

---

## Accesibilidad

Se implementaron las siguientes prácticas de accesibilidad:

### VoiceOver
- Todos los botones tienen `.accessibilityLabel` (qué es) y `.accessibilityHint` (qué pasa al tocarlo) en español
- El separador `|` entre los footer links está marcado `.accessibilityHidden(true)` — es decorativo
- El logo tiene label "Logo de RubyTune"
- El título "RubyTune" tiene trait `.isHeader` para que VoiceOver lo anuncie como encabezado

### Dynamic Type
- Las fuentes usan `.system(size:weight:)` que respeta las preferencias del usuario
- Los espaciados están en `AppSpacing` con valores `CGFloat` que pueden migrarse a `@ScaledMetric` si se necesita más granularidad

### Contraste
- Texto blanco sobre fondo oscuro → relación de contraste ≥ 7:1 (nivel AAA)
- El texto secundario (80% opacidad) sobre fondo muy oscuro → ≥ 4.5:1 (nivel AA)
- Botón de Google: texto oscuro sobre blanco → 18:1 (AAA)

---

## Próximos pasos

### Corto plazo
- [ ] Agregar assets reales (`loginBackground`, `rubyTuneLogo`) en `Assets.xcassets`
- [ ] Implementar `EmailInputView` para el flujo de OTP por email
- [ ] Implementar `OTPVerificationView` para el ingreso del código de 6 dígitos
- [ ] Conectar `signInWithGoogle()` con el SDK real de Google Sign-In (`GoogleSignIn-iOS`)

### Mediano plazo
- [ ] Crear `RubyMusicAuthRepository` real contra los microservicios del backend
- [ ] Implementar `HomeView` como destino post-login
- [ ] Agregar `NavigationStack` con rutas tipadas para el flujo de auth completo
- [ ] Keychain storage para el `Session` (persistir login entre reinicios)

### Infraestructura
- [ ] Agregar SwiftLint para enforcar el style guide
- [ ] Configurar CI/CD con GitHub Actions + Fastlane para builds automáticos
- [ ] Agregar coverage de tests con XCTest y reportes en CI

---

## Estructura de carpetas

```
RubyTune/
├── App/                         # Entry point
├── Core/
│   ├── Domain/                  # Entidades, UseCases, Protocol del repo
│   ├── Data/                    # DTOs, implementaciones concretas
│   └── DI/                      # Dependency injection
├── Presentation/
│   ├── DesignSystem/
│   │   ├── Tokens/              # Colores, tipografía, espaciado, radios
│   │   ├── Atoms/               # Componentes indivisibles
│   │   ├── Molecules/           # Composiciones de átomos
│   │   ├── Organisms/           # Secciones completas de UI
│   │   └── Modifiers/           # ViewModifiers reutilizables
│   └── Features/
│       └── Authentication/
│           └── Login/           # Container + View + ViewModel
├── Resources/
│   └── Assets/                  # Instrucciones para los image assets
└── Tests/
    └── RubyTuneTests/           # Tests unitarios (XCTest)
```

---

*Construido con SwiftUI, `@Observable`, async/await. Sin dependencias externas. iOS 17+.*
