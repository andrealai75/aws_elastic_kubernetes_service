# EKS IAM Roles for Service Accounts (IRSA)

This Terraform project configures IAM Roles for Service Accounts (IRSA) for the existing EKS cluster named `eks`. 

It registers the cluster's OIDC issuer with IAM and creates an IAM role that a specific Kubernetes service account can assume through AWS STS web identity federation.

Using the kubernetes Terraform provider we are creating the Namespace, Service Account and a dummy application to exercise the full end-to-end IRSA flow.

## What it configures

- An IAM OIDC identity provider for the cluster's issuer, with
  `sts.amazonaws.com` as its client ID (audience).
- An IAM role named `eks-irsa-read-only`. Its trust policy permits
  `sts:AssumeRoleWithWebIdentity` only when the token audience is
  `sts.amazonaws.com` and the subject is exactly
  `system:serviceaccount:payments:irsa-sa`.
- The AWS-managed `ReadOnlyAccess` policy attached to that role.
- Creates namespace `irsa-example`
- Creates a Service Account `irsa-service-account` with IRSA annotation
- Lunch a deployment `irsa-test` with AWS-CLI image to test the permission.

## Validation

To test if the POD can access AWS resources you can use the following:

```SHELL
aws eks update-kubeconfig --name eks
kubectl exec -it -n irsa-example deploy/irsa-test -- aws sts get-caller-identity
kubectl exec -it -n irsa-example deploy/irsa-test -- aws s3 ls
```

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
