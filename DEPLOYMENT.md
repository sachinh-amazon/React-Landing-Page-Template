# Deployment Summary — React Landing Page Template

**Deployment ID:** `React-Landing-Page-Template-1773955421`
**Deployed At:** 2026-03-19  
**Stack Status:** `CREATE_COMPLETE`

---

## 🌐 Deployment URL

> **https://d1sospvetb9zkp.cloudfront.net**

The application is live and served globally via Amazon CloudFront.

---

## AWS Stack Outputs

| Output             | Value                                          |
|--------------------|------------------------------------------------|
| **CloudFront URL** | `https://d1sospvetb9zkp.cloudfront.net`       |
| **Distribution ID**| `E1GEKM3GXG9V4G`                               |
| **S3 Bucket**      | `react-landing-page-template-1773955421`       |
| **CDK Stack**      | `React-Landing-Page-Template-1773955421`       |
| **AWS Account**    | `472069242503`                                 |
| **AWS Region**     | `us-east-1`                                    |

---

## Infrastructure

- **S3 Bucket:** Private bucket (no public access); assets served exclusively through CloudFront OAC.
- **CloudFront Distribution:** Price Class 100 (North America + Europe), HTTPS only.
  - Default root object: `index.html`
  - SPA routing: 403/404 errors redirect to `/index.html`
- **Build Artifacts:** Create React App production build in `build/`
  - Static assets (`js/`, `css/`, `fonts/`, `img/`) — long-lived cache headers (`max-age=31536000, immutable`)
  - `index.html` — no-cache headers (`no-cache, no-store, must-revalidate`)

---

## Quick Commands

### Re-build the application
```bash
npm install
npm run build
```

### Sync build artifacts to S3
```bash
# Upload hashed static assets with long-lived cache
aws s3 sync build/ s3://react-landing-page-template-1773955421 \
  --delete \
  --cache-control "public,max-age=31536000,immutable" \
  --exclude "index.html"

# Upload index.html with no-cache headers
aws s3 cp build/index.html s3://react-landing-page-template-1773955421/index.html \
  --cache-control "no-cache,no-store,must-revalidate"
```

### Invalidate CloudFront cache (run after every deploy)
```bash
aws cloudfront create-invalidation \
  --distribution-id E1GEKM3GXG9V4G \
  --paths "/*"
```

### Full redeploy (build → upload → invalidate)
```bash
npm run build

aws s3 sync build/ s3://react-landing-page-template-1773955421 \
  --delete \
  --cache-control "public,max-age=31536000,immutable" \
  --exclude "index.html"

aws s3 cp build/index.html s3://react-landing-page-template-1773955421/index.html \
  --cache-control "no-cache,no-store,must-revalidate"

aws cloudfront create-invalidation \
  --distribution-id E1GEKM3GXG9V4G \
  --paths "/*"
```

### Describe the CDK stack
```bash
aws cloudformation describe-stacks \
  --stack-name React-Landing-Page-Template-1773955421 \
  --query 'Stacks[0].Outputs'
```

### Tear down all infrastructure
```bash
cd infra
npx cdk destroy React-Landing-Page-Template-1773955421 --force
```

---

## Notes

- The CDK infrastructure source lives in the `infra/` directory.
- `yarn` is not available in this environment; use `npm` for all package operations.
- AWS CDK CLI may need to be installed: `npm install -g aws-cdk`
