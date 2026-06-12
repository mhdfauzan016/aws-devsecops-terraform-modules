# Values that let `terraform plan` run fully offline (no AWS API calls).
# account_id and availability_zones are set explicitly so the STS /
# DescribeAvailabilityZones data sources are skipped.

project_name = "devsecops"
environment  = "dev"
region       = "ap-southeast-1"
account_id   = "123456789012"

# Networking — create a new VPC with explicit AZs (no API lookup)
create_vpc           = true
availability_zones   = ["ap-southeast-1a", "ap-southeast-1b"]
vpc_cidr_block       = "10.0.0.0/16"
public_subnet_cidrs  = ["10.0.0.0/24", "10.0.1.0/24"]
private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
single_nat_gateway   = true

# Container / ECS
container_name  = "app"
container_image = "public.ecr.aws/nginx/nginx:latest"
container_port  = 80
desired_count   = 2

# ALB
enable_alb   = true
enable_https = false

# CI/CD
enable_cicd                = true
full_repository_id         = "my-org/my-app"
branch_name                = "main"
create_codestar_connection = true
