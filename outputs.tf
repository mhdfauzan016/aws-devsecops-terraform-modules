output "vpc_id" {
  description = "VPC ID used by the stack (created or existing)."
  value       = local.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs."
  value       = local.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs."
  value       = local.private_subnet_ids
}

output "ecr_repository_url" {
  description = "ECR repository URL to push images to."
  value       = var.create_ecr_repository ? aws_ecr_repository.app[0].repository_url : null
}

output "alb_dns_name" {
  description = "Public DNS name of the ALB (open this in a browser)."
  value       = var.enable_alb ? module.alb[0].alb_dns_name : null
}

output "ecs_cluster_name" {
  description = "ECS cluster name."
  value       = module.ecs.cluster_name
}

output "ecs_service_name" {
  description = "ECS service name."
  value       = module.ecs.service_name
}

output "pipeline_name" {
  description = "CodePipeline name."
  value       = var.enable_cicd ? module.codepipeline[0].pipeline_name : null
}

output "codebuild_project_name" {
  description = "CodeBuild project name."
  value       = var.enable_cicd ? module.codebuild[0].project_name : null
}

output "artifact_bucket" {
  description = "S3 artifact bucket used by the pipeline."
  value       = var.enable_cicd ? module.codepipeline[0].artifact_bucket_name : null
}

output "codestar_connection_arn" {
  description = "Source connection ARN — activate it in the console if newly created."
  value       = var.enable_cicd ? module.codepipeline[0].codestar_connection_arn : null
}
