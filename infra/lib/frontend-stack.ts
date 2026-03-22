import * as cdk from 'aws-cdk-lib';
import { Construct } from 'constructs';
import * as s3 from 'aws-cdk-lib/aws-s3';
import * as cloudfront from 'aws-cdk-lib/aws-cloudfront';
import * as origins from 'aws-cdk-lib/aws-cloudfront-origins';
import * as iam from 'aws-cdk-lib/aws-iam';

/**
 * FrontendStack — React (Create React App) SPA deployment
 *
 * Resources:
 *  - S3 bucket (private, versioned, no public access)
 *  - CloudFront Origin Access Control (OAC) for secure S3 access
 *  - CloudFront Function for SPA URL rewriting
 *  - CloudFront Distribution with SPA error-page routing
 *
 * Stack name suffix: React-Landing-Page-Template-1774171802
 */
export class FrontendStack extends cdk.Stack {
  /** The S3 bucket that holds build artifacts */
  public readonly bucket: s3.Bucket;
  /** The CloudFront distribution serving the SPA */
  public readonly distribution: cloudfront.Distribution;

  constructor(scope: Construct, id: string, props?: cdk.StackProps) {
    super(scope, id, props);

    // ------------------------------------------------------------------ //
    //  S3 Bucket — private, no public access, versioning enabled          //
    // ------------------------------------------------------------------ //
    this.bucket = new s3.Bucket(this, 'FrontendBucket', {
      bucketName: 'react-landing-page-template-1774171802',
      blockPublicAccess: s3.BlockPublicAccess.BLOCK_ALL,
      publicReadAccess: false,
      versioned: true,
      encryption: s3.BucketEncryption.S3_MANAGED,
      removalPolicy: cdk.RemovalPolicy.DESTROY,
      autoDeleteObjects: true,
    });

    // ------------------------------------------------------------------ //
    //  CloudFront Origin Access Control (OAC)                             //
    // ------------------------------------------------------------------ //
    const oac = new cloudfront.CfnOriginAccessControl(this, 'BucketOAC', {
      originAccessControlConfig: {
        name: `react-landing-page-template-1774171802-oac`,
        originAccessControlOriginType: 's3',
        signingBehavior: 'always',
        signingProtocol: 'sigv4',
        description: 'OAC for React Landing Page Template frontend bucket',
      },
    });

    // ------------------------------------------------------------------ //
    //  CloudFront Function — SPA URL rewriting (Create React App)         //
    //                                                                      //
    //  Handles three cases common with CRA / React Router:                //
    //  1. Bare directory paths → append index.html                        //
    //     e.g.  /about   → /about/index.html  (if no extension)           //
    //  2. Trailing slash  → append index.html                             //
    //     e.g.  /about/  → /about/index.html                              //
    //  3. Root /          → /index.html                                   //
    // ------------------------------------------------------------------ //
    const spaRewriteFunction = new cloudfront.Function(this, 'SpaRewriteFunction', {
      functionName: `spa-rewrite-react-landing-page-template-1774171802`,
      comment: 'Rewrites extensionless and trailing-slash URLs to index.html for CRA SPA routing',
      code: cloudfront.FunctionCode.fromInline(`
function handler(event) {
  var request = event.request;
  var uri = request.uri;

  // If the URI ends with a trailing slash, serve index.html from that prefix
  if (uri.endsWith('/')) {
    request.uri = uri + 'index.html';
    return request;
  }

  // If the URI has no file extension (no dot in the last path segment),
  // treat it as a SPA route and serve index.html
  var lastSegment = uri.split('/').pop();
  if (lastSegment && lastSegment.indexOf('.') === -1) {
    request.uri = uri + '/index.html';
    return request;
  }

  return request;
}
      `.trim()),
      runtime: cloudfront.FunctionRuntime.JS_2_0,
    });

    // ------------------------------------------------------------------ //
    //  CloudFront Distribution                                             //
    // ------------------------------------------------------------------ //
    this.distribution = new cloudfront.Distribution(this, 'FrontendDistribution', {
      comment: `React Landing Page Template — React-Landing-Page-Template-1774171802`,
      defaultRootObject: 'index.html',

      defaultBehavior: {
        // Use S3BucketOrigin.withOriginAccessControl once OAC L2 is stable;
        // for now use S3Origin (OAI path) and attach OAC via escape hatch below.
        origin: origins.S3BucketOrigin.withOriginAccessControl(this.bucket),
        viewerProtocolPolicy: cloudfront.ViewerProtocolPolicy.REDIRECT_TO_HTTPS,
        cachePolicy: cloudfront.CachePolicy.CACHING_OPTIMIZED,
        compress: true,
        functionAssociations: [
          {
            function: spaRewriteFunction,
            eventType: cloudfront.FunctionEventType.VIEWER_REQUEST,
          },
        ],
      },

      // SPA error handling: both 403 (Access Denied from S3) and 404
      // are rewritten to index.html so React Router can handle the route.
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

      priceClass: cloudfront.PriceClass.PRICE_CLASS_100,
      httpVersion: cloudfront.HttpVersion.HTTP2_AND_3,
      minimumProtocolVersion: cloudfront.SecurityPolicyProtocol.TLS_V1_2_2021,
    });

    // ------------------------------------------------------------------ //
    //  Bucket Policy — allow CloudFront OAC to read objects               //
    // ------------------------------------------------------------------ //
    this.bucket.addToResourcePolicy(
      new iam.PolicyStatement({
        sid: 'AllowCloudFrontServicePrincipal',
        effect: iam.Effect.ALLOW,
        principals: [new iam.ServicePrincipal('cloudfront.amazonaws.com')],
        actions: ['s3:GetObject'],
        resources: [this.bucket.arnForObjects('*')],
        conditions: {
          StringEquals: {
            'AWS:SourceArn': `arn:aws:cloudfront::${this.account}:distribution/${this.distribution.distributionId}`,
          },
        },
      }),
    );

    // ------------------------------------------------------------------ //
    //  Stack Outputs                                                       //
    // ------------------------------------------------------------------ //
    new cdk.CfnOutput(this, 'BucketName', {
      value: this.bucket.bucketName,
      description: 'S3 bucket holding the React build artifacts',
      exportName: `React-Landing-Page-Template-1774171802-BucketName`,
    });

    new cdk.CfnOutput(this, 'DistributionId', {
      value: this.distribution.distributionId,
      description: 'CloudFront distribution ID',
      exportName: `React-Landing-Page-Template-1774171802-DistributionId`,
    });

    new cdk.CfnOutput(this, 'CloudFrontURL', {
      value: `https://${this.distribution.distributionDomainName}`,
      description: 'CloudFront distribution URL (HTTPS)',
      exportName: `React-Landing-Page-Template-1774171802-CloudFrontURL`,
    });
  }
}
