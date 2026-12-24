# Argo CD

## Purpose
GitOps control plane for reconciling platform and application desired state from `tomato-argocd`.

## Installation ownership
The initial Argo CD installation is a manual bootstrap from the approved private administrative path. Once installed, Argo CD manages child Applications and platform resources. The initial installation is not Terraform-managed.

## Before installation
- Select and pin an exact Argo CD Helm chart version.
- Check upstream release notes and compatibility with EKS Kubernetes 1.36.
- Decide private UI/API access, authentication/SSO, RBAC, repository credentials and TLS.
- Define resource requests/limits and HA requirements based on environment.
- Ensure no public load balancer or public EKS API is introduced.

## Configuration
Store non-secret Helm values in this component directory when the installation method is approved. Store credentials only through the approved secret mechanism; never commit tokens or private keys.

## Validate
Document the exact install/upgrade commands and verify Argo CD server, repo-server, application-controller and Redis components are healthy. Confirm the root Application can read this repository.

## Upgrade/rollback
Pin versions. Review release notes and CRD changes before upgrade. Keep the prior chart version and values available for rollback. Test in dev before production.
