# Multi-Store dashboard (Vite SPA) served by nginx, which also proxies the
# API, WebSocket, media and docs paths to the `api` container on the same
# compose network. Local and Coolify builds share this one image.

FROM node:20-alpine AS build

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .

# Same-origin by default: nginx proxies /api/ to the backend, so the browser
# talks to https://multi-store.georgesalebe.me/api/v1/...
ARG VITE_API_BASE_URL=/api/v1
ENV VITE_API_BASE_URL=$VITE_API_BASE_URL

RUN npm run build

FROM nginx:1.27-alpine

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 80
