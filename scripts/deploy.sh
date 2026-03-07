#!/bin/bash

##############################################################################
# Frontend Deployment Script
# 
# This script automates the deployment of a React application to AWS using:
# - S3 for static file storage
# - CloudFront for global CDN
# - AWS CDK for infrastructure as code
#
# Deployment ID: React-Landing-Page-Template-1772870286
##############################################################################

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Deployment configuration
DEPLOYMENT_ID="React-Landing-Page-Template-1772870286"
STACK_NAME="ReactLandingPageStack-${DEPLOYMENT_ID}"
BUCKET_NAME="react-landing-page-${DEPLOYMENT_ID,,}"  # lowercase
INFRA_DIR="infra"
BUILD_DIR="build"

##############################################################################
# Helper Functions
##############################################################################

log_info() {
    echo -e "${BLUE}ℹ ${NC}$1"
}

log_success() {
    echo -e "${GREEN}✓${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

log_error() {
    echo -e "${RED}✗${NC} $1"
}

log_section() {
    echo ""
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}"
}

check_command() {
    if ! command -v "$1" &> /dev/null; then
        log_error "$1 is not installed. Please install it first."
        exit 1
    fi
}

##############################################################################
# Step 1: Prerequisites Check
##############################################################################

check_prerequisites() {
    log_section "Checking Prerequisites"
    
    log_info "Checking required tools..."
    
    # Check Node.js
    if check_command node; then
        NODE_VERSION=$(node --version)
        log_success "Node.js installed: $NODE_VERSION"
    fi
    
    # Check npm
    if check_command npm; then
        NPM_VERSION=$(npm --version)
        log_success "npm installed: $NPM_VERSION"
    fi
    
    # Check AWS CLI
    if check_command aws; then
        AWS_VERSION=$(aws --version 2>&1 | cut -d' ' -f1)
        log_success "AWS CLI installed: $AWS_VERSION"
    fi
    
    # Check CDK
    if check_command cdk; then
        CDK_VERSION=$(cdk --version)
        log_success "AWS CDK installed: $CDK_VERSION"
    fi
    
    # Check AWS credentials
    log_info "Checking AWS credentials..."
    if aws sts get-caller-identity &> /dev/null; then
        AWS_ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
        AWS_REGION=$(aws configure get region || echo "us-east-1")
        log_success "AWS credentials configured"
        log_info "  Account: $AWS_ACCOUNT"
        log_info "  Region: $AWS_REGION"
    else
        log_error "AWS credentials not configured. Run 'aws configure' first."
        exit 1
    fi
}

##############################################################################
# Step 2: Install Dependencies
##############################################################################

install_dependencies() {
    log_section "Installing Dependencies"
    
    # Install root dependencies (React app)
    if [ -f "package.json" ]; then
        log_info "Installing React app dependencies..."
        npm install
        log_success "React app dependencies installed"
    fi
    
    # Install CDK dependencies
    if [ -d "$INFRA_DIR" ] && [ -f "$INFRA_DIR/package.json" ]; then
        log_info "Installing CDK dependencies..."
        cd "$INFRA_DIR"
        npm install
        cd ..
        log_success "CDK dependencies installed"
    fi
}

##############################################################################
# Step 3: Build React Application
##############################################################################

build_react_app() {
    log_section "Building React Application"
    
    log_info "Running production build..."
    npm run build
    
    if [ -d "$BUILD_DIR" ]; then
        BUILD_SIZE=$(du -sh "$BUILD_DIR" | cut -f1)
        FILE_COUNT=$(find "$BUILD_DIR" -type f | wc -l)
        log_success "React app built successfully"
        log_info "  Build directory: $BUILD_DIR"
        log_info "  Build size: $BUILD_SIZE"
        log_info "  Files: $FILE_COUNT"
    else
        log_error "Build directory not found: $BUILD_DIR"
        exit 1
    fi
}

##############################################################################
# Step 4: Build CDK Infrastructure
##############################################################################

build_cdk() {
    log_section "Building CDK Infrastructure"
    
    cd "$INFRA_DIR"
    
    log_info "Compiling TypeScript..."
    npm run build
    log_success "CDK TypeScript compiled"
    
    log_info "Running CDK tests..."
    npm test -- --passWithNoTests
    log_success "CDK tests passed"
    
    cd ..
}

