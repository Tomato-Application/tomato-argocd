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

The chart is pinned to the immediately preceding stable chart release. The ClickHouse Operator version follows the chart's documented compatibility prerequisite. The operator requires cert-manager for its webhook certificates. Review upstream release notes and validate rendered manifests before syncing.

This is a development baseline, not an HA or production sizing profile. It uses single replicas and in-cluster stateful stores. Langfuse's published minimum sizing is higher than the resource requests used here; increase capacity before production. The ClickHouse data PVC is 20Gi, Keeper 5Gi, PostgreSQL 8Gi, Valkey 4Gi and SeaweedFS 10Gi. Monitor growth and set retention/backup policies before relying on trace history.

## Secrets prerequisite

External Secrets Operator reads the AWS Secrets Manager secret `tomato/dev/langfuse` through the existing `tomato-dev-aws-secrets-manager` ClusterSecretStore. Create that secret before syncing the Langfuse Application.

From PowerShell, run the repository bootstrap script and provide the intended administrator email. It prompts securely for the initial owner password, generates the remaining credentials, and writes the JSON secret using the existing dev KMS key:

```powershell
.\scripts\bootstrap-langfuse-secret.ps1 -AdminEmail "admin@example.com"
```

The script refuses to overwrite an existing secret unless `-Overwrite` is explicitly supplied. Do not use `-Overwrite` after Langfuse has initialized unless you are performing a coordinated credential rotation. The script does not print generated passwords or API keys.

The secret contains:

- `salt`, `encryption-key`, `nextauth-secret`
- `postgresql-password`, `postgres-superuser`, `postgres-database`, `postgres-username`
- `clickhouse-password`, `redis-password`
- `s3-user`, `s3-password`, `seaweedfs_s3_config`
- `init-user-email`, `init-user-password`
- `init-org-id`, `init-project-id`, `init-project-name`
- `init-project-public-key`, `init-project-secret-key`

The script generates cryptographically random values. `encryption-key` is 64 hexadecimal characters. The SeaweedFS IAM config matches the generated S3 access credentials and is used only by the bundled Langfuse object store. The initial owner password is supplied interactively and never written to the repository.

The chart initializes the first organization, project, and owner from these values, then disables public sign-up. Do not commit this secret or its values to Git. If the AWS secret is absent, the ExternalSecret remains not ready and Langfuse will not become healthy.

## Network and access

The intended UI hostname is `https://langfuse.yuvaraj.lol`, through the existing CloudFront -> CloudFront VPC Origin -> internal platform ALB -> Gateway API path. The HTTPRoute and cross-namespace ReferenceGrant are managed alongside the platform Gateway. No public ALB or chart Ingress is created.

The Langfuse web UI has its own authentication. Public sign-up is disabled and the initial owner is bootstrapped from AWS Secrets Manager. Keep the initial administrator credentials out of Git and rotate them through the approved secret-management workflow.

## Validation

After the prerequisite secret exists and the Argo CD Application is synced:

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
