# Velero

Velero is configured for dev with the AWS plugin, EKS Pod Identity and a dedicated private S3 bucket provisioned by the infrastructure repository. The Argo CD Application is intentionally manual-sync only: do not sync it until the Terraform backup bucket and Pod Identity association have been applied.

The initial configuration enables the node agent for filesystem backups. Volume snapshot integration is not enabled in this first pass; validate EBS CSI snapshot permissions and restore behavior before adding a VolumeSnapshotLocation. The sample daily schedule is disabled until namespace scope, RPO/RTO and restore testing are approved.

Before production, define backup scope, exclusions, retention, cross-region copies, immutability, KMS policy, restore targets and recovery drills. A successful backup job is not proof of recoverability.
