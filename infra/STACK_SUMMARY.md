# CDK Frontend Stack Summary

## Stack Information

**Stack Name**: `React-Landing-Page-Template-1772873600-Stack`  
**Deployment ID**: `React-Landing-Page-Template-1772873600`  
**Framework**: Create React App (React 17.0.1)  
**CDK Version**: 2.1108.0  
**Region**: us-east-1 (or CDK_DEFAULT_REGION)

---

## Architecture Overview

```
┌─────────────┐
│   Client    │
└──────┬──────┘
       │ HTTPS
       ▼
┌─────────────────────────────────────┐
│     CloudFront Distribution         │
│  - HTTP/2 and HTTP/3 enabled        │
│  - TLS 1.2+ enforced                │
│  - Gzip compression enabled         │
│  - URL Rewrite Function attached    │
└──────┬──────────────────────────────┘
       │ Origin Access Identity (OAI)
       ▼
┌─────────────────────────────────────┐
│         S3 Bucket (Private)         │
│  - Block all public access          │
│  - Server-side encryption (AES256)  │
│  - Auto-delete on stack destroy     │
└─────────────────────────────────────┘
```

---

## Resources Created

### 1. S3 Bucket (`WebsiteBucket`)
- **Name**: `react-landing-page-template-1772873600-hosting`
- **Access**: Private (all public access blocked)
- **Encryption**: S3-managed (AES256)
- **Versioning**: Disabled
- **Auto-delete**: Enabled (objects deleted on stack destroy)
- **Purpose**: Store static website files (HTML, CSS, JS, images)

### 2. CloudFront Origin Access Identity (OAI)
- **Purpose**: Secure access from CloudFront to private S3 bucket
- **Comment**: `OAI for React-Landing-Page-Template-1772873600`
- **Permissions**: Read-only access to S3 bucket

### 3. CloudFront Function (`UrlRewriteFunction`)
- **Name**: `React-Landing-Page-Template-1772873600-url-rewrite`
- **Runtime**: cloudfront-js-1.0
- **Event Type**: viewer-request
- **Purpose**: SPA routing support - rewrites URLs to serve index.html

#### URL Rewrite Logic:
```javascript
function handler(event) {
  var request = event.request;
  var uri = request.uri;
  
  // Check if the URI is missing a file extension
  if (!uri.includes('.')) {
    // Check if URI ends with '/'
    if (uri.endsWith('/')) {
      request.uri = uri + 'index.html';
    } else {
      // For SPA routing - serve index.html for all non-file requests
      request.uri = '/index.html';
    }
  }
  
  return request;
}
```

**Behavior:**
- `/` → `/index.html`
- `/about` → `/index.html` (SPA route)
- `/contact/` → `/contact/index.html`
- `/static/css/main.css` → `/static/css/main.css` (unchanged)

### 4. CloudFront Distribution
- **Protocol**: HTTPS only (redirect HTTP to HTTPS)
- **HTTP Version**: HTTP/2 and HTTP/3
- **IPv6**: Enabled
- **Root Object**: `index.html`
- **Price Class**: PriceClass_100 (North America & Europe)
- **Compression**: Enabled (gzip)
- **Cache Policy**: CACHING_OPTIMIZED
- **Minimum TLS**: v1.2_2021

#### Error Responses:
- **403 Forbidden** → Return 200 with `/index.html` (TTL: 5 min)
- **404 Not Found** → Return 200 with `/index.html` (TTL: 5 min)

Purpose: Enables SPA routing - all non-existent routes return the React app

#### Allowed Methods:
- GET, HEAD, OPTIONS

#### Cache Behavior:
- Cached Methods: GET, HEAD, OPTIONS
- Compression: Enabled
- Viewer Protocol: Redirect to HTTPS

---

## Stack Outputs

The stack exports the following CloudFormation outputs:

### 1. DistributionUrl
- **Description**: CloudFront distribution URL
- **Format**: `https://<distribution-id>.cloudfront.net`
- **Export Name**: `React-Landing-Page-Template-1772873600-DistributionUrl`
- **Usage**: Primary URL to access the deployed application

### 2. DistributionId
- **Description**: CloudFront distribution ID
- **Export Name**: `React-Landing-Page-Template-1772873600-DistributionId`
- **Usage**: For creating cache invalidations and monitoring

### 3. BucketName
- **Description**: S3 bucket name
- **Value**: `react-landing-page-template-1772873600-hosting`
- **Export Name**: `React-Landing-Page-Template-1772873600-BucketName`
- **Usage**: For uploading build artifacts via AWS CLI or SDK

### 4. BucketArn
- **Description**: S3 bucket ARN
- **Export Name**: `React-Landing-Page-Template-1772873600-BucketArn`
- **Usage**: For IAM policies and cross-stack references

---