##############################################################################
# Step 5: CDK Bootstrap (first-time only)
##############################################################################

bootstrap_cdk() {
    log_section "CDK Bootstrap"
    
    cd "$INFRA_DIR"
    
    log_info "Checking if CDK bootstrap is needed..."
    
    # Check if bootstrap stack exists
    if aws cloudformation describe-stacks --stack-name CDKToolkit &> /dev/null; then
        log_success "CDK already bootstrapped"
    else
        log_info "Bootstrapping CDK (first-time setup)..."
        npx cdk bootstrap
        log_success "CDK bootstrap completed"
    fi
    
    cd ..
}

##############################################################################
# Step 6: Synthesize CloudFormation Template
##############################################################################

synthesize_template() {
    log_section "Synthesizing CloudFormation Template"
    
    cd "$INFRA_DIR"
    
    log_info "Generating CloudFormation template..."
    npx cdk synth > /dev/null
    log_success "CloudFormation template synthesized"
    
    # Show template summary
    log_info "Stack resources:"
    npx cdk synth 2>&1 | grep -E "^  [A-Z][a-zA-Z0-9]+:" | head -10
    
    cd ..
}

##############################################################################
# Step 7: Deploy CDK Stack
##############################################################################

deploy_cdk_stack() {
    log_section "Deploying CDK Stack"
    
    cd "$INFRA_DIR"
    
    log_info "Deploying stack: $STACK_NAME"
    log_warning "This may take 5-10 minutes (CloudFront distribution creation)..."
    
    # Deploy with automatic approval
    npx cdk deploy --require-approval never --outputs-file ../cdk-outputs.json
    
    log_success "CDK stack deployed successfully"
    
    cd ..
}

##############################################################################
# Step 8: Get Stack Outputs
##############################################################################

get_stack_outputs() {
    log_section "Getting Stack Outputs"
    
    if [ -f "cdk-outputs.json" ]; then
        log_info "Reading outputs from cdk-outputs.json..."
        
        # Extract outputs using jq if available, otherwise use grep
        if command -v jq &> /dev/null; then
            DISTRIBUTION_URL=$(jq -r ".[\"$STACK_NAME\"].DistributionUrl" cdk-outputs.json 2>/dev/null || echo "")
            BUCKET_NAME_OUTPUT=$(jq -r ".[\"$STACK_NAME\"].BucketName" cdk-outputs.json 2>/dev/null || echo "")
            DISTRIBUTION_ID=$(jq -r ".[\"$STACK_NAME\"].DistributionId" cdk-outputs.json 2>/dev/null || echo "")
        fi
    fi
    
    # Fallback: Query CloudFormation directly
    if [ -z "$DISTRIBUTION_URL" ]; then
        log_info "Querying CloudFormation stack..."
        
        DISTRIBUTION_URL=$(aws cloudformation describe-stacks \
            --stack-name "$STACK_NAME" \
            --query 'Stacks[0].Outputs[?OutputKey==`DistributionUrl`].OutputValue' \
            --output text 2>/dev/null || echo "")
        
        BUCKET_NAME_OUTPUT=$(aws cloudformation describe-stacks \
            --stack-name "$STACK_NAME" \
            --query 'Stacks[0].Outputs[?OutputKey==`BucketName`].OutputValue' \
            --output text 2>/dev/null || echo "")
        
        DISTRIBUTION_ID=$(aws cloudformation describe-stacks \
            --stack-name "$STACK_NAME" \
            --query 'Stacks[0].Outputs[?OutputKey==`DistributionId`].OutputValue' \
            --output text 2>/dev/null || echo "")
    fi
    
    if [ -n "$DISTRIBUTION_URL" ]; then
        log_success "Stack outputs retrieved"
        log_info "  CloudFront URL: $DISTRIBUTION_URL"
        log_info "  S3 Bucket: $BUCKET_NAME_OUTPUT"
        log_info "  Distribution ID: $DISTRIBUTION_ID"
    else
        log_warning "Could not retrieve stack outputs"
    fi
}

##############################################################################
# Step 9: Upload Files to S3
##############################################################################

