# Frontend Stack Configuration

## Stack Details

**Stack Name**: `FrontendStack-React-Landing-Page-Template-1772813661`  
**Deployment ID**: `React-Landing-Page-Template-1772813661`  
**Framework**: Create React App (React 17.0.1)  
**Build Output**: `../build` (relative to infra directory)

---

## Resources Created

### 1. S3 Bucket
- **Name**: `frontend-react-landing-page-template-1772813661`
- **Purpose**: Store static website assets (HTML, CSS, JS, images)
- **Security**: 
  - ✅ Block all public access
  - ✅ Private bucket (accessed via CloudFront OAI only)
  - ✅ Server-side encryption (S3-managed keys)
  - ✅ Auto-delete on stack removal
- **Versioning**: Disabled (not needed for static sites)

### 2. CloudFront Distribution
- **Purpose**: Global CDN for fast content delivery
- **Domain**: `*.cloudfront.net` (auto-generated)
- **Protocol**: HTTPS enforced (redirect from HTTP)
- **Compression**: Enabled (gzip/brotli)
- **HTTP Version**: HTTP/2 and HTTP/3 support
- **IPv6**: Enabled
- **Price Class**: 100 (North America, Europe)
- **Default Root Object**: `index.html`
- **TLS Version**: TLS 1.2+ (2021 policy)

### 3. CloudFront Function
- **Name**: `url-rewrite-React-Landing-Page-Template-1772813661`
- **Purpose**: SPA routing support for React Router
- **Event Type**: Viewer Request
- **Functionality**:
  ```javascript
  // Rewrites routes without file extensions to index.html
  // Example: /about -> /index.html
  // Static assets pass through: /static/js/main.js -> /static/js/main.js
  ```

### 4. Origin Access Identity (OAI)
- **Purpose**: Secure access from CloudFront to S3
- **Benefit**: S3 bucket remains private, accessible only via CloudFront

### 5. S3 Deployment
- **Source**: Local build directory (`../build`)
- **Destination**: S3 bucket
- **Features**:
  - ✅ Automatic upload of all build assets
  - ✅ CloudFront cache invalidation (`/*`)
  - ✅ Prune old files (removes deleted assets)
  - ✅ Triggered on every `cdk deploy`

---

## SPA Routing Configuration

### Problem
Single Page Applications (SPAs) like React use client-side routing. When users navigate to `/about` or refresh the page, CloudFront/S3 returns 404 because these routes don't exist as physical files.

### Solution: Multi-Layer Approach

#### Layer 1: CloudFront Function (Primary)
- Intercepts viewer requests BEFORE reaching S3
- Rewrites routes without file extensions to `/index.html`
- Preserves static asset requests (`.js`, `.css`, `.png`, etc.)
- **Performance**: Runs at CloudFront edge (fastest)

#### Layer 2: Error Responses (Fallback)
- **403 Forbidden** → Return `index.html` (HTTP 200)
- **404 Not Found** → Return `index.html` (HTTP 200)
- **TTL**: 5 minutes cache
- **Purpose**: Catch any requests that bypass the function

This ensures React Router can handle all routes client-side!

---

## Caching Strategy

### CloudFront Cache Policy
- **Policy**: `CACHING_OPTIMIZED` (managed by AWS)
- **TTL**: 
  - Min: 1 second
  - Default: 86400 seconds (24 hours)
  - Max: 31536000 seconds (365 days)
- **Query Strings**: Not forwarded (static site)
- **Headers**: Minimal forwarding
- **Cookies**: Not forwarded

### Cache Invalidation
- **Automatic**: Triggered after every deployment
- **Pattern**: `/*` (all files)
- **Purpose**: Ensures users get latest version immediately

---

## Security Features

### S3 Bucket Security
✅ Block all public access  
✅ Private bucket policy  
✅ Encryption at rest (S3-managed)  
✅ No public ACLs  
✅ Versioning disabled (cleanup)

### CloudFront Security
✅ HTTPS enforced (redirect HTTP → HTTPS)  
✅ TLS 1.2+ minimum  
✅ Origin Access Identity (no direct S3 access)  
✅ Viewer Protocol Policy: REDIRECT_TO_HTTPS  
✅ Allowed methods: GET, HEAD, OPTIONS only

---

## CloudFormation Outputs

The stack exports these values for easy access:

| Output | Description | Export Name |
|--------|-------------|-------------|
| **DistributionUrl** | `https://*.cloudfront.net` | `React-Landing-Page-Template-1772813661-DistributionUrl` |
| **BucketName** | S3 bucket name | `React-Landing-Page-Template-1772813661-BucketName` |
| **DistributionId** | CloudFront ID (for manual invalidation) | `React-Landing-Page-Template-1772813661-DistributionId` |
| **DeploymentId** | Deployment identifier | N/A |
| **BuildOutputPath** | Build directory used | N/A |

---

## Deployment Configuration

### Environment Variables
The stack accepts configuration via:
1. **CDK Context** (highest priority)
   ```bash
   cdk deploy -c deploymentId=custom-id -c buildOutputPath=./dist
   ```

2. **Environment Variables** (medium priority)
   ```bash
   export DEPLOYMENT_ID="custom-id"
   export BUILD_OUTPUT_PATH="./dist"
   ```

3. **Default Values** (lowest priority)
   - Deployment ID: `React-Landing-Page-Template-1772813661`
   - Build Output: `../build`

### Tags Applied
All resources are tagged with:
- `Project`: React-Landing-Page-Template
- `DeploymentId`: React-Landing-Page-Template-1772813661
- `ManagedBy`: AWS-CDK

---

## Cost Estimation

