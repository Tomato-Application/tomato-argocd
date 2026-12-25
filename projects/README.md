# Argo CD Projects

Define AppProjects to constrain:
- permitted source repositories;
- destination clusters and namespaces;
- allowed cluster-scoped and namespaced resource kinds;
- roles and sync windows where required.

Use least privilege. Avoid using the default project for long-term application/platform tenancy. Review project policy changes as security-sensitive changes.

Environment-specific AppProject manifests are kept inside their corresponding `clusters/<environment>/` directory trees so the root Application's Kustomize build can load them without relaxing Kustomize's directory security boundary.
