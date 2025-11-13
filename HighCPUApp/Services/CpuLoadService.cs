using System.Diagnostics;

namespace HighCPUApp.Services
{
    public class CpuLoadService
    {
        private CancellationTokenSource? _cancellationTokenSource;
        private readonly List<Task> _tasks = new List<Task>();
        private bool _isRunning = false;
        private readonly object _lock = new object();
        private DateTime? _startTime;
        private int _threadCount;

        public bool IsRunning
        {
            get
            {
                lock (_lock)
                {
                    return _isRunning;
                }
            }
        }

        public TimeSpan? RunningDuration
        {
            get
            {
                lock (_lock)
                {
                    if (_startTime.HasValue && _isRunning)
                    {
                        return DateTime.UtcNow - _startTime.Value;
                    }
                    return null;
                }
            }
        }

        public int ThreadCount => _threadCount;

        public void StartHighCpuLoad(int intensityPercentage = 90)
        {
            lock (_lock)
            {
                if (_isRunning)
                {
                    throw new InvalidOperationException("CPU load is already running");
                }

                _cancellationTokenSource = new CancellationTokenSource();
                _tasks.Clear();
                _isRunning = true;
                _startTime = DateTime.UtcNow;

                // Get the number of logical processors
                int processorCount = Environment.ProcessorCount;
                _threadCount = processorCount;

                // Create CPU-intensive tasks for each processor
                for (int i = 0; i < processorCount; i++)
                {
                    var task = Task.Run(() => CpuIntensiveWork(_cancellationTokenSource.Token, intensityPercentage),
                        _cancellationTokenSource.Token);
                    _tasks.Add(task);
                }
            }
        }

        public void StopHighCpuLoad()
        {
            lock (_lock)
            {
                if (!_isRunning)
                {
                    return;
                }

                _cancellationTokenSource?.Cancel();

                try
                {
                    Task.WaitAll(_tasks.ToArray(), TimeSpan.FromSeconds(5));
                }
                catch (Exception)
                {
                    // Ignore task cancellation exceptions
                }

                _tasks.Clear();
                _cancellationTokenSource?.Dispose();
                _cancellationTokenSource = null;
                _isRunning = false;
                _startTime = null;
                _threadCount = 0;
            }
        }

        private void CpuIntensiveWork(CancellationToken cancellationToken, int intensityPercentage)
        {
            // Calculate work/sleep ratio based on intensity percentage
            // For 80% intensity: work 80ms, sleep 20ms per 100ms cycle
            int workMs = intensityPercentage;
            int sleepMs = 100 - intensityPercentage;

            while (!cancellationToken.IsCancellationRequested)
            {
                var stopwatch = Stopwatch.StartNew();

                // Do CPU-intensive work for the specified duration
                while (stopwatch.ElapsedMilliseconds < workMs && !cancellationToken.IsCancellationRequested)
                {
                    // Perform actual CPU-intensive calculations
                    // Using mathematical operations that can't be optimized away
                    double result = 0;
                    for (int i = 0; i < 10000; i++)
                    {
                        result += Math.Sqrt(i) * Math.Sin(i) * Math.Cos(i);
                    }

                    // Prevent compiler from optimizing away the calculation
                    if (result == double.MaxValue)
                    {
                        Console.WriteLine(result);
                    }
                }

                // Sleep to achieve the desired CPU percentage
                if (sleepMs > 0 && !cancellationToken.IsCancellationRequested)
                {
                    Thread.Sleep(sleepMs);
                }
            }
        }

        public CpuLoadStatus GetStatus()
        {
            lock (_lock)
            {
                return new CpuLoadStatus
                {
                    IsRunning = _isRunning,
                    ThreadCount = _threadCount,
                    ProcessorCount = Environment.ProcessorCount,
                    StartTime = _startTime,
                    RunningDuration = RunningDuration,
                    CurrentCpuUsage = GetCurrentCpuUsage()
                };
            }
        }

        private double GetCurrentCpuUsage()
        {
            try
            {
                var currentProcess = Process.GetCurrentProcess();
                var startTime = DateTime.UtcNow;
                var startCpuUsage = currentProcess.TotalProcessorTime;

                Thread.Sleep(500);

                var endTime = DateTime.UtcNow;
                var endCpuUsage = currentProcess.TotalProcessorTime;

                var cpuUsedMs = (endCpuUsage - startCpuUsage).TotalMilliseconds;
                var totalMsPassed = (endTime - startTime).TotalMilliseconds;
                var cpuUsageTotal = cpuUsedMs / (Environment.ProcessorCount * totalMsPassed);

                return cpuUsageTotal * 100;
            }
            catch
            {
                return 0;
            }
        }
    }

    public class CpuLoadStatus
    {
        public bool IsRunning { get; set; }
        public int ThreadCount { get; set; }
        public int ProcessorCount { get; set; }
        public DateTime? StartTime { get; set; }
        public TimeSpan? RunningDuration { get; set; }
        public double CurrentCpuUsage { get; set; }
    }
}
