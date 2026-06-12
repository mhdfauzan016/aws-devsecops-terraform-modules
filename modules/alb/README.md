# ALB Module

Creates an internet-facing (or internal) Application Load Balancer with a target
group configured for **Fargate (`ip` target type)**, health checks, an HTTP
listener, and an optional HTTPS listener backed by an ACM certificate.

## Features

- Application Load Balancer (configurable internal/external)
- Dedicated security group (HTTP/HTTPS ingress, configurable CIDR)
- Target group with tunable health checks (`target_type = ip` for Fargate)
- HTTP listener — forwards traffic, or redirects to HTTPS (301) when TLS is on
- Optional HTTPS listener with ACM certificate + modern TLS policy
- `drop_invalid_header_fields` enabled (security best practice)

## Usage

```hcl
module "alb" {
  source = "./modules/alb"

  name              = "devsecops-app"
  vpc_id            = "vpc-0123456789abcdef0"
  public_subnet_ids = ["subnet-aaa", "subnet-bbb"]
  container_port    = 8080
  health_check_path = "/health"

  # Enable TLS (optional)
  enable_https    = true
  certificate_arn = "arn:aws:acm:ap-southeast-1:123456789012:certificate/xxxx"

  tags = { Project = "devsecops", Environment = "dev" }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `name` | Name prefix for resources | `string` | n/a | yes |
| `vpc_id` | VPC ID | `string` | n/a | yes |
| `public_subnet_ids` | Subnets for the ALB (>=2 AZs) | `list(string)` | n/a | yes |
| `container_port` | Target group forward port | `number` | `80` | no |
| `internal` | Make ALB internal | `bool` | `false` | no |
| `ingress_cidr_blocks` | Allowed source CIDRs | `list(string)` | `["0.0.0.0/0"]` | no |
| `health_check_path` | Health check path | `string` | `"/"` | no |
| `health_check_matcher` | Healthy HTTP code(s) | `string` | `"200"` | no |
| `enable_https` | Enable 443 + HTTP→HTTPS redirect | `bool` | `false` | no |
| `certificate_arn` | ACM cert ARN (required if HTTPS) | `string` | `""` | no |
| `ssl_policy` | HTTPS SSL policy | `string` | `ELBSecurityPolicy-TLS13-1-2-2021-06` | no |
| `deletion_protection` | Protect ALB from deletion | `bool` | `false` | no |
| `tags` | Resource tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| `alb_arn` | ALB ARN |
| `alb_dns_name` | Public DNS name |
| `alb_zone_id` | Route53 zone ID for alias records |
| `target_group_arn` | Target group ARN (feed into ECS service) |
| `alb_security_group_id` | ALB security group ID (allow in ECS task SG) |
| `http_listener_arn` | HTTP listener ARN |
| `https_listener_arn` | HTTPS listener ARN (empty if disabled) |
