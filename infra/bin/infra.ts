#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib';
import { FrontendStack } from '../lib/frontend-stack';

const app = new cdk.App();

const deploymentId = process.env.DEPLOYMENT_ID || 'React-Landing-Page-Template-1773064041';

new FrontendStack(app, `FrontendStack-${deploymentId}`, {
  deploymentId: deploymentId,
  description: `Frontend infrastructure for ${deploymentId}`,
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region: process.env.CDK_DEFAULT_REGION,
  },
});

app.synth();
