#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib/core';
import { FrontendStack } from '../lib/frontend-stack.js';

const app = new cdk.App();

new FrontendStack(app, 'React-Landing-Page-Template-1773954538', {
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region: process.env.CDK_DEFAULT_REGION ?? 'us-east-1',
  },
  description: 'Frontend stack for React-Landing-Page-Template (deployment React-Landing-Page-Template-1773954538)',
  deploymentId: 'React-Landing-Page-Template-1773954538',
});
