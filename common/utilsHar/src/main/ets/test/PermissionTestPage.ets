import { common, Permissions } from '@kit.AbilityKit';
import {PermissionHelper} from '../PermissionHelper'
/**
 * 测试权限的页面，可按照此模板对每个具体功能的权限进行授权判断和申请
 */

@Entry
@Component
export struct PermissionTestPage {

  private context = this.getUIContext().getHostContext() as common.UIAbilityContext;

  // todo 需要在module.json5中配置相应的权限
  permissions: Permissions[] = [
    'ohos.permission.APPROXIMATELY_LOCATION', // 精确定位
    'ohos.permission.LOCATION'   // 大致定位
  ];

  async aboutToAppear(): Promise<void> {  // todo 不要在aboutToAppear里调用，在某项功能要使用前再判断权限是否存在
    const result = await PermissionHelper.checkPermissions(this.permissions)
    if(result.allGranted){
      console.log("有权限了")
    }
    if(!result.allGranted){
      console.log("还没有权限")
      //await PermissionHelper.requestPermissions(this.context, this.permissions);
    }
  }

  build() {
    Column(){
      Button("点击后弹出授权弹窗")
        .onClick(async ()=>{
          await PermissionHelper.requestPermissions(this.context, this.permissions);
          let res = await PermissionHelper.checkPermissions(this.permissions)
          if(res.allGranted){
            console.log("有权限了")
          }
        })
    }
  }
}

