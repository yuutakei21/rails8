# Docker Development Setup

This guide explains how to run the Rails 8 + Vite + React application using Docker for development.

## Prerequisites

- Docker Desktop installed and running
- Git (for cloning the repository)

## Quick Start

### Option 1: Using docker-compose.dev.yml (Recommended)

This approach uses a custom Dockerfile optimized for development with hot-reloading.

```cmd
REM Start all services
docker-compose -f docker-compose.dev.yml up

REM Start in detached mode (background)
docker-compose -f docker-compose.dev.yml up -d

REM View logs
docker-compose -f docker-compose.dev.yml logs -f

REM Stop all services
docker-compose -f docker-compose.dev.yml down

REM Stop and remove volumes (clean slate)
docker-compose -f docker-compose.dev.yml down -v
```

### Option 2: Using main docker-compose.yml

The main docker-compose.yml now includes a development service alongside the production service.

```cmd
REM Start only development services
docker-compose up development postgres

REM Or start all services (dev + prod)
docker-compose up
```

## Services

### Development Services (docker-compose.dev.yml)

- **postgres**: PostgreSQL 16 database on port 5432
- **redis**: Redis 7 for Action Cable and caching on port 6379
- **web**: Rails development server with hot-reloading on port 3000

### Production Services (docker-compose.yml)

- **postgres**: Shared PostgreSQL database
- **development**: Rails development environment
- **production**: Rails production environment on port 3001

## Development Workflow

### First Time Setup

1. **Build and start services:**
   ```cmd
   docker-compose -f docker-compose.dev.yml up --build
   ```

2. **The container will automatically:**
   - Install system dependencies
   - Install Ruby gems
   - Install Node.js packages
   - Prepare the database
   - Start the Rails server with Foreman (runs web, js, and css watchers)

3. **Access the application:**
   - Open http://localhost:3000 in your browser

### Daily Development

**Start services:**
```cmd
docker-compose -f docker-compose.dev.yml up
```

**Run Rails commands:**
```cmd
REM Rails console
docker-compose -f docker-compose.dev.yml exec web bin/rails console

REM Generate a model
docker-compose -f docker-compose.dev.yml exec web bin/rails generate model Post title:string

REM Run migrations
docker-compose -f docker-compose.dev.yml exec web bin/rails db:migrate

REM Run tests
docker-compose -f docker-compose.dev.yml exec web bin/rails test

REM Run system tests
docker-compose -f docker-compose.dev.yml exec web bin/rails test:system
```

**Run bundle commands:**
```cmd
REM Install new gem
docker-compose -f docker-compose.dev.yml exec web bundle install

REM Update gems
docker-compose -f docker-compose.dev.yml exec web bundle update
```

**Run yarn commands:**
```cmd
REM Install new npm package
docker-compose -f docker-compose.dev.yml exec web yarn add react-query

REM Install dev dependency
docker-compose -f docker-compose.dev.yml exec web yarn add -D @types/react
```

**View logs:**
```cmd
REM All services
docker-compose -f docker-compose.dev.yml logs -f

REM Specific service
docker-compose -f docker-compose.dev.yml logs -f web
```

**Shell access:**
```cmd
REM Bash shell in web container
docker-compose -f docker-compose.dev.yml exec web bash

REM PostgreSQL shell
docker-compose -f docker-compose.dev.yml exec postgres psql -U postgres -d boilerplate_development
```

### Troubleshooting

**Port already in use:**
```cmd
REM Find process using port 3000
netstat -ano | findstr :3000

REM Kill the process (replace PID with actual process ID)
taskkill /PID <PID> /F
```

**Database connection issues:**
```cmd
REM Check if PostgreSQL is running
docker-compose -f docker-compose.dev.yml ps

REM Restart PostgreSQL
docker-compose -f docker-compose.dev.yml restart postgres
```

**Reset database:**
```cmd
REM Drop, create, and migrate database
docker-compose -f docker-compose.dev.yml exec web bin/rails db:reset

REM Or completely remove and recreate
docker-compose -f docker-compose.dev.yml down -v
docker-compose -f docker-compose.dev.yml up
```

**Clear caches:**
```cmd
REM Remove bundle cache
docker-compose -f docker-compose.dev.yml down
docker volume rm rails8_bundle_dev_cache
docker-compose -f docker-compose.dev.yml up --build

REM Remove node_modules
docker-compose -f docker-compose.dev.yml down
docker volume rm rails8_node_modules_dev
docker-compose -f docker-compose.dev.yml up --build
```

**Rebuild everything:**
```cmd
docker-compose -f docker-compose.dev.yml down -v
docker-compose -f docker-compose.dev.yml build --no-cache
docker-compose -f docker-compose.dev.yml up
```

## Hot Reloading

The development setup includes hot-reloading for:

- **Rails code**: Auto-reloads on file changes (native Rails behavior)
- **React/JavaScript**: Hot module replacement via esbuild watch mode
- **Tailwind CSS**: Auto-rebuilds on CSS changes via Tailwind watch mode

All watchers are managed by Foreman using the `Procfile.dev` configuration.

## Volume Mounts

The development configuration uses several volume mounts:

- `.:/rails` - Your source code (enables hot-reloading)
- `bundle_dev_cache:/bundle` - Ruby gems cache (speeds up rebuilds)
- `node_modules_dev:/rails/node_modules` - Node packages cache
- `/rails/tmp` - Temporary files (prevents conflicts)
- `/rails/log` - Log files (prevents conflicts)

## Environment Variables

You can customize environment variables in `docker-compose.dev.yml` or create a `.env` file:

```env
DATABASE_URL=postgres://postgres:password@postgres:5432/boilerplate_development
REDIS_URL=redis://redis:6379/0
RAILS_ENV=development
NODE_ENV=development
```

## Production Testing

To test the production build locally:

```cmd
REM Build production image
docker-compose build production

REM Start production service
docker-compose up production

REM Access at http://localhost:3001
```

## Tips

1. **Keep containers running** - Leave them up between coding sessions for faster startup
2. **Use exec for commands** - It's faster than starting a new container
3. **Check logs frequently** - Use `docker-compose logs -f` to catch errors early
4. **Volume mounts** - Your code changes are immediately reflected in the container
5. **Database persistence** - Data persists in Docker volumes even after stopping containers

## Clean Up

Remove all containers, volumes, and images:

```cmd
REM Stop and remove containers
docker-compose -f docker-compose.dev.yml down -v

REM Remove unused Docker resources
docker system prune -a --volumes
```
