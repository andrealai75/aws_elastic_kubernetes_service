# External Secrets with AWS Secrets Manager

This project connects External Secrets Operator (ESO) in an existing Amazon EKS cluster to AWS Secrets Manager. 

Run `task apply` from this directory to deploy the integration; no manual Terraform targeting or Kubernetes manifest changes
are required.

This project manages the Secrets Manager integration only. It expects the EKS cluster named `eks` and the Terraform S3 state bucket to exist already. Deploy the repository's foundational stacks first if they have not been created. From the repository root, run `task apply` to create those stacks; then run the project's `task apply` from this directory.

## Prerequisites

- AWS CLI credentials for the target account, with permissions to manage the resources in this project and access the EKS cluster.
- A default AWS CLI region (`aws configure get region`).
- The existing `eks` cluster and Terraform state bucket.
- Task, Terraform, `kubectl`, and `curl` installed and available on `PATH`.
- Network access to the EKS API and to AWS services.

The Taskfile detects the current public IPv4 address with `curl ifconfig.me`. It uses that address as the demo secret value and as the public access CIDR Terraform variable.

## Deploy

From this directory, run:

```sh
task apply
```

The task initializes Terraform's S3 backend, bootstraps the External Secrets Helm release so its Kubernetes CRDs are installed, then plans and applies the remaining resources. It provisions:

- The `external-secrets-sm` Kubernetes namespace and service account.
- An EKS Pod Identity role, policy, and association restricted to reading this project's Secrets Manager secret.
- The External Secrets Operator Helm release.
- A `ClusterSecretStore` and an `ExternalSecret`.
- An AWS Secrets Manager secret and its demo value.

ESO reads the AWS value and creates a Kubernetes Secret named`testing-secret` in namespace `external-secrets-sm`, with a `password` key.

> **Demo value:** The Taskfile sets the secret value to the detected public IP. This is only a demonstration value, not a production password. Do not use this setup to distribute real credentials without adapting secret-value handling and access controls.

## Read the synchronized Kubernetes Secret

After deployment, run this from a shell with AWS CLI, `kubectl`, and `base64` available. It updates the current kubeconfig context, then prints the decoded `password` value:

```sh
aws eks update-kubeconfig --name eks &&
kubectl get secret testing-secret -n external-secrets-sm -o jsonpath='{.data.password}' | base64 --decode
```

ESO refreshes the Kubernetes Secret according to the `ExternalSecret` refresh interval.

## Destroy

To remove this project's resources, run:

```sh
task destroy
```

The AWS Secrets Manager secret is configured with a zero-day recovery window, so destroying this project permanently deletes that secret.
