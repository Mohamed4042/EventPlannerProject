# 🐳 Docker Commands Without Compose
## EventPlanner Project - Manual Container Management

---

## 📋 Overview

This guide shows how to run the EventPlanner project using **pure Docker commands** without docker-compose. This is useful for understanding how Docker works at a lower level.

**⚠️ Note:** Using docker-compose is much easier! This is for learning purposes.

---

## 🏗️ Step 1: Create Docker Network

First, create a network so containers can communicate:

```bash
# Create network
docker network create eventplanner_network

# Verify network created
docker network ls | grep eventplanner
```

**Why?** Containers need to be on the same network to talk to each other.

---

## 🗄️ Step 2: Create Volume for Database

Create a volume to persist database data:

```bash
# Create volume
docker volume create pgdata

# Verify volume created
docker volume ls | grep pgdata
```

**Why?** Data survives container restarts.

---

## 🗄️ Step 3: Start Database Container

### **Build Database Image (Option A - Custom)**

```bash
# Navigate to database folder
cd FASTAPIPROJECT/database

# Build database image
docker build -t eventplanner-db:latest .

# Go back to root
cd ..
```

### **Use Official Image (Option B - Recommended)**

```bash
# Skip building, use official PostgreSQL image
# (We'll use this in the run command)
```

### **Run Database Container**

```bash
docker run -d \
  --name postgres_db \
  --network eventplanner_network \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=password \
  -e POSTGRES_DB=eventplanner_db \
  -v pgdata:/var/lib/postgresql/data \
  -p 5432:5432 \
  postgres:15

# Verify container is running
docker ps | grep postgres_db
```

**Command Breakdown:**
- `-d` = Run in background (detached)
- `--name postgres_db` = Container name
- `--network eventplanner_network` = Connect to our network
- `-e POSTGRES_USER=postgres` = Set environment variable
- `-v pgdata:/var/lib/postgresql/data` = Mount volume
- `-p 5432:5432` = Map port 5432 to host
- `postgres:15` = Image to use

### **Check Database Logs**

```bash
# View logs
docker logs postgres_db

# Follow logs
docker logs -f postgres_db

# Should see: "database system is ready to accept connections"
```

### **Wait for Database to be Ready**

```bash
# Test if database is ready
docker exec postgres_db pg_isready -U postgres

# Should output: postgres_db:5432 - accepting connections
```

---

## 🐍 Step 4: Build Backend Image

### **Navigate to Backend**

```bash
cd FASTAPIPROJECT/backend
```

### **Build Backend Image**

```bash
# Build image
docker build -t eventplanner-backend:latest .

# This takes 5-10 minutes first time
```

**Watch for:**
```
Step 1/8 : FROM python:3.11-slim
Step 2/8 : WORKDIR /app
Step 3/8 : RUN apt-get update...
...
Successfully built abc123def456
Successfully tagged eventplanner-backend:latest
```

### **Verify Image Created**

```bash
docker images | grep eventplanner-backend
```

---

## 🚀 Step 5: Run Backend Container

```bash
docker run -d \
  --name backend \
  --network eventplanner_network \
  -e DATABASE_URL=postgresql://postgres:password@postgres_db:5432/eventplanner_db \
  -p 8000:8000 \
  eventplanner-backend:latest

# Verify backend is running
docker ps | grep backend
```

**Command Breakdown:**
- `-d` = Background
- `--name backend` = Container name
- `--network eventplanner_network` = Same network as database
- `-e DATABASE_URL=...` = Database connection string
- `-p 8000:8000` = Map port 8000
- `eventplanner-backend:latest` = Image to run

**Important:** Use `postgres_db` as hostname (container name), not `localhost`!

### **Check Backend Logs**

```bash
# View logs
docker logs backend

# Follow logs
docker logs -f backend

# Should see:
# INFO:     Uvicorn running on http://0.0.0.0:8000
# 🔗 Connecting to database: postgresql://postgres:password@postgres_db:5432/eventplanner_db
# INFO:     Application startup complete.
```

