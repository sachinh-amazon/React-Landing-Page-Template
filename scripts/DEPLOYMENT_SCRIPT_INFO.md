# Deployment Script Information

**Created:** 2026-03-07 08:12 UTC  
**Script:** `deploy.sh`  
**Purpose:** Automated end-to-end deployment of React app to AWS  
**Deployment ID:** React-Landing-Page-Template-1772870286

---

## 📋 Script Overview

### File Details
- **Path:** `scripts/deploy.sh`
- **Size:** 13 KB
- **Lines:** 417 lines
- **Permissions:** Executable (`chmod +x`)
- **Interpreter:** `#!/bin/bash`
- **Error Handling:** `set -e` (exit on error)

---

## 🔧 Script Functions

The deployment script contains **11 major steps** organized into functions:

### 1. Prerequisites Check (`check_prerequisites`)
- ✅ Verifies Node.js is installed
- ✅ Verifies npm is installed
- ✅ Verifies AWS CLI is installed
- ✅ Verifies AWS CDK is installed
- ✅ Checks AWS credentials are configured
- ✅ Displays AWS account and region

### 2. Install Dependencies (`install_dependencies`)
- ✅ Installs React app dependencies (`npm install`)
- ✅ Installs CDK dependencies in `infra/` directory
- ✅ Handles both package.json files

### 3. Build React Application (`build_react_app`)
- ✅ Runs `npm run build`
- ✅ Verifies `build/` directory exists
- ✅ Reports build size and file count

### 4. Build CDK Infrastructure (`build_cdk`)
- ✅ Compiles TypeScript to JavaScript (`npm run build`)
- ✅ Runs CDK unit tests (`npm test`)
- ✅ Verifies compilation success

### 5. CDK Bootstrap (`bootstrap_cdk`)
- ✅ Checks if CDKToolkit stack exists
- ✅ Runs `cdk bootstrap` if needed (first-time only)
- ✅ Skips if already bootstrapped

### 6. Synthesize CloudFormation Template (`synthesize_template`)
- ✅ Generates CloudFormation template (`cdk synth`)
- ✅ Shows resource summary
- ✅ Validates template syntax

### 7. Deploy CDK Stack (`deploy_cdk_stack`)
- ✅ Deploys CloudFormation stack (`cdk deploy`)
- ✅ Uses `--require-approval never` for automation
- ✅ Saves outputs to `cdk-outputs.json`
- ✅ Creates S3 bucket, CloudFront distribution, OAI, Function

### 8. Get Stack Outputs (`get_stack_outputs`)
- ✅ Reads outputs from `cdk-outputs.json`
- ✅ Falls back to CloudFormation API if needed
- ✅ Extracts: DistributionUrl, BucketName, DistributionId
- ✅ Displays all output values

### 9. Upload Files to S3 (`upload_to_s3`)
- ✅ Syncs `build/` directory to S3 bucket
- ✅ Sets cache headers for static assets (1 year)
- ✅ Sets short cache for HTML files (0 seconds)
- ✅ Uses `--delete` flag to remove old files
- ✅ Optimized for CDN caching

### 10. Invalidate CloudFront Cache (`invalidate_cloudfront`)
- ✅ Creates CloudFront invalidation for `/*`
- ✅ Returns invalidation ID
- ✅ Ensures fresh content delivery

### 11. Deployment Summary (`show_summary`)
- ✅ Shows success message with celebration emoji
- ✅ Displays CloudFront URL (clickable)
- ✅ Lists deployment details (stack, bucket, distribution)
- ✅ Provides next steps
- ✅ Shows useful commands for updates

---

## 🎨 User Experience Features

### Colorized Output
```bash
RED='\033[0;31m'     # Error messages
GREEN='\033[0;32m'   # Success messages
YELLOW='\033[1;33m'  # Warning messages
BLUE='\033[0;34m'    # Info messages
NC='\033[0m'         # Reset color
```

