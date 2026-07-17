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
  @State currentDraftId: string = ''
  private context: common.UIAbilityContext | null = null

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

  async aboutToAppear(): Promise<void> {
    try {
      this.context = AppStorage.get('abilityContext') as common.UIAbilityContext
    } catch (_) {
      this.context = null
    }

    // 检查是否从草稿箱进入编辑模式
    const editingDraftId = AppStorage.get<string>('editingDraftId')
    if (editingDraftId) {
      this.currentDraftId = editingDraftId
      await this.loadDraft(this.currentDraftId)
      // 清除临时存储的草稿ID
      AppStorage.delete('editingDraftId')
    }
  }

  // 加载草稿数据
  async loadDraft(draftId: string): Promise<void> {
    try {
      const draft: DraftInfo | null = await DraftManager.getDraft(draftId)
      if (draft) {
        this.videoInfo = draft.videoInfo
        this.coverInfo = draft.coverInfo
        this.formData = draft.formData
        console.info(`成功加载草稿: ${draftId}`)
      }
    } catch (error) {
      console.error(`加载草稿失败: ${(error as Error).message}`)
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

  // 顶部导航栏
  @Builder
  buildNavBar() {
    Row() {
      // Text('取消')
      //   .fontSize(16)
      //   .onClick(() => {
      //     HMRouterMgr.pop()
      //   })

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

  // 底部操作栏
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

  // 判断是否可以发布
  canPublish(): boolean {
    return this.videoInfo !== null &&
      this.formData.title.length > 0 &&
      this.formData.tags.length > 0
  }

  // 保存到草稿箱
  async saveToDraft(): Promise<void> {
    if (this.videoInfo === null) {
      return
    }
    this.isSavingDraft = true

    // 如果是编辑已有草稿，保留原ID和创建时间
    let draftId = this.currentDraftId
    let createdAt = Date.now()

    if (this.currentDraftId) {
      // 编辑已有草稿，获取原创建时间
      try {
        const existingDraft = await DraftManager.getDraft(this.currentDraftId)
        if (existingDraft) {
          createdAt = existingDraft.createdAt
        }
      } catch (error) {
        console.error('获取原草稿信息失败:', error)
      }
    } else {
      // 新建草稿，生成新ID
      draftId = `draft_${Date.now()}`
      this.currentDraftId = draftId
    }

    const draft: DraftInfo = {
      id: draftId,
      formData: this.formData,
      videoInfo: this.videoInfo,
      coverInfo: this.coverInfo ?? { uri: '', isFromVideo: false },
      createdAt: createdAt,
      updatedAt: Date.now()
    }

    try {
      await DraftManager.saveDraft(draft)
      this.getUIContext().getPromptAction().showToast({
        message: this.currentDraftId === draftId ? '草稿已更新' : '已保存到草稿箱'
      })
    } catch (error) {
      console.error(`保存草稿失败: ${(error as Error).message}`)
      this.getUIContext().getPromptAction().showToast({ message: '保存草稿失败' })
    } finally {
      this.isSavingDraft = false
    }
  }

  // 发布视频
  async publishVideo(): Promise<void> {
    if (this.videoInfo === null || this.context === null) {
      return
    }

    // 验证必填项
    if (!this.formData.title || this.formData.title.trim().length === 0) {
      this.getUIContext().getPromptAction().showToast({ message: '请输入视频标题' })
      return
    }
    if (!this.formData.description || this.formData.description.trim().length === 0) {
      this.getUIContext().getPromptAction().showToast({ message: '请输入视频描述' })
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
      // 将前端标签名称转换为后端需要的自定义标签
      const tagNames: string[] = this.formData.tags.map(tagId => {
        // 从 tag_ 前缀中提取标签名称
        return tagId.replace('tag_', '')
      })

      // 分类 ID 默认为 1，后续可从配置或接口获取
      const categoryId: number = 1

      // 一次性上传视频文件并提交发布数据
      // 注意：不传 coverUrl，让后端自动截取视频第1秒作为封面
      const videoId = await VideoUploadService.uploadVideoFile(
        this.videoInfo,
        this.context,
        this.formData.title,
        this.formData.description,
        categoryId,
        tagNames,
        undefined, // coverUrl 暂不传，使用后端自动生成
        '720',
        (progressInfo: UploadProgressInfo) => {
          this.uploadProgress = progressInfo
        }
      )

      if (this.uploadProgress.state !== UploadState.SUCCESS) {
        throw new Error('视频上传失败')
      }

      // 发布成功
      console.info(`视频发布成功，ID: ${videoId}`)
      this.getUIContext().getPromptAction().showToast({ message: '发布成功' })
      HMRouterMgr.pop()
    } catch (error) {
      const errorMsg = (error as Error).message || '发布失败，请重试'
      console.error(`发布失败: ${errorMsg}`)
      this.getUIContext().getPromptAction().showToast({ message: errorMsg })
    } finally {
      this.isPublishing = false
    }
  }
}
