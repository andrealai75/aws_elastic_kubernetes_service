# Terraform S3 State Bucket

This stack creates the S3 bucket used as the remote Terraform backend for the
other infrastructure stacks in this repository. The bucket name is derived
from the active AWS account ID and configured region:
`<AWS_ACCOUNT_ID>-<AWS_REGION>-terraform-state`.

## Bucket protections

The bucket is configured with:

- S3 versioning enabled, so previous object versions are retained during
  normal state updates.
- Default server-side encryption using AES-256 (SSE-S3).
- All four S3 Block Public Access settings enabled.
- A bucket policy that denies S3 requests made without TLS.

The bucket has `force_destroy` enabled. Destroying this stack can permanently
delete the bucket and all objects in it, including remote Terraform state
files and their versions. The root `task destroy` intentionally leaves this
stack in place. Do not destroy it unless you intend to remove the backend and
all state stored there.

## Terraform state for this stack

This stack creates the remote bucket, so it does not configure an S3 backend
for itself and uses Terraform's default local state. Keep its local state and
backups secure and backed up; Terraform state can contain sensitive values.
The other stacks use this bucket as their backend, with separate state keys
derived from the repository and stack names.

## Prerequisites

- AWS CLI credentials are configured with permissions to create and manage
  the S3 bucket, its versioning, encryption, public access block, and policy.
- A default AWS CLI region is configured.
- Terraform 1.5.0 or later, the AWS CLI, and [Task](https://taskfile.dev/) are
  installed.

## Use

From this directory:

```sh
task validate
task plan
task apply
```

Run this stack before the others so their S3 backend can be initialized. The
root Taskfile applies it first. To review a bucket deletion, run:

```sh
task destroy
```

The destroy task displays a plan and then applies the destroy. Since
`force_destroy` is enabled, inspect the plan carefully and preserve any state
you still need before proceeding.