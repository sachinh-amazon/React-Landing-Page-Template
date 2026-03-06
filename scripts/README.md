# Deployment Scripts

This directory contains scripts to automate the deployment of the React Landing Page Template to AWS.

## 📁 Files

### `deploy.sh`
Complete deployment automation script that handles the entire deployment pipeline.

**Features:**
- ✅ Prerequisites checking (AWS CLI, CDK, Node.js, credentials)
- ✅ Dependency installation (frontend + CDK)
- ✅ Frontend build compilation
- ✅ CDK TypeScript compilation
- ✅ CDK bootstrapping (first-time setup)
- ✅ CloudFormation stack deployment
- ✅ S3 upload with optimized caching headers
- ✅ CloudFront cache invalidation
- ✅ Deployment summary with URLs

## 🚀 Usage

### Full Deployment

Deploy the complete application with one command:

```bash
./scripts/deploy.sh
```

This will:
1. Check prerequisites (AWS CLI, Node.js, CDK, credentials)
2. Install all dependencies
3. Build the React application
4. Compile CDK TypeScript
5. Bootstrap CDK (if needed)
6. Deploy infrastructure (S3 + CloudFront)
7. Upload build artifacts to S3
8. Invalidate CloudFront cache
9. Display deployment summary with application URL

### Prerequisites

Before running the deployment script, ensure you have:

1. **AWS CLI** installed and configured
   ```bash
   aws --version
   aws configure
   ```

2. **Node.js** and **npm** installed
   ```bash
   node --version
   npm --version
   ```

3. **AWS CDK** installed globally
   ```bash
   npm install -g aws-cdk
   cdk --version
   ```

4. **AWS Credentials** configured with appropriate permissions:
   - S3 (create buckets, upload objects)
   - CloudFront (create distributions, invalidate cache)
   - CloudFormation (create/update stacks)
   - IAM (create roles for Lambda)
   - Lambda (create functions for custom resources)

### Environment Variables

The script uses these configuration values:

- **DEPLOYMENT_ID**: `React-Landing-Page-Template-1772800311`
  - Unique identifier for this deployment
  - Used in all resource names
  - Prevents conflicts with other deployments

- **STACK_NAME**: `ReactLandingPageTemplate-{DEPLOYMENT_ID}`
  - CloudFormation stack name
  - Automatically derived from deployment ID

- **BUILD_OUTPUT_DIR**: `../build`
  - Relative path to the React build output
  - Used by CDK for file uploads

## 📋 Deployment Steps (Detailed)

### 1. Prerequisites Check
```bash
# Verifies:
- AWS CLI installed and credentials configured
- Node.js and npm installed
- AWS CDK CLI installed
- AWS account access
```

### 2. Dependency Installation
```bash
# Frontend dependencies
npm install

# CDK infrastructure dependencies
cd infra && npm install
```

### 3. Frontend Build
```bash
npm run build
# Creates optimized production build in ./build/
```

### 4. CDK Compilation
```bash
cd infra && npm run build
# Compiles TypeScript to JavaScript
```

### 5. CDK Bootstrap (First Time Only)
```bash
cdk bootstrap
# Sets up CDK toolkit in your AWS account
# Only needed once per account/region
```

### 6. Infrastructure Deployment
```bash
cd infra && cdk deploy --require-approval never
# Deploys:
# - S3 bucket for static hosting
# - CloudFront distribution with HTTPS
# - CloudFront function for SPA routing
# - Origin Access Identity
# - IAM roles and policies
```

### 7. Upload to S3
```bash
aws s3 sync build/ s3://{bucket}/ --delete
# Uploads with optimized cache headers:
# - Static assets: 1 year cache
# - HTML files: No cache (always fresh)
# - Service worker: 5 minute cache
```

### 8. CloudFront Invalidation
```bash
aws cloudfront create-invalidation --distribution-id {id} --paths "/*"
aws cloudfront wait invalidation-completed
# Clears CloudFront cache to serve new content
```

### 9. Deployment Summary
Displays:
- 🌐 CloudFront URL (application URL)
- 📦 S3 bucket name
- 🔑 CloudFront distribution ID
- 🏷️ Deployment ID
- 📊 Stack name
- ⏱️ Total deployment time

## 🔧 Manual Deployment Steps

If you prefer to run steps manually:

### 1. Install Dependencies
```bash
npm install
cd infra && npm install && cd ..
```

### 2. Build Frontend
```bash
npm run build
```

### 3. Deploy Infrastructure
```bash
cd infra
cdk bootstrap  # First time only
cdk deploy --require-approval never --outputs-file cdk-outputs.json
```

### 4. Upload to S3
```bash
# Get bucket name from outputs
BUCKET_NAME=$(cat infra/cdk-outputs.json | jq -r '.["ReactLandingPageTemplate-React-Landing-Page-Template-1772800311"].BucketName')

# Upload files
aws s3 sync build/ "s3://$BUCKET_NAME/" --delete
```

### 5. Invalidate CloudFront
```bash
# Get distribution ID from outputs
DIST_ID=$(cat infra/cdk-outputs.json | jq -r '.["ReactLandingPageTemplate-React-Landing-Page-Template-1772800311"].DistributionId')

# Create invalidation
aws cloudfront create-invalidation --distribution-id "$DIST_ID" --paths "/*"
```

