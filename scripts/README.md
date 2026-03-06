# Deployment Scripts

This directory contains automation scripts for deploying the React Landing Page Template to AWS.

---

## 📜 deploy.sh

**Purpose**: Automated deployment script that builds the React app and deploys it to AWS using CDK.

**Features**:
- ✅ Prerequisites checking (Node.js, npm, AWS CLI, CDK)
- ✅ Dependency installation (project + infrastructure)
- ✅ React application build
- ✅ AWS CDK bootstrapping
- ✅ Infrastructure deployment (S3 + CloudFront)
- ✅ Stack output display (CloudFront URL)
- ✅ Colored console output
- ✅ Error handling and cleanup
- ✅ Flexible command-line options

---

## Usage

### Basic Deployment

```bash
./scripts/deploy.sh
```

This will:
1. Check prerequisites (Node.js, npm, AWS CLI, CDK, AWS credentials)
2. Install dependencies (project + infrastructure)
3. Build React application (`npm run build`)
4. Bootstrap AWS CDK (if needed)
5. Deploy infrastructure to AWS
6. Display CloudFront URL

---

## Command-Line Options

### `--skip-build`

Skip the React build step and use existing `build/` directory.

```bash
./scripts/deploy.sh --skip-build
```

**Use case**: When you've already built the app and only want to redeploy infrastructure.

### `--skip-bootstrap`

Skip the CDK bootstrap step.

```bash
./scripts/deploy.sh --skip-bootstrap
```

**Use case**: After first deployment (bootstrap only needs to run once per account/region).

### `--outputs FILE`

Save stack outputs to a JSON file.

```bash
./scripts/deploy.sh --outputs outputs.json
```

**Output format**:
```json
{
  "FrontendStack-React-Landing-Page-Template-1772809508": {
    "DistributionURL": "https://d1234abcd.cloudfront.net",
    "DistributionId": "E1234ABCD5678",
    "BucketName": "react-landing-page-template-1772809508-website",
    "DeploymentId": "React-Landing-Page-Template-1772809508"
  }
}
```

### `--yes`

Auto-approve CDK deployment (no confirmation prompt).

```bash
./scripts/deploy.sh --yes
```

**Use case**: CI/CD pipelines, automated deployments.

### `-h, --help`

Show help message.

```bash
./scripts/deploy.sh --help
```

---

## Environment Variables

### `DEPLOYMENT_ID`

Unique identifier for this deployment (used in resource names).

**Default**: `React-Landing-Page-Template-1772809508`

```bash
export DEPLOYMENT_ID=my-custom-deployment-123
./scripts/deploy.sh
```

### `BUILD_OUTPUT_DIR`

Directory containing built React application.

**Default**: `build`

```bash
export BUILD_OUTPUT_DIR=dist
./scripts/deploy.sh
```

### `AWS_REGION`

AWS region for deployment.

**Default**: From AWS CLI configuration

```bash
export AWS_REGION=us-west-2
./scripts/deploy.sh
```

### `AWS_PROFILE`

AWS CLI profile to use for authentication.

**Default**: Default profile

```bash
export AWS_PROFILE=production
./scripts/deploy.sh
```

Or inline:

```bash
AWS_PROFILE=production ./scripts/deploy.sh
```

---

## Examples

### Full Deployment (First Time)

```bash
./scripts/deploy.sh
```

### Quick Redeploy (Skip Build and Bootstrap)

```bash
./scripts/deploy.sh --skip-build --skip-bootstrap --yes
```

### Deploy to Different Region

```bash
AWS_REGION=eu-west-1 ./scripts/deploy.sh
```

### Deploy with Custom Deployment ID

```bash
DEPLOYMENT_ID=staging-v2 ./scripts/deploy.sh
```

### Production Deployment with Outputs

```bash
AWS_PROFILE=production ./scripts/deploy.sh --yes --outputs production-outputs.json
```

### CI/CD Pipeline Example

```bash
# In your CI/CD pipeline
export AWS_ACCESS_KEY_ID="${AWS_KEY}"
export AWS_SECRET_ACCESS_KEY="${AWS_SECRET}"
export AWS_REGION="us-east-1"
export DEPLOYMENT_ID="production-${CI_COMMIT_SHA:0:8}"

./scripts/deploy.sh --yes --outputs deployment-outputs.json
```

