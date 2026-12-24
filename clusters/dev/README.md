# Dev cluster GitOps entry point

This directory is the target of `bootstrap/root-app.yaml`.

Add child Argo CD Application manifests here only after their component README, pinned chart version, prerequisites and sync/rollback process have been reviewed.

Initial state: no child Applications are enabled. This prevents an empty skeleton from deploying unreviewed controllers.
