# Quick Start Guide

## Prerequisites

Before running the deployment script, ensure you have:

1. **AWS Account** - Active AWS account
2. **AWS CLI** - Installed and configured with credentials
3. **Node.js** - Version 14 or higher
4. **npm or yarn** - Package manager

## Setup AWS Credentials

```bash
# Configure AWS credentials
aws configure

# You'll be prompted for:
# AWS Access Key ID: YOUR_ACCESS_KEY
# AWS Secret Access Key: YOUR_SECRET_KEY
# Default region name: us-east-1
# Default output format: json
```

## Deploy Your Application

### Option 1: Run the Automated Script (Recommended)

```bash
# From the repository root
./scripts/deploy.sh
```

This single command will:
- ✅ Check prerequisites
- ✅ Install dependencies
- ✅ Build your React app
- ✅ Bootstrap CDK
- ✅ Deploy to AWS
- ✅ Show your CloudFront URL

**Duration**: 15-20 minutes for first deployment

### Option 2: Manual Step-by-Step

```bash
# Step 1: Install dependencies
yarn install
cd infra && yarn install && cd ..

# Step 2: Build React app
yarn build

# Step 3: Bootstrap CDK (first time only)
cd infra
npx cdk bootstrap
npx cdk deploy FrontendStack-React-Landing-Page-Template-1772813661 --require-approval never
cd ..
```

## After Deployment

Once deployment completes, you'll see:

```
🚀 Your application is now live!

📍 CloudFront URL:
   https://d1234567890abc.cloudfront.net

🪣 S3 Bucket:
   frontend-react-landing-page-template-1772813661
```

**Visit the CloudFront URL** to see your deployed application!

## Update Your Deployment

To deploy changes:

```bash
# Make your code changes
# Then run the script again
./scripts/deploy.sh
```

Updates are faster (3-5 minutes) because CloudFront distribution already exists.

## Remove Deployment

To delete everything from AWS:

```bash
cd infra
npx cdk destroy FrontendStack-React-Landing-Page-Template-1772813661
```

## Troubleshooting

### "AWS credentials not configured"
Run: `aws configure`

### "Build failed"
Make sure all dependencies are installed: `yarn install`

### "CDK bootstrap required"
The script does this automatically, but you can run manually:
```bash
cd infra
npx cdk bootstrap
```

## Getting Help

- **Detailed documentation**: See `scripts/README.md`
- **Infrastructure details**: See `infra/STACK_CONFIGURATION.md`
- **AWS Console**: Check CloudFormation stacks for deployment status

## Security Note

⚠️ **Never commit AWS credentials to git!**

The deployment script reads credentials from:
- AWS CLI configuration (`~/.aws/credentials`)
- Environment variables
- IAM instance profiles (for EC2/Lambda)

## Next Steps

After successful deployment:
1. ✅ Test your CloudFront URL
2. ✅ Verify all pages work (SPA routing)
3. ✅ Check CloudWatch for metrics
4. ✅ Set up custom domain (optional)
5. ✅ Configure CI/CD (optional)
