#!/bin/bash

#############################################################################
# Frontend Deployment Script
# 
# This script automates the deployment of a React frontend application
# to AWS using S3, CloudFront, and AWS CDK.
#
# Deployment ID: React-Landing-Page-Template-1772800311
#############################################################################

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
DEPLOYMENT_ID="React-Landing-Page-Template-1772800311"
STACK_NAME="ReactLandingPageTemplate-${DEPLOYMENT_ID}"
BUILD_OUTPUT_DIR="../build"
INFRA_DIR="infra"
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Logging functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

log_section() {
    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}  $1${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
}

# Check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check prerequisites
check_prerequisites() {
    log_section "Checking Prerequisites"
    
    local missing_tools=0
    
    # Check AWS CLI
    if command_exists aws; then
        local aws_version=$(aws --version 2>&1 | cut -d' ' -f1 | cut -d'/' -f2)
        log_success "AWS CLI installed: $aws_version"
    else
        log_error "AWS CLI is not installed"
        missing_tools=1
    fi
    
    # Check AWS credentials
    if aws sts get-caller-identity >/dev/null 2>&1; then
        local account_id=$(aws sts get-caller-identity --query Account --output text)
        local aws_region=$(aws configure get region || echo "us-east-1")
        log_success "AWS credentials configured"
        log_info "Account ID: $account_id"
        log_info "Region: $aws_region"
    else
        log_error "AWS credentials not configured or invalid"
        missing_tools=1
    fi
    
    # Check Node.js
    if command_exists node; then
        local node_version=$(node --version)
        log_success "Node.js installed: $node_version"
    else
        log_error "Node.js is not installed"
        missing_tools=1
    fi
    
    # Check npm
    if command_exists npm; then
        local npm_version=$(npm --version)
        log_success "npm installed: v$npm_version"
    else
        log_error "npm is not installed"
        missing_tools=1
    fi
    
    # Check CDK
    if command_exists cdk; then
        local cdk_version=$(cdk --version 2>&1 | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)
        log_success "AWS CDK installed: $cdk_version"
    else
        log_error "AWS CDK is not installed"
        log_info "Install with: npm install -g aws-cdk"
        missing_tools=1
    fi
    
    if [ $missing_tools -ne 0 ]; then
        log_error "Some prerequisites are missing. Please install them before continuing."
        exit 1
    fi
    
    log_success "All prerequisites satisfied"
}

# Install dependencies
install_dependencies() {
    log_section "Installing Dependencies"
    
    # Install frontend dependencies
    log_info "Installing frontend dependencies..."
    cd "$PROJECT_ROOT"
    npm install
    log_success "Frontend dependencies installed"
    
    # Install CDK dependencies
    log_info "Installing CDK dependencies..."
    cd "$PROJECT_ROOT/$INFRA_DIR"
    npm install
    log_success "CDK dependencies installed"
    
    cd "$PROJECT_ROOT"
}

# Build frontend
build_frontend() {
    log_section "Building Frontend Application"
    
    cd "$PROJECT_ROOT"
    
    log_info "Running production build..."
    npm run build
    
    if [ -d "build" ]; then
        local file_count=$(find build -type f | wc -l)
        local total_size=$(du -sh build | cut -f1)
        log_success "Frontend build completed"
        log_info "Files: $file_count"
        log_info "Total size: $total_size"
    else
        log_error "Build directory not found after build"
        exit 1
    fi
}

# Bootstrap CDK (if needed)
bootstrap_cdk() {
    log_section "Bootstrapping AWS CDK"
    
    cd "$PROJECT_ROOT/$INFRA_DIR"
    
    local account_id=$(aws sts get-caller-identity --query Account --output text)
    local region=$(aws configure get region || echo "us-east-1")
    
    log_info "Checking if CDK bootstrap is needed..."
    log_info "Account: $account_id"
    log_info "Region: $region"
    
    # Check if bootstrap stack exists
    if aws cloudformation describe-stacks --stack-name CDKToolkit --region "$region" >/dev/null 2>&1; then
        log_success "CDK already bootstrapped in this account/region"
    else
        log_info "Bootstrapping CDK (first-time setup)..."
        cdk bootstrap "aws://$account_id/$region"
        log_success "CDK bootstrap completed"
    fi
}

# Compile CDK TypeScript
compile_cdk() {
    log_section "Compiling CDK Infrastructure"
    
    cd "$PROJECT_ROOT/$INFRA_DIR"
    
    log_info "Compiling TypeScript..."
    npm run build
    log_success "CDK TypeScript compiled successfully"
}

# Deploy CDK stack
deploy_infrastructure() {
    log_section "Deploying CDK Infrastructure"
    
    cd "$PROJECT_ROOT/$INFRA_DIR"
    
    log_info "Stack name: $STACK_NAME"
    log_info "Deployment ID: $DEPLOYMENT_ID"
    
    # Set environment variables for CDK
    export DEPLOYMENT_ID="$DEPLOYMENT_ID"
    export BUILD_OUTPUT_DIR="$BUILD_OUTPUT_DIR"
    
    log_info "Deploying CloudFormation stack..."
    cdk deploy --require-approval never --outputs-file cdk-outputs.json
    
    if [ -f "cdk-outputs.json" ]; then
        log_success "CDK deployment completed"
        log_info "Outputs saved to: $INFRA_DIR/cdk-outputs.json"
    else
        log_error "CDK deployment failed - outputs file not created"
        exit 1
    fi
}

