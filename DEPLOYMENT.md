# Deployment Documentation

## 🚀 Live Deployment

**Website URL:** https://d3vs9h9m1qta3i.cloudfront.net

The React Landing Page Template has been successfully deployed to AWS using CloudFront CDN and S3 for static hosting.

---

## 📊 Deployment Details

### Stack Information
- **Stack Name:** `FrontendStack-React-Landing-Page-Template-1772813661`
- **Deployment ID:** `React-Landing-Page-Template-1772813661`
- **Region:** `eu-west-1` (Ireland)
- **Status:** `CREATE_COMPLETE`
- **Created:** 2026-03-06 16:29:27 UTC

### AWS Resources

#### CloudFront Distribution
- **Distribution ID:** `E1RIS7UCJ1RPHH`
- **URL:** `https://d3vs9h9m1qta3i.cloudfront.net`
- **Status:** `Deployed`
- **Features:**
  - Global CDN with edge caching
  - HTTPS enabled by default
  - SPA routing support (CloudFront Function)
  - Origin Access Identity for secure S3 access

#### S3 Bucket
- **Bucket Name:** `frontend-react-landing-page-template-1772813661`
- **Files Deployed:** 92 files
- **Build Size:** ~3.3 MB
- **Access:** Private (CloudFront only)

#### Other Resources
- CloudFront Origin Access Identity
- CloudFront Function (SPA routing)
- Lambda Functions (deployment automation)
- IAM Roles and Policies
- S3 Bucket Policy
- Log Groups

---

## 🛠️ Quick Commands

### View Stack Status
```bash
aws cloudformation describe-stacks \
  --stack-name FrontendStack-React-Landing-Page-Template-1772813661 \
  --region eu-west-1 \
  --query 'Stacks[0].StackStatus'
```

### View Stack Outputs
```bash
aws cloudformation describe-stacks \
  --stack-name FrontendStack-React-Landing-Page-Template-1772813661 \
  --region eu-west-1 \
  --query 'Stacks[0].Outputs'
```

### View CloudFront Distribution
```bash
aws cloudfront get-distribution \
  --id E1RIS7UCJ1RPHH \
  --region eu-west-1
```

### List S3 Bucket Contents
```bash
aws s3 ls s3://frontend-react-landing-page-template-1772813661/ \
  --recursive \
  --region eu-west-1
```

### Invalidate CloudFront Cache
```bash
aws cloudfront create-invalidation \
  --distribution-id E1RIS7UCJ1RPHH \
  --paths "/*"
```

---

## 🔄 Redeploy Application

To redeploy after making changes:

```bash
# 1. Make your code changes
# 2. Rebuild the application
npm run build

# 3. Redeploy using CDK
cd infra
npx cdk deploy --require-approval never \
  -c deploymentId=React-Landing-Page-Template-1772813661
```

---

## 🗑️ Delete Deployment

To tear down all AWS resources:

```bash
cd infra
npx cdk destroy --require-approval never \
  -c deploymentId=React-Landing-Page-Template-1772813661
```

**Note:** This will:
- Delete the CloudFront distribution
- Empty and delete the S3 bucket
- Remove all Lambda functions and IAM roles
- Delete the CloudFormation stack

---

## 📦 Stack Outputs

Complete outputs from the deployment:

```json
{
  "DeploymentId": "React-Landing-Page-Template-1772813661",
  "BuildOutputPath": "../build",
  "BucketName": "frontend-react-landing-page-template-1772813661",
  "DistributionUrl": "https://d3vs9h9m1qta3i.cloudfront.net",
  "DistributionId": "E1RIS7UCJ1RPHH"
}
```

These outputs are also available in `infra/cdk-outputs.json`.

---

## 🏗️ Infrastructure Details

### Architecture

```
┌─────────────┐
│   User      │
└──────┬──────┘
       │ HTTPS
       ▼
┌─────────────────────────────────┐
│   CloudFront Distribution       │
│   (E1RIS7UCJ1RPHH)             │
│                                 │
│   • Global CDN                  │
│   • HTTPS Certificate           │
│   • CloudFront Function         │
│     (SPA Routing)               │
└──────┬──────────────────────────┘
       │ Origin Access Identity
       ▼
┌─────────────────────────────────┐
│   S3 Bucket (Private)           │
│   frontend-react-landing-page-  │
│   template-1772813661           │
│                                 │
│   • 92 static files             │
│   • React build output          │
│   • Auto-cleanup enabled        │
└─────────────────────────────────┘
```

### CDK Stack

The infrastructure is defined in `infra/lib/frontend-stack.ts` using AWS CDK:

- **S3 Bucket:** Static website hosting with auto-deletion
- **CloudFront Distribution:** CDN with custom error responses
- **CloudFront Function:** Handles SPA routing (index.html fallback)
- **Bucket Deployment:** Automatic upload of build artifacts
- **Origin Access Identity:** Secure bucket access

---

## ✅ Validation

Stack validation completed successfully:
- ✅ Stack Status: CREATE_COMPLETE
- ✅ All Resources: 15/15 created
- ✅ CloudFront: Deployed
- ✅ S3 Bucket: 92 files uploaded
- ✅ Website: Accessible via HTTPS

---

## 📝 Build Information

- **Framework:** React 18.2.0
- **Build Command:** `npm run build`
- **Build Output:** `build/`
- **Main Bundle:** 49.79 kB (gzipped)
- **CSS Bundle:** 362 B (gzipped)

---

## 🔗 Useful Links

- **Live Website:** https://d3vs9h9m1qta3i.cloudfront.net
- **AWS Console (CloudFront):** https://console.aws.amazon.com/cloudfront/v3/home#/distributions/E1RIS7UCJ1RPHH
- **AWS Console (S3):** https://s3.console.aws.amazon.com/s3/buckets/frontend-react-landing-page-template-1772813661
- **AWS Console (CloudFormation):** https://eu-west-1.console.aws.amazon.com/cloudformation/home?region=eu-west-1#/stacks/stackinfo?stackId=FrontendStack-React-Landing-Page-Template-1772813661

---

## 📅 Deployment History

- **2026-03-06 16:29:27 UTC** - Initial deployment
- **2026-03-06 16:34:59 UTC** - Stack creation completed
- **Total Deployment Time:** 338.57 seconds (~5.6 minutes)

---

*Last Updated: 2026-03-06 16:36:26 UTC*
