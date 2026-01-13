# Frontend - Twitter Clone

Aplicación multiplataforma (iOS + Android) construida con Flutter.

## 📋 Características

- ✅ Autenticación segura (JWT)
- ✅ Login social (Google, Apple)
- ✅ Timeline personal
- ✅ Crear y editar posts
- ✅ Perfil de usuario
- ✅ Seguir/dejar de seguir usuarios
- ✅ Likes, replies, reposts
- ✅ Búsqueda de usuarios
- ✅ Notificaciones
- ✅ Tema claro/oscuro
- ✅ Almacenamiento local
- ✅ Soporte iOS y Android

## 🛠 Stack Tecnológico

- **Flutter** - Framework UI multiplataforma
- **Dart** - Lenguaje de programación
- **Riverpod** - State management
- **dio** - HTTP client
- **Hive** - Local storage
- **flutter_secure_storage** - Almacenamiento seguro
- **go_router** - Navegación
- **intl** - Internacionalización

## 🚀 Inicio Rápido

### Requisitos Previos

- Flutter 3.13+ ([Descargar](https://flutter.dev/docs/get-started/install))
- Dart 3.1+ (viene con Flutter)
- Android Studio o Xcode (según plataforma)
- Un dispositivo físico o emulador

### Instalación

1. **Clonar el proyecto** (si no lo has hecho)
```bash
cd frontend
```

2. **Obtener dependencias**
```bash
flutter pub get
```

3. **Configurar variables de entorno**
```bash
cp .env.example .env
# Editar .env con URLs del backend
```

Variables necesarias en `.env`:
```
API_BASE_URL=http://localhost:8000/api/v1
```

4. **Generar código (build_runner)**
```bash
flutter pub run build_runner build
```

5. **Ejecutar en emulador/dispositivo**

Para Android:
```bash
flutter run
```

Para iOS:
```bash
flutter run -d ios
```

Seleccionar dispositivo específico:
```bash
flutter devices
flutter run -d device_id
```

## 📁 Estructura del Proyecto

```
frontend/
├── lib/
│   ├── core/                 # Configuración central
│   │   ├── constants/        # Constantes de app
│   │   ├── services/         # Servicios (API, storage)
│   │   ├── models/           # Modelos de datos
│   │   └── utils/            # Funciones auxiliares
│   │
│   ├── features/             # Características principales
│   │   ├── auth/             # Autenticación
│   │   ├── home/             # Timeline principal
│   │   ├── posts/            # Detalle de posts
│   │   ├── profile/          # Perfil de usuario
│   │   ├── search/           # Búsqueda
│   │   ├── notifications/    # Notificaciones
│   │   └── explore/          # Exploración
│   │
│   ├── shared/               # Componentes compartidos
│   │   ├── themes/           # Temas (light/dark)
│   │   ├── widgets/          # Widgets reutilizables
│   │   ├── extensions/       # Extensiones de Dart
│   │   └── routes/           # Configuración de rutas
│   │
│   ├── l10n/                 # Localización (i18n)
│   └── main.dart             # Punto de entrada
│
├── test/                     # Tests
│   ├── unit/                 # Tests unitarios
│   ├── widget/               # Widget tests
│   └── integration/          # Tests E2E
│
├── pubspec.yaml              # Dependencias y configuración
├── pubspec.lock              # Lock de versiones
├── analysis_options.yaml     # Análisis estático
├── .env.example             # Ejemplo de variables
└── README.md                # Este archivo
```

## 🔌 Conectar Backend

Asegúrate de que:

1. **Backend está corriendo** en `http://localhost:8000`
2. **`.env` está configurado** correctamente:
   ```
   API_BASE_URL=http://localhost:8000/api/v1
   ```
3. **CORS está habilitado** en backend (Flask debería permitir localhost)

Para desarrollo remoto, reemplaza `localhost` con la IP del servidor.

## 📚 Estructura de Features

Cada feature sigue este patrón:

```
feature_name/
├── models/                  # Modelos específicos
├── providers/               # Riverpod providers
├── screens/                 # Pantallas (páginas)
├── widgets/                 # Widgets específicos
└── services/               # Servicios específicos (opcional)
```

### Ejemplo: Feature Auth

```
auth/
├── providers/
│   ├── auth_provider.dart      # Estado de autenticación
│   └── login_provider.dart     # Estado de login
├── screens/
│   ├── splash_screen.dart
│   ├── login_screen.dart
│   └── register_screen.dart
└── widgets/
    ├── auth_form.dart
    └── password_field.dart
```

## 🎨 Temas

Cambiar tema en la app:
```dart
final themeMode = ref.watch(themeModeProvider);
```

Temas disponibles:
- Light mode (claro)
- Dark mode (oscuro)
- Sistema (automático según configuración del dispositivo)

## 🌐 Internacionalización

Soportado por defecto:
- Español (es)
- Inglés (en)

Agregar nuevo idioma:
1. Copiar `app_en.arb` a `app_xx.arb`
2. Traducir strings
3. Flutter genera automáticamente

## 🔐 Almacenamiento de Tokens

Los tokens JWT se almacenan de forma segura:
- **Access Token**: flutter_secure_storage (1 hora)
- **Refresh Token**: flutter_secure_storage (7 días)

Al iniciar app:
1. Buscar token en secure storage
2. Si existe, verificar si expiró
3. Si expiró, intentar refresh
4. Si no hay token, mostrar login

## 📦 Dependencias Principales

```yaml
flutter:
  sdk: flutter

cupertino_icons: ^1.0.0
riverpod: ^2.4.0
dio: ^5.3.0
hive: ^2.2.0
flutter_secure_storage: ^9.0.0
go_router: ^11.1.0
intl: ^0.19.0
```

Ver `pubspec.yaml` para lista completa.

## 🧪 Testing

Ejecutar todos los tests:
```bash
flutter test
```

Tests específicos:
```bash
flutter test test/unit/models/user_model_test.dart
```

Con cobertura:
```bash
flutter test --coverage
```

## 🚀 Build para Producción

### Android

```bash
flutter build apk --release
```

APK disponible en: `build/app/outputs/apk/release/app-release.apk`

Para release en Google Play:
```bash
flutter build appbundle --release
```

### iOS

```bash
flutter build ios --release
```

Luego:
1. Abrir `ios/Runner.xcworkspace` en Xcode
2. Cambiar a esquema "Release"
3. Subir a App Store

## 📱 Pruebas en Dispositivo Real

### Android

1. Activar Developer Mode en dispositivo
2. Conectar via USB
3. Ejecutar:
```bash
flutter devices
flutter run -d device_id
```

### iOS

1. Configurar provisioning profiles en Xcode
2. Conectar dispositivo
3. Ejecutar:
```bash
flutter run -d ios
```

## 🔧 Variables de Entorno

Archivos `.env` disponibles:
```env
# Backend API
API_BASE_URL=http://localhost:8000/api/v1

# Features
ENABLE_NOTIFICATIONS=true
ENABLE_ANALYTICS=false
```

## 🐛 Troubleshooting

### Flutter no encuentra dispositivos
```bash
flutter doctor
flutter devices
```

### Problemas de dependencias
```bash
flutter clean
flutter pub get
flutter pub run build_runner clean
flutter pub run build_runner build
```

### Error al conectar a API
- Verificar que backend está corriendo
- Verificar URL en `.env`
- Chequear CORS en backend
- Ver logs de app (run con -v)

### Cache corrupto
```bash
flutter clean
rm pubspec.lock
flutter pub get
```

## 📖 Documentación Adicional

- [Arquitectura Completa](../docs/ARCHITECTURE.md)
- [Especificación de API](../docs/API.md)
- [Decisiones Técnicas](../docs/TECHNICAL_DECISIONS.md)
- [Diagramas](../docs/ARCHITECTURE_DIAGRAMS.md)
- [Plan de Desarrollo](../docs/DEVELOPMENT_PLAN.md)

## 💡 Convenciones de Código

### Dart Style Guide

- `PascalCase` para clases
- `camelCase` para variables y funciones
- `SCREAMING_SNAKE_CASE` para constantes
- Type hints explícitos
- Documentación en funciones públicas

Ejemplo:
```dart
class UserProfile {
  final String userId;
  final String userName;
  
  const UserProfile({
    required this.userId,
    required this.userName,
  });
  
  /// Obtiene el perfil del usuario de la API
  Future<void> fetchProfile() async {
    // Implementation
  }
}
```

## 📊 Performance

Optimizaciones aplicadas:
- Image caching (automatizado)
- ListView.builder (no List.generate)
- const constructors donde sea posible
- Lazy loading de timelines
- Minimal rebuilds con Riverpod

## 🎯 Próximas Fases

- [ ] Fase 1: Backend base
- [ ] Fase 2: Frontend base
- [ ] Fase 3: Interacciones (likes, replies)
- [ ] Fase 4: Features avanzados

## 📧 Contacto

Preguntas? Abre un issue en el repositorio.

---

**Ready to build! 🚀**
