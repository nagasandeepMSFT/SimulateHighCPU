# High CPU Load Generator - Project Structure

## Overview
This ASP.NET Core web application generates controllable CPU load for testing Azure App Service monitoring and alerting on Standard S1 plans.

## Project Structure

```
HighCPU/
├── HighCPUApp/                          # Main application directory
│   ├── Controllers/
│   │   └── CpuLoadController.cs         # REST API controller for CPU load control
│   │
│   ├── Services/
│   │   └── CpuLoadService.cs            # Core service managing CPU-intensive workloads
│   │
│   ├── Pages/
│   │   ├── Index.cshtml                 # Main UI with start/stop controls
│   │   ├── Index.cshtml.cs              # Code-behind for Index page
│   │   ├── Error.cshtml                 # Error page
│   │   ├── Privacy.cshtml               # Privacy page
│   │   └── Shared/
│   │       └── _Layout.cshtml           # Master layout with Bootstrap
│   │
│   ├── wwwroot/                         # Static files (CSS, JS, images)
│   │   ├── css/
│   │   ├── js/
│   │   └── lib/
│   │
│   ├── Program.cs                       # Application entry point & configuration
│   ├── HighCPUApp.csproj               # Project file
│   └── appsettings.json                # Application settings
│
├── deploy-to-azure.ps1                 # PowerShell deployment script for Windows
├── deploy-to-azure.sh                  # Bash deployment script for Linux/Mac
├── README.md                           # Complete documentation
├── PROJECT_STRUCTURE.md                # This file
└── .gitignore                          # Git ignore rules

```

## Key Components

### 1. CpuLoadService.cs
**Location**: `HighCPUApp/Services/CpuLoadService.cs`

**Purpose**: Core service that generates and manages CPU-intensive workloads

**Key Features**:
- Multi-threaded CPU load generation (one thread per CPU core)
- Configurable intensity (50-100%)
- Thread-safe start/stop operations
- Real-time status monitoring
- Duration tracking

**Key Methods**:
- `StartHighCpuLoad(int intensityPercentage)` - Starts CPU load with specified intensity
- `StopHighCpuLoad()` - Stops all CPU load threads
- `GetStatus()` - Returns current load status
- `CpuIntensiveWork()` - Private method executing mathematical calculations

**Algorithm**:
```
For 90% intensity:
  - Work for 90ms (CPU-intensive calculations)
  - Sleep for 10ms
  - Repeat until cancelled
```

### 2. CpuLoadController.cs
**Location**: `HighCPUApp/Controllers/CpuLoadController.cs`

**Purpose**: REST API endpoints for programmatic control

**Endpoints**:
- `POST /api/cpuload/start?intensity={50-100}` - Start CPU load
- `POST /api/cpuload/stop` - Stop CPU load
- `GET /api/cpuload/status` - Get current status

**Response Format**:
```json
{
  "isRunning": true,
  "threadCount": 2,
  "processorCount": 2,
  "startTime": "2025-01-15T10:30:00Z",
  "runningDuration": "00:05:30"
}
```

### 3. Index.cshtml
**Location**: `HighCPUApp/Pages/Index.cshtml`

**Purpose**: Interactive web interface with real-time monitoring

**Features**:
- Start/Stop buttons
- Intensity slider (50-100%)
- Real-time status display:
  - Current state (Running/Idle)
  - Running duration
  - Active thread count
  - Processor count
- Status polling every 2 seconds when running
- Bootstrap-based responsive design

**JavaScript Functions**:
- `startCpuLoad()` - Calls API to start load
- `stopCpuLoad()` - Calls API to stop load
- `updateStatus()` - Fetches and displays current status
- `startStatusPolling()` - Begins real-time updates
- `stopStatusPolling()` - Ends real-time updates

### 4. Program.cs
**Location**: `HighCPUApp/Program.cs`

**Purpose**: Application configuration and startup

