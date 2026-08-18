# 🧪 Guía de Pruebas - FaceLit Docker

## Pre-requisitos

- Docker Compose ejecutándose: `docker compose ps`
- Todos los servicios en estado "Up"
- Esperar 30-60 segundos después de `docker compose up`

---

## Prueba 1: Verificar Servicios

### Comando

```bash
docker compose ps
```

### Resultado Esperado

```
NAME                    STATUS              PORTS
facelit-database        Up 5 minutes        5432/tcp
facelit-backend         Up 4 minutes        0.0.0.0:8080->8080/tcp
facelit-frontend        Up 3 minutes        0.0.0.0:3000->3000/tcp
```

✅ Los tres servicios deben estar en estado "Up"

---

## Prueba 2: Base de Datos

### Verificar conexión

```bash
docker compose exec database pg_isready -U facelit_user
```

**Respuesta esperada:**
```
accepting connections
```

### Conectarse a la BD

```bash
docker compose exec database psql -U facelit_user -d facelit_db
```

**Comandos útiles dentro:**
```sql
-- Ver tablas
\dt

-- Ver usuarios
\du

-- Ver información de BD
\l

-- Salir
\q
```

### Crear tabla de prueba

```bash
docker compose exec database psql -U facelit_user -d facelit_db -c "
CREATE TABLE IF NOT EXISTS test_conexion (
    id SERIAL PRIMARY KEY,
    mensaje VARCHAR(255),
    created_at TIMESTAMP DEFAULT NOW()
);

INSERT INTO test_conexion (mensaje) VALUES ('Conexión exitosa desde Docker');

SELECT * FROM test_conexion;
"
```

**Respuesta esperada:**
```
 id |          mensaje           |       created_at
----+----------------------------+---------------------
  1 | Conexión exitosa desde Docker | 2024-01-15 10:30:45
```

✅ Base de datos funcional

---

## Prueba 3: Backend - Health Check

### Verificar salud del backend

```bash
curl http://localhost:8080/actuator/health
```

**Respuesta esperada:**
```json
{
  "status": "UP",
  "components": {
    "db": {
      "status": "UP",
      "details": {
        "database": "PostgreSQL",
        "validationQuery": "isValid()"
      }
    },
    "livenessState": {
      "status": "UP"
    },
    "readinessState": {
      "status": "UP"
    }
  }
}
```

✅ Backend y BD conectadas correctamente

---

## Prueba 4: Backend - Conectividad desde Contenedor

### Desde el contenedor del backend

```bash
docker compose exec backend sh
```

**Dentro del contenedor:**
```bash
# Verificar que puede conectar a la BD
nc -zv database 5432

# Verificar configuración
java -cp /app/app.jar \
  org.springframework.boot.loader.JarLauncher \
  --spring.jpa.show-sql=false \
  &

# Ver logs (Ctrl+C para salir)
tail -f /app/logs/application.log 2>/dev/null

# Salir
exit
```

✅ Backend puede comunicarse con BD

---

## Prueba 5: Frontend - Acceso Web

### Desde navegador

```
http://localhost:3000
```

**Resultado esperado:**
- Página de Expo carga correctamente
- Puedes ver los componentes de FaceLit
- No hay errores en la consola

### Desde terminal

```bash
curl -I http://localhost:3000
```

**Respuesta esperada:**
```
HTTP/1.1 200 OK
Content-Type: text/html
Content-Length: 1234
```

✅ Frontend accesible

---

## Prueba 6: Comunicación Frontend → Backend

### Verificar desde frontend

```bash
docker compose exec frontend sh
```

**Dentro del contenedor:**
```bash
# Probar conectividad a backend
curl http://backend:8080/actuator/health

# Probar DNS
nslookup backend

# Salir
exit
```

✅ Frontend puede resolver y conectar con Backend

---

## Prueba 7: Verificar Volúmenes

### Listar volúmenes creados

```bash
docker volume ls | grep facelit
```

**Respuesta esperada:**
```
DRIVER    VOLUME NAME
local     facelit_facelit-db-data
local     facelit_facelit-backend-logs
```

### Inspeccionar volumen de BD

```bash
docker volume inspect facelit_facelit-db-data
```

**Respuesta esperada:**
```json
[
    {
        "Name": "facelit_facelit-db-data",
        "Driver": "local",
        "Mountpoint": "/var/lib/docker/volumes/facelit_facelit-db-data/_data",
        "Labels": {},
        "Scope": "local"
    }
]
```

✅ Volúmenes creados y configurados

---

## Prueba 8: Verificar Red Docker

### Listar redes

```bash
docker network ls | grep facelit
```

