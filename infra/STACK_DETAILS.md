# Frontend Stack - CDK Infrastructure Details

## Overview

This CDK stack deploys a React Single Page Application (Create React App) to AWS using S3 and CloudFront.

**Deployment ID:** `React-Landing-Page-Template-1772816546`  
**Stack Name:** `FrontendStack-React-Landing-Page-Template-1772816546`  
**Framework:** Create React App  
**Build Output:** `build/` directory

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         CloudFront                          │
│  ┌──────────────────────────────────────────────────────┐  │
│  │ Distribution (HTTPS enforced, caching enabled)       │  │
│  │ - URL Rewrite Function (SPA routing)                 │  │
│  │ - Error responses (403/404 → index.html)            │  │
│  │ - Origin Access Identity (OAI)                       │  │
│  └──────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                           ↓
┌─────────────────────────────────────────────────────────────┐
│                        S3 Bucket                            │
│  ┌──────────────────────────────────────────────────────┐  │
│  │ Static Website Content                               │  │
│  │ - All public access blocked                          │  │
│  │ - Only CloudFront OAI can read                       │  │
│  │ - Auto-delete objects on stack deletion             │  │
│  │ - S3-managed encryption                              │  │
│  └──────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

## AWS Resources

### 1. S3 Bucket
**Logical ID:** `WebsiteBucket`  
**Bucket Name:** `react-landing-page-template-1772816546-frontend`

**Configuration:**
- **Public Access:** Completely blocked (all 4 settings enabled)
- **Encryption:** S3-managed encryption (SSE-S3)
- **Versioning:** Disabled
- **Removal Policy:** DESTROY (bucket deleted on stack deletion)
- **Auto Delete Objects:** Enabled

### 2. CloudFront Origin Access Identity (OAI)
**Logical ID:** `OAI`  
**Purpose:** Allows CloudFront to access private S3 bucket

**Permissions:**
- Granted read-only access to S3 bucket
- S3 bucket policy automatically configured

### 3. CloudFront Function
**Function Name:** `React-Landing-Page-Template-1772816546-url-rewrite`  
**Type:** CloudFront Function (viewer request)  
**Purpose:** Handle client-side routing for React SPA

**Logic:**
```javascript
function handler(event) {
    var request = event.request;
    var uri = request.uri;
    
    // Check if the URI is missing a file extension
    // If so, assume it's a client-side route and rewrite to index.html
    if (!uri.includes('.')) {
        request.uri = '/index.html';
    }
    // Check for directory paths (ending with /)
    else if (uri.endsWith('/')) {
        request.uri = uri + 'index.html';
    }
    
    return request;
}
```

**Use Cases:**
- `/about` → `/index.html` (client-side route)
- `/products/123` → `/index.html` (client-side route)
- `/` → `/index.html` (root)
- `/styles.css` → `/styles.css` (static file, unchanged)
- `/static/js/main.js` → `/static/js/main.js` (static file, unchanged)

### 4. CloudFront Distribution
**Logical ID:** `Distribution`

**Configuration:**
- **Protocol:** HTTPS enforced (HTTP redirects to HTTPS)
- **Default Root Object:** `index.html`
- **Price Class:** PRICE_CLASS_100 (North America, Europe)
- **Compression:** Enabled (gzip/brotli)
- **Cache Policy:** CACHING_OPTIMIZED
- **Allowed Methods:** GET, HEAD, OPTIONS
- **Cached Methods:** GET, HEAD, OPTIONS

**Error Responses:**
| HTTP Status | Response Status | Response Page | TTL |
|-------------|-----------------|---------------|-----|
| 403 | 200 | /index.html | 5 min |
| 404 | 200 | /index.html | 5 min |

These error responses ensure that:
- Direct links to React routes work (e.g., `/about`)
- Browser refresh on React routes works
- 404 pages are handled by React Router

### 5. S3 Bucket Deployment
**Logical ID:** `DeployWebsite`  
**Purpose:** Deploy build artifacts to S3 and invalidate CloudFront cache

**Configuration:**
- **Source:** `build/` directory (relative to repo root)
- **Destination:** S3 bucket created above
- **Distribution Paths:** `/*` (invalidate all)
- **Prune:** Enabled (removes old files)
- **Retain on Delete:** Disabled

**Deployment Process:**
1. Upload all files from `build/` to S3
2. Set correct content types
3. Remove old files not in new build
4. Create CloudFront invalidation for `/*`
5. Wait for invalidation to complete

## CloudFormation Outputs

The stack exports the following outputs:

| Output Name | Description | Exported As |
|-------------|-------------|-------------|
| `CloudFrontURL` | Full HTTPS URL | `React-Landing-Page-Template-1772816546-CloudFrontURL` |
| `CloudFrontDomainName` | CloudFront domain only | `React-Landing-Page-Template-1772816546-CloudFrontDomainName` |
| `S3BucketName` | S3 bucket name | `React-Landing-Page-Template-1772816546-S3BucketName` |
| `DeploymentId` | Deployment identifier | (not exported) |

**Example Output:**
```
CloudFrontURL: https://d1234567890abc.cloudfront.net
CloudFrontDomainName: d1234567890abc.cloudfront.net
S3BucketName: react-landing-page-template-1772816546-frontend
DeploymentId: React-Landing-Page-Template-1772816546
```

## Security Features

### S3 Bucket Security
✅ All public access blocked  
✅ Encryption at rest (S3-managed)  
✅ Access only via CloudFront OAI  
✅ No direct S3 website hosting  
✅ IAM policy restricts access  

