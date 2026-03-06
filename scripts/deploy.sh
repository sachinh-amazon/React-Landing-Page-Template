#!/bin/bash

###############################################################################
# Frontend Deployment Script
# 
# This script automates the complete deployment process:
# 1. Validates prerequisites (Node.js, AWS CLI, CDK)
# 2. Installs dependencies
# 3. Builds the React application
# 4. Bootstraps CDK (if needed)
# 5. Deploys infrastructure to AWS
# 6. Displays the CloudFront URL
#
# Deployment ID: React-Landing-Page-Template-1772813661
###############################################################################

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Deployment configuration
DEPLOYMENT_ID="React-Landing-Page-Template-1772813661"
STACK_NAME="FrontendStack-${DEPLOYMENT_ID}"
BUILD_OUTPUT="build"
INFRA_DIR="infra"

###############################################################################
# Helper Functions
###############################################################################

print_header() {
    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}  $1${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

check_command() {
    if command -v $1 &> /dev/null; then
        print_success "$1 is installed"
        return 0
    else
        print_error "$1 is not installed"
        return 1
    fi
}

###############################################################################
# Step 1: Check Prerequisites
###############################################################################

check_prerequisites() {
    print_header "Step 1: Checking Prerequisites"
    
    local all_good=true
    
    # Check Node.js
    if check_command node; then
        NODE_VERSION=$(node --version)
        print_info "Node.js version: $NODE_VERSION"
    else
        all_good=false
    fi
    
    # Check npm/yarn
    if check_command yarn; then
        YARN_VERSION=$(yarn --version)
        print_info "Yarn version: $YARN_VERSION"
    elif check_command npm; then
        NPM_VERSION=$(npm --version)
        print_info "npm version: $NPM_VERSION"
    else
        print_error "Neither yarn nor npm is installed"
        all_good=false
    fi
    
    # Check AWS CLI
    if check_command aws; then
        AWS_VERSION=$(aws --version 2>&1 | cut -d' ' -f1)
        print_info "$AWS_VERSION"
        
        # Check AWS credentials
        if aws sts get-caller-identity &> /dev/null; then
            print_success "AWS credentials are configured"
            AWS_ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
            AWS_REGION=$(aws configure get region || echo "us-east-1")
            print_info "AWS Account: $AWS_ACCOUNT"
            print_info "AWS Region: $AWS_REGION"
        else
            print_error "AWS credentials are not configured"
            print_info "Run: aws configure"
            all_good=false
        fi
    else
        all_good=false
    fi
    
    # Check CDK
    if check_command cdk; then
        CDK_VERSION=$(cdk --version 2>&1)
        print_info "CDK version: $CDK_VERSION"
    else
        print_warning "CDK CLI not found, will install it locally"
    fi
    
    if [ "$all_good" = false ]; then
        print_error "Prerequisites check failed. Please install missing dependencies."
        exit 1
    fi
    
    print_success "All prerequisites satisfied"
}

###############################################################################
# Step 2: Install Dependencies
###############################################################################

install_dependencies() {
    print_header "Step 2: Installing Dependencies"
    
    # Install root dependencies
    print_info "Installing root dependencies..."
    if command -v yarn &> /dev/null; then
        yarn install
    else
        npm install
    fi
    print_success "Root dependencies installed"
    
    # Install infrastructure dependencies
    print_info "Installing infrastructure dependencies..."
    cd "$INFRA_DIR"
    if [ -f "package.json" ]; then
        if command -v yarn &> /dev/null; then
            yarn install
        else
            npm install
        fi
        print_success "Infrastructure dependencies installed"
    else
        print_warning "No package.json found in $INFRA_DIR"
    fi
    cd ..
}

###############################################################################
# Step 3: Build React Application
###############################################################################

build_application() {
    print_header "Step 3: Building React Application"
    
    print_info "Running production build..."
    if command -v yarn &> /dev/null; then
        yarn build
    else
        npm run build
    fi
    
    if [ ! -d "$BUILD_OUTPUT" ]; then
        print_error "Build directory '$BUILD_OUTPUT' not found"
        exit 1
    fi
    
    # Display build size
    BUILD_SIZE=$(du -sh "$BUILD_OUTPUT" | cut -f1)
    print_success "Build completed successfully"
    print_info "Build size: $BUILD_SIZE"
    print_info "Build output: $BUILD_OUTPUT/"
    
    # List build contents
    echo ""
    echo "Build contents:"
    ls -lh "$BUILD_OUTPUT" | tail -n +2 | head -10
}

###############################################################################
# Step 4: Bootstrap CDK (if needed)
###############################################################################

bootstrap_cdk() {
    print_header "Step 4: Bootstrapping CDK"
    
    AWS_ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
    AWS_REGION=$(aws configure get region || echo "us-east-1")
    
    print_info "Checking if CDK bootstrap is needed..."
    print_info "Target: aws://$AWS_ACCOUNT/$AWS_REGION"
    
    # Check if bootstrap stack exists
    if aws cloudformation describe-stacks --stack-name CDKToolkit --region "$AWS_REGION" &> /dev/null; then
        print_success "CDK is already bootstrapped in $AWS_REGION"
    else
        print_info "Bootstrapping CDK for the first time..."
        cd "$INFRA_DIR"
        npx cdk bootstrap "aws://$AWS_ACCOUNT/$AWS_REGION"
        cd ..
        print_success "CDK bootstrap completed"
    fi
}

###############################################################################
# Step 5: Synthesize CloudFormation Template
###############################################################################

synthesize_template() {
    print_header "Step 5: Synthesizing CloudFormation Template"
    
    print_info "Running CDK synth..."
    cd "$INFRA_DIR"
    npx cdk synth "$STACK_NAME"
    cd ..
    
    print_success "CloudFormation template synthesized"
    print_info "Template location: $INFRA_DIR/cdk.out/"
}

###############################################################################
# Step 6: Deploy to AWS
###############################################################################

deploy_stack() {
    print_header "Step 6: Deploying to AWS"
    
    print_info "Deploying stack: $STACK_NAME"
    print_info "This may take 10-15 minutes (CloudFront distribution creation)..."
    
    cd "$INFRA_DIR"
    npx cdk deploy "$STACK_NAME" --require-approval never --outputs-file ../cdk-outputs.json
    cd ..
    
    print_success "Deployment completed"
}

###############################################################################
# Step 7: Display Results
###############################################################################

display_results() {
    print_header "Step 7: Deployment Results"
    
    if [ -f "cdk-outputs.json" ]; then
        print_success "Deployment outputs saved to: cdk-outputs.json"
        echo ""
        
        # Extract CloudFront URL
        if command -v jq &> /dev/null; then
            DISTRIBUTION_URL=$(jq -r ".[\"$STACK_NAME\"].DistributionUrl" cdk-outputs.json 2>/dev/null || echo "")
            BUCKET_NAME=$(jq -r ".[\"$STACK_NAME\"].BucketName" cdk-outputs.json 2>/dev/null || echo "")
            DISTRIBUTION_ID=$(jq -r ".[\"$STACK_NAME\"].DistributionId" cdk-outputs.json 2>/dev/null || echo "")
            
            if [ -n "$DISTRIBUTION_URL" ] && [ "$DISTRIBUTION_URL" != "null" ]; then
                echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
                echo -e "${GREEN}🚀 Your application is now live!${NC}"
                echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
                echo ""
                echo -e "${BLUE}📍 CloudFront URL:${NC}"
                echo -e "   ${GREEN}$DISTRIBUTION_URL${NC}"
                echo ""
                echo -e "${BLUE}🪣 S3 Bucket:${NC}"
                echo -e "   $BUCKET_NAME"
                echo ""
                echo -e "${BLUE}🌐 Distribution ID:${NC}"
                echo -e "   $DISTRIBUTION_ID"
                echo ""
                echo -e "${YELLOW}⏱️  Note: CloudFront may take 5-10 minutes to fully propagate globally${NC}"
                echo ""
                echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
            else
                print_warning "Could not extract CloudFront URL from outputs"
                echo ""
                echo "Stack outputs:"
                cat cdk-outputs.json
            fi
        else
            print_warning "jq not installed, displaying raw outputs:"
            echo ""
            cat cdk-outputs.json
        fi
    else
        print_warning "No outputs file found"
        
        # Try to get outputs from CloudFormation
        print_info "Fetching outputs from CloudFormation..."
        AWS_REGION=$(aws configure get region || echo "us-east-1")
        aws cloudformation describe-stacks \
            --stack-name "$STACK_NAME" \
            --region "$AWS_REGION" \
            --query 'Stacks[0].Outputs' \
            --output table 2>/dev/null || print_error "Could not fetch stack outputs"
    fi
}

###############################################################################
# Main Execution
###############################################################################

main() {
    echo ""
    echo -e "${BLUE}╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║         Frontend Deployment Script for AWS                   ║${NC}"
    echo -e "${BLUE}║         React Landing Page Template                          ║${NC}"
    echo -e "${BLUE}╚═══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${BLUE}Deployment ID:${NC} $DEPLOYMENT_ID"
    echo -e "${BLUE}Stack Name:${NC} $STACK_NAME"
    echo ""
    
    # Execute all steps
    check_prerequisites
    install_dependencies
    build_application
    bootstrap_cdk
    synthesize_template
    deploy_stack
    display_results
    
    # Final success message
    echo ""
    print_header "✅ Deployment Complete!"
    echo ""
    print_info "To update the deployment, run this script again."
    print_info "To destroy the stack, run: cd infra && npx cdk destroy $STACK_NAME"
    echo ""
}

# Run main function
main "$@"
