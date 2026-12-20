# Even Realities G2 앱 개발 2편 샘플코드 — Even Hub SDK Hello World

스마트글래스 앱 개발 시리즈 2편의 실습 코드입니다. 안경 없이 PC에서 시뮬레이터를 띄우고, 576×288 녹색 캔버스에 글자를 표시한 뒤, 클릭할 때마다 숫자가 올라가는 카운터 앱을 완성합니다.

- 1편 영상: https://youtu.be/GFnuTcJJIRQ
- 2편 영상: https://youtu.be/gkw2AjEnuuE
- 공식 문서: https://hub.evenrealities.com/docs/get-started/quickstart/first-app

## 이 샘플에서 배우는 것

- 전역 도구(evenhub-cli, evenhub-simulator)와 프로젝트 의존성(@evenrealities/even_hub_sdk)의 구분
- Vite + TypeScript 프로젝트 구성과 vite.config.ts의 base: './' 설정 이유
- app.json 매니페스트의 최소 구성 (package_id, edition, min_sdk_version 등)
- waitForEvenAppBridge()를 기다리지 않으면 SDK 호출이 조용히 무시되는 문제
- 텍스트 컨테이너 하나로 캔버스 전체를 채우는 방법과 isEventCapture: 1의 역할
- createStartUpPageContainer 반환값 0~3의 의미
- 탭 이벤트 처리: eventType이 비어 있을 수 있어 클릭을 기본값으로 처리하는 패턴
- textContainerUpgrade로 깜빡임 없이 텍스트만 교체하는 방법 (containerID·containerName 일치 필수)
- 더블탭 종료 시 shutDownPageContainer(1)로 시스템 확인 다이얼로그를 띄우는 규칙

## 폴더 구조

- src/main.ts — 앱 본체. 브리지 대기, 컨테이너 생성, 탭/더블탭 이벤트 처리
- vite.config.ts — 패키징 시 상대 경로로 자산을 참조하기 위한 base 설정
- app.json — 앱 매니페스트 최소 구성
- index.html — Vite 진입점

## 실행 방법

준비물은 Node.js가 설치된 PC 하나면 됩니다. 안경 본체도, 폰 앱도 필요 없습니다.

1. 전역 도구 설치

   npm install -g @evenrealities/evenhub-cli @evenrealities/evenhub-simulator

2. 프로젝트 만들기 (두 가지 경로 중 하나)

   경로 A: Vite로 직접 구성

   npm create vite@latest my-first-app -- --template vanilla-ts
   cd my-first-app
   npm install
   npm install @evenrealities/even_hub_sdk@latest
   evenhub init

   경로 B: 공식 템플릿 사용 (SDK 포함)

   npx degit even-realities/evenhub-templates/minimal my-first-app
   cd my-first-app
   npm install

3. 이 폴더의 src/main.ts, vite.config.ts, app.json을 프로젝트에 복사합니다. app.json의 min_sdk_version은 설치한 SDK 버전과 맞춰 주세요. 이 샘플은 SDK 0.0.16 기준입니다.

4. 터미널 두 개로 실행합니다.

   터미널 1 (개발 서버): npm run dev -- --host 0.0.0.0 --port 5173 --strictPort
   터미널 2 (시뮬레이터): evenhub-simulator http://localhost:5173

5. 시뮬레이터의 녹색 캔버스를 클릭하면 숫자가 올라가고, 더블클릭하면 종료 확인 창이 뜹니다.

## 흔한 오류 네 가지

- 빈 녹색 화면만 보인다: waitForEvenAppBridge()를 await 하지 않은 경우입니다.
- 클릭해도 반응이 없다: isEventCapture: 1이 빠졌거나, 탭을 event.sysEvent가 아닌 곳에서 처리한 경우입니다.
- SDK 모듈을 찾지 못한다: @evenrealities/even_hub_sdk 의존성이 설치되지 않은 경우입니다.
- 숫자는 오르는데 글자가 사라진다: textContainerUpgrade의 containerID·containerName이 처음 만들 때와 다른 경우입니다.

## 주의점

- 시뮬레이터는 하드웨어 에뮬레이터가 아닙니다. 레이아웃과 로직 확인용이며, 실제 성능이나 블루투스 타이밍, 안경 특유의 동작은 재현되지 않습니다.
- 외부 fetch()를 쓰려면 app.json에 network 권한과 허용 목록이 필요하고, 마이크는 g2-microphone 권한을 씁니다. 이 샘플은 권한이 필요 없습니다.
- 다음 3편에서는 이 프로젝트를 이어서 실전 앱을 만들고 QR 코드로 안경에 올려봅니다. 프로젝트를 지우지 말고 보관해 두세요.
