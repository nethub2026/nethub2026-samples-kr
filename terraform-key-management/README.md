# Terraform 키 관리 시리즈 샘플 코드

YouTube 시리즈 「Terraform 키 관리」 1~4편에서 사용한 예제 코드입니다.
Terraform으로 인프라를 만들 때 API 키, DB 비밀번호, 서비스 계정 키 같은 시크릿을
코드와 state, CI 파이프라인에서 어떻게 안전하게 다루는지 편별로 정리했습니다.

실제 키·비밀번호·프로젝트 ID는 들어 있지 않습니다.
`my-project-id`, `my-tfstate-bucket`, `123456789012` 같은 플레이스홀더를 본인 환경 값으로 바꿔서 사용하세요.

## 영상

- [1편 | 왜 state가 제일 위험한가](https://youtu.be/110_QyMX9Jw)
  - `sensitive = true`로 가려도 state 파일에는 값이 평문으로 남는 이유
  - plan 파일, tfvars, Git 히스토리에 시크릿이 남는 경로
  - 원격 백엔드의 암호화·잠금·권한·버전관리
- [2편 | GCP 인증, JSON 키 없이 하기](https://youtu.be/uL5y5P4m0gc)
  - 서비스 계정 JSON 키를 만들지 않는 인증 방식
  - 로컬 ADC, 서비스 계정 impersonation
  - GitHub Actions OIDC + Workload Identity Federation
  - Secret Manager와 Cloud KMS의 역할 차이
- [3편 | GitHub plan/apply 권한 나누기](https://youtu.be/oHfZ0oMssjs)
  - GitHub Actions Secrets 장기 키와 OIDC 단기 토큰 비교
  - PR에서는 plan, main 머지와 승인 후에만 apply
  - Environments 승인, 브랜치 보호, CODEOWNERS
  - GCS·S3·Azure Blob state 백엔드 비교
- [4편 | AWS·Azure 비교와 실전 운영](https://youtu.be/o3c9SKFFWXY)
  - AWS IAM Role/OIDC, Secrets Manager, KMS
  - Azure Managed Identity, Key Vault, 페더레이션 자격증명
  - 키 로테이션·만료·감사 로그와 유출 시 대응 순서
  - Vault, SOPS 같은 외부 시크릿 관리 도구

## 구성

- `ep1-state/` — sensitive 변수와 원격 백엔드(GCS) 예제, `.gitignore`
- `ep2-gcp/` — Workload Identity Federation + google provider (JSON 키 없음)
- `ep3-github-ops/` — PR plan / main apply 분리 GitHub Actions 워크플로, CODEOWNERS, 백엔드 비교 예제
- `ep4-aws-azure/` — AWS OIDC role, Azure Managed Identity / Key Vault 예제

## 원칙

1. 키를 코드·tfvars·Git에 넣지 않는다.
2. state는 시크릿 저장소처럼 취급한다 (암호화·잠금·권한·버전관리).
3. 장기 키 대신 OIDC 단기 토큰과 impersonation을 쓴다.
4. plan 권한과 apply 권한을 분리한다.
5. plan 파일도 민감정보를 포함할 수 있으므로 아티팩트로 올리지 않는다.
