#!/bin/bash

# Deployment script for React Landing Page Template
# Deployment ID: React-Landing-Page-Template-1772873600

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Deployment configuration
DEPLOYMENT_ID="React-Landing-Page-Template-1772873600"
STACK_NAME="${DEPLOYMENT_ID}-Stack"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║          React Landing Page Template - Deployment Script            ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BLUE}Deployment ID:${NC} ${DEPLOYMENT_ID}"
echo -e "${BLUE}Stack Name:${NC}    ${STACK_NAME}"
echo -e "${BLUE}Region:${NC}        ${REGION}"
echo ""

# Function to print section headers
print_section() {
    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE} $1${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════════════${NC}"
    echo ""
}

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Step 1: Check prerequisites
print_section "Step 1: Checking Prerequisites"

echo -e "${YELLOW}Checking required tools...${NC}"

if ! command_exists node; then
    echo -e "${RED}✗ Node.js is not installed${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Node.js: $(node --version)${NC}"

if ! command_exists npm; then
    echo -e "${RED}✗ npm is not installed${NC}"
    exit 1
fi
echo -e "${GREEN}✓ npm: $(npm --version)${NC}"

if ! command_exists yarn; then
    echo -e "${YELLOW}⚠ yarn is not installed, using npm instead${NC}"
    PACKAGE_MANAGER="npm"
else
    echo -e "${GREEN}✓ yarn: $(yarn --version)${NC}"
    PACKAGE_MANAGER="yarn"
fi

if ! command_exists aws; then
    echo -e "${RED}✗ AWS CLI is not installed${NC}"
    exit 1
fi
echo -e "${GREEN}✓ AWS CLI: $(aws --version 2>&1 | head -n1)${NC}"

# Check AWS credentials
if ! aws sts get-caller-identity >/dev/null 2>&1; then
    echo -e "${RED}✗ AWS credentials are not configured${NC}"
    exit 1
fi
AWS_ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
echo -e "${GREEN}✓ AWS Account: ${AWS_ACCOUNT}${NC}"

# Step 2: Install frontend dependencies
print_section "Step 2: Installing Frontend Dependencies"

if [ ! -d "node_modules" ]; then
    echo -e "${YELLOW}Installing frontend dependencies...${NC}"
    if [ "$PACKAGE_MANAGER" = "yarn" ]; then
        yarn install
    else
        npm install
    fi
    echo -e "${GREEN}✓ Frontend dependencies installed${NC}"
else
    echo -e "${GREEN}✓ Dependencies already installed${NC}"
fi

# Step 3: Build React application
print_section "Step 3: Building React Application"

echo -e "${YELLOW}Building production bundle...${NC}"
if [ "$PACKAGE_MANAGER" = "yarn" ]; then
    yarn build
else
    npm run build
fi

if [ ! -d "build" ]; then
    echo -e "${RED}✗ Build failed - build directory not found${NC}"
    exit 1
fi

BUILD_SIZE=$(du -sh build | cut -f1)
echo -e "${GREEN}✓ Build completed successfully${NC}"
echo -e "${GREEN}  Build size: ${BUILD_SIZE}${NC}"

# Step 4: Install CDK dependencies
print_section "Step 4: Installing CDK Dependencies"

cd infra

if [ ! -d "node_modules" ]; then
    echo -e "${YELLOW}Installing CDK dependencies...${NC}"
    npm install
    echo -e "${GREEN}✓ CDK dependencies installed${NC}"
else
    echo -e "${GREEN}✓ CDK dependencies already installed${NC}"
fi

# Step 5: Bootstrap CDK (if needed)
print_section "Step 5: Bootstrapping CDK Environment"

echo -e "${YELLOW}Checking if CDK bootstrap is needed...${NC}"

# Check if bootstrap stack exists
if aws cloudformation describe-stacks --stack-name CDKToolkit --region ${REGION} >/dev/null 2>&1; then
    echo -e "${GREEN}✓ CDK already bootstrapped in ${REGION}${NC}"
else
    echo -e "${YELLOW}Bootstrapping CDK in ${REGION}...${NC}"
    npx cdk bootstrap aws://${AWS_ACCOUNT}/${REGION}
    echo -e "${GREEN}✓ CDK bootstrapped successfully${NC}"
fi

# Step 6: Synthesize CloudFormation template
print_section "Step 6: Synthesizing CloudFormation Template"

echo -e "${YELLOW}Generating CloudFormation template...${NC}"
npx cdk synth

if [ ! -f "cdk.out/${STACK_NAME}.template.json" ]; then
    echo -e "${RED}✗ CloudFormation template not found${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Template synthesized successfully${NC}"

