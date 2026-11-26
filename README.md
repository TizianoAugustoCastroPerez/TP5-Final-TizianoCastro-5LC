# Tizi's GameStore

Aplicación Flutter de gestión de una colección de videojuegos con Firebase
Authentication, Cloud Firestore, Riverpod y Material 3.

## Dependencias

El proyecto usa estas dependencias en `pubspec.yaml`:

```yaml
dependencies:
  cloud_firestore: ^6.1.0
  firebase_auth: ^6.1.2
  firebase_core: ^4.3.0
  flutter_riverpod: ^3.0.3
  go_router: ^16.2.4
```

## Configuración de Firebase

Antes de ejecutar la app:

1. Registrar las aplicaciones Android y Web en el proyecto Firebase.
2. Generar `lib/firebase_options.dart` con FlutterFire CLI:

   ```powershell
   flutterfire configure --project=tp5-final-castro-5lc --platforms=web,android
   ```

3. Habilitar Email/Password en Authentication y crear la base de datos de
   Cloud Firestore.
4. Publicar las reglas de `firestore.rules` desde Firebase Console o Firebase
   CLI.
5. Ejecutar `flutter pub get` y luego `flutter run -d chrome`.

La app inicializa Firebase con `DefaultFirebaseOptions.currentPlatform`.
Firebase Auth y Firestore están configurados para Android y Web; para abrir la
app en Chrome en Windows, usar `flutter run -d chrome`.

### Seguridad de Firebase

`firebase_options.dart` y `google-services.json` contienen configuración de
cliente de Firebase, no credenciales de una cuenta de servicio. Sus valores
son visibles en una aplicación cliente y en este repositorio público. La
seguridad de los datos depende de las reglas de Firestore publicadas en
`firestore.rules`; no subas claves privadas, archivos de cuentas de servicio ni
secretos de administración al repositorio.

## Modelo de Firestore

La colección `videojuegos` contiene documentos con `id` (igual al ID del
documento), `titulo`, `descripcion`, `imagenUrl`, `genero` y `plataforma`.
