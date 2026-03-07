# Deployment Scripts

This directory contains scripts for deploying the React Landing Page Template to AWS.

## deploy.sh

Automated deployment script that handles the complete deployment process.

### What it does

The script performs the following steps:

1. **Prerequisites Check**: Verifies Node.js, npm/yarn, AWS CLI, and credentials
2. **Install Dependencies**: Installs frontend and CDK dependencies
3. **Build Application**: Creates production build of React app
4. **CDK Bootstrap**: Bootstraps CDK environment (if needed)
5. **Synthesize Template**: Generates CloudFormation template
6. **Deploy Stack**: Deploys infrastructure to AWS
7. **Extract Outputs**: Gets CloudFront URL, Distribution ID, and Bucket name
8. **Upload Artifacts**: Syncs build files to S3 with optimized cache settings
9. **Create Invalidation**: Invalidates CloudFront cache
10. **Display Results**: Shows deployment information and URL

### Usage

```bash
# From repository root
./scripts/deploy.sh

# Or with custom region
AWS_REGION=us-west-2 ./scripts/deploy.sh
```

### Requirements

- **Node.js** 14+ and npm/yarn
- **AWS CLI** configured with credentials
- **AWS Account** with permissions to create:
  - S3 buckets
  - CloudFront distributions
  - CloudFormation stacks
  - IAM roles

### Environment Variables

- `AWS_REGION` - AWS region for deployment (default: `us-east-1`)
- `AWS_PROFILE` - AWS credentials profile (optional)

### Deployment Configuration

- **Deployment ID**: `React-Landing-Page-Template-1772873600`
- **Stack Name**: `React-Landing-Page-Template-1772873600-Stack`
- **Default Region**: `us-east-1`

### Cache Control

The script applies optimized cache headers:

- **Static assets** (JS, CSS, images): `max-age=31536000` (1 year, immutable)
- **HTML files**: `max-age=0, must-revalidate` (always check for updates)
- **Manifests**: `max-age=0, must-revalidate` (always check for updates)

### Outputs

After successful deployment, the script creates:

1. **deployment-info.txt** - Deployment details and instructions
2. **cdk-outputs.json** - CloudFormation stack outputs

### Example Output

```
╔══════════════════════════════════════════════════════════════════════╗
║          React Landing Page Template - Deployment Script            ║
╚══════════════════════════════════════════════════════════════════════╝

Deployment ID: React-Landing-Page-Template-1772873600
Stack Name:    React-Landing-Page-Template-1772873600-Stack
Region:        us-east-1

═══════════════════════════════════════════════════════════════════════
 Step 1: Checking Prerequisites
═══════════════════════════════════════════════════════════════════════

✓ Node.js: v18.x.x
✓ npm: 9.x.x
✓ AWS CLI: aws-cli/2.x.x
✓ AWS Account: 123456789012

...

✅ Deployment Complete!

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  🌐 Application URL
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  https://d1234567890abc.cloudfront.net
```

### Troubleshooting

#### Error: AWS credentials not configured

```bash
aws configure
# Enter your AWS Access Key ID, Secret Access Key, and region
```

#### Error: CDK bootstrap required

The script automatically handles CDK bootstrap. If it fails:

```bash
cd infra
npx cdk bootstrap aws://ACCOUNT-ID/REGION
```

#### Error: Build failed

Check for:
- Missing dependencies: `yarn install` or `npm install`
- Node version compatibility
- Build errors in React code

#### Error: Stack deployment failed

- Check AWS permissions
- View CloudFormation console for detailed error
- Check AWS service quotas (CloudFront distributions, S3 buckets)

### Updating the Application

To deploy updates:

```bash
# 1. Make code changes
# 2. Run deployment script
./scripts/deploy.sh

# The script will:
# - Rebuild the application
# - Deploy infrastructure changes (if any)
# - Upload new files to S3
# - Invalidate CloudFront cache
```

### Cleaning Up

To delete all AWS resources:

```bash
cd infra
npx cdk destroy
```

This will:
- Delete CloudFront distribution
- Empty and delete S3 bucket
- Remove all stack resources

### Cost Estimation

Typical monthly costs for low-traffic sites:
- **S3 Storage**: < $0.10
- **CloudFront**: Free tier covers most small sites (50 GB/month)
- **Total**: < $1/month

### Security

The deployment script:
- ✅ Does not expose AWS credentials
- ✅ Uses secure S3 + CloudFront architecture
- ✅ Enforces HTTPS
- ✅ Blocks public S3 access
- ✅ Uses Origin Access Identity (OAI)

### Support

For issues or questions:
- Check `infra/STACK_SUMMARY.md` for detailed architecture docs
- Review CloudFormation events in AWS Console
- Check CloudWatch logs for Lambda errors

---

**Generated for deployment**: React-Landing-Page-Template-1772873600
