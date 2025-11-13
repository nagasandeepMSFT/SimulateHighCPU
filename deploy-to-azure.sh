#!/bin/bash

# Azure App Service Deployment Script for High CPU Load Generator
# This script deploys the application to Azure App Service (Standard S1)

# Color definitions
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RED='\033[0;31m'
WHITE='\033[1;37m'
NC='\033[0m' # No Color

# Check if required parameters are provided
if [ $# -lt 3 ]; then
    echo -e "${RED}Error: Missing required parameters${NC}"
    echo "Usage: ./deploy-to-azure.sh <ResourceGroupName> <AppServicePlanName> <WebAppName> [Location]"
    echo "Example: ./deploy-to-azure.sh myResourceGroup myAppPlan myHighCPUApp eastus"
    exit 1
fi

RESOURCE_GROUP=$1
APP_SERVICE_PLAN=$2
WEB_APP_NAME=$3
LOCATION=${4:-eastus}

echo -e "${GREEN}Starting deployment to Azure App Service...${NC}"

# Check if logged in to Azure
echo -e "${YELLOW}Checking Azure login status...${NC}"
if ! az account show &> /dev/null; then
    echo -e "${RED}Not logged in to Azure. Please log in...${NC}"
    az login
fi

# Create Resource Group if it doesn't exist
echo -e "${YELLOW}Creating resource group '$RESOURCE_GROUP'...${NC}"
az group create --name "$RESOURCE_GROUP" --location "$LOCATION"

# Create App Service Plan (Standard S1)
echo -e "${YELLOW}Creating App Service Plan '$APP_SERVICE_PLAN' with S1 SKU...${NC}"
az appservice plan create \
    --name "$APP_SERVICE_PLAN" \
    --resource-group "$RESOURCE_GROUP" \
    --sku S1 \
    --is-linux false

# Create Web App
echo -e "${YELLOW}Creating Web App '$WEB_APP_NAME'...${NC}"
az webapp create \
    --name "$WEB_APP_NAME" \
    --resource-group "$RESOURCE_GROUP" \
    --plan "$APP_SERVICE_PLAN" \
    --runtime "DOTNET|9.0"

# Build and publish the application
echo -e "${YELLOW}Building and publishing the application...${NC}"
cd HighCPUApp || exit
dotnet publish -c Release -o ./publish

# Create deployment package
echo -e "${YELLOW}Creating deployment package...${NC}"
rm -f ./app.zip
cd publish || exit
zip -r ../app.zip . > /dev/null
cd ..

# Deploy to Azure
echo -e "${YELLOW}Deploying to Azure App Service...${NC}"
az webapp deployment source config-zip \
    --resource-group "$RESOURCE_GROUP" \
    --name "$WEB_APP_NAME" \
    --src ./app.zip

# Clean up
echo -e "${YELLOW}Cleaning up deployment files...${NC}"
rm -rf ./publish
rm -f ./app.zip

cd ..

# Get the URL
WEB_APP_URL="https://${WEB_APP_NAME}.azurewebsites.net"

echo -e "\n${GREEN}Deployment completed successfully!${NC}"
echo -e "${CYAN}Application URL: $WEB_APP_URL${NC}"
echo -e "\n${YELLOW}Next steps:${NC}"
echo -e "${WHITE}1. Open the application: $WEB_APP_URL${NC}"
echo -e "${WHITE}2. Set up CPU alerts in Azure Portal${NC}"
echo -e "${WHITE}3. Configure auto-scaling if needed${NC}"
echo -e "${WHITE}4. Click 'Start High CPU Load' to test${NC}"
