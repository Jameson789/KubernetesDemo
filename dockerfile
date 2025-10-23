# --- Build stage ---
FROM node:20-alpine AS build
WORKDIR /app

# copy only dependency files first (from frontend/)
COPY frontend/package*.json ./
RUN npm ci --no-audit --no-fund

# now copy the rest of the React app
COPY frontend/ .

# build (Vite & CRA both use "build" script)
RUN npm run build

# --- Runtime stage ---
FROM nginx:alpine
# nginx.conf is at repo root next to Dockerfile
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Vite outputs "dist" (CRA: change to /app/build)
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 80
