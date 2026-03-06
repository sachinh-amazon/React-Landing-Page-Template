# React JS Landing Page Template

**

# 🛎️🛎️ Good news! New & improved [V2](https://github.com/issaafalkattan/react-landing-page-template-2021) is out  

**


### <a href="https://react-landing-page-template-93ne.vercel.app/">LIVE DEMO</a> 

## Description
This is a ReactJS based landing page template, fit for a startup company/service with a one page view. The design is inspired by a template from <a href="https://www.free-css.com/assets/files/free-css-templates/preview/page234/interact/">Free-CSS.com </a>
All 'visual' data can be easily modified by changing the data.json file.

## 🚀 Deployment

### Live Deployment on AWS

**Website URL**: https://d3hjyzxp0fpq7h.cloudfront.net

This application is deployed on AWS using S3 and CloudFront CDN for optimal performance and global availability.

### Deploy to AWS

To deploy this application to your own AWS account:

```bash
cd infra
npx cdk deploy --require-approval never \
  -c deploymentId=React-Landing-Page-Template-1772807429 \
  --outputs-file cdk-outputs.json
```

For detailed deployment information, monitoring, and troubleshooting, see [DEPLOYMENT.md](DEPLOYMENT.md).

### Deployment Features

- ✅ Global CDN distribution via CloudFront
- ✅ HTTPS enabled by default
- ✅ Automatic cache invalidation
- ✅ Infrastructure as Code (AWS CDK)
- ✅ Serverless architecture

## Make it Yours!
### 1. Preps
You will need to have <a href="https://nodejs.org/">Node JS</a> installed on your pc. 

### 2. Clone Files
After cloning the files, you will have to run ```yarn``` followed by ```yarn start``` in the CLI
### 3. Add your own data 
Change the data in the ```data.json``` file as well as add any images to ```public/img/```
You can also change styles by modifying the ```public/css``` files.
If you need the contact form to work, you also need to create an EmailJS account, and modify the ```src/components/contact.jsx``` file to replace your own service ID, template ID and Public Key

## Like this project?
<a href="https://www.buymeacoffee.com/issaaf">Buy my a coffee ☕️</a>

## Credits
##### Free CSS 
<a href="https://www.free-css.com/assets/files/free-css-templates/preview/page234/interact/">Free-CSS.com </a>

##### Issaaf kattan
