# MPC Permissions Setup Example (AWS)

This example demonstrates how to use the AWS MPC permissions module to set up Preset MPC access in
your AWS account.

## Prerequisites

1. **Terraform Installed:**
   - Version >= 1.6.3

2. **AWS Authentication:**

   Credentials for the account you want Preset to manage, with permission to create IAM roles and
   policies:

   ```bash
   export AWS_PROFILE=your-profile
   aws sts get-caller-identity
   ```

   Confirm the account ID in the output is the account you intend to configure.

3. **External ID from Preset:**

   Your Preset contact provides the shared external ID used in the role trust policy.

> **Note:** IAM is a global service, so the provider region does not change what gets created. The
> example defaults to `us-east-1`.

> **Warning:** Do not run this against an account that already has the `preset-iam.yaml`
> CloudFormation stack applied — the role and policy names are the same and the apply will fail on
> `EntityAlreadyExists`. See the [migration notes](../modules/mpc-permissions/README.md#migration-from-cloudformation)
> to move an existing stack to Terraform.

## Usage

### 1. Copy the Example Configuration

```bash
cp terraform.tfvars.example terraform.tfvars
```

### 2. Edit terraform.tfvars

Set the external ID provided by Preset:

```hcl
sts_external_id = "external-id-provided-by-preset"
```

### 3. Initialize Terraform

```bash
terraform init
```

### 4. Review the Plan

```bash
terraform plan
```

This will show you what resources will be created:
- `preset-admin` IAM role (cross-account role Preset assumes)
- `mpc-account-mgmt` IAM role (role your team assumes)
- `client-access-management` managed policy, attached to `mpc-account-mgmt`
- `preset-provision-infra` managed policy, attached to `preset-admin`
- `preset-provision-workspaces` managed policy, attached to `preset-admin`

### 5. Apply the Configuration

```bash
terraform apply
```

Review the planned changes and type `yes` to proceed.

### 6. Save the Output

```
Outputs:

account_id             = "123456789012"
client_access_role_arn = "arn:aws:iam::123456789012:role/mpc-account-mgmt"
preset_admin_role_arn  = "arn:aws:iam::123456789012:role/preset-admin"
```

**Important:** Provide the `preset_admin_role_arn` to your Preset contact.

## Troubleshooting

### EntityAlreadyExists

A role or policy with that name already exists — usually from the `preset-iam.yaml` CloudFormation
stack or a previous manual setup. Either import the existing resources (see the module README) or
override the names with the `*_role_name` / `*_policy_name` variables.

### AccessDenied creating IAM resources

Your credentials need IAM write access (`iam:CreateRole`, `iam:CreatePolicy`,
`iam:AttachRolePolicy`, `iam:TagRole`, `iam:TagPolicy`). If your organization uses a permissions
boundary or an SCP restricting IAM, it must allow creating these roles.

### LimitExceeded on policy size

AWS caps managed policy documents at 6144 characters. If you add actions through a fork of the
module, split the policy rather than extending `preset-provision-workspaces`.

## CloudFormation Alternative

If you prefer not to use Terraform, the equivalent CloudFormation template and console walkthrough
are documented in [../../README.md](../../README.md).

## Support

For issues or questions:
1. Review the module documentation at `../modules/mpc-permissions/README.md`
2. Check CloudTrail for the failing API call
3. Contact your Preset support representative
