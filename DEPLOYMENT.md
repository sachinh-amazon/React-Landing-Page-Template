# Deployment Documentation

## 🌐 Live Application

**Production URL**: https://dz43qnddp5asa.cloudfront.net

The React Landing Page Template is deployed and accessible via the CloudFront CDN.

---

## 📊 Deployment Details

### Stack Information
- **Stack Name**: ReactLandingPageTemplate-React-Landing-Page-Template-1772800311
- **Deployment ID**: React-Landing-Page-Template-1772800311
- **Region**: eu-west-1
- **Status**: CREATE_COMPLETE ✅
- **Deployed**: $(date -u +"%Y-%m-%d %H:%M:%S UTC")

### AWS Resources

#### CloudFront Distribution
- **Distribution ID**: E1QSPHXBZOFCKZ
- **URL**: https://dz43qnddp5asa.cloudfront.net
- **Features**:
  - ✅ HTTPS (HTTP redirects to HTTPS)
  - ✅ HTTP/2 enabled
  - ✅ IPv6 enabled
  - ✅ Gzip compression
  - ✅ Global edge locations
  - ✅ Custom error pages (403/404 → index.html)
  - ✅ CloudFront Function for React Router support

#### S3 Bucket
- **Bucket Name**: react-landing-page-template-react-landing-page-template-1772800
- **Region**: eu-west-1
- **Features**:
  - ✅ AES256 encryption at rest
  - ✅ Public access blocked
  - ✅ Access via CloudFront OAI only
  - ✅ Auto-delete on stack deletion

#### Security
- **Origin Access Identity**: Configured
- **S3 Bucket Policy**: CloudFront-only access
- **IAM Role**: Lambda execution role for auto-delete
- **DDoS Protection**: AWS Shield Standard

---

## 🚀 Quick Commands

### View Stack Outputs
```bash
aws cloudformation describe-stacks \
  --stack-name ReactLandingPageTemplate-React-Landing-Page-Template-1772800311 \
  --region eu-west-1 \
  --query 'Stacks[0].Outputs' \
  --output json
```

### Update Application (Build & Deploy)
```bash
# Build the React application
npm run build

# Sync to S3
aws s3 sync build/ s3://react-landing-page-template-react-landing-page-template-1772800/ --delete

# Invalidate CloudFront cache
aws cloudfront create-invalidation \
  --distribution-id E1QSPHXBZOFCKZ \
  --paths "/*"
```

### Use Deployment Script
```bash
# Automated build, deploy, and invalidation
./scripts/deploy.sh
```

### Check CloudFront Distribution Status
```bash
aws cloudfront get-distribution \
  --id E1QSPHXBZOFCKZ \
  --region eu-west-1
```

### View S3 Bucket Contents
```bash
aws s3 ls s3://react-landing-page-template-react-landing-page-template-1772800/ --recursive
```

### View CloudFront Logs (if enabled)
```bash
aws cloudfront list-distributions \
  --query "DistributionList.Items[?Id=='E1QSPHXBZOFCKZ']" \
  --region eu-west-1
```

---

## 🔄 Update Infrastructure

### Deploy Infrastructure Changes
```bash
cd infra
npx cdk deploy --require-approval never -c deploymentId=React-Landing-Page-Template-1772800311
```

### Validate Stack Before Deployment
```bash
cd infra
npx cdk synth
```

### View Infrastructure Diff
```bash
cd infra
npx cdk diff
```

---

## 🗑️ Cleanup

### Delete All Resources
```bash
cd infra
npx cdk destroy
```

Or via AWS CLI:
```bash
aws cloudformation delete-stack \
  --stack-name ReactLandingPageTemplate-React-Landing-Page-Template-1772800311 \
  --region eu-west-1
```

**Note**: The S3 bucket contents will be automatically deleted via the custom resource Lambda function.

---

## 📋 Stack Exports

The following values are exported and can be referenced by other CloudFormation stacks:

- **BucketName**: `React-Landing-Page-Template-1772800311-BucketName`
- **DistributionURL**: `React-Landing-Page-Template-1772800311-DistributionURL`
- **DistributionId**: `React-Landing-Page-Template-1772800311-DistributionId`

### Reference in Other Stacks
```yaml
Resources:
  MyResource:
    Type: AWS::SomeService::Resource
    Properties:
      BucketName:
        Fn::ImportValue: React-Landing-Page-Template-1772800311-BucketName
```

---

## 🏗️ Architecture

