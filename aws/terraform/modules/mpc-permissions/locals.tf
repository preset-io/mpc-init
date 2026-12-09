locals {
  # Preset owned AWS accounts allowed to assume the Preset admin role
  preset_accounts = {
    Staging    = "151737340033"
    Production = "125098402723"
    DevOps     = "915571001068"
  }

  # The selected Preset environment plus DevOps, which always has access
  preset_principals = [
    "arn:aws:iam::${local.preset_accounts[var.preset_env]}:root",
    "arn:aws:iam::${local.preset_accounts["DevOps"]}:root",
  ]

  # Destructive actions are only allowed on resources Preset created and tagged
  owner_tag = "Preset-io"

  # nonsensitive() so the flag can drive a dynamic block: only whether the
  # external ID was set leaks out, never its value
  has_sts_external_id = nonsensitive(var.sts_external_id != "")
}
