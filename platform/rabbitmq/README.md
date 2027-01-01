# RabbitMQ

## Purpose and ownership
RabbitMQ is the dev environment's internal message broker for the Tomato services. The RabbitMQ Cluster Operator and RabbitmqCluster custom resource are deployed and reconciled by Argo CD. Terraform remains responsible only for AWS infrastructure and IAM prerequisites.

The broker is intentionally internal: its service is ClusterIP-only in `rabbitmq-system`. Application clients connect using:

`tomato-rabbitmq.rabbitmq-system.svc.cluster.local:5672`

## Version and compatibility decision

- RabbitMQ Cluster Operator: `v2.23.2`, pinned to the upstream release tag and its corresponding GHCR image tag `2.23.2` (the container tag does not include the leading `v`).
- RabbitMQ server: `4.4.1`, pinned explicitly in the RabbitmqCluster resource. It is the immediately preceding stable server release to `4.4.2`.
- Operator v2.23.2 is the immediately preceding stable release to v2.23.3. The v2.23.3 release notes explicitly warn that upgrading the operator can roll RabbitMQ StatefulSet pods; keeping the previous release avoids taking that newer change in this initial deployment.
- Upstream requires Kubernetes 1.31 or later, but documents testing only through Kubernetes 1.32. Tomato dev is Kubernetes 1.36, outside the published test range. This deployment is therefore best-effort on 1.36 and must be validated in-cluster before production promotion.
- Operator releases 2.20+ require cert-manager; the dev cert-manager Application is already part of the cluster GitOps configuration.

The operator source is consumed from the upstream `v2.23.2` tag through a Kustomize remote base. The overlay pins the operator image to `ghcr.io/rabbitmq/cluster-operator:2.23.2`, matching the upstream v2.23.2 GHCR release manifest. It does not use the upstream `latest` image value.

## Dev configuration

- Namespace: `rabbitmq-system`
- RabbitMQ service: `tomato-rabbitmq.rabbitmq-system.svc.cluster.local`
- AMQP port: `5672`
- Service type: `ClusterIP`; no public or internet-facing listener.
- Replicas: 1 (dev environment).
- Persistence: 8 GiB on the existing encrypted `gp3` EBS StorageClass.
- RabbitMQ image: `rabbitmq:4.4.1`.
- Credentials: External Secrets Operator materializes the operator's expected default-user Secret from AWS Secrets Manager. Credential values are not committed to Git.

The single-node dev configuration is not a production availability design. Production must receive a separate capacity, quorum, disruption, backup and recovery review.

## AWS Secrets Manager prerequisites

Create the following JSON-valued secrets in `us-east-1` before expecting the RabbitMQ resources and app ExternalSecrets to become Ready:

| Secret name | JSON properties | Consumer |
|---|---|---|
| `tomato/dev/rabbitmq/credentials` | `username`, `password` | Platform ExternalSecret for the RabbitMQ default user |
| `tomato/dev/app/rabbitmq` | `RABBITMQ_URL` | Existing app-scoped ExternalSecrets in namespace `tomato-app` |

Use the same RabbitMQ username and password in both entries. The URL must target the internal service above, for example:

`amqp://<url-encoded-username>:<url-encoded-password>@tomato-rabbitmq.rabbitmq-system.svc.cluster.local:5672`

Generate a unique strong password and URL-encode username/password reserved characters before building the URI. Populate secret values directly in AWS Secrets Manager; never commit them or paste them into chat or Git.

The platform External Secrets identity already has read access scoped to `tomato/dev/*`. The app identity remains separately scoped to `tomato/dev/app/*`; do not broaden it. The platform ClusterSecretStore namespace allowlist is extended only for `rabbitmq-system`.

## Application queue contract

Keep the queue names aligned with the current application source:

| Queue | Purpose |
|---|---|
| `payment_event` | Payment service publishes payment events; Restaurant consumes them |
| `rider_queue` | Declared by Restaurant and Rider services |
| `order_ready_queue` | Restaurant publishes ready orders; Rider consumes them |

These queue names are non-secret runtime configuration. Inject them into application workloads separately from `RABBITMQ_URL` when the workload manifests are enabled. This PR does not deploy application workloads or change their environment injection.

## Rollout and validation

1. Confirm cert-manager and External Secrets are healthy.
2. Create the two AWS Secrets Manager entries above.
3. Merge the PR and allow Argo CD to sync the operator Application before the RabbitMQ Application.
4. Verify the operator Deployment, RabbitmqCluster condition, StatefulSet, PVC and ClusterIP Service.
5. Verify the `tomato-rabbitmq-default-user` ExternalSecret reports Ready and the RabbitmqCluster reports all replicas ready.
6. Verify the four app ExternalSecrets referencing `tomato/dev/app/rabbitmq` reconcile, then validate AMQP connectivity from an application namespace before enabling app workloads.

Do not print credential values during validation. Confirm readiness and connectivity without exposing passwords.

## Upgrade and rollback

Review upstream release notes before every operator or RabbitMQ server upgrade. Operator upgrades can trigger RabbitMQ pod rolling updates; schedule and validate those changes deliberately. Pin both operator and server images. Preserve the EBS volume and AWS Secrets Manager source values during rollback; do not delete the source credentials as part of removing GitOps resources.

## References

- [RabbitMQ Cluster Operator installation and compatibility](https://www.rabbitmq.com/kubernetes/operator/install-operator)
- [RabbitMQ Cluster Operator v2.23.2 release](https://github.com/rabbitmq/cluster-operator/releases/tag/v2.23.2)
- [RabbitMQ server 4.4.1 release](https://github.com/rabbitmq/rabbitmq-server/releases/tag/v4.4.1)
- [External admin Secret example](https://github.com/rabbitmq/cluster-operator/tree/v2.23.2/docs/examples/external-admin-secret-credentials)
- [RabbitMQ Cluster Operator usage](https://www.rabbitmq.com/kubernetes/operator/using-operator)