**Key Configurations**:
- Registers `CpuLoadService` as Singleton (maintains state)
- Configures Razor Pages
- Registers API Controllers
- Sets up middleware pipeline

## Application Flow

### Starting CPU Load
```
User clicks "Start" button
  ↓
JavaScript calls POST /api/cpuload/start?intensity=90
  ↓
CpuLoadController receives request
  ↓
Calls CpuLoadService.StartHighCpuLoad(90)
  ↓
Service creates N threads (N = CPU cores)
  ↓
Each thread runs CPU-intensive calculations
  ↓
90% work time, 10% sleep time per cycle
  ↓
UI begins polling status every 2 seconds
```

### Stopping CPU Load
```
User clicks "Stop" button
  ↓
JavaScript calls POST /api/cpuload/stop
  ↓
CpuLoadController receives request
  ↓
Calls CpuLoadService.StopHighCpuLoad()
  ↓
Service cancels all running threads
  ↓
Threads complete within 5 seconds
  ↓
UI stops polling and updates status
```

## Technology Stack

- **.NET**: 9.0
- **Framework**: ASP.NET Core (Razor Pages + Web API)
- **Frontend**: Bootstrap 5, JavaScript (Fetch API)
- **Icons**: Bootstrap Icons
- **Deployment**: Azure App Service (Windows, Standard S1)

## CPU Load Algorithm Details

The application uses a work/sleep cycle to achieve target CPU percentage:

```csharp
// For 90% intensity
int workMs = 90;
int sleepMs = 10;

while (!cancelled) {
    // CPU-intensive work for 90ms
    for (workMs milliseconds) {
        result = Math.Sqrt(i) * Math.Sin(i) * Math.Cos(i);
    }

    // Sleep for 10ms
    Thread.Sleep(sleepMs);
}
```

This creates sustained CPU load that Azure Monitor can detect and alert on.

## Azure App Service S1 Specifications

When deployed to Azure App Service Standard S1:
- **CPU Cores**: 1 core
- **RAM**: 1.75 GB
- **Expected CPU Usage**: 85-95% with 90% intensity setting
- **Monitoring**: Available via Azure Monitor CPU Percentage metric

## Testing Checklist

- [ ] Build succeeds without errors
- [ ] Application starts locally
- [ ] UI loads correctly
- [ ] Start button activates CPU load
- [ ] Status updates show running state
- [ ] Stop button terminates CPU load
- [ ] API endpoints respond correctly
- [ ] Deployed to Azure successfully
- [ ] CPU metrics visible in Azure Portal
- [ ] Alerts trigger when CPU > 80%

## Deployment Options

1. **Azure CLI** - Use `deploy-to-azure.sh` (Linux/Mac) or `deploy-to-azure.ps1` (Windows)
2. **Visual Studio** - Right-click publish
3. **VS Code** - Azure App Service extension
4. **GitHub Actions** - CI/CD pipeline (manual setup)

## Security Notes

- No authentication required (testing tool)
- Should NOT be exposed to public internet for production use
- Designed for temporary testing in controlled environments
- Always stop CPU load after testing

## Monitoring in Azure

After deployment, monitor via:
1. Azure Portal → App Service → Metrics → CPU Percentage
2. Application Insights (if enabled)
3. Azure Monitor Alerts (configure for CPU > 80%)

## Troubleshooting

| Issue | Solution |
|-------|----------|
| CPU not reaching 80% | Increase intensity to 95-100% |
| App unresponsive | Call /api/cpuload/stop or restart App Service |
| Build errors | Ensure .NET 9.0 SDK installed |
| Deployment fails | Check Azure credentials and permissions |

## Future Enhancements (Optional)

- Memory load generation
- Network traffic simulation
- Disk I/O stress testing
- Scheduled load patterns
- Historical metrics dashboard
- Authentication/authorization

## Support

For issues or questions:
- Check [README.md](README.md) for detailed documentation
- Review Azure App Service logs
- Monitor Application Insights (if configured)