**Respuesta esperada:**
```
NETWORK ID    NAME                DRIVER
abc123def456  facelit-network     bridge
```

### Inspeccionar red

```bash
docker network inspect facelit-network
```

**Respuesta esperada:**
```json
{
    "Name": "facelit-network",
    "Driver": "bridge",
    "Containers": {
        "...": {
            "Name": "facelit-frontend",
            "IPv4Address": "172.XX.0.X/16"
        },
        "...": {
            "Name": "facelit-backend",
            "IPv4Address": "172.XX.0.Y/16"
        },
        "...": {
            "Name": "facelit-database",
            "IPv4Address": "172.XX.0.Z/16"
        }
    }
}
```

✅ Red Docker funcionando correctamente

---

## Prueba 9: Persistencia de Datos

### Crear datos de prueba

```bash
docker compose exec database psql -U facelit_user -d facelit_db -c "
INSERT INTO test_conexion (mensaje) VALUES ('Datos para prueba de persistencia');
SELECT COUNT(*) as total_registros FROM test_conexion;
"
```

**Respuesta esperada:**
```
 total_registros
-----------------
              2
```

### Detener contenedores

```bash
docker compose stop
```

### Reiniciar contenedores

```bash
docker compose start
```

### Verificar datos persistieron

```bash
docker compose exec database psql -U facelit_user -d facelit_db -c "
SELECT * FROM test_conexion;
"
```

**Respuesta esperada:** Los 2 registros siguen ahí

✅ Datos persisten después de reinicio

---

## Prueba 10: Reconstrucción Completa

### Detener y limpiar

```bash
docker compose down -v
```

### Reconstruir e iniciar

```bash
docker compose up -d --build
```

### Verificar todo funciona

```bash
docker compose ps
sleep 30
curl http://localhost:8080/actuator/health
```

**Respuesta esperada:** Todos los servicios inician y funcionan correctamente

✅ Sistema completamente funcional desde cero

---

## Prueba 11: Logs y Debugging

### Ver todos los logs

```bash
docker compose logs
```

### Logs en tiempo real

```bash
docker compose logs -f
```

### Logs de un servicio específico

```bash
docker compose logs -f backend
docker compose logs -f frontend
docker compose logs -f database
```

### Últimas 50 líneas

```bash
docker compose logs --tail=50
```

### Logs desde una fecha

```bash
docker compose logs --since 2024-01-15T10:00:00
```

✅ Sistema de logging funcional

---

## Prueba 12: Desde Otro Equipo (Intranet)

### Obtener IP de la máquina virtual

```bash
# Linux/Mac
hostname -I
ip addr show

# Windows (en PowerShell)
ipconfig
```

**Ejemplo:** `192.168.1.100`

### Desde otro equipo en la red

```bash
curl http://192.168.1.100:8080/actuator/health
```

### O desde navegador

```
http://192.168.1.100:3000
http://192.168.1.100:8080
```

✅ Aplicación accesible desde la intranet

---

## Matriz de Resultados (para actividad)

| Prueba | Comando | Resultado Esperado | ✓/✗ |
|--------|---------|-------------------|-----|
| 1 | docker compose ps | 3 servicios "Up" | |
| 2 | docker compose exec database pg_isready | accepting connections | |
| 3 | curl http://localhost:8080/actuator/health | status: UP | |
| 4 | docker compose exec backend curl http://database:5432 | connexión exitosa | |
| 5 | curl http://localhost:3000 | HTTP 200 | |
| 6 | docker compose exec frontend curl backend:8080 | responde | |
| 7 | docker volume ls \| grep facelit | 2+ volúmenes | |
| 8 | docker network ls \| grep facelit | 1 red | |
| 9 | Data persiste tras restart | Datos intactos | |
| 10 | docker compose up -d --build | Todo funciona | |
| 11 | docker compose logs | Sin errores críticos | |
| 12 | curl http://IP:8080 | Funciona desde intranet | |

---

## Troubleshooting Rápido

### Error: "Connection refused"

```bash
# Esperar más tiempo
sleep 60

# Verificar logs
docker compose logs backend
```

### Error: "Database not ready"

```bash
# Reiniciar solo la BD
docker compose restart database

# Esperar
sleep 15

# Verificar
docker compose logs database
```

### Error: "Out of memory"

```bash
# Ver uso
docker stats

# Limpiar imágenes sin usar
docker image prune -a
```

### Error: "Port already in use"

```bash
# Ver qué usa el puerto
lsof -i :8080

# Cambiar puerto en docker-compose.yml
# Cambiar "8080:8080" a "8081:8080"
```

---

**Última actualización:** 2026-08-18
**Versión:** 1.0
