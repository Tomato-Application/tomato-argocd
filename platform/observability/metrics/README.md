# Metrics

Dev metrics, dashboards and alerting are deployed with kube-prometheus-stack. Prometheus retains 7 days with a 20Gi PVC, Grafana uses a 5Gi PVC and an ESO-managed admin Secret, and Alertmanager uses a 2Gi PVC. The stack is single-replica for dev. Validate Prometheus targets, Kubernetes/node metrics, Grafana access and an Alertmanager test route before production use.
