# Dev application Gateway

This Gateway is independent from the platform Gateway and provisions a dedicated internal ALB named `tomato-dev-app-alb`.

## Application traffic path

`tomato.yuvaraj.lol` → application CloudFront/WAF → application CloudFront VPC Origin → internal application ALB → `app-alb-gateway` → application HTTPRoutes → Tomato application Services.

The ALB is internal and only allows the Tomato VPC CIDR at its listener. Terraform adds the CloudFront origin-facing managed prefix list to the ALB security groups when the application CloudFront distribution is enabled.

## Route attachment boundary

The Gateway is in the `default` namespace. Its HTTP listener accepts routes only from namespaces labeled `app.kubernetes.io/part-of: tomato-app`. The dev `tomato-app` namespace already carries this label. Application HTTPRoutes and target group configuration remain in the application namespace.

## Ownership

Argo CD owns the Gateway API resources and AWS Load Balancer Controller custom resources. Terraform owns the application hosted zone, DNS delegation, ACM certificate, CloudFront distribution, WAF, VPC Origin and CloudFront-to-ALB security-group ingress.

The application HTTPRoute must reference the actual frontend Service name and Service port in namespace `tomato-app`; do not add a guessed backend reference. Confirm the Service before adding the route.