### **Test Backend**

```bash
# Test API endpoint
curl http://localhost:8000/

# Should return: {"message":"EventPlanner API is running"}

# Or open in browser:
# http://localhost:8000/docs
```

---

## 🎨 Step 6: Build Frontend Image

### **Navigate to Frontend**

```bash
cd FASTAPIPROJECT/frontend
```

### **Build Frontend Image**

```bash
# Build image (multi-stage build)
docker build -t eventplanner-frontend:latest .

# This takes 3-5 minutes
```

**Watch for:**
```
Step 1/10 : FROM node:20-alpine AS builder
...
Step 6/10 : RUN npm run build...
...
Step 7/10 : FROM nginx:1.25-alpine
...
Successfully built xyz789abc123
Successfully tagged eventplanner-frontend:latest
```

### **Verify Image Created**

```bash
docker images | grep eventplanner-frontend
```

---

## 🌐 Step 7: Run Frontend Container

```bash
docker run -d \
  --name frontend \
  --network eventplanner_network \
  -p 4200:80 \
  eventplanner-frontend:latest

# Verify frontend is running
docker ps | grep frontend
```

**Command Breakdown:**
- `-d` = Background
- `--name frontend` = Container name
- `--network eventplanner_network` = Same network
- `-p 4200:80` = Map Nginx port 80 to host port 4200
- `eventplanner-frontend:latest` = Image to run

### **Check Frontend Logs**

```bash
docker logs frontend

# Nginx should show it's running
```

### **Test Frontend**

```bash
# Open in browser:
# http://localhost:4200

# Should see the login page
```

---

## ✅ Step 8: Verify Everything is Running

### **Check All Containers**

```bash
# List all running containers
docker ps

# Should see 3 containers:
# CONTAINER ID   IMAGE                           STATUS    PORTS
# abc123def456   eventplanner-frontend:latest   Up        0.0.0.0:4200->80/tcp
# def789ghi012   eventplanner-backend:latest    Up        0.0.0.0:8000->8000/tcp
# ghi345jkl678   postgres:15                    Up        0.0.0.0:5432->5432/tcp
```

### **Test Complete Flow**

1. **Frontend:** http://localhost:4200
2. **Backend API:** http://localhost:8000/docs
3. **Create account** and test the app

---

## 🛑 Stopping Containers

### **Stop All Containers**

```bash
# Stop each container
docker stop frontend
docker stop backend
docker stop postgres_db

# Verify all stopped
docker ps -a
```

### **Remove Containers**

```bash
# Remove stopped containers
docker rm frontend
docker rm backend
docker rm postgres_db

# Verify removed
docker ps -a
```

**Note:** Data is still in the volume!

---

## 🔄 Restarting Containers

### **Start Existing Containers**

```bash
# Start containers (if stopped but not removed)
docker start postgres_db
docker start backend
docker start frontend

# Check status
docker ps
```

### **Recreate Containers (If Removed)**

Run the same `docker run` commands from Steps 3, 5, and 7:

```bash
# 1. Start database
docker run -d --name postgres_db --network eventplanner_network \
  -e POSTGRES_USER=postgres -e POSTGRES_PASSWORD=password \
  -e POSTGRES_DB=eventplanner_db -v pgdata:/var/lib/postgresql/data \
  -p 5432:5432 postgres:15

# 2. Wait a few seconds, then start backend
docker run -d --name backend --network eventplanner_network \
  -e DATABASE_URL=postgresql://postgres:password@postgres_db:5432/eventplanner_db \
  -p 8000:8000 eventplanner-backend:latest

# 3. Start frontend
docker run -d --name frontend --network eventplanner_network \
  -p 4200:80 eventplanner-frontend:latest
```

---

## 🔨 Rebuilding After Code Changes

### **Backend Changes**

