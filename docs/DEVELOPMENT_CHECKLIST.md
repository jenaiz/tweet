# Checklist de Desarrollo - Twitter Clone

## 🎯 Estado Actual del Proyecto

**Última actualización**: 16 de Enero 2026

### ✅ Completado
- **Backend**: FastAPI completo con autenticación, posts, timeline, likes, follows, replies, reposts, notificaciones, búsqueda full-text, imágenes, moderación (block, mute, report) **con logs detallados**, OAuth2 social login (Google, Apple) ✅ FUNCIONANDO
- **Frontend**: Flutter con auth, timeline con tabs (For You/Following), crear posts, likes, perfiles, follows, replies, reposts, notificaciones, búsqueda avanzada, edición de perfil completa con imágenes, sistema de moderación **con logs detallados y menú corregido**, OAuth2 social login UI ✅ FUNCIONANDO
- **Settings & Navigation**: ✅ **Sprint 4.1b COMPLETADO** - Drawer lateral con navegación completa, Settings page jerárquica con categorías (Account, Privacy & Safety, Appearance, About), páginas de moderación mejoradas con badges 🚫🔇 y empty states, icono de drawer funcional en HomePage
- **Búsqueda**: Sistema completo con full-text search (PostgreSQL GIN indexes), trending hashtags/posts, tabs diferenciados, debounce ✅ FUNCIONANDO
- **Notificaciones**: Sistema completo con badge en tiempo real, navegación a contenido relacionado ✅ FUNCIONANDO
- **Hashtags & Menciones**: Parser backend + frontend con links funcionales ✅ FUNCIONANDO
- **Reposts**: Sistema completo de reposts estilo Twitter con posts embebidos ✅ FUNCIONANDO
- **Imágenes**: Sistema completo de upload en posts y replies (hasta 4 imágenes por post/reply) + avatares y banners en perfiles ✅ FUNCIONANDO
- **Edición de Perfil**: Upload de avatar/banner, edición de display_name, bio, location, website, precarga de datos, refresh automático ✅ FUNCIONANDO
- **Moderación**: Sistema completo de block/mute/report con timeline filtering, páginas de gestión mejoradas con badges, botones unblock/unmute, dialogs de confirmación ✅ FUNCIONANDO
- **Logs de Moderación**: 
  - Backend: Logs detallados en endpoints de block/unblock/mute/unmute/report con IDs de usuarios y resultados
  - Frontend: Logs detallados en ModerationService con URLs completas, payloads, respuestas y códigos de estado
  - Frontend: Logs en UserProfilePage en métodos _blockUser, _muteUser, _reportUser con userId, username y stacktraces de errores
- **Persistencia de Sesión**: ✅ **Sprint 4.2 COMPLETADO** - Auto-login con cache local usando Hive, verificación JWT, cache de timeline, modo offline con banner y retry button ✅ FUNCIONANDO
- **Testing**: 75.32% code coverage, 103/106 tests passing (97.2% success rate), 28 tests adicionales de moderación
- **Infraestructura**: 
  - PostgreSQL con índices optimizados ✅ FUNCIONANDO
  - Backend en localhost:8000 ✅ FUNCIONANDO (FastAPI + Uvicorn)
  - Frontend en Chrome ✅ FUNCIONANDO (Flutter Web)
  - Hive para cache local ✅ FUNCIONANDO
  - Flutter DevTools disponible para debugging
- **Datos de prueba**: 6 usuarios (demouser + alice, bob, carol, david, emma), posts limpios
- **OAuth2 Social Login**: ✅ **Sprint 2.2b COMPLETADO** - Login con Google y Apple implementado en frontend, integración con backend OAuth existente

### 🔧 Mejoras Recientes (16-Ene-2026)

#### Sprint 2.2b - OAuth2 Social Login UI ✅ COMPLETADO
- ✅ **Packages OAuth instalados**:
  - google_sign_in: ^6.2.2 (Google Sign-In)
  - sign_in_with_apple: ^6.1.4 (Apple Sign-In)
- ✅ **Servicios de autenticación social**:
  - GoogleAuthService: Maneja autenticación con Google, obtiene ID token
  - AppleAuthService: Maneja autenticación con Apple, obtiene ID token
- ✅ **AuthService extendido**:
  - socialLogin(): Envía token al backend, recibe JWT
  - getConnectedAccounts(): Lista cuentas sociales vinculadas
  - unlinkSocialAccount(): Desvincula cuenta social
- ✅ **AuthProvider con OAuth**:
  - loginWithGoogle(): Flujo completo de login con Google
  - loginWithApple(): Flujo completo de login con Apple (solo iOS/macOS/Web)
- ✅ **UI OAuth en LoginPage**:
  - Botón "Continue with Google" con diseño estándar
  - Botón "Continue with Apple" (solo en plataformas compatibles)
  - Loading states durante autenticación
  - Error handling con SnackBar
- ✅ **LinkedAccountsPage en Settings**:
  - Lista de cuentas sociales vinculadas
  - Botón para desvincular cada cuenta
  - Confirmación antes de desvincular
  - Empty state cuando no hay cuentas vinculadas
  - Refresh automático después de cambios
- ✅ **Router actualizado**:
  - /settings/linked-accounts agregado
  - LinkedAccountsPage accesible desde Settings

**Archivos creados (3):**
- ✅ `lib/features/auth/services/google_auth_service.dart` - Servicio Google OAuth (96 lines)
- ✅ `lib/features/auth/services/apple_auth_service.dart` - Servicio Apple OAuth (68 lines)
- ✅ `lib/features/settings/presentation/pages/linked_accounts_page.dart` - Página de cuentas vinculadas (214 lines)

