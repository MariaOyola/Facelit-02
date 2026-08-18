# 🏗️ Arquitectura Tecnológica - FaceLit

## Selección de Tecnologías

### 1. Justificación de la Arquitectura

Se seleccionó una arquitectura **multicapa tradicional** con tres componentes independientes comunicados mediante redes Docker, optimizada para:

- ✅ **Escalabilidad**: Cada componente puede escalar independientemente
- ✅ **Mantenibilidad**: Separación clara de responsabilidades
- ✅ **Portabilidad**: Docker garantiza funcionamiento en cualquier sistema
- ✅ **Desarrollo**: Equipos pueden trabajar en paralelo
- ✅ **Seguridad**: Comunicación interna mediante red Docker
- ✅ **Persistencia**: Volúmenes Docker para datos permanentes

---

## 📊 Componentes Seleccionados

### A. Frontend

| Aspecto | Valor |
|--------|-------|
| **Tecnología** | React Native (Expo Web) |
| **Lenguaje** | JavaScript/TypeScript |
| **Framework** | Expo Router (v6.0.24) |
| **Runtime** | Node.js 20 Alpine |
| **Puerto** | 3000 |
| **Función** | Interfaz de usuario |

**Justificación:**
- El proyecto usa React Native + Expo (existe package.json)
- Expo Web permite ejecutar en navegador dentro de Docker
- Mejor que Nginx puro porque necesita Node para hot-reload
- Imagen Alpine: pequeña (~150MB vs 900MB)
- Compatible con desarrollo local y Docker

### B. Backend

| Aspecto | Valor |
|--------|-------|
| **Tecnología** | Java + Spring Boot |
| **Versión** | 3.4.1 (LTS) |
| **Build Tool** | Maven 3.9 |
| **JDK** | Eclipse Temurin 17 |
| **Runtime** | Alpine JRE 17 |
| **Puerto** | 8080 |
| **Función** | API REST |

**Justificación:**
- El proyecto usa Spring Boot (existe pom.xml)
- Spring Boot 3.4.1 es versión actual con soporte a largo plazo
- Spring Security, JPA, Validation incluídos
- Imagen Alpine: ~370MB vs ~900MB
- Health checks automáticos con actuator

### C. Base de Datos

| Aspecto | Valor |
|--------|-------|
| **Motor** | PostgreSQL 16 |
| **Versión** | 16-Alpine |
| **Usuario** | facelit_user (configurable) |
| **Contraseña** | facelit_secure_password (configurable) |
| **Base de datos** | facelit_db |
| **Puerto** | 5432 |
| **Persistencia** | Volumen Docker |

**Justificación:**
- Proyecto usa PostgreSQL (scripts SQL en FaceLit-DB)
- PostgreSQL 16: versión estable, features modernas
- Mejor que MySQL para seguridad en niveles de roles
- Liquibase permite versionamiento de esquema
- Imagen Alpine: ~50MB

---

## 🌐 Comunicación

```
┌─────────────────────────────────────────────────────────┐
│                  MÁQUINA HOST / INTRANET                 │
│                  (Windows / Linux / Mac)                 │
│                                                          │
│  ┌────────────────────────────────────────────────────┐ │
│  │          DOCKER ENGINE (Linux VM en Windows)       │ │
│  │                                                    │ │
│  │  ┌──────────────┐    ┌──────────────┐            │ │
│  │  │  Frontend    │    │  LOCALHOST   │            │ │
│  │  │  :3000       │←──→│  :3000       │            │ │
│  │  └──────┬───────┘    └──────────────┘            │ │
│  │         │                                         │ │
│  │         │ HTTP/REST                              │ │
│  │         │ (http://backend:8080)                  │ │
│  │         │                                         │ │
│  │         ▼                                         │ │
│  │  ┌──────────────┐    ┌──────────────┐            │ │
│  │  │  Backend     │    │  LOCALHOST   │            │ │
│  │  │  :8080       │←──→│  :8080       │            │ │
│  │  └──────┬───────┘    └──────────────┘            │ │
│  │         │                                         │ │
│  │         │ SQL/TCP                                │ │
│  │         │ (jdbc:postgresql://database:5432)    │ │
│  │         │                                         │ │
│  │         ▼                                         │ │
│  │  ┌──────────────┐    ┌──────────────┐            │ │
│  │  │  Database    │    │  LOCALHOST   │            │ │
│  │  │  :5432       │←──→│  :5432       │            │ │
│  │  └──────────────┘    └──────────────┘            │ │
│  │                                                    │ │
│  │     Red Docker: facelit-network (bridge)         │ │
│  └────────────────────────────────────────────────────┘ │
│                                                          │
└─────────────────────────────────────────────────────────┘
```

### Protocolo de Comunicación

| Conexión | Protocolo | Puertos | Red | Timeout |
|----------|-----------|---------|-----|---------|
| Host → Frontend | HTTP | 3000→3000 | Puente (Docker) | 30s |
| Host → Backend | HTTP | 8080→8080 | Puente (Docker) | 30s |
| Host → Database | TCP/IP | 5432→5432 | Puente (Docker) | 10s |
| Frontend → Backend | HTTP/REST | 8080 (interno) | Docker (bridge) | - |
| Backend → Database | JDBC/SQL | 5432 (interno) | Docker (bridge) | - |

---

## 🔧 Variables de Entorno

### Base de Datos (PostgreSQL)

```env
POSTGRES_USER=facelit_user
POSTGRES_PASSWORD=facelit_secure_password
POSTGRES_DB=facelit_db
```

### Backend (Spring Boot)

