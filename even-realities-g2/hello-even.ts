// Even Hub 앱 개념 코드 (1편 설명용)
// 실제 API 세부 사항은 공식 Even Hub SDK 문서를 확인하세요.
// import { waitForEvenAppBridge } from '@evenrealities/even_hub_sdk'

async function main() {
  // 1) 폰 앱 안 WebView에서 SDK 브릿지가 준비될 때까지 대기
  // const bridge = await waitForEvenAppBridge()

  // 2) 안경 화면(576x288, 녹색 단색)에 텍스트 컨테이너 배치
  const screen = {
    containers: [
      { type: 'text', x: 24, y: 24, w: 528, h: 60, text: 'Hello, Even G2!' },
      { type: 'text', x: 24, y: 110, w: 528, h: 120, text: '폰을 꺼내지 않고 정보를 봅니다.' },
    ],
  }
  console.log('render to glasses:', screen)

  // 3) 터치패드/링 제스처(탭, 스와이프, 길게 누르기) 이벤트 수신
  // bridge.onEvent((e) => { /* 화면 전환, 종료 등 */ })
}

main()
