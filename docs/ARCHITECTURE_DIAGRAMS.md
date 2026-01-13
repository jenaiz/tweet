# Diagramas Arquitectónicos - Twitter Clone

## 1. Flujo General del Sistema

```
┌─────────────────────────────────────────────────────────────────┐
│                         USUARIO FINAL                           │
└─────────────────────────────────────────────────────────────────┘
                             ↓
┌─────────────────────────────────────────────────────────────────┐
│                  FLUTTER APP (iOS + Android)                    │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  UI Screens (Login, Timeline, Profile, Posts)           │  │
│  │  State Management: Riverpod                             │  │
│  │  Local Storage: Hive + flutter_secure_storage           │  │
│  └──────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
                             ↓
                    ┌─────────────────┐
                    │   HTTP/REST     │
                    │  (dio client)   │
                    └─────────────────┘
                             ↓
┌─────────────────────────────────────────────────────────────────┐
│              BACKEND API (FastAPI - Python)                     │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  API Routes (auth, users, posts, timeline, etc)         │  │
│  │  Business Logic (Services)                              │  │
│  │  Database Models (SQLAlchemy)                           │  │
│  │  Middleware (Auth, CORS, Rate Limiting)                 │  │
│  └──────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
                             ↓
        ┌────────────────────┬────────────────────┐
        ↓                    ↓                    ↓
   ┌─────────┐        ┌──────────┐        ┌──────────┐
   │PostgreSQL         │  Redis   │        │   S3     │
   │ Database          │  Cache   │        │  Images  │
   │ (User, Posts,     │          │        │          │
   │  Follows, Likes)  │          │        │          │
   └─────────┘        └──────────┘        └──────────┘
```

---

## 2. Arquitectura de Carpetas del Backend

```
backend/
│
├── app/
│   │
│   ├── __init__.py
│   ├── main.py                    # Punto de entrada, configuración de FastAPI
│   ├── config.py                  # Variables de entorno
│   ├── database.py                # Conexión a PostgreSQL
│   │
│   ├── models/                    # Modelos SQLAlchemy
│   │   ├── __init__.py
│   │   ├── base.py               # Base class para modelos
│   │   ├── user.py               # User model
│   │   ├── post.py               # Post model
│   │   ├── follow.py             # Follow model
│   │   ├── like.py               # Like model
│   │   ├── reply.py              # Reply model
│   │   ├── repost.py             # Repost model
│   │   ├── notification.py       # Notification model
│   │   └── hashtag.py            # Hashtag model
│   │
│   ├── schemas/                   # Pydantic models (request/response)
│   │   ├── __init__.py
│   │   ├── user.py               # UserCreate, UserResponse, UserUpdate
│   │   ├── post.py               # PostCreate, PostResponse
│   │   ├── auth.py               # Login, Register
│   │   ├── interaction.py        # Like, Reply, Repost schemas
│   │   ├── timeline.py           # Timeline response
│   │   └── notification.py       # Notification schemas
│   │
│   ├── api/                       # API endpoints (routers)
│   │   ├── __init__.py
│   │   ├── auth.py               # /auth/* endpoints
│   │   ├── users.py              # /users/* endpoints
│   │   ├── posts.py              # /posts/* endpoints
│   │   ├── timeline.py           # /timeline/* endpoints
│   │   ├── interactions.py       # /interactions/* endpoints
│   │   ├── notifications.py      # /notifications/* endpoints
│   │   └── v1.py                 # Combina todos los routers
│   │
│   ├── services/                  # Lógica de negocio
│   │   ├── __init__.py
│   │   ├── auth_service.py       # Autenticación
│   │   ├── user_service.py       # Gestión de usuarios
│   │   ├── post_service.py       # Gestión de posts
│   │   ├── timeline_service.py   # Lógica de timelines
│   │   ├── interaction_service.py# Likes, replies, reposts
│   │   ├── notification_service.py# Notificaciones
│   │   └── search_service.py     # Búsqueda
│   │
│   ├── utils/                     # Funciones útiles
│   │   ├── __init__.py
│   │   ├── jwt.py                # Funciones JWT
│   │   ├── validators.py         # Validadores customizados
│   │   ├── password.py           # Hash y verify de contraseñas
│   │   ├── text_parser.py        # Parser de hashtags y menciones
│   │   └── helpers.py            # Helpers generales
│   │
│   ├── middleware/                # Custom middleware
│   │   ├── __init__.py
│   │   ├── auth.py               # Autenticación
│   │   ├── error_handler.py      # Manejo de errores
│   │   └── logging.py            # Logging
│   │
│   └── core/                      # Configuración central
│       ├── __init__.py
│       ├── constants.py          # Constantes
│       ├── exceptions.py         # Excepciones customizadas
│       └── security.py           # Configuración de seguridad
│
├── migrations/                    # Migraciones Alembic
│   ├── versions/
│   └── env.py
│
├── tests/                         # Tests
│   ├── unit/
│   │   ├── test_auth.py
│   │   ├── test_users.py
│   │   └── test_posts.py
│   ├── integration/
│   │   ├── test_auth_api.py
│   │   ├── test_users_api.py
│   │   └── test_timeline_api.py
│   ├── conftest.py               # Fixtures pytest
│   └── factories.py              # Factory Boy para tests
│
├── requirements.txt               # Dependencias
├── .env.example                   # Variables de entorno ejemplo
├── .gitignore
├── Dockerfile                     # Para containerización
├── docker-compose.yml            # Para desarrollo local
└── README.md                      # Instrucciones backend
```

