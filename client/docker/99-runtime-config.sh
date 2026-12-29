#!/bin/sh
set -e

API_URL_VAL="${API_URL:-http://127.0.0.1:8000/api}"
REVERB_WS_URL_VAL="${REVERB_WS_URL:-ws://127.0.0.1:8080/app/stonks-duel-key}"
MAINT_RAW=$(echo "${MAINTENANCE_MODE:-false}" | tr '[:upper:]' '[:lower:]')
if [ "${MAINT_RAW}" = "true" ] || [ "${MAINT_RAW}" = "1" ] || [ "${MAINT_RAW}" = "yes" ]; then
  MAINT_BOOL="true"
else
  MAINT_BOOL="false"
fi
MAINT_MSG_VAL="${MAINTENANCE_MESSAGE:-We are upgrading the arena! Please check back shortly.}"
MAINT_MSG_ESCAPED=$(printf '%s' "${MAINT_MSG_VAL}" | sed 's/\\/\\\\/g; s/"/\\"/g')

cat <<EOF > /usr/share/nginx/html/config.json
{
  "api_url": "${API_URL_VAL}",
  "reverb_ws_url": "${REVERB_WS_URL_VAL}",
  "maintenance_mode": ${MAINT_BOOL},
  "maintenance_message": "${MAINT_MSG_ESCAPED}"
}
EOF
