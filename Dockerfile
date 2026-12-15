FROM node:24-alpine@sha256:06d7adf3e0ef61a13f1d28682726366f97a15aa1888c934d3ecec86c33918b53 AS builder
WORKDIR /build
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
# Vite bakes this into the bundle. Empty keeps the upstream default relay.
ARG VITE_BASE_SIGNING_URL=
ENV VITE_BASE_SIGNING_URL=$VITE_BASE_SIGNING_URL
RUN npm run build

FROM nginx:1.30.9-alpine-slim@sha256:2192246648c6f5e77d39051cc572201eca0eb006a4bad0347eeab4768415b682
# Alpine often ships OS fixes before this base image is rebuilt. nginx itself is
# pinned by the base image, so only a newer tag updates it.
RUN apk upgrade --no-cache \
    && sed -i -e "/^user /d" -e "s#^pid .*#pid /tmp/nginx.pid;#" /etc/nginx/nginx.conf \
    && chown nginx:nginx /var/cache/nginx
USER nginx
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /build/build /usr/share/nginx/html
EXPOSE 3001
