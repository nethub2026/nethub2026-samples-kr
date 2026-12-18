using System.Diagnostics;

namespace AspNetCoreMiddlewareSample.Middleware;

// ============================================================
// 규칙 기반(convention-based) 사용자 지정 미들웨어
// - 생성자에서 RequestDelegate를 받고, InvokeAsync(HttpContext)를 구현한다.
// - 이 미들웨어 인스턴스는 앱 시작 시 한 번만 만들어져 싱글턴처럼 재사용된다.
//   따라서 요청별 상태(예: Stopwatch)를 필드에 저장하면 안 된다.
//   요청 범위 서비스는 InvokeAsync의 매개변수로 주입받는다.
// ============================================================
public class RequestTimingMiddleware
{
    private readonly RequestDelegate _next;
    private readonly ILogger<RequestTimingMiddleware> _logger;

    public RequestTimingMiddleware(
        RequestDelegate next,
        ILogger<RequestTimingMiddleware> logger)
    {
        _next = next;
        _logger = logger;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        var stopwatch = Stopwatch.StartNew();

        // 응답이 시작되기 전에 헤더를 붙이려면 OnStarting을 사용한다.
        // next를 호출한 뒤에는 응답이 이미 시작됐을 수 있어(HasStarted)
        // 헤더를 수정하면 예외가 발생한다.
        context.Response.OnStarting(() =>
        {
            context.Response.Headers["X-Elapsed-Ms"] =
                stopwatch.ElapsedMilliseconds.ToString();
            return Task.CompletedTask;
        });

        await _next(context);

        stopwatch.Stop();
        _logger.LogInformation(
            "{Method} {Path} -> {StatusCode} ({Elapsed} ms)",
            context.Request.Method,
            context.Request.Path,
            context.Response.StatusCode,
            stopwatch.ElapsedMilliseconds);
    }
}
