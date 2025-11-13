# Azure App Service Deployment Script for High CPU Load Generator
# This script deploys the application to Azure App Service (Standard S1)

param(
    [Parameter(Mandatory=$true)]
    [string]$ResourceGroupName,

    [Parameter(Mandatory=$true)]
    [string]$AppServicePlanName,

    [Parameter(Mandatory=$true)]
    [string]$WebAppName,

    [Parameter(Mandatory=$false)]
    [string]$Location = "eastus"
)

Write-Host "Starting deployment to Azure App Service..." -ForegroundColor Green

# Check if logged in to Azure
Write-Host "Checking Azure login status..." -ForegroundColor Yellow
$context = az account show 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Not logged in to Azure. Please log in..." -ForegroundColor Red
    az login
}

# Create Resource Group if it doesn't exist
Write-Host "Creating resource group '$ResourceGroupName'..." -ForegroundColor Yellow
az group create --name $ResourceGroupName --location $Location

# Create App Service Plan (Standard S1)
Write-Host "Creating App Service Plan '$AppServicePlanName' with S1 SKU..." -ForegroundColor Yellow
az appservice plan create `
    --name $AppServicePlanName `
    --resource-group $ResourceGroupName `
    --sku S1 `
    --is-linux $false

# Create Web App
Write-Host "Creating Web App '$WebAppName'..." -ForegroundColor Yellow
az webapp create `
    --name $WebAppName `
    --resource-group $ResourceGroupName `
    --plan $AppServicePlanName `
    --runtime "DOTNET|9.0"

# Build and publish the application
Write-Host "Building and publishing the application..." -ForegroundColor Yellow
Set-Location -Path "HighCPUApp"
dotnet publish -c Release -o ./publish

# Create deployment package
Write-Host "Creating deployment package..." -ForegroundColor Yellow
if (Test-Path "./app.zip") {
    Remove-Item "./app.zip" -Force
}

# Compress the publish folder
Compress-Archive -Path "./publish/*" -DestinationPath "./app.zip" -Force

# Deploy to Azure
Write-Host "Deploying to Azure App Service..." -ForegroundColor Yellow
az webapp deployment source config-zip `
    --resource-group $ResourceGroupName `
    --name $WebAppName `
    --src "./app.zip"

# Clean up
Write-Host "Cleaning up deployment files..." -ForegroundColor Yellow
Remove-Item -Recurse -Force "./publish"
Remove-Item -Force "./app.zip"

Set-Location -Path ".."

# Get the URL
$webAppUrl = "https://$WebAppName.azurewebsites.net"

Write-Host "`nDeployment completed successfully!" -ForegroundColor Green
Write-Host "Application URL: $webAppUrl" -ForegroundColor Cyan
Write-Host "`nNext steps:" -ForegroundColor Yellow
Write-Host "1. Open the application: $webAppUrl" -ForegroundColor White
Write-Host "2. Set up CPU alerts in Azure Portal" -ForegroundColor White
Write-Host "3. Configure auto-scaling if needed" -ForegroundColor White
Write-Host "4. Click 'Start High CPU Load' to test" -ForegroundColor White
