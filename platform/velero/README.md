# Velero

## Purpose
Back up and restore Kubernetes resources and supported persistent-volume data.

## Prerequisites
- Define RPO/RTO, namespace/resource scope, exclusions and retention.
- Confirm snapshot/file-system backup strategy and EBS CSI integration.
- Create a dedicated least-privilege AWS identity and encrypted object-storage location through `tomato-infrastructure`.
- Review cross-region requirements, KMS permissions, network access and backup immutability.
- Check chart/plugin compatibility with EKS Kubernetes 1.36.

## Setup
Pin chart and plugin versions. Keep schedules and backup locations environment-specific. Do not place AWS credentials in Helm values or Git.

## Validate
Perform a backup and a restore into an isolated test namespace/cluster. A successful backup job alone is not proof of recoverability.

## Operations
Document restore drills, retention cleanup, monitoring, upgrade and disaster-recovery procedures before production enablement.
