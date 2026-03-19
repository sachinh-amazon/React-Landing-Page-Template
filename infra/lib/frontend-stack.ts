import * as cdk from 'aws-cdk-lib/core';
import { Construct } from 'constructs';
import * as s3 from 'aws-cdk-lib/aws-s3';
import * as cloudfront from 'aws-cdk-lib/aws-cloudfront';
import * as origins from 'aws-cdk-lib/aws-cloudfront-origins';
import * as s3deploy from 'aws-cdk-lib/aws-s3-deployment';
import * as path from 'path';

/**
 * FrontendStack
 *
 * Deploys a Create React App (SPA) to S3 + CloudFront.
 * Stack name suffix: React-Landing-Page-Template-1773952674
 *
 * Resources:
 *  - S3 bucket (private, website hosting disabled – accessed only via CloudFront OAC)
 *  - CloudFront Function for SPA URL rewrites (index.html fallback)
 *  - CloudFront distribution with OAC → S3 origin
 */
export class FrontendStack extends cdk.Stack {
  /** The URL of the CloudFront distribution */
  public readonly distributionUrl: string;

  constructor(scope: Construct, id: string, props?: cdk.StackProps) {
    super(scope, id, props);

    // ── S3 Bucket ──────────────────────────────────────────────────────────────
    // Private bucket – all public access blocked; CloudFront OAC grants access.
    const siteBucket = new s3.Bucket(this, 'SiteBucket', {
      bucketName: `react-landing-page-template-1773952674`,
      blockPublicAccess: s3.BlockPublicAccess.BLOCK_ALL,
      encryption: s3.BucketEncryption.S3_MANAGED,
      versioned: false,
      removalPolicy: cdk.RemovalPolicy.DESTROY,
      autoDeleteObjects: true,
    });

    // ── CloudFront Function – SPA URL Rewrite ──────────────────────────────────
    // For Create React App (and any SPA):
    //   • Requests to /some/route  → rewritten to /index.html
    //   • Requests to static files (containing a dot in the last path segment)
    //     are passed through as-is so that /static/js/main.abc123.js works.
    const spaRewriteFunction = new cloudfront.Function(this, 'SpaRewriteFunction', {
      functionName: `spa-rewrite-React-Landing-Page-Template-1773952674`,
      comment: 'Rewrite all non-file requests to /index.html for SPA routing (Create React App)',
      runtime: cloudfront.FunctionRuntime.JS_2_0,
      code: cloudfront.FunctionCode.fromInline(`
function handler(event) {
  var request = event.request;
  var uri = request.uri;

  // Pass through requests that look like static files (have an extension).
  // The last segment of the path is checked for a dot to identify file requests.
  var lastSegment = uri.split('/').pop();
  if (lastSegment && lastSegment.includes('.')) {
    return request;
  }

  // Rewrite all other paths (SPA routes) to /index.html.
  request.uri = '/index.html';
  return request;
}
      `.trim()),
    });

    // ── CloudFront Distribution ────────────────────────────────────────────────
    const distribution = new cloudfront.Distribution(this, 'SiteDistribution', {
      comment: `React-Landing-Page-Template-1773952674 – Create React App`,
      defaultBehavior: {
        origin: origins.S3BucketOrigin.withOriginAccessControl(siteBucket),
        viewerProtocolPolicy: cloudfront.ViewerProtocolPolicy.REDIRECT_TO_HTTPS,
        cachePolicy: cloudfront.CachePolicy.CACHING_OPTIMIZED,
        allowedMethods: cloudfront.AllowedMethods.ALLOW_GET_HEAD_OPTIONS,
        functionAssociations: [
          {
            function: spaRewriteFunction,
            eventType: cloudfront.FunctionEventType.VIEWER_REQUEST,
          },
        ],
      },
      defaultRootObject: 'index.html',
      // Custom error responses ensure SPA routing works even on hard refreshes
      // or direct deep-link navigation (404 / 403 from S3 → serve index.html).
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
      priceClass: cloudfront.PriceClass.PRICE_CLASS_100,
    });

    this.distributionUrl = `https://${distribution.distributionDomainName}`;

    // ── Stack Outputs ──────────────────────────────────────────────────────────
    new cdk.CfnOutput(this, 'BucketName', {
      value: siteBucket.bucketName,
      description: 'S3 bucket that hosts the static assets',
      exportName: `React-Landing-Page-Template-1773952674-BucketName`,
    });

    new cdk.CfnOutput(this, 'DistributionId', {
      value: distribution.distributionId,
      description: 'CloudFront distribution ID',
      exportName: `React-Landing-Page-Template-1773952674-DistributionId`,
    });

    new cdk.CfnOutput(this, 'DistributionUrl', {
      value: this.distributionUrl,
      description: 'CloudFront distribution URL (HTTPS)',
      exportName: `React-Landing-Page-Template-1773952674-DistributionUrl`,
    });
  }
}
