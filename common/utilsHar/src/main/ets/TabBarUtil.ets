import { window } from "@kit.ArkUI";
import { Context } from "@kit.AbilityKit";

/**
 * 获取窗口高度
 * @returns
 */
export async function TabBarUtil(context:Context){
  let test =await window.getLastWindow(context)
  let type = window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR;
  let avoidArea =  test.getWindowAvoidArea(type);
  let heightInPx = avoidArea.bottomRect.height;
  return px2vp(heightInPx);
}