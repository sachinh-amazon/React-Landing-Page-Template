# Deployment Plan

**Deployment ID:** React-Landing-Page-Template-1774211860
**Repository:** React-Landing-Page-Template
**Updated:** 2025-03-22

---

## Detected Configuration

| Property | Value |
|----------|-------|
| Framework | create-react-app |
| Package Manager | yarn (v1.22.22) |
| Build Command | `yarn build` |
| Output Directory | `build/` |
| Base Path | `/` |
| Node.js Version | v18.20.8 |
| npm Version | 10.8.2 |

---

## Prerequisites Status

| Tool | Status | Version |
|------|--------|---------|
| Node.js | ✅ Installed | v18.20.8 |
| npm | ✅ Installed | 10.8.2 |
| yarn | ✅ Installed | 1.22.22 |
| AWS CLI | ✅ Installed | 2.34.9 |
| AWS CDK CLI | ✅ Installed | 2.1112.0 |
| AWS Credentials | ✅ Configured | Account: 472069242503 |

---

## AWS Resources

| Resource | Name / ID |
|----------|-----------|
| Deployment ID | `React-Landing-Page-Template-1774211860` |
| S3 Bucket | `react-landing-page-template-1774211860` |
| CloudFront Distribution | TBD (created during CDK deploy) |
| CloudFront URL | TBD (available after deploy) |
| AWS Account | 472069242503 |
| AWS Region | us-east-1 |

---

## Deployment Steps

| # | Step | Status | Notes |
|---|------|--------|-------|
| 1 | Create deployment plan | ✅ Done | This file |
| 2 | Detect build config | ✅ Done | create-react-app, yarn build → build/ |
| 3 | Check prerequisites | ✅ Done | All tools installed, credentials configured |
| 4 | Install dependencies | ⏳ Pending | `yarn install` |
| 5 | Build application | ⏳ Pending | `yarn build` → outputs to `build/` |
| 6 | Deploy infrastructure (CDK) | ⏳ Pending | Provision S3 bucket + CloudFront distribution via CDK |
| 7 | Upload build artifacts to S3 | ⏳ Pending | Sync `build/` to S3 bucket |
| 8 | Invalidate CloudFront cache | ⏳ Pending | Ensure latest assets are served |
| 9 | Verify deployment | ⏳ Pending | Check CloudFront URL returns HTTP 200 |

---

## Detailed Step Notes

### Step 4 — Install Dependencies
```bash
yarn install
```
Uses `yarn.lock` for reproducible installs. No CDK directory detected, so only app dependencies are needed.

### Step 5 — Build Application
```bash
yarn build
```
- Uses `react-scripts build` under the hood (CRA v5)
- Outputs static assets to `build/` directory
- Sets `NODE_ENV=production` automatically

### Step 6 — Deploy Infrastructure (CDK)
Since no existing CDK directory was found in the repo, a CDK stack will be synthesized and deployed to:
- Create an **S3 bucket** named `react-landing-page-template-1774211860` (private, versioned)
- Create a **CloudFront distribution** pointing to the S3 bucket origin
- Set up an **Origin Access Identity** (OAI) so CloudFront can access S3 privately
- Configure CloudFront to serve `index.html` for 404/403 responses (SPA routing support)

CDK Stack ID: `React-Landing-Page-Template-1774211860`

### Step 7 — Upload Build Artifacts
```bash
aws s3 sync build/ s3://react-landing-page-template-1774211860 \
  --delete \
  --cache-control "public, max-age=31536000" \
  --exclude "index.html"

aws s3 cp build/index.html s3://react-landing-page-template-1774211860/index.html \
  --cache-control "no-cache, no-store, must-revalidate"
```
`index.html` is uploaded separately with no-cache headers to ensure users always get the latest version.

### Step 8 — Invalidate CloudFront Cache
```bash
aws cloudfront create-invalidation \
  --distribution-id <DISTRIBUTION_ID> \
  --paths "/*"
```

### Step 9 — Verify Deployment
```bash
curl -I https://<CLOUDFRONT_DOMAIN>.cloudfront.net
```
Expected: `HTTP/2 200`

---

## Rollback Plan

If deployment fails after S3 upload:
1. Identify the previous S3 object versions
2. Restore previous objects using S3 versioning
3. Invalidate CloudFront cache to serve restored content

If CDK stack deployment fails:
```bash
aws cloudformation delete-stack --stack-name React-Landing-Page-Template-1774211860
```

---

## Additional Notes

- No CDK directory was found in the repository — CDK infrastructure code will be generated during the infrastructure deployment step
- The project uses `package-lock.json` alongside `yarn.lock`; `yarn` takes precedence as the detected package manager
- The app has Playwright e2e tests configured (`e2e/` directory, `playwright.config.js`) — these are not part of the deployment pipeline but can be run post-deploy for smoke testing
- ESLint is configured with `no-unused-vars: error` — the build will fail if lint errors exist
