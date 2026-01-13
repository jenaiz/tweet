QUICKSTART - Backend Setup
===========================

## Opción 1: Setup Manual (Recomendado para desarrollo)

### 1. Requisitos previos
- Python 3.11+
- PostgreSQL 12+
- pip

### 2. Setup rápido
```bash
cd backend

# Ejecutar script de setup (macOS/Linux)
chmod +x setup.sh
./setup.sh

# O manualmente:
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
# Editar .env con tu configuración
createdb tweet_db
alembic upgrade head
```

### 3. Iniciar servidor
```bash
source venv/bin/activate
uvicorn app.main:app --reload
```

Abrir en navegador:
- API: http://localhost:8000
- Docs: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

---

## Opción 2: Docker (Más rápido)

```bash
cd backend

# Iniciar todo (backend + PostgreSQL)
docker-compose up -d

# Ver logs
docker-compose logs -f backend
```

API disponible en: http://localhost:8000/docs

---

## Verificar instalación

```bash
# Health check
curl http://localhost:8000/health

# Debería retornar:
# {"status":"healthy"}
```

---

## Siguiente paso

Ver DEVELOPMENT_PLAN.md - Fase 1 para continuar con:
- Sprint 1.3: Autenticación JWT
- Sprint 1.3b: OAuth2 genérico
- Sprint 1.4: APIs de usuarios
