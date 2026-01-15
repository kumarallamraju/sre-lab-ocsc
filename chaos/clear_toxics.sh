#!/usr/bin/env bash
# Clear all tc (Traffic Control) chaos rules from app container
set -e

CONTAINER="sre-lab-ocsc-app-1"  # docker compose service name

# Get container ID
CID=$(docker ps -q -f name=$CONTAINER)
if [ -z "$CID" ]; then
  echo "❌ Container '$CONTAINER' not running"
  exit 1
fi

# Clear all qdisc rules
docker exec "$CID" sh -c "tc qdisc del dev eth0 root" 2>/dev/null || true

echo "✅ Chaos cleared - network restored to normal"