---

## 3. Arquitectura de Carpetas del Frontend

```
frontend/
│
├── lib/
│   │
│   ├── main.dart                  # Entry point
│   │
│   ├── core/
│   │   ├── constants/
│   │   │   ├── api_endpoints.dart      # URLs de API
│   │   │   ├── app_constants.dart      # Constantes de app
│   │   │   ├── colors.dart            # Paleta de colores
│   │   │   ├── strings.dart           # Strings (i18n)
│   │   │   └── durations.dart         # Duraciones de animaciones
│   │   │
│   │   ├── services/
│   │   │   ├── api_service.dart        # HTTP client (dio)
│   │   │   ├── auth_service.dart       # Servicio de autenticación
│   │   │   ├── local_storage_service.dart # Hive + secure_storage
│   │   │   └── notification_service.dart  # Manejo de notificaciones
│   │   │
│   │   ├── models/
│   │   │   ├── user_model.dart        # User data class
│   │   │   ├── post_model.dart        # Post data class
│   │   │   ├── follow_model.dart      # Follow data class
│   │   │   ├── interaction_model.dart # Like, Reply, Repost
│   │   │   └── notification_model.dart# Notification data class
│   │   │
│   │   └── utils/
│   │       ├── validators.dart        # Email, password validators
│   │       ├── date_utils.dart        # Formateo de fechas
│   │       ├── string_utils.dart      # Extensiones de string
│   │       └── formatting.dart        # Formateo de números
│   │
│   ├── features/
│   │   │
│   │   ├── auth/
│   │   │   ├── providers/
│   │   │   │   ├── auth_provider.dart      # Estado de autenticación
│   │   │   │   └── login_provider.dart     # Estado de login
│   │   │   │
│   │   │   ├── screens/
│   │   │   │   ├── splash_screen.dart      # Pantalla de splash
│   │   │   │   ├── login_screen.dart       # Pantalla de login
│   │   │   │   └── register_screen.dart    # Pantalla de registro
│   │   │   │
│   │   │   └── widgets/
│   │   │       ├── auth_form.dart
│   │   │       ├── password_field.dart
│   │   │       └── email_field.dart
│   │   │
│   │   ├── home/
│   │   │   ├── providers/
│   │   │   │   ├── timeline_provider.dart  # Timeline state
│   │   │   │   └── posts_provider.dart     # Posts management
│   │   │   │
│   │   │   ├── screens/
│   │   │   │   └── home_screen.dart        # Pantalla principal
│   │   │   │
│   │   │   └── widgets/
│   │   │       ├── post_card.dart          # Card de post
│   │   │       ├── post_composer.dart      # Composer de posts
│   │   │       ├── post_actions.dart       # Botones (like, reply, etc)
│   │   │       └── timeline_builder.dart   # Timeline list view
│   │   │
│   │   ├── posts/
│   │   │   ├── providers/
│   │   │   │   └── post_detail_provider.dart
│   │   │   │
│   │   │   ├── screens/
│   │   │   │   ├── post_detail_screen.dart    # Detalle de post
│   │   │   │   ├── thread_screen.dart         # Hilo completo
│   │   │   │   └── create_post_screen.dart    # Crear post
│   │   │   │
│   │   │   └── widgets/
│   │   │       ├── post_header.dart
│   │   │       ├── post_content.dart
│   │   │       └── post_stats.dart
│   │   │
│   │   ├── profile/
│   │   │   ├── providers/
│   │   │   │   ├── profile_provider.dart      # Perfil del usuario
│   │   │   │   └── user_posts_provider.dart   # Posts del usuario
│   │   │   │
│   │   │   ├── screens/
│   │   │   │   ├── profile_screen.dart        # Perfil de usuario
│   │   │   │   └── edit_profile_screen.dart   # Editar perfil
│   │   │   │
│   │   │   └── widgets/
│   │   │       ├── profile_header.dart
│   │   │       ├── profile_stats.dart
│   │   │       ├── follow_button.dart
│   │   │       └── user_posts_list.dart
│   │   │
│   │   ├── search/
│   │   │   ├── providers/
│   │   │   │   └── search_provider.dart
│   │   │   │
│   │   │   ├── screens/
│   │   │   │   └── search_screen.dart
│   │   │   │
│   │   │   └── widgets/
│   │   │       ├── search_bar.dart
│   │   │       └── search_results.dart
│   │   │
│   │   ├── notifications/
│   │   │   ├── providers/
│   │   │   │   └── notifications_provider.dart
│   │   │   │
│   │   │   ├── screens/
│   │   │   │   └── notifications_screen.dart
│   │   │   │
│   │   │   └── widgets/
│   │   │       └── notification_card.dart
│   │   │
│   │   └── explore/
│   │       ├── screens/
│   │       │   └── explore_screen.dart
│   │       │
│   │       └── widgets/
│   │           └── trending_section.dart
│   │
│   ├── shared/
│   │   │
│   │   ├── themes/
│   │   │   ├── app_theme.dart       # Light theme
│   │   │   ├── dark_theme.dart      # Dark theme
│   │   │   └── theme_provider.dart  # Theme management
│   │   │
│   │   ├── widgets/
│   │   │   ├── custom_button.dart
│   │   │   ├── custom_text_field.dart
│   │   │   ├── loading_widget.dart
│   │   │   ├── error_widget.dart
│   │   │   ├── empty_state.dart
│   │   │   └── custom_app_bar.dart
│   │   │
│   │   ├── extensions/
│   │   │   ├── string_extensions.dart
│   │   │   ├── date_extensions.dart
│   │   │   └── widget_extensions.dart
│   │   │
│   │   └── routes/
│   │       └── app_routes.dart      # go_router configuration
│   │
│   └── l10n/                        # Localización
│       ├── app_en.arb              # English strings
│       └── app_es.arb              # Spanish strings
│
├── test/
│   ├── unit/
│   │   ├── models/
│   │   └── services/
│   ├── widget/
│   ├── integration/
│   └── fixtures/
│
├── pubspec.yaml                     # Dependencias
├── analysis_options.yaml            # Linting rules
├── .env.example
├── .gitignore
├── Dockerfile
└── README.md
```

