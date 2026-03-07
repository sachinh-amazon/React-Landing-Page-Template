# FrontendStack Documentation

## Overview

The `FrontendStack` is a CDK construct that creates a complete AWS infrastructure for hosting a React single-page application (SPA) using Amazon S3 and CloudFront.

**Deployment ID:** `React-Landing-Page-Template-1772870286`  
**Stack Name:** `ReactLandingPageStack-React-Landing-Page-Template-1772870286`

---

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        CloudFront CDN                            │
│  ┌────────────────────────────────────────────────────────┐     │
│  │  CloudFront Distribution                                │     │
│  │  - HTTPS enforcement                                    │     │
│  │  - Gzip compression enabled                             │     │
│  │  - IPv6 enabled                                         │     │
│  │  - Price Class 100 (US, Canada, Europe)                │     │
│  └────────────────────────────────────────────────────────┘     │
│           │                                                       │
│           │ Origin Access Identity (OAI)                         │
│           ▼                                                       │
│  ┌────────────────────────────────────────────────────────┐     │
│  │  CloudFront Function (URL Rewrite)                      │     │
│  │  - SPA routing support                                  │     │
│  │  - /about → /index.html                                 │     │
│  │  - /contact → /index.html                               │     │
│  │  - Handles 404/403 errors                               │     │
│  └────────────────────────────────────────────────────────┘     │
└─────────────────────────────────────────────────────────────────┘
                          │
                          │ Secure access via OAI
                          ▼
┌─────────────────────────────────────────────────────────────────┐
│                        Amazon S3                                 │
│  ┌────────────────────────────────────────────────────────┐     │
│  │  S3 Bucket: react-landing-page-...                     │     │
│  │  - Private (no public access)                           │     │
│  │  - Server-side encryption (AES256)                      │     │
│  │  - Auto-delete on stack destroy                         │     │
│  │  - Stores: HTML, CSS, JS, images                        │     │
│  └────────────────────────────────────────────────────────┘     │
└─────────────────────────────────────────────────────────────────┘
```

---

## Resources Created

### 1. S3 Bucket (`WebsiteBucket`)

**Purpose:** Store static website files (HTML, CSS, JavaScript, images)

**Configuration:**
- **Bucket Name:** `react-landing-page-react-landing-page-template-1772870286`
- **Encryption:** S3-managed (AES256)
- **Public Access:** Blocked (all 4 settings enabled)
- **Versioning:** Disabled
- **Removal Policy:** DESTROY (with auto-delete objects)

**Security:**
- No direct public access
- Access only via CloudFront using OAI
- Server-side encryption enabled
- Bucket policy restricts access

### 2. CloudFront Origin Access Identity (`WebsiteOAI`)

**Purpose:** Allow CloudFront to securely access private S3 bucket

**Configuration:**
- **Comment:** `OAI for React-Landing-Page-Template-1772870286`
- Grants read permissions to CloudFront distribution
- Prevents direct S3 bucket access

### 3. CloudFront Function (`UrlRewriteFunction`)

**Purpose:** Handle SPA routing by rewriting URLs to index.html

**Function Name:** `url-rewrite-React-Landing-Page-Template-1772870286`

**Logic:**
```javascript
function handler(event) {
    var request = event.request;
    var uri = request.uri;
    
    // Check if the URI is missing a file extension
    if (!uri.includes('.')) {
        // Check if URI ends with a slash
        if (uri.endsWith('/')) {
            request.uri += 'index.html';
        } else {
            // For SPA routing, return index.html for all routes
            request.uri = '/index.html';
        }
    }
    
    return request;
}
```

**Behavior:**
- `/` → `/index.html`
- `/about` → `/index.html` (React Router handles client-side)
- `/contact` → `/index.html` (React Router handles client-side)
- `/static/logo.png` → `/static/logo.png` (files with extensions passed through)
- `/about/` → `/about/index.html`

### 4. CloudFront Distribution (`WebsiteDistribution`)

**Purpose:** Global CDN for fast content delivery

**Configuration:**

#### Default Behavior
- **Origin:** S3 bucket via OAI
- **Viewer Protocol:** HTTPS redirect (HTTP → HTTPS)
- **Allowed Methods:** GET, HEAD, OPTIONS
- **Cached Methods:** GET, HEAD, OPTIONS
- **Compression:** Enabled (Gzip)
- **Cache Policy:** CACHING_OPTIMIZED
- **Function Association:** URL rewrite function on viewer request

#### Error Responses
| Error Code | Response Code | Response Page | TTL |
|------------|---------------|---------------|-----|
| 403        | 200           | /index.html   | 10s |
| 404        | 200           | /index.html   | 10s |

**Note:** Low TTL (10s) on error responses to support development/testing

#### Additional Settings
- **Default Root Object:** `index.html`
- **Price Class:** 100 (North America & Europe)
- **IPv6:** Enabled
- **HTTP Version:** HTTP/2
- **Comment:** `CloudFront distribution for React-Landing-Page-Template-1772870286`

---

## Stack Outputs

### 1. DistributionUrl
- **Description:** CloudFront Distribution URL
- **Export Name:** `React-Landing-Page-Template-1772870286-DistributionUrl`
- **Format:** `https://<distribution-id>.cloudfront.net`
- **Usage:** Primary URL for accessing the deployed website