**Archivos modificados (5):**
- ✅ `pubspec.yaml` - Packages OAuth añadidos
- ✅ `lib/features/auth/providers/auth_service.dart` - Métodos socialLogin, getConnectedAccounts, unlinkSocialAccount
- ✅ `lib/features/auth/providers/auth_provider.dart` - loginWithGoogle(), loginWithApple()
- ✅ `lib/features/auth/presentation/pages/login_page.dart` - Botones OAuth funcionales
- ✅ `lib/features/settings/presentation/pages/settings_page.dart` - Link a Linked Accounts
- ✅ `lib/router.dart` - Ruta /settings/linked-accounts

**Pendiente configuración de plataforma:**
- ⚠️ Android: google-services.json (para Google Sign-In)
- ⚠️ iOS: GoogleService-Info.plist (para Google Sign-In)
- ⚠️ iOS: Xcode capabilities y entitlements (para Apple Sign-In)
- ⚠️ Web: Variables de entorno para client IDs

---

#### Sprint 4.2 - Persistencia de Sesión ✅ COMPLETADO
- ✅ **Sistema de persistencia de sesión implementado**:
  - Auto-login: La app carga el usuario desde cache local inmediatamente al arrancar
  - Cache de UserModel completo (username, email, avatar, banner, bio, display_name)
  - Cache de timeline posts (últimos 100 posts en For You y Following)
  - Verificación de expiración de token JWT sin llamadas al backend (usando jwt_decode)
  - Modo offline: Banner naranja animado cuando no hay conexión pero hay datos en cache
  - Retry button en timeline para refrescar cuando se recupera la conexión
- ✅ **Packages añadidos**:
  - jwt_decode: ^0.3.1 (decodificar JWT y verificar expiración)
  - hive: ^2.2.3 (database local key-value)
  - hive_flutter: ^1.1.0 (integración con Flutter)
- ✅ **StorageService extendido**:
  - Lazy loading de Hive boxes con _getBox() para evitar bloqueos en iOS
  - Métodos: isTokenExpired(), saveUserCache(), getUserCache(), deleteUserCache()
  - Métodos: saveTimelinePosts(), getTimelinePosts(), clearTimelineCache()
  - Graceful degradation: Si Hive falla, la app continúa sin cache
- ✅ **AuthProvider actualizado**:
  - Cache-first approach: Carga usuario desde cache → actualiza desde backend en background
  - Campo isOffline para detectar cuando no hay conexión pero hay cache
  - login/logout actualizados para guardar/borrar cache
- ✅ **Timeline providers actualizados**:
  - Cache-first: Muestra posts desde cache inmediatamente → actualiza desde backend
  - Sincronización automática cuando vuelve la conexión
- ✅ **UI para modo offline**:
  - Banner naranja con "Offline - Using cached data" en MainScaffold
  - Retry button naranja en HomePage cuando isOffline
  - Animaciones suaves (300ms) para mostrar/ocultar banner
- ✅ **Bug fixes**:
  - Router redirect: Corregido para redirigir correctamente desde splash a home/login
  - Hive initialization: Cambio de eager loading a lazy loading para evitar bloqueo en iOS
  - refreshListenable: _GoRouterRefreshStream implementado para actualizar router cuando cambia authProvider

### 🚧 En Progreso
- Ninguno

### 📍 Próximos Pasos Recomendados

#### ~~Sprint 4.1b - Settings y Moderación~~ ✅ COMPLETADO
#### ~~Sprint 4.2 - Persistencia de Sesión~~ ✅ COMPLETADO

**Resumen**: Sistema completo de auto-login con cache local, modo offline, y persistencia de datos del usuario y timeline.

**Flujo de auto-login:**
```
App Start → StorageService.init() (Hive)
         → AuthProvider.checkAuthStatus()
         → 1. Carga usuario desde cache (UI instantánea)
         → 2. Verifica token (sin llamadas backend)
         → 3. Actualiza desde backend en background
         → 4. Si falla: modo offline con datos en cache
```

**Archivos creados (0):**
- Ninguno (se extendieron archivos existentes)

**Archivos modificados (9):**
- ✅ `pubspec.yaml` - Añadidos jwt_decode, hive, hive_flutter
- ✅ `lib/main.dart` - Inicialización de StorageService
- ✅ `lib/core/services/storage_service.dart` - 8 métodos nuevos para cache (435 lines total)
- ✅ `lib/features/auth/providers/auth_provider.dart` - Cache-first logic en checkAuthStatus (308 lines)
- ✅ `lib/router.dart` - Redirect logic mejorado con refreshListenable (162 lines)
- ✅ `lib/core/widgets/main_scaffold.dart` - Banner offline con AnimatedContainer (95 lines)
- ✅ `lib/features/home/presentation/pages/home_page.dart` - Retry button cuando offline (238 lines)
- ✅ `lib/features/timeline/providers/timeline_provider.dart` - Cache-first (178 lines)
- ✅ `lib/features/timeline/providers/discover_timeline_provider.dart` - Cache-first (175 lines)

**Features implementadas:**
- ✅ Auto-login: Usuario se carga automáticamente desde cache al iniciar la app
- ✅ Verificación JWT local: Usa jwt_decode para revisar expiración sin llamar al backend
- ✅ Cache del UserModel completo: username, email, avatar, banner, bio, display_name
- ✅ Cache de timeline: Últimos 100 posts en cada tab (For You, Following)
- ✅ Modo offline: Banner naranja animado "Offline - Using cached data"
- ✅ Retry button: Botón naranja en timeline para refrescar cuando vuelve conexión
- ✅ Graceful degradation: App funciona sin cache si Hive falla
- ✅ Lazy loading: Boxes de Hive se abren solo cuando se necesitan (fix iOS)

