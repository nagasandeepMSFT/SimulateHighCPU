using Microsoft.AspNetCore.Mvc;
using HighCPUApp.Services;

namespace HighCPUApp.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class CpuLoadController : ControllerBase
    {
        private readonly CpuLoadService _cpuLoadService;

        public CpuLoadController(CpuLoadService cpuLoadService)
        {
            _cpuLoadService = cpuLoadService;
        }

        [HttpPost("start")]
        public IActionResult Start([FromQuery] int intensity = 90)
        {
            try
            {
                if (intensity < 1 || intensity > 100)
                {
                    return BadRequest(new { error = "Intensity must be between 1 and 100" });
                }

                _cpuLoadService.StartHighCpuLoad(intensity);
                return Ok(new
                {
                    message = $"High CPU load started with {intensity}% intensity",
                    status = _cpuLoadService.GetStatus()
                });
            }
            catch (InvalidOperationException ex)
            {
                return BadRequest(new { error = ex.Message });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [HttpPost("stop")]
        public IActionResult Stop()
        {
            try
            {
                _cpuLoadService.StopHighCpuLoad();
                return Ok(new
                {
                    message = "High CPU load stopped",
                    status = _cpuLoadService.GetStatus()
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [HttpGet("status")]
        public IActionResult GetStatus()
        {
            try
            {
                var status = _cpuLoadService.GetStatus();
                return Ok(status);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }
    }
}
