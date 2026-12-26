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
The controller is installed, but there is no NodePool or EC2NodeClass in the repository yet. Therefore Karpenter cannot currently provision additional nodes. The three-node managed node group remains the only configured worker capacity pool.

## Prerequisites before autoscaling
- Kubernetes NodePool and EC2NodeClass are owned here through Argo CD.
- AWS IAM role/policy, Pod Identity association, node role/access entry, subnet/security-group discovery tags and AWS prerequisites are owned by tomato-infrastructure.
- Define allowed instance families/sizes, architecture, zones, on-demand/spot policy, resource limits, disruption budgets and consolidation policy.
- Confirm AWS service quotas and subnet IP capacity.
- The EKS Managed Node Group remains the baseline capacity pool; Karpenter is an additional capacity provider.
- Interruption queue integration remains disabled until the corresponding SQS/EventBridge infrastructure is implemented.

Karpenter provisions capacity only when pods are unschedulable and a matching NodePool/EC2NodeClass exists. It does not react to a general resource-utilization threshold by itself. Pending pods must have requests that can fit the allowed instance types and the NodePool must have remaining limits.

## Validate
After the reviewed NodePool/EC2NodeClass is applied, create a controlled test workload with requests that cannot fit on existing nodes. Confirm a new EC2 node joins, the pod schedules, and consolidation/disruption behavior follows the configured budgets.

## Rollback
Disable new provisioning through a reviewed NodePool change; drain/replace workloads safely. Do not delete nodes or AWS resources manually as a substitute for the documented process.
