FROM barichello/godot-ci:4.6.3 AS builder

WORKDIR /src
COPY . .

RUN mkdir -p /build/web \
    && godot --headless --verbose --export-release "Web" /build/web/index.html \
    && APP_VER=$(grep -m1 '^config/version=' /src/project.godot | cut -d'"' -f2) \
    && sed -i "s/__APP_VERSION__/v${APP_VER:-0.0.1}/g" /build/web/index.html \
    && cp /src/web/loading_splash.webp /build/web/loading_splash.webp \
    && find /build/web -type f \( -name "*.wasm" -o -name "*.pck" -o -name "*.js" -o -name "*.html" \) -exec gzip -k -9 {} +

FROM nginx:alpine

COPY --from=builder /build/web /usr/share/nginx/html
COPY docker/00-gzip-static.conf /etc/nginx/conf.d/00-gzip-static.conf
COPY docker/99-runtime-config.sh /docker-entrypoint.d/99-runtime-config.sh
RUN chmod +x /docker-entrypoint.d/99-runtime-config.sh

ENV API_URL="http://127.0.0.1:8000/api"
ENV REVERB_WS_URL="ws://127.0.0.1:8080/app/stonks-duel-key"
ENV MAINTENANCE_MODE="false"
ENV MAINTENANCE_MESSAGE="We are upgrading the arena! Please check back shortly."

EXPOSE 80
