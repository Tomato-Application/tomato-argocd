# Bootstrap

This directory contains the one-time procedure for installing Argo CD before GitOps can manage itself.

## Files

- `root-app.yaml`: root Application manifest to apply after Argo CD is installed.

## Important

The first Argo CD installation cannot be performed by Argo CD itself. It must be installed from the approved private administrative path. Do not expose the EKS API publicly and do not use GitHub-hosted runners for this bootstrap.

Follow `../docs/bootstrap.md`. The chart version and installation values must be reviewed and pinned before installation.
