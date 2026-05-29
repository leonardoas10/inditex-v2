# NewsNow — AWS Cloud Engineering Challenge

Solution for the **Cloud Engineer practical test case**: an AWS PaaS/serverless MVP for a newspaper platform that must survive viral traffic spikes.

## Summary

NewsNow needs a public React site, an authenticated admin React app, and a Node.js REST API backed by a scalable database. This repository delivers a **modular Terraform stack** (dev, staging, prod), written answers to all four exercise questions, and a verification script to run `init`, `validate`, and `plan`.

The original challenge brief is in [docs/exercise.md](docs/exercise.md).

## Goals

- Maximize **AWS managed / serverless** — no EC2 fleet for the MVP.
- Support **unpredictable traffic spikes** (influencer-driven read traffic).
- Keep **infrastructure as code** modular and environment-aware.
- Separate **public** and **admin** surfaces for security and independent scaling.
- Document **architecture decisions** and **deployment automation** options clearly.

## What we achieve

| Deliverable | Location |
|-------------|----------|
| Architecture diagram + decision rationale | [assets/architecture.png](assets/architecture.png) + [docs/answers.md](docs/answers.md) — Section 1 |
| Terraform modules + 3 environments | [terraform/](terraform/) — see [terraform/README.md](terraform/README.md) |
| High-traffic strategy | [docs/answers.md](docs/answers.md) — Section 3 |
| CI/CD automation options | [docs/answers.md](docs/answers.md) — Section 4 |
| Terraform verification script | [scripts/terraform-verify.sh](scripts/terraform-verify.sh) |

**AWS services provisioned:** S3 + CloudFront (×2 static sites), AWS Lambda, API Gateway, DynamoDB, CloudFront edge (staging/prod public site), CloudWatch Logs, X-Ray.

## Architecture

![NewsNow AWS architecture](assets/architecture.png)

Four-column topology (**Edge → FrontEnd → API → DB**, with **Monitoring** across the stack): readers hit optional Edge CDN then the public React app on S3/CloudFront; editors use a separate admin app on its own CloudFront distribution; both frontends call API Gateway → Lambda → DynamoDB. Full legend and flows: [assets/README.md](assets/README.md). Rationale and dev differences: [docs/answers.md — Section 1](docs/answers.md#1-proposed-architecture).

## Answers to the exercise questions

| # | Question | Answer |
|---|----------|--------|
| 1 | Architecture diagram + thought process | [docs/answers.md — Section 1](docs/answers.md#1-proposed-architecture) |
| 2 | Terraform on AWS | [terraform/](terraform/) + [docs/answers.md — Section 2](docs/answers.md#2-terraform-implementation) |
| 3 | Handling massive traffic | [docs/answers.md — Section 3](docs/answers.md#3-handling-massive-traffic) |
| 4 | Infrastructure deployment automation | [docs/answers.md — Section 4](docs/answers.md#4-tools-to-automate-infrastructure-deployment) |

## Quick start

Verify Terraform (no AWS account required for validate):

```bash
./scripts/terraform-verify.sh --validate-only
```

Full check including `plan` (requires `aws configure` or env credentials):

```bash
./scripts/terraform-verify.sh dev
```

See [terraform/README.md](terraform/README.md) for environment details and apply instructions.

## Repository structure

```text
├── assets/
│   └── architecture.png   # AWS architecture diagram (draw.io export)
├── docs/
│   ├── exercise.md        # Challenge brief (AWS variant)
│   └── answers.md         # Written answers (Q1, Q3, Q4 + TF overview)
├── scripts/
│   └── terraform-verify.sh
├── terraform/
│   ├── environments/      # dev, staging, prod
│   └── modules/
└── README.md
```

## Azure → AWS mapping (v1 → v2)

| Azure (inditex-spain) | AWS (inditex-spain-v2) |
|-----------------------|-------------------------|
| Resource Group | Tags + single region (no RG equivalent) |
| Static Web Apps | S3 + CloudFront |
| Azure Functions | AWS Lambda |
| API Management | API Gateway (HTTP / REST) |
| Cosmos DB | DynamoDB |
| Azure Front Door | CloudFront (edge distribution) |
| Log Analytics + App Insights | CloudWatch Logs + X-Ray |
