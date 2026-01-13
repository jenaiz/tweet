# API Specification - Twitter Clone

## Base URL
```
http://localhost:8000/api/v1
```

## Autenticación

**Header requerido para endpoints protegidos:**
```
Authorization: Bearer {jwt_token}
```

---

## 1. AUTENTICACIÓN

### Registro
```
POST /auth/register
Content-Type: application/json

{
  "email": "user@example.com",
  "username": "username",
  "password": "SecurePassword123!",
  "full_name": "Full Name"
}

Response 201:
{
  "id": "uuid",
  "email": "user@example.com",
  "username": "username",
  "access_token": "jwt_token",
  "token_type": "bearer"
}

Errores:
- 400: Email/username ya existe
- 422: Validación fallida
```

### Login
```
POST /auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "SecurePassword123!"
}

Response 200:
{
  "access_token": "jwt_token",
  "token_type": "bearer",
  "expires_in": 3600
}

Errores:
- 401: Credenciales inválidas
- 404: Usuario no encontrado
```

### Login Social (Gen\u00e9rico)
```
POST /auth/social
Content-Type: application/json

{
  "provider": "google",  // "google" | "apple" | "facebook" | etc.
  "id_token": "provider_id_token",
  "access_token": "provider_access_token",  // opcional
  "authorization_code": "auth_code",  // opcional (Apple)
  "user_identity": "provider_user_id"  // opcional (Apple)
}

Response 200:
{
  "access_token": "jwt_token",
  "token_type": "bearer",
  "expires_in": 3600,
  "is_new_user": false,
  "user": {
    "id": 1,
    "username": "johndoe",
    "email": "john@example.com",
    "social_providers": ["google", "apple"]
  }
}

Flujo:
1. Cliente obtiene token del proveedor (Google SDK, Apple Sign In, etc.)
2. Env\u00eda provider + token a backend
3. Backend Factory selecciona verificador correcto seg\u00fan provider
4. Verificador valida token con el proveedor
5. Backend crea/actualiza usuario y vincula cuenta social
6. Backend retorna JWT propio

Providers soportados:
- google: Requiere id_token
- apple: Requiere id_token, authorization_code, user_identity
- Extensible a: facebook, twitter, github, etc.

Errores:
- 400: Provider no soportado o token inv\u00e1lido
- 401: Verificaci\u00f3n con proveedor fall\u00f3
```

### OAuth Callback (Gen\u00e9rico - Web)
```
GET /auth/social/callback?provider={provider}&code=xxx&state=xxx

Redirect to: app://callback?token=jwt_token

Solo para web, mobile usa flujo nativo con SDK
```

### Desvincular Cuenta Social
```
DELETE /auth/social/unlink
Headers: Authorization: Bearer {token}
Content-Type: application/json

{
  "provider": "google"  // "google" | "apple" | "facebook" | etc.
}

Response 200:
{
  "message": "Social account unlinked successfully",
  "remaining_providers": ["apple"]
}

Errores:
- 400: No se puede desvincular el \u00fanico m\u00e9todo de login
- 404: Proveedor no vinculado
```

Response 200:
{
  "message": "Social account unlinked",
  "provider": "google"
}

Errores:
- 400: No puedes desvincular si no tienes password
- 404: Cuenta social no vinculada
```

### Refresh Token
```
POST /auth/refresh
Headers: Authorization: Bearer {refresh_token}

Response 200:
{
  "access_token": "new_jwt_token",
  "token_type": "bearer"
}
```

### Logout
```
POST /auth/logout
Headers: Authorization: Bearer {token}

Response 200:
{
  "message": "Logout successful"
}
```

---

## 2. USUARIOS

### Obtener Perfil
```
GET /users/{username}

Response 200:
{
  "id": "uuid",
  "username": "username",
  "email": "user@example.com",
  "full_name": "Full Name",
  "bio": "My bio",
  "avatar_url": "https://...",
  "banner_url": "https://...",
  "location": "City, Country",
  "website": "https://example.com",
  "followers_count": 150,
  "following_count": 75,
  "posts_count": 42,
  "created_at": "2024-01-01T00:00:00Z",
  "is_following": false,
  "is_follower": false
}

Errores:
- 404: Usuario no encontrado
```

### Actualizar Perfil
```
PUT /users/me
Headers: Authorization: Bearer {token}
Content-Type: application/json

{
  "full_name": "New Name",
  "bio": "New bio",
  "location": "New Location",
  "website": "https://newsite.com",
  "avatar": "base64_image_or_url",
  "banner": "base64_image_or_url"
}

Response 200: (perfil actualizado)

Errores:
- 401: No autenticado
- 422: Validación fallida
```

### Obtener Usuario por ID
```
GET /users/id/{user_id}

