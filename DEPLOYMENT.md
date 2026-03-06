# Deployment Documentation

## 🚀 Deployment Information

**Deployment Date**: March 6, 2026  
**Deployment ID**: `React-Landing-Page-Template-1772811642`  
**Stack Name**: `FrontendStack-React-Landing-Page-Template-1772811642`  
**Region**: `eu-west-1` (Europe - Ireland)  
**Status**: ✅ Successfully Deployed

---

## 🌐 Live Website

**CloudFront Distribution URL**: https://dd47pmwx9jyj3.cloudfront.net

Your React Landing Page is now live and accessible worldwide via AWS CloudFront CDN.

---

## 📊 Stack Outputs

| Output Key | Value | Description |
|------------|-------|-------------|
| **DistributionUrl** | `https://dd47pmwx9jyj3.cloudfront.net` | CloudFront Distribution URL (public website) |
| **DistributionId** | `E1QB1P4LEGJ0B4` | CloudFront Distribution ID (for cache invalidation) |
| **BucketName** | `frontend-react-landing-page-template-1772811642` | S3 Bucket Name (hosting static files) |

---

## 🏗️ Infrastructure Resources

The following AWS resources were created:

### **Storage & Hosting**
- **S3 Bucket**: `frontend-react-landing-page-template-1772811642`
  - Stores all static website files (HTML, CSS, JS, images)
  - Server-side encryption enabled (AES256)
  - Not publicly accessible (secured via CloudFront OAC)

### **Content Delivery**
- **CloudFront Distribution**: `E1QB1P4LEGJ0B4`
  - Domain: `dd47pmwx9jyj3.cloudfront.net`
  - HTTPS enabled with AWS-managed certificate
  - Global edge locations for low latency
  - Caching enabled for optimal performance

- **CloudFront Function**: `url-rewrite-React-Landing-Page-Template-1772811642`
  - Handles SPA routing (redirects to index.html)
  - Viewer request edge function

- **Origin Access Control (OAC)**: `E2CTXH35WA7HAX`
  - Secures S3 bucket access (only CloudFront can read)
  - Uses AWS SigV4 authentication

### **Automation & Cleanup**
- **Lambda Function**: Auto-delete S3 objects on stack deletion
- **IAM Role**: Lambda execution role for S3 operations

---

## ⚡ Quick Commands

### **View Stack Status**
```bash
aws cloudformation describe-stacks \
  --stack-name FrontendStack-React-Landing-Page-Template-1772811642 \
  --region eu-west-1 \
  --query 'Stacks[0].StackStatus' \
  --output text
```

### **Get Stack Outputs**
```bash
aws cloudformation describe-stacks \
  --stack-name FrontendStack-React-Landing-Page-Template-1772811642 \
  --region eu-west-1 \
  --query 'Stacks[0].Outputs' \
  --output table
```

### **List S3 Bucket Contents**
```bash
aws s3 ls s3://frontend-react-landing-page-template-1772811642/ \
  --region eu-west-1 \
  --recursive
```

### **Invalidate CloudFront Cache**
```bash
aws cloudfront create-invalidation \
  --distribution-id E1QB1P4LEGJ0B4 \
  --paths "/*"
```

### **Check CloudFront Distribution Status**
```bash
aws cloudfront get-distribution \
  --id E1QB1P4LEGJ0B4 \
  --query 'Distribution.Status' \
  --output text
```

---

## 🔄 Redeploy / Update Website

### **1. Build Your Changes**
```bash
# Make your code changes, then build
npm run build
# or
yarn build
```

### **2. Deploy to S3**
```bash
aws s3 sync build/ s3://frontend-react-landing-page-template-1772811642/ \
  --region eu-west-1 \
  --delete
```

### **3. Invalidate CloudFront Cache**
```bash
aws cloudfront create-invalidation \
  --distribution-id E1QB1P4LEGJ0B4 \
  --paths "/*"
```

### **Alternative: Use CDK Deploy Script**
```bash
cd infra
npm run deploy
```

---

## 🗑️ Delete Stack (Cleanup)

To completely remove all AWS resources:

```bash
# Delete the CloudFormation stack
aws cloudformation delete-stack \
  --stack-name FrontendStack-React-Landing-Page-Template-1772811642 \
  --region eu-west-1

# Monitor deletion progress
aws cloudformation wait stack-delete-complete \
  --stack-name FrontendStack-React-Landing-Page-Template-1772811642 \
  --region eu-west-1

# Verify deletion
aws cloudformation describe-stacks \
  --stack-name FrontendStack-React-Landing-Page-Template-1772811642 \
  --region eu-west-1
```

**Note**: The S3 bucket will be automatically emptied before deletion thanks to the custom Lambda function.

