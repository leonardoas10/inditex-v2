# NewsNow — Terraform Infrastructure (AWS)

Modular AWS infrastructure for the NewsNow MVP: public React app, admin React app, serverless Node.js API (Lambda + API Gateway), DynamoDB, monitoring, and optional CloudFront edge CDN.

**Architecture diagram:** [../assets/architecture.png](../assets/architecture.png) — see [../docs/answers.md §1](../docs/answers.md#1-proposed-architecture) for column layout and dev vs staging/prod differences.

## Structure

```text
terraform/
├── environments/
│   ├── dev/                 # On-demand Lambda, direct Function URL
│   ├── staging/             # Provisioned concurrency + HTTP API + edge CDN
│   └── prod/                # Higher concurrency + REST API + DynamoDB global table
├── modules/
│   ├── monitoring/          # CloudWatch Logs + X-Ray sampling
│   ├── dynamodb/            # News articles table
│   ├── lambda-api/          # Node.js REST API (AWS Lambda)
│   ├── api-gateway/         # API Gateway in front of Lambda
│   ├── static-site/         # React static sites (S3 + CloudFront)
│   ├── cloudfront-edge/     # Extra CDN layer (optional)
│   ├── waf/                 # AWS WAF (CloudFront + regional)
│   ├── cognito/             # Admin User Pool + hosted UI
│   └── newsnow-stack/       # Composition of all modules
└── README.md
```

## Resources per environment

| Component | Dev | Staging | Prod |
|-----------|-----|---------|------|
| Public React app | S3 + CloudFront (PriceClass_100) | S3 + CloudFront (PriceClass_200) | S3 + CloudFront (PriceClass_All) |
| Admin React app | S3 + CloudFront (PriceClass_100) | S3 + CloudFront (PriceClass_200) | S3 + CloudFront (PriceClass_All) |
| Node.js API | Lambda on-demand | Lambda + provisioned concurrency (1) | Lambda + provisioned concurrency (2) |
| API gateway | Lambda Function URL | API Gateway HTTP API | API Gateway REST API + cache |
| Database | DynamoDB on-demand | DynamoDB on-demand | DynamoDB on-demand + global table replica |
| CDN edge | Direct CloudFront URL | CloudFront edge distribution | CloudFront edge distribution |
| WAF | — | CloudFront + API Gateway | CloudFront + API Gateway |
| Admin auth | — | Cognito User Pool + hosted UI | Cognito User Pool + hosted UI |
| Observability | CloudWatch, 30-day retention | CloudWatch, 60-day | CloudWatch, 90-day |

## Verify locally

From the repository root:

```bash
./scripts/terraform-verify.sh
```

Runs `terraform init`, `validate`, and `plan` for **dev**, **staging**, and **prod**. Use `--validate-only` if AWS credentials are not configured. Plan requires valid AWS credentials and `aws_region` in each environment's `terraform.tfvars`.

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.5
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) configured (`aws configure` or environment variables)
- An AWS account with permissions to create the resources in this stack

## Quick start (dev)

```bash
cd terraform/environments/dev
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your aws_region if needed

terraform init
terraform plan
terraform apply
```

## Quick start (staging)

```bash
cd terraform/environments/staging
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

## Quick start (prod)

```bash
cd terraform/environments/prod
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

## Remote state (recommended for teams)

Uncomment the `backend "s3"` block in each environment `main.tf` and create an S3 bucket + DynamoDB lock table before the first `terraform init -migrate-state`.

## Scaling levers

- **API**: `lambda_memory_size`, `lambda_provisioned_concurrency`, `enable_api_gateway`, `api_gateway_type` (`HTTP` vs `REST`)
- **Database**: `dynamodb_billing_mode`, `dynamodb_read_capacity` / `dynamodb_write_capacity` (provisioned), `dynamodb_replica_region` (global tables)
- **Static sites**: `static_site_tier` (`basic` vs `standard` CloudFront price class)
- **Edge traffic**: `enable_cloudfront_edge` (staging and prod public site)
- **Security**: `enable_waf`, `enable_admin_cognito`, `admin_cognito_callback_urls`

Lambda **auto-scales** concurrency on demand; provisioned concurrency only reduces cold-start latency.

## Adding a new environment

1. Copy an existing folder under `environments/` (e.g. `staging`)
2. Adjust module inputs in `main.tf`
3. Set a unique `key` in the S3 backend block

## Notes

- Networks are open per exercise requirements (no VPC / private API in this MVP).
- Admin authentication uses **Cognito User Pool** + hosted UI; the admin React SPA handles login via OAuth/PKCE.
- Deploy React builds to S3 via CI/CD (`aws s3 sync` or Amplify Hosting).
- Deploy the Node.js API as a zip to Lambda (e.g. GitHub Actions + `aws lambda update-function-code`).
- Terraform ships a **placeholder** Lambda handler; replace with the real API artifact in CI/CD.
