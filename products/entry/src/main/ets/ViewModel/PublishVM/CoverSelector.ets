import { photoAccessHelper } from '@kit.MediaLibraryKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { common } from '@kit.AbilityKit'
import { CoverInfo } from '../../Model/PublishModel/PublishModels'

@Component
export struct CoverSelector {
  @Prop videoUri: string
  @Prop coverInfo: CoverInfo | null
  onCoverSelected: (info: CoverInfo) => void = () => {}

  // 候选封面列表（从视频不同时间点提取的帧）
  @State candidateCovers: CoverInfo[] = []
  // 当前上下文，用于获取权限操作
  @State private context: common.UIAbilityContext | null = null

  build() {
    Column({ space: 12 }) {
      Text('封面选择')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .width('100%')

      // 候选封面横向列表
      Scroll() {
        Row({ space: 8 }) {
          // 从图库选择
          this.buildCustomCoverPicker()

          // 视频帧候选封面
          ForEach(this.candidateCovers, (item: CoverInfo) => {
            this.buildCoverItem(item)
          }, (item: CoverInfo) => item.uri)
        }
        .padding({ left: 4, right: 4 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
      .height(100)
    }
    .width('100%')
  }

  aboutToAppear(): void {
    try {
      this.context = AppStorage.get('abilityContext') as common.UIAbilityContext
    } catch (_) {
      this.context = null
    }
  }

  // 自定义封面选择入口
  @Builder
  buildCustomCoverPicker() {
    Stack() {
      // 如果已选择自定义封面，显示封面图片
      if (this.coverInfo !== null && !this.coverInfo.isFromVideo) {
        Image(this.coverInfo.uri)
          .width(80)
          .height(100)
          .borderRadius(8)
          .objectFit(ImageFit.Cover)
      } else {
        // 未选择时显示占位图标
        Column() {
          Image($r('app.media.startIcon'))
            .width(28)
            .height(28)
            .fillColor('#999999')
          Text('自定义')
            .fontSize(10)
            .fontColor('#999999')
        }
        .width(80)
        .height(100)
        .borderWidth(1)
        .borderStyle(BorderStyle.Dashed)
        .borderColor('#CCCCCC')
        .borderRadius(8)
        .justifyContent(FlexAlign.Center)
      }

      // 选中状态边框
      if (this.coverInfo !== null && !this.coverInfo.isFromVideo) {
        Column()
          .width(80)
          .height(100)
          .borderWidth(2)
          .borderColor('#007DFF')
          .borderRadius(8)
      }
    }
    .onClick(() => {
      this.selectCoverFromGallery()
    })
  }

  // todo 单个封面项
  @Builder
  buildCoverItem(item: CoverInfo) {
    Stack() {
      // 如果有 PixelMap 则渲染，否则用占位色块
      if (item.thumbnailPixelMap) {
        Image(item.thumbnailPixelMap)
          .width(80)
          .height(100)
          .borderRadius(8)
          .objectFit(ImageFit.Cover)
      } else {
        Column()
          .width(80)
          .height(100)
          .backgroundColor('#333333')
          .borderRadius(8)
      }

      // 选中标识
      if (this.coverInfo !== null && this.coverInfo.uri === item.uri) {
        Column()
          .width(80)
          .height(100)
          .borderWidth(2)
          .borderColor('#007DFF')
          .borderRadius(8)
      }
    }
    .onClick(() => {
      this.onCoverSelected(item)
    })
  }

  // todo 从图库选择封面图片
  async selectCoverFromGallery(): Promise<void> {
    try {
      const options: photoAccessHelper.PhotoSelectOptions =
        new photoAccessHelper.PhotoSelectOptions()
      options.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE
      options.maxSelectNumber = 1

      const picker: photoAccessHelper.PhotoViewPicker =
        new photoAccessHelper.PhotoViewPicker()
      const result: photoAccessHelper.PhotoSelectResult =
        await picker.select(options)

      if (result.photoUris.length > 0) {
        const cover: CoverInfo = {
          uri: result.photoUris[0],
          isFromVideo: false
        }
        this.onCoverSelected(cover)
      }
    } catch (error) {
      // 用户取消选择不打印错误
      const err: BusinessError = error as BusinessError
      if (err.code !== 13900100) { // 非用户取消，才打印
        console.error(`选择封面失败: code=${err.code}, message=${err.message}`)
      }
    }
  }
}
