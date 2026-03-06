# Deployment Scripts

This directory contains automated deployment scripts for the React Landing Page Template.

## 📁 Contents

- **`deploy.sh`** - Main deployment script that builds and deploys to AWS

## 🚀 Quick Start

### Prerequisites

Before running the deployment script, ensure you have:

1. **Node.js** (v14 or later)
2. **npm** or **yarn**
3. **AWS CLI** configured with valid credentials
4. **AWS CDK** (will be installed automatically via npx)

### AWS Credentials Setup

Make sure your AWS credentials are configured:

```bash
aws configure
```

Or set environment variables:

```bash
export AWS_ACCESS_KEY_ID=your_access_key
export AWS_SECRET_ACCESS_KEY=your_secret_key
export AWS_DEFAULT_REGION=us-east-1
```

Verify credentials:

```bash
aws sts get-caller-identity
```

### Running the Deployment

Simply execute the deploy script:

```bash
./scripts/deploy.sh
```

Or from the project root:

```bash
bash scripts/deploy.sh
```

## 📋 What the Script Does

The `deploy.sh` script performs the following steps:

### Step 1: Check Prerequisites ✅
- Verifies Node.js is installed
- Checks for npm/yarn
- Validates AWS CLI installation
- Confirms AWS credentials are configured
- Displays AWS account and region information

### Step 2: Install Dependencies 📦
- Installs frontend dependencies (React app)
- Installs CDK infrastructure dependencies
- Skips if dependencies already installed

### Step 3: Build React Application 🔨
- Runs `yarn build` or `npm run build`
- Creates optimized production build in `build/` directory
- Verifies build completed successfully
- Shows build size

### Step 4: Bootstrap CDK 🚀
- Checks if CDK is already bootstrapped in the region
- Runs `cdk bootstrap` if needed (first-time only)
- Creates CDKToolkit stack in CloudFormation

### Step 5: Deploy to AWS ☁️
- Synthesizes CloudFormation template
- Deploys the stack to AWS
- Creates/updates S3 bucket
- Creates/updates CloudFront distribution
- Uploads build files to S3
- Invalidates CloudFront cache

### Final Output 🎉
- Displays CloudFront distribution URL
- Shows distribution ID and S3 bucket name
- Confirms deployment success

## 🔧 Deployment ID

All resources are created with the deployment ID: **`React-Landing-Page-Template-1772811642`**

This ensures unique resource naming and prevents conflicts with other deployments.

### Resource Names

| Resource | Name Pattern | Example |
|----------|-------------|---------|
| Stack | `FrontendStack-{deploymentId}` | `FrontendStack-React-Landing-Page-Template-1772811642` |
| S3 Bucket | `frontend-{deploymentId-lowercase}` | `frontend-react-landing-page-template-1772811642` |
| CloudFront Function | `url-rewrite-{deploymentId}` | `url-rewrite-React-Landing-Page-Template-1772811642` |

## ⏱️ Deployment Time

- **First deployment**: ~20-25 minutes (includes CloudFront distribution creation)
- **Subsequent deployments**: ~5-10 minutes (updates only)
- **CloudFront propagation**: Additional 15-20 minutes for global edge locations

## 📊 Expected Output

```
==========================================
Deployment Script
Project: React-Landing-Page-Template
Deployment ID: React-Landing-Page-Template-1772811642
==========================================

📂 Project root: /path/to/React-Landing-Page-Template

🔍 Step 1/5: Checking prerequisites...
----------------------------------------
✅ Node.js: v18.17.0
✅ Yarn: 1.22.19
✅ AWS CLI: aws-cli/2.13.0
✅ CDK: Available
✅ AWS Account: 891377019637
✅ AWS Region: eu-west-1

📦 Step 2/5: Installing dependencies...
----------------------------------------
Frontend dependencies already installed
CDK dependencies already installed

🔨 Step 3/5: Building React application...
----------------------------------------
Running: yarn build
✅ Build completed successfully
📊 Build size: 1.2M

🚀 Step 4/5: Bootstrapping CDK...
----------------------------------------
✅ CDK already bootstrapped in eu-west-1

☁️  Step 5/5: Deploying to AWS...
----------------------------------------
Stack name: FrontendStack-React-Landing-Page-Template-1772811642

Running: npx cdk deploy --require-approval never

[CDK deployment output...]

==========================================
✅ Deployment completed successfully!
==========================================

📋 Stack Outputs:
----------------------------------------
🌐 CloudFront URL: https://d123abc456def.cloudfront.net
🆔 Distribution ID: E1ABC2DEF3GHI4
🪣 S3 Bucket: frontend-react-landing-page-template-1772811642

🎉 Your application is now live!

Visit your application at:
  https://d123abc456def.cloudfront.net

ℹ️  Note: CloudFront distribution may take 15-20 minutes to fully deploy.
ℹ️  You can check the status in the AWS Console.
```

## 🛠️ Troubleshooting

### Error: AWS credentials are not configured

**Solution**: Configure AWS CLI with valid credentials:

```bash
aws configure
```

### Error: CDK bootstrap required

**Solution**: The script will automatically bootstrap CDK. If manual bootstrap is needed:

```bash
cd infra
npx cdk bootstrap aws://ACCOUNT-ID/REGION
```

### Error: Build directory not found

**Solution**: Ensure the React app builds successfully:

```bash
yarn build
# or
npm run build
```

Check for build errors in the output.

### Error: Stack already exists

**Solution**: This usually means a deployment is in progress or failed. Check CloudFormation console:

```bash
aws cloudformation describe-stacks --stack-name FrontendStack-React-Landing-Page-Template-1772811642
```

To delete and redeploy:

```bash
cd infra
npx cdk destroy
./scripts/deploy.sh
```

### CloudFront distribution taking too long

**Expected behavior**: CloudFront distributions can take 15-20 minutes to deploy globally. The application will be accessible via the CloudFront URL once the status changes from "In Progress" to "Deployed".

Check status:

```bash
aws cloudfront get-distribution --id E1ABC2DEF3GHI4
```

## 🔄 Redeployment

To redeploy after making changes:

1. **Update code** - Make your changes to the React app
2. **Run deploy script** - Execute `./scripts/deploy.sh`
3. **Wait for deployment** - Script will rebuild and redeploy automatically
4. **Access updated site** - Same CloudFront URL (cache invalidated automatically)

## 🗑️ Cleanup

To delete all AWS resources:

```bash
cd infra
npx cdk destroy
```

This will:
- Delete the CloudFront distribution
- Empty and delete the S3 bucket
- Remove all associated resources
- Delete the CloudFormation stack

**Note**: This action is irreversible!

## 📚 Additional Resources

- [AWS CDK Documentation](https://docs.aws.amazon.com/cdk/)
- [CloudFront Documentation](https://docs.aws.amazon.com/cloudfront/)
- [S3 Documentation](https://docs.aws.amazon.com/s3/)

## 🆘 Support

If you encounter issues:

1. Check the troubleshooting section above
2. Review CloudFormation events in AWS Console
3. Check CDK output for error messages
4. Verify AWS credentials and permissions

## 📝 Notes

- The script uses `set -e` to exit on any error
- All resources are tagged with the deployment ID
- CloudFront cache is automatically invalidated on deployment
- S3 bucket is configured with auto-delete for easy cleanup
