# ============================================
# Sanlam | Allianz Insurance - Frontend (React)
# Multi-stage Dockerfile for React 19 + Tailwind
# ============================================

# Stage 1: Builder
FROM node:18-alpine AS builder
WORKDIR /app

# Copy dependency files
COPY package*.json ./
RUN npm ci

# Copy source code
COPY . .

# Build the React app (outputs to build/ for CRA)
RUN npm run build

# Stage 2: Production (Nginx)
FROM nginx:alpine AS production
WORKDIR /usr/share/nginx/html

# Remove default nginx config
RUN rm -rf ./*

# Copy built app from builder stage
COPY --from=builder /app/build .

# Copy custom nginx config for SPA routing
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
  CMD wget --quiet --tries=1 --spider http://localhost:80/ || exit 1

EXPOSE 80

# Start nginx
CMD ["nginx", "-g", "daemon off;"]
