import { common } from '@kit.AbilityKit'
import { HMRouter, HMRouterMgr } from '@hadss/hmrouter';
import { HMRouterConfig } from '../../common/HMRouterConfig';
import { BusinessError } from '@kit.BasicServicesKit'
import { VideoUpload } from '../../ViewModel/PublishVM/VideoUpload'
import { CoverSelector } from '../../ViewModel/PublishVM/CoverSelector'
import { PublishForm } from '../../ViewModel/PublishVM/PublishForm'
import { VideoUploadService } from '../../Model/PublishModel/VideoUploadService'
import { DraftManager } from '../../Model/PublishModel/DraftManager'
import {
  VideoFileInfo,
  CoverInfo,
  PublishFormData,
  VisibilityType,
  UploadState,
  UploadProgressInfo,
  DraftInfo
} from '../../Model/PublishModel/PublishModels'

@HMRouter({ pageUrl: HMRouterConfig.PUBLISH_PAGE })
@Component
export  struct PublishPage {
  // todo 页面状态
  @State videoInfo: VideoFileInfo | null = null
  @State coverInfo: CoverInfo | null = null
  @State formData: PublishFormData = this.initFormData()
  @State uploadProgress: UploadProgressInfo = {
    state: UploadState.IDLE,
    progress: 0,
    uploadedBytes: 0,
    totalBytes: 0
  }
  @State isSavingDraft: boolean = false
  @State isPublishing: boolean = false
  private context: common.UIAbilityContext | null = null

  //todo  初始化表单数据
  initFormData(): PublishFormData {
    return {
      title: '',
      description: '',
      coverUri: '',
      tags: [],
      visibility: VisibilityType.PUBLIC,
      allowComment: true,
      allowDownload: false
    }
  }

  aboutToAppear(): void {
    try {
      this.context = AppStorage.get('abilityContext') as common.UIAbilityContext
    } catch (_) {
      this.context = null
    }
  }

  build() {
    Column() {
      // 顶部导航栏
      this.buildNavBar()

      // 内容区域
      Scroll() {
        Column({ space: 16 }) {
          // 视频上传组件
          VideoUpload({
            videoInfo: this.videoInfo,
            onVideoSelected: (info: VideoFileInfo) => {
              this.videoInfo = info
            }
          })

          // 封面选择区域（视频选择后显示）
          if (this.videoInfo !== null) {
            CoverSelector({
              videoUri: this.videoInfo.uri,
              coverInfo: this.coverInfo,
              onCoverSelected: (info: CoverInfo) => {
                this.coverInfo = info
                this.formData.coverUri = info.uri
              }
            })
          }

          // 发布表单
          if (this.videoInfo !== null) {
            PublishForm({
              formData: this.formData,
              onFormChange: (data: PublishFormData) => {
                this.formData = data
              }
            })
          }
        }
        .width('100%')
        .padding(16)
      }
      .layoutWeight(1)

      // 底部操作栏
      this.buildBottomBar()
    }
    .width('100%')
    .height('100%')
  }

  // todo 顶部导航栏
  @Builder
  buildNavBar() {
    Row() {
      Text('取消')
        .fontSize(16)
        .onClick(() => {
          HMRouterMgr.pop()
        })

      Text('发布视频')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)

      Text('草稿箱')
        .fontSize(16)
        .onClick(() => {
          HMRouterMgr.push({ pageUrl: HMRouterConfig.DRAFT_BOX_PAGE })
        })
    }
    .width('100%')
    .height(56)
    .justifyContent(FlexAlign.SpaceBetween)
    .padding({ left: 16, right: 16 })
  }

  // todo 底部操作栏
  @Builder
  buildBottomBar() {
    Row({ space: 12 }) {
      // 存草稿按钮
      Button('存草稿')
        .layoutWeight(1)
        .backgroundColor('#F5F5F5')
        .fontColor('#333333')
        .enabled(this.videoInfo !== null && !this.isSavingDraft)
        .onClick(() => {
          this.saveToDraft()
        })

      // 发布按钮
      Button(this.isPublishing ? '上传中...' : '发布')
        .layoutWeight(1)
        .backgroundColor('#007DFF')
        .fontColor('#FFFFFF')
        .enabled(this.canPublish() && !this.isPublishing)
        .onClick(() => {
          this.publishVideo()
        })
    }
    .width('100%')
    .padding(16)
  }

  // todo 判断是否可以发布
  canPublish(): boolean {
    return this.videoInfo !== null &&
      this.formData.title.length > 0 &&
      this.formData.tags.length > 0
  }

  // todo 保存到草稿箱
  async saveToDraft(): Promise<void> {
    if (this.videoInfo === null) {
      return
    }
    this.isSavingDraft = true
    const draft: DraftInfo = {
      id: `draft_${Date.now()}`,
      formData: this.formData,
      videoInfo: this.videoInfo,
      coverInfo: this.coverInfo ?? { uri: '', isFromVideo: false },
      createdAt: Date.now(),
      updatedAt: Date.now()
    }
    // todo 调用草稿箱存储逻辑（Preferences 或数据库）
    try {
      await DraftManager.saveDraft(draft)
      this.getUIContext().getPromptAction().showToast({ message: '已保存到草稿箱' })
    } catch (error) {
      console.error(`保存草稿失败: ${(error as Error).message}`)
      this.getUIContext().getPromptAction().showToast({ message: '保存草稿失败' })
    } finally {
      this.isSavingDraft = false
    }
  }

  // todo 发布视频
  async publishVideo(): Promise<void> {
    if (this.videoInfo === null || this.context === null) {
      return
    }
    this.isPublishing = true
    this.uploadProgress = {
      state: UploadState.UPLOADING,
      progress: 0,
      uploadedBytes: 0,
      totalBytes: 0
    }

    try {
      // todo 1. 先上传视频文件
      await VideoUploadService.upload(
        this.videoInfo,
        this.context,
        (progressInfo: UploadProgressInfo) => {
          this.uploadProgress = progressInfo
        }
      )

      // todo 2. 上传成功后提交发布信息
      if (this.uploadProgress.state === UploadState.SUCCESS) {
        // TODO: 实现 PublishService.submit(this.formData)
        this.getUIContext().getPromptAction().showToast({ message: '发布成功' })
        HMRouterMgr.pop()
      }
    } catch (error) {
      console.error(`发布失败: ${(error as Error).message}`)
      this.getUIContext().getPromptAction().showToast({ message: '发布失败，请重试' })
    } finally {
      this.isPublishing = false
    }
  }
}
