import * as cdk from 'aws-cdk-lib';
import { Hosting } from '@aws-blocks/blocks/cdk';

const app = new cdk.App();
const sandboxId = app.node.tryGetContext('sandboxId');
const sandboxMode = !!sandboxId;

const stackName = sandboxMode
  ? `react-landing-page-stack-${sandboxId}`
  : 'react-landing-page-stack';

const stack = new cdk.Stack(app, stackName);

cdk.Tags.of(app).add("aws-mcp:deploy:sop", "migrate-static-site-to-blocks");

if (!sandboxMode) {
  new Hosting(stack, 'Hosting', {
    buildOutputDir: 'build',
    framework: 'static',
    contentSecurityPolicy: "font-src 'self' fonts.gstatic.com; style-src 'self' 'unsafe-inline' fonts.googleapis.com; connect-src 'self'; img-src 'self' data: blob:; script-src 'self' 'unsafe-inline' 'unsafe-eval'",
  });
}