**Issues resueltos:**
- ✅ App quedándose en splash → Router redirect logic corregido
- ✅ App bloqueada en iOS después de "Xcode build done" → Lazy loading de Hive implementado
- ✅ Hive.openBox() bloqueante → _getBox() abre boxes on-demand con try-catch
- ✅ Terminal working directory → App arranca correctamente desde frontend/

**Comandos de arranque actuales:**
```bash
# Backend (desde /backend)
. venv/bin/activate && uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

# Frontend (desde /frontend)  
flutter run -d chrome
# O para iOS Simulator
flutter run -d <ios-device-id>
```

---

#### Sprint 4.3 - Performance & Cache (PRÓXIMO)

**Objetivos:**
1. Optimización de consultas SQL con EXPLAIN ANALYZE
2. Cache de imágenes en frontend
3. Lazy loading de imágenes en timeline
4. Compression de payload en API responses
5. Implementar refresh strategies más eficientes
6. Database connection pooling optimization
2. **Sprint 4.4 - Direct Messages** - Mensajería privada 1-a-1
3. **Sprint 5.x - Deployment** - Docker, CI/CD, producción

---

## 📋 Pre-Desarrollo

- [ ] Leer toda la documentación en `/docs`
- [ ] Instalar todas las herramientas necesarias
- [ ] Crear cuentas necesarias (GitHub, etc.)
- [ ] Fork/clonar repositorio
- [ ] Configurar git config (email, name)
- [ ] Crear rama development principal

## 🔧 Configuración Local

### PostgreSQL
- [x] Instalar PostgreSQL
- [x] Iniciar servidor PostgreSQL (Docker)
- [x] Crear base de datos `tweet_db`
- [x] Verificar conexión con psql
- [x] Crear usuario (si es necesario)

### Backend Python
- [x] Python 3.14 instalado
- [x] venv creado y activado
- [x] requirements.txt instalado
- [x] .env configurado con credenciales
- [x] Conexión a BD verificada
- [ ] Primer test pasando

### Frontend Flutter
- [x] Flutter 3.13+ instalado (3.38.5)
- [ ] Android SDK configurado
- [x] Xcode configurado (iOS) - Xcode 26.2
- [x] Emulador/dispositivo disponible (web-server, Chrome, iOS Simulator)
- [x] `flutter pub get` ejecutado
- [x] App corre sin errores
- [x] Cache local configurado (Hive)
- [x] Auto-login funcionando

## 📱 Fase 1: Backend Base

### Sprint 1.0 - Setup Inicial
- [x] Crear estructura de carpetas
- [x] Instalar dependencias base
- [x] Configurar FastAPI básico
- [x] Crear archivo main.py
- [x] Verificar `/docs` está disponible
- [x] Servidor responde en localhost:8000
- [x] Primer commit: "chore: initial fastapi setup"

### Sprint 1.1 - Base de Datos
- [x] Crear archivo database.py
- [x] Configurar SQLAlchemy
- [x] Crear archivo models/__init__.py
- [x] Modelo User creado
- [x] Modelo Profile creado
- [x] Modelo Post creado
- [x] Modelo Follow creado
- [x] Migración inicial de Alembic
- [x] Tablas creadas en BD
- [x] Test de conexión pasando
- [x] Commit: "feat: database setup and initial models"

### Sprint 1.2 - Autenticación JWT
- [x] Funciones JWT (create, verify)
- [x] Función hash de password (bcrypt)
- [x] Schema LoginRequest
- [x] Schema RegisterRequest
- [x] Schema TokenResponse
- [x] Middleware de autenticación (get_current_user dependency)
- [x] POST /auth/register endpoint
- [x] POST /auth/login endpoint
- [x] POST /auth/refresh endpoint
- [x] Tests de autenticación (manual)
- [x] Validaciones funcionando
- [x] Commit: "feat: implement JWT authentication"

### Sprint 1.2b - OAuth2 Social Login
- [x] Instalar dependencias OAuth (google-auth, python-jose)
- [x] Configurar Google OAuth2 credentials (variables en .env)
- [x] Configurar Apple OAuth credentials (variables en .env)
- [x] Variables en .env (GOOGLE_CLIENT_ID, APPLE_CLIENT_ID, etc)
- [x] Modelo SocialAuth (tabla)
- [x] Schema SocialAuthRequest (genérico)
- [x] Schema SocialAuthUnlinkRequest
- [x] POST /auth/social endpoint (genérico para todos los providers)
- [x] GET /auth/social/providers endpoint
- [x] GET /auth/social/connections endpoint
- [x] DELETE /auth/social/unlink endpoint
- [x] Servicio de verificación Google token (GoogleOAuthProvider)
- [x] Servicio de verificación Apple token (AppleOAuthProvider)
- [x] OAuthProviderFactory (Strategy + Factory pattern)
- [x] Lógica: crear usuario si no existe
- [x] Lógica: vincular cuenta social
- [x] Lógica: prevenir duplicados de email
- [ ] Tests unitarios OAuth
- [ ] Tests de integración OAuth
- [x] Documentación de setup OAuth (OAUTH_TESTING.md)
- [x] Commit: "feat: OAuth2 social login (Google, Apple)"

### Sprint 1.3 - API Usuarios
- [x] GET /users/{username} endpoint
- [x] PUT /users/me endpoint (actualizar perfil)
- [x] GET /users/search endpoint (GET /users/?q=)
- [x] POST /social/follow/{username} endpoint
- [x] DELETE /social/follow/{username} endpoint
- [x] GET /social/followers/{username} endpoint
- [x] GET /social/following/{username} endpoint
- [x] Schema UserResponse
- [x] Schema UserUpdate
- [x] Tests de usuarios (manual)
- [x] Validaciones de username/email
- [x] Commit: "feat: user management endpoints"

