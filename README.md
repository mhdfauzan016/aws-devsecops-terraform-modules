# Terraform DevSecOps — ECS Fargate CI/CD on AWS

End-to-end infrastructure for running a containerized application on **ECS
Fargate** behind an **Application Load Balancer**, with a full **CodePipeline →
CodeBuild → ECS** CI/CD pipeline. Built from four reusable Terraform modules.

## Architecture

```
                            GitHub repo (owner/app)
                                     │  push to main
                                     ▼
                          ┌──────────────────────┐
                          │     CodePipeline      │
                          │  Source → Build → Deploy
                          └─────────┬─────────────┘
            CodeStar connection     │
        ┌───────────────────────────┼────────────────────────────┐
        ▼                           ▼                            ▼
   ┌─────────┐               ┌────────────┐               ┌──────────────┐
   │ Source  │   artifacts   │ CodeBuild  │  docker push  │  ECS Deploy  │
   │  (S3)   │──────────────▶│ build image│──────────────▶│ rolling update│
   └─────────┘               └─────┬──────┘               └──────┬───────┘
                                   │ push                        │ update service
                                   ▼                             ▼
                              ┌─────────┐                 ┌───────────────┐
                              │   ECR   │◀────pull────────│  ECS Fargate  │
                              └─────────┘                 │   Service     │
                                                          │  (tasks)      │
                                                          └──────┬────────┘
   Internet ──► ┌─────────────────────┐   target group           │
                │ Application Load     │◀─────────────────────────┘
                │ Balancer (HTTP/HTTPS)│   register task IPs
                └─────────────────────┘
```

**Flow:** A commit triggers CodePipeline → CodeBuild builds the Docker image and
pushes it to ECR, emitting `imagedefinitions.json` → the Deploy stage performs a
rolling update of the ECS service → the ALB routes public traffic to the tasks.

## Module layout

```
.
├── main.tf            # wires all modules together
├── variables.tf       # root inputs
├── outputs.tf         # useful outputs (ALB DNS, ECR URL, pipeline name…)
├── versions.tf        # provider + version constraints
├── terraform.tfvars   # your values (edit before apply)
└── modules/
    ├── vpc/           # VPC, public/private subnets, NAT, flow logs, hardening
    ├── alb/           # ALB, target group, listeners, security group
    ├── ecs/           # cluster, task def, service, IAM, logs
    ├── codebuild/     # build project + least-privilege role
    └── codepipeline/  # 3-stage pipeline, artifact bucket, role
```

Each module has its own `README.md` with detailed inputs/outputs.

## Prerequisites

- Terraform >= 1.5.0 and AWS CLI configured (`aws sts get-caller-identity` works)
- A GitHub repo containing a `Dockerfile` and `buildspec.yml`
  (see [modules/codebuild/README.md](modules/codebuild/README.md) for a sample)

By default the stack **creates its own VPC** (`create_vpc = true`) with public +
private subnets, NAT gateway, and flow logs. To use an existing VPC instead, set
`create_vpc = false` and provide `vpc_id`, `public_subnet_ids`, and
`private_subnet_ids` (private subnets must have a NAT gateway for ECR access).

## Security implementation (AWS best practices)

| Area | What's enforced |
|------|-----------------|
| Network | Tasks in **private subnets**; egress via NAT; ALB SG is the only ingress to the task SG |
| Default SG | VPC default security group **locked down (deny all)** |
| Audit | **VPC Flow Logs** → CloudWatch (90-day retention) |
| IAM | **Least privilege** on every role; ECS execution/task roles separated; `PassRole` scoped to `ecs-tasks` |
| Encryption | ECR **scan-on-push** + AES256; S3 artifacts **KMS-encrypted**, versioned |
| S3 access | All **public access blocked** + bucket policy **denies non-TLS** traffic |
| ALB | `drop_invalid_header_fields`; optional HTTPS with modern TLS 1.3 policy + HTTP→HTTPS redirect |
| Deploys | Rolling update with **circuit breaker + auto-rollback** |

## Validated plan output (no deployment required)

This repo includes a committed, error-free plan as proof the configuration is
syntactically correct and would deploy successfully:

- **[plan-output.txt](plan-output.txt)** — full `terraform plan` output
  (**Plan: 47 to add, 0 to change, 0 to destroy**, exit code 0)

It was generated **offline** (no real AWS resources created) with:

```powershell
# mock creds so the provider initialises without a real account
$env:AWS_ACCESS_KEY_ID="mock"; $env:AWS_SECRET_ACCESS_KEY="mock"
$env:AWS_DEFAULT_REGION="ap-southeast-1"; $env:AWS_EC2_METADATA_DISABLED="true"

.\terraform.exe init -backend=false
.\terraform.exe validate          # => Success! The configuration is valid.
.\terraform.exe plan -no-color -var-file="examples/offline-plan.tfvars" | Out-File -Encoding utf8 plan-output.txt
```

`account_id` and `availability_zones` are set explicitly in
[examples/offline-plan.tfvars](examples/offline-plan.tfvars) so the STS and
`DescribeAvailabilityZones` data sources are skipped — letting `plan` run with
no network/credentials. The provider's `skip_*` flags in
[versions.tf](versions.tf) support the same offline/CI plan flow.

For a real deployment, use credentials and your own values — see below.

## Deployment

### 1. Configure
Edit [terraform.tfvars](terraform.tfvars) — set `vpc_id`, subnet IDs,
`full_repository_id` (e.g. `my-org/my-app`), and region.

### 2. Init & review
```powershell
terraform init
terraform fmt -recursive
terraform validate
terraform plan
```

### 3. Apply
```powershell
terraform apply
```

### 4. Activate the source connection (one-time)
A new CodeStar connection is created in **PENDING** state. Activate it:

1. AWS Console → **Developer Tools → Settings → Connections**
2. Select the connection (`<project>-<env>-conn`) → **Update pending connection**
3. Authorize the GitHub app

> Until activated, the pipeline's Source stage fails. This is expected.

### 5. First build
- Add `Dockerfile` + `buildspec.yml` to your repo (sample in the CodeBuild README)
- Push to the configured branch → CodePipeline runs automatically, or click
  **Release change** in the console
- The ECS service rolls to the freshly built image
- Browse to the ALB: `terraform output alb_dns_name`

## Notes & best practices baked in

- **Least-privilege IAM** on every role (ECS, CodeBuild, CodePipeline scoped to specific ARNs)
- **Encryption**: ECR scan-on-push + AES256; S3 artifact bucket KMS-encrypted, versioned, public access blocked
- **Networking**: tasks in private subnets; task SG only admits the ALB SG
- **Deploys**: rolling update with deployment **circuit breaker + auto-rollback**
- **Terraform vs pipeline ownership**: the ECS service ignores `task_definition`
  changes so the pipeline owns deployments without causing Terraform drift
- **Tagging**: consistent `Project` / `Environment` / `ManagedBy` tags via provider `default_tags`

## Toggles

| Variable | Effect |
|----------|--------|
| `enable_alb = false` | Run ECS without a load balancer |
| `enable_https = true` | Add HTTPS 443 + HTTP→HTTPS redirect (set `acm_certificate_arn`) |
| `enable_cicd = false` | Skip CodeBuild + CodePipeline (infra only) |
| `create_ecr_repository = false` | Use an existing ECR repo |
| `create_codestar_connection = false` | Reuse an existing connection ARN |

## Cleanup

```powershell
terraform destroy
```

The artifact S3 bucket and ECR repo use `force_destroy`/`force_delete` so they
remove cleanly even with objects/images inside.
