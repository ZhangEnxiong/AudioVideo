import { AxiosConfig, AxiosMetaData, AxiosUtil } from "utilshar"
import {HomeEntity} from "./Entity/HomeEntity"


export class HomeModel{
  private axiosMetaData:AxiosMetaData
  private axios:AxiosUtil
  private date:string="1783472400000"

  constructor() {
    this.axiosMetaData = new AxiosMetaData()
    this.axios = new AxiosUtil(this.axiosMetaData)
    this.axios.initInterceptor()
  }

  async getHomeData(){
    return await this.axios.get<HomeEntity>(AxiosConfig.HOME_RECOMMDEN,{params:{
      date:this.date,
      num:"10"
    }})
  }

  setDate(date:string){
    this.date = date
  }
}

