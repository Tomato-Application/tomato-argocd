# Metrics

Dev metrics, dashboards and alerting are deployed with kube-prometheus-stack. The chart is pinned to 96.9.6, two minor chart release lines behind the 96.11.x current line. Keep this exact chart pin for the clean rebuild; do not float or silently change it. Prometheus retains 7 days with a 20Gi gp3 PVC, Grafana uses a 5Gi gp3 PVC and an ESO-managed admin Secret, and Alertmanager uses a 2Gi gp3 PVC. The stack is single-replica for dev.

Access:
- Prometheus: https://prometheus.yuvaraj.lol
- Grafana: https://grafana.yuvaraj.lol

Validate Prometheus targets, Kubernetes/node metrics, Grafana login and an Alertmanager test route before production use. The CloudFront distribution must include both hostnames and an ACM certificate covering them. Recreate the monitoring namespace/PVCs only after confirming the ESO-managed Grafana Secret is Ready and the gp3 StorageClass/EBS CSI driver are healthy.
