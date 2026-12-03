# EKS IAM Roles

This Terraform project creates the IAM roles required to run the `eks` Amazon EKS cluster. It uses separate roles for the EKS control plane and EC2 worker nodes and attaches the AWS-managed policies required for their operations.

## What it creates

- An `eks-control-plane` IAM role trusted by the `eks.amazonaws.com` service. The role has the AWS-managed `AmazonEKSClusterPolicy` attached.
- An `eks-node` IAM role trusted by the `ec2.amazonaws.com` service. The role has these AWS-managed policies attached:
  - `AmazonEKSWorkerNodePolicy`
  - `AmazonEKS_CNI_Policy`
  - `AmazonEC2ContainerRegistryPullOnly`

## Use

From this directory:

```sh
task validate
task plan
task apply
```
