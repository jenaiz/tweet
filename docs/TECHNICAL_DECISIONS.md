# Decisiones Técnicas - Twitter Clone

## Backend

### Framework: FastAPI vs Django

**Elegimos: FastAPI** ✅

**Razones:**
- ⚡ Más rápido que Django en performance
- 🚀 Documentación automática (Swagger/OpenAPI)
- 📝 Type hints nativos (mejor DX)
- 🔒 Seguridad robusta nativa
- 📦 Más ligero para microservicios
- 🎯 Perfecto para APIs REST puras

**Django** fue considerado por ORM incluido, pero FastAPI + SQLAlchemy es más flexible.

---

### Base de Datos: PostgreSQL

**Elegimos: PostgreSQL** ✅

**Razones:**
- 🔥 Excelente para relaciones complejas
- 🔍 Full-text search nativo
- 📊 Tipos de datos avanzados (JSON, arrays)
- ⚡ Performance con índices
- 🔐 ACID transactions
- 🆓 Open source y maduro
- 📈 Escalable horizontalmente

**Alternativas consideradas:**
- MongoDB: No necesitamos flexible schema
- SQLite: No es escalable para producción
- MySQL: PostgreSQL es superior en features

---

### ORM: SQLAlchemy 2.0

**Elegimos: SQLAlchemy 2.0** ✅

**Razones:**
- 🎯 Type hints completos
- 🔄 Async support
- 🧩 Flexible y potente
- 📚 Excelente documentación
- 🐍 De facto standard en Python
- 🚀 Compatible con FastAPI

**Query style:** Usar `select()` + `ScalarResult` (SQLAlchemy 2.0 style)

---

### Validación: Pydantic v2

**Elegimos: Pydantic v2** ✅

**Razones:**
- ⚡ 5x más rápido que v1
- 📝 Type hints con validación automática
- 🔄 Serialización JSON integrada
- 🛡️ Seguridad mejorada
- 📊 Mejor manejo de datos complejos

**Estructura:** Usar `BaseModel` para requests/responses

---

### Autenticación: JWT (Access + Refresh) + OAuth2 Genérico

**Elegimos: JWT con tokens de larga duración + OAuth2 genérico extensible** ✅

**Configuración JWT:**
```
Access Token: 1 hora
Refresh Token: 7 días
Secret Key: De .env (mínimo 32 caracteres)
Algorithm: HS256
```

**OAuth2 Social Login (Arquitectura Genérica):**
- **Endpoint único**: `POST /auth/social` con parámetro `provider`
- **Providers iniciales**: Google OAuth2, Apple Sign In
- **Extensible a**: Facebook, Twitter, GitHub, etc. sin cambios en endpoint
- **Arquitectura**: Strategy Pattern + Factory Pattern
  - `OAuthProviderInterface` - Interfaz abstracta
  - `GoogleOAuthProvider`, `AppleOAuthProvider` - Implementaciones
  - `OAuthProviderFactory` - Instancia provider correcto
- **Flow**: Authorization Code con PKCE (web), SDK nativo (mobile)
- **Almacenamiento**: provider + provider_user_id en tabla `social_auth`
- **Vinculación**: Un usuario puede tener múltiples providers

**Razones para OAuth2 Genérico:**
- 🚀 Mejor UX (1 clic vs formulario)
- 🔐 Seguridad delegada a providers
- ✅ Email verificado automáticamente
- 📱 Estándar en apps móviles
- 🎯 Aumento en conversión de registro
- 🔧 Fácil agregar nuevos providers (3 pasos backend, 4 pasos frontend)
- 📦 Código DRY y mantenible
- 🧪 Testing simplificado con interfaces

**Agregar nuevo provider:**
1. Backend: Crear clase implementando `OAuthProviderInterface`, registrar en Factory
2. Frontend: Crear service implementando `OAuthProviderInterface`, registrar en Factory
3. Sin cambios en endpoints, modelos, o base de datos

**No elegimos:**
- Sessions: No necesarias en API stateless
- API Keys: No son suficientemente seguras
- Endpoints específicos por provider: No escala bien

