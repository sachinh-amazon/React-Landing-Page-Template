#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib';
import { FrontendStack } from '../lib/frontend-stack.js';

const app = new cdk.App();

new FrontendStack(app, 'FrontendStack-React-Landing-Page-Template-1774260534', {
  stackName: 'FrontendStack-React-Landing-Page-Template-1774260534',
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region: process.env.CDK_DEFAULT_REGION,
  },
  description: 'S3 + CloudFront static hosting for React-Landing-Page-Template',
});
