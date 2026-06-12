# Looked up only when account_id is not supplied explicitly (lets `plan` run
# offline / in CI without calling STS).
data "aws_caller_identity" "current" {
  count = var.account_id == "" ? 1 : 0
}

locals {
  name       = "${var.project_name}-${var.environment}"
  account_id = var.account_id != "" ? var.account_id : data.aws_caller_identity.current[0].account_id
  ecr_name   = var.ecr_repository_name != "" ? var.ecr_repository_name : local.name

  # CodeBuild project name is deterministic, so we can reference it from the
  # pipeline without creating a module dependency cycle (codebuild needs the
  # pipeline's artifact bucket; the pipeline only needs the build project name).
  codebuild_project_name = "${local.name}-build"

  tags = merge(var.tags, {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  })

  # Resolve networking from either the created VPC or the supplied existing one.
  vpc_id             = var.create_vpc ? module.vpc[0].vpc_id : var.vpc_id
  public_subnet_ids  = var.create_vpc ? module.vpc[0].public_subnet_ids : var.public_subnet_ids
  private_subnet_ids = var.create_vpc ? module.vpc[0].private_subnet_ids : var.private_subnet_ids
}

# ---------------------------------------------------------------------------
# VPC (optional — created when create_vpc = true)
# ---------------------------------------------------------------------------
module "vpc" {
  count  = var.create_vpc ? 1 : 0
  source = "./modules/vpc"

  name                 = local.name
  cidr_block           = var.vpc_cidr_block
  az_count             = var.az_count
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  single_nat_gateway   = var.single_nat_gateway
  azs                  = var.availability_zones

  tags = local.tags
}

# ---------------------------------------------------------------------------
# ECR repository (build target)
# ---------------------------------------------------------------------------
resource "aws_ecr_repository" "app" {
  count                = var.create_ecr_repository ? 1 : 0
  name                 = local.ecr_name
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = local.tags
}

# ---------------------------------------------------------------------------
# ALB (optional)
# ---------------------------------------------------------------------------
module "alb" {
  count  = var.enable_alb ? 1 : 0
  source = "./modules/alb"

  name                = local.name
  vpc_id              = local.vpc_id
  public_subnet_ids   = local.public_subnet_ids
  container_port      = var.container_port
  health_check_path   = var.health_check_path
  ingress_cidr_blocks = var.alb_ingress_cidr_blocks

  enable_https    = var.enable_https
  certificate_arn = var.acm_certificate_arn

  tags = local.tags
}

# ---------------------------------------------------------------------------
# ECS (Fargate)
# ---------------------------------------------------------------------------
module "ecs" {
  source = "./modules/ecs"

  name               = local.name
  region             = var.region
  vpc_id             = local.vpc_id
  private_subnet_ids = local.private_subnet_ids

  container_name  = var.container_name
  container_image = var.container_image
  container_port  = var.container_port
  task_cpu        = var.task_cpu
  task_memory     = var.task_memory
  desired_count   = var.desired_count

  environment_variables = var.environment_variables

  alb_security_group_id = var.enable_alb ? module.alb[0].alb_security_group_id : ""
  target_group_arn      = var.enable_alb ? module.alb[0].target_group_arn : ""

  tags = local.tags
}

# ---------------------------------------------------------------------------
# CodePipeline (creates the artifact bucket + source connection)
# ---------------------------------------------------------------------------
module "codepipeline" {
  count  = var.enable_cicd ? 1 : 0
  source = "./modules/codepipeline"

  name       = local.name
  region     = var.region
  account_id = local.account_id

  full_repository_id         = var.full_repository_id
  branch_name                = var.branch_name
  create_codestar_connection = var.create_codestar_connection
  codestar_connection_arn    = var.codestar_connection_arn

  codebuild_project_name = local.codebuild_project_name
  ecs_cluster_name       = module.ecs.cluster_name
  ecs_service_name       = module.ecs.service_name

  tags = local.tags
}

# ---------------------------------------------------------------------------
# CodeBuild (depends on the pipeline's artifact bucket)
# ---------------------------------------------------------------------------
module "codebuild" {
  count  = var.enable_cicd ? 1 : 0
  source = "./modules/codebuild"

  name         = local.codebuild_project_name
  region       = var.region
  account_id   = local.account_id
  compute_type = var.codebuild_compute_type

  ecr_repository_arn   = var.create_ecr_repository ? aws_ecr_repository.app[0].arn : ""
  artifacts_bucket_arn = module.codepipeline[0].artifact_bucket_arn

  environment_variables = {
    AWS_DEFAULT_REGION = var.region
    AWS_ACCOUNT_ID     = local.account_id
    IMAGE_REPO_NAME    = local.ecr_name
    CONTAINER_NAME     = var.container_name
  }

  tags = local.tags
}