### Sprint 1.4 - API Posts
- [x] POST /posts endpoint (crear)
- [x] GET /posts/{id} endpoint
- [ ] PUT /posts/{id} endpoint (editar)
- [x] DELETE /posts/{id} endpoint (soft delete)
- [x] POST /posts/repost endpoint (repost/quote tweet)
- [x] GET /posts/users/{username} endpoint
- [x] Schema PostCreate
- [x] Schema PostResponse
- [x] Contador de likes/replies/reposts (denormalizados)
- [ ] Parsing de hashtags
- [ ] Parsing de menciones
- [x] Tests de posts (manual)
- [x] Validación de longitud (max 280)
- [x] Commit: "feat: posts CRUD endpoints"

### Sprint 1.5 - Timeline
- [x] GET /timeline/home endpoint (Following feed)
- [x] GET /timeline/user/{username} endpoint
- [x] GET /timeline/discover endpoint (For You feed)
- [x] Paginación con page/page_size
- [x] Ordenamiento por fecha
- [x] Incluir info de autor
- [x] Incluir contadores
- [x] Tests de timeline (manual)
- [x] Performance optimization (índices en created_at, user_id, etc)
- [x] Commit: "feat: timeline endpoints with pagination"

### Sprint 1.6 - Testing & Polish
- [x] pytest configurado con coverage
- [x] Tests de autenticación (13/15 passing)
- [x] Tests de posts creados (necesitan UUID fixes)
- [x] Tests de likes creados y funcionando (4/4 ✅)
- [x] Tests de follows creados y funcionando (6/6 ✅)
- [x] Tests de reposts creados (necesitan UUID fixes)
- [x] Error handling consistente
- [x] Logging implementado (app.log, error.log)
- [x] Custom exceptions (TwitterCloneException, NotFoundError, etc)
- [x] Error handling middleware
- [x] Logging integrado en servicios
- [x] UUID compatibility fixes para PostgreSQL tests
- [x] Base de datos de test (tweet_db_test) en PostgreSQL
- [ ] Tests de posts funcionando (11 pendientes)
- [ ] Tests de reposts funcionando (5 pendientes)
- [ ] >70% code coverage (actualmente 60%)
- [ ] Rate limiting configurado
- [ ] Documentación en Swagger completa
- [x] CORS configurado
- [x] Commit: "test: add pytest configuration and authentication tests"
- [x] Commit: "feat: add logging and error handling middleware"
- [x] Commit: "fix: UUID compatibility for PostgreSQL tests"
- [x] Commit: "fix: UUID conversion in follow, like and post services"

---

## 📱 Fase 2: Frontend Base

### Sprint 2.0 - Setup Inicial
- [x] Crear proyecto Flutter
- [x] Configurar pubspec.yaml
- [x] Instalar Riverpod
- [x] Crear estructura de carpetas
- [x] Configurar main.dart
- [x] Primer widget funcional
- [x] App corre sin errores
- [x] Hot reload funciona
- [x] Commit: "chore: initial flutter setup"

### Sprint 2.1 - Configuración Base
- [x] Crear constants/api_endpoints.dart
- [x] Crear services/api_service.dart (dio client)
- [x] Crear core/models (User, Post models)
- [x] Crear shared/themes (AppTheme)
- [x] Crear app_routes.dart (go_router)
- [x] Configurar entorno
- [x] Conexión a backend verificada
- [x] Commit: "feat: core services and models setup"

### Sprint 2.2 - Autenticación UI
- [x] Splash screen
- [x] Login screen
- [x] Register screen
- [x] Validadores de form
- [x] Auth provider (Riverpod)
- [x] Almacenamiento de token (secure_storage)
- [x] Redireccionamiento automático
- [x] Error handling en auth
- [ ] Tests de auth UI
- [x] Commit: "feat: authentication screens and logic"

### Sprint 2.2b - OAuth2 Social Login UI
- [x] Instalar google_sign_in package
- [x] Instalar sign_in_with_apple package
- [ ] Configurar Google Sign In (Android)
- [ ] Configurar Google Sign In (iOS)
- [ ] Configurar Apple Sign In (iOS)
- [x] Botón "Continuar con Google"
- [x] Botón "Continuar con Apple"
- [x] Diseño de botones según guidelines
- [x] GoogleAuthService (obtener token)
- [x] AppleAuthService (obtener token)
- [x] Enviar token a backend
- [x] Manejar respuesta y guardar JWT
- [x] Pantalla de vinculación de cuentas
- [x] Desvincular cuenta social (settings)
- [x] Error handling OAuth
- [x] Loading states
- [ ] Tests de OAuth UI
- [ ] Commit: "feat: OAuth2 social login UI (Google, Apple)"

### Sprint 2.3 - Timeline Principal
- [x] Home screen
- [x] Post card widget
- [x] Timeline provider (Riverpod)
- [x] Pull-to-refresh
- [x] Infinite scroll
- [x] Avatar de usuario
- [x] Nombre y username del autor
- [x] Timestamp formateado
- [x] Contadores (likes, replies, reposts)
- [ ] Tests de UI
- [x] Commit: "feat: home timeline with posts"

### Sprint 2.4 - Crear Posts
- [x] Post composer screen/dialog
- [x] Texto input con contador
- [x] Max 280 caracteres enforced
- [x] Botón post/envío
- [x] Loading state
- [x] Success message
- [x] Error handling
- [x] Validaciones
- [ ] Tests
- [x] Commit: "feat: post creation feature"

### Sprint 2.5 - Perfil de Usuario
- [x] Profile screen
- [x] Header con avatar/banner
- [x] Bio, ubicación, website
- [x] Contadores (followers, following, posts)
- [x] Botón seguir/dejar de seguir
- [x] Lista de posts del usuario
- [x] Edit profile screen (propio usuario)
- [ ] Edición de avatar/banner
- [ ] Tests
- [x] Commit: "feat: user profile screens"