Response 200: (objeto usuario)
```

### Buscar Usuarios
```
GET /users/search?q=query&limit=10&offset=0

Response 200:
{
  "items": [
    { usuario1 },
    { usuario2 }
  ],
  "total": 45,
  "limit": 10,
  "offset": 0
}

Parámetros:
- q: término de búsqueda (requerido)
- limit: máximo de resultados (default 10, max 50)
- offset: para paginación (default 0)
```

---

## 3. FOLLOWERS/FOLLOWING

### Seguir Usuario
```
POST /users/{user_id}/follow
Headers: Authorization: Bearer {token}

Response 201:
{
  "id": "uuid",
  "follower_id": "uuid",
  "following_id": "uuid",
  "created_at": "2024-01-01T00:00:00Z"
}

Errores:
- 400: No puedes seguirte a ti mismo
- 404: Usuario no encontrado
- 409: Ya lo sigues
```

### Dejar de Seguir
```
DELETE /users/{user_id}/follow
Headers: Authorization: Bearer {token}

Response 204: (sin contenido)

Errores:
- 404: No lo sigues
```

### Listar Seguidores
```
GET /users/{user_id}/followers?limit=20&offset=0

Response 200:
{
  "items": [
    { usuario1 },
    { usuario2 }
  ],
  "total": 150,
  "limit": 20,
  "offset": 0
}
```

### Listar Seguidos
```
GET /users/{user_id}/following?limit=20&offset=0

Response 200:
{
  "items": [ usuarios ],
  "total": 75,
  "limit": 20,
  "offset": 0
}
```

---

## 4. POSTS

### Crear Post
```
POST /posts
Headers: Authorization: Bearer {token}
Content-Type: application/json

{
  "content": "Hello world! #flutter #python",
  "images": ["base64_image_1", "base64_image_2"],
  "reply_to_id": "uuid" // opcional, si es reply
}

Response 201:
{
  "id": "uuid",
  "user_id": "uuid",
  "content": "Hello world! #flutter #python",
  "images": ["https://..."],
  "created_at": "2024-01-01T00:00:00Z",
  "updated_at": "2024-01-01T00:00:00Z",
  "likes_count": 0,
  "replies_count": 0,
  "reposts_count": 0,
  "author": { usuario },
  "liked_by_me": false,
  "reposted_by_me": false
}

Errores:
- 400: Contenido vacío o muy largo
- 401: No autenticado
- 404: Post padre no existe (para replies)
```

### Obtener Post
```
GET /posts/{post_id}

Response 200: (objeto post con autor y contadores)

Errores:
- 404: Post no encontrado
```

### Editar Post
```
PUT /posts/{post_id}
Headers: Authorization: Bearer {token}
Content-Type: application/json

{
  "content": "Updated content"
}

Response 200: (post actualizado)

Errores:
- 403: No eres el dueño
- 404: Post no encontrado
```

### Eliminar Post
```
DELETE /posts/{post_id}
Headers: Authorization: Bearer {token}

Response 204: (sin contenido)

Errores:
- 403: No eres el dueño
- 404: Post no encontrado
```

### Obtener Replies de un Post
```
GET /posts/{post_id}/replies?limit=20&offset=0

Response 200:
{
  "items": [
    { post_reply_1 },
    { post_reply_2 }
  ],
  "total": 15,
  "limit": 20,
  "offset": 0
}

Errores:
- 404: Post no encontrado
```

---

## 5. INTERACCIONES

### Like a Post
```
POST /posts/{post_id}/like
Headers: Authorization: Bearer {token}

Response 201:
{
  "id": "uuid",
  "user_id": "uuid",
  "post_id": "uuid",
  "created_at": "2024-01-01T00:00:00Z"
}

Errores:
- 400: Ya diste like
- 404: Post no encontrado
```

### Remover Like
```
DELETE /posts/{post_id}/like
Headers: Authorization: Bearer {token}

Response 204: (sin contenido)

Errores:
- 404: No diste like
```

### Listar Likes de un Post
```
GET /posts/{post_id}/likes?limit=20&offset=0

Response 200:
{
  "items": [ usuarios ],
  "total": 42,
  "limit": 20,
  "offset": 0
}
```

### Repostear
```
POST /posts/{post_id}/repost
Headers: Authorization: Bearer {token}

Response 201:
{
  "id": "uuid",
  "user_id": "uuid",
  "original_post_id": "uuid",
  "created_at": "2024-01-01T00:00:00Z"
}

Errores:
- 400: Ya reposteaste
- 404: Post no encontrado
```

### Remover Repost
```
DELETE /posts/{post_id}/repost
Headers: Authorization: Bearer {token}

Response 204: (sin contenido)

Errores:
- 404: No reposteaste
```

---

## 6. TIMELINES

### Timeline Personal (Home)
```
GET /timeline/home?limit=20&offset=0
Headers: Authorization: Bearer {token}

