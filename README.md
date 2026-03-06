# React JS Landing Page Template

**

# 🛎️🛎️ Good news! New & improved [V2](https://github.com/issaafalkattan/react-landing-page-template-2021) is out  

**


### <a href="https://react-landing-page-template-93ne.vercel.app/">LIVE DEMO</a> 

## Description
This is a ReactJS based landing page template, fit for a startup company/service with a one page view. The design is inspired by a template from <a href="https://www.free-css.com/assets/files/free-css-templates/preview/page234/interact/">Free-CSS.com </a>
All 'visual' data can be easily modified by changing the data.json file.

## 🚀 Deployment

### Live Deployment
This project is deployed on AWS using CloudFront and S3:

**🌐 Live URL:** https://d3vs9h9m1qta3i.cloudfront.net

### Deploy to AWS
To deploy this project to your own AWS account:

```bash
# 1. Build the application
npm run build

# 2. Deploy using CDK
cd infra
npx cdk deploy --require-approval never \
  -c deploymentId=React-Landing-Page-Template-1772813661
```

For complete deployment documentation, see [DEPLOYMENT.md](DEPLOYMENT.md)

### AWS Infrastructure
- **CloudFront Distribution** - Global CDN with HTTPS
- **S3 Bucket** - Static file hosting
- **CloudFront Function** - SPA routing support
- **Origin Access Identity** - Secure bucket access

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
