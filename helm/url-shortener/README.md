# url-shortener Helm chart

Deploys the URL Shortener frontend and backend. PostgreSQL and Redis are external.

## Prerequisites

- Kubernetes 1.27+
- An ingress controller (k3d/k3s: `traefik`, Docker Desktop: `nginx`)
- External PostgreSQL and Redis
- A Secret in the release namespace with client-side connection strings:

```text
POSTGRES_URL   # required
REDIS_URL      # optional, rediss:// enables TLS; empty disables Redis
```

Create it before installing:

```bash
kubectl create namespace url-shortener --dry-run=client -o yaml | kubectl apply -f -

kubectl -n url-shortener create secret generic url-shortener-db \
  --from-literal=POSTGRES_URL='postgres://user:pass@db.example.com:5432/urlshortener?sslmode=disable' \
  --from-literal=REDIS_URL='redis://:secret@redis.example.com:6379/0' \
  --dry-run=client -o yaml | kubectl apply -f -
```

`POSTGRES_*` and `REDIS_*` are server-side variables for the database containers.
The application and this chart do not read them.

## Install

```bash
helm upgrade --install url-shortener . \
  --namespace url-shortener \
  --set ingress.className=nginx \
  --set ingress.host=localhost
```

For AWS, use the public `<ip>.nip.io` name:

```bash
helm upgrade --install url-shortener . \
  --namespace url-shortener \
  --set backend.env.BASE_URL=http://<ip>.nip.io \
  --set ingress.className=traefik \
  --set ingress.host=<ip>.nip.io
```

Use a values file for anything beyond a one-off demo. Do not commit secrets.

## What is created

- Backend Deployment, Service and optional HPA
- Frontend Deployment, Service and optional HPA; nginx runs as UID 101 on port 8080
- ConfigMap with `PORT`, `BASE_URL` and `LOG_LEVEL`
- Ingress routing `/api` and `/r` to backend and `/` to frontend
- A `pre-install,pre-upgrade` Job that runs `/app/migrate` with `POSTGRES_URL`

The chart does not create PostgreSQL, Redis, PVCs or Secrets.

## Image versions

`backend.image.tag` and `frontend.image.tag` are pinned independently.
The defaults use backend `0.2.1` and frontend `0.1.2`; `.Chart.AppVersion`
is only a fallback for an empty tag. These tags are produced by the
`backend-v0.2.1` and `frontend-v0.1.2` releases.

## Autoscaling

HPA is disabled by default. It needs `metrics-server` and container CPU requests,
which are set in `values.yaml`:

```bash
--set backend.autoscaling.enabled=true
--set frontend.autoscaling.enabled=true
```

Keep the connection budget below PostgreSQL `max_connections`:

```text
maxReplicas × POSTGRES_MAX_CONNS + reserve < max_connections
```

The chart sets `POSTGRES_MAX_CONNS=5`; override it in `backend.env` when the
database has a lower limit.
