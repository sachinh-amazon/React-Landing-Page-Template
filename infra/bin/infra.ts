#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib/core';
import { FrontendStack } from '../lib/frontend-stack.js';

const app = new cdk.App();

new FrontendStack(app, 'React-Landing-Page-Template-1774086791', {
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region: process.env.CDK_DEFAULT_REGION,
  },
  description: 'Frontend hosting stack for React-Landing-Page-Template (S3 + CloudFront)',
  tags: {
    Project: 'React-Landing-Page-Template',
    DeploymentId: 'React-Landing-Page-Template-1774086791',
    ManagedBy: 'CDK',
  },
});
