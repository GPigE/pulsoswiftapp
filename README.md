# Pulso

**Integrante:** _NOMBRE_DEL_ALUMNO_

Pulso es una app de running para iOS. Permite crear una cuenta, iniciar sesión, recuperar la contraseña, registrar carreras (distancia, duración y fecha), consultar el historial con filtros, ver el detalle y las métricas de cada carrera (ritmo y velocidad media) y administrar el perfil. Los datos se guardan en Firebase y la app muestra publicidad de prueba de Google AdMob.

## Requisitos

| | |
|---|---|
| Xcode | 16.2 o superior (compilado y probado en Xcode 16 y Xcode 26) |
| iOS mínimo | 17.0 |
| Lenguaje / UI | Swift 5 + SwiftUI (UIKit solo como puente para el banner de AdMob) |
| Dispositivo | Simulador de iPhone con conexión a Internet |

## Abrir y ejecutar

1. Descomprimir el ZIP y abrir `Pulso.xcodeproj`.
2. Esperar a que Xcode descargue los paquetes de Swift (aparece en la barra de estado). Si no empieza, usar **File › Packages › Resolve Package Versions**.
3. Seleccionar el esquema **Pulso** y un simulador de iPhone.
4. Ejecutar con **⌘R**.

No se necesita cuenta de desarrollador para ejecutar en el simulador.

## Cuenta de prueba

- Correo: `prueba.pulso@example.com`
- Contraseña: `Pulso2026`

También se puede crear una cuenta nueva desde **Crear cuenta**.

## Dependencias (Swift Package Manager)

Las versiones exactas están fijadas en `Pulso.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`.

- **Firebase iOS SDK 12.x**: `FirebaseAuth` y `FirebaseFirestore`.
- **Google Mobile Ads SDK 12.x**: `GoogleMobileAds`.

## Servicios externos

- **Firebase Authentication** (correo y contraseña): registro, inicio de sesión, sesión persistente, cierre de sesión y recuperación de contraseña. La configuración del proyecto está en `Pulso/Resources/GoogleService-Info.plist`.
- **Cloud Firestore**: perfil en `users/{uid}` (`uid`, `name`, `email`, `createdAt`) y carreras en `users/{uid}/activities`. Las reglas de seguridad están en `firestore.rules`: cada usuario solo puede leer y escribir sus propios documentos.
- Las contraseñas solo las maneja Firebase Authentication; no se guardan en Firestore ni en el dispositivo.
- **Google AdMob**: se usan el App ID y el bloque de anuncios **de prueba** oficiales de Google (`GADApplicationIdentifier` en `Info.plist`, bloque `ca-app-pub-3940256099942544/2934735716`). El SDK se inicializa una vez al arrancar la app.

## Pantallas y funcionalidades

| Pantalla | Funcionalidad |
|---|---|
| Splash | Animación de inicio; restaura la sesión si ya hay un usuario autenticado. |
| Inicio de sesión | Validación de campos, errores legibles, acceso a registro y recuperación. |
| Registro | Nombre, correo, contraseña y confirmación con validaciones; crea el usuario y su perfil en Firestore. |
| Recuperar contraseña | Envía el correo de restablecimiento con un mensaje neutral. |
| Inicio (Dashboard) | Saludo con el nombre real, resumen de los últimos 7 días, totales, accesos rápidos y carreras recientes. |
| Mis actividades | Historial en tiempo real con filtros (Todas / 7 días / 30 días), registro y eliminación de carreras. |
| Registrar carrera | Formulario con título, fecha, distancia y duración; calcula el ritmo estimado. |
| Detalle de actividad | Distancia, duración, ritmo, velocidad media y eliminación. |
| Perfil | Datos del usuario, estadísticas, edición del nombre, cambio de contraseña y cierre de sesión. |

## Pantallas con anuncios (banner de prueba)

El banner aparece fijo en la parte inferior, sobre la barra de pestañas, sin tapar contenido ni botones.

1. **Inicio**: pestaña *Inicio* después de iniciar sesión.
2. **Mis actividades**: pestaña *Actividades*.
3. **Detalle de actividad**: pestaña *Actividades* › tocar cualquier carrera (o una carrera en *Recientes* del Inicio).
4. **Perfil**: pestaña *Perfil*.

## Estructura del código

```
Pulso/
  App/          Punto de entrada, raíz de navegación y pestañas
  Ads/          Banner de AdMob (UIViewRepresentable) y su contenedor
  Components/   Componentes reutilizables (campos, botones, tarjetas)
  Models/       AppUser, Activity y filtros
  Services/     AuthService (Firebase Auth + perfil) y ActivityStore (Firestore)
  Theme/        Colores e identidad visual
  Utils/        Validaciones y formatos
  Views/        Pantallas de autenticación y principales
  Resources/    Assets.xcassets y GoogleService-Info.plist
PulsoUITests/   Prueba de interfaz que recorre el flujo principal
```

`project.yml` es la definición del proyecto para XcodeGen; no es necesario para abrir o ejecutar `Pulso.xcodeproj`.
