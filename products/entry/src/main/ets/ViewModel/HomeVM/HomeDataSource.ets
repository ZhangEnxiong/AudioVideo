import { ItemList } from "../../Model/HomeModel/Entity/HomeEntity";
import { HomeContentModel } from "../../Model/HomeModel/HomeContentModel";


export class HomeDataSource extends HomeContentModel<ItemList> {
  dataSource: ItemList[] = [];

  totalCount(): number {
    return this.dataSource.length
  }

  getData(index: number): ItemList {
    return this.dataSource[index]
  }

  addData(data: ItemList[]){
    let startCount = this.dataSource.length
    let dataOperations: DataOperation[] = [{type:DataOperationType.ADD,index:startCount,count:this.dataSource.length}]
    this.dataSource.push(...data)
    this.notifyDatasetChange(dataOperations)
  }

  updateData(data: ItemList[]){
    let dataOperations: DataOperation[] = []
    this.dataSource.splice(0,0,...data)
    data.forEach((item,index)=>{
      dataOperations.push({type:DataOperationType.CHANGE,index})
    })
    this.notifyDatasetChange(dataOperations)
    return true
  }
}