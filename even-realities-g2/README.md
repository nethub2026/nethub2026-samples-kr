# Even Realities G2 앱 개발 시리즈 1편 — 뭘 만들 수 있나

Even Realities G2 스마트글래스로 어떤 앱을 만들 수 있고, 만들어서 어디에 쓰는지 정리한 시리즈 1편 샘플입니다.

## 영상
- 한국어판: https://youtu.be/GFnuTcJJIRQ
- 시리즈: 1편 개요 → 2편 Even Hub SDK 실습 → 3편 RSS 뉴스 앱 → 4편 AI 연동

## 핵심 구조
- 앱은 안경이 아니라 스마트폰 WebView에서 실행되고, Even Hub SDK가 브릿지 역할을 합니다.
- 안경 화면은 텍스트/리스트/이미지 컨테이너를 576x288 녹색 단색 캔버스에 절대좌표로 배치합니다.
- 개발 흐름: 시뮬레이터 → QR 코드로 안경 미리보기 → .ehpk 패키징 → Even Hub 제출

## 파일
- `hello-even.ts` — 브릿지 연결과 첫 화면 표시 개념 코드 (SDK 버전별 세부 API는 공식 문서 확인)

## 2편 — Even Hub SDK Hello World, 시뮬레이터까지

안경 없이 PC에서 시뮬레이터를 띄우고, 576x288 녹색 캔버스에 글자를 표시한 뒤 클릭할 때마다 숫자가 올라가는 카운터 앱을 완성하는 실습입니다.

- 2편 영상: https://youtu.be/OHqsSkJMWkA
- 샘플코드: [ep2-hello-world](./ep2-hello-world) — 실행 방법, 배우는 것, 흔한 오류 네 가지, 주의점은 해당 폴더 README에 자세히 정리했습니다.
- 핵심: 전역 도구와 SDK의 구분, waitForEvenAppBridge 대기, isEventCapture: 1, 탭은 sysEvent, 더블탭 종료 확인 다이얼로그(모드 1) 필수.
