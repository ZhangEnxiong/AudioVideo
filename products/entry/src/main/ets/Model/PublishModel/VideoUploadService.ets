import { common } from '@kit.AbilityKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { request } from '@kit.BasicServicesKit'
import { VideoFileInfo, UploadProgressInfo, UploadState } from './PublishModels'
import { AxiosUtil, AxiosConfig } from 'utilshar'
import { AxiosMetaData, METHOD } from 'utilshar'
import { preferences } from '@kit.ArkData'

class VideoUploadServiceClass {
  private axios: AxiosUtil | null = null

  private initAxios(): AxiosUtil {
    if (!this.axios) {
      const metaData: AxiosMetaData = new AxiosMetaData(
        AxiosConfig.BASE_URL,
        METHOD.POST,
        AxiosConfig.ALLOW_ABSOLUTE_URLS,
        AxiosConfig.TIME_OUT,
        AxiosConfig.CONNECT_TIME_OUT,
        AxiosConfig.READ_TIME_OUT
      )
      this.axios = new AxiosUtil(metaData)
      this.axios.initInterceptor()
    }
    return this.axios
  }

  /**
   * 获取存储的 token
   */
  private async getToken(context: common.UIAbilityContext): Promise<string> {
    try {
      const dataPreferences = preferences.getPreferencesSync(context, { name: 'user_prefs' })
      const token = dataPreferences.getSync('token', '') as string
      return token
    } catch (error) {
      console.error('获取token失败:', error)
      return ''
    }
  }

  /**
   * 验证自定义标签（每个标签不超过7个汉字）
   */
  private validateCustomTags(tags: string[]): boolean {
    return tags.every(tag => {
      const chineseCharCount = (tag.match(/[一-龥]/g) || []).length
      return chineseCharCount <= 7
    })
  }

  /**
   * 上传视频文件并提交发布数据（一次性完成）
   */
  async uploadVideoFile(
    videoInfo: VideoFileInfo,
    context: common.UIAbilityContext,
    title: string,
    description: string,
    categoryId: number,
    customTags: string[],
    coverUrl?: string,
    qualities: string = '720',
    onProgress?: (info: UploadProgressInfo) => void
  ): Promise<number> {
    // 验证自定义标签
    if (!this.validateCustomTags(customTags)) {
      const error = new Error('自定义标签不能超过7个汉字')
      throw error
    }

    // 获取 token
    const token = await this.getToken(context)
    if (!token) {
      const error = new Error('未找到用户认证信息，请先登录')
      throw error
    }

    // 构建上传 URL，带上所有必需的 query 参数
    let uploadUrl = `${AxiosConfig.BASE_URL}${AxiosConfig.VIDEO_UPLOAD}?title=${encodeURIComponent(title)}&description=${encodeURIComponent(description)}&categoryId=${categoryId}&qualities=${qualities}`

    // 添加自定义标签（如果有）
    if (customTags && customTags.length > 0) {
      uploadUrl += `&customTags=${encodeURIComponent(customTags.join(','))}`
    }

    // 添加封面URL（如果有）
    if (coverUrl) {
      uploadUrl += `&coverUrl=${encodeURIComponent(coverUrl)}`
    }

    // 使用 request.uploadFile 方法上传
    const uploadTask: request.UploadTask = await request.uploadFile(context, {
      url: uploadUrl,
      method: 'POST',
      header: {
        'Content-Type': 'multipart/form-data',
        'Authorization': `Bearer ${token}`
      },
      files: [
        {
          filename: videoInfo.displayName,
          name: 'file',
          uri: videoInfo.uri,
          type: 'video'
        }
      ],
      data: []
    })

    return new Promise<number>((resolve, reject) => {
      uploadTask.on('progress', (uploadedSize: number, totalSize: number) => {
        if (onProgress) {
          const percent = totalSize > 0 ? Math.floor((uploadedSize / totalSize) * 100) : 0
          const info: UploadProgressInfo = {
            state: UploadState.UPLOADING,
            progress: percent,
            uploadedBytes: uploadedSize,
            totalBytes: totalSize
          }
          onProgress(info)
        }
      })

      uploadTask.on('headerReceive', () => {
        console.info('开始接收响应头')
      })

      uploadTask.on('complete', (results: Array<request.TaskState>) => {
        if (onProgress) {
          const info: UploadProgressInfo = {
            state: UploadState.SUCCESS,
            progress: 100,
            uploadedBytes: 0,
            totalBytes: 0
          }
          onProgress(info)
        }

        // 上传成功，返回 0 表示成功
        // request.uploadFile 的 complete 事件不提供响应体
        resolve(0)
      })

      uploadTask.on('fail', (data: Array<request.TaskState>) => {
        if (onProgress) {
          const info: UploadProgressInfo = {
            state: UploadState.FAILED,
            progress: 0,
            uploadedBytes: 0,
            totalBytes: 0
          }
          onProgress(info)
        }
        const errorMsg = data && data.length > 0 ? `错误码: ${data[0].responseCode}` : '未知错误'
        const error = new Error(`上传失败，${errorMsg}`)
        reject(error)
      })
    })
  }

}

export const VideoUploadService: VideoUploadServiceClass = new VideoUploadServiceClass()
