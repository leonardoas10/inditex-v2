# Architecture assets

## `architecture.png`

Diagrama de arquitectura AWS para **NewsNow** (staging/prod), exportado desde draw.io.

![NewsNow AWS architecture](architecture.png)

### Columnas del diagrama

| Columna | Componentes | Terraform |
|---------|-------------|-----------|
| **Edge** | Edge Location → CloudFront (capa extra solo tráfico público) | `modules/cloudfront-edge` |
| **FrontEnd** | CloudFront → S3 Static Web App (Public / Admin) | `modules/static-site` (×2) |
| **API** | API Gateway → Lambda (Node.js) | `modules/api-gateway`, `modules/lambda-api` |
| **DB** | DynamoDB | `modules/dynamodb` |
| **Monitoring** | CloudWatch, X-Ray | `modules/monitoring` + logs/tracing en Lambda |

### Flujos principales

- **Users:** Edge → CloudFront → S3 público → `FETCH API` → API Gateway → Lambda → DynamoDB
- **Admins:** CloudFront (sin Edge) → S3 admin → `CRUD API` → API Gateway → Lambda → DynamoDB
- **Observabilidad:** Lambda → CloudWatch Logs; Lambda (y opcionalmente API GW) → X-Ray

### Referencias en el repo

- Rationale y diferencias dev: [docs/answers.md — Section 1](../docs/answers.md#1-proposed-architecture)
- README principal: [README.md](../README.md#architecture)
