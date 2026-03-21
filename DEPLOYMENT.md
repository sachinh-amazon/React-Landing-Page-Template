# Deployment Summary

**Deployment ID:** React-Landing-Page-Template-1774086791
**Repository:** React-Landing-Page-Template
**Date:** 2025-03-21
**Status:** ✅ Live

---

## 🌐 Deployment URL

> **https://djvkbwvewl5we.cloudfront.net**

The application is live and returning HTTP 200.

---

## AWS Stack Outputs

| Resource                   | Value                                                                 |
|----------------------------|-----------------------------------------------------------------------|
| **CloudFront URL**         | `https://djvkbwvewl5we.cloudfront.net`                                |
| **CloudFront Distribution ID** | `E375DCNNDF6R6Q`                                                  |
| **CloudFront Domain**      | `djvkbwvewl5we.cloudfront.net`                                        |
| **CloudFront Status**      | `Deployed`                                                            |
| **S3 Bucket**              | `frontend-react-landing-page-template-1774086791`                     |
| **S3 Bucket ARN**          | `arn:aws:s3:::frontend-react-landing-page-template-1774086791`        |
| **AWS Region**             | `us-east-1`                                                           |
| **AWS Account**            | `472069242503`                                                         |
| **Files Deployed**         | 92                                                                    |

### CloudFront Configuration

| Setting                  | Value                        |
|--------------------------|------------------------------|
| Default Root Object      | `index.html`                 |
| HTTP Version             | `http2and3`                  |
| Price Class              | `PriceClass_100` (US/EU)     |
| SPA Error Routing (403)  | → `/index.html` (HTTP 200)   |
| SPA Error Routing (404)  | → `/index.html` (HTTP 200)   |
| HTTPS                    | Enforced (HTTP → HTTPS)      |

---

## Application Configuration

| Property         | Value                  |
|------------------|------------------------|
| Framework        | `create-react-app`     |
| Build Command    | `npm run build`        |
| Output Directory | `build/`               |
| Node.js Version  | `v18.20.8`             |
| npm Version      | `10.8.2`               |

---

## Quick Commands

### Redeploy (rebuild & sync assets)
```bash
# Build the application
npm run build

# Sync build output to S3
aws s3 sync build/ s3://frontend-react-landing-page-template-1774086791 \
  --delete \
  --cache-control "public, max-age=31536000, immutable" \
  --exclude "index.html" \
  --exclude "asset-manifest.json"

# Upload index.html without long-term caching
aws s3 cp build/index.html s3://frontend-react-landing-page-template-1774086791/index.html \
  --cache-control "no-cache, no-store, must-revalidate"

# Invalidate CloudFront cache
aws cloudfront create-invalidation \
  --distribution-id E375DCNNDF6R6Q \
  --paths "/*"
```

### Invalidate CloudFront Cache Only
```bash
aws cloudfront create-invalidation \
  --distribution-id E375DCNNDF6R6Q \
  --paths "/*"
```

### Check CloudFront Distribution Status
```bash
aws cloudfront get-distribution \
  --id E375DCNNDF6R6Q \
  --query 'Distribution.{Status:Status,DomainName:DomainName,LastModified:LastModifiedTime}' \
  --output table
```

### List S3 Bucket Contents
```bash
aws s3 ls s3://frontend-react-landing-page-template-1774086791 --recursive --human-readable --summarize
```

### Check Live URL
```bash
curl -s -o /dev/null -w "HTTP Status: %{http_code}\n" https://djvkbwvewl5we.cloudfront.net
```

### Delete All AWS Resources (teardown)
```bash
# Empty the S3 bucket
aws s3 rm s3://frontend-react-landing-page-template-1774086791 --recursive

# Delete the S3 bucket
aws s3api delete-bucket \
  --bucket frontend-react-landing-page-template-1774086791 \
  --region us-east-1

# Disable CloudFront distribution (required before deletion)
ETAG=$(aws cloudfront get-distribution-config --id E375DCNNDF6R6Q --query ETag --output text)
aws cloudfront get-distribution-config --id E375DCNNDF6R6Q \
  | jq '.DistributionConfig.Enabled = false' > /tmp/cf-disabled.json
aws cloudfront update-distribution \
  --id E375DCNNDF6R6Q \
  --if-match "$ETAG" \
  --distribution-config file:///tmp/cf-disabled.json

# Wait for distribution to be disabled, then delete
aws cloudfront delete-distribution \
  --id E375DCNNDF6R6Q \
  --if-match "$(aws cloudfront get-distribution --id E375DCNNDF6R6Q --query ETag --output text)"
```

---

## Deployment History

| Date       | Commit    | Description                              |
|------------|-----------|------------------------------------------|
| 2025-03-21 | `41d05ec` | docs: update deployment plan with deployment details |
| 2025-03-21 | `934fc42` | feat: add deployment script              |
| 2025-03-21 | `57ca1ef` | feat: add CDK infrastructure for frontend deployment |
| 2025-03-21 | `17a857d` | chore: initialize CDK infrastructure foundation |
| 2025-03-21 | `e9395aa` | chore: create deployment branch          |
