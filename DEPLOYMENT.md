# Deployment Information

This document contains the deployment details for the React Landing Page application deployed to AWS.

## 🌐 Live Application

**CloudFront Distribution URL:**
```
https://d1ah55dmss0qbz.cloudfront.net
```

🚀 **Access your application at this URL!**

---

## 📦 Deployment Details

**Deployment ID:** `React-Landing-Page-Template-1772870286`  
**Region:** `eu-west-1` (Ireland)  
**Stack Name:** `ReactLandingPageStack-React-Landing-Page-Template-1772870286`  
**Deployment Date:** 2026-03-07

---

## 🏗️ Stack Outputs

| Output Key | Value | Description |
|------------|-------|-------------|
| **BucketName** | `react-landing-page-react-landing-page-template-1772870286` | S3 bucket for static files |
| **DistributionUrl** | `https://d1ah55dmss0qbz.cloudfront.net` | CloudFront distribution URL |
| **DistributionId** | `EUNGRM8A0P5D2` | CloudFront distribution ID |

---

## 🚀 Quick Commands

### Build and Deploy Application

```bash
# Build the React application
npm install
npm run build

# Deploy to S3
aws s3 sync build/ s3://react-landing-page-react-landing-page-template-1772870286/ \
  --delete \
  --region eu-west-1

# Invalidate CloudFront cache
aws cloudfront create-invalidation \
  --distribution-id EUNGRM8A0P5D2 \
  --paths "/*" \
  --region eu-west-1
```

### Or use the deployment script

```bash
./scripts/deploy.sh
```

---

## 📊 View Stack Status

```bash
# Check CloudFormation stack status
aws cloudformation describe-stacks \
  --region eu-west-1 \
  --stack-name ReactLandingPageStack-React-Landing-Page-Template-1772870286 \
  --query 'Stacks[0].[StackName,StackStatus]' \
  --output table

# View stack outputs
aws cloudformation describe-stacks \
  --region eu-west-1 \
  --stack-name ReactLandingPageStack-React-Landing-Page-Template-1772870286 \
  --query 'Stacks[0].Outputs' \
  --output table
```

---

## 🔍 Monitor CloudFront Distribution

```bash
# Get distribution details
aws cloudfront get-distribution \
  --region eu-west-1 \
  --id EUNGRM8A0P5D2 \
  --query 'Distribution.[Id,Status,DomainName]' \
  --output table

# List invalidations
aws cloudfront list-invalidations \
  --region eu-west-1 \
  --distribution-id EUNGRM8A0P5D2 \
  --output table
```

---

## 📁 Check S3 Bucket Contents

```bash
# List files in S3 bucket
aws s3 ls s3://react-landing-page-react-landing-page-template-1772870286/ \
  --recursive \
  --region eu-west-1

# Check bucket size
aws s3 ls s3://react-landing-page-react-landing-page-template-1772870286/ \
  --recursive \
  --region eu-west-1 \
  --summarize \
  --human-readable
```

---

## 🔄 Update Application

To update the deployed application with new changes:

```bash
# 1. Build the application
npm run build

# 2. Deploy to S3
aws s3 sync build/ s3://react-landing-page-react-landing-page-template-1772870286/ \
  --delete \
  --region eu-west-1

# 3. Invalidate CloudFront cache (required for immediate updates)
aws cloudfront create-invalidation \
  --distribution-id EUNGRM8A0P5D2 \
  --paths "/*" \
  --region eu-west-1
```

**Note:** CloudFront cache invalidation may take 1-5 minutes to propagate globally.

---

## 🗑️ Cleanup Resources

To delete all AWS resources and avoid charges:

```bash
# Navigate to infrastructure directory
cd infra

# Destroy the CDK stack
cdk destroy ReactLandingPageStack-React-Landing-Page-Template-1772870286

# Or use AWS CLI
aws cloudformation delete-stack \
  --region eu-west-1 \
  --stack-name ReactLandingPageStack-React-Landing-Page-Template-1772870286
```

**Warning:** This will permanently delete:
- S3 bucket and all files
- CloudFront distribution
- All associated resources

---

## 🏗️ Infrastructure Resources

The deployment includes:

- **S3 Bucket:** Static file hosting with encryption
- **CloudFront Distribution:** Global CDN for fast content delivery
- **CloudFront Function:** URL rewriting for SPA routing
- **Origin Access Identity (OAI):** Secure S3 access
- **Bucket Policy:** CloudFront-only access
- **Lambda Function:** Auto-delete S3 objects on stack deletion
- **IAM Role:** Lambda execution permissions

---

## 🔐 Security Features

- ✅ HTTPS-only (HTTP redirects to HTTPS)
- ✅ S3 bucket encryption (AES256)
- ✅ Block all public S3 access
- ✅ CloudFront OAI for secure origin access
- ✅ TLS 1.2+ encryption
- ✅ IPv6 support

---

## 💰 Cost Estimate

**Free Tier Benefits (12 months):**
- CloudFront: 1 TB data transfer/month
- CloudFront: 10 million requests/month
- S3: 5 GB storage, 20,000 GET, 2,000 PUT

**Expected Monthly Cost:** $0-5 (for low to moderate traffic)

For detailed pricing, see:
- [CloudFront Pricing](https://aws.amazon.com/cloudfront/pricing/)
- [S3 Pricing](https://aws.amazon.com/s3/pricing/)

---

## 📞 Support

For issues or questions:
1. Check CloudFormation stack events for errors
2. Review CloudWatch logs for Lambda functions
3. Verify S3 bucket contents and permissions
4. Check CloudFront distribution status and invalidations

---

## 📚 Additional Resources

- **CDK Outputs:** `infra/cdk-outputs.json`
- **Deployment Script:** `scripts/deploy.sh`
- **Infrastructure Code:** `infra/lib/frontend-stack.ts`
- **CDK Configuration:** `infra/cdk.json`

---

**Last Updated:** 2026-03-07  
**Deployment Status:** ✅ Active