### Sprint 2.6 - Navegación & Polish
- [x] Bottom navigation bar: home, search, mensajería, notifications, perfil usuario.
- [x] Tab bar entre pantallas (For You / Following)
- [x] Backstack funcionando
- [ ] Deep links (opcional)
- [x] Theme switching (light/dark)
  - [x] ThemeProvider con Riverpod
  - [x] lightTheme y darkTheme (Material3)
  - [x] SharedPreferences para persistencia
  - [x] Botón toggle en perfil
  - [x] Detección automática del tema del sistema (ThemeMode.system)
  - [x] Ciclo de temas: auto → light → dark → auto
  - [x] Iconos informativos (brightness_auto, light_mode, dark_mode)
  - [x] Corrección de colores en todas las pantallas para dark mode
    - [x] HomePage: AppBar y TabBar con colores del tema
    - [x] PostCard: avatares, texto, iconos, bordes con tema
    - [x] PostDetailPage: AppBar, contenido, avatares con tema
    - [x] ReplyDialog: fondo distintivo, borde, avatares corregidos
    - [x] UserProfilePage: avatares visibles, botones con tema, fuentes consistentes
- [ ] Localización (es/en)
- [x] Error widgets
- [x] Loading widgets
- [x] Empty states
- [x] Commit: "feat: navigation and ui polish"
- [x] Commit: "feat: Sprint 2.6 - implement bottom navigation bar with 5 tabs" (6f1a7e1)
- [x] Commit: "feat: Sprint 2.6 - implement light/dark theme system" (a755780)
- [x] Commit: "fix: dark mode colors in home page and post cards" (c14d3d4)
- [x] Commit: "fix: dark mode colors in post detail, reply dialog, and user profile" (88d1c63)
- [x] Commit: "fix: avatar visibility and UI consistency in light/dark modes" (036ce53)
- [x] Commit: "feat: use system theme preference by default" (68b8f73)

---

## ❤️ Fase 3: Interacciones

### Sprint 3.0 - Likes (Backend)
- [x] Modelo Like
- [x] POST /posts/{id}/like endpoint
- [x] DELETE /posts/{id}/unlike endpoint
- [ ] GET /posts/{id}/likes endpoint
- [x] Actualizar contador en Post
- [ ] Crear notificación de like
- [x] Validaciones (no like duplicado)
- [ ] Tests
- [x] Commit: "feat: likes backend implementation"

### Sprint 3.1 - Likes (Frontend)
- [x] Botón like en post card
- [x] Icono con estado (filled/outlined)
- [x] Contador actualizado dinámicamente
- [x] Animación de like
- [ ] Pantalla de likers
- [ ] Tests
- [x] Commit: "feat: likes frontend implementation"

### Sprint 3.2 - Replies (Backend)
- [x] Modelo Reply (ya existía reply_to_id en Post)
- [x] POST /posts/{id}/reply endpoint
- [x] GET /posts/{id}/replies endpoint (hilo)
- [x] Relación reply_to_id para hilos
- [ ] Crear notificación de reply
- [x] Validaciones (parent existe, no deleted, no reply-to-reply)
- [x] Tests (manual integration tests con curl)
- [x] Commit: "feat: replies backend (Sprint 3.2)"

### Sprint 3.3 - Replies (Frontend)
- [x] Botón reply en post
- [x] Dialog/screen de reply (ReplyDialog)
- [x] Context del post padre visible
- [x] Crear reply funciona
- [x] Ver replies/hilo (PostDetailPage)
- [x] Thread visualization (lista de replies en detalle)
- [ ] Tests (deferred - opcional)
- [x] Commit: "feat: replies frontend (Sprint 3.3)"

### Sprint 3.4 - Reposts (Backend)
- [x] Modelo Repost (usa repost_of_id en Post)
- [x] POST /posts/{id}/repost endpoint
- [x] DELETE /posts/{id}/repost endpoint
- [x] Validaciones (post existe, no repost de propio post, no duplicados)
- [x] Lógica: repost de repost apunta al post original
- [x] Nested post support: reposted_post field en PostResponse
- [x] Recursión para resolver cadenas de reposts
- [ ] Notificación de repost
- [x] Tests (manual integration tests)
- [x] Commit: "feat: reposts backend (Sprint 3.4)"

### Sprint 3.5 - Reposts (Frontend)
- [x] Botón repost en PostCard
- [x] RepostService y RepostProvider
- [x] Contador actualizado optimísticamente
- [x] Display de reposts estilo Twitter (indicador "X reposted")
- [x] Mostrar post original embebido en reposts
- [x] repostedPost field en PostModel con parsing recursivo
- [x] Navegación al post original en click de repost
- [x] Validaciones y mensajes de error (ya reposteado)
- [x] Botón repost en PostDetailPage
- [x] Fix: stopPropagation en botones de acción
- [ ] Tests
- [x] Commit: "feat: reposts frontend with Twitter-style display (Sprint 3.5)"

### Sprint 3.6 - Hashtags & Menciones ✅
- [x] Modelo Hashtag
- [x] Modelo Mention (PostHashtag association)
- [x] Parser de #hashtag en backend (text_parser.py)
- [x] Parser de @mention en backend (text_parser.py)
- [x] Guardar hashtags en BD (auto en create_post)
- [x] Crear menciones en BD (auto en create_post)
- [x] Detectar hashtags en frontend (RichTextPost widget)
- [x] Colorear hashtags (azul, clickeable)
- [x] Detectar menciones en frontend (RichTextPost widget)
- [x] Colorear menciones (azul, clickeable)
- [x] Links funcionales a hashtag/usuario (menciones → profile)
- [x] Notificaciones cuando te mencionan (implementado en Sprint 3.7)
- [ ] Tests (pendiente)
- [x] Commit: "feat: hashtags and mentions"

