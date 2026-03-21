#!/usr/bin/env bash
# =============================================================================
# deploy.sh — Build, CDK bootstrap, and deploy React-Landing-Page-Template
# Deployment ID: React-Landing-Page-Template-1774086791
# =============================================================================
set -euo pipefail

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
DEPLOYMENT_ID="React-Landing-Page-Template-1774086791"
STACK_NAME="${DEPLOYMENT_ID}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INFRA_DIR="${REPO_ROOT}/infra"
BUILD_DIR="${REPO_ROOT}/build"

# Colours for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Colour

log()    { echo -e "${CYAN}[deploy]${NC} $*"; }
success(){ echo -e "${GREEN}[✔]${NC} $*"; }
warn()   { echo -e "${YELLOW}[warn]${NC} $*"; }
error()  { echo -e "${RED}[✘]${NC} $*" >&2; exit 1; }

# ---------------------------------------------------------------------------
# Step 0 — Validate prerequisites
# ---------------------------------------------------------------------------
log "Checking prerequisites..."

command -v node  >/dev/null 2>&1 || error "Node.js is not installed."
command -v npm   >/dev/null 2>&1 || error "npm is not installed."
command -v aws   >/dev/null 2>&1 || error "AWS CLI is not installed."

NODE_VER=$(node --version)
NPM_VER=$(npm --version)
AWS_VER=$(aws --version 2>&1 | awk '{print $1}')

success "Node.js  : ${NODE_VER}"
success "npm      : ${NPM_VER}"
success "AWS CLI  : ${AWS_VER}"

# Resolve CDK — prefer project-local binary, fall back to global
CDK_BIN=""
if [ -x "${INFRA_DIR}/node_modules/.bin/cdk" ]; then
  CDK_BIN="${INFRA_DIR}/node_modules/.bin/cdk"
elif command -v cdk >/dev/null 2>&1; then
  CDK_BIN="cdk"
else
  error "AWS CDK CLI not found. Run 'npm install' inside infra/ or 'npm install -g aws-cdk'."
fi
success "CDK      : $("${CDK_BIN}" --version 2>&1 | head -1)"

# Confirm AWS credentials are configured
AWS_ACCOUNT=$(aws sts get-caller-identity --query Account --output text 2>/dev/null) \
  || error "AWS credentials are not configured. Run 'aws configure' or set AWS_* env vars."
AWS_REGION="${AWS_DEFAULT_REGION:-${CDK_DEFAULT_REGION:-us-east-1}}"
success "AWS Account : ${AWS_ACCOUNT} (region: ${AWS_REGION})"

# ---------------------------------------------------------------------------
# Step 1 — Install frontend dependencies
# ---------------------------------------------------------------------------
log "Installing frontend dependencies (npm install)..."
cd "${REPO_ROOT}"
npm install --legacy-peer-deps
success "Frontend dependencies installed."

# ---------------------------------------------------------------------------
# Step 2 — Build the React application
# ---------------------------------------------------------------------------
log "Building React application (npm run build)..."
npm run build
[ -d "${BUILD_DIR}" ] || error "Build failed — '${BUILD_DIR}' directory not found."
BUILD_FILE_COUNT=$(find "${BUILD_DIR}" -type f | wc -l | tr -d ' ')
success "Build complete — ${BUILD_FILE_COUNT} files in ${BUILD_DIR}/"

# ---------------------------------------------------------------------------
# Step 3 — Install CDK infrastructure dependencies
# ---------------------------------------------------------------------------
log "Installing CDK infra dependencies..."
cd "${INFRA_DIR}"
npm install
success "CDK infra dependencies installed."

# ---------------------------------------------------------------------------
# Step 4 — Compile TypeScript CDK code
# ---------------------------------------------------------------------------
log "Compiling CDK TypeScript..."
npm run build
success "CDK TypeScript compiled."

