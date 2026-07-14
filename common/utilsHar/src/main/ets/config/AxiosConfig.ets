export class AxiosConfig {
  // todo 基础地址
  static readonly BASE_URL: string = "https://baobab.kaiyanapp.com"
  // todo 是否用请求服务器url地址覆盖基础地址
  static readonly ALLOW_ABSOLUTE_URLS: boolean = false
  // todo 请求超时时间
  static readonly TIME_OUT: number = 10000
  //todo 连接超时时间
  static readonly CONNECT_TIME_OUT: number = 10000
  // todo 读取超时时间
  static readonly READ_TIME_OUT: number = 10000
  // todo 重新获取token
  static readonly REFRESH_TOKEN_URL: string = ""
  //todo 首页推荐
  static readonly HOME_RECOMMDEN:string = "/api/v5/index/tab/feed"
  //todo 首页关注
  static readonly HOME_FOLLOW:string = "/api/v4/tabs/follow"
}

export enum METHOD {
  GET = "get",
  POST = "post",
  PUT = "put",
  DELETE = "delete",
  UPDATE = "update",
}