---

### Hashing de Contraseñas: bcrypt

**Elegimos: bcrypt** ✅

**Razones:**
- 🔐 Resistente a ataques de fuerza bruta
- ⏱️ Slow by design
- 📚 Estándar en la industria
- 🐍 Excelente librería `python-bcrypt`

**Round factor:** 12 (balance entre seguridad y speed)

---

### API Design: REST + JSON

**Elegimos: REST API con JSON** ✅

**Razones:**
- 📱 Fácil de consumir desde Flutter
- 🔗 Estándar de facto
- 🧩 Stateless y escalable
- 📚 Excelente tooling

**Estructura de respuestas:**
```json
{
  "status": "success|error",
  "data": { ... },
  "error": { "code": "...", "message": "..." }
}
```

**No elegimos:**
- GraphQL: Más complejo para este caso
- gRPC: No es necesario para un cliente público

---

### Paginación

**Elegimos: Offset + Limit** ✅

```
GET /posts?limit=20&offset=0
```

**Razones:**
- 📱 Fácil para clientes
- 📊 Bueno para exploradores
- 📈 Se puede mantener al refrescar

**Alternativas consideradas:**
- Cursor-based: Más eficiente pero más complejo
- Page-based: Similar a offset/limit

---

### Logging

**Elegimos: Python logging + structlog** ✅

**Niveles:**
```
DEBUG: Info de desarrollo
INFO: Eventos importantes
WARNING: Situaciones inesperadas
ERROR: Errores que deben investigarse
CRITICAL: Sistema en riesgo
```

---

### Testing: pytest

**Elegimos: pytest** ✅

**Stack:**
- `pytest`: Test runner
- `pytest-asyncio`: Para tests async
- `pytest-cov`: Coverage
- `httpx`: Para tests de API

**Estructura:**
```
tests/
├── unit/       (sin DB)
├── integration/ (con DB)
└── conftest.py (fixtures)
```

**Cobertura mínima:** 70%

---

### Migraciones BD: Alembic

**Elegimos: Alembic** ✅

**Razones:**
- 🔄 Compatible con SQLAlchemy
- 📜 Control de versiones de schema
- 🔙 Rollback automático
- 📝 Cambios en Python

**Workflow:**
```bash
alembic revision --autogenerate -m "Descripción"
alembic upgrade head
```

---

### Rate Limiting

**Elegimos: Redis + Slowapi** ✅

**Límites por defecto:**
- Auth endpoints: 5 req/minuto
- Post creation: 20 req/hora
- API general: 300 req/minuto

---

### CORS

**Configuración:**
```python
allow_origins = ["http://localhost:*", "https://yourdomain.com"]
allow_credentials = True
allow_methods = ["*"]
allow_headers = ["*"]
```

---

## Frontend (Flutter)

### State Management: Riverpod

**Elegimos: Riverpod** ✅

**Razones:**
- 🎯 Mejor que Provider
- ⚡ Compilación de código (riverpod_generator)
- 🔄 Testing friendly
- 📚 Excelente documentación
- 🧩 Flexible (family, select, etc.)

**Estructura:**
```dart
// Providers
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) => ...);

// En widgets
final auth = ref.watch(authProvider);
ref.read(authProvider.notifier).login(...);
```

**No elegimos:**
- Provider: Riverpod es más moderno
- GetX: Muy opinionado
- BLoC: Demasiado verbose para este proyecto

---

### HTTP Client: dio

**Elegimos: dio** ✅

**Razones:**
- 🔗 Interceptors nativos
- 📝 Request/response logging
- 🔄 Retry automático
- 📦 Muy popular en Flutter
- 🧩 Plugin para JWT

**Configuración:**
```dart
Dio(BaseOptions(
  baseUrl: 'http://localhost:8000/api/v1',
  connectTimeout: Duration(seconds: 30),
))
```

---

### Local Storage: Hive + flutter_secure_storage

**Elegimos: Hive + flutter_secure_storage** ✅

