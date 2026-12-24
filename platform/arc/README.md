# Actions Runner Controller (ARC)

## Purpose
Runs ephemeral GitHub Actions self-hosted runner pods inside the VPC so routine CI work, build artifacts and private infrastructure access remain inside the approved network boundary.

## Bootstrap dependency
ARC cannot bootstrap itself. First install Argo CD through the approved private administrative path; then deploy ARC from this repository.

## Prerequisites
- GitHub App or other approved authentication method selected; do not commit PATs or private keys.
- Runner groups/repository access and scale-set names approved.
- Separate dev and production scale sets.
- Dedicated least-privilege IAM roles for workloads; use OIDC/Pod Identity/IRSA as approved.
- Private subnet placement, controlled outbound access to GitHub and required AWS endpoints.
- Resource requests, ephemeral storage, concurrency, min/max runner counts and shutdown behavior reviewed.
- Confirm ARC chart/controller compatibility with EKS Kubernetes 1.36.

## Setup
Pin controller chart and runner scale-set chart versions. Store non-secret values in environment-specific files. Supply GitHub credentials through an approved Kubernetes secret integration, never Git.

## Validate
Run a harmless workflow on the dev scale set. Confirm runner pods are ephemeral, jobs execute inside the VPC, AWS credentials are short-lived, and production runners cannot be selected by dev workflows.

## Operations
Document scale-set upgrades, runner draining, failed job cleanup, egress changes and emergency disablement.
