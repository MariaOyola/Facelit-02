#!/bin/bash

# ========================================
# Script de Despliegue - FaceLit Docker
# ========================================

set -e  # Salir si hay error

echo "🚀 Inicializando FaceLit con Docker Compose..."
echo ""

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Funciones
print_header() {
    echo -e "${BLUE}════════════════════════════════════════${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}════════════════════════════════════════${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

# Paso 1: Verificar Docker
print_header "PASO 1: Verificar Docker"

if ! command -v docker &> /dev/null; then
    print_error "Docker no está instalado"
    exit 1
fi

if ! command -v docker compose &> /dev/null; then
    print_error "Docker Compose no está instalado"
    exit 1
fi

DOCKER_VERSION=$(docker --version)
COMPOSE_VERSION=$(docker compose version)

print_success "Docker: $DOCKER_VERSION"
print_success "Docker Compose: $COMPOSE_VERSION"
echo ""

# Paso 2: Crear archivo .env si no existe
print_header "PASO 2: Configurar variables de entorno"

if [ ! -f .env ]; then
    print_warning ".env no encontrado, creando desde .env.example..."
    cp .env.example .env
    print_success ".env creado. Edítalo según sea necesario:"
    echo "   nano .env   (Linux/Mac)"
    echo "   notepad .env (Windows)"
else
    print_success ".env ya existe"
fi

echo ""

# Paso 3: Validar estructura
print_header "PASO 3: Validar estructura del proyecto"

if [ ! -d "FaceLit-Backend" ]; then
    print_error "Carpeta FaceLit-Backend no encontrada"
    exit 1
fi

if [ ! -d "FaceLit/FaceLit-fixed" ]; then
    print_error "Carpeta FaceLit/FaceLit-fixed no encontrada"
    exit 1
fi

if [ ! -d "FaceLit-DB" ]; then
    print_error "Carpeta FaceLit-DB no encontrada"
    exit 1
fi

if [ ! -f "docker-compose.yml" ]; then
    print_error "Archivo docker-compose.yml no encontrado"
    exit 1
fi

print_success "FaceLit-Backend encontrado"
print_success "FaceLit/FaceLit-fixed encontrado"
print_success "FaceLit-DB encontrado"
print_success "docker-compose.yml encontrado"
echo ""

# Paso 4: Verificar puertos disponibles
print_header "PASO 4: Verificar puertos disponibles"

check_port() {
    if lsof -i :$1 &> /dev/null; then
        print_warning "Puerto $1 ya está en uso"
        return 1
    else
        print_success "Puerto $1 disponible"
        return 0
    fi
}

check_port 3000 || print_warning "Frontend (3000) puede tener conflicto"
check_port 8080 || print_warning "Backend (8080) puede tener conflicto"
check_port 5432 || print_warning "Database (5432) puede tener conflicto"
echo ""

# Paso 5: Construir imágenes
print_header "PASO 5: Construir imágenes Docker"

echo "Esto puede tomar varios minutos la primera vez..."
echo ""

if docker compose build; then
    print_success "Imágenes construidas exitosamente"
else
    print_error "Error al construir imágenes"
    exit 1
fi
echo ""

# Paso 6: Iniciar servicios
print_header "PASO 6: Iniciar servicios"

echo "Levantando contenedores (modo background)..."
docker compose up -d

sleep 3

print_success "Contenedores iniciados"
echo ""

# Paso 7: Verificar estado
print_header "PASO 7: Verificar estado de servicios"

echo ""
docker compose ps
echo ""

# Esperar a que los servicios estén listos
print_header "PASO 8: Esperar inicialización (30 segundos)"

for i in {30..1}; do
    echo -ne "Esperando... ${i}s \r"
    sleep 1
done
echo ""
echo ""

# Paso 9: Validar conectividad
print_header "PASO 9: Validar conectividad"

echo "Probando Base de Datos..."
if docker compose exec -T database pg_isready -U facelit_user &> /dev/null; then
    print_success "Base de Datos está lista"
else
    print_warning "Base de Datos aún no responde"
fi

echo ""
echo "Probando Backend..."
if curl -s http://localhost:8080/actuator/health > /dev/null 2>&1; then
    print_success "Backend está funcionando"
    curl -s http://localhost:8080/actuator/health | grep -q UP && print_success "Backend health: UP" || print_warning "Backend health: DEGRADED"
else
    print_warning "Backend aún no responde"
fi

echo ""
echo "Probando Frontend..."
if curl -s http://localhost:3000 > /dev/null 2>&1; then
    print_success "Frontend está funcionando"
else
    print_warning "Frontend aún no responde (puede estar compilando)"
fi

echo ""

# Paso 10: Resumen final
print_header "✅ DESPLIEGUE COMPLETADO"

echo ""
echo "🌐 Acceso a servicios:"
echo "   Frontend:  http://localhost:3000"
echo "   Backend:   http://localhost:8080"
echo "   Database:  localhost:5432"
echo ""
echo "📋 Comandos útiles:"
echo "   Ver logs:           docker compose logs -f"
echo "   Ver logs (backend): docker compose logs -f backend"
echo "   Detener servicios:  docker compose stop"
echo "   Iniciar servicios:  docker compose start"
echo "   Limpiar todo:       docker compose down -v"
echo ""
echo "📖 Documentación:"
echo "   - DOCKER_SETUP.md   (Guía completa)"
echo "   - ARQUITECTURA.md   (Detalles técnicos)"
echo ""
echo "🎓 Para la actividad académica:"
echo "   1. Toma captura de: docker compose ps"
echo "   2. Prueba acceso a http://localhost:3000"
echo "   3. Prueba acceso a http://localhost:8080/actuator/health"
echo "   4. Verifica logs con: docker compose logs"
echo ""
