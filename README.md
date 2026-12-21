# AWS EKS GitOps Example

This repository demonstrates an end-to-end deployment of Amazon EKS with Terraform. 

Run `task apply` from the repository root to deploy the various components in dependency order.

The `labs` folder contains some examples of the main EKS configurations like: several ways to grant identities access to AWS and Kubernetes, and access secrets stored in AWS Secret Manager, and installs Argo CD with Helm to bootstrap GitOps from a separate configuration repository.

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

## Prerequisites

- An AWS account and AWS CLI credentials with permissions to create the resources managed by the stacks (including S3, VPC, IAM, EKS, and related resources).
- A default AWS CLI region configured.
- Terraform **1.5.0 or later**, the AWS CLI, and [Task](https://taskfile.dev/).
- A shell environment with `curl` available. The Taskfiles use shell commands to read the repository name and determine the caller's public IP.
- A Git checkout with its `origin` remote configured. The repository name is used in resource tags and Terraform remote-state keys.

The EKS public API endpoint is restricted to the public IPv4 address detected by the EKS Taskfile (`curl` to `ifconfig.me`) as a `/32`. If your public IP changes, run the EKS stack's plan and apply tasks again to update the allowlist.

## Deploy and Destroy

To deploy, from the repository root:

```sh
task apply
```

To destroy, from the repository root:

```sh
task destroy
```

To preview an individual stack before applying it, run its task from that stack's directory (example):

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

## Repository layout

| Directory | Responsibility |
| --- | --- |
| [`terraform_s3_state/`](./terraform_s3_state/README.md) | Creates the versioned, encrypted S3 bucket used as the remote backend for the other Terraform stacks. |
| [`network/`](./network/README.md) | Creates the EKS VPC, public and private subnets across two Availability Zones, and internet/NAT routing. |
| [`iam/`](./iam/README.md) | Creates the EKS control-plane and worker-node IAM roles and attaches their required AWS-managed policies. |
| [`eks/`](./eks/README.md) | Creates the EKS control plane, Spot managed node group, and VPC CNI, kube-proxy, CoreDNS, and Pod Identity add-ons. |
| [`labs/`](./labs/README.md) | Contains some configuration EKS examples |
