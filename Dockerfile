FROM node:20-alpine AS builder
WORKDIR /app
COPY package.json ./
RUN npm install
COPY . .
# Verify public directory and contents
RUN ls -l public/ || echo "public directory not found"
RUN test -f public/index.html && echo "index.html found" || echo "index.html not found"
RUN cat public/index.html || echo "index.html is empty or unreadable"
# Print vite.config.js
RUN cat vite.config.js || echo "vite.config.js not found"
RUN npm run build
# Verify dist output
RUN ls -R dist || echo "dist directory not found"
RUN test -f dist/index.html && echo "dist/index.html found" || echo "dist/index.html NOT found"

FROM nginx:alpine
COPY --from=builder /app/dist /usr/share/nginx/html
# Verify copied files
RUN ls -R /usr/share/nginx/html || echo "No files in /usr/share/nginx/html"
EXPOSE 80