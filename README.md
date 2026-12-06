# AWS EKS GitOps Example

This repository demonstrates an end-to-end deployment of Amazon EKS with Terraform. It provisions the supporting AWS infrastructure, configures several ways to grant identities access to AWS and Kubernetes, and installs Argo CD with Helm to bootstrap GitOps from a separate configuration repository.

Run `task apply` from the repository root to deploy the various components in dependency order.

## IaC Capabilities

The main capabilities demonstrated in this repository are:

- **Single-command, GitOps-based orchestration:** `task apply` provides unattended end-to-end provisioning across AWS infrastructure, Amazon EKS, and pure Kubernetes resources.
- **Micro-infrastructure repositories:** Narrowly scoped Terraform implementations that reduce outage blast radius, limit risk, simplify onboarding and auditing, and improve clarity.
- **Sensitive infrastructure parameters:** Secure handling of sensitive, ephemeral, and write-only secrets using Terraform features such as `sensitive`, `ephemeral`, and `secret_string_wo_version`.
- **Flexible, reusable infrastructure:** Iterations and complex variable structures that support maintainable, extensible solutions.

## What gets deployed

The root [Taskfile.yml](Taskfile.yml) applies these stacks in order:

1. **`terraform_s3_state`** creates the S3 bucket used as the remote Terraform backend by the other stacks.
2. **`network`** creates the VPC, public and private subnets, internet gateway, and NAT gateway.
3. **`iam`** creates the EKS control-plane and worker-node IAM roles.
4. **`eks`** creates the EKS cluster, Spot managed node group, and AWS-managed add-ons.
5. **`access-entry`** registers IAM roles with EKS access entries and associates them with Kubernetes groups or EKS access policies.
6. **`pod-identity`** creates an EKS Pod Identity association for a workload service account.
7. **`irsa`** configures an IAM OIDC provider and an IAM role for a Kubernetes service account.
8. **`argo-cd`** installs Argo CD and configures its GitOps application.

Argo CD watches the `namespaces` directory, including subdirectories, in the GitOps repository's `main` branch. Automated sync, pruning, and self-healing are enabled. The application and namespace manifests live in this repository, not in Terraform.

## Optional: External Secrets with AWS Secrets Manager

The `external-secrets-secretsmanager` project is a separate, optional Terraform stack. It is not included in the repository-root `task apply`. First deploy the root stacks so the `eks` cluster and Terraform state bucket exist, then run this from the repository root:

```sh
cd external-secrets-secretsmanager
task apply
```

This provisions External Secrets Operator, EKS Pod Identity access to the project's AWS Secrets Manager secret, a `ClusterSecretStore`, and an `ExternalSecret`. ESO then creates the Kubernetes Secret `testing-secret` in
the `external-secrets-sm` namespace. The Taskfile uses the detected public IP as a demo secret value; this is not intended for production credentials.

After deployment, configure `kubectl` and print the decoded secret value with:

```sh
aws eks update-kubeconfig --name eks &&
kubectl get secret testing-secret -n external-secrets-sm \
  -o jsonpath='{.data.password}' | base64 --decode
```

This prints the secret in plaintext. Keep the output private. See the
[project README](./external-secrets-secretsmanager/README.md) for details.

## Access examples

The repository demonstrates three distinct access patterns:

- **EKS access entries and Kubernetes RBAC:** the `PaymentsDeveloper` role is mapped to the Kubernetes group `payments-team`. The group receives Kubernetes permissions through a `RoleBinding` managed by Terraform. Other example roles are associated with AWS-managed EKS access policies. The role's AWS IAM permissions are separate from its Kubernetes permissions.
- **EKS Pod Identity:** the `pod-identity-example` namespace service account `pod-identity-sa` is associated with an IAM role that has the AWS-managed `AmazonS3ReadOnlyAccess` policy.
- **IRSA:** the `irsa-example` namespace service account `irsa-service-account` can assume an IAM role through the cluster's OIDC provider. The example role has the AWS-managed `ReadOnlyAccess` policy.

The Pod Identity and IRSA stacks configure AWS-side roles and associations; Kubernetes service accounts and workloads are still defined in Terraform.

## Prerequisites

- An AWS account and AWS CLI credentials with permissions to create the resources managed by the stacks (including S3, VPC, IAM, EKS, and related resources).
- A default AWS CLI region configured.
- Terraform **1.5.0 or later**, the AWS CLI, and [Task](https://taskfile.dev/).
- A shell environment with `curl` available. The Taskfiles use shell commands to read the repository name and determine the caller's public IP.
- A Git checkout with its `origin` remote configured. The repository name is used in resource tags and Terraform remote-state keys.

The EKS public API endpoint is restricted to the public IPv4 address detected by the EKS Taskfile (`curl` to `ifconfig.me`) as a `/32`. If your public IP changes, run the EKS stack's plan and apply tasks again to update the allowlist.

## Deploy and validate

From the repository root:

```sh
task apply
```

To preview an individual stack before applying it, run its task from that
stack's directory:

```sh
cd eks
task plan
```

Each stack has a `validate` task that runs `terraform fmt -check -recursive -diff`.

## Connect to the cluster

After deployment, configure `kubectl` using the command exposed by the EKS:

```sh
aws eks update-kubeconfig --name eks
kubectl get nodes
```

The access-entry also outputs kubeconfig commands for its example IAM roles. Configure the relevant AWS CLI profile to assume the role before using its command.

## Destroy

From the repository root:

```sh
task destroy
```

If the optional Secrets Manager stack has been deployed, destroy it first so
its Kubernetes resources can be removed while the EKS cluster is still
available:

```sh
cd external-secrets-secretsmanager
task destroy
cd ..
task destroy
```

The root task destroys the Argo CD, IRSA, Pod Identity, access-entry, EKS,
IAM, and network stacks in reverse dependency order. It intentionally leaves
the Terraform state bucket in place so remote state remains available. The
state bucket stack has a separate destroy task; destroying it can delete the
bucket and all stored state objects and versions.

## Repository layout

| Directory | Responsibility |
| --- | --- |
| [`terraform_s3_state/`](./terraform_s3_state/README.md) | Creates the versioned, encrypted S3 bucket used as the remote backend for the other Terraform stacks. |
| [`network/`](./network/README.md) | Creates the EKS VPC, public and private subnets across two Availability Zones, and internet/NAT routing. |
| [`iam/`](./iam/README.md) | Creates the EKS control-plane and worker-node IAM roles and attaches their required AWS-managed policies. |
| [`eks/`](./eks/README.md) | Creates the EKS control plane, Spot managed node group, and VPC CNI, kube-proxy, CoreDNS, and Pod Identity add-ons. |
| [`access-entry/`](./access-entry/README.md) | Creates IAM roles, EKS access entries, Kubernetes group mappings, and EKS access policy associations. |
| [`pod-identity/`](./pod-identity/README.md) | Associates the `payments/payments-sa` service account with an IAM role using EKS Pod Identity. |
| [`irsa/`](./irsa/README.md) | Configures the cluster OIDC provider and an IAM role trusted by the `payments/irsa-sa` service account. |
| [`argo-cd/`](./argo-cd/README.md) | Installs Argo CD with Helm and creates the Argo CD application that starts GitOps reconciliation. |
| [`external-secrets-secretsmanager/`](./external-secrets-secretsmanager/README.md) | Optional stack that syncs an AWS Secrets Manager value into a Kubernetes Secret using External Secrets Operator and EKS Pod Identity. |