### Output Functions
- `log_info()` - Blue ℹ️ for informational messages
- `log_success()` - Green ✓ for completed steps
- `log_warning()` - Yellow ⚠️ for warnings
- `log_error()` - Red ✗ for errors
- `log_section()` - Blue headers with separators

### Example Output
```
========================================
Building React Application
========================================
ℹ Running production build...
✓ React app built successfully
ℹ   Build directory: build
ℹ   Build size: 2.3M
ℹ   Files: 42
```

---

## 📊 Configuration Variables

### Hardcoded in Script
```bash
DEPLOYMENT_ID="React-Landing-Page-Template-1772870286"
STACK_NAME="ReactLandingPageStack-${DEPLOYMENT_ID}"
BUCKET_NAME="react-landing-page-${DEPLOYMENT_ID,,}"  # lowercase
INFRA_DIR="infra"
BUILD_DIR="build"
```

### Runtime Variables (from AWS)
```bash
AWS_ACCOUNT    # From: aws sts get-caller-identity
AWS_REGION     # From: aws configure get region
DISTRIBUTION_URL    # From: Stack outputs
BUCKET_NAME_OUTPUT  # From: Stack outputs
DISTRIBUTION_ID     # From: Stack outputs
```

---

## 🔄 Execution Flow

```
┌─────────────────────────────────────┐
│  1. Check Prerequisites             │
│     - Node.js, npm, AWS CLI, CDK    │
│     - AWS credentials               │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│  2. Install Dependencies            │
│     - npm install (root + infra)    │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│  3. Build React Application         │
│     - npm run build → build/        │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│  4. Build CDK Infrastructure        │
│     - TypeScript → JavaScript       │
│     - Run unit tests                │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│  5. Bootstrap CDK (first-time)      │
│     - Create CDKToolkit stack       │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│  6. Synthesize Template             │
│     - Generate CloudFormation YAML  │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│  7. Deploy CDK Stack                │
│     - Create/Update CloudFormation  │
│     - S3, CloudFront, OAI, Function │
│     - Wait ~5-10 minutes            │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│  8. Get Stack Outputs               │
│     - CloudFront URL                │
│     - S3 Bucket Name                │
│     - Distribution ID               │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│  9. Upload Files to S3              │
│     - Sync build/ → S3              │
│     - Set cache headers             │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│ 10. Invalidate CloudFront Cache     │
│     - Invalidate /*                 │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│ 11. Show Deployment Summary         │
│     - Display URL                   │
│     - Show next steps               │
│     - Save URL to file              │
└─────────────────────────────────────┘
```

---

## ⏱️ Execution Time

### First Deployment
- Prerequisites check: ~5 seconds
- Install dependencies: ~30 seconds
- Build React app: ~20 seconds
- Build CDK: ~10 seconds
- Bootstrap CDK: ~2 minutes
- Deploy stack: ~5-10 minutes (CloudFront creation)
- Upload files: ~30 seconds
- Invalidate cache: ~10 seconds
- **Total: ~10-15 minutes**

### Subsequent Deployments
- Prerequisites check: ~5 seconds
- Install dependencies: ~10 seconds (cached)
- Build React app: ~20 seconds
- Build CDK: ~10 seconds
- Deploy stack: ~2-3 minutes (update existing)
- Upload files: ~30 seconds
- Invalidate cache: ~10 seconds
- **Total: ~4-6 minutes**

---

## 🎯 Cache Control Headers

The script applies optimal cache headers:

### Static Assets (1 year cache)
```bash
--cache-control "public,max-age=31536000,immutable"
--exclude "*.html"
--exclude "service-worker.js"
--exclude "manifest.json"
```

**Applied to:**
- JavaScript files (`*.js`)
- CSS files (`*.css`)
- Images (`*.png`, `*.jpg`, `*.svg`)
- Fonts (`*.woff`, `*.woff2`)

### HTML & Manifest (no cache)
```bash
--cache-control "public,max-age=0,must-revalidate"
--include "*.html"
--include "service-worker.js"
--include "manifest.json"
```

**Applied to:**
- `index.html`
- `service-worker.js`
- `manifest.json`

