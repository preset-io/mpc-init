# Cross-account access role for Preset created and managed resources
resource "aws_iam_role" "workspace_provisioner" {
  name               = var.preset_admin_role_name
  description        = "Preset Cluster Provisioner Role"
  assume_role_policy = data.aws_iam_policy_document.preset_admin_assume_role.json

  tags = var.tags
}

# Access role for cluster management by client
resource "aws_iam_role" "client_access" {
  name               = var.client_access_role_name
  description        = "Preset Cluster Provisioner Role"
  assume_role_policy = data.aws_iam_policy_document.client_access_assume_role.json

  tags = var.tags
}

resource "aws_iam_policy" "client_access" {
  name   = var.client_access_policy_name
  policy = data.aws_iam_policy_document.client_access.json

  tags = var.tags
}

resource "aws_iam_policy" "infra" {
  name   = var.infra_policy_name
  policy = data.aws_iam_policy_document.infra.json

  tags = var.tags
}

resource "aws_iam_policy" "provisioner" {
  name   = var.provisioner_policy_name
  policy = data.aws_iam_policy_document.provisioner.json

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "client_access" {
  role       = aws_iam_role.client_access.name
  policy_arn = aws_iam_policy.client_access.arn
}

resource "aws_iam_role_policy_attachment" "infra" {
  role       = aws_iam_role.workspace_provisioner.name
  policy_arn = aws_iam_policy.infra.arn
}

resource "aws_iam_role_policy_attachment" "provisioner" {
  role       = aws_iam_role.workspace_provisioner.name
  policy_arn = aws_iam_policy.provisioner.arn
}
