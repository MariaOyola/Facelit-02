# 🐳 FaceLit - Docker Setup y Despliegue

## 📋 Descripción General

Guía completa para desplegar la aplicación **FaceLit** (Frontend, Backend y Base de Datos) usando Docker Compose.

### Stack Tecnológico

| Componente | Tecnología | Puerto | Función |
|-----------|-----------|--------|---------|
| **Frontend** | React Native (Expo Web) | 3000 | Interfaz de usuario |
| **Backend** | Java Spring Boot 3.4.1 | 8080 | API REST |
| **Base de Datos** | PostgreSQL 16 | 5432 | Persistencia de datos |

---

## 🚀 Quick Start

### Requisitos Previos

- **Docker** (versión 20.10+)
- **Docker Compose** (versión 1.29+)
- **Git** (opcional, para clonar el proyecto)
- Sistema operativo: **Linux** (recomendado para esta actividad)

### Verificar Instalación

```bash
docker --version
docker compose version
```

### 1. Clonar o Descargar el Proyecto

```bash
cd /ruta/del/proyecto
ls -la
```

Deberías ver:
```
docker-compose.yml
.env.example
FaceLit/
FaceLit-Backend/
FaceLit-DB/
```

---

## ⚙️ Configuración

### 1. Crear archivo `.env`

```bash
cp .env.example .env
```

### 2. Editar `.env` con tus valores

```bash
# Base de Datos
DB_USERNAME=facelit_user
DB_PASSWORD=tu_contraseña_segura
DB_NAME=facelit_db

# Correo (Gmail)
MAIL_USERNAME=tu_email@gmail.com
MAIL_PASSWORD=tu_app_password_gmail
```

