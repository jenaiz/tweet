# Guía de Inicio Rápido - Twitter Clone

## 📚 Documentación Disponible

Antes de empezar a codificar, familiarízate con estos documentos en orden:

1. **[README.md](../README.md)** - Visión general del proyecto
2. **[ARCHITECTURE.md](ARCHITECTURE.md)** - Arquitectura completa del sistema
3. **[API.md](API.md)** - Especificación de endpoints REST
4. **[TECHNICAL_DECISIONS.md](TECHNICAL_DECISIONS.md)** - Por qué usamos cada tecnología
5. **[ARCHITECTURE_DIAGRAMS.md](ARCHITECTURE_DIAGRAMS.md)** - Diagramas visuales
6. **[DEVELOPMENT_PLAN.md](DEVELOPMENT_PLAN.md)** - Plan de desarrollo fase por fase
7. **[Backend README](../backend/README.md)** - Setup del backend
8. **[Frontend README](../frontend/README.md)** - Setup del frontend

## 🚀 Plan de Acción Inmediato

### Paso 1: Preparar Ambiente Local (15 min)

**Backend:**
```bash
# Instalar PostgreSQL si no está
brew install postgresql  # macOS
# o tu gestor de paquetes en Linux/Windows

# Iniciar PostgreSQL
brew services start postgresql

# Crear base de datos
createdb tweet_db

# Verificar conexión
psql -U postgres -d tweet_db
```

**Frontend:**
```bash
# Verificar Flutter está instalado
flutter --version

# Actualizar Flutter
flutter upgrade

# Obtener dependencias
cd frontend
flutter pub get
```

### Paso 2: Decidir Primera Fase

**Recomendación: Empezar con Fase 1 (Backend Base)**

¿Por qué?
- Frontend necesita Backend funcional para trabajar
- Backend es más simple de testear sin UI
- Podemos documentar APIs while building
- Frontend puede desarrollarse en paralelo después

### Paso 3: Decidir Primer Sprint

Si haces Fase 1, el orden sería:

```
1.1 Setup Inicial (1-2 horas)
    └─ Crear estructura, instalar deps, PostgreSQL OK

1.2 Modelos BD (2-3 horas)
    └─ Crear tablas User, Profile, Post, Follow

1.3 Autenticación (3-4 horas)
    └─ JWT, Login, Register, endpoints

1.4 APIs Usuarios (2-3 horas)
    └─ Get profile, update, search, follow

1.5 APIs Posts (2-3 horas)
    └─ CRUD posts, timeline

Total: ~12-15 horas para backend base funcional
```

## ✅ Checklist Pre-desarrollo

Antes de escribir código:

- [ ] Leer ARCHITECTURE.md completamente
- [ ] Entender flujo de autenticación
- [ ] Revisar API endpoints en API.md
- [ ] Decidir cual es tu primer sprint
- [ ] Configurar entorno local (PostgreSQL, Python, Flutter)
- [ ] Clonar/fork repositorio
- [ ] Crear rama feature (`git checkout -b feature/auth`)

## 🔥 Quick Start Simplificado

Si solo quieres empezar YA:

### Backend (5 minutos de lectura)

```bash
cd backend
python -m venv venv
source venv/bin/activate
pip install fastapi uvicorn sqlalchemy psycopg2-binary python-dotenv python-jose bcrypt
```

### Frontend (5 minutos)

```bash
cd frontend
flutter pub get
flutter run
```

## 🎯 Hitos Principales

```
Semana 1: Fase 1 (Backend Base)
├─ Sprint 0: Setup
├─ Sprint 1: Auth
└─ Sprint 2: Posts

Semana 2: Fase 2 (Frontend Base)
├─ Sprint 3: Setup + Auth UI
├─ Sprint 4: Home UI
└─ Sprint 5: Crear posts

Semana 3: Fase 3 (Interacciones)
├─ Sprint 6: Likes (backend)
├─ Sprint 7: Likes (frontend)
└─ Sprint 8: Replies + Reposts

Semana 4: Fase 4 (Avanzados)
├─ Sprint 9: Búsqueda + Hashtags
├─ Sprint 10: Testing
└─ Sprint 11: Deploy
```

## 🔧 Configuración Recomendada

### Editor de Código

**VSCode Extensions Recomendados:**

Backend (Python):
- Python
- Pylance
- Black Formatter
- Flake8
- SQLTools (PostgreSQL)

Frontend (Flutter):
- Dart
- Flutter
- Riverpod Snippets
- Flutter Awesome
- Material Color Utilities

### Git Workflow

Usar Git Flow simplificado:

```bash
# Crear rama de feature
git checkout -b feature/auth

# Hacer commits pequeños y descriptivos
git commit -m "feat: implement JWT authentication"

# Cuando esté ready
git push origin feature/auth
# Hacer pull request para review
```

## 📌 Notas Importantes

### Backend

