output "cluster_id" {
  description = "ECS cluster ID."
  value       = aws_ecs_cluster.this.id
}

output "cluster_name" {
  description = "ECS cluster name."
  value       = aws_ecs_cluster.this.name
}

output "cluster_arn" {
  description = "ECS cluster ARN."
  value       = aws_ecs_cluster.this.arn
}

output "service_name" {
  description = "ECS service name (used by CodePipeline deploy stage)."
  value       = aws_ecs_service.this.name
}

output "task_definition_arn" {
  description = "Task definition ARN."
  value       = aws_ecs_task_definition.this.arn
}

output "task_definition_family" {
  description = "Task definition family name."
  value       = aws_ecs_task_definition.this.family
}

output "container_name" {
  description = "Container name (must match imagedefinitions.json in the pipeline)."
  value       = var.container_name
}

output "tasks_security_group_id" {
  description = "Security group ID attached to the ECS tasks."
  value       = aws_security_group.tasks.id
}

output "task_role_arn" {
  description = "IAM role ARN assumed by the application container."
  value       = aws_iam_role.task.arn
}

output "execution_role_arn" {
  description = "IAM role ARN used by the ECS agent (pull image, write logs)."
  value       = aws_iam_role.execution.arn
}

output "log_group_name" {
  description = "CloudWatch Logs group for the service."
  value       = aws_cloudwatch_log_group.this.name
}
