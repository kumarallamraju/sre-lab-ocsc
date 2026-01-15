# Runbook: High Latency

**Symptom**: Alert `AppHighLatencyP95` firing.

**Checks**
1. Grafana p95 panel for `/work`.
2. Confirm extra latency: `curl 'http://localhost:8080/latency'`.
3. Verify chaos is active: `./chaos/clear_toxics.sh` if needed.

**Mitigations**
- Remove injected latency: `curl 'http://localhost:8080/latency?ms=0'`.
- Clear toxics: `./chaos/clear_toxics.sh`.
- Reduce load.
