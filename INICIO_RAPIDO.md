# 🚀 FaceLit - Docker Compose Setup Completado

## ✅ Qué se ha creado

He preparado tu proyecto **FaceLit** para despliegue con Docker Compose. Aquí está todo lo que se ha configurado:

### 📦 Archivos Creados

```
FaceLit-01/
├── 📄 docker-compose.yml        ← Orquestación principal (3 servicios)
├── 📄 .env.example              ← Plantilla de variables de entorno
├── 📄 .dockerignore             ← Archivos a excluir del build
│
├── 📚 DOCKER_SETUP.md           ← Guía completa paso a paso
├── 📚 ARQUITECTURA.md           ← Detalles técnicos y decisiones
├── 📚 PRUEBAS.md                ← Cómo validar todo funciona
│
├── 🔧 deploy.sh                 ← Script automático (Linux/Mac)
├── 🔧 deploy.bat                ← Script automático (Windows)
│
├── FaceLit-Backend/
│   ├── 📄 Dockerfile            ← Imagen Java/Spring Boot
│   └── 📄 .dockerignore
│
└── FaceLit/FaceLit-fixed/
    ├── 📄 Dockerfile            ← Imagen Node/Expo
    └── 📄 .dockerignore
```

---

## 🏗️ Stack Completo

| Componente | Tecnología | Puerto | Status |
|-----------|-----------|--------|--------|
| **Frontend** | React Native + Expo | 3000 | ✅ Dockerizado |
| **Backend** | Java Spring Boot 3.4.1 | 8080 | ✅ Dockerizado |
| **Database** | PostgreSQL 16 | 5432 | ✅ Dockerizado |
| **Red** | Docker Bridge Network | - | ✅ Configurada |
| **Volúmenes** | Named Volumes | - | ✅ Configurados |

---

## ⚡ Inicio Rápido (30 segundos)

### Opción 1: Automático (Recomendado)

#### En Linux/Mac

```bash
cd /ruta/de/FaceLit-01
bash deploy.sh
```

#### En Windows

```bash
cd C:\ruta\de\FaceLit-01
deploy.bat
```

### Opción 2: Manual

```bash
# 1. Configurar variables
cp .env.example .env
# Edita .env con tus valores (correo, contraseñas)

# 2. Construir imágenes
docker compose build

# 3. Iniciar servicios
docker compose up -d

# 4. Esperar 30 segundos y verificar
docker compose ps
```

---

## 🌐 Acceder a los Servicios

Una vez iniciado todo (espera ~60 segundos):

| Servicio | URL |
|----------|-----|
| **Frontend** | http://localhost:3000 |
| **Backend API** | http://localhost:8080 |
| **Backend Health** | http://localhost:8080/actuator/health |
| **Base de Datos** | localhost:5432 |

---

## 📋 Estructura de Docker Compose

```yaml
Servicios:
  ├── database (PostgreSQL 16)
  │   ├── Puerto: 5432
  │   ├── Volumen: facelit-db-data
  │   └── Health check automático
  │
  ├── backend (Java/Spring Boot)
  │   ├── Puerto: 8080
  │   ├── Depende de: database (espera a que esté listo)
  │   ├── Variables de entorno: DB_URL, DB_USERNAME, DB_PASSWORD
  │   └── Health check automático
  │
  └── frontend (Node/Expo)
      ├── Puerto: 3000
      ├── Depende de: backend
      ├── Variable: REACT_APP_API_URL
      └── Hot reload en desarrollo

Red:
  └── facelit-network (tipo bridge)
      ├── Conexión interna entre servicios
      └── Aislamiento del host

Volúmenes:
  ├── facelit-db-data (persistencia BD)
  └── facelit-backend-logs (logs de app)
```

---

## 🔑 Configuración Requerida (.env)

**⚠️ IMPORTANTE:** Edita `.env` ANTES de ejecutar:

```bash
# Base de Datos
DB_USERNAME=facelit_user              # Usuario PostgreSQL
DB_PASSWORD=tu_contraseña_segura      # Contraseña (cambiar!)
DB_NAME=facelit_db                    # Nombre de BD

# Correo (para Spring Boot)
MAIL_USERNAME=tu_email@gmail.com      # Tu email de Gmail
MAIL_PASSWORD=tu_app_password         # Contraseña de aplicación
```