```env
# Conexión a BD (JDBC)
DB_URL=jdbc:postgresql://database:5432/facelit_db
DB_USERNAME=facelit_user
DB_PASSWORD=facelit_secure_password

# Correo
MAIL_USERNAME=tu_email@gmail.com
MAIL_PASSWORD=tu_app_password

# JVM
JAVA_OPTS=-Xmx512m -Xms256m

# Profile
SPRING_PROFILES_ACTIVE=docker
```

### Frontend (React/Expo)

```env
REACT_APP_API_URL=http://backend:8080
EXPO_DEBUG=false
```

---

## 💾 Volúmenes Docker

### Datos Persistentes

| Volumen | Punto de Montaje | Contenedor | Propósito |
|---------|------------------|------------|----------|
| `facelit-db-data` | `/var/lib/postgresql/data` | database | 📊 Datos de BD |
| `facelit-backend-logs` | `/app/logs` | backend | 📝 Logs de aplicación |

### Volúmenes en Desarrollo (Opcional)

```yaml
volumes:
  - ./FaceLit/FaceLit-fixed/app:/app/app           # Hot reload
  - ./FaceLit/FaceLit-fixed/shared:/app/shared     # Hot reload
  - /app/node_modules                               # Excluir (caché)
```

---

## 🔐 Seguridad

### 1. Red Aislada

- Red Docker `facelit-network` (tipo bridge)
- Comunicación interna sin exposición directa
- Solo puertos configurados expuestos al host

### 2. Variables de Entorno

- Credenciales NO hardcodeadas
- Archivo `.env` excluído de Git
- Plantilla `.env.example` para referencia

### 3. Base de Datos

- Usuario específico `facelit_user` (no root)
- Contraseña requerida para todas las conexiones
- BD solo accesible desde backend y host autorizado

### 4. Backend

- Spring Security habilitado
- JWT para autenticación (en código)
- Endpoint `/actuator` disponible solo internamente

---

## 📈 Escalabilidad

### Escalar Backend (ejemplo)

```bash
docker compose up -d --scale backend=3
```

Con Nginx como load balancer:
```yaml
nginx:
  image: nginx:alpine
  ports:
    - "80:80"
  depends_on:
    - backend
```

### Escalar Base de Datos

```yaml
database:
  image: postgres:16-alpine
  environment:
    # Replicación con standby (PostgreSQL 16)
    REPLICATION_MODE: master
```

---

## 🧪 Testing y Validación

### Health Checks Configurados

```yaml
# Database
healthcheck:
  test: ["CMD-SHELL", "pg_isready -U facelit_user"]
  interval: 10s
  timeout: 5s
  retries: 5

# Backend
healthcheck:
  test: ["CMD", "curl", "-f", "http://localhost:8080/actuator/health"]
  interval: 30s
  timeout: 10s
  retries: 3
```

### Comandos de Validación

```bash
# Verificar servicios activos
docker compose ps

# Verificar conectividad
docker compose exec backend curl http://database:5432

# Verificar BD creada
docker compose exec database psql -U facelit_user -d facelit_db -c "\dt"

# Verificar API
curl http://localhost:8080/actuator/health

# Verificar Frontend
curl http://localhost:3000
```

---

## 🚀 Performance

### Optimizaciones Implementadas

1. **Imágenes Base Alpine**: Reducen tamaño ~70%
2. **Multi-stage Build**: Backend compila en Maven, ejecuta en JRE
3. **Layer Caching**: Dockerfile optimizado para reutilizar capas
4. **Healthchecks**: Previenen contenedores "zombies"
5. **Volúmenes Named**: Mejor performance que bind mounts
6. **Redes Bridge**: Nativa, sin overlay complejo

### Tamaños Esperados

- Frontend: ~300MB
- Backend: ~450MB  
- Database: ~50MB
- **Total**: ~800MB (vs ~2GB si usara imágenes base completas)

---

## 📋 Matriz de Decisiones

| Decisión | Alternativa | Razón de Selección |
|----------|------------|-------------------|
| Node:20-alpine | node:20 | 70% más pequeño, suficiente para Expo |
| Postgres:16 | MySQL/MariaDB | Mejor seguridad, roles, compatibilidad |
| Maven:3.9 | Gradle | Proyecto usa Maven, menor aprendizaje |
| Temurin:17-jre | eclipse-temurin:17-jdk | JRE es 50% más pequeño, no necesita compilar en runtime |
| Named Volumes | Bind Mounts | Mejor performance, portabilidad |
| Bridge Network | Host Network | Seguridad, aislamiento, mejor para múltiples hosts |

---

## 📞 Mantenimiento

### Actualizar Componentes

```bash
# Actualizar imagen base
docker pull node:20-alpine
docker pull eclipse-temurin:17-jre-alpine
docker pull postgres:16-alpine

# Reconstruir sin caché
docker compose build --no-cache
```

### Monitoreo Continuo

```bash
# CPU y Memoria
docker stats

# Eventos
docker events --filter type=container

# Logs centralizados
docker compose logs -f --tail=50
```

---

## 🎓 Referencia Académica

Este diseño cumple con todos los requisitos de la actividad:

✅ 3+ contenedores (Frontend, Backend, Database)
✅ Docker Compose
✅ Red Docker (bridge)
✅ Volúmenes persistentes
✅ Variables de entorno
✅ Comunicación Frontend→Backend
✅ Comunicación Backend→Database
✅ Datos persistentes tras restart
✅ Accesible desde host y intranet
✅ Reconstruible con docker-compose

---

**Documento actualizado:** 2026-08-18
**Versión:** 1.0