---

## 4. Flujo de Autenticación

### Login Tradicional
```
┌─────────────────┐
│  Nuevo Usuario  │
└────────┬────────┘
         │
         ↓
┌─────────────────────────────────┐
│  1. Register Screen (Flutter)    │
│  - Email, Username, Password     │
│  - Validar en cliente            │
└────────┬────────────────────────┘
         │
         ↓
   ┌──────────────────────┐
   │ POST /auth/register  │
   │ (Backend)            │
   └──────┬───────────────┘
          │
          ├─ Validar email único
          ├─ Validar username único
          ├─ Hash password (bcrypt)
          ├─ Crear User en BD
          └─ Generar JWT
          │
          ↓
┌──────────────────────────┐
│ Response + Access Token  │
│ + Refresh Token          │
└────────┬─────────────────┘
         │
         ↓
┌──────────────────────────┐
│ Almacenar en Flutter:    │
│ - Access Token (1h)      │
│ - Refresh Token (7d)     │
│ - User info en Hive      │
└────────┬─────────────────┘
         │
         ↓
   ┌──────────────┐
   │ Home Screen  │
   │ (Logueado)   │
   └──────────────┘
```

### Login Social OAuth2 (Genérico - Extensible)
```
┌──────────────────┐
│ Usuario elige    │
│ "Provider"       │
│ (Google/Apple/   │
│  Facebook/etc.)  │
└────────┬─────────┘
         │
         ↓
┌──────────────────────────────────────┐
│ 1. Flutter: OAuthProviderFactory     │
│    - factory.getProvider(type)       │
│    - provider.signIn() // Strategy   │
│    - Abre modal nativo del provider  │
│    - Usuario autentica               │
└────────┬─────────────────────────────┘
         │
         ↓
┌────────────────────────────────┐
│ Provider retorna credentials:  │
│ - id_token                     │
│ - access_token (opcional)      │
│ - authorization_code (Apple)   │
│ - user_identity (Apple)        │
│ - email, name, photo           │
└────────┬───────────────────────┘
         │
         ↓
   ┌──────────────────────┐
   │ POST /auth/social    │
   │ {                    │
   │   provider: "google" │
   │   id_token: "..."    │
   │   ...                │
   │ }                    │
   └──────┬───────────────┘
          │
          ↓
┌──────────────────────────────────────────┐
│ 2. Backend: Strategy + Factory Pattern   │
│ - OAuthProviderFactory.get(provider)     │
│ - Instancia verificador correcto:        │
│   • GoogleOAuthProvider                  │
│   • AppleOAuthProvider                   │
│   • FacebookOAuthProvider, etc.          │
│ - provider.verify(token)                 │
│ - Extrae user_info del provider          │
│ - Busca user por (provider, provider_id) │
│ - Si no existe: crear user + social_auth │
│ - Si existe: actualizar info             │
│ - Generar JWT propio                     │
└────────┬─────────────────────────────────┘
         │
         ↓
┌──────────────────────────┐
│ Response + JWT           │
│ + is_new_user flag       │
│ + social_providers: []   │
└────────┬─────────────────┘
         │
         ↓
┌──────────────────────────┐
│ 3. Flutter:              │
│ - Guardar JWT            │
│ - Si new_user:           │
│   → Username setup       │
│ - Si no:                 │
│   → Home screen          │
└──────────────────────────┘
```

