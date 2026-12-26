# Karpenter

## Purpose
Dynamically provisions and consolidates EC2 worker capacity for workloads that need additional nodes. The EKS Managed Node Group remains the baseline system capacity pool.

## Pinned dev release
- Helm chart/controller: `1.15.5`.
- Chart source: OCI `public.ecr.aws/karpenter/karpenter`.
- Kubernetes: EKS `1.36`; Karpenter compatibility matrix requires `>=1.13` for Kubernetes 1.36.
- The repository version policy selects the immediately preceding stable release. Karpenter 1.15.5 is the pinned controller/IAM baseline used by the Terraform module.
- Namespace: `karpenter`; service account: `karpenter`, mapped to the Terraform-managed EKS Pod Identity association.
- Interruption queue integration is intentionally disabled until the corresponding SQS/EventBridge infrastructure is implemented.

## Ownership and prerequisites
- Kubernetes deployment, NodePools and EC2NodeClasses are owned here through Argo CD.
- AWS IAM role/policy, Pod Identity association, node role/access entry, subnet/security-group discovery tags and AWS prerequisites are owned by `tomato-infrastructure`.
- The EKS Managed Node Group remains the baseline capacity pool; Karpenter is an additional capacity provider.
- NodePool and EC2NodeClass resources are deliberately not enabled in this first controller-only change. Their instance families, architecture, capacity types, zones, limits, disruption budgets and consolidation policy require a separate reviewed design.

## Validate
Confirm the Argo CD Application is Synced/Healthy, the controller Deployment is available, and logs show successful Pod Identity credential resolution. Then add and test a reviewed EC2NodeClass/NodePool before expecting Karpenter to provision nodes.

## Rollback
Disable new provisioning through a reviewed NodePool change; drain/replace workloads safely. Do not delete nodes or AWS resources manually as a substitute for the documented process.
