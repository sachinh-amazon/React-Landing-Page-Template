# Deployment Plan — React-Landing-Page-Template-1773954538

## Overview
- **Deployment ID:** React-Landing-Page-Template-1773954538
- **Repository:** React-Landing-Page-Template
- **Target:** AWS S3 + CloudFront
- **Plan Updated:** 2025-03-19

---

## Detected Configuration

| Property | Value |
|----------|-------|
| Framework | create-react-app |
| Package Manager | yarn (v1.22.22 via `/usr/lib/node_modules/yarn/bin/yarn.js`) |
| Build Command | `NODE_OPTIONS="" node /usr/lib/node_modules/yarn/bin/yarn.js build` |
| Output Directory | `build/` |
| Base Path | `/` |
| Node.js Version | v18.20.8 |
| npm Version | 10.8.2 (via `/usr/lib/node_modules/npm/bin/npm-cli.js`) |
| AWS CLI Version | aws-cli/2.34.9 |
| CDK Version | 2.1111.0 (via `/usr/lib/node_modules/aws-cdk/bin/cdk`) |
| AWS Account ID | 472069242503 |

### ⚠️ Environment Notes
- The `NODE_OPTIONS` env var is pre-set to load an OpenTelemetry preload module that is **not installed**, causing bare `node`, `yarn`, `cdk`, and `npm` invocations to fail.
- **Workaround:** prefix all Node-based commands with `NODE_OPTIONS=""` to clear the preload.
- `/usr/local/bin/yarn` and `/usr/local/bin/cdk` are broken stubs; use the full paths via `node` directly.

---

## Resource Naming

| Resource | Name |
|----------|------|
| S3 Bucket | `react-landing-page-template-1773954538` |
| CDK Stack | `React-Landing-Page-Template-1773954538` |
| CloudFront Distribution | Tied to above S3 bucket (assigned by CDK) |

---

## Deployment Steps

| # | Step | Status | Notes |
|---|------|--------|-------|
| 1 | Create deployment plan | ✅ Complete | Initialized `DEPLOYMENT_PLAN.md` |
| 2 | Detect build config | ✅ Complete | CRA, yarn, output: `build/` |
| 3 | Check prerequisites | ✅ Complete | Node v18.20.8, AWS CLI 2.34.9, CDK 2.1111.0, yarn 1.22.22 |
| 4 | Revisit / update deployment plan | ✅ Complete | This file updated with detected config & env notes |
| 5 | Install dependencies | ⬜ Pending | `NODE_OPTIONS="" node /usr/lib/node_modules/yarn/bin/yarn.js install` |
| 6 | Build application | ⬜ Pending | `NODE_OPTIONS="" node /usr/lib/node_modules/yarn/bin/yarn.js build` |
| 7 | Deploy CDK stack (S3 + CloudFront) | ⬜ Pending | `NODE_OPTIONS="" node /usr/lib/node_modules/aws-cdk/bin/cdk deploy` |
| 8 | Upload build artifacts to S3 | ⬜ Pending | `aws s3 sync build/ s3://react-landing-page-template-1773954538 --delete` |
| 9 | Invalidate CloudFront cache | ⬜ Pending | `aws cloudfront create-invalidation --paths "/*"` |
| 10 | Validate deployment | ⬜ Pending | Confirm CloudFront URL returns HTTP 200 |

---

## Status Legend
- ⬜ Pending
- ⏳ In Progress
- ✅ Complete
- ❌ Failed

---

## Key Commands (with NODE_OPTIONS fix)

```bash
# Install dependencies
NODE_OPTIONS="" node /usr/lib/node_modules/yarn/bin/yarn.js install

# Build the app
NODE_OPTIONS="" node /usr/lib/node_modules/yarn/bin/yarn.js build

# CDK bootstrap (if needed)
NODE_OPTIONS="" node /usr/lib/node_modules/aws-cdk/bin/cdk bootstrap aws://472069242503/us-east-1

# CDK deploy
NODE_OPTIONS="" node /usr/lib/node_modules/aws-cdk/bin/cdk deploy React-Landing-Page-Template-1773954538

# Upload to S3
aws s3 sync build/ s3://react-landing-page-template-1773954538 --delete --cache-control "max-age=31536000,public" --exclude "index.html"
aws s3 cp build/index.html s3://react-landing-page-template-1773954538/index.html --cache-control "no-cache,no-store,must-revalidate"

# Invalidate CloudFront cache
aws cloudfront create-invalidation --distribution-id <DISTRIBUTION_ID> --paths "/*"
```

---

## Results (populated during deployment)

| Resource | Value |
|----------|-------|
| S3 Bucket | TBD |
| CloudFront Distribution ID | TBD |
| CloudFront URL | TBD |
| Build Output Directory | `build/` |
| Deployed File Count | TBD |