# Step 7: Deploy CDK stack
print_section "Step 7: Deploying CDK Stack"

echo -e "${YELLOW}Deploying stack: ${STACK_NAME}...${NC}"
echo -e "${YELLOW}This may take 5-10 minutes...${NC}"
echo ""

npx cdk deploy --require-approval never --outputs-file ../cdk-outputs.json

if [ $? -ne 0 ]; then
    echo -e "${RED}✗ CDK deployment failed${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Stack deployed successfully${NC}"

cd ..

# Step 8: Extract outputs
print_section "Step 8: Extracting Stack Outputs"

if [ ! -f "cdk-outputs.json" ]; then
    echo -e "${RED}✗ CDK outputs file not found${NC}"
    exit 1
fi

DISTRIBUTION_URL=$(jq -r ".\"${STACK_NAME}\".DistributionUrl" cdk-outputs.json)
DISTRIBUTION_ID=$(jq -r ".\"${STACK_NAME}\".DistributionId" cdk-outputs.json)
BUCKET_NAME=$(jq -r ".\"${STACK_NAME}\".BucketName" cdk-outputs.json)

echo -e "${GREEN}✓ Distribution URL: ${DISTRIBUTION_URL}${NC}"
echo -e "${GREEN}✓ Distribution ID: ${DISTRIBUTION_ID}${NC}"
echo -e "${GREEN}✓ Bucket Name: ${BUCKET_NAME}${NC}"

# Step 9: Upload build artifacts to S3
print_section "Step 9: Uploading Build Artifacts to S3"

echo -e "${YELLOW}Syncing build directory to S3...${NC}"
aws s3 sync build/ s3://${BUCKET_NAME}/ --delete --cache-control "public, max-age=31536000, immutable" --exclude "index.html" --exclude "asset-manifest.json" --exclude "manifest.json"

# Upload index.html and manifests with no-cache
echo -e "${YELLOW}Uploading HTML and manifest files with no-cache...${NC}"
aws s3 cp build/index.html s3://${BUCKET_NAME}/index.html --cache-control "public, max-age=0, must-revalidate"
if [ -f "build/asset-manifest.json" ]; then
    aws s3 cp build/asset-manifest.json s3://${BUCKET_NAME}/asset-manifest.json --cache-control "public, max-age=0, must-revalidate"
fi
if [ -f "build/manifest.json" ]; then
    aws s3 cp build/manifest.json s3://${BUCKET_NAME}/manifest.json --cache-control "public, max-age=0, must-revalidate"
fi

echo -e "${GREEN}✓ Build artifacts uploaded to S3${NC}"

# Step 10: Create CloudFront invalidation
print_section "Step 10: Creating CloudFront Invalidation"

echo -e "${YELLOW}Invalidating CloudFront cache...${NC}"
INVALIDATION_ID=$(aws cloudfront create-invalidation \
    --distribution-id ${DISTRIBUTION_ID} \
    --paths "/*" \
    --query 'Invalidation.Id' \
    --output text)

echo -e "${GREEN}✓ Invalidation created: ${INVALIDATION_ID}${NC}"
echo -e "${YELLOW}  Invalidation may take 1-3 minutes to complete${NC}"

# Final summary
print_section "✅ Deployment Complete!"

echo -e "${GREEN}Your application has been successfully deployed!${NC}"
echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}  🌐 Application URL${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "  ${GREEN}${DISTRIBUTION_URL}${NC}"
echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "${YELLOW}📝 Deployment Information:${NC}"
echo -e "  Stack Name:      ${STACK_NAME}"
echo -e "  Distribution ID: ${DISTRIBUTION_ID}"
echo -e "  S3 Bucket:       ${BUCKET_NAME}"
echo -e "  Region:          ${REGION}"
echo ""
echo -e "${YELLOW}⏱️  Note:${NC} The CloudFront invalidation is in progress."
echo -e "    It may take 1-3 minutes for changes to propagate globally."
echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Save deployment info
cat > deployment-info.txt << DEPLOY_INFO
Deployment Information
======================

Deployment Date: $(date)
Deployment ID: ${DEPLOYMENT_ID}
Stack Name: ${STACK_NAME}
Region: ${REGION}

AWS Resources:
- CloudFront Distribution: ${DISTRIBUTION_ID}
- S3 Bucket: ${BUCKET_NAME}
- Application URL: ${DISTRIBUTION_URL}

Invalidation: ${INVALIDATION_ID}

To update the application:
1. Make changes to the code
2. Run: ./scripts/deploy.sh

To destroy the stack:
1. cd infra
2. npx cdk destroy
DEPLOY_INFO

echo -e "${GREEN}✓ Deployment information saved to deployment-info.txt${NC}"
echo ""
