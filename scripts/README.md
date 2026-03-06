# Deployment Scripts

This directory contains scripts for deploying the React Landing Page Template to AWS.

---

## 📜 Scripts

### `deploy.sh`

**Purpose:** Automates the complete deployment process including building the React app, bootstrapping CDK, and deploying to AWS.

**Features:**
- ✅ Prerequisite checking (Node.js, AWS CLI, CDK, credentials)
- ✅ Automatic dependency installation
- ✅ React application build
- ✅ CDK bootstrap (one-time setup)
- ✅ CloudFormation template synthesis
- ✅ AWS deployment with progress tracking
- ✅ CloudFront URL extraction and display
- ✅ Colored output and error handling
- ✅ Flexible options (skip build, skip bootstrap, custom profile)

---

## 🚀 Quick Start

### First Time Deployment

Run the complete deployment process:

```bash
./scripts/deploy.sh
```

This will:
1. Check prerequisites (Node.js, AWS CLI, CDK)
2. Install dependencies (frontend and CDK)
3. Build the React application (`yarn build`)
4. Bootstrap CDK in your AWS account (one-time)
5. Synthesize CloudFormation template
6. Deploy the stack to AWS
7. Display the CloudFront URL

**Expected time:** 15-20 minutes (mostly CloudFront creation)

---

## 📋 Usage

### Basic Usage

```bash
./scripts/deploy.sh [options]
```

### Options

| Option | Description |
|--------|-------------|
| `--skip-build` | Skip the React build step (use existing `build/` directory) |
| `--skip-bootstrap` | Skip CDK bootstrap (if account already bootstrapped) |
| `--profile NAME` | Use a specific AWS profile from `~/.aws/credentials` |
| `--region REGION` | Deploy to a specific AWS region (default: us-east-1) |
| `--help` | Show help message with examples |

### Examples

**Full deployment (recommended for first time):**
```bash
./scripts/deploy.sh
```

**Deploy with custom AWS profile:**
```bash
./scripts/deploy.sh --profile production
```

**Skip build (if already built):**
```bash
./scripts/deploy.sh --skip-build
```

**Skip bootstrap (if account already bootstrapped):**
```bash
./scripts/deploy.sh --skip-bootstrap
```

**Deploy to different region:**
```bash
./scripts/deploy.sh --region eu-west-1
```

**Combine options:**
```bash
./scripts/deploy.sh --skip-build --skip-bootstrap --profile production
```

---

## 🔧 Prerequisites

Before running the deployment script, ensure you have:

### Required Tools

- ✅ **Node.js** (v14 or higher)
  ```bash
  node --version
  ```

- ✅ **yarn or npm**
  ```bash
  yarn --version
  # or
  npm --version
  ```

- ✅ **AWS CLI** (configured with credentials)
  ```bash
  aws --version
  aws sts get-caller-identity
  ```

- ✅ **AWS CDK CLI**
  ```bash
  npm install -g aws-cdk
  cdk --version
  ```

### AWS Setup

1. **AWS Account**: You need an active AWS account

2. **AWS Credentials**: Configure using one of these methods:
   
   **Option A: Default credentials**
   ```bash
   aws configure
   ```
   
   **Option B: Named profile**
   ```bash
   aws configure --profile production
   ./scripts/deploy.sh --profile production
   ```
   
   **Option C: Environment variables**
   ```bash
   export AWS_ACCESS_KEY_ID=your_key
   export AWS_SECRET_ACCESS_KEY=your_secret
   export AWS_REGION=us-east-1
   ```

3. **IAM Permissions**: Your AWS user/role needs permissions for:
   - S3 (create buckets, upload files)
   - CloudFront (create distributions)
   - CloudFormation (create/update stacks)
   - IAM (create roles for CDK)
   - Lambda (for CDK deployment helper)

---

## 📊 Deployment Process

The script executes these steps in order:

### 1. Check Prerequisites ✓
- Verifies Node.js, yarn/npm, AWS CLI, CDK are installed
- Validates AWS credentials
- Checks AWS account access

