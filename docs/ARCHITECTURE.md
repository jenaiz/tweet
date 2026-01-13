# Arquitectura - Clon de Twitter

## Visión General

Proyecto de aplicación social tipo Twitter con:
- **Backend**: Python (FastAPI/Django + PostgreSQL)
- **Frontend**: Flutter (iOS + Android)
- Separación clara de responsabilidades

## Módulos Principales

### 1. GESTIÓN DE USUARIOS Y PERFILES
**Responsabilidades:**
- Registro y autenticación de usuarios
- Login tradicional (email + password)
- Login social con OAuth2 (arquitectura genérica extensible)
- Verificación de tokens de múltiples providers (Google, Apple, Facebook, etc.)
- Validación de emails/nombres de usuario únicos
- Perfiles con foto, biografía, ubicación
- Verificación de cuenta
- Tokens JWT para sesiones

**Entidades:**
- `User`: id, email, username, password_hash, auth_provider, provider_id, created_at
- `Profile`: user_id, bio, avatar_url, banner_url, location, website
- `SocialAuth`: id, user_id, provider, provider_user_id, access_token, refresh_token, expires_at

**Endpoints Auth:**
- `POST /auth/register` - Registro con email/password
- `POST /auth/login` - Login tradicional
- `POST /auth/social` - Login social genérico (Google, Apple, Facebook, etc.)
- `GET /auth/social/callback` - Callback OAuth web (opcional)
- `DELETE /auth/social/unlink` - Desvincular cuenta social
- `POST /auth/refresh` - Renovar access token
- `POST /auth/logout` - Cerrar sesión

**Arquitectura OAuth (Extensible):**
- Strategy Pattern: `OAuthProviderInterface` implementado por cada provider
- Factory Pattern: `OAuthProviderFactory` instancia el verificador correcto
- Providers actuales: `GoogleOAuthProvider`, `AppleOAuthProvider`
- Extensible a: Facebook, Twitter, GitHub, etc. sin cambios en endpoints

