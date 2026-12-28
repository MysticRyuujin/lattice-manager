FROM node:24-alpine@sha256:deb5d6677935319519001805859a80efb24b45a7e9e291f574809f3b938eba6f AS builder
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
