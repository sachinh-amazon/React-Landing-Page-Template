#!/usr/bin/env bash
# =============================================================================
# deploy.sh — Build, bootstrap, and deploy React-Landing-Page-Template
# Deployment ID: React-Landing-Page-Template-1774171802
# =============================================================================
set -euo pipefail

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
BOLD='\033[1m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Colour

log()    { echo -e "${BOLD}[deploy]${NC} $*"; }
success(){ echo -e "${GREEN}[deploy] ✔ $*${NC}"; }
warn()   { echo -e "${YELLOW}[deploy] ⚠ $*${NC}"; }
error()  { echo -e "${RED}[deploy] ✖ $*${NC}" >&2; exit 1; }

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
DEPLOYMENT_ID="React-Landing-Page-Template-1774171802"
STACK_NAME="${DEPLOYMENT_ID}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="${REPO_ROOT}/build"
INFRA_DIR="${REPO_ROOT}/infra"

log "Repository root : ${REPO_ROOT}"
log "Stack name      : ${STACK_NAME}"
log "Build output    : ${BUILD_DIR}"

# ---------------------------------------------------------------------------
# 1. Prerequisites check
# ---------------------------------------------------------------------------
log "Step 1/5 — Checking prerequisites..."

command -v node  >/dev/null 2>&1 || error "node is not installed."
command -v yarn  >/dev/null 2>&1 || error "yarn is not installed."
command -v aws   >/dev/null 2>&1 || error "AWS CLI is not installed."
command -v cdk   >/dev/null 2>&1 || { command -v npx >/dev/null 2>&1 && CDK_CMD="npx cdk"; } || error "CDK CLI is not installed."
CDK_CMD="${CDK_CMD:-cdk}"

AWS_ACCOUNT=$(aws sts get-caller-identity --query Account --output text 2>/dev/null) \
  || error "AWS credentials are not configured. Run 'aws configure' or set AWS_* environment variables."
AWS_REGION="${AWS_DEFAULT_REGION:-${CDK_DEFAULT_REGION:-$(aws configure get region 2>/dev/null || echo 'us-east-1')}}"

success "Node  : $(node --version)"
success "Yarn  : $(yarn --version)"
success "AWS   : $(aws --version 2>&1 | head -1)"
success "CDK   : $(${CDK_CMD} --version 2>&1 | head -1)"
success "Account: ${AWS_ACCOUNT} | Region: ${AWS_REGION}"

export CDK_DEFAULT_ACCOUNT="${AWS_ACCOUNT}"
export CDK_DEFAULT_REGION="${AWS_REGION}"

# ---------------------------------------------------------------------------
# 2. Install frontend dependencies
# ---------------------------------------------------------------------------
log "Step 2/5 — Installing frontend dependencies..."
cd "${REPO_ROOT}"
yarn install --frozen-lockfile
success "Frontend dependencies installed."

# ---------------------------------------------------------------------------
# 3. Build the React application
# ---------------------------------------------------------------------------
log "Step 3/5 — Building the React application (yarn build)..."
yarn build
[[ -d "${BUILD_DIR}" ]] || error "Build failed: '${BUILD_DIR}' directory not found."
FILE_COUNT=$(find "${BUILD_DIR}" -type f | wc -l | tr -d ' ')
success "Build complete — ${FILE_COUNT} files in '${BUILD_DIR}'."

# ---------------------------------------------------------------------------
# 4. CDK bootstrap (idempotent — safe to run every time)
# ---------------------------------------------------------------------------
log "Step 4/5 — Bootstrapping CDK environment (account: ${AWS_ACCOUNT}, region: ${AWS_REGION})..."
cd "${INFRA_DIR}"

# Install infra dependencies if needed
if [[ ! -d "${INFRA_DIR}/node_modules" ]]; then
  log "Installing CDK infra dependencies..."
  npm install
fi

${CDK_CMD} bootstrap \
  "aws://${AWS_ACCOUNT}/${AWS_REGION}" \
  --app "npx ts-node --prefer-ts-exts bin/infra.ts" \
  || error "CDK bootstrap failed."
success "CDK bootstrap complete."

# ---------------------------------------------------------------------------
# 5. CDK deploy
# ---------------------------------------------------------------------------
log "Step 5/5 — Deploying stack '${STACK_NAME}'..."
${CDK_CMD} deploy "${STACK_NAME}" \
  --app "npx ts-node --prefer-ts-exts bin/infra.ts" \
  --require-approval never \
  --outputs-file "${REPO_ROOT}/cdk-outputs.json" \
  || error "CDK deploy failed."

success "Stack '${STACK_NAME}' deployed successfully."

# ---------------------------------------------------------------------------
# Post-deploy: Print outputs
# ---------------------------------------------------------------------------
if [[ -f "${REPO_ROOT}/cdk-outputs.json" ]]; then
  log "Stack outputs:"
  cat "${REPO_ROOT}/cdk-outputs.json"

  # Extract key values (jq optional)
  if command -v jq >/dev/null 2>&1; then
    BUCKET_NAME=$(jq -r ".\"${STACK_NAME}\".BucketName // empty" "${REPO_ROOT}/cdk-outputs.json")
    DIST_ID=$(jq -r ".\"${STACK_NAME}\".DistributionId // empty" "${REPO_ROOT}/cdk-outputs.json")
    CF_URL=$(jq -r ".\"${STACK_NAME}\".CloudFrontURL // empty" "${REPO_ROOT}/cdk-outputs.json")

    [[ -n "${BUCKET_NAME}" ]] && success "S3 Bucket       : ${BUCKET_NAME}"
    [[ -n "${DIST_ID}"     ]] && success "Distribution ID : ${DIST_ID}"
    [[ -n "${CF_URL}"      ]] && success "CloudFront URL  : ${CF_URL}"
  fi
fi

echo ""
success "Deployment complete! 🚀"
