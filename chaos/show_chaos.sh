#!/usr/bin/env bash
# Show current tc (Traffic Control) rules on app container
set -e

CONTAINER="sre-lab-ocsc-app-1"

CID=$(docker ps -q -f name=$CONTAINER)
if [ -z "$CID" ]; then
  echo "❌ Container '$CONTAINER' not running"
  exit 1
fi

echo "📊 Current tc rules on $CONTAINER:"
docker exec "$CID" sh -c "tc qdisc show dev eth0" || echo "No active rules"
