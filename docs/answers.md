# NewsNow — Exercise Answers (AWS)

## 1. Proposed architecture

### Diagram

![NewsNow AWS architecture](../assets/architecture.png)

*Source: [assets/architecture.png](../assets/architecture.png) (draw.io export). Asset index: [assets/README.md](../assets/README.md).*

The diagram is organized in four columns inside **AWS Cloud**:

| Column | What it shows |
|--------|----------------|
| **Edge** | Global entry for **readers** only: Edge Location → CloudFront in front of the public static app (staging/prod). |
| **FrontEnd** | Two React static apps on **S3**, each behind **CloudFront**: Public (viral traffic) and Admin (CMS). Admins connect to CloudFront directly, not through the extra Edge layer. |
| **API** | **API Gateway** → **Lambda (Node.js)**; browsers call `FETCH API` (public) and `CRUD API` (admin). |
| **DB** | **DynamoDB** for articles; Lambda accesses the table via **IAM** (no VPC in this MVP). |
| **Monitoring** | **CloudWatch** (logs/metrics) and **X-Ray** (tracing on Lambda). |

> Represents **staging/prod**. In **dev**, the extra CloudFront edge distribution and API Gateway are omitted — the React apps use S3/CloudFront directly and the frontend calls Lambda via **Function URL** (`enable_api_gateway = false`, `enable_cloudfront_edge = false`).

### Dev vs staging/prod: API exposure

| Environment | API exposure | Terraform |
|-------------|--------------|-----------|
| **dev** | Direct Lambda Function URL | `enable_api_gateway = false` |
| **staging / prod** | API Gateway invoke URL | `enable_api_gateway = true` |

**Why this difference:**

- **Dev** — API Gateway adds cost and an extra hop while the API is still being built. Connecting the frontend directly to the Lambda Function URL simplifies local testing, debugging, and iterative deploys. Lambda on-demand scaling already handles unpredictable load without extra configuration.
- **Staging / prod** — Mirrors the production path: clients → API Gateway → Lambda. API Gateway provides throttling, usage plans, optional caching (REST API in prod), and a stable URL independent of the Lambda revision. Staging validates that integration before prod.

In Terraform, the `api_url` output returns the correct public URL per environment; `lambda_function_url` always exposes the direct Lambda URL (useful for debugging in any environment).

### Decision process

1. **Managed serverless first** — The brief asks to maximize PaaS. S3, CloudFront, Lambda, API Gateway, and DynamoDB avoid managing EC2, patching, and Kubernetes clusters in an MVP.
2. **Separate frontends** — Two S3 + CloudFront stacks (public vs admin) let each surface scale, deploy, and be secured independently. Admin can use Amazon Cognito + CloudFront/Lambda@Edge or Amplify Hosting auth without exposing the CMS on the same origin as the viral public site.
3. **Serverless API with AWS Lambda** — Node.js on Lambda fits the requested stack and viral spikes: automatic concurrency scaling and pay-per-invocation. Provisioned concurrency in staging/prod reduces cold starts (equivalent to Azure Functions Elastic Premium).
4. **API Gateway as gateway** — Exposes the REST API uniformly, enables rate limiting, versioning, and response caching (REST API stage cache in prod). Direct equivalent to Azure API Management.
5. **DynamoDB** — Key-value/document model ideal for news articles; on-demand capacity scales automatically; **global tables** support multi-region replication in production.
6. **CloudFront for massive read traffic** — Spikes come from the public site and influencers. CloudFront caches static assets at the edge and reduces load on S3. An optional **second** CloudFront distribution (edge module) in staging/prod mirrors Azure Front Door sitting in front of the public static origin. Admin is not placed behind the edge distribution in this design.
7. **Observability from day one** — CloudWatch Logs and AWS X-Ray (Lambda tracing enabled) help detect bottlenecks before and during a spike.

**Nice to have (not in Terraform MVP):** custom domains via **Amazon Route 53** — hosted zone + alias records pointing to CloudFront (public/admin) and API Gateway (API), with ACM certificates in `us-east-1` for CloudFront. Today the stack uses default `*.cloudfront.net` and `execute-api` URLs.

---

## 2. Terraform implementation

Infrastructure lives under `terraform/` with reusable modules and separate environments:

| Path | Purpose |
|------|---------|
| `terraform/modules/newsnow-stack` | Orchestrates all resources |
| `terraform/modules/static-site` | Public and admin React apps (S3 + CloudFront) |
| `terraform/modules/lambda-api` | Serverless Node.js API (AWS Lambda) |
| `terraform/modules/api-gateway` | API Gateway in front of Lambda |
| `terraform/modules/dynamodb` | Articles table |
| `terraform/modules/cloudfront-edge` | Optional CDN in front of public site |
| `terraform/modules/monitoring` | CloudWatch Logs + X-Ray sampling |
| `terraform/environments/dev` | On-demand Lambda, no API Gateway |
| `terraform/environments/staging` | Provisioned concurrency + HTTP API + edge CDN |
| `terraform/environments/prod` | Higher concurrency + REST API + DynamoDB global table |

