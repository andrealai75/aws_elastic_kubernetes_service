# EKS Network

This Terraform stack creates the VPC networking used by the EKS cluster named
`eks`. It provisions public and private subnets across two Availability Zones,
with internet-gateway and NAT-gateway routes.

## What it creates

- A VPC with CIDR `10.0.0.0/16`, DNS support, and DNS hostnames enabled.
- Two public and two private subnets, one of each in each of the first two
  available Availability Zones in the configured AWS region. Each subnet is a
  `/18`:
  - Public: `10.0.0.0/18` and `10.0.64.0/18`
  - Private: `10.0.128.0/18` and `10.0.192.0/18`
- An internet gateway and a public route table that routes internet-bound
  traffic (`0.0.0.0/0`) through it. Public subnets assign public IPv4 addresses
  to launched instances.
- One Elastic IP and one NAT gateway in the first public subnet. Both private
  subnets use a shared route table that sends internet-bound traffic through
  this NAT gateway; private subnets do not automatically assign public IPs.

The subnet tags identify the public and private subnets to EKS and Kubernetes
load balancer integrations. This stack uses one NAT gateway for both private
subnets, which is less expensive than deploying one per Availability Zone but
creates a single point of failure and can result in cross-AZ traffic charges.

## Prerequisites

- AWS CLI credentials are configured with permissions to create and manage
  VPCs, subnets, route tables, internet and NAT gateways, and Elastic IPs.
- A default AWS CLI region with at least two available Availability Zones.
- Terraform 1.5.0 or later, the AWS CLI, [Task](https://taskfile.dev/), and
  `curl` are installed.
- A Git checkout with its `origin` remote configured. The Taskfile derives the
  Terraform project and remote-state key from the repository and stack names.

The root Taskfile applies the Terraform state bucket before this network stack,
and applies the IAM and EKS stacks afterward.

## Use

From this directory:

```sh
task validate
task plan
task apply
```

For a complete deployment, run `task apply` from the repository root so the
state bucket is available before Terraform initializes this stack.

To destroy the network resources, run:

```sh
task destroy
```

Review the destroy plan before confirming. The VPC and its gateways, subnets,
routes, and Elastic IP are required by the EKS stack, so destroy dependent
stacks before destroying this one.