**Rationale:**
- Static assets have content hashes in filenames (immutable)
- HTML must be fresh to reference latest hashed assets
- CloudFront caches at edge, but respects cache headers

---

## 📤 Output Files

### Files Created by Script

1. **`cdk-outputs.json`** (root directory)
   ```json
   {
     "ReactLandingPageStack-React-Landing-Page-Template-1772870286": {
       "DistributionUrl": "https://d123abc.cloudfront.net",
       "BucketName": "react-landing-page-...",
       "DistributionId": "E123ABC..."
     }
   }
   ```

2. **`DEPLOYMENT_URL.txt`** (root directory)
   ```
   https://d123abc456def.cloudfront.net
   ```

3. **CloudWatch Logs** (AWS Console)
   - CloudFormation stack events
   - Lambda execution logs (custom resources)

---

## 🔍 Error Handling

### Script-Level Error Handling
```bash
set -e  # Exit immediately if any command fails
```

**Behavior:**
- Any command returning non-zero exit code stops execution
- Error message displayed with red ✗
- Script exits with error code

### Function-Level Validation
```bash
if [ -z "$DISTRIBUTION_ID" ]; then
    log_error "Distribution ID not available. Cannot invalidate cache."
    exit 1
fi
```

**Validation checks:**
- ✅ Command existence (`command -v`)
- ✅ File/directory existence (`[ -f ]`, `[ -d ]`)
- ✅ Variable population (`[ -z ]`, `[ -n ]`)
- ✅ AWS API responses

---

## 🛠️ Customization Points

### Easy Modifications

1. **Change Build Command:**
   ```bash
   build_react_app() {
       npm run build:production  # Custom script
   }
   ```

2. **Change Build Directory:**
   ```bash
   BUILD_DIR="dist"  # For Vite, Parcel
   ```

3. **Add Custom Steps:**
   ```bash
   run_e2e_tests() {
       log_info "Running E2E tests..."
       npm run test:e2e
       log_success "E2E tests passed"
   }
   
   main() {
       # ... existing steps ...
       run_e2e_tests  # Add custom step
       deploy_cdk_stack
       # ...
   }
   ```

4. **Skip Steps:**
   ```bash
   main() {
       check_prerequisites
       # install_dependencies  # Skip if already done
       build_react_app
       # ...
   }
   ```

---

## 🔒 Security Considerations

### Script Safety Features
- ✅ No hardcoded AWS credentials
- ✅ Uses AWS CLI credential chain
- ✅ No secrets in script or outputs
- ✅ Error handling prevents partial deployments
- ✅ `set -e` prevents silent failures

### AWS Security (from CDK stack)
- ✅ HTTPS-only CloudFront
- ✅ Private S3 bucket (no public access)
- ✅ Origin Access Identity
- ✅ S3 encryption (AES256)
- ✅ Least-privilege IAM roles

---

## 📚 Additional Documentation

### Related Files
- `scripts/README.md` - Usage guide and troubleshooting
- `infra/STACK_DOCUMENTATION.md` - CDK stack architecture
- `infra/STACK_SUMMARY.md` - Resource summary
- `infra/GENERATION_REPORT.md` - Stack generation details

### AWS Resources Created
See `infra/STACK_SUMMARY.md` for complete list:
- 1 × S3 Bucket
- 1 × CloudFront Distribution
- 1 × CloudFront Function
- 1 × Origin Access Identity
- 1 × Lambda Function (custom resource)
- 1 × IAM Role

---

## ✅ Validation

### Script Syntax Check
```bash
bash -n scripts/deploy.sh
✓ Script syntax is valid
```

### Prerequisites for Execution
- [x] Script has execute permissions (`chmod +x`)
- [x] Script has valid bash syntax
- [x] All required commands exist in PATH
- [x] AWS credentials are configured
- [x] CDK is installed globally

---

**Status:** ✅ Ready for use  
**Last Updated:** 2026-03-07 08:12 UTC  
**Script Version:** 1.0  
**Maintainer:** Deployment Agent
