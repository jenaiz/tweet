# 🐦 Twitter Clone

Aplicación social tipo Twitter con arquitectura moderna, separando completamente frontend y backend.

## Características

✨ **Gestión de Usuarios**
- Autenticación segura con JWT
- Perfiles de usuario personalizables
- Sistema de seguidores

📝 **Posts y Contenido**
- Crear posts cortos (máx 280 caracteres)
- Soporte para hashtags y menciones
- Imágenes opcionales
- Respuestas y hilos

❤️ **Interacciones**
- Likes en posts
- Replies (respuestas)
- Reposts (compartir contenido)
- Notificaciones en tiempo real

🏠 **Timelines**
- Timeline personal (posts de seguidos)
- Timeline de exploración
- Timeline de usuario individual

---

## Estructura del Proyecto

```
tweet/
├── backend/              # Python FastAPI + PostgreSQL
├── frontend/             # Flutter (iOS + Android)
├── docs/                 # Documentación
│   ├── ARCHITECTURE.md   # Diseño completo del sistema
│   └── API.md           # Especificación de APIs (por crear)
└── README.md
```

---

## Tecnologías

### Backend 🐍
- **FastAPI** - Framework web moderno y rápido
- **SQLAlchemy** - ORM para Python
- **PostgreSQL** - Base de datos relacional
- **Pydantic** - Validación de datos
- **JWT** - Autenticación
- **Redis** (opcional) - Cache

### Frontend 📱
- **Flutter** - UI multiplataforma (iOS + Android)
- **Riverpod** - State management
- **dio** - HTTP client
- **Hive** - Local storage

---

## Documentación

📚 [Arquitectura Completa](docs/ARCHITECTURE.md) - Diseño de sistema, modelos de datos, APIs

---

## Fases de Desarrollo

- **Fase 1**: Backend base (autenticación, CRUD)
- **Fase 2**: Frontend base (UI principal, login, timeline)
- **Fase 3**: Interacciones (likes, replies, reposts)
- **Fase 4**: Features avanzados (notificaciones, búsqueda, optimizaciones)

---

**¡Empecemos a construir! 🚀**
