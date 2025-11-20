# 🐳 Docker Quick Reference Card

## 🚀 Getting Started

```bash
# Start services
make up

# Stop services
make down

# View all services
make status

# View logs
make logs
```

---

## 📊 Container Monitoring

```bash
# Show running containers
docker compose ps

# View live logs (all)
docker compose logs -f

# View service-specific logs
docker compose logs -f backend
docker compose logs -f frontend
docker compose logs -f mongodb

# Follow container output
docker compose logs --tail=100 -f backend

# Check container resource usage
docker compose stats
```

---

## 🔧 Service Management

```bash
# Restart all services
make restart

# Rebuild images
docker compose build --no-cache

# Rebuild specific service
docker compose build --no-cache backend

# Start specific service
docker compose up -d backend

# Stop specific service
docker compose stop frontend

# Remove all containers (keep volumes)
docker compose down

# Remove all containers & volumes
docker compose down -v
```

---

## 🗄️ Database Operations

```bash
# Seed database
make seed

# Access MongoDB shell
make db-shell

# Run MongoDB command
docker compose exec mongodb mongosh -u admin -p password insurance_db

# Query users
db.users.find().pretty()

# Query policies
db.policies.find().limit(5).pretty()

# Backup database
make db-backup

# Restore database
make db-restore
```

---

## 💻 Execute Commands in Containers

```bash
# Backend shell
make backend-shell
docker compose exec backend sh

# Run npm commands in backend
docker compose exec backend npm run dev
docker compose exec backend npm run lint

# Frontend shell
make frontend-shell
docker compose exec frontend sh

# MongoDB shell
docker compose exec mongodb mongosh -u admin -p password
```

---

## 🔍 Troubleshooting

```bash
# Check health
bash scripts/health-check.sh

# View detailed container info
docker compose ps --services
docker inspect <container_id>

# Check network
docker network ls
docker compose exec backend ping mongodb

# Check disk usage
docker system df

# Clean up unused resources
make prune
make clean
```

---

## 🌐 API Endpoints

| Service | URL | Purpose |
|---------|-----|---------|
| **Frontend** | http://localhost:3000 | React App |
| **Backend API** | http://localhost:5000/api | REST API |
| **Health** | http://localhost:5000/health | Status |
| **MongoDB** | localhost:27017 | Database |

---

## 📁 Important Files

| File | Purpose |
|------|---------|
| `docker-compose.yml` | Development setup |
| `docker-compose.prod.yml` | Production setup |
| `insurance-backend/Dockerfile` | Backend image |
| `frontend/Dockerfile` | Frontend image |
| `frontend/nginx.conf` | Nginx config |
| `.env.example` | Environment template |
| `Makefile` | Useful commands |

---

## 🚀 Production Deployment

```bash
# Build for production
docker compose -f docker-compose.prod.yml build

# Deploy to production
docker compose -f docker-compose.prod.yml up -d

# Check production logs
docker compose -f docker-compose.prod.yml logs -f

# Scale backend
docker compose -f docker-compose.prod.yml up -d --scale backend=3
```

---

## 🔐 Security Tips

✅ Use strong JWT_SECRET  
✅ Change default MongoDB credentials  
✅ Use environment variables for secrets  
✅ Enable health checks  
✅ Set resource limits  
✅ Use non-root user (backend)  
✅ Keep images updated  
✅ Use .dockerignore  

---

## 📝 Environment Variables

**Backend (.env):**
```env
NODE_ENV=development
MONGODB_URI=mongodb://admin:password@mongodb:27017/insurance_db
JWT_SECRET=your-secret-key
FRONTEND_URL=http://localhost:3000
```

**Frontend (.env):**
```env
REACT_APP_API_URL=http://localhost:5000/api
```

**Docker Compose (.env):**
```env
MONGO_ROOT_USER=admin
MONGO_ROOT_PASSWORD=password
```

---

## 🎯 Common Issues & Fixes

### Port already in use
```bash
lsof -i :5000  # Find process
kill -9 <PID>  # Kill process
```

### Container won't start
```bash
docker compose logs backend  # Check logs
docker compose build --no-cache backend  # Rebuild
```

### MongoDB connection error
```bash
docker compose restart mongodb
docker compose logs mongodb
```

### Frontend can't reach backend
```bash
curl http://localhost:5000/health  # Test backend
# Check REACT_APP_API_URL in .env
```

### Out of disk space
```bash
docker system prune -a  # Clean up
make clean              # Remove all
```

---

## 📞 Help

```bash
make help          # Show all commands
docker --help      # Docker commands
docker compose --help  # Docker Compose commands
```

---

**For detailed guide: See [DOCKER.md](./DOCKER.md)**
