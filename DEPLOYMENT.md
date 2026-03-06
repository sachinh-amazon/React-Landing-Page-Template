# Deployment Information

## 🌐 Live Application

**Your React Landing Page is live at:**

**https://d3extehvvmnq78.cloudfront.net**

---

## 📋 Stack Outputs

| Output | Value |
|--------|-------|
| **Deployment URL** | `https://d3extehvvmnq78.cloudfront.net` |
| **CloudFront Distribution ID** | `E3T5T1QSAXE6H9` |
| **S3 Bucket Name** | `react-landing-page-template-1772809508-website` |
| **Deployment ID** | `React-Landing-Page-Template-1772809508` |
| **Stack Name** | `FrontendStack-React-Landing-Page-Template-1772809508` |
| **Region** | `eu-west-1` |

---

## 🚀 Quick Commands

### View Stack Status
```bash
aws cloudformation describe-stacks \
  --stack-name FrontendStack-React-Landing-Page-Template-1772809508 \
  --region eu-west-1 \
  --query 'Stacks[0].StackStatus' \
  --output text
```

### View Stack Outputs
```bash
aws cloudformation describe-stacks \
  --stack-name FrontendStack-React-Landing-Page-Template-1772809508 \
  --region eu-west-1 \
  --query 'Stacks[0].Outputs' \
  --output table
```

### List S3 Bucket Contents
```bash
aws s3 ls s3://react-landing-page-template-1772809508-website/ \
  --region eu-west-1 \
  --recursive \
  --human-readable \
  --summarize
```

### Get CloudFront Distribution Status
```bash
aws cloudfront get-distribution \
  --id E3T5T1QSAXE6H9 \
  --query 'Distribution.{Status:Status,DomainName:DomainName,Enabled:DistributionConfig.Enabled}' \
  --output table
```

### Invalidate CloudFront Cache (after updates)
```bash
aws cloudfront create-invalidation \
  --distribution-id E3T5T1QSAXE6H9 \
  --paths "/*"
```

---

## 🔄 Update Deployment

To update the application with new changes:

```bash
# 1. Build the application
npm run build

# 2. Deploy using the script
./scripts/deploy.sh --skip-bootstrap

# Or deploy manually with CDK
cd infra
npx cdk deploy --require-approval never \
  -c deploymentId=React-Landing-Page-Template-1772809508
```

---

## 🧹 Cleanup

To remove all deployed resources:

```bash
cd infra
npx cdk destroy -c deploymentId=React-Landing-Page-Template-1772809508
```

Or use CloudFormation directly:

```bash
aws cloudformation delete-stack \
  --stack-name FrontendStack-React-Landing-Page-Template-1772809508 \
  --region eu-west-1
```

---

## 📊 Monitoring

### CloudWatch Logs
- CloudFront access logs are automatically collected
- Lambda function logs are available in CloudWatch Logs

### CloudFront Metrics
View real-time metrics in the AWS Console:
```
https://console.aws.amazon.com/cloudfront/v3/home?region=eu-west-1#/distributions/E3T5T1QSAXE6H9
```

### S3 Bucket Metrics
```
https://console.aws.amazon.com/s3/buckets/react-landing-page-template-1772809508-website?region=eu-west-1&tab=metrics
```

---

## 🔒 Security Features

- ✅ HTTPS enforced (HTTP → HTTPS redirect)
- ✅ S3 bucket private (no public access)
- ✅ Origin Access Control (OAC) for secure S3 access
- ✅ SSL/TLS enforced on bucket policy
- ✅ Data encrypted at rest (S3 AES-256)
- ✅ CloudFront compression enabled

---

## 🏗️ Infrastructure Resources

### Created AWS Resources

1. **S3 Bucket**: `react-landing-page-template-1772809508-website`
   - Stores static website files (2.9 MiB, 92 objects)
   - Private bucket with OAC access only
   - Auto-delete enabled for easy cleanup

2. **CloudFront Distribution**: `E3T5T1QSAXE6H9`
   - Global CDN with HTTPS
   - Custom error pages for SPA routing
   - Gzip compression enabled
   - HTTP → HTTPS redirect

3. **CloudFront Function**: URL rewrite for SPA routing
   - Handles client-side routing
   - Returns index.html for all routes

4. **Origin Access Control**: Secure S3 access
   - Replaces legacy Origin Access Identity
   - More secure authentication method

5. **Lambda Functions**: Deployment automation
   - S3 auto-delete custom resource
   - CDK bucket deployment handler

6. **IAM Roles & Policies**: Least privilege access
   - Lambda execution roles
   - S3 bucket policies

---

## 📝 Deployment History

- **Initial Deployment**: 2026-03-06 15:24:00 UTC
- **Deployment Time**: ~258 seconds
- **Build Size**: 3.3 MB (49.79 kB main bundle gzipped)
- **Stack Status**: CREATE_COMPLETE
- **Resources Created**: 15

---

## 🆘 Troubleshooting

### Issue: Site not loading
1. Check CloudFront distribution status (should be "Deployed")
2. Verify S3 bucket has content
3. Check browser console for errors
4. Clear CloudFront cache with invalidation

### Issue: 403 Forbidden errors
1. Verify Origin Access Control is configured
2. Check S3 bucket policy allows CloudFront access
3. Ensure files exist in S3 bucket

### Issue: Deployment fails
1. Check AWS credentials are configured
2. Verify CDK bootstrap is complete
3. Check CloudFormation events for specific errors
4. Ensure no resource naming conflicts

---

## 📚 Additional Resources

- **CDK Infrastructure Code**: `infra/lib/frontend-stack.ts`
- **Deployment Script**: `scripts/deploy.sh`
- **Build Output**: `build/`
- **Stack Outputs**: `infra/cdk-outputs.json`

---

## ✨ Features

- ✅ Automated deployment with CDK
- ✅ CloudFront CDN for global distribution
- ✅ HTTPS/SSL enabled by default
- ✅ Custom domain support (configure Route 53)
- ✅ Automatic cache invalidation
- ✅ SPA routing support
- ✅ Gzip compression
- ✅ Security best practices

---

**Deployment completed successfully on 2026-03-06 15:28:14 UTC**

*Generated for deployment: React-Landing-Page-Template-1772809508*