Deploy:

```bash
# Verify init + validate (+ plan if AWS credentials are available)
./scripts/terraform-verify.sh

# Deploy dev
cd terraform/environments/dev
cp terraform.tfvars.example terraform.tfvars   # if missing
terraform init && terraform apply
```

Networks are open per the exercise brief; focus is on resource creation, not IAM least-privilege hardening.

> **Note — Remote Terraform state:** not part of the application architecture. It is where Terraform stores the inventory of created resources (`terraform.tfstate`). On AWS use **S3 + DynamoDB** for state storage and locking. Remote backend blocks are commented out in each `environments/*/main.tf`; state stays local by default until enabled.

---

## 3. Handling massive traffic

| Layer | Mechanism |
|-------|-----------|
| **Public site** | CloudFront caches HTML/JS/CSS/images at global edge; S3 origin scales without capacity planning |
| **API** | Lambda **auto-scales concurrency** on demand; provisioned concurrency in staging/prod reduces cold starts |
| **API gateway** | API Gateway throttling and (REST API in prod) stage caching for GET responses; shields Lambda from bursts |
| **Database** | DynamoDB **on-demand** or provisioned with Application Auto Scaling; partition key `categoryId` spreads hot articles |
| **Resilience** | DynamoDB global tables (primary + replica region in prod); CloudFront origin health checks |
| **Operations** | CloudWatch metrics/alarms on latency, 5xx errors, Lambda throttles, DynamoDB throttled requests |
| **Future** | ElastiCache (Redis) for trending articles; DAX for hot reads *(see note below)* |

Peak flow: 80–90% of read traffic is served from CloudFront; the API scales via Lambda + API Gateway; DynamoDB absorbs throughput spikes on on-demand mode.

> **Note — ElastiCache:** mentioned as a future evolution, **not deployed** in current Terraform. Add it if specific articles (e.g. influencer trending) saturate DynamoDB despite on-demand scaling. Pattern: cache hot reads in Redis with a short TTL and keep DynamoDB as source of truth.

---

## 4. Tools to automate infrastructure deployment

Viable options (choose based on team maturity):

### Option A — GitHub Actions + Terraform (recommended for MVP)

| Pros | Cons |
|------|------|
| Native integration if code is already on GitHub | Must manage OIDC/secrets and remote state |
| Simple YAML pipelines (`plan` on PR, `apply` on main) | Less “enterprise” than full AWS CodePipeline |
| Large action ecosystem (`hashicorp/setup-terraform`, `aws-actions/configure-aws-credentials`) | |

**When:** small/medium teams, GitHub repo, unified CI/CD with application code.

---

### Option B — AWS CodePipeline + CodeBuild + Terraform

| Pros | Cons |
|------|------|
| Deep AWS integration (IAM OIDC, S3 state, Parameter Store) | More initial setup |
| Manual approval gates between stages (dev → prod) | Pipeline cost per execution |
| Good fit when AWS is already the standard platform | |

**When:** NewsNow standardizes on AWS-native CI/CD and wants formal approval gates.

---

### Option C — Terraform Cloud / HCP Terraform

| Pros | Cons |
|------|------|
| Managed remote state, locking, and runs | Cost per seats/runs |
| Policy as Code (Sentinel/OPA) | Dependency on HashiCorp SaaS |
| Plan UI and audit trail | |

**When:** multiple teams share Terraform modules and centralized governance is required.

---

### Recommendation for NewsNow

**GitHub Actions** (infra) + **S3 sync / Amplify Hosting** (frontends) + **`aws-actions/aws-lambda-deploy`** (API):

1. PR → `terraform plan` + review.
2. Merge to `main` → `terraform apply` to **dev**.
3. Promote to **staging** → pre-prod validation (CloudFront edge, API Gateway, provisioned concurrency).
4. Tag/release → `terraform apply` to **prod** with manual approval.
5. State in S3 with DynamoDB locking.

Minimal reference pipeline:

```yaml
# .github/workflows/terraform.yml (skeleton)
on:
  pull_request:
    paths: ['terraform/**']
  push:
    branches: [main]
    paths: ['terraform/**']

permissions:
  id-token: write
  contents: read

jobs:
  terraform:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: ${{ secrets.AWS_ROLE_ARN }}
          aws-region: eu-west-1
      - run: terraform init
        working-directory: terraform/environments/dev
      - run: terraform plan
        working-directory: terraform/environments/dev
```

---

## Suggested next steps

Lista de mejoras futuras (checklist para después del MVP):

- [x] Architecture diagram — [assets/architecture.png](../assets/architecture.png)
- [ ] Pick CI/CD option (Section 4) and implement pipeline
- [ ] Configure remote S3 + DynamoDB backend for state
- [ ] Add Cognito auth on admin static site / Amplify
- [ ] Deploy Node.js code to Lambda via CI/CD
- [ ] Replace Lambda placeholder zip with real application artifact
- [ ] **Route 53** — hosted zone + records (`www`, `admin`, `api`) → CloudFront / API Gateway; ACM certs (nice to have)
