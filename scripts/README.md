# Deployment Scripts

This directory contains automation scripts for deploying the React Landing Page Template to AWS.

## Scripts

### `deploy.sh` - Complete Deployment Automation

**Purpose**: Automated end-to-end deployment script that handles building and deploying the React application to AWS using CDK.

**What it does**:
1. ✅ Validates prerequisites (Node.js, AWS CLI, CDK, credentials)
2. ✅ Installs dependencies (root and infrastructure)
3. ✅ Builds the React application (`yarn build`)
4. ✅ Bootstraps CDK in your AWS account (if needed)
5. ✅ Synthesizes CloudFormation template
6. ✅ Deploys infrastructure to AWS (S3 + CloudFront)
7. ✅ Displays CloudFront URL and deployment outputs

---

## Usage

### First Time Deployment

```bash
# Make sure you have AWS credentials configured
aws configure

# Run the deployment script
./scripts/deploy.sh
```

The script will:
- Check all prerequisites
- Install dependencies
- Build the React app
- Bootstrap CDK (first time only)
- Deploy to AWS
- Display your CloudFront URL

**Expected Duration**: 15-20 minutes (CloudFront distribution creation takes time)

---

### Update Existing Deployment

To update an existing deployment with new changes:

```bash
# Make your changes to the React code
# Then run the deployment script again
./scripts/deploy.sh
```

The script will:
- Rebuild the React application
- Update the S3 bucket with new files
- Invalidate CloudFront cache
- Display the updated CloudFront URL

**Expected Duration**: 3-5 minutes (updates are faster)

---

## Prerequisites

The deployment script checks for these requirements:

### Required Tools
- **Node.js** (v14+)
- **npm** or **yarn**
- **AWS CLI** (v2 recommended)
- **AWS CDK** (installed automatically if missing)

### AWS Requirements
- AWS account with appropriate permissions
- AWS credentials configured (`aws configure`)
- Permissions needed:
  - S3: Create/manage buckets
  - CloudFront: Create/manage distributions
  - CloudFormation: Create/update stacks
  - IAM: Create roles and policies (for CDK bootstrap)

---

## Configuration

### Deployment ID
The script uses a unique deployment ID to prevent resource conflicts:

```bash
DEPLOYMENT_ID="React-Landing-Page-Template-1772813661"
STACK_NAME="FrontendStack-${DEPLOYMENT_ID}"
```

### Customization
You can customize these variables in `deploy.sh`:

```bash
BUILD_OUTPUT="build"        # React build output directory
INFRA_DIR="infra"          # CDK infrastructure directory
```

---

## Output

After successful deployment, the script displays:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🚀 Your application is now live!
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📍 CloudFront URL:
   https://d1234567890abc.cloudfront.net

🪣 S3 Bucket:
   frontend-react-landing-page-template-1772813661

🌐 Distribution ID:
   E1234567890ABC

⏱️  Note: CloudFront may take 5-10 minutes to fully propagate globally

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

Outputs are also saved to `cdk-outputs.json` in the repository root.

---

## Deployment Steps Explained

### Step 1: Check Prerequisites
Validates that all required tools are installed and AWS credentials are configured.

```bash
✅ node is installed
ℹ️  Node.js version: v18.x.x
✅ yarn is installed
ℹ️  Yarn version: 1.x.x
✅ aws is installed
ℹ️  aws-cli/2.x.x
✅ AWS credentials are configured
ℹ️  AWS Account: 123456789012
ℹ️  AWS Region: us-east-1
```

### Step 2: Install Dependencies
Installs Node.js dependencies for both the React app and CDK infrastructure.

```bash
yarn install                    # Root dependencies
cd infra && yarn install       # Infrastructure dependencies
```

### Step 3: Build React Application
Runs the production build and displays build statistics.

```bash
yarn build
# Output: build/ directory with optimized production assets
```

### Step 4: Bootstrap CDK
Prepares your AWS account for CDK deployments (one-time setup per account/region).

```bash
npx cdk bootstrap aws://ACCOUNT/REGION
# Creates CDKToolkit stack with S3 bucket and IAM roles
```

### Step 5: Synthesize CloudFormation Template
Generates CloudFormation template from CDK code.

```bash
npx cdk synth FrontendStack-React-Landing-Page-Template-1772813661
# Output: infra/cdk.out/ directory with CloudFormation templates
```

### Step 6: Deploy to AWS
Deploys the CloudFormation stack to create/update infrastructure.

```bash
npx cdk deploy --require-approval never --outputs-file cdk-outputs.json
```

Creates:
- S3 bucket for static hosting
- CloudFront distribution
- CloudFront Function (SPA routing)
- Origin Access Identity
- Uploads build files to S3
- Invalidates CloudFront cache

### Step 7: Display Results
Shows deployment outputs including CloudFront URL.

---

## Troubleshooting

### Error: AWS credentials not configured
```bash
❌ AWS credentials are not configured
```

**Solution**:
```bash
aws configure
# Enter your AWS Access Key ID, Secret Access Key, and region
```

### Error: Build directory not found
```bash
❌ Build directory 'build' not found
```

**Solution**: Make sure the React build completes successfully. Check `package.json` has a `build` script.

