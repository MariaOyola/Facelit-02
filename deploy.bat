@echo off
REM ========================================
REM Script de Despliegue - FaceLit Docker (Windows)
REM ========================================

setlocal enabledelayedexpansion

echo ========================================
echo   FaceLit Docker - Script de Despliegue
echo ========================================
echo.

REM Verificar Docker
echo [1/8] Verificando Docker...
docker --version > nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Docker no esta instalado
    exit /b 1
)
echo OK: Docker esta instalado
echo.

REM Crear .env si no existe
echo [2/8] Verificando variables de entorno...
if not exist .env (
    echo Creando .env desde .env.example...
    copy .env.example .env
    echo NOTA: Edita .env con tus valores antes de continuar
    echo Presiona cualquier tecla cuando estes listo...
    pause
) else (
    echo OK: Archivo .env existe
)
echo.

REM Validar estructura
echo [3/8] Validando estructura del proyecto...
if not exist "FaceLit-Backend" (
    echo ERROR: Carpeta FaceLit-Backend no encontrada
    exit /b 1
)
if not exist "FaceLit\FaceLit-fixed" (
    echo ERROR: Carpeta FaceLit\FaceLit-fixed no encontrada
    exit /b 1
)
if not exist "FaceLit-DB" (
    echo ERROR: Carpeta FaceLit-DB no encontrada
    exit /b 1
)
if not exist "docker-compose.yml" (
    echo ERROR: Archivo docker-compose.yml no encontrado
    exit /b 1
)
echo OK: Estructura valida
echo.

REM Construir imágenes
echo [4/8] Construyendo imagenes Docker (esto puede tomar varios minutos)...
docker compose build
if %errorlevel% neq 0 (
    echo ERROR: Fallo la construccion de imagenes
    exit /b 1
)
echo OK: Imagenes construidas
echo.

REM Iniciar servicios
echo [5/8] Iniciando servicios...
docker compose up -d
if %errorlevel% neq 0 (
    echo ERROR: Fallo al iniciar servicios
    exit /b 1
)
echo OK: Servicios iniciados
echo.

REM Verificar estado
echo [6/8] Estado de servicios:
echo.
docker compose ps
echo.

REM Esperar
echo [7/8] Esperando a que los servicios se inicialicen (30 segundos)...
timeout /t 30 /nobreak
echo.

REM Validar
echo [8/8] Validando conectividad...
echo.

echo Verificando Base de Datos...
docker compose exec -T database pg_isready -U facelit_user > nul 2>&1
if %errorlevel% equ 0 (
    echo OK: Base de Datos esta lista
) else (
    echo AVISO: Base de Datos aun no responde
)
echo.

echo Verificando Backend...
timeout /t 2 /nobreak > nul
curl http://localhost:8080/actuator/health > nul 2>&1
if %errorlevel% equ 0 (
    echo OK: Backend esta funcionando
) else (
    echo AVISO: Backend aun no responde
)
echo.

echo ========================================
echo   DESPLIEGUE COMPLETADO
echo ========================================
echo.

echo WEB ACCESIBLE EN:
echo   Frontend:  http://localhost:3000
echo   Backend:   http://localhost:8080
echo   Database:  localhost:5432
echo.

echo COMANDOS UTILES:
echo   Ver logs:      docker compose logs -f
echo   Detener:       docker compose stop
echo   Iniciar:       docker compose start
echo   Limpiar todo:  docker compose down -v
echo.

echo PRESIONA TECLA PARA SALIR
pause
