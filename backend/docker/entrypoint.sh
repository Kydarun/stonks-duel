#!/bin/sh
set -e

export REVERB_SERVER_PORT="${REVERB_SERVER_PORT:-8080}"

if [ "${RUN_MIGRATIONS:-true}" = "true" ]; then
    php /var/www/html/artisan migrate --force
fi

php /var/www/html/artisan config:cache || true
php /var/www/html/artisan route:cache || true
php /var/www/html/artisan view:cache || true

exec "$@"
