# 🐳 Docker Compose Commands Reference
## EventPlanner Project - Phase 2

---

## 📋 Prerequisites

```bash
# Verify Docker is installed and running
docker --version
docker-compose --version

# Navigate to project root
cd FASTAPIPROJECT
```

---

## 🚀 Starting the Project

### **First Time Setup (Initial Build)**

```bash
# Build all images (takes 10-15 minutes first time)
docker-compose build

# Start all containers in background
docker-compose up -d

# View logs to verify everything started
docker-compose logs
```

### **Daily Startup (After First Build)**

```bash
# Start all containers
docker-compose up -d

# Check if everything is running
docker-compose ps
```

**Expected Output:**
```
Name         State   Ports
postgres_db  Up      0.0.0.0:5432->5432/tcp
backend      Up      0.0.0.0:8000->8000/tcp
frontend     Up      0.0.0.0:4200->80/tcp
```

---

## 🛑 Stopping the Project

### **Stop All Containers (Keep Data)**

```bash
# Stop all containers
docker-compose down

# Data persists in volumes ✅
```

### **Stop and Delete Everything (Including Data)**

```bash
# ⚠️ WARNING: This deletes your database!
docker-compose down -v

# Use this to start fresh
```

### **Stop Specific Service**

```bash
docker-compose stop backend
docker-compose stop frontend
docker-compose stop db
```

---

## 🔄 Restarting Services

### **Restart All Services**

```bash
docker-compose restart
```

### **Restart Specific Service**

```bash
docker-compose restart backend
docker-compose restart frontend
docker-compose restart db
```

---

## 🔨 Building & Rebuilding

### **Build All Services**

```bash
# Build all images
docker-compose build

# Build without using cache (fresh build)
docker-compose build --no-cache
```

### **Build Specific Service**

```bash
# Build only backend
docker-compose build backend

# Build only frontend
docker-compose build frontend
```

### **Rebuild and Restart (After Code Changes)**

```bash
# Rebuild and start
docker-compose up -d --build

# Or do it in steps:
docker-compose build
docker-compose up -d
```

---

## 📊 Monitoring & Logs

### **View Logs**

```bash
# View all logs
docker-compose logs

# View logs from specific service
docker-compose logs backend
docker-compose logs frontend
docker-compose logs db

# Follow logs in real-time (Ctrl+C to exit)
docker-compose logs -f

# Follow specific service logs
docker-compose logs -f backend

# Show last 50 lines
docker-compose logs --tail=50 backend

# Show logs from last 10 minutes
docker-compose logs --since 10m
```

### **Check Container Status**

```bash
# List all containers
docker-compose ps

# Show detailed info
docker-compose ps -a

# Check resource usage (CPU, Memory)
docker stats
```

---

## 🔍 Debugging & Troubleshooting

### **Enter Container (Interactive Shell)**

```bash
# Enter backend container
docker-compose exec backend bash

# Inside container:
ls                  # List files
python main.py      # Run Python
pip list           # Show packages
exit               # Exit container

# Enter database container
docker-compose exec db psql -U postgres -d eventplanner_db

# Inside PostgreSQL:
\dt                # List tables
\d users          # Describe users table
SELECT * FROM users;  # Query users
\q                # Exit
```

### **Run One-Time Commands**

```bash
# Check Python version in backend
docker-compose exec backend python --version

# List installed packages
docker-compose exec backend pip list

# Run database migrations
docker-compose exec backend alembic upgrade head

# Create new migration
docker-compose exec backend alembic revision --autogenerate -m "description"
```

### **View Container Logs for Errors**

```bash
# Check for errors in backend
docker-compose logs backend | grep -i error

# Check for errors in frontend
docker-compose logs frontend | grep -i error

# Check database initialization
docker-compose logs db | grep -i ready
```

---

## 🗄️ Database Operations

### **Access Database**

```bash
# Connect to PostgreSQL
docker-compose exec db psql -U postgres -d eventplanner_db

# Run SQL query directly
docker-compose exec db psql -U postgres -d eventplanner_db -c "SELECT * FROM users;"
```

### **Backup Database**

```bash
# Create backup
docker-compose exec db pg_dump -U postgres eventplanner_db > backup.sql

# Restore from backup
cat backup.sql | docker-compose exec -T db psql -U postgres -d eventplanner_db
```

### **Reset Database (Fresh Start)**

```bash
# Stop containers
docker-compose down -v

# This deletes the volume with all data
# Start fresh
docker-compose up -d
```

---

## 🧹 Cleanup Commands

### **Remove Stopped Containers**

```bash
docker-compose rm
```

### **Remove Unused Images**

```bash
# Remove dangling images
docker image prune

# Remove all unused images
docker image prune -a
```

### **Remove Unused Volumes**

```bash
docker volume prune
```

### **Full Cleanup (Everything)**

