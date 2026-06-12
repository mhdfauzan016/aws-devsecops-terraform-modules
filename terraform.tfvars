# ==========================================================================
# Example values — copy/adjust to your environment. DO NOT commit real secrets.
# ==========================================================================

project_name = "devsecops"
environment  = "dev"
region       = "ap-southeast-1"

tags = {
  Owner = "platform-team"
}

# --- Networking ---
# Option A (default): let Terraform create a new VPC
create_vpc           = true
vpc_cidr_block       = "10.0.0.0/16"
az_count             = 2
public_subnet_cidrs  = ["10.0.0.0/24", "10.0.1.0/24"]
private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
single_nat_gateway   = true # set false for one NAT per AZ (HA, costs more)

# Option B: use an existing VPC (set create_vpc = false and fill these)
# create_vpc         = false
# vpc_id             = "vpc-xxxxxxxxxxxxxxxxx"
# public_subnet_ids  = ["subnet-aaaaaaaa", "subnet-bbbbbbbb"]
# private_subnet_ids = ["subnet-cccccccc", "subnet-dddddddd"]

# --- Container / ECS ---
container_name  = "app"
container_image = "public.ecr.aws/nginx/nginx:latest" # placeholder for first apply
container_port  = 80
task_cpu        = 256
task_memory     = 512
desired_count   = 2

environment_variables = {
  APP_ENV = "dev"
}

health_check_path = "/"

# --- ALB / TLS ---
enable_alb   = true
enable_https = false
# acm_certificate_arn = "arn:aws:acm:ap-southeast-1:123456789012:certificate/xxxx"

# --- CI/CD ---
enable_cicd                = true
full_repository_id         = "my-org/my-app"
branch_name                = "main"
create_codestar_connection = true
# codestar_connection_arn  = "arn:aws:codestar-connections:...:connection/xxxx"
