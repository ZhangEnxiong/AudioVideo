import { photoAccessHelper } from '@kit.MediaLibraryKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { VideoFileInfo } from '../../Model/PublishModel/PublishModels'

@Component
export struct VideoUpload {
  @Prop videoInfo: VideoFileInfo | null
  onVideoSelected: (info: VideoFileInfo) => void = () => {}

  build() {
    Column({ space: 12 }) {
      if (this.videoInfo === null) {
        // 未选择视频时的占位区域
        this.buildUploadPlaceholder()
      } else {
        // 已选择视频时的预览区域
        this.buildVideoPreview()
      }
    }
    .width('100%')
  }

  // todo 上传占位区域
  @Builder
  buildUploadPlaceholder() {
    Column({ space: 8 }) {
      Image($r('app.media.startIcon'))
        .width(48)
        .height(48)
        .fillColor('#999999')

      Text('点击选择视频')
        .fontSize(14)
        .fontColor('#999999')
    }
    .width('100%')
    .height(180)
    .borderWidth(1)
    .borderStyle(BorderStyle.Dashed)
    .borderColor('#CCCCCC')
    .borderRadius(12)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.selectVideoFromGallery()
    })
  }

  // 视频预览区域
  @Builder
  buildVideoPreview() {
    Column({ space: 8 }) {
      // 视频预览播放器
      Stack() {
        // 使用Video组件预览视频
        if (this.videoInfo !== null) {
          Video({
            src: this.videoInfo.uri,
            previewUri: this.videoInfo.uri,
            controller: new VideoController()
          })
            .width('100%')
            .height(180)
            .objectFit(ImageFit.Contain)
            .controls(true)
            .autoPlay(false)
            .borderRadius(12)
            .backgroundColor('#000000')
        }

        // 时长标签
        if (this.videoInfo !== null && this.videoInfo.duration > 0) {
          Text(this.formatDuration(this.videoInfo.duration))
            .fontSize(12)
            .fontColor('#FFFFFF')
            .backgroundColor('rgba(0,0,0,0.6)')
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .borderRadius(4)
            .position({ x: '85%', y: '80%' })
        }
      }
      .width('100%')

      // 视频信息行
      if (this.videoInfo !== null) {
        Row() {
          Text(this.videoInfo.displayName)
            .fontSize(13)
            .fontColor('#333333')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)

          Text(this.formatFileSize(this.videoInfo.size))
            .fontSize(12)
            .fontColor('#999999')

          Text('重新选择')
            .fontSize(13)
            .fontColor('#007DFF')
            .margin({ left: 12 })
            .onClick(() => {
              this.selectVideoFromGallery()
            })
        }
        .width('100%')
      }
    }
    .width('100%')
  }

  // todo 从图库选择视频
  async selectVideoFromGallery(): Promise<void> {
    try {
      const photoSelectOptions: photoAccessHelper.PhotoSelectOptions =
        new photoAccessHelper.PhotoSelectOptions()
      // 仅选择视频类型
      photoSelectOptions.MIMEType = photoAccessHelper.PhotoViewMIMETypes.VIDEO_TYPE
      // 最多选择 1 个
      photoSelectOptions.maxSelectNumber = 1

      const photoViewPicker: photoAccessHelper.PhotoViewPicker =
        new photoAccessHelper.PhotoViewPicker()
      const result: photoAccessHelper.PhotoSelectResult =
        await photoViewPicker.select(photoSelectOptions)

      if (result.photoUris.length > 0) {
        const uri: string = result.photoUris[0]
        // 获取视频详细信息
        const info: VideoFileInfo = await this.getVideoInfo(uri)
        this.onVideoSelected(info)
      }
    } catch (error) {
      // 用户取消选择不打印错误
      const err: BusinessError = error as BusinessError
      if (err.code !== 13900100) { // 非用户取消，才打印
        console.error(`选择视频失败: code=${err.code}, message=${err.message}`)
      }
    }
  }

  // 获取视频详细信息
  async getVideoInfo(uri: string): Promise<VideoFileInfo> {
    // 由于获取视频元数据较复杂，暂时返回基本信息
    // 文件大小和时长可以在Video组件加载后获取
    return {
      uri: uri,
      displayName: this.extractFileName(uri),
      duration: 0,  // 可通过Video组件的onPrepared回调获取
      size: 0       // 可通过fileio API获取
    }
  }

  // 从URI中提取文件名
  extractFileName(uri: string): string {
    const lastSlash = uri.lastIndexOf('/')
    if (lastSlash !== -1 && lastSlash < uri.length - 1) {
      return uri.substring(lastSlash + 1)
    }
    return 'video.mp4'
  }

  // todo 格式化时长
  formatDuration(ms: number): string {
    const seconds: number = Math.floor(ms / 1000)
    const minutes: number = Math.floor(seconds / 60)
    const remainSeconds: number = seconds % 60
    return `${minutes.toString().padStart(2, '0')}:${remainSeconds.toString().padStart(2, '0')}`
  }

  // todo 格式化文件大小
  formatFileSize(bytes: number): string {
    if (bytes < 1024) {
      return `${bytes}B`
    } else if (bytes < 1024 * 1024) {
      return `${(bytes / 1024).toFixed(1)}KB`
    } else {
      return `${(bytes / (1024 * 1024)).toFixed(1)}MB`
    }
  }
}
