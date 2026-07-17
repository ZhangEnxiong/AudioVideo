import { router } from '@kit.ArkUI'
@Entry
@Component
export struct HomePageSearchEntry {
  build() {
    Row({ space: 8 }) {
      Row({ space: 6 }) {
        Image($r('sys.media.ohos_ic_public_search_filled'))
          .width(16)
          .height(16)
          .fillColor('#999999')

        Text('搜索视频、作者、话题')
          .fontSize(14)
          .fontColor('#999999')
          .layoutWeight(1)
      }
      .layoutWeight(1)
      .height(36)
      .borderRadius(18)
      .backgroundColor('#F5F5F5')
      .padding({ left: 12, right: 12 })
      .onClick(() => {
        router.pushUrl({
          url: 'pages/SearchPage'
        })
      })
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor('#FFFFFF')
  }
}
