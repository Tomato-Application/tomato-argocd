# Tomato troubleshooting agent platform

This component is the GitOps home for the cluster troubleshooting agent. It is separate from application workloads and is deployed only through Argo CD.

## User-facing access

- Agent UI: https://agent.yuvaraj.lol
- Langfuse: https://langfuse.yuvaraj.lol

The Agent UI is the administrator-facing frontend. It is distinct from the internal Agent Router, which provides model routing and must not be exposed as a browser-facing endpoint. Langfuse is the agent tracing and evaluation UI.

Both hostnames must use the existing Tomato edge path: Route 53 -> CloudFront -> CloudFront VPC Origin -> internal platform ALB Gateway -> HTTPRoute -> service. Terraform owns CloudFront aliases, ACM certificate coverage and Route 53; Argo CD owns Gateway API HTTPRoutes and Kubernetes services.

These hostnames are the approved endpoint names, not a claim that the UI or Langfuse route is deployed. Add each HTTPRoute only alongside its real, deployed backend Service and validated service port. Do not create placeholder backends or expose the internal ALB publicly.

## Verified dev image artifacts

The following immutable ECR artifacts were successfully published by the `tomato-app` app-build workflow on 2026-12-31. Their references are recorded in `dev/images.lock.yaml` for traceability:

- Agent Router: `864780126718.dkr.ecr.us-east-1.amazonaws.com/tomato/agent-router@sha256:79f44ad11ad17be15c3342f6eba33778fcec3dd51f97cbbe40476555342087b4`
- Agent UI: `864780126718.dkr.ecr.us-east-1.amazonaws.com/tomato/agent-ui@sha256:d92f9431149e0e4e9582f9feac489db98aee36f2537aafd7d3ea627f61912659`
- Source tag for both: `97ad35f6a47b0fb6bf195c6dd5b52235f504a1a7`

These are artifact references only. They are not deployed by this change. Do not add an Agent UI HTTPRoute or expose the Agent Router until the authenticated Agent Gateway and the approved IAM Identity Center-backed administrator sign-in flow are implemented and validated. The Router must remain an internal service behind the gateway; the UI must not provide a direct unauthenticated path to it.

## Architecture adapted from the supplied EKS agent workshop

The workshop's Strands, agentgateway, Agent Router, MCP, Langfuse and Nitro Sandbox patterns are reference implementations, not drop-in Tomato manifests. The customer-support tools, Cognito persona policies, DynamoDB configuration, sample ECR image names and workshop Terraform provisioning are intentionally not copied.

Tomato's target request path:

- Administrator -> Agent UI -> Agent Gateway (authentication, request limits, tool authorization) -> Strands troubleshooting agent.
- Strands agent -> Diagnostic MCP service -> Kubernetes API using a read-only ServiceAccount.
- Strands agent -> Agent Router -> Amazon Bedrock in us-west-2. The agent itself holds no AWS credentials.
- Agent, model and tool-call telemetry -> existing OpenTelemetry / Langfuse services.
- Future untrusted generated diagnostics -> Nitro Sandbox, without Kubernetes or AWS credentials.

Secret metadata checks are a separate narrow service. It may report only namespace/name/type/existence; it must never return Secret data.

## Security boundary

The first GitOps slice creates the agent namespace and a dedicated tomato-troubleshooter ServiceAccount with cluster-wide read-only diagnostic permissions. It can inspect workload state, events, nodes, services and pod logs. It has no write verbs and no access to Secrets, ConfigMaps, exec, port-forward, or impersonation.

Kubernetes RBAC cannot grant list on Secrets while hiding their data: Secret objects returned by the API include their data fields. Therefore the agent ServiceAccount is deliberately not granted any Secret permissions. A separate metadata-only Secret existence service must be implemented and reviewed before the agent can answer Secret-existence questions.

