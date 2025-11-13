# Troubleshooting Guide - High CPU Load Generator

## Common Issues and Solutions

### Local Development Issues

#### Issue 1: Application won't start
**Symptoms**: Error when running `dotnet run`

**Possible Causes & Solutions**:

1. **Missing .NET SDK**
   ```bash
   # Check if .NET is installed
   dotnet --version

   # Should show 9.0.x or higher
   # If not, download from: https://dotnet.microsoft.com/download
   ```

2. **Port already in use**
   ```bash
   # Error: "Failed to bind to address"
   # Solution: Kill the process using the port

   # Windows
   netstat -ano | findstr :5000
   taskkill /PID <process_id> /F

   # Linux/Mac
   lsof -ti:5000 | xargs kill -9
   ```

3. **Build errors**
   ```bash
   # Clean and rebuild
   dotnet clean
   dotnet build
   ```

#### Issue 2: UI not loading correctly
**Symptoms**: Page loads but buttons don't work, styles missing

**Solutions**:
1. Clear browser cache (Ctrl+F5 or Cmd+Shift+R)
2. Check browser console for JavaScript errors (F12)
3. Verify Bootstrap CDN is accessible (check network tab)

#### Issue 3: API calls failing
**Symptoms**: "Failed to start CPU load" error message

**Solutions**:
```bash
# Check if API is responding
curl http://localhost:5000/api/cpuload/status

# Check application logs
# Look for exceptions in the console output
```

### Azure Deployment Issues

#### Issue 4: Deployment fails with authentication error
**Symptoms**: "No subscriptions found" or "Authentication failed"

**Solution**:
```bash
# Login to Azure
az login

# Verify login
az account show

# List subscriptions
az account list --output table

# Set specific subscription if needed
az account set --subscription "Your-Subscription-Name"
```

#### Issue 5: Web app name already taken
**Symptoms**: "The name 'my-app' is already taken"

**Solution**:
- Azure app names must be globally unique
- Try adding numbers or your initials: `my-highcpu-app-abc123`
- Check availability first:
```bash
az webapp list --query "[?name=='my-app-name'].name" --output table
```

#### Issue 6: Deployment succeeds but app shows error
**Symptoms**: 500 error or "Application Error" page after deployment

**Solutions**:

1. **Check application logs**:
   ```bash
   # Enable logging
   az webapp log config --name my-app --resource-group my-rg --application-logging true --level verbose

   # Stream logs
   az webapp log tail --name my-app --resource-group my-rg
   ```

2. **Check for missing dependencies**:
   - Verify .NET 9.0 runtime is configured
   - Check appsettings.json for configuration issues

3. **Restart the app**:
   ```bash
   az webapp restart --name my-app --resource-group my-rg
   ```

### CPU Load Issues

#### Issue 7: CPU not reaching 80%
**Symptoms**: Status shows running, but CPU stays below 80% in Azure Portal

**Possible Causes & Solutions**:

1. **Intensity too low**
   - Solution: Increase intensity slider to 95-100%

2. **S1 plan has more resources than expected**
   - Solution: Verify App Service Plan SKU
   ```bash
   az appservice plan show --name my-plan --resource-group my-rg --query sku
   ```

3. **Metrics not updating**
   - Solution: Wait 5-10 minutes for Azure to aggregate metrics
   - Azure updates CPU metrics every 1-5 minutes

4. **Multiple instances running**
   - Solution: Check scale settings, ensure manual scale is set to 1 instance
   ```bash
   az appservice plan show --name my-plan --resource-group my-rg --query sku.capacity
   ```

#### Issue 8: CPU load causes app to become unresponsive
**Symptoms**: Can't access the UI or API during high CPU load

**Solutions**:

1. **Immediate fix - Stop via Azure Portal**:
   - Azure Portal → App Service → Overview → Restart

2. **Immediate fix - Stop via CLI**:
   ```bash
   az webapp restart --name my-app --resource-group my-rg
   ```

3. **Prevention**:
   - The application is designed to maintain responsiveness
   - If consistently unresponsive, reduce intensity to 80-85%

#### Issue 9: CPU load won't stop
**Symptoms**: Clicked "Stop" button but CPU remains high

**Solutions**:

1. **Call stop API directly**:
   ```bash
   curl -X POST https://your-app.azurewebsites.net/api/cpuload/stop
   ```

2. **Restart the application**:
   ```bash
   az webapp restart --name my-app --resource-group my-rg
   ```

3. **Check for multiple instances**:
   - Each instance runs independently
   - Scale down to 1 instance if auto-scaled

### Alert Issues

#### Issue 10: CPU alert not triggering
**Symptoms**: CPU reaches 90% but no email received

**Solutions**:

1. **Verify alert is enabled**:
   - Azure Portal → App Service → Alerts
   - Check alert rule status is "Enabled"

2. **Check alert condition**:
   ```bash
   # List alerts
   az monitor metrics alert list --resource-group my-rg

   # Check specific alert
   az monitor metrics alert show --name HighCPUAlert --resource-group my-rg
   ```

3. **Verify email address**:
   - Check action group has correct email
   - Check spam/junk folder

