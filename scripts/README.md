# Deployment Scripts

This directory contains automated deployment scripts for the React Landing Page application.

---

## 📜 Scripts

### `deploy.sh`

**Purpose:** Complete end-to-end deployment of the React application to AWS using S3 and CloudFront.

**What it does:**
1. ✅ Checks prerequisites (Node.js, AWS CLI, CDK, credentials)
2. ✅ Installs dependencies (React app + CDK)
3. ✅ Builds React application (`npm run build`)
4. ✅ Compiles CDK infrastructure (TypeScript → JavaScript)
5. ✅ Runs CDK unit tests
6. ✅ Bootstraps AWS CDK (first-time setup)
7. ✅ Synthesizes CloudFormation template
8. ✅ Deploys CDK stack (S3 + CloudFront + OAI + Function)
9. ✅ Uploads build files to S3 with optimal cache headers
10. ✅ Invalidates CloudFront cache
11. ✅ Displays deployment summary with website URL

---

## 🚀 Usage

### Basic Deployment

```bash
# Make script executable (if not already)
chmod +x scripts/deploy.sh

# Run deployment
./scripts/deploy.sh
```

### First-Time Deployment

The script automatically handles first-time setup including:
- CDK bootstrap (creates CDKToolkit stack)
- Stack creation with all resources
- Initial file upload

**Estimated time:** 10-15 minutes (CloudFront distribution creation takes 5-10 minutes)

### Subsequent Deployments

For updates after the initial deployment:

```bash
# Full redeployment
./scripts/deploy.sh

# Or manual update (faster for content changes only)
npm run build
aws s3 sync build/ s3://react-landing-page-react-landing-page-template-1772870286/
aws cloudfront create-invalidation --distribution-id <YOUR_DISTRIBUTION_ID> --paths "/*"
```

---

## 📋 Prerequisites

Before running the deployment script, ensure you have:

### Required Tools
- ✅ **Node.js** (v14 or higher) - [Download](https://nodejs.org/)
- ✅ **npm** (comes with Node.js)
- ✅ **AWS CLI** (v2 recommended) - [Install Guide](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
- ✅ **AWS CDK** - Install with: `npm install -g aws-cdk`

### AWS Configuration
- ✅ **AWS Account** with appropriate permissions
- ✅ **AWS Credentials** configured locally
  ```bash
  aws configure
  # Enter: Access Key ID, Secret Access Key, Region, Output format
  ```

### Required IAM Permissions
Your AWS user/role needs permissions for:
- CloudFormation (create/update/delete stacks)
- S3 (create buckets, upload objects)
- CloudFront (create distributions, invalidate cache)
- IAM (create roles for Lambda)
- Lambda (for CDK custom resources)

---

## 🔧 Configuration

The script uses the following configuration (hardcoded in deploy.sh):

```bash
DEPLOYMENT_ID="React-Landing-Page-Template-1772870286"
STACK_NAME="ReactLandingPageStack-${DEPLOYMENT_ID}"
BUCKET_NAME="react-landing-page-${DEPLOYMENT_ID,,}"
INFRA_DIR="infra"
BUILD_DIR="build"
```

**Deployment ID** ensures unique resource naming and avoids conflicts with other deployments.

---

## 📤 Outputs

### During Execution

The script provides colorized output showing:
- ℹ️ **Info messages** (blue) - Current operation
- ✓ **Success messages** (green) - Completed steps
- ⚠️ **Warning messages** (yellow) - Non-critical issues
- ✗ **Error messages** (red) - Failures

### After Completion

1. **Console Output:**
   - CloudFront distribution URL
   - S3 bucket name
   - CloudFront distribution ID
   - Useful commands for updates

2. **Files Created:**
   - `cdk-outputs.json` - Stack outputs in JSON format
   - `DEPLOYMENT_URL.txt` - CloudFront URL (root directory)

3. **Example Output:**
   ```
   ========================================
   Deployment Summary
   ========================================

   ✓ 🎉 Deployment completed successfully!

   Your React application is now live!

   🌐 Website URL:
      https://d1234567890abc.cloudfront.net

   📊 Deployment Details:
      Stack Name: ReactLandingPageStack-React-Landing-Page-Template-1772870286
      S3 Bucket: react-landing-page-react-landing-page-template-1772870286
      CloudFront Distribution: E1234567890ABC
      Region: us-east-1

   📝 Next Steps:
      1. Visit your website: https://d1234567890abc.cloudfront.net
      2. Test all routes and functionality
      3. Configure custom domain (optional)
      4. Set up CI/CD pipeline (optional)
   ```

---

## 🔍 Troubleshooting

### Script Fails at Prerequisites Check

**Error:** `aws is not installed`
```bash
# Install AWS CLI
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install
```

**Error:** `AWS credentials not configured`
```bash
aws configure
# Follow prompts to enter credentials
```

**Error:** `cdk is not installed`
```bash
npm install -g aws-cdk
```

### Build Fails

**Error:** `npm run build` fails
```bash
# Check Node.js version
node --version  # Should be v14+

# Clear cache and reinstall
rm -rf node_modules package-lock.json
npm install
npm run build
```

### CDK Bootstrap Fails

**Error:** Insufficient permissions
- Ensure your AWS user has admin-level permissions or specific CDK permissions
- Check AWS credentials are correct: `aws sts get-caller-identity`

### Deployment Times Out

**Cause:** CloudFront distribution creation takes 5-10 minutes
- This is normal for first deployment
- Subsequent updates are faster

### Stack Already Exists Error

**Error:** Stack already deployed
```bash
# Update existing stack (safe to re-run)
./scripts/deploy.sh

# Or destroy and redeploy
cd infra
npx cdk destroy
cd ..
./scripts/deploy.sh
```

### S3 Upload Fails

**Error:** `Bucket does not exist`
- Ensure CDK deployment completed successfully
- Check stack outputs: `cd infra && npx cdk synth | grep BucketName`

### CloudFront Invalidation Fails

**Error:** Distribution not found
- Wait for CDK deployment to complete
- Distribution takes 5-10 minutes to create
- Check CloudFormation console for stack status

---

## 🎯 Advanced Usage

### Run Specific Deployment Steps

The script runs all steps automatically, but you can manually run individual steps:

```bash
# 1. Build React app only
npm run build

# 2. Build CDK infrastructure only
cd infra
npm run build
npm test
cd ..

# 3. Deploy CDK stack only
cd infra
npx cdk deploy
cd ..

# 4. Upload to S3 only (after stack exists)
aws s3 sync build/ s3://react-landing-page-react-landing-page-template-1772870286/

# 5. Invalidate CloudFront cache only
aws cloudfront create-invalidation \
  --distribution-id <YOUR_DISTRIBUTION_ID> \
  --paths "/*"
```

### Dry Run (Synthesize Only)

To see what will be deployed without actually deploying:

```bash
cd infra
npx cdk synth
# Review the generated CloudFormation template
```

### View Deployment Diff

To see changes before deploying:

```bash
cd infra
npx cdk diff
```

### Custom AWS Region

The script uses the default region from AWS CLI config. To use a different region:

```bash
export AWS_DEFAULT_REGION=us-west-2
./scripts/deploy.sh
```

---

## 📊 Cost Estimation

Running this deployment will incur AWS costs:

### Free Tier (First 12 Months)
- CloudFront: 1 TB data transfer + 10M requests/month
- S3: 5 GB storage + 20,000 GET requests/month
- Lambda: 1M requests/month (used by CDK)

### Estimated Monthly Costs (After Free Tier)

| Usage | S3 | CloudFront | Total |
|-------|----|-----------:|------:|
| Low (10K visitors) | $0.50 | $2.00 | **~$3/month** |
| Medium (100K visitors) | $1.00 | $10.00 | **~$12/month** |
| High (1M visitors) | $2.00 | $50.00 | **~$56/month** |

**Note:** Actual costs depend on traffic, file sizes, and geographic distribution.

---

## 🔒 Security Notes

The deployment script:
- ✅ Uses secure HTTPS-only CloudFront distribution
- ✅ Blocks all public S3 access (files served via CloudFront only)
- ✅ Enables S3 bucket encryption (AES256)
- ✅ Uses Origin Access Identity for secure S3 access
- ✅ Applies least-privilege IAM permissions
- ✅ Requires `set -e` (exits on any error)

**Best Practices:**
- Never commit AWS credentials to git
- Use IAM roles instead of access keys when possible
- Enable CloudTrail for audit logging
- Regularly rotate AWS credentials
- Use AWS Organizations for multi-account security

---

## 🧹 Cleanup

To delete all AWS resources and stop incurring costs:

```bash
cd infra
npx cdk destroy

# Confirm deletion when prompted
```

**Warning:** This will permanently delete:
- S3 bucket and all uploaded files
- CloudFront distribution
- All related AWS resources

---

## 📝 Script Maintenance

### Modifying the Script

The script is located at `scripts/deploy.sh` and can be customized:

1. **Change deployment ID:**
   ```bash
   DEPLOYMENT_ID="your-custom-id"
   ```

2. **Change build directory:**
   ```bash
   BUILD_DIR="dist"  # For Vite projects
   ```

3. **Add custom build steps:**
   ```bash
   build_react_app() {
       log_info "Running custom build..."
       npm run build:production
       # Your custom steps here
   }
   ```

4. **Skip certain steps:**
   Comment out function calls in `main()`:
   ```bash
   main() {
       # check_prerequisites  # Skip this
       install_dependencies
       # ... rest of steps
   }
   ```

### Testing Script Changes

Always test script changes:

```bash
# Check syntax
bash -n scripts/deploy.sh

# Dry run with echo
bash -x scripts/deploy.sh 2>&1 | less

# Test on staging environment first
```

---

## 📚 Additional Resources

- [AWS CDK Documentation](https://docs.aws.amazon.com/cdk/)
- [CloudFront Developer Guide](https://docs.aws.amazon.com/cloudfront/)
- [S3 Static Website Hosting](https://docs.aws.amazon.com/AmazonS3/latest/userguide/WebsiteHosting.html)
- [React Deployment Guide](https://create-react-app.dev/docs/deployment/)

---

## 🤝 Support

For issues with:
- **Script execution:** Check troubleshooting section above
- **AWS resources:** Check CloudFormation console for error messages
- **CDK stack:** Review `infra/STACK_DOCUMENTATION.md`
- **React build:** Check React app logs

---

**Last Updated:** 2026-03-07  
**Script Version:** 1.0  
**Deployment ID:** React-Landing-Page-Template-1772870286
