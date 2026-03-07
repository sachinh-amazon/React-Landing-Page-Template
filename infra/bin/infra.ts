#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib';
import { FrontendStack } from '../lib/frontend-stack';

const app = new cdk.App();

const deploymentId = 'React-Landing-Page-Template-1772870286';

new FrontendStack(app, `ReactLandingPageStack-${deploymentId}`, {
  deploymentId: deploymentId,
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region: process.env.CDK_DEFAULT_REGION || 'us-east-1',
  },
  description: `Frontend infrastructure for React Landing Page (${deploymentId})`,
  tags: {
    Project: 'ReactLandingPage',
    DeploymentId: deploymentId,
    ManagedBy: 'CDK',
    Framework: 'React',
  },
});

app.synth();