### S3 Storage
- **Typical React app**: 5-50 MB
- **Cost**: ~$0.001-0.01/month (first 50 GB free tier)

### CloudFront
- **First 1 TB**: Free tier (12 months) or $0.085/GB
- **Typical small site**: $0-5/month depending on traffic

### Total Estimated Cost
- **Development/Low Traffic**: ~$0-5/month
- **Production**: Scales with traffic

---

## URL Rewrite Function Details

### How It Works

```javascript
function handler(event) {
    var request = event.request;
    var uri = request.uri;
    
    // Check if the URI is missing a file extension
    if (!uri.includes('.')) {
        // This is a route, not a static asset
        request.uri = '/index.html';
    }
    
    // Handle directory indexes
    if (uri.endsWith('/')) {
        request.uri += 'index.html';
    }
    
    return request;
}
```

### Examples

| Original Request | Rewritten To | Reason |
|-----------------|--------------|--------|
| `/` | `/index.html` | Directory index |
| `/about` | `/index.html` | No file extension (route) |
| `/products/123` | `/index.html` | No file extension (route) |
| `/static/js/main.js` | `/static/js/main.js` | Has extension (static asset) |
| `/logo.png` | `/logo.png` | Has extension (static asset) |
| `/favicon.ico` | `/favicon.ico` | Has extension (static asset) |

---

## Build Integration

### Expected Directory Structure
```
React-Landing-Page-Template/
├── build/                    # React build output
│   ├── index.html           # Entry point
│   ├── static/
│   │   ├── css/
│   │   └── js/
│   ├── manifest.json
│   └── favicon.ico
└── infra/                   # CDK infrastructure
    ├── bin/infra.ts
    ├── lib/frontend-stack.ts
    └── cdk.out/            # Synthesized templates
```

### Build Command
From repository root:
```bash
yarn build
```

Output: `build/` directory with optimized production assets

---

## Deployment Steps

1. **Build the React app**
   ```bash
   yarn build
   ```

2. **Bootstrap CDK** (first time only)
   ```bash
   cd infra
   npx cdk bootstrap
   ```

3. **Synthesize CloudFormation**
   ```bash
   npx cdk synth
   ```

4. **Deploy the stack**
   ```bash
   npx cdk deploy --require-approval never
   ```

5. **Get the URL**
   ```bash
   # From CloudFormation outputs
   aws cloudformation describe-stacks \
     --stack-name FrontendStack-React-Landing-Page-Template-1772813661 \
     --query 'Stacks[0].Outputs'
   ```

---

## Testing the Deployment

### 1. Test the CloudFront URL
```bash
# Homepage
curl -I https://<distribution>.cloudfront.net/

# SPA Route (should return 200, not 404)
curl -I https://<distribution>.cloudfront.net/about

# Static Asset
curl -I https://<distribution>.cloudfront.net/static/js/main.js
```

### 2. Test SPA Routing in Browser
1. Open `https://<distribution>.cloudfront.net/`
2. Navigate to a route (e.g., `/about`)
3. Refresh the page - should work without 404
4. Check browser console - no errors

### 3. Test HTTPS Redirect
```bash
# HTTP should redirect to HTTPS
curl -I http://<distribution>.cloudfront.net/
# Look for: HTTP/1.1 301 Moved Permanently
# Location: https://<distribution>.cloudfront.net/
```

---

## Rollback Procedure

### Delete the Stack
```bash
cd infra
npx cdk destroy FrontendStack-React-Landing-Page-Template-1772813661
```

This will:
- Delete CloudFront distribution (takes 15-20 minutes)
- Empty and delete S3 bucket
- Remove CloudFront Function
- Remove Origin Access Identity
- Clean up all resources

### Manual Cleanup (if needed)
```bash
# List CloudFormation stacks
aws cloudformation list-stacks --stack-status-filter CREATE_COMPLETE UPDATE_COMPLETE

# Force delete if stack is stuck
aws cloudformation delete-stack \
  --stack-name FrontendStack-React-Landing-Page-Template-1772813661
```

---

## Troubleshooting

### Issue: 404 on React routes after refresh
**Cause**: CloudFront Function not working or error responses not configured  
**Solution**: Check CloudFront Function logs, verify error response configuration

### Issue: Old content still visible after deployment
**Cause**: CloudFront cache not invalidated  
**Solution**: Manual invalidation
```bash
aws cloudfront create-invalidation \
  --distribution-id <DISTRIBUTION_ID> \
  --paths "/*"
```

### Issue: Access Denied errors
**Cause**: S3 bucket policy or OAI misconfigured  
**Solution**: Verify OAI has read permissions on bucket

### Issue: Stack deployment fails
**Cause**: Resource limits, permissions, or conflicts  
**Solution**: Check CloudFormation events for specific error
```bash
aws cloudformation describe-stack-events \
  --stack-name FrontendStack-React-Landing-Page-Template-1772813661 \
  --max-items 20
```

---

## Next Steps

After deployment:
1. ✅ Test the CloudFront URL
2. ✅ Verify SPA routing works
3. ✅ Check all static assets load
4. ✅ Test on mobile devices
5. ✅ Configure custom domain (optional)
6. ✅ Set up CI/CD pipeline (optional)
7. ✅ Monitor CloudWatch metrics
8. ✅ Set up billing alarms

---

## References

- [AWS CDK Documentation](https://docs.aws.amazon.com/cdk/)
- [CloudFront Functions](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/cloudfront-functions.html)
- [S3 Static Website Hosting](https://docs.aws.amazon.com/AmazonS3/latest/userguide/WebsiteHosting.html)
- [Create React App Deployment](https://create-react-app.dev/docs/deployment/)
