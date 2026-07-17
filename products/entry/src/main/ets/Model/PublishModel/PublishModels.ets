import { image } from '@kit.ImageKit'

// todo 视频文件信息
export interface VideoFileInfo {
  uri: string          // 视频文件 URI
  displayName: string  // 显示名称
  duration: number     // 视频时长（毫秒）
  size: number         // 文件大小（字节）
}

// todo 封面图片信息
export interface CoverInfo {
  uri: string          // 封面图片 URI
  isFromVideo: boolean // 是否从视频帧提取
  thumbnailPixelMap?: image.PixelMap // 缩略图像素图
}

// todo 标签信息
export interface TagInfo {
  id: string
  name: string
  isSelected: boolean
}

// todo 发布表单数据
export interface PublishFormData {
  title: string           // 视频标题
  description: string     // 视频描述
  coverUri: string        // 封面 URI
  tags: string[]          // 已选标签 ID 列表
  visibility: VisibilityType // 可见性
  allowComment: boolean   // 允许评论
  allowDownload: boolean  // 允许下载
}

// todo 可见性枚举
export enum VisibilityType {
  PUBLIC = 'public',
  PRIVATE = 'private',
  FOLLOWERS = 'followers'
}

// todo 草稿数据
export interface DraftInfo {
  id: string
  formData: PublishFormData
  videoInfo: VideoFileInfo
  coverInfo: CoverInfo
  createdAt: number
  updatedAt: number
}

// todo 上传进度状态
export enum UploadState {
  IDLE = 'idle',
  UPLOADING = 'uploading',
  SUCCESS = 'success',
  FAILED = 'failed'
}

// todo 上传进度信息
export interface UploadProgressInfo {
  state: UploadState
  progress: number    // 0-100
  uploadedBytes: number
  totalBytes: number
}
