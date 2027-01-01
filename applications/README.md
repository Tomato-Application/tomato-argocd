# Applications

This directory contains Kubernetes deployment definitions for services whose source code lives in `tomato-app`.

- Keep application source and Docker build contexts in `tomato-app`.
- Keep Helm charts (when Tomato owns them), values, and environment deployment configuration here.
- Deploy immutable image digests produced by CI; do not deploy mutable `latest` tags.
- Use separate dev and production values and promotion controls.
- Never commit secret values. Reference the approved secret-delivery mechanism.
- The dev namespace and Argo CD project are bootstrapped by `clusters/dev`.
- Do not enable application workloads until immutable ECR image digests, namespace-scoped secret access, and the separate application Gateway / CloudFront prerequisites are verified.
