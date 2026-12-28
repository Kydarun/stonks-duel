FROM barichello/godot-ci:4.6.3 AS builder

WORKDIR /src
COPY . .

RUN mkdir -p /build/web \
    && godot --headless --verbose --export-release "Web" /build/web/index.html

FROM nginx:alpine

COPY --from=builder /build/web /usr/share/nginx/html
COPY docker/99-runtime-config.sh /docker-entrypoint.d/99-runtime-config.sh
RUN chmod +x /docker-entrypoint.d/99-runtime-config.sh

ENV API_URL="http://127.0.0.1:8000/api"
ENV REVERB_WS_URL="ws://127.0.0.1:8080/app/stonks-duel-key"

EXPOSE 80
