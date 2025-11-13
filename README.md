# High CPU Load Generator for Azure App Service

A C# ASP.NET Core web application designed to generate controllable high CPU load for testing Azure App Service monitoring, alerting, and auto-scaling capabilities on Standard S1 plan.

## Features

- **Interactive Web UI** - Simple, modern interface with start/stop buttons
- **Adjustable CPU Intensity** - Control CPU load from 50% to 100%
- **Multi-threaded Load Generation** - Utilizes all available CPU cores
- **Real-time Status Monitoring** - Live updates of CPU load status
- **Safe Controls** - Start and stop CPU stress testing with a single click
- **REST API** - Control CPU load programmatically via HTTP endpoints

## Architecture

The application consists of:

1. **CpuLoadService** ([Services/CpuLoadService.cs](HighCPUApp/Services/CpuLoadService.cs)) - Core service that manages CPU-intensive workloads across all processor cores
2. **CpuLoadController** ([Controllers/CpuLoadController.cs](HighCPUApp/Controllers/CpuLoadController.cs)) - REST API endpoints for controlling CPU load
3. **Web UI** ([Pages/Index.cshtml](HighCPUApp/Pages/Index.cshtml)) - Interactive interface with real-time status updates

## How It Works

The application generates CPU load by:
- Creating one thread per CPU core
- Running mathematical calculations (sqrt, sin, cos operations)
- Adjusting work/sleep cycles to achieve target CPU percentage
- For 90% intensity: works for 90ms, sleeps for 10ms per 100ms cycle

## Local Testing

### Prerequisites
- .NET 9.0 SDK or later

### Run Locally

```bash
cd HighCPUApp
dotnet run
```

The application will start at:
- HTTPS: https://localhost:5001
- HTTP: http://localhost:5000

## Deployment to Azure App Service

### Option 1: Azure CLI Deployment

```bash
# Login to Azure
az login

# Create a resource group (if needed)
az group create --name myResourceGroup --location eastus

# Create an App Service Plan (Standard S1)
az appservice plan create --name myAppServicePlan --resource-group myResourceGroup --sku S1

# Create the Web App
az webapp create --name myHighCPUApp --resource-group myResourceGroup --plan myAppServicePlan

# Deploy the application
cd HighCPUApp
dotnet publish -c Release -o ./publish
cd publish
zip -r ../app.zip .
az webapp deployment source config-zip --resource-group myResourceGroup --name myHighCPUApp --src ../app.zip
```

### Option 2: Visual Studio Deployment

1. Right-click on the project in Solution Explorer
2. Select "Publish"
3. Choose "Azure" as the target
4. Select "Azure App Service (Windows)" or "Azure App Service (Linux)"
5. Choose your subscription and create/select an App Service with S1 plan
6. Click "Publish"

### Option 3: GitHub Actions (CI/CD)

The application can be deployed via GitHub Actions. You'll need to:
1. Set up a GitHub repository
2. Configure Azure credentials as GitHub secrets
3. Use the Azure Web App deployment action

## API Endpoints

### Start CPU Load
```http
POST /api/cpuload/start?intensity=90
```
Starts high CPU load with specified intensity (50-100)

**Response:**
```json
{
  "message": "High CPU load started with 90% intensity",
  "status": {
    "isRunning": true,
    "threadCount": 2,
    "processorCount": 2,
    "startTime": "2025-01-15T10:30:00Z"
  }
}
```

### Stop CPU Load
```http
POST /api/cpuload/stop
```
Stops the CPU load generation

**Response:**
```json
{
  "message": "High CPU load stopped",
  "status": {
    "isRunning": false,
    "threadCount": 0,
    "processorCount": 2
  }
}
```

### Get Status
```http
GET /api/cpuload/status
```
Returns current CPU load status

**Response:**
```json
{
  "isRunning": true,
  "threadCount": 2,
  "processorCount": 2,
  "startTime": "2025-01-15T10:30:00Z",
  "runningDuration": "00:05:30",
  "currentCpuUsage": 89.5
}
```

## Testing Azure Monitoring

Once deployed to App Service Standard S1:

1. **Set up CPU Alerts** in Azure Portal:
   - Go to your App Service > Alerts
   - Create a new alert rule
   - Metric: CPU Percentage
   - Threshold: Greater than 80%
   - Action: Email notification or webhook

2. **Test the Alert**:
   - Open your deployed application
   - Click "Start High CPU Load"
   - Monitor the CPU metrics in Azure Portal
   - Wait for the alert to trigger (typically 5-10 minutes)

3. **Test Auto-scaling** (if configured):
   - Configure scale-out rules based on CPU percentage
   - Start CPU load and observe auto-scaling behavior

## Azure App Service S1 Plan Specifications

- **Cores**: 1 core
- **RAM**: 1.75 GB
- **Expected Behavior**: With 90% intensity setting, CPU should reach 85-95% utilization

## Safety Notes

- The application is designed for testing purposes only
- CPU load can be stopped at any time via the UI or API
- All threads are properly managed and cleaned up on stop
- The service is registered as a singleton to maintain state across requests

## Monitoring in Azure

To monitor the CPU usage in Azure Portal:
1. Navigate to your App Service
2. Go to "Metrics" in the left sidebar
3. Select metric: "CPU Percentage"
4. Observe real-time CPU usage

## Troubleshooting

**Issue**: CPU not reaching 80%
- **Solution**: Increase intensity slider to 95-100% or ensure S1 plan is being used

**Issue**: Application stops responding
- **Solution**: Restart the App Service or call the `/api/cpuload/stop` endpoint

**Issue**: Build errors
- **Solution**: Ensure .NET 9.0 SDK is installed

## License

This application is provided as-is for testing purposes.
