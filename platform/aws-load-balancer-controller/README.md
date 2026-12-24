# AWS Load Balancer Controller

## Purpose
Creates and manages AWS load balancers for Kubernetes Services and Ingress resources.

## Prerequisites
- Dedicated least-privilege IAM policy and role; choose the approved EKS Pod Identity or IRSA integration.
- Subnet discovery tags and security-group/network rules reviewed against Terraform outputs.
- DNS, certificate and ingress exposure requirements approved.
- Exact chart/controller versions checked for EKS Kubernetes 1.36.

## Setup
Pin the Helm chart version. Keep environment-specific values separate. Configure cluster name, region, VPC and service account identity from verified environment configuration; do not guess them or commit credentials.

## Validate
Create a controlled test Ingress/Service in dev, inspect controller logs/events and verify the expected AWS resources and security boundaries.

## Upgrade/rollback
Review CRD and webhook changes before upgrade. Keep chart version and values pinned; document resource cleanup before removing the controller.
