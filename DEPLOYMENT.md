# AWS Deployment Guide

This guide explains how to deploy the React Landing Page Template to AWS using the automated deployment script.

## Quick Start

```bash
# Make sure you have AWS credentials configured
aws configure

# Run the deployment script
./scripts/deploy.sh
```

That's it! The script handles everything from building the app to deploying infrastructure.

## Deployment Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        Internet Users                        │
└────────────────────────────┬────────────────────────────────┘
                             │
                             │ HTTPS
                             ▼
                    ┌────────────────┐
                    │   CloudFront   │
                    │  Distribution  │
                    │                │
                    │  • CDN Caching │
                    │  • HTTPS       │
                    │  • URL Rewrite │
                    └────────┬───────┘
                             │
                             │
                             ▼
                    ┌────────────────┐
                    │   S3 Bucket    │
                    │                │
                    │  • Static Site │
                    │  • Build Files │
                    └────────────────┘
```

## What Gets Deployed

### AWS Resources

1. **S3 Bucket**
   - Name: `react-landing-page-react-landing-page-template-1772804835`
   - Purpose: Hosts static website files
   - Access: Public read via bucket policy
   - Features: CORS enabled, auto-delete on stack removal

2. **CloudFront Distribution**
   - Purpose: CDN for global content delivery
   - Features:
     - HTTPS enforcement (HTTP → HTTPS redirect)
     - Gzip compression
     - Optimized caching
     - Custom error responses (404/403 → index.html)
     - URL rewrite function for SPA routing

3. **CloudFront Function**
   - Name: `url-rewrite-React-Landing-Page-Template-1772804835`
   - Purpose: Rewrites URLs without file extensions to `/index.html`
   - Enables: Client-side routing for React Router

4. **IAM Role & Lambda**
   - Purpose: Custom resource for S3 auto-cleanup
   - Automatically removes S3 objects when stack is deleted

### Stack Name

`ReactLandingPageTemplate1772804835Stack`

### Deployment ID

`React-Landing-Page-Template-1772804835`

## Deployment Process

The `./scripts/deploy.sh` script performs these steps:

### 1. Prerequisites Check ✓
- Verifies Node.js is installed
- Verifies npm is installed  
- Verifies AWS CLI is installed
- Shows versions of all tools

### 2. Frontend Dependencies ✓
- Runs `npm install` in root directory
- Installs React and all app dependencies
- Skips if `node_modules` already exists

### 3. Build Application ✓
- Runs `npm run build`
- Creates optimized production build
- Outputs to `build/` directory
- Fails if build directory is not created

### 4. CDK Dependencies ✓
- Changes to `infra/` directory
- Runs `npm install`
- Installs AWS CDK libraries
- Skips if dependencies already installed

### 5. Bootstrap CDK ✓
- Runs `npx cdk bootstrap aws://ACCOUNT/REGION`
- Creates CDK toolkit stack (first time only)
- Prepares S3 bucket for CDK assets
- Safe to run multiple times

### 6. Deploy Infrastructure ✓
- Runs `npx cdk deploy` with auto-approval
- Creates/updates CloudFormation stack
- Provisions S3 bucket and CloudFront
- Saves outputs to `cdk-outputs.json`

### 7. Upload Content ✓
- Syncs `build/` directory to S3 bucket
- Uses `aws s3 sync` with `--delete` flag
- Removes old files not in current build

### 8. Invalidate Cache ✓
- Creates CloudFront invalidation for `/*`
- Ensures users get the latest content
- Non-blocking (runs in background)

## Output Files

### cdk-outputs.json

Contains deployment information:

```json
{
  "ReactLandingPageTemplate1772804835Stack": {
    "DistributionUrl": "https://dxxxxx.cloudfront.net",
    "BucketName": "react-landing-page-react-landing-page-template-1772804835",
    "DistributionId": "EXXXXX"
  }
}
```

## Environment Variables

### Optional Configuration