---

## Script Output

### Example Console Output

```
╔═══════════════════════════════════════════════════════════════╗
║                  Frontend Deployment Script                    ║
║                      AWS CDK + S3 + CloudFront                ║
╚═══════════════════════════════════════════════════════════════╝

[INFO] Starting deployment process...
[INFO] Deployment ID: React-Landing-Page-Template-1772809508

========================================
Checking Prerequisites
========================================

[INFO] Node.js version: v18.17.0
[INFO] npm version: 9.6.7
[INFO] AWS CLI version: aws-cli/2.13.0
[INFO] AWS Account: 891377019637
[INFO] AWS Region: eu-west-1
[SUCCESS] All prerequisites satisfied

========================================
Installing Dependencies
========================================

[INFO] Installing project dependencies...
[SUCCESS] Project dependencies installed
[INFO] Installing infrastructure dependencies...
[SUCCESS] Infrastructure dependencies installed

========================================
Building React Application
========================================

[INFO] Running: npm run build
[SUCCESS] Build completed successfully
[INFO] Build size: 2.3M
[INFO] Files: 42

========================================
Bootstrapping AWS CDK
========================================

[INFO] Bootstrapping CDK in eu-west-1 for account 891377019637
[WARNING] This is safe to run multiple times (idempotent)
[SUCCESS] CDK bootstrap completed

========================================
Deploying Infrastructure with AWS CDK
========================================

[INFO] Deployment ID: React-Landing-Page-Template-1772809508
[INFO] Build output directory: build
[INFO] Stack name: FrontendStack-React-Landing-Page-Template-1772809508
[INFO] Compiling CDK TypeScript...
[INFO] Synthesizing CloudFormation template...
[INFO] Deploying stack to AWS...
[SUCCESS] Infrastructure deployed successfully

========================================
Deployment Outputs
========================================

[INFO] Fetching outputs from stack: FrontendStack-React-Landing-Page-Template-1772809508

╔════════════════════════════════════════════════════════════════╗
║                    DEPLOYMENT SUCCESSFUL                       ║
╚════════════════════════════════════════════════════════════════╝

Your application is now live at:
https://d1234abcd.cloudfront.net

[SUCCESS] Deployment completed successfully!
```

---

## Prerequisites

Before running the deployment script, ensure you have:

### Required Tools

- **Node.js** (v14 or higher)
  ```bash
  node --version
  ```

- **npm** (v6 or higher)
  ```bash
  npm --version
  ```

- **AWS CLI** (v2 recommended)
  ```bash
  aws --version
  ```

- **AWS CDK** (optional, script uses `npx`)
  ```bash
  npm install -g aws-cdk
  ```

### AWS Configuration

1. **Configure AWS credentials**:
   ```bash
   aws configure
   ```

2. **Verify credentials**:
   ```bash
   aws sts get-caller-identity
   ```

3. **Set region** (optional):
   ```bash
   aws configure set region us-east-1
   ```

---

## Deployment Steps (What the Script Does)

### 1. Prerequisites Check

- Verifies Node.js, npm, AWS CLI are installed
- Checks AWS credentials are configured
- Displays AWS account and region

### 2. Dependency Installation

- Installs project dependencies: `npm install` (root)
- Installs infrastructure dependencies: `npm install` (infra/)

### 3. Build Application

- Runs `npm run build` in project root
- Creates `build/` directory with production build
- Displays build size and file count

### 4. CDK Bootstrap

- Initializes CDK in your AWS account/region
- Creates S3 bucket for CDK assets
- Creates IAM roles for deployments
- **Note**: Only needs to run once per account/region

### 5. Deploy Infrastructure

- Compiles CDK TypeScript code
- Synthesizes CloudFormation template
- Deploys stack to AWS:
  - S3 bucket (encrypted, private)
  - CloudFront distribution (HTTPS, compression)
  - CloudFront function (URL rewrite for SPA)
  - Origin Access Control (secure S3 access)
- Uploads built React app to S3
- Invalidates CloudFront cache

### 6. Show Outputs

- Fetches stack outputs from CloudFormation
- Displays CloudFront distribution URL
- Saves outputs to file (if `--outputs` specified)

---

## Troubleshooting

