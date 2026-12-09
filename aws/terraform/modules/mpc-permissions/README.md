# MPC Permissions Terraform Module (AWS)

Terraform module for setting up MPC (Managed Private Cloud) permissions in customer AWS accounts.

This module is the Terraform equivalent of the [`aws/preset-iam.yaml`](../../../preset-iam.yaml)
CloudFormation template — it creates the same roles, the same managed policies and the same policy
statements. Use whichever one fits your workflow; do not apply both to the same account, since the
resource names collide.

## Overview

This module creates:

1. **`preset-admin`** — a cross-account IAM role Preset assumes to provision and manage your MPC
   infrastructure. Trusted principals are the Preset environment you select (Production or Staging)
   plus the Preset DevOps account, optionally gated on an `sts:ExternalId` condition.
2. **`mpc-account-mgmt`** — an IAM role your own team assumes to manage the MPC account. Trusted by
   the root of the account this module is applied to.
3. **`client-access-management`** — managed policy attached to `mpc-account-mgmt`, granting EKS /
   EC2 / SSM access, with SSM denied from outside Preset's egress IP ranges.
4. **`preset-provision-infra`** — managed policy attached to `preset-admin`, covering VPC
   modification, CloudFormation, Lambda and Secrets Manager.
5. **`preset-provision-workspaces`** — managed policy attached to `preset-admin`, covering the
   services needed to build a workspace: Route 53, ACM, CloudWatch Logs, RDS, ElastiCache, ELB,
   EC2, EKS, Autoscaling, IAM, KMS, S3, Step Functions, WAFv2 and Firehose.

Destructive actions (`Delete*`, `Stop*`, `Start*`, …) are restricted to resources tagged
`Owner = Preset-io`, so Preset can only tear down what Preset created.

## Prerequisites

1. **Terraform** >= 1.6.3
2. **AWS credentials** for the target account with permission to create IAM roles and policies
   (e.g. `IAMFullAccess`, or an administrator role)
3. **The external ID** provided by your Preset contact

IAM is a global service, so the provider region does not affect what is created — pick any region
you can reach (the example defaults to `us-east-1`).

## Usage

### Basic Example

```hcl
module "preset_mpc_permissions" {
  source = "github.com/preset-io/mpc-init//aws/terraform/modules/mpc-permissions?ref=master"

  sts_external_id = "<PROVIDED BY Preset>"
}
```

### Targeting the Preset staging environment

```hcl
module "preset_mpc_permissions" {
  source = "github.com/preset-io/mpc-init//aws/terraform/modules/mpc-permissions?ref=master"

  sts_external_id = "<PROVIDED BY Preset>"
  preset_env      = "Staging"
}
```

### Without an external ID

Omitting the external ID drops the `sts:ExternalId` condition from the trust policy, matching the
behaviour of the CloudFormation template when `StsExternalId` is left blank. Preset recommends
always setting one.

```hcl
module "preset_mpc_permissions" {
  source = "github.com/preset-io/mpc-init//aws/terraform/modules/mpc-permissions?ref=master"

  sts_external_id = ""
}
```

After `terraform apply`, provide the `preset_admin_role_arn` output to your Preset contact.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| sts_external_id | External ID (provided by Preset) used in the role assumption policy. Empty string omits the condition. | string | - | yes |
| preset_env | Preset environment allowed to assume the admin role: `Production` or `Staging` | string | "Production" | no |
| preset_admin_role_name | Name of the cross-account role Preset assumes | string | "preset-admin" | no |
| client_access_role_name | Name of the role the customer assumes | string | "mpc-account-mgmt" | no |
| client_access_policy_name | Name of the client access managed policy | string | "client-access-management" | no |
| infra_policy_name | Name of the infrastructure provisioning managed policy | string | "preset-provision-infra" | no |
| provisioner_policy_name | Name of the workspace provisioning managed policy | string | "preset-provision-workspaces" | no |
| ssm_allowed_source_ips | Source IP CIDRs allowed to use SSM through the client access role | list(string) | Preset egress IPs | no |
| tags | Additional tags for the IAM resources created by this module | map(string) | {} | no |

## Outputs

| Name | Description |
|------|-------------|
| account_id | The AWS account ID where the IAM resources were created |
| preset_admin_role_arn | ARN of the role Preset assumes — **provide this to Preset** |
| preset_admin_role_name | Name of the role Preset assumes |
| client_access_role_arn | ARN of the role the customer assumes |
| client_access_role_name | Name of the role the customer assumes |
| client_access_policy_arn | ARN of the client access managed policy |
| infra_policy_arn | ARN of the infrastructure provisioning managed policy |
| provisioner_policy_arn | ARN of the workspace provisioning managed policy |
| preset_account_ids | Preset account principals trusted by the admin role |

## Preset AWS accounts

| Environment | Account ID |
|-------------|------------|
| Production | 125098402723 |
| Staging | 151737340033 |
| DevOps | 915571001068 |

DevOps is always trusted; Production or Staging is selected with `preset_env`.

## Migration from CloudFormation

The module creates resources with the **same names** as the CloudFormation stack, so it cannot be
applied alongside an existing `preset-iam.yaml` stack. To move an existing stack to Terraform,
import the resources instead of recreating them:

```bash
terraform import 'module.preset_mpc_permissions.aws_iam_role.workspace_provisioner' preset-admin
terraform import 'module.preset_mpc_permissions.aws_iam_role.client_access' mpc-account-mgmt
terraform import 'module.preset_mpc_permissions.aws_iam_policy.client_access' arn:aws:iam::<ACCOUNT_ID>:policy/client-access-management
terraform import 'module.preset_mpc_permissions.aws_iam_policy.infra' arn:aws:iam::<ACCOUNT_ID>:policy/preset-provision-infra
terraform import 'module.preset_mpc_permissions.aws_iam_policy.provisioner' arn:aws:iam::<ACCOUNT_ID>:policy/preset-provision-workspaces
terraform import 'module.preset_mpc_permissions.aws_iam_role_policy_attachment.client_access' mpc-account-mgmt/arn:aws:iam::<ACCOUNT_ID>:policy/client-access-management
terraform import 'module.preset_mpc_permissions.aws_iam_role_policy_attachment.infra' preset-admin/arn:aws:iam::<ACCOUNT_ID>:policy/preset-provision-infra
terraform import 'module.preset_mpc_permissions.aws_iam_role_policy_attachment.provisioner' preset-admin/arn:aws:iam::<ACCOUNT_ID>:policy/preset-provision-workspaces
```

Then delete the CloudFormation stack with a `Retain` deletion policy on the IAM resources, or
delete the stack only after confirming `terraform plan` is clean.

## Notes

- Policy statement order and action order inside a statement are normalised by the AWS provider, so
  the rendered JSON is not byte-identical to the CloudFormation template — the set of statements,
  actions, resources and conditions is.
- `preset-provision-workspaces` renders to roughly 5.1 KB, against the AWS managed policy limit of
  6144 characters. Adding a large number of extra actions will require splitting the policy.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.6.3 |
| aws | >= 5.0 |

## Providers

| Name | Version |
|------|---------|
| aws | >= 5.0 |
