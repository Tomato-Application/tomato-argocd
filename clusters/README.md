# Clusters

Each cluster gets a dedicated directory containing its Argo CD entry point and environment-specific configuration.

- `dev/` maps to `tomato-dev` in `us-east-1`.
- `production/` is reserved for the production EKS cluster in `us-east-2`; confirm the cluster name and connection before adding destination-specific Applications.

Keep cluster-specific settings here. Reuse component templates where practical, but do not share environment-specific IAM roles, account IDs, domains, secret references or capacity settings without review.