```
┌─────────────┐
│   Users     │
└──────┬──────┘
       │ HTTPS
       ▼
┌──────────────────────────────────────┐
│   CloudFront Distribution            │
│   (Global Edge Locations)            │
│   - ID: E1QSPHXBZOFCKZ              │
│   - URL: dz43qnddp5asa.cloudfront.net│
│   - HTTP/2, IPv6, Gzip               │
└──────┬───────────────────────────────┘
       │
       │ Origin Access Identity
       ▼
┌──────────────────────────────────────┐
│   S3 Bucket (Private)                │
│   - Name: react-landing-page-...     │
│   - Region: eu-west-1                │
│   - Encryption: AES256               │
└──────────────────────────────────────┘
```

**Request Flow**:
1. User requests `https://dz43qnddp5asa.cloudfront.net/`
2. CloudFront Function rewrites URL (SPA routing)
3. CloudFront serves cached content or fetches from S3
4. S3 returns static files via OAI
5. CloudFront delivers content to user

---

## 🔐 Security Features

### Transport Security
- ✅ HTTPS enforced (HTTP → HTTPS redirect)
- ✅ TLS 1.2+ only
- ✅ Secure CloudFront domain

### Storage Security
- ✅ S3 bucket is private (no public access)
- ✅ Origin Access Identity (OAI) for CloudFront
- ✅ Encryption at rest (AES256)
- ✅ Bucket policy restricts access to CloudFront only

### Network Security
- ✅ DDoS protection via AWS Shield Standard
- ✅ CloudFront's built-in security features
- ✅ No direct S3 bucket access

### IAM Security
- ✅ Least privilege IAM roles
- ✅ No hardcoded credentials
- ✅ Service-specific IAM policies

---

## 📊 Monitoring & Logs

### CloudWatch Metrics
View CloudFront metrics:
```bash
aws cloudwatch get-metric-statistics \
  --namespace AWS/CloudFront \
  --metric-name Requests \
  --dimensions Name=DistributionId,Value=E1QSPHXBZOFCKZ \
  --start-time $(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 3600 \
  --statistics Sum
```

### Enable CloudFront Logging (Optional)
1. Create a logging bucket
2. Update CloudFront distribution with logging configuration
3. Analyze logs with Amazon Athena

---

## 🚨 Troubleshooting

### Issue: CloudFront returns 403 Forbidden
- **Cause**: No files in S3 bucket or incorrect OAI permissions
- **Solution**: Run `npm run build && aws s3 sync build/ s3://react-landing-page-template-react-landing-page-template-1772800/`

### Issue: Changes not reflecting
- **Cause**: CloudFront cache
- **Solution**: Create invalidation: `aws cloudfront create-invalidation --distribution-id E1QSPHXBZOFCKZ --paths "/*"`

### Issue: React Router routes return 404
- **Cause**: CloudFront Function not working
- **Solution**: Verify function is attached to viewer-request event and published

### Issue: Stack deployment fails
- **Cause**: Various (check error message)
- **Solution**: Check CloudFormation events: `aws cloudformation describe-stack-events --stack-name ReactLandingPageTemplate-React-Landing-Page-Template-1772800311 --region eu-west-1`

---

## 📈 Performance Optimization

### Current Optimizations
- ✅ CloudFront CDN (global edge locations)
- ✅ HTTP/2 enabled
- ✅ Gzip compression
- ✅ Caching with managed cache policy
- ✅ Price Class 100 (cost-optimized)

### Further Optimizations
- Consider enabling Brotli compression
- Implement custom cache policies for assets
- Use CloudFront Origin Shield for high traffic
- Enable CloudFront real-time logs
- Implement versioned assets for long-term caching

---

## 📝 Notes

- The CloudFront distribution may take 5-15 minutes to fully propagate globally after deployment
- Cache invalidations can take several minutes to complete
- The S3 bucket is configured with auto-delete, so all objects will be removed when the stack is destroyed
- All resources are tagged with `Project`, `DeploymentId`, and `ManagedBy` for tracking

---

## 🔗 Useful Links

- **CloudFront Console**: https://console.aws.amazon.com/cloudfront/v3/home?region=eu-west-1#/distributions/E1QSPHXBZOFCKZ
- **S3 Console**: https://s3.console.aws.amazon.com/s3/buckets/react-landing-page-template-react-landing-page-template-1772800?region=eu-west-1
- **CloudFormation Console**: https://eu-west-1.console.aws.amazon.com/cloudformation/home?region=eu-west-1#/stacks/stackinfo?stackId=arn:aws:cloudformation:eu-west-1:891377019637:stack/ReactLandingPageTemplate-React-Landing-Page-Template-1772800311
- **AWS CDK Documentation**: https://docs.aws.amazon.com/cdk/
- **CloudFront Documentation**: https://docs.aws.amazon.com/cloudfront/

---

**Deployment Completed**: $(date -u +"%Y-%m-%d %H:%M:%S UTC")
