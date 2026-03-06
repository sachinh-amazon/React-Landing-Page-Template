#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib';
import { FrontendStack } from '../lib/frontend-stack';

const app = new cdk.App();

// Get deployment ID from environment or use default
const deploymentId = process.env.DEPLOYMENT_ID || 'React-Landing-Page-Template-1772800311';
const buildOutputDir = process.env.BUILD_OUTPUT_DIR || '../build';

// Create the frontend stack with deployment-specific name
const stackName = `ReactLandingPageTemplate-${deploymentId}`;

new FrontendStack(app, stackName, {
  deploymentId: deploymentId,
  buildOutputDir: buildOutputDir,
  description: `Frontend infrastructure for React Landing Page Template (${deploymentId})`,
  
  // CloudFront requires ACM certificates to be in us-east-1
  // We'll use environment-agnostic deployment for flexibility
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region: process.env.CDK_DEFAULT_REGION || 'us-east-1',
  },
  
  // Add stack tags
  tags: {
    Project: 'ReactLandingPageTemplate',
    DeploymentId: deploymentId,
    ManagedBy: 'CDK',
    Environment: 'production',
  },
});

app.synth();
