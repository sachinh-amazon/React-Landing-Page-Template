#!/usr/bin/env bash
# =============================================================================
# deploy.sh — Build, CDK Bootstrap, and Deploy for React-Landing-Page-Template
# Deployment ID: React-Landing-Page-Template-1773954538
# =============================================================================
set -euo pipefail

# ── Configuration ─────────────────────────────────────────────────────────────
DEPLOYMENT_ID="React-Landing-Page-Template-1773954538"
STACK_NAME="${DEPLOYMENT_ID}"
S3_BUCKET="react-landing-page-template-1773954538"
AWS_REGION="${AWS_REGION:-us-east-1}"
AWS_ACCOUNT_ID="${AWS_ACCOUNT_ID:-472069242503}"

# Tool paths — work around broken NODE_OPTIONS preload in this environment
export NODE_OPTIONS=""
YARN="node /usr/lib/node_modules/yarn/bin/yarn.js"
CDK="node /usr/lib/node_modules/aws-cdk/bin/cdk"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INFRA_DIR="${REPO_ROOT}/infra"
BUILD_DIR="${REPO_ROOT}/build"

# ── Helpers ────────────────────────────────────────────────────────────────────
log()  { echo "[$(date '+%H:%M:%S')] $*"; }
step() { echo; echo "══════════════════════════════════════════"; echo "  $*"; echo "══════════════════════════════════════════"; }
die()  { echo "❌  ERROR: $*" >&2; exit 1; }

# ── Step 1 — Install root dependencies ────────────────────────────────────────
step "1/5  Installing root dependencies"
cd "${REPO_ROOT}"
${YARN} install --frozen-lockfile
log "✅  Root dependencies installed."

# ── Step 2 — Build the React application ──────────────────────────────────────
step "2/5  Building React application (create-react-app)"
cd "${REPO_ROOT}"
${YARN} build
[[ -d "${BUILD_DIR}" ]] || die "Build directory '${BUILD_DIR}' not found after build."
FILE_COUNT=$(find "${BUILD_DIR}" -type f | wc -l | tr -d ' ')
log "✅  Build complete — ${FILE_COUNT} files in ${BUILD_DIR}/"

# ── Step 3 — CDK Bootstrap ────────────────────────────────────────────────────
step "3/5  CDK Bootstrap (aws://${AWS_ACCOUNT_ID}/${AWS_REGION})"
cd "${INFRA_DIR}"
${CDK} bootstrap "aws://${AWS_ACCOUNT_ID}/${AWS_REGION}" \
  --require-approval never \
  --output cdk.out
log "✅  CDK bootstrap complete."

# ── Step 4 — CDK Deploy ───────────────────────────────────────────────────────
step "4/5  Deploying CDK stack: ${STACK_NAME}"
cd "${INFRA_DIR}"
${CDK} deploy "${STACK_NAME}" \
  --require-approval never \
  --outputs-file cdk-outputs.json \
  --output cdk.out
log "✅  CDK deploy complete."

# ── Step 5 — Extract outputs & report ─────────────────────────────────────────
step "5/5  Extracting deployment outputs"
cd "${INFRA_DIR}"

if [[ -f cdk-outputs.json ]]; then
  CLOUDFRONT_URL=$(node -e "
    const o = require('./cdk-outputs.json');
    const stack = o['${STACK_NAME}'] || {};
    const key = Object.keys(stack).find(k => k.toLowerCase().includes('cloudfront'));
    console.log(key ? stack[key] : '');
  " 2>/dev/null || true)

  DISTRIBUTION_ID=$(node -e "
    const o = require('./cdk-outputs.json');
    const stack = o['${STACK_NAME}'] || {};
    const key = Object.keys(stack).find(k => k.toLowerCase().includes('distribution'));
    console.log(key ? stack[key] : '');
  " 2>/dev/null || true)

  BUCKET_NAME=$(node -e "
    const o = require('./cdk-outputs.json');
    const stack = o['${STACK_NAME}'] || {};
    const key = Object.keys(stack).find(k => k.toLowerCase().includes('bucket'));
    console.log(key ? stack[key] : '');
  " 2>/dev/null || true)
else
  log "⚠️  cdk-outputs.json not found; falling back to CloudFormation describe."
  CLOUDFRONT_URL=$(aws cloudformation describe-stacks \
    --stack-name "${STACK_NAME}" --region "${AWS_REGION}" \
    --query "Stacks[0].Outputs[?OutputKey=='CloudFrontURL'].OutputValue" \
    --output text 2>/dev/null || true)
  DISTRIBUTION_ID=$(aws cloudformation describe-stacks \
    --stack-name "${STACK_NAME}" --region "${AWS_REGION}" \
    --query "Stacks[0].Outputs[?OutputKey=='DistributionId'].OutputValue" \
    --output text 2>/dev/null || true)
  BUCKET_NAME=$(aws cloudformation describe-stacks \
    --stack-name "${STACK_NAME}" --region "${AWS_REGION}" \
    --query "Stacks[0].Outputs[?OutputKey=='BucketName'].OutputValue" \
    --output text 2>/dev/null || true)
fi

echo
log "══════════════════════════════════════════"
log "  Deployment complete 🚀"
log "══════════════════════════════════════════"
log "  Deployment ID : ${DEPLOYMENT_ID}"
log "  Stack Name    : ${STACK_NAME}"
log "  S3 Bucket     : ${BUCKET_NAME:-${S3_BUCKET}}"
log "  Distribution  : ${DISTRIBUTION_ID:-(see AWS console)}"
log "  CloudFront URL: ${CLOUDFRONT_URL:-(see AWS console)}"
log "  Build Files   : ${FILE_COUNT}"
log "══════════════════════════════════════════"
