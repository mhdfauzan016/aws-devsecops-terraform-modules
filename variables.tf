# --- Global -----------------------------------------------------------------
variable "project_name" {
  description = "Project name used as a prefix for all resources."
  type        = string
  default     = "devsecops"
}

variable "environment" {
  description = "Deployment environment (dev/staging/prod)."
  type        = string
  default     = "dev"
}

variable "region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "ap-southeast-1"
}

variable "account_id" {
  description = "AWS account ID. Leave empty to auto-detect via STS (requires credentials). Set explicitly for offline plans/CI."
  type        = string
  default     = ""
}

variable "tags" {
  description = "Base tags applied to every resource via provider default_tags."
  type        = map(string)
  default     = {}
}

# --- Networking -------------------------------------------------------------
variable "create_vpc" {
  description = "Create a new VPC via the vpc module. When false, supply vpc_id + subnet IDs of an existing VPC."
  type        = bool
  default     = true
}

# Used only when create_vpc = true
variable "vpc_cidr_block" {
  description = "CIDR for the new VPC (when create_vpc = true)."
  type        = string
  default     = "10.0.0.0/16"
}

variable "az_count" {
  description = "Number of AZs to span (when create_vpc = true)."
  type        = number
  default     = 2
}

variable "availability_zones" {
  description = "Explicit AZ names (when create_vpc = true). Leave empty to auto-select from the region; set explicitly for offline plans."
  type        = list(string)
  default     = []
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs (when create_vpc = true)."
  type        = list(string)
  default     = ["10.0.0.0/24", "10.0.1.0/24"]
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDRs (when create_vpc = true)."
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.11.0/24"]
}

variable "single_nat_gateway" {
  description = "Share one NAT gateway (cheaper) vs one per AZ (HA)."
  type        = bool
  default     = true
}

# Used only when create_vpc = false
variable "vpc_id" {
  description = "Existing VPC ID (when create_vpc = false)."
  type        = string
  default     = ""
}

variable "public_subnet_ids" {
  description = "Existing public subnet IDs for the ALB (when create_vpc = false)."
  type        = list(string)
  default     = []
}

variable "private_subnet_ids" {
  description = "Existing private subnet IDs for ECS tasks (when create_vpc = false)."
  type        = list(string)
  default     = []
}

# --- Container / ECS --------------------------------------------------------
variable "container_name" {
  description = "Container name (must match imagedefinitions.json from the build)."
  type        = string
  default     = "app"
}

variable "container_image" {
  description = "Initial container image URI. Use a placeholder (e.g. public nginx) for the first apply; the pipeline replaces it on deploy."
  type        = string
  default     = "public.ecr.aws/nginx/nginx:latest"
}

variable "container_port" {
  description = "Port the container listens on."
  type        = number
  default     = 80
}

variable "task_cpu" {
  description = "Fargate task CPU units."
  type        = number
  default     = 256
}

variable "task_memory" {
  description = "Fargate task memory (MiB)."
  type        = number
  default     = 512
}

variable "desired_count" {
  description = "Number of ECS tasks to run."
  type        = number
  default     = 2
}

variable "environment_variables" {
  description = "Environment variables for the container."
  type        = map(string)
  default     = {}
}

variable "health_check_path" {
  description = "ALB target group health check path."
  type        = string
  default     = "/"
}

# --- ALB / TLS --------------------------------------------------------------
variable "enable_alb" {
  description = "Create an ALB and wire it to the ECS service."
  type        = bool
  default     = true
}

variable "enable_https" {
  description = "Enable HTTPS on the ALB (requires acm_certificate_arn)."
  type        = bool
  default     = false
}

variable "acm_certificate_arn" {
  description = "ACM certificate ARN for HTTPS."
  type        = string
  default     = ""
}

variable "alb_ingress_cidr_blocks" {
  description = "CIDRs allowed to reach the ALB."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

# --- ECR (build target) -----------------------------------------------------
variable "create_ecr_repository" {
  description = "Create an ECR repository for the app image."
  type        = bool
  default     = true
}

variable "ecr_repository_name" {
  description = "ECR repository name. Defaults to <project_name>-<environment> when empty."
  type        = string
  default     = ""
}

# --- CI/CD ------------------------------------------------------------------
variable "enable_cicd" {
  description = "Create CodeBuild + CodePipeline."
  type        = bool
  default     = true
}

variable "full_repository_id" {
  description = "Source repo in owner/name form (e.g. my-org/my-app). Required when enable_cicd = true."
  type        = string
  default     = ""
}

variable "branch_name" {
  description = "Branch that triggers the pipeline."
  type        = string
  default     = "main"
}

variable "create_codestar_connection" {
  description = "Create a new CodeStar connection (activate manually after apply)."
  type        = bool
  default     = true
}

variable "codestar_connection_arn" {
  description = "Existing CodeStar connection ARN (when not creating one)."
  type        = string
  default     = ""
}

variable "codebuild_compute_type" {
  description = "CodeBuild compute size."
  type        = string
  default     = "BUILD_GENERAL1_SMALL"
}
