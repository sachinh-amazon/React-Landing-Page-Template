#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib';
import { FrontendStack } from '../lib/frontend-stack.js';

const app = new cdk.App();

new FrontendStack(app, 'React-Landing-Page-Template-1774171802', {
  // Resolve account/region from the current AWS CLI environment so that
  // OAC ARN conditions (which reference the account ID) resolve correctly.
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region: process.env.CDK_DEFAULT_REGION,
  },
  description: 'Frontend infrastructure for React Landing Page Template (deployment React-Landing-Page-Template-1774171802)',
  tags: {
    Project: 'React-Landing-Page-Template',
    DeploymentId: 'React-Landing-Page-Template-1774171802',
    ManagedBy: 'CDK',
  },
});
