# EKS Pod Identity

This Terraform stack demonstrates Amazon EKS Pod Identity by associating a
Kubernetes service account with an IAM role. A pod using that service account
can obtain AWS credentials without putting static credentials in the
application.

## What it configures

- An IAM role named `eks-payment-pod-identity`.
- A trust policy for the EKS Pod Identity service principal
  `pods.eks.amazonaws.com`, allowing `sts:AssumeRole` and `sts:TagSession`.
  The trust is restricted to this AWS account and the ARN of the `eks` cluster.
- An EKS Pod Identity association for cluster `eks`, namespace `payments`, and
  service account `payments-sa`, mapped to the IAM role.
- The AWS-managed `AmazonS3ReadOnlyAccess` policy attached to the role. The
  policy is not scoped to a particular S3 bucket by this Terraform stack.

The EKS cluster must have the `eks-pod-identity-agent` add-on installed. The
`eks` stack in this repository installs that add-on. This stack creates the
IAM role and association, but does not create the Kubernetes namespace, service
account, or workload; those must be deployed separately with the matching
namespace and service account name.

Pod Identity is separate from IRSA: this association does not use an IAM OIDC
provider or a role annotation on the service account.

## Prerequisites

- The `eks` cluster and its `eks-pod-identity-agent` add-on are available.
- AWS CLI credentials are configured with permissions to manage EKS Pod
  Identity associations and IAM roles and policy attachments.
- Terraform 1.5.0 or later, the AWS CLI, and [Task](https://taskfile.dev/) are
  installed.
- A default AWS CLI region and the repository's `origin` remote are configured.

The root Taskfile applies the EKS stack before this stack.

## Use

From this directory:

```sh
task validate
task plan
task apply
```

For a complete deployment, run `task apply` from the repository root. Once the
association and Kubernetes resources are present, run the workload with
service account `payments-sa` in the `payments` namespace to use the role.

To remove the association and role, run:

```sh
task destroy
```

Destroying these resources removes the Pod Identity association and the role
permissions granted through it.