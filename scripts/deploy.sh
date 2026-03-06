#!/bin/bash
set -e

# Deployment script for React-Landing-Page-Template-1772811642
# This script builds the React app and deploys it to AWS using CDK

echo "=========================================="
echo "Deployment Script"
echo "Project: React-Landing-Page-Template"
echo "Deployment ID: React-Landing-Page-Template-1772811642"
echo "=========================================="
echo ""

# Get the directory where this script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$( cd "$SCRIPT_DIR/.." && pwd )"

echo "📂 Project root: $PROJECT_ROOT"
echo ""

# Step 1: Check prerequisites
echo "🔍 Step 1/5: Checking prerequisites..."
echo "----------------------------------------"

# Check Node.js
if ! command -v node &> /dev/null; then
    echo "❌ Error: Node.js is not installed"
    exit 1
fi
echo "✅ Node.js: $(node --version)"

# Check npm/yarn
if command -v yarn &> /dev/null; then
    PKG_MANAGER="yarn"
    echo "✅ Yarn: $(yarn --version)"
elif command -v npm &> /dev/null; then
    PKG_MANAGER="npm"
    echo "✅ npm: $(npm --version)"
else
    echo "❌ Error: Neither npm nor yarn is installed"
    exit 1
fi

# Check AWS CLI
if ! command -v aws &> /dev/null; then
    echo "❌ Error: AWS CLI is not installed"
    exit 1
fi
echo "✅ AWS CLI: $(aws --version | cut -d' ' -f1)"

# Check CDK
if ! command -v cdk &> /dev/null && ! command -v npx &> /dev/null; then
    echo "❌ Error: CDK is not available (neither 'cdk' nor 'npx' found)"
    exit 1
fi
echo "✅ CDK: Available"

# Check AWS credentials
if ! aws sts get-caller-identity &> /dev/null; then
    echo "❌ Error: AWS credentials are not configured or invalid"
    exit 1
fi
AWS_ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
AWS_REGION=$(aws configure get region || echo "us-east-1")
echo "✅ AWS Account: $AWS_ACCOUNT"
echo "✅ AWS Region: $AWS_REGION"
echo ""

# Step 2: Install dependencies
echo "📦 Step 2/5: Installing dependencies..."
echo "----------------------------------------"
cd "$PROJECT_ROOT"

if [ "$PKG_MANAGER" = "yarn" ]; then
    if [ ! -d "node_modules" ]; then
        echo "Installing frontend dependencies with Yarn..."
        yarn install
    else
        echo "Frontend dependencies already installed"
    fi
else
    if [ ! -d "node_modules" ]; then
        echo "Installing frontend dependencies with npm..."
        npm install
    else
        echo "Frontend dependencies already installed"
    fi
fi

cd "$PROJECT_ROOT/infra"
if [ ! -d "node_modules" ]; then
    echo "Installing CDK dependencies..."
    npm install
else
    echo "CDK dependencies already installed"
fi
echo ""

# Step 3: Build React application
echo "🔨 Step 3/5: Building React application..."
echo "----------------------------------------"
cd "$PROJECT_ROOT"

if [ "$PKG_MANAGER" = "yarn" ]; then
    echo "Running: yarn build"
    yarn build
else
    echo "Running: npm run build"
    npm run build
fi

# Verify build directory exists
if [ ! -d "build" ]; then
    echo "❌ Error: Build directory not found after build"
    exit 1
fi

echo "✅ Build completed successfully"
echo "📊 Build size: $(du -sh build | cut -f1)"
echo ""

# Step 4: Bootstrap CDK (if needed)
echo "🚀 Step 4/5: Bootstrapping CDK..."
echo "----------------------------------------"
cd "$PROJECT_ROOT/infra"

# Check if CDK is already bootstrapped
BOOTSTRAP_STACK="CDKToolkit"
if aws cloudformation describe-stacks --stack-name $BOOTSTRAP_STACK --region $AWS_REGION &> /dev/null; then
    echo "✅ CDK already bootstrapped in $AWS_REGION"
else
    echo "Bootstrapping CDK in $AWS_REGION..."
    npx cdk bootstrap aws://$AWS_ACCOUNT/$AWS_REGION
    echo "✅ CDK bootstrap completed"
fi
echo ""

# Step 5: Deploy CDK stack
echo "☁️  Step 5/5: Deploying to AWS..."
echo "----------------------------------------"
cd "$PROJECT_ROOT/infra"

STACK_NAME="FrontendStack-React-Landing-Page-Template-1772811642"
echo "Stack name: $STACK_NAME"
echo ""
echo "Running: npx cdk deploy --require-approval never"
echo ""

npx cdk deploy --require-approval never

echo ""
echo "=========================================="
echo "✅ Deployment completed successfully!"
echo "=========================================="
echo ""

# Get stack outputs
echo "📋 Stack Outputs:"
echo "----------------------------------------"
DISTRIBUTION_URL=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --query 'Stacks[0].Outputs[?OutputKey==`DistributionUrl`].OutputValue' \
    --output text \
    --region $AWS_REGION 2>/dev/null || echo "")

DISTRIBUTION_ID=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --query 'Stacks[0].Outputs[?OutputKey==`DistributionId`].OutputValue' \
    --output text \
    --region $AWS_REGION 2>/dev/null || echo "")

BUCKET_NAME=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --query 'Stacks[0].Outputs[?OutputKey==`BucketName`].OutputValue' \
    --output text \
    --region $AWS_REGION 2>/dev/null || echo "")

if [ -n "$DISTRIBUTION_URL" ]; then
    echo "🌐 CloudFront URL: $DISTRIBUTION_URL"
fi

if [ -n "$DISTRIBUTION_ID" ]; then
    echo "🆔 Distribution ID: $DISTRIBUTION_ID"
fi

if [ -n "$BUCKET_NAME" ]; then
    echo "🪣 S3 Bucket: $BUCKET_NAME"
fi

echo ""
echo "🎉 Your application is now live!"
echo ""

if [ -n "$DISTRIBUTION_URL" ]; then
    echo "Visit your application at:"
    echo "  $DISTRIBUTION_URL"
    echo ""
fi

echo "ℹ️  Note: CloudFront distribution may take 15-20 minutes to fully deploy."
echo "ℹ️  You can check the status in the AWS Console."
echo ""
