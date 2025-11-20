# ============================================
# Makefile - Docker Commands
# Usage: make help
# ============================================

.PHONY: help build up down logs seed restart clean test

# Colors for output
BLUE := \033[0;34m
GREEN := \033[0;32m
RED := \033[0;31m
YELLOW := \033[1;33m
NC := \033[0m # No Color

help:
	@echo "$(BLUE)InsurancesM - Docker Commands$(NC)"
	@echo ""
	@echo "$(GREEN)Development:$(NC)"
	@echo "  make build           - Build all images"
	@echo "  make up              - Start all services"
	@echo "  make down            - Stop all services"
	@echo "  make restart         - Restart all services"
	@echo "  make logs            - View logs (all services)"
	@echo "  make logs-backend    - View backend logs"
	@echo "  make logs-frontend   - View frontend logs"
	@echo "  make logs-db         - View database logs"
	@echo ""
	@echo "$(GREEN)Database:$(NC)"
	@echo "  make seed            - Seed database with sample data"
	@echo "  make db-backup       - Backup MongoDB"
	@echo "  make db-restore      - Restore MongoDB"
	@echo "  make db-shell        - Open MongoDB shell"
	@echo ""
	@echo "$(GREEN)Backend:$(NC)"
	@echo "  make backend-shell   - Access backend container shell"
	@echo "  make backend-lint    - Run linter on backend"
	@echo "  make backend-test    - Run backend tests"
	@echo ""
	@echo "$(GREEN)Frontend:$(NC)"
	@echo "  make frontend-shell  - Access frontend container shell"
	@echo "  make frontend-build  - Build frontend (production)"
	@echo ""
	@echo "$(GREEN)Maintenance:$(NC)"
	@echo "  make clean           - Remove all containers & volumes"
	@echo "  make prune           - Remove unused Docker resources"
	@echo "  make status          - Show container status"
	@echo ""

build:
	@echo "$(BLUE)Building Docker images...$(NC)"
	docker compose build

up:
	@echo "$(BLUE)Starting services...$(NC)"
	docker compose up -d
	@echo "$(GREEN)✓ Services started!$(NC)"
	@echo "Frontend: http://localhost:3000"
	@echo "Backend:  http://localhost:5000"
	@echo "Database: mongodb://admin:password@localhost:27017"

down:
	@echo "$(BLUE)Stopping services...$(NC)"
	docker compose down
	@echo "$(GREEN)✓ Services stopped$(NC)"

restart:
	@echo "$(BLUE)Restarting services...$(NC)"
	docker compose restart
	@echo "$(GREEN)✓ Services restarted$(NC)"

logs:
	@echo "$(BLUE)Showing logs (Ctrl+C to exit)...$(NC)"
	docker compose logs -f

logs-backend:
	@echo "$(BLUE)Backend logs:$(NC)"
	docker compose logs -f backend

logs-frontend:
	@echo "$(BLUE)Frontend logs:$(NC)"
	docker compose logs -f frontend

logs-db:
	@echo "$(BLUE)Database logs:$(NC)"
	docker compose logs -f mongodb

seed:
	@echo "$(BLUE)Seeding database...$(NC)"
	docker compose exec backend npm run seed
	@echo "$(GREEN)✓ Database seeded$(NC)"

db-backup:
	@echo "$(BLUE)Backing up MongoDB...$(NC)"
	docker compose exec mongodb mongodump --out=/data/backup --username admin --password password --authenticationDatabase admin
	@echo "$(GREEN)✓ Backup complete$(NC)"

db-restore:
	@echo "$(BLUE)Restoring MongoDB...$(NC)"
	docker compose exec mongodb mongorestore /data/backup --username admin --password password --authenticationDatabase admin
	@echo "$(GREEN)✓ Restore complete$(NC)"

db-shell:
	@echo "$(BLUE)Opening MongoDB shell...$(NC)"
	docker compose exec mongodb mongosh -u admin -p password insurance_db

backend-shell:
	@echo "$(BLUE)Opening backend shell...$(NC)"
	docker compose exec backend sh

backend-lint:
	@echo "$(BLUE)Running backend linter...$(NC)"
	docker compose exec backend npm run lint

backend-test:
	@echo "$(BLUE)Running backend tests...$(NC)"
	docker compose exec backend npm test

frontend-shell:
	@echo "$(BLUE)Opening frontend shell...$(NC)"
	docker compose exec frontend sh

frontend-build:
	@echo "$(BLUE)Building frontend for production...$(NC)"
	docker compose exec frontend npm run build
	@echo "$(GREEN)✓ Build complete$(NC)"

clean:
	@echo "$(RED)Removing all containers & volumes...$(NC)"
	docker compose down -v
	@echo "$(GREEN)✓ Clean complete$(NC)"

prune:
	@echo "$(RED)Pruning Docker system...$(NC)"
	docker system prune -a --volumes
	@echo "$(GREEN)✓ Prune complete$(NC)"

status:
	@echo "$(BLUE)Container status:$(NC)"
	docker compose ps

.DEFAULT_GOAL := help
