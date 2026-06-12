variable "name" {
  description = "Name prefix for the ALB and related resources."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where the ALB and target group are created."
  type        = string
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs for the ALB (minimum 2 in different AZs)."
  type        = list(string)
}

variable "container_port" {
  description = "Port the target group forwards traffic to (matches the ECS container port)."
  type        = number
  default     = 80
}

variable "internal" {
  description = "Whether the ALB is internal (private) instead of internet-facing."
  type        = bool
  default     = false
}

variable "ingress_cidr_blocks" {
  description = "CIDR blocks allowed to reach the ALB (HTTP/HTTPS)."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "health_check_path" {
  description = "Path used for target group health checks."
  type        = string
  default     = "/"
}

variable "health_check_matcher" {
  description = "HTTP status code(s) considered healthy."
  type        = string
  default     = "200"
}

variable "enable_https" {
  description = "Enable HTTPS listener (443) and redirect HTTP to HTTPS. Requires certificate_arn."
  type        = bool
  default     = false
}

variable "certificate_arn" {
  description = "ACM certificate ARN for the HTTPS listener. Required when enable_https is true."
  type        = string
  default     = ""
}

variable "ssl_policy" {
  description = "SSL policy for the HTTPS listener."
  type        = string
  default     = "ELBSecurityPolicy-TLS13-1-2-2021-06"
}

variable "deletion_protection" {
  description = "Enable deletion protection on the ALB."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
