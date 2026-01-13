# Plan de Desarrollo - Twitter Clone

## Fase 1: Backend Base ✅ (Próxima)

### 1.1 Setup Inicial
- [ ] Crear estructura del proyecto FastAPI
- [ ] Configurar PostgreSQL local
- [ ] Crear archivo `.env` con variables
- [ ] Setup de dependencias (requirements.txt)
- [ ] Configurar Alembic para migraciones

### 1.2 Modelos de Base de Datos
- [ ] Modelo `User` (email, username, password_hash)
- [ ] Modelo `Profile` (bio, avatar, banner, contadores)
- [ ] Modelo `Post` (content, user_id, timestamps)
- [ ] Modelo `Follow` (follower_id, following_id)
- [ ] Crear índices en campos de búsqueda

### 1.3 Autenticación
- [ ] Configurar JWT
- [ ] Endpoint POST `/auth/register`
- [ ] Endpoint POST `/auth/login`
- [ ] Endpoint POST `/auth/refresh`
- [ ] Middleware de autenticación
- [ ] Hash de contraseñas con bcrypt
- [ ] Tests de autenticación
- [ ] Commit: "feat: implement JWT authentication"

### 1.3b OAuth2 Social Login (Genérico - Extensible)
- [ ] Instalar dependencias OAuth: google-auth, python-jose, PyJWT, httpx
- [ ] Configurar variables de entorno (Google, Apple, etc.)
- [ ] Crear Strategy Pattern: `OAuthProviderInterface` (abstract)
- [ ] Implementar `GoogleOAuthProvider` (verifica id_token con google-auth)
- [ ] Implementar `AppleOAuthProvider` (verifica JWT con claves públicas)
- [ ] Implementar `OAuthProviderFactory` (instancia provider correcto)
- [ ] Modelo `SocialAuth` (user_id, provider, provider_user_id, tokens)
- [ ] Endpoint POST `/auth/social` (genérico con parámetro provider)
- [ ] Endpoint GET `/auth/social/callback` (callback web genérico)
- [ ] Endpoint DELETE `/auth/social/unlink` (desvincular con parámetro provider)
- [ ] Crear usuario automáticamente si no existe
- [ ] Vincular cuenta social a usuario existente
- [ ] Validar provider soportado antes de procesar
- [ ] Tests unitarios para cada provider
- [ ] Tests de integración para endpoints OAuth con múltiples providers
- [ ] Documentar cómo agregar nuevos providers (README)
- [ ] Commit: "feat: implement generic OAuth2 social login (extensible)"

### 1.4 APIs de Usuarios
- [ ] GET `/users/{username}` - Obtener perfil
- [ ] PUT `/users/me` - Actualizar perfil
- [ ] GET `/users/search` - Buscar usuarios
- [ ] POST `/users/{id}/follow` - Seguir
- [ ] DELETE `/users/{id}/follow` - Dejar de seguir
- [ ] GET `/users/{id}/followers` - Listar seguidores
- [ ] GET `/users/{id}/following` - Listar seguidos

### 1.5 APIs de Posts
- [ ] POST `/posts` - Crear post
- [ ] GET `/posts/{id}` - Obtener post
- [ ] PUT `/posts/{id}` - Editar post
- [ ] DELETE `/posts/{id}` - Eliminar post (soft delete)
- [ ] GET `/timeline/user/{id}` - Posts de usuario
- [ ] GET `/timeline/explore` - Posts populares

### 1.6 Testing
- [ ] Tests unitarios para servicios
- [ ] Tests de integración para APIs
- [ ] Coverage mínimo 70%

**Entregables:**
- Backend corriendo en `localhost:8000`
- Documentación con swagger en `/docs`
- Todos los endpoints funcionando
- Base de datos en PostgreSQL

---

## Fase 2: Frontend Base ✅ (Después de Fase 1)

### 2.1 Setup Inicial Flutter
- [ ] Crear proyecto Flutter
- [ ] Configurar Riverpod
- [ ] Configurar estructura de carpetas
- [ ] Setup de ambiente (.env)
- [ ] Configurar API client

