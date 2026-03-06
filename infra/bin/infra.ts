#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib';
import { FrontendStack } from '../lib/frontend-stack';
import * as path from 'path';

const app = new cdk.App();

// Deployment configuration
const deploymentId = 'React-Landing-Page-Template-1772811642';
const buildOutputPath = path.join(__dirname, '../../build');

new FrontendStack(app, `FrontendStack-${deploymentId}`, {
  deploymentId: deploymentId,
  buildOutputPath: buildOutputPath,
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region: process.env.CDK_DEFAULT_REGION,
  },
  description: `Frontend hosting stack for ${deploymentId}`,
});

app.synth();
