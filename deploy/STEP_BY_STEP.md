# 📋 Guía Paso a Paso - Despliegue en Hetzner VPS

## ✅ Pre-requisitos

- [ ] VPS contratado en Hetzner (Ubuntu 22.04)
- [ ] Dominio comprado y configurado
- [ ] Acceso SSH al VPS
- [ ] Repositorio Git configurado

---

## 🚀 PASO 1: Configuración Inicial del VPS

### 1.1 Conectar al VPS
```bash
ssh root@YOUR_VPS_IP
```

### 1.2 Actualizar el sistema (MANUAL)
```bash
apt-get update && apt-get upgrade -y
```

### 1.3 Verificar que es Ubuntu
```bash
lsb_release -a
# Debe mostrar: Ubuntu 22.04 LTS o similar
```

---

## 🔧 PASO 2: Ejecutar Script de Configuración

### 2.1 Descargar el repositorio temporalmente
```bash
cd /tmp
git clone https://github.com/YOUR_USERNAME/tweet.git
cd tweet/deploy
```

### 2.2 Dar permisos de ejecución
```bash
chmod +x setup.sh
```

### 2.3 Ejecutar setup (instala Docker, crea usuario deploy, etc.)
```bash
./setup.sh
```

**¿Qué hace este script?**
- ✅ Instala Docker y Docker Compose
- ✅ Configura firewall (UFW)
- ✅ Instala Fail2Ban (seguridad)
- ✅ Crea usuario `deploy`
- ✅ Configura directorios en `/opt/tweet`
- ✅ Instala Flutter (opcional pero útil)

### 2.4 Verificar que todo se instaló correctamente
```bash
# Verificar Docker
docker --version
# Debe mostrar: Docker version 24.x.x

# Verificar Docker Compose
docker compose version
# Debe mostrar: Docker Compose version v2.x.x

# Verificar usuario deploy
id deploy
# Debe mostrar: uid=1000(deploy) gid=1000(deploy) groups=1000(deploy),999(docker)

# Verificar firewall
ufw status
# Debe mostrar: Status: active
```

---

## 👤 PASO 3: Cambiar a Usuario Deploy

### 3.1 Cambiar a usuario deploy
```bash
sudo su - deploy
cd /opt/tweet
```

### 3.2 Clonar repositorio definitivo
```bash
# Si ya existe /opt/tweet, eliminarlo primero
sudo rm -rf /opt/tweet/*

# Clonar
git clone https://github.com/YOUR_USERNAME/tweet.git .
```

### 3.3 Verificar estructura
```bash
ls -la
# Debes ver: backend/, frontend/, deploy/, docs/, README.md
```

---

## ⚙️ PASO 4: Configurar Variables de Entorno

### 4.1 Copiar archivo de ejemplo
```bash
cd /opt/tweet/deploy
cp .env.example .env
```

### 4.2 Editar .env
```bash
nano .env
```

**Variables OBLIGATORIAS a cambiar:**
```env
# Generar password seguro
DB_PASSWORD=TuPasswordMuySeguro123!

# Generar con: openssl rand -hex 32
SECRET_KEY=tu-secret-key-muy-largo-minimo-32-caracteres

# Tu dominio
API_BASE_URL=https://api.tudominio.com
CORS_ORIGINS=https://tudominio.com,https://www.tudominio.com
```

**Guardar**: `Ctrl+O`, `Enter`, `Ctrl+X`

### 4.3 Verificar archivo .env
```bash
cat .env | grep -E "DB_PASSWORD|SECRET_KEY|API_BASE_URL"
# Verifica que los valores estén cambiados
```

---

## 🌐 PASO 5: Configurar DNS (EN TU PROVEEDOR DE DOMINIO)

**IMPORTANTE**: Hacer esto ANTES de continuar

Crear 3 registros DNS tipo A:

| Registro | Tipo | Valor           |
|----------|------|-----------------|
| @        | A    | TU_VPS_IP       |
| www      | A    | TU_VPS_IP       |
| api      | A    | TU_VPS_IP       |

**Esperar 5-10 minutos** para propagación DNS.

### 5.1 Verificar DNS
```bash
# Desde tu máquina local (NO el VPS)
nslookup tudominio.com
nslookup api.tudominio.com
```

---

## 🏗️ PASO 6: Construir Frontend (Flutter Web)

### 6.1 Verificar Flutter
```bash
flutter --version
# Si no funciona, ejecutar:
export PATH="/opt/flutter/bin:$PATH"
flutter --version
```

### 6.2 Construir Flutter Web
```bash
cd /opt/tweet/frontend
flutter pub get
flutter build web --release
```

**Esto tardará 5-10 minutos**

### 6.3 Verificar build
```bash
ls -la build/web/
# Debes ver: index.html, main.dart.js, etc.
```

---

## 🐳 PASO 7: Editar Configuración de Nginx

### 7.1 Editar configuración de Nginx
```bash
cd /opt/tweet/deploy
nano nginx/conf.d/default.conf
```

### 7.2 Reemplazar TODAS las ocurrencias de `yourdomain.com` con tu dominio real
```
:%s/yourdomain.com/tudominio.com/g
```

**Guardar**: `Ctrl+O`, `Enter`, `Ctrl+X`

---

## 🔐 PASO 8: Obtener Certificado SSL

### 8.1 Editar script de certbot
```bash
nano init-certbot.sh
```

### 8.2 Cambiar estas líneas (líneas 4-5):
```bash
DOMAIN="tudominio.com"  # Tu dominio real
EMAIL="tu-email@example.com"  # Tu email real
```