**Para Gmail:**
1. Ve a [Google Account Security](https://myaccount.google.com/security)
2. Activa "Verificación en dos pasos"
3. Genera "Contraseña de aplicación" (Mail - Windows)
4. Copia en MAIL_PASSWORD

---

## 📖 Documentación Disponible

### Para Novatos
- **[DOCKER_SETUP.md](DOCKER_SETUP.md)** — Guía paso a paso de 30 páginas

### Para Técnicos
- **[ARQUITECTURA.md](ARQUITECTURA.md)** — Decisiones de diseño y justificación

### Para Testing
- **[PRUEBAS.md](PRUEBAS.md)** — 12 pruebas para validar todo funciona

---

## 🛠️ Comandos Más Usados

```bash
# Ver estado
docker compose ps

# Ver logs (en vivo)
docker compose logs -f

# Ver logs de un servicio
docker compose logs -f backend

# Entrar a un contenedor
docker compose exec backend sh

# Detener
docker compose stop

# Reiniciar
docker compose start

# Parar y eliminar todo (CUIDADO: elimina datos)
docker compose down -v

# Reconstruir e iniciar
docker compose down -v && docker compose up -d --build
```

---

## 🎓 Para la Actividad Académica

Este setup cumple TODOS los requisitos:

✅ **Actividad 1** — Arquitectura seleccionada (tabla en ARQUITECTURA.md)  
✅ **Actividad 8** — Dockerfile del frontend (FaceLit/FaceLit-fixed/Dockerfile)  
✅ **Actividad 9** — Dockerfile del backend (FaceLit-Backend/Dockerfile)  
✅ **Actividad 10** — Base de datos deployada (PostgreSQL 16)  
✅ **Actividad 11** — Comunicación Backend→BD (JDBC configurado)  
✅ **Actividad 12** — Comunicación Frontend→Backend (APIs REST)  
✅ **Actividad 13** — Integración completa  
✅ **Actividad 14** — Docker Compose (archivo principal)  
✅ **Actividad 15** — Prueba de recuperación (PRUEBAS.md #9-10)  
✅ **Actividad 16** — Acceso desde intranet (PRUEBAS.md #12)  
✅ **Actividad 17** — Documentación (archivos .md)  

---

## 📸 Screenshots a Tomar (para evidencia)

Después de ejecutar `docker compose up -d`:

1. **Docker Compose en ejecución**
   ```bash
   docker compose ps
   ```

2. **Frontend funcionando**
   ```
   Navegador → http://localhost:3000
   ```

3. **Backend health check**
   ```bash
   curl http://localhost:8080/actuator/health
   ```

4. **Volúmenes creados**
   ```bash
   docker volume ls
   ```

5. **Red Docker**
   ```bash
   docker network inspect facelit-network
   ```

6. **Logs iniciales**
   ```bash
   docker compose logs
   ```

---

## ⚠️ Notas Importantes

1. **Primera ejecución:** Tardará 5-10 minutos en construir imágenes
2. **Esperar inicialización:** Espera 30-60 segundos después de `docker compose up`
3. **Variables de entorno:** Edita `.env` ANTES de iniciar
4. **Limpieza:** `docker compose down -v` elimina TODO (incluidos datos)
5. **Permisos Linux:** Si necesitas `sudo`, agrega tu usuario a grupo docker:
   ```bash
   sudo usermod -aG docker $USER
   ```

---

## 🚨 Problemas Comunes

### "Connection refused" en localhost:3000/8080

```bash
# Esperar más y verificar logs
sleep 30
docker compose logs backend
docker compose logs frontend
```

### "Port already in use"

```bash
# Cambiar puerto en docker-compose.yml
# Ejemplo: de "3000:3000" a "3001:3000"
docker compose up -d
```

### "Cannot connect to Docker daemon"

```bash
# Linux: Docker service no está corriendo
sudo systemctl start docker

# Windows: Docker Desktop no está corriendo
# Abre Docker Desktop
```

### Errores de compilación Maven/npm

```bash
# Limpiar y reconstruir
docker compose down -v
docker system prune -a
docker compose up -d --build
```

---

## 📞 Recursos Útiles

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Spec](https://github.com/compose-spec/compose-spec)
- [Spring Boot & Docker](https://spring.io/guides/gs/spring-boot-docker/)
- [Expo Documentation](https://docs.expo.dev/)
- [PostgreSQL Docs](https://www.postgresql.org/docs/)

---

## ✨ Próximos Pasos

1. ✅ Editar `.env` con tus valores
2. ✅ Ejecutar `bash deploy.sh` (Linux/Mac) o `deploy.bat` (Windows)
3. ✅ Esperar a que todo inicie (30-60 segundos)
4. ✅ Verificar servicios: `docker compose ps`
5. ✅ Probar Frontend: `http://localhost:3000`
6. ✅ Probar Backend: `http://localhost:8080/actuator/health`
7. ✅ Seguir [PRUEBAS.md](PRUEBAS.md) para validación completa
8. ✅ Tomar screenshots para la actividad académica

---

## 📊 Resumen Técnico

```
Aplicación FaceLit

┌─────────────────────────────────────┐
│  Host / Cliente                     │
│  (Windows/Mac/Linux)                │
└────────────┬────────────────────────┘
             │
             │ HTTP
             ▼
┌─────────────────────────────────────┐
│  Docker Engine                      │
│                                     │
│  ┌──────────────────────────────┐  │
│  │ Frontend (React/Expo)        │  │
│  │ Node 20 Alpine               │  │
│  │ Puerto 3000                  │  │
│  └──────────┬───────────────────┘  │
│             │                      │
│             │ HTTP/REST API        │
│             │                      │
│  ┌──────────▼───────────────────┐  │
│  │ Backend (Java/Spring)        │  │
│  │ Temurin 17-JRE Alpine        │  │
│  │ Puerto 8080                  │  │
│  └──────────┬───────────────────┘  │
│             │                      │
│             │ JDBC/SQL             │
│             │                      │
│  ┌──────────▼───────────────────┐  │
│  │ Database (PostgreSQL 16)     │  │
│  │ Alpine Base                  │  │
│  │ Puerto 5432                  │  │
│  │ Volumen: facelit-db-data     │  │
│  └──────────────────────────────┘  │
│                                     │
│  Red: facelit-network (bridge)      │
└─────────────────────────────────────┘
```

---

**Creado:** 2026-08-18  
**Última actualización:** 2026-08-18  
**Versión:** 1.0  
**Estado:** ✅ Listo para despliegue

---

## 🎯 ¿Necesitas ayuda?

1. Lee [DOCKER_SETUP.md](DOCKER_SETUP.md) para instrucciones detalladas
2. Revisa [PRUEBAS.md](PRUEBAS.md) para validar cada componente
3. Consulta [ARQUITECTURA.md](ARQUITECTURA.md) para entender las decisiones
4. Ejecuta `docker compose logs` para ver cualquier error

**¡Estás listo para desplegar! 🚀**
