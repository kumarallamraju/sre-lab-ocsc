#!/usr/bin/env bash
# Add packet loss using tc (Traffic Control) on the app container
# Usage: ./chaos/add_packet_loss.sh [packet_loss_percent] [correlation_percent]
set -e

PACKET_LOSS=${1:-10}     # percent
CORRELATION=${2:-25}     # percent (correlation with previous packet)
CONTAINER="sre-lab-ocsc-app-1"

echo "🔥 Injecting ${PACKET_LOSS}% packet loss into $CONTAINER:"

# Get container ID
CID=$(docker ps -q -f name=$CONTAINER)
if [ -z "$CID" ]; then
  echo "❌ Container '$CONTAINER' not running"
  exit 1
fi

# Apply packet loss
docker exec "$CID" sh -c "tc qdisc add dev eth0 root netem loss ${PACKET_LOSS}% ${CORRELATION}%" 2>/dev/null || {
  echo "⚠️  Clearing and retrying..."
  docker exec "$CID" sh -c "tc qdisc del dev eth0 root" 2>/dev/null || true
  docker exec "$CID" sh -c "tc qdisc add dev eth0 root netem loss ${PACKET_LOSS}% ${CORRELATION}%"
}

echo "✅ Packet loss injected (${PACKET_LOSS}%)"
echo "   Clear with: ./chaos/clear_chaos.sh"
