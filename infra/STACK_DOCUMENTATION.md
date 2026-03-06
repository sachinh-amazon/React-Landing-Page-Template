# Frontend Stack Documentation

## Overview

The `FrontendStack` is a CDK stack that deploys a React application to AWS using S3 for storage and CloudFront for content delivery.

## Stack Name

**Stack ID**: `FrontendStack-React-Landing-Page-Template-1772809508`

This uses the deployment ID as a suffix to avoid conflicts with parallel deployments.

## Resources Created

### 1. S3 Bucket (`WebsiteBucket`)

**Bucket Name**: `react-landing-page-template-1772809508-website`

**Configuration**:
- ✅ **Encryption**: S3-Managed (AES256)
- ✅ **Block Public Access**: All public access blocked
- ✅ **SSL/TLS**: Enforced (rejects non-HTTPS requests)
- ✅ **Auto-delete Objects**: Enabled (cleans up on stack deletion)
- ✅ **Removal Policy**: DESTROY (removes bucket on stack deletion)

**Bucket Policy**:
- Denies all non-SSL requests
- Grants CloudFront access via Origin Access Control (OAC)
- Allows CDK custom resource for auto-deletion

### 2. CloudFront Function (`UrlRewriteFunction`)

**Function Name**: `React-Landing-Page-Template-1772809508-url-rewrite`

**Purpose**: Handles SPA (Single Page Application) routing

**Logic**:
```javascript
function handler(event) {
  var request = event.request;
  var uri = request.uri;
  
  // Check if the URI has a file extension
  if (!uri.includes('.')) {
    // If it's a directory path (ends with /), append index.html
    if (uri.endsWith('/')) {
      request.uri = uri + 'index.html';
    } else {
      // For SPA routing, rewrite to index.html
      request.uri = '/index.html';
    }
  }
  
  return request;
}
```

**Behavior**:
- URLs with file extensions (`.js`, `.css`, `.png`, etc.) → Served as-is
- URLs ending with `/` → Append `index.html`
- URLs without extensions → Rewrite to `/index.html` (enables client-side routing)

**Event Type**: `VIEWER_REQUEST` (runs before CloudFront checks cache)

### 3. CloudFront Distribution

**Configuration**:

#### Origin
- **Type**: S3 Bucket Origin with Origin Access Control (OAC)
- **Access**: Secured via OAC (modern replacement for OAI)
- **Bucket**: `react-landing-page-template-1772809508-website`

#### Default Behavior
- **Viewer Protocol**: REDIRECT_TO_HTTPS (all HTTP → HTTPS)
- **Allowed Methods**: GET, HEAD, OPTIONS
- **Cached Methods**: GET, HEAD, OPTIONS
- **Compression**: Enabled (gzip, brotli)
- **Cache Policy**: CACHING_OPTIMIZED (AWS managed policy)
- **Function**: URL rewrite function attached

#### Default Root Object
- `index.html`

#### Error Responses
| HTTP Status | Response Status | Response Page | TTL |
|-------------|-----------------|---------------|-----|
| 403 | 200 | /index.html | 5 minutes |
| 404 | 200 | /index.html | 5 minutes |

This configuration ensures that React Router (or other SPA routers) work correctly by serving `index.html` for all routes.

#### Price Class
- **PriceClass_100**: North America and Europe only (lowest cost)

### 4. Bucket Deployment

Automatically deploys the built React application from `../build` to the S3 bucket.

**Features**:
- **Sources**: Build output directory (`../build`)
- **Destination**: Website bucket
- **Invalidation**: Automatically invalidates CloudFront cache (`/*`)
- **Prune**: Removes old files not present in new deployment
- **Memory**: 512 MB Lambda function for deployment

## CloudFormation Outputs

| Output Name | Description | Export Name |
|-------------|-------------|-------------|
| **DistributionURL** | CloudFront Distribution URL | `React-Landing-Page-Template-1772809508-DistributionURL` |
| **DistributionId** | CloudFront Distribution ID | `React-Landing-Page-Template-1772809508-DistributionId` |
| **BucketName** | S3 Bucket Name | `React-Landing-Page-Template-1772809508-BucketName` |
| **DeploymentId** | Deployment ID | `React-Landing-Page-Template-1772809508-DeploymentId` |

## Environment Variables

The stack accepts configuration via environment variables:

