namespace AspNetCoreMiddlewareSample.Middleware;

// ============================================================
// 팩터리 기반(factory-based) 미들웨어: IMiddleware 구현
// - 요청마다 DI 컨테이너에서 새 인스턴스가 만들어진다(scoped 수명).
// - scoped/transient 서비스를 생성자로 안전하게 주입받을 수 있다.
// - 사용하려면 builder.Services.AddTransient<ApiKeyMiddleware>() 등록이 필요하다.
// - 이 예제는 API 키가 없으면 단락(short-circuit)으로 401을 반환한다.
// ============================================================
public class ApiKeyMiddleware : IMiddleware
{
    private readonly IConfiguration _configuration;

    public ApiKeyMiddleware(IConfiguration configuration)
    {
        _configuration = configuration;
    }

    public async Task InvokeAsync(HttpContext context, RequestDelegate next)
    {
        var expected = _configuration["ApiKey"] ?? "dev-secret-key";

        if (!context.Request.Headers.TryGetValue("X-Api-Key", out var provided)
            || provided != expected)
        {
            // 단락: next를 호출하지 않고 여기서 응답을 끝낸다.
            context.Response.StatusCode = StatusCodes.Status401Unauthorized;
            await context.Response.WriteAsJsonAsync(new
            {
                error = "missing or invalid X-Api-Key header"
            });
            return;
        }

        await next(context);
    }
}
