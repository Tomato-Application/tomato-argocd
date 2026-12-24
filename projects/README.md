# Argo CD Projects

Define AppProjects to constrain:
- permitted source repositories;
- destination clusters and namespaces;
- allowed cluster-scoped and namespaced resource kinds;
- roles and sync windows where required.

Use least privilege. Avoid using the default project for long-term application/platform tenancy. Review project policy changes as security-sensitive changes.
