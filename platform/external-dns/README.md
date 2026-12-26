# ExternalDNS

## Purpose
Synchronizes selected Kubernetes Services and Ingress resources to Route 53.

## Pinned dev release
- Helm chart: `1.23.0` (application version `0.23.0`).
- Helm repository: `https://kubernetes-sigs.github.io/external-dns/`.
- Namespace: `external-dns`; service account: `external-dns`, mapped to the Terraform-managed EKS Pod Identity association.
- Domain filter: `yuvaraj.lol`; TXT owner ID: `tomato-dev`.
- Policy: `upsert-only`; sources initially limited to Services and Ingresses.
- IAM is scoped in Terraform to the public hosted zone for `yuvaraj.lol`.

## Safety boundary
This controller does not create or publish the CloudFront aliases for the platform/app gateways by itself. Gateway API sources are not enabled in this first rollout. Do not publish direct ALB aliases or records that bypass the CloudFront/WAF architecture. Add Gateway API record sources only after the CloudFront hostname-to-origin routing and origin-access controls are reviewed.

## Validate
Confirm the Argo CD Application is Synced and Healthy, the Deployment is available, and logs show successful Pod Identity credential resolution. Verify that only approved dev records and TXT ownership records are created.

## Rollback
Disable reconciliation before removing the controller; inspect records and ownership TXT records before cleanup.
