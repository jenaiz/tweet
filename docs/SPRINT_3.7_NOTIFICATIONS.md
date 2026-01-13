# 🔔 Sistema de Notificaciones (Sprint 3.7)

## Descripción

Sistema completo de notificaciones en tiempo real que alerta a los usuarios sobre interacciones relevantes en la plataforma.

## ✅ Características Implementadas

### Backend

#### Modelo de Datos
- **Tabla `notifications`** con los siguientes campos:
  - `id`: Identificador único
  - `user_id`: Usuario que recibe la notificación
  - `type`: Tipo de notificación (enum)
  - `content`: Mensaje descriptivo
  - `related_post_id`: ID del post relacionado (opcional)
  - `related_user_id`: ID del usuario que generó la acción
  - `is_read`: Estado de lectura
  - `created_at`: Timestamp de creación

#### Tipos de Notificaciones
1. **LIKE**: Alguien dio like a tu post
2. **REPLY**: Alguien respondió a tu post
3. **REPOST**: Alguien reposteó tu post (preparado para futuro)
4. **FOLLOW**: Alguien te siguió
5. **MENTION**: Alguien te mencionó en un post

#### API Endpoints
```
GET    /api/v1/notifications/           # Lista de notificaciones
PUT    /api/v1/notifications/{id}/read  # Marcar una como leída
POST   /api/v1/notifications/read-all   # Marcar todas como leídas
GET    /api/v1/notifications/stats      # Estadísticas (total, no leídas)
DELETE /api/v1/notifications/{id}       # Eliminar notificación
```

#### Parámetros de Query
- `skip`: Offset para paginación (default: 0)
- `limit`: Número de resultados (default: 50)
- `unread_only`: Filtrar solo no leídas (default: false)

#### Creación Automática
Las notificaciones se crean automáticamente cuando:
- Un usuario da like a tu post (`like_service.py`)
- Un usuario te sigue (`follow_service.py`)
- Un usuario responde a tu post (`post_service.py`)
- Un usuario te menciona (@username) en un post (`post_service.py`)

**Protección**: No se crean notificaciones para acciones propias (self-notifications).

### Frontend (Flutter)

#### Componentes
1. **NotificationModel** (`lib/core/models/notification_model.dart`)
   - Modelo de datos con serialización JSON
   - Extensiones para UI (iconos, textos descriptivos)

2. **NotificationService** (`lib/features/notifications/services/notification_service.dart`)
   - Consumo de API REST
   - Manejo de errores con Dio

3. **NotificationsProvider** (`lib/features/notifications/providers/notifications_provider.dart`)
   - State management con Riverpod
   - Gestión de lista de notificaciones
   - Contador de no leídas
   - Paginación infinita

4. **NotificationsPage** (`lib/features/notifications/pages/notifications_page.dart`)
   - Lista de notificaciones con scroll infinito
   - Pull-to-refresh
   - Swipe-to-delete
   - Indicador visual de no leídas (punto azul)
   - Navegación a contenido relacionado
   - Estado vacío elegante

5. **Badge en AppBar** (Integrado en `HomePage`)
   - Icono de campana con contador
   - Badge rojo para no leídas
   - Muestra "99+" para >99 notificaciones
   - Actualización automática

## 🚀 Uso

### Backend

**Obtener notificaciones del usuario actual:**
```bash
curl -X GET "http://localhost:8000/api/v1/notifications/" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

**Marcar una notificación como leída:**
```bash
curl -X PUT "http://localhost:8000/api/v1/notifications/123/read" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

**Marcar todas como leídas:**
```bash
curl -X POST "http://localhost:8000/api/v1/notifications/read-all" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

**Obtener estadísticas:**
```bash
curl -X GET "http://localhost:8000/api/v1/notifications/stats" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### Frontend

**Acceder a notificaciones:**
1. Tocar el icono de campana en el AppBar
2. Ver el badge rojo con el número de notificaciones no leídas
3. Deslizar para eliminar notificaciones individuales
4. Tocar "Mark all as read" para marcar todas
5. Tocar una notificación para navegar al contenido relacionado

## 📁 Estructura de Archivos

### Backend
```
backend/
├── app/
│   ├── models/
│   │   └── notification.py              # Modelo SQLAlchemy
│   ├── schemas/
│   │   └── notification.py              # Schemas Pydantic
│   ├── services/
│   │   ├── notification_service.py      # Lógica de negocio
│   │   ├── like_service.py              # ✨ Integrado
│   │   ├── follow_service.py            # ✨ Integrado
│   │   └── post_service.py              # ✨ Integrado
│   └── api/
│       └── notifications.py             # Endpoints
└── alembic/
    └── versions/
        └── 7c968b36f766_add_notifications_table.py
```

### Frontend
```
frontend/
└── lib/
    ├── core/
    │   └── models/
    │       └── notification_model.dart
    └── features/
        ├── notifications/
        │   ├── pages/
        │   │   └── notifications_page.dart
        │   ├── providers/
        │   │   └── notifications_provider.dart
        │   └── services/
        │       └── notification_service.dart
        └── home/
            └── presentation/
                └── pages/
                    └── home_page.dart   # ✨ Badge integrado
```

## 🧪 Testing

### Backend
Las notificaciones se crean automáticamente al:
1. Crear un post que responde a otro
2. Mencionar a un usuario en un post
3. Dar like a un post
4. Seguir a un usuario

**Verificar creación:**
```bash
# Crear un post con mención
POST /api/v1/posts
{
  "content": "Hola @username, esto es una prueba!"
}

# Verificar notificación creada
GET /api/v1/notifications/
```

### Frontend
1. Abrir la app y generar interacciones
2. Verificar que aparece el badge rojo con el contador
3. Entrar a la página de notificaciones
4. Probar pull-to-refresh
5. Probar swipe-to-delete
6. Marcar todas como leídas
7. Verificar navegación al tocar notificaciones

## 🔄 Migración de Base de Datos

La migración de Alembic ya está aplicada:
```bash
cd backend
alembic current
# Output: 7c968b36f766 (head)
```

Para aplicar en otro entorno:
```bash
alembic upgrade head
```

## 📊 Índices de Base de Datos

Se crearon índices para optimizar queries:
- `ix_notifications_id` en `id`
- `ix_notifications_user_id` en `user_id`
- `ix_notifications_type` en `type`
- `ix_notifications_is_read` en `is_read`

## 🎯 Próximos Pasos

- [ ] Notificaciones en tiempo real con WebSockets
- [ ] Notificaciones push (Firebase/OneSignal)
- [ ] Preferencias de notificaciones por usuario
- [ ] Agrupar notificaciones similares
- [ ] Sonido/vibración en notificaciones
- [ ] Tests unitarios e integración

## 📝 Commits

- Backend: `ed66fef` - feat: Sprint 3.7 - Backend notifications system
- Frontend: `2e03472` - feat: Sprint 3.7 - Frontend notifications system
- Docs: `8c6cb70` - docs: Mark Sprint 3.7 (Notifications) as complete
