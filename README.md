# Supabase Flutter User Management App

Una aplicación completa de gestión de usuarios construida con Flutter y Supabase, con autenticación dual, gestión de perfiles y almacenamiento de fotos.

## ✨ Características

- **🔐 Autenticación Dual**
  - Magic Link (enlace mágico por email)
  - Email + Contraseña (con auto-registro)
- **👤 Gestión de Perfiles** - Actualización de username, website y foto de perfil
- **📸 Almacenamiento de Fotos** - Subida de imágenes usando Supabase Storage
- **🔒 Row Level Security** - Seguridad a nivel de base de datos
- **🌐 Multiplataforma** - Web, Android e iOS

## 🚀 Inicio Rápido

### Prerrequisitos

1. **Flutter SDK** - [flutter.dev](https://flutter.dev)
2. **Cuenta en Supabase** - [supabase.com](https://supabase.com)
3. **Editor de código** - VS Code o Android Studio

### Configuración

#### 1. Configurar Supabase

1. Ve a [supabase.com/dashboard](https://supabase.com/dashboard)
2. Crea un nuevo proyecto o usa uno existente
3. Ve a **SQL Editor** y ejecuta el script `database_setup.sql`
4. Ve a **Storage** y crea un bucket llamado `avatars` (marcado como público)

#### 2. Configurar Credenciales

Las credenciales ya están configuradas en `lib/main.dart`:
```dart
await Supabase.initialize(
  url: 'https://gfdbmutdcdanzfovvoal.supabase.co',
  anonKey: 'eyJhbGc...',
);
```

Si necesitas cambiarlas, obtenlas en: **Settings → API** en tu Dashboard de Supabase.

#### 3. Instalar Dependencias

```bash
flutter pub get
```

#### 4. Ejecutar la App

```bash
flutter run
```

## 📖 Uso

### Método 1: Email + Contraseña (Recomendado para desarrollo)

1. Abre la app
2. Cambia al modo **"Email + Contraseña"**
3. Ingresa un email y contraseña (mínimo 6 caracteres)
4. La app creará la cuenta automáticamente si no existe
5. Serás redirigido a tu perfil

### Método 2: Magic Link

1. Mantén el modo **"Magic Link"**
2. Ingresa tu email
3. Revisa tu correo (y carpeta SPAM)
4. Haz clic en el enlace desde el mismo dispositivo
5. La app se abrirá automáticamente

### Gestión de Perfil

- **Editar información**: Actualiza tu username y website
- **Subir foto**: Presiona "Upload" y selecciona una imagen
- **Cerrar sesión**: Presiona "Sign Out"

## 🗂️ Estructura del Proyecto

```
lib/
├── main.dart              # Punto de entrada, inicialización de Supabase
├── components/
│   └── avatar.dart        # Widget para subir/mostrar foto de perfil
└── pages/
    ├── login_page.dart    # Pantalla de autenticación (dual)
    └── account_page.dart  # Gestión de perfil de usuario

database_setup.sql         # Script SQL para crear tablas y políticas
ARCHITECTURE.md            # Documentación detallada de la arquitectura
QUICKSTART.md             # Guía de inicio rápido original
```

## 🔧 Configuración de Deep Links (Para Magic Links)

### Android

Ya está configurado en `android/app/src/main/AndroidManifest.xml`

### iOS

Ya está configurado en `ios/Runner/Info.plist`

### Supabase

Agrega en **Authentication → URL Configuration → Redirect URLs**:
```
io.supabase.flutterquickstart://login-callback/
```

## 🛠️ Tecnologías

- **Flutter** - Framework UI multiplataforma
- **Supabase** - Backend as a Service
  - **Auth** - Autenticación de usuarios
  - **Database** - PostgreSQL con Row Level Security
  - **Storage** - Almacenamiento de archivos
- **Dart** - Lenguaje de programación

## 📝 Base de Datos

### Tabla `profiles`

| Campo | Tipo | Descripción |
|-------|------|-------------|
| id | UUID | ID del usuario (FK a auth.users) |
| username | TEXT | Nombre de usuario |
| website | TEXT | Sitio web del usuario |
| avatar_url | TEXT | URL de la foto de perfil |
| created_at | TIMESTAMP | Fecha de creación |
| updated_at | TIMESTAMP | Última actualización |

### Políticas RLS

- Los usuarios solo pueden ver/editar su propio perfil
- Las políticas se aplican automáticamente a nivel de base de datos

## 🐛 Solución de Problemas

### "Invalid login credentials"
La contraseña debe tener mínimo 6 caracteres.

### Magic link no abre la app
- Verifica que la Redirect URL esté configurada en Supabase
- Prueba en Android/iOS (no funciona en Web)
- Abre el enlace desde el mismo dispositivo donde está la app

### No se pueden subir imágenes
- Verifica que el bucket `avatars` exista
- Asegúrate de que esté marcado como público
- Revisa las políticas de storage en Supabase

### Errores de compilación
```bash
flutter clean
flutter pub get
flutter run
```

## 📚 Documentación Adicional

- [Arquitectura Completa](ARCHITECTURE.md) - Explicación detallada del código
- [Quickstart Original](QUICKSTART.md) - Guía de inicio rápido
- [Supabase Docs](https://supabase.com/docs) - Documentación oficial
- [Flutter Docs](https://flutter.dev/docs) - Documentación de Flutter

## 🤝 Contribuir

Este es un proyecto de práctica. Siéntete libre de hacer fork y experimentar.

## 📄 Licencia

MIT License - Libre para usar y modificar.

---

**Proyecto:** practice-011  
**Owner:** Dark14411  
**Fecha:** Noviembre 2025
