# Dev cluster GitOps entry point

This directory is the target of `bootstrap/root-app.yaml`.

Keep environment-specific AppProject definitions and child Argo CD Application manifests inside this directory tree. Kustomize restricts resource loading to the application source directory, so resources referenced by this entry point must remain within `clusters/dev`.

Add child Applications only after their component README, pinned chart version, prerequisites and sync/rollback process have been reviewed.
