import { window } from '@kit.ArkUI';
import { Context } from '@kit.AbilityKit';

export  async function getWindowHeight(context:Context){
  let test = await window.getLastWindow(getContext())
  let type = window.AvoidAreaType.TYPE_SYSTEM
  let avoidArea = test.getWindowAvoidArea(type)
  let heightInPx = avoidArea.topRect.height
  return px2vp(heightInPx);


}