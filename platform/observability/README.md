# Observability

Dev observability is deployed and reconciled by Argo CD.

- Metrics and alerting: kube-prometheus-stack (Prometheus, Grafana and Alertmanager).
- Log collection: Filebeat DaemonSet managed by ECK.
- Log indexing and search: single-node Elasticsearch managed by ECK.
- Log exploration: Kibana managed by ECK.
- Distributed tracing: Jaeger.
- LLM/agent tracing and evaluation: Langfuse.

## Access paths

All browser/API access follows the existing edge path: Route 53 -> CloudFront -> CloudFront VPC Origin -> internal platform ALB Gateway -> HTTPRoute -> service.

- Prometheus: https://prometheus.yuvaraj.lol
- Grafana: https://grafana.yuvaraj.lol
- Elasticsearch API: https://elastic.yuvaraj.lol
- Kibana: https://kibana.yuvaraj.lol
- Jaeger: https://jaeger.yuvaraj.lol
- Langfuse: https://langfuse.yuvaraj.lol

Langfuse is deployed separately from Jaeger. Jaeger remains the general distributed-tracing backend; Langfuse is used for LLM traces, agent/tool spans, evaluations and prompt management. The Langfuse dev deployment and its private Gateway route are defined under `platform/observability/langfuse/dev`.

Elasticsearch security and HTTP TLS remain enabled using ECK-managed certificates and credentials. The Elasticsearch API requires authentication; do not disable security or expose the internal ALB directly. Grafana admin credentials are synchronized by ESO from AWS Secrets Manager; no credentials belong in Git.

The dev EFK baseline is intentionally single-node and uses one 30Gi persistent volume for Elasticsearch. This is not an HA design. Validate data retention, backups, JVM sizing, disk watermarks and node headroom before production. Filebeat collects container logs from /var/log/containers.

CloudFront aliases and its ACM certificate must cover all active hostnames. Terraform owns the distribution aliases, certificate and Route 53 records; Argo CD owns service routing after a backend is deployed. The distribution uses the existing disabled-cache policy and forwards viewer headers, cookies, query strings and all HTTP methods. The VPC Origin and internal ALB remain unchanged.
