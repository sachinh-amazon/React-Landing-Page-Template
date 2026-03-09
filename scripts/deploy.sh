#!/bin/bash
set -e

# Deployment script for React-Landing-Page-Template
# This script builds the React app, bootstraps CDK, and deploys infrastructure

DEPLOYMENT_ID="React-Landing-Page-Template-1773064041"
STACK_NAME="FrontendStack-${DEPLOYMENT_ID}"

echo "========================================="
echo "Frontend Deployment Script"
echo "========================================="
echo "Deployment ID: ${DEPLOYMENT_ID}"
echo "Stack Name: ${STACK_NAME}"
echo "========================================="
echo ""

# Check prerequisites
echo "Step 1: Checking prerequisites..."
if ! command -v node &> /dev/null; then
    echo "❌ Error: Node.js is not installed"
    exit 1
fi

if ! command -v npm &> /dev/null; then
    echo "❌ Error: npm is not installed"
    exit 1
fi

if ! command -v aws &> /dev/null; then
    echo "❌ Error: AWS CLI is not installed"
    exit 1
fi

echo "✅ Node.js: $(node --version)"
echo "✅ npm: $(npm --version)"
echo "✅ AWS CLI: $(aws --version | cut -d' ' -f1)"
echo ""

# Check AWS credentials
echo "Step 2: Checking AWS credentials..."
if ! aws sts get-caller-identity &> /dev/null; then
    echo "❌ Error: AWS credentials not configured"
    echo "Please run: aws configure"
    exit 1
fi

AWS_ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
AWS_REGION=$(aws configure get region || echo "us-east-1")
echo "✅ AWS Account: ${AWS_ACCOUNT}"
echo "✅ AWS Region: ${AWS_REGION}"
echo ""

# Build React application
echo "Step 3: Building React application..."
if [ ! -f "package.json" ]; then
    echo "❌ Error: package.json not found"
    exit 1
fi

# Install dependencies if needed
if [ ! -d "node_modules" ]; then
    echo "Installing dependencies..."
    npm install
fi

# Build the app
echo "Running build command..."
npm run build

if [ ! -d "build" ]; then
    echo "❌ Error: Build directory not created"
    exit 1
fi

echo "✅ React app built successfully"
echo "   Build output: $(du -sh build | cut -f1)"
echo ""

# Bootstrap CDK (if needed)
echo "Step 4: Bootstrapping CDK..."
cd infra

# Install CDK dependencies
if [ ! -d "node_modules" ]; then
    echo "Installing CDK dependencies..."
    npm install
fi

# Check if CDK is already bootstrapped
if aws cloudformation describe-stacks --stack-name CDKToolkit --region ${AWS_REGION} &> /dev/null; then
    echo "✅ CDK already bootstrapped in ${AWS_REGION}"
else
    echo "Bootstrapping CDK for the first time..."
    npx cdk bootstrap aws://${AWS_ACCOUNT}/${AWS_REGION}
    echo "✅ CDK bootstrapped successfully"
fi
echo ""

# Deploy CDK stack
echo "Step 5: Deploying CDK stack..."
echo "Stack: ${STACK_NAME}"

export DEPLOYMENT_ID="${DEPLOYMENT_ID}"
npx cdk deploy --require-approval never --outputs-file ../cdk-outputs.json

if [ $? -ne 0 ]; then
    echo "❌ Error: CDK deployment failed"
    exit 1
fi

echo "✅ CDK stack deployed successfully"
echo ""

# Go back to root
cd ..

# Extract outputs
echo "Step 6: Extracting stack outputs..."
if [ ! -f "cdk-outputs.json" ]; then
    echo "⚠️  Warning: cdk-outputs.json not found"
else
    BUCKET_NAME=$(cat cdk-outputs.json | grep -o '"BucketName"[^"]*"[^"]*"' | cut -d'"' -f4 || echo "")
    DISTRIBUTION_ID=$(cat cdk-outputs.json | grep -o '"DistributionId"[^"]*"[^"]*"' | cut -d'"' -f4 || echo "")
    WEBSITE_URL=$(cat cdk-outputs.json | grep -o '"WebsiteURL"[^"]*"[^"]*"' | cut -d'"' -f4 || echo "")
    
    if [ -n "${BUCKET_NAME}" ]; then
        echo "✅ S3 Bucket: ${BUCKET_NAME}"
    fi
    
    if [ -n "${DISTRIBUTION_ID}" ]; then
        echo "✅ CloudFront Distribution: ${DISTRIBUTION_ID}"
    fi
    
    if [ -n "${WEBSITE_URL}" ]; then
        echo "✅ Website URL: ${WEBSITE_URL}"
    fi
fi
echo ""

# Upload build files to S3
echo "Step 7: Uploading build files to S3..."
if [ -z "${BUCKET_NAME}" ]; then
    echo "❌ Error: Bucket name not found in outputs"
    exit 1
fi

aws s3 sync build/ s3://${BUCKET_NAME}/ \
    --delete \
    --cache-control "public,max-age=31536000,immutable" \
    --exclude "*.html" \
    --exclude "asset-manifest.json" \
    --exclude "manifest.json"

# Upload HTML files with shorter cache (for updates)
aws s3 sync build/ s3://${BUCKET_NAME}/ \
    --exclude "*" \
    --include "*.html" \
    --cache-control "public,max-age=0,must-revalidate"

# Upload JSON files with shorter cache
aws s3 sync build/ s3://${BUCKET_NAME}/ \
    --exclude "*" \
    --include "*.json" \
    --cache-control "public,max-age=0,must-revalidate"

echo "✅ Files uploaded to S3"
echo ""

# Invalidate CloudFront cache
echo "Step 8: Invalidating CloudFront cache..."
if [ -z "${DISTRIBUTION_ID}" ]; then
    echo "⚠️  Warning: Distribution ID not found, skipping cache invalidation"
else
    INVALIDATION_ID=$(aws cloudfront create-invalidation \
        --distribution-id ${DISTRIBUTION_ID} \
        --paths "/*" \
        --query 'Invalidation.Id' \
        --output text)
    
    echo "✅ Cache invalidation created: ${INVALIDATION_ID}"
    echo "   Status: In progress (may take 1-2 minutes)"
fi
echo ""

# Final summary
echo "========================================="
echo "✅ DEPLOYMENT COMPLETE"
echo "========================================="
echo ""
if [ -n "${WEBSITE_URL}" ]; then
    echo "🌐 Your website is now live at:"
    echo "   ${WEBSITE_URL}"
    echo ""
fi
echo "Stack: ${STACK_NAME}"
echo "Region: ${AWS_REGION}"
echo ""
echo "To view CloudFormation stack:"
echo "  aws cloudformation describe-stacks --stack-name ${STACK_NAME} --region ${AWS_REGION}"
echo ""
echo "To destroy the stack:"
echo "  cd infra && DEPLOYMENT_ID=${DEPLOYMENT_ID} npx cdk destroy"
echo "========================================="

