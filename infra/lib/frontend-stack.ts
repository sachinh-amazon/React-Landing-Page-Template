import * as cdk from 'aws-cdk-lib';
import * as s3 from 'aws-cdk-lib/aws-s3';
import * as cloudfront from 'aws-cdk-lib/aws-cloudfront';
import * as cloudfront_origins from 'aws-cdk-lib/aws-cloudfront-origins';
import * as s3deploy from 'aws-cdk-lib/aws-s3-deployment';
import { Construct } from 'constructs';

export interface FrontendStackProps extends cdk.StackProps {
  deploymentId: string;
  buildOutputDir: string;
}

export class FrontendStack extends cdk.Stack {
  public readonly distributionUrl: string;
  public readonly bucketName: string;
  public readonly distributionId: string;

  constructor(scope: Construct, id: string, props: FrontendStackProps) {
    super(scope, id, props);

    const { deploymentId, buildOutputDir } = props;

    // Create S3 bucket for hosting static assets
    const websiteBucket = new s3.Bucket(this, 'WebsiteBucket', {
      bucketName: `react-landing-page-template-${deploymentId.toLowerCase()}`.substring(0, 63),
      removalPolicy: cdk.RemovalPolicy.DESTROY,
      autoDeleteObjects: true,
      blockPublicAccess: s3.BlockPublicAccess.BLOCK_ALL,
      encryption: s3.BucketEncryption.S3_MANAGED,
      versioned: false,
    });

    // Create Origin Access Identity for CloudFront
    const originAccessIdentity = new cloudfront.OriginAccessIdentity(
      this,
      'WebsiteOAI',
      {
        comment: `OAI for ${deploymentId}`,
      }
    );

    // Grant read permissions to CloudFront
    websiteBucket.grantRead(originAccessIdentity);

    // Create CloudFront Function for URL rewriting (SPA support)
    const urlRewriteFunction = new cloudfront.Function(
      this,
      'UrlRewriteFunction',
      {
        functionName: `url-rewrite-${deploymentId}`.substring(0, 64),
        comment: 'Rewrite URLs for React SPA routing',
        code: cloudfront.FunctionCode.fromInline(`
function handler(event) {
  var request = event.request;
  var uri = request.uri;
  
  // Check if the URI ends with a file extension
  if (!uri.includes('.')) {
    // If no extension, treat as a route and return index.html
    request.uri = '/index.html';
  }
  
  // If URI ends with '/', append 'index.html'
  if (uri.endsWith('/')) {
    request.uri += 'index.html';
  }
  
  return request;
}
        `),
      }
    );

    // Create CloudFront distribution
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
      comment: `Distribution for ${deploymentId}`,
    });

    // Store public properties
    this.distributionUrl = `https://${distribution.distributionDomainName}`;
    this.bucketName = websiteBucket.bucketName;
    this.distributionId = distribution.distributionId;

    // Output the CloudFront URL
    new cdk.CfnOutput(this, 'DistributionURL', {
      value: this.distributionUrl,
      description: 'CloudFront Distribution URL',
      exportName: `${deploymentId}-DistributionURL`,
    });

    // Output the S3 Bucket Name
    new cdk.CfnOutput(this, 'BucketName', {
      value: this.bucketName,
      description: 'S3 Bucket Name',
      exportName: `${deploymentId}-BucketName`,
    });

    // Output the CloudFront Distribution ID
    new cdk.CfnOutput(this, 'DistributionId', {
      value: this.distributionId,
      description: 'CloudFront Distribution ID',
      exportName: `${deploymentId}-DistributionId`,
    });

    // Add tags to all resources
    cdk.Tags.of(this).add('Project', 'ReactLandingPageTemplate');
    cdk.Tags.of(this).add('DeploymentId', deploymentId);
    cdk.Tags.of(this).add('ManagedBy', 'CDK');
  }
}
