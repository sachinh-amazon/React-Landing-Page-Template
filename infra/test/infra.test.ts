import * as cdk from 'aws-cdk-lib';
import { Template } from 'aws-cdk-lib/assertions';
import { FrontendStack } from '../lib/frontend-stack';
import * as path from 'path';

describe('FrontendStack', () => {
  test('Creates S3 Bucket', () => {
    const app = new cdk.App();
    const stack = new FrontendStack(app, 'TestStack', {
      deploymentId: 'test-deployment-123',
      buildOutputPath: path.join(__dirname, '../../build'),
    });

    const template = Template.fromStack(stack);
    template.resourceCountIs('AWS::S3::Bucket', 1);
  });

  test('Creates CloudFront Distribution', () => {
    const app = new cdk.App();
    const stack = new FrontendStack(app, 'TestStack', {
      deploymentId: 'test-deployment-123',
      buildOutputPath: path.join(__dirname, '../../build'),
    });

    const template = Template.fromStack(stack);
    template.resourceCountIs('AWS::CloudFront::Distribution', 1);
  });

  test('Creates CloudFront Function for URL Rewrite', () => {
    const app = new cdk.App();
    const stack = new FrontendStack(app, 'TestStack', {
      deploymentId: 'test-deployment-123',
      buildOutputPath: path.join(__dirname, '../../build'),
    });

    const template = Template.fromStack(stack);
    template.resourceCountIs('AWS::CloudFront::Function', 1);
  });

  test('Creates Origin Access Identity', () => {
    const app = new cdk.App();
    const stack = new FrontendStack(app, 'TestStack', {
      deploymentId: 'test-deployment-123',
      buildOutputPath: path.join(__dirname, '../../build'),
    });

    const template = Template.fromStack(stack);
    template.resourceCountIs('AWS::CloudFront::CloudFrontOriginAccessIdentity', 1);
  });

  test('Outputs CloudFront URL', () => {
    const app = new cdk.App();
    const stack = new FrontendStack(app, 'TestStack', {
      deploymentId: 'test-deployment-123',
      buildOutputPath: path.join(__dirname, '../../build'),
    });

    const template = Template.fromStack(stack);
    template.hasOutput('CloudFrontURL', {});
  });
});
