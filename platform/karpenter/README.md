# Karpenter

## Purpose
Dynamically provisions and consolidates EC2 worker capacity for workloads that need additional nodes. The EKS Managed Node Group remains the baseline system capacity pool.

## Ownership and prerequisites
- Kubernetes deployment, NodePools and EC2NodeClasses are owned here through Argo CD.
- AWS IAM role/policy, Pod Identity association (or approved IRSA), subnet/security-group discovery tags, and any AWS prerequisites must be coordinated with `tomato-infrastructure`.
- Confirm Karpenter and chart support for EKS Kubernetes 1.36 before selecting versions.
- Review instance families, architectures, capacity types, zones, resource limits, disruption budgets, consolidation and interruption handling.
- Decide whether Karpenter or Cluster Autoscaler is responsible for each scalable node group. Do not run two controllers against the same ASG/node group without an explicit design.

## Configuration
Commit version-pinned Helm values, NodePool and EC2NodeClass manifests only after AWS prerequisites and constraints are reviewed. Do not encode account-specific IDs or secrets without validating them from Terraform outputs.

## Validate
Test a representative pending workload, node provisioning, node registration, scheduling, consolidation and safe scale-down. Confirm baseline system components remain schedulable.

## Rollback
Stop new provisioning through a reviewed NodePool change; drain/replace workloads safely. Do not delete nodes or AWS resources manually as a substitute for the documented process.
