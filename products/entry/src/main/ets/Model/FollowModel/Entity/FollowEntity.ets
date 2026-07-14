import { Expose, Type } from "class-transformer";

export class FollowEntity {
  @Expose()
  @Type(() => ItemList)
  itemList:ItemList[] = []
  @Expose()
  nextPageUrl:string = ""
}

export class ItemList{
  @Expose()
  type: string = "";
  @Expose()
  @Type(() => Data)
  data: Data = new Data();
}

export class Data {
  @Expose()
  @Type(() => Header)
  header: Header = new Header();
  @Expose()
  @Type(() => DataItemList)
  itemList: DataItemList[] = [];
}


export class Header {
  @Expose()
  icon: string = "";
  @Expose()
  title: string = "";
  @Expose()
  description: string = "";
}


export class DataItemList {

  @Expose()
  @Type(() => ItemListData)
  data: ItemListData = new ItemListData();
}


export class ItemListData {
  @Expose()
  title: string = "";
  @Expose()
  @Type(() => Cover)
  cover: Cover = new Cover();
}


export class Cover {
  @Expose()
  feed: string = "";
}


export class PlayInfo {
  @Expose()
  height: number = 0;
  @Expose()
  width: number = 0;
  @Expose()
  name: string = "";
  @Expose()
  url: string = "";
}