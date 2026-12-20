# Even Realities G2 앱 개발 시리즈 1편 — 뭘 만들 수 있나

Even Realities G2 스마트글래스로 어떤 앱을 만들 수 있고, 만들어서 어디에 쓰는지 정리한 시리즈 1편 샘플입니다.

## 영상
- 한국어판: https://youtu.be/GFnuTcJJIRQ
- 시리즈: 1편 개요 → 2편 Even Hub SDK 실습 → 3편 RSS 뉴스 앱 → 4편 AI 연동

## 핵심 구조
- 앱은 안경이 아니라 스마트폰 WebView에서 실행되고, Even Hub SDK가 브릿지 역할을 합니다.
- 안경 화면은 텍스트/리스트/이미지 컨테이너를 576x288 녹색 단색 캔버스에 절대좌표로 배치합니다.
- 개발 흐름: 시뮬레이터 → QR 코드로 실기 미리보기 → .ehpk 패키징 → Even Hub 제출

## 파일
- `hello-even.ts` — 브릿지 연결과 첫 화면 표시 개념 코드 (SDK 버전별 세부 API는 공식 문서 확인)
