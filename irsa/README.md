# EKS IAM Roles for Service Accounts (IRSA)

This Terraform stack configures IAM Roles for Service Accounts (IRSA) for the
existing EKS cluster named `eks`. It registers the cluster's OIDC issuer with
IAM and creates an IAM role that a specific Kubernetes service account can
assume through AWS STS web identity federation.

## What it configures

- An IAM OIDC identity provider for the cluster's issuer, with
  `sts.amazonaws.com` as its client ID (audience).
- An IAM role named `eks-irsa-read-only`. Its trust policy permits
  `sts:AssumeRoleWithWebIdentity` only when the token audience is
  `sts.amazonaws.com` and the subject is exactly
  `system:serviceaccount:payments:irsa-sa`.
- The AWS-managed `ReadOnlyAccess` policy attached to that role.

`ReadOnlyAccess` grants read-only access across many AWS services; despite the
example role's name, it is not limited to S3. Review the policy's scope for
your use case and replace it with a narrower policy when appropriate.

This stack creates the IAM identity provider and role, but does not create the
Kubernetes namespace, service account, or workload. The service account must
refer to the role ARN, for example:

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: irsa-sa
  namespace: payments
  annotations:
    eks.amazonaws.com/role-arn: arn:aws:iam::<AWS_ACCOUNT_ID>:role/eks-irsa-read-only
```

Replace `<AWS_ACCOUNT_ID>` with the AWS account ID. The namespace and service
account name must match the role's trust policy exactly. Pods using this
service account can obtain AWS credentials through the web identity token when
their AWS SDK or CLI supports the standard credential chain.

## Prerequisites

- The `eks` cluster has been created. This stack reads the cluster's OIDC
  issuer URL from the EKS API.
- AWS CLI credentials are configured with permissions to create and manage IAM
  OIDC providers and roles, and to attach IAM policies.
- Terraform 1.5.0 or later, the AWS CLI, and [Task](https://taskfile.dev/) are
  installed.
- A default AWS CLI region and the repository's `origin` remote are configured.

The root Taskfile applies the EKS stack before this one. The service account
annotation and workload are separate Kubernetes configuration and must be
applied to the cluster; they are not provisioned by this stack.

## Use

From this directory:

```sh
task validate
task plan
task apply
```

For a complete deployment, run `task apply` from the repository root. The
stack's Terraform outputs include the EKS OIDC issuer URL.

To remove the IRSA IAM role and OIDC provider, run:

```sh
task destroy
```

Destroying these resources prevents workloads from using this role through
IRSA. The `eks-pod-identity-agent` add-on is configured separately by the EKS
stack; EKS Pod Identity is a distinct mechanism from IRSA.