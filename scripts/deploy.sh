#!/bin/bash

################################################################################
# Frontend Deployment Script
# 
# This script automates the deployment of a React application to AWS using:
# - S3 for static file hosting
# - CloudFront for CDN
# - AWS CDK for infrastructure as code
#
# Usage:
#   ./scripts/deploy.sh [OPTIONS]
#
# Options:
#   --skip-build        Skip the npm build step (use existing build/)
#   --skip-bootstrap    Skip CDK bootstrap step
#   --outputs FILE      Save stack outputs to specified file
#   --yes              Auto-approve CDK deployment
#   -h, --help         Show this help message
#
# Environment Variables:
#   DEPLOYMENT_ID       Unique deployment identifier (default: from git)
#   BUILD_OUTPUT_DIR    Build output directory (default: build)
#   AWS_REGION          AWS region (default: from AWS CLI config)
#   AWS_PROFILE         AWS profile to use (optional)
#
################################################################################

set -e  # Exit on error
set -u  # Exit on undefined variable
set -o pipefail  # Exit on pipe failure

################################################################################
# Configuration
################################################################################

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
INFRA_DIR="${PROJECT_ROOT}/infra"
BUILD_DIR="${PROJECT_ROOT}/build"

# Default values
DEPLOYMENT_ID="${DEPLOYMENT_ID:-React-Landing-Page-Template-1772809508}"
BUILD_OUTPUT_DIR="${BUILD_OUTPUT_DIR:-build}"
SKIP_BUILD=false
SKIP_BOOTSTRAP=false
OUTPUTS_FILE=""
AUTO_APPROVE=""

################################################################################
# Colors for output
################################################################################

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

################################################################################
# Helper Functions
################################################################################

log_info() {
    echo -e "${BLUE}[INFO]${NC} $*"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $*"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $*"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $*"
}

log_step() {
    echo -e "\n${CYAN}========================================${NC}"
    echo -e "${CYAN}$*${NC}"
    echo -e "${CYAN}========================================${NC}\n"
}

show_help() {
    cat << 'HELP'
Frontend Deployment Script

Usage:
  ./scripts/deploy.sh [OPTIONS]

Options:
  --skip-build        Skip the npm build step (use existing build/)
  --skip-bootstrap    Skip CDK bootstrap step
  --outputs FILE      Save stack outputs to specified file
  --yes              Auto-approve CDK deployment
  -h, --help         Show this help message

Environment Variables:
  DEPLOYMENT_ID       Unique deployment identifier
  BUILD_OUTPUT_DIR    Build output directory (default: build)
  AWS_REGION          AWS region (default: from AWS CLI config)
  AWS_PROFILE         AWS profile to use (optional)

Examples:
  # Full deployment (build + deploy)
  ./scripts/deploy.sh

  # Deploy without rebuilding
  ./scripts/deploy.sh --skip-build

  # Auto-approve and save outputs
  ./scripts/deploy.sh --yes --outputs outputs.json

  # Use specific AWS profile
  AWS_PROFILE=production ./scripts/deploy.sh

HELP
}

