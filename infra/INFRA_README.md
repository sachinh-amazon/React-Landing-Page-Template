# CDK Infrastructure Setup

## Initialization Complete ✅

This directory contains the AWS CDK infrastructure code for deploying the React Landing Page Template to AWS S3 + CloudFront.

### Installed Components

#### CDK Framework
- **CDK Version**: 2.1108.0 (build eace286)
- **Language**: TypeScript
- **CDK Lib**: aws-cdk-lib ^2.240.0
- **Constructs**: ^10.5.0

#### AWS Solutions Constructs
- **Package**: @aws-solutions-constructs/aws-cloudfront-s3 ^2.100.1
- **Purpose**: Pre-configured, well-architected pattern for CloudFront + S3 static website hosting
- **Features**:
  - S3 bucket with proper security settings
  - CloudFront distribution with OAI
  - Automatic security best practices
  - Logging and monitoring integration

### Directory Structure

```
infra/
├── bin/
│   ├── infra.ts          # CDK app entry point
│   ├── infra.js          # Compiled JavaScript (gitignored)
│   └── infra.d.ts        # TypeScript declarations (gitignored)
├── lib/
│   ├── infra-stack.ts    # Main stack definition
│   ├── infra-stack.js    # Compiled JavaScript (gitignored)
│   └── infra-stack.d.ts  # TypeScript declarations (gitignored)
├── test/
│   └── infra.test.ts     # Unit tests
├── node_modules/         # Dependencies (gitignored)
├── cdk.json              # CDK configuration
├── package.json          # NPM dependencies
├── package-lock.json     # Dependency lock file
├── tsconfig.json         # TypeScript configuration
├── jest.config.js        # Jest test configuration
├── .gitignore            # Git ignore rules
├── .npmignore            # NPM ignore rules
└── README.md             # CDK generated README
```

### Configuration Files

#### package.json
```json
{
  "name": "infra",
  "version": "0.1.0",
  "scripts": {
    "build": "tsc",
    "watch": "tsc -w",
    "test": "jest",
    "cdk": "cdk"
  },
  "dependencies": {
    "@aws-solutions-constructs/aws-cloudfront-s3": "^2.100.1",
    "aws-cdk-lib": "^2.240.0",
    "constructs": "^10.5.0"
  },
  "devDependencies": {
    "@types/jest": "^30",
    "@types/node": "^24.10.1",
    "aws-cdk": "2.1108.0",
    "jest": "^30",
    "ts-jest": "^29",
    "ts-node": "^10.9.2",
    "typescript": "~5.9.3"
  }
}
```

#### cdk.json
- **App Command**: `npx ts-node --prefer-ts-exts bin/infra.ts`
- **Watch Mode**: Configured for automatic recompilation
- **Context**: Pre-configured feature flags for best practices

### Available Commands

```bash
# Compile TypeScript to JavaScript
npm run build

# Watch for changes and recompile
npm run watch

# Run unit tests
npm run test

# List all stacks
npx cdk list

# Synthesize CloudFormation template
npx cdk synth

# Compare deployed stack with current state
npx cdk diff

# Deploy stack to AWS
npx cdk deploy

# Bootstrap CDK environment (one-time setup)
npx cdk bootstrap
```

### Next Steps

1. **Modify Stack Definition**: Edit `lib/infra-stack.ts` to implement CloudFront + S3 infrastructure
2. **Update Stack Name**: Use deployment ID `React-Landing-Page-Template-1772809508`
3. **Configure Resources**: Set up S3 bucket and CloudFront distribution
4. **Build**: Run `npm run build` to compile TypeScript
5. **Synthesize**: Run `npx cdk synth` to generate CloudFormation
6. **Deploy**: Run `npx cdk deploy` to create AWS resources

### Security Best Practices (Included)

The AWS Solutions Constructs package automatically implements:
- ✅ S3 bucket encryption at rest
- ✅ S3 bucket blocking public access
- ✅ CloudFront Origin Access Identity (OAI)
- ✅ HTTPS-only connections
- ✅ Secure bucket policies
- ✅ CloudFront logging (optional)
- ✅ S3 access logging (optional)

### Deployment ID

All resources will use the deployment ID: **React-Landing-Page-Template-1772809508**

This ensures unique resource names and prevents conflicts with other deployments.

---

**Status**: Infrastructure initialized ✅  
**Created**: 2026-03-06 15:09 UTC  
**CDK Version**: 2.1108.0  
**Ready for**: Stack implementation