### Sprint 3.7 - Notificaciones ✅
- [x] Modelo Notification (backend)
- [x] Migración Alembic para tabla notifications
- [x] NotificationService con funciones CRUD
- [x] GET /notifications endpoint (con filtros)
- [x] PUT /notifications/{id}/read endpoint
- [x] POST /notifications/read-all endpoint
- [x] GET /notifications/stats endpoint
- [x] DELETE /notifications/{id} endpoint
- [x] Crear notificaciones automáticamente en:
  - [x] like_service (cuando alguien da like a tu post)
  - [x] follow_service (cuando alguien te sigue)
  - [x] post_service (respuestas y menciones)
- [x] Protección contra self-notifications
- [x] Frontend: NotificationModel
- [x] Frontend: NotificationService
- [x] Frontend: NotificationsProvider (Riverpod)
- [x] Frontend: NotificationsPage con UI completa
- [x] Badge con contador de no leídas en AppBar
- [x] Marcar como leída al hacer tap
- [x] Swipe-to-delete en notificaciones
- [x] Navegación a contenido relacionado
- [x] Pull-to-refresh e infinite scroll
- [x] Commit backend: "feat: Sprint 3.7 - Backend notifications system" (ed66fef)
- [x] Commit frontend: "feat: Sprint 3.7 - Frontend notifications system" (2e03472)
- [x] Commit fixes: "fix: notifications system - fix display_name error and add post detail route" (bfd1921)

### Sprint 3.8 - Testing & Polish ✅
- [x] >75% code coverage (alcanzado: 75.32%)
- [x] Tests backend: 103/106 passing (97.2% success rate)
- [x] Tests de notificaciones agregados (test_notifications.py)
- [x] Performance optimization (índices verificados en posts table)
- [x] Error handling robusto (TwitterCloneException, middleware)
- [x] Coverage por módulo:
  - [x] notifications API: 50% → 62%
  - [x] notification_service: 35% → 50%
  - [x] posts, likes, follows: 89-100%
- [x] Commit: "test: Sprint 3.8 - Testing & Polish - 75.32% coverage achieved" (f6e61df)

---

## 🚀 Fase 4: Avanzados

### Sprint 4.0 - Búsqueda Completa ✅
- [x] Full-text search en backend (PostgreSQL)
- [x] Índices GIN en posts.content
- [x] Índices en users para búsqueda
- [x] GET /search endpoint (búsqueda global)
- [x] GET /search/posts endpoint
- [x] GET /search/users endpoint
- [x] GET /search/hashtags endpoint
- [x] GET /trending/hashtags endpoint
- [x] GET /trending/posts endpoint
- [x] Search screen en frontend
- [x] Tabs para usuarios/posts/hashtags con contenido específico
- [x] Debounce en búsqueda (500ms)
- [x] Trending section (posts y hashtags)
- [x] Hashtag tiles con usage_count visible
- [x] UserModel flexible para UserProfileResponse
- [x] Fix búsqueda de usuarios (spinner infinito)
- [x] Diferenciación de contenido por tab sin query
- [ ] Historial de búsquedas (local storage) - opcional
- [ ] Tests
- [x] Commits: "feat: Sprint 4.0 backend/frontend", "fix: search providers", "fix: hashtag id conversion", "fix: user search and tab UX" (66efe2d)

### Sprint 4.1 - Moderación ✅
- [x] Modelo Block
- [x] Modelo Mute  
- [x] Modelo Report (con enums: EntityType, Status, Reason)
- [x] Migración Alembic (revision 7b29d993fa09)
- [x] POST /moderation/block/{user_id} endpoint
- [x] DELETE /moderation/block/{user_id} endpoint
- [x] GET /moderation/blocks endpoint (con paginación)
- [x] POST /moderation/mute/{user_id} endpoint
- [x] DELETE /moderation/mute/{user_id} endpoint
- [x] GET /moderation/mutes endpoint (con paginación)
- [x] POST /moderation/reports endpoint
- [x] GET /moderation/reports endpoint (usuario)
- [x] GET /moderation/admin/reports endpoint (admin)
- [x] PUT /moderation/admin/reports/{id} endpoint (admin)
- [x] Filtros en timeline (bloqueados bidireccional/silenciados)
- [x] BlockService (backend)
- [x] MuteService (backend)
- [x] ReportService (backend)
- [x] Tests unitarios creados (28 tests, pending PostgreSQL test DB)
- [x] Backend: Todos los endpoints registrados y funcionales
- [x] Frontend: BlockModel, MuteModel, ReportModel
- [x] Frontend: ModerationService con integración API
- [x] Frontend: Botón bloquear en perfil (PopupMenu)
- [x] Frontend: Botón silenciar en perfil (PopupMenu)
- [x] Frontend: Reportar usuario con dialog (dropdown + texto)
- [x] Frontend: BlockedUsersPage con lista y unblock
- [x] Frontend: MutedUsersPage con lista y unmute
- [x] Frontend: Reportar post desde PostCard menu
- [x] Frontend: MyReportsPage con lista de reportes
- [x] Frontend: Menú de navegación en perfil propio
- [x] Router: Rutas agregadas (/moderation/blocked-users, /muted-users, /my-reports)
- [ ] Frontend: Panel moderación (admin) - deferred
- [ ] Tests frontend
- [x] Commit: "feat: complete moderation system (block, mute, report)"
- [x] Documentación: Actualizado DEVELOPMENT_CHECKLIST.md

**Nota**: Panel de administración (ModerationPanelPage) puede implementarse en el futuro cuando se tenga un sistema de roles completo. Por ahora, el sistema de moderación está funcional para usuarios regulares.

