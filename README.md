# Terraform AWS Bootstrap — Work Accounts

Reusable one-time Terraform bootstrap for establishing a permanent remote
Terraform state foundation in an AWS work account.

This repository is designed to be reusable across different AWS accounts and
regions.

## Scope

This project manages only the Terraform state foundation.

It does not manage application, PoC, networking, compute, Bedrock, or other
workload infrastructure.

The reusable `aws-terraform-starter-work` repository is used after the
permanent state foundation has been created.

## Authentication

AWS authentication is external to Terraform.

Do not store AWS credentials in:

- Terraform source code
- `terraform.tfvars`
- `backend.hcl`
- README files
- Git

For work accounts using temporary AWS session credentials, Terraform and the
AWS CLI receive credentials through the execution environment:

    AWS_ACCESS_KEY_ID
    AWS_SECRET_ACCESS_KEY
    AWS_SESSION_TOKEN

Always verify the active identity before running Terraform:

    aws sts get-caller-identity

Confirm that the returned AWS account ID matches the intended target account.

## Configuration

Create the local Terraform variable file:

    cp terraform.tfvars.example terraform.tfvars

Configure:

    aws_region
    aws_account_id
    state_bucket_prefix

The state bucket name is derived as:

    <state_bucket_prefix>-<aws_account_id>-<aws_region>

Example:

    work-terraform-state-123456789012-eu-west-1

The actual `terraform.tfvars` file is local and must not be committed.

## Initial bootstrap — local state

A new AWS account does not yet have the permanent S3 Terraform state bucket.

Therefore the first bootstrap intentionally runs without an S3 backend.

Do not create `backend.tf` yet.

Run:

    terraform fmt
    terraform init
    terraform validate
    terraform plan

Review the plan carefully.

The bootstrap should create only the permanent Terraform state foundation.

Then:

    terraform apply

## Configure the remote backend

After the S3 state bucket has been created:

    cp backend.tf.example backend.tf
    cp backend.hcl.example backend.hcl

Update `backend.hcl` with:

- the actual state bucket name
- the target AWS account ID
- the target AWS region

The bootstrap state key remains:

    bootstrap/terraform.tfstate

Both `backend.tf` and `backend.hcl` are local files and are intentionally
ignored by Git.

## Migrate bootstrap state to S3

Run:

    terraform init -migrate-state -backend-config=backend.hcl

When Terraform asks whether to copy the existing local state to the new S3
backend, review the destination and answer `yes`.

Verify:

    terraform state list
    terraform plan

The plan should report no changes.

After confirming that S3 is authoritative, the obsolete local state files may
be removed:

    rm -f terraform.tfstate terraform.tfstate.backup

## Permanent state foundation

The bootstrap creates a permanent S3 Terraform state bucket with:

- S3 versioning
- SSE-S3 encryption
- Block Public Access
- Bucket Owner Enforced / ACLs disabled
- Terraform `prevent_destroy`
- `force_destroy = false`

Terraform backends use native S3 state locking with:

    use_lockfile = true

The permanent state foundation is not part of a normal PoC destroy lifecycle.

## Reusing this bootstrap for another AWS account

The committed repository contains no specific work AWS account.

For another AWS account:

1. Create a fresh working copy of this repository.
2. Obtain valid credentials for the new target account.
3. Verify the account with `aws sts get-caller-identity`.
4. Create a new local `terraform.tfvars`.
5. Run the initial bootstrap using local state.
6. Create local `backend.tf` and `backend.hcl`.
7. Migrate the bootstrap state into that account's new S3 state bucket.

Each AWS account/region context should normally have its own permanent
Terraform state foundation.

Do not accidentally reuse another account's Terraform state bucket unless
cross-account state storage is an explicit architecture decision.

## Local files

The following files must remain local and must not be committed:

    terraform.tfvars
    backend.tf
    backend.hcl
    .terraform/
    *.tfstate

The dependency lock file should be committed:

    .terraform.lock.hcl

## Important rule

AWS authentication is external to Terraform.

This repository must never contain access keys, secret access keys, session
tokens, or hardcoded AWS profiles.
