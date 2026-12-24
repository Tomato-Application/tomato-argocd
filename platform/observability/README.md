# Observability

## Purpose
Own installation and configuration of metrics, dashboards, alerting and logging components through Argo CD.

The infrastructure repository explicitly assigns observability to `tomato-argocd`; it does not prescribe a specific monitoring vendor or chart. Select the stack only after reviewing operational requirements and cost.

## Design decisions required
- Metrics collection and storage (for example, Prometheus-compatible stack).
- Kubernetes and node metrics, alert rules and Alertmanager routing.
- Dashboard provisioning and access control.
- Log collection, backend, retention and search access.
- Persistent storage, storage class, capacity, retention and backup.
- Ingress/private access, authentication and TLS.
- Resource sizing and alert ownership/on-call routing.

## Setup
Create a separate README for each selected component. Pin chart and application versions. Keep dev and production values separate. Do not commit credentials or secret values.

## Validate
Confirm targets are scraped, dashboards load, a test alert reaches the intended receiver, logs are searchable, retention works and persistent data survives a controlled pod restart.

## Suggested component folders
- `metrics/` — Prometheus-compatible metrics stack and exporters.
- `dashboards/` — Grafana or selected dashboard service.
- `logging/` — log agents and backend.
- `alerting/` — alert rules and routing.

These are placeholders, not a decision to install a particular product.
