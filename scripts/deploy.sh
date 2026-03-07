#!/bin/bash
set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Deployment Configuration
DEPLOYMENT_ID="${DEPLOYMENT_ID:-React-Landing-Page-Template-1772882160}"
STACK_NAME="FrontendStack-${DEPLOYMENT_ID}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Frontend Deployment Script${NC}"
echo -e "${BLUE}========================================${NC}"
echo -e "${GREEN}Deployment ID:${NC} ${DEPLOYMENT_ID}"
echo -e "${GREEN}Stack Name:${NC} ${STACK_NAME}"
echo -e "${GREEN}Region:${NC} ${REGION}"
echo ""

# Step 1: Check AWS credentials
echo -e "${YELLOW}[1/6] Checking AWS credentials...${NC}"
if ! aws sts get-caller-identity > /dev/null 2>&1; then
    echo -e "${RED}Error: AWS credentials not configured${NC}"
    echo "Please run: aws configure"
    exit 1
fi
AWS_ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
echo -e "${GREEN}✓ Using AWS Account: ${AWS_ACCOUNT}${NC}"
echo ""

# Step 2: Install frontend dependencies
echo -e "${YELLOW}[2/6] Installing frontend dependencies...${NC}"
if [ ! -d "node_modules" ]; then
    npm install
else
    echo -e "${GREEN}✓ Dependencies already installed${NC}"
fi
echo ""

# Step 3: Build the React application
echo -e "${YELLOW}[3/6] Building React application...${NC}"
npm run build
if [ ! -d "build" ]; then
    echo -e "${RED}Error: Build directory not created${NC}"
    exit 1
fi
BUILD_SIZE=$(du -sh build | cut -f1)
echo -e "${GREEN}✓ Build completed (Size: ${BUILD_SIZE})${NC}"
echo ""

# Step 4: Install CDK dependencies
echo -e "${YELLOW}[4/6] Installing CDK dependencies...${NC}"
cd infra
if [ ! -d "node_modules" ]; then
    npm install
else
    echo -e "${GREEN}✓ CDK dependencies already installed${NC}"
fi
cd ..
echo ""

# Step 5: Bootstrap CDK (if needed)
echo -e "${YELLOW}[5/6] Bootstrapping CDK environment...${NC}"
cd infra
if ! aws cloudformation describe-stacks --stack-name CDKToolkit --region ${REGION} > /dev/null 2>&1; then
    echo "Bootstrapping CDK for the first time..."
    npx cdk bootstrap aws://${AWS_ACCOUNT}/${REGION}
else
    echo -e "${GREEN}✓ CDK already bootstrapped${NC}"
fi
cd ..
echo ""

# Step 6: Deploy CDK stack
echo -e "${YELLOW}[6/6] Deploying CDK stack...${NC}"
cd infra
npx cdk deploy ${STACK_NAME} --require-approval never --outputs-file ../cdk-outputs.json
cd ..
echo ""

# Extract outputs
if [ -f "cdk-outputs.json" ]; then
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}  Deployment Outputs${NC}"
    echo -e "${BLUE}========================================${NC}"
    
    DISTRIBUTION_URL=$(cat cdk-outputs.json | jq -r ".[\"${STACK_NAME}\"].DistributionUrl // empty")
    BUCKET_NAME=$(cat cdk-outputs.json | jq -r ".[\"${STACK_NAME}\"].BucketName // empty")
    DISTRIBUTION_ID=$(cat cdk-outputs.json | jq -r ".[\"${STACK_NAME}\"].DistributionId // empty")
    
    if [ -n "$DISTRIBUTION_URL" ]; then
        echo -e "${GREEN}CloudFront URL:${NC} ${DISTRIBUTION_URL}"
    fi
    if [ -n "$BUCKET_NAME" ]; then
        echo -e "${GREEN}S3 Bucket:${NC} ${BUCKET_NAME}"
    fi
    if [ -n "$DISTRIBUTION_ID" ]; then
        echo -e "${GREEN}Distribution ID:${NC} ${DISTRIBUTION_ID}"
    fi
    echo ""
    
    # Upload build to S3
    if [ -n "$BUCKET_NAME" ]; then
        echo -e "${YELLOW}Uploading build to S3...${NC}"
        aws s3 sync build/ s3://${BUCKET_NAME}/ --delete --cache-control "public,max-age=31536000,immutable" --exclude "index.html"
        aws s3 cp build/index.html s3://${BUCKET_NAME}/index.html --cache-control "public,max-age=0,must-revalidate"
        echo -e "${GREEN}✓ Build uploaded to S3${NC}"
        echo ""
    fi
    
    # Invalidate CloudFront cache
    if [ -n "$DISTRIBUTION_ID" ]; then
        echo -e "${YELLOW}Invalidating CloudFront cache...${NC}"
        INVALIDATION_ID=$(aws cloudfront create-invalidation --distribution-id ${DISTRIBUTION_ID} --paths "/*" --query 'Invalidation.Id' --output text)
        echo -e "${GREEN}✓ Cache invalidation created: ${INVALIDATION_ID}${NC}"
        echo ""
    fi
    
    echo -e "${BLUE}========================================${NC}"
    echo -e "${GREEN}✓ Deployment Complete!${NC}"
    echo -e "${BLUE}========================================${NC}"
    
    if [ -n "$DISTRIBUTION_URL" ]; then
        echo -e "${GREEN}Your application is available at:${NC}"
        echo -e "${BLUE}${DISTRIBUTION_URL}${NC}"
    fi
    echo ""
else
    echo -e "${RED}Warning: cdk-outputs.json not found${NC}"
fi
