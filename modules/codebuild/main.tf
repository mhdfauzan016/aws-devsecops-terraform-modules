locals {
  ecr_resource     = var.ecr_repository_arn != "" ? var.ecr_repository_arn : "*"
  artifact_buckets = var.artifacts_bucket_arn != "" ? [var.artifacts_bucket_arn, "${var.artifacts_bucket_arn}/*"] : ["*"]
}

# ---------------------------------------------------------------------------
# CloudWatch log group for build logs
# ---------------------------------------------------------------------------
resource "aws_cloudwatch_log_group" "this" {
  name              = "/codebuild/${var.name}"
  retention_in_days = var.log_retention_days
  tags              = var.tags
}

# ---------------------------------------------------------------------------
# IAM service role
# ---------------------------------------------------------------------------
data "aws_iam_policy_document" "assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["codebuild.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "this" {
  name               = "${var.name}-codebuild-role"
  assume_role_policy = data.aws_iam_policy_document.assume.json
  tags               = var.tags
}

data "aws_iam_policy_document" "permissions" {
  # CloudWatch Logs
  statement {
    sid    = "Logs"
    effect = "Allow"
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]
    resources = ["${aws_cloudwatch_log_group.this.arn}:*", aws_cloudwatch_log_group.this.arn]
  }

  # ECR auth token is account-wide by API design.
  statement {
    sid       = "EcrAuth"
    effect    = "Allow"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  # Push/pull layers, scoped to the target repo when provided.
  statement {
    sid    = "EcrPushPull"
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage",
      "ecr:PutImage",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
    ]
    resources = [local.ecr_resource]
  }

  # Artifact bucket access (CodePipeline integration).
  statement {
    sid    = "Artifacts"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:GetObjectVersion",
      "s3:PutObject",
      "s3:GetBucketLocation",
    ]
    resources = local.artifact_buckets
  }

  # Allow CodeBuild to report build status / batch reports.
  statement {
    sid    = "Reports"
    effect = "Allow"
    actions = [
      "codebuild:CreateReportGroup",
      "codebuild:CreateReport",
      "codebuild:UpdateReport",
      "codebuild:BatchPutTestCases",
      "codebuild:BatchPutCodeCoverages",
    ]
    resources = ["arn:aws:codebuild:${var.region}:${var.account_id}:report-group/${var.name}-*"]
  }
}

resource "aws_iam_role_policy" "this" {
  name   = "${var.name}-codebuild-policy"
  role   = aws_iam_role.this.id
  policy = data.aws_iam_policy_document.permissions.json
}

# ---------------------------------------------------------------------------
# CodeBuild project
# ---------------------------------------------------------------------------
resource "aws_codebuild_project" "this" {
  name          = var.name
  description   = var.description
  service_role  = aws_iam_role.this.arn
  build_timeout = 30

  # Driven by CodePipeline; source comes from the pipeline artifact.
  artifacts {
    type = "CODEPIPELINE"
  }

  environment {
    compute_type                = var.compute_type
    image                       = var.build_image
    type                        = var.environment_type
    image_pull_credentials_type = "CODEBUILD"
    privileged_mode             = var.privileged_mode

    dynamic "environment_variable" {
      for_each = var.environment_variables
      content {
        name  = environment_variable.key
        value = environment_variable.value
      }
    }
  }

  source {
    type = "CODEPIPELINE"
    # When buildspec is empty, CodeBuild reads buildspec.yml from the repo root.
    buildspec = var.buildspec != "" ? var.buildspec : null
  }

  logs_config {
    cloudwatch_logs {
      group_name = aws_cloudwatch_log_group.this.name
    }
  }

  tags = merge(var.tags, { Name = var.name })
}
