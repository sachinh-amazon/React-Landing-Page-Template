#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib';
import { FrontendStack } from '../lib/frontend-stack';

const app = new cdk.App();

const deploymentId = 'React-Landing-Page-Template-1772873600';

new FrontendStack(app, `${deploymentId}-Stack`, {
  deploymentId: deploymentId,
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region: process.env.CDK_DEFAULT_REGION || 'us-east-1',
  },
  description: `Frontend deployment stack for ${deploymentId}`,
  tags: {
    Project: 'React-Landing-Page-Template',
    DeploymentId: deploymentId,
    ManagedBy: 'CDK',
    Framework: 'create-react-app',
  },
});

app.synth();
