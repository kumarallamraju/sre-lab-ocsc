#!/usr/bin/env bash
# Add latency/jitter using tc (Traffic Control) on the app container
# Usage: ./chaos/add_latency.sh [latency_ms] [jitter_ms] [packet_loss_percent]
set -e

LATENCY=${1:-500}      # ms
JITTER=${2:-50}        # ms
PACKET_LOSS=${3:-0}    # percent
CONTAINER="sre-lab-ocsc-app-1"  # docker compose service name

echo "🔥 Injecting chaos into $CONTAINER:"
echo "   Latency: ${LATENCY}ms"
echo "   Jitter: ${JITTER}ms"
echo "   Packet Loss: ${PACKET_LOSS}%"

# Get container ID
CID=$(docker ps -q -f name=$CONTAINER)
if [ -z "$CID" ]; then
  echo "❌ Container '$CONTAINER' not running. Start with: docker compose up"
  exit 1
fi

# Build tc command with all parameters
TC_CMD="tc qdisc add dev eth0 root netem delay ${LATENCY}ms ${JITTER}ms"
if [ "$PACKET_LOSS" != "0" ]; then
  TC_CMD="$TC_CMD loss ${PACKET_LOSS}%"
fi

# Apply chaos
docker exec "$CID" sh -c "$TC_CMD" 2>/dev/null || {
  echo "⚠️  First run - clearing and retrying..."
  docker exec "$CID" sh -c "tc qdisc del dev eth0 root" 2>/dev/null || true
  docker exec "$CID" sh -c "$TC_CMD"
}

echo "✅ Chaos injected for ${LATENCY}ms latency"
echo "   Clear with: ./chaos/clear_chaos.sh"
