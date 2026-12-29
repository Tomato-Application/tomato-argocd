# EFK logging

Dev logging follows the architecture diagram: ECK operator, Elasticsearch, Filebeat and Kibana.

- ECK operator chart: 3.4.1 (two ECK release lines behind 3.6.0; supported on Kubernetes 1.36).
- Elasticsearch, Kibana and Filebeat: 9.4.10 (two Elastic minor release lines behind 9.6.0).
- Elasticsearch is a single-node dev deployment with one 30Gi gp3 persistent volume.
- Filebeat runs as a DaemonSet and harvests container log files from each node.
- ECK manages Elasticsearch/Kibana HTTP TLS and Elasticsearch credentials.

Access:
- Elasticsearch API: https://elastic.yuvaraj.lol (authenticated API; TLS remains enabled).
- Kibana: https://kibana.yuvaraj.lol.

The dev stack intentionally uses older pinned release lines. ECK 3.4+ supports Kubernetes 1.31-1.36 and Elastic Stack 9.x. Keep Elasticsearch, Kibana and Filebeat on the same 9.4.10 patch. Kibana is allocated 2Gi memory; do not lower this without checking the requirements for the selected Elastic release.

Before syncing, confirm the gp3 StorageClass exists and EBS CSI is healthy. This single-node configuration is for dev only; it has no Elasticsearch replica and no cross-AZ failover. Filebeat and Elasticsearch consume node memory and disk I/O, so validate allocatable headroom. Filebeat's init container sets ownership on its hostPath registry directory while the Filebeat process remains non-root.

The clean-rebuild procedure must remove the old logging namespace data PVCs and ECK-managed custom resources, but must retain the ECK CRDs and operator. Do not delete ECK CRDs: Elastic documents that CRD deletion removes all ECK custom resources in every namespace.
