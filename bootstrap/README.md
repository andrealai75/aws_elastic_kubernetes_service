# Argo CD GitOps Bootstrap

This Terraform project Bootstraps GitOps on the existing Amazon EKS cluster by installing
Argo CD with Helm and configuring it to reconcile Kubernetes resources from a
Git repository. 

Terraform manages the initial Argo CD installation and
application configuration; Argo CD manages the resources declared in the
configured GitOps repository.

## What it installs

Terraform uses the Helm provider to install two charts in the `argocd`
namespace:

- The `argo-cd` chart (version `10.18.3`) installs Argo CD. The namespace is
  created if needed.
- The `argocd-apps` chart (version `2.0.2`) creates an Argo CD Application
  named `cluster-bootstrap`.

The application uses the `default` Argo CD project and watches the `namespaces`
directory, including its subdirectories, in
[`aws_eks_gitops_config_argocd`](https://github.com/andrealai75/aws_eks_gitops_config_argocd)
on the `main` branch. It deploys to the local EKS cluster and enables
automated sync, pruning, and self-healing. Changes committed to that path are
therefore reconciled by Argo CD.

This stack installs Argo CD and configures the Git source; it does not define
the application or namespace manifests itself. Those Kubernetes resources are
maintained in the GitOps repository.

## Use

From this directory:

```sh
task validate
task plan
task apply
```

The plan and apply tasks initialize Terraform using the S3 state bucket created
by the `terraform_s3_state` stack. For a complete deployment, run `task apply`
from the repository root so the cluster and access configuration are applied
before this stack.

To remove the Terraform-managed Helm releases, run:

```sh
task destroy
```

Destroying this stack removes the Argo CD installation and its Helm-managed
bootstrap configuration. It does not delete the Terraform state bucket.