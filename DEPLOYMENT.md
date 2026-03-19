# Deployment Summary

**Deployment ID:** React-Landing-Page-Template-1773952674
**Repository:** React-Landing-Page-Template
**Deployed:** 2025-03-19
**Status:** ✅ Live

---

## 🌐 Deployment URL

> **https://dwqaszdhemuj.cloudfront.net**

The application is served over HTTPS via CloudFront with global edge caching.

---

## 📦 Stack Outputs

| Output | Value |
|--------|-------|
| **CloudFront URL** | `https://dwqaszdhemuj.cloudfront.net` |
| **CloudFront Distribution ID** | `E22MEJTCSIQ9LS` |
| **S3 Bucket Name** | `react-landing-page-template-1773952674` |
| **CDK Stack Name** | `React-Landing-Page-Template-1773952674` |
| **Stack Status** | `CREATE_COMPLETE` |
| **S3 Object Count** | 92 files (2.9 MiB) |

---

## ⚡ Quick Commands

### View the live site
```bash
open https://dwqaszdhemuj.cloudfront.net
# or
curl -I https://dwqaszdhemuj.cloudfront.net
```

### Rebuild the application
```bash
yarn install
yarn build
```

### Re-upload assets to S3
```bash
aws s3 sync build/ s3://react-landing-page-template-1773952674 \
  --delete \
  --cache-control "public,max-age=31536000,immutable" \
  --exclude "index.html"

aws s3 cp build/index.html s3://react-landing-page-template-1773952674/index.html \
  --cache-control "no-cache,no-store,must-revalidate"
```

### Invalidate CloudFront cache
```bash
aws cloudfront create-invalidation \
  --distribution-id E22MEJTCSIQ9LS \
  --paths "/*"
```

### Check CloudFront distribution status
```bash
aws cloudfront get-distribution \
  --id E22MEJTCSIQ9LS \
  --query 'Distribution.Status' \
  --output text
```

### Describe CDK stack outputs
```bash
aws cloudformation describe-stacks \
  --stack-name React-Landing-Page-Template-1773952674 \
  --query 'Stacks[0].Outputs' \
  --output table
```

### Tear down all AWS resources
```bash
cd infra
npx cdk destroy React-Landing-Page-Template-1773952674
```

---

## 🏗️ Infrastructure Overview

| Resource | Type | Name / ID |
|----------|------|-----------|
| CDK Stack | CloudFormation Stack | `React-Landing-Page-Template-1773952674` |
| Static Asset Hosting | S3 Bucket | `react-landing-page-template-1773952674` |
| CDN / HTTPS | CloudFront Distribution | `E22MEJTCSIQ9LS` |

- **S3 bucket** is private; content is served exclusively through CloudFront.
- **CloudFront** is configured with SPA routing: 403/404 errors redirect to `index.html` (HTTP 200) to support React Router.
- **Cache policy:** Hashed static assets (`/static/*`) use long-lived immutable caching; `index.html` is served with `no-cache` to ensure fresh deployments propagate immediately.

---

## 🚀 Project Details

| Property | Value |
|----------|-------|
| Framework | Create React App (CRA) |
| React Version | 17.0.1 |
| Package Manager | yarn |
| Build Command | `yarn build` |
| Output Directory | `build/` |
| Node Compatibility | Node 14+ |
