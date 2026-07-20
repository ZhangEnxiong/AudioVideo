import { ItemList } from "../../Model/HomeModel/Entity/HomeEntity"
import { HomeDataSourceInterface } from "../../Model/HomeModel/HomeDataSourceInterface"
import { HomeDataSource } from "../../ViewModel/HomeVM/HomeDataSource"
import { HomeVM } from "../../ViewModel/HomeVM/HomeVM"
import { followPage } from "./followPage"
import { followBar, recommendBar, refresh, topicBar } from "./TabBar"
import { topicPage } from "./topicPage"
import { JSON } from "@kit.ArkTS"
import { FollowVM } from "../../ViewModel/FollowVM/FollowVM"
import { FollowEntity } from "../../Model/FollowModel/Entity/FollowEntity"
import { FollowDataSource } from "../../ViewModel/FollowVM/FollowDataSource"
import { router } from "@kit.ArkUI"

@Component
export struct HomePage {
  @State currentIndex: number = 0
  @State flage: boolean = false
  @State isRefreshing: boolean = false
  homeVm: HomeVM = new HomeVM()
  homeDataSource: HomeDataSource = new HomeDataSource()
  followVM: FollowVM = new FollowVM()
  followData: FollowEntity | undefined
  followDataSource: FollowDataSource = new FollowDataSource()

  async aboutToAppear() {
    try {
      this.followData = await this.followVM.getData()
      let result = await this.homeVm.getHomeData()
      this.homeDataSource.addData(result)
      this.followDataSource.addData(this.followData.itemList)
      console.log("======>>>>>", this.followData)
    } catch (e) {
      console.log("异常", JSON.stringify(e))
    }
  }

  build() {
    Column() {
      Row({ space: 15 }) {
        Image($r('app.media.startIcon')).width(40).height(40).borderRadius(20).clip(true)
        // Row() {
        //   Image($r("app.media.ic_sousuo")).height(20).width(20)
        //   TextInput()
        //     .backgroundColor(Color.White)
        //     .layoutWeight(1)
        //     .borderRadius(0)
        //     .padding(0)
        //     .onChange((value) => {
        //       if (value.length == 0) {
        //         this.flage = false
        //       } else {
        //         this.flage = true
        //       }
        //     })
        //   if (this.flage) {
        //     Image($r("app.media.ic_quxiao")).height(20).width(20)
        //   }
        //
        // }
        // .width('60%')
        // .height(35)
        // .border({ width: 1.5, color: Color.Gray })
        // .borderRadius(20)
        // .padding({ left: 10, right: 10 })
        Row({ space: 8 }) {
          Row({ space: 6 }) {
            Image($r('sys.media.ohos_ic_public_search_filled'))
              .width(16)
              .height(16)
              .fillColor('#999999')

            Text('搜索视频、作者、话题')
              .fontSize(14)
              .fontColor('#999999')
              .layoutWeight(1)
          }
          .layoutWeight(1)
          .height(36)
          .borderRadius(18)
          .backgroundColor('#F5F5F5')
          .padding({ left: 12, right: 12 })
          .onClick(() => {
            router.pushUrl({
              url: 'View/Home/SearchPage'
            })
          })
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .backgroundColor('#FFFFFF')
      }

      Tabs() {
        TabContent() {
          Refresh({ refreshing: $$this.isRefreshing }) {
            HomeContent({ homeDataSource: this.homeDataSource, homeVM: this.homeVm })
          }.onRefreshing(async () => {
            let result = await this.homeVm.getHomeData()
            if (this.homeDataSource.updateData(result)) {
              this.isRefreshing = false
            }
          })
        }.tabBar(recommendBar({ currentIndex: this.currentIndex })).backgroundColor($r('app.color.background_color'))

        TabContent() {
          Refresh({ refreshing: $$this.isRefreshing }) {
            followPage({ followData: this.followVM, followDataSource: this.followDataSource })
          }.onRefreshing(async () => {
            let result = await this.followVM.getData()
            if (this.followDataSource.updateData(result.itemList)) {
              this.isRefreshing = false
            }
          })
        }
        .tabBar(followBar({ currentIndex: this.currentIndex }))
        .padding({ left: 10, right: 10, bottom: 30 })
        .backgroundColor($r('app.color.background_color'))

        TabContent() {
          topicPage()
        }.tabBar(topicBar({ currentIndex: this.currentIndex })).padding({ left: 10, right: 10 })
      }.animationDuration(50)
      .onChange((index) => {
        this.currentIndex = index
      }).margin({ top: 8 })
    }.width("100%").height("100%")
  }
}

@Builder
function HomeContent(dataSource: HomeDataSourceInterface) {

  Grid() {
    GridItem() {
      Swiper() {
        Image("http://ali-img.kaiyanapp.com/f2449da39a584c982866b0636bd30c58.png?imageMogr2/quality/60/format/jpg")
        Image("http://ali-img.kaiyanapp.com/60ddce3880b4600474a329f772d10695.png?imageMogr2/quality/60/format/jpg")
        Image("http://ali-img.kaiyanapp.com/c2f92f2aa503674c0e344d565e7f406b.jpeg?imageMogr2/quality/60/format/jpg")
        Image("http://ali-img.kaiyanapp.com/c043f72eeaf7cf30d5b3bb410fc127e3.png?imageMogr2/quality/60/format/jpg")
      }
      .loop(true)
      .width("100%")
      .height(200)
      .autoPlay(true)
      .borderRadius(8)
      .indicator(Indicator.dot()
        .right(0)
        .color($r('app.color.blibli_not_clicked'))
        .selectedColor(Color.White)
      )
    }.width("100%").columnStart(0).columnEnd(1)


    LazyForEach(dataSource.homeDataSource, (item: ItemList) => {
      GridItem() {
        Column() {
          Image(item.data.content.data.cover.feed).height(120).width('100%')
          Column() {
            Text(item.data.content.data.author.description)
              .fontSize(18)
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Row() {
              Row({ space: 8 }) {
                Image($r('app.media.ic_up')).height(15).width(20)
                Text(item.data.content.data.author.name).fontSize(14).fontColor($r('app.color.blibli_not_clicked'))
              }
            }.justifyContent(FlexAlign.SpaceBetween)
          }
          .width('100%')
          .height(100)
          .padding(12)
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(HorizontalAlign.Start)
        }
        .height(220).width('100%')
      }.borderRadius(5).backgroundColor(Color.White)
    })

  }
  .columnsTemplate('1fr 1fr')
  .width("100%")
  .layoutWeight(1)
  .padding({ left: 5, right: 5, bottom: 50 })
  .columnsGap(5)
  .rowsGap(5)
  .cachedCount(2)
  .scrollBar(BarState.Off)
  .onScrollIndex(async (start, end) => {
    if (end > dataSource.homeDataSource.totalCount() - 4 && dataSource.homeDataSource.totalCount() > 0) {
      let result = await dataSource.homeVM.getHomeData()
      dataSource.homeDataSource.addData(result)
    }
  })
}