## Tags

All resources are tagged with:

```json
{
  "Project": "React-Landing-Page-Template",
  "DeploymentId": "React-Landing-Page-Template-1772873600",
  "ManagedBy": "CDK",
  "Framework": "create-react-app"
}
```

---

## Security Features

### ✅ S3 Bucket Security
- All public access blocked (no public reads)
- Server-side encryption enabled (AES256)
- Access only via CloudFront OAI
- Bucket policy grants read access only to OAI

### ✅ CloudFront Security
- HTTPS enforced (HTTP redirects to HTTPS)
- TLS 1.2+ minimum protocol version
- IPv6 enabled for modern clients
- Origin Access Identity prevents direct S3 access

### ✅ No Exposed Credentials
- No API keys or secrets in code
- IAM role-based access via OAI
- Secure origin access configuration

---

## Cost Optimization

### S3
- Small static files (minimal storage cost)
- No versioning (reduces storage)
- Auto-delete enabled (no orphaned objects)

### CloudFront
- Price Class 100 (North America + Europe only)
- Uses AWS Free Tier (50 GB data transfer out per month)
- Caching optimized to reduce origin requests

### Estimated Monthly Cost
- **S3 Storage**: < $0.10 (for typical React app ~5-10 MB)
- **CloudFront**: Free tier covers most small sites
- **Total**: < $1/month for low-traffic sites

---

## Deployment Process

### 1. Bootstrap CDK (if not done)
```bash
cd infra
npx cdk bootstrap
```

### 2. Synthesize CloudFormation Template
```bash
npx cdk synth
```

### 3. Deploy Stack
```bash
npx cdk deploy
```

### 4. Upload Build Artifacts
```bash
aws s3 sync ../build/ s3://react-landing-page-template-1772873600-hosting/
```

### 5. Create CloudFront Invalidation
```bash
aws cloudfront create-invalidation \
  --distribution-id <distribution-id> \
  --paths "/*"
```

---

## Stack Removal

To completely remove all resources:

```bash
cd infra
npx cdk destroy
```

This will:
1. Delete CloudFront distribution
2. Empty and delete S3 bucket (auto-delete enabled)
3. Remove OAI and CloudFront function
4. Clean up all IAM roles and policies

---

## File Structure

```
infra/
├── bin/
│   └── infra.ts                    # CDK app entry point
├── lib/
│   ├── frontend-stack.ts           # Main stack definition (144 lines)
│   └── infra-stack.ts              # Original template (unused)
├── cdk.out/                        # Synthesized CloudFormation templates
├── node_modules/                   # Dependencies
├── package.json                    # Node.js dependencies
├── package-lock.json               # Lock file
├── cdk.json                        # CDK configuration
├── tsconfig.json                   # TypeScript configuration
└── STACK_SUMMARY.md                # This file
```

---

## Key Features

### ✅ SPA Routing Support
CloudFront Function rewrites all non-file requests to `index.html`, enabling client-side routing in React.

### ✅ HTTPS Only
All HTTP traffic is automatically redirected to HTTPS for secure communication.

### ✅ Modern HTTP Protocols
Supports HTTP/2 and HTTP/3 for improved performance.

### ✅ Optimized Caching
Uses AWS managed cache policy for optimal performance and cost.

### ✅ Error Handling
403 and 404 errors return the React app, allowing the SPA router to handle the route.

### ✅ Compression
Automatic gzip compression for text assets (HTML, CSS, JS).

### ✅ Global CDN
CloudFront edges in North America and Europe (Price Class 100).

### ✅ Auto-Cleanup
Stack destruction automatically removes all resources including S3 objects.

---

## Troubleshooting

### Issue: 403 Forbidden errors
- Check OAI has correct bucket permissions
- Verify bucket policy includes OAI principal

### Issue: 404 errors on refresh
- Verify CloudFront error responses are configured
- Check URL rewrite function is attached to distribution

### Issue: Cached old content
- Create CloudFront invalidation for `/*`
- Wait 5-15 minutes for propagation

### Issue: Bootstrap error
- Run `npx cdk bootstrap` in the region
- Ensure AWS credentials have CloudFormation permissions

---

## Next Steps

1. ✅ Stack synthesized successfully
2. ⏳ Build React application (`yarn build`)
3. ⏳ Deploy CDK stack (`npx cdk deploy`)
4. ⏳ Upload build artifacts to S3
5. ⏳ Create CloudFront invalidation
6. ⏳ Access application via CloudFront URL

---

## Support

- **CDK Documentation**: https://docs.aws.amazon.com/cdk/
- **CloudFront Functions**: https://docs.aws.amazon.com/cloudfront/latest/devguide/functions.html
- **S3 Static Website**: https://docs.aws.amazon.com/s3/latest/userguide/WebsiteHosting.html

