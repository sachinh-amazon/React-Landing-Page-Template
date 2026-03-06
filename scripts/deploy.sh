#!/bin/bash

# Deployment script for React Landing Page Template
# Deployment ID: React-Landing-Page-Template-1772804835
# This script builds the frontend, deploys infrastructure with CDK, and uploads content to S3

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
DEPLOYMENT_ID="React-Landing-Page-Template-1772804835"
STACK_NAME="ReactLandingPageTemplate1772804835Stack"
AWS_REGION="${AWS_REGION:-us-east-1}"
AWS_ACCOUNT="${AWS_ACCOUNT:-891377019637}"

echo -e "${BLUE}=================================${NC}"
echo -e "${BLUE}React Landing Page Deployment${NC}"
echo -e "${BLUE}=================================${NC}"
echo -e "Deployment ID: ${GREEN}${DEPLOYMENT_ID}${NC}"
echo -e "Stack Name: ${GREEN}${STACK_NAME}${NC}"
echo -e "AWS Region: ${GREEN}${AWS_REGION}${NC}"
echo -e "AWS Account: ${GREEN}${AWS_ACCOUNT}${NC}"
echo ""

# Step 1: Check prerequisites
echo -e "${YELLOW}[1/6] Checking prerequisites...${NC}"
command -v node >/dev/null 2>&1 || { echo -e "${RED}Error: Node.js is not installed${NC}"; exit 1; }
command -v npm >/dev/null 2>&1 || { echo -e "${RED}Error: npm is not installed${NC}"; exit 1; }
command -v aws >/dev/null 2>&1 || { echo -e "${RED}Error: AWS CLI is not installed${NC}"; exit 1; }

echo -e "${GREEN}✓ Node.js version: $(node --version)${NC}"
echo -e "${GREEN}✓ npm version: $(npm --version)${NC}"
echo -e "${GREEN}✓ AWS CLI version: $(aws --version 2>&1 | cut -d' ' -f1)${NC}"
echo ""

# Step 2: Install frontend dependencies
echo -e "${YELLOW}[2/6] Installing frontend dependencies...${NC}"
if [ ! -d "node_modules" ]; then
    npm install
    echo -e "${GREEN}✓ Frontend dependencies installed${NC}"
else
    echo -e "${GREEN}✓ Frontend dependencies already installed${NC}"
fi
echo ""

# Step 3: Build frontend application
echo -e "${YELLOW}[3/6] Building frontend application...${NC}"
npm run build
if [ ! -d "build" ]; then
    echo -e "${RED}Error: Build directory not created${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Frontend build completed (output: build/)${NC}"
echo ""

# Step 4: Install CDK dependencies
echo -e "${YELLOW}[4/6] Installing CDK dependencies...${NC}"
cd infra
if [ ! -d "node_modules" ]; then
    npm install
    echo -e "${GREEN}✓ CDK dependencies installed${NC}"
else
    echo -e "${GREEN}✓ CDK dependencies already installed${NC}"
fi
cd ..
echo ""

# Step 5: Bootstrap CDK (if needed)
echo -e "${YELLOW}[5/6] Bootstrapping CDK environment...${NC}"
cd infra
npx cdk bootstrap aws://${AWS_ACCOUNT}/${AWS_REGION} 2>&1 | tee /tmp/cdk-bootstrap.log
if grep -q "Environment aws://${AWS_ACCOUNT}/${AWS_REGION} bootstrapped" /tmp/cdk-bootstrap.log || \
   grep -q "already bootstrapped" /tmp/cdk-bootstrap.log || \
   grep -q "has been successfully bootstrapped" /tmp/cdk-bootstrap.log; then
    echo -e "${GREEN}✓ CDK environment ready${NC}"
else
    echo -e "${YELLOW}⚠ CDK bootstrap may have issues, but continuing...${NC}"
fi
cd ..
echo ""

# Step 6: Deploy CDK stack
echo -e "${YELLOW}[6/6] Deploying CDK stack...${NC}"
cd infra
npx cdk deploy ${STACK_NAME} --require-approval never --outputs-file ../cdk-outputs.json
cd ..
echo -e "${GREEN}✓ CDK stack deployed successfully${NC}"
echo ""

# Extract outputs from CDK
if [ -f "cdk-outputs.json" ]; then
    echo -e "${BLUE}==================================${NC}"
    echo -e "${BLUE}Deployment Outputs${NC}"
    echo -e "${BLUE}==================================${NC}"
    
    DISTRIBUTION_URL=$(cat cdk-outputs.json | grep -o '"DistributionUrl":"[^"]*"' | cut -d'"' -f4)
    BUCKET_NAME=$(cat cdk-outputs.json | grep -o '"BucketName":"[^"]*"' | cut -d'"' -f4)
    DISTRIBUTION_ID=$(cat cdk-outputs.json | grep -o '"DistributionId":"[^"]*"' | cut -d'"' -f4)
    
    if [ -n "$DISTRIBUTION_URL" ]; then
        echo -e "${GREEN}CloudFront URL: ${DISTRIBUTION_URL}${NC}"
    fi
    
    if [ -n "$BUCKET_NAME" ]; then
        echo -e "${GREEN}S3 Bucket: ${BUCKET_NAME}${NC}"
    fi
    
    if [ -n "$DISTRIBUTION_ID" ]; then
        echo -e "${GREEN}Distribution ID: ${DISTRIBUTION_ID}${NC}"
    fi
    
    echo ""
    
    # Upload build files to S3
    if [ -n "$BUCKET_NAME" ] && [ -d "build" ]; then
        echo -e "${YELLOW}Uploading build files to S3...${NC}"
        aws s3 sync build/ s3://${BUCKET_NAME}/ --delete --region ${AWS_REGION}
        echo -e "${GREEN}✓ Build files uploaded to S3${NC}"
        echo ""
        
        # Invalidate CloudFront cache
        if [ -n "$DISTRIBUTION_ID" ]; then
            echo -e "${YELLOW}Invalidating CloudFront cache...${NC}"
            aws cloudfront create-invalidation --distribution-id ${DISTRIBUTION_ID} --paths "/*" --region ${AWS_REGION} > /dev/null
            echo -e "${GREEN}✓ CloudFront cache invalidation started${NC}"
            echo ""
        fi
    fi
    
    echo -e "${BLUE}==================================${NC}"
    echo -e "${GREEN}✓ Deployment completed successfully!${NC}"
    echo -e "${BLUE}==================================${NC}"
    
    if [ -n "$DISTRIBUTION_URL" ]; then
        echo -e "\n${GREEN}Your application is available at:${NC}"
        echo -e "${BLUE}${DISTRIBUTION_URL}${NC}\n"
        echo -e "${YELLOW}Note: CloudFront distribution may take 5-10 minutes to fully propagate.${NC}"
    fi
else
    echo -e "${RED}Error: CDK outputs file not found${NC}"
    exit 1
fi
