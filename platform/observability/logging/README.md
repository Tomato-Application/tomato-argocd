# Logging

Dev logs are collected by Grafana Alloy as a DaemonSet and sent to Loki. Loki runs monolithically with filesystem storage on a 20Gi PVC and 7-day retention. This provides a simple dev pipeline only; it is not an HA or disaster-recovery design. Validate namespace/pod labels, ingestion, queries, retention and PVC recovery. Production must select object storage, replication, access control and backup before enablement.
