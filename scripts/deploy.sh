#!/usr/bin/env bash
# =============================================================================
# deploy.sh — Full deployment script for React-Landing-Page-Template
# Deployment ID: React-Landing-Page-Template-1774090091
#
# Steps:
#   1. Install frontend dependencies
#   2. Build the React application (create-react-app / yarn build)
#   3. Install CDK infra dependencies
#   4. CDK Bootstrap (idempotent — safe to re-run)
#   5. CDK Deploy   (synthesise + deploy S3 + CloudFront stack)
#   6. Upload build artefacts to S3
#   7. Invalidate CloudFront cache
# =============================================================================

set -euo pipefail

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
DEPLOYMENT_ID="React-Landing-Page-Template-1774090091"
STACK_NAME="${DEPLOYMENT_ID}"
INFRA_DIR="infra"
BUILD_DIR="build"

# Colours for log output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Colour

log()    { echo -e "${CYAN}[deploy]${NC} $*"; }
success(){ echo -e "${GREEN}[deploy] ✔ $*${NC}"; }
warn()   { echo -e "${YELLOW}[deploy] ⚠ $*${NC}"; }
error()  { echo -e "${RED}[deploy] ✖ $*${NC}" >&2; }

# ---------------------------------------------------------------------------
# Helper: require a command to be present
# ---------------------------------------------------------------------------
require() {
  if ! command -v "$1" &>/dev/null; then
    error "Required tool '$1' is not installed. Please install it and retry."
    exit 1
  fi
}

# ---------------------------------------------------------------------------
# 0. Pre-flight checks
# ---------------------------------------------------------------------------
log "Running pre-flight checks..."
require node
require yarn
require aws

# CDK is installed locally inside infra/node_modules — use that path
CDK_BIN="$(pwd)/${INFRA_DIR}/node_modules/.bin/cdk"
if [[ ! -x "${CDK_BIN}" ]]; then
  warn "Local CDK binary not found at ${CDK_BIN}; falling back to globally installed cdk"
  require cdk
  CDK_BIN="cdk"
fi

log "Node  : $(node --version)"
log "Yarn  : $(yarn --version)"
log "AWS   : $(aws --version 2>&1 | head -n1)"
log "CDK   : $("${CDK_BIN}" --version 2>&1 | head -n1)"

AWS_ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
AWS_REGION=${AWS_DEFAULT_REGION:-${AWS_REGION:-us-east-1}}
log "Account: ${AWS_ACCOUNT}  Region: ${AWS_REGION}"

# ---------------------------------------------------------------------------
# 1. Install frontend dependencies
# ---------------------------------------------------------------------------
log "Step 1/7 — Installing frontend dependencies..."
yarn install --frozen-lockfile
success "Frontend dependencies installed."

# ---------------------------------------------------------------------------
# 2. Build the React application
# ---------------------------------------------------------------------------
log "Step 2/7 — Building React application (yarn build)..."
yarn build
success "React build complete. Output directory: ${BUILD_DIR}/"

# ---------------------------------------------------------------------------
# 3. Install CDK infra dependencies
# ---------------------------------------------------------------------------
log "Step 3/7 — Installing CDK infra dependencies..."
(cd "${INFRA_DIR}" && npm install)
success "CDK infra dependencies installed."

# ---------------------------------------------------------------------------
# 4. CDK Bootstrap
# ---------------------------------------------------------------------------
log "Step 4/7 — Bootstrapping CDK environment (account: ${AWS_ACCOUNT}, region: ${AWS_REGION})..."
(
  cd "${INFRA_DIR}"
  "${CDK_BIN}" bootstrap \
    "aws://${AWS_ACCOUNT}/${AWS_REGION}" \
    --toolkit-stack-name CDKToolkit \
    --cloudformation-execution-policies arn:aws:iam::aws:policy/AdministratorAccess \
    2>&1
)
success "CDK bootstrap complete."

# ---------------------------------------------------------------------------
# 5. CDK Deploy
# ---------------------------------------------------------------------------
log "Step 5/7 — Deploying CDK stack '${STACK_NAME}'..."
(
  cd "${INFRA_DIR}"
  "${CDK_BIN}" deploy "${STACK_NAME}" \
    --require-approval never \
    --outputs-file ../cdk-outputs.json \
    2>&1
)
success "CDK deploy complete. Stack outputs written to cdk-outputs.json."

