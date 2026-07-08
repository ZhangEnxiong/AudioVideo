import { hilog } from '@kit.PerformanceAnalysisKit';
import testNapi from 'libloginhar.so';
import App from '@system.app';

const DOMAIN = 0x0000;

@Entry
@Component
export struct MainPage {
  @State message: string = 'Hello World';
  @State isExpanded: boolean = false;
  @State maxLine: number = 2;
  private readonly MAX_LINE: number = 2;
  @State maxLine1: number = 0;
  private readonly MAX_LINE1: number = 0;
  private content: string = '这里是需要展示的文本内容，当文本超过三行时，会显示省略号和展开按钮。点击展开按钮可以查看全部内容，点击收起按钮则恢复显示部分内容。'

  build() {

    Column() {
      Row() {
        Button(`<`)
          .onClick(() => {

          })
          .fontColor(Color.Black)
          .backgroundColor(Color.White)
        Search({ placeholder: '请输入搜索内容', })
          .placeholderFont({
            size: 20,
            weight: 400
          }
          )
          .textFont(
            {
              size: 20,
              weight: 400
            }
          )
          .layoutWeight(1)
          .margin({
            left: 10,
            right: 10
          })
        Button(`搜索`)
          .onClick(() => {

          })
          .fontColor(Color.Red)
          .backgroundColor(Color.White)
      }

      Row() {
        Text('bilibili热搜')
        Button('完整榜单 >').fontColor('#43454A')
          .backgroundColor(Color.White)
      }.justifyContent(FlexAlign.SpaceBetween).width('95%')

      Blank()

      Row() {
        Text('搜索历史')
        Row({space:5}) {
          Image($r('app.media.delete')).width(20)
          Text('|')
          Row() {
            Text(this.isExpanded ? '▲ ' : '▼ ')
              .fontSize(14)
              .fontColor('#1E1F22')
          }
          .onClick(() => {
            this.isExpanded = !this.isExpanded;
            this.maxLine = this.isExpanded ? -1 : this.MAX_LINE;
          })
        }
      }.justifyContent(FlexAlign.SpaceBetween).width('95%')
      Column() {
        Text(this.content)
          .maxLines(this.maxLine)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .fontSize(16)
          .lineHeight(24)
          .width('100%')
      }.padding(16).width('100%')

      Row({space:5}) {
        Text('搜索发现')
        Row({space:5}) {
          Image($r('app.media.icon_shauxin')).width(15)
          Text('|')
          Row() {
            Image(this.isExpanded ? $r('app.media.icon_yanjing_xianshi') : $r('app.media.icon_yanjing_yinchang'))
              .width(20)
              // .fontColor('#1E1F22')
          }
          .onClick(() => {
            this.isExpanded = !this.isExpanded;
            this.maxLine1 = this.isExpanded ? -1 : this.MAX_LINE1;
          })
        }
      }.justifyContent(FlexAlign.SpaceBetween).width('95%')
      Column() {
        Text(this.content)
          .maxLines(this.maxLine1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .fontSize(16)
          .lineHeight(24)
          .width('100%')
      }.padding(16).width('100%')


    }.width('100%').height('80%')
  }
}