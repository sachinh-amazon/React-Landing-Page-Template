#!/bin/bash

################################################################################
# Frontend Deployment Script
# 
# This script builds and deploys the React Landing Page Template to AWS
# using AWS CDK with S3 and CloudFront.
#
# Prerequisites:
#   - Node.js and npm/yarn installed
#   - AWS CLI configured with valid credentials
#   - AWS CDK installed globally or in infra/node_modules
#
# Usage:
#   ./scripts/deploy.sh [options]
#
# Options:
#   --skip-build    Skip the React build step
#   --skip-bootstrap Skip CDK bootstrap step
#   --profile NAME  Use specific AWS profile
#   --help          Show this help message
################################################################################

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
DEPLOYMENT_ID="React-Landing-Page-Template-1772816546"
STACK_NAME="FrontendStack-${DEPLOYMENT_ID}"
BUILD_DIR="build"
INFRA_DIR="infra"
AWS_REGION="${AWS_REGION:-us-east-1}"
AWS_PROFILE="${AWS_PROFILE:-}"

# Script options
SKIP_BUILD=false
SKIP_BOOTSTRAP=false
SHOW_HELP=false

################################################################################
# Functions
################################################################################

print_header() {
    echo -e "${BLUE}================================================================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}================================================================================${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

show_help() {
    cat << HELP
Frontend Deployment Script

This script automates the deployment of the React Landing Page Template to AWS.

Usage:
    ./scripts/deploy.sh [options]

Options:
    --skip-build        Skip the React application build step
    --skip-bootstrap    Skip the CDK bootstrap step (use if already bootstrapped)
    --profile NAME      Use a specific AWS profile
    --region REGION     Deploy to specific AWS region (default: us-east-1)
    --help              Show this help message

Examples:
    # Full deployment (recommended for first time)
    ./scripts/deploy.sh

    # Deploy with custom profile
    ./scripts/deploy.sh --profile production

    # Skip build (if already built)
    ./scripts/deploy.sh --skip-build

    # Skip bootstrap (if account already bootstrapped)
    ./scripts/deploy.sh --skip-bootstrap

Environment Variables:
    AWS_REGION          AWS region (default: us-east-1)
    AWS_PROFILE         AWS profile to use

Prerequisites:
    ✓ Node.js (v14+)
    ✓ yarn or npm
    ✓ AWS CLI configured
    ✓ AWS CDK CLI (npm install -g aws-cdk)
    ✓ Valid AWS credentials

HELP
    exit 0
}

check_prerequisites() {
    print_header "Checking Prerequisites"
    
    local missing_deps=false
    
    # Check Node.js
    if command -v node &> /dev/null; then
        NODE_VERSION=$(node --version)
        print_success "Node.js installed: $NODE_VERSION"
    else
        print_error "Node.js not found"
        missing_deps=true
    fi
    
    # Check yarn or npm
    if command -v yarn &> /dev/null; then
        YARN_VERSION=$(yarn --version)
        print_success "Yarn installed: $YARN_VERSION"
        PKG_MANAGER="yarn"
    elif command -v npm &> /dev/null; then
        NPM_VERSION=$(npm --version)
        print_success "npm installed: $NPM_VERSION"
        PKG_MANAGER="npm"
    else
        print_error "Neither yarn nor npm found"
        missing_deps=true
    fi
    
    # Check AWS CLI
    if command -v aws &> /dev/null; then
        AWS_VERSION=$(aws --version 2>&1 | cut -d' ' -f1)
        print_success "AWS CLI installed: $AWS_VERSION"
    else
        print_error "AWS CLI not found"
        missing_deps=true
    fi
    
    # Check CDK
    if command -v cdk &> /dev/null; then
        CDK_VERSION=$(cdk --version)
        print_success "AWS CDK installed: $CDK_VERSION"
    else
        print_warning "AWS CDK not found globally, will use local version"
    fi
    
    # Check AWS credentials
    if [ -n "$AWS_PROFILE" ]; then
        print_info "Using AWS profile: $AWS_PROFILE"
        if aws sts get-caller-identity --profile "$AWS_PROFILE" &> /dev/null; then
            AWS_ACCOUNT=$(aws sts get-caller-identity --profile "$AWS_PROFILE" --query Account --output text)
            print_success "AWS credentials valid (Account: $AWS_ACCOUNT)"
        else
            print_error "AWS credentials invalid for profile: $AWS_PROFILE"
            missing_deps=true
        fi
    else
        if aws sts get-caller-identity &> /dev/null; then
            AWS_ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
            print_success "AWS credentials valid (Account: $AWS_ACCOUNT)"
        else
            print_error "AWS credentials not configured or invalid"
            missing_deps=true
        fi
    fi
    
    if [ "$missing_deps" = true ]; then
        print_error "Missing required dependencies. Please install them and try again."
        exit 1
    fi
    
    echo ""
}

install_dependencies() {
    print_header "Installing Dependencies"
    
    # Install frontend dependencies
    if [ ! -d "node_modules" ]; then
        print_info "Installing frontend dependencies..."
        $PKG_MANAGER install
        print_success "Frontend dependencies installed"
    else
        print_success "Frontend dependencies already installed"
    fi
    
    # Install CDK dependencies
    if [ ! -d "$INFRA_DIR/node_modules" ]; then
        print_info "Installing CDK dependencies..."
        cd "$INFRA_DIR"
        npm install
        cd ..
        print_success "CDK dependencies installed"
    else
        print_success "CDK dependencies already installed"
    fi
    
    echo ""
}

build_frontend() {
    if [ "$SKIP_BUILD" = true ]; then
        print_header "Skipping Frontend Build"
        if [ ! -d "$BUILD_DIR" ]; then
            print_error "Build directory not found. Cannot skip build."
            exit 1
        fi
        print_success "Using existing build directory"
        echo ""
        return
    fi
    
    print_header "Building React Application"
    
    # Clean previous build
    if [ -d "$BUILD_DIR" ]; then
        print_info "Cleaning previous build..."
        rm -rf "$BUILD_DIR"
    fi
    
    print_info "Running build command: $PKG_MANAGER build"
    $PKG_MANAGER build
    
    if [ -d "$BUILD_DIR" ]; then
        BUILD_SIZE=$(du -sh "$BUILD_DIR" | cut -f1)
        print_success "Build completed successfully (Size: $BUILD_SIZE)"
        
        # Show build contents
        print_info "Build contents:"
        ls -lh "$BUILD_DIR" | tail -n +2 | awk '{print "  - " $9 " (" $5 ")"}'
    else
        print_error "Build failed - $BUILD_DIR directory not created"
        exit 1
    fi
    
    echo ""
}

bootstrap_cdk() {
    if [ "$SKIP_BOOTSTRAP" = true ]; then
        print_header "Skipping CDK Bootstrap"
        print_success "Bootstrap step skipped"
        echo ""
        return
    fi
    
    print_header "Bootstrapping CDK (One-time Setup)"
    
    cd "$INFRA_DIR"
    
    print_info "Bootstrapping AWS account $AWS_ACCOUNT in region $AWS_REGION..."
    print_warning "This is a one-time operation per account/region"
    
    if [ -n "$AWS_PROFILE" ]; then
        npx cdk bootstrap aws://$AWS_ACCOUNT/$AWS_REGION --profile "$AWS_PROFILE"
    else
        npx cdk bootstrap aws://$AWS_ACCOUNT/$AWS_REGION
    fi
    
    print_success "CDK bootstrap completed"
    
    cd ..
    echo ""
}

synthesize_stack() {
    print_header "Synthesizing CloudFormation Template"
    
    cd "$INFRA_DIR"
    
    print_info "Generating CloudFormation template..."
    
    if [ -n "$AWS_PROFILE" ]; then
        npx cdk synth --profile "$AWS_PROFILE" > /dev/null
    else
        npx cdk synth > /dev/null
    fi
    
    print_success "CloudFormation template synthesized"
    
    # Show stack info
    print_info "Stack name: $STACK_NAME"
    
    cd ..
    echo ""
}

deploy_stack() {
    print_header "Deploying to AWS"
    
    cd "$INFRA_DIR"
    
    print_info "Deploying stack: $STACK_NAME"
    print_info "Region: $AWS_REGION"
    print_warning "This may take 15-20 minutes for first deployment (CloudFront creation)"
    echo ""
    
    if [ -n "$AWS_PROFILE" ]; then
        npx cdk deploy --require-approval never --profile "$AWS_PROFILE"
    else
        npx cdk deploy --require-approval never
    fi
    
    DEPLOY_EXIT_CODE=$?
    
    cd ..
    
    if [ $DEPLOY_EXIT_CODE -eq 0 ]; then
        print_success "Deployment completed successfully!"
        echo ""
        return 0
    else
        print_error "Deployment failed with exit code $DEPLOY_EXIT_CODE"
        echo ""
        return 1
    fi
}

show_outputs() {
    print_header "Deployment Outputs"
    
    cd "$INFRA_DIR"
    
    if [ -n "$AWS_PROFILE" ]; then
        STACK_OUTPUTS=$(aws cloudformation describe-stacks --stack-name "$STACK_NAME" --profile "$AWS_PROFILE" --region "$AWS_REGION" --query 'Stacks[0].Outputs' 2>/dev/null || echo "[]")
    else
        STACK_OUTPUTS=$(aws cloudformation describe-stacks --stack-name "$STACK_NAME" --region "$AWS_REGION" --query 'Stacks[0].Outputs' 2>/dev/null || echo "[]")
    fi
    
    if [ "$STACK_OUTPUTS" != "[]" ]; then
        echo "$STACK_OUTPUTS" | grep -E "OutputKey|OutputValue" | sed 's/^[[:space:]]*//' | paste -d " " - - | while read line; do
            KEY=$(echo "$line" | sed 's/.*"OutputKey": "\(.*\)",.*/\1/')
            VALUE=$(echo "$line" | sed 's/.*"OutputValue": "\(.*\)".*/\1/')
            echo -e "${GREEN}$KEY:${NC} $VALUE"
        done
        
        # Extract CloudFront URL
        CLOUDFRONT_URL=$(echo "$STACK_OUTPUTS" | grep -A 1 "CloudFrontURL" | grep "OutputValue" | sed 's/.*: "\(.*\)".*/\1/' || echo "")
        
        if [ -n "$CLOUDFRONT_URL" ]; then
            echo ""
            print_success "Your application is deployed!"
            echo -e "${GREEN}🌐 URL: ${NC}${CLOUDFRONT_URL}"
            echo ""
            print_info "Note: CloudFront distribution may take a few minutes to fully propagate"
        fi
    else
        print_warning "Could not retrieve stack outputs"
    fi
    
    cd ..
    echo ""
}

cleanup_on_error() {
    print_error "Deployment failed. Run with --help for troubleshooting tips."
    exit 1
}

################################################################################
# Parse Arguments
################################################################################

while [[ $# -gt 0 ]]; do
    case $1 in
        --skip-build)
            SKIP_BUILD=true
            shift
            ;;
        --skip-bootstrap)
            SKIP_BOOTSTRAP=true
            shift
            ;;
        --profile)
            AWS_PROFILE="$2"
            shift 2
            ;;
        --region)
            AWS_REGION="$2"
            shift 2
            ;;
        --help)
            show_help
            ;;
        *)
            print_error "Unknown option: $1"
            echo "Run ./scripts/deploy.sh --help for usage information"
            exit 1
            ;;
    esac
done

################################################################################
# Main Execution
################################################################################

# Trap errors
trap cleanup_on_error ERR

echo ""
print_header "Frontend Deployment Script"
echo ""
echo "Deployment ID: $DEPLOYMENT_ID"
echo "Stack Name: $STACK_NAME"
echo "AWS Region: $AWS_REGION"
if [ -n "$AWS_PROFILE" ]; then
    echo "AWS Profile: $AWS_PROFILE"
fi
echo ""

# Execute deployment steps
check_prerequisites
install_dependencies
build_frontend
bootstrap_cdk
synthesize_stack
deploy_stack

# Show results
if [ $? -eq 0 ]; then
    show_outputs
    print_header "Deployment Complete!"
    print_success "All steps completed successfully"
    echo ""
    exit 0
else
    print_error "Deployment failed"
    exit 1
fi
