#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib';
import { FrontendStack } from '../lib/frontend-stack';

const app = new cdk.App();

// Deployment ID from the repository name and timestamp
const deploymentId = 'React-Landing-Page-Template-1772804835';

// Create the frontend stack with the deployment ID as suffix
new FrontendStack(app, `ReactLandingPageTemplate1772804835Stack`, {
  deploymentId: deploymentId,
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT || '891377019637',
    region: process.env.CDK_DEFAULT_REGION || 'us-east-1',
  },
  description: `Frontend infrastructure for React Landing Page Template (${deploymentId})`,
  tags: {
    Application: 'React-Landing-Page-Template',
    DeploymentId: deploymentId,
    ManagedBy: 'AWS-CDK',
  },
});

app.synth();
