#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib';
import { FrontendStack } from '../lib/frontend-stack';

const app = new cdk.App();

// Get deployment configuration from context or environment
const deploymentId = app.node.tryGetContext('deploymentId') || 
                     process.env.DEPLOYMENT_ID || 
                     'React-Landing-Page-Template-1772813661';

const buildOutputPath = app.node.tryGetContext('buildOutputPath') || 
                        process.env.BUILD_OUTPUT_PATH || 
                        '../build';

// Create the frontend stack with the deployment ID as suffix
new FrontendStack(app, `FrontendStack-${deploymentId}`, {
  deploymentId: deploymentId,
  buildOutputPath: buildOutputPath,
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region: process.env.CDK_DEFAULT_REGION,
  },
  description: `Frontend infrastructure for ${deploymentId}`,
  tags: {
    Project: 'React-Landing-Page-Template',
    DeploymentId: deploymentId,
    ManagedBy: 'AWS-CDK',
  },
});

app.synth();
