# Tomato application — dev foundation

The `tomato-app` namespace and the `tomato-app-dev` Argo CD project are
bootstrapped by the dev cluster application.

Application workloads are intentionally not enabled by this change. Before
adding an Argo CD Application or workload manifests, complete and verify:

1. Build each application image from the corresponding `tomato-app` Docker
   context and publish it to its approved ECR repository.
2. Record immutable image digests (not `latest` or another mutable tag) in
   the dev deployment configuration.
3. Confirm the required runtime configuration and External Secrets access for
   the `tomato-app` namespace. Never commit secret values.
4. Verify the application Gateway / CloudFront VPC Origin / DNS prerequisites
   with the infrastructure repository. The application must use its own
   `app-alb-gateway`; do not attach application routes to
   `platform-alb-gateway`.
5. Confirm service ports, health checks, HTTP route prefixes and Socket.IO
   upgrade behavior against the application source before exposing routes.

Production configuration must be promoted separately after dev validation.
