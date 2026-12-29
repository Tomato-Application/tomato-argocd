# Dev observability clean rebuild

This runbook recreates the dev metrics and EFK stacks while preserving the existing CloudFront -> VPC Origin -> internal ALB Gateway -> HTTPRoute access path.

## Pinned versions

- kube-prometheus-stack: 96.9.6 (two minor chart release lines behind the current 96.11.x line).
- ECK operator: keep the installed 3.5.0 operator and CRDs. Do not downgrade or delete the CRDs during this rebuild.
- Elasticsearch, Kibana and Filebeat: 9.4.10.
- Elasticsearch: one node, 30Gi gp3 PVC.
- Prometheus: 20Gi gp3 PVC, 7-day retention.
- Grafana: 5Gi gp3 PVC and admin credentials sourced through External Secrets.
- Alertmanager: 2Gi gp3 PVC.

## Destructive impact

Deleting the `monitoring` and `logging` namespaces deletes their namespaced workloads, secrets, PVCs and all stored Prometheus/Elasticsearch data. The gp3 StorageClass uses reclaimPolicy `Delete`, so deleting those PVCs also deletes their EBS volumes. This is intentional for the dev reset.

Do not delete the `elastic-system` namespace, ECK operator, or ECK CRDs. Elastic documents that deleting ECK CRDs deletes ECK custom resources across every namespace.

## Preconditions

Run from the approved private administrative session against `tomato-dev` in `us-east-1`.

```bash
kubectl config current-context
kubectl get nodes
kubectl get storageclass gp3
kubectl get pods -n kube-system
kubectl get clustersecretstore tomato-dev-aws-secrets-manager
kubectl get applications -n argocd
```

Confirm the expected cluster/context, Ready nodes, gp3 StorageClass, healthy EBS CSI driver, and a Ready/Valid ClusterSecretStore.

The Grafana admin secret is an ExternalSecret in namespace `monitoring`, sourced from AWS Secrets Manager. It will be deleted with the namespace and must be recreated by External Secrets after `monitoring` returns.

## Retire legacy logging Applications

The current `clusters/dev/kustomization.yaml` no longer references `tomato-dev-loki` or `tomato-dev-alloy`, but the root Application has `prune: false`. Previously created child Applications may therefore still exist.

In the Argo CD UI, if either `tomato-dev-loki` or `tomato-dev-alloy` still exists, delete that Application with cascading resource deletion before resetting `logging`. Do not delete the ECK operator Application.

## Reset and recreate

1. Delete both namespaces. This is the destructive step described above:

   ```bash
   kubectl delete namespace monitoring logging --wait=true
   ```

2. Confirm the namespaces are terminating/gone and the old PVCs are removed. Wait for EBS volume deletion/detachment to complete before expecting the replacement PVCs to bind.

3. In Argo CD, manually sync `tomato-dev-kube-prometheus-stack`. Its Application is intentionally manual during this rebuild. This creates the `monitoring` namespace and the Prometheus, Grafana and Alertmanager resources.

4. Wait for `tomato-dev-eck-operator` to be Healthy and confirm ECK CRDs are Established:

   ```bash
   kubectl get crd | grep elastic.co
   ```

5. In Argo CD, manually sync `tomato-dev-efk-stack`. This creates the `logging` namespace and the Elasticsearch, Kibana, Filebeat and logging Gateway target-group resources.

6. Allow the External Secrets and platform Gateway Applications to reconcile their namespaced resources after the namespaces return. Confirm the Grafana ExternalSecret reports Ready and the `grafana-admin` Secret exists.

## Validation gates

```bash
kubectl get pods -n monitoring
kubectl get pvc -n monitoring
kubectl get pods -n logging
kubectl get pvc -n logging
kubectl get elasticsearch,kibana,beat -n logging
kubectl get httproute -n argocd
kubectl get targetgroupconfiguration -n monitoring
kubectl get targetgroupconfiguration -n logging
```

Do not declare success until:

- Prometheus, Grafana and Alertmanager pods are Ready and their PVCs are Bound.
- Elasticsearch reports green health and its single node has joined/bootstrap completed.
- Kibana is Ready and can reach Elasticsearch.
- Filebeat DaemonSet pods are Ready on all intended nodes and logs are arriving in Elasticsearch.
- Grafana login works using the ESO-provisioned credentials and Prometheus is a healthy datasource.
- Prometheus and Grafana HTTPRoutes are Accepted/ResolvedRefs; Kibana HTTPRoute is Accepted/ResolvedRefs.
- ALB target groups are healthy and the three dashboards load through CloudFront hostnames.

## Dashboard URLs

- https://prometheus.yuvaraj.lol
- https://grafana.yuvaraj.lol
- https://kibana.yuvaraj.lol

Keep the current internal ALB, CloudFront VPC Origin, CloudFront distribution, DNS aliases, ACM certificate and Gateway hostnames unchanged.
