import {
  waitForEvenAppBridge,
  TextContainerProperty,
  CreateStartUpPageContainer,
  TextContainerUpgrade,
  OsEventTypeList,
} from '@evenrealities/even_hub_sdk'

async function main() {
  // 브리지가 준비될 때까지 반드시 기다린다 (빠뜨리면 SDK 호출이 조용히 무시됨)
  const bridge = await waitForEvenAppBridge()

  let count = 0
  const render = () => `Hello, Even Hub!\nTap to count: ${count}`

  const text = new TextContainerProperty({
    xPosition: 0,
    yPosition: 0,
    width: 576,
    height: 288,
    containerID: 1,
    containerName: 'counter',
    content: render(),
    isEventCapture: 1, // 입력 이벤트를 받으려면 필수
  })

  const result = await bridge.createStartUpPageContainer(
    new CreateStartUpPageContainer({
      containerTotalNum: 1,
      textObject: [text],
    }),
  )
  // 0 성공 / 1 잘못된 파라미터 / 2 크기 초과 / 3 메모리 부족
  if (result !== 0) {
    console.error('createStartUpPageContainer failed:', result)
    return
  }

  bridge.onEvenHubEvent(async (event) => {
    const sys = event.sysEvent
    if (!sys) return
    // eventType이 비어 있을 수 있어 클릭을 기본값으로 처리
    const type = sys.eventType ?? OsEventTypeList.CLICK_EVENT

    if (type === OsEventTypeList.DOUBLE_CLICK_EVENT) {
      // 더블탭 종료는 시스템 확인 다이얼로그(모드 1)가 필수
      await bridge.shutDownPageContainer(1)
      return
    }

    if (type === OsEventTypeList.CLICK_EVENT) {
      count += 1
      await bridge.textContainerUpgrade(
        new TextContainerUpgrade({
          containerID: 1,
          containerName: 'counter', // 처음 만들 때와 정확히 같아야 함
          content: render(),
        }),
      )
    }
  })
}

main()
