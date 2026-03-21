# Deployment Summary

## Live URL

**https://d344prf300blit.cloudfront.net**

---

## Stack Outputs

| Output | Value |
|--------|-------|
| **CloudFront URL** | `https://d344prf300blit.cloudfront.net` |
| **CloudFront Distribution ID** | `EVD1ZDD8AKBAB` |
| **S3 Bucket** | `react-landing-page-template-17740900-site` |
| **CloudFormation Stack** | `React-Landing-Page-Template-1774090091` |
| **Stack Status** | `CREATE_COMPLETE` |
| **Deployed At** | `2026-03-21T10:55:48Z` |

---

## Application Details

| Key | Value |
|-----|-------|
| **Deployment ID** | `React-Landing-Page-Template-1774090091` |
| **Framework** | `create-react-app` |
| **Package Manager** | `yarn` |
| **Build Command** | `yarn build` |
| **Output Directory** | `build/` |
| **Files Uploaded** | 92 objects (~2.9 MiB) |

---

## Quick Commands

### Re-build the application
```bash
yarn install --frozen-lockfile
yarn build
```

### Re-deploy (upload new build to S3)
```bash
# Sync all hashed assets with long-term cache
aws s3 sync build/ s3://react-landing-page-template-17740900-site/ \
  --delete \
  --cache-control "public, max-age=31536000, immutable"

# Re-upload index.html with no-cache headers
aws s3 cp build/index.html s3://react-landing-page-template-17740900-site/index.html \
  --cache-control "no-cache, no-store, must-revalidate" \
  --content-type "text/html"
```

### Invalidate CloudFront cache (after re-deploy)
```bash
aws cloudfront create-invalidation \
  --distribution-id EVD1ZDD8AKBAB \
  --paths "/*"
```

### Check CloudFront invalidation status
```bash
aws cloudfront list-invalidations \
  --distribution-id EVD1ZDD8AKBAB \
  --query 'InvalidationList.Items[0].{Id:Id,Status:Status,Created:CreateTime}' \
  --output table
```

### View CloudFormation stack outputs
```bash
aws cloudformation describe-stacks \
  --stack-name React-Landing-Page-Template-1774090091 \
  --query 'Stacks[0].Outputs' \
  --output table
```

### Tear down all AWS resources
```bash
# Empty the S3 bucket first (required before stack deletion)
aws s3 rm s3://react-landing-page-template-17740900-site/ --recursive

# Delete the CloudFormation stack
aws cloudformation delete-stack \
  --stack-name React-Landing-Page-Template-1774090091

# Wait for deletion to complete
aws cloudformation wait stack-delete-complete \
  --stack-name React-Landing-Page-Template-1774090091
```

### Re-deploy CDK infrastructure from scratch
```bash
cd infra
npm install
npx cdk deploy --require-approval never
```

---

## Architecture

```
User → CloudFront (EVD1ZDD8AKBAB)
         ↓ HTTPS only (HTTP → HTTPS redirect)
         ↓ Default root: index.html
         ↓ 404 → /index.html (SPA routing support)
       S3 Bucket (react-landing-page-template-17740900-site)
         └── build/ assets (92 files, ~2.9 MiB)
               ├── index.html          (no-cache)
               ├── static/css/*.css    (immutable, 1 year)
               ├── static/js/*.js      (immutable, 1 year)
               └── static/media/*      (immutable, 1 year)
```

> S3 bucket is **not** publicly accessible. All traffic is routed through CloudFront using Origin Access Control (OAC).

---

## Notes

- **SPA routing:** CloudFront is configured to return `/index.html` (HTTP 200) for 404 errors, enabling client-side routing to function correctly on direct URL access or page refresh.
- **Cache strategy:** Hashed assets (`*.js`, `*.css`, media) use `max-age=31536000, immutable`. `index.html` uses `no-cache` so browsers always fetch the latest entry point.
- **Email integration:** The app uses `emailjs-com`. If the contact form is active, ensure `REACT_APP_EMAILJS_*` environment variables are set at build time.
- **E2E tests:** Playwright tests in `e2e/` can be run post-deployment by setting `baseURL` to `https://d344prf300blit.cloudfront.net` in `playwright.config.js`.
