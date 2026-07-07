import { AxiosConfig, METHOD } from "../config/AxiosConfig"

export class AxiosMetaData {
  baseUrl: string
  method: string
  allowAbsoluteUrls: boolean
  timeOut: number
  connectTimeOut: number
  readTimeOut: number

  constructor( baseUrl?: string, method?: string, allowAbsoluteUrls?: boolean,
    timeOut?: number, connectTimeOut?: number, readTimeOut?: number) {
    this.baseUrl = baseUrl ?? AxiosConfig.BASE_URL
    this.method = method ?? METHOD.GET
    this.allowAbsoluteUrls = allowAbsoluteUrls ?? AxiosConfig.ALLOW_ABSOLUTE_URLS
    this.timeOut = timeOut ?? AxiosConfig.TIME_OUT
    this.connectTimeOut = connectTimeOut ?? AxiosConfig.CONNECT_TIME_OUT
    this.readTimeOut = readTimeOut ?? AxiosConfig.READ_TIME_OUT
  }
}