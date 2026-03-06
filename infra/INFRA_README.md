# CDK Infrastructure

This directory contains the AWS CDK infrastructure code for deploying the React Landing Page Template to AWS.

## Initialization Details

**Created:** 2026-03-06 17:07 UTC  
**CDK Version:** 2.1108.0  
**Language:** TypeScript  
**Node.js:** v20.20.0  

## Structure

```
infra/
├── bin/
│   └── infra.ts          # CDK app entry point
├── lib/
│   └── infra-stack.ts    # Main stack definition
├── test/
│   └── infra.test.ts     # Jest tests
├── cdk.json              # CDK configuration
├── package.json          # Node dependencies
├── tsconfig.json         # TypeScript configuration
└── jest.config.js        # Jest configuration
```

## Installed Packages

### Dependencies
- **aws-cdk-lib:** ^2.240.0 - Core CDK library
- **constructs:** ^10.5.0 - CDK constructs base
- **@aws-solutions-constructs/aws-cloudfront-s3:** ^2.100.1 - CloudFront + S3 pattern

### Dev Dependencies
- **aws-cdk:** 2.1108.0 - CDK CLI
- **typescript:** ~5.9.3
- **ts-node:** ^10.9.2
- **jest:** ^30
- **ts-jest:** ^29
- **@types/node:** ^24.10.1
- **@types/jest:** ^30

## Available Commands

```bash
# Build TypeScript
npm run build

# Watch for changes
npm run watch

# Run tests
npm run test

# CDK commands
npx cdk synth        # Synthesize CloudFormation template
npx cdk diff         # Show differences
npx cdk deploy       # Deploy stack
npx cdk destroy      # Delete stack
```

## AWS Solutions Constructs

The infrastructure uses the `@aws-solutions-constructs/aws-cloudfront-s3` package which provides:
- Well-architected CloudFront + S3 pattern
- Security best practices built-in
- Origin Access Identity (OAI) for S3 access
- HTTPS enforcement
- Automatic logging configuration
- Cost-optimized default settings

## Next Steps

1. Customize `lib/infra-stack.ts` with deployment configuration
2. Add CloudFront and S3 resources using AWS Solutions Constructs
3. Configure stack name and deployment ID
4. Build the TypeScript code
5. Synthesize and deploy

## Configuration

The CDK app uses the deployment ID for resource naming:
- **Deployment ID:** React-Landing-Page-Template-1772816546
- **Stack Name:** Will be customized in the stack definition
- **Region:** us-east-1 (default)

