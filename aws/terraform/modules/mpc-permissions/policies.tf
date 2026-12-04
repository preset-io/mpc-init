data "aws_caller_identity" "current" {}

# Trust policy for the cross-account role Preset assumes
data "aws_iam_policy_document" "preset_admin_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = local.preset_principals
    }

    # Omitted entirely when no external ID is configured, matching the
    # HasStsExternalId condition in preset-iam.yaml
    dynamic "condition" {
      for_each = local.has_sts_external_id ? ["sts:ExternalId"] : []

      content {
        test     = "StringEquals"
        variable = condition.value
        values   = [var.sts_external_id]
      }
    }
  }
}

# Trust policy for the role the customer uses to manage their own account
data "aws_iam_policy_document" "client_access_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }
  }
}

data "aws_iam_policy_document" "client_access" {
  statement {
    effect = "Allow"
    actions = [
      "eks:AccessKubernetesApi",
      "eks:Describe*",
      "eks:List*",
      "ec2:*",
      "ssm:*",
    ]
    resources = ["*"]
  }

  statement {
    effect    = "Deny"
    actions   = ["ssm:*"]
    resources = ["*"]

    condition {
      test     = "NotIpAddress"
      variable = "aws:SourceIp"
      values   = var.ssm_allowed_source_ips
    }
  }
}

data "aws_iam_policy_document" "infra" {
  statement {
    sid    = "VPC"
    effect = "Allow"
    actions = [
      "ec2:ModifyVpc*",
      "ec2:Attach*",
      "ec2:Detach*",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "cfn"
    effect = "Allow"
    actions = [
      "cloudformation:Get*",
      "cloudformation:List*",
      "cloudformation:Describe*",
      "cloudformation:ValidateTemplate",
      "cloudformation:Create*",
      "cloudformation:Update*",
      "cloudformation:Tag*",
      "cloudformation:Untag*",
    ]
    resources = ["*"]
  }

  statement {
    sid       = "cfnDelete"
    effect    = "Allow"
    actions   = ["cloudformation:Delete*"]
    resources = ["*"]
  }

  statement {
    sid    = "lambda"
    effect = "Allow"
    actions = [
      "lambda:Add*",
      "lambda:Remove*",
      "lambda:List*",
      "lambda:Get*",
      "lambda:Create*",
      "lambda:Update*",
      "lambda:Put*",
      "lambda:Tag*",
      "lambda:Untag*",
      "lambda:Publish*",
    ]
    resources = ["*"]
  }

  statement {
    sid       = "LambdaDelete"
    effect    = "Allow"
    actions   = ["lambda:DeleteFunction"]
    resources = ["arn:aws:lambda:*:${data.aws_caller_identity.current.account_id}:function:datadog_log_monitoring"]
  }

  statement {
    sid    = "secretsManager"
    effect = "Allow"
    actions = [
      "secretsmanager:List*",
      "secretsmanager:Describe*",
      "secretsmanager:Get*",
      "secretsmanager:Tag*",
      "secretsmanager:Untag*",
      "secretsmanager:Create*",
      "secretsmanager:Update*",
      "secretsmanager:Put*",
    ]
    resources = ["*"]
  }

  statement {
    sid       = "SecretManagerDelete"
    effect    = "Allow"
    actions   = ["secretsmanager:Delete*"]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:ResourceTag/Owner"
      values   = [local.owner_tag]
    }
  }
}

