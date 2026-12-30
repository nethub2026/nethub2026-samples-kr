# ASP.NET Core 미들웨어 파이프라인 샘플

영상 「ASP.NET Core 미들웨어 파이프라인 심층 분석 | 순서·단락·사용자 지정 구현까지」의 샘플코드입니다.

- 한국어판: https://youtu.be/h-EaLk5IG24
- 日本語版: https://youtu.be/V2IHe-cWJOM

ASP.NET Core의 모든 HTTP 요청은 미들웨어 파이프라인을 통과합니다.
이 샘플은 영상에서 설명한 파이프라인의 동작을 직접 실행해서 확인할 수 있도록,
핵심 패턴을 하나의 작은 앱에 모아 놓은 것입니다.

## 영상에서 다루는 내용

### 1. 미들웨어 개념과 양파 모델

미들웨어는 `RequestDelegate`(다음 단계를 호출하는 델리게이트)를 받아
새로운 `RequestDelegate`를 반환하는 부품입니다.
등록한 순서대로 겹겹이 감싸지기 때문에, 요청은 바깥쪽 미들웨어부터 안쪽으로 들어가고
응답은 안쪽에서 바깥쪽으로 되돌아옵니다. 이게 이른바 "양파 모델"입니다.
그래서 미들웨어 안에서 `await next(context)` 앞부분은 요청 처리,
뒷부분은 응답 처리가 됩니다.

### 2. 체인 조립 원리

`Use`로 등록한 미들웨어들은 앱 시작 시 역순으로 합성되어 하나의 델리게이트가 됩니다.
즉 마지막에 등록한 미들웨어가 가장 안쪽(엔드포인트 바로 앞)에 위치합니다.
등록 순서가 곧 실행 순서이므로, 순서를 바꾸면 동작이 완전히 달라집니다.

### 3. Use / Run / Map 분기 규격

- `Use`: 다음 미들웨어를 호출할 수 있는 일반적인 미들웨어 등록
- `Run`: `next`가 없는 종단(terminal) 미들웨어. 여기서 파이프라인이 끝납니다
- `Map`: 경로 접두사로 파이프라인을 갈라, 그 분기 안에서만 별도 미들웨어를 적용

이 샘플에서는 `Map("/api", ...)` 분기 안에서만 API 키 검사가 동작합니다.

### 4. 자동 추가 미들웨어와 권장 순서

`WebApplication`은 라우팅, 인증/인가 등 일부 미들웨어를 자동으로 끼워 넣습니다.
직접 등록하지 않아도 동작하는 경우가 있는 이유입니다.
권장 실행 순서는 대략 다음과 같습니다.

```
예외 처리 → HTTPS 리다이렉션 → 정적 파일 → 라우팅 → CORS → 인증 → 인가 → 엔드포인트
```

예를 들어 인가 미들웨어를 인증보다 앞에 두면 사용자 정보가 아직 없어서
항상 거부되거나, 정적 파일을 인증 뒤에 두면 로그인 페이지의 CSS까지 막히는 식의 문제가 생깁니다.

### 5. 단락(short-circuit) 제어

`next`를 호출하지 않고 그 자리에서 응답을 끝내는 패턴입니다.
헬스 체크, API 키 검사, 캐시 응답처럼 뒤쪽 미들웨어와 엔드포인트를 거칠 필요가 없을 때 사용합니다.
이 샘플의 `/health`와 API 키 검사가 단락 예제입니다.

### 6. HasStarted / OnStarting

응답 본문이 한 번 전송되기 시작하면(`Response.HasStarted == true`)
상태 코드와 헤더는 더 이상 바꿀 수 없고, 바꾸려고 하면 예외가 발생합니다.
그래서 `await next(context)` 뒤에서 헤더를 붙이는 코드는 위험합니다.
응답이 시작되기 직전에 실행되는 `Response.OnStarting` 콜백에 헤더 설정을 등록하는 것이 정석입니다.
이 샘플의 `RequestTimingMiddleware`가 `X-Elapsed-Ms` 헤더를 이 방식으로 붙입니다.