### 2.2 Autenticación (UI)
- [ ] Splash screen (inicialización)
- [ ] Pantalla de Login
- [ ] Pantalla de Registro
- [ ] Validación de formularios
- [ ] Almacenamiento seguro del token
- [ ] Manejo de sesión
- [ ] Tests de auth UI
- [ ] Commit: "feat: authentication screens"

### 2.2b OAuth2 Social Login UI (Genérico - Extensible)
- [ ] Instalar paquetes: google_sign_in, sign_in_with_apple
- [ ] Configurar Google Sign In (Android: build.gradle, iOS: Info.plist)
- [ ] Configurar Apple Sign In (iOS: Capabilities, Info.plist)
- [ ] Crear Strategy Pattern: `OAuthProviderInterface` (abstract)
- [ ] Implementar `GoogleAuthService` con OAuthProviderInterface
- [ ] Implementar `AppleAuthService` con OAuthProviderInterface
- [ ] Implementar `OAuthProviderFactory` (instancia service correcto)
- [ ] Diseño de botones según brand guidelines de cada provider
- [ ] Lista dinámica de botones OAuth desde configuración
- [ ] Botón "Continuar con Google" (Material Design)
- [ ] Botón "Continuar con Apple" (HIG)
- [ ] Obtener tokens de SDKs nativos
- [ ] Enviar a backend POST /auth/social con provider + token
- [ ] Manejar respuesta y guardar JWT en secure storage
- [ ] Pantalla de configuración: mostrar providers vinculados
- [ ] Vincular nuevo provider desde settings
- [ ] Desvincular provider con confirmación (validar que no sea el único)
- [ ] Error handling unificado para todos los providers
- [ ] Loading states consistentes
- [ ] Tests de integración para flujos OAuth con múltiples providers
- [ ] Documentar cómo agregar nuevos providers (README)
- [ ] Commit: "feat: generic OAuth2 social login UI (extensible)"

### 2.3 Timeline Principal
- [ ] Pantalla Home con timeline
- [ ] Card de post personalizada
- [ ] Avatar circular de usuario
- [ ] Contador de likes/replies/reposts
- [ ] Pull-to-refresh
- [ ] Infinite scroll (paginación)

### 2.4 Crear Posts
- [ ] Pantalla/diálogo de composición
- [ ] Input de texto con límite (280 caracteres)
- [ ] Contador dinámico
- [ ] Botón de envío

### 2.5 Perfil de Usuario
- [ ] Pantalla de perfil
- [ ] Header con avatar, banner
- [ ] Estadísticas (posts, followers, following)
- [ ] Botón de seguir/dejar de seguir
- [ ] Posts del usuario
- [ ] Link a editar perfil (propio)

### 2.6 State Management
- [ ] Riverpod providers para auth
- [ ] Riverpod providers para posts
- [ ] Riverpod providers para usuarios
- [ ] Manejo de errores
- [ ] Estados de loading

**Entregables:**
- App Flutter corriendo
- Flujo de login/registro completo
- Timeline visible y funcional
- Crear posts funcional
- Perfil de usuario visible

---

## Fase 3: Interacciones ✅ (Después de Fase 2)

### 3.1 Backend - Likes
- [ ] Modelo `Like`
- [ ] POST `/posts/{id}/like` - Dar like
- [ ] DELETE `/posts/{id}/like` - Remover like
- [ ] GET `/posts/{id}/likes` - Listar likers
- [ ] Actualizar contador de likes en post
- [ ] Crear notificación de like

### 3.2 Backend - Replies/Hilos
- [ ] Modelo `Reply` (hereda de Post)
- [ ] POST `/posts/{id}/reply` - Crear reply
- [ ] GET `/posts/{id}/replies` - Obtener hilos
- [ ] Mantener estructura de hilos (parent_id)
- [ ] Crear notificación de reply

### 3.3 Backend - Reposts
- [ ] Modelo `Repost`
- [ ] POST `/posts/{id}/repost` - Repostear
- [ ] DELETE `/posts/{id}/repost` - Remover repost
- [ ] GET `/posts/{id}/reposts` - Listar reposteadores
- [ ] Actualizar contador de reposts
- [ ] Crear notificación de repost

