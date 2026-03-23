# Deployment Summary

**Deployment ID:** `React-Landing-Page-Template-1774260534`
**Deployed:** 2026-03-23
**Status:** ✅ Live

---

## 🌐 Deployment URL

```
https://dxdm9cfgroj9u.cloudfront.net
```

> The React Landing Page Template is served globally via Amazon CloudFront CDN.

---

## AWS Stack Outputs

| Output | Value |
|--------|-------|
| **CloudFront URL** | `https://dxdm9cfgroj9u.cloudfront.net` |
| **CloudFront Distribution ID** | `E37WQPHM8LKW3J` |
| **S3 Bucket Name** | `frontendstack-react-landing-pag-sitebucket397a1860-pnntdytkcfnd` |
| **CDK Stack Name** | `FrontendStack-React-Landing-Page-Template-1774260534` |
| **Stack Status** | `CREATE_COMPLETE` |
| **AWS Account** | `472069242503` |
| **AWS Region** | `us-east-1` |

---

## Infrastructure

| Resource | ID / Name |
|----------|-----------|
| CloudFormation Stack | `FrontendStack-React-Landing-Page-Template-1774260534` |
| S3 Bucket | `frontendstack-react-landing-pag-sitebucket397a1860-pnntdytkcfnd` |
| CloudFront Distribution | `E37WQPHM8LKW3J` |
| Files Uploaded | 92 objects (~2.9 MiB) |

---

## Build Configuration

| Property | Value |
|----------|-------|
| Framework | Create React App (CRA) |
| Package Manager | yarn |
| Build Command | `yarn install && yarn build` |
| Output Directory | `build/` |
| React Version | 17.0.1 |
| Node.js | v18.20.8 |

---

## Quick Commands

### View the live site
```
open https://dxdm9cfgroj9u.cloudfront.net
```

### Redeploy (build + sync + invalidate)
```bash
# 1. Install dependencies and build
yarn install && yarn build

# 2. Sync build output to S3
aws s3 sync build/ s3://frontendstack-react-landing-pag-sitebucket397a1860-pnntdytkcfnd \
  --delete \
  --region us-east-1

# 3. Invalidate CloudFront cache
aws cloudfront create-invalidation \
  --distribution-id E37WQPHM8LKW3J \
  --paths "/*"
```

### Describe the CloudFormation stack
```bash
aws cloudformation describe-stacks \
  --stack-name FrontendStack-React-Landing-Page-Template-1774260534 \
  --region us-east-1 \
  --query "Stacks[0].Outputs"
```

### Check CloudFront distribution status
```bash
aws cloudfront get-distribution \
  --id E37WQPHM8LKW3J \
  --query "Distribution.Status"
```

### Tear down all AWS resources
```bash
aws cloudformation delete-stack \
  --stack-name FrontendStack-React-Landing-Page-Template-1774260534 \
  --region us-east-1
```

---

## Notes

- The site is a **single-page application (SPA)**; CloudFront is configured to route 404 errors back to `index.html` with HTTP 200 for client-side routing.
- The S3 bucket is **private** — content is served exclusively through CloudFront via Origin Access Control (OAC).
- The contact form uses **emailjs-com** — no backend infrastructure is required.
