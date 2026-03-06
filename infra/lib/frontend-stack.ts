import * as cdk from 'aws-cdk-lib';
import * as s3 from 'aws-cdk-lib/aws-s3';
import * as cloudfront from 'aws-cdk-lib/aws-cloudfront';
import * as cloudfront_origins from 'aws-cdk-lib/aws-cloudfront-origins';
import * as s3deploy from 'aws-cdk-lib/aws-s3-deployment';
import * as iam from 'aws-cdk-lib/aws-iam';
import { Construct } from 'constructs';
import * as path from 'path';

export interface FrontendStackProps extends cdk.StackProps {
  deploymentId: string;
  buildOutputPath: string;
}

export class FrontendStack extends cdk.Stack {
  public readonly distributionUrl: string;
  public readonly distributionDomainName: string;
  public readonly bucketName: string;

  constructor(scope: Construct, id: string, props: FrontendStackProps) {
    super(scope, id, props);

    const { deploymentId, buildOutputPath } = props;

    // S3 Bucket for hosting static website content
    const websiteBucket = new s3.Bucket(this, 'WebsiteBucket', {
      bucketName: `${deploymentId.toLowerCase()}-frontend`.substring(0, 63),
      removalPolicy: cdk.RemovalPolicy.DESTROY,
      autoDeleteObjects: true,
      blockPublicAccess: s3.BlockPublicAccess.BLOCK_ALL,
      encryption: s3.BucketEncryption.S3_MANAGED,
      versioned: false,
    });

    // Origin Access Identity for CloudFront to access S3
    const originAccessIdentity = new cloudfront.OriginAccessIdentity(
      this,
      'OAI',
      {
        comment: `OAI for ${deploymentId}`,
      }
    );

    // Grant CloudFront read access to the S3 bucket
    websiteBucket.grantRead(originAccessIdentity);

    // CloudFront Function for URL rewrites (SPA routing)
    // This handles client-side routing by rewriting requests to index.html
    const urlRewriteFunction = new cloudfront.Function(this, 'UrlRewriteFunction', {
      functionName: `${deploymentId}-url-rewrite`.substring(0, 64),
      code: cloudfront.FunctionCode.fromInline(`
function handler(event) {
    var request = event.request;
    var uri = request.uri;
    
    // Check if the URI is missing a file extension
    // If so, assume it's a client-side route and rewrite to index.html
    if (!uri.includes('.')) {
        request.uri = '/index.html';
    }
    // Check for directory paths (ending with /)
    else if (uri.endsWith('/')) {
        request.uri = uri + 'index.html';
    }
    
    return request;
}
      `),
      comment: 'URL rewrite function for SPA routing (Create React App)',
    });

    // CloudFront Distribution
    const distribution = new cloudfront.Distribution(this, 'Distribution', {
      defaultBehavior: {
        origin: new cloudfront_origins.S3Origin(websiteBucket, {
          originAccessIdentity: originAccessIdentity,
        }),
        viewerProtocolPolicy: cloudfront.ViewerProtocolPolicy.REDIRECT_TO_HTTPS,
        allowedMethods: cloudfront.AllowedMethods.ALLOW_GET_HEAD_OPTIONS,
        cachedMethods: cloudfront.CachedMethods.CACHE_GET_HEAD_OPTIONS,
        compress: true,
        cachePolicy: cloudfront.CachePolicy.CACHING_OPTIMIZED,
        functionAssociations: [
          {
            function: urlRewriteFunction,
            eventType: cloudfront.FunctionEventType.VIEWER_REQUEST,
          },
        ],
      },
      defaultRootObject: 'index.html',
      errorResponses: [
        {
          httpStatus: 403,
          responseHttpStatus: 200,
          responsePagePath: '/index.html',
          ttl: cdk.Duration.minutes(5),
        },
        {
          httpStatus: 404,
          responseHttpStatus: 200,
          responsePagePath: '/index.html',
          ttl: cdk.Duration.minutes(5),
        },
      ],
      priceClass: cloudfront.PriceClass.PRICE_CLASS_100,
      enabled: true,
      comment: `CloudFront distribution for ${deploymentId}`,
    });

    // Deploy website content to S3
    const deployment = new s3deploy.BucketDeployment(this, 'DeployWebsite', {
      sources: [s3deploy.Source.asset(buildOutputPath)],
      destinationBucket: websiteBucket,
      distribution: distribution,
      distributionPaths: ['/*'],
      prune: true,
      retainOnDelete: false,
    });

    // Store values for outputs
    this.distributionUrl = `https://${distribution.distributionDomainName}`;
    this.distributionDomainName = distribution.distributionDomainName;
    this.bucketName = websiteBucket.bucketName;

    // CloudFormation Outputs
    new cdk.CfnOutput(this, 'CloudFrontURL', {
      value: this.distributionUrl,
      description: 'CloudFront Distribution URL',
      exportName: `${deploymentId}-CloudFrontURL`,
    });

    new cdk.CfnOutput(this, 'CloudFrontDomainName', {
      value: this.distributionDomainName,
      description: 'CloudFront Domain Name',
      exportName: `${deploymentId}-CloudFrontDomainName`,
    });

    new cdk.CfnOutput(this, 'S3BucketName', {
      value: this.bucketName,
      description: 'S3 Bucket Name',
      exportName: `${deploymentId}-S3BucketName`,
    });

    new cdk.CfnOutput(this, 'DeploymentId', {
      value: deploymentId,
      description: 'Deployment ID',
    });
  }
}
