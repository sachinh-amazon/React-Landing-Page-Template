# Deployment Documentation

## 🚀 Live Website

**CloudFront Distribution URL**: https://d38wbxkh3sz4hh.cloudfront.net

---

## 📦 Deployment Details

| Property | Value |
|----------|-------|
| **Deployment ID** | React-Landing-Page-Template-1772882160 |
| **Stack Name** | FrontendStack-React-Landing-Page-Template-1772882160 |
| **Region** | eu-west-1 (Europe - Ireland) |
| **Deployment Date** | 2026-03-07 |
| **Status** | ✅ Active |

---

## 🌐 Stack Outputs

### CloudFront Distribution
- **URL**: `https://d38wbxkh3sz4hh.cloudfront.net`
- **Distribution ID**: `EPHCYD13TRZIQ`
- **Domain**: `d38wbxkh3sz4hh.cloudfront.net`

### S3 Bucket
- **Bucket Name**: `react-landing-page-react-landing-page-template-1772882160`
- **Region**: `eu-west-1`
- **Access**: Private (CloudFront OAI only)

---

## 🏗️ Infrastructure Resources

The deployment created the following AWS resources:

- **S3 Bucket**: Private storage for React build files
- **S3 Bucket Policy**: Grants CloudFront OAI read access
- **CloudFront Distribution**: Global CDN with HTTP/2, IPv6, compression
- **CloudFront OAI**: Origin Access Identity for secure S3 access
- **CloudFront Function**: SPA routing (URL rewriting for client-side routes)
- **Lambda Function**: Custom resource for S3 auto-delete on stack deletion
- **IAM Role**: Lambda execution role

---

## 🔧 Quick Commands

### Build the Application
```bash
npm install
npm run build
```

### Deploy to S3
```bash
aws s3 sync build/ s3://react-landing-page-react-landing-page-template-1772882160 --region eu-west-1 --delete
```

### Invalidate CloudFront Cache
```bash
aws cloudfront create-invalidation --distribution-id EPHCYD13TRZIQ --paths "/*" --region eu-west-1
```

### View Stack Status
```bash
aws cloudformation describe-stacks \
  --stack-name FrontendStack-React-Landing-Page-Template-1772882160 \
  --region eu-west-1 \
  --query 'Stacks[0].StackStatus' \
  --output text
```

### View Stack Outputs
```bash
aws cloudformation describe-stacks \
  --stack-name FrontendStack-React-Landing-Page-Template-1772882160 \
  --region eu-west-1 \
  --query 'Stacks[0].Outputs' \
  --output table
```

### List S3 Bucket Contents
```bash
aws s3 ls s3://react-landing-page-react-landing-page-template-1772882160 --region eu-west-1 --recursive
```

---

## 🔄 Update Deployment

To update the deployed application:

1. **Make changes** to your React application
2. **Build** the application:
   ```bash
   npm run build
   ```
3. **Sync to S3**:
   ```bash
   aws s3 sync build/ s3://react-landing-page-react-landing-page-template-1772882160 --region eu-west-1 --delete
   ```
4. **Invalidate cache**:
   ```bash
   aws cloudfront create-invalidation --distribution-id EPHCYD13TRZIQ --paths "/*" --region eu-west-1
   ```

---

## 🗑️ Destroy Infrastructure

To remove all AWS resources:

```bash
cd infra
npx cdk destroy -c deploymentId=React-Landing-Page-Template-1772882160 --force
```

This will:
- Delete the CloudFront distribution
- Empty and delete the S3 bucket
- Remove all associated resources
- Delete the CloudFormation stack

---

## 🔐 Security Features

- **Private S3 Bucket**: Not publicly accessible
- **OAI Access**: Only CloudFront can access S3 bucket
- **HTTPS Enforced**: `redirect-to-https` policy
- **Origin Protection**: S3 bucket policy restricts access to CloudFront OAI only

---

## 📊 Performance Features

- **HTTP/2**: Enabled for faster parallel downloads
- **IPv6**: Enabled for modern network support
- **Compression**: Gzip enabled for text files
- **Caching**: AWS Managed CachingOptimized policy
- **Global CDN**: CloudFront edge locations worldwide (PriceClass_100)

---

## 🎯 SPA Routing Support

The deployment includes:

1. **Custom Error Responses**: 403/404 errors redirect to `index.html` with 200 status
2. **CloudFront Function**: Rewrites URLs without extensions to `/index.html`
3. **Default Root Object**: Serves `index.html` for root path

This enables client-side routing for React Router.

---

## 📝 Export Names

Cross-stack references (for use in other CloudFormation stacks):

- `React-Landing-Page-Template-1772882160-DistributionUrl`
- `React-Landing-Page-Template-1772882160-BucketName`
- `React-Landing-Page-Template-1772882160-DistributionId`

---

## 🔍 Troubleshooting

### CloudFront shows error page
- **Cause**: S3 bucket is empty or missing `index.html`
- **Solution**: Build and upload files: `npm run build && aws s3 sync build/ s3://react-landing-page-react-landing-page-template-1772882160 --region eu-west-1`

### Changes not appearing
- **Cause**: CloudFront cache
- **Solution**: Create invalidation: `aws cloudfront create-invalidation --distribution-id EPHCYD13TRZIQ --paths "/*" --region eu-west-1`

### Distribution propagation
- **Cause**: CloudFront distribution is still deploying
- **Solution**: Wait 5-15 minutes for global propagation

---

## 📚 Additional Resources

- [AWS CloudFormation Stack](https://eu-west-1.console.aws.amazon.com/cloudformation/home?region=eu-west-1#/stacks/stackinfo?stackId=FrontendStack-React-Landing-Page-Template-1772882160)
- [S3 Bucket](https://s3.console.aws.amazon.com/s3/buckets/react-landing-page-react-landing-page-template-1772882160?region=eu-west-1)
- [CloudFront Distribution](https://console.aws.amazon.com/cloudfront/v3/home#/distributions/EPHCYD13TRZIQ)

---

**Deployment Completed**: 2026-03-07  
**Infrastructure Status**: ✅ Active  
**Next Step**: Build and upload React application files to S3