**🎯 Ventajas de la Arquitectura Genérica:**
- ✅ Un solo endpoint funciona con todos los providers
- ✅ Agregar Facebook/Twitter/GitHub = solo crear nueva clase + registrar en factory
- ✅ Frontend y Backend comparten misma arquitectura (Strategy + Factory)
- ✅ Testing fácil con mocks de providers
- ✅ Código DRY y mantenible

**📦 Agregar Nuevo Provider (Ejemplo: Facebook):**

Backend:
1. Crear clase `FacebookOAuthProvider` implementando `OAuthProviderInterface`
2. Implementar método `verify(token)` con lógica de Facebook
3. Registrar en `OAuthProviderFactory`
4. Agregar env vars: `FACEBOOK_APP_ID`, `FACEBOOK_APP_SECRET`

Frontend:
1. Instalar `flutter_facebook_auth`
2. Crear clase `FacebookAuthService` implementando `OAuthProviderInterface`
3. Implementar método `signIn()` con SDK de Facebook
4. Registrar en `OAuthProviderFactory`
5. Agregar botón "Continue with Facebook" en UI

✅ Sin cambios en endpoints, modelos, o base de datos

---

## 5. Flujo de Creación de Post

```
┌──────────────────┐
│ Usuario escribe  │
│ en Composer      │
└────────┬─────────┘
         │
         ↓
┌────────────────────────────┐
│ 1. Client-side Validation  │
│ - No vacío                 │
│ - Max 280 caracteres       │
│ - Parser de #hashtags      │
│ - Parser de @menciones     │
└────────┬───────────────────┘
         │
         ↓
    ┌─────────────────────┐
    │ POST /posts         │
    │ with JWT token      │
    │ + images (opcional) │
    └────────┬────────────┘
             │
             ↓
┌──────────────────────────────┐
│ 2. Backend Processing        │
│ - Validar length             │
│ - Verificar user             │
│ - Extraer hashtags           │
│ - Crear hashtag objects      │
│ - Extraer menciones          │
│ - Crear mention records      │
│ - Guardar en BD              │
│ - Crear notificaciones       │
└────────┬─────────────────────┘
         │
         ↓
┌──────────────────────┐
│ Response 201         │
│ Post creado con ID   │
└────────┬─────────────┘
         │
         ↓
┌──────────────────────────┐
│ 3. Frontend Update       │
│ - Limpiar composer       │
│ - Mostrar post en lista  │
│ - Actualizar timeline    │
│ - Mostrar confirmación   │
└──────────────────────────┘
```

---

## 6. Modelo de Datos Relacional

