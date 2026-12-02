# Amazon EKS Cluster

This Terraform stack creates the `eks` Amazon EKS cluster, a managed Spot node
group, and the cluster's AWS-managed add-ons. It uses the VPC and IAM roles
created by the `network` and `iam` stacks.

## What it creates

- An EKS control plane running Kubernetes version `1.37`, using the
  `eks-control-plane` IAM role.
- EKS API authentication in `API` mode. The cluster creator receives
  administrator permissions during cluster bootstrap.
- Both private and public API endpoints. Public access is restricted to the
  IPv4 address detected by the Taskfile at deploy time (`curl ifconfig.me`),
  expressed as a `/32`. The private endpoint is also enabled for clients with
  network access to the VPC.
- A managed node group named `eks-default` in the private subnets, using the
  `eks-node` IAM role and Spot capacity. It uses `t3.small`, `t3a.small`,
  `t3.medium`, and `t3a.medium` instance types, with a minimum and desired size
  of two nodes and a maximum of three.
- The AWS-managed `vpc-cni`, `kube-proxy`, `coredns`, and
  `eks-pod-identity-agent` add-ons. The CNI and kube-proxy are configured
  before the node group; CoreDNS and the Pod Identity agent are configured
  after the node group is available.

After creation, Terraform ignores changes to the node group's desired-size
field. This stack does not install a cluster autoscaler.

## Use

From this directory:

```sh
task validate
task plan
task apply
```

For a complete deployment, run `task apply` from the repository root. Its
Taskfile creates the Terraform state bucket, network, and IAM roles before
applying this EKS stack, then configures cluster access and other dependent
stacks.

After applying, configure kubectl using the command exposed by Terraform:

```sh
aws eks update-kubeconfig --name eks
kubectl get nodes
```

The command uses the active AWS CLI credentials. The caller must be authorized
to access the cluster; the cluster creator receives administrator permissions
at bootstrap, while other identities need EKS access entries and appropriate
Kubernetes or EKS access-policy permissions.

To destroy the cluster stack, run:

```sh
task destroy
```

Review the Terraform destroy plan before confirming, since this removes the
cluster, node group, and managed add-ons.