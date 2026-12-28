FROM node:24-alpine AS build
WORKDIR /web
COPY apps/web/ .
RUN npm ci && npm run build
FROM nginxinc/nginx-unprivileged:alpine
COPY apps/web/nginx.conf /etc/nginx/templates/default.conf.template
COPY --from=build /web/dist /usr/share/nginx/html
