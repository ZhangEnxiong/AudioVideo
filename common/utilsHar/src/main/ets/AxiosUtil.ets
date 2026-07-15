import axios, { AxiosError, AxiosInstance, AxiosRequestConfig, AxiosResponse, InternalAxiosRequestConfig } from "@ohos/axios";
import { AxiosConfig } from "./config/AxiosConfig";
import { AxiosMetaData } from "./Model/AxiosMetaData";
import { RefreshToken, Token } from "./Model/RefreshToken";
import { Response } from "./Model/Response";

export class AxiosUtil{
  private axiosInstance:AxiosInstance |undefined
  private flag:boolean = false
  constructor(axiosMetaData:AxiosMetaData) {
    this.axiosInstance = this.initAxios(axiosMetaData)
  }

  private initAxios(axiosMetaData:AxiosMetaData){
    if(!axiosMetaData){
      console.error("axiosMetaData没有创建")
      return
    }
    return axios.create({
      baseURL:axiosMetaData.baseUrl,
      method:axiosMetaData.method,
      allowAbsoluteUrls:axiosMetaData.allowAbsoluteUrls,
      timeout:axiosMetaData.timeOut,
      connectTimeout:axiosMetaData.connectTimeOut,
      readTimeout:axiosMetaData.readTimeOut
    })
  }

  /**
   * 初始化拦截器
   */
  initInterceptor(): void {
    // todo 添加请求拦截器
    this.axiosInstance?.interceptors.request.use(
      (config: InternalAxiosRequestConfig) => {
        config.headers.Authorization = AppStorage.get("accessToken")
        console.log("打印请求",JSON.stringify(config))
        return config
      },
      (error: AxiosError) => {
        return Promise.reject(error)
      }
    )

    // todo 添加响应拦截器
    this.axiosInstance?.interceptors.response.use(
      (response: AxiosResponse)=>{
        if((response.data as Response).code == 500){
            console.error("参数错误:请检查请求参数是否未给，或是请求的结构错误")
        }
        console.log("打印响应",JSON.stringify(response))
        return response
      },
      async (error: AxiosError) => {
        console.error("错误信息",JSON.stringify(error))
        if(error.response?.status == 401){
          const token =await this.refreshToken()
          AppStorage.setOrCreate("accessToken",token.result.accessToken)
          if(error.config){
            error.config.headers.Authorization = token.result.accessToken
            return this.request(error.config)
          }
        }
        if(error.response?.status == 404){
          console.error("请求路径错误，请检查路径是否正确")
        }
        return Promise.reject(error)
      }
    )
  }



  /**
   * get请求方法
   * @param url 请求地址
   * @param config 配置参数，可以在param中携带请求参数，也是可以修改请求配置信息
   * @returns
   */
  get<T>(url: string, config?: AxiosRequestConfig): Promise<AxiosResponse<T>> {
    if(this.axiosInstance==undefined){
      console.error("axiosInstance为空")
      throw new Error()
    }
    console.error("axiosInstance不为空")
     return this.axiosInstance.get<T,AxiosResponse<T>>(url,config)
  }

  /**
   * post方法
   * @param url 请求地址
   * @param data 请求体数据
   * @param config 配置参数，可以在param中携带请求参数，也是可以修改请求配置信息
   * @returns
   */
  post<T,D>(url:string,data?:D,config?:AxiosRequestConfig): Promise<AxiosResponse<T>> {
    if(this.axiosInstance==undefined){
      console.error("axiosInstance为空")
      throw new Error()
    }
    return this.axiosInstance.post<T,AxiosResponse<T>,D>(url,data,config)
  }

  /**
   *  put方法
   * @param url 请求地址
   * @param data 请求体数据
   * @param config 配置参数，可以在param中携带请求参数，也是可以修改请求配置信息
   * @returns
   */
  put<T,D>(url: string, data?: D, config?: AxiosRequestConfig): Promise<AxiosResponse<T>> {
    if(this.axiosInstance==undefined){
      console.error("axiosInstance为空")
      throw new Error()
    }
    return this.axiosInstance.put<T,AxiosResponse<T>,D>(url,data,config)
  }

  /**
   *  delete方法
   * @param url 请求地址
   * @param config
   * @returns 配置参数，可以在param中携带请求参数，也是可以修改请求配置信息
   */
  delete<T,D>(url: string,params?:D ): Promise<AxiosResponse<T>> {
    if(this.axiosInstance==undefined){
      console.error("axiosInstance为空")
      throw new Error()
    }
    return this.axiosInstance.delete<T,AxiosResponse<T>>(url, {params})
  }

  /**
   *
   * @param config
   * @returns
   */
  request(config: AxiosRequestConfig): Promise<AxiosResponse> {
    if(this.axiosInstance==undefined){
      console.error("axiosInstance为空")
      throw new Error()
    }
    return this.axiosInstance.request(config)
  }

  private async refreshToken(): Promise<Token> {
    let config:AxiosRequestConfig ={
      headers:{
        Authorization:AppStorage.get("refreshToken")
      }
    }
   let response: AxiosResponse<Token> = await this.post<Token,RefreshToken>(AxiosConfig.REFRESH_TOKEN_URL,
     { renewalToken: AppStorage.get("refreshToken") as string },config)
    return response.data
  }

  refreshRequest(): void {
  }
}

export type{
  AxiosResponse,
  AxiosError,
}