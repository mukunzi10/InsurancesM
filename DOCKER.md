# 🐳 Docker Setup Guide - InsurancesM (WBSIC)

This guide walks through containerizing and running the entire insurance management system using Docker and Docker Compose.

---

## 📋 Prerequisites

- **Docker** 20.10+ ([Download](https://www.docker.com/products/docker-desktop))
- **Docker Compose** 2.0+ (usually bundled with Docker Desktop)
- **Git** for cloning the repo
- Minimum **2GB RAM** available for Docker

**Verify installation:**
```bash
docker --version
docker compose --version
```

---

## 🚀 Quick Start (3 steps)

### 1. Clone & Navigate
```bash
git clone https://github.com/yourusername/InsurancesM.git
cd InsurancesM
```

### 2. Configure Environment
```bash
# Copy environment template to .env
cp .env.example .env

# Edit .env with your config (database passwords, JWT secret, etc.)
# For development, the defaults work fine
nano .env  # or use your editor
```

### 3. Start All Services
```bash
# Build images and start containers
docker compose up --build

# Or run in background
docker compose up -d --build
```

**Expected output:**
```
✅ insurance_mongodb is running on port 27017
✅ insurance_backend is running on port 5000
✅ insurance_frontend is running on port 3000
```

**Access the app:**
- **Frontend:** http://localhost:3000
- **Backend API:** http://localhost:5000
- **API Docs:** http://localhost:5000/health

---

## 📦 What's Included

### Services Defined in `docker-compose.yml`

| Service | Image | Port | Status |
|---------|-------|------|--------|
| **MongoDB** | `mongo:7-alpine` | 27017 | Database |
| **Backend** | Custom Node.js | 5000 | API Server |
| **Frontend** | Custom React/Nginx | 3000 | Web UI |

---

## 🔧 Common Docker Commands

### View Running Containers
```bash
docker compose ps
```

### View Logs
```bash
# All services
docker compose logs -f

# Specific service
docker compose logs -f backend
docker compose logs -f frontend
docker compose logs -f mongodb
```

### Stop Services
```bash
docker compose stop
```

### Stop & Remove All (Clean slate)
```bash
docker compose down

# Also remove volumes (database data)
docker compose down -v
```

### Rebuild Images
```bash
docker compose build --no-cache
```

### Execute Command in Container
```bash
# Run backend seed
docker compose exec backend npm run seed

# Access MongoDB shell
docker compose exec mongodb mongosh -u admin -p password

# Get backend shell
docker compose exec backend sh
```

---

## 🛠️ Development Workflow

### Hot Reload (Auto-refresh on code changes)

**Frontend** (`React`):
- Changes in `frontend/src/` automatically refresh the browser
- Powered by `react-scripts` dev server

**Backend** (`Node.js`):
- Changes in `insurance-backend/src/` auto-restart the server
- Powered by `nodemon`

Just save files and the containers will reload!

### Modifying Code

```bash
# Edit frontend code
nano frontend/src/App.js

# Edit backend code
nano insurance-backend/src/controllers/authController.js

# Services will auto-reload within seconds
```

---

## 🗄️ Database Management

### Initialize Database with Sample Data

```bash
# Run seed script
docker compose exec backend npm run seed
```

### Connect to MongoDB Directly

```bash
# Using mongosh CLI
docker compose exec mongodb mongosh -u admin -p password insurance_db

# Example queries
db.users.find().pretty()
db.policies.find().pretty()
db.claims.find().pretty()
```

### Backup Database

```bash
docker compose exec mongodb mongodump --out=/data/backup --username admin --password password --authenticationDatabase admin
```

### Restore Database

```bash
docker compose exec mongodb mongorestore /data/backup --username admin --password password --authenticationDatabase admin
```

---

## 🔐 Environment Variables

### Backend (`.env`)
```env
NODE_ENV=development
PORT=5000
MONGODB_URI=mongodb://admin:password@mongodb:27017/insurance_db?authSource=admin
JWT_SECRET=your-secret-key
FRONTEND_URL=http://localhost:3000
```

### Frontend (`.env` auto-set via docker-compose)
```env
REACT_APP_API_URL=http://localhost:5000/api
```

### Docker Compose (`.env` at project root)
```env
MONGO_ROOT_USER=admin
MONGO_ROOT_PASSWORD=password
NODE_ENV=development
```

---

## 🚨 Troubleshooting

### Container Won't Start
```bash
# Check logs
docker compose logs backend

# Rebuild without cache
docker compose build --no-cache backend
docker compose up backend
```

### Port Already in Use
```bash
# Find process using port
sudo lsof -i :5000    # Backend
sudo lsof -i :3000    # Frontend
sudo lsof -i :27017   # MongoDB

# Change port in docker-compose.yml or kill process
kill -9 <PID>
```

### MongoDB Connection Error
```bash
# Check if MongoDB is healthy
docker compose ps mongodb

# View MongoDB logs
docker compose logs mongodb

# Restart MongoDB
docker compose restart mongodb
```

### Frontend Can't Reach Backend
- Ensure backend is running: `docker compose logs backend`
- Check `REACT_APP_API_URL` in `.env`
- Verify backend is listening on port 5000: `curl http://localhost:5000/health`

### Out of Disk Space
```bash
# Clean up unused images/volumes
docker system prune -a

# Remove all data
docker compose down -v
```

---

## 📊 Performance & Optimization

### Adjust Memory/CPU Limits (in `docker-compose.yml`)

```yaml
backend:
  deploy:
    resources:
      limits:
        cpus: '1'
        memory: 512M
      reservations:
        cpus: '0.5'
        memory: 256M
```

### Enable Caching for Faster Builds

```bash
docker compose build --progress=plain
```

---

## 🚀 Production Deployment

For production, use:
- Separate `docker-compose.prod.yml`
- Environment-specific `.env.prod`
- Health checks (already included)
- Non-root user in Dockerfile (already done for backend)
- Resource limits
- Persistent volumes for MongoDB

**Production template:**
```bash
docker compose -f docker-compose.prod.yml up -d
```

---

## 📝 Dockerfile Explained

### Backend (`insurance-backend/Dockerfile`)
- **Multi-stage build:** Development + Production stages
- **Base stage:** Installs production dependencies
- **Development stage:** Includes dev dependencies, runs with nodemon
- **Production stage:** Optimized, non-root user, health checks

### Frontend (`frontend/Dockerfile`)
- **Builder stage:** Builds React app with `npm run build`
- **Production stage:** Serves via Nginx with SPA routing
- **Nginx config:** Custom config for React routing, compression, caching

---

## 🔗 Useful Links

- [Docker Docs](https://docs.docker.com/)
- [Docker Compose Docs](https://docs.docker.com/compose/)
- [Node.js Docker Best Practices](https://nodejs.org/en/docs/guides/nodejs-docker-webapp/)
- [Nginx Documentation](https://nginx.org/en/docs/)
- [MongoDB Docker Hub](https://hub.docker.com/_/mongo)

---

## ✅ Checklist

- [ ] Docker Desktop installed & running
- [ ] `.env` file created from `.env.example`
- [ ] `docker compose up --build` runs without errors
- [ ] Frontend accessible at `http://localhost:3000`
- [ ] Backend accessible at `http://localhost:5000/health`
- [ ] Can login with test credentials
- [ ] Database seeded with sample data
- [ ] Hot reload works (edit file, save, refresh browser)

---

## 📞 Support

For issues or questions:
1. Check logs: `docker compose logs -f`
2. Review `Dockerfile` and `docker-compose.yml`
3. Verify `.env` configuration
4. Check port availability: `docker ps`
5. Test connectivity: `curl http://localhost:5000/health`

---

**Happy containerizing! 🚀🐳**
