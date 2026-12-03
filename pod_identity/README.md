# EKS Pod Identity

This Terraform project demonstrates Amazon EKS Pod Identity by associating a Kubernetes service account with an IAM role. 

A pod using that service account can obtain AWS credentials without putting static credentials in the application.

## What it configures

- Install the EKS addon `eks-pod-identity-agent`
- An IAM role named `eks-pod_identity`.
- A trust policy for the EKS Pod Identity service principal `pods.eks.amazonaws.com`, allowing `sts:AssumeRole` and `sts:TagSession`.  The trust is restricted to this AWS account and the ARN of the `eks` cluster.
- An EKS Pod Identity association for cluster `eks`, namespace `pod-identity-example`, and service account `pod-identity-sa`, mapped to the IAM role.
- The AWS-managed `AmazonS3ReadOnlyAccess` policy attached to the role. The policy is not scoped to a particular S3 bucket.
- Create a kubernetes namespace `pod-identity-example` and a deployment using the above Service Account `pod-identity-test`. This is an instance of amazon/aws-cli that enable testing the Amazon access.

All the above gives a full end-to-end Pod Identity setup including a testing Pod.

## Validating Access

To test if the Pod can access AWS resources you can use the following:

```SHELL
aws eks update-kubeconfig --name eks
kubectl exec -it deploy/pod-identity-test -n pod-identity-example -- aws sts get-caller-identity
kubectl exec -it deploy/pod-identity-test -n pod-identity-example -- aws s3 ls
```

## Use

From this directory:

```sh
task validate
task plan
task apply
```

For a complete deployment, run `task apply` from the repository root. Once the association and Kubernetes resources are present, run the workload with service account `pod-identity-sa` in the `pod-identity-example` namespace to use the role.
