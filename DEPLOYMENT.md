# Deployment — React-Landing-Page-Template-1773954538

## 🚀 Live URL

**https://d2loclybmb1x0e.cloudfront.net**

---

## Stack Outputs

| Resource | Value |
|----------|-------|
| **CloudFront URL** | `https://d2loclybmb1x0e.cloudfront.net` |
| **CloudFront Distribution ID** | `E3HJKWWJ17G6IO` |
| **S3 Bucket** | `react-landing-page-template-1773954538` |
| **CDK Stack** | `React-Landing-Page-Template-1773954538` |
| **Stack Status** | `CREATE_COMPLETE` |
| **AWS Account** | `472069242503` |
| **Deployed Files** | 92 |

---

## Deployment Summary

| Property | Value |
|----------|-------|
| **Deployment ID** | `React-Landing-Page-Template-1773954538` |
| **Framework** | Create React App |
| **Package Manager** | yarn 1.22.22 |
| **Build Output** | `build/` |
| **Node.js Version** | v18.20.8 |
| **AWS CLI Version** | aws-cli/2.34.9 |
| **CDK Version** | 2.1111.0 |
| **Stack Created** | 2026-03-19T21:22:42Z |

---

## Quick Commands

### View live site
```bash
open https://d2loclybmb1x0e.cloudfront.net
# or
curl -I https://d2loclybmb1x0e.cloudfront.net
```

### Rebuild & redeploy
```bash
# Install dependencies
NODE_OPTIONS="" node /usr/lib/node_modules/yarn/bin/yarn.js install

# Build the app
NODE_OPTIONS="" node /usr/lib/node_modules/yarn/bin/yarn.js build

# Sync static assets (long-lived cache)
aws s3 sync build/ s3://react-landing-page-template-1773954538 --delete \
  --cache-control "max-age=31536000,public" \
  --exclude "index.html"

# Upload index.html with no-cache headers
aws s3 cp build/index.html s3://react-landing-page-template-1773954538/index.html \
  --cache-control "no-cache,no-store,must-revalidate"

# Invalidate CloudFront cache
aws cloudfront create-invalidation \
  --distribution-id E3HJKWWJ17G6IO \
  --paths "/*"
```

### Inspect S3 bucket contents
```bash
aws s3 ls s3://react-landing-page-template-1773954538 --recursive
```

### Check CloudFront distribution status
```bash
aws cloudfront get-distribution \
  --id E3HJKWWJ17G6IO \
  --query 'Distribution.{Status:Status,DomainName:DomainName}'
```

### View CloudFormation stack outputs
```bash
aws cloudformation describe-stacks \
  --stack-name React-Landing-Page-Template-1773954538 \
  --query 'Stacks[0].Outputs'
```

### Tear down (destroy stack)
```bash
NODE_OPTIONS="" node /usr/lib/node_modules/aws-cdk/bin/cdk destroy \
  React-Landing-Page-Template-1773954538
```

---

## Environment Notes

> ⚠️ The `NODE_OPTIONS` env var in this environment is pre-set to load an OpenTelemetry preload
> module that is **not installed**, which causes bare `node`, `yarn`, and `cdk` invocations to fail.
> **Prefix all Node-based commands with `NODE_OPTIONS=""`** to clear the preload.