```bash
# 1. Stop and remove container
docker stop backend
docker rm backend

# 2. Rebuild image
cd FASTAPIPROJECT/backend
docker build -t eventplanner-backend:latest .

# 3. Run new container
docker run -d --name backend --network eventplanner_network \
  -e DATABASE_URL=postgresql://postgres:password@postgres_db:5432/eventplanner_db \
  -p 8000:8000 eventplanner-backend:latest
```

### **Frontend Changes**

```bash
# 1. Stop and remove container
docker stop frontend
docker rm frontend

# 2. Rebuild image
cd FASTAPIPROJECT/frontend
docker build -t eventplanner-frontend:latest .

# 3. Run new container
docker run -d --name frontend --network eventplanner_network \
  -p 4200:80 eventplanner-frontend:latest
```

---

## 📊 Monitoring & Logs

### **View Logs**

```bash
# View logs for each service
docker logs postgres_db
docker logs backend
docker logs frontend

# Follow logs in real-time
docker logs -f backend

# Last 50 lines
docker logs --tail=50 backend

# Logs from last 10 minutes
docker logs --since 10m backend
```

### **Check Container Stats**

```bash
# Real-time stats (CPU, Memory, Network)
docker stats

# Specific container
docker stats backend
```

### **Check Container Details**

```bash
# Detailed info
docker inspect backend
docker inspect postgres_db
docker inspect frontend

# Check specific field
docker inspect --format='{{.State.Status}}' backend
```

---

## 🔍 Debugging

### **Enter Container Shell**

```bash
# Enter backend container
docker exec -it backend bash

# Inside container:
ls                    # List files
python --version      # Check Python
pip list             # List packages
env                  # Show environment variables
exit                 # Exit

# Enter database container
docker exec -it postgres_db psql -U postgres -d eventplanner_db

# Inside PostgreSQL:
\dt                  # List tables
SELECT * FROM users; # Query
\q                   # Exit
```

### **Run Commands in Container**

```bash
# Without entering the container
docker exec backend python --version
docker exec backend pip list
docker exec backend alembic upgrade head

# Database queries
docker exec postgres_db psql -U postgres -d eventplanner_db -c "SELECT * FROM users;"
```

### **Check Network**

```bash
# List containers on network
docker network inspect eventplanner_network

# Test connectivity from backend to database
docker exec backend ping postgres_db
```

---

## 🗄️ Database Operations

### **Backup Database**

```bash
# Create backup
docker exec postgres_db pg_dump -U postgres eventplanner_db > backup.sql

# Verify backup file
ls -lh backup.sql
```

### **Restore Database**

```bash
# Restore from backup
cat backup.sql | docker exec -i postgres_db psql -U postgres -d eventplanner_db
```

### **Access Database Directly**

```bash
# Connect to PostgreSQL
docker exec -it postgres_db psql -U postgres -d eventplanner_db

# Run queries
SELECT * FROM users;
SELECT * FROM events;
\q
```

---

## 🧹 Cleanup

### **Remove Everything**

```bash
# 1. Stop all containers
docker stop frontend backend postgres_db

# 2. Remove all containers
docker rm frontend backend postgres_db

# 3. Remove images
docker rmi eventplanner-frontend:latest
docker rmi eventplanner-backend:latest
docker rmi postgres:15

# 4. Remove network
docker network rm eventplanner_network

# 5. Remove volume (⚠️ Deletes data!)
docker volume rm pgdata
```

### **Quick Cleanup**

```bash
# Stop and remove all project containers
docker stop $(docker ps -aq --filter name=postgres_db)
docker stop $(docker ps -aq --filter name=backend)
docker stop $(docker ps -aq --filter name=frontend)
docker rm $(docker ps -aq --filter name=postgres_db)
docker rm $(docker ps -aq --filter name=backend)
docker rm $(docker ps -aq --filter name=frontend)

# Remove unused images
docker image prune -a
```

---

## 📝 Complete Workflow Script

### **Start Script (start.sh)**

