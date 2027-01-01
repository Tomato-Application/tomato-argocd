# Platform components

This directory contains Kubernetes platform operators and shared services. Argo CD is the deployment/reconciliation mechanism.

For each component:
1. Read its component README.
2. Confirm ownership and AWS prerequisites with `tomato-infrastructure`.
3. Select an exact chart and app version; document compatibility with EKS Kubernetes 1.36.
4. Review IAM, Pod Identity/IRSA, network egress, resource requests, storage, security and disruption behavior.
5. Add dev Application only after review.
6. Validate health and operational behavior before promoting to production.

Do not add a component to the root sync simply by creating a folder. Enable it through an explicit reviewed Application.

## Component notes

- RabbitMQ: see [rabbitmq/README.md](rabbitmq/README.md) for the pinned Cluster Operator, dev broker configuration, credentials contract, compatibility caveat and validation procedure.
