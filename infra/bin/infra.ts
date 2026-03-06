#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib';
import { FrontendStack } from '../lib/frontend-stack';

const app = new cdk.App();

// Get deployment configuration
const deploymentId = process.env.DEPLOYMENT_ID || 'React-Landing-Page-Template-1772809508';
const buildOutputDir = process.env.BUILD_OUTPUT_DIR || '../build';

// Create the frontend stack with deployment ID as suffix
new FrontendStack(app, `FrontendStack-${deploymentId}`, {
  deploymentId,
  buildOutputDir,
  description: `Frontend infrastructure for ${deploymentId}`,
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region: process.env.CDK_DEFAULT_REGION,
  },
});

app.synth();