4. **Wait for evaluation period**:
   - Alerts evaluate based on aggregated metrics
   - May take 5-15 minutes to trigger

5. **Check alert history**:
   - Azure Portal → Alerts → Alert History
   - Look for fired alerts

#### Issue 11: Too many alert emails
**Symptoms**: Receiving constant email notifications

**Solution**:
1. Increase evaluation frequency to 5 or 10 minutes
2. Add suppression period in action group settings
3. Stop the CPU load: Click "Stop CPU Load" button

### Performance Issues

#### Issue 12: Application slow to respond
**Symptoms**: Buttons take long to respond, page loads slowly

**Solutions**:

1. **During CPU load**: This is expected behavior
   - The application is intentionally stressing the CPU
   - Stop CPU load to restore normal performance

2. **When idle**:
   - Check Azure App Service metrics for unusual activity
   - Restart the application
   - Check for other apps on same App Service Plan

#### Issue 13: Status not updating in UI
**Symptoms**: Status shows stale data, not updating every 2 seconds

**Solutions**:

1. **Check browser console** (F12):
   - Look for JavaScript errors
   - Check network requests to /api/cpuload/status

2. **Verify API is responding**:
   ```bash
   curl https://your-app.azurewebsites.net/api/cpuload/status
   ```

3. **Refresh the page**: Hard refresh (Ctrl+F5)

### Diagnostic Commands

#### Check Application Health
```bash
# Get app details
az webapp show --name my-app --resource-group my-rg

# Check app state
az webapp show --name my-app --resource-group my-rg --query state

# Get app URL
az webapp show --name my-app --resource-group my-rg --query defaultHostName
```

#### Monitor Real-time Metrics
```bash
# Stream application logs
az webapp log tail --name my-app --resource-group my-rg

# Get CPU metrics
az monitor metrics list --resource "/subscriptions/{sub-id}/resourceGroups/my-rg/providers/Microsoft.Web/sites/my-app" --metric "CpuPercentage" --start-time 2025-01-15T10:00:00Z --end-time 2025-01-15T11:00:00Z
```

#### Test API Endpoints
```bash
# Check status
curl -i https://your-app.azurewebsites.net/api/cpuload/status

# Start load
curl -i -X POST https://your-app.azurewebsites.net/api/cpuload/start?intensity=90

# Stop load
curl -i -X POST https://your-app.azurewebsites.net/api/cpuload/stop
```

### Emergency Procedures

#### Emergency Stop - All Methods

**Method 1: UI (Preferred)**
1. Open application URL
2. Click "Stop CPU Load" button

**Method 2: API Call**
```bash
curl -X POST https://your-app.azurewebsites.net/api/cpuload/stop
```

**Method 3: Application Restart**
```bash
# Azure CLI
az webapp restart --name my-app --resource-group my-rg

# Or via Azure Portal
# App Service → Overview → Restart
```

**Method 4: Scale to Zero (Extreme)**
```bash
# Stop the app
az webapp stop --name my-app --resource-group my-rg
```

### Getting More Help

#### Enable Detailed Logging
```bash
# Enable all logs
az webapp log config \
  --name my-app \
  --resource-group my-rg \
  --application-logging filesystem \
  --detailed-error-messages true \
  --failed-request-tracing true \
  --level verbose

# Download logs
az webapp log download --name my-app --resource-group my-rg --log-file logs.zip
```

#### Check Application Insights (if configured)
1. Azure Portal → Application Insights
2. Check "Failures" blade
3. Review "Performance" metrics
4. Examine "Live Metrics"

#### Useful Azure Portal Locations
- **Metrics**: App Service → Monitoring → Metrics
- **Logs**: App Service → Monitoring → App Service logs
- **Alerts**: App Service → Monitoring → Alerts
- **Diagnose**: App Service → Diagnose and solve problems

### Prevention Best Practices

1. **Always stop CPU load after testing**
2. **Monitor costs**: Check Azure Cost Management regularly
3. **Set budget alerts**: Configure spending alerts in Azure
4. **Use tags**: Tag resources for easy identification
5. **Document testing**: Keep log of when CPU tests are run
6. **Clean up**: Delete resources when done testing

### Still Having Issues?

1. **Review documentation**:
   - [README.md](README.md) - Full documentation
   - [QUICKSTART.md](QUICKSTART.md) - Quick setup guide
   - [PROJECT_STRUCTURE.md](PROJECT_STRUCTURE.md) - Architecture details

2. **Check Azure status**: [Azure Status Page](https://status.azure.com)

3. **Review logs**: Application logs contain detailed error information

4. **Test locally first**: Always test locally before deploying to Azure

### Error Code Reference

| Error Code | Meaning | Solution |
|------------|---------|----------|
| 500 | Internal Server Error | Check application logs |
| 503 | Service Unavailable | App is starting or restarting, wait 1-2 minutes |
| 404 | Not Found | Verify URL, app may not be deployed |
| 401/403 | Authentication Error | Check Azure credentials |

---

**Remember**: This is a testing tool. Always stop CPU load after completing your tests!
