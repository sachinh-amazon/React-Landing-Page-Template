#!/usr/bin/env bash
# =============================================================================
# deploy.sh — Full deployment script for React-Landing-Page-Template
# Deployment ID: React-Landing-Page-Template-1774211860
# Stack Name:    FrontendStack-React-Landing-Page-Template-1774211860
# =============================================================================

set -euo pipefail

# ── Configuration ─────────────────────────────────────────────────────────────
DEPLOYMENT_ID="React-Landing-Page-Template-1774211860"
STACK_NAME="FrontendStack-${DEPLOYMENT_ID}"
AWS_REGION="${AWS_DEFAULT_REGION:-us-east-1}"
BUILD_DIR="build"
INFRA_DIR="infra"

# Colours for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Colour

# ── Helpers ───────────────────────────────────────────────────────────────────
log()     { echo -e "${CYAN}[deploy]${NC} $*"; }
success() { echo -e "${GREEN}[✔]${NC} $*"; }
warn()    { echo -e "${YELLOW}[warn]${NC} $*"; }
error()   { echo -e "${RED}[✘] ERROR:${NC} $*" >&2; exit 1; }

# ── Resolve repo root (script may be called from anywhere) ────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${REPO_ROOT}"
log "Working directory: ${REPO_ROOT}"

# =============================================================================
# STEP 1 — Install application dependencies
# =============================================================================
log "Step 1/6 — Installing application dependencies (yarn install)..."
yarn install --frozen-lockfile
success "Application dependencies installed."

# =============================================================================
# STEP 2 — Build the React application
# =============================================================================
log "Step 2/6 — Building the React application (yarn build)..."
yarn build
[[ -d "${BUILD_DIR}" ]] || error "Build directory '${BUILD_DIR}' was not created. Build may have failed."
FILE_COUNT=$(find "${BUILD_DIR}" -type f | wc -l | tr -d ' ')
success "Build complete — ${FILE_COUNT} files in ${BUILD_DIR}/."

# =============================================================================
# STEP 3 — CDK Bootstrap
# =============================================================================
log "Step 3/6 — Bootstrapping CDK environment (account/region)..."
AWS_ACCOUNT="$(aws sts get-caller-identity --query Account --output text)"
log "  AWS Account : ${AWS_ACCOUNT}"
log "  AWS Region  : ${AWS_REGION}"

cd "${REPO_ROOT}/${INFRA_DIR}"
npx cdk bootstrap \
    "aws://${AWS_ACCOUNT}/${AWS_REGION}" \
    --toolkit-stack-name CDKToolkit \
    --require-approval never
success "CDK bootstrap complete."

# =============================================================================
# STEP 4 — CDK Deploy (provision S3 + CloudFront)
# =============================================================================
log "Step 4/6 — Deploying CDK stack '${STACK_NAME}'..."
npx cdk deploy "${STACK_NAME}" \
    --require-approval never \
    --outputs-file "${REPO_ROOT}/cdk-outputs.json" \
    --context deploymentId="${DEPLOYMENT_ID}"
success "CDK stack deployed."

# ── Read CDK outputs ──────────────────────────────────────────────────────────
cd "${REPO_ROOT}"
S3_BUCKET="$(jq -r ".\"${STACK_NAME}\".S3BucketName"          cdk-outputs.json 2>/dev/null || true)"
CF_URL="$(jq    -r ".\"${STACK_NAME}\".CloudFrontURL"          cdk-outputs.json 2>/dev/null || true)"
CF_ID="$(jq     -r ".\"${STACK_NAME}\".CloudFrontDistributionId" cdk-outputs.json 2>/dev/null || true)"

# Fallback: query CloudFormation directly if jq/outputs file unavailable
if [[ -z "${S3_BUCKET}" || "${S3_BUCKET}" == "null" ]]; then
    S3_BUCKET="$(aws cloudformation describe-stacks \
        --stack-name "${STACK_NAME}" \
        --query "Stacks[0].Outputs[?OutputKey=='S3BucketName'].OutputValue" \
        --output text)"
fi
if [[ -z "${CF_URL}" || "${CF_URL}" == "null" ]]; then
    CF_URL="$(aws cloudformation describe-stacks \
        --stack-name "${STACK_NAME}" \
        --query "Stacks[0].Outputs[?OutputKey=='CloudFrontURL'].OutputValue" \
        --output text)"
fi
if [[ -z "${CF_ID}" || "${CF_ID}" == "null" ]]; then
    CF_ID="$(aws cloudformation describe-stacks \
        --stack-name "${STACK_NAME}" \
        --query "Stacks[0].Outputs[?OutputKey=='CloudFrontDistributionId'].OutputValue" \
        --output text)"
fi

[[ -n "${S3_BUCKET}" && "${S3_BUCKET}" != "null" ]] || error "Could not determine S3 bucket name from stack outputs."
[[ -n "${CF_ID}"     && "${CF_ID}"     != "null" ]] || error "Could not determine CloudFront distribution ID from stack outputs."

log "  S3 Bucket             : ${S3_BUCKET}"
log "  CloudFront URL        : ${CF_URL}"
log "  CloudFront Dist. ID   : ${CF_ID}"

# =============================================================================
# STEP 5 — Upload build artifacts to S3
# =============================================================================
log "Step 5/6 — Uploading build artifacts to s3://${S3_BUCKET}..."

# Upload all assets (except index.html) with long-lived cache headers
aws s3 sync "${BUILD_DIR}/" "s3://${S3_BUCKET}/" \
    --delete \
    --exclude "index.html" \
    --cache-control "public, max-age=31536000, immutable" \
    --region "${AWS_REGION}"

# Upload index.html with no-cache so browsers always fetch the latest shell
aws s3 cp "${BUILD_DIR}/index.html" "s3://${S3_BUCKET}/index.html" \
    --cache-control "no-cache, no-store, must-revalidate" \
    --content-type "text/html" \
    --region "${AWS_REGION}"

success "Build artifacts uploaded to S3."

# =============================================================================
# STEP 6 — Invalidate CloudFront cache
# =============================================================================
log "Step 6/6 — Creating CloudFront cache invalidation for distribution ${CF_ID}..."
INVALIDATION_ID="$(aws cloudfront create-invalidation \
    --distribution-id "${CF_ID}" \
    --paths "/*" \
    --query "Invalidation.Id" \
    --output text)"
success "Invalidation created: ${INVALIDATION_ID}"

# =============================================================================
# Done — print summary
# =============================================================================
echo ""
echo -e "${GREEN}══════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  Deployment complete!${NC}"
echo -e "${GREEN}══════════════════════════════════════════════════════${NC}"
echo -e "  Deployment ID     : ${DEPLOYMENT_ID}"
echo -e "  Stack Name        : ${STACK_NAME}"
echo -e "  S3 Bucket         : ${S3_BUCKET}"
echo -e "  CloudFront URL    : ${CF_URL}"
echo -e "  Invalidation ID   : ${INVALIDATION_ID}"
echo -e "${GREEN}══════════════════════════════════════════════════════${NC}"
echo ""
