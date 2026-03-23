import * as cdk from 'aws-cdk-lib';
import { Construct } from 'constructs';
import * as s3 from 'aws-cdk-lib/aws-s3';
import * as cloudfront from 'aws-cdk-lib/aws-cloudfront';
import * as origins from 'aws-cdk-lib/aws-cloudfront-origins';
import * as iam from 'aws-cdk-lib/aws-iam';

export class FrontendStack extends cdk.Stack {
  constructor(scope: Construct, id: string, props?: cdk.StackProps) {
    super(scope, id, props);

    // ------------------------------------------------------------------ //
    //  S3 Bucket — private bucket for static-asset hosting                //
    // ------------------------------------------------------------------ //
    const siteBucket = new s3.Bucket(this, 'SiteBucket', {
      blockPublicAccess: s3.BlockPublicAccess.BLOCK_ALL,
      encryption: s3.BucketEncryption.S3_MANAGED,
      enforceSSL: true,
      versioned: false,
      removalPolicy: cdk.RemovalPolicy.DESTROY,   // easy cleanup
      autoDeleteObjects: true,                     // empty bucket on destroy
    });

    // ------------------------------------------------------------------ //
    //  Origin Access Control (OAC) — replaces the legacy OAI              //
    // ------------------------------------------------------------------ //
    const oac = new cloudfront.CfnOriginAccessControl(this, 'SiteOAC', {
      originAccessControlConfig: {
        name: `${id}-OAC`,
        originAccessControlOriginType: 's3',
        signingBehavior: 'always',
        signingProtocol: 'sigv4',
        description: `OAC for ${id} S3 origin`,
      },
    });

    // ------------------------------------------------------------------ //
    //  CloudFront Distribution                                             //
    // ------------------------------------------------------------------ //
    const distribution = new cloudfront.Distribution(this, 'SiteDistribution', {
      defaultRootObject: 'index.html',
      defaultBehavior: {
        // S3BucketOrigin.withOriginAccessControl() is the L2 helper for OAC
        origin: origins.S3BucketOrigin.withOriginAccessControl(siteBucket),
        viewerProtocolPolicy: cloudfront.ViewerProtocolPolicy.REDIRECT_TO_HTTPS,
        cachePolicy: cloudfront.CachePolicy.CACHING_OPTIMIZED,
        allowedMethods: cloudfront.AllowedMethods.ALLOW_GET_HEAD_OPTIONS,
        compress: true,
      },
      errorResponses: [
        // SPA fallback — let the React router handle client-side routing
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
      comment: `CloudFront distribution for ${id}`,
    });

    // ------------------------------------------------------------------ //
    //  Wire OAC to the distribution's S3 origin via L1 escape-hatch       //
    //  (The L2 helper creates OAC automatically, so we grab the           //
    //   CfnDistribution reference only to attach our named OAC)           //
    // ------------------------------------------------------------------ //
    const cfnDistribution = distribution.node.defaultChild as cloudfront.CfnDistribution;

    // Attach the explicit OAC we created above to origin index 0
    cfnDistribution.addPropertyOverride(
      'DistributionConfig.Origins.0.OriginAccessControlId',
      oac.getAtt('Id'),
    );

    // Remove the OAI S3OriginConfig if the L2 helper added one
    cfnDistribution.addPropertyOverride(
      'DistributionConfig.Origins.0.S3OriginConfig.OriginAccessIdentity',
      '',
    );

    // ------------------------------------------------------------------ //
    //  Bucket policy — grant CloudFront OAC read access                   //
    // ------------------------------------------------------------------ //
    siteBucket.addToResourcePolicy(
      new iam.PolicyStatement({
        sid: 'AllowCloudFrontOACReadOnly',
        effect: iam.Effect.ALLOW,
        principals: [new iam.ServicePrincipal('cloudfront.amazonaws.com')],
        actions: ['s3:GetObject'],
        resources: [siteBucket.arnForObjects('*')],
        conditions: {
          StringEquals: {
            'AWS:SourceArn': this.formatArn({
              service: 'cloudfront',
              region: '',                          // CloudFront is global
              resource: 'distribution',
              resourceName: distribution.distributionId,
            }),
          },
        },
      }),
    );

    // ------------------------------------------------------------------ //
    //  Stack Outputs                                                       //
    // ------------------------------------------------------------------ //
    new cdk.CfnOutput(this, 'CloudFrontURL', {
      description: 'CloudFront distribution URL',
      value: `https://${distribution.distributionDomainName}`,
      exportName: `${id}-CloudFrontURL`,
    });

    new cdk.CfnOutput(this, 'S3BucketName', {
      description: 'S3 bucket that holds the static assets',
      value: siteBucket.bucketName,
      exportName: `${id}-S3BucketName`,
    });

    new cdk.CfnOutput(this, 'DistributionId', {
      description: 'CloudFront distribution ID',
      value: distribution.distributionId,
      exportName: `${id}-DistributionId`,
    });
  }
}
