output "account_id" {
  description = "The AWS account ID where the MPC IAM resources were created"
  value       = data.aws_caller_identity.current.account_id
}

output "preset_admin_role_arn" {
  description = "The ARN of the role Preset assumes to provision MPC resources. Provide this to Preset."
  value       = aws_iam_role.workspace_provisioner.arn
}

output "preset_admin_role_name" {
  description = "The name of the role Preset assumes to provision MPC resources"
  value       = aws_iam_role.workspace_provisioner.name
}

output "client_access_role_arn" {
  description = "The ARN of the role the customer assumes to manage their MPC account"
  value       = aws_iam_role.client_access.arn
}

output "client_access_role_name" {
  description = "The name of the role the customer assumes to manage their MPC account"
  value       = aws_iam_role.client_access.name
}

output "client_access_policy_arn" {
  description = "The ARN of the client access managed policy"
  value       = aws_iam_policy.client_access.arn
}

output "infra_policy_arn" {
  description = "The ARN of the infrastructure provisioning managed policy"
  value       = aws_iam_policy.infra.arn
}

output "provisioner_policy_arn" {
  description = "The ARN of the workspace provisioning managed policy"
  value       = aws_iam_policy.provisioner.arn
}

output "preset_account_ids" {
  description = "The Preset AWS account IDs trusted by the Preset admin role"
  value       = local.preset_principals
}
