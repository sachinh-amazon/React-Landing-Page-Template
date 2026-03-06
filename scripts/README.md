# Deployment Scripts

This directory contains scripts for deploying the React Landing Page Template to AWS.

## deploy.sh

Complete deployment script that automates the entire deployment process.

### Prerequisites

- Node.js and npm
- AWS CLI configured with credentials
- AWS CDK CLI installed (`npm install -g aws-cdk`)

### Usage

```bash
# Run from project root or scripts directory
./scripts/deploy.sh
```

### What It Does

The deployment script performs the following steps:

1. **Check Prerequisites**
   - Verifies Node.js, npm, AWS CLI, and CDK are installed
   - Validates AWS credentials are configured

2. **Install Frontend Dependencies**
   - Runs `npm install` in project root (if needed)

3. **Build Frontend**
   - Cleans previous build
   - Runs `npm run build` to create production build
   - Verifies build output in `build/` directory

4. **Install Infrastructure Dependencies**
   - Runs `npm install` in `infra/` directory (if needed)

5. **Bootstrap CDK**
   - Checks if CDK is already bootstrapped
   - Auto-bootstraps if needed

6. **Deploy Infrastructure**
   - Compiles TypeScript CDK code
   - Synthesizes CloudFormation template
   - Deploys stack to AWS
   - Saves outputs to `cdk-outputs.json`

7. **Display Outputs**
   - Shows deployment outputs
   - Displays CloudFront URL for accessing the website

### Output

After successful deployment, you'll see:
- S3 bucket name
- CloudFront distribution ID
- CloudFront distribution domain name
- Website URL (https://xxxxx.cloudfront.net)

### Configuration

The script uses:
- **Deployment ID**: `React-Landing-Page-Template-1772807429`
- **Stack Name**: `ReactLandingPageTemplate1772807429Stack`
- **Build Directory**: `../build`
- **AWS Region**: From AWS CLI config (default: us-east-1)

### Error Handling

The script exits on any error (`set -e`) and provides colored logging:
- 🔵 **INFO**: Informational messages
- 🟢 **SUCCESS**: Successful operations
- 🟡 **WARNING**: Warnings (non-fatal)
- 🔴 **ERROR**: Errors (fatal)

### Example Output

```
[INFO] ==========================================
[INFO] React Landing Page Template - Deployment
[INFO] Deployment ID: React-Landing-Page-Template-1772807429
[INFO] ==========================================

[INFO] Checking prerequisites...
[SUCCESS] All prerequisites satisfied
[INFO] Building React application...
[SUCCESS] Frontend build completed
[INFO] Deploying infrastructure with AWS CDK...
[SUCCESS] Infrastructure deployment completed

[SUCCESS] 🚀 Deployment complete!
[SUCCESS] Website URL: https://d1234567890abc.cloudfront.net
```

### Troubleshooting

**AWS credentials not configured:**
```bash
aws configure
```

**CDK not installed:**
```bash
npm install -g aws-cdk
```

**Build fails:**
- Check that all dependencies are installed: `npm install`
- Verify Node.js version is compatible

**Deployment fails:**
- Check AWS credentials have sufficient permissions
- Verify CDK is bootstrapped in your account/region
- Check CloudFormation console for stack events
