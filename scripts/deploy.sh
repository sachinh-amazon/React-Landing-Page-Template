#!/usr/bin/env bash
# =============================================================================
# deploy.sh — Build, bootstrap, and deploy React-Landing-Page-Template
# Deployment ID: React-Landing-Page-Template-1773952674
# =============================================================================
set -euo pipefail

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
DEPLOYMENT_ID="React-Landing-Page-Template-1773952674"
STACK_NAME="${DEPLOYMENT_ID}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INFRA_DIR="${REPO_ROOT}/infra"
BUILD_DIR="${REPO_ROOT}/build"
AWS_REGION="${AWS_REGION:-us-east-1}"

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
log()  { echo "[$(date '+%Y-%m-%dT%H:%M:%S')] $*"; }
err()  { echo "[$(date '+%Y-%m-%dT%H:%M:%S')] ERROR: $*" >&2; }
die()  { err "$*"; exit 1; }

# ---------------------------------------------------------------------------
# Pre-flight checks
# ---------------------------------------------------------------------------
log "=== Pre-flight checks ==="

command -v node  >/dev/null 2>&1 || die "node is not installed."
command -v yarn  >/dev/null 2>&1 || die "yarn is not installed."
command -v aws   >/dev/null 2>&1 || die "AWS CLI is not installed."
command -v cdk   >/dev/null 2>&1 || die "AWS CDK CLI is not installed. Run: npm install -g aws-cdk"

NODE_VERSION=$(node --version)
YARN_VERSION=$(yarn --version)
CDK_VERSION=$(cdk --version)
log "  node   : ${NODE_VERSION}"
log "  yarn   : ${YARN_VERSION}"
log "  cdk    : ${CDK_VERSION}"

AWS_ACCOUNT=$(aws sts get-caller-identity --query Account --output text 2>/dev/null) \
  || die "AWS credentials are not configured or invalid. Run: aws configure"
log "  AWS account : ${AWS_ACCOUNT}"
log "  AWS region  : ${AWS_REGION}"

# ---------------------------------------------------------------------------
# Step 1 — Install frontend dependencies
# ---------------------------------------------------------------------------
log ""
log "=== Step 1/5: Installing frontend dependencies ==="
cd "${REPO_ROOT}"
yarn install --frozen-lockfile

# ---------------------------------------------------------------------------
# Step 2 — Build the React application
# ---------------------------------------------------------------------------
log ""
log "=== Step 2/5: Building React application ==="
yarn build

[[ -d "${BUILD_DIR}" ]] || die "Build output directory '${BUILD_DIR}' not found after build."
FILE_COUNT=$(find "${BUILD_DIR}" -type f | wc -l | tr -d ' ')
log "  Build complete — ${FILE_COUNT} files in ${BUILD_DIR}"

# ---------------------------------------------------------------------------
# Step 3 — Install CDK infrastructure dependencies
# ---------------------------------------------------------------------------
log ""
log "=== Step 3/5: Installing CDK infrastructure dependencies ==="
cd "${INFRA_DIR}"
npm install

# Build TypeScript (infra)
log "  Compiling TypeScript..."
npm run build

# ---------------------------------------------------------------------------
# Step 4 — CDK Bootstrap
# ---------------------------------------------------------------------------
log ""
log "=== Step 4/5: CDK Bootstrap (account ${AWS_ACCOUNT} / region ${AWS_REGION}) ==="
cd "${INFRA_DIR}"
CDK_DEFAULT_ACCOUNT="${AWS_ACCOUNT}" \
CDK_DEFAULT_REGION="${AWS_REGION}" \
cdk bootstrap \
  "aws://${AWS_ACCOUNT}/${AWS_REGION}" \
  --toolkit-stack-name "CDKToolkit" \
  --require-approval never

# ---------------------------------------------------------------------------
# Step 5 — CDK Deploy
# ---------------------------------------------------------------------------
log ""
log "=== Step 5/5: Deploying stack '${STACK_NAME}' ==="
cd "${INFRA_DIR}"
CDK_DEFAULT_ACCOUNT="${AWS_ACCOUNT}" \
CDK_DEFAULT_REGION="${AWS_REGION}" \
cdk deploy "${STACK_NAME}" \
  --require-approval never \
  --outputs-file "${REPO_ROOT}/cdk-outputs.json"

# ---------------------------------------------------------------------------
# Post-deploy: surface CloudFront URL
# ---------------------------------------------------------------------------
log ""
log "=== Deployment complete ==="

if [[ -f "${REPO_ROOT}/cdk-outputs.json" ]]; then
  CLOUDFRONT_URL=$(
    python3 -c "
import json, sys
data = json.load(open('${REPO_ROOT}/cdk-outputs.json'))
for stack in data.values():
    for k, v in stack.items():
        if 'CloudFront' in k or 'Distribution' in k or 'URL' in k or 'Url' in k or 'url' in k:
            print(v)
            sys.exit(0)
" 2>/dev/null || true
  )

  if [[ -n "${CLOUDFRONT_URL}" ]]; then
    log "  CloudFront URL : ${CLOUDFRONT_URL}"
  else
    log "  Stack outputs  :"
    cat "${REPO_ROOT}/cdk-outputs.json"
  fi
fi

log "  Stack name     : ${STACK_NAME}"
log "  Done."
