#!/bin/bash
set -e

ROUTE_FILE="vpn_routes.txt"
VPN_CONTAINER="vpn2"
MAX_RETRIES=10
SLEEP_INTERVAL=2

echo "🔍 Получаем IP-адрес контейнера $VPN_CONTAINER..."

for ((i=1; i<=MAX_RETRIES; i++)); do
  VPN_GATEWAY=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$VPN_CONTAINER")
  if [[ -n "$VPN_GATEWAY" ]]; then
    echo "✅ IP-адрес контейнера: $VPN_GATEWAY"
    break
  fi
  echo "⏳ Ожидание IP ($i/$MAX_RETRIES)..."
  sleep "$SLEEP_INTERVAL"
done

if [[ -z "$VPN_GATEWAY" ]]; then
  echo "❌ Не удалось получить IP контейнера $VPN_CONTAINER"
  exit 1
fi

echo "📄 Чтение маршрутов из $ROUTE_FILE..."

while IFS= read -r line; do
  [[ -z "$line" || "$line" =~ ^# ]] && continue

  if [[ "$line" =~ [a-zA-Z] ]]; then
    IP=$(getent ahosts "$line" | grep -m1 "STREAM" | awk '{print $1}')
    if [[ -z "$IP" ]]; then
      echo "⚠️ Не удалось резолвить $line"
      continue
    fi
    echo "➕ Добавляю маршрут для $line ($IP)"
    sudo ip route add "$IP" via "$VPN_GATEWAY"
  else
    echo "➕ Добавляю маршрут для $line"
    sudo ip route add "$line" via "$VPN_GATEWAY"
  fi
done < "$ROUTE_FILE"

echo "✅ Все маршруты применены."
