import { preferences } from "@kit.ArkData"
/**
 * 用户首选项工具类
 */
export class PreferencesUtil{
  private flag:string = "用户首选项工具类异常："
  // todo 工具类实例
  private static preferencesUtil:PreferencesUtil | undefined
  // todo 用户首选项实例
  private dataPreferences: preferences.Preferences | undefined
  private constructor() {}
  // todo 获取对象
  static getInstance(){
    if(PreferencesUtil.preferencesUtil == undefined){
      PreferencesUtil.preferencesUtil = new PreferencesUtil()
    }
    return PreferencesUtil.preferencesUtil
  }
  // todo 初始化用户首选项
  initPreferences(context:Context,name?:string,mode:boolean=false){
    if(this.dataPreferences!=undefined){
      console.error(this.flag,"dataPreferences已初始化成功，无需再初始化")
      return
    }
    this.dataPreferences = preferences.getPreferencesSync(context,{name:name ?? "myStore",
      storageType:mode?preferences.StorageType.GSKV:preferences.StorageType.XML })
  }
  // todo 查找key是否存在
  hasSync(key:string): boolean {
    if(this.dataPreferences?.hasSync(key)){
      console.log(this.flag,"key存在")
      return true
    }else {
      console.log(this.flag,"key不存在")
      return false
    }
  }
  // todo 添加数据
  putData(key:string,value: preferences.ValueType){
    if(!this.dataPreferences?.hasSync(key)){
      this.dataPreferences?.putSync(key,value)
      this.dataPreferences?.flush()
    }else {
      console.error(this.flag,"数据已存在")
    }
  }
  // todo 更新数据
  updateData(key:string,value: preferences.ValueType){
    if(this.dataPreferences?.hasSync(key)){
      this.dataPreferences?.putSync(key,value)
      this.dataPreferences?.flush()
    }else {
      console.error(this.flag,"数据不存在")
    }
  }
  // todo 获取数据
  getData(key:string){
    if(this.dataPreferences?.hasSync(key)){
      return this.dataPreferences.getSync(key,"")
    }else {
      console.error(this.flag,"数据不存在")
      return ""
    }
  }
  // todo 删除数据
  deleteData(key:string){
    if(this.dataPreferences?.hasSync(key)){
      this.dataPreferences?.deleteSync(key)
    }
  }
}