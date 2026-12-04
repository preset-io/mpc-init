# MPC Cloud init for AWS

This directory contains everything needed to provision the IAM role and permissions required for
Preset to securely access your AWS account and provision MPC resources.

Two equivalent options are available — pick the one that fits your workflow. **Do not apply both to
the same account**: they create the same role and policy names and will collide.

| Option | Use when |
|--------|----------|
| [Terraform module](terraform/modules/mpc-permissions) | You manage infrastructure as code |
| [CloudFormation template](preset-iam.yaml) | You prefer a one-off setup through the AWS console |

## Option 1: Terraform Module (Recommended)

Infrastructure as code, with drift detection, version control and CI/CD integration.

```hcl
module "preset_mpc_permissions" {
  source = "github.com/preset-io/mpc-init//aws/terraform/modules/mpc-permissions?ref=master"

  sts_external_id = "<PROVIDED BY Preset>"
}
```

**See the complete documentation:** [terraform/modules/mpc-permissions/README.md](terraform/modules/mpc-permissions/README.md)

A runnable example lives in [terraform/example](terraform/example), including a step-by-step
walkthrough.

## Option 2: CloudFormation Template

To get started with integrating your AWS account,
please follow the bootstrap process outlined below.
This will provision the necessary IAM role and permissions required for our platform to
securely access your environment and provision all the necessary resources.

Instructions:
- Access the CloudFormation Console
    - Log in to your AWS Management Console.
    - Navigate to the **CloudFormation** service.
    - Choose the appropriate AWS region where your MPC is located (us-east-1)
- Select the "Create Stack" -> with new resources
- On "Prerequisite – Prepare template"
    - Select "Choose an existing template"
- On "Specify template"
    - Select "Upload a template file"
- Upload the attached file "preset-iam.yaml"
- Click "Next"
- Stack parameters:
    - Stack name, you can choose any name you policy dictates
    - PresetEnv: production
    - StsExternalId: Use the shared External_id
- **Configure Stack options**
    - Keep all existing options
    - Check `I acknowledge that AWS CloudFormation might create IAM resources with customised names.`
    - Click `Next`
- Review
    - Review changes and click `Submit`.

## What Gets Created

Both options create the same resources:

1. **`preset-admin`** IAM role — cross-account role Preset assumes to provision your MPC
   infrastructure, trusted by the Preset environment you select plus the Preset DevOps account, and
   gated on the shared external ID.
2. **`mpc-account-mgmt`** IAM role — role your own team assumes to manage the MPC account.
3. **`client-access-management`** managed policy — EKS / EC2 / SSM access for the role above, with
   SSM denied from outside Preset's egress IP ranges.
4. **`preset-provision-infra`** managed policy — VPC, CloudFormation, Lambda and Secrets Manager.
5. **`preset-provision-workspaces`** managed policy — Route 53, ACM, CloudWatch Logs, RDS,
   ElastiCache, ELB, EC2, EKS, Autoscaling, IAM, KMS, S3, Step Functions, WAFv2 and Firehose.

Destructive actions are restricted to resources tagged `Owner = Preset-io`, so Preset can only tear
down what Preset created.

After setup, provide the `preset-admin` role ARN to your Preset contact.
