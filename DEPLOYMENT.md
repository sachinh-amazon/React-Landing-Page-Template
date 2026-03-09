# Deployment Documentation

## 🌐 Live Website

**URL**: https://d2ppsuvl5sph8q.cloudfront.net

---

## 📦 Deployment Information

### Stack Details
- **Stack Name**: `FrontendStack-React-Landing-Page-Template-1773064041`
- **Deployment ID**: `React-Landing-Page-Template-1773064041`
- **Region**: `eu-west-1` (Ireland)
- **Account**: `891377019637`
- **Status**: `CREATE_COMPLETE`
- **Created**: 2026-03-09T14:03:37 UTC

### Stack ARN
```
arn:aws:cloudformation:eu-west-1:891377019637:stack/FrontendStack-React-Landing-Page-Template-1773064041/c4a38e80-1bc0-11f1-8ed6-0277204a0335
```

---

## 📤 Stack Outputs

### Website URL
```
https://d2ppsuvl5sph8q.cloudfront.net
```

### CloudFront Distribution
- **Distribution ID**: `E2S0Y1LYTCVW3C`
- **Domain Name**: `d2ppsuvl5sph8q.cloudfront.net`
- **Status**: Deployed and Enabled

### S3 Bucket
- **Bucket Name**: `frontendstack-react-landi-reactappdistributions3bu-t5axon1axh0t`
- **Purpose**: Static file storage for React app

---

## 🚀 Quick Commands

### Build and Deploy Application

```bash
# Build the React application
npm install
npm run build

# Upload to S3
aws s3 sync build/ s3://frontendstack-react-landi-reactappdistributions3bu-t5axon1axh0t/ --region eu-west-1

# Invalidate CloudFront cache
aws cloudfront create-invalidation \
  --distribution-id E2S0Y1LYTCVW3C \
  --paths "/*" \
  --region eu-west-1
```

### View Stack Status

```bash
aws cloudformation describe-stacks \
  --stack-name FrontendStack-React-Landing-Page-Template-1773064041 \
  --region eu-west-1
```

### View CloudFront Distribution

```bash
aws cloudfront get-distribution \
  --id E2S0Y1LYTCVW3C \
  --region eu-west-1
```

### List S3 Bucket Contents

```bash
aws s3 ls s3://frontendstack-react-landi-reactappdistributions3bu-t5axon1axh0t/ --region eu-west-1
```

### Redeploy Infrastructure

```bash
cd infra
DEPLOYMENT_ID=React-Landing-Page-Template-1773064041 npx cdk deploy --require-approval never
```

---

## 🗑️ Cleanup

### Delete Stack and All Resources

```bash
cd infra
DEPLOYMENT_ID=React-Landing-Page-Template-1773064041 npx cdk destroy
```

This will:
- Delete all S3 objects automatically (via Lambda)
- Delete all 4 S3 buckets
- Delete CloudFront distribution
- Delete all IAM roles and policies
- Remove the CloudFormation stack

---

## 📊 Infrastructure Resources

### Total Resources: 14

- **S3 Buckets**: 4
  - Main application bucket
  - S3 access logging bucket
  - CloudFront logging bucket
  - Access log bucket for CloudFront logs

- **S3 Bucket Policies**: 4
  - One policy per bucket

- **CloudFront**: 2
  - Distribution
  - Origin Access Control (OAC)

- **Lambda & IAM**: 2
  - Lambda function (auto-delete S3 objects)
  - IAM role for Lambda

- **Custom Resources**: 1
  - S3 auto-delete trigger

- **Metadata**: 1
  - CDK tracking metadata

---

## 🔒 Security Features

- ✅ **Origin Access Control (OAC)** - Secure S3 access without public bucket
- ✅ **HTTPS Redirect** - All HTTP requests redirected to HTTPS
- ✅ **Access Logging** - CloudFront and S3 access logs enabled
- ✅ **HTTP/2 Support** - Modern protocol for better performance
- ✅ **IPv6 Enabled** - Broader accessibility
- ✅ **Private S3 Bucket** - Not publicly accessible, only via CloudFront

---

## 🔗 AWS Console Links

### CloudFormation Stack
```
https://eu-west-1.console.aws.amazon.com/cloudformation/home?region=eu-west-1#/stacks/stackinfo?stackId=arn:aws:cloudformation:eu-west-1:891377019637:stack/FrontendStack-React-Landing-Page-Template-1773064041/c4a38e80-1bc0-11f1-8ed6-0277204a0335
```

### CloudFront Distribution
```
https://console.aws.amazon.com/cloudfront/home#/distributions/E2S0Y1LYTCVW3C
```

### S3 Bucket
```
https://s3.console.aws.amazon.com/s3/buckets/frontendstack-react-landi-reactappdistributions3bu-t5axon1axh0t
```

---

## 📝 Exported Stack Outputs

All outputs are exported for cross-stack references:

- `React-Landing-Page-Template-1773064041-WebsiteURL`
- `React-Landing-Page-Template-1773064041-DistributionDomainName`
- `React-Landing-Page-Template-1773064041-DistributionId`
- `React-Landing-Page-Template-1773064041-BucketName`

---

## 🛠️ Troubleshooting

### CloudFront Returns 403 Error

The S3 bucket is currently empty. Upload your React build files:

```bash
npm run build
aws s3 sync build/ s3://frontendstack-react-landi-reactappdistributions3bu-t5axon1axh0t/ --region eu-west-1
```

### Cache Not Updating

Invalidate the CloudFront cache:

```bash
aws cloudfront create-invalidation \
  --distribution-id E2S0Y1LYTCVW3C \
  --paths "/*" \
  --region eu-west-1
```

### Check CloudFront Distribution Status

```bash
aws cloudfront get-distribution \
  --id E2S0Y1LYTCVW3C \
  --query 'Distribution.Status' \
  --output text \
  --region eu-west-1
```

---

## 📅 Deployment Timeline

- **Infrastructure Deployed**: 2026-03-09T14:03:37 UTC
- **Deployment Duration**: ~4.5 minutes (273 seconds)
- **All Resources Status**: CREATE_COMPLETE

---

## ✅ Next Steps

1. **Upload Application Files**: Build and sync your React app to S3
2. **Test Website**: Visit https://d2ppsuvl5sph8q.cloudfront.net
3. **Configure Custom Domain** (Optional): Add CNAME record and SSL certificate
4. **Set Up CI/CD** (Optional): Automate builds and deployments
5. **Monitor**: Enable CloudWatch alarms for distribution metrics

---

## 📚 Additional Resources

- [AWS CDK Documentation](https://docs.aws.amazon.com/cdk/)
- [CloudFront Documentation](https://docs.aws.amazon.com/cloudfront/)
- [S3 Static Website Hosting](https://docs.aws.amazon.com/AmazonS3/latest/userguide/WebsiteHosting.html)

---

*Deployed with AWS CDK on 2026-03-09*
