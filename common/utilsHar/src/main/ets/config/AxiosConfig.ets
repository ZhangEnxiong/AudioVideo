export class AxiosConfig{
  // todo 基础地址
  static readonly BASE_URL:string = "https://guardian-api.itheima.net"
  // todo 注册用户
  static readonly REGISTER:string ="/user/register"
  // todo 密码登录
  static readonly LOGIN:string ="/user/login/passwd"
  // todo 重置密码
  static readonly RESET_PASSWORD:string ="/user/setPasswd"
  // todo 是否用请求服务器url地址覆盖基础地址
  static readonly ALLOW_ABSOLUTE_URLS:boolean = false
  // todo 请求超时时间
  static readonly TIME_OUT:number = 10000
  //todo 连接超时时间
  static readonly CONNECT_TIME_OUT:number = 10000
  // todo 读取超时时间
  static readonly READ_TIME_OUT:number = 10000
  // todo 重新获取token
  static readonly REFRESH_TOKEN_URL:string="/user/renewal"
  // todo 故障日志批量上传
  static readonly FAULT_REPORTS ="/log/fault/report/batch"
  // todo 获取图片验证码
  static readonly GET_IMAGE_CAPTCHA = "/code/graphic"
  // todo 验证图片验证码
  static readonly VERIFY_IMAGE_CAPTCHA = "/code/graphic/check"
  // todo 发送短信验证码
  static readonly SEND_SMS_CODE = "/code/sms/send"
  // todo 手机验证码登录
  static readonly LOGIN_BY_PHONE = "/user/login/verifyCode"
  // todo 获取我的用户信息或用户信息保存
  static readonly GET_USER_INFO = "/user/me"
  // todo 上传通讯录备份
  static readonly POST_CONTACT_INFO = "/phone/book"
  // todo 通讯录数据恢复
  static readonly GET_CONTACT_INFO = "/phone/book"
}

export enum METHOD {
  GET = "get",
  POST = "post",
  PUT = "put",
  DELETE = "delete",
  UPDATE = "update",
}