# Deployment Information

## 🚀 Live Application

**URL:** https://d1955rbqux8lmc.cloudfront.net

The application is deployed and accessible via AWS CloudFront CDN.

---

## 📋 Stack Details

**Stack Name:** `FrontendStack-React-Landing-Page-Template-1772816546`  
**Deployment ID:** `React-Landing-Page-Template-1772816546`  
**Region:** `eu-west-1` (Europe - Ireland)  
**Status:** `CREATE_COMPLETE`

---

## 🌐 Stack Outputs

| Output | Value | Description |
|--------|-------|-------------|
| **CloudFrontURL** | `https://d1955rbqux8lmc.cloudfront.net` | Application URL |
| **CloudFrontDomainName** | `d1955rbqux8lmc.cloudfront.net` | CloudFront domain |
| **S3BucketName** | `react-landing-page-template-1772816546-frontend` | Storage bucket |
| **DeploymentId** | `React-Landing-Page-Template-1772816546` | Unique deployment ID |

---

## 🔧 AWS Resources

- **CloudFront Distribution:** `E2MEQIB4UGJUQC`
- **S3 Bucket:** `react-landing-page-template-1772816546-frontend`
- **Region:** `eu-west-1`
- **CloudFormation Stack:** `FrontendStack-React-Landing-Page-Template-1772816546`

---

## 📝 Quick Commands

### View Stack Status
```bash
aws cloudformation describe-stacks \
  --stack-name FrontendStack-React-Landing-Page-Template-1772816546 \
  --region eu-west-1 \
  --query 'Stacks[0].StackStatus'
```

### View Stack Outputs
```bash
aws cloudformation describe-stacks \
  --stack-name FrontendStack-React-Landing-Page-Template-1772816546 \
  --region eu-west-1 \
  --query 'Stacks[0].Outputs'
```

### List Stack Resources
```bash
aws cloudformation list-stack-resources \
  --stack-name FrontendStack-React-Landing-Page-Template-1772816546 \
  --region eu-west-1
```

### View S3 Bucket Contents
```bash
aws s3 ls s3://react-landing-page-template-1772816546-frontend/ \
  --region eu-west-1 \
  --recursive \
  --human-readable
```

### View CloudFront Distribution
```bash
aws cloudfront get-distribution \
  --id E2MEQIB4UGJUQC \
  --region eu-west-1
```

### Invalidate CloudFront Cache
```bash
aws cloudfront create-invalidation \
  --distribution-id E2MEQIB4UGJUQC \
  --paths "/*" \
  --region eu-west-1
```

---

## 🔄 Update Deployment

To update the deployed application after making changes:

```bash
# 1. Make your code changes

# 2. Rebuild the application
npm run build

# 3. Redeploy using CDK
cd infra
npx cdk deploy --require-approval never \
  -c deploymentId=React-Landing-Page-Template-1772816546
```

The CloudFront cache will be automatically invalidated after deployment.

---

## 🗑️ Cleanup

To remove all AWS resources and avoid charges:

```bash
cd infra
npx cdk destroy FrontendStack-React-Landing-Page-Template-1772816546
```

This will delete:
- S3 bucket and all files
- CloudFront distribution
- Lambda functions
- IAM roles and policies
- CloudWatch log groups

---

## 📊 Deployment Summary

- **Total Resources:** 15
- **Build Size:** 2.9 MB (92 files)
- **JavaScript Bundle:** 49.79 KB (gzipped)
- **CSS Bundle:** 362 B (gzipped)
- **Deployment Time:** ~6 minutes
- **Status:** ✅ All systems operational

---

## 🔐 Security Features

- ✅ HTTPS enforced with CloudFront default certificate
- ✅ S3 bucket is private (no public access)
- ✅ Access controlled via CloudFront Origin Access Identity
- ✅ Server-side encryption enabled (AES-256)

---

## 📈 Performance

- **Global CDN:** CloudFront edge locations worldwide
- **HTTP/2:** Enabled for improved performance
- **Compression:** Gzip enabled
- **Caching:** Optimized cache policies
- **Response Time:** ~148ms (initial test)

---

## 📞 Support

For issues or questions:
1. Check CloudWatch logs for errors
2. Verify stack status with AWS CLI commands above
3. Review CloudFront distribution configuration
4. Ensure AWS credentials are properly configured

---

**Deployed on:** 2026-03-06  
**Infrastructure:** AWS CDK (TypeScript)  
**Framework:** React 18
