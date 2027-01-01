# External Secrets Operator

## Purpose
Synchronize values from AWS Secrets Manager into Kubernetes Secrets. The AWS identity is provisioned by Terraform; this chart does not create or manage AWS IAM.

## Compatibility decision
Dev runs Kubernetes 1.36. ESO 2.13.0 was the final ESO release line whose published support matrix included Kubernetes 1.36. It is deprecated/EOL as of 2026-10-23 because ESO 2.14+ tests Kubernetes 1.37. This is an explicitly accepted best-effort deployment, not a vendor-supported current release. Track the cluster upgrade to 1.37 and then upgrade ESO to a currently supported release.

## AWS access

### Platform secrets
Terraform defines the platform role and Pod Identity association for namespace `external-secrets`, service account `external-secrets`. The platform `ClusterSecretStore` uses the controller's AWS SDK credential chain. Its namespace allowlist remains limited to platform namespaces. Never add `tomato-app` to that allowlist.

### Application secrets
Terraform separately defines `tomato-dev-app-external-secrets`, with IRSA trust restricted to `system:serviceaccount:tomato-app:tomato-app-external-secrets` and read/decrypt access limited to `tomato/dev/app/*`.

The dev cluster bootstrap creates that annotated ServiceAccount and the namespace-scoped `SecretStore/tomato-app-aws-secrets-manager`. The SecretStore requests a short-lived token for the dedicated ServiceAccount using the ESO AWS JWT authentication configuration. Application ExternalSecrets must reference this SecretStore with `kind: SecretStore`; do not use the platform ClusterSecretStore for application secrets.

Store secret values only in AWS Secrets Manager under `tomato/dev/app/*`. Never commit secret values or generated Kubernetes Secret manifests.

## Existing managed platform secret
Create an AWS Secrets Manager secret named `tomato/dev/grafana-admin` in us-east-1 with a JSON value containing:
- `admin-user`
- `admin-password`

The ExternalSecret in `platform/external-secrets/dev` materializes the Kubernetes Secret `monitoring/grafana-admin` expected by kube-prometheus-stack. Keep the actual values in Secrets Manager only.

## Rollout
1. Confirm the Terraform roles and platform Pod Identity association are applied.
2. Sync the ESO Application, then the external-secrets-config Application.
3. Verify the application ServiceAccount annotation and `SecretStore/tomato-app-aws-secrets-manager` reports Ready.
4. Create application secret entries under `tomato/dev/app/*` and validate an app-scoped ExternalSecret reports SecretSynced/Ready.
5. Validate refresh/rotation, namespace isolation and failure behavior.

## Rollback
Do not delete source Secrets Manager entries when removing ESO. Check generated Secret retention/deletion behavior before removing ExternalSecret resources.
