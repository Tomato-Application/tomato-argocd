# Actions Runner Controller (ARC)

## Purpose

Runs ephemeral GitHub Actions self-hosted runners inside the VPC. Terraform plans and other approved CI jobs can reach private AWS infrastructure without using GitHub-hosted runners.

## Ownership and bootstrap

- Terraform owns AWS foundations and IAM prerequisites.
- Argo CD owns the ARC controller and runner scale sets.
- Install Argo CD first through the approved private administrative path.
- The controller is deployed in `arc-system`; the dev runner scale set is deployed in `arc-runners`.
- The dev scale set is named `tomato-dev-terraform`.

## Versions and compatibility

Both official GitHub OCI Helm charts are pinned to `0.15.0`:

- `gha-runner-scale-set-controller`
- `gha-runner-scale-set`

This is the immediately preceding stable release to 0.15.1. The 0.15.0 release includes a fix to upgrade resources in place, preserving the one-to-one mapping between AutoscalingRunnerSets and EphemeralRunnerSets. GitHub's ARC documentation does not publish an explicit Kubernetes 1.36 compatibility matrix for these charts. Therefore, this remains a controlled dev rollout candidate, not a claim of upstream-certified EKS 1.36 support. Validate rendered manifests and controller/runner behavior on the dev cluster before production adoption.

The runner image is pinned to `ghcr.io/actions/actions-runner:2.339.0`, pinned to the immediately preceding stable runner release (2.339.0) rather than relying on the chart's bundled runner default.

## Authentication and secrets

The scale-set chart references the pre-created Kubernetes Secret `tomato-arc-github-app` in the same `arc-runners` namespace. It must contain these keys:

- `github_app_id`
- `github_app_installation_id`
- `github_app_private_key`

The private key and credential values must never be committed to Git. GitHub's documented recommended pattern is to create a Kubernetes Secret in the runner scale-set namespace and pass only its name through `githubConfigSecret`.

The current Secret was delivered from AWS Secrets Manager as a one-time bootstrap operation. It is not yet continuously reconciled by External Secrets. Move it to the approved External Secrets workflow when that controller and its IAM/secret-store configuration are enabled.

The GitHub App requires organization self-hosted runner read/write permission and repository metadata read-only permission. Keep its installation limited to the Tomato-Application organization.

## Dev runner configuration

- GitHub organization: `https://github.com/Tomato-Application`
- Scale-set name: `tomato-dev-terraform`
- GitHub runner group: `tomato-dev-runners` (must be created and restricted to the `tomato-infrastructure` repository before the scale set is enabled)
- Additional labels: `tomato-dev`, `terraform`
- Minimum idle runners: `0`
- Maximum concurrent runners: `3`
- Runner pods are ephemeral.
- No privileged Docker-in-Docker mode is enabled in this initial deployment.
- Runner image and chart versions are pinned.

Use the scale-set name as the workflow target:

```yaml
runs-on: tomato-dev-terraform
```

Do not target the legacy label array for this ARC scale set. Keep dev and production scale sets and GitHub runner groups separate.

## Network and IAM prerequisites

- EKS API remains private-only.
- Runner and controller pods need outbound connectivity to GitHub Actions and GHCR endpoints required to pull images and execute jobs.
- Runner workloads must use short-lived AWS credentials through the approved OIDC/Pod Identity design; do not bake AWS keys into runner images or Kubernetes Secrets.
- Keep AWS permissions scoped to the workflow purpose.
- Review private subnet routing, DNS, NAT/egress controls and required AWS endpoints before enabling real Terraform jobs.

## Validation

After the PR is merged and Argo CD reconciles the Applications:

1. Confirm the controller Deployment is available in `arc-system`.
2. Confirm the runner scale-set listener is healthy in `arc-runners`.
3. Confirm `tomato-dev-terraform` appears in the Tomato-Application organization runner settings.
4. Run a harmless workflow using `runs-on: tomato-dev-terraform`.
5. Confirm runner pods are created for the job and removed after completion.
6. Verify the job runs inside the VPC and receives only short-lived AWS credentials.
7. Confirm a dev workflow cannot select production runners.

## Operations, upgrade and rollback

- Upgrade the controller and scale-set charts together, using the same pinned release.
- Review upstream release notes and chart values before changing either version.
- Drain/disable the scale set before disruptive upgrades when jobs are active.
- Keep `minRunners: 0` unless an explicit latency requirement justifies idle capacity.
- For emergency disablement, set the scale-set Application's automated sync off or remove the scale-set Application from the dev cluster Kustomization through a reviewed PR.
- Do not delete the GitHub App Secret as part of ordinary runner scale-set rollback; it is a separately managed bootstrap credential.
