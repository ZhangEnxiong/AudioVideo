import { plainToInstance } from "class-transformer"
import { AxiosResponse } from "utilshar"
import { FollowEntity } from "../../Model/FollowModel/Entity/FollowEntity"
import { FollowModel } from "../../Model/FollowModel/FollowModel"
import { url } from "@kit.ArkTS"

export class FollowVM{
  followModel:FollowModel = new FollowModel()

  async getData() {
    let followData: AxiosResponse<FollowEntity> | null = await this.followModel.getFollowData()
    let entity = plainToInstance(FollowEntity, followData.data, { excludeExtraneousValues: true })
    followData = null
    let param = new url.URLParams(entity.nextPageUrl.split('?')[1])
    await this.followModel.setStart(Number(param.get("start")) ?? 0)
    let result = entity
    return result
  }
}