# Deployment Documentation

## 🚀 Live Deployment

**Website URL**: `https://duzs4w3g7z4ka.cloudfront.net`

**Deployment Status**: ✅ **LIVE**  
**Region**: `eu-west-1`  
**Deployment Date**: March 6, 2026

---

## 📋 Stack Information

**Stack Name**: `ReactLandingPageTemplate1772804835Stack`  
**Stack Status**: `CREATE_COMPLETE`  
**Deployment ID**: `React-Landing-Page-Template-1772804835`

**Stack ARN**:
```
arn:aws:cloudformation:eu-west-1:891377019637:stack/ReactLandingPageTemplate1772804835Stack/570913c0-1965-11f1-8dbd-025601c3bdd9
```

---

## 📤 Stack Outputs

### CloudFront Distribution URL
```
https://duzs4w3g7z4ka.cloudfront.net
```
**Export Name**: `React-Landing-Page-Template-1772804835-DistributionUrl`

### S3 Bucket Name
```
react-landing-page-react-landing-page-template-1772804835
```
**Export Name**: `React-Landing-Page-Template-1772804835-BucketName`

### CloudFront Distribution ID
```
E2Y054SI84LHWH
```
**Export Name**: `React-Landing-Page-Template-1772804835-DistributionId`

---

## 🏗️ Deployed Resources

| Resource Type | Resource ID | Status |
|---------------|-------------|--------|
| **S3 Bucket** | `react-landing-page-react-landing-page-template-1772804835` | ✅ Active |
| **CloudFront Distribution** | `E2Y054SI84LHWH` | ✅ Active |
| **CloudFront Function** | `url-rewrite-React-Landing-Page-Template-1772804835` | ✅ Active |
| **S3 Bucket Policy** | Public read access | ✅ Active |
| **Lambda Function** | S3 auto-delete handler | ✅ Active |
| **IAM Role** | Lambda execution role | ✅ Active |

---

## ⚡ Quick Commands

### View Stack Status
```bash
aws cloudformation describe-stacks \
  --stack-name ReactLandingPageTemplate1772804835Stack \
  --region eu-west-1 \
  --query 'Stacks[0].StackStatus' \
  --output text
```

### View Stack Outputs
```bash
aws cloudformation describe-stacks \
  --stack-name ReactLandingPageTemplate1772804835Stack \
  --region eu-west-1 \
  --query 'Stacks[0].Outputs' \
  --output table
```

### View CloudFront Distribution Status
```bash
aws cloudfront get-distribution \
  --id E2Y054SI84LHWH \
  --query 'Distribution.Status' \
  --output text
```

### List S3 Bucket Contents
```bash
aws s3 ls s3://react-landing-page-react-landing-page-template-1772804835/ \
  --region eu-west-1
```

### Upload New Files to S3
```bash
aws s3 sync ./build s3://react-landing-page-react-landing-page-template-1772804835/ \
  --region eu-west-1 \
  --delete
```

### Invalidate CloudFront Cache
```bash
aws cloudfront create-invalidation \
  --distribution-id E2Y054SI84LHWH \
  --paths "/*"
```

---

## 🔄 Update Deployment

### Option 1: Using Deploy Script
```bash
# From repository root
./scripts/deploy.sh
```

### Option 2: Manual Update
```bash
# 1. Build the application
npm run build

# 2. Upload to S3
aws s3 sync build/ s3://react-landing-page-react-landing-page-template-1772804835/ \
  --region eu-west-1 \
  --delete

# 3. Invalidate CloudFront cache
aws cloudfront create-invalidation \
  --distribution-id E2Y054SI84LHWH \
  --paths "/*"
```

### Option 3: Using CDK
```bash
# From infra directory
cd infra
npx cdk deploy --require-approval never \
  -c deploymentId=React-Landing-Page-Template-1772804835
```

---

## 🗑️ Delete Deployment

### Delete Stack and All Resources
```bash
cd infra
npx cdk destroy --force \
  -c deploymentId=React-Landing-Page-Template-1772804835
```

Or using AWS CLI:
```bash
aws cloudformation delete-stack \
  --stack-name ReactLandingPageTemplate1772804835Stack \
  --region eu-west-1
```

**Note**: The S3 bucket will be automatically emptied before deletion thanks to the auto-delete Lambda function.

---

## 🌐 CloudFront Configuration

### Distribution Details
- **Distribution ID**: `E2Y054SI84LHWH`
- **Domain Name**: `duzs4w3g7z4ka.cloudfront.net`
- **Status**: Deployed
- **Protocol**: HTTPS (redirect-to-https)
- **HTTP Version**: HTTP/2
- **IPv6**: Enabled
- **Price Class**: PriceClass_100 (US, Canada, Europe)
- **Default Root Object**: `index.html`
- **Compression**: Gzip enabled

