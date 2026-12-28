FROM barichello/godot-ci:4.6.3 AS builder

WORKDIR /src
COPY . .

RUN mkdir -p /build/web \
    && godot --headless --verbose --export-release "Web" /build/web/index.html

FROM nginx:alpine

COPY --from=builder /build/web /usr/share/nginx/html

EXPOSE 80