### Sprint 4.2 - Imágenes ✅
- [x] Upload endpoint para imágenes
- [x] Almacenamiento local (filesystem)
- [x] Compresión y resizing (Pillow)
- [x] Avatar upload (POST /users/me/avatar)
- [x] Banner upload (POST /users/me/banner)
- [x] Modelo User.avatar_url y Profile.banner_url
- [x] Imágenes en posts (hasta 4 por post)
- [x] Imágenes en replies (hasta 4 por reply)
- [x] Backend ImageService con validaciones
- [x] Frontend ImagePickerWidget
- [x] Frontend EditProfilePage completa
  - [x] Upload de avatar y banner
  - [x] Edición de display_name, bio, location, website
  - [x] Precarga de datos existentes al abrir
  - [x] Vista previa de imágenes actuales
  - [x] Refresh automático de authProvider al guardar
  - [x] Actualización de UserProfilePage al volver
- [x] Frontend: botón "Edit Profile" en perfil propio
- [x] Frontend: galería de imágenes en posts
- [x] Backend: endpoint /auth/me devuelve perfil completo
- [x] Backend: schemas ProfileResponse y UserResponse con perfil anidado
- [x] Fix: UserProfilePage usa authProvider para perfil propio (reactive)
- [ ] Límites de tamaño configurables
- [ ] S3/Cloud Storage (opcional)
- [ ] Tests
- [x] Commits: "feat: profile editing with images" (multiples commits)
- [x] Banner upload
- [x] Fotos en posts (media_urls)
- [x] Image service (ImageService)
- [x] Static file serving
- [x] Migración de BD (avatar_url, banner_url, media_urls)
- [x] Image picker en Flutter
- [x] ImageUploadService en Flutter
  - [x] Soporte bytes (MultipartFile.fromBytes) para iOS
  - [x] Fallback file path (MultipartFile.fromFile) para otros casos
- [x] ImagePickerWidget
- [ ] Integrar image picker en perfil de usuario
- [x] Integrar image picker en crear post
  - [x] Botón de imagen funcional (abre galería del sistema directamente)
  - [x] Selección de hasta 4 imágenes
  - [x] Captura de bytes (await image.readAsBytes()) para iOS
  - [x] Preview de imágenes con botón eliminar
  - [x] Upload con bytes: uploadMedia(file, bytes: bytes)
  - [x] Puede postear solo con imágenes (sin texto)
  - [x] Soporte web (Image.memory) y móvil (Image.file)
  - [x] UX simplificado: un tap para seleccionar imagen
- [x] Preview de imágenes
- [x] Manejo de errores básico
- [x] Soporte multiplataforma (Web, iOS, Android)
- [ ] Display de imágenes en timeline posts
- [ ] Tests
- [x] Commit: "feat: image upload and handling"

**Commits:**
- c600db3: Backend image upload system with local storage
- be5d87f: Fix avatar_url references after model migration + frontend image services
- f37f187: Fix profile.avatar_url to user.avatar_url in posts.py
- 6b35b3b: feat: implement image upload in create post
- c66ac9b: fix: rebuild create_post_page and fix ImageUploadService initialization
- f6a4970: fix: web image support and iOS authentication errors
- 3ad7986: fix: simplify image picker - open gallery directly
- 846cbbc: fix: iOS image upload using bytes instead of file path
- 350217d: fix: posts endpoint trailing slash and allow media-only posts
- 6c88c20: feat: fix image display and add iOS debugging
- 3c68cbb: fix: improve iOS upload logging to check token status
- 33434b2: feat: add detailed logging to post creation flow
- dc482fe: fix: iOS post creation - remove premature commit in notification service (fixed 500 error)
- dc482fe: fix: remove json serialization for media_urls - use PostgreSQL ARRAY directly