### URL Rewrite Function
- **Function Name**: `url-rewrite-React-Landing-Page-Template-1772804835`
- **Runtime**: `cloudfront-js-1.0`
- **Purpose**: Rewrites URLs without file extensions to `/index.html` for SPA routing

### Custom Error Responses
- **404 Error** → Redirects to `index.html` (Status 200)
- **403 Error** → Redirects to `index.html` (Status 200)
- **Cache TTL**: 300 seconds

---

## 📊 Monitoring

### CloudWatch Metrics
View CloudFront metrics:
```bash
aws cloudwatch get-metric-statistics \
  --namespace AWS/CloudFront \
  --metric-name Requests \
  --dimensions Name=DistributionId,Value=E2Y054SI84LHWH \
  --start-time $(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 3600 \
  --statistics Sum \
  --region us-east-1
```

### CloudFront Access Logs
Enable logging:
```bash
aws cloudfront update-distribution \
  --id E2Y054SI84LHWH \
  --if-match $(aws cloudfront get-distribution --id E2Y054SI84LHWH --query 'ETag' --output text) \
  --distribution-config file://logging-config.json
```

---

## 🔐 Security

### HTTPS Enforcement
- All HTTP requests are automatically redirected to HTTPS
- AWS-managed SSL/TLS certificate
- TLS 1.2 minimum protocol version

### S3 Bucket Access
- Bucket is configured for website hosting
- Public read access enabled via bucket policy
- Objects accessible only through CloudFront and S3 website endpoint

### IAM Permissions
- Lambda execution role has minimal permissions
- Only allows S3 DeleteObject and ListBucket operations

---

## 🏷️ Resource Tags

All resources are tagged with:
```yaml
DeploymentId: React-Landing-Page-Template-1772804835
ManagedBy: AWS-CDK
Application: React-Landing-Page-Template
```

---

## 📈 Cost Estimation

### Monthly Cost Breakdown (Approximate)

| Service | Usage | Estimated Cost |
|---------|-------|----------------|
| **S3 Storage** | ~10 MB | $0.00 |
| **S3 Requests** | ~10,000 GET | $0.01 |
| **CloudFront** | 1 GB transfer | $0.09 |
| **CloudFront Requests** | 10,000 requests | $0.01 |
| **Lambda** | ~100 invocations | $0.00 |
| **Total** | | **~$0.11/month** |

**Note**: Free tier eligible services may reduce costs to $0 for the first 12 months.

---

## 🔧 Troubleshooting

### Website Not Loading
1. Check CloudFront distribution status:
```bash
aws cloudfront get-distribution --id E2Y054SI84LHWH \
  --query 'Distribution.Status'
```

2. Verify S3 bucket has files:
```bash
aws s3 ls s3://react-landing-page-react-landing-page-template-1772804835/ \
  --region eu-west-1
```

3. Check CloudFront error logs in CloudWatch

### 404 Errors on Page Refresh
- Verify URL rewrite function is attached to distribution
- Check custom error response configuration (404 → index.html)

### Cache Issues
Invalidate CloudFront cache:
```bash
aws cloudfront create-invalidation \
  --distribution-id E2Y054SI84LHWH \
  --paths "/*"
```

### Deployment Fails
1. Check AWS credentials:
```bash
aws sts get-caller-identity
```

2. Verify CDK bootstrap:
```bash
cd infra
npx cdk bootstrap
```

3. Check CloudFormation events:
```bash
aws cloudformation describe-stack-events \
  --stack-name ReactLandingPageTemplate1772804835Stack \
  --region eu-west-1 \
  --max-items 10
```

---

## 📞 Support

For issues or questions:
1. Check CloudFormation stack events for error details
2. Review CloudWatch logs for Lambda and CloudFront
3. Verify AWS service quotas and limits
4. Check AWS Service Health Dashboard

---

## 📚 Additional Resources

- [AWS CloudFront Documentation](https://docs.aws.amazon.com/cloudfront/)
- [AWS CDK Documentation](https://docs.aws.amazon.com/cdk/)
- [S3 Static Website Hosting](https://docs.aws.amazon.com/AmazonS3/latest/userguide/WebsiteHosting.html)
- [CloudFront Functions](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/cloudfront-functions.html)

---

**Last Updated**: March 6, 2026  
**Deployment Version**: 1.0.0  
**CDK Version**: 2.x
