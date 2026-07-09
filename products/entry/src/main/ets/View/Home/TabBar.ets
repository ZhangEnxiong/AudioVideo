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
export function myBar(index: TbaBarStateInterface) {
  Column({ space: 8 }) {
    Image(index.currentIndex == 2 ? $r('app.media.ic_my_clicked') : $r('app.media.ic_my_not_clicked'))
      .width(25)
      .height(25)
    Text($r("app.string.home_bar"))
      .fontSize(14)
      .fontColor(index.currentIndex == 2 ? $r('app.color.blibli_clicked') : $r('app.color.blibli_not_clicked'))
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
export function classifyBar(index: TbaBarStateInterface) {
  Column({ space: 2 }) {
    Text($r("app.string.home_bar_classify"))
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
export function topicBar(index: TbaBarStateInterface) {
  Column({ space: 2 }) {
    Text($r("app.string.home_bar_topic"))
      .fontSize(18)
      .fontColor(index.currentIndex == 3 ? $r('app.color.blibli_clicked') : $r('app.color.blibli_not_clicked'))
      .fontWeight(index.currentIndex == 3 ? FontWeight.Bold : FontWeight.Normal)
    Column()
      .height(4)
      .width(20)
      .backgroundColor(index.currentIndex == 3 ? $r('app.color.blibli_clicked') : $r('app.color.blibli_not_clicked'))
      .borderRadius(9)
      .visibility(index.currentIndex == 3 ? Visibility.Visible : Visibility.Hidden)
  }
}