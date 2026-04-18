# Assets — RubyTune

Esta carpeta documenta los assets visuales que deben ser agregados a `Assets.xcassets` en Xcode antes de que la app muestre las imágenes reales. Hasta que estén presentes, la app usa los fallbacks definidos en el código.

---

## Assets requeridos

### 1. `rubyTuneLogo`

| Variante | Tamaño sugerido | Uso |
|----------|-----------------|-----|
| `rubyTuneLogo@1x.png` | 80 × 80 px | Pantallas no-retina (iPhone 3G y anteriores — poco común) |
| `rubyTuneLogo@2x.png` | 160 × 160 px | iPhones Retina estándar |
| `rubyTuneLogo@3x.png` | 240 × 240 px | iPhone Plus / Pro Max |

**Fallback actual**: SF Symbol `music.note.house.fill` con tint `AppColors.brandRed`  
**Referenciado en**: `Presentation/DesignSystem/Atoms/AppLogo.swift`

---

### 2. `loginBackground`

| Variante | Tamaño sugerido | Uso |
|----------|-----------------|-----|
| `loginBackground@1x.png` | 390 × 844 px | Base |
| `loginBackground@2x.png` | 780 × 1688 px | Retina |
| `loginBackground@3x.png` | 1170 × 2532 px | Super Retina (Pro Max) |

**Descripción**: Imagen de fondo para la pantalla de login. Idealmente una foto de una persona con auriculares en un ambiente oscuro, con tonos rojos/granates para alinearse con la paleta de RubyTune.  
**Fallback actual**: `LinearGradient` de `Color.black.opacity(0.9)` a `Color(red: 0.2, green: 0.05, blue: 0.1)`  
**Referenciado en**: `Presentation/Features/Authentication/Login/LoginView.swift`

---

## Cómo agregar los assets en Xcode

1. Abrí el proyecto en Xcode
2. En el Project Navigator, navegá a `RubyTune/Resources/`
3. Abrí `Assets.xcassets` (si no existe, crealo: **File → New → Asset Catalog**)
4. Para cada asset:
   - Hacé click derecho en el panel izquierdo → **New Image Set**
   - Nombralo exactamente como se indica arriba (sin `@1x`, `@2x`, etc. — Xcode los resuelve automáticamente)
   - Arrastrá los archivos PNG a los slots `1x`, `2x`, `3x`
5. **Compilá** — la app ya detecta los assets por nombre y los usa automáticamente

---

## Notas importantes

- Los nombres son **case-sensitive**: `rubyTuneLogo` ≠ `RubyTuneLogo`
- El código usa `UIImage(named: "rubyTuneLogo") != nil` para detectar si el asset existe, evitando crashes si falta
- Si cambiás el nombre del asset, actualizá también las referencias en `AppLogo.swift` y `LoginView.swift`