data "aws_iam_policy_document" "provisioner" {
  statement {
    sid    = "route53"
    effect = "Allow"
    actions = [
      "route53:Get*",
      "route53:List*",
      "route53:CreateHostedZone",
      "route53:Change*",
    ]
    resources = ["*"]
  }

  statement {
    sid       = "route53Delete"
    effect    = "Allow"
    actions   = ["route53:DeleteHostedZone"]
    resources = ["*"]
  }

  statement {
    sid    = "acm"
    effect = "Allow"
    actions = [
      "acm:RequestCertificate",
      "acm:AddTagsToCertificate",
      "acm:DescribeCertificate",
      "acm:ListTagsForCertificate",
    ]
    resources = ["*"]
  }

  statement {
    sid       = "acmDelete"
    effect    = "Allow"
    actions   = ["acm:DeleteCertificate"]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:ResourceTag/Owner"
      values   = [local.owner_tag]
    }
  }

  statement {
    sid    = "logs"
    effect = "Allow"
    actions = [
      "logs:Untag*",
      "logs:Tag*",
      "logs:Create*",
      "logs:Put*",
      "logs:Describe*",
      "logs:List*",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "logsDelete"
    effect = "Allow"
    actions = [
      "logs:DeleteLogGroup",
      "logs:DeleteSubscriptionFilter",
    ]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:ResourceTag/Owner"
      values   = [local.owner_tag]
    }
  }

  statement {
    sid    = "rds"
    effect = "Allow"
    actions = [
      "rds:RemoveTagsFromResource",
      "rds:AddTagsToResource",
      "rds:Create*",
      "rds:Describe*",
      "rds:Modify*",
      "rds:Promote*",
      "rds:Reboot*",
      "rds:Remove*",
      "rds:ListTagsForResource",
      "rds:ResetDBParameterGroup",
      "rds:CopyDBParameterGroup",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "rdsRemove"
    effect = "Allow"
    actions = [
      "rds:Delete*",
      "rds:Stop*",
      "rds:Start*",
    ]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:ResourceTag/Owner"
      values   = [local.owner_tag]
    }
  }

  statement {
    sid    = "Elasticache"
    effect = "Allow"
    actions = [
      "elasticache:UntagResource",
      "elasticache:Describe*",
      "elasticache:Create*",
      "elasticache:AddTagsToResource",
      "elasticache:RemoveTagsFromResource",
      "elasticache:ModifyCacheParameterGroup",
      "elasticache:ModifyReplicationGroup",
      "elasticache:ListTagsForResource",
      "elasticache:BatchApplyUpdateAction",
    ]
    resources = ["*"]
  }

  statement {
    sid       = "ElasicLoadBalancing"
    effect    = "Allow"
    actions   = ["elasticloadbalancing:*"]
    resources = ["*"]
  }

  statement {
    sid       = "elasticacheDelete"
    effect    = "Allow"
    actions   = ["elasticache:Delete*"]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:ResourceTag/Owner"
      values   = [local.owner_tag]
    }
  }

  statement {
    sid    = "ec2"
    effect = "Allow"
    actions = [
      "ec2:AllocateAddress",
      "ec2:AssignPrivateIpAddresses",
      "ec2:Associate*",
      "ec2:AttachNetworkInterface",
      "ec2:AuthorizeSecurityGroupEgress",
      "ec2:AuthorizeSecurityGroupIngress",
      "ec2:Create*",
      "ec2:Describe*",
      "ec2:Detach*",
      "ec2:Disassociate*",
      "ec2:ReleaseAddress",
      "ec2:Revoke*",
      "ec2:Update*",
      "ec2:GetLaunchTemplateData",
      "ec2:ModifyLaunchTemplate",
      "ec2:TerminateInstances",
      "ec2:RunInstances",
      "ec2:DeleteNetworkAclEntry",
      "ec2:CreateNetworkAclEntry",
      "ec2:ReplaceNetworkAclEntry",
    ]
    resources = ["*"]
  }

  statement {
    sid       = "ec2Delete"
    effect    = "Allow"
    actions   = ["ec2:Delete*"]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:ResourceTag/Owner"
      values   = [local.owner_tag]
    }
  }

  statement {
    sid       = "ec2DeleteTags"
    effect    = "Allow"
    actions   = ["ec2:DeleteTags"]
    resources = ["*"]
  }

  statement {
    sid    = "eks"
    effect = "Allow"
    actions = [
      "eks:Associate*",
      "eks:Create*",
      "eks:Describe*",
      "eks:List*",
      "eks:Update*",
      "eks:TagResource",
      "eks:UntagResource",
      "eks:DeleteAddon",
    ]
    resources = ["*"]
  }

  statement {
    sid       = "eksDelete"
    effect    = "Allow"
    actions   = ["eks:Delete*"]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:ResourceTag/Owner"
      values   = [local.owner_tag]
    }
  }

  statement {
    sid    = "Autoscalng"
    effect = "Allow"
    actions = [
      "autoscaling:EnableMetricsCollection",
      "autoscaling:AttachInstances",
      "autoscaling:Create*",
      "autoscaling:Delete*",
      "autoscaling:Describe*",
      "autoscaling:DetachInstances",
      "autoscaling:SetDesiredCapacity",
      "autoscaling:UpdateAutoScalingGroup",
      "autoscaling:SetInstanceProtection",
      "autoscaling:SuspendProcesses",
      "autoscaling:StartInstanceRefresh",
      "autoscaling:CancelInstanceRefresh",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "iam"
    effect = "Allow"
    actions = [
      "iam:AddRoleToInstanceProfile",
      "iam:AttachRolePolicy",
      "iam:CreateInstanceProfile",
      "iam:CreateOpenIDConnectProvider",
      "iam:CreatePolicy",
      "iam:CreatePolicyVersion",
      "iam:CreateRole",
      "iam:CreateServiceLinkedRole",
      "iam:DeletePolicyVersion",
      "iam:Get*",
      "iam:List*",
      "iam:PutRolePolicy",
      "iam:RemoveRoleFromInstanceProfile",
      "iam:TagOpenIDConnectProvider",
      "iam:TagRole",
      "iam:UntagRole",
      "iam:UpdateOpenIDConnectProviderThumbprint",
      "iam:TagPolicy",
      "iam:TagInstanceProfile",
      "iam:UpdateAssumeRolePolicy",
      "iam:DetachRolePolicy",
      "iam:DeletePolicy",
      "iam:UpdateRoleDescription",
      "iam:PassRole",
    ]
    resources = ["*"]
  }

  statement {
    sid       = "iamDelete"
    effect    = "Allow"
    actions   = ["iam:Delete*"]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:ResourceTag/Owner"
      values   = [local.owner_tag]
    }
  }

  statement {
    sid       = "kms"
    effect    = "Allow"
    actions   = ["kms:*"]
    resources = ["*"]
  }

  statement {
    sid    = "kmsDelete"
    effect = "Allow"
    actions = [
      "kms:ScheduleKeyDeletion",
      "kms:DeleteAlias",
    ]
    resources = ["arn:aws:kms:*:${data.aws_caller_identity.current.account_id}:alias/velero-backups-*"]
  }

  statement {
    sid    = "s3"
    effect = "Allow"
    actions = [
      "s3:ListBucketVersions",
      "s3:CreateBucket",
      "s3:Get*",
      "s3:Put*",
      "s3:List*",
      "s3:Replicate*",
    ]
    resources = ["*"]
  }

  statement {
    sid       = "states"
    effect    = "Allow"
    actions   = ["states:ListStateMachines"]
    resources = ["*"]
  }

  statement {
    sid       = "s3Delete"
    effect    = "Allow"
    actions   = ["s3:Delete*"]
    resources = ["*"]
  }

  statement {
    sid       = "wafv2"
    effect    = "Allow"
    actions   = ["wafv2:*"]
    resources = ["*"]
  }

  statement {
    sid       = "firehose"
    effect    = "Allow"
    actions   = ["firehose:*"]
    resources = ["*"]
  }

  statement {
    sid     = "ssmPublicParameters"
    effect  = "Allow"
    actions = ["ssm:GetParameter"]
    resources = [
      "arn:aws:ssm:*::parameter/aws/service/eks/*",
      "arn:aws:ssm:*::parameter/aws/service/bottlerocket/*",
    ]
  }
}
