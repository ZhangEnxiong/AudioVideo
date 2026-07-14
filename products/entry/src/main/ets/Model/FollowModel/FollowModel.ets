import { AxiosConfig, AxiosMetaData, AxiosUtil } from "utilshar"
import { FollowEntity } from "./Entity/FollowEntity"

export class FollowModel{
  private axiosMetaData:AxiosMetaData
  private axios:AxiosUtil
  private start:number = 0

  constructor() {
    this.axiosMetaData = new AxiosMetaData()
    this.axios = new AxiosUtil(this.axiosMetaData)
    this.axios.initInterceptor()
  }

  async getFollowData(){
    return await this.axios.get<FollowEntity>(AxiosConfig.HOME_FOLLOW,{params:{
      start:this.start,
      num:"2"
    }})
  }

  setStart(start:number){
    this.start = start
  }
}