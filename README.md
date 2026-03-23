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

## Like this project?
<a href="https://www.buymeacoffee.com/issaaf">Buy my a coffee ☕️</a>

## Credits
##### Free CSS 
<a href="https://www.free-css.com/assets/files/free-css-templates/preview/page234/interact/">Free-CSS.com </a>

##### Issaaf kattan

## Deployment

### 🌐 Live Deployment URL

The application is deployed and publicly accessible at:

**`https://dxdm9cfgroj9u.cloudfront.net`**

> Served globally via **Amazon CloudFront** CDN, backed by an **S3** private bucket.
> Deployment ID: `React-Landing-Page-Template-1774260534`

### 🚀 Deploy Command

To rebuild and redeploy the application to AWS:

```bash
# 1. Install dependencies and build
yarn install && yarn build

# 2. Sync build output to S3
aws s3 sync build/ s3://frontendstack-react-landing-pag-sitebucket397a1860-pnntdytkcfnd \
  --delete \
  --region us-east-1

# 3. Invalidate CloudFront cache
aws cloudfront create-invalidation \
  --distribution-id E37WQPHM8LKW3J \
  --paths "/*"
```

For full deployment details (infrastructure, stack outputs, teardown), see [DEPLOYMENT.md](./DEPLOYMENT.md).
