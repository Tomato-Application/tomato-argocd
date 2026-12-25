# AWS Load Balancer Controller

## Purpose
Creates and manages AWS load balancers for Kubernetes Services and Ingress resources. Tomato keeps AWS IAM and Pod Identity prerequisites in Terraform and the controller/chart configuration in Argo CD.

## Dev baseline
- Helm chart/controller: `3.6.3` (pinned; aligned with the IAM policy revision and the AWS EKS installation guidance reviewed for this deployment).
- Helm repository: `https://aws.github.io/eks-charts`.
- Cluster: `tomato-dev`, region `us-east-1`, VPC `vpc-062effac1d7f5e73c`.
- Namespace: `kube-system`.
- Service account: `aws-load-balancer-controller`, created by the Helm chart and mapped to the Terraform-managed EKS Pod Identity association.
- Environment values: `values-dev.yaml`; consumed by the Application in `clusters/dev/aws-load-balancer-controller.yaml`.

## Ownership and prerequisites
- Terraform owns the dedicated IAM policy/role and EKS Pod Identity association.
- Argo CD owns the controller Helm release and Kubernetes service account.
- Public subnets carry `kubernetes.io/role/elb=1`; private subnets carry `kubernetes.io/role/internal-elb=1`. Verify live tags before changing subnet discovery.
- DNS, ACM certificate, CloudFront/WAF integration and the separate platform/application gateway routing remain governed by the project architecture; this controller installation alone does not create those traffic paths.

## Validate
Confirm the Argo CD Application is Synced/Healthy, the controller Deployment is available, and controller logs show successful Pod Identity credential resolution. Then create a controlled dev-only test Ingress/Service after the platform gateway design and security-group boundaries are reviewed. Verify the resulting AWS resources and routing before exposing application hosts.

## Upgrade/rollback
Keep chart version and values pinned. Review upstream release notes and IAM policy changes together. Helm upgrades do not automatically update all CRDs; apply the matching upstream CRD updates through a reviewed GitOps change before upgrading when required. Roll back by reverting the Git change and checking AWS resources before removing the controller.
