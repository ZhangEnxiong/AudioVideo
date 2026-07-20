import { HMRouter, HMRouterMgr } from '@hadss/hmrouter';
import { HMRouterConfig } from '../../common/HMRouterConfig';
import { DraftManager } from '../../Model/PublishModel/DraftManager';
import { DraftInfo } from '../../Model/PublishModel/PublishModels';

@HMRouter({ pageUrl: HMRouterConfig.DRAFT_BOX_PAGE })
@Component
export struct DraftBoxPage {
  @State drafts: DraftInfo[] = []
  @State isLoading: boolean = true

  async aboutToAppear(): Promise<void> {
    await this.loadDrafts()
  }

  async loadDrafts(): Promise<void> {
    try {
      this.isLoading = true
      this.drafts = await DraftManager.getAllDrafts()
    } catch (error) {
      console.error(`加载草稿失败: ${(error as Error).message}`)
    } finally {
      this.isLoading = false
    }
  }

  build() {
    Column() {
      // 顶部导航栏
      this.buildNavBar()

      if (this.isLoading) {
        // 加载中状态
        Column() {
          LoadingProgress()
            .width(50)
            .height(50)
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      } else if (this.drafts.length === 0) {
        // 空状态
        this.buildEmptyState()
      } else {
        // 草稿列表
        this.buildDraftList()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  buildNavBar() {
    Row() {
      Text('返回')
        .fontSize(16)
        .onClick(() => {
          HMRouterMgr.pop()
        })

      Text('草稿箱')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)

      Text(`${this.drafts.length}`)
        .fontSize(14)
        .fontColor('#999999')
    }
    .width('100%')
    .height(56)
    .justifyContent(FlexAlign.SpaceBetween)
    .padding({ left: 16, right: 16 })
    .backgroundColor('#FFFFFF')
  }

  @Builder
  buildEmptyState() {
    Column({ space: 16 }) {
      Text('📝')
        .fontSize(48)

      Text('暂无草稿')
        .fontSize(16)
        .fontColor('#999999')

      Text('去发布视频吧')
        .fontSize(14)
        .fontColor('#CCCCCC')
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  buildDraftList() {
    List({ space: 12 }) {
      ForEach(this.drafts, (draft: DraftInfo) => {
        ListItem() {
          this.buildDraftItem(draft)
        }
      }, (draft: DraftInfo) => draft.id)
    }
    .width('100%')
    .padding(16)
  }

  @Builder
  buildDraftItem(draft: DraftInfo) {
    Row({ space: 12 }) {
      // 封面缩略图
      Image(draft.coverInfo.uri || draft.videoInfo.uri)
        .width(120)
        .height(90)
        .borderRadius(8)
        .objectFit(ImageFit.Cover)

      // 草稿信息
      Column({ space: 8 }) {
        Text(draft.formData.title || '未命名')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(this.formatTime(draft.updatedAt))
          .fontSize(12)
          .fontColor('#999999')

        Row({ space: 8 }) {
          Text('继续编辑')
            .fontSize(14)
            .fontColor('#007DFF')
            .onClick(() => {
              this.editDraft(draft)
            })

          Text('|')
            .fontSize(14)
            .fontColor('#DDDDDD')

          Text('删除')
            .fontSize(14)
            .fontColor('#FF3B30')
            .onClick(() => {
              this.deleteDraft(draft.id)
            })
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
  }

  formatTime(timestamp: number): string {
    const date = new Date(timestamp)
    const now = new Date()
    const diff = now.getTime() - date.getTime()
    const minutes = Math.floor(diff / (1000 * 60))
    const hours = Math.floor(diff / (1000 * 60 * 60))
    const days = Math.floor(diff / (1000 * 60 * 60 * 24))

    if (minutes < 60) {
      return `${minutes}分钟前`
    } else if (hours < 24) {
      return `${hours}小时前`
    } else if (days < 7) {
      return `${days}天前`
    } else {
      return `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')}`
    }
  }

  editDraft(draft: DraftInfo): void {
    // 通过 AppStorage 传递草稿ID
    AppStorage.setOrCreate('editingDraftId', draft.id)

    // 跳转到发布页面
    HMRouterMgr.push({
      pageUrl: HMRouterConfig.PUBLISH_PAGE
    })
  }

  async deleteDraft(draftId: string): Promise<void> {
    try {
      await DraftManager.deleteDraft(draftId)
      this.getUIContext().getPromptAction().showToast({ message: '已删除' })
      await this.loadDrafts()
    } catch (error) {
      console.error(`删除草稿失败: ${(error as Error).message}`)
      this.getUIContext().getPromptAction().showToast({ message: '删除失败' })
    }
  }
}
