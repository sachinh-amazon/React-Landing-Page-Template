# Deployment Plan — React-Landing-Page-Template

**Deployment ID:** `React-Landing-Page-Template-1774171802`
**Repository:** `/tmp/deployment-agent-repos/React-Landing-Page-Template`
**Updated:** 2025-03-22

---

## Overview

This document tracks the progress of deploying the **React Landing Page Template** to AWS using S3 and CloudFront.

- **Framework:** Create React App (CRA)
- **Package Manager:** yarn (lockfile present: `yarn.lock`)
- **Build Command:** `yarn build`
- **Output Directory:** `build/`
- **Base Path:** `/`

---

## Deployment Steps

| # | Step | Status | Notes |
|---|------|--------|-------|
| 1 | Create deployment plan | ✅ Done | This file |
| 2 | Detect build configuration | ✅ Done | CRA · yarn · `yarn build` · output: `build/` |
| 3 | Check prerequisites | ⬜ Pending | Verify AWS CLI, CDK, Node.js, yarn, AWS credentials |
| 4 | Install dependencies | ⬜ Pending | Run `yarn install` |
| 5 | Build application | ⬜ Pending | Run `yarn build`, verify `build/` output directory |
| 6 | Deploy infrastructure (CDK) | ⬜ Pending | Provision S3 bucket + CloudFront distribution via CDK |
| 7 | Upload build artifacts to S3 | ⬜ Pending | Sync `build/` to S3 bucket; create CloudFront invalidation |
| 8 | Validate deployment | ⬜ Pending | Confirm CloudFront URL is accessible (HTTP 200) |

---

## Detected Configuration

| Property | Value |
|----------|-------|
| Framework | `create-react-app` |
| Package Manager | `yarn` |
| Install Command | `yarn install` |
| Build Command | `yarn build` |
| Output Directory | `build/` |
| Base Path | `/` |
| React Version | `^17.0.1` |
| react-scripts Version | `^5.0.1` |
| Node.js Required | ≥ 14 (CRA 5 requirement) |

---

## AWS Resources

| Resource | Name / ID |
|----------|-----------|
| S3 Bucket | `react-landing-page-template-1774171802` |
| CloudFront Distribution | TBD |
| CloudFront URL | TBD |
| AWS Region | TBD (resolved from AWS CLI config) |
| CDK Stack Name | `React-Landing-Page-Template-1774171802` |

---

## Additional Notes

### SPA Routing
Since this is a Single Page Application (CRA), the CloudFront distribution must be configured to:
- Serve `index.html` for all routes (custom error responses: 403/404 → `index.html`, status 200)
- This ensures client-side routing works correctly after a direct URL load or refresh.

### Cache Invalidation
After each S3 upload, a CloudFront invalidation (`/*`) must be triggered to ensure users receive the latest build artifacts.

### Environment Variables
CRA supports `.env` files. Any `REACT_APP_*` variables needed at build time should be set before running `yarn build`.

### Build Artifacts
The `build/` directory (CRA output) contains:
- `index.html` — entry point
- `static/js/` — bundled JavaScript (hashed filenames for cache busting)
- `static/css/` — bundled CSS (hashed filenames)
- `static/media/` — images and other assets

### S3 Upload Strategy
- Files with hashed names (JS/CSS/media) → `Cache-Control: max-age=31536000, immutable`
- `index.html` → `Cache-Control: no-cache, no-store, must-revalidate`

---

## Naming Convention

All AWS resources are suffixed with the Deployment ID **`React-Landing-Page-Template-1774171802`** to avoid conflicts.

---

## Status Legend

| Symbol | Meaning |
|--------|---------|
| ✅ | Done |
| 🔄 | In Progress |
| ❌ | Failed |
| ⬜ | Pending |
