# AWS Lambda Deployment Guide for Laravel API

## ✅ Prerequisites Completed
- [x] Bref and Laravel Bridge installed
- [x] serverless.yml configuration created

## 📋 Complete Deployment Pathway

### Step 1: Install Node.js and Serverless Framework

You need the Serverless Framework to deploy to AWS Lambda.

```powershell
# Install Node.js from https://nodejs.org/ (if not already installed)

# Install Serverless Framework globally
npm install -g serverless
```

### Step 2: Configure AWS Credentials

You need AWS CLI credentials configured on your machine.

```powershell
# Install AWS CLI from https://aws.amazon.com/cli/

# Configure AWS credentials
aws configure
```

You'll need to provide:
- AWS Access Key ID
- AWS Secret Access Key  
- Default region (e.g., us-east-1)
- Output format (json)

**How to get AWS credentials:**
1. Log in to AWS Console
2. Go to IAM → Users → Your User
3. Security Credentials tab
4. Create Access Key → CLI
5. Save the Access Key ID and Secret Access Key

### Step 3: Update Environment Variables

Edit your `serverless.yml` to add required environment variables:

```yaml
provider:
    name: aws
    region: us-east-1
    environment:
        APP_ENV: production
        APP_KEY: ${ssm:/laravel/app-key}  # Store in AWS Systems Manager
        APP_DEBUG: false
        LOG_CHANNEL: stderr
        SESSION_DRIVER: cookie
        CACHE_DRIVER: dynamodb  # or 'array' for simple setups
        QUEUE_CONNECTION: sqs   # or 'sync' for simple setups
```

### Step 4: Generate APP_KEY and Store in AWS Systems Manager

```powershell
# Generate a new APP_KEY
php artisan key:generate --show

# Store it in AWS Systems Manager Parameter Store
aws ssm put-parameter --name /laravel/app-key --value "base64:YOUR_GENERATED_KEY_HERE" --type SecureString --region us-east-1
```

### Step 5: Optimize Laravel for Production

```powershell
# Clear and cache configurations
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Install production dependencies only
composer install --optimize-autoloader --no-dev
```

### Step 6: Update serverless.yml (Recommended Changes)

```yaml
service: laravelTest  # Change to your project name

provider:
    name: aws
    region: us-east-1
    environment:
        APP_ENV: production
        APP_KEY: ${ssm:/laravel/app-key}
        APP_DEBUG: false
        LOG_CHANNEL: stderr
        SESSION_DRIVER: cookie
        
        # For database (if using RDS)
        # DB_CONNECTION: mysql
        # DB_HOST: ${ssm:/laravel/db-host}
        # DB_DATABASE: ${ssm:/laravel/db-name}
        # DB_USERNAME: ${ssm:/laravel/db-username}
        # DB_PASSWORD: ${ssm:/laravel/db-password}
```

### Step 7: Deploy to AWS Lambda

```powershell
# Deploy to AWS
serverless deploy

# Or deploy to a specific stage
serverless deploy --stage production
```

This will:
- Package your Laravel application
- Upload to AWS S3
- Create Lambda functions
- Set up API Gateway
- Configure all resources

### Step 8: Test Your Deployment

After deployment, Serverless will output your API endpoint:

```
endpoint: https://xxxxx.execute-api.us-east-1.amazonaws.com
```

Test your API:
```powershell
# Test the simple route we created
curl https://xxxxx.execute-api.us-east-1.amazonaws.com/api/test
```

### Step 9: Run Artisan Commands on Lambda

```powershell
# Run migrations
serverless bref:cli --args="migrate --force"

# Run any artisan command
serverless bref:cli --args="route:list"
```

## 🗄️ Database Options

### Option A: Amazon RDS (Recommended for Production)
- Create RDS instance (MySQL/PostgreSQL)
- Store credentials in AWS Systems Manager
- Update serverless.yml with DB environment variables

