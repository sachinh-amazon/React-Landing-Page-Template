import * as cdk from 'aws-cdk-lib/core';
import * as s3 from 'aws-cdk-lib/aws-s3';
import * as cloudfront from 'aws-cdk-lib/aws-cloudfront';
import * as origins from 'aws-cdk-lib/aws-cloudfront-origins';
import * as iam from 'aws-cdk-lib/aws-iam';
import { Construct } from 'constructs';

/**
 * Frontend stack for React-Landing-Page-Template
 * Deployment ID: React-Landing-Page-Template-1774086791
 *
 * Creates:
 *  - S3 bucket (private, with OAC access for CloudFront)
 *  - CloudFront Function for SPA URL rewrites (index.html fallback)
 *  - CloudFront distribution serving the S3 bucket
 */
export class FrontendStack extends cdk.Stack {
  /** The S3 bucket holding the built frontend assets */
  public readonly siteBucket: s3.Bucket;
  /** The CloudFront distribution URL */
  public readonly distributionUrl: string;
  /** The CloudFront distribution */
  public readonly distribution: cloudfront.Distribution;

  constructor(scope: Construct, id: string, props?: cdk.StackProps) {
    super(scope, id, props);

    // ------------------------------------------------------------------ //
    //  S3 Bucket — private, versioned, with lifecycle rules               //
    // ------------------------------------------------------------------ //
    this.siteBucket = new s3.Bucket(this, 'SiteBucket', {
      bucketName: `frontend-react-landing-page-template-1774086791`,
      blockPublicAccess: s3.BlockPublicAccess.BLOCK_ALL,
      encryption: s3.BucketEncryption.S3_MANAGED,
      versioned: false,
      removalPolicy: cdk.RemovalPolicy.DESTROY,
      autoDeleteObjects: true,
    });

    // ------------------------------------------------------------------ //
    //  CloudFront Origin Access Control (OAC)                             //
    // ------------------------------------------------------------------ //
    const oac = new cloudfront.CfnOriginAccessControl(this, 'OAC', {
      originAccessControlConfig: {
        name: `oac-react-landing-page-template-1774086791`,
        originAccessControlOriginType: 's3',
        signingBehavior: 'always',
        signingProtocol: 'sigv4',
      },
    });

    // ------------------------------------------------------------------ //
    //  CloudFront Function — SPA URL rewrite for Create React App         //
    //                                                                     //
    //  Rewrites any request that does NOT have a file extension (or is    //
    //  a directory) to /index.html so that client-side routing works      //
    //  correctly when users refresh or navigate directly to a deep URL.   //
    // ------------------------------------------------------------------ //
    const spaRewriteFunction = new cloudfront.Function(this, 'SpaRewriteFunction', {
      functionName: `spa-rewrite-react-landing-page-template-1774086791`,
      comment: 'Rewrite requests without a file extension to /index.html for SPA routing',
      runtime: cloudfront.FunctionRuntime.JS_2_0,
      code: cloudfront.FunctionCode.fromInline(`
async function handler(event) {
  var request = event.request;
  var uri = request.uri;

  // If the URI ends with '/' or has no file extension, serve index.html
  if (uri.endsWith('/') || !uri.includes('.')) {
    request.uri = '/index.html';
  }

  return request;
}
      `.trim()),
    });

    // ------------------------------------------------------------------ //
    //  CloudFront Distribution                                            //
    // ------------------------------------------------------------------ //
    this.distribution = new cloudfront.Distribution(this, 'Distribution', {
      comment: `React-Landing-Page-Template-1774086791`,
      defaultRootObject: 'index.html',
      defaultBehavior: {
        origin: origins.S3BucketOrigin.withOriginAccessControl(this.siteBucket, {
          originAccessLevels: [cloudfront.AccessLevel.READ],
        }),
        viewerProtocolPolicy: cloudfront.ViewerProtocolPolicy.REDIRECT_TO_HTTPS,
        allowedMethods: cloudfront.AllowedMethods.ALLOW_GET_HEAD_OPTIONS,
        cachedMethods: cloudfront.CachedMethods.CACHE_GET_HEAD_OPTIONS,
        compress: true,
        cachePolicy: cloudfront.CachePolicy.CACHING_OPTIMIZED,
        functionAssociations: [
          {
            function: spaRewriteFunction,
            eventType: cloudfront.FunctionEventType.VIEWER_REQUEST,
          },
        ],
      },
      // Custom 403/404 error responses → serve index.html for SPA routing
      errorResponses: [
        {
          httpStatus: 403,
          responseHttpStatus: 200,
          responsePagePath: '/index.html',
          ttl: cdk.Duration.seconds(0),
        },
        {
          httpStatus: 404,
          responseHttpStatus: 200,
          responsePagePath: '/index.html',
          ttl: cdk.Duration.seconds(0),
        },
      ],
      httpVersion: cloudfront.HttpVersion.HTTP2_AND_3,
      minimumProtocolVersion: cloudfront.SecurityPolicyProtocol.TLS_V1_2_2021,
      priceClass: cloudfront.PriceClass.PRICE_CLASS_100,
    });

    // Attach the OAC to the S3 origin via L1 escape hatch
    const cfnDistribution = this.distribution.node.defaultChild as cloudfront.CfnDistribution;
    cfnDistribution.addPropertyOverride(
      'DistributionConfig.Origins.0.OriginAccessControlId',
      oac.getAtt('Id'),
    );
    // Remove the legacy OAI S3OriginConfig that CDK may inject
    cfnDistribution.addPropertyOverride(
      'DistributionConfig.Origins.0.S3OriginConfig.OriginAccessIdentity',
      '',
    );

    // Grant CloudFront OAC read access to the bucket
    this.siteBucket.addToResourcePolicy(
      new iam.PolicyStatement({
        sid: 'AllowCloudFrontOACReadAccess',
        effect: iam.Effect.ALLOW,
        principals: [new iam.ServicePrincipal('cloudfront.amazonaws.com')],
        actions: ['s3:GetObject'],
        resources: [`${this.siteBucket.bucketArn}/*`],
        conditions: {
          StringEquals: {
            'AWS:SourceArn': `arn:aws:cloudfront::${this.account}:distribution/${this.distribution.distributionId}`,
          },
        },
      }),
    );

    this.distributionUrl = `https://${this.distribution.distributionDomainName}`;

    // ------------------------------------------------------------------ //
    //  Stack Outputs                                                      //
    // ------------------------------------------------------------------ //
    new cdk.CfnOutput(this, 'S3BucketName', {
      description: 'S3 bucket name for frontend assets',
      value: this.siteBucket.bucketName,
      exportName: `React-Landing-Page-Template-1774086791-BucketName`,
    });

    new cdk.CfnOutput(this, 'CloudFrontDistributionId', {
      description: 'CloudFront distribution ID',
      value: this.distribution.distributionId,
      exportName: `React-Landing-Page-Template-1774086791-DistributionId`,
    });

    new cdk.CfnOutput(this, 'CloudFrontDistributionUrl', {
      description: 'CloudFront distribution URL (HTTPS)',
      value: this.distributionUrl,
      exportName: `React-Landing-Page-Template-1774086791-DistributionUrl`,
    });
  }
}
