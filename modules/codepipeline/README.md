# CodePipeline Module

Three-stage CI/CD pipeline — **Source → Build → Deploy** — that pulls from
GitHub (via a CodeStar/CodeConnections connection), builds with CodeBuild, and
deploys to ECS. Provisions an encrypted, versioned, private S3 artifact store
and a least-privilege pipeline role.

## Features

- `Source`: GitHub/Bitbucket/GitLab via `CodeStarSourceConnection` (managed webhook auto-trigger)
- `Build`: invokes the CodeBuild project
- `Deploy`: rolling ECS deploy from `imagedefinitions.json`
- S3 artifact bucket: KMS-encrypted, versioned, all public access blocked
- Least-privilege IAM role (artifacts, UseConnection, StartBuild, ECS deploy, scoped PassRole)
- Optionally creates the source connection (activate once in the console)

## Usage

```hcl
module "codepipeline" {
  source = "./modules/codepipeline"

  name       = "devsecops-app"
  region     = "ap-southeast-1"
  account_id = "123456789012"

  full_repository_id = "my-org/my-app"
  branch_name        = "main"

  codebuild_project_name = module.codebuild.project_name
  ecs_cluster_name       = module.ecs.cluster_name
  ecs_service_name       = module.ecs.service_name

  tags = { Project = "devsecops" }
}
```

## ⚠️ One-time manual step

When `create_codestar_connection = true`, the connection is created in
**PENDING** state. After `terraform apply`:

1. Open **AWS Console → Developer Tools → Settings → Connections**
2. Select the new connection → **Update pending connection**
3. Authorize the GitHub (or Bitbucket/GitLab) app and finish

The pipeline cannot pull source until the connection is `AVAILABLE`.

## Inputs (key)

| Name | Description | Default |
|------|-------------|---------|
| `name` | Resource name prefix | required |
| `region` / `account_id` | IAM scoping | required |
| `full_repository_id` | `owner/repo` | required |
| `branch_name` | Trigger branch | `main` |
| `codebuild_project_name` | Build stage target | required |
| `ecs_cluster_name` / `ecs_service_name` | Deploy target | required |
| `create_codestar_connection` | Create connection | `true` |
| `codestar_connection_arn` | Existing connection (if not creating) | `""` |
| `connection_provider` | GitHub/Bitbucket/GitLab | `GitHub` |
| `detect_changes` | Auto-trigger on push | `true` |

## Outputs

`pipeline_name`, `pipeline_arn`, `artifact_bucket_name`, `artifact_bucket_arn`,
`codestar_connection_arn`, `role_arn`.
