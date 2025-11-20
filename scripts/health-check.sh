#!/bin/bash

# ============================================
# Docker Health Check Script
# Monitors the health of all services
# ============================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$SCRIPT_DIR"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  InsurancesM - Docker Health Check    ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo ""

# Function to check container health
check_container() {
    local container_name=$1
    local expected_state=$2
    
    local state=$(docker compose ps $container_name --format "{{.State}}" 2>/dev/null || echo "unknown")
    
    if [ "$state" = "$expected_state" ]; then
        echo -e "${GREEN}✓${NC} $container_name is $state"
        return 0
    else
        echo -e "${RED}✗${NC} $container_name is $state (expected: $expected_state)"
        return 1
    fi
}

# Function to check port
check_port() {
    local port=$1
    local service=$2
    
    if timeout 2 bash -c "echo > /dev/tcp/localhost/$port" 2>/dev/null; then
        echo -e "${GREEN}✓${NC} $service listening on port $port"
        return 0
    else
        echo -e "${RED}✗${NC} $service NOT responding on port $port"
        return 1
    fi
}

# Function to check API health
check_api_health() {
    local url=$1
    local service=$2
    
    if response=$(curl -s -w "\n%{http_code}" "$url" 2>/dev/null); then
        http_code=$(echo "$response" | tail -n1)
        if [ "$http_code" = "200" ]; then
            echo -e "${GREEN}✓${NC} $service API is healthy"
            return 0
        else
            echo -e "${RED}✗${NC} $service API returned HTTP $http_code"
            return 1
        fi
    else
        echo -e "${RED}✗${NC} $service API is unreachable"
        return 1
    fi
}

failed=0

# Check containers
echo -e "${YELLOW}Checking Containers...${NC}"
check_container "insurance_mongodb" "running" || ((failed++))
check_container "insurance_backend" "running" || ((failed++))
check_container "insurance_frontend" "running" || ((failed++))
echo ""

# Check ports
echo -e "${YELLOW}Checking Ports...${NC}"
check_port "27017" "MongoDB" || ((failed++))
check_port "5000" "Backend API" || ((failed++))
check_port "3000" "Frontend" || ((failed++))
echo ""

# Check API health
echo -e "${YELLOW}Checking API Health...${NC}"
check_api_health "http://localhost:5000/health" "Backend" || ((failed++))
check_api_health "http://localhost:3000/" "Frontend" || ((failed++))
echo ""

# Show resource usage
echo -e "${YELLOW}Resource Usage...${NC}"
docker compose stats --no-stream 2>/dev/null || echo "Stats unavailable"
echo ""

# Summary
echo -e "${BLUE}════════════════════════════════════════${NC}"
if [ $failed -eq 0 ]; then
    echo -e "${GREEN}All services are healthy! ✓${NC}"
    exit 0
else
    echo -e "${RED}$failed service(s) have issues ✗${NC}"
    echo ""
    echo "Troubleshooting:"
    echo "  1. Check logs: docker compose logs -f"
    echo "  2. Restart services: docker compose restart"
    echo "  3. Rebuild: docker compose up --build"
    exit 1
fi