```bash
#!/bin/bash

# Create network
docker network create eventplanner_network 2>/dev/null || true

# Create volume
docker volume create pgdata 2>/dev/null || true

# Start database
docker run -d --name postgres_db --network eventplanner_network \
  -e POSTGRES_USER=postgres -e POSTGRES_PASSWORD=password \
  -e POSTGRES_DB=eventplanner_db -v pgdata:/var/lib/postgresql/data \
  -p 5432:5432 postgres:15

# Wait for database
echo "Waiting for database..."
sleep 10

# Start backend
docker run -d --name backend --network eventplanner_network \
  -e DATABASE_URL=postgresql://postgres:password@postgres_db:5432/eventplanner_db \
  -p 8000:8000 eventplanner-backend:latest

# Start frontend
docker run -d --name frontend --network eventplanner_network \
  -p 4200:80 eventplanner-frontend:latest

echo "✅ All containers started!"
echo "Frontend: http://localhost:4200"
echo "Backend: http://localhost:8000"
```

### **Stop Script (stop.sh)**

```bash
#!/bin/bash

# Stop containers
docker stop frontend backend postgres_db

# Remove containers
docker rm frontend backend postgres_db

echo "✅ All containers stopped and removed"
echo "💾 Data preserved in volume 'pgdata'"
```

### **Make Scripts Executable**

```bash
chmod +x start.sh stop.sh
```

### **Use Scripts**

```bash
# Start everything
./start.sh

# Stop everything
./stop.sh
```

---

## 🎯 Quick Command Reference

```bash
# Build images
docker build -t eventplanner-backend:latest backend/
docker build -t eventplanner-frontend:latest frontend/

# Run containers
docker run -d --name postgres_db --network eventplanner_network \
  -e POSTGRES_USER=postgres -e POSTGRES_PASSWORD=password \
  -e POSTGRES_DB=eventplanner_db -v pgdata:/var/lib/postgresql/data \
  -p 5432:5432 postgres:15

docker run -d --name backend --network eventplanner_network \
  -e DATABASE_URL=postgresql://postgres:password@postgres_db:5432/eventplanner_db \
  -p 8000:8000 eventplanner-backend:latest

docker run -d --name frontend --network eventplanner_network \
  -p 4200:80 eventplanner-frontend:latest

# Check status
docker ps

# View logs
docker logs -f backend

# Stop and remove
docker stop frontend backend postgres_db
docker rm frontend backend postgres_db
```

---

## 🆚 Docker vs Docker Compose Comparison

### **With Pure Docker:**

```bash
# Create network
docker network create eventplanner_network

# Create volume
docker volume create pgdata

# Run 3 containers with long commands
docker run -d --name postgres_db ...
docker run -d --name backend ...
docker run -d --name frontend ...

# Total: 5 commands, must remember all options
```

### **With Docker Compose:**

```bash
# Start everything
docker-compose up -d

# Total: 1 command! 🎉
```

**Recommendation:** Use docker-compose for development!

---

## ⚠️ Important Notes

1. **Container names must be unique** across your system
2. **Order matters:** Database → Backend → Frontend
3. **Wait for database** to be ready before starting backend
4. **Network is required** for container communication
5. **Volume persists data** across container restarts
6. **Port mapping:** Container port → Host port
7. **Environment variables** are critical for configuration

---

## 🎓 Understanding the Commands

### **docker run flags explained:**

```bash
-d                     # Detached (background)
--name [name]         # Container name
--network [network]   # Connect to network
-e KEY=VALUE         # Environment variable
-v [volume:path]     # Mount volume
-p [host:container]  # Port mapping
-it                  # Interactive terminal
--rm                 # Remove after stop
```

### **Common Docker commands:**

```bash
docker ps              # List running containers
docker ps -a          # List all containers
docker images         # List images
docker logs [name]    # View logs
docker exec [name]    # Execute command
docker stop [name]    # Stop container
docker rm [name]      # Remove container
docker rmi [image]    # Remove image
```

---

**Generated:** December 2025  
**Project:** EventPlanner Phase 2  
**Docker Version:** 24.x