# External Secrets

## Purpose
Synchronizes secret values from an approved external secret manager into Kubernetes Secrets.

## Prerequisites
- Confirm the secret backend and naming/rotation policy. AWS Secrets Manager is present in the infrastructure design, but exact secret paths and access scope must be verified.
- Dedicated least-privilege IAM identity through the approved Pod Identity or IRSA model.
- KMS and secret resource policies reviewed.
- Define refresh interval, target namespaces, RBAC and secret deletion behavior.
- Check chart and CRD compatibility with EKS Kubernetes 1.36.

## Setup
Pin the chart version and install CRDs using the documented upstream method. Commit only SecretStore/ExternalSecret references and non-secret metadata. Never commit secret values, access keys or rendered Kubernetes Secret manifests.

## Validate
Use a non-production test secret. Verify retrieval, refresh/rotation, namespace isolation and failure behavior.

## Rollback
Understand whether generated Secrets are retained or removed when ExternalSecret resources/controller are removed. Do not delete source secrets as part of controller rollback.
