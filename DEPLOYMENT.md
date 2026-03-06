# Deployment Documentation

## 🚀 Live Deployment

**Website URL**: https://d3hjyzxp0fpq7h.cloudfront.net

The React Landing Page Template has been successfully deployed to AWS using CloudFormation and CDK.

---

## 📊 Stack Outputs

### CloudFormation Stack: `ReactLandingPageTemplate1772807429Stack`

| Output Key | Value | Description |
|------------|-------|-------------|
| **WebsiteURL** | `https://d3hjyzxp0fpq7h.cloudfront.net` | Live website URL |
| **DistributionDomainName** | `d3hjyzxp0fpq7h.cloudfront.net` | CloudFront domain name |
| **DistributionId** | `E2RVURZ17HUHBS` | CloudFront distribution ID |
| **BucketName** | `rlpt-react-landing-page-template-1772807429-bucket` | S3 bucket name |

### Export Names

All outputs are exported for cross-stack references:

- `React-Landing-Page-Template-1772807429-WebsiteURL`
- `React-Landing-Page-Template-1772807429-DistributionDomainName`
- `React-Landing-Page-Template-1772807429-DistributionId`
- `React-Landing-Page-Template-1772807429-BucketName`

---

## 🏗️ Infrastructure Details

### AWS Resources Deployed

- **S3 Bucket**: Static website content storage with server-side encryption (AES256)
- **CloudFront Distribution**: Global CDN with HTTPS enabled
- **CloudFront Function**: URL rewrite for SPA routing
- **Origin Access Identity**: Secure S3 access from CloudFront
- **Lambda Functions**: Deployment automation and S3 cleanup
- **IAM Roles & Policies**: Service permissions for Lambda functions
- **CloudWatch Logs**: 731-day log retention

### Region

**AWS Region**: `eu-west-1` (Europe - Ireland)

---

## ⚡ Quick Commands

### View Stack Status

```bash
aws cloudformation describe-stacks \
  --stack-name ReactLandingPageTemplate1772807429Stack \
  --region eu-west-1 \
  --query 'Stacks[0].StackStatus' \
  --output text
```

### View Stack Outputs

```bash
aws cloudformation describe-stacks \
  --stack-name ReactLandingPageTemplate1772807429Stack \
  --region eu-west-1 \
  --query 'Stacks[0].Outputs' \
  --output table
```

### View CloudFront Distribution Details

```bash
aws cloudfront get-distribution \
  --id E2RVURZ17HUHBS \
  --query 'Distribution.[Status,DomainName]' \
  --output table
```

### Invalidate CloudFront Cache (After Updates)

```bash
aws cloudfront create-invalidation \
  --distribution-id E2RVURZ17HUHBS \
  --paths "/*"
```

### Sync New Build to S3

```bash
# Build the application
npm run build

# Sync to S3 bucket
aws s3 sync dist/ s3://rlpt-react-landing-page-template-1772807429-bucket \
  --region eu-west-1 \
  --delete

# Invalidate CloudFront cache
aws cloudfront create-invalidation \
  --distribution-id E2RVURZ17HUHBS \
  --paths "/*"
```

---

## 🔄 Redeployment

To redeploy infrastructure changes:

```bash
cd infra
npx cdk deploy --require-approval never \
  -c deploymentId=React-Landing-Page-Template-1772807429 \
  --outputs-file cdk-outputs.json
```

---

## 🗑️ Teardown

To delete all AWS resources:

```bash
cd infra
npx cdk destroy --force \
  -c deploymentId=React-Landing-Page-Template-1772807429
```

**Warning**: This will permanently delete:
- S3 bucket and all contents
- CloudFront distribution
- Lambda functions
- IAM roles and policies
- CloudWatch logs

---

## 📈 Monitoring

### CloudWatch Metrics

View CloudFront metrics in the AWS Console:
- Navigate to: CloudFront → Distributions → `E2RVURZ17HUHBS` → Monitoring

Key metrics to monitor:
- Requests
- Bytes Downloaded
- Error Rate (4xx, 5xx)
- Cache Hit Rate

### CloudWatch Logs

Lambda function logs are available in CloudWatch Logs:
- Log Group: `/aws/lambda/ReactLandingPageTemplate1772807429Stack-*`
- Retention: 731 days

---

## 🔒 Security Features

- ✅ **HTTPS Enabled**: All traffic served over HTTPS
- ✅ **Origin Access Identity**: S3 bucket not publicly accessible
- ✅ **Server-Side Encryption**: S3 objects encrypted at rest (AES256)
- ✅ **IAM Least Privilege**: Lambda functions have minimal required permissions
- ✅ **CloudFront Security**: Default CloudFront SSL certificate

---

## 🌐 Custom Domain (Optional)

To add a custom domain:

1. **Request ACM Certificate** (in `us-east-1` for CloudFront):
   ```bash
   aws acm request-certificate \
     --domain-name yourdomain.com \
     --subject-alternative-names www.yourdomain.com \
     --validation-method DNS \
     --region us-east-1
   ```

2. **Validate Certificate**: Add DNS records provided by ACM

3. **Update CDK Stack**: Modify `infra/lib/infra-stack.ts`:
   ```typescript
   certificate: acm.Certificate.fromCertificateArn(this, 'Certificate', 'arn:aws:acm:...'),
   domainNames: ['yourdomain.com', 'www.yourdomain.com'],
   ```

4. **Add Route 53 Records**: Point your domain to CloudFront

---

## 📝 Deployment History

- **Deployed**: 2026-03-06 14:49:28 UTC
- **Stack Status**: CREATE_COMPLETE
- **Deployment Time**: 363.74 seconds (~6 minutes)
- **Resources Created**: 16
- **Deployment ID**: React-Landing-Page-Template-1772807429

---

## 🐛 Troubleshooting

### Website Not Loading

1. Check CloudFront distribution status:
   ```bash
   aws cloudfront get-distribution --id E2RVURZ17HUHBS \
     --query 'Distribution.Status'
   ```
   Status should be "Deployed"

2. Verify S3 bucket has content:
   ```bash
   aws s3 ls s3://rlpt-react-landing-page-template-1772807429-bucket/ \
     --region eu-west-1
   ```

### 403 Forbidden Errors

- Check S3 bucket policy allows CloudFront OAI access
- Verify `index.html` exists in the bucket root

### Routing Issues (404 on Refresh)

- CloudFront Function handles SPA routing
- Verify function is attached to viewer-request event

### Cache Issues

Invalidate CloudFront cache:
```bash
aws cloudfront create-invalidation \
  --distribution-id E2RVURZ17HUHBS \
  --paths "/*"
```

---

## 📚 Additional Resources

- [AWS CloudFront Documentation](https://docs.aws.amazon.com/cloudfront/)
- [AWS CDK Documentation](https://docs.aws.amazon.com/cdk/)
- [React Documentation](https://react.dev/)

---

**Deployment completed successfully!** 🎉
