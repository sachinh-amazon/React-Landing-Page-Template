# AWS Deployment Guide

This document describes how to deploy the React Landing Page Template to AWS using S3 and CloudFront.

## Architecture

```
┌─────────────┐      ┌──────────────────┐      ┌─────────────────┐
│   Browser   │─────▶│   CloudFront     │─────▶│   S3 Bucket     │
│   (User)    │      │   Distribution   │      │  (Static Files) │
└─────────────┘      └──────────────────┘      └─────────────────┘
                            │
                            ▼
                     ┌──────────────────┐
                     │  CloudFront      │
                     │  Function        │
                     │  (URL Rewrite)   │
                     └──────────────────┘
```

## Deployment ID

**React-Landing-Page-Template-1772807429**

This unique ID is used for all AWS resource naming to avoid conflicts.

## AWS Resources Created

### S3 Bucket
- **Name**: `rlpt-react-landing-page-template-1772807429-bucket`
- **Purpose**: Store static website files
- **Access**: Private (accessed only via CloudFront OAI)
- **Encryption**: S3-managed (AES256)

### CloudFront Distribution
- **Purpose**: Global CDN for content delivery
- **HTTPS**: Enforced (HTTP redirects to HTTPS)
- **Compression**: Enabled (gzip/brotli)
- **Caching**: Enabled for static assets
- **Custom Error Pages**: 404/403 → index.html (SPA support)

### CloudFront Function
- **Name**: `url-rewrite-React-Landing-Page-Template-1772807429`
- **Purpose**: Handle client-side routing for React SPA
- **Logic**: Rewrite requests without file extensions to /index.html

### CloudFormation Stack
- **Name**: `ReactLandingPageTemplate1772807429Stack`
- **Description**: Complete infrastructure as code
- **Outputs**: Bucket name, Distribution ID, Website URL

## Quick Start

### 1. Prerequisites

Ensure you have:
- Node.js 14+ and npm
- AWS CLI configured with credentials
- AWS CDK installed globally

```bash
# Install AWS CDK
npm install -g aws-cdk

# Configure AWS CLI
aws configure
```

### 2. Deploy

Run the deployment script:

```bash
./scripts/deploy.sh
```

This will:
1. Check prerequisites
2. Install dependencies
3. Build the React application
4. Bootstrap CDK (if needed)
5. Deploy to AWS
6. Display the CloudFront URL

### 3. Access Your Site

After deployment completes, access your site at:
```
https://[distribution-id].cloudfront.net
```

The exact URL will be displayed at the end of deployment.

## Manual Deployment Steps

If you prefer to run commands manually:

### Build Frontend
```bash
npm install
npm run build
```

### Deploy Infrastructure
```bash
cd infra
npm install
npm run build
npx cdk bootstrap  # First time only
npx cdk deploy --require-approval never
```

## Configuration Files

### infra/bin/infra.ts
Entry point for CDK application with deployment ID configuration.

### infra/lib/frontend-stack.ts
CDK stack defining S3, CloudFront, and all AWS resources.

### scripts/deploy.sh
Automated deployment script with all steps.

## Outputs

After deployment, check `cdk-outputs.json` for:
- **BucketName**: S3 bucket name
- **DistributionId**: CloudFront distribution ID
- **DistributionDomainName**: CloudFront domain
- **WebsiteURL**: Full HTTPS URL to access the site

## Updates

To deploy updates:

```bash
# Make changes to your React code
# Then re-run the deployment script
./scripts/deploy.sh
```

The script will:
- Rebuild the application
- Deploy new files to S3
- Invalidate CloudFront cache automatically

## Cleanup

To remove all AWS resources:

```bash
cd infra
npx cdk destroy
```

This will delete:
- CloudFront distribution
- S3 bucket and all files
- CloudFront function
- All associated resources

## Costs

Estimated AWS costs (as of 2024):
- **S3**: ~$0.023/GB/month storage
- **CloudFront**: Free tier 1TB/month transfer, then ~$0.085/GB
- **CloudFormation**: No charge
- **Total**: Typically < $5/month for small sites within free tier

## Troubleshooting

### Deployment fails with "CDK not bootstrapped"
```bash
cd infra
npx cdk bootstrap
```

### Build fails
```bash
# Clean and reinstall dependencies
rm -rf node_modules package-lock.json
npm install
npm run build
```

### CloudFront shows 403 error
- Check that S3 bucket policy allows CloudFront OAI access
- Verify index.html exists in the S3 bucket
- Wait a few minutes for CloudFront to propagate

### Updates not showing
CloudFront caches content. Wait 5-10 minutes or manually invalidate:
```bash
aws cloudfront create-invalidation \
  --distribution-id YOUR_DISTRIBUTION_ID \
  --paths "/*"
```

## Support

For issues:
1. Check CloudFormation console for stack events
2. Review CDK deployment output for errors
3. Verify AWS credentials and permissions
4. Check the scripts/README.md for detailed troubleshooting

## License

This deployment configuration is part of the React Landing Page Template project.
