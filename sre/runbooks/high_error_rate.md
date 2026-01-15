# Runbook: High Error Rate

**Symptom**: Alert `AppHighErrorRateShort` firing.

**Checks**
1. Open Grafana dashboard → Error Rate panel.
2. Inspect `/error` config: `curl http://localhost:8080/error`.
3. Inspect recent logs (docker compose logs app).

**Mitigations**
- Reduce error rate: `curl 'http://localhost:8080/error?rate=0.0'`.
- Scale VUs down (k6) or pause load.

**Post‑incident**
- Capture timeline, contributing factors, follow‑ups in postmortem doc.
