import * as cdk from 'aws-cdk-lib';
import { Template } from 'aws-cdk-lib/assertions';
import { FrontendStack } from '../lib/frontend-stack';

describe('FrontendStack', () => {
  test('Creates S3 Bucket with correct configuration', () => {
    const app = new cdk.App();
    const stack = new FrontendStack(app, 'TestStack', {
      deploymentId: 'test-deployment-123',
    });

    const template = Template.fromStack(stack);

    // Check S3 bucket exists with encryption
    template.hasResourceProperties('AWS::S3::Bucket', {
      BucketEncryption: {
        ServerSideEncryptionConfiguration: [
          {
            ServerSideEncryptionByDefault: {
              SSEAlgorithm: 'AES256',
            },
          },
        ],
      },
      PublicAccessBlockConfiguration: {
        BlockPublicAcls: true,
        BlockPublicPolicy: true,
        IgnorePublicAcls: true,
        RestrictPublicBuckets: true,
      },
    });
  });

  test('Creates CloudFront Distribution', () => {
    const app = new cdk.App();
    const stack = new FrontendStack(app, 'TestStack', {
      deploymentId: 'test-deployment-123',
    });

    const template = Template.fromStack(stack);

    // Check CloudFront distribution exists
    template.resourceCountIs('AWS::CloudFront::Distribution', 1);
    template.hasResourceProperties('AWS::CloudFront::Distribution', {
      DistributionConfig: {
        Enabled: true,
        DefaultRootObject: 'index.html',
        IPV6Enabled: true,
      },
    });
  });

  test('Creates CloudFront Function for URL rewrites', () => {
    const app = new cdk.App();
    const stack = new FrontendStack(app, 'TestStack', {
      deploymentId: 'test-deployment-123',
    });

    const template = Template.fromStack(stack);

    // Check CloudFront function exists
    template.resourceCountIs('AWS::CloudFront::Function', 1);
  });

  test('Creates Origin Access Identity', () => {
    const app = new cdk.App();
    const stack = new FrontendStack(app, 'TestStack', {
      deploymentId: 'test-deployment-123',
    });

    const template = Template.fromStack(stack);

    // Check OAI exists
    template.resourceCountIs('AWS::CloudFront::CloudFrontOriginAccessIdentity', 1);
  });

  test('Outputs are created correctly', () => {
    const app = new cdk.App();
    const stack = new FrontendStack(app, 'TestStack', {
      deploymentId: 'test-deployment-123',
    });

    const template = Template.fromStack(stack);

    // Check for outputs
    template.hasOutput('DistributionUrl', {});
    template.hasOutput('BucketName', {});
    template.hasOutput('DistributionId', {});
  });
});
