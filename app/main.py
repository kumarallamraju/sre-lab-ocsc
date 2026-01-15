import os, random, time
from fastapi import FastAPI
from fastapi.responses import PlainTextResponse
from prometheus_client import Counter, Histogram, generate_latest, CONTENT_TYPE_LATEST

app = FastAPI(title="SRE Lab App")

REQS = Counter('app_requests_total', 'Requests', ['route','code'])
LAT  = Histogram('app_request_latency_seconds', 'Latency', ['route'], buckets=[0.05,0.1,0.2,0.3,0.5,1,2,5])
ERROR_RATE = 0.0
EXTRA_LAT_MS = 0

@app.get('/healthz', response_class=PlainTextResponse)
def healthz():
    REQS.labels(route='/healthz', code='200').inc()
    return 'ok'

@app.get('/metrics')
def metrics():
    return PlainTextResponse(generate_latest(), media_type=CONTENT_TYPE_LATEST)

@app.get('/work', response_class=PlainTextResponse)
def work():
    start = time.time()
    # Simulated business logic
    time.sleep((EXTRA_LAT_MS/1000.0) + random.uniform(0.02, 0.1))
    LAT.labels(route='/work').observe(time.time()-start)
    REQS.labels(route='/work', code='200').inc()
    return 'done'

@app.get('/latency')
def set_latency(ms: int = 0):
    global EXTRA_LAT_MS
    EXTRA_LAT_MS = max(0, ms)
    REQS.labels(route='/latency', code='200').inc()
    return {"extra_latency_ms": EXTRA_LAT_MS}

@app.get('/error')
def error(rate: float = 0.0):
    global ERROR_RATE
    ERROR_RATE = min(max(rate,0.0), 1.0)
    REQS.labels(route='/error', code='200').inc()
    return {"error_rate": ERROR_RATE}

@app.get('/maybe', response_class=PlainTextResponse)
def maybe_error():
    start = time.time()
    if random.random() < ERROR_RATE:
        LAT.labels(route='/maybe').observe(time.time()-start)
        REQS.labels(route='/maybe', code='500').inc()
        return PlainTextResponse('fail', status_code=500)
    time.sleep((EXTRA_LAT_MS/1000.0) + random.uniform(0.01, 0.05))
    LAT.labels(route='/maybe').observe(time.time()-start)
    REQS.labels(route='/maybe', code='200').inc()
    return 'ok'
