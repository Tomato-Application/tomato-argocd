# Dev platform Gateway

This Gateway creates an internal Application Load Balancer in the private subnets for platform endpoints. All viewer traffic enters through the existing CloudFront VPC Origin; the ALB is not public.

## Traffic and security

- Request path: Route 53 -> CloudFront -> CloudFront VPC Origin -> internal platform ALB Gateway -> HTTPRoute -> service.
- ALB scheme is explicitly internal; private subnet discovery uses the existing kubernetes.io/role/internal-elb=1 subnet tag.
- Listener is HTTP/80 for the CloudFront VPC Origin to reach over the private VPC path. Public viewer TLS and WAF enforcement belong at CloudFront.
- ALB listener access is restricted to the Tomato VPC CIDR 10.40.0.0/16; it is not internet reachable.
- Argo CD backend target group uses HTTPS to the existing Service port 443, with IP targets and HTTPS health checks.
- Agent UI backend uses an explicit IP target group for its ClusterIP Service on port 8080, with HTTP `/healthz` health checks.
- Current observability HTTPRoutes expose prometheus.yuvaraj.lol, grafana.yuvaraj.lol, elastic.yuvaraj.lol and kibana.yuvaraj.lol through this same Gateway. Cross-namespace service references are limited by ReferenceGrants in monitoring and logging.
- Planned agent endpoints are agent.yuvaraj.lol (administrator-facing Agent UI) and langfuse.yuvaraj.lol (Langfuse tracing/evaluation UI). Add their HTTPRoutes and ReferenceGrants only after their backend Services, namespaces and ports are deployed and verified.
- The Agent Router is an internal model-routing service; it is not a browser-facing hostname and must not be exposed through this Gateway.
- No Route 53 alias is created here. Terraform owns CloudFront, its VPC Origin, WAF, ACM certificate and Route 53 aliases.

## Ownership

Argo CD owns the Gateway API resources, HTTPRoutes, ReferenceGrants and target group configuration. Terraform owns CloudFront, WAF, VPC Origin, DNS and AWS IAM/network foundations.

## Validation

Confirm the Gateway is Accepted/Programmed, the ALB scheme is internal, target groups are healthy, and each route is Accepted/ResolvedRefs. Validate public access through CloudFront only after all aliases and ACM SANs are configured. Direct public ALB access must not be possible.
