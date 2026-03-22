# Deployment Summary

**Deployment ID:** `React-Landing-Page-Template-1774211860`
**Repository:** React-Landing-Page-Template
**Deployed:** 2025-03-22
**Status:** ✅ Live

---

## 🌐 Deployment URL

**`https://d22a4b3pmt7ka3.cloudfront.net`**

---

## AWS Stack Outputs

| Output | Value |
|--------|-------|
| **CloudFront URL** | `https://d22a4b3pmt7ka3.cloudfront.net` |
| **CloudFront Distribution ID** | `E2HQASW8XB28C5` |
| **S3 Bucket Name** | `frontendstack-react-landing-pag-sitebucket397a1860-unn5a1hd6efp` |
| **CloudFormation Stack** | `FrontendStack-React-Landing-Page-Template-1774211860` |
| **AWS Account** | `472069242503` |
| **AWS Region** | `us-east-1` |
| **Stack Status** | `CREATE_COMPLETE` |

---

## Infrastructure

- **Framework:** create-react-app (CRA v5)
- **Package Manager:** yarn v1.22.22
- **Build Command:** `yarn build`
- **Output Directory:** `build/`
- **CDK Stack:** `FrontendStack-React-Landing-Page-Template-1774211860`
- **Origin:** S3 bucket (private, accessed via CloudFront OAI)
- **SPA Routing:** 404/403 errors redirect to `index.html`

---

## Quick Commands

### View the live site
```bash
open https://d22a4b3pmt7ka3.cloudfront.net
# or
curl -I https://d22a4b3pmt7ka3.cloudfront.net
```

### Rebuild & redeploy (upload only)
```bash
# Build
yarn build

# Sync static assets (long cache)
aws s3 sync build/ s3://frontendstack-react-landing-pag-sitebucket397a1860-unn5a1hd6efp \
  --delete \
  --cache-control "public, max-age=31536000" \
  --exclude "index.html"

# Upload index.html with no-cache
aws s3 cp build/index.html \
  s3://frontendstack-react-landing-pag-sitebucket397a1860-unn5a1hd6efp/index.html \
  --cache-control "no-cache, no-store, must-revalidate"

# Invalidate CloudFront cache
aws cloudfront create-invalidation \
  --distribution-id E2HQASW8XB28C5 \
  --paths "/*"
```

### Invalidate CloudFront cache only
```bash
aws cloudfront create-invalidation \
  --distribution-id E2HQASW8XB28C5 \
  --paths "/*"
```

### Check CloudFront distribution status
```bash
aws cloudfront get-distribution \
  --id E2HQASW8XB28C5 \
  --query 'Distribution.{Status:Status,DomainName:DomainName}' \
  --output table
```

### View S3 bucket contents
```bash
aws s3 ls s3://frontendstack-react-landing-pag-sitebucket397a1860-unn5a1hd6efp --recursive --human-readable
```

### Describe CloudFormation stack
```bash
aws cloudformation describe-stacks \
  --stack-name FrontendStack-React-Landing-Page-Template-1774211860 \
  --region us-east-1 \
  --query 'Stacks[0].{Status:StackStatus,Outputs:Outputs}' \
  --output json
```

### Tear down all infrastructure
```bash
# Empty the S3 bucket first
aws s3 rm s3://frontendstack-react-landing-pag-sitebucket397a1860-unn5a1hd6efp --recursive

# Delete the CDK stack
aws cloudformation delete-stack \
  --stack-name FrontendStack-React-Landing-Page-Template-1774211860 \
  --region us-east-1
```

---

## Rollback

If a bad deployment is pushed, restore using S3 versioning:

1. List previous object versions:
   ```bash
   aws s3api list-object-versions \
     --bucket frontendstack-react-landing-pag-sitebucket397a1860-unn5a1hd6efp \
     --prefix index.html
   ```
2. Restore the previous `index.html` version by copying it back.
3. Invalidate CloudFront cache:
   ```bash
   aws cloudfront create-invalidation \
     --distribution-id E2HQASW8XB28C5 \
     --paths "/*"
   ```
