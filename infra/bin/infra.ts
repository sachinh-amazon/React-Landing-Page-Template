#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib';
import { FrontendStack } from '../lib/frontend-stack';

const app = new cdk.App();

const deploymentId = 'React-Landing-Page-Template-1772807429';

new FrontendStack(app, `ReactLandingPageTemplate1772807429Stack`, {
  deploymentId: deploymentId,
  buildPath: '../build',
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region: process.env.CDK_DEFAULT_REGION,
  },
  description: `Frontend infrastructure for React Landing Page Template - Deployment ID: ${deploymentId}`,
});

app.synth();