### 3.4 Backend - Hashtags y Menciones
- [ ] Modelo `Hashtag`
- [ ] Modelo `Mention`
- [ ] Parser de contenido para #hashtag y @usuario
- [ ] Extraer hashtags en crear post
- [ ] Extraer menciones en crear post
- [ ] GET `/hashtags/{name}/posts` - Posts por hashtag

### 3.5 Backend - Notificaciones
- [ ] Modelo `Notification`
- [ ] GET `/notifications` - Obtener notificaciones
- [ ] PUT `/notifications/{id}/read` - Marcar como leída
- [ ] Crear notificaciones automáticamente

### 3.6 Frontend - Likes
- [ ] Botón de like en card
- [ ] Animación de like
- [ ] Contador dinámico
- [ ] Pantalla de likers

### 3.7 Frontend - Replies
- [ ] Visualizar replies en timeline
- [ ] Diálogo de reply con context del post padre
- [ ] Visualizar estructura de hilos
- [ ] Pantalla de detalle de hilo

### 3.8 Frontend - Reposts
- [ ] Botón de repost
- [ ] Indicador visual de reposteado
- [ ] Contador dinámico

### 3.9 Frontend - Hashtags y Menciones
- [ ] Detectar y colorear hashtags
- [ ] Detectar y colorear menciones
- [ ] Links a hashtag pages
- [ ] Links a perfil de usuario
- [ ] Búsqueda por hashtag

### 3.10 Frontend - Notificaciones
- [ ] Pantalla de notificaciones
- [ ] Badge de notificaciones no leídas
- [ ] Marcar como leída

**Entregables:**
- Sistema de likes completamente funcional
- Replies y hilos funcionando
- Reposts operativos
- Hashtags y menciones en funcionamiento
- Notificaciones básicas

---

## Fase 4: Features Avanzados ✅ (Después de Fase 3)

### 4.1 Búsqueda Avanzada
- [ ] Backend: Full-text search en posts (PostgreSQL)
- [ ] Backend: GET /search endpoint (búsqueda global)
- [ ] Backend: GET /search/posts endpoint
- [ ] Backend: GET /search/hashtags endpoint
- [ ] Backend: GET /trending/hashtags endpoint
- [ ] Backend: GET /trending/posts endpoint
- [ ] Backend: Índices full-text optimizados
- [ ] Frontend: Pantalla de búsqueda unificada
- [ ] Frontend: Tabs para usuarios/posts/hashtags
- [ ] Frontend: Resultados en tiempo real (debounce)
- [ ] Frontend: Historial de búsquedas (Hive)
- [ ] Frontend: Trending section
- [ ] Tests completos
- [ ] Commit: "feat: advanced search functionality"

### 4.2 Moderación y Seguridad
- [ ] Backend: Modelo Block
- [ ] Backend: Modelo Mute
- [ ] Backend: Modelo Report
- [ ] Backend: Modelo ModerationAction
- [ ] Backend: POST /users/{id}/block endpoint
- [ ] Backend: DELETE /users/{id}/block endpoint
- [ ] Backend: GET /users/blocked endpoint
- [ ] Backend: POST /users/{id}/mute endpoint
- [ ] Backend: DELETE /users/{id}/mute endpoint
- [ ] Backend: GET /users/muted endpoint
- [ ] Backend: POST /reports endpoint
- [ ] Backend: GET /reports endpoint
- [ ] Backend: GET /moderation/reports endpoint (admin)
- [ ] Backend: PUT /moderation/reports/{id} endpoint (admin)
- [ ] Backend: Filtros en timeline (no mostrar bloqueados/silenciados)
- [ ] Frontend: Botón de bloquear en perfil
- [ ] Frontend: Botón de silenciar en perfil
- [ ] Frontend: Lista de usuarios bloqueados
- [ ] Frontend: Lista de usuarios silenciados
- [ ] Frontend: Reportar post (menú contextual)
- [ ] Frontend: Reportar usuario (perfil)
- [ ] Frontend: Pantalla de mis reportes
- [ ] Frontend: Panel de moderación (admin)
- [ ] Tests de moderación
- [ ] Commit: "feat: moderation system (block, mute, reports)"

