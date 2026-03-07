# Deployment Scripts

## deploy.sh

Automated deployment script for the React Landing Page application to AWS.

### Prerequisites

1. **AWS CLI** installed and configured
   ```bash
   aws configure
   ```

2. **Node.js** (v14+) and npm installed

3. **AWS Credentials** with permissions for:
   - S3 (create buckets, upload files)
   - CloudFront (create distributions, invalidate cache)
   - CloudFormation (create/update stacks)
   - IAM (create roles and policies)

### Usage

#### Basic Deployment
```bash
./scripts/deploy.sh
```

#### Custom Deployment ID
```bash
DEPLOYMENT_ID=my-custom-id ./scripts/deploy.sh
```

#### Custom AWS Region
```bash
AWS_REGION=us-west-2 ./scripts/deploy.sh
```

#### Combined Options
```bash
DEPLOYMENT_ID=my-app AWS_REGION=eu-west-1 ./scripts/deploy.sh
```

### What the Script Does

The deployment script performs the following steps:

1. **Check AWS Credentials** ✓
   - Verifies AWS CLI is configured
   - Displays the AWS account being used

2. **Install Frontend Dependencies** ✓
   - Runs `npm install` if node_modules doesn't exist
   - Skips if dependencies are already installed

3. **Build React Application** ✓
   - Runs `npm run build`
   - Creates optimized production build
   - Verifies build directory was created

4. **Install CDK Dependencies** ✓
   - Installs CDK packages in `infra/` directory
   - Skips if already installed

5. **Bootstrap CDK Environment** ✓
   - Checks if CDK is already bootstrapped
   - Runs `cdk bootstrap` if this is the first deployment
   - Creates S3 bucket and resources needed by CDK

6. **Deploy CDK Stack** ✓
   - Deploys the CloudFormation stack
   - Creates S3 bucket, CloudFront distribution, OAI, etc.
   - Saves outputs to `cdk-outputs.json`
   - Uploads build files to S3 with cache headers
   - Invalidates CloudFront cache

### Outputs

After successful deployment, the script displays:

- **CloudFront URL**: Public URL of your deployed application
- **S3 Bucket Name**: Where your build files are stored
- **Distribution ID**: CloudFront distribution identifier

Example output:
```
========================================
  Deployment Outputs
========================================
CloudFront URL: https://d1234567890abc.cloudfront.net
S3 Bucket: react-landing-page-react-landing-page-template-1772882160
Distribution ID: E1234567890ABC
```

### Cache Strategy

The script applies smart caching:

- **Static Assets** (JS, CSS, images): `max-age=31536000,immutable` (1 year)
- **index.html**: `max-age=0,must-revalidate` (always check for updates)

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `DEPLOYMENT_ID` | `React-Landing-Page-Template-1772882160` | Unique identifier for resources |
| `AWS_REGION` | `us-east-1` | AWS region for deployment |

### Stack Name

The CloudFormation stack name is generated as:
```
FrontendStack-${DEPLOYMENT_ID}
```

Default: `FrontendStack-React-Landing-Page-Template-1772882160`

### Troubleshooting

#### AWS Credentials Not Configured
```
Error: AWS credentials not configured
```
**Solution**: Run `aws configure` and enter your credentials

#### Build Directory Not Created
```
Error: Build directory not created
```
**Solution**: Check that `npm run build` completes successfully

#### CDK Bootstrap Failed
```
Error: CDK bootstrap failed
```
**Solution**: Ensure your AWS credentials have sufficient permissions

#### CloudFront Invalidation Takes Time
- Cache invalidation can take 5-15 minutes to propagate
- Check status: `aws cloudfront get-invalidation --id <INVALIDATION_ID> --distribution-id <DISTRIBUTION_ID>`

### Manual Commands

If you need to run steps individually:

```bash
# Build frontend
npm run build

# Install CDK dependencies
cd infra && npm install && cd ..

# Bootstrap CDK
cd infra && npx cdk bootstrap && cd ..

# Deploy stack
cd infra && npx cdk deploy --require-approval never && cd ..

# Upload to S3
aws s3 sync build/ s3://BUCKET_NAME/ --delete

# Invalidate cache
aws cloudfront create-invalidation --distribution-id DISTRIBUTION_ID --paths "/*"
```

### Cleanup

To destroy the deployment:

```bash
cd infra
npx cdk destroy FrontendStack-React-Landing-Page-Template-1772882160
```

**Warning**: This will delete the S3 bucket and CloudFront distribution.

### Security Notes

- S3 bucket is **not publicly accessible** (secured via Origin Access Identity)
- All traffic is served over **HTTPS** (HTTP redirects to HTTPS)
- Bucket has **encryption at rest** enabled
- CloudFront uses **secure protocols only** (TLSv1.2+)

### Cost Considerations

AWS resources created:
- **S3 Bucket**: Pay for storage and requests
- **CloudFront Distribution**: Pay for data transfer
- **CloudFormation**: Free (but resources it creates have costs)

Typical cost: $1-5/month for low traffic sites

### Script Exit Codes

- `0`: Successful deployment
- `1`: Error during deployment (check error message)

The script uses `set -e` to exit immediately on any error.
