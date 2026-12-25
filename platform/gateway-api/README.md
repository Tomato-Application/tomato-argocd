# AWS Gateway API foundation

## Purpose

Install the standard Kubernetes Gateway API L7 CRDs required by AWS Load Balancer Controller (Gateway, GatewayClass, HTTPRoute, GRPCRoute and ReferenceGrant) and the LBC Gateway API extension CRDs, then register the `aws-alb` GatewayClass used by the Tomato platform and application gateways.

These resources are included as a Kustomize source in the existing AWS Load Balancer Controller Argo CD Application. This keeps CRDs, controller configuration and the GatewayClass in one reconciliation unit.

## Pinned compatibility

- EKS Kubernetes: 1.36
- AWS Load Balancer Controller Helm chart/controller: 3.6.3 (existing Argo CD pin)
- Kubernetes Gateway API CRDs: 1.6.0
- AWS LBC extension CRDs: v3.6.3

The LBC v3.6.3 Gateway API guide documents Gateway API v1.6.0. The controller checks for Gateway API CRDs during startup and disables Gateway API feature flags when required CRDs are missing.

## Sync ordering

- Wave -1: Gateway API and AWS LBC extension CRDs.
- Wave 0: AWS Load Balancer Controller Deployment, with `ALBGatewayAPI=true`. The Deployment rolls after the CRDs are installed, so startup detection sees the required APIs.
- Wave 1: `GatewayClass/aws-alb`, after the controller Deployment is healthy.

## Ownership

- Argo CD owns these CRDs and the GatewayClass.
- AWS Load Balancer Controller owns reconciliation of Gateway resources into AWS load balancers.
- Terraform remains responsible for AWS foundation resources and IAM prerequisites; it must not manage these Kubernetes CRDs or Gateway resources.

## Deliberate rollout boundary

This foundation does not create either public ALB yet. The architecture places CloudFront/WAF in front of the separate application and platform ALB gateways. Before creating internet-facing Gateways, complete the origin-access security design so direct ALB access cannot bypass the intended CloudFront/WAF edge. Also confirm the CloudFront hostname-to-origin routing design.

After that review, add the two Gateway resources and service-specific HTTPRoutes in a separate reviewed change. Do not publish Route 53 service aliases until the CloudFront origins and security controls are operational.

## Validation

- Argo CD Application is Synced and Healthy.
- Gateway API and AWS extension CRDs are Established.
- AWS Load Balancer Controller Deployment is available after the CRD sync wave.
- `GatewayClass/aws-alb` reports Accepted=True and is programmed by `gateway.k8s.aws/alb`.
