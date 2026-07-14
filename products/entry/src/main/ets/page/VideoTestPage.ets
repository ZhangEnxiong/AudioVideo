import { HMRouter, HMRouterMgr } from '@hadss/hmrouter';
import { loginhar } from 'avcodechar';
import { HMRouterConfig } from '../common/HMRouterConfig';

// todo 视频解码器端到端测试页面：使用
// todo  XComponent 创建渲染 surface，将 NativeWindow 传给 C++ VideoDecoder
interface GeneratedTypeLiteralInterface_1 {
  surfaceId: number;
}


@Entry
@HMRouter({ pageUrl: HMRouterConfig.VIDEO_TEST_PAGE})
@Component
struct VideoTestPage {
  private xComponentController: XComponentController = new XComponentController();
  private surfaceId: string = '';  // 改为 string 类型，避免大整数精度损失
  @State status: string = 'Ready';
  @State duration: number = 0;
  @State currentPosition: number = 0;
  @State playState: 'idle' | 'playing' | 'paused' = 'idle';
  private progressTimer: number = -1;
  private isSeeking: boolean = false;
  private seekTimer: number = -1;
  private pendingSeekPosition: number = -1;

  // 测试视频地址
  private testUri: string = 'http://flv4mp4.people.com.cn/videofile7/pvmsvideo/2025/3/12/ZongBianShi-NiuYong_3010ed5d20c3a6692e048e67af09204d.mp4';

  // 格式化时间显示（毫秒转 mm:ss）
  private formatTime(ms: number): string {
    const totalSeconds = Math.floor(ms / 1000);
    const minutes = Math.floor(totalSeconds / 60);
    const seconds = totalSeconds % 60;
    return `${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`;
  }

  // 延迟执行 seek（拖拽结束后 300ms 执行）
  private scheduleSeek(position: number) {
    this.pendingSeekPosition = position;
    if (this.seekTimer !== -1) {
      clearTimeout(this.seekTimer);
    }
    this.seekTimer = setTimeout(() => {
      if (this.pendingSeekPosition >= 0) {
        try {
          loginhar.videoDecoderSeek(Math.floor(this.pendingSeekPosition));
          console.info('Seek executed: ' + this.pendingSeekPosition);
        } catch (e) {
          console.error('Seek失败: ' + JSON.stringify(e));
        }
        this.pendingSeekPosition = -1;
        this.isSeeking = false;
      }
    }, 300);
  }

  // 启动进度更新定时器
  private startProgressTimer() {
    if (this.progressTimer !== -1) {
      clearInterval(this.progressTimer);
    }
    this.progressTimer = setInterval(() => {
      if (this.playState === 'playing' && !this.isSeeking) {
        try {
          this.currentPosition = loginhar.videoDecoderGetPosition();
          this.duration = loginhar.videoDecoderGetDuration();
        } catch (e) {
          console.error('获取进度失败: ' + JSON.stringify(e));
        }
      }
    }, 200);
  }

  // 停止进度更新定时器
  private stopProgressTimer() {
    if (this.progressTimer !== -1) {
      clearInterval(this.progressTimer);
      this.progressTimer = -1;
    }
  }

  aboutToDisappear() {
    this.stopProgressTimer();
    if (this.seekTimer !== -1) {
      clearTimeout(this.seekTimer);
      this.seekTimer = -1;
    }
    try {
      loginhar.videoDecoderStop();
    } catch (e) {
      console.error('停止播放器失败: ' + JSON.stringify(e));
    }
  }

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

      // 进度条区域
      Column() {
        Row() {
          Text(this.formatTime(this.currentPosition))
            .fontSize(12)
            .fontColor('#666666')

          Slider({
            value: this.currentPosition,
            min: 0,
            max: this.duration > 0 ? this.duration : 100,
            step: 1000
          })
            .width('100%')
            .layoutWeight(1)
            .margin({ left: 8, right: 8 })
            .trackColor('#E0E0E0')
            .selectedColor('#FF6B00')
            .trackThickness(4)
            .onChange((value: number, mode: SliderChangeMode) => {
              if (mode === SliderChangeMode.Begin) {
                // 开始拖拽
                this.isSeeking = true;
              } else if (mode === SliderChangeMode.Moving) {
                // 拖拽中，只更新 UI
                this.currentPosition = value;
              } else if (mode === SliderChangeMode.End) {
                // 拖拽结束，延迟执行 seek
                this.currentPosition = value;
                this.scheduleSeek(value);
              }
            })

          Text(this.formatTime(this.duration))
            .fontSize(12)
            .fontColor('#666666')
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      }
      .width('100%')

      // 控制按钮行
      Row() {
        Button(this.playState === 'idle' ? '播放' : this.playState === 'playing' ? '暂停' : '继续')
          .onClick(() => {
            console.info('按钮点击 - playState=' + this.playState);

            if (this.playState === 'idle') {
              // 开始播放
              console.info('准备播放 - surfaceId=' + this.surfaceId);
              if (!this.surfaceId || this.surfaceId === '') {
                this.status = '错误：XComponent 未就绪';
                console.error('surfaceId为空，XComponent未就绪');
                return;
              }

              console.info('调用 videoDecoderStart(uri=' + this.testUri + ', surfaceId=' + this.surfaceId + ')');
              try {
                // 设置进度回调
                loginhar.videoDecoderSetProgressCallback((durationMs: number, positionMs: number) => {
                  if (!this.isSeeking) {
                    this.duration = durationMs;
                    this.currentPosition = positionMs;
                  }
                });

                const result = loginhar.videoDecoderStart(this.testUri, this.surfaceId);
                this.playState = 'playing';
                this.status = `播放中: ${result}`;
                this.startProgressTimer();
                console.info('Start结果: ' + result);
              } catch (e) {
                console.error('Start异常: ' + JSON.stringify(e));
                this.status = '错误: ' + e;
              }
            } else if (this.playState === 'playing') {
              // 暂停播放
              console.info('调用 videoDecoderPause()');
              const result = loginhar.videoDecoderPause();
              this.playState = 'paused';
              this.status = `已暂停: ${result}`;
              console.info('Pause结果: ' + result);
            } else if (this.playState === 'paused') {
              // 恢复播放
              console.info('调用 videoDecoderResume()');
              const result = loginhar.videoDecoderResume();
              this.playState = 'playing';
              this.status = `继续播放: ${result}`;
              console.info('Resume结果: ' + result);
            }
          })
          .fontSize(14)
          .margin({ left: 8 })

        Button('停止')
          .onClick(() => {
            console.info('调用 videoDecoderStop()');
            this.stopProgressTimer();
            const result = loginhar.videoDecoderStop();
            this.playState = 'idle';
            this.currentPosition = 0;
            this.duration = 0;
            this.status = `已停止: ${result}`;
            console.info('Stop结果: ' + result);
          })
          .fontSize(14)
          .margin({ left: 8 })
          .enabled(this.playState !== 'idle')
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
