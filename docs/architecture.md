# GitOps architecture

## Ownership boundary

| Layer | Source of truth | Responsibility |
|---|---|---|
| AWS foundation | `tomato-infrastructure` | VPC, subnets, routing, NAT, EKS control plane, baseline managed node group, AWS IAM, KMS and AWS/EKS-managed add-ons |
| Kubernetes platform | `tomato-argocd` | Argo CD, Karpenter, ARC, AWS Load Balancer Controller, ExternalDNS, External Secrets, observability, RabbitMQ and Velero |
| Application source | `tomato-app` | Services, shared libraries, Docker build contexts and source code |
| Application deployment | `tomato-argocd` | Helm chart references, values, ApplicationSets and environment-specific desired state |

Terraform must not also manage the same in-cluster operators that Argo CD manages. Terraform may create AWS IAM roles/policies and other AWS prerequisites required by a controller; the corresponding Kubernetes controller deployment is owned here.

## Reconciliation model

1. An administrator installs Argo CD through the approved private administrative path.
2. The administrator applies the root Application from `bootstrap/root-app.yaml`.
3. The root Application watches the selected cluster directory.
4. Cluster-level child Applications reconcile platform components.
5. ApplicationSets generate application Applications from approved templates and environment data.
6. Argo CD continuously reconciles Git desired state with Kubernetes state.

## Network and security constraints

- EKS API endpoint remains private-only.
- Initial bootstrap runs from the approved bastion/SSM administrative path with private connectivity.
- Routine CI jobs and runner workloads execute on ephemeral ARC runners inside the VPC after ARC is operational.
- GitHub is the source-control/workflow control plane; outbound access from private workloads must be limited to required destinations.
- Use separate dev and production service identities, namespaces, projects, runner scale sets and AWS IAM roles where applicable.

## Platform component catalogue

The following components are architectural responsibilities, not an instruction to install all of them immediately:

| Component | Responsibility | Prerequisite review |
|---|---|---|
| Argo CD | GitOps controller and reconciliation | Chart version, private ingress/access model, RBAC, repo credentials |
| Karpenter | Dynamic worker capacity | NodeClass/NodePool design, subnet/security-group discovery, IAM/Pod Identity, disruption budgets, quotas |
| AWS Load Balancer Controller | AWS load balancer resources from Kubernetes | IAM role, subnet tags, chart compatibility |
| ExternalDNS | DNS record reconciliation | DNS zone ownership, IAM scope, domain filters |
| External Secrets | Sync external secret stores into Kubernetes | Secret backend, IAM scope, encryption and refresh policy |
| ARC | Ephemeral GitHub Actions runners | GitHub App/PAT strategy, runner groups, IAM, private egress and bootstrap sequencing |
| Observability | Metrics, dashboards, logs and alerting | Stack selection, retention, storage, resource sizing and access |
| RabbitMQ | Internal application message broker | Pinned Cluster Operator/server versions, cert-manager, namespace-scoped secret access, encrypted persistent storage, queue contract and K8s compatibility validation |
| Velero | Kubernetes backup/restore | Backup scope, object storage, IAM, encryption and restore tests |

## Environment separation

Dev is associated with `us-east-1` / `tomato-dev`. Production is planned for `us-east-2`; confirm the production cluster name and outputs from `tomato-infrastructure` before creating production destination references.

Do not copy dev values into production without reviewing region-specific resources, IAM, DNS, storage, capacity and access policies.
