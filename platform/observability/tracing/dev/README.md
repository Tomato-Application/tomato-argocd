# Jaeger tracing (dev)

## Purpose and ownership

Jaeger is the dev distributed-tracing backend. It is deployed and reconciled by Argo CD in the dedicated `tracing` namespace. Application teams own OpenTelemetry SDK or auto-instrumentation configuration in their services; applications send OTLP traces to Jaeger over the cluster network.

## Versions

- Helm repository: `https://jaegertracing.github.io/helm-charts`
- Chart: `jaeger` `4.20.1`
- Jaeger image: `jaegertracing/jaeger:2.23.0` (chart appVersion)

The chart is marked experimental upstream. Keep the version pinned and review chart release notes before upgrades.

## Initial dev storage decision

This baseline uses the chart's default in-memory trace storage to validate deployment and OTLP ingestion without introducing another stateful dependency. It is **not durable**: traces disappear when the Jaeger pod restarts and this configuration is not suitable for production or retention-sensitive debugging.

Before relying on trace history, configure the Jaeger v2 Elasticsearch storage extension to use a dedicated least-privilege Elasticsearch identity and TLS verification against the ECK-managed Elasticsearch service. Do not put Elasticsearch credentials in Git or reuse the Elasticsearch superuser for the long term.

## Endpoints

- Query UI: `https://jaeger.yuvaraj.lol`
- OTLP gRPC (cluster-internal): `jaeger.tracing.svc.cluster.local:4317`
- OTLP HTTP (cluster-internal): `http://jaeger.tracing.svc.cluster.local:4318`

Only the Query UI is routed through the existing platform Gateway. OTLP receiver ports remain ClusterIP-only and are not added to the public HTTPRoute.

## Access and security

The UI follows the existing CloudFront -> VPC Origin -> internal platform ALB Gateway -> HTTPRoute path. The current shared edge configuration does not add Jaeger-specific authentication. Restrict viewer access at the edge before storing sensitive trace attributes or enabling production workloads. Do not include credentials, tokens, request bodies, or other secrets in span attributes.

## Validation

After the Argo CD Application is synced:

```bash
kubectl get pods -n tracing
kubectl get svc -n tracing jaeger
kubectl get targetgroupconfiguration -n tracing
kubectl get httproute -n argocd jaeger
kubectl get referencegrant -n tracing allow-jaeger-query-route
```

Check the Jaeger UI and submit a small OTLP test trace from an in-cluster test client. Application services should use the OTLP gRPC endpoint by default, or the OTLP HTTP endpoint when their SDK is configured for HTTP/protobuf.

## Upgrade, rollback and removal

- Upgrade only through a reviewed PR that pins a specific chart version and validates the rendered manifests.
- Roll back by reverting the chart pin and syncing the Argo CD Application.
- Remove the child Application and its Gateway route/target-group resources through Git. Confirm whether trace data needs export before deleting the namespace or storage.
