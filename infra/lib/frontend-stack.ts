import * as cdk from 'aws-cdk-lib/core';
import { Construct } from 'constructs';
import * as s3 from 'aws-cdk-lib/aws-s3';
import * as cloudfront from 'aws-cdk-lib/aws-cloudfront';
import * as origins from 'aws-cdk-lib/aws-cloudfront-origins';
import * as s3deploy from 'aws-cdk-lib/aws-s3-deployment';
import * as path from 'path';

/**
 * Frontend stack for React-Landing-Page-Template
 * Framework: create-react-app
 * Deployment ID: React-Landing-Page-Template-1774090091
 *
 * Provisions:
 *  - S3 bucket (private, versioned) for static assets
 *  - CloudFront distribution with OAC for secure S3 access
 *  - CloudFront Function for SPA URL rewriting (React Router support)
 */
export class FrontendStack extends cdk.Stack {
  /** The CloudFront distribution URL (https://xxxxx.cloudfront.net) */
  public readonly distributionUrl: string;
  /** The S3 bucket that hosts the build artefacts */
  public readonly siteBucket: s3.Bucket;
  /** The CloudFront distribution */
  public readonly distribution: cloudfront.Distribution;

  constructor(scope: Construct, id: string, props?: cdk.StackProps) {
    super(scope, id, props);

    // -------------------------------------------------------------------------
    // S3 bucket – private, no public access, versioned for safe re-deployments
    // -------------------------------------------------------------------------
    this.siteBucket = new s3.Bucket(this, 'SiteBucket', {
      // Bucket name is derived from the deployment ID so it is unique per run
      bucketName: `react-landing-page-template-17740900-site`,
      blockPublicAccess: s3.BlockPublicAccess.BLOCK_ALL,
      publicReadAccess: false,
      versioned: true,
      encryption: s3.BucketEncryption.S3_MANAGED,
      removalPolicy: cdk.RemovalPolicy.DESTROY,
      autoDeleteObjects: true,
    });

    // -------------------------------------------------------------------------
    // CloudFront Function – SPA URL rewrite
    //
    // For create-react-app (and React Router in general) every request that
    // does not match a real file should be served index.html so the client-side
    // router can take over.  We also normalise directory requests to append
    // index.html (e.g. /about/ → /about/index.html) where the file exists,
    // and strip query-strings / hash fragments that would break the S3 key
    // lookup while still letting the browser keep them.
    // -------------------------------------------------------------------------
    const spaRewriteFunction = new cloudfront.Function(this, 'SpaRewriteFn', {
      functionName: `spa-rewrite-React-Landing-Page-Template-1774090091`,
      comment: 'SPA URL rewrite for create-react-app – React-Landing-Page-Template-1774090091',
      code: cloudfront.FunctionCode.fromInline(`
function handler(event) {
  var request = event.request;
  var uri = request.uri;

  // If the URI has a file extension (i.e. it references a real asset)
  // let the request pass through unchanged.
  if (uri.match(/\\.\\w+$/)) {
    return request;
  }

  // Normalise trailing slash: /about/ → /about/index.html
  if (uri.endsWith('/')) {
    request.uri = uri + 'index.html';
    return request;
  }

  // All other paths (clean URLs, React Router routes) → index.html
  request.uri = '/index.html';
  return request;
}
`),
      runtime: cloudfront.FunctionRuntime.JS_2_0,
    });

    // -------------------------------------------------------------------------
    // Origin Access Control – replaces the legacy OAI pattern
    // -------------------------------------------------------------------------
    const oac = new cloudfront.S3OriginAccessControl(this, 'OAC', {
      description: 'OAC for React-Landing-Page-Template-1774090091',
    });

    // -------------------------------------------------------------------------
    // CloudFront distribution
    // -------------------------------------------------------------------------
    this.distribution = new cloudfront.Distribution(this, 'Distribution', {
      comment: `React-Landing-Page-Template-1774090091`,
      defaultRootObject: 'index.html',
      defaultBehavior: {
        origin: origins.S3BucketOrigin.withOriginAccessControl(this.siteBucket, {
          originAccessControl: oac,
        }),
        viewerProtocolPolicy: cloudfront.ViewerProtocolPolicy.REDIRECT_TO_HTTPS,
        cachePolicy: cloudfront.CachePolicy.CACHING_OPTIMIZED,
        allowedMethods: cloudfront.AllowedMethods.ALLOW_GET_HEAD_OPTIONS,
        compress: true,
        functionAssociations: [
          {
            function: spaRewriteFunction,
            eventType: cloudfront.FunctionEventType.VIEWER_REQUEST,
          },
        ],
      },
      // Return index.html for 403/404 so deep-links work after a hard refresh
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
    });

    this.distributionUrl = `https://${this.distribution.distributionDomainName}`;

    // -------------------------------------------------------------------------
    // Stack outputs
    // -------------------------------------------------------------------------
    new cdk.CfnOutput(this, 'BucketName', {
      value: this.siteBucket.bucketName,
      description: 'S3 bucket that hosts the React build artefacts',
      exportName: `React-Landing-Page-Template-1774090091-BucketName`,
    });

    new cdk.CfnOutput(this, 'DistributionId', {
      value: this.distribution.distributionId,
      description: 'CloudFront distribution ID',
      exportName: `React-Landing-Page-Template-1774090091-DistributionId`,
    });

    new cdk.CfnOutput(this, 'DistributionUrl', {
      value: this.distributionUrl,
      description: 'CloudFront distribution URL',
      exportName: `React-Landing-Page-Template-1774090091-DistributionUrl`,
    });
  }
}
