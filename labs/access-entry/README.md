# EKS Access Entries

This Terraform project demonstrates Amazon EKS Access Entries,Associations for IAM roles and RBAC access. 


## What it configures

Terraform creates four IAM roles and registers each role as a `STANDARD` EKS access entry:

| IAM role | Kubernetes group | Associated EKS access policy |
| --- | --- | --- |
| `eks-PaymentsDeveloper` | `payments-team` | None |
| `eks-SecurityAuditor` | None | `AmazonEKSViewPolicy` |
| `eks-GitHubActionsDeploy` | None | `AmazonEKSAdminPolicy` |
| `eks-FullAdministrator` | None | `AmazonEKSClusterAdminPolicy` |

The `PaymentsDeveloper` role is the Kubernetes RBAC example: the access entry maps the IAM role to the `payments-team` Kubernetes group, but the project does not grant that group Kubernetes permissions. Grant permissions separately in Kubernetes using a `RoleBinding` or `ClusterRoleBinding` that refers to `payments-team` and an appropriate `Role` or `ClusterRole`.

The other three roles are associated with EKS access policies at cluster scope. These AWS-managed EKS policies provide Kubernetes permissions independently of Kubernetes RBAC bindings. 

All four IAM roles are also attached to the AWS managed `ReadOnlyAccess` IAM policy; that controls access to AWS APIs, not Kubernetes permissions.

The project creates also the `access-entry-rbac-payment` namespace and `RoleBinding` giving `ClusterRole` access to the members of group `payments-team`.

## Use

The EKS cluster must already exist.

From this directory:

```sh
task validate
task plan
task apply
```

## Testing RoleBinding Access

After applying, Terraform outputs a kubeconfig command for each role. For example, configure the AWS CLI profile for `PaymentsDeveloper`, example add the following to ~/.aws/config:

```sh
[profile PaymentsDeveloper]
role_arn = arn:aws:iam::111222333444555:role/eks-PaymentsDeveloper
source_profile = default
region = eu-west-2
```

Then execute:

```sh
aws eks update-kubeconfig --name eks --profile PaymentsDeveloper --alias PaymentsDeveloper --user-alias PaymentsDeveloper
kubectl get pod -n access-entry-rbac-payment
```

The process above confirms that am IAM user that assumes the `eks-PaymentsDeveloper` IAM Role can access the `access-entry-rbac-payment` namespace using the kubernetes using the `RoleBinding` granted using the EKS `kubernetes_groups`.

## Testing Access Entry Association Access

If you want to test the access granted by the EKS Access Entry Association then create an AWS local profile like the following:

```sh
[profile FullAdministrator]
role_arn = arn:aws:iam::111222333444555:role/eks-FullAdministrator
source_profile = default
region = eu-west-2
```

Then execute:

```sh
aws eks update-kubeconfig --name eks --profile FullAdministrator --alias FullAdministrator --user-alias FullAdministrator
kubectl get pods -A
```

The process above confirms that am IAM user that assumes the `eks-FullAdministrator` IAM Role has EKS `AmazonEKSClusterAdminPolicy` granted by the EKS Access Association.