```bash
# ⚠️ WARNING: Removes all Docker data!
docker system prune -a --volumes

# Safer option: Only project containers
docker-compose down -v
docker-compose build --no-cache
```

---

## 🔧 Development Workflow

### **Morning Routine (Start Working)**

```bash
cd FASTAPIPROJECT
docker-compose up -d
docker-compose logs -f
# Press Ctrl+C when done reading logs
```

### **After Backend Code Changes**

```bash
# Backend has --reload flag, so just save files
# Check logs to see if reload happened
docker-compose logs -f backend
```

### **After Frontend Code Changes**

```bash
# Need to rebuild frontend
docker-compose build frontend
docker-compose up -d frontend

# Or combined:
docker-compose up -d --build frontend
```

### **After Database Schema Changes**

```bash
# Run migrations
docker-compose exec backend alembic upgrade head

# Or restart backend to auto-create tables
docker-compose restart backend
```

### **Evening Routine (Stop Working)**

```bash
docker-compose down
# Data is safe in volumes!
```

---

## 🌐 Access URLs

```bash
# After starting containers, access:

Frontend:
http://localhost:4200

Backend API:
http://localhost:8000

Backend API Docs (Swagger):
http://localhost:8000/docs

Database:
localhost:5432
Username: postgres
Password: password
Database: eventplanner_db
```

---

## 🐛 Common Issues & Quick Fixes

### **Port Already in Use**

```bash
# Stop local services
# Windows:
Stop-Service postgresql

# Mac:
brew services stop postgresql

# Or change port in docker-compose.yml
```

### **Container Won't Start**

```bash
# Check logs for errors
docker-compose logs [service-name]

# Restart specific service
docker-compose restart [service-name]

# Rebuild and restart
docker-compose up -d --build [service-name]
```

### **Database Connection Failed**

```bash
# Check database is running
docker-compose ps db

# Check database logs
docker-compose logs db

# Restart backend (wait for DB to be ready)
docker-compose restart backend
```

### **Changes Not Showing**

```bash
# For backend: Check logs for reload
docker-compose logs -f backend

# For frontend: Rebuild
docker-compose build frontend
docker-compose up -d frontend

# Clear browser cache
# Press Ctrl+Shift+Del in browser
```

### **Out of Disk Space**

```bash
# Check Docker disk usage
docker system df

# Clean up
docker system prune -a
docker volume prune
```

---

## 📦 Volume Management

### **List Volumes**

```bash
docker volume ls

# Find project volume
docker volume ls | grep fastapiproject
```

### **Inspect Volume**

```bash
# See volume details
docker volume inspect fastapiproject_pgdata
```

### **Backup Volume Data**

```bash
# Create backup of database volume
docker run --rm \
  -v fastapiproject_pgdata:/data \
  -v $(pwd):/backup \
  alpine tar czf /backup/pgdata-backup.tar.gz /data
```

---

## 🔍 Advanced Debugging

### **Check Container Health**

```bash
# Inspect container
docker inspect postgres_db
docker inspect backend
docker inspect frontend

# Check health status
docker inspect --format='{{.State.Health.Status}}' postgres_db
```

### **View Container Processes**

```bash
docker-compose top
```

### **Network Inspection**

```bash
# List networks
docker network ls

# Inspect project network
docker network inspect fastapiproject_default
```

---

## 🎯 Quick Command Cheatsheet

```bash
# Start everything
docker-compose up -d

# Stop everything
docker-compose down

# Restart everything
docker-compose restart

# View logs
docker-compose logs -f

# Rebuild and start
docker-compose up -d --build

# Check status
docker-compose ps

# Enter backend
docker-compose exec backend bash

# Enter database
docker-compose exec db psql -U postgres -d eventplanner_db

# Full cleanup and restart
docker-compose down -v
docker-compose build --no-cache
docker-compose up -d
```

---

## 📱 Essential 5 Commands (Daily Use)

```bash
# 1. Start project
docker-compose up -d

# 2. Check status
docker-compose ps

# 3. View logs
docker-compose logs -f

# 4. Restart service
docker-compose restart backend

# 5. Stop project
docker-compose down
```

---

## 🎓 Command Syntax Explained

```bash
docker-compose [command] [options] [service]

Examples:
docker-compose up -d              # Start all services
docker-compose up -d backend      # Start only backend
docker-compose logs -f backend    # Follow backend logs
docker-compose exec backend bash  # Execute bash in backend
docker-compose down -v            # Stop and remove volumes
```

---

## ⚠️ Important Notes

1. **Always run from project root** (`FASTAPIPROJECT/`)
2. **Data persists** with `docker-compose down`
3. **Data deleted** with `docker-compose down -v`
4. **Backend auto-reloads** on code changes
5. **Frontend needs rebuild** after changes
6. **First build takes time** (~10-15 min)
7. **Subsequent builds are fast** (~2-3 min)

---

**Generated:** December 2025  
**Project:** EventPlanner Phase 2  
**Docker Compose Version:** 3.9