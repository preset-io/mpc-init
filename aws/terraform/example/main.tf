terraform {
  required_version = ">= 1.6.3"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

variable "region" {
  description = "AWS region used for the provider. IAM resources are global, so this only needs to be a region you can reach."
  type        = string
  default     = "us-east-1"
}

provider "aws" {
  region = var.region
}

variable "sts_external_id" {
  description = "The external ID provided by Preset"
  type        = string
  sensitive   = true
}

variable "preset_env" {
  description = "The Preset environment allowed to assume the Preset admin role: Production or Staging"
  type        = string
  default     = "Production"
}

module "preset_mpc_permissions" {
  # source = "github.com/preset-io/mpc-init//aws/terraform/modules/mpc-permissions?ref=master"
  source = "../modules/mpc-permissions"

  sts_external_id = var.sts_external_id
  preset_env      = var.preset_env
}

output "account_id" {
  description = "The AWS account ID where the MPC IAM resources were created"
  value       = module.preset_mpc_permissions.account_id
}

output "preset_admin_role_arn" {
  description = "The role ARN to provide to Preset"
  value       = module.preset_mpc_permissions.preset_admin_role_arn
}

output "client_access_role_arn" {
  description = "The role your team assumes to manage the MPC account"
  value       = module.preset_mpc_permissions.client_access_role_arn
}
