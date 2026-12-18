# GitHub Actions 보안 총정리

YouTube 채널 개발노동자(@nethub2026) 영상 샘플코드입니다.
한국어판·일본어판 영상 링크는 업로드 후 추가됩니다.

GitHub Actions 최신 동향과 함께 Secret 키 관리를 보안 관점에서 정리합니다.
핵심 질문은 세 가지입니다. Secret은 안 좋은가? 왜 안 좋은가?
GitHub App을 사용하는 게 좋은가, 쓴다면 어떻게 사용해야 하는가?

## 영상에서 다루는 내용

- **Actions 기본기와 동향**: 워크플로( 이벤트 + 잡 + 스텝), 재사용 워크플로로
  공통 파이프라인 표준화, 매트릭스 병렬 테스트, 캐시 활용과 캐시 오염 주의
- **권한 최소화가 출발점**: `permissions: contents: read`로 읽기 전용부터 시작하고
  필요한 잡에만 쓰기 권한 추가. `concurrency`, `timeout-minutes` 기본기
- **Secret의 종류**: 레포 Secret, 환경 Secret(승인 규칙 연동), 조직 Secret(범위 지정),
  그리고 민감하지 않은 값은 `vars`로 분리
- **Secret이 위험한 진짜 이유**: 장기 자격증명이라 유출 시 폐기 전까지 유효,
  복사본이 많아 회전(rotation)이 어려움, 권한 과다 시 피해 확대, 사용 주체 추적 어려움
- **로그 마스킹의 한계**: 정확한 문자열 일치만 가려지며 인코딩·분할·압축으로 우회 가능.
  Secret은 필요한 스텝에만 `env`로 전달
- **fork PR과 `pull_request_target` 함정**: 베이스 레포 권한으로 실행되는 이벤트에서
  PR 코드를 체크아웃해 실행하면 Secret 탈취 가능(pwn request). 코드 실행은 `pull_request`에서
- **서드파티 액션 공급망 리스크**: 태그는 이동 가능하므로 전체 커밋 SHA로 고정 +
  버전 주석, Dependabot으로 SHA 업데이트 자동화
- **OIDC**: `id-token: write`로 JWT를 발급받아 클라우드 단기 자격증명으로 교환.
  장기 클라우드 키를 Secret에 저장할 필요가 없어짐. 클라우드 쪽 신뢰 조건(sub)을
  레포·브랜치·환경으로 반드시 좁힐 것
- **GitHub App**: 사람 아닌 앱 신원, 설치 토큰 1시간 만료(잡 종료 시 폐기 가능),
  토큰 단위로 레포 범위·권한 축소 가능, 다른 레포 접근과 워크플로 재트리거 가능.
  단, 앱 개인 키 자체는 장기 자격증명이므로 조직 Secret으로 한곳에서 관리하고 주기적 교체 필요
- **GitHub App 사용법**: Settings > Developer settings > GitHub Apps에서 생성 →
  필요한 권한만 부여(예: Contents, Pull requests) → 대상 레포에만 설치 →
  개인 키 발급 후 Secret 보관 → `actions/create-github-app-token`으로 토큰 발급
- **토큰 비교와 우선순위**: GITHUB_TOKEN(같은 레포, 잡 종료 시 만료) 먼저,
  클라우드는 OIDC, 레포 간 자동화는 GitHub App, PAT(개인 소유·장기)는 최후 수단.
  PAT를 꼭 써야 하면 fine-grained로 범위 축소 + 짧은 만료일
- **환경 보호 규칙**: `environment: production` + 필수 승인자 + 배포 브랜치 제한으로
  배포 잠그기, 빌드 잡과 배포 잡 분리
- **마이그레이션 순서**: ① permissions 읽기 전용 ② 클라우드 키 OIDC 교체
  ③ PAT 자동화 GitHub App 교체 ④ 액션 SHA 고정·환경 승인·Secret 회전 주기화

결론: Secret을 전부 없애는 게 목표가 아니라, 오래 살고 넓은 자격증명을
짧고 좁은 토큰으로 바꾸는 것이 목표입니다.

## 샘플 파일

| 파일 | 내용 |
|---|---|
| `workflows/01-ci-minimal-permissions.yml` | 읽기 전용 권한, 동시성, 타임아웃, SHA 고정 체크아웃 |
| `workflows/02-oidc-aws-deploy.yml` | OIDC AWS 배포 + production 환경 승인 |
| `workflows/03-github-app-token.yml` | create-github-app-token으로 범위 축소 토큰 발급, 다른 레포 체크아웃 |
| `workflows/04-bad-examples.yml` | 나쁜 예 모음 (설명용, 실행 금지): pull_request_target + fork 코드, write-all, 태그 참조, Secret 출력 |
| `workflows/05-reusable-workflow.yml` | 재사용 워크플로 호출 예 |
| `dependabot.yml` | github-actions 액션 업데이트 PR 자동 생성 설정 |

## 참고 자료

- GitHub Docs, OIDC in cloud providers:
  https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-cloud-providers
- GitHub Docs, Generating an installation access token for a GitHub App:
  https://docs.github.com/en/enterprise-cloud@latest/apps/creating-github-apps/authenticating-with-a-github-app/generating-an-installation-access-token-for-a-github-app

---
