#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib';
import { FrontendStack } from '../lib/frontend-stack';
import * as path from 'path';

const app = new cdk.App();

// Deployment configuration
const deploymentId = 'React-Landing-Page-Template-1772816546';
const buildOutputPath = path.join(__dirname, '../../build');

// Create the frontend stack with deployment ID as suffix
new FrontendStack(app, `FrontendStack-${deploymentId}`, {
  deploymentId: deploymentId,
  buildOutputPath: buildOutputPath,
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region: process.env.CDK_DEFAULT_REGION || 'us-east-1',
  },
  description: `Frontend infrastructure for ${deploymentId} (Create React App)`,
});

app.synth();
