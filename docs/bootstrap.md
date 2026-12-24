# Argo CD bootstrap runbook

## Purpose

Install the first Argo CD instance and connect it to this repository. This is a one-time bootstrap step performed before ARC exists.

## Preconditions

- `tomato-infrastructure` has completed the selected environment's network, security and cluster layers.
- The target EKS cluster is ACTIVE and worker nodes are Ready.
- The EKS API endpoint remains private-only.
- The operator is connected through the approved private administrative path (currently SSM to the bastion).
- `kubectl` context, AWS identity, account, region and cluster name have been verified.
- Argo CD chart version is selected and pinned after reviewing upstream release notes and Kubernetes 1.36 compatibility.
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

## Install method

The chart version is intentionally not hard-coded in this skeleton. The project `tomato-infrastructure/docs/version-matrix.md` explicitly requires the Argo CD chart version to be an explicit input and pinned after upstream release-note and Kubernetes 1.36 compatibility review.

Before installation:
1. Review the official Argo CD Helm chart documentation and release notes.
2. Select an exact chart version and record the selection in `platform/argocd/README.md`.
3. Review the required namespace, CRDs, RBAC, service exposure and resource requests.
4. Keep the Argo CD UI/API private. Do not create a public load balancer.
5. Use a controlled, reproducible Helm installation procedure. Record the exact command and values in the component README after validation.

No Helm installation command is included yet because the chart version and exposure/authentication configuration have not been approved.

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