### 7. 사용자 지정 미들웨어 두 가지 방식

| 방식 | 인스턴스 수명 | DI 주입 | 주의점 |
|---|---|---|---|
| 규칙 기반 (convention-based) | 앱 시작 시 1개, 싱글턴처럼 재사용 | 생성자는 싱글턴 서비스만, 요청 범위 서비스는 `InvokeAsync` 매개변수로 | 요청별 상태를 필드에 저장하면 동시 요청끼리 섞입니다 |
| `IMiddleware` 팩터리 기반 | 요청마다 DI 컨테이너에서 새 인스턴스 | scoped/transient 서비스를 생성자로 주입 가능 | `builder.Services.AddTransient<...>()` 등록 필요 |

이 샘플에서는 요청 로깅/타이밍을 규칙 기반(`Middleware/RequestTimingMiddleware.cs`),
API 키 검사를 `IMiddleware` 기반(`Middleware/ApiKeyMiddleware.cs`)으로 구현했습니다.

### 8. 본문 스트림의 함정

요청 본문 스트림은 기본적으로 한 번만 읽을 수 있습니다.
미들웨어에서 본문을 먼저 읽어 버리면 뒤쪽 엔드포인트에서는 빈 본문이 됩니다.
`Request.EnableBuffering()`을 호출하면 본문이 버퍼링되어 위치를 처음으로 되감을 수 있습니다.
이 샘플의 `POST /echo`가 미들웨어와 엔드포인트 양쪽에서 본문을 읽는 예제입니다.

## 샘플 파일 구성

```
aspnetcore-middleware/
├── Program.cs                                  # 파이프라인 조립 전체
├── AspNetCoreMiddlewareSample.csproj           # net10.0
└── Middleware/
    ├── RequestTimingMiddleware.cs              # 규칙 기반: 로깅/타이밍, OnStarting
    └── ApiKeyMiddleware.cs                     # IMiddleware 기반: API 키 단락 401
```

## 실행

필요한 것: .NET 10 SDK

```bash
cd aspnetcore-middleware
dotnet run
```

기본 주소는 `http://localhost:5000` 입니다. (HTTPS 리다이렉션이 켜져 있어
개발 인증서가 없으면 경고가 나올 수 있습니다. 그 경우 `dotnet dev-certs https --trust`를 먼저 실행하거나,
`--urls http://localhost:5000`으로 HTTP만으로 실행하세요.)

## 엔드포인트 설명

| 요청 | 동작 | 확인할 포인트 |
|---|---|---|
| `GET /` | 안내 문구 반환 | 파이프라인 전체 통과 |
| `GET /health` | `OK` 반환 | 단락: 이후 미들웨어/엔드포인트 미실행 |
| `GET /api` (키 없음) | `401` + JSON 오류 | `Map` 분기 안 API 키 미들웨어의 단락 |
| `GET /api` (`X-Api-Key: dev-secret-key`) | `200` + JSON | 분기 종단 `Run` 실행 |
| `POST /echo` (본문 전송) | `echo: <본문>` 반환 | `EnableBuffering`으로 본문 두 번 읽기 |
| 그 외 경로 | `404 not found` | `MapFallback` 종단 처리 |

모든 응답에는 `X-Elapsed-Ms` 헤더가 붙습니다. `OnStarting`으로 붙인 값이라
단락 응답(`/health`, `401`)에도 포함됩니다.

```bash
curl http://localhost:5000/health
curl http://localhost:5000/api                        # 401 (API 키 없음)
curl -H "X-Api-Key: dev-secret-key" http://localhost:5000/api
curl -X POST -d "hello" http://localhost:5000/echo
curl -i http://localhost:5000/health                  # X-Elapsed-Ms 헤더 확인
```

API 키 기본값은 `dev-secret-key`이며, 설정(`ApiKey`)으로 바꿀 수 있습니다.
실서비스에서는 키를 코드/설정 파일에 평문으로 두지 말고 비밀 관리 서비스를 사용하세요.

---
