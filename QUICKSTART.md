# Quick Start Guide - High CPU Load Generator

This guide will get you up and running in under 5 minutes.

## Local Testing (2 minutes)

### Prerequisites
- .NET 9.0 SDK ([Download here](https://dotnet.microsoft.com/download))

### Steps

```bash
# 1. Navigate to the application folder
cd HighCPUApp

# 2. Run the application
dotnet run

# 3. Open browser
# Navigate to http://localhost:5000 or https://localhost:5001
```

### Test the Application

1. You'll see a clean interface with "Start High CPU Load" button
2. Adjust the intensity slider (default is 90%)
3. Click **Start High CPU Load**
4. Watch the status change to "Running"
5. Open Task Manager to see CPU spike
6. Click **Stop CPU Load** to return to normal

## Azure Deployment (5 minutes)

### Prerequisites
- Azure CLI installed ([Download here](https://docs.microsoft.com/cli/azure/install-azure-cli))
- Active Azure subscription

### Option A: PowerShell (Windows)

```powershell
# Run the deployment script
.\deploy-to-azure.ps1 `
    -ResourceGroupName "my-test-rg" `
    -AppServicePlanName "my-app-plan" `
    -WebAppName "my-highcpu-app" `
    -Location "eastus"
```

### Option B: Bash (Linux/Mac)

```bash
# Make script executable
chmod +x deploy-to-azure.sh

# Run the deployment script
./deploy-to-azure.sh my-test-rg my-app-plan my-highcpu-app eastus
```

### Option C: Manual Azure CLI

```bash
# Login to Azure
az login

# Create resource group
az group create --name my-test-rg --location eastus

# Create App Service Plan (Standard S1)
az appservice plan create --name my-app-plan --resource-group my-test-rg --sku S1

# Create Web App
az webapp create --name my-highcpu-app --resource-group my-test-rg --plan my-app-plan

# Build and deploy
cd HighCPUApp
dotnet publish -c Release -o ./publish
cd publish
zip -r ../app.zip .
az webapp deployment source config-zip --resource-group my-test-rg --name my-highcpu-app --src ../app.zip
```

## Setting Up CPU Alerts (3 minutes)

### Azure Portal

1. Navigate to your App Service in [Azure Portal](https://portal.azure.com)
2. Click **Alerts** in the left menu
3. Click **+ Create** → **Alert rule**
4. Configure the alert:
   - **Signal**: CPU Percentage
   - **Threshold**: Greater than **80**
   - **Evaluation**: Every 5 minutes
   - **Action**: Email notification
5. Click **Create**

### Azure CLI

```bash
# Create action group for email notifications
az monitor action-group create \
    --name "HighCPUAlerts" \
    --resource-group "my-test-rg" \
    --short-name "CPUAlert" \
    --email-receiver "admin" "your-email@example.com"

# Create alert rule
az monitor metrics alert create \
    --name "HighCPUAlert" \
    --resource-group "my-test-rg" \
    --scopes "/subscriptions/{subscription-id}/resourceGroups/my-test-rg/providers/Microsoft.Web/sites/my-highcpu-app" \
    --condition "avg Percentage CPU > 80" \
    --window-size 5m \
    --evaluation-frequency 1m \
    --action "HighCPUAlerts"
```

## Test Your Monitoring (2 minutes)

1. **Open your deployed app**: `https://your-app-name.azurewebsites.net`
2. **Start CPU load**: Click "Start High CPU Load" button
3. **Monitor in Azure**:
   - Go to App Service → Metrics
   - Select "CPU Percentage"
   - Watch it climb to 85-95%
4. **Wait for alert**: Should receive email within 5-10 minutes
5. **Stop the load**: Click "Stop CPU Load" button

## Verification Checklist

- [ ] Application runs locally
- [ ] Can start CPU load
- [ ] Can stop CPU load
- [ ] Status updates correctly
- [ ] Deployed to Azure successfully
- [ ] App accessible via Azure URL
- [ ] CPU metrics visible in Azure Portal
- [ ] Alert configured
- [ ] Alert triggered during test
- [ ] Email notification received

## API Testing (Optional)

Test the REST API using curl:

```bash
# Check status
curl https://your-app.azurewebsites.net/api/cpuload/status

# Start CPU load (90% intensity)
curl -X POST https://your-app.azurewebsites.net/api/cpuload/start?intensity=90

# Stop CPU load
curl -X POST https://your-app.azurewebsites.net/api/cpuload/stop
```

## Common Issues & Quick Fixes

### Issue: "CPU not reaching 80%"
**Fix**: Increase intensity slider to 95-100%

### Issue: "App not starting locally"
**Fix**: Ensure .NET 9.0 SDK is installed: `dotnet --version`

### Issue: "Azure deployment fails"
**Fix**: Ensure you're logged in: `az login`

### Issue: "Web app name already taken"
**Fix**: Use a unique name with numbers: `my-highcpu-app-12345`

### Issue: "Alert not triggering"
**Fix**:
- Wait 5-10 minutes for Azure to aggregate metrics
- Verify alert rule threshold is set to 80
- Check email spam folder

## Clean Up Resources

When done testing, delete resources to avoid charges:

```bash
# Delete entire resource group (removes everything)
az group delete --name my-test-rg --yes --no-wait
```

Or via Azure Portal:
1. Navigate to Resource Groups
2. Select your resource group
3. Click "Delete resource group"
4. Type the name to confirm
5. Click Delete

## Next Steps

- Read [README.md](README.md) for detailed documentation
- Review [PROJECT_STRUCTURE.md](PROJECT_STRUCTURE.md) for architecture details
- Configure auto-scaling based on CPU metrics
- Set up Application Insights for deeper monitoring
- Create custom dashboard in Azure Monitor

## Support

- **Documentation**: See [README.md](README.md)
- **Architecture**: See [PROJECT_STRUCTURE.md](PROJECT_STRUCTURE.md)
- **Azure Docs**: [App Service Documentation](https://docs.microsoft.com/azure/app-service/)

## Estimated Costs

**Azure App Service Standard S1**:
- Cost: ~$0.10/hour or ~$73/month
- **Recommendation**: Delete resources after testing to minimize costs

---

**Ready to test?** Start with local testing, then deploy to Azure!
