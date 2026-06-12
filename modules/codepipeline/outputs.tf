output "pipeline_name" {
  description = "CodePipeline name."
  value       = aws_codepipeline.this.name
}

output "pipeline_arn" {
  description = "CodePipeline ARN."
  value       = aws_codepipeline.this.arn
}

output "artifact_bucket_name" {
  description = "Name of the S3 artifact bucket."
  value       = aws_s3_bucket.artifacts.bucket
}

output "artifact_bucket_arn" {
  description = "ARN of the S3 artifact bucket (grant CodeBuild access to this)."
  value       = aws_s3_bucket.artifacts.arn
}

output "codestar_connection_arn" {
  description = "ARN of the source connection used by the pipeline."
  value       = local.connection_arn
}

output "role_arn" {
  description = "IAM role ARN used by CodePipeline."
  value       = aws_iam_role.this.arn
}
