#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib/core';
import { FrontendStack } from '../lib/frontend-stack';

const app = new cdk.App();

new FrontendStack(app, 'React-Landing-Page-Template-1774090091', {
  /* Pin to the account / region implied by the current CLI credentials so
   * environment-specific features (OAC, etc.) work correctly. */
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region: process.env.CDK_DEFAULT_REGION,
  },
  description: 'Frontend hosting stack for React-Landing-Page-Template (create-react-app) – deployment React-Landing-Page-Template-1774090091',
  tags: {
    Project: 'React-Landing-Page-Template',
    DeploymentId: 'React-Landing-Page-Template-1774090091',
    Framework: 'create-react-app',
    ManagedBy: 'CDK',
  },
});