### 2. BucketName
- **Description:** S3 Bucket Name
- **Export Name:** `React-Landing-Page-Template-1772870286-BucketName`
- **Value:** `react-landing-page-react-landing-page-template-1772870286`
- **Usage:** Target for file uploads during deployment

### 3. DistributionId
- **Description:** CloudFront Distribution ID
- **Export Name:** `React-Landing-Page-Template-1772870286-DistributionId`
- **Format:** `E<random>`
- **Usage:** For cache invalidation after updates

---

## Resource Tags

All resources are tagged with:

| Tag Key      | Tag Value                                     |
|--------------|-----------------------------------------------|
| Project      | ReactLandingPage                              |
| DeploymentId | React-Landing-Page-Template-1772870286        |
| ManagedBy    | CDK                                           |
| Framework    | React                                         |

---

## Security Features

### S3 Bucket Security
✅ **No public access** (all block public access settings enabled)  
✅ **Server-side encryption** (AES256)  
✅ **Private bucket policy** (access only via OAI)  
✅ **No versioning** (reduces storage costs for static sites)

### CloudFront Security
✅ **HTTPS enforcement** (HTTP requests redirected)  
✅ **Origin Access Identity** (prevents direct S3 access)  
✅ **Secure origin communication** (S3 via OAI)  
✅ **No custom SSL certificate** (uses CloudFront default)

### Best Practices Applied
✅ **Least privilege access** (OAI has only read permissions)  
✅ **Encryption at rest** (S3 encryption)  
✅ **Encryption in transit** (HTTPS)  
✅ **Resource tagging** (cost tracking and management)  
✅ **Automated cleanup** (auto-delete on stack destroy)

---

## Cost Considerations

### S3 Storage
- **Storage:** Pay per GB stored (~$0.023/GB/month)
- **Requests:** GET requests via CloudFront (minimal)
- **Estimated:** <$1/month for typical landing page

### CloudFront
- **Data Transfer:** Pay per GB transferred
- **Requests:** HTTP/HTTPS requests
- **Price Class 100:** North America & Europe only (lower cost)
- **Free Tier:** 1TB data transfer + 10M requests (first 12 months)
- **Estimated:** $1-10/month depending on traffic

### CloudFront Functions
- **Requests:** $0.10 per million invocations
- **Free Tier:** 2M invocations/month
- **Estimated:** <$1/month for typical traffic

### Total Estimated Cost
- **Low traffic:** $1-2/month
- **Medium traffic:** $5-15/month
- **High traffic:** $20-50/month

---

## Deployment Process

### 1. Bootstrap CDK (first time only)
```bash
cd infra
npx cdk bootstrap
```

### 2. Build TypeScript
```bash
npm run build
```

### 3. Synthesize CloudFormation
```bash
npx cdk synth
```

### 4. Deploy Stack
```bash
npx cdk deploy
```

### 5. Upload Website Files
```bash
aws s3 sync ../build s3://react-landing-page-react-landing-page-template-1772870286/
```

### 6. Invalidate CloudFront Cache
```bash
aws cloudfront create-invalidation \
  --distribution-id <distribution-id> \
  --paths "/*"
```

---

## Testing

Run unit tests:
```bash
npm test
```

**Test Coverage:**
- ✅ S3 bucket configuration
- ✅ CloudFront distribution creation
- ✅ CloudFront function creation
- ✅ Origin Access Identity creation
- ✅ Stack outputs validation

---

## Maintenance

### Update Website Content
1. Build React app: `npm run build`
2. Sync to S3: `aws s3 sync build/ s3://<bucket-name>/`
3. Invalidate cache: `aws cloudfront create-invalidation --distribution-id <id> --paths "/*"`

### Update Infrastructure
1. Modify `lib/frontend-stack.ts`
2. Run tests: `npm test`
3. Synthesize: `npx cdk synth`
4. Deploy: `npx cdk deploy`

### Destroy Stack
```bash
npx cdk destroy
```
**Warning:** This will delete all resources including S3 bucket and uploaded files.

---

## Troubleshooting

### Issue: "AccessDenied" errors
**Solution:** Check that OAI has correct permissions on S3 bucket

### Issue: React Router routes return 404
**Solution:** Verify CloudFront Function is attached and error responses are configured

### Issue: Changes not visible after upload
**Solution:** Invalidate CloudFront cache: `--paths "/*"`

### Issue: "BucketAlreadyExists" error
**Solution:** Bucket names must be globally unique. Deployment ID ensures uniqueness.

---

## Files Generated

- `lib/frontend-stack.ts` - Main stack definition
- `bin/infra.ts` - CDK app entry point
- `test/infra.test.ts` - Unit tests
- `STACK_DOCUMENTATION.md` - This file

---

**Created:** 2026-03-07  
**CDK Version:** 2.240.0  
**Author:** Deployment Agent
