# Java와 C# SAST·DAST 제대로 쓰기 — 샘플코드와 설정 예제

영상 「Java와 C# SAST·DAST 제대로 쓰기 | 좋은 코드와 Internal·External DAST 구분까지」의
샘플코드와 도구 설정 예제입니다.

- 한국어판: https://youtu.be/BOvCcQPWQvU
- 日本語版: https://youtu.be/hpNOtxVqJWA

보안 도구를 붙였는데 경고만 수백 개 쌓이고 아무도 안 보는 상황, 익숙하시죠?
이 폴더는 그 상황을 피하기 위한 실무 기준을 코드와 설정으로 보여줍니다.

## SAST란 무엇인가

SAST(Static Application Security Testing, 정적 분석)는 코드를 실행하지 않고
소스 코드나 바이트코드에서 취약한 패턴을 찾는 검사입니다.
SQL 인젝션, XSS, 하드코딩된 비밀번호처럼 "코드 모양"으로 드러나는 문제를
개발 초기, 심지어 PR 단계에서 잡을 수 있는 것이 강점입니다.
반대로 실행 환경에서만 드러나는 문제(잘못된 서버 설정, 실제 권한 동작)는 잡지 못합니다.
그래서 DAST와 나눠 맡기는 것입니다.

## Java에서 SAST 붙이기

| 도구 | 특징 | 잘 맞는 상황 |
|---|---|---|
| CodeQL | 데이터 흐름 분석이 강력, GitHub Actions 통합 쉬움 | GitHub 사용, 정밀 분석 |
| SonarQube | 품질+보안 통합 대시보드, 규칙 관리 편함 | 팀 전체 지표 관리 |
| SpotBugs + FindSecBugs | 바이트코드 분석, 빌드에 붙이기 쉬움 | Maven/Gradle 빌드 단계 검사 |
| Semgrep | 규칙을 직접 쓰기 쉬움, 빠름 | 프로젝트 맞춤 규칙, 빠른 피드백 |

설정 예제: [`tools/codeql-java.yml`](./tools/codeql-java.yml),
[`tools/sonar-project.properties`](./tools/sonar-project.properties)

## C#에서 SAST 붙이기

- **Roslyn 애널라이저**: 빌드 경고/오류로 바로 피드백. `Microsoft.CodeAnalysis.NetAnalyzers`의
  보안 규칙(CA3xxx 계열 등)을 켜고, `.editorconfig`로 규칙별 심각도를 조절합니다
