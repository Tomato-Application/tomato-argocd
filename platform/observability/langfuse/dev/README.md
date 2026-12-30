# Langfuse (dev)

Langfuse is the agent tracing, evaluation and prompt-management UI at https://langfuse.yuvaraj.lol. It is separate from Jaeger: Jaeger remains the cluster distributed-tracing backend, while Langfuse receives agent/model/tool traces using its SDK or supported OpenTelemetry integration.

## Deployment

- Helm chart: `langfuse` from `https://langfuse.github.io/langfuse-k8s`
- Chart version: `2.4.1`
- Langfuse application version: `4.98.0` (chart appVersion)
- ClickHouse Operator: `0.0.9`
- cert-manager: `1.20.1`
- Bundled dev data stores: PostgreSQL, ClickHouse + Keeper, Valkey, and SeaweedFS S3-compatible object storage.
- Storage class: encrypted EBS `gp3`.

The chart is pinned to the immediately preceding stable chart release. The ClickHouse Operator version follows the chart's documented compatibility prerequisite. Review upstream release notes and validate backups before upgrades.

This is a development baseline, not an HA or production sizing profile. It uses single replicas and in-cluster stateful stores. Langfuse's published minimum sizing is higher than the resource requests used here; increase capacity before production. The ClickHouse data PVC is 20Gi, Keeper 5Gi, PostgreSQL 8Gi, Valkey 4Gi and SeaweedFS 10Gi. Monitor growth and set retention/backup policies before relying on trace history.

## Secrets prerequisite

External Secrets Operator reads the AWS Secrets Manager secret `tomato/dev/langfuse` through the existing `tomato-dev-aws-secrets-manager` ClusterSecretStore. Create that secret before syncing the Langfuse Application. It must contain these JSON properties:

- `salt`, `encryption-key`, `nextauth-secret`
- `postgresql-password`, `postgres-superuser`, `postgres-database`, `postgres-username`
- `clickhouse-password`, `redis-password`
- `s3-user`, `s3-password`, `seaweedfs_s3_config`
- `init-user-email`, `init-user-password`
- `init-org-id`, `init-project-id`, `init-project-name`
- `init-project-public-key`, `init-project-secret-key`

Generate application secrets using cryptographically secure random values. `encryption-key` must be 64 hexadecimal characters. Use a strong unique password for the initial administrator. Langfuse project public and secret keys must use the `pk-lf-` and `sk-lf-` prefixes. The `seaweedfs_s3_config` property must be valid SeaweedFS IAM JSON with credentials matching `s3-user` and `s3-password`, and permissions limited to the Langfuse bucket operations.

The chart initializes the first organization, project, and owner from these values, then disables public sign-up. Do not commit this secret or its values to Git. If the AWS secret is absent, the ExternalSecret remains not ready and Langfuse will not become healthy.

## Network and access

The intended UI hostname is `https://langfuse.yuvaraj.lol`, through the existing CloudFront -> CloudFront VPC Origin -> internal platform ALB -> Gateway API path. The HTTPRoute and cross-namespace ReferenceGrant are managed alongside the platform Gateway. No public ALB or chart Ingress is created.

The Langfuse web UI has its own authentication. Public sign-up is disabled and the initial owner is bootstrapped from AWS Secrets Manager. Keep the initial administrator credentials out of Git and rotate them through the approved secret-management workflow.

## Validation

After prerequisites and the Argo CD Application are synced:

```bash
kubectl get pods -n langfuse
kubectl get externalsecret langfuse -n langfuse
kubectl get secret langfuse -n langfuse
kubectl get svc -n langfuse langfuse-web
kubectl get httproute -n argocd langfuse
kubectl get clickhouseclusters,keeperclusters -n langfuse
```

Verify the web readiness endpoint `/api/public/ready`, sign in with the bootstrapped owner, and send a test trace before configuring the Agent Gateway/Strands agent exporter.

## Rollback

Revert the Argo CD Application and Gateway changes through Git. Stateful PVCs and Secrets require deliberate retention/deletion decisions; do not delete them as part of an ordinary application rollback.
