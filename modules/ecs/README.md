# ECS Module (Fargate)

Provisions an ECS **Fargate** cluster, task definition, and service with
least-privilege IAM roles, CloudWatch logging, a task security group, rolling
deployments with a circuit breaker, and optional ALB integration.

## Features

- ECS cluster with Container Insights + FARGATE / FARGATE_SPOT capacity providers
- Task definition (`awsvpc`) with configurable CPU/memory, env vars, and secrets
- ECS service with desired count, rolling deploy config, and circuit-breaker rollback
- Separate **execution role** (pull image / logs / secrets) and **task role** (app identity)
- Task security group that only admits traffic from the ALB (when wired in)
- CloudWatch Log group with configurable retention
- Optional ECS Exec (debug shell) and optional run-without-ALB mode

## Usage

```hcl
module "ecs" {
  source = "./modules/ecs"

  name               = "devsecops-app"
  region             = "ap-southeast-1"
  vpc_id             = "vpc-0123456789abcdef0"
  private_subnet_ids = ["subnet-aaa", "subnet-bbb"]

  container_name  = "app"
  container_image = "123456789012.dkr.ecr.ap-southeast-1.amazonaws.com/app:latest"
  container_port  = 8080
  task_cpu        = 512
  task_memory     = 1024
  desired_count   = 2

  # ALB integration (from the alb module)
  alb_security_group_id = module.alb.alb_security_group_id
  target_group_arn      = module.alb.target_group_arn

  environment_variables = { APP_ENV = "dev" }

  tags = { Project = "devsecops", Environment = "dev" }
}
```

## Key inputs

| Name | Description | Default |
|------|-------------|---------|
| `name` | Resource name prefix | n/a (required) |
| `region` | AWS region for logs | n/a (required) |
| `vpc_id` / `private_subnet_ids` | Networking | n/a (required) |
| `container_image` | Image URI | n/a (required) |
| `container_name` | Container name (matches `imagedefinitions.json`) | `app` |
| `container_port` | Listen port | `80` |
| `task_cpu` / `task_memory` | Fargate sizing | `256` / `512` |
| `desired_count` | Running tasks | `2` |
| `target_group_arn` | ALB target group (empty = no ALB) | `""` |
| `alb_security_group_id` | ALB SG allowed inbound (empty = no ALB) | `""` |
| `secrets` | name => SSM/Secrets ARN | `{}` |
| `enable_execute_command` | ECS Exec | `false` |
| `log_retention_days` | Log retention | `30` |

## Outputs

`cluster_name`, `cluster_arn`, `service_name`, `task_definition_arn`,
`container_name`, `tasks_security_group_id`, `task_role_arn`,
`execution_role_arn`, `log_group_name`.

## Notes

- The service uses `ignore_changes = [task_definition, desired_count]` so that
  **CodePipeline owns deployments** — Terraform sets up the service once and the
  pipeline rolls new image versions without drift.
- The `container_name` must match the name emitted in `imagedefinitions.json`
  by the CodeBuild buildspec.