## 🎯 Cache Strategy

The deployment script uses optimized cache headers:

### Static Assets (CSS, JS, Images)
```
Cache-Control: public, max-age=31536000, immutable
```
- 1 year cache
- Immutable (never changes)
- Safe because files are content-hashed

### HTML Files
```
Cache-Control: public, max-age=0, must-revalidate
```
- No cache
- Always fetch fresh
- Ensures users get latest version

### Service Worker & Manifest
```
Cache-Control: public, max-age=300
```
- 5 minute cache
- Balance between freshness and performance

## 🛡️ Security Features

The deployment creates:
- ✅ Private S3 bucket (public access blocked)
- ✅ S3 encryption at rest (AES256)
- ✅ HTTPS-only access (HTTP redirects to HTTPS)
- ✅ Origin Access Identity (prevents direct S3 access)
- ✅ CloudFront for DDoS protection

## 📊 Deployment Outputs

After deployment, you'll receive:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  🌐 Application URL:
     https://d1234567890abc.cloudfront.net

  📦 S3 Bucket:
     react-landing-page-template-react-landing-page-template-1772800

  🔑 CloudFront Distribution ID:
     E1234567890ABC

  🏷️  Deployment ID:
     React-Landing-Page-Template-1772800311

  📊 Stack Name:
     ReactLandingPageTemplate-React-Landing-Page-Template-1772800311
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

## 🔄 Redeployment

To update an existing deployment:

```bash
./scripts/deploy.sh
```

The script will:
- Update the CloudFormation stack (if infrastructure changed)
- Upload new build artifacts to S3
- Invalidate CloudFront cache
- Keep the same URLs (no downtime)

## 🗑️ Cleanup

To delete all resources:

```bash
cd infra
cdk destroy
```

This will:
- Delete CloudFront distribution
- Empty and delete S3 bucket
- Remove all IAM roles
- Delete CloudFormation stack

**Note**: The S3 bucket is configured with auto-delete, so all objects will be removed automatically.

## ⚠️ Important Notes

1. **CloudFront Propagation**: After deployment, CloudFront may take 5-15 minutes to propagate globally.

2. **CDK Bootstrap**: Only needed once per AWS account/region combination.

3. **Deployment ID**: Hardcoded in the script to ensure consistent resource naming across deployments.

4. **Region**: Defaults to `us-east-1` for CloudFront compatibility. Can be changed in `infra/bin/infra.ts`.

5. **Costs**: 
   - S3: Storage + requests
   - CloudFront: Data transfer + requests
   - Lambda: Custom resource executions (minimal)
   - Most costs come from CloudFront data transfer

6. **Permissions Required**:
   ```json
   {
     "Version": "2012-10-17",
     "Statement": [
       {
         "Effect": "Allow",
         "Action": [
           "s3:*",
           "cloudfront:*",
           "cloudformation:*",
           "iam:*",
           "lambda:*",
           "ssm:GetParameter"
         ],
         "Resource": "*"
       }
     ]
   }
   ```

## 📞 Troubleshooting

### Issue: "AWS credentials not configured"
**Solution**: Run `aws configure` and enter your credentials

### Issue: "CDK not installed"
**Solution**: Run `npm install -g aws-cdk`

### Issue: "Bootstrap stack not found"
**Solution**: The script will automatically bootstrap CDK on first run

### Issue: "Build directory not found"
**Solution**: Ensure `npm run build` completes successfully

### Issue: "Stack already exists"
**Solution**: This is normal. The script will update the existing stack.

### Issue: "CloudFront invalidation takes too long"
**Solution**: Normal behavior. Can take 5-15 minutes.

### Issue: "Permission denied"
**Solution**: Make script executable: `chmod +x scripts/deploy.sh`

## 🔗 Related Files

- `infra/lib/frontend-stack.ts` - CDK infrastructure definition
- `infra/bin/infra.ts` - CDK app entry point
- `infra/cdk-outputs.json` - Deployment outputs (created after deploy)
- `package.json` - Frontend dependencies and build scripts
- `infra/package.json` - CDK dependencies

## 📚 Additional Resources

- [AWS CDK Documentation](https://docs.aws.amazon.com/cdk/)
- [CloudFront Documentation](https://docs.aws.amazon.com/cloudfront/)
- [S3 Documentation](https://docs.aws.amazon.com/s3/)
- [React Documentation](https://react.dev/)

## ✨ Features Summary

| Feature | Included |
|---------|----------|
| Automated deployment | ✅ |
| Prerequisites checking | ✅ |
| Dependency installation | ✅ |
| Frontend build | ✅ |
| CDK compilation | ✅ |
| CDK bootstrap | ✅ |
| Infrastructure deployment | ✅ |
| S3 upload | ✅ |
| Cache optimization | ✅ |
| CloudFront invalidation | ✅ |
| Deployment summary | ✅ |
| Error handling | ✅ |
| Progress indicators | ✅ |
| Colored output | ✅ |
| Timing information | ✅ |

