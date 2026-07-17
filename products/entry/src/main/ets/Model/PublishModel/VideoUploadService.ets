import { common } from '@kit.AbilityKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { request } from '@kit.BasicServicesKit'
import { VideoFileInfo, UploadProgressInfo, UploadState } from './PublishModels'

class VideoUploadServiceClass {
  // todo 上传视频文件
  async upload(
    videoInfo: VideoFileInfo,
    context: common.UIAbilityContext,
    onProgress: (info: UploadProgressInfo) => void
  ): Promise<void> {
    const uploadUrl: string = 'https://your-server.com/api/video/upload'
    const cacheDir: string = context.cacheDir

    // 构建上传表单数据

    const attachments: request.agent.FormItem[] = [
      {
        name: 'video',
        value: [
          {
            filename: videoInfo.displayName,
            path: videoInfo.uri
          }
        ]
      }
    ]

    // 上传配置
    const config: request.agent.Config = {
      action: request.agent.Action.UPLOAD,
      url: uploadUrl,
      mode: request.agent.Mode.FOREGROUND,
      overwrite: true,
      method: 'POST',
      headers: {
        'Content-Type': 'multipart/form-data'
      },
      data: attachments
    }

    let taskRemoved: boolean = false

    try {
      const task: request.agent.Task = await request.agent.create(context, config)

      // 监听上传进度
      task.on('progress', (progress: request.agent.Progress) => {
        const totalSize: number = progress.sizes[0] > 0 ? progress.sizes[0] : 1
        const percent: number = Math.floor((progress.processed / totalSize) * 100)
        const info: UploadProgressInfo = {
          state: UploadState.UPLOADING,
          progress: percent,
          uploadedBytes: progress.processed,
          totalBytes: totalSize
        }
        onProgress(info)
      })

      // 监听上传完成
      task.on('completed', () => {
        const info: UploadProgressInfo = {
          state: UploadState.SUCCESS,
          progress: 100,
          uploadedBytes: 0,
          totalBytes: 0
        }
        onProgress(info)
        // 释放任务
        request.agent.remove(task.tid)
        taskRemoved = true
      })

      // 监听上传失败
      task.on('failed', (err) => {
        const info: UploadProgressInfo = {
          state: UploadState.FAILED,
          progress: 0,
          uploadedBytes: 0,
          totalBytes: 0
        }
        onProgress(info)
        request.agent.remove(task.tid)
        taskRemoved = true
      })

      // 启动上传任务
      await task.start()
    } catch (error) {
      // 如果还没收到 failed 事件，这里补发
      if (!taskRemoved) {
        const err: BusinessError = error as BusinessError
        console.error(`创建上传任务失败: code=${err.code}, message=${err.message}`)
        onProgress({
          state: UploadState.FAILED,
          progress: 0,
          uploadedBytes: 0,
          totalBytes: 0
        })
      }
    }
  }
}

// 导出单例
export const VideoUploadService: VideoUploadServiceClass = new VideoUploadServiceClass()