### 2. Install Dependencies ✓
- Installs frontend dependencies (`yarn install`)
- Installs CDK dependencies (`npm install` in `infra/`)

### 3. Build React Application ✓
- Cleans previous build
- Runs `yarn build`
- Creates optimized production build in `build/` directory
- Shows build size and contents

### 4. Bootstrap CDK ✓
- One-time setup per AWS account/region
- Creates S3 bucket for CDK assets
- Creates IAM roles for deployments
- Skipped automatically if already bootstrapped

### 5. Synthesize CloudFormation ✓
- Generates CloudFormation template from CDK code
- Validates stack configuration
- Prepares resources for deployment

### 6. Deploy to AWS 🚀
- Creates/updates CloudFormation stack
- Creates S3 bucket for website content
- Creates CloudFront distribution (15-20 min first time)
- Uploads build files to S3
- Invalidates CloudFront cache
- Waits for deployment to complete

### 7. Show Results ✓
- Displays stack outputs
- Shows CloudFront URL
- Shows S3 bucket name
- Shows deployment ID

---

## 🎯 Expected Output

### Successful Deployment

```
================================================================================
Frontend Deployment Script
================================================================================

Deployment ID: React-Landing-Page-Template-1772816546
Stack Name: FrontendStack-React-Landing-Page-Template-1772816546
AWS Region: us-east-1

================================================================================
Checking Prerequisites
================================================================================
✓ Node.js installed: v18.17.0
✓ Yarn installed: 1.22.19
✓ AWS CLI installed: aws-cli/2.13.0
✓ AWS CDK installed: 2.100.0
✓ AWS credentials valid (Account: 123456789012)

================================================================================
Installing Dependencies
================================================================================
✓ Frontend dependencies already installed
✓ CDK dependencies already installed

================================================================================
Building React Application
================================================================================
ℹ Cleaning previous build...
ℹ Running build command: yarn build
✓ Build completed successfully (Size: 2.1M)

================================================================================
Bootstrapping CDK (One-time Setup)
================================================================================
✓ CDK bootstrap completed

================================================================================
Synthesizing CloudFormation Template
================================================================================
✓ CloudFormation template synthesized
ℹ Stack name: FrontendStack-React-Landing-Page-Template-1772816546

================================================================================
Deploying to AWS
================================================================================
ℹ Deploying stack: FrontendStack-React-Landing-Page-Template-1772816546
ℹ Region: us-east-1
⚠ This may take 15-20 minutes for first deployment (CloudFront creation)

[CDK deploy output...]

✓ Deployment completed successfully!

================================================================================
Deployment Outputs
================================================================================
CloudFrontURL: https://d1234567890abc.cloudfront.net
CloudFrontDomainName: d1234567890abc.cloudfront.net
S3BucketName: react-landing-page-template-1772816546-frontend
DeploymentId: React-Landing-Page-Template-1772816546

✓ Your application is deployed!
🌐 URL: https://d1234567890abc.cloudfront.net

================================================================================
Deployment Complete!
================================================================================
✓ All steps completed successfully
```

---

## ⚠️ Troubleshooting

### Build Fails

**Issue:** `yarn build` fails

**Solutions:**
- Run `yarn install` to ensure dependencies are installed
- Check Node.js version (requires v14+)
- Check for compilation errors in React code
- Clear cache: `rm -rf node_modules && yarn install`

### AWS Credentials Error

**Issue:** "Unable to locate credentials"

