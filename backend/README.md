# Backend - Twitter Clone

API REST construida con FastAPI y PostgreSQL.

## 📋 Características

- ✅ Autenticación JWT
- ✅ Gestión de usuarios y perfiles
- ✅ CRUD de posts
- ✅ Sistema de seguidores
- ✅ Likes, replies y reposts
- ✅ Timeline personal
- ✅ Notificaciones
- ✅ Búsqueda de usuarios
- ✅ Rate limiting
- ✅ Documentación automática (Swagger)

## 🛠 Stack Tecnológico

- **FastAPI** - Framework web asincrónico
- **SQLAlchemy 2.0** - ORM para Python
- **PostgreSQL** - Base de datos relacional
- **Pydantic v2** - Validación de datos
- **JWT** - Autenticación stateless
- **bcrypt** - Hashing de contraseñas
- **pytest** - Testing
- **Alembic** - Migraciones de BD

## 🚀 Inicio Rápido

### Requisitos Previos

- Python 3.11+
- PostgreSQL 12+
- pip o poetry

### Instalación

1. **Clonar el proyecto** (si no lo has hecho)
```bash
cd backend
```

2. **Crear entorno virtual**
```bash
python -m venv venv
source venv/bin/activate  # En Windows: venv\Scripts\activate
```

3. **Instalar dependencias**
```bash
pip install -r requirements.txt
```

4. **Configurar variables de entorno**
```bash
cp .env.example .env
# Editar .env con tus valores
```

Variables necesarias en `.env`:
```
DATABASE_URL=postgresql://user:password@localhost/tweet_db
SECRET_KEY=your-secret-key-min-32-chars
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=60
REFRESH_TOKEN_EXPIRE_DAYS=7

# OAuth2 (opcional para desarrollo inicial)
GOOGLE_CLIENT_ID=your-google-client-id.apps.googleusercontent.com
GOOGLE_CLIENT_SECRET=your-google-client-secret
APPLE_CLIENT_ID=com.yourapp.service
APPLE_TEAM_ID=your-apple-team-id
APPLE_KEY_ID=your-apple-key-id
APPLE_PRIVATE_KEY_PATH=/path/to/AuthKey_XXX.p8
```

5. **Crear base de datos**
```bash
# Si la BD no existe
createdb tweet_db
```

6. **Ejecutar migraciones**
```bash
alembic upgrade head
```

7. **Iniciar servidor**
```bash
python -m uvicorn app.main:app --reload
```

Servidor disponible en: `http://localhost:8000`
Documentación (Swagger): `http://localhost:8000/docs`

## 📁 Estructura del Proyecto

```
backend/
├── app/
│   ├── api/              # Rutas de API
│   ├── models/           # Modelos SQLAlchemy
│   ├── schemas/          # Modelos Pydantic
│   ├── services/         # Lógica de negocio
│   ├── utils/            # Funciones auxiliares
│   ├── middleware/       # Custom middleware
│   ├── core/             # Configuración central
│   ├── main.py           # Punto de entrada
│   ├── config.py         # Configuración
│   └── database.py       # Conexión DB
├── migrations/           # Migraciones Alembic
├── tests/               # Tests unitarios e integración
├── requirements.txt     # Dependencias
├── .env.example        # Ejemplo de variables
└── README.md           # Este archivo
```

## 📚 API Endpoints

### Autenticación
- `POST /api/v1/auth/register` - Registrar usuario
- `POST /api/v1/auth/login` - Login tradicional
- `POST /api/v1/auth/google` - Login con Google
- `POST /api/v1/auth/apple` - Login con Apple
- `POST /api/v1/auth/refresh` - Refresh token
- `DELETE /api/v1/auth/social/{provider}` - Desvincular cuenta social

### Usuarios
- `GET /api/v1/users/{username}` - Obtener perfil
- `PUT /api/v1/users/me` - Actualizar perfil
- `GET /api/v1/users/search?q=query` - Buscar usuarios
- `POST /api/v1/users/{id}/follow` - Seguir usuario
- `DELETE /api/v1/users/{id}/follow` - Dejar de seguir

