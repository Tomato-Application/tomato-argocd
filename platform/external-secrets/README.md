# External Secrets Operator

## Purpose
Synchronize values from AWS Secrets Manager into Kubernetes Secrets. The AWS identity is provisioned by Terraform using EKS Pod Identity; this chart does not create or manage AWS IAM.

## Compatibility decision
Dev runs Kubernetes 1.36. ESO 2.13.0 was the final ESO release line whose published support matrix included Kubernetes 1.36. It is deprecated/EOL as of 2026-10-23 because ESO 2.14+ tests Kubernetes 1.37. This is an explicitly accepted best-effort deployment, not a vendor-supported current release. Track the cluster upgrade to 1.37 and then upgrade ESO to a currently supported release.

## AWS access
Terraform defines tomato-dev-external-secrets and the Pod Identity association for namespace external-secrets, service account external-secrets. The IAM policy is restricted to tomato/dev/* Secrets Manager resources and the Tomato dev KMS key. The ClusterSecretStore uses the AWS SDK default credential chain, which obtains the pod's EKS Pod Identity credentials. Never commit secret values.

## Managed secret
Create an AWS Secrets Manager secret named tomato/dev/grafana-admin in us-east-1 with a JSON value containing:
- admin-user
- admin-password

The ExternalSecret in platform/external-secrets/dev materializes the Kubernetes Secret monitoring/grafana-admin expected by kube-prometheus-stack. Keep the actual values in Secrets Manager only.

## Rollout
1. Confirm the Terraform role and Pod Identity association are applied.
2. Sync this Application, then the external-secrets-config Application.
3. Create the Grafana secret above and validate the ExternalSecret reports SecretSynced/Ready.
4. Validate refresh/rotation, namespace isolation and failure behavior.

## Rollback
Do not delete source Secrets Manager entries when removing ESO. Check generated Secret retention/deletion behavior before removing ExternalSecret resources.