**Para Gmail:**
1. Ve a [Google Account Security](https://myaccount.google.com/security)
2. Activa **Verificación en dos pasos**
3. Genera **Contraseña de aplicación** (Mail - Windows)
4. Copia y pega en `MAIL_PASSWORD`

---

## 🏗️ Estructura de Archivos

```
FaceLit/
├── docker-compose.yml          # Orquestación de servicios
├── .env.example                # Variables de entorno (plantilla)
├── .env                        # Variables de entorno (crear)
├── .dockerignore               # Archivos a ignorar
│
├── FaceLit-Backend/
│   ├── Dockerfile              # Imagen Java/Spring Boot
│   ├── pom.xml                 # Dependencias Maven
│   ├── src/                    # Código fuente
│   └── target/                 # Compilado
│
├── FaceLit-DB/
│   ├── changelog-master.yaml   # Script Liquibase
│   ├── 01_ddl/                 # Estructura de BD
│   ├── 02_dml/                 # Datos iniciales
│   └── docker-compose.yml      # (opcional)
│
└── FaceLit/FaceLit-fixed/
    ├── Dockerfile              # Imagen Node/Expo
    ├── package.json            # Dependencias npm
    ├── app/                    # Código React Native
    └── shared/                 # Componentes compartidos
```

---

## 🐳 Usar Docker Compose

### 1. Construir las imágenes

```bash
docker compose build
```

**Salida esperada:**
```
[+] Building 45.8s
 => [frontend] Building 23.5s
 => [backend] Building 18.2s
```

### 2. Iniciar los servicios

```bash
docker compose up -d
```

**Opciones útiles:**
- `-d`: Ejecutar en background
- `--build`: Reconstruir imágenes antes de iniciar
- `--force-recreate`: Recrear contenedores

### 3. Verificar estado de los servicios

```bash
docker compose ps
```

**Salida esperada:**
```
NAME                    STATUS              PORTS
facelit-database        Up 2 minutes        5432/tcp
facelit-backend         Up 1 minute         8080/tcp
facelit-frontend        Up 50 seconds       3000/tcp, 19000/tcp
```

---

## 🔍 Monitoreo y Debugging

### Ver logs de todos los servicios

```bash
docker compose logs -f
```

### Ver logs de un servicio específico

```bash
docker compose logs -f database
docker compose logs -f backend
docker compose logs -f frontend
```

### Ejecutar comandos en un contenedor

```bash
# Acceder al shell del backend
docker compose exec backend sh

# Verificar conexión a BD desde backend
docker compose exec backend curl http://localhost:8080/actuator/health

# Acceder a la BD
docker compose exec database psql -U facelit_user -d facelit_db
```

### Inspeccionar redes

```bash
docker network ls
docker network inspect facelit_facelit-network
```

### Ver volúmenes

```bash
docker volume ls
docker volume inspect facelit_facelit-db-data
```

---

## ✅ Validar Funcionamiento

### 1. Frontend (React Web)

```
http://localhost:3000
```

Deberías ver la interfaz de FaceLit cargando.

### 2. Backend (API REST)

```bash
curl http://localhost:8080/actuator/health
```

**Respuesta esperada:**
```json
{
  "status": "UP",
  "components": {
    "db": {
      "status": "UP"
    }
  }
}
```

### 3. Base de Datos (PostgreSQL)

```bash
docker compose exec database psql -U facelit_user -d facelit_db -c "SELECT version();"
```

**Respuesta esperada:**
```
PostgreSQL 16.x
```

---

## 🛑 Detener y Limpiar

### Detener servicios (sin eliminar datos)

```bash
docker compose stop
```

### Reiniciar servicios

```bash
docker compose start
```

### Detener y eliminar contenedores

```bash
docker compose down
```

### Eliminar todo (incluidos volúmenes)

⚠️ **¡Esto elimina datos!**

```bash
docker compose down -v
```

### Reconstruir desde cero

```bash
docker compose down -v
docker compose up -d --build
```

---

## 🔧 Comandos Útiles

### Limpiar espacios en disco

```bash
# Eliminar contenedores parados
docker container prune

# Eliminar imágenes no usadas
docker image prune

# Limpiar todo
docker system prune -a
```

### Actualizar una imagen sin afectar otras

```bash
docker compose up -d --build backend
```

### Escalar servicios (si es necesario)

```bash
docker compose up -d --scale backend=3
```

---

## 📊 Monitoreo con Portainer (Opcional)

Para gestión gráfica de Docker:

```bash
docker run -d \
  --name portainer \
  --restart=always \
  -p 9000:9000 \
  -p 8000:8000 \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v portainer_data:/data \
  portainer/portainer-ce:latest
```

Acceder: `http://localhost:9000`

---

## 📝 Troubleshooting

### Error: "database is unhealthy"

```bash
# Ver logs de la BD
docker compose logs database

# Reiniciar la BD
docker compose restart database
```

### Error: "Cannot connect to backend"

```bash
# Ver logs del backend
docker compose logs backend

# Verificar que la red existe
docker network ls | grep facelit
```

### Error: "Port already in use"

```bash
# Ver qué proceso usa el puerto
lsof -i :3000
lsof -i :8080
lsof -i :5432

# Cambiar puerto en docker-compose.yml
# Cambiar: "3000:3000" a "3001:3000"
```

### Error: "Out of memory"

```bash
# Verificar recursos disponibles
docker stats

# Aumentar límites en docker-compose.yml
# mem_limit: 1g
```

---

## 📚 Documentación Oficial

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Specification](https://github.com/compose-spec/compose-spec)
- [Spring Boot & Docker](https://spring.io/guides/gs/spring-boot-docker/)
- [Expo Documentation](https://docs.expo.dev/)

---

## 🎯 Evidencia de Cumplimiento

Para completar la actividad académica, asegurate de documentar:

✅ Tabla de arquitectura tecnológica (completada arriba)
✅ Dockerfiles para cada componente
✅ docker-compose.yml funcional
✅ Logs mostrando servicios iniciados
✅ Tests de conectividad (curl, navegador)
✅ Volúmenes persistentes funcionando
✅ Red Docker configurada

---

## 📞 Soporte

Si encuentras problemas:

1. Revisa los logs: `docker compose logs -f`
2. Verifica variables de entorno: `cat .env`
3. Comprueba conectividad: `docker compose exec backend curl database:5432`
4. Reconstruye: `docker compose down -v && docker compose up -d --build`

---

**Última actualización:** 2026-08-18
**Versión:** 1.0
