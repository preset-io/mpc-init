variable "sts_external_id" {
  description = "The external ID (provided by Preset) used in the role assumption policy of the Preset admin role. Set to an empty string to omit the sts:ExternalId condition."
  type        = string
  sensitive   = true
}
