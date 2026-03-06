# Deployment Scripts

This directory contains automation scripts for deploying the React Landing Page Template to AWS.

## deploy.sh

The main deployment script that handles the complete deployment workflow.

### What it does

1. **Checks prerequisites** - Verifies Node.js, npm, and AWS CLI are installed
2. **Installs frontend dependencies** - Runs `npm install` in the root directory
3. **Builds the frontend** - Runs `npm run build` to create production assets
4. **Installs CDK dependencies** - Runs `npm install` in the `infra/` directory
5. **Bootstraps CDK** - Prepares the AWS environment for CDK deployments
6. **Deploys infrastructure** - Creates S3 bucket and CloudFront distribution
7. **Uploads build files** - Syncs the `build/` directory to S3
8. **Invalidates CloudFront cache** - Ensures latest content is served

### Usage

```bash
# Run the deployment script
./scripts/deploy.sh

# Or with explicit AWS credentials
AWS_PROFILE=my-profile ./scripts/deploy.sh

# Or with custom region
AWS_REGION=us-west-2 ./scripts/deploy.sh
```

### Environment Variables

- `AWS_REGION` - AWS region for deployment (default: `us-east-1`)
- `AWS_ACCOUNT` - AWS account ID (default: `891377019637`)
- `AWS_PROFILE` - AWS CLI profile to use
- `AWS_ACCESS_KEY_ID` - AWS access key (alternative to profile)
- `AWS_SECRET_ACCESS_KEY` - AWS secret key (alternative to profile)

### Prerequisites

Before running the script, ensure you have:

- **Node.js** (v14 or later)
- **npm** (v6 or later)
- **AWS CLI** (v2 or later)
- **AWS credentials** configured (via `aws configure` or environment variables)

### Outputs

The script generates a `cdk-outputs.json` file containing:

- **DistributionUrl** - CloudFront URL for accessing the application
- **BucketName** - S3 bucket name where files are stored
- **DistributionId** - CloudFront distribution ID for cache management

### Configuration

The script uses these hardcoded values:

- **Deployment ID**: `React-Landing-Page-Template-1772804835`
- **Stack Name**: `ReactLandingPageTemplate1772804835Stack`
- **Default Region**: `us-east-1`
- **Default Account**: `891377019637`

### Error Handling

The script uses `set -e` to exit immediately if any command fails. Check the output for specific error messages.

### Example Output

```
=================================
React Landing Page Deployment
=================================
Deployment ID: React-Landing-Page-Template-1772804835
Stack Name: ReactLandingPageTemplate1772804835Stack
AWS Region: us-east-1
AWS Account: 891377019637

[1/6] Checking prerequisites...
✓ Node.js version: v18.x.x
✓ npm version: 9.x.x
✓ AWS CLI version: aws-cli/2.x.x

[2/6] Installing frontend dependencies...
✓ Frontend dependencies installed

[3/6] Building frontend application...
✓ Frontend build completed (output: build/)

[4/6] Installing CDK dependencies...
✓ CDK dependencies installed

[5/6] Bootstrapping CDK environment...
✓ CDK environment ready

[6/6] Deploying CDK stack...
✓ CDK stack deployed successfully

==================================
Deployment Outputs
==================================
CloudFront URL: https://dxxxxx.cloudfront.net
S3 Bucket: react-landing-page-react-landing-page-template-1772804835
Distribution ID: EXXXXX

✓ Build files uploaded to S3
✓ CloudFront cache invalidation started

==================================
✓ Deployment completed successfully!
==================================

Your application is available at:
https://dxxxxx.cloudfront.net

Note: CloudFront distribution may take 5-10 minutes to fully propagate.
```

### Troubleshooting

**Script fails at prerequisites check:**
- Install Node.js from https://nodejs.org/
- Install AWS CLI from https://aws.amazon.com/cli/

**CDK bootstrap fails:**
- Verify AWS credentials: `aws sts get-caller-identity`
- Check IAM permissions for CDK operations

**Build fails:**
- Check Node.js version compatibility
- Clear `node_modules` and `build` directories, then retry

**S3 upload fails:**
- Verify the bucket exists (check cdk-outputs.json)
- Check AWS credentials have S3 write permissions

**CloudFront invalidation fails:**
- This is a non-critical step; cache will naturally expire
- Verify AWS credentials have CloudFront permissions