# Upload build artifacts to S3
upload_to_s3() {
    log_section "Uploading Build Artifacts to S3"
    
    cd "$PROJECT_ROOT/$INFRA_DIR"
    
    # Extract bucket name from CDK outputs
    if [ ! -f "cdk-outputs.json" ]; then
        log_error "CDK outputs file not found. Did deployment succeed?"
        exit 1
    fi
    
    local bucket_name=$(cat cdk-outputs.json | jq -r ".[\"$STACK_NAME\"].BucketName")
    
    if [ -z "$bucket_name" ] || [ "$bucket_name" = "null" ]; then
        log_error "Could not extract bucket name from CDK outputs"
        exit 1
    fi
    
    log_info "Bucket name: $bucket_name"
    log_info "Uploading files from: build/"
    
    cd "$PROJECT_ROOT"
    
    # Upload with proper content types and caching
    aws s3 sync build/ "s3://$bucket_name/" \
        --delete \
        --cache-control "public,max-age=31536000,immutable" \
        --exclude "*.html" \
        --exclude "service-worker.js" \
        --exclude "manifest.json"
    
    # Upload HTML files with no-cache
    aws s3 sync build/ "s3://$bucket_name/" \
        --exclude "*" \
        --include "*.html" \
        --cache-control "public,max-age=0,must-revalidate"
    
    # Upload service worker and manifest with shorter cache
    aws s3 sync build/ "s3://$bucket_name/" \
        --exclude "*" \
        --include "service-worker.js" \
        --include "manifest.json" \
        --cache-control "public,max-age=300"
    
    log_success "Files uploaded to S3"
}

# Invalidate CloudFront cache
invalidate_cloudfront() {
    log_section "Invalidating CloudFront Cache"
    
    cd "$PROJECT_ROOT/$INFRA_DIR"
    
    # Extract distribution ID from CDK outputs
    local distribution_id=$(cat cdk-outputs.json | jq -r ".[\"$STACK_NAME\"].DistributionId")
    
    if [ -z "$distribution_id" ] || [ "$distribution_id" = "null" ]; then
        log_error "Could not extract distribution ID from CDK outputs"
        exit 1
    fi
    
    log_info "Distribution ID: $distribution_id"
    log_info "Creating cache invalidation..."
    
    local invalidation_id=$(aws cloudfront create-invalidation \
        --distribution-id "$distribution_id" \
        --paths "/*" \
        --query 'Invalidation.Id' \
        --output text)
    
    log_success "Cache invalidation created: $invalidation_id"
    log_info "Waiting for invalidation to complete..."
    
    aws cloudfront wait invalidation-completed \
        --distribution-id "$distribution_id" \
        --id "$invalidation_id"
    
    log_success "Cache invalidation completed"
}

# Display deployment summary
display_summary() {
    log_section "Deployment Summary"
    
    cd "$PROJECT_ROOT/$INFRA_DIR"
    
    if [ -f "cdk-outputs.json" ]; then
        local distribution_url=$(cat cdk-outputs.json | jq -r ".[\"$STACK_NAME\"].DistributionURL")
        local bucket_name=$(cat cdk-outputs.json | jq -r ".[\"$STACK_NAME\"].BucketName")
        local distribution_id=$(cat cdk-outputs.json | jq -r ".[\"$STACK_NAME\"].DistributionId")
        
        echo ""
        log_success "Deployment completed successfully!"
        echo ""
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo ""
        echo "  🌐 Application URL:"
        echo -e "     ${GREEN}${distribution_url}${NC}"
        echo ""
        echo "  📦 S3 Bucket:"
        echo "     $bucket_name"
        echo ""
        echo "  🔑 CloudFront Distribution ID:"
        echo "     $distribution_id"
        echo ""
        echo "  🏷️  Deployment ID:"
        echo "     $DEPLOYMENT_ID"
        echo ""
        echo "  📊 Stack Name:"
        echo "     $STACK_NAME"
        echo ""
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo ""
        log_info "Your application is now live at the URL above!"
        log_info "CloudFront may take a few minutes to propagate globally."
        echo ""
    else
        log_error "Could not load deployment outputs"
        exit 1
    fi
}

# Clean up function
cleanup() {
    if [ $? -ne 0 ]; then
        log_error "Deployment failed. Check the error messages above."
        exit 1
    fi
}

trap cleanup EXIT

# Main deployment flow
main() {
    local start_time=$(date +%s)
    
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "  🚀 Frontend Deployment Script"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "  Deployment ID: $DEPLOYMENT_ID"
    echo "  Stack Name: $STACK_NAME"
    echo "  Started: $(date)"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    
    # Run deployment steps
    check_prerequisites
    install_dependencies
    build_frontend
    compile_cdk
    bootstrap_cdk
    deploy_infrastructure
    upload_to_s3
    invalidate_cloudfront
    display_summary
    
    local end_time=$(date +%s)
    local duration=$((end_time - start_time))
    local minutes=$((duration / 60))
    local seconds=$((duration % 60))
    
    echo ""
    log_success "Total deployment time: ${minutes}m ${seconds}s"
    echo ""
}

# Run main function
main "$@"
