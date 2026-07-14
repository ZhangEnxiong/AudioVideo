import { FollowDataInterface } from '../../Model/FollowModel/Interface/FollowDataInterface'
import { DataItemList, ItemList } from '../../Model/FollowModel/Entity/FollowEntity'

@Builder
export function followPage(followVM: FollowDataInterface) {
  List({ space: 10 }) {
    LazyForEach(followVM.followDataSource, (item: ItemList) => {
      ListItem() {
        Column({ space: 5 }) {
          Row({ space: 5 }) {
            Image(item.data.header.icon).width(40).height(40).borderRadius(20).clip(true)
            Column() {
              Text(item.data.header.title)
              Text(item.data.header.description)
                .fontSize(14)
                .fontColor($r('app.color.blibli_not_clicked'))
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .width('85%')
            }.alignItems(HorizontalAlign.Start)
          }

          List({ space: 10 }) {
            ForEach(item.data.itemList, (value: DataItemList) => {
              ListItem() {
                Image(value.data.cover.feed).width('100%').height('100%').borderRadius(8)
              }.width(120).height(90)
            })
          }.listDirection(Axis.Horizontal).scrollBar(BarState.Off)
        }
      }.backgroundColor(Color.White).borderRadius(8).padding(5).shadow({radius:8,color:'rgba(0,0,0,0.1)',offsetY:2,fill:true})
    })
  }.cachedCount(3)
  .onScrollIndex(async (start, end) => {
    if (end > followVM.followDataSource.totalCount() - 2 && followVM.followDataSource.totalCount() > 0) {
      let result = await followVM.followData.getData()
      followVM.followDataSource.addData(result.itemList)
    }
  })
}