Response 200:
{
  "items": [
    { post_1 },
    { post_2 }
  ],
  "total": 1500,
  "limit": 20,
  "offset": 0,
  "has_more": true
}

Retorna posts de usuarios que sigues + propios
```

### Timeline de Usuario
```
GET /timeline/user/{user_id}?limit=20&offset=0

Response 200:
{
  "items": [ posts_del_usuario ],
  "total": 42,
  "limit": 20,
  "offset": 0
}

Retorna solo posts de ese usuario
```

### Timeline de Exploración
```
GET /timeline/explore?limit=20&offset=0

Response 200:
{
  "items": [ posts_populares ],
  "total": 5000,
  "limit": 20,
  "offset": 0
}

Retorna posts populares, trending, nuevos
```

---

## 7. NOTIFICACIONES

### Obtener Notificaciones
```
GET /notifications?limit=20&offset=0&unread_only=false
Headers: Authorization: Bearer {token}

Response 200:
{
  "items": [
    {
      "id": "uuid",
      "user_id": "uuid",
      "actor_id": "uuid",
      "actor": { usuario },
      "post_id": "uuid",
      "type": "like|reply|repost|follow",
      "read": false,
      "created_at": "2024-01-01T00:00:00Z"
    }
  ],
  "total": 25,
  "limit": 20,
  "offset": 0,
  "unread_count": 5
}

Parámetros:
- unread_only: mostrar solo no leídas (default false)
```

### Marcar Notificación como Leída
```
PUT /notifications/{notification_id}/read
Headers: Authorization: Bearer {token}

Response 200:
{
  "id": "uuid",
  "read": true
}
```

### Marcar Todas como Leídas
```
PUT /notifications/read-all
Headers: Authorization: Bearer {token}

Response 200:
{
  "message": "All notifications marked as read"
}
```

---

## 8. BÚSQUEDA

### Búsqueda Global
```
GET /search?q=query&type=all&limit=20&offset=0

Response 200:
{
  "users": [
    { usuario1 },
    { usuario2 }
  ],
  "posts": [
    { post1 },
    { post2 }
  ],
  "hashtags": [
    { hashtag1 },
    { hashtag2 }
  ]
}

Parámetros:
- q: término de búsqueda (requerido)
- type: all|users|posts|hashtags (default: all)
- limit: máximo resultados (default 10, max 50)
- offset: paginación
```

### Buscar Usuarios
```
GET /search/users?q=query&limit=20&offset=0

Response 200:
{
  "items": [
    {
      "id": "uuid",
      "username": "username",
      "full_name": "Full Name",
      "avatar_url": "https://...",
      "bio": "User bio",
      "followers_count": 150,
      "is_following": false
    }
  ],
  "total": 45,
  "limit": 20,
  "offset": 0
}
```

### Buscar Posts
```
GET /search/posts?q=query&limit=20&offset=0

Response 200:
{
  "items": [
    { post_con_match }
  ],
  "total": 128,
  "limit": 20,
  "offset": 0
}

Usa full-text search en contenido de posts
```

### Buscar Hashtags
```
GET /search/hashtags?q=query&limit=20

Response 200:
{
  "items": [
    {
      "id": "uuid",
      "name": "flutter",
      "usage_count": 1250,
      "trending_score": 85.5
    }
  ],
  "total": 15
}
```

### Hashtags Trending
```
GET /trending/hashtags?limit=10

Response 200:
{
  "items": [
    {
      "name": "flutter",
      "usage_count": 1250,
      "recent_usage": 85,  // últimas 24h
      "trending_score": 92.3
    }
  ]
}

Retorna hashtags más usados en últimas 24-48h
```

### Posts Populares
```
GET /trending/posts?limit=20

Response 200:
{
  "items": [ posts_con_más_engagement ]
}

Retorna posts con más likes/replies/reposts recientes
```

---

## 9. MODERACIÓN

### Bloquear Usuario
```
POST /users/{user_id}/block
Headers: Authorization: Bearer {token}

Response 201:
{
  "id": "uuid",
  "blocker_id": "uuid",
  "blocked_id": "uuid",
  "created_at": "2024-01-01T00:00:00Z"
}

Efectos:
- No ver posts del usuario bloqueado
- Usuario bloqueado no puede seguirte
- No aparecer en búsquedas mutuas

Errores:
- 400: No puedes bloquearte a ti mismo
- 409: Ya lo tienes bloqueado
```

### Desbloquear Usuario
```
DELETE /users/{user_id}/block
Headers: Authorization: Bearer {token}

Response 204: (sin contenido)

Errores:
- 404: No lo tienes bloqueado
```

### Listar Usuarios Bloqueados
```
GET /users/blocked?limit=20&offset=0
Headers: Authorization: Bearer {token}

