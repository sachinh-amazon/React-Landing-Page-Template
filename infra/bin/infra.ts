#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib';
import { FrontendStack } from '../lib/frontend-stack';

const app = new cdk.App();

// Get deployment ID from context or environment
const deploymentId = app.node.tryGetContext('deploymentId') || 
                     process.env.DEPLOYMENT_ID || 
                     'React-Landing-Page-Template-1772882160';

new FrontendStack(app, `FrontendStack-${deploymentId}`, {
  deploymentId: deploymentId,
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region: process.env.CDK_DEFAULT_REGION,
  },
  description: `Frontend infrastructure for React Landing Page (${deploymentId})`,
});

app.synth();
