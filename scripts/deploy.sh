#!/usr/bin/env bash
# =============================================================================
# deploy.sh — Build, bootstrap, and deploy React-Landing-Page-Template to AWS
#
# Deployment ID : React-Landing-Page-Template-1774260534
# Stack Name    : FrontendStack-React-Landing-Page-Template-1774260534
# Framework     : Create React App (CRA)
# Package Mgr   : yarn
# Output Dir    : build/
# =============================================================================
set -euo pipefail

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
DEPLOYMENT_ID="React-Landing-Page-Template-1774260534"
STACK_NAME="FrontendStack-${DEPLOYMENT_ID}"
OUTPUT_DIR="build"
INFRA_DIR="infra"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Colours for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Colour

log()    { echo -e "${CYAN}[deploy]${NC} $*"; }
success(){ echo -e "${GREEN}[deploy] ✔ $*${NC}"; }
warn()   { echo -e "${YELLOW}[deploy] ⚠ $*${NC}"; }
error()  { echo -e "${RED}[deploy] ✘ $*${NC}" >&2; exit 1; }

# ---------------------------------------------------------------------------
# 0. Sanity checks
# ---------------------------------------------------------------------------
log "Starting deployment — ID: ${DEPLOYMENT_ID}"
cd "${REPO_ROOT}"

command -v node  >/dev/null 2>&1 || error "Node.js is not installed"
command -v yarn  >/dev/null 2>&1 || error "yarn is not installed"
command -v aws   >/dev/null 2>&1 || error "AWS CLI is not installed"
command -v cdk   >/dev/null 2>&1 || error "AWS CDK CLI is not installed"

AWS_ACCOUNT=$(aws sts get-caller-identity --query Account --output text 2>/dev/null) \
  || error "AWS credentials are not configured or are invalid"
AWS_REGION=${AWS_DEFAULT_REGION:-${CDK_DEFAULT_REGION:-us-east-1}}

log "AWS Account : ${AWS_ACCOUNT}"
log "AWS Region  : ${AWS_REGION}"

# ---------------------------------------------------------------------------
# 1. Install frontend dependencies
# ---------------------------------------------------------------------------
log "Installing frontend dependencies with yarn..."
yarn install --frozen-lockfile
success "Frontend dependencies installed"

# ---------------------------------------------------------------------------
# 2. Build the React application
# ---------------------------------------------------------------------------
log "Building the React application (yarn build)..."
yarn build
success "React build complete — output in '${OUTPUT_DIR}/'"

# ---------------------------------------------------------------------------
# 3. Install CDK infrastructure dependencies
# ---------------------------------------------------------------------------
log "Installing CDK infrastructure dependencies..."
cd "${REPO_ROOT}/${INFRA_DIR}"
npm ci --prefer-offline
success "CDK dependencies installed"

# ---------------------------------------------------------------------------
# 4. CDK Bootstrap (idempotent — safe to run on every deploy)
# ---------------------------------------------------------------------------
log "Bootstrapping CDK environment (account: ${AWS_ACCOUNT}, region: ${AWS_REGION})..."
cdk bootstrap \
  "aws://${AWS_ACCOUNT}/${AWS_REGION}" \
  --cloudformation-execution-policies "arn:aws:iam::aws:policy/AdministratorAccess" \
  2>&1 | grep -v "^$" || true
success "CDK bootstrap complete"

# ---------------------------------------------------------------------------
# 5. CDK Deploy
# ---------------------------------------------------------------------------
log "Deploying CDK stack: ${STACK_NAME}..."
cdk deploy "${STACK_NAME}" \
  --require-approval never \
  --outputs-file "${REPO_ROOT}/cdk-outputs.json" \
  2>&1
success "CDK stack deployed"

# ---------------------------------------------------------------------------
# 6. Read stack outputs
# ---------------------------------------------------------------------------
cd "${REPO_ROOT}"

if [[ ! -f cdk-outputs.json ]]; then
  error "cdk-outputs.json not found — cannot resolve S3 bucket or CloudFront distribution"
fi

S3_BUCKET=$(jq -r ".[\"${STACK_NAME}\"].S3BucketName // empty" cdk-outputs.json)
CLOUDFRONT_URL=$(jq -r ".[\"${STACK_NAME}\"].CloudFrontURL // empty" cdk-outputs.json)
DISTRIBUTION_ID=$(jq -r ".[\"${STACK_NAME}\"].DistributionId // empty" cdk-outputs.json)

[[ -n "${S3_BUCKET}" ]]       || error "S3BucketName not found in cdk-outputs.json"
[[ -n "${CLOUDFRONT_URL}" ]]  || error "CloudFrontURL not found in cdk-outputs.json"
[[ -n "${DISTRIBUTION_ID}" ]] || error "DistributionId not found in cdk-outputs.json"

log "S3 Bucket        : ${S3_BUCKET}"
log "CloudFront URL   : ${CLOUDFRONT_URL}"
log "Distribution ID  : ${DISTRIBUTION_ID}"

# ---------------------------------------------------------------------------
# 7. Upload build artifacts to S3
# ---------------------------------------------------------------------------
log "Syncing '${OUTPUT_DIR}/' to s3://${S3_BUCKET}/..."
aws s3 sync "${OUTPUT_DIR}/" "s3://${S3_BUCKET}/" \
  --delete \
  --cache-control "public,max-age=31536000,immutable" \
  --exclude "*.html" \
  --exclude "service-worker.js" \
  --exclude "asset-manifest.json"

# HTML and service-worker files must not be aggressively cached
aws s3 sync "${OUTPUT_DIR}/" "s3://${S3_BUCKET}/" \
  --delete \
  --cache-control "no-cache,no-store,must-revalidate" \
  --exclude "*" \
  --include "*.html" \
  --include "service-worker.js" \
  --include "asset-manifest.json"

success "S3 upload complete"

# ---------------------------------------------------------------------------
# 8. Invalidate CloudFront cache
# ---------------------------------------------------------------------------
log "Creating CloudFront invalidation for distribution: ${DISTRIBUTION_ID}..."
INVALIDATION_ID=$(aws cloudfront create-invalidation \
  --distribution-id "${DISTRIBUTION_ID}" \
  --paths "/*" \
  --query 'Invalidation.Id' \
  --output text)
success "CloudFront invalidation created: ${INVALIDATION_ID}"

# ---------------------------------------------------------------------------
# Done
# ---------------------------------------------------------------------------
echo ""
echo -e "${GREEN}============================================================${NC}"
echo -e "${GREEN}  Deployment complete!${NC}"
echo -e "${GREEN}  Deployment ID  : ${DEPLOYMENT_ID}${NC}"
echo -e "${GREEN}  Stack Name     : ${STACK_NAME}${NC}"
echo -e "${GREEN}  S3 Bucket      : ${S3_BUCKET}${NC}"
echo -e "${GREEN}  CloudFront URL : ${CLOUDFRONT_URL}${NC}"
echo -e "${GREEN}  Invalidation   : ${INVALIDATION_ID}${NC}"
echo -e "${GREEN}============================================================${NC}"