Response 200:
{
  "items": [ usuarios_bloqueados ],
  "total": 5,
  "limit": 20,
  "offset": 0
}
```

### Silenciar Usuario (Mute)
```
POST /users/{user_id}/mute
Headers: Authorization: Bearer {token}

Response 201:
{
  "id": "uuid",
  "muter_id": "uuid",
  "muted_id": "uuid",
  "created_at": "2024-01-01T00:00:00Z"
}

Efectos:
- No ver posts en timeline
- No recibir notificaciones
- Usuario no sabe que está silenciado

Errores:
- 400: No puedes silenciarte a ti mismo
- 409: Ya lo tienes silenciado
```

### Dejar de Silenciar
```
DELETE /users/{user_id}/mute
Headers: Authorization: Bearer {token}

Response 204: (sin contenido)
```

### Listar Usuarios Silenciados
```
GET /users/muted?limit=20&offset=0
Headers: Authorization: Bearer {token}

Response 200:
{
  "items": [ usuarios_silenciados ],
  "total": 12
}
```

### Reportar Post o Usuario
```
POST /reports
Headers: Authorization: Bearer {token}
Content-Type: application/json

{
  "reported_user_id": "uuid",  // opcional
  "reported_post_id": "uuid",  // opcional
  "reason": "spam|harassment|hate_speech|violence|fake_news|other",
  "details": "Descripción adicional del reporte"
}

Response 201:
{
  "id": "uuid",
  "reporter_id": "uuid",
  "reported_user_id": "uuid",
  "reported_post_id": "uuid",
  "reason": "spam",
  "details": "...",
  "status": "pending",
  "created_at": "2024-01-01T00:00:00Z"
}

Errores:
- 400: Debe reportar usuario o post
- 404: Usuario o post no existe
```

### Ver Mis Reportes
```
GET /reports?limit=20&offset=0
Headers: Authorization: Bearer {token}

Response 200:
{
  "items": [
    {
      "id": "uuid",
      "reported_user": { usuario },
      "reported_post": { post },
      "reason": "spam",
      "status": "pending|reviewed|resolved|rejected",
      "created_at": "2024-01-01T00:00:00Z"
    }
  ],
  "total": 3
}
```

### Ver Todos los Reportes (Admin)
```
GET /moderation/reports?status=pending&limit=50&offset=0
Headers: Authorization: Bearer {admin_token}

Response 200:
{
  "items": [ todos_los_reportes ],
  "total": 125,
  "pending_count": 45,
  "reviewed_count": 80
}

Parámetros:
- status: pending|reviewed|resolved|rejected|all

Errores:
- 403: No eres moderador/admin
```

### Tomar Acción en Reporte (Admin)
```
PUT /moderation/reports/{report_id}
Headers: Authorization: Bearer {admin_token}
Content-Type: application/json

{
  "action": "resolve|reject|warn_user|suspend_user|delete_post",
  "notes": "Notas del moderador"
}

Response 200:
{
  "id": "uuid",
  "status": "resolved",
  "action_taken": "warn_user",
  "moderator": { usuario_moderador },
  "notes": "...",
  "resolved_at": "2024-01-01T00:00:00Z"
}

Errores:
- 403: No eres moderador/admin
- 404: Reporte no encontrado
```

---

## Códigos de Error HTTP

| Código | Significado |
|--------|------------|
| 200 | OK - Exitoso |
| 201 | Created - Recurso creado |
| 204 | No Content - Exitoso pero sin contenido |
| 400 | Bad Request - Datos inválidos |
| 401 | Unauthorized - No autenticado |
| 403 | Forbidden - No autorizado |
| 404 | Not Found - Recurso no encontrado |
| 409 | Conflict - Conflicto (ej: ya existe) |
| 422 | Unprocessable Entity - Validación fallida |
| 429 | Too Many Requests - Rate limit excedido |
| 500 | Internal Server Error - Error del servidor |

---

## Rate Limiting

Límites por endpoint:
- Auth: 5 requests/minuto
- Posts (crear): 20 requests/hora
- API general: 300 requests/minuto

Headers de respuesta:
```
X-RateLimit-Limit: 300
X-RateLimit-Remaining: 299
X-RateLimit-Reset: 1640995200
```

---

## Validaciones

### Contraseña
- Mínimo 8 caracteres
- Al menos una mayúscula
- Al menos una minúscula
- Al menos un número

### Post
- Máximo 280 caracteres
- Mínimo 1 carácter
- Máximo 4 imágenes

### Username
- 3-30 caracteres
- Solo letras, números, guiones, guiones bajos
- Único en el sistema

### Email
- Formato válido
- Único en el sistema

### Reportes
- Reason debe ser uno de los tipos válidos
- Debe incluir reported_user_id o reported_post_id
- Details máximo 500 caracteres