### Posts
- `POST /api/v1/posts` - Crear post
- `GET /api/v1/posts/{id}` - Obtener post
- `PUT /api/v1/posts/{id}` - Editar post
- `DELETE /api/v1/posts/{id}` - Eliminar post

### Timelines
- `GET /api/v1/timeline/home` - Timeline personal
- `GET /api/v1/timeline/user/{id}` - Posts de usuario
- `GET /api/v1/timeline/explore` - Timeline global

Ver [API.md](../docs/API.md) para especificación completa.

## 🧪 Testing

Ejecutar todos los tests:
```bash
pytest
```

Con cobertura:
```bash
pytest --cov=app
```

Tests específicos:
```bash
pytest tests/unit/test_auth.py
pytest tests/integration/test_posts_api.py
```

## 🔒 Seguridad

- ✅ Contraseñas hasheadas con bcrypt
- ✅ JWT con expiración
- ✅ CORS configurado
- ✅ Rate limiting
- ✅ Input validation (Pydantic)
- ✅ SQL injection protection (ORM)
- ✅ HTTPS en producción

## 📦 Dependencias Principales

```
FastAPI==0.104.0
SQLAlchemy==2.0.0
psycopg2-binary==2.9.0
pydantic==2.5.0
python-jose[cryptography]==3.3.0
bcrypt==4.1.0
python-dotenv==1.0.0
pytest==7.4.0
```

Ver `requirements.txt` para lista completa.

## 🚀 Deployment

### Docker

Construir imagen:
```bash
docker build -t tweet-backend .
```

Ejecutar contenedor:
```bash
docker run -p 8000:8000 --env-file .env tweet-backend
```

### Con Docker Compose (Recomendado)

```bash
docker-compose up -d
```

Esto inicia:
- FastAPI backend en puerto 8000
- PostgreSQL en puerto 5432

## 📝 Migraciones de Base de Datos

Crear nueva migración:
```bash
alembic revision --autogenerate -m "Descripción del cambio"
```

Aplicar migraciones:
```bash
alembic upgrade head
```

Revertir última migración:
```bash
alembic downgrade -1
```

## 🔧 Variables de Entorno

```env
# Database
DATABASE_URL=postgresql://user:password@localhost/tweet_db

# Security
SECRET_KEY=your-secret-key-at-least-32-characters
ALGORITHM=HS256

# Tokens
ACCESS_TOKEN_EXPIRE_MINUTES=60
REFRESH_TOKEN_EXPIRE_DAYS=7

# CORS
CORS_ORIGINS=http://localhost:3000,http://localhost:8080

# Environment
ENVIRONMENT=development  # development, staging, production

# Logging
LOG_LEVEL=INFO
```

## 🐛 Troubleshooting

### Error: "No se puede conectar a PostgreSQL"
```bash
# Verificar que PostgreSQL está corriendo
# En macOS:
brew services list

# En Linux:
sudo service postgresql status
```

### Error: "ModuleNotFoundError"
```bash
# Reinstalar dependencias
pip install -r requirements.txt
```

### Error: "Alembic migrations failed"
```bash
# Ver estado de migraciones
alembic current

# Reintentar upgrade
alembic upgrade head
```

## 📖 Documentación Adicional

- [Arquitectura Completa](../docs/ARCHITECTURE.md)
- [Especificación de API](../docs/API.md)
- [Decisiones Técnicas](../docs/TECHNICAL_DECISIONS.md)
- [Diagramas](../docs/ARCHITECTURE_DIAGRAMS.md)
- [Plan de Desarrollo](../docs/DEVELOPMENT_PLAN.md)

## 💡 Convenciones de Código

- PEP 8 para estilo
- Type hints obligatorios
- Docstrings en funciones públicas
- Nombres descriptivos en variables
- Imports organizados (stdlib, third-party, local)

## 📧 Contacto

Preguntas o sugerencias? Abre un issue en el repositorio.

---

**Ready to build! 🚀**
