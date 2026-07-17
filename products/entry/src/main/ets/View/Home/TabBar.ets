import { TbaBarStateInterface } from "../../Model/HomeModel/TbaBarStateInterface"

@Builder
export function homeBar(index: TbaBarStateInterface) {
  Column({ space: 8 }) {
    Image(index.currentIndex == 0 ? $r('app.media.ic_homeBar_clicked') : $r('app.media.ic_homeBar_not_clicked'))
      .width(25)
      .height(25)
    Text($r("app.string.home_bar"))
      .fontSize(14)
      .fontColor(index.currentIndex == 0 ? $r('app.color.blibli_clicked') : $r('app.color.blibli_not_clicked'))
  }.margin({ top: 10 })
}

@Builder
export function hotBar(index: TbaBarStateInterface) {
  Column({ space: 8 }) {
    Image(index.currentIndex == 1 ? $r('app.media.ic_remen_clicked') : $r('app.media.ic_remen_not_clicked'))
      .width(25)
      .height(25)
    Text($r("app.string.hot_bar"))
      .fontSize(14)
      .fontColor(index.currentIndex == 1 ? $r('app.color.blibli_clicked') : $r('app.color.blibli_not_clicked'))
  }.margin({ top: 10 })
}

@Builder
export function publishBar(index: TbaBarStateInterface) {
  Column({ space: 8 }) {
    Image(index.currentIndex == 2 ? $r('app.media.publish') : $r('app.media.publish'))
      .width(25)
      .height(25)
    Text($r("app.string.home_bar_publish"))
      .fontSize(14)
      .fontColor(index.currentIndex == 2 ? $r('app.color.blibli_clicked') : $r('app.color.blibli_not_clicked'))
  }.margin({ top: 10 })
}

@Builder
export function classifyBar(index: TbaBarStateInterface) {
  Column({ space: 8 }) {
    Image(index.currentIndex == 3 ? $r('app.media.ic_fenlei_clicked') : $r('app.media.ic_fenlei_not_clicked'))
      .width(25)
      .height(25)
    Text($r("app.string.home_bar_classify"))
      .fontSize(14)
      .fontColor(index.currentIndex == 3 ? $r('app.color.blibli_clicked') : $r('app.color.blibli_not_clicked'))
  }.margin({ top: 10 })
}

@Builder
export function myBar(index: TbaBarStateInterface) {
  Column({ space: 8 }) {
    Image(index.currentIndex == 4 ? $r('app.media.ic_my_clicked') : $r('app.media.ic_my_not_clicked'))
      .width(25)
      .height(25)
    Text($r("app.string.my_bar"))
      .fontSize(14)
      .fontColor(index.currentIndex == 4 ? $r('app.color.blibli_clicked') : $r('app.color.blibli_not_clicked'))
  }.margin({ top: 10 })
}

@Builder
export function recommendBar(index: TbaBarStateInterface) {
  Column({ space: 2 }) {
    Text($r("app.string.home_bar_recommend"))
      .fontSize(18)
      .fontColor(index.currentIndex == 0 ? $r('app.color.blibli_clicked') : $r('app.color.blibli_not_clicked'))
      .fontWeight(index.currentIndex == 0 ? FontWeight.Bold : FontWeight.Normal)
    Column()
      .height(4)
      .width(20)
      .backgroundColor(index.currentIndex == 0 ? $r('app.color.blibli_clicked') : $r('app.color.blibli_not_clicked'))
      .borderRadius(9)
      .visibility(index.currentIndex == 0 ? Visibility.Visible : Visibility.Hidden)
  }
}

@Builder
export function followBar(index: TbaBarStateInterface) {
  Column({ space: 2 }) {
    Text($r("app.string.home_bar_follow"))
      .fontSize(18)
      .fontColor(index.currentIndex == 1 ? $r('app.color.blibli_clicked') : $r('app.color.blibli_not_clicked'))
      .fontWeight(index.currentIndex == 1 ? FontWeight.Bold : FontWeight.Normal)
    Column()
      .height(4)
      .width(20)
      .backgroundColor(index.currentIndex == 1 ? $r('app.color.blibli_clicked') : $r('app.color.blibli_not_clicked'))
      .borderRadius(9)
      .visibility(index.currentIndex == 1 ? Visibility.Visible : Visibility.Hidden)
  }
}

@Builder
export function topicBar(index: TbaBarStateInterface) {
  Column({ space: 2 }) {
    Text($r("app.string.home_bar_topic"))
      .fontSize(18)
      .fontColor(index.currentIndex == 2 ? $r('app.color.blibli_clicked') : $r('app.color.blibli_not_clicked'))
      .fontWeight(index.currentIndex == 2 ? FontWeight.Bold : FontWeight.Normal)
    Column()
      .height(4)
      .width(20)
      .backgroundColor(index.currentIndex == 2 ? $r('app.color.blibli_clicked') : $r('app.color.blibli_not_clicked'))
      .borderRadius(9)
      .visibility(index.currentIndex == 2 ? Visibility.Visible : Visibility.Hidden)
  }
}

@Builder
export function weeklyBar(index: TbaBarStateInterface) {
  Column({ space: 2 }) {
    Text($r("app.string.hot_weekly_bar"))
      .fontSize(18)
      .fontColor(index.currentIndex == 0 ? $r('app.color.blibli_clicked') : $r('app.color.blibli_not_clicked'))
      .fontWeight(index.currentIndex == 0 ? FontWeight.Bold : FontWeight.Normal)
    Column()
      .height(4)
      .width(20)
      .backgroundColor(index.currentIndex == 0 ? $r('app.color.blibli_clicked') : $r('app.color.blibli_not_clicked'))
      .borderRadius(9)
      .visibility(index.currentIndex == 0 ? Visibility.Visible : Visibility.Hidden)
  }
}

@Builder
export function monthlyBar(index: TbaBarStateInterface) {
  Column({ space: 2 }) {
    Text($r("app.string.hot_monthly_bar"))
      .fontSize(18)
      .fontColor(index.currentIndex == 1 ? $r('app.color.blibli_clicked') : $r('app.color.blibli_not_clicked'))
      .fontWeight(index.currentIndex == 1 ? FontWeight.Bold : FontWeight.Normal)
    Column()
      .height(4)
      .width(20)
      .backgroundColor(index.currentIndex == 1 ? $r('app.color.blibli_clicked') : $r('app.color.blibli_not_clicked'))
      .borderRadius(9)
      .visibility(index.currentIndex == 1 ? Visibility.Visible : Visibility.Hidden)
  }
}

@Builder
export function overallBar(index: TbaBarStateInterface) {
  Column({ space: 2 }) {
    Text($r("app.string.hot_overall_bar"))
      .fontSize(18)
      .fontColor(index.currentIndex == 2 ? $r('app.color.blibli_clicked') : $r('app.color.blibli_not_clicked'))
      .fontWeight(index.currentIndex == 2 ? FontWeight.Bold : FontWeight.Normal)
    Column()
      .height(4)
      .width(20)
      .backgroundColor(index.currentIndex == 2 ? $r('app.color.blibli_clicked') : $r('app.color.blibli_not_clicked'))
      .borderRadius(9)
      .visibility(index.currentIndex == 2 ? Visibility.Visible : Visibility.Hidden)
  }
}

@Builder
export function refresh(){
  Row(){
    Image($r('app.media.ic_refresh')).width(40).height(40)
  }.height(50).width('100%').justifyContent(FlexAlign.Center).alignItems(VerticalAlign.Center).padding({bottom:30})


}