upload_to_s3() {
    log_section "Uploading Files to S3"
    
    if [ -z "$BUCKET_NAME_OUTPUT" ]; then
        log_error "Bucket name not available. Cannot upload files."
        exit 1
    fi
    
    log_info "Uploading build files to S3 bucket: $BUCKET_NAME_OUTPUT"
    
    aws s3 sync "$BUILD_DIR/" "s3://$BUCKET_NAME_OUTPUT/" \
        --delete \
        --cache-control "public,max-age=31536000,immutable" \
        --exclude "*.html" \
        --exclude "service-worker.js" \
        --exclude "manifest.json"
    
    # Upload HTML files with shorter cache
    aws s3 sync "$BUILD_DIR/" "s3://$BUCKET_NAME_OUTPUT/" \
        --exclude "*" \
        --include "*.html" \
        --include "service-worker.js" \
        --include "manifest.json" \
        --cache-control "public,max-age=0,must-revalidate"
    
    log_success "Files uploaded to S3"
}

##############################################################################
# Step 10: Invalidate CloudFront Cache
##############################################################################

invalidate_cloudfront() {
    log_section "Invalidating CloudFront Cache"
    
    if [ -z "$DISTRIBUTION_ID" ]; then
        log_error "Distribution ID not available. Cannot invalidate cache."
        exit 1
    fi
    
    log_info "Creating CloudFront invalidation for distribution: $DISTRIBUTION_ID"
    
    INVALIDATION_ID=$(aws cloudfront create-invalidation \
        --distribution-id "$DISTRIBUTION_ID" \
        --paths "/*" \
        --query 'Invalidation.Id' \
        --output text)
    
    log_success "CloudFront invalidation created: $INVALIDATION_ID"
    log_info "Cache invalidation may take 1-2 minutes to complete"
}

##############################################################################
# Step 11: Deployment Summary
##############################################################################

show_summary() {
    log_section "Deployment Summary"
    
    echo ""
    log_success "🎉 Deployment completed successfully!"
    echo ""
    echo -e "${GREEN}Your React application is now live!${NC}"
    echo ""
    
    if [ -n "$DISTRIBUTION_URL" ]; then
        echo -e "${BLUE}🌐 Website URL:${NC}"
        echo -e "   ${GREEN}$DISTRIBUTION_URL${NC}"
        echo ""
    fi
    
    echo -e "${BLUE}📊 Deployment Details:${NC}"
    echo -e "   Stack Name: $STACK_NAME"
    echo -e "   S3 Bucket: $BUCKET_NAME_OUTPUT"
    echo -e "   CloudFront Distribution: $DISTRIBUTION_ID"
    echo -e "   Region: ${AWS_REGION:-us-east-1}"
    echo ""
    
    echo -e "${BLUE}📝 Next Steps:${NC}"
    echo -e "   1. Visit your website: $DISTRIBUTION_URL"
    echo -e "   2. Test all routes and functionality"
    echo -e "   3. Configure custom domain (optional)"
    echo -e "   4. Set up CI/CD pipeline (optional)"
    echo ""
    
    echo -e "${BLUE}💡 Useful Commands:${NC}"
    echo -e "   Update website:  npm run build && aws s3 sync build/ s3://$BUCKET_NAME_OUTPUT/"
    echo -e "   Invalidate cache: aws cloudfront create-invalidation --distribution-id $DISTRIBUTION_ID --paths '/*'"
    echo -e "   View logs:        aws cloudformation describe-stack-events --stack-name $STACK_NAME"
    echo -e "   Destroy stack:    cd infra && npx cdk destroy"
    echo ""
}

##############################################################################
# Main Execution
##############################################################################

main() {
    log_section "Frontend Deployment Pipeline"
    log_info "Deployment ID: $DEPLOYMENT_ID"
    log_info "Stack Name: $STACK_NAME"
    echo ""
    
    # Execute deployment steps
    check_prerequisites
    install_dependencies
    build_react_app
    build_cdk
    bootstrap_cdk
    synthesize_template
    deploy_cdk_stack
    get_stack_outputs
    upload_to_s3
    invalidate_cloudfront
    show_summary
    
    # Save outputs to file
    if [ -n "$DISTRIBUTION_URL" ]; then
        echo "$DISTRIBUTION_URL" > DEPLOYMENT_URL.txt
        log_info "Deployment URL saved to: DEPLOYMENT_URL.txt"
    fi
}

# Run main function
main "$@"