- **CodeQL (C#)**: 데이터 흐름 기반 정밀 분석. GitHub Actions 예제:
  [`tools/codeql-csharp.yml`](./tools/codeql-csharp.yml)
- **SonarQube**: C#도 동일하게 대시보드 관리 가능

설정 예제: [`tools/editorconfig-security`](./tools/editorconfig-security) (`.editorconfig`로 복사해 사용)

## CI 통합과 오탐 관리

도구를 붙이는 것보다 중요한 것은 운용 규칙입니다.

1. **막을 규칙과 경고할 규칙을 나누기**: SQL 인젝션, 하드코딩 비밀처럼 확실한 것만
   PR 머지를 막고, 나머지는 경고로 둡니다. 처음부터 전부 막으면 팀이 도구를 꺼 버립니다
2. **베이스라인으로 기존 경고 동결**: 도입 시점의 기존 경고는 베이스라인으로 고정하고,
   새로 들어오는 코드의 경고만 막습니다. 부채를 한 번에 갚으려 하지 마세요
3. **오탐은 코드에 표시**: 억제(suppress)할 때는 이유를 주석으로 남기고,
   억제 목록을 주기적으로 리뷰합니다
4. **결과를 개발자 동선 안에 두기**: PR 코멘트, IDE 경고처럼 코드 옆에서 보이게 해야
   실제로 고쳐집니다. 별도 대시보드만 있으면 아무도 안 봅니다

## 좋은 코드 vs 나쁜 코드

이 폴더의 핵심 예제입니다. 같은 기능을 나쁜 코드와 좋은 코드로 나란히 보여줍니다.

| 주제 | 나쁜 코드의 문제 | 좋은 코드의 핵심 |
|---|---|---|
| SQL | 문자열 연결로 쿼리 조립 → SQL 인젝션 | 파라미터 바인딩 (`PreparedStatement`, `SqlParameter`) |
| XSS | 사용자 입력을 그대로 HTML에 출력 | 출력 인코딩 (컨텍스트에 맞는 인코더) |
| IDOR | ID만으로 조회, 소유자 확인 없음 | 조회 시 소유권/권한 조건을 함께 검사 |
| 비밀 관리 | 비밀번호/API 키 하드코딩 | 환경 변수/비밀 관리 서비스, 코드에는 참조만 |

- Java: [`java/BadExamples.java`](./java/BadExamples.java) / [`java/GoodExamples.java`](./java/GoodExamples.java)
- C#: [`csharp/BadExamples.cs`](./csharp/BadExamples.cs) / [`csharp/GoodExamples.cs`](./csharp/GoodExamples.cs)

> 나쁜 코드 예제는 교육용입니다. 실제 프로젝트에 복사하지 마세요.

좋은 코드의 원칙은 결국 세 가지입니다.

1. **입력은 신뢰하지 않는다**: 검증하고, 쿼리/HTML 같은 "명령"과 섞지 않는다 (파라미터화, 인코딩)
2. **권한은 서버에서 매번 확인한다**: 화면에서 버튼을 숨기는 것은 보안이 아니다
3. **비밀은 코드 밖에 둔다**: 저장소에 들어간 비밀은 유출된 것으로 취급한다

## DAST란 무엇인가

DAST(Dynamic Application Security Testing, 동적 분석)는 실행 중인 애플리케이션에
실제 HTTP 요청을 보내며 취약점을 찾는 검사입니다.
대표 도구는 OWASP ZAP입니다. 코드가 아니라 "밖에서 본 동작"을 검사하므로
서버 설정 오류, 인증/인가 동작, 정보 유출 같은 문제를 잡습니다.
대신 코드 내부의 모든 경로를 다 밟지는 못합니다.

DAST는 어디서, 누구의 관점으로 검사하느냐에 따라 둘로 나눠야 합니다.

## External DAST — 밖에서 보는 우리 모습

인터넷에 노출된 표면을, 인증 없이 또는 일반 사용자 관점에서 검사합니다.
공격자가 처음 마주치는 모습 그대로입니다.

검사할 것:

- 노출된 관리 화면, 디버그 엔드포인트, 기본 페이지
- 디렉터리 리스팅, 백업 파일(`.bak`, `.old`), 설정 파일 직접 접근
- 오류 페이지의 스택 트레이스/버전 정보 유출
- TLS 설정, 보안 헤더(HSTS, X-Content-Type-Options 등)
- 로그인 폼의 무차별 대입 방어, 계정 열거 가능 여부

운용: 운영과 같은 구성의 스테이징을 대상으로, 배포 파이프라인에서 자동 실행.
운영 환경을 직접 스캔하면 부하와 데이터 오염 위험이 있으니 피하세요.

## Internal DAST — 로그인한 뒤의 세계

인증된 사용자로 로그인한 상태, 그리고 내부망에서만 닿는 기능을 검사합니다.
실제 침해의 대부분은 로그인 이후의 권한 문제에서 터집니다.

검사할 것:

- **IDOR**: 내 ID를 다른 사용자 ID로 바꿔도 데이터가 보이는가
- **권한 상승**: 일반 사용자가 관리자 API를 직접 호출할 수 있는가
- **역할별 접근 제어**: 역할 A의 토큰으로 역할 B 전용 기능이 되는가
- 내부 API, 배치/관리 기능처럼 외부에 안 보이는 엔드포인트
- 파일 업로드, 대량 조회 같은 악용 가능한 기능의 제한

운용: 역할별 테스트 계정(일반/관리자 등)을 준비하고, 인증 세션을 유지한 채 스캔합니다.
계정마다 스캔을 나눠 돌리고 결과를 비교하면 권한 문제를 찾기 쉽습니다.

## 인증 스캔과 안전 수칙

- **인증 스캔**: ZAP의 컨텍스트에 로그인 방식(폼/토큰)과 테스트 계정을 등록해
  세션이 끊기면 자동 재로그인하게 설정합니다. 예제: [`tools/zap-automation.yaml`](./tools/zap-automation.yaml)
- **운영 환경 스캔 금지**: 스캔은 실제 요청을 대량으로 보냅니다.
  데이터 생성/삭제, 메일 발송, 결제 같은 부작용이 생길 수 있습니다.
  운영과 같은 구성의 테스트 환경을 따로 두세요
- **스캔 범위 제한**: 로그아웃 URL, 삭제 기능처럼 스캔 중 밟으면 안 되는 경로는 제외합니다
- **테스트 데이터 격리**: 스캔용 계정과 데이터는 실사용자와 분리하고, 끝나면 정리합니다
- **허가 확인**: 자기 소유/관리 권한이 있는 시스템만 스캔하세요

## SAST+DAST 조합 운용

| | SAST | DAST |
|---|---|---|
| 시점 | 코드 작성/PR 단계 | 배포 전 스테이징 |
| 잘 잡는 것 | 인젝션 패턴, 하드코딩 비밀, 위험한 API 사용 | 설정 오류, 인증/인가 동작, 정보 유출 |
| 못 잡는 것 | 실제 실행 환경의 동작 | 코드 내부 모든 경로, 소스에만 있는 문제 |
| 피드백 속도 | 빠름 (IDE/PR) | 느림 (스캔 시간) |

운용 순서 예:

1. IDE/빌드에서 SAST 애널라이저로 즉시 피드백
2. PR에서 CodeQL/SonarQube 게이트 (신규 경고만 차단)
3. 스테이징 배포 후 External DAST 자동 스캔
4. 역할별 계정으로 Internal DAST 스캔 (주 1회 등 정기 + 큰 변경 시)
5. 결과를 심각도순으로 정렬해 백로그에 넣고, 오탐/수용 위험은 이유와 함께 기록

핵심은 도구 개수가 아니라, **결과를 실제로 고치는 흐름**을 만드는 것입니다.

## 이 폴더의 파일

```
sast-dast-java-csharp/
├── java/
│   ├── BadExamples.java        # 나쁜 코드: SQL 연결, XSS, IDOR, 하드코딩 비밀
│   └── GoodExamples.java       # 좋은 코드: 파라미터화, 인코딩, 소유권 검사
├── csharp/
│   ├── BadExamples.cs
│   └── GoodExamples.cs
└── tools/
    ├── codeql-java.yml         # GitHub Actions CodeQL (Java)
    ├── codeql-csharp.yml       # GitHub Actions CodeQL (C#)
    ├── sonar-project.properties
    ├── editorconfig-security   # Roslyn 보안 규칙 심각도 설정
    └── zap-automation.yaml     # OWASP ZAP 자동화 (External/Internal 분리)
```

---
