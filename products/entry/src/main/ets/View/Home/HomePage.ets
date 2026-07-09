import { HomeDataSourceInterface } from "../../Model/HomeModel/HomeDataSourceInterface"
import { HomeVideoData } from "../../Model/HomeModel/HomeVideoData"
import { HomeDataSource } from "../../ViewModel/HomeViewModel/HomeDataSource"
import { followPage } from "./followPage"
import {  followBar, recommendBar, topicBar } from "./TabBar"
import { topicPage } from "./topicPage"

@Component
export struct HomePage {
  @State currentIndex: number = 0
  @State flage: boolean = false
  testData:HomeVideoData[] = [{imageUri:"app.media.startIcon",videoTitle:"视频标题",upName:"up主名"},
    {imageUri:"app.media.startIcon",videoTitle:"视频标题",upName:"up主名"},
    {imageUri:"app.media.startIcon",videoTitle:"视频标题",upName:"up主名"},
    {imageUri:"app.media.startIcon",videoTitle:"视频标题",upName:"up主名"}]
    homeDataSource:HomeDataSource = new HomeDataSource()

  aboutToAppear(): void {

    this.homeDataSource.addData(this.testData)
  }
  build() {
    Column() {
      Row({ space: 15 }) {
        Image($r('app.media.startIcon')).width(40).height(40).borderRadius(20).clip(true)
        Row() {
          Image($r("app.media.ic_sousuo")).height(20).width(20)
          TextInput()
            .backgroundColor(Color.White)
            .layoutWeight(1)
            .borderRadius(0)
            .padding(0)
            .onChange((value) => {
              if (value.length == 0) {
                this.flage = false
              } else {
                this.flage = true
              }
            })
          if (this.flage) {
            Image($r("app.media.ic_quxiao")).height(20).width(20)
          }

        }
        .width('60%')
        .height(35)
        .border({ width: 1.5, color: Color.Gray })
        .borderRadius(20)
        .padding({ left: 10, right: 10 })
      }

      Tabs() {
        TabContent() {
          HomeContent({homeDataSource:this.homeDataSource})
        }.tabBar(recommendBar({ currentIndex: this.currentIndex })).backgroundColor($r('app.color.background_color'))

        TabContent(){
          followPage()
        }.tabBar(followBar({ currentIndex: this.currentIndex })).padding({left:10,right:10})
        TabContent(){
          topicPage()
        }.tabBar(topicBar({ currentIndex: this.currentIndex })).padding({left:10,right:10})
      }.animationDuration(50)
      .onChange((index) => {
        this.currentIndex = index
      }).margin({ top: 8 })
    }.width("100%").height("100%").padding({ top: 10 })
  }
}

@Builder
function HomeContent(dataSource:HomeDataSourceInterface) {
  Column() {
    Grid() {
      GridItem() {
        Swiper() {
          Image($r('app.media.startIcon'))
          Image($r('app.media.startIcon'))
          Image($r('app.media.startIcon'))
          Image($r('app.media.startIcon'))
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


      LazyForEach(dataSource.homeDataSource,(item:HomeVideoData)=>{
        GridItem() {
          Column() {
            Image($r(item.imageUri)).height(120).width('100%')
            Column() {
              Text(item.videoTitle)
                .fontSize(18)
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
              Row() {
                Row({ space: 8 }) {
                  Image($r('app.media.ic_up')).height(15).width(20)
                  Text(item.upName).fontSize(14).fontColor($r('app.color.blibli_not_clicked'))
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
    .padding({ left: 5, right: 5 })
    .columnsGap(5)
    .rowsGap(5)

  }.width("100%").height("100%")
}