1. **Modelos primero** - Diseña bien la BD antes de codificar
2. **Tests al mismo tiempo** - No dejes testing para el final
3. **Documentación** - Usa docstrings en funciones
4. **Validaciones** - Valida todo en Pydantic schemas
5. **Error handling** - Manejo consistente de errores

### Frontend

1. **Providers primero** - Diseña state management antes que UI
2. **Widgets reutilizables** - Evita duplicación
3. **Theme centralizado** - Color/tamaño en un archivo
4. **Assets organizados** - Carpeta estructura clara
5. **Testing importante** - Unit tests para lógica

## 💡 Consejos de Desarrollo

✅ **Haz:**
- Commits frecuentes con mensajes descriptivos
- Tests mientras desarrollas
- Documentar while building
- Branch por feature
- Code review antes de merge
- Usar .gitignore desde el inicio

❌ **No hagas:**
- Grandes commits sin descripción
- Dejar testing para el final
- Hardcodear URLs/tokens
- Pushear archivos .env
- Ignorar warnings de linter
- Features incompletas sin tests

## 🎓 Recursos Útiles

### Documentación Oficial

- FastAPI: https://fastapi.tiangolo.com/
- SQLAlchemy: https://docs.sqlalchemy.org/
- Flutter: https://flutter.dev/docs
- Riverpod: https://riverpod.dev/
- PostgreSQL: https://www.postgresql.org/docs/

### Tutorials

- FastAPI tutorial: https://fastapi.tiangolo.com/tutorial/
- Flutter codelabs: https://flutter.dev/codelabs
- SQL Basics: https://www.w3schools.com/sql/

## 🐛 Debugging

### Backend

```bash
# Ver logs detallados
uvicorn app.main:app --reload --log-level debug

# Conectar a PostgreSQL
psql -U postgres -d tweet_db

# Ver migraciones
alembic current
alembic history
```

### Frontend

```bash
# Verbose logging
flutter run -v

# Ver logs en tiempo real
flutter logs

# Debug en Android
flutter run --verbose --dart-define=Dart2jsMapUrl=true
```

## 🚦 Control de Calidad

Antes de "terminar" una feature:

```bash
# Backend
pytest --cov=app              # Coverage >70%
black app/                     # Formateo
flake8 app/                    # Linting
mypy app/                      # Type checking

# Frontend
dart analyze                   # Análisis
dart format lib/              # Formateo
flutter test                  # Tests
```

## 📞 Cuando Estés Atascado

1. **Lee el error completo** - No solo la última línea
2. **Google + Stack Overflow** - Probablemente alguien tuvo el mismo problema
3. **Documentación oficial** - Siempre la fuente de verdad
4. **Debugging** - Usa print statements o debugger
5. **Git diff** - ¿Qué cambios rompieron algo?
6. **Rollback** - Si no lo arreglas en 30min, vuelve a último commit

## 🎉 Success Criteria por Fase

### Fase 1: Backend funciona
- [ ] Servidor levanta sin errores
- [ ] Swagger docs accesibles en /docs
- [ ] Tests pasan (coverage >70%)
- [ ] Endpoints testeables desde Postman

### Fase 2: Frontend conecta
- [ ] App corre en emulador/dispositivo
- [ ] Login funciona contra backend real
- [ ] Timeline visible
- [ ] No hay warnings en consola

### Fase 3: Interacciones funcionan
- [ ] Likes registran en BD
- [ ] Replies créan hilos
- [ ] Reposts funcionan
- [ ] Contadores se actualizan

### Fase 4: Listo para producción
- [ ] Buscador funciona
- [ ] Notificaciones llegan
- [ ] Tests con >80% coverage
- [ ] Documentación completa
- [ ] Docker images buildan

## 🔐 Seguridad Desde el Inicio

Recuerda:
- ✅ Nunca commitar .env
- ✅ Usar variables de entorno para secrets
- ✅ Hash passwords con bcrypt
- ✅ JWT con expiración
- ✅ Validar todo input
- ✅ HTTPS en producción
- ✅ CORS restringido

## 🚀 Ready to Start?

Elige tu primer sprint:

**Opción A: Backend Primero** (Recomendado)
```
Tu primer commit:
1. Setup estructura backend
2. Conectar PostgreSQL
3. Crear primer modelo (User)
4. Primer test pasando
→ Tiempo: 1-2 horas
```

**Opción B: Full Stack Paralelo**
```
Tu primer commit:
1. Setup backend
2. Setup frontend
3. Verificar conectividad
→ Tiempo: 1-2 horas
```

---

## 📊 Estructura Inicial de Folders

Si prefieres, aquí está lista para copiar:

```bash
# Backend
mkdir -p backend/app/{api,models,schemas,services,utils,middleware,core}
mkdir -p backend/{migrations,tests}

# Frontend  
mkdir -p frontend/lib/{core,features,shared}
mkdir -p frontend/{test,assets}
```

---

**¿Listo para empezar? 🚀**

Siguiente paso: Elige tu primer sprint en [DEVELOPMENT_PLAN.md](DEVELOPMENT_PLAN.md)
