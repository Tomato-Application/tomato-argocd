# Applications

This directory contains Kubernetes deployment definitions for services whose source code lives in `tomato-app`.

- Keep application source and Docker build contexts in `tomato-app`.
- Keep Helm charts (when Tomato owns them), values, and environment deployment configuration here.
- Deploy immutable image digests produced by CI; do not deploy mutable `latest` tags.
- Use separate dev and production values and promotion controls.
- Never commit secret values. Reference the approved secret-delivery mechanism.
- Do not create application resources until the platform foundation and image publication flow are ready.
