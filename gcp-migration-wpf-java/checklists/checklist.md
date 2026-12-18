# GCP 이전 체크리스트
## 1편 분석
- [ ] WPF/Java/DB/배치/파일 인벤토리, 의존성 맵
- [ ] 통신방식(WCF/REST/SOAP/소켓), 인증 방식 확인
- [ ] DB 종류·버전·문자셋·라이선스, 파일 저장 위치
- [ ] 비기능: RTO/RPO, 동시 사용자, 피크 부하
- [ ] 비용 산정(상시/오토스케일, egress), 6R 판단, PoC 범위
## 2편 설계
- [ ] Cloud Run/GKE/CE 선택 근거, Cloud SQL/AlloyDB
- [ ] VPC, 프라이빗 IP, LB, Cloud Armor, 리전/DR
- [ ] IAM 최소권한, Secret Manager, OIDC 인증 설계
## 3편 실행
- [ ] Dockerfile 멀티스테이지, Artifact Registry, CI/CD
- [ ] Terraform IaC, 데이터 마이그레이션 CDC 검증
- [ ] WPF 접속 URL 외부화, MSIX/자동업데이트, 병행운영·컷오버·롤백 기준
## 4편 운영
- [ ] Monitoring/Logging/Trace, SLO·알림
- [ ] 백업/PITR 복원 훈련, 보안 스캔, 비용 예산 알림