### 2. POSTS/TWEETS
**Responsabilidades:**
- CRUD de posts cortos (máx 280 caracteres)
- Soporte para menciones (@usuario)
- Soporte para hashtags (#hashtag)
- Imagenes/videos opcionales
- Timestamps y edición limitada

**Entidades:**
- `Post`: id, user_id, content, image_urls[], created_at, updated_at, deleted_at
- `Hashtag`: id, name, usage_count
- `Mention`: id, post_id, user_id

### 3. SISTEMA DE SEGUIDORES
**Responsabilidades:**
- Seguir/dejar de seguir usuarios
- Listar seguidores y seguidos
- Búsqueda de usuarios
- Sugerencias de usuarios

**Entidades:**
- `Follow`: id, follower_id, following_id, created_at
- Índices en follower_id y following_id

### 4. INTERACCIONES (Likes, Replies, Reposts)
**Responsabilidades:**
- Dar like a posts
- Responder posts (hilos)
- Repostar contenido
- Notificaciones de interacciones

**Entidades:**
- `Like`: id, user_id, post_id, created_at
- `Reply`: id, user_id, post_id, parent_post_id, content, created_at
- `Repost`: id, user_id, original_post_id, created_at
- `Notification`: id, user_id, actor_id, post_id, type, read

### 5. TIMELINES
**Responsabilidades:**
- Timeline personal (posts de seguidos)
- Timeline global (exploratorio)
- Timeline de usuario (posts propios)
- Caching de timelines

**Entidades:**
- Caché de timelines (Redis opcional)

### 6. BÚSQUEDA
**Responsabilidades:**
- Búsqueda de usuarios por username/nombre
- Búsqueda de posts por contenido (full-text)
- Búsqueda de hashtags
- Autocompletado y sugerencias
- Historial de búsquedas por usuario
- Trending topics/hashtags

**Entidades:**
- `SearchHistory`: id, user_id, query, type, created_at
- Índices full-text en posts.content
- Índices en users.username, users.full_name
- Índices en hashtags.name

### 7. MODERACIÓN
**Responsabilidades:**
- Reportar posts/usuarios
- Bloquear usuarios (evitar ver su contenido)
- Silenciar usuarios (mute)
- Lista de usuarios bloqueados
- Sistema de reportes para moderadores

**Entidades:**
- `Block`: id, blocker_id, blocked_id, created_at
- `Mute`: id, muter_id, muted_id, created_at
- `Report`: id, reporter_id, reported_user_id, reported_post_id, reason, status, created_at
- `ModerationAction`: id, moderator_id, report_id, action, notes, created_at

---

## Arquitectura Backend (Python)

```
backend/
├── app/
│   ├── __init__.py
│   ├── main.py (punto de entrada)
│   ├── config.py (configuraciones)
│   ├── database.py (conexión DB)
│   │
│   ├── models/
│   │   ├── user.py
│   │   ├── post.py
│   │   ├── interaction.py (like, reply, repost)
│   │   └── notification.py
│   │
│   ├── schemas/
│   │   ├── user.py (Pydantic models para validación)
│   │   ├── post.py
│   │   ├── interaction.py
│   │   └── notification.py
│   │
│   ├── api/
│   │   ├── auth.py (login, register)
│   │   ├── users.py (perfil, búsqueda, follow)
│   │   ├── posts.py (CRUD posts)
│   │   ├── timeline.py (timeline personal, global, usuario)
│   │   ├── interactions.py (likes, replies, reposts)
│   │   └── notifications.py
│   │
│   ├── services/
│   │   ├── auth_service.py
│   │   ├── user_service.py
│   │   ├── post_service.py
│   │   ├── timeline_service.py
│   │   └── notification_service.py
│   │
│   ├── utils/
│   │   ├── jwt.py
│   │   ├── validation.py
│   │   └── helpers.py
│   │
│   └── middleware/
│       └── auth.py
│
├── migrations/ (Alembic para BD)
├── tests/
├── requirements.txt
├── .env.example
└── README.md
```

### Stack Tecnológico Backend:
- **FastAPI** (framework web rápido)
- **SQLAlchemy** (ORM)
- **PostgreSQL** (base de datos)
- **Pydantic** (validación)
- **JWT** (autenticación)
- **Redis** (cache opcional)
- **Alembic** (migraciones BD)

---

## Arquitectura Frontend (Flutter)

```
frontend/
├── lib/
│   ├── main.dart (punto de entrada)
│   │
│   ├── core/
│   │   ├── constants/
│   │   │   ├── api_endpoints.dart
│   │   │   ├── app_constants.dart
│   │   │   └── colors.dart
│   │   │
│   │   ├── services/
│   │   │   ├── api_service.dart (HTTP client)
│   │   │   ├── auth_service.dart
│   │   │   └── storage_service.dart (local storage)
│   │   │
│   │   ├── models/
│   │   │   ├── user_model.dart
│   │   │   ├── post_model.dart
│   │   │   ├── interaction_model.dart
│   │   │   └── notification_model.dart
│   │   │
│   │   └── utils/
│   │       ├── validators.dart
│   │       ├── date_utils.dart
│   │       └── formatting.dart
│   │
│   ├── features/
│   │   ├── auth/
│   │   │   ├── providers/
│   │   │   ├── screens/
│   │   │   │   ├── login_screen.dart
│   │   │   │   ├── register_screen.dart
│   │   │   │   └── splash_screen.dart
│   │   │   └── widgets/
│   │   │
│   │   ├── home/
│   │   │   ├── providers/
│   │   │   ├── screens/
│   │   │   │   └── timeline_screen.dart
│   │   │   └── widgets/
│   │   │       ├── post_card.dart
│   │   │       └── post_composer.dart
│   │   │
│   │   ├── profile/
│   │   │   ├── providers/
│   │   │   ├── screens/
│   │   │   │   ├── profile_screen.dart
│   │   │   │   └── edit_profile_screen.dart
│   │   │   └── widgets/
│   │   │
│   │   ├── posts/
│   │   │   ├── providers/
│   │   │   ├── screens/
│   │   │   │   └── post_detail_screen.dart
│   │   │   └── widgets/
│   │   │
│   │   ├── users/
│   │   │   ├── providers/
│   │   │   ├── screens/
│   │   │   │   └── user_search_screen.dart
│   │   │   └── widgets/
│   │   │
│   │   └── notifications/
│   │       ├── providers/
│   │       ├── screens/
│   │       │   └── notifications_screen.dart
│   │       └── widgets/
│   │
│   └── shared/
│       ├── themes/
│       │   └── app_theme.dart
│       └── widgets/
│           ├── loading_widget.dart
│           └── error_widget.dart
│
├── test/
├── pubspec.yaml
├── analysis_options.yaml
├── .env.example
└── README.md
```

### Stack Tecnológico Frontend:
- **Flutter** (framework UI multiplataforma)
- **Riverpod** (state management)
- **dio** (HTTP client)
- **hive** (local storage)
- **flutter_secure_storage** (almacenamiento seguro)
- **intl** (internacionalización)

---

## Flujo de Datos

```
USUARIO (App Flutter)
    ↓
[API Service] ← HTTP/REST →  [Backend FastAPI]
    ↓                            ↓
[Local Storage]          [PostgreSQL Database]
                              ↓
                        [Cache Redis] (opcional)
```

---

## Modelo de Datos

### Usuarios
```
User {
  id: UUID
  email: String (unique)
  username: String (unique)
  password_hash: String
  is_verified: Boolean
  created_at: DateTime
  updated_at: DateTime
}

Profile {
  id: UUID
  user_id: UUID (FK)
  bio: String
  avatar_url: String
  banner_url: String
  location: String
  website: String
  followers_count: Int
  following_count: Int
}
```

### Posts
```
Post {
  id: UUID
  user_id: UUID (FK)
  content: String (max 280)
  image_urls: [String]
  created_at: DateTime
  updated_at: DateTime
  deleted_at: DateTime (soft delete)
  likes_count: Int
  replies_count: Int
  reposts_count: Int
}

Reply {
  id: UUID
  user_id: UUID (FK)
  post_id: UUID (FK) - post padre
  parent_reply_id: UUID (FK) - para hilos
  content: String
  created_at: DateTime
}

Like {
  id: UUID
  user_id: UUID (FK)
  post_id: UUID (FK)
  created_at: DateTime
}

Repost {
  id: UUID
  user_id: UUID (FK)
  original_post_id: UUID (FK)
  created_at: DateTime
}

Hashtag {
  id: UUID
  name: String (unique, lowercase)
  usage_count: Int
  created_at: DateTime
}

Mention {
  id: UUID
  post_id: UUID (FK)
  user_id: UUID (FK)
  created_at: DateTime
}
```

### Relaciones Sociales
```
Follow {
  id: UUID
  follower_id: UUID (FK)
  following_id: UUID (FK)
  created_at: DateTime
  Unique(follower_id, following_id)
}
```

### Notificaciones
```
Notification {
  id: UUID
  user_id: UUID (FK) - destinatario
  actor_id: UUID (FK) - quien hizo la acción
  post_id: UUID (FK)
  type: Enum [like, reply, repost, follow]
  read: Boolean
  created_at: DateTime
}
```

---

## APIs REST

### Autenticación
- `POST /api/auth/register` - Registrar nuevo usuario
- `POST /api/auth/login` - Login tradicional (retorna JWT)
- `POST /api/auth/google` - Login con Google OAuth2
- `POST /api/auth/apple` - Login con Apple Sign In
- `GET /api/auth/google/callback` - Callback de Google OAuth
- `GET /api/auth/apple/callback` - Callback de Apple OAuth
- `POST /api/auth/logout` - Logout
- `POST /api/auth/refresh` - Refresh token
- `DELETE /api/auth/social/{provider}` - Desvincular cuenta social

### Usuarios
- `GET /api/users/{username}` - Obtener perfil
- `PUT /api/users/{user_id}/profile` - Actualizar perfil
- `GET /api/users/{user_id}/followers` - Listar seguidores
- `GET /api/users/{user_id}/following` - Listar seguidos
- `POST /api/users/{user_id}/follow` - Seguir usuario
- `DELETE /api/users/{user_id}/follow` - Dejar de seguir
- `GET /api/users/search?q=query` - Buscar usuarios

### Posts
- `POST /api/posts` - Crear post
- `GET /api/posts/{post_id}` - Obtener post
- `PUT /api/posts/{post_id}` - Editar post
- `DELETE /api/posts/{post_id}` - Eliminar post
- `GET /api/posts/{post_id}/replies` - Obtener hilos

### Timelines
- `GET /api/timeline/home` - Timeline personal (con pagination)
- `GET /api/timeline/user/{user_id}` - Posts de usuario
- `GET /api/timeline/explore` - Timeline global/exploración

### Interacciones
- `POST /api/posts/{post_id}/like` - Like a post
- `DELETE /api/posts/{post_id}/like` - Remover like
- `POST /api/posts/{post_id}/reply` - Responder post
- `POST /api/posts/{post_id}/repost` - Repostear
- `DELETE /api/posts/{post_id}/repost` - Remover repost

### Notificaciones
- `GET /api/notifications` - Obtener notificaciones
- `PUT /api/notifications/{id}/read` - Marcar como leído
- `PUT /api/notifications/read-all` - Marcar todas como leídas

### Búsqueda
- `GET /api/search?q=query&type=all|users|posts|hashtags` - Búsqueda global
- `GET /api/search/users?q=query` - Buscar usuarios
- `GET /api/search/posts?q=query` - Buscar posts
- `GET /api/search/hashtags?q=query` - Buscar hashtags
- `GET /api/trending/hashtags` - Hashtags trending
- `GET /api/trending/posts` - Posts populares

### Moderación
- `POST /api/users/{user_id}/block` - Bloquear usuario
- `DELETE /api/users/{user_id}/block` - Desbloquear usuario
- `GET /api/users/blocked` - Listar usuarios bloqueados
- `POST /api/users/{user_id}/mute` - Silenciar usuario
- `DELETE /api/users/{user_id}/mute` - Dejar de silenciar
- `GET /api/users/muted` - Listar usuarios silenciados
- `POST /api/reports` - Reportar post o usuario
- `GET /api/reports` - Ver mis reportes
- `GET /api/moderation/reports` - Ver todos los reportes (admin)
- `PUT /api/moderation/reports/{id}` - Tomar acción (admin)

---

## Seguridad

✅ Hashing de contraseñas (bcrypt)
✅ JWT para autenticación stateless
✅ CORS configurado
✅ Rate limiting en endpoints críticos
✅ Validación de input (Pydantic)
✅ Protección contra SQL injection (ORM)
✅ HTTPS en producción
✅ Almacenamiento seguro en Flutter

---

## Fases de Desarrollo

### Fase 1: Backend Base
- [ ] Setup FastAPI + PostgreSQL
- [ ] Modelos de BD (Users, Posts, Follows)
- [ ] Autenticación (JWT)
- [ ] CRUD básico de posts
- [ ] Sistema de seguidores

### Fase 2: Frontend Base
- [ ] Setup Flutter + Riverpod
- [ ] Pantalla de login/registro
- [ ] Timeline básico
- [ ] Crear posts
- [ ] Perfil de usuario

### Fase 3: Interacciones
- [ ] Likes y contador
- [ ] Replies/Hilos
- [ ] Reposts
- [ ] Hashtags y menciones

### Fase 4: Features Avanzados
- [ ] Notificaciones
- [ ] Búsqueda
- [ ] Caché y optimizaciones
- [ ] Testing
- [ ] Deployment

---

## Escalabilidad

### Diseño para Escalar

**Base de Datos:**
- Índices estratégicos en todos los campos de búsqueda
- Particionamiento por fecha para posts (cuando sea necesario)
- Read replicas para consultas pesadas
- Connection pooling (SQLAlchemy)
- Paginación en todos los listados

**Caché:**
- Redis para timelines (opcional)
- Cache de perfiles de usuario frecuentes
- Cache de contadores (likes, followers)
- TTL configurables por tipo de dato
- Invalidación inteligente

**Backend:**
- Diseño stateless (JWT)
- Async/await en operaciones I/O
- Rate limiting por usuario y IP
- CDN para assets estáticos (imágenes)
- Compresión de respuestas (gzip)
- Horizontal scaling ready

**Base de Datos - Optimizaciones:**
```sql
-- Índices críticos
CREATE INDEX idx_posts_user_created ON posts(user_id, created_at DESC);
CREATE INDEX idx_posts_created ON posts(created_at DESC);
CREATE INDEX idx_follows_follower ON follows(follower_id);
CREATE INDEX idx_follows_following ON follows(following_id);
CREATE INDEX idx_likes_post ON likes(post_id);
CREATE INDEX idx_likes_user ON likes(user_id);
CREATE INDEX idx_notifications_user_read ON notifications(user_id, read, created_at DESC);

-- Full-text search
CREATE INDEX idx_posts_content_fts ON posts USING gin(to_tsvector('spanish', content));
CREATE INDEX idx_users_search ON users USING gin(to_tsvector('spanish', username || ' ' || full_name));
```

**Monitoreo:**
- Métricas de performance (response time, throughput)
- Alertas en errores 5xx
- Monitoreo de uso de BD (conexiones, queries lentas)
- Logs centralizados
- APM (Application Performance Monitoring)

**Límites y Quotas:**
- Max 280 caracteres por post
- Max 4 imágenes por post
- Max 5000 follows por usuario
- Rate limits configurables
- Max tamaño de imagen: 5MB

---

## Próximos Pasos

¿Empezamos por la **Fase 1: Backend Base**?
Configuraremos:
1. Estructura básica de FastAPI
2. Conexión a PostgreSQL
3. Modelos de BD
4. Autenticación
5. Primer endpoint de prueba