**Estado actual:**
- ✅ **FEATURE COMPLETA:** Posts con imágenes funcionando perfectamente en iOS y Web
- ✅ Backend retorna URLs absolutas (http://localhost:8000/uploads/...)
- ✅ PostCard y PostDetailPage muestran imágenes con loading/error handlers
- ✅ Sistema de notificaciones funciona correctamente con transacciones
- ✅ URL corregida: /api/v1/upload/media (sin duplicación)
- ✅ Token presente y funcionando en todas las requests
- ✅ Serialización correcta: media_urls usa ARRAY(String) de PostgreSQL directamente
- 🎉 **Todo funcionando:** Upload, creación de post, y visualización de imágenes

**Problemas resueltos:**
1. Error 500 en creación de posts → db.commit() prematuro en notification_service → Cambiado a db.flush()
2. TypeError con json.loads → media_urls ya es lista desde PostgreSQL ARRAY → Eliminado json.dumps/loads innecesarios

### Sprint 4.2.1 - Migración a S3 (Pendiente)
- [ ] AWS S3 setup
- [ ] Credenciales AWS en .env
- [ ] Migrar storage de local a S3
- [ ] Upload directo a S3
- [ ] Generar URLs firmadas
- [ ] Migrar imágenes existentes
- [ ] Tests de S3
- [ ] Commit: "feat: migrate images to S3"

### Sprint 4.3 - Caché y Performance
- [ ] Redis setup (opcional)
- [ ] Caché de usuarios
- [ ] Caché de timelines
- [ ] Invalidación inteligente
- [ ] Hive caché en Flutter
- [ ] Optimización de queries
- [ ] Índices de BD adicionales
- [ ] Connection pooling
- [ ] Compression (gzip)
- [ ] Tests de performance
- [ ] Commit: "feat: caching and optimization"

### Sprint 4.4 - Escalabilidad
- [ ] Documentación de arquitectura escalable
- [ ] Guía de read replicas
- [ ] Guía de load balancing
- [ ] Monitoreo de queries lentas
- [ ] CDN guide para imágenes
- [ ] Horizontal scaling documentation
- [ ] Load testing
- [ ] Stress testing
- [ ] Performance benchmarks
- [ ] Commit: "docs: scalability architecture"

### Sprint 4.5 - Validaciones Avanzadas
- [ ] Dark mode completo
- [ ] Light mode completo
- [ ] Tema automático (sistema)
- [ ] Localización Español
- [ ] Localización Inglés
- [ ] Switching de idioma en runtime
- [ ] Persistence de preferences
- [ ] Tests
- [ ] Commit: "feat: themes and internationalization"

### Sprint 4.4 - Validaciones Avanzadas
- [ ] Prevención de duplicados
- [ ] Rate limiting completo
- [ ] Detección de spam
- [ ] Validación de contenido (palabras)
- [ ] Tests
- [ ] Commit: "feat: advanced validations and security"

### Sprint 4.6 - Temas e i18n
- [ ] Unit tests >80% coverage (backend)
- [ ] Integration tests (backend)
- [ ] Widget tests (frontend)
- [ ] E2E tests (frontend)
- [ ] Performance tests
- [ ] Security tests
- [ ] Commit: "test: comprehensive test suite phase 4"

### Sprint 4.6 - Documentación
- [ ] Docstrings completos (backend)
- [ ] Documentación de widgets (frontend)
- [ ] Setup guide actualizado
- [ ] API docs en Swagger completos
- [ ] Contributing guide
- [ ] Troubleshooting guide
- [ ] Commit: "docs: complete documentation"

### Sprint 4.7 - Docker & Deployment
- [ ] Dockerfile para backend
- [ ] docker-compose.yml funcional
- [ ] Dockerfile para frontend (opcional)
- [ ] CI/CD pipeline (GitHub Actions)
- [ ] Testing automático en CI
- [ ] Linting automático en CI
- [ ] Deployment script
- [ ] Commit: "chore: docker and deployment setup"

### Sprint 4.8 - Testing en Producción
- [ ] Smoke tests en staging
- [ ] Load testing
- [ ] Security audit
- [ ] Compatibility testing
- [ ] Commit: "test: production readiness tests"

---

## 🎓 Documentación Completada

- [x] README.md completo
- [x] ARCHITECTURE.md detallado
- [x] API.md con todos los endpoints
- [x] TECHNICAL_DECISIONS.md
- [x] ARCHITECTURE_DIAGRAMS.md
- [x] DEVELOPMENT_PLAN.md
- [x] QUICKSTART.md
- [x] EXECUTIVE_SUMMARY.md
- [x] OAUTH_TESTING.md (adicional)
- [x] Código con docstrings
- [x] Ejemplos de uso (en documentación)

---

## x] Contraseñas hasheadas (bcrypt)
- [x] JWT con expiración (access: 60min, refresh: 7 días)
- [x] CORS configurado y restringido
- [ ] Rate limiting implementado
- [x] Input validation (Pydantic)
- [x] SQL injection protection (ORM - SQLAlchemy)
- [x] HTTPS ready
- [x] .env no commiteado (.gitignore)
- [ ] Tokens almacenados seguramente (Flutter)
- [x] .env no commiteado
- [ ] Tokens almacenados seguramente (Flutter)
- [ ] No secrets en código
- [ ] HTTPS en producción
- [ ] Headers de seguridad

---

## ✅ Quality Assurance

- [ ] Code coverage >75%
- [ ] 0 linting warnings
- [ ] Type hints completos
- [ ] Tests pasan localmente
- [ ] Tests pasan en CI/CD
- [ ] Performance acceptable
- [ ] Memory leaks: none
- [ ] No deprecated APIs
- [ ] Accessibility checks (Flutter)
- [ ] Cross-browser compatible (API)

---

## 🚀 Pre-Launch Checklist

### Backend
- [ ] Base de datos en producción
- [ ] Secrets configurados en producción
- [ ] Logs centralizados
- [ ] Backups automáticos
- [ ] Monitoring activo
- [ ] Alertas configuradas
- [ ] Health checks OK
- [ ] Performance acceptable

### Frontend
- [ ] App funciona en varios dispositivos
- [ ] Versión mínima de Android: 5.0+
- [ ] Versión mínima de iOS: 11.0+
- [ ] Performance aceptable
- [ ] Offline mode funciona (si es necesario)
- [ ] Notificaciones push working (si es necesario)
- [ ] App icon y splash screen
- [ ] Permissions bien manejados

### General
- [ ] Documentación actualizada
- [ ] Changelog completado
- [ ] License incluida
- [ ] Contributing guide
- [ ] Code of conduct (opcional)
- [ ] Privacy policy
- [ ] Terms of service

---

## 📊 Métricas Finales

### Backend
- [ ] Response time < 200ms
- [ ] Uptime > 99%
- [ ] CPU usage < 70%
- [ ] Memory usage < 500MB
- [ ] DB queries optimizadas
- [ ] 0 errors en logs

### Frontend
- [ ] App size < 100MB
- [ ] Launch time < 3s
- [ ] 60 FPS en scrolling
- [ ] 0 memory leaks
- [ ] Battery impact minimal
- [ ] Storage usage < 50MB

---

## 🎉 Launch Readiness

- [ ] Todos los checklists completados
- [ ] Último testing realizado
- [ ] Documentación lista
- [ ] Team entrenado
- [ ] Support plan en lugar
- [ ] Monitoring activo
- [ ] Rollback plan preparado
- [ ] Release notes escritos

---

**Versión**: 1.0  
**Última actualización**: Enero 2026  
**Estado**: Listo para usar como guía de desarrollo
