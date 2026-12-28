#!/bin/sh
set -e

API_URL_VAL="${API_URL:-http://127.0.0.1:8000/api}"
REVERB_WS_URL_VAL="${REVERB_WS_URL:-ws://127.0.0.1:8080/app/stonks-duel-key}"

cat <<EOF > /usr/share/nginx/html/config.json
{
  "api_url": "${API_URL_VAL}",
  "reverb_ws_url": "${REVERB_WS_URL_VAL}"
}
EOF
