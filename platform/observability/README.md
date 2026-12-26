# Observability

Dev observability is split into metrics/alerting and logs, both installed by Argo CD.

- Metrics, dashboards and alerting: kube-prometheus-stack.
- Log collection: Grafana Alloy DaemonSet.
- Log storage/query API: Loki in monolithic mode with a persistent EBS volume.

The dev values intentionally use single-replica components and modest PVCs. This is a development baseline, not a production HA design. Grafana expects a Kubernetes Secret named `grafana-admin` with keys `admin-user` and `admin-password`; provision it through ESO from AWS Secrets Manager before relying on the Grafana UI. No credentials belong in Git.

Loki uses filesystem storage on a 20Gi PVC and 7-day retention. This is not a durable cross-AZ logging architecture. Before production, decide object storage, retention, replication, resource sizing, authentication, ingress and alert routing. Jaeger/tracing and Kibana are not included; they require an explicit tracing/search backend decision.
