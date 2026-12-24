# tomato-argocd

Private GitOps repository for the Tomato Kubernetes platform and application desired state.

## Repository ownership

- `tomato-infrastructure` provisions AWS foundations with Terraform: VPC, networking, EKS, baseline node capacity, AWS IAM, KMS and EKS-managed add-ons.
- `tomato-argocd` owns Argo CD configuration, in-cluster platform operators, observability, backup configuration and application deployment definitions.
- `tomato-app` owns application source, Docker build contexts and service code.

Do not manage the same Kubernetes resource through both Terraform and Argo CD. Terraform remains the source of truth for AWS infrastructure. Argo CD reconciles Kubernetes platform and application desired state.

## Environments

| Environment | AWS region | Cluster |
|---|---|---|
| dev | `us-east-1` | `tomato-dev` |
| production | `us-east-2` | To be confirmed from the production infrastructure outputs |

The EKS API is private-only. Initial Argo CD installation and root-Application bootstrap must run from the approved private administrative path (currently the bastion/SSM path), not from a GitHub-hosted runner.

## Repository layout

```text
bootstrap/                 One-time Argo CD installation and root-app instructions
clusters/                  Per-cluster GitOps entry points
platform/                  Platform operators and shared services
applications/              Application Helm charts/values and environment config
applicationsets/           ApplicationSet definitions
projects/                  Argo CD AppProject boundaries
docs/                      Architecture, operations, security and runbooks
```

See the README in each directory before adding or enabling a component.

## Bootstrap status

This repository starts as a reviewed skeleton. No platform controllers are enabled by this initial commit.

1. Review `docs/architecture.md` and `docs/bootstrap.md`.
2. Select and pin an Argo CD Helm chart version after checking its release notes and Kubernetes 1.36 compatibility.
3. Install Argo CD from the approved private administrative path.
4. Review `bootstrap/root-app.yaml` and apply it manually.
5. Argo CD then reconciles only the child Applications explicitly committed under the selected cluster directory.
6. Add platform controllers one at a time after reviewing their IAM, network, storage, compatibility and resource requirements.

## Component onboarding standard

Every platform component directory must contain a README documenting:
- purpose and ownership;
- upstream chart/repository and pinned chart/app versions;
- supported Kubernetes version and compatibility evidence;
- prerequisites, IAM permissions and network access;
- values files and environment-specific differences;
- secret handling (never commit secret values);
- installation, validation, upgrade, rollback and removal procedures;
- dependencies and operational alerts.

Do not use floating chart versions (`latest`) or unpinned image tags for production.

## Security rules

- Keep this repository private.
- Use pull requests and required reviews for changes.
- Use Argo CD Projects to constrain source repositories, destinations and resource kinds.
- Do not commit credentials, tokens, kubeconfigs, secret values or rendered secret manifests.
- Use a supported external secret integration or an approved secret delivery process; commit references, not secret material.
- Keep the EKS API private. Do not add public access to simplify GitOps.
- Keep dev and production configuration, IAM identities and runner scale sets separate.

## Current scope

The architecture documentation in `tomato-infrastructure/docs/repository-boundaries.md` assigns Argo CD, ARC, Karpenter, AWS Load Balancer Controller, ExternalDNS, External Secrets, observability, Velero and application manifests to this repository. The exact product/chart versions and deployment order remain subject to component-specific review.
