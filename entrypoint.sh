#!/bin/sh
set -e
UUID="${UUID:-db3dcafe-8419-4167-86f8-ddf0e120e5e1}"
WS_PATH="${WS_PATH:-/a7f3c9e21b}"
PORT="${PORT:-8080}"
TRANSPORT="${TRANSPORT:-ws}"
mkdir -p /tmp/www
printf 'ok\n' > /tmp/www/index.html
httpd -p 127.0.0.1:18081 -h /tmp/www
if [ "$TRANSPORT" = "xhttp" ]; then
STREAM="\"network\":\"xhttp\",\"xhttpSettings\":{\"path\":\"$WS_PATH\",\"mode\":\"packet-up\"}"
else
STREAM="\"network\":\"ws\",\"wsSettings\":{\"path\":\"$WS_PATH\"}"
fi
cat > /tmp/config.json <<EOF
{"log":{"loglevel":"warning"},"inbounds":[{"port":$PORT,"protocol":"vless","settings":{"clients":[{"id":"$UUID"}],"decryption":"none","fallbacks":[{"dest":18081}]},"streamSettings":{$STREAM}}],"outbounds":[{"protocol":"freedom"}]}
EOF
exec /usr/local/bin/xray run -c /tmp/config.json
