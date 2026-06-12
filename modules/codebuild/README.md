# CodeBuild Module

Creates a CodeBuild project wired for **CodePipeline** that builds a Docker
image, pushes it to ECR, and emits an `imagedefinitions.json` artifact for the
ECS deploy stage. Ships with a least-privilege service role.

## Features

- CodeBuild project (`CODEPIPELINE` source + artifacts)
- Configurable compute type, build image, and environment type (x86/ARM)
- `privileged_mode` enabled for Docker-in-Docker image builds
- Least-privilege IAM role: scoped ECR push, artifact bucket access, logs, reports
- Dedicated CloudWatch log group with retention
- Inline buildspec **or** repo `buildspec.yml`

## Usage

```hcl
module "codebuild" {
  source = "./modules/codebuild"

  name       = "devsecops-app"
  region     = "ap-southeast-1"
  account_id = "123456789012"

  ecr_repository_arn   = aws_ecr_repository.app.arn
  artifacts_bucket_arn = module.codepipeline.artifact_bucket_arn

  environment_variables = {
    AWS_DEFAULT_REGION = "ap-southeast-1"
    AWS_ACCOUNT_ID     = "123456789012"
    IMAGE_REPO_NAME    = "app"
    CONTAINER_NAME     = "app"
  }

  tags = { Project = "devsecops" }
}
```

## Example `buildspec.yml`

Place this in your application repository root (or pass via the `buildspec` var):

```yaml
version: 0.2
phases:
  pre_build:
    commands:
      - echo Logging in to Amazon ECR...
      - aws ecr get-login-password --region $AWS_DEFAULT_REGION | docker login --username AWS --password-stdin $AWS_ACCOUNT_ID.dkr.ecr.$AWS_DEFAULT_REGION.amazonaws.com
      - REPO_URI=$AWS_ACCOUNT_ID.dkr.ecr.$AWS_DEFAULT_REGION.amazonaws.com/$IMAGE_REPO_NAME
      - IMAGE_TAG=${CODEBUILD_RESOLVED_SOURCE_VERSION:-latest}
  build:
    commands:
      - echo Building the Docker image...
      - docker build -t $REPO_URI:$IMAGE_TAG -t $REPO_URI:latest .
  post_build:
    commands:
      - echo Pushing the Docker image...
      - docker push $REPO_URI:$IMAGE_TAG
      - docker push $REPO_URI:latest
      - printf '[{"name":"%s","imageUri":"%s"}]' "$CONTAINER_NAME" "$REPO_URI:$IMAGE_TAG" > imagedefinitions.json
artifacts:
  files:
    - imagedefinitions.json
```

> The `name` in `imagedefinitions.json` **must match** the ECS `container_name`.

## Inputs (key)

| Name | Description | Default |
|------|-------------|---------|
| `name` | Project name prefix | required |
| `region` / `account_id` | Used for IAM scoping | required |
| `compute_type` | Compute size | `BUILD_GENERAL1_SMALL` |
| `build_image` | Build image | `aws/codebuild/amazonlinux2-x86_64-standard:5.0` |
| `privileged_mode` | Docker builds | `true` |
| `ecr_repository_arn` | Scope ECR push (empty = `*`) | `""` |
| `artifacts_bucket_arn` | Pipeline artifact bucket | `""` |
| `buildspec` | Inline buildspec (empty = repo file) | `""` |
| `environment_variables` | Build env vars | `{}` |

## Outputs

`project_name`, `project_arn`, `role_arn`, `role_name`, `log_group_name`.
