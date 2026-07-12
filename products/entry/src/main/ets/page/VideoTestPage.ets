import { loginhar } from 'avcodechar';

// todo 视频解码器端到端测试页面：使用
// todo  XComponent 创建渲染 surface，将 NativeWindow 传给 C++ VideoDecoder
interface GeneratedTypeLiteralInterface_1 {
  surfaceId: number;
}

@Entry
@Component
struct VideoTestPage {
  private xComponentController: XComponentController = new XComponentController();
  private surfaceId: string = '';  // 改为 string 类型，避免大整数精度损失
  @State status: string = 'Ready';
  @State duration: number = 0;
  @State currentPosition: number = 0;
  @State isPlaying: boolean = false;

  // 测试视频地址 - 使用稳定的公共测试视频
  private testUri: string = 'http://flv4mp4.people.com.cn/videofile7/pvmsvideo/2025/3/12/ZongBianShi-NiuYong_3010ed5d20c3a6692e048e67af09204d.mp4';

  build() {
    Column() {
      // todo XComponent — 渲染表面，C++ 解码后直接送显到这里
      XComponent({
        id: 'video_player',
        type: 'surface',
        controller: this.xComponentController
      })
        .width('100%')
        .height(300)
        .backgroundColor(Color.Black)
        .onLoad(() => {
          console.info(' XComponent 加载完成事件已触发');
          // 使用 XComponentController 获取 surfaceId
          try {
            const surfaceIdValue = this.xComponentController.getXComponentSurfaceId();
            this.surfaceId = surfaceIdValue;
            console.info(' 通过 Controller 获取 surfaceId=' + this.surfaceId +
                         ', type=' + typeof this.surfaceId);
            this.status = 'XComponent 就绪';
          } catch (e) {
            console.error('获取 surfaceId 失败: ' + JSON.stringify(e));
            this.status = '错误: 无法获取 surfaceId';
          }
        })
        .onDestroy(() => {
          console.info('跨组件渲染表面已销毁');
        })

      // 控制按钮行
      Row() {
        Button(this.isPlaying ? '停止' : '播放')
          .onClick(() => {
            console.info(' 按钮点击 - isPlaying=' + this.isPlaying);
            if (this.isPlaying) {
              console.info(' 调用 videoDecoderStop()');
              const result = loginhar.videoDecoderStop();
              this.isPlaying = false;
              this.status = `Stopped: ${result}`;
              console.info(' Stop结果: ' + result);
            } else {
              console.info(' 准备播放 - surfaceId=' + this.surfaceId + ', type=' + typeof this.surfaceId);
              if (!this.surfaceId || this.surfaceId === '') {
                this.status = '错误：XComponent 未就绪';
                console.error('surfaceId为空，XComponent未就绪');
                return;
              }
              // surfaceId 已经是字符串，直接传递
              console.info(' 调用 videoDecoderStart(uri=' + this.testUri + ', surfaceId=' + this.surfaceId + ')');
              try {
                const result = loginhar.videoDecoderStart(this.testUri, this.surfaceId);
                this.isPlaying = true;
                this.status = `Started: ${result}`;
                console.info(' Start结果: ' + result);
              } catch (e) {
                console.error('Start异常: ' + JSON.stringify(e));
                this.status = '错误: ' + e;
              }
            }
          })
          .fontSize(14)
          .margin({ left: 8 })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height('100%')
    .padding(16)
    .backgroundColor('#F5F5F5')
  }
}