### Error: AWS credentials not configured

**Solution**: Configure AWS CLI
```bash
aws configure
```

### Error: Build directory not found (with --skip-build)

**Solution**: Run build first
```bash
npm run build
./scripts/deploy.sh --skip-build
```

### Error: CDK bootstrap required

**Solution**: Remove `--skip-bootstrap` flag or run bootstrap manually
```bash
cd infra
npx cdk bootstrap
```

### Error: Stack already exists

**Solution**: Use a different `DEPLOYMENT_ID`
```bash
DEPLOYMENT_ID=my-app-v2 ./scripts/deploy.sh
```

### Error: Permission denied

**Solution**: Make script executable
```bash
chmod +x scripts/deploy.sh
```

### Warning: CDK CLI not found globally

**Not an error**: Script uses `npx cdk` automatically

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
      
      - uses: actions/setup-node@v3
        with:
          node-version: '18'
      
      - name: Configure AWS Credentials
        uses: aws-actions/configure-aws-credentials@v2
        with:
          aws-access-key-id: ${{ secrets.AWS_ACCESS_KEY_ID }}
          aws-secret-access-key: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
          aws-region: us-east-1
      
      - name: Deploy to AWS
        run: ./scripts/deploy.sh --yes --outputs outputs.json
      
      - name: Upload outputs
        uses: actions/upload-artifact@v3
        with:
          name: deployment-outputs
          path: outputs.json
```

### GitLab CI Example

```yaml
deploy:
  stage: deploy
  image: node:18
  before_script:
    - apt-get update && apt-get install -y awscli
    - aws --version
  script:
    - chmod +x scripts/deploy.sh
    - ./scripts/deploy.sh --yes --outputs outputs.json
  artifacts:
    paths:
      - outputs.json
  only:
    - main
```

---

## Stack Resources Created

The deployment script creates the following AWS resources:

| Resource | Type | Name/ID |
|----------|------|---------|
| S3 Bucket | `AWS::S3::Bucket` | `{deployment-id-lowercase}-website` |
| CloudFront Distribution | `AWS::CloudFront::Distribution` | Auto-generated |
| CloudFront Function | `AWS::CloudFront::Function` | `{deployment-id}-url-rewrite` |
| Origin Access Control | `AWS::CloudFront::OriginAccessControl` | Auto-generated |
| Bucket Policy | `AWS::S3::BucketPolicy` | Auto-generated |
| Lambda Functions | `AWS::Lambda::Function` | Deployment helpers (2) |

---

## Cost Estimation

Approximate monthly costs (us-east-1, low traffic):

| Service | Cost |
|---------|------|
| S3 Storage (1GB) | $0.023 |
| S3 Requests (10K) | $0.004 |
| CloudFront (1GB, 10K requests) | $0.085 |
| CloudFront Function (1M invocations) | $0.10 |
| **Total** | **~$0.21/month** |

**Note**: Costs increase with traffic. Use AWS Cost Explorer for actual costs.

---

## Cleanup / Destroy

To delete all AWS resources:

```bash
cd infra
npx cdk destroy
```

Or:

```bash
aws cloudformation delete-stack --stack-name FrontendStack-React-Landing-Page-Template-1772809508
```

**Warning**: This will:
- Delete the S3 bucket and all files
- Delete the CloudFront distribution
- Delete all associated resources
- Cannot be undone

---

## Script Maintenance

### Location
`scripts/deploy.sh`

### Permissions
```bash
chmod +x scripts/deploy.sh
```

### Testing
```bash
# Test help output
./scripts/deploy.sh --help

# Dry run (check prerequisites only)
# Add this to script if needed
```

### Version
**Version**: 1.0.0  
**Created**: 2026-03-06  
**Deployment ID**: React-Landing-Page-Template-1772809508

---

## Additional Resources

- [AWS CDK Documentation](https://docs.aws.amazon.com/cdk/)
- [CloudFront Documentation](https://docs.aws.amazon.com/cloudfront/)
- [S3 Static Website Hosting](https://docs.aws.amazon.com/s3/static-website-hosting/)
- [AWS CLI Configuration](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-files.html)

---

**Last Updated**: 2026-03-06  
**Maintainer**: Deployment Agent  
**Status**: ✅ Production Ready
