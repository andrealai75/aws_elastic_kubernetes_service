# AWS EKS Labs

This folder demonstrates some examples of the main EKS configuration.

## Labs

1. **`access-entry`** registers IAM roles with EKS access entries and associates them with Kubernetes groups or EKS access policies.
2. **`pod-identity`** creates an EKS Pod Identity association for a workload service account.
3. **`irsa`** configures an IAM OIDC provider and an IAM role for a Kubernetes service account.
4. **`argo-cd`** installs Argo CD and configures its GitOps application.
5. **`external-secrets-secretsmanager`** installs the External Secret Operator (ESO) and show an example of how to create and access an AWS Secret Manager secret

## Labs layout

| Directory | Responsibility |
| --- | --- |
| [`access-entry/`](./access-entry/README.md) | Creates IAM roles, EKS access entries, Kubernetes group mappings, and EKS access policy associations. |
| [`pod-identity/`](./pod-identity/README.md) | Associates the `payments/payments-sa` service account with an IAM role using EKS Pod Identity. |
| [`irsa/`](./irsa/README.md) | Configures the cluster OIDC provider and an IAM role trusted by the `payments/irsa-sa` service account. |
| [`argo-cd/`](./argo-cd/README.md) | Installs Argo CD with Helm and creates the Argo CD application that starts GitOps reconciliation. |
| [`external-secrets-secretsmanager/`](./external-secrets-secretsmanager/README.md) | Optional stack that syncs an AWS Secrets Manager value into a Kubernetes Secret using External Secrets Operator and EKS Pod Identity. |