**División:**
- **Hive**: Datos públicos (posts, usuarios en caché)
- **flutter_secure_storage**: Tokens JWT y credenciales

**Razones:**
- ⚡ Hive es muy rápido
- 🔐 flutter_secure_storage usa Keychain/Keystore
- 📱 Acceso local sin BD

---

### Internacionalización: intl

**Elegimos: intl** ✅

**Setup:**
```dart
// pubspec.yaml
  generate: true

// l10n.yaml
  arb-dir: lib/l10n
  template-arb-file: app_en.arb
  output-localization-file: app_localizations.dart
```

**Idiomas iniciales:** Español e Inglés

---

### Tema: ThemeData + Provider

**Elegimos: ThemeData nativo + Riverpod** ✅

**Temas:**
- Light mode
- Dark mode
- Automático (según sistema)

---

### Navegación: go_router

**Elegimos: go_router** ✅

**Razones:**
- 🔗 URL-based navigation
- 📱 Mejor que Navigator 2.0
- 🔐 Redirección fácil
- 📚 Excelente para deep linking

**Rutas:**
```dart
GoRoute(
  path: '/posts/:postId',
  builder: (context, state) => PostDetailScreen(
    postId: state.pathParameters['postId']!,
  ),
)
```

---

### Testing: flutter_test + mockito

**Elegimos: flutter_test + mockito** ✅

**Niveles:**
- Unit tests (servicios, providers)
- Widget tests (widgets aislados)
- Integration tests (flujos completos)

---

### Código Quality: analyzer + dart_code_metrics

**Elegimos: analyzer + dart_code_metrics** ✅

**Reglas customizadas en analysis_options.yaml:**
```yaml
analyzer:
  errors:
    missing_required_param: error
    todo: ignore
```

---

### Formateo: dart format (nativo)

**Elegimos: dart format** ✅

```bash
dart format lib/
```

---

## DevOps

### Containerización: Docker

**Elegimos: Docker** ✅

**Backend:**
```dockerfile
FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install -r requirements.txt
COPY . .
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0"]
```

**Frontend:**
```dockerfile
FROM cirrusci/flutter:latest
WORKDIR /app
COPY . .
RUN flutter pub get
RUN flutter build apk
```

---

### CI/CD: GitHub Actions

**Elegimos: GitHub Actions** ✅

**Workflows:**
- Backend: Tests + Lint + Security scan
- Frontend: Tests + Build + Security scan

---

### Hosting (Futuro)

**Sugerencias:**
- Backend: Railway, Render, Heroku, AWS
- Base de datos: AWS RDS, Railway, Render
- Storage: AWS S3, GCS
- Frontend: App Store, Google Play

---

## Seguridad

### HTTPS + CORS
- ✅ Implementar en producción
- ✅ CORS restringido a dominio

### Contraseñas
- ✅ Mínimo 8 caracteres
- ✅ Complejidad requerida
- ✅ Hashing con bcrypt
- ✅ No almacenar en plaintext

### Tokens
- ✅ JWT con expiración
- ✅ Refresh tokens separados
- ✅ Almacenamiento seguro en Flutter
- ✅ Revocación de tokens

### Datos Sensibles
- ✅ Variables en .env
- ✅ No commitar secrets
- ✅ Logging sin datos sensibles
- ✅ Rate limiting

### SQL Injection
- ✅ Usar ORM (SQLAlchemy)
- ✅ Prepared statements
- ✅ Input validation

---

## Monitoreo (Futuro)

**Stack sugerido:**
- Sentry: Error tracking
- New Relic / DataDog: APM
- LogRocket: Frontend monitoring
- Prometheus: Metrics

---

## Versioning

**Semantic Versioning: MAJOR.MINOR.PATCH**

**API Versioning:**
```
/api/v1/...
/api/v2/...
```

---

## Documentación

- ✅ README en cada carpeta
- ✅ Docstrings en funciones
- ✅ OpenAPI/Swagger
- ✅ ARCHITECTURE.md
- ✅ DEVELOPMENT_PLAN.md
- ✅ API.md (esta)

---

Última actualización: Enero 2026