check_prerequisites() {
    log_step "Checking Prerequisites"
    
    local missing_tools=()
    
    # Check Node.js
    if ! command -v node &> /dev/null; then
        missing_tools+=("node")
    else
        log_info "Node.js version: $(node --version)"
    fi
    
    # Check npm
    if ! command -v npm &> /dev/null; then
        missing_tools+=("npm")
    else
        log_info "npm version: $(npm --version)"
    fi
    
    # Check AWS CLI
    if ! command -v aws &> /dev/null; then
        missing_tools+=("aws")
    else
        log_info "AWS CLI version: $(aws --version 2>&1 | head -1)"
    fi
    
    # Check CDK
    if ! command -v cdk &> /dev/null; then
        log_warning "AWS CDK CLI not found globally, will use npx"
    else
        log_info "AWS CDK version: $(cdk --version 2>&1 | head -1)"
    fi
    
    if [ ${#missing_tools[@]} -ne 0 ]; then
        log_error "Missing required tools: ${missing_tools[*]}"
        log_error "Please install the missing tools and try again"
        exit 1
    fi
    
    # Check AWS credentials
    if ! aws sts get-caller-identity &> /dev/null; then
        log_error "AWS credentials not configured or invalid"
        log_error "Please configure AWS CLI with 'aws configure' or set AWS_PROFILE"
        exit 1
    fi
    
    log_info "AWS Account: $(aws sts get-caller-identity --query Account --output text)"
    log_info "AWS Region: $(aws configure get region || echo 'default')"
    
    log_success "All prerequisites satisfied"
}

install_dependencies() {
    log_step "Installing Dependencies"
    
    # Install project dependencies
    if [ -f "${PROJECT_ROOT}/package.json" ]; then
        log_info "Installing project dependencies..."
        cd "${PROJECT_ROOT}"
        npm install
        log_success "Project dependencies installed"
    fi
    
    # Install infrastructure dependencies
    if [ -f "${INFRA_DIR}/package.json" ]; then
        log_info "Installing infrastructure dependencies..."
        cd "${INFRA_DIR}"
        npm install
        log_success "Infrastructure dependencies installed"
    fi
}

build_application() {
    if [ "${SKIP_BUILD}" = true ]; then
        log_step "Skipping Build (--skip-build flag set)"
        
        if [ ! -d "${BUILD_DIR}" ]; then
            log_error "Build directory not found: ${BUILD_DIR}"
            log_error "Cannot skip build when build directory doesn't exist"
            exit 1
        fi
        
        log_info "Using existing build directory: ${BUILD_DIR}"
        return
    fi
    
    log_step "Building React Application"
    
    cd "${PROJECT_ROOT}"
    
    log_info "Running: npm run build"
    npm run build
    
    if [ ! -d "${BUILD_DIR}" ]; then
        log_error "Build failed: ${BUILD_DIR} not created"
        exit 1
    fi
    
    # Show build statistics
    local build_size=$(du -sh "${BUILD_DIR}" 2>/dev/null | cut -f1)
    local file_count=$(find "${BUILD_DIR}" -type f | wc -l)
    
    log_success "Build completed successfully"
    log_info "Build size: ${build_size}"
    log_info "Files: ${file_count}"
}

bootstrap_cdk() {
    if [ "${SKIP_BOOTSTRAP}" = true ]; then
        log_step "Skipping CDK Bootstrap (--skip-bootstrap flag set)"
        return
    fi
    
    log_step "Bootstrapping AWS CDK"
    
    cd "${INFRA_DIR}"
    
    local aws_account=$(aws sts get-caller-identity --query Account --output text)
    local aws_region=$(aws configure get region || echo "us-east-1")
    
    log_info "Bootstrapping CDK in ${aws_region} for account ${aws_account}"
    log_warning "This is safe to run multiple times (idempotent)"
    
    npx cdk bootstrap "aws://${aws_account}/${aws_region}"
    
    log_success "CDK bootstrap completed"
}

deploy_infrastructure() {
    log_step "Deploying Infrastructure with AWS CDK"
    
    cd "${INFRA_DIR}"
    
    # Set environment variables
    export DEPLOYMENT_ID="${DEPLOYMENT_ID}"
    export BUILD_OUTPUT_DIR="../${BUILD_OUTPUT_DIR}"
    
    log_info "Deployment ID: ${DEPLOYMENT_ID}"
    log_info "Build output directory: ${BUILD_OUTPUT_DIR}"
    log_info "Stack name: FrontendStack-${DEPLOYMENT_ID}"
    
    # Build CDK TypeScript
    log_info "Compiling CDK TypeScript..."
    npm run build
    
    # Synthesize CloudFormation template
    log_info "Synthesizing CloudFormation template..."
    npx cdk synth
    
    # Deploy stack
    log_info "Deploying stack to AWS..."
    
    local deploy_cmd="npx cdk deploy"
    
    if [ -n "${AUTO_APPROVE}" ]; then
        deploy_cmd="${deploy_cmd} --require-approval never"
    fi
    
    if [ -n "${OUTPUTS_FILE}" ]; then
        deploy_cmd="${deploy_cmd} --outputs-file ${OUTPUTS_FILE}"
    fi
    
    log_info "Running: ${deploy_cmd}"
    eval "${deploy_cmd}"
    
    log_success "Infrastructure deployed successfully"
}

show_outputs() {
    log_step "Deployment Outputs"
    
    cd "${INFRA_DIR}"
    
    # Get stack outputs
    local stack_name="FrontendStack-${DEPLOYMENT_ID}"
    
    log_info "Fetching outputs from stack: ${stack_name}"
    
    if aws cloudformation describe-stacks --stack-name "${stack_name}" &> /dev/null; then
        local outputs=$(aws cloudformation describe-stacks \
            --stack-name "${stack_name}" \
            --query 'Stacks[0].Outputs' \
            --output table 2>/dev/null)
        
        if [ -n "${outputs}" ]; then
            echo ""
            echo "${outputs}"
            echo ""
            
            # Extract and display CloudFront URL
            local cf_url=$(aws cloudformation describe-stacks \
                --stack-name "${stack_name}" \
                --query 'Stacks[0].Outputs[?OutputKey==`DistributionURL`].OutputValue' \
                --output text 2>/dev/null)
            
            if [ -n "${cf_url}" ]; then
                echo -e "${GREEN}╔════════════════════════════════════════════════════════════════╗${NC}"
                echo -e "${GREEN}║                    DEPLOYMENT SUCCESSFUL                       ║${NC}"
                echo -e "${GREEN}╚════════════════════════════════════════════════════════════════╝${NC}"
                echo ""
                echo -e "${CYAN}Your application is now live at:${NC}"
                echo -e "${GREEN}${cf_url}${NC}"
                echo ""
            fi
        fi
    else
        log_warning "Could not fetch stack outputs (stack may still be deploying)"
    fi
}

cleanup() {
    if [ $? -ne 0 ]; then
        log_error "Deployment failed"
        exit 1
    fi
}

################################################################################
# Main Script
################################################################################

main() {
    # Parse command line arguments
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
            --outputs)
                OUTPUTS_FILE="$2"
                shift 2
                ;;
            --yes)
                AUTO_APPROVE="true"
                shift
                ;;
            -h|--help)
                show_help
                exit 0
                ;;
            *)
                log_error "Unknown option: $1"
                show_help
                exit 1
                ;;
        esac
    done
    
    # Register cleanup handler
    trap cleanup EXIT
    
    # Show banner
    echo -e "${CYAN}"
    cat << 'BANNER'
╔═══════════════════════════════════════════════════════════════╗
║                  Frontend Deployment Script                    ║
║                      AWS CDK + S3 + CloudFront                ║
╚═══════════════════════════════════════════════════════════════╝
BANNER
    echo -e "${NC}"
    
    log_info "Starting deployment process..."
    log_info "Deployment ID: ${DEPLOYMENT_ID}"
    
    # Execute deployment steps
    check_prerequisites
    install_dependencies
    build_application
    bootstrap_cdk
    deploy_infrastructure
    show_outputs
    
    # Success
    log_success "Deployment completed successfully!"
    
    return 0
}

# Run main function
main "$@"
