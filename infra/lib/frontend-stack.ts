import * as cdk from 'aws-cdk-lib';
import { Construct } from 'constructs';
import { CloudFrontToS3 } from '@aws-solutions-constructs/aws-cloudfront-s3';
import * as cloudfront from 'aws-cdk-lib/aws-cloudfront';
import * as s3 from 'aws-cdk-lib/aws-s3';

export interface FrontendStackProps extends cdk.StackProps {
  deploymentId: string;
}

export class FrontendStack extends cdk.Stack {
  public readonly distributionDomainName: cdk.CfnOutput;
  public readonly bucketName: cdk.CfnOutput;
  public readonly distributionId: cdk.CfnOutput;

  constructor(scope: Construct, id: string, props: FrontendStackProps) {
    super(scope, id, props);

    const { deploymentId } = props;

    // Create CloudFront distribution with S3 bucket for React SPA
    const cloudFrontToS3 = new CloudFrontToS3(this, 'ReactAppDistribution', {
      bucketProps: {
        versioned: false,
        encryption: s3.BucketEncryption.S3_MANAGED,
        blockPublicAccess: s3.BlockPublicAccess.BLOCK_ALL,
        removalPolicy: cdk.RemovalPolicy.DESTROY,
        autoDeleteObjects: true,
      },
      cloudFrontDistributionProps: {
        comment: `React Landing Page - ${deploymentId}`,
        defaultRootObject: 'index.html',
        errorResponses: [
          {
            httpStatus: 403,
            responseHttpStatus: 200,
            responsePagePath: '/index.html',
            ttl: cdk.Duration.seconds(300),
          },
          {
            httpStatus: 404,
            responseHttpStatus: 200,
            responsePagePath: '/index.html',
            ttl: cdk.Duration.seconds(300),
          },
        ],
        priceClass: cloudfront.PriceClass.PRICE_CLASS_100,
      },
      insertHttpSecurityHeaders: false,
    });

    // CloudFront Distribution Domain Name Output
    this.distributionDomainName = new cdk.CfnOutput(this, 'DistributionDomainName', {
      value: cloudFrontToS3.cloudFrontWebDistribution.distributionDomainName,
      description: 'CloudFront Distribution Domain Name',
      exportName: `${deploymentId}-DistributionDomainName`,
    });

    // CloudFront Distribution ID Output
    this.distributionId = new cdk.CfnOutput(this, 'DistributionId', {
      value: cloudFrontToS3.cloudFrontWebDistribution.distributionId,
      description: 'CloudFront Distribution ID',
      exportName: `${deploymentId}-DistributionId`,
    });

    // S3 Bucket Name Output
    this.bucketName = new cdk.CfnOutput(this, 'BucketName', {
      value: cloudFrontToS3.s3Bucket!.bucketName,
      description: 'S3 Bucket Name for React App',
      exportName: `${deploymentId}-BucketName`,
    });

    // CloudFront URL Output (https://)
    new cdk.CfnOutput(this, 'WebsiteURL', {
      value: `https://${cloudFrontToS3.cloudFrontWebDistribution.distributionDomainName}`,
      description: 'Website URL',
      exportName: `${deploymentId}-WebsiteURL`,
    });
  }
}
