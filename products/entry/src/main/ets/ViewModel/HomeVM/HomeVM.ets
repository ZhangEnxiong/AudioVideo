import { HomeModel } from "../../Model/HomeModel/HomeModel";
import type { AxiosResponse } from "utilshar"
import { HomeEntity } from "../../Model/HomeModel/Entity/HomeEntity";
import { url } from '@kit.ArkTS'
import { plainToInstance } from "class-transformer";

export class HomeVM {
  private homeModel: HomeModel = new HomeModel()

  async getHomeData() {
    let homeData: AxiosResponse<HomeEntity> | null = await this.homeModel.getHomeData()
    let entity = plainToInstance(HomeEntity, homeData.data, { excludeExtraneousValues: true })
    homeData = null
    let param = new url.URLParams(entity.nextPageUrl.split('?')[1])
    await this.homeModel.setDate(param.get("date") ?? "")
    let result = entity.itemList.filter(item => item.type == "followCard")
    return result
  }
}