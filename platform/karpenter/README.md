# Karpenter

## Purpose
Dynamically provisions and consolidates EC2 worker capacity for workloads that need additional nodes. The EKS Managed Node Group remains the baseline system capacity pool.

## Pinned dev release
- Helm chart/controller: 1.15.5.
- Chart source: OCI public.ecr.aws/karpenter/karpenter.
- Kubernetes: EKS 1.36; Karpenter compatibility matrix requires >=1.13 for Kubernetes 1.36.
- The repository version policy selects the immediately preceding stable release. Karpenter 1.15.5 is the pinned controller/IAM baseline used by the Terraform module.
- Namespace: karpenter; service account: karpenter, mapped to the Terraform-managed EKS Pod Identity association.

## Current scaling status
The controller is installed. The dev NodePool and EC2NodeClass are defined under `platform/karpenter/capacity/` and reconciled by the `tomato-dev-karpenter-capacity` Argo CD Application. The managed node group remains the baseline system capacity pool.

## Prerequisites before autoscaling
- Kubernetes NodePool and EC2NodeClass are owned here through Argo CD.
- AWS IAM role/policy, Pod Identity association, node role/access entry, subnet/security-group discovery tags and AWS prerequisites are owned by tomato-infrastructure.
- The dev NodePool allows amd64 Linux, on-demand general-purpose M-family instances (generation 6+; large through 2xlarge) in the three `us-east-1` AZs, with a 32-vCPU / 128-GiB aggregate limit and bounded consolidation.
- Confirm AWS service quotas and subnet IP capacity.
- The EKS Managed Node Group remains the baseline capacity pool; Karpenter is an additional capacity provider.
- Interruption queue integration remains disabled until the corresponding SQS/EventBridge infrastructure is implemented.

Karpenter provisions capacity only when pods are unschedulable and a matching NodePool/EC2NodeClass exists. It does not react to a general resource-utilization threshold by itself. Pending pods must have requests that can fit the allowed instance types and the NodePool must have remaining limits.

## Validate
After the Argo CD capacity Application is synced, create a controlled test workload with requests that cannot fit on existing nodes. Confirm a new EC2 node joins, the pod schedules, and consolidation/disruption behavior follows the configured budgets.

## Rollback
Disable new provisioning through a reviewed NodePool change; drain/replace workloads safely. Do not delete nodes or AWS resources manually as a substitute for the documented process.