| Variable | Default | Description |
|----------|---------|-------------|
| `DEPLOYMENT_ID` | `React-Landing-Page-Template-1772809508` | Unique deployment identifier |
| `BUILD_OUTPUT_DIR` | `../build` | Directory containing built React app |

## Usage

### Synthesize CloudFormation Template

```bash
cd infra
npx cdk synth
```

### Deploy to AWS

```bash
cd infra
export DEPLOYMENT_ID=React-Landing-Page-Template-1772809508
export BUILD_OUTPUT_DIR=../build
npx cdk deploy
```

### View Outputs

```bash
cd infra
npx cdk deploy --outputs-file outputs.json
cat outputs.json
```

### Destroy Stack

```bash
cd infra
npx cdk destroy
```

## Security Features

### S3 Bucket Security
✅ All public access blocked  
✅ Encryption at rest (S3-managed keys)  
✅ SSL/TLS enforced  
✅ CloudFront access only (via OAC)  

### CloudFront Security
✅ HTTPS redirect (no HTTP access)  
✅ Origin Access Control (OAC)  
✅ Modern security headers  
✅ Compression enabled  

### IAM Permissions
✅ Least privilege access  
✅ Service-specific principals  
✅ Condition-based access control  

## Architecture Diagram

```
┌─────────────┐
│   Browser   │
└──────┬──────┘
       │ HTTPS
       ▼
┌─────────────────────────────────────┐
│      CloudFront Distribution        │
│  ┌───────────────────────────────┐  │
│  │   URL Rewrite Function        │  │
│  │   (SPA Routing Support)       │  │
│  └───────────────────────────────┘  │
│                                      │
│  - HTTPS Redirect                    │
│  - Compression                       │
│  - Caching                           │
│  - Error Page Handling               │
└──────────────┬───────────────────────┘
               │ OAC
               ▼
┌─────────────────────────────────────┐
│         S3 Bucket                   │
│  react-landing-page-template-*      │
│                                      │
│  - Private (no public access)       │
│  - Encrypted (AES256)               │
│  - SSL enforced                     │
│  - Contains built React app         │
└─────────────────────────────────────┘
```

## React Router Support

The URL rewrite function ensures that React Router (and other client-side routing libraries) work correctly:

1. User requests `/about` (no file extension)
2. CloudFront Function rewrites to `/index.html`
3. S3 returns `index.html`
4. React Router in browser handles `/about` route

This eliminates the common "404 on refresh" problem with SPAs.

## Cost Optimization

- **Price Class 100**: Only uses North America and Europe edge locations
- **Optimized Caching**: Uses AWS managed cache policy for best performance
- **Compression**: Reduces bandwidth costs
- **S3 Lifecycle**: Auto-delete enabled (no orphaned objects)

## Deployment Process

1. **Build React App**: `npm run build` creates `build/` directory
2. **CDK Deploy**: Uploads assets to CDK staging bucket
3. **CloudFormation**: Creates S3, CloudFront, and function resources
4. **Bucket Deployment**: Lambda copies files from `build/` to S3
5. **Cache Invalidation**: CloudFront cache invalidated for `/*`
6. **Outputs**: Distribution URL available in stack outputs

## Troubleshooting

### Issue: 403 Forbidden
- Check OAC policy on S3 bucket
- Verify CloudFront distribution is fully deployed
- Check S3 bucket policy includes CloudFront access

### Issue: 404 Not Found
- Verify `index.html` exists in S3 bucket
- Check URL rewrite function is attached
- Verify error response configuration

### Issue: Old Content Served
- CloudFront cache may not be invalidated
- Wait for cache TTL to expire or manually invalidate
- Check `distributionPaths: ['/*']` in BucketDeployment

### Issue: Deployment Fails
- Ensure build directory exists: `../build`
- Check AWS credentials are configured
- Verify CDK bootstrap has been run
- Check bucket name is globally unique (lowercase)

## Next Steps

1. ✅ **Stack Created**: Frontend stack is defined
2. ⏭️ **Build App**: Run `npm run build` in project root
3. ⏭️ **Bootstrap CDK**: Run `npx cdk bootstrap` (if first time)
4. ⏭️ **Deploy**: Run `npx cdk deploy` to create resources
5. ⏭️ **Access**: Use CloudFront URL from outputs

---

**Created**: 2026-03-06  
**Stack Name**: `FrontendStack-React-Landing-Page-Template-1772809508`  
**Deployment ID**: `React-Landing-Page-Template-1772809508`
