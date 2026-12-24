# ExternalDNS

## Purpose
Synchronizes selected Kubernetes Services/Ingress records to an external DNS provider (for Tomato, likely Route 53, subject to confirmation).

## Prerequisites
- Confirm hosted zone IDs, domains and ownership boundaries.
- Dedicated least-privilege IAM permissions scoped to the intended zones and record actions.
- Choose Pod Identity or IRSA consistently with the AWS identity design.
- Define domain filters, source types, TXT ownership ID and policy (for example, upsert-only vs sync).
- Check chart compatibility with EKS Kubernetes 1.36.

## Setup
Pin chart version. Keep dev and production zones separate. Never use unrestricted domain filters or broad DNS permissions.

## Validate
Test only an approved dev record and confirm TXT ownership behavior, updates and deletion policy before production.

## Rollback
Disable reconciliation before removing the controller; inspect records and ownership TXT records before cleanup.
