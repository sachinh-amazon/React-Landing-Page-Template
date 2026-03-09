# Deployment Scripts

This directory contains automated deployment scripts for the React Landing Page Template.

## Available Scripts

### `deploy.sh`

Complete deployment script that handles the entire deployment process from build to CloudFront.

**Usage:**
```bash
./scripts/deploy.sh
```

**What it does:**

1. **Prerequisites Check** - Verifies Node.js, npm, and AWS CLI are installed
2. **AWS Credentials** - Checks AWS credentials and identifies account/region
3. **Build React App** - Runs `npm run build` to create production build
4. **Bootstrap CDK** - Ensures CDK is bootstrapped in your AWS account (first-time only)
5. **Deploy Stack** - Deploys CloudFormation stack with S3 + CloudFront
6. **Extract Outputs** - Retrieves bucket name, distribution ID, and website URL
7. **Upload to S3** - Syncs build files to S3 with optimized cache headers
8. **Invalidate Cache** - Creates CloudFront cache invalidation for immediate updates

**Requirements:**
- Node.js 14+ installed
- AWS CLI installed and configured
- AWS credentials with permissions for:
  - CloudFormation
  - S3
  - CloudFront
  - IAM (for CDK bootstrap)
  - Lambda (for custom resources)

**Configuration:**
- Deployment ID: `React-Landing-Page-Template-1773064041`
- Stack Name: `FrontendStack-React-Landing-Page-Template-1773064041`

**Cache Strategy:**
- Static assets (JS/CSS/images): 1 year cache (`max-age=31536000,immutable`)
- HTML files: No cache (`max-age=0,must-revalidate`)
- JSON files: No cache (`max-age=0,must-revalidate`)

**Outputs:**
- Creates `cdk-outputs.json` with stack outputs
- Displays website URL upon completion

**Example Output:**
```
=========================================
✅ DEPLOYMENT COMPLETE
=========================================

🌐 Your website is now live at:
   https://d1234567890abc.cloudfront.net

Stack: FrontendStack-React-Landing-Page-Template-1773064041
Region: us-east-1
```

## Cleanup

To remove all deployed resources:

```bash
cd infra
DEPLOYMENT_ID=React-Landing-Page-Template-1773064041 npx cdk destroy
```

This will:
- Delete the CloudFormation stack
- Remove S3 buckets (including all files)
- Delete CloudFront distribution
- Clean up all associated resources

## Manual Deployment Steps

If you prefer to run commands manually:

```bash
# 1. Build React app
npm run build

# 2. Bootstrap CDK (first time only)
cd infra
npx cdk bootstrap

# 3. Deploy infrastructure
DEPLOYMENT_ID=React-Landing-Page-Template-1773064041 npx cdk deploy

# 4. Upload files to S3
aws s3 sync ../build/ s3://YOUR-BUCKET-NAME/ --delete

# 5. Invalidate CloudFront cache
aws cloudfront create-invalidation --distribution-id YOUR-DIST-ID --paths "/*"
```

## Troubleshooting

### "AWS credentials not configured"
Run: `aws configure` and provide your credentials

### "CDK bootstrap failed"
Ensure you have administrator access to your AWS account

### "Build directory not created"
Check that `npm run build` completes successfully

### "Access Denied" on S3 sync
Verify the bucket name from stack outputs matches what you're using

### CloudFront invalidation takes time
Cache invalidation typically takes 1-2 minutes to complete. Your old content may be visible until the invalidation finishes.

## Cost Estimate

Approximate monthly costs (us-east-1):
- S3 storage: ~$0.023/GB
- CloudFront data transfer: ~$0.085/GB (first 10TB)
- CloudFront requests: ~$0.0075 per 10,000 requests
- Lambda (auto-delete): Free tier eligible

Typical small site: **$1-5/month**

## Support

For issues or questions:
1. Check CloudFormation stack events for error details
2. Review CloudWatch logs for Lambda function errors
3. Verify AWS service quotas haven't been exceeded