### 4.3 Imágenes
- [ ] Backend: Upload de imágenes
- [ ] Backend: Almacenamiento en S3 o local
- [ ] Backend: Compresión y resizing
- [ ] Frontend: Gallery picker para imágenes
- [ ] Frontend: Preview de imágenes
- [ ] Tests
- [ ] Commit: "feat: image upload and handling"

### 4.4 Caché y Optimizaciones
- [ ] Redis para caché de datos frecuentes
- [ ] Caché de timelines
- [ ] Invalidación inteligente de caché
- [ ] Optimizar queries con índices
- [ ] Connection pooling en BD
- [ ] Compression de respuestas (gzip)
- [ ] Tests de performance
- [ ] Commit: "feat: caching and optimization"

### 4.5 Escalabilidad
- [ ] Documentación de arquitectura escalable
- [ ] Read replicas (documentación)
- [ ] Load balancing (documentación)
- [ ] Monitoreo de queries lentas
- [ ] CDN setup para imágenes (documentación)
- [ ] Horizontal scaling guide
- [ ] Load testing
- [ ] Stress testing
- [ ] Performance benchmarks
- [ ] Commit: "docs: scalability architecture"

### 4.6 Validaciones Avanzadas
- [ ] Validar duplicados de post
- [ ] Rate limiting en creación de posts
- [ ] Prevenir spam
- [ ] Validación de contenido (palabras prohibidas)
- [ ] Tests
- [ ] Commit: "feat: advanced validations and security"

### 4.7 Temas e Internacionalización
- [ ] Dark mode / Light mode
- [ ] Soporte para múltiples idiomas
- [ ] Localización de fechas
- [ ] Tests
- [ ] Commit: "feat: themes and internationalization"

### 4.8 Testing Completo
- [ ] Tests unitarios (90%+ coverage)
- [ ] Tests de integración
- [ ] Tests E2E en Flutter
- [ ] Testing de performance

### 4.7 Documentación
- [ ] OpenAPI/Swagger documentation
- [ ] Guía de contribución
- [ ] Setup local documentation
- [ ] Deployment guide

### 4.8 Deployment y DevOps
- [ ] Docker para backend
- [ ] CI/CD pipeline (GitHub Actions)
- [ ] Deployment en producción
- [ ] Monitoreo y logs
- [ ] Backups automáticos

---

## Hitos Importantes

| Hito | Descripción | Fase |
|------|-------------|------|
| **Sprint 0** | Setup y boilerplate | 1 |
| **Sprint 1** | Auth + Usuarios | 1 |
| **Sprint 2** | Posts y Timeline | 1 |
| **Sprint 3** | UI básica | 2 |
| **Sprint 4** | Auth UI | 2 |
| **Sprint 5** | Timeline UI | 2 |
| **Sprint 6** | Likes y Replies (backend) | 3 |
| **Sprint 7** | Likes y Replies (frontend) | 3 |
| **Sprint 8** | Reposts y Notificaciones | 3 |
| **Sprint 9** | Features avanzados | 4 |
| **Sprint 10** | Testing y QA | 4 |
| **Sprint 11** | Deployment | 4 |

---

## Estándares de Código

### Backend (Python)
```
- PEP 8 style guide
- Type hints obligatorios
- Docstrings en funciones
- Tests con pytest
- Linting con flake8/pylint
- Formatting con black
```

### Frontend (Flutter)
```
- Google Dart Style Guide
- Análisis estático con analyzer
- Tests con flutter test
- Formatting con dartfmt
- Comentarios en widgets complejos
```

---

## Checklist de Calidad

- [ ] Código con style guide
- [ ] Tests con >70% coverage
- [ ] Sin warnings en lint
- [ ] Documentación actualizada
- [ ] README con instrucciones
- [ ] .env.example con variables necesarias
- [ ] No secretos en el código
- [ ] Git history limpio con commits descriptivos

---

## Próximos Pasos Inmediatos

### AHORA:
1. Revisar y confirmar esta arquitectura ✅
2. Decidir qué fase empezar primero

### INMEDIATAMENTE DESPUÉS:
1. Crear estructura base del backend
2. Configurar PostgreSQL
3. Crear modelos de BD
4. Implementar autenticación

¿Empezamos con la **Fase 1.1 (Setup Inicial del Backend)**?
