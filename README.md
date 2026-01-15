# SRE Lab — Oracle OCSC Style (Local Demo)

A local, end‑to‑end **SRE practice lab** designed for a Site Reliability **Developer** (SRD) internship exercise. It includes a small Python service, **observability** (Prometheus + Grafana), **alerting** (Alertmanager), **black‑box monitoring**, synthetic load, and basic **chaos** via network latency/failure injection. Everything runs on **Docker Compose** and is ready to push to GitHub.

> Goal: practice SLI/SLO thinking, incident response, runbooks, dashboards, and postmortems in a safe sandbox.

---
## What’s inside
- **app/** — Python FastAPI service exposing health, latency, error endpoints and **Prometheus metrics**.
- **observability/** — Prometheus, Alertmanager, Blackbox Exporter, Grafana with preprovisioned dashboards & datasources.
- **load/** — k6 load test to drive traffic and error budgets.
- **chaos/** — Network chaos via `tc` (Traffic Control): inject latency, jitter, and packet loss.
- **sre/** — SLOs (SLIs + targets), alert rules, **runbooks**, and a sample **postmortem** template.
- **.github/workflows/** — CI to lint & run unit tests.

---
## Quick start
```bash
# 1) Start the stack
docker compose up --build
# App → http://localhost:8080
# Prometheus → http://localhost:9090
# Grafana → http://localhost:3001 (admin / admin)
# Alertmanager → http://localhost:9093
# Blackbox exporter → http://localhost:9115

# 2) In another terminal, drive load
docker compose run --rm k6 sh -c "k6 run /load/smoke.js"

# 3) From your Mac terminal (not in container), trigger errors/latency to test alerts
curl 'http://localhost:8080/error?rate=0.9'            # 90% error probability
curl 'http://localhost:8080/latency?ms=1500'           # 1.5s latency responses

# 4) Optional: inject network chaos (latency/packet loss)
./chaos/add_latency.sh 500                  # Add 500ms latency + 50ms jitter
# or
./chaos/add_packet_loss.sh 10               # Add 10% packet loss
# or combine both:
./chaos/add_latency.sh 300 50 5             # 300ms latency, 50ms jitter, 5% loss

# View current chaos rules
./chaos/show_chaos.sh

# Clear all chaos
./chaos/clear_chaos.sh
```

---
## SLOs (example)
- **Availability SLI**: 200 OK ratio from black‑box probe of `/healthz` every 5s.
  - **SLO**: ≥ 99.5% over rolling 30 minutes.
- **Latency SLI**: 95th percentile ≤ 300ms for `/work` route.
  - **SLO**: 95% of requests under 300ms over rolling 30 minutes.

**Alerting** (multi‑window, multi‑burn‑rate):
- Page when burn rate indicates projected SLO breach (short window), ticket on sustained breach.

---
## Useful URLs
- App metrics: `http://localhost:8080/metrics`
- Prometheus targets: `http://localhost:9090/targets`
- Grafana: `http://localhost:3001` (Dashboards → "SRE Lab — Service Overview")
- Alertmanager: `http://localhost:9093`

---
## Push to GitHub
```bash
git init
git add .
git commit -m "SRE Lab initial"
git branch -M main
# create empty repo on GitHub first
git remote add origin https://github.com/<you>/sre-lab-oracle-ocsc.git
git push -u origin main
```
