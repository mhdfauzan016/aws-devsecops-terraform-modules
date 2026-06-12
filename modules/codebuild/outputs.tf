output "project_name" {
  description = "CodeBuild project name (referenced by the pipeline build stage)."
  value       = aws_codebuild_project.this.name
}

output "project_arn" {
  description = "CodeBuild project ARN."
  value       = aws_codebuild_project.this.arn
}

output "role_arn" {
  description = "IAM service role ARN used by the CodeBuild project."
  value       = aws_iam_role.this.arn
}

output "role_name" {
  description = "IAM service role name."
  value       = aws_iam_role.this.name
}

output "log_group_name" {
  description = "CloudWatch log group for build logs."
  value       = aws_cloudwatch_log_group.this.name
}
