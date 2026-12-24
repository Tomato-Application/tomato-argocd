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


## Version selection

- Helm chart: `argo/argo-cd` **10.20.12** (candidate pinned using the project-wide one-version-down policy; 10.20.13 is the latest release as of 2026-12-24).
- Argo CD application: **v3.6.6** (the application version packaged by chart 10.20.12).
- Kubernetes compatibility: chart metadata declares Kubernetes `>=1.25.0-0`. This is only the chart's declared minimum; the official Argo CD support matrix and the exact 3.6.6 release notes still need review against EKS Kubernetes 1.36 before installation.
- Chart source: community-maintained `argoproj/argo-helm`.

This is the selected dev bootstrap candidate, not an installation authorization. Before installation, review the 10.20.12 chart values and rendered manifests, then finalize private server exposure, authentication/SSO, RBAC, repository authentication, TLS, resource sizing and HA settings. Keep the EKS API and Argo CD UI/API private.
