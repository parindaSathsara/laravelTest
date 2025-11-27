# Quick Deployment Script for AWS Lambda
# This script helps you deploy your Laravel API to AWS Lambda

Write-Host "=== Laravel to AWS Lambda Deployment ===" -ForegroundColor Cyan
Write-Host ""

# Step 1: Check prerequisites
Write-Host "Step 1: Checking prerequisites..." -ForegroundColor Yellow

# Check if Serverless Framework is installed
try {
    $serverlessVersion = & serverless --version 2>&1
    Write-Host "✓ Serverless Framework is installed" -ForegroundColor Green
} catch {
    Write-Host "✗ Serverless Framework not found. Please install it:" -ForegroundColor Red
    Write-Host "  npm install -g serverless" -ForegroundColor White
    exit 1
}

# Check if AWS CLI is installed
try {
    $awsVersion = & aws --version 2>&1
    Write-Host "✓ AWS CLI is installed" -ForegroundColor Green
} catch {
    Write-Host "✗ AWS CLI not found. Please install it from:" -ForegroundColor Red
    Write-Host "  https://aws.amazon.com/cli/" -ForegroundColor White
    exit 1
}

# Step 2: Verify AWS credentials
Write-Host ""
Write-Host "Step 2: Verifying AWS credentials..." -ForegroundColor Yellow
try {
    $awsIdentity = & aws sts get-caller-identity 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ AWS credentials are configured" -ForegroundColor Green
    } else {
        throw "AWS credentials not configured"
    }
} catch {
    Write-Host "✗ AWS credentials not configured. Please run:" -ForegroundColor Red
    Write-Host "  aws configure" -ForegroundColor White
    exit 1
}

# Step 3: Generate APP_KEY if needed
Write-Host ""
Write-Host "Step 3: Checking APP_KEY..." -ForegroundColor Yellow
$appKey = php artisan key:generate --show
Write-Host "✓ APP_KEY: $appKey" -ForegroundColor Green

# Step 4: Ask if user wants to store APP_KEY in AWS Systems Manager
Write-Host ""
$storeKey = Read-Host "Do you want to store APP_KEY in AWS Systems Manager? (y/n)"
if ($storeKey -eq "y") {
    Write-Host "Storing APP_KEY in AWS Systems Manager..." -ForegroundColor Yellow
    $region = Read-Host "Enter AWS region (default: us-east-1)"
    if ([string]::IsNullOrWhiteSpace($region)) { $region = "us-east-1" }
    
    try {
        aws ssm put-parameter --name "/laravel/app-key" --value "$appKey" --type "SecureString" --region $region --overwrite
        Write-Host "✓ APP_KEY stored in AWS Systems Manager" -ForegroundColor Green
    } catch {
        Write-Host "✗ Failed to store APP_KEY. Please check your AWS permissions." -ForegroundColor Red
    }
}

# Step 5: Clear and cache Laravel configs
Write-Host ""
Write-Host "Step 4: Optimizing Laravel for production..." -ForegroundColor Yellow
php artisan config:clear
php artisan route:clear
php artisan view:clear
Write-Host "✓ Laravel cache cleared" -ForegroundColor Green

# Step 6: Ask if user wants to deploy
Write-Host ""
$deploy = Read-Host "Ready to deploy to AWS Lambda? (y/n)"
if ($deploy -eq "y") {
    Write-Host ""
    Write-Host "Deploying to AWS Lambda..." -ForegroundColor Yellow
    Write-Host "This may take a few minutes..." -ForegroundColor Cyan
    Write-Host ""
    
    serverless deploy
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "=== Deployment Successful! ===" -ForegroundColor Green
        Write-Host ""
        Write-Host "Next steps:" -ForegroundColor Cyan
        Write-Host "1. Test your API endpoint (shown above)" -ForegroundColor White
        Write-Host "2. Run migrations: serverless bref:cli --args=`"migrate --force`"" -ForegroundColor White
        Write-Host "3. View logs: serverless logs -f web --tail" -ForegroundColor White
    } else {
        Write-Host ""
        Write-Host "✗ Deployment failed. Please check the errors above." -ForegroundColor Red
    }
} else {
    Write-Host "Deployment cancelled. Run 'serverless deploy' when ready." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "For more information, see AWS_LAMBDA_DEPLOYMENT_GUIDE.md" -ForegroundColor Cyan
