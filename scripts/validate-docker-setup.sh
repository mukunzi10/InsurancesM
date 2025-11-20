#!/bin/bash

# ============================================
# Docker Setup Validation Script
# Validates all Docker files and configs
# ============================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   Docker Setup Validation Report      ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo ""

failed=0
passed=0

# Function to check file exists
check_file() {
    local filepath=$1
    local description=$2
    
    if [ -f "$PROJECT_ROOT/$filepath" ]; then
        echo -e "${GREEN}✓${NC} $description"
        ((passed++))
        return 0
    else
        echo -e "${RED}✗${NC} $description (NOT FOUND: $filepath)"
        ((failed++))
        return 1
    fi
}

# Function to check file contains text
check_content() {
    local filepath=$1
    local pattern=$2
    local description=$3
    
    if grep -q "$pattern" "$PROJECT_ROOT/$filepath" 2>/dev/null; then
        echo -e "${GREEN}✓${NC} $description"
        ((passed++))
        return 0
    else
        echo -e "${RED}✗${NC} $description (NOT FOUND in $filepath)"
        ((failed++))
        return 1
    fi
}

# Function to check command exists
check_command() {
    local command=$1
    local description=$2
    
    if command -v $command &> /dev/null; then
        echo -e "${GREEN}✓${NC} $description"
        ((passed++))
        return 0
    else
        echo -e "${YELLOW}⚠${NC} $description (optional: install if needed)"
        return 0
    fi
}

# ========== Check Dockerfiles ==========
echo -e "${YELLOW}1. Checking Dockerfiles...${NC}"
check_file "frontend/Dockerfile" "Frontend Dockerfile"
check_file "insurance-backend/Dockerfile" "Backend Dockerfile"
check_content "frontend/Dockerfile" "nginx" "Frontend uses Nginx"
check_content "insurance-backend/Dockerfile" "dumb-init" "Backend has dumb-init"
check_content "insurance-backend/Dockerfile" "HEALTHCHECK" "Backend has HEALTHCHECK"
echo ""

# ========== Check Docker Compose ==========
echo -e "${YELLOW}2. Checking Docker Compose Files...${NC}"
check_file "docker-compose.yml" "Development docker-compose.yml"
check_file "docker-compose.prod.yml" "Production docker-compose.prod.yml"
check_content "docker-compose.yml" "mongodb" "Dev compose has MongoDB"
check_content "docker-compose.yml" "backend" "Dev compose has Backend"
check_content "docker-compose.yml" "frontend" "Dev compose has Frontend"
check_content "docker-compose.prod.yml" "resources:" "Prod compose has resource limits"
echo ""

# ========== Check Configuration Files ==========
echo -e "${YELLOW}3. Checking Configuration Files...${NC}"
check_file "frontend/nginx.conf" "Nginx configuration"
check_file "frontend/.dockerignore" "Frontend .dockerignore"
check_file "insurance-backend/.dockerignore" "Backend .dockerignore"
check_file ".env.example" "Root .env.example"
check_file "frontend/.env.example" "Frontend .env.example"
check_file "insurance-backend/.env.example" "Backend .env.example"
check_content "frontend/nginx.conf" "try_files" "Nginx has SPA routing"
check_content "frontend/nginx.conf" "gzip" "Nginx has gzip compression"
echo ""

# ========== Check Automation Files ==========
echo -e "${YELLOW}4. Checking Automation & Tools...${NC}"
check_file "Makefile" "Makefile"
check_file "scripts/health-check.sh" "Health check script"
check_file ".github/workflows/docker-build.yml" "GitHub Actions workflow"
check_content "Makefile" "make up" "Makefile has 'up' target"
check_content "Makefile" "make down" "Makefile has 'down' target"
check_content "Makefile" "make logs" "Makefile has 'logs' target"
check_content "Makefile" "make seed" "Makefile has 'seed' target"
echo ""

# ========== Check Documentation ==========
echo -e "${YELLOW}5. Checking Documentation...${NC}"
check_file "DOCKER.md" "DOCKER.md guide"
check_file "DOCKER-QUICK-REFERENCE.md" "Quick reference"
check_file "DOCKER-SETUP-SUMMARY.md" "Setup summary"
check_content "README.md" "docker compose" "README mentions Docker"
check_content "DOCKER.md" "Prerequisites" "DOCKER.md has prerequisites"
check_content "DOCKER-QUICK-REFERENCE.md" "Getting Started" "Quick ref has quick start"
echo ""

# ========== Check System Requirements ==========
echo -e "${YELLOW}6. Checking System Requirements...${NC}"
check_command "docker" "Docker installed"
check_command "docker-compose" "Docker Compose installed"
check_command "curl" "curl installed (optional)"
check_command "make" "GNU Make installed (optional)"
echo ""

# ========== Validate Syntax ==========
echo -e "${YELLOW}7. Validating Docker Compose Syntax...${NC}"
if command -v docker-compose &> /dev/null; then
    if docker-compose -f "$PROJECT_ROOT/docker-compose.yml" config > /dev/null 2>&1; then
        echo -e "${GREEN}✓${NC} docker-compose.yml syntax valid"
        ((passed++))
    else
        echo -e "${RED}✗${NC} docker-compose.yml syntax error"
        ((failed++))
    fi
    
    if docker-compose -f "$PROJECT_ROOT/docker-compose.prod.yml" config > /dev/null 2>&1; then
        echo -e "${GREEN}✓${NC} docker-compose.prod.yml syntax valid"
        ((passed++))
    else
        echo -e "${RED}✗${NC} docker-compose.prod.yml syntax error"
        ((failed++))
    fi
else
    echo -e "${YELLOW}⚠${NC} Docker Compose not installed - skipping syntax check"
fi
echo ""

# ========== Summary ==========
echo -e "${BLUE}════════════════════════════════════════${NC}"
echo -e "${BLUE}Validation Summary:${NC}"
echo -e "${GREEN}Passed: $passed${NC}"
echo -e "${RED}Failed: $failed${NC}"
echo ""

if [ $failed -eq 0 ]; then
    echo -e "${GREEN}✓ All Docker setup files are in place!${NC}"
    echo ""
    echo "Next steps:"
    echo "  1. Review configuration files (.env, etc.)"
    echo "  2. Run: docker compose up --build"
    echo "  3. Access: http://localhost:3000"
    echo ""
    echo "For commands: make help"
    echo "For details: cat DOCKER.md"
    exit 0
else
    echo -e "${RED}✗ Some checks failed. Please review above.${NC}"
    exit 1
fi
