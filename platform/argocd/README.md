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

- Helm chart: `argo/argo-cd` **10.20.12** (the selected dev bootstrap candidate under the project one-version-down policy).
- Argo CD application: **v3.6.6** (the application version packaged by chart 10.20.12).
- Kubernetes compatibility: **verified for EKS Kubernetes 1.36**. The official Argo CD tested-Kubernetes matrix lists v1.36 for Argo CD 3.6.
- Chart source: community-maintained `argoproj/argo-helm`.

Compatibility evidence:
- Argo CD tested Kubernetes versions: https://argo-cd.readthedocs.io/en/stable/operator-manual/tested-kubernetes-versions/
- Argo CD v3.6.6 release notes: https://github.com/argoproj/argo-cd/releases/tag/v3.6.6
- Argo CD Helm chart: https://github.com/argoproj/argo-helm/tree/main/charts/argo-cd

The compatibility check clears the Kubernetes-version gate only. It is not an installation authorization. Before installation, review the exact 10.20.12 chart package, values and rendered manifests, then finalize private server exposure, authentication/SSO, RBAC, repository authentication, TLS, resource sizing and HA settings. Keep the EKS API and Argo CD UI/API private.

### v3.6.6 Helm behavior to account for

Argo CD v3.6.6 bundles Helm 4.3.3. Its release notes warn that Helm no longer resolves external `$ref` references in a chart's `values.schema.json`; references within the same document remain unaffected. Validate any Helm charts and schemas that Argo CD will render against this behavior. Do not work around schema failures by globally disabling schema validation without a separate review.
