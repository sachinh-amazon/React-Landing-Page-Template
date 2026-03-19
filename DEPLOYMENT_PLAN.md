# Deployment Plan

**Deployment ID:** React-Landing-Page-Template-1773955421
**Repository:** React-Landing-Page-Template
**Framework:** Create React App (react-scripts v5)
**Package Manager:** npm (yarn not available in environment)
**AWS Account:** 472069242503
**AWS Region:** us-east-1

---

## Detected Configuration

| Property         | Value                   |
|------------------|-------------------------|
| Framework        | `create-react-app`      |
| Build Command    | `npm run build`         |
| Output Directory | `build/`                |
| Entry Point      | `src/index.js`          |
| Base Path        | `/`                     |
| Node.js Version  | v18.20.8                |
| npm Version      | 10.8.2                  |

> **Note:** `package.json` lists `yarn build` as the preferred build command, but `yarn` is not installed in
> this environment. `npm run build` will be used instead (both invoke `react-scripts build`).

---

## Prerequisites Status

| Tool             | Installed | Version / Notes                          |
|------------------|-----------|------------------------------------------|
| Node.js          | ✅ Yes    | v18.20.8                                 |
| npm              | ✅ Yes    | 10.8.2                                   |
| yarn             | ❌ No     | Not available — using npm instead        |
| AWS CLI          | ✅ Yes    | aws-cli/2.34.9                           |
| AWS Credentials  | ✅ Yes    | Account 472069242503, IAM role confirmed |
| AWS CDK CLI      | ❌ No     | Not globally installed — will install via `npx cdk` or `npm install -g aws-cdk` |

> **Action Required (Step 2):** Install CDK CLI before infrastructure deployment:
> `npm install -g aws-cdk`

---

## Deployment Steps

### Step 1: Detect Build Config ✅ Complete
- Framework: **Create React App**
- Build command: `npm run build`
- Output directory: `build/`
- Package manager: **npm** (yarn not available)

### Step 2: Check Prerequisites
- [x] Node.js v18.20.8 — OK
- [x] npm 10.8.2 — OK
- [x] AWS CLI 2.34.9 — OK
- [x] AWS Credentials — configured (Account: 472069242503)
- [ ] AWS CDK CLI — **must be installed** (`npm install -g aws-cdk`)
- [ ] yarn — not available; use npm throughout

### Step 3: Build Application
1. Install dependencies:
   ```bash
   npm install
   ```
2. Run build:
   ```bash
   npm run build
   ```
3. Verify output directory `build/` is populated with static assets.

### Step 4: Deploy Infrastructure (CDK)
1. Install CDK if not present:
   ```bash
   npm install -g aws-cdk
   ```
2. Create CDK app (TypeScript or inline) in a `cdk/` subdirectory defining:
   - **S3 Bucket:** `react-landing-page-template-1773955421`
     - Block all public access (CloudFront OAI/OAC access only)
     - Static website hosting via CloudFront (not direct S3 URL)
   - **CloudFront Distribution:**
     - Origin: S3 bucket (Origin Access Control)
     - Default root object: `index.html`
     - Error responses: 403/404 → `/index.html` (SPA routing support)
     - Price class: PriceClass_100 (North America + Europe)
3. Bootstrap CDK environment (first-time only):
   ```bash
   cdk bootstrap aws://472069242503/us-east-1
   ```
4. Synthesize and deploy:
   ```bash
   cdk deploy React-Landing-Page-Template-1773955421 --require-approval never
   ```
5. Capture outputs: CloudFront URL, Distribution ID, S3 bucket name.

### Step 5: Upload Build Artifacts to S3
1. Sync `build/` to the S3 bucket:
   ```bash
   aws s3 sync build/ s3://react-landing-page-template-1773955421 \
     --delete \
     --cache-control "public,max-age=31536000,immutable" \
     --exclude "index.html"

   aws s3 cp build/index.html s3://react-landing-page-template-1773955421/index.html \
     --cache-control "no-cache,no-store,must-revalidate"
   ```
   > `index.html` gets no-cache headers; all other assets get long-lived cache headers
   > (they have content-hashed filenames from CRA).

### Step 6: Invalidate CloudFront Cache
1. Create invalidation:
   ```bash
   aws cloudfront create-invalidation \
     --distribution-id <DISTRIBUTION_ID> \
     --paths "/*"
   ```
2. Confirm invalidation completes and site is live at the CloudFront URL.

---

## AWS Resource Naming

| Resource                  | Name / ID                                          |
|---------------------------|----------------------------------------------------|
| CDK Stack                 | `React-Landing-Page-Template-1773955421`           |
| S3 Bucket                 | `react-landing-page-template-1773955421`           |
| CloudFront Distribution   | (assigned after CDK deploy)                        |
| CloudFront Origin Access  | (created by CDK)                                   |

---

## Known Issues & Mitigations

| Issue                          | Mitigation                                               |
|--------------------------------|----------------------------------------------------------|
| `yarn` not installed           | Use `npm run build` and `npm install` throughout         |
| AWS CDK CLI not installed      | Install via `npm install -g aws-cdk` in prerequisites step |
| SPA client-side routing (React Router) | Configure CloudFront 403/404 error pages → `/index.html` |
| Cache invalidation cost        | Invalidate only `/*` once per deployment                 |

---

## Status

| Step                        | Status       | Notes                                      |
|-----------------------------|--------------|--------------------------------------------|
| 1 - Detect Build Config     | ✅ Complete  | CRA, npm, build/, Node v18.20.8            |
| 2 - Check Prerequisites     | ⚠️ Partial  | CDK CLI missing; yarn missing (use npm)    |
| 3 - Build Application       | ⏳ Pending   |                                            |
| 4 - Deploy Infrastructure   | ⏳ Pending   |                                            |
| 5 - Upload to S3            | ⏳ Pending   |                                            |
| 6 - Invalidate CloudFront   | ⏳ Pending   |                                            |

---

## Outputs

- **CloudFront URL:** (TBD after Step 4)
- **S3 Bucket:** `react-landing-page-template-1773955421` (TBD after Step 4)
- **CloudFront Distribution ID:** (TBD after Step 4)
