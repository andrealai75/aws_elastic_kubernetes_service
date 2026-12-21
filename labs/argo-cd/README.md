# Argo CD GitOps Bootstrap

This Terraform project Bootstraps GitOps on the existing Amazon EKS cluster by installing Argo CD with Helm and configuring it to reconcile Kubernetes resources from a Git repository. 

Terraform manages the initial Argo CD installation and application configuration; Argo CD manages the resources declared in the configured GitOps repository.

Argo CD watches the `namespaces` directory, including subdirectories, in the GitOps repository's `main` branch. Automated sync, pruning, and self-healing are enabled. The application and namespace manifests live in this repository, not in Terraform.


## What it installs

Terraform uses the Helm provider to install two charts in the `argocd`
namespace:

- The `argo-cd` chart (version `10.18.3`) installs Argo CD. The namespace is created if needed.
- The `argocd-apps` chart (version `2.0.2`) creates an Argo CD Application named `cluster-bootstrap`.

The application uses the `default` Argo CD project and watches the `kubernetes_code` directory, including its subdirectories, in the current GIT repository on the `main` branch. It deploys to the local EKS cluster and enables
automated sync, pruning, and self-healing. Changes committed to that path are therefore reconciled by Argo CD.

## Kubernetes Code

The Argo CD is configured to watch the `kubernetes_code` in the current folder.

We are creating:
- `argo-cd-example` namespace
- `aws-cli` deployment

## Use

From this directory:

```sh
task validate
task plan
task apply
```

## Testing

You can very easily check it it worked running the following:

```sh
kubectl get pods -n argo-cd-example
```


