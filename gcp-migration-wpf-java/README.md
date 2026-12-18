# WPF + Java 앱 GCP 클라우드 이전 시리즈 샘플

Client WPF/C# (.NET Framework 4.8), Server Java 앱을 Google Cloud로 이전하는 4편 시리즈의 체크리스트와 샘플 코드입니다.

## 영상 구성
- 1편 현행 분석/이전 전략: 인벤토리, 의존성, DB, 통신방식, 라이선스, 비용, 6R, PoC
- 2편 아키텍처 설계: Cloud Run/GKE/Compute Engine, Cloud SQL/AlloyDB, VPC, 인증, 리전/DR
- 3편 이전 실행: 컨테이너화, CI/CD, Terraform, 데이터 마이그레이션, WPF 접속/배포, 컷오버
- 4편 운영/보안/주의사항: 모니터링, 백업, 보안, 비용 최적화, 롤백, 체크리스트

- 1편 한국어: https://youtu.be/KOMgJVeOzwo
- 2편 한국어: https://youtu.be/-D_QQXF83PE
- 3편 한국어: https://youtu.be/bocNYh5oI2Q
- 4편 한국어: https://youtu.be/wcyU-zFUnXI

## 폴더
- checklists/ : 편별 체크리스트 (인벤토리, 설계, 컷오버, 운영)
- java-server/ : Dockerfile, cloudbuild.yaml 예시
- wpf-client/ : HttpClient + Bearer 토큰 접속 예시 (C#)
- terraform/ : Cloud Run + Cloud SQL 기본 구성 예시

## 주의
샘플은 교육용입니다. 실제 이전 시 라이선스, 네트워크, 보안 정책, 데이터 거주지 요구를 먼저 확인하세요. 비밀값은 Secret Manager로 분리하고 코드에 넣지 마세요.