### Error: CDK bootstrap required
```bash
❌ This stack uses assets, so the toolkit stack must be deployed
```

**Solution**: The script handles this automatically, but you can manually run:
```bash
cd infra
npx cdk bootstrap
```

### Error: CloudFormation stack already exists
This is normal for updates. The script will update the existing stack.

### Error: Insufficient permissions
```bash
❌ User is not authorized to perform: cloudformation:CreateStack
```

**Solution**: Ensure your AWS user has the necessary IAM permissions. Required permissions:
- CloudFormation: Full access
- S3: Create/manage buckets
- CloudFront: Create/manage distributions
- IAM: Pass role (for CDK execution role)

---

## Manual Deployment (Alternative)

If you prefer to run steps manually:

```bash
# 1. Build the React app
yarn build

# 2. Bootstrap CDK (first time only)
cd infra
npx cdk bootstrap

# 3. Deploy the stack
npx cdk deploy FrontendStack-React-Landing-Page-Template-1772813661 \
  --require-approval never \
  --outputs-file ../cdk-outputs.json
```

---

## Rollback / Cleanup

### Delete the Deployment

To completely remove the deployed infrastructure:

```bash
cd infra
npx cdk destroy FrontendStack-React-Landing-Page-Template-1772813661
```

This will:
- Delete the CloudFront distribution (takes 15-20 minutes)
- Empty and delete the S3 bucket
- Remove all related resources
- Delete the CloudFormation stack

**Warning**: This action cannot be undone. Your website will be taken offline.

---

## CI/CD Integration

### GitHub Actions Example

```yaml
name: Deploy to AWS

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Setup Node.js
        uses: actions/setup-node@v3
        with:
          node-version: '18'
      
      - name: Configure AWS Credentials
        uses: aws-actions/configure-aws-credentials@v2
        with:
          aws-access-key-id: ${{ secrets.AWS_ACCESS_KEY_ID }}
          aws-secret-access-key: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
          aws-region: us-east-1
      
      - name: Deploy
        run: ./scripts/deploy.sh
```

### GitLab CI Example

```yaml
deploy:
  stage: deploy
  image: node:18
  before_script:
    - apt-get update && apt-get install -y awscli
    - aws configure set aws_access_key_id $AWS_ACCESS_KEY_ID
    - aws configure set aws_secret_access_key $AWS_SECRET_ACCESS_KEY
    - aws configure set region us-east-1
  script:
    - chmod +x scripts/deploy.sh
    - ./scripts/deploy.sh
  only:
    - main
```

---

## Environment Variables

The deployment script respects these environment variables:

```bash
# AWS Configuration
export AWS_PROFILE=my-profile           # Use specific AWS profile
export AWS_REGION=us-west-2            # Override default region

# CDK Configuration
export CDK_DEFAULT_ACCOUNT=123456789012
export CDK_DEFAULT_REGION=us-west-2
```

---

## Logs and Debugging

### Enable Debug Mode

For verbose output, run the script with debug mode:

```bash
bash -x ./scripts/deploy.sh
```

### Check CDK Logs

```bash
cd infra
npx cdk synth --verbose
npx cdk deploy --verbose
```

### Check CloudFormation Events

```bash
aws cloudformation describe-stack-events \
  --stack-name FrontendStack-React-Landing-Page-Template-1772813661 \
  --max-items 20
```

---

## Performance Tips

### Faster Deployments
- **Incremental builds**: Only changed files are uploaded to S3
- **Cache invalidation**: Only invalidates CloudFront when files change
- **Parallel execution**: CDK deploys resources in parallel when possible

### Cost Optimization
- **CloudFront Price Class**: Set to 100 (North America + Europe) for cost savings
- **S3 Storage**: Auto-delete on stack removal prevents orphaned data
- **CDK Assets**: Cleaned up automatically by CDK

---

## Support

For issues or questions:
- Check the [troubleshooting section](#troubleshooting)
- Review CloudFormation events in AWS Console
- Check `infra/STACK_CONFIGURATION.md` for detailed architecture documentation
- Review CDK output in `infra/cdk.out/`

---

## Files Created by Script

After running the deployment script:

```
React-Landing-Page-Template/
├── build/                    # React production build
├── infra/
│   ├── cdk.out/             # CloudFormation templates
│   └── node_modules/        # CDK dependencies
├── node_modules/            # React dependencies
├── cdk-outputs.json         # Deployment outputs
└── scripts/
    ├── deploy.sh            # This deployment script
    └── README.md            # This file
```

---

## Version History

- **v1.0.0** (2024): Initial deployment script with full automation
  - Prerequisites validation
  - Dependency installation
  - React build
  - CDK bootstrap
  - CloudFormation deployment
  - Output display

---

## Related Documentation

- **Infrastructure Details**: See `infra/STACK_CONFIGURATION.md`
- **CDK Code**: See `infra/lib/frontend-stack.ts`
- **AWS CDK Guide**: https://docs.aws.amazon.com/cdk/
- **CloudFront Documentation**: https://docs.aws.amazon.com/cloudfront/
- **React Deployment**: https://create-react-app.dev/docs/deployment/
