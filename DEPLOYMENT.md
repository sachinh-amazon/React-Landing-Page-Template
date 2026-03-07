# Deployment Information

## 🌐 Live Application

**URL:** https://d7vtjjgrr1wzv.cloudfront.net

Your React Landing Page Template is now live and accessible worldwide!

---

## 📊 Stack Outputs

### AWS Resources

| Resource | Value |
|----------|-------|
| **CloudFront URL** | `https://d7vtjjgrr1wzv.cloudfront.net` |
| **Distribution ID** | `E17RBZ39T6G99W` |
| **S3 Bucket Name** | `react-landing-page-template-1772873600-hosting` |
| **S3 Bucket ARN** | `arn:aws:s3:::react-landing-page-template-1772873600-hosting` |
| **Stack Name** | `React-Landing-Page-Template-1772873600-Stack` |
| **Region** | `eu-west-1` |
| **Deployment ID** | `React-Landing-Page-Template-1772873600` |

---

## ⚡ Quick Commands

### View Stack Information

```bash
aws cloudformation describe-stacks \
  --stack-name React-Landing-Page-Template-1772873600-Stack \
  --region eu-west-1 \
  --query 'Stacks[0].Outputs' \
  --output table
```

### Update Application

After making code changes:

```bash
# Build the application
npm run build

# Sync to S3
aws s3 sync build/ s3://react-landing-page-template-1772873600-hosting/ --delete

# Invalidate CloudFront cache
aws cloudfront create-invalidation \
  --distribution-id E17RBZ39T6G99W \
  --paths "/*"
```

### View S3 Contents

```bash
aws s3 ls s3://react-landing-page-template-1772873600-hosting/ --recursive
```

### Check CloudFront Status

```bash
aws cloudfront get-distribution \
  --id E17RBZ39T6G99W \
  --query 'Distribution.Status' \
  --output text
```

### View CloudFront Invalidations

```bash
aws cloudfront list-invalidations \
  --distribution-id E17RBZ39T6G99W \
  --max-items 5
```

---

## 🗑️ Cleanup

To remove all AWS resources and avoid charges:

```bash
cd infra
npx cdk destroy React-Landing-Page-Template-1772873600-Stack
```

Or using AWS CLI:

```bash
aws cloudformation delete-stack \
  --stack-name React-Landing-Page-Template-1772873600-Stack \
  --region eu-west-1
```

---

## 📦 Deployment Details

- **Deployment Date:** March 7, 2026
- **Framework:** React (Create React App)
- **CDK Version:** AWS CDK v2
- **Node.js Version:** v18+
- **Build Tool:** react-scripts
- **Package Manager:** npm

### Infrastructure Components

- ✅ S3 Bucket (static hosting)
- ✅ CloudFront Distribution (CDN)
- ✅ CloudFront Function (URL rewriting for SPA)
- ✅ Origin Access Identity (OAI)
- ✅ S3 Bucket Policy (secure access)
- ✅ Lambda Function (auto-delete handler)
- ✅ IAM Role (Lambda execution)

### Security Features

- ✅ HTTPS only (HTTP redirects to HTTPS)
- ✅ Private S3 bucket (no public access)
- ✅ OAI-based CloudFront access
- ✅ Server-side encryption (AES256)
- ✅ Least privilege IAM policies

### Performance Features

- ✅ Global CDN with edge locations
- ✅ HTTP/2 and HTTP/3 support
- ✅ Gzip compression enabled
- ✅ IPv6 support
- ✅ Optimized caching policies

---

## 🔗 Useful Links

- **Live Site:** https://d7vtjjgrr1wzv.cloudfront.net
- **AWS CloudFront Console:** https://console.aws.amazon.com/cloudfront/home?region=eu-west-1#/distributions/E17RBZ39T6G99W
- **AWS S3 Console:** https://s3.console.aws.amazon.com/s3/buckets/react-landing-page-template-1772873600-hosting
- **AWS CloudFormation Console:** https://console.aws.amazon.com/cloudformation/home?region=eu-west-1#/stacks/stackinfo?stackId=React-Landing-Page-Template-1772873600-Stack

---

## 📝 Notes

- CloudFront distributions take 5-15 minutes to fully propagate globally
- Cache invalidations typically complete in 1-3 minutes
- The first request to a new edge location may be slower (cache miss)
- S3 bucket has auto-delete enabled - cleanup is automatic when stack is destroyed

---

**Deployment completed successfully!** ✅

For questions or issues, refer to the AWS documentation or check CloudWatch logs.
