# AWS Native Three-Tier Project

This repository contains a production-style AWS native three-tier infrastructure using Terraform.

## Architecture

### Request Flow

```text
User
  -> Route 53
  -> CloudFront
  -> AWS WAF
  -> Application Load Balancer
  -> ECS Fargate Web/App Tier
  -> RDS MySQL Private Database
```

### Async/Event Flow

```text
Application
  -> SQS Queue
  -> Lambda Worker
  -> SNS Topic
```

### Observability and Audit Flow

```text
ECS + Lambda + ALB
  -> CloudWatch Logs, Metrics, Alarms

AWS Account Activity
  -> CloudTrail
  -> S3 Audit Bucket
```

## AWS Services Used

| Service | Purpose |
|---|---|
| VPC | Isolated network foundation |
| Public Subnets | ALB, NAT Gateway |
| Private Subnets | ECS application tier |
| Database Subnets | RDS private database tier |
| Internet Gateway | Public internet entry/exit |
| NAT Gateway | Private subnet outbound internet |
| IAM | Least-privilege roles for ECS and Lambda |
| ALB | Layer 7 traffic routing |
| ECS Fargate | Containerized app runtime |
| Auto Scaling | ECS service scaling based on CPU |
| RDS MySQL | Relational database layer |
| SQS | Async queue processing |
| SNS | Notification topic |
| Lambda | Serverless background worker |
| API Gateway | HTTP API endpoint for Lambda |
| CloudFront | CDN edge layer |
| WAF | Managed web protection rules |
| CloudWatch | Logs, metrics, alarms |
| CloudTrail | AWS API activity auditing |
| S3 | CloudTrail audit log storage |
| Route 53 | Optional DNS alias record |

## Folder Structure

```text
.
├── provider.tf
├── backend.tf
├── variables.tf
├── terraform.tfvars.example
├── main.tf
├── vpc.tf
├── security.tf
├── iam.tf
├── alb.tf
├── ecs.tf
├── rds.tf
├── messaging.tf
├── lambda.tf
├── api_gateway.tf
├── waf_cloudfront.tf
├── cloudwatch.tf
├── cloudtrail.tf
├── route53.tf
├── outputs.tf
├── lambda/index.js
├── scripts/package-lambda.sh
└── docs/
    ├── aws-3tier-flowchart.mmd
    └── terraform-flowchart.mmd
```

## Prerequisites

Install these tools locally:

```bash
terraform -version
aws --version
zip -v
```

Configure AWS credentials:

```bash
aws configure
```

Recommended AWS region for India:

```text
ap-south-1
```

## Setup Steps

### 1. Copy variable file

```bash
cp terraform.tfvars.example terraform.tfvars
```

Update this value in `terraform.tfvars`:

```hcl
db_password = "UseStrongPasswordHere123!"
```

### 2. Package Lambda

```bash
./scripts/package-lambda.sh
```

This creates:

```text
lambda.zip
```

### 3. Initialize Terraform

```bash
terraform init
```

### 4. Format and validate

```bash
terraform fmt
terraform validate
```

### 5. Preview resources

```bash
terraform plan
```

### 6. Create infrastructure

```bash
terraform apply
```

Type `yes` when Terraform asks for confirmation.

## Terraform State

Terraform state is generated automatically after `terraform apply`.

Local state file:

```text
terraform.tfstate
```

For a real team or production setup, use S3 remote backend with DynamoDB locking. The `backend.tf` file contains a ready-to-update backend block.

Do not commit these files:

```text
terraform.tfstate
terraform.tfstate.backup
.terraform/
terraform.tfvars
lambda.zip
```

## Terraform Workflow

```text
terraform init
  -> terraform fmt
  -> terraform validate
  -> terraform plan
  -> terraform apply
  -> terraform.tfstate generated/updated
```

## Flowchart Files

Architecture flowchart:

```text
docs/aws-3tier-flowchart.mmd
```

Terraform workflow flowchart:

```text
docs/terraform-flowchart.mmd
```

You can open these files in any Mermaid-supported editor.

## Important Notes

1. RDS is deployed in private database subnets only.
2. ECS tasks run in private subnets.
3. ALB is the only public entry point before CloudFront.
4. WAF is associated with ALB.
5. CloudTrail logs account-level API activity into an encrypted S3 bucket.
6. The example container image is Nginx. Replace it with your own ECR image for real application deployment.
7. Route 53 is optional. Enable it only when you have a hosted zone.

## Destroy Infrastructure

To delete all created resources:

```bash
terraform destroy
```

Type `yes` when Terraform asks for confirmation.

## Suggested Production Enhancements

- Use ACM certificate for HTTPS on ALB and CloudFront
- Store DB credentials in AWS Secrets Manager
- Use ECR for private Docker images
- Add CI/CD using GitHub Actions, GitLab CI, Jenkins, or CodePipeline
- Add dashboards in CloudWatch or Grafana
- Enable RDS Multi-AZ for production
- Add AWS Backup for database backup strategy
- Add separate dev, staging, and prod workspaces