### Option B: Amazon Aurora Serverless
- Best for variable workloads
- Scales automatically
- Pay only for what you use

### Option C: DynamoDB
- NoSQL option
- Fully serverless
- Great for simple key-value data

## 📦 Storage Options

### For File Uploads (use S3):

Update `config/filesystems.php`:
```php
'default' => env('FILESYSTEM_DISK', 's3'),

'disks' => [
    's3' => [
        'driver' => 's3',
        'key' => env('AWS_ACCESS_KEY_ID'),
        'secret' => env('AWS_SECRET_ACCESS_KEY'),
        'region' => env('AWS_DEFAULT_REGION'),
        'bucket' => env('AWS_BUCKET'),
    ],
],
```

## 🔧 Additional Configurations

### Enable CORS for API

Create `config/cors.php` or update existing:
```php
'paths' => ['api/*'],
'allowed_methods' => ['*'],
'allowed_origins' => ['*'],
'allowed_headers' => ['*'],
```

### Cold Start Optimization

Add to `serverless.yml`:
```yaml
functions:
    web:
        provisionedConcurrency: 1  # Keep 1 instance warm
        reservedConcurrency: 10    # Limit concurrent executions
```

## 💰 Cost Estimation

AWS Lambda Free Tier includes:
- 1 million requests per month
- 400,000 GB-seconds of compute time per month

Estimated costs for small API:
- **< 100K requests/month**: ~$0-5
- **100K-1M requests/month**: ~$5-20
- **1M+ requests/month**: ~$20+

## 🚀 Deployment Commands Reference

```powershell
# Deploy
serverless deploy

# Deploy single function
serverless deploy function -f web

# View logs
serverless logs -f web --tail

# Remove deployment
serverless remove

# Run artisan commands
serverless bref:cli --args="your:command"

# Local testing with Bref
php artisan serve
```

## 🔍 Monitoring & Debugging

### CloudWatch Logs
All logs are automatically sent to CloudWatch:
```powershell
serverless logs -f web --tail
```

### Enable X-Ray Tracing
Add to `serverless.yml`:
```yaml
provider:
    tracing:
        lambda: true
        apiGateway: true
```

## 🛡️ Security Best Practices

1. **Never commit `.env` file** - Use AWS Systems Manager
2. **Use IAM roles** - Don't hardcode credentials
3. **Enable VPC** - For RDS database access
4. **Use API Gateway authentication** - API keys, Cognito, or Lambda authorizers
5. **Enable AWS WAF** - For API Gateway protection

## 📚 Useful Resources

- Bref Documentation: https://bref.sh/docs/
- Serverless Framework: https://www.serverless.com/framework/docs
- AWS Lambda PHP: https://aws.amazon.com/blogs/compute/introducing-aws-lambda-support-for-php/
- Laravel on Lambda: https://bref.sh/docs/frameworks/laravel.html

## 🎯 Next Steps

1. ✅ Install Serverless Framework
2. ✅ Configure AWS credentials  
3. ✅ Store APP_KEY in Systems Manager
4. ✅ Update serverless.yml with your settings
5. ✅ Run `serverless deploy`
6. ✅ Test your API endpoint
7. ✅ Set up database (if needed)
8. ✅ Configure custom domain (optional)

---

**Need help?** Check the troubleshooting section below!

## 🐛 Common Issues & Solutions

### Issue: "Invalid cross-device link" during deployment
**Solution**: This happens on Windows. Use WSL2 or deploy from a Linux environment.

### Issue: "APP_KEY not set"
**Solution**: Store APP_KEY in AWS Systems Manager Parameter Store.

### Issue: Cold starts are slow
**Solution**: Use provisioned concurrency or consider AWS Lambda SnapStart (for supported runtimes).

### Issue: Database connection timeout
**Solution**: Ensure Lambda is in the same VPC as your RDS instance.

### Issue: File uploads not working
**Solution**: Lambda has read-only filesystem (except /tmp). Use S3 for file storage.
