variable "name" {
  description = "Name prefix for ECS resources (cluster, service, roles)."
  type        = string
}

variable "region" {
  description = "AWS region (used for CloudWatch Logs configuration)."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where the ECS tasks run."
  type        = string
}

variable "private_subnet_ids" {
  description = "Subnet IDs for ECS tasks (private subnets recommended)."
  type        = list(string)
}

variable "assign_public_ip" {
  description = "Assign public IPs to tasks. Set true only if tasks run in public subnets without a NAT gateway."
  type        = bool
  default     = false
}

variable "container_name" {
  description = "Name of the container in the task definition (must match imagedefinitions.json from the pipeline)."
  type        = string
  default     = "app"
}

variable "container_image" {
  description = "Container image URI (e.g. <account>.dkr.ecr.<region>.amazonaws.com/app:latest)."
  type        = string
}

variable "container_port" {
  description = "Port the container listens on."
  type        = number
  default     = 80
}

variable "task_cpu" {
  description = "Fargate task CPU units (256, 512, 1024, 2048, 4096)."
  type        = number
  default     = 256
}

variable "task_memory" {
  description = "Fargate task memory in MiB (must be valid for the chosen CPU)."
  type        = number
  default     = 512
}

variable "desired_count" {
  description = "Number of running tasks the service maintains."
  type        = number
  default     = 2
}

variable "environment_variables" {
  description = "Plain environment variables passed to the container."
  type        = map(string)
  default     = {}
}

variable "secrets" {
  description = "Secrets injected from SSM Parameter Store / Secrets Manager (name => valueFrom ARN)."
  type        = map(string)
  default     = {}
}

variable "alb_security_group_id" {
  description = "ALB security group ID allowed to reach the tasks. Empty string disables ALB ingress."
  type        = string
  default     = ""
}

variable "target_group_arn" {
  description = "ALB target group ARN to register tasks with. Empty string runs the service without a load balancer."
  type        = string
  default     = ""
}

variable "log_retention_days" {
  description = "CloudWatch Logs retention in days."
  type        = number
  default     = 30
}

variable "enable_execute_command" {
  description = "Enable ECS Exec (debug shell into tasks). Disable in production unless needed."
  type        = bool
  default     = false
}

variable "deployment_minimum_healthy_percent" {
  description = "Minimum healthy percent during deployments."
  type        = number
  default     = 100
}

variable "deployment_maximum_percent" {
  description = "Maximum percent during deployments (rolling update headroom)."
  type        = number
  default     = 200
}

variable "enable_container_insights" {
  description = "Enable CloudWatch Container Insights on the cluster."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
