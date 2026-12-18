using AspNetCoreMiddlewareSample.Middleware;

// ============================================================
// ASP.NET Core 미들웨어 파이프라인 샘플
// 영상: https://youtu.be/h-EaLk5IG24 (한국어)
//       https://youtu.be/V2IHe-cWJOM (日本語)
// ============================================================

var builder = WebApplication.CreateBuilder(args);

// IMiddleware(팩터리 기반) 미들웨어는 DI 등록이 필요하다.
builder.Services.AddTransient<ApiKeyMiddleware>();

var app = builder.Build();

// ------------------------------------------------------------
// 1) 미들웨어 실행 순서
// 파이프라인은 등록한 순서대로 "양파 껍질"처럼 감싸진다.
// 요청은 위에서 아래로, 응답은 아래에서 위로 되돌아온다.
// 예외 처리 -> HTTPS 리다이렉션 -> 정적 파일 -> 라우팅
//   -> 인증 -> 인가 -> 엔드포인트 순서를 지키는 것이 핵심이다.
// (WebApplication은 일부 미들웨어를 자동으로 끼워 넣으므로,
//  직접 등록하지 않아도 동작하는 경우가 있다.)
// ------------------------------------------------------------

if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/error");
}

app.UseHttpsRedirection();

// 규칙 기반 사용자 지정 미들웨어 (요청 로깅/타이밍)
app.UseMiddleware<RequestTimingMiddleware>();

// ------------------------------------------------------------
// 2) 단락(short-circuit) 예제
// next를 호출하지 않으면 파이프라인이 그 자리에서 끝난다.
// 헬스 체크처럼 뒤쪽 미들웨어를 거칠 필요가 없을 때 사용한다.
// ------------------------------------------------------------
app.Use(async (context, next) =>
{
    if (context.Request.Path == "/health")
    {
        await context.Response.WriteAsync("OK");
        return; // 단락: 이후 미들웨어와 엔드포인트는 실행되지 않는다.
    }

    await next(context);
});

// ------------------------------------------------------------
// 3) Map 분기
// 경로 접두사로 파이프라인을 갈라, 분기 안에서만
// 별도 미들웨어를 적용할 수 있다.
// ------------------------------------------------------------
app.Map("/api", api =>
{
    // /api 아래에서만 API 키 검사가 동작한다.
    api.UseMiddleware<ApiKeyMiddleware>();

    api.Run(async context =>
    {
        await context.Response.WriteAsJsonAsync(new
        {
            message = "hello from /api branch"
        });
    });
});

// ------------------------------------------------------------
// 4) 본문 재읽기: EnableBuffering
// 요청 본문 스트림은 기본적으로 한 번만 읽을 수 있다.
// 미들웨어에서 본문을 먼저 읽었다면, 뒤쪽에서 다시 읽을 수 있게
// 버퍼링을 켜고 위치를 처음으로 되돌려야 한다.
// ------------------------------------------------------------
app.Use(async (context, next) =>
{
    if (context.Request.Path == "/echo"
        && HttpMethods.IsPost(context.Request.Method))
    {
        context.Request.EnableBuffering();

        using var reader = new StreamReader(
            context.Request.Body, leaveOpen: true);
        var body = await reader.ReadToEndAsync();

        // 뒤쪽 엔드포인트가 본문을 다시 읽을 수 있게 되감는다.
        context.Request.Body.Position = 0;

        context.Items["RawBody"] = body;
    }

    await next(context);
});

app.MapPost("/echo", async (HttpContext context) =>
{
    using var reader = new StreamReader(context.Request.Body);
    var body = await reader.ReadToEndAsync();
    return Results.Text($"echo: {body}");
});

app.MapGet("/", () => "ASP.NET Core middleware sample. Try /health, /api, POST /echo");

app.MapGet("/error", () => Results.Problem("unexpected error"));

// ------------------------------------------------------------
// 5) 종단 처리
// Run은 next가 없는 종단 미들웨어다(위 /api 분기 참고).
// 메인 파이프라인에서는 어떤 엔드포인트에도 매칭되지 않은
// 요청을 MapFallback으로 받아 404를 반환한다.
// ------------------------------------------------------------
app.MapFallback(async context =>
{
    context.Response.StatusCode = StatusCodes.Status404NotFound;
    await context.Response.WriteAsync("not found");
});

app.Run();
