import { Type, Expose } from 'class-transformer';

export class HomeEntity {
  @Type(() => ItemList)
  @Expose()
  itemList: ItemList[] = [];

  @Expose()
  nextPageUrl: string = "";
}


export class ItemList {
  @Expose()
  type: string = "";

  @Type(() => Data)
  @Expose()
  data: Data = new Data();
}


export class Data {
  @Type(() => Content)
  @Expose()
  content: Content = new Content();
}


export class Content {
  @Type(() => ContentData)
  @Expose()
  data: ContentData = new ContentData();
}


export class ContentData {
  @Expose()
  title: string = "";

  @Type(() => Author)
  @Expose()
  author: Author = new Author();

  @Type(() => Cover)
  @Expose()
  cover: Cover = new Cover();

  @Type(() => PlayInfo)
  @Expose()
  playInfo: PlayInfo[] = [];
}


export class Author {
  @Expose()
  icon: string = "";

  @Expose()
  name: string = "";

  @Expose()
  description: string = "";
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