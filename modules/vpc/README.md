# VPC Module

Creates a production-ready VPC spanning multiple AZs with public and private
subnets, internet/NAT gateways, route tables, and security hardening
(locked-down default SG + VPC Flow Logs).

## Features

- VPC with DNS support + hostnames enabled
- Public subnets (auto-assign public IP) routed through an Internet Gateway
- Private subnets routed through NAT gateway(s) — one shared or one per AZ
- Per-AZ private route tables (HA-ready)
- **Security**: default security group locked down (deny all)
- **Security**: VPC Flow Logs to CloudWatch with a dedicated IAM role
- Auto-selects AZs from the region when not specified

## Usage

```hcl
module "vpc" {
  source = "./modules/vpc"

  name                 = "devsecops-dev"
  cidr_block           = "10.0.0.0/16"
  az_count             = 2
  public_subnet_cidrs  = ["10.0.0.0/24", "10.0.1.0/24"]
  private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
  single_nat_gateway   = true   # set false for one NAT per AZ (HA, costs more)

  tags = { Project = "devsecops" }
}
```

## Inputs (key)

| Name | Description | Default |
|------|-------------|---------|
| `name` | Resource name prefix | required |
| `cidr_block` | VPC CIDR | `10.0.0.0/16` |
| `az_count` | AZs when `azs` empty | `2` |
| `azs` | Explicit AZ list | `[]` (auto) |
| `public_subnet_cidrs` | Public subnet CIDRs | 2× /24 |
| `private_subnet_cidrs` | Private subnet CIDRs | 2× /24 |
| `single_nat_gateway` | Share one NAT | `true` |
| `enable_flow_logs` | VPC Flow Logs | `true` |
| `flow_log_retention_days` | Flow log retention | `90` |

## Outputs

`vpc_id`, `vpc_cidr_block`, `public_subnet_ids`, `private_subnet_ids`,
`availability_zones`, `nat_gateway_ids`, `internet_gateway_id`.

## Cost note

NAT gateways are billed hourly + per-GB. `single_nat_gateway = true` keeps cost
down for dev; use one-per-AZ in production for availability.