**Guardar**: `Ctrl+O`, `Enter`, `Ctrl+X`

### 8.3 Ejecutar obtención de SSL
```bash
chmod +x init-certbot.sh
./init-certbot.sh
```

**Confirmar cuando pregunte**: `y`

### 8.4 Verificar certificados
```bash
ls -la certbot/conf/live/tudominio.com/
# Debes ver: fullchain.pem, privkey.pem
```

---

## 🚀 PASO 9: Levantar la Aplicación

### 9.1 Construir y levantar containers
```bash
cd /opt/tweet/deploy
docker compose -f docker-compose.prod.yml up -d --build
```

**Esto tardará 5-10 minutos en la primera ejecución**

### 9.2 Ver logs en tiempo real
```bash
docker compose -f docker-compose.prod.yml logs -f
```

**Esperar hasta ver**:
```
backend  | INFO:     Application startup complete.
nginx    | ... ready to accept connections
```

**Detener logs**: `Ctrl+C`

### 9.3 Verificar containers activos
```bash
docker compose -f docker-compose.prod.yml ps
```

**Debes ver 4 containers corriendo**:
- tweet_db_prod
- tweet_backend_prod
- tweet_nginx
- tweet_certbot

---

## ✅ PASO 10: Verificación Final

### 10.1 Test de salud del backend
```bash
curl http://localhost/health
# Debe responder: {"status":"ok"}
```

### 10.2 Verificar desde navegador
Abre en tu navegador:

1. **Frontend**: `https://tudominio.com` 
   - Debe cargar la app de Flutter

2. **API**: `https://api.tudominio.com/docs`
   - Debe mostrar documentación Swagger

3. **Health**: `https://api.tudominio.com/health`
   - Debe mostrar: `{"status":"ok"}`

---

## 🔄 PASO 11: Configurar Backups Automáticos

### 11.1 Editar crontab
```bash
crontab -e
```

### 11.2 Agregar esta línea al final
```bash
0 2 * * * /opt/tweet/deploy/backup.sh >> /opt/tweet/backups/backup.log 2>&1
```

**Guardar y salir**

### 11.3 Verificar crontab
```bash
crontab -l
```

---

## 📝 Comandos Útiles Post-Despliegue

```bash
# Ver logs
docker compose -f docker-compose.prod.yml logs -f

# Ver logs solo del backend
docker compose -f docker-compose.prod.yml logs -f backend

# Reiniciar todo
docker compose -f docker-compose.prod.yml restart

# Detener todo
docker compose -f docker-compose.prod.yml down

# Actualizar aplicación
cd /opt/tweet/deploy && ./deploy.sh

# Hacer backup manual
cd /opt/tweet/deploy && ./backup.sh

# Ver estado de containers
docker compose -f docker-compose.prod.yml ps

# Ver uso de recursos
docker stats
```

---

## 🚨 Troubleshooting

### Problema: Containers no inician
```bash
docker compose -f docker-compose.prod.yml logs
```

### Problema: Error de SSL
```bash
# Verificar certificados
docker compose -f docker-compose.prod.yml run --rm certbot certificates

# Renovar certificados manualmente
docker compose -f docker-compose.prod.yml run --rm certbot renew
```

### Problema: 502 Bad Gateway
```bash
# Ver logs del backend
docker compose -f docker-compose.prod.yml logs backend

# Reiniciar backend
docker compose -f docker-compose.prod.yml restart backend
```

### Problema: Base de datos no conecta
```bash
# Entrar a la base de datos
docker compose -f docker-compose.prod.yml exec db psql -U postgres tweet_db

# Ver variables de entorno
docker compose -f docker-compose.prod.yml exec backend env | grep DATABASE
```

---

## ✅ Checklist Final

- [ ] VPS configurado con setup.sh
- [ ] Usuario deploy creado
- [ ] Docker instalado y funcionando
- [ ] Repositorio clonado en /opt/tweet
- [ ] Archivo .env configurado
- [ ] DNS configurado (3 registros A)
- [ ] Flutter web construido
- [ ] Nginx configurado con tu dominio
- [ ] Certificados SSL obtenidos
- [ ] Containers levantados y corriendo
- [ ] Frontend accesible en https://tudominio.com
- [ ] API accesible en https://api.tudominio.com
- [ ] Backups automáticos configurados

---

## 📊 Estimación de Tiempo

| Paso | Tiempo Estimado |
|------|----------------|
| Configuración inicial VPS | 5 min |
| Ejecutar setup.sh | 10 min |
| Configurar variables | 5 min |
| DNS propagación | 10 min |
| Build Flutter | 10 min |
| Configurar Nginx | 5 min |
| Obtener SSL | 5 min |
| Levantar containers | 10 min |
| **TOTAL** | **~60 min** |

---

## 💡 Consejos

1. **No te saltes pasos**: Cada uno es importante
2. **Verifica cada paso**: Usa los comandos de verificación
3. **Lee los logs**: Te dirán qué está fallando
4. **Paciencia con DNS**: Puede tardar hasta 1 hora en propagarse
5. **Guarda las credenciales**: Especialmente DB_PASSWORD y SECRET_KEY

---

## 🆘 ¿Necesitas ayuda?

Si algo falla:
1. Lee los logs: `docker compose -f docker-compose.prod.yml logs`
2. Revisa la sección de Troubleshooting arriba
3. Verifica el archivo [deploy/README.md](README.md) para más detalles