```
┌──────────────────────┐
│      USERS           │
├──────────────────────┤
│ id (PK)              │
│ email (UNIQUE)       │
│ username (UNIQUE)    │
│ password_hash        │
│ created_at           │
│ updated_at           │
└──────────────────────┘
         │ 1:1
         ├─────────────────────┐
         ↓                     ↓
┌──────────────────────┐  ┌──────────────────┐
│     PROFILES         │  │  POSTS           │
├──────────────────────┤  ├──────────────────┤
│ id (PK)              │  │ id (PK)          │
│ user_id (FK)         │  │ user_id (FK)     │
│ bio                  │  │ content          │
│ avatar_url           │  │ created_at       │
│ banner_url           │  │ updated_at       │
│ location             │  │ deleted_at       │
│ website              │  └──────────────────┘
│ followers_count      │         │ 1:N
│ following_count      │         ├──────────┬──────────┐
└──────────────────────┘         ↓          ↓          ↓
         │ 1:N                  ┌─────┐ ┌─────┐ ┌────────┐
         ├────────────────────→ │LIKE │ │REPLY│ │REPOST  │
         │                      └─────┘ └─────┘ └────────┘
         │
    ┌────┴────┐
    ↓ 1:N     ↓ 1:N
┌─────────┐  ┌──────────┐
│  FOLLOW │  │MENTIONS  │
├─────────┤  ├──────────┤
│ id (PK) │  │ id (PK)  │
│follower │  │ post_id  │
│following│  │ user_id  │
└─────────┘  └──────────┘

┌──────────────────┐
│    HASHTAGS      │
├──────────────────┤
│ id (PK)          │
│ name (UNIQUE)    │
│ usage_count      │
│ created_at       │
└──────────────────┘
    │ N:M
    └─────────┐
              ↓
         ┌──────────┐
         │POST_TAGS │
         ├──────────┤
         │ post_id  │
         │ hashtag  │
         └──────────┘

┌─────────────────────┐
│  NOTIFICATIONS      │
├─────────────────────┤
│ id (PK)             │
│ user_id (FK)        │
│ actor_id (FK)       │
│ post_id (FK)        │
│ type (like|reply..) │
│ read                │
│ created_at          │
└─────────────────────┘
```

---

## 7. Ciclo de Request/Response

```
CLIENT (Flutter)                SERVER (FastAPI)

POST /api/v1/posts
+ Header: Authorization: Bearer {token}
+ Body: {content, images}
                        │
                        ↓
                ┌─────────────────────┐
                │ FastAPI receives    │
                └─────┬───────────────┘
                      │
                      ↓
                ┌─────────────────────────┐
                │ 1. Middleware CORS      │
                │ 2. Middleware Auth      │
                │    - Validate token     │
                │    - Get user_id        │
                └─────┬───────────────────┘
                      │
                      ↓
                ┌─────────────────────────┐
                │ 3. Router matches route │
                │    → posts.py           │
                └─────┬───────────────────┘
                      │
                      ↓
                ┌─────────────────────────┐
                │ 4. Pydantic validates   │
                │    request body         │
                └─────┬───────────────────┘
                      │
                      ↓
                ┌─────────────────────────┐
                │ 5. Service layer       │
                │    - Extract hashtags  │
                │    - Create Post obj   │
                │    - Save to DB        │
                │    - Create notifs     │
                └─────┬───────────────────┘
                      │
                      ↓
                ┌─────────────────────────┐
                │ 6. Response serialized  │
                │    (Pydantic schema)    │
                └─────┬───────────────────┘
                      │
                      ↓
    ┌──────────────────────────────────────────┐
    │ HTTP 201 Created                         │
    │ {                                        │
    │   "id": "...",                          │
    │   "content": "...",                     │
    │   "author": {...},                      │
    │   "created_at": "..."                   │
    │ }                                        │
    └──────────────────────────────────────────┘
                      │
                      ↓
    ┌──────────────────────────────────────────┐
    │ Riverpod updates timeline state         │
    │ UI rebuilds con nuevo post              │
    │ Mostrar confirmación al usuario         │
    └──────────────────────────────────────────┘
```

---

## 8. Timeline Home - Algoritmo Simplificado

```
Usuario abre app

GET /api/v1/timeline/home?limit=20&offset=0
+ Header: Authorization: Bearer {token}

Backend:
  1. Get user_id from token
  2. Get all users that user follows
  3. SELECT * FROM posts
     WHERE user_id IN (followed_users)
     OR user_id = current_user
     ORDER BY created_at DESC
     LIMIT 20 OFFSET 0
  4. Enrich each post with:
     - autor info
     - likes_count
     - replies_count
     - reposts_count
     - liked_by_me (boolean)
  5. Return JSON array

Flutter:
  1. Parse response
  2. Store in Riverpod state
  3. Build list of PostCards
  4. Infinite scroll: load more on scroll down
```

---

Esta arquitectura está diseñada para:
- ✅ Escalabilidad
- ✅ Mantenibilidad
- ✅ Separación de responsabilidades
- ✅ Facilidad de testing
- ✅ Reusabilidad de código
