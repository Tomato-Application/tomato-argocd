# Dev platform Gateway

This Gateway creates an internal Application Load Balancer in the private subnets for platform endpoints. The initial route exposes only the Argo CD hostname.

## Traffic and security

- ALB scheme is explicitly `internal`; private subnet discovery uses the existing `kubernetes.io/role/internal-elb=1` subnet tag.
- Listener is HTTP/80 for the CloudFront VPC Origin to reach over the private VPC path. Public viewer TLS and WAF enforcement belong at CloudFront.
- ALB listener access is restricted to the Tomato VPC CIDR `10.40.0.0/16`; it is not internet reachable.
- Argo CD backend target group uses HTTPS to the existing Service port 443, with IP targets and HTTPS health checks.
- No Route 53 alias is created here. Terraform must create and validate the CloudFront VPC Origin, distribution, WAF association and DNS before publishing `argocd.yuvaraj.lol`.

## Ownership

Argo CD owns the Gateway API resources and route. Terraform owns CloudFront, WAF, VPC Origin, DNS and AWS IAM/network foundations.

## Validation

Confirm the Gateway is Accepted/Programmed, the ALB scheme is internal, the target group is healthy, and the route is Accepted/ResolvedRefs. Then validate access through CloudFront after the VPC Origin and WAF are configured. Direct public ALB access must not be possible.
