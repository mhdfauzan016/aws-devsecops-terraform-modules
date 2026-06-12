variable "name" {
  description = "Name prefix for the pipeline, artifact bucket, and roles."
  type        = string
}

variable "region" {
  description = "AWS region."
  type        = string
}

variable "account_id" {
  description = "AWS account ID (used for IAM scoping)."
  type        = string
}

# --- Source (GitHub via CodeStar/CodeConnections) ---------------------------
variable "create_codestar_connection" {
  description = "Create a new CodeStar (CodeConnections) connection. Must be activated manually in the console after apply."
  type        = bool
  default     = true
}

variable "codestar_connection_arn" {
  description = "Existing CodeStar connection ARN. Used when create_codestar_connection = false."
  type        = string
  default     = ""
}

variable "connection_provider" {
  description = "Source provider for the connection (GitHub, GitHubEnterpriseServer, Bitbucket, GitLab)."
  type        = string
  default     = "GitHub"
}

variable "full_repository_id" {
  description = "Source repo in owner/name form (e.g. my-org/my-app)."
  type        = string
}

variable "branch_name" {
  description = "Branch that triggers the pipeline."
  type        = string
  default     = "main"
}

variable "detect_changes" {
  description = "Auto-trigger the pipeline on new commits (managed webhook)."
  type        = bool
  default     = true
}

# --- Build / Deploy targets -------------------------------------------------
variable "codebuild_project_name" {
  description = "CodeBuild project name used in the Build stage."
  type        = string
}

variable "ecs_cluster_name" {
  description = "ECS cluster name for the Deploy stage."
  type        = string
}

variable "ecs_service_name" {
  description = "ECS service name for the Deploy stage."
  type        = string
}

# --- Artifact store ---------------------------------------------------------
variable "force_destroy_artifacts" {
  description = "Allow Terraform to delete the artifact bucket even if it contains objects."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
