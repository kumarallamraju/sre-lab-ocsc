# Runbook: Blackbox Probe Down

**Symptom**: `BlackboxProbeDown` alert.

**Checks**
1. Prometheus targets page → check blackbox target status.
2. `docker compose ps` to ensure app and blackbox are healthy.

**Mitigations**
- Restart blackbox container.
- Verify app `/healthz` returns 200.
