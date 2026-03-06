# React JS Landing Page Template

**

# 🛎️🛎️ Good news! New & improved [V2](https://github.com/issaafalkattan/react-landing-page-template-2021) is out  

**


### <a href="https://react-landing-page-template-93ne.vercel.app/">LIVE DEMO</a> 

## Description
This is a ReactJS based landing page template, fit for a startup company/service with a one page view. The design is inspired by a template from <a href="https://www.free-css.com/assets/files/free-css-templates/preview/page234/interact/">Free-CSS.com </a>
All 'visual' data can be easily modified by changing the data.json file.

## 🚀 AWS Deployment

This project is deployed on AWS using S3 and CloudFront for fast, global content delivery.

### Live Deployment
**🌐 Live URL**: <a href="https://duzs4w3g7z4ka.cloudfront.net">https://duzs4w3g7z4ka.cloudfront.net</a>

**Deployment Status**: ✅ Active  
**Region**: EU West (Ireland) - `eu-west-1`  
**CDN**: CloudFront with global edge locations

### Quick Deploy

Deploy this project to your own AWS account with one command:

```bash
./scripts/deploy.sh
```

**Prerequisites**:
- AWS CLI configured with credentials
- Node.js 18+ and npm installed
- AWS account with appropriate permissions

The deployment script will:
1. ✅ Install dependencies
2. ✅ Build the React application
3. ✅ Deploy AWS infrastructure (S3 + CloudFront)
4. ✅ Upload built files to S3
5. ✅ Output your CloudFront URL

### Deployment Architecture

```
┌─────────────┐      ┌──────────────┐      ┌─────────────┐
│   User      │─────▶│  CloudFront  │─────▶│ S3 Bucket   │
│  Browser    │◀─────│ Distribution │◀─────│ (Website)   │
└─────────────┘      └──────────────┘      └─────────────┘
     HTTPS           Global Edge Cache       Static Files
```

**Features**:
- 🚀 Global CDN with CloudFront
- 🔒 HTTPS encryption
- ⚡ Fast content delivery
- 💰 Cost-effective (~$0.11/month)
- 🔄 Easy updates with deploy script

### Manual Deployment

See [DEPLOYMENT.md](./DEPLOYMENT.md) for detailed deployment instructions, AWS resource details, and management commands.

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