# ---------------------------------------------------------------------------
# 6. Parse stack outputs
# ---------------------------------------------------------------------------
log "Step 6/7 — Parsing CDK stack outputs..."
if [[ ! -f cdk-outputs.json ]]; then
  error "cdk-outputs.json not found. CDK deploy may have failed."
  exit 1
fi

BUCKET_NAME=$(python3 -c "
import json, sys
with open('cdk-outputs.json') as f:
    o = json.load(f)
stacks = list(o.values())
for stack in stacks:
    for k, v in stack.items():
        if 'BucketName' in k:
            print(v)
            sys.exit(0)
" 2>/dev/null || true)

DISTRIBUTION_ID=$(python3 -c "
import json, sys
with open('cdk-outputs.json') as f:
    o = json.load(f)
stacks = list(o.values())
for stack in stacks:
    for k, v in stack.items():
        if 'DistributionId' in k:
            print(v)
            sys.exit(0)
" 2>/dev/null || true)

DISTRIBUTION_URL=$(python3 -c "
import json, sys
with open('cdk-outputs.json') as f:
    o = json.load(f)
stacks = list(o.values())
for stack in stacks:
    for k, v in stack.items():
        if 'DistributionUrl' in k:
            print(v)
            sys.exit(0)
" 2>/dev/null || true)

if [[ -z "${BUCKET_NAME}" ]]; then
  error "Could not determine S3 bucket name from cdk-outputs.json."
  cat cdk-outputs.json
  exit 1
fi

log "  S3 Bucket      : ${BUCKET_NAME}"
log "  Distribution ID: ${DISTRIBUTION_ID}"
log "  Distribution URL: ${DISTRIBUTION_URL}"

# ---------------------------------------------------------------------------
# 7. Upload build artefacts to S3
# ---------------------------------------------------------------------------
log "Step 7a/7 — Syncing build/ to s3://${BUCKET_NAME}/..."

# Upload all assets except index.html with long-lived cache headers
# (react-scripts creates content-hashed filenames for JS/CSS)
aws s3 sync "${BUILD_DIR}/" "s3://${BUCKET_NAME}/" \
  --delete \
  --exclude "index.html" \
  --cache-control "public, max-age=31536000, immutable"

# Upload index.html with no-cache so browsers always fetch the latest version
log "Step 7b/7 — Uploading index.html with no-cache headers..."
aws s3 cp "${BUILD_DIR}/index.html" "s3://${BUCKET_NAME}/index.html" \
  --cache-control "no-cache, no-store, must-revalidate" \
  --content-type "text/html"

success "S3 upload complete."

# ---------------------------------------------------------------------------
# 8. Invalidate CloudFront cache
# ---------------------------------------------------------------------------
if [[ -n "${DISTRIBUTION_ID}" ]]; then
  log "Step 8/7 — Creating CloudFront cache invalidation for distribution ${DISTRIBUTION_ID}..."
  INVALIDATION_ID=$(aws cloudfront create-invalidation \
    --distribution-id "${DISTRIBUTION_ID}" \
    --paths "/*" \
    --query 'Invalidation.Id' \
    --output text)
  success "Invalidation created: ${INVALIDATION_ID}"
else
  warn "Distribution ID not found — skipping CloudFront invalidation."
fi

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
echo ""
echo -e "${GREEN}============================================================${NC}"
echo -e "${GREEN}  Deployment complete!${NC}"
echo -e "${GREEN}============================================================${NC}"
echo -e "  Deployment ID  : ${DEPLOYMENT_ID}"
echo -e "  S3 Bucket      : ${BUCKET_NAME}"
echo -e "  Distribution ID: ${DISTRIBUTION_ID:-<unknown>}"
echo -e "  Live URL        : ${DISTRIBUTION_URL:-<unknown>}"
if [[ -n "${INVALIDATION_ID:-}" ]]; then
  echo -e "  Invalidation ID : ${INVALIDATION_ID}"
fi
echo -e "${GREEN}============================================================${NC}"
