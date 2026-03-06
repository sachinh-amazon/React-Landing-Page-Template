# Quick Start Guide

Deploy your React Landing Page to AWS in minutes!

## ⚡ One-Command Deployment

```bash
./scripts/deploy.sh
```

That's it! The script handles everything automatically.

## 📋 What Gets Deployed

```
┌─────────────────────────────────────────────┐
│           CloudFront Distribution           │
│  - HTTPS (with automatic HTTP redirect)     │
│  - Global CDN (fast worldwide)              │
│  - Custom error pages (SPA support)         │
│  - URL rewriting for React Router           │
└─────────────────┬───────────────────────────┘
                  │
                  │ Origin Access Identity
                  │
┌─────────────────▼───────────────────────────┐
│              S3 Bucket                      │
│  - Private (not publicly accessible)        │
│  - Encrypted (AES256)                       │
│  - Auto-delete on stack removal             │
└─────────────────────────────────────────────┘
```

## 🚀 Before You Start

Make sure you have:

1. **AWS CLI** configured:
   ```bash
   aws configure
   ```

2. **Node.js** installed:
   ```bash
   node --version  # Should be v14+
   ```

3. **AWS CDK** installed globally:
   ```bash
   npm install -g aws-cdk
   ```

## 📖 Step-by-Step

### 1. Configure AWS Credentials

```bash
aws configure
# Enter:
#   AWS Access Key ID: YOUR_ACCESS_KEY
#   AWS Secret Access Key: YOUR_SECRET_KEY
#   Default region name: us-east-1
#   Default output format: json
```

### 2. Make Script Executable (if needed)

```bash
chmod +x scripts/deploy.sh
```

### 3. Run Deployment

```bash
./scripts/deploy.sh
```

### 4. Wait for Deployment

The script will:
- ✅ Check prerequisites
- ✅ Install dependencies
- ✅ Build React application
- ✅ Deploy AWS infrastructure
- ✅ Upload files to S3
- ✅ Configure CloudFront
- ✅ Display your application URL

**Time**: ~10-15 minutes (first deployment)

### 5. Access Your Application

At the end, you'll see:

```
🌐 Application URL:
   https://d1234567890abc.cloudfront.net
```

Click the URL to view your deployed application!

## 🔄 Update Deployment

Made changes to your app? Just run again:

```bash
./scripts/deploy.sh
```

The script will:
- Build the updated application
- Upload new files to S3
- Invalidate CloudFront cache
- Keep the same URL (no downtime!)

## 🗑️ Delete Everything

To remove all AWS resources:

```bash
cd infra
cdk destroy
```

Confirm with `y` when prompted.

## ⚠️ Common Issues

### "AWS credentials not configured"
```bash
aws configure
```

### "CDK not installed"
```bash
npm install -g aws-cdk
```

### "Permission denied: ./scripts/deploy.sh"
```bash
chmod +x scripts/deploy.sh
```

### "Build failed"
Check that all dependencies are installed:
```bash
npm install
```

## 📊 What You Get

After deployment:

| Resource | Description |
|----------|-------------|
| **CloudFront URL** | Your application's public URL |
| **S3 Bucket** | Where your files are stored |
| **CloudFront Distribution** | CDN for global fast access |
| **CloudFront Function** | Handles React Router URLs |
| **Origin Access Identity** | Secures S3 access |

## 💰 Estimated Costs

For a typical small website:
- **Free tier eligible**: Yes
- **After free tier**: ~$1-5/month
  - S3: ~$0.01/month (storage)
  - CloudFront: ~$0.50-5/month (data transfer)
  - Lambda: ~$0.00/month (minimal usage)

**Note**: Costs depend on traffic volume.

## 🎯 Deployment Details

- **Deployment ID**: `React-Landing-Page-Template-1772800311`
- **Stack Name**: `ReactLandingPageTemplate-React-Landing-Page-Template-1772800311`
- **Region**: `us-east-1` (default)
- **Framework**: React
- **CDN**: CloudFront (global)
- **Storage**: S3
- **Infrastructure**: AWS CDK

## 🔒 Security Features

✅ HTTPS only (HTTP redirects to HTTPS)  
✅ Private S3 bucket (not directly accessible)  
✅ Encrypted at rest (S3 AES256)  
✅ Origin Access Identity (CloudFront → S3)  
✅ DDoS protection (CloudFront)  

## 🌐 Performance Features

✅ Global CDN (CloudFront edge locations)  
✅ HTTP/2 enabled  
✅ Gzip compression  
✅ Optimized caching  
✅ IPv6 support  

## 📚 More Information

See [README.md](./README.md) for:
- Detailed deployment steps
- Manual deployment instructions
- Troubleshooting guide
- Cache strategy details
- Security information
- Cost breakdown

## 🎉 Success!

Your React Landing Page is now:
- 🌍 Globally accessible
- 🔒 Secure (HTTPS)
- ⚡ Fast (CloudFront CDN)
- 💰 Cost-effective
- 🔄 Easy to update

**Enjoy your deployed application!**

---

Need help? Check the full [README.md](./README.md) or [open an issue](../../issues).
