# EFK logging

Dev logging follows the architecture diagram: ECK operator, Elasticsearch, Filebeat and Kibana.

- ECK operator chart: 3.5.0 (Kubernetes 1.36 compatible).
- Elasticsearch, Kibana and Filebeat: 9.5.9.
- Elasticsearch is a single-node dev deployment with one 30Gi persistent volume.
- Filebeat runs as a DaemonSet and harvests container log files from each node.
- ECK manages Elasticsearch/Kibana HTTP TLS and Elasticsearch credentials.

Access:
- Elasticsearch API: https://elastic.yuvaraj.lol (authenticated API; TLS remains enabled).
- Kibana: https://kibana.yuvaraj.lol.

The 9.5.9 Elastic Stack patch is the latest patch in the previous minor line relative to 9.6.0; ECK 3.5.0 is the preceding stable ECK release and supports Kubernetes 1.36. Re-check Elastic compatibility and security advisories before upgrades.

Before syncing, confirm the cluster has a default EBS StorageClass and EBS CSI is healthy. This single-node configuration is for dev only; it has no Elasticsearch replica and no cross-AZ failover. Filebeat and Elasticsearch consume additional node memory and disk I/O, so validate actual allocatable headroom. Karpenter is not yet able to add nodes until a reviewed NodePool and EC2NodeClass are applied.
