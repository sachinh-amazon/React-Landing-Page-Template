#!/bin/bash

# Deployment script for React Landing Page Template
# Deployment ID: React-Landing-Page-Template-1772807429

set -e  # Exit on error

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
INFRA_DIR="$PROJECT_ROOT/infra"
BUILD_DIR="$PROJECT_ROOT/build"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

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

# Check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Step 1: Check prerequisites
check_prerequisites() {
    log_info "Checking prerequisites..."
    
    local missing_deps=()
    
    if ! command_exists node; then
        missing_deps+=("Node.js")
    fi
    
    if ! command_exists npm; then
        missing_deps+=("npm")
    fi
    
    if ! command_exists aws; then
        missing_deps+=("AWS CLI")
    fi
    
    if ! command_exists cdk; then
        missing_deps+=("AWS CDK")
    fi
    
    if [ ${#missing_deps[@]} -ne 0 ]; then
        log_error "Missing required dependencies: ${missing_deps[*]}"
        exit 1
    fi
    
    # Check AWS credentials
    if ! aws sts get-caller-identity >/dev/null 2>&1; then
        log_error "AWS credentials not configured. Please run 'aws configure'"
        exit 1
    fi
    
    log_success "All prerequisites satisfied"
}

# Step 2: Install frontend dependencies
install_frontend_dependencies() {
    log_info "Installing frontend dependencies..."
    cd "$PROJECT_ROOT"
    
    if [ ! -d "node_modules" ]; then
        npm install
        log_success "Frontend dependencies installed"
    else
        log_info "Frontend dependencies already installed (skipping)"
    fi
}

# Step 3: Build frontend
build_frontend() {
    log_info "Building React application..."
    cd "$PROJECT_ROOT"
    
    # Clean previous build
    if [ -d "$BUILD_DIR" ]; then
        log_info "Cleaning previous build..."
        rm -rf "$BUILD_DIR"
    fi
    
    # Run build
    npm run build
    
    # Verify build output
    if [ ! -d "$BUILD_DIR" ] || [ ! -f "$BUILD_DIR/index.html" ]; then
        log_error "Build failed - output directory or index.html not found"
        exit 1
    fi
    
    log_success "Frontend build completed"
    log_info "Build output: $BUILD_DIR"
}

# Step 4: Install infrastructure dependencies
install_infra_dependencies() {
    log_info "Installing infrastructure dependencies..."
    cd "$INFRA_DIR"
    
    if [ ! -d "node_modules" ]; then
        npm install
        log_success "Infrastructure dependencies installed"
    else
        log_info "Infrastructure dependencies already installed (skipping)"
    fi
}

# Step 5: Bootstrap CDK (if needed)
bootstrap_cdk() {
    log_info "Checking CDK bootstrap status..."
    cd "$INFRA_DIR"
    
    AWS_ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
    AWS_REGION=$(aws configure get region || echo "us-east-1")
    
    log_info "AWS Account: $AWS_ACCOUNT"
    log_info "AWS Region: $AWS_REGION"
    
    # Check if already bootstrapped
    if aws cloudformation describe-stacks --stack-name CDKToolkit --region "$AWS_REGION" >/dev/null 2>&1; then
        log_info "CDK already bootstrapped in this account/region"
    else
        log_warning "CDK not bootstrapped, bootstrapping now..."
        npx cdk bootstrap "aws://$AWS_ACCOUNT/$AWS_REGION"
        log_success "CDK bootstrap completed"
    fi
}

# Step 6: Deploy infrastructure
deploy_infrastructure() {
    log_info "Deploying infrastructure with AWS CDK..."
    cd "$INFRA_DIR"
    
    # Build TypeScript
    log_info "Compiling TypeScript..."
    npm run build
    
    # Synthesize CloudFormation template
    log_info "Synthesizing CloudFormation template..."
    npx cdk synth
    
    # Deploy
    log_info "Deploying stack to AWS..."
    npx cdk deploy --require-approval never --outputs-file ../cdk-outputs.json
    
    log_success "Infrastructure deployment completed"
}

# Step 7: Display deployment outputs
display_outputs() {
    log_info "Deployment outputs:"
    
    if [ -f "$PROJECT_ROOT/cdk-outputs.json" ]; then
        echo ""
        cat "$PROJECT_ROOT/cdk-outputs.json" | python3 -m json.tool 2>/dev/null || cat "$PROJECT_ROOT/cdk-outputs.json"
        echo ""
        
        # Extract website URL if possible
        WEBSITE_URL=$(cat "$PROJECT_ROOT/cdk-outputs.json" | grep -o 'https://[^"]*\.cloudfront\.net' | head -1 || echo "")
        
        if [ -n "$WEBSITE_URL" ]; then
            echo ""
            log_success "🚀 Deployment complete!"
            log_success "Website URL: $WEBSITE_URL"
            echo ""
        fi
    else
        log_warning "Output file not found"
    fi
}

# Main deployment flow
main() {
    echo ""
    log_info "=========================================="
    log_info "React Landing Page Template - Deployment"
    log_info "Deployment ID: React-Landing-Page-Template-1772807429"
    log_info "=========================================="
    echo ""
    
    check_prerequisites
    install_frontend_dependencies
    build_frontend
    install_infra_dependencies
    bootstrap_cdk
    deploy_infrastructure
    display_outputs
    
    log_success "Deployment script completed successfully!"
}

# Run main function
main "$@"
