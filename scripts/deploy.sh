#!/usr/bin/env bash
# =============================================================================
# deploy.sh — Full deployment script for React-Landing-Page-Template
# Deployment ID: React-Landing-Page-Template-1773955421
#
# Steps:
#   1. Install frontend dependencies & build the React app
#   2. Install CDK dependencies (infra/)
#   3. Bootstrap the CDK environment (idempotent)
#   4. Deploy CDK stack (S3 + CloudFront)
#   5. Sync build artifacts to S3
#   6. Invalidate CloudFront cache
# =============================================================================

set -euo pipefail

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
DEPLOYMENT_ID="React-Landing-Page-Template-1773955421"
STACK_NAME="${DEPLOYMENT_ID}"
AWS_REGION="${AWS_DEFAULT_REGION:-us-east-1}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="${REPO_ROOT}/build"
INFRA_DIR="${REPO_ROOT}/infra"

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
log()  { echo "[deploy] $*"; }
step() { echo ""; echo "==> $*"; }
die()  { echo "[ERROR] $*" >&2; exit 1; }

# ---------------------------------------------------------------------------
# Step 1 — Build the React application
# ---------------------------------------------------------------------------
step "Step 1: Install frontend dependencies & build"

cd "${REPO_ROOT}"

# Prefer npm (yarn may not be available in all environments)
if command -v yarn &>/dev/null; then
  log "Using yarn"
  yarn install --frozen-lockfile
  yarn build
else
  log "yarn not found — using npm"
  npm ci
  npm run build
fi

[[ -d "${BUILD_DIR}" ]] || die "Build directory '${BUILD_DIR}' not found after build."
log "Build succeeded. Output: ${BUILD_DIR}"

# ---------------------------------------------------------------------------
# Step 2 — Install CDK infrastructure dependencies
# ---------------------------------------------------------------------------
step "Step 2: Install CDK (infra/) dependencies"

cd "${INFRA_DIR}"
npm ci
log "CDK dependencies installed."

# ---------------------------------------------------------------------------
# Step 3 — Ensure CDK CLI is available
# ---------------------------------------------------------------------------
step "Step 3: Verify CDK CLI"

if ! command -v cdk &>/dev/null; then
  log "CDK CLI not found globally — installing aws-cdk globally via npm"
  npm install -g aws-cdk
fi

CDK_VERSION="$(cdk --version 2>/dev/null || echo 'unknown')"
log "CDK CLI version: ${CDK_VERSION}"

# ---------------------------------------------------------------------------
# Step 4 — Bootstrap CDK environment (idempotent)
# ---------------------------------------------------------------------------
step "Step 4: CDK bootstrap"

AWS_ACCOUNT="$(aws sts get-caller-identity --query Account --output text)"
log "AWS Account: ${AWS_ACCOUNT}  Region: ${AWS_REGION}"

cd "${INFRA_DIR}"
cdk bootstrap "aws://${AWS_ACCOUNT}/${AWS_REGION}" \
  --toolkit-stack-name CDKToolkit \
  --cloudformation-execution-policies arn:aws:iam::aws:policy/AdministratorAccess
log "CDK bootstrap complete."

# ---------------------------------------------------------------------------
# Step 5 — Deploy CDK stack (S3 bucket + CloudFront distribution)
# ---------------------------------------------------------------------------
step "Step 5: CDK deploy stack '${STACK_NAME}'"

cd "${INFRA_DIR}"
cdk deploy "${STACK_NAME}" \
  --require-approval never \
  --outputs-file /tmp/cdk-outputs.json

log "CDK deploy complete. Outputs written to /tmp/cdk-outputs.json"
cat /tmp/cdk-outputs.json

# Parse outputs
BUCKET_NAME="$(jq -r ".\"${STACK_NAME}\".BucketName" /tmp/cdk-outputs.json)"
DISTRIBUTION_ID="$(jq -r ".\"${STACK_NAME}\".DistributionId" /tmp/cdk-outputs.json)"
CLOUDFRONT_URL="$(jq -r ".\"${STACK_NAME}\".CloudFrontURL" /tmp/cdk-outputs.json)"

[[ -n "${BUCKET_NAME}"      && "${BUCKET_NAME}"      != "null" ]] || die "Could not parse BucketName from CDK outputs."
[[ -n "${DISTRIBUTION_ID}"  && "${DISTRIBUTION_ID}"  != "null" ]] || die "Could not parse DistributionId from CDK outputs."
[[ -n "${CLOUDFRONT_URL}"   && "${CLOUDFRONT_URL}"   != "null" ]] || die "Could not parse CloudFrontURL from CDK outputs."

log "S3 Bucket:            ${BUCKET_NAME}"
log "CloudFront Dist ID:   ${DISTRIBUTION_ID}"
log "CloudFront URL:       ${CLOUDFRONT_URL}"

# ---------------------------------------------------------------------------
# Step 6 — Upload build artifacts to S3
# ---------------------------------------------------------------------------
step "Step 6: Upload build artifacts to S3 bucket '${BUCKET_NAME}'"

cd "${REPO_ROOT}"

# Upload all static assets with long-lived cache headers
# (CRA produces content-hashed filenames for JS/CSS/media)
aws s3 sync "${BUILD_DIR}/" "s3://${BUCKET_NAME}/" \
  --delete \
  --exclude "index.html" \
  --cache-control "public,max-age=31536000,immutable"

# Upload index.html with no-cache headers so browsers always fetch the latest
aws s3 cp "${BUILD_DIR}/index.html" "s3://${BUCKET_NAME}/index.html" \
  --cache-control "no-cache,no-store,must-revalidate" \
  --content-type "text/html"

log "S3 sync complete."

# ---------------------------------------------------------------------------
# Step 7 — Invalidate CloudFront cache
# ---------------------------------------------------------------------------
step "Step 7: Invalidate CloudFront distribution '${DISTRIBUTION_ID}'"

INVALIDATION_ID="$(aws cloudfront create-invalidation \
  --distribution-id "${DISTRIBUTION_ID}" \
  --paths "/*" \
  --query 'Invalidation.Id' \
  --output text)"

log "Invalidation created: ${INVALIDATION_ID}"
log "Waiting for invalidation to complete..."
aws cloudfront wait invalidation-completed \
  --distribution-id "${DISTRIBUTION_ID}" \
  --id "${INVALIDATION_ID}"
log "Invalidation complete."

# ---------------------------------------------------------------------------
# Done
# ---------------------------------------------------------------------------
echo ""
echo "============================================================"
echo " Deployment complete!"
echo " Deployment ID : ${DEPLOYMENT_ID}"
echo " S3 Bucket     : ${BUCKET_NAME}"
echo " Distribution  : ${DISTRIBUTION_ID}"
echo " Site URL      : ${CLOUDFRONT_URL}"
echo "============================================================"
