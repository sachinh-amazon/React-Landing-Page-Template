# Deployment — React-Landing-Page-Template

**Deployment ID:** `React-Landing-Page-Template-1774171802`
**Deployed:** 2025-03-22
**Status:** ✅ Live

---

## 🌐 Deployment URL

```
https://d1c3fvfiem6m5g.cloudfront.net
```

---

## AWS Stack Outputs

| Output | Value |
|--------|-------|
| **CloudFront URL** | `https://d1c3fvfiem6m5g.cloudfront.net` |
| **CloudFront Distribution ID** | `ECU223KJ2WCUL` |
| **S3 Bucket Name** | `react-landing-page-template-1774171802` |
| **CDK Stack Name** | `React-Landing-Page-Template-1774171802` |
| **AWS Region** | `us-east-1` |
| **AWS Account** | `472069242503` |
| **Stack Status** | `CREATE_COMPLETE` |

### CloudFormation Stack ARN

```
arn:aws:cloudformation:us-east-1:472069242503:stack/React-Landing-Page-Template-1774171802/0624fad0-25d3-11f1-9a62-0affd6ee0943
```

---

## Infrastructure

- **Framework:** Create React App (CRA)
- **Package Manager:** `yarn`
- **Build Command:** `yarn build`
- **Output Directory:** `build/`
- **Hosting:** Amazon S3 (private) + CloudFront (HTTPS)
- **SPA Routing:** CloudFront error responses redirect 403/404 → `index.html` (HTTP 200)

---

## Quick Commands

### View live site
```bash
open https://d1c3fvfiem6m5g.cloudfront.net
# or
curl -I https://d1c3fvfiem6m5g.cloudfront.net
```

### Rebuild & redeploy (update content)
```bash
# 1. Install dependencies (if needed)
yarn install

# 2. Build the app
yarn build

# 3. Upload to S3
aws s3 sync build/ s3://react-landing-page-template-1774171802 \
  --delete \
  --cache-control "public, max-age=31536000, immutable" \
  --exclude "index.html"

aws s3 cp build/index.html s3://react-landing-page-template-1774171802/index.html \
  --cache-control "no-cache, no-store, must-revalidate"

# 4. Invalidate CloudFront cache
aws cloudfront create-invalidation \
  --distribution-id ECU223KJ2WCUL \
  --paths "/*"
```

### Check CloudFormation stack status
```bash
aws cloudformation describe-stacks \
  --stack-name React-Landing-Page-Template-1774171802 \
  --query 'Stacks[0].{Status:StackStatus,Updated:LastUpdatedTime}' \
  --output table
```

### Get all stack outputs
```bash
aws cloudformation describe-stacks \
  --stack-name React-Landing-Page-Template-1774171802 \
  --query 'Stacks[0].Outputs' \
  --output table
```

### List files in S3 bucket
```bash
aws s3 ls s3://react-landing-page-template-1774171802 --recursive --human-readable
```

### Tear down infrastructure (CDK destroy)
```bash
cd infra
npx cdk destroy React-Landing-Page-Template-1774171802
```

---

## Deployment Configuration

| Property | Value |
|----------|-------|
| React Version | `^17.0.1` |
| react-scripts | `^5.0.1` |
| Node.js | ≥ 14 |
| Build size | ~3.3 MB |

---

## Cache Strategy

| Asset Type | Cache-Control |
|------------|---------------|
| `index.html` | `no-cache, no-store, must-revalidate` |
| `static/js/*.js` | `public, max-age=31536000, immutable` |
| `static/css/*.css` | `public, max-age=31536000, immutable` |
| `static/media/*` | `public, max-age=31536000, immutable` |
