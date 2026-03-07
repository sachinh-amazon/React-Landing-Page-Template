# React JS Landing Page Template

**

# 🛎️🛎️ Good news! New & improved [V2](https://github.com/issaafalkattan/react-landing-page-template-2021) is out  

**


### <a href="https://react-landing-page-template-93ne.vercel.app/">LIVE DEMO</a> 

## Description
This is a ReactJS based landing page template, fit for a startup company/service with a one page view. The design is inspired by a template from <a href="https://www.free-css.com/assets/files/free-css-templates/preview/page234/interact/">Free-CSS.com </a>
All 'visual' data can be easily modified by changing the data.json file.

## Make it Yours!
### 1. Preps
You will need to have <a href="https://nodejs.org/">Node JS</a> installed on your pc. 

### 2. Clone Files
After cloning the files, you will have to run ```yarn``` followed by ```yarn start``` in the CLI
### 3. Add your own data 
Change the data in the ```data.json``` file as well as add any images to ```public/img/```
You can also change styles by modifying the ```public/css``` files.
If you need the contact form to work, you also need to create an EmailJS account, and modify the ```src/components/contact.jsx``` file to replace your own service ID, template ID and Public Key

## 🚀 AWS Deployment

This application is deployed on AWS using S3 and CloudFront for global content delivery.

### 🌐 Live Deployment

**CloudFront URL:** [https://d1ah55dmss0qbz.cloudfront.net](https://d1ah55dmss0qbz.cloudfront.net)

### 📦 Deploy to AWS

To deploy this application to AWS, use the deployment script:

```bash
./scripts/deploy.sh
```

Or deploy manually:

```bash
# 1. Build the application
npm install
npm run build

# 2. Deploy to S3
aws s3 sync build/ s3://react-landing-page-react-landing-page-template-1772870286/ \
  --delete \
  --region eu-west-1

# 3. Invalidate CloudFront cache
aws cloudfront create-invalidation \
  --distribution-id EUNGRM8A0P5D2 \
  --paths "/*" \
  --region eu-west-1
```

### 📚 Deployment Documentation

For detailed deployment information, infrastructure details, and management commands, see:
- **[DEPLOYMENT.md](./DEPLOYMENT.md)** - Complete deployment guide
- **[CDK_STACK_GENERATION_COMPLETE.md](./CDK_STACK_GENERATION_COMPLETE.md)** - Infrastructure details

### 🏗️ Infrastructure

The deployment includes:
- **S3 Bucket:** Static file hosting with encryption
- **CloudFront Distribution:** Global CDN for fast delivery
- **CloudFront Function:** URL rewriting for SPA routing
- **Origin Access Identity:** Secure S3 access
- **Region:** eu-west-1 (Ireland)

## Like this project?
<a href="https://www.buymeacoffee.com/issaaf">Buy my a coffee ☕️</a>

## Credits
##### Free CSS 
<a href="https://www.free-css.com/assets/files/free-css-templates/preview/page234/interact/">Free-CSS.com </a>

##### Issaaf kattan