# ---------------------------------------------------------------------------
# Step 5 — CDK Bootstrap
# ---------------------------------------------------------------------------
log "Bootstrapping CDK environment (account: ${AWS_ACCOUNT}, region: ${AWS_REGION})..."
"${CDK_BIN}" bootstrap \
  "aws://${AWS_ACCOUNT}/${AWS_REGION}" \
  --cloudformation-execution-policies arn:aws:iam::aws:policy/AdministratorAccess \
  --toolkit-stack-name CDKToolkit \
  --require-approval never \
  --app "node bin/infra.js"
success "CDK bootstrap complete."

# ---------------------------------------------------------------------------
# Step 6 — CDK Deploy
# ---------------------------------------------------------------------------
log "Deploying CDK stack '${STACK_NAME}'..."
"${CDK_BIN}" deploy "${STACK_NAME}" \
  --require-approval never \
  --outputs-file "${REPO_ROOT}/cdk-outputs.json" \
  --app "node bin/infra.js"
success "CDK deploy complete."

# ---------------------------------------------------------------------------
# Step 7 — Upload build assets to S3
# ---------------------------------------------------------------------------
log "Reading stack outputs from cdk-outputs.json..."
OUTPUTS_FILE="${REPO_ROOT}/cdk-outputs.json"

if [ ! -f "${OUTPUTS_FILE}" ]; then
  error "cdk-outputs.json not found — CDK deploy may have failed."
fi

S3_BUCKET=$(node -e "
  const o = require('${OUTPUTS_FILE}');
  const stack = Object.values(o)[0];
  const key = Object.keys(stack).find(k => k.includes('S3BucketName') || k.includes('Bucket'));
  if (!key) { console.error('S3BucketName output not found'); process.exit(1); }
  console.log(stack[key]);
")

CF_DIST_ID=$(node -e "
  const o = require('${OUTPUTS_FILE}');
  const stack = Object.values(o)[0];
  const key = Object.keys(stack).find(k => k.includes('DistributionId'));
  if (!key) { console.error('CloudFrontDistributionId output not found'); process.exit(1); }
  console.log(stack[key]);
")

CF_URL=$(node -e "
  const o = require('${OUTPUTS_FILE}');
  const stack = Object.values(o)[0];
  const key = Object.keys(stack).find(k => k.includes('DistributionUrl') || k.includes('Url'));
  if (!key) { console.error('CloudFrontDistributionUrl output not found'); process.exit(1); }
  console.log(stack[key]);
")

success "S3 Bucket           : ${S3_BUCKET}"
success "CloudFront Dist ID  : ${CF_DIST_ID}"
success "CloudFront URL      : ${CF_URL}"

log "Syncing build assets to s3://${S3_BUCKET} ..."
cd "${REPO_ROOT}"

# Upload immutable hashed assets with long-lived cache
aws s3 sync "${BUILD_DIR}/static" "s3://${S3_BUCKET}/static" \
  --cache-control "public,max-age=31536000,immutable" \
  --delete

# Upload remaining files (index.html, manifest, etc.) with no-cache
aws s3 sync "${BUILD_DIR}" "s3://${S3_BUCKET}" \
  --cache-control "public,max-age=0,must-revalidate" \
  --exclude "static/*" \
  --delete

success "Build assets uploaded to S3."

# ---------------------------------------------------------------------------
# Step 8 — CloudFront cache invalidation
# ---------------------------------------------------------------------------
log "Creating CloudFront cache invalidation for distribution ${CF_DIST_ID}..."
INVALIDATION_ID=$(aws cloudfront create-invalidation \
  --distribution-id "${CF_DIST_ID}" \
  --paths "/*" \
  --query 'Invalidation.Id' \
  --output text)
success "Invalidation created: ${INVALIDATION_ID}"

# ---------------------------------------------------------------------------
# Done
# ---------------------------------------------------------------------------
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Deployment complete!${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e "  Deployment ID  : ${DEPLOYMENT_ID}"
echo -e "  Stack Name     : ${STACK_NAME}"
echo -e "  S3 Bucket      : ${S3_BUCKET}"
echo -e "  CloudFront ID  : ${CF_DIST_ID}"
echo -e "  CloudFront URL : ${CF_URL}"
echo -e "  Invalidation   : ${INVALIDATION_ID}"
echo -e "${GREEN}========================================${NC}"