```bash
# Use a specific AWS profile
AWS_PROFILE=my-profile ./scripts/deploy.sh

# Deploy to a different region
AWS_REGION=us-west-2 ./scripts/deploy.sh

# Override account ID
AWS_ACCOUNT=123456789012 ./scripts/deploy.sh

# Combine multiple variables
AWS_PROFILE=prod AWS_REGION=eu-west-1 ./scripts/deploy.sh
```

## Manual Deployment Steps

If you prefer to run commands manually instead of using the script:

```bash
# 1. Build frontend
npm install
npm run build

# 2. Deploy infrastructure
cd infra
npm install
npx cdk bootstrap aws://891377019637/us-east-1
npx cdk deploy ReactLandingPageTemplate1772804835Stack --require-approval never

# 3. Upload to S3 (replace BUCKET_NAME with output from CDK)
aws s3 sync ../build/ s3://BUCKET_NAME/ --delete

# 4. Invalidate CloudFront cache (replace DISTRIBUTION_ID)
aws cloudfront create-invalidation --distribution-id DISTRIBUTION_ID --paths "/*"
```

## Accessing Your Application

After deployment completes, your application will be available at the CloudFront URL shown in the output:

```
https://dxxxxx.cloudfront.net
```

**Note:** CloudFront distributions take 5-10 minutes to fully propagate globally.

## Updating Your Application

To deploy updates:

1. Make changes to your React code
2. Run `./scripts/deploy.sh` again
3. The script will:
   - Rebuild the application
   - Update the CDK stack (if infrastructure changed)
   - Upload new files to S3
   - Invalidate CloudFront cache

## Tearing Down

To remove all AWS resources:

```bash
cd infra
npx cdk destroy ReactLandingPageTemplate1772804835Stack
```

This will:
- Delete the CloudFront distribution
- Delete the S3 bucket and all files
- Remove the CloudFormation stack
- Clean up all associated resources

## Cost Estimation

Estimated monthly costs (with typical usage):

- **S3 Storage**: ~$0.10 (for build files)
- **CloudFront**: ~$1-5 (depends on traffic)
- **Data Transfer**: ~$0.50-2 (depends on traffic)

**Total**: ~$2-7 per month for low-traffic sites

Note: Costs scale with traffic. See [AWS Pricing](https://aws.amazon.com/pricing/) for details.

## Troubleshooting

### Build Fails

```bash
# Clear caches and reinstall
rm -rf node_modules build
npm install
npm run build
```

### CDK Bootstrap Fails

```bash
# Check AWS credentials
aws sts get-caller-identity

# Bootstrap with explicit account/region
cd infra
npx cdk bootstrap aws://YOUR_ACCOUNT_ID/YOUR_REGION
```

### Deployment Fails

```bash
# Check CloudFormation console for error details
# Or view logs:
cd infra
npx cdk deploy --verbose
```

### CloudFront Not Updating

CloudFront caching may delay updates. Wait 5-10 minutes or:

```bash
# Manual invalidation
aws cloudfront create-invalidation \
  --distribution-id YOUR_DISTRIBUTION_ID \
  --paths "/*"
```

## Security Best Practices

✓ **HTTPS Only**: CloudFront enforces HTTPS  
✓ **No Credentials in Code**: Uses AWS IAM roles  
✓ **Least Privilege**: S3 bucket policy allows only necessary access  
✓ **Auto-Cleanup**: Resources deleted when stack is destroyed  
✓ **Tagged Resources**: All resources tagged for tracking  

## Support

For issues or questions:

1. Check the `scripts/README.md` file
2. Review CloudFormation console for stack events
3. Check CloudWatch logs for Lambda/CDK errors
4. Verify AWS credentials and permissions

---

**Deployment ID**: React-Landing-Page-Template-1772804835  
**Stack Name**: ReactLandingPageTemplate1772804835Stack  
**Region**: us-east-1  
**Account**: 891377019637