Pod logs may contain sensitive application data. Access to logs is an explicit approved capability and must be paired with audit logging, prompt/output redaction where practical, and restricted egress in the runtime deployment.

The future Nitro Sandbox is an execution boundary for untrusted generated code, not a substitute for the agent's RBAC or network controls. Sandbox workloads must not receive Kubernetes service-account tokens or AWS credentials.

The separate `tomato-agent-router` ServiceAccount has no Kubernetes RBAC binding and disables automatic Kubernetes API token mounting. EKS Pod Identity associates it with a dedicated IAM role that can invoke only GPT OSS 120B and Claude 3.5 Haiku foundation model ARNs in `us-west-2`. This establishes identity only; it does not deploy a router workload or claim model invocation has been tested.

## Deployment phases

### Phase A — GitOps identity and RBAC (this change)

- Create the agent namespace.
- Create the troubleshooting ServiceAccount.
- Bind the minimum read-only ClusterRole for the initial diagnostic tool set.
- No agent, MCP, gateway, router or sandbox pods are deployed by this phase.

### Phase B — Agent Router identity (this change)

- Create a dedicated EKS Pod Identity role for the Agent Router in Terraform.
- Restrict Bedrock invocation to the two approved foundation models in `us-west-2`.
- Add a separate router ServiceAccount with no Kubernetes API permissions.

### Phase C — model and request path

- Deploy Agent Gateway and Agent Router as separate platform services, using pinned, compatibility-reviewed versions and the existing private platform network boundary.
- Configure the router for Bedrock in us-west-2; agents must not receive AWS credentials. The router's AWS identity and cross-region permissions must be verified against existing infrastructure before enabling model traffic.
- Do not create Bedrock resources in Terraform or this repository.

### Phase D — diagnostic services and agent

- Build Tomato-specific Strands agent and Diagnostic MCP images in tomato-app, then pin immutable image digests here.
- Initial MCP tools: get_pods, describe_resource, get_events, get_logs, get_nodes, get_deployments and get_services.
- Implement Secret existence through a separate metadata-only service; do not expand the agent's Kubernetes Secret RBAC.
- Reuse the existing tracing/observability services and send agent, model and tool-call spans to Langfuse through the approved OTel path.

### Phase E — isolated execution

- Add Nitro Sandbox only after verifying EKS runtime support, sandbox-capable node capacity, controller/CRD version alignment and the required AWS prerequisites.
- Keep the sandbox credential-free and network-restricted. The agent should submit generated diagnostics to the sandbox without forwarding its Kubernetes identity.

## Validation

After Argo CD syncs Phase A:

```bash
kubectl get namespace agent
kubectl get serviceaccount tomato-troubleshooter -n agent
kubectl auth can-i --as=system:serviceaccount:agent:tomato-troubleshooter list pods --all-namespaces
kubectl auth can-i --as=system:serviceaccount:agent:tomato-troubleshooter get pods/log -n default
kubectl auth can-i --as=system:serviceaccount:agent:tomato-troubleshooter list nodes
kubectl auth can-i --as=system:serviceaccount:agent:tomato-troubleshooter list secrets --all-namespaces
kubectl auth can-i --as=system:serviceaccount:agent:tomato-troubleshooter create pods --all-namespaces
```

Expected: the first three authorization checks are allowed; Secret listing and pod creation are denied. Also verify Secret get/watch, pod exec and port-forward are denied.

## Why workloads are not enabled in this change

The workshop archive contains sample source and manifests whose images are built by its own Terraform/CodeBuild workflow. Those ECR images and AWS roles do not exist as Tomato deployment artifacts. Pointing Argo CD at those image names would produce non-pullable workloads; inventing image digests, gateway chart versions or IAM bindings would violate the repository's component onboarding standard. This PR therefore lands the secure Kubernetes identity boundary first. The next workload PR must include Tomato-owned image builds, pinned upstream versions, validated Bedrock routing identity and service-specific NetworkPolicies before enabling pods.
