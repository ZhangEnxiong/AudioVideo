import { HomeContentModel } from "../../Model/HomeModel/HomeContentModel";
import { HomeVideoData } from "../../Model/HomeModel/HomeVideoData";

export class HomeDataSource extends HomeContentModel<HomeVideoData> {
  dataSource: HomeVideoData[] = [];

  totalCount(): number {
    return this.dataSource.length
  }

  getData(index: number): HomeVideoData {
    return this.dataSource[index]
  }

  addData(data: HomeVideoData[]){
    let startCount = this.dataSource.length
    let dataOperations: DataOperation[] = [{type:DataOperationType.ADD,index:startCount,count:this.dataSource.length}]
    this.dataSource.push(...data)
    this.notifyDatasetChange(dataOperations)
  }
}