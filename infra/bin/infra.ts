#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib/core';
import { FrontendStack } from '../lib/frontend-stack';

const app = new cdk.App();

new FrontendStack(app, 'FrontendStack', {
  stackName: 'React-Landing-Page-Template-1773952674',
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region:  process.env.CDK_DEFAULT_REGION ?? 'us-east-1',
  },
  description: 'Create React App – S3 + CloudFront deployment (React-Landing-Page-Template-1773952674)',
});
