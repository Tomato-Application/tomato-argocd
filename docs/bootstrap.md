# Argo CD bootstrap runbook

## Purpose

Install the first Argo CD instance and connect it to this repository. This is a one-time bootstrap step performed before ARC exists.

## Preconditions

- `tomato-infrastructure` has completed the selected environment's network, security and cluster layers.
- The target EKS cluster is ACTIVE and worker nodes are Ready.
- The EKS API endpoint remains private-only.
- The operator is connected through the approved private administrative path (currently SSM to the bastion).
- `kubectl` context, AWS identity, account, region and cluster name have been verified.
- The dev candidate is pinned to Helm chart `argo/argo-cd` **10.20.12**, packaging Argo CD **v3.6.6**. Official Argo CD documentation lists Kubernetes 1.36 as tested with Argo CD 3.6. This verifies Kubernetes-version compatibility, not the remaining installation configuration.
- Required repository access method is selected. Do not place GitHub credentials in this repository.

## Verify target before installation

Run from the approved administrative session:

```bash
aws sts get-caller-identity
aws eks describe-cluster --region us-east-1 --name tomato-dev \
  --query 'cluster.{name:name,status:status,endpoint:endpoint,endpointPublic:endpointConfig.publicAccess,endpointPrivate:endpointConfig.privateAccess}'
kubectl config current-context
kubectl get nodes
kubectl get namespaces
```

Confirm `endpointPublic` is false and `endpointPrivate` is true. Do not proceed if the context/account/cluster is unexpected.

## Install method — remaining approval gates

Kubernetes 1.36 compatibility is verified for Argo CD 3.6 by the official tested-Kubernetes matrix. The exact chart candidate remains 10.20.12 / Argo CD v3.6.6.

Before installation:
1. Inspect the exact 10.20.12 chart package, default values, CRDs and rendered manifests. Do not rely only on the chart's declared minimum Kubernetes version.
2. Approve the Argo CD server service type and private operator access method. Do not create a public load balancer or public EKS endpoint.
3. Select authentication/SSO, RBAC and initial administrator access controls.
4. Select repository authentication for this private repository and the approved secret-delivery mechanism. Never commit tokens, deploy keys or private keys.
5. Decide TLS handling, resource requests/limits and whether the dev installation requires HA.
6. Review the v3.6.6 bundled Helm 4.3.3 behavior: external `$ref` references in Helm `values.schema.json` are not resolved. Test relevant chart schemas/rendering; do not globally disable schema validation as an unreviewed workaround.
7. Record the approved values and exact reproducible install/upgrade commands in `platform/argocd/` before installing.

No Helm installation command is included yet because the above operational choices and exact chart rendering review remain open.

## Bootstrap root Application

After Argo CD is installed and its API is reachable from the private administrative path:

1. Review `bootstrap/root-app.yaml` and confirm `repoURL`, `targetRevision`, `path` and destination namespace.
2. Confirm the `clusters/dev` directory exists and contains only reviewed child Application definitions.
3. Apply the root Application:

```bash
kubectl apply -n argocd -f bootstrap/root-app.yaml
```

4. Verify:

```bash
kubectl get applications -n argocd
kubectl get pods -n argocd
```

5. Confirm the root Application is Synced and Healthy before onboarding another component.

## Rollback

Do not delete the Argo CD namespace or CRDs as a first response to a sync issue. Suspend or revert the relevant Git change, inspect Argo CD Application events and controller logs, and follow the component's rollback procedure. Preserve Git as the source of truth.

## Not covered

This runbook does not install Karpenter, ARC, monitoring or application workloads. Each has its own reviewed component onboarding procedure.
