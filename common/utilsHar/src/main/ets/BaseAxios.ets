import axios from "@ohos/axios";
import { AxiosMetaData } from "./Model/AxiosMetaData";

export class BaseAxios{
  static initAxios(axiosMetaData:AxiosMetaData){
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
}