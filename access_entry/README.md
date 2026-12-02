# EKS Access Entries

This Terraform stack demonstrates Amazon EKS Access Entries and Associations for IAM roles. 

## What it configures

Terraform creates four IAM roles and registers each role as a `STANDARD` EKS
access entry:

| IAM role | Kubernetes group | Associated EKS access policy |
| --- | --- | --- |
| `eks-PaymentsDeveloper` | `payments-team` | None |
| `eks-SecurityAuditor` | None | `AmazonEKSViewPolicy` |
| `eks-GitHubActionsDeploy` | None | `AmazonEKSAdminPolicy` |
| `eks-FullAdministrator` | None | `AmazonEKSClusterAdminPolicy` |

The `PaymentsDeveloper` role is the Kubernetes RBAC example: the access entry
maps the IAM role to the `payments-team` Kubernetes group, but this stack does
not grant that group Kubernetes permissions. Grant permissions separately in
Kubernetes using a `RoleBinding` or `ClusterRoleBinding` that refers to
`payments-team` and an appropriate `Role` or `ClusterRole`. In this repository,
the binding is managed through the GitOps configuration repository.

The other three roles are associated with EKS access policies at cluster scope.
These AWS-managed EKS policies provide Kubernetes permissions independently of
Kubernetes RBAC bindings. All four IAM roles are also attached to the AWS
managed `ReadOnlyAccess` IAM policy; that controls access to AWS APIs, not
Kubernetes permissions.

## Use

From this directory:

```sh
task validate
task plan
task apply
```

`task plan` and `task apply` initialize Terraform using the S3 state bucket
created by the `terraform_s3_state` stack. The EKS cluster must already exist.
To remove these access entries, associations, and IAM roles, run:

```sh
task destroy
```

After applying, Terraform outputs a kubeconfig command for each role. For
example, configure the AWS CLI profile for `PaymentsDeveloper`, then run:

```sh
aws eks update-kubeconfig --name eks --profile PaymentsDeveloper --alias PaymentsDeveloper --user-alias PaymentsDeveloper
```

The profile must be configured to assume the corresponding IAM role. Once
connected, the `PaymentsDeveloper` identity can use only the Kubernetes
permissions granted to `payments-team` by Kubernetes RBAC.
