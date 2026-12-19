# syntax=docker/dockerfile:1
# Frontend Vue: build ra file tĩnh rồi phục vụ bằng Nginx (Nginx cũng làm reverse proxy tới backend).
# Build: docker compose build web

# ---------- Giai đoạn 1: build ----------
FROM node:22-slim AS build
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund

COPY . .
# Domain công khai, dùng cho canonical/hreflang/og:url. Truyền từ docker-compose (biến DOMAIN).
ARG VITE_SITE_URL=""
# Để trống: frontend gọi API cùng domain (/api), Nginx chuyển tiếp tới backend
ARG VITE_API_BASE_URL=""
ENV VITE_SITE_URL=$VITE_SITE_URL \
    VITE_API_BASE_URL=$VITE_API_BASE_URL
RUN npm run build

# ---------- Giai đoạn 2: tạo bản WebP cho ảnh giao diện (không sửa ảnh gốc) ----------
FROM python:3.13-slim AS images
RUN pip install --no-cache-dir --disable-pip-version-check pillow==13.*
# "tools" = thư mục deploy/tools, khai báo ở additional_contexts trong docker-compose.yml
COPY --from=tools optimize_images.py /tools/optimize_images.py
COPY --from=build /app/dist /dist
RUN python /tools/optimize_images.py /dist

# ---------- Giai đoạn 3: Nginx ----------
FROM nginx:1.28-alpine
# Cấu hình Nginx được gắn từ deploy/nginx/ qua docker-compose (thư mục templates)
RUN rm -f /etc/nginx/conf.d/default.conf
COPY --from=images /dist /usr/share/nginx/html
EXPOSE 80 443