### CloudFront Security
✅ HTTPS enforced (HTTP → HTTPS redirect)  
✅ TLS 1.2+ required  
✅ Origin Access Identity (no public S3)  
✅ Compression enabled (reduces bandwidth)  
✅ Caching optimized (reduces origin hits)  

## Cost Optimization

**S3 Costs:**
- Standard storage class
- No versioning (reduces storage)
- Auto-delete objects (no orphaned data)

**CloudFront Costs:**
- Price Class 100 (lowest cost regions)
- Caching optimized (reduces data transfer)
- Compression enabled (reduces bandwidth)

**Estimated Monthly Cost:**
- S3: ~$0.023/GB/month + minimal requests
- CloudFront: ~$0.085/GB (first 10 TB) + $0.01 per 10,000 requests
- **Typical small site:** < $5/month

## CDK Commands

```bash
# Synthesize CloudFormation template
cd infra && npx cdk synth

# See what will be deployed
cd infra && npx cdk diff

# Deploy the stack
cd infra && npx cdk deploy

# List all stacks
cd infra && npx cdk ls

# Destroy the stack
cd infra && npx cdk destroy

# Bootstrap CDK (first time only)
cd infra && npx cdk bootstrap
```

## Environment Variables

The stack uses CDK default environment:
- **Account:** `process.env.CDK_DEFAULT_ACCOUNT` (from AWS credentials)
- **Region:** `process.env.CDK_DEFAULT_REGION` or `us-east-1` (default)

## Deployment Prerequisites

1. ✅ AWS CLI configured with valid credentials
2. ✅ AWS CDK CLI installed (`npm install -g aws-cdk`)
3. ✅ CDK bootstrapped in target account/region
4. ✅ Build artifacts exist in `build/` directory
5. ✅ Node.js 18+ installed

## File Structure

```
infra/
├── bin/
│   └── infra.ts              # CDK app entry point
├── lib/
│   └── frontend-stack.ts     # Frontend stack definition
├── test/
│   └── infra.test.ts         # Jest unit tests
├── cdk.json                  # CDK configuration
├── package.json              # Dependencies
├── tsconfig.json             # TypeScript config
├── STACK_DETAILS.md          # This file
└── INFRA_README.md           # Infrastructure overview
```

## CloudFormation Resources Created

| Resource Type | Count | Purpose |
|---------------|-------|---------|
| AWS::S3::Bucket | 1 | Website content storage |
| AWS::CloudFront::Distribution | 1 | Content delivery |
| AWS::CloudFront::Function | 1 | URL rewrite for SPA |
| AWS::CloudFront::CloudFrontOriginAccessIdentity | 1 | S3 access control |
| AWS::S3::BucketPolicy | 1 | Grant OAI read access |
| AWS::Lambda::Function | 1 | S3 deployment handler |
| AWS::IAM::Role | 1 | Lambda execution role |
| AWS::IAM::Policy | 1 | Lambda permissions |
| AWS::Logs::LogGroup | 1 | Lambda logs |
| AWS::Lambda::LayerVersion | 1 | AWS CLI layer for deployment |

**Total:** ~10 resources

## Performance Characteristics

**CloudFront:**
- Cache hit ratio: ~85-95% (after warm-up)
- Global edge locations: 400+
- Typical latency: < 50ms (regional)

**S3:**
- Durability: 99.999999999% (11 nines)
- Availability: 99.99%
- Request rate: 5,500 GET/HEAD per second per prefix

## Monitoring & Observability

**CloudWatch Metrics Available:**
- CloudFront: Requests, Bytes Downloaded, Error Rate, Cache Hit Rate
- S3: Bucket Size, Number of Objects, Requests
- Lambda (deployment): Invocations, Duration, Errors

**Logs:**
- CloudFront access logs: Can be enabled (to S3)
- S3 access logs: Can be enabled (to separate bucket)
- Lambda logs: Automatically sent to CloudWatch Logs

## Troubleshooting

### Common Issues

**1. Build directory not found**
```
Error: Cannot find asset at /path/to/build
```
**Solution:** Run `npm run build` or `yarn build` before CDK deployment

**2. CDK bootstrap required**
```
Error: This stack uses assets, so the toolkit stack must be deployed
```
**Solution:** Run `npx cdk bootstrap` in the target account/region

**3. CloudFront distribution taking long**
**Symptom:** Deployment stuck on CloudFront creation (15-20 minutes)  
**Solution:** This is normal. CloudFront distributions take time to propagate globally.

**4. SPA routes returning 404**
**Symptom:** Direct links to `/about` fail, but clicking links works  
**Solution:** URL rewrite function handles this. Check CloudFront Function logs.

## Next Steps

1. ✅ **Completed:** Create frontend-stack.ts
2. ✅ **Completed:** Configure deployment ID
3. ✅ **Completed:** Add URL rewrite function
4. ⏳ **Next:** Build React application
5. ⏳ **Next:** Deploy to AWS
6. ⏳ **Next:** Test CloudFront URL

## References

- [AWS CDK Documentation](https://docs.aws.amazon.com/cdk/)
- [CloudFront Functions](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/cloudfront-functions.html)
- [S3 Static Website Hosting](https://docs.aws.amazon.com/AmazonS3/latest/userguide/WebsiteHosting.html)
- [Create React App Deployment](https://create-react-app.dev/docs/deployment/)