---

## 🔧 Troubleshooting

### **Website shows old content after update**
**Solution**: Invalidate CloudFront cache
```bash
aws cloudfront create-invalidation \
  --distribution-id E1QB1P4LEGJ0B4 \
  --paths "/*"
```

### **404 errors on SPA routes**
**Solution**: Check CloudFront Function is attached and active
```bash
aws cloudfront get-function \
  --name url-rewrite-React-Landing-Page-Template-1772811642 \
  --query 'FunctionSummary.Status' \
  --output text
```

### **Access Denied errors**
**Solution**: Verify bucket policy and OAC configuration
```bash
aws s3api get-bucket-policy \
  --bucket frontend-react-landing-page-template-1772811642 \
  --region eu-west-1
```

### **Slow first load**
**Reason**: CloudFront cache miss on first request (normal behavior)
**Solution**: Wait for cache to populate (subsequent requests will be fast)

---

## 📈 Monitoring & Logs

### **CloudFront Access Logs**
CloudFront access logs are not enabled by default. To enable:
```bash
aws cloudfront update-distribution \
  --id E1QB1P4LEGJ0B4 \
  --logging-config Enabled=true,IncludeCookies=false,Bucket=your-logs-bucket.s3.amazonaws.com,Prefix=cloudfront/
```

### **S3 Request Metrics**
View S3 request metrics in CloudWatch:
```bash
aws cloudwatch get-metric-statistics \
  --namespace AWS/S3 \
  --metric-name NumberOfObjects \
  --dimensions Name=BucketName,Value=frontend-react-landing-page-template-1772811642 Name=StorageType,Value=AllStorageTypes \
  --start-time $(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 3600 \
  --statistics Average \
  --region eu-west-1
```

### **CloudFront Metrics**
View distribution metrics:
```bash
aws cloudwatch get-metric-statistics \
  --namespace AWS/CloudFront \
  --metric-name Requests \
  --dimensions Name=DistributionId,Value=E1QB1P4LEGJ0B4 \
  --start-time $(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 300 \
  --statistics Sum \
  --region us-east-1
```

---

## 💰 Cost Estimation

Approximate monthly costs (assuming moderate traffic):

| Service | Usage | Estimated Cost |
|---------|-------|----------------|
| **S3 Storage** | ~100 MB | $0.02/month |
| **S3 Requests** | ~10,000 GET requests | $0.01/month |
| **CloudFront** | 10 GB data transfer | $0.85/month |
| **CloudFront Requests** | 100,000 requests | $0.10/month |
| **Lambda** | Minimal (cleanup only) | $0.00/month |
| **CloudFormation** | Stack management | Free |
| **Total** | | **~$1.00/month** |

**Note**: Costs will vary based on traffic. AWS Free Tier includes:
- 50 GB CloudFront data transfer out
- 2,000,000 CloudFront requests
- 5 GB S3 storage
- 20,000 S3 GET requests

---

## 🔐 Security

### **Current Security Configuration**
✅ HTTPS enforced (HTTP redirects to HTTPS)  
✅ S3 bucket not publicly accessible  
✅ Origin Access Control (OAC) secures S3 access  
✅ Server-side encryption enabled (AES256)  
✅ CloudFront Function validates requests  

### **Recommended Enhancements**
- [ ] Add AWS WAF for DDoS protection
- [ ] Enable CloudFront access logging
- [ ] Set up CloudWatch alarms for errors
- [ ] Add custom domain with Route53
- [ ] Request ACM certificate for custom domain
- [ ] Enable CloudTrail for API audit logs

---

## 📚 Additional Resources

### **AWS Documentation**
- [CloudFront Documentation](https://docs.aws.amazon.com/cloudfront/)
- [S3 Static Website Hosting](https://docs.aws.amazon.com/AmazonS3/latest/userguide/WebsiteHosting.html)
- [CloudFormation User Guide](https://docs.aws.amazon.com/cloudformation/)
- [AWS CDK Documentation](https://docs.aws.amazon.com/cdk/)

### **Related Files**
- `infra/cdk-outputs.json` - Machine-readable stack outputs
- `infra/lib/frontend-stack.ts` - Infrastructure as Code definition
- `infra/bin/infra.ts` - CDK app entry point

---

## 📞 Support

For issues or questions:
1. Check the troubleshooting section above
2. Review AWS CloudFormation events for errors
3. Check CloudWatch logs for Lambda/CloudFront errors
4. Consult AWS documentation

---

**Deployment completed successfully on March 6, 2026** 🎉

Stack: `FrontendStack-React-Landing-Page-Template-1772811642`  
Region: `eu-west-1`  
Live URL: https://dd47pmwx9jyj3.cloudfront.net
