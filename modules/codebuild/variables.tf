variable "name" {
  description = "Name prefix for the CodeBuild project and its role."
  type        = string
}

variable "region" {
  description = "AWS region."
  type        = string
}

variable "account_id" {
  description = "AWS account ID (used to scope IAM policies and ECR repo ARN)."
  type        = string
}

variable "description" {
  description = "CodeBuild project description."
  type        = string
  default     = "Build and push container image for the ECS service"
}

variable "compute_type" {
  description = "CodeBuild compute size (BUILD_GENERAL1_SMALL/MEDIUM/LARGE)."
  type        = string
  default     = "BUILD_GENERAL1_SMALL"
}

variable "build_image" {
  description = "Docker image for the build environment."
  type        = string
  default     = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
}

variable "environment_type" {
  description = "CodeBuild environment type (LINUX_CONTAINER / ARM_CONTAINER)."
  type        = string
  default     = "LINUX_CONTAINER"
}

variable "privileged_mode" {
  description = "Required (true) when building Docker images via the Docker daemon."
  type        = bool
  default     = true
}

variable "buildspec" {
  description = "Inline buildspec content. If empty, CodeBuild uses buildspec.yml from the source repo."
  type        = string
  default     = ""
}

variable "ecr_repository_arn" {
  description = "ARN of the ECR repository the build pushes to. Empty grants account-wide ECR push (less ideal)."
  type        = string
  default     = ""
}

variable "environment_variables" {
  description = "Plaintext environment variables for the build (name => value)."
  type        = map(string)
  default     = {}
}

variable "artifacts_bucket_arn" {
  description = "ARN of the S3 artifact bucket (from the pipeline) the build needs read/write on."
  type        = string
  default     = ""
}

variable "log_retention_days" {
  description = "Retention for the build CloudWatch log group."
  type        = number
  default     = 30
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
