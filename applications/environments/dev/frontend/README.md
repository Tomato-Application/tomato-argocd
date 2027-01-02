# Tomato frontend — dev

Deploys the production Vite build from the immutable ECR digest published by
`tomato-app` CI. The frontend is served by the unprivileged NGINX container
on port 8080 and exposed internally through a ClusterIP Service.

## Image

`864780126718.dkr.ecr.us-east-1.amazonaws.com/tomato/frontend@sha256:e413b8b8ed78f586f711b1e10515e5fd7e3b8475f164eb49dc5cf50a455d8f76`

Update this digest only from a successful CI image-push run. Do not use
`latest` or mutable tags.

## Health checks

Readiness and liveness use the image's `/healthz` endpoint.

## Important application configuration gap

The current frontend source hard-codes backend service URLs to
`http://localhost:5000` through `localhost:5006` in
`frontend/src/main.tsx`. Those addresses refer to the user's browser
machine, not Kubernetes Services. The static frontend can be served at the
public hostname, but API calls and Socket.IO will not work correctly until
the frontend is updated to use the intended application API hostnames or a
same-origin reverse-proxy path. Do not expose the backend services through
this Gateway as part of this frontend-only change.

## Validation

- Deployment has two replicas and uses the immutable image digest.
- Service exposes TCP/8080.
- Kubernetes probes use `/healthz`.
