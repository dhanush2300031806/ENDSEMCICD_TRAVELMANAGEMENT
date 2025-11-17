# 1. Build stage
FROM node:18-alpine AS builder

WORKDIR /app

# Copy only package files first (better caching)
COPY package*.json ./

# Install dependencies
RUN npm install

# Copy the entire project
COPY . .

# Build the production frontend (Vite build)
RUN npm run build

# 2. Run stage using Nginx
FROM nginx:1.25-alpine

# Remove default nginx content
RUN rm -rf /usr/share/nginx/html/*

# Copy build output to nginx
COPY --from=builder /app/dist /usr/share/nginx/html

# Expose the port nginx serves on
EXPOSE 80

# Run nginx in foreground
CMD ["nginx", "-g", "daemon off;"]