**Solutions:**
- Run `aws configure` to set up credentials
- Check `~/.aws/credentials` file exists
- Use `--profile` option if using named profiles
- Set environment variables: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`

### CDK Bootstrap Fails

**Issue:** Bootstrap command fails

**Solutions:**
- Ensure you have administrator permissions in AWS account
- Check if account is already bootstrapped: `aws cloudformation list-stacks`
- Try bootstrapping manually: `cd infra && npx cdk bootstrap`

### Deployment Timeout

**Issue:** Deployment takes too long or times out

**Solutions:**
- CloudFront distributions take 15-20 minutes to create (normal)
- Check AWS Console for CloudFormation stack status
- If stuck, delete the stack and retry
- Check CloudWatch Logs for Lambda errors

### Stack Already Exists

**Issue:** "Stack already exists"

**Solutions:**
- Use `--skip-bootstrap` flag if re-deploying
- Update the existing stack (CDK will detect changes)
- Delete the old stack first: `cd infra && npx cdk destroy`

---

## 🔄 Update Deployment

To update an existing deployment with new changes:

```bash
# Build new version
yarn build

# Deploy updates (skips bootstrap)
./scripts/deploy.sh --skip-bootstrap
```

CDK will automatically:
- Detect what changed
- Update only the necessary resources
- Invalidate CloudFront cache
- Deploy the new version

---

## 🗑️ Cleanup

To delete all AWS resources and clean up:

```bash
cd infra
npx cdk destroy
```

This will:
- Delete the CloudFront distribution
- Delete the S3 bucket (and all files)
- Delete all IAM roles and policies
- Remove the CloudFormation stack

**Warning:** This is irreversible and will delete all deployed resources.

---

## 📁 Files

```
scripts/
├── deploy.sh          # Main deployment script (443 lines)
└── README.md         # This file
```

---

## 🔗 Related Documentation

- **CDK Stack Details:** `../infra/STACK_DETAILS.md`
- **Generation Log:** `../infra/GENERATION_LOG.md`
- **Infrastructure README:** `../infra/INFRA_README.md`
- **Main README:** `../README.md`

---

## 💡 Tips

### Speed Up Deployments

1. **Skip build if unchanged:**
   ```bash
   ./scripts/deploy.sh --skip-build
   ```

2. **Skip bootstrap after first time:**
   ```bash
   ./scripts/deploy.sh --skip-bootstrap
   ```

3. **Combine for fastest updates:**
   ```bash
   ./scripts/deploy.sh --skip-build --skip-bootstrap
   ```

### Multiple Environments

Deploy to different environments using profiles:

```bash
# Development
./scripts/deploy.sh --profile dev

# Production
./scripts/deploy.sh --profile production
```

### Monitor Deployment

Watch CloudFormation stack progress:

```bash
aws cloudformation describe-stack-events \
  --stack-name FrontendStack-React-Landing-Page-Template-1772816546 \
  --max-items 10
```

---

## 📝 Script Configuration

The script uses these configurable variables (at the top of `deploy.sh`):

```bash
DEPLOYMENT_ID="React-Landing-Page-Template-1772816546"
STACK_NAME="FrontendStack-${DEPLOYMENT_ID}"
BUILD_DIR="build"
INFRA_DIR="infra"
AWS_REGION="${AWS_REGION:-us-east-1}"
AWS_PROFILE="${AWS_PROFILE:-}"
```

You can modify these if needed, or set environment variables to override them.

---

## 🎨 Output Colors

The script uses colored output for better readability:

- 🔵 **Blue:** Headers and info messages
- 🟢 **Green:** Success messages
- 🟡 **Yellow:** Warnings
- 🔴 **Red:** Errors

---

## 📞 Support

If you encounter issues:

1. Check this README troubleshooting section
2. Review the CDK documentation: `../infra/STACK_DETAILS.md`
3. Check AWS CloudFormation console for stack events
4. Check CloudWatch Logs for Lambda errors
5. Run with `--help` for usage information

---

## ✅ Checklist

Before deploying, ensure:

- [ ] Node.js installed (v14+)
- [ ] yarn or npm installed
- [ ] AWS CLI installed and configured
- [ ] AWS CDK CLI installed
- [ ] AWS credentials configured
- [ ] IAM permissions sufficient
- [ ] AWS account not at resource limits
- [ ] Region supports CloudFront (most do)

---

**Happy Deploying! 🚀**
