export class AxiosConfig {
  // 后端 API 基础地址
  static readonly BASE_URL: string = "http://baobab.kaiyanapp.com"
  // 允许绝对 URL
  static readonly ALLOW_ABSOLUTE_URLS: boolean = false
  // 请求超时时间
  static readonly TIME_OUT: number = 10000
  // 连接超时时间
  static readonly CONNECT_TIME_OUT: number = 10000
  // 读取超时时间
  static readonly READ_TIME_OUT: number = 10000
  // 刷新 token 接口
  static readonly REFRESH_TOKEN_URL: string = ""
  // 首页推荐
  static readonly HOME_RECOMMDEN:string = "/api/v5/index/tab/feed"
  // 首页关注
  static readonly HOME_FOLLOW:string = "/api/v4/tabs/follow"
  // 视频上传
  static readonly VIDEO_UPLOAD: string = "/api/video/upload"
}

export enum METHOD {
  GET = "get",
  POST = "post",
  PUT = "put",
  DELETE = "delete",
  UPDATE = "update",
}