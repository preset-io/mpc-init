variable "preset_env" {
  description = "The Preset environment allowed to assume the Preset admin role"
  type        = string
  default     = "Production"

  validation {
    condition     = contains(["Production", "Staging"], var.preset_env)
    error_message = "preset_env must be Production or Staging."
  }
}

variable "preset_admin_role_name" {
  description = "Name of the cross-account role Preset assumes to provision MPC resources"
  type        = string
  default     = "preset-admin"
}

variable "client_access_role_name" {
  description = "Name of the role the customer assumes to manage their MPC account"
  type        = string
  default     = "mpc-account-mgmt"
}

variable "client_access_policy_name" {
  description = "Name of the managed policy attached to the client access role"
  type        = string
  default     = "client-access-management"
}

variable "infra_policy_name" {
  description = "Name of the managed policy granting infrastructure provisioning permissions"
  type        = string
  default     = "preset-provision-infra"
}

variable "provisioner_policy_name" {
  description = "Name of the managed policy granting workspace provisioning permissions"
  type        = string
  default     = "preset-provision-workspaces"
}

variable "ssm_allowed_source_ips" {
  description = "Source IP CIDRs allowed to use SSM through the client access role. Requests from any other address are denied."
  type        = list(string)
  default = [
    "35.161.45.11/32",
    "52.32.136.34/32",
    "54.244.23.85/32",
    "52.88.46.148/32",
    "35.161.104.245/32",
    "52.88.129.18/32",
  ]
}

variable "tags" {
  description = "Additional tags to apply to the IAM resources created by this module"
  type        = map(string)
  default     = {}
}
