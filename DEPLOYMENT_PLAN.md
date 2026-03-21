# Deployment Plan

**Deployment ID:** React-Landing-Page-Template-1774086791
**Repository:** React-Landing-Page-Template
**Created:** 2025-03-21

## Overview

Deploy the **React Landing Page Template** (Create React App) to AWS using **S3 + CloudFront** via the AWS CDK. The app is built with `react-scripts` and outputs static assets to the `build/` directory.

## Detected Configuration

| Property         | Value                        |
|------------------|------------------------------|
| Framework        | `create-react-app`           |
| Package Manager  | `yarn` (fallback: `npm`)     |
| Build Command    | `npm run build`              |
| Output Directory | `build/`                     |
| Base Path        | `/`                          |
| Node.js Version  | v18.20.8                     |
| npm Version      | 10.8.2                       |

## Prerequisites Status

| Tool             | Status       | Version / Note                     |
|------------------|--------------|------------------------------------|
| AWS CLI          | ✅ Installed  | aws-cli/2.34.9                     |
| AWS Credentials  | ✅ Configured | Account: 472069242503 (us-east-1)  |
| Node.js          | ✅ Installed  | v18.20.8                           |
| npm              | ✅ Installed  | 10.8.2                             |
| yarn             | ⚠️ Missing   | Will use `npm` as fallback         |
| AWS CDK CLI      | ⚠️ Missing   | Will deploy via AWS CLI (S3 sync + CloudFront API) |

> **Note:** AWS CDK CLI is not installed. Deployment will use **AWS CLI** directly:
> `aws s3 sync` to upload assets and `aws cloudfront` APIs to create/update the distribution.

## AWS Resources

| Resource                  | Name / ID                                              |
|---------------------------|--------------------------------------------------------|
| S3 Bucket                 | `react-landing-page-template-1774086791`               |
| CloudFront Distribution   | To be created                                          |
| AWS Region                | `us-east-1`                                            |
| AWS Account               | `472069242503`                                         |

## Deployment Steps

| # | Step                          | Status        | Notes                                                        |
|---|-------------------------------|---------------|--------------------------------------------------------------|
| 1 | Create deployment plan        | ✅ Complete   | This file                                                    |
| 2 | Detect build configuration    | ✅ Complete   | create-react-app, npm run build, output: build/              |
| 3 | Check prerequisites           | ✅ Complete   | AWS CLI + credentials OK; CDK absent → using AWS CLI direct  |
| 4 | Install dependencies          | ⏳ Pending    | `npm install`                                                |
| 5 | Build application             | ⏳ Pending    | `npm run build` → outputs to `build/`                        |
| 6 | Create S3 bucket              | ⏳ Pending    | `react-landing-page-template-1774086791` in us-east-1        |
| 7 | Upload build assets to S3     | ⏳ Pending    | `aws s3 sync build/ s3://react-landing-page-template-1774086791` |
| 8 | Create CloudFront distribution| ⏳ Pending    | Pointing to the S3 bucket, SPA routing (404 → index.html)    |
| 9 | Verify deployment             | ⏳ Pending    | Confirm CloudFront URL returns HTTP 200                       |

## Deployment Strategy (No CDK)

Since the AWS CDK CLI is not available, the deployment uses the **AWS CLI directly**:

1. **S3 Bucket** — created with `aws s3api create-bucket`, static website hosting disabled (CloudFront will serve).
2. **Bucket Policy** — public read access granted via `aws s3api put-bucket-policy`.
3. **Asset Upload** — `aws s3 sync build/ s3://<bucket> --delete` with appropriate cache-control headers.
4. **CloudFront Distribution** — created via `aws cloudfront create-distribution` with:
   - Origin: S3 bucket (REST API endpoint)
   - Default root object: `index.html`
   - Custom error response: 404 → `/index.html` (SPA support)
   - HTTPS only (redirect HTTP → HTTPS)
5. **Cache Invalidation** — `aws cloudfront create-invalidation --paths "/*"` after each deploy.

## Results

- **CloudFront URL:** TBD
- **S3 Bucket:** `react-landing-page-template-1774086791`
- **Deployment Status:** In Progress
