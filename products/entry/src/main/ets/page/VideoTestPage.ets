import { media } from '@kit.MediaKit';
import { BusinessError } from '@kit.BasicServicesKit';

// 播放器状态模型
interface PlayerState {
  isPlaying: boolean;   // 是否正在播放
  isPaused: boolean;    // 是否处于暂停状态
  isStopped: boolean;   // 是否处于停止状态
  isReady: boolean;     // 播放器是否已准备就绪（prepared）
  currentTime: number;  // 当前播放位置（毫秒）
  duration: number;     // 总时长（毫秒）
  isSeeking: boolean;   // 是否正在拖拽进度条
}

@Entry
@Component
struct VideoTestPage {
  @State player: PlayerState = {
    isPlaying: false,
    isPaused: false,
    isStopped: false,
    isReady: false,
    currentTime: 0,
    duration: 0,
    isSeeking: false
  };

  private xComponentCtrl: XComponentController = new XComponentController();
  private avPlayer: media.AVPlayer | null = null;
  private surfaceId: string = '';
  // 标记停止后是否需要重新播放
  private needReplay: boolean = false;
  // 测试视频地址
  private testUri: string =
    'https://v2.cri.cn/211ef3d1-0e43-4c9a-8485-a5d9006de6cd/286401a0-4e98-4bfb-bde8-38b2e8cb7a51/video/9116be94-2ce2-43b8-8f52-c796cb679685.mp4';

  // 格式化时间，将毫秒转为 mm:ss 格式
  private formatTime(ms: number): string {
    const totalSec: number = Math.floor(ms / 1000);
    const min: number = Math.floor(totalSec / 60);
    const sec: number = totalSec % 60;
    return `${min.toString().padStart(2, '0')}:${sec.toString().padStart(2, '0')}`;
  }

  // 注册 AVPlayer 回调
  private setPlayerCallback(): void {
    if (!this.avPlayer) {
      return;
    }

    // 错误回调，出错时调用 reset 重置
    this.avPlayer.on('error', (err: BusinessError) => {
      console.error(`AVPlayer error, code: ${err.code}, message: ${err.message}`);
    });

    // 状态机变化回调，核心驱动逻辑
    this.avPlayer.on('stateChange', async (state: string, reason: media.StateChangeReason) => {
      switch (state) {
        case 'idle':
          // reset 后进入 idle，若需要重新播放则设置 url
          console.info('AVPlayer state: idle');
          if (this.needReplay && this.avPlayer) {
            this.needReplay = false;
            this.avPlayer.url = this.testUri;
          }
          break;
        case 'initialized':
          // 设置 url 后进入 initialized，此时设置 surfaceId 并 prepare
          console.info('AVPlayer state: initialized');
          if (this.avPlayer) {
            this.avPlayer.surfaceId = this.surfaceId;
            this.avPlayer.prepare();
          }
          break;
        case 'prepared':
          // prepare 完成，可获取 duration，允许播放
          console.info('AVPlayer state: prepared');
          if (this.avPlayer) {
            this.player.duration = this.avPlayer.duration;
            this.player.isReady = true;
            this.player.isStopped = false;
          }
          break;
        case 'playing':
          console.info('AVPlayer state: playing');
          this.player.isPlaying = true;
          this.player.isPaused = false;
          this.player.isStopped = false;
          break;
        case 'paused':
          console.info('AVPlayer state: paused');
          this.player.isPlaying = false;
          this.player.isPaused = true;
          break;
        case 'stopped':
          // stop 后进入 stopped，需 reset 才能重新播放
          console.info('AVPlayer state: stopped');
          this.player.isPlaying = false;
          this.player.isPaused = false;
          this.player.isStopped = true;
          this.player.isReady = false;
          this.player.currentTime = 0;
          break;
        case 'released':
          console.info('AVPlayer state: released');
          break;
        default:
          break;
      }
    });

    // 播放进度更新回调
    this.avPlayer.on('timeUpdate', (time: number) => {
      if (!this.player.isSeeking) {
        this.player.currentTime = time;
      }
    });

    // seek 完成回调
    this.avPlayer.on('seekDone', (seekDoneTime: number) => {
      console.info(`AVPlayer seek done, time: ${seekDoneTime}`);
    });
  }

  // 初始化播放器（异步创建 AVPlayer 实例并注册回调）
  private async initPlayer(): Promise<void> {
    try {
      this.avPlayer = await media.createAVPlayer();
      this.setPlayerCallback();
      // 若 surfaceId 已就绪，设置播放源触发状态机流转
      if (this.surfaceId && this.avPlayer) {
        this.avPlayer.url = this.testUri;
      }
    } catch (e) {
      console.error(`Create AVPlayer failed: ${e}`);
    }
  }

  // 释放播放器资源
  private async releasePlayer(): Promise<void> {
    if (this.avPlayer) {
      try {
        // 取消所有回调注册
        this.avPlayer.off('error');
        this.avPlayer.off('stateChange');
        this.avPlayer.off('timeUpdate');
        this.avPlayer.off('seekDone');
        // 销毁实例
        this.avPlayer.release();
      } catch (e) {
        console.error(`Release AVPlayer failed: ${e}`);
      }
      this.avPlayer = null;
    }
    this.player.isPlaying = false;
    this.player.isPaused = false;
    this.player.isStopped = false;
    this.player.isReady = false;
    this.player.currentTime = 0;
    this.player.duration = 0;
  }

  // 播放（首次播放或从 prepared 状态开始）
  private play(): void {
    if (!this.avPlayer || !this.player.isReady) {
      console.error('AVPlayer not ready');
      return;
    }
    this.avPlayer.play();
  }

  // 暂停
  private pause(): void {
    if (!this.avPlayer) {
      return;
    }
    this.avPlayer.pause();
  }

  // 继续（从 paused 状态恢复播放）
  private resume(): void {
    if (!this.avPlayer) {
      return;
    }
    this.avPlayer.play();
  }

  // 停止（调用 stop 后需 reset 才能重新播放）
  private stop(): void {
    if (!this.avPlayer) {
      return;
    }
    this.avPlayer.stop();
  }

  // 重新播放（stop 后点击播放按钮触发：reset → idle → 重新设置 url → prepared → play）
  private replay(): void {
    if (!this.avPlayer) {
      return;
    }
    this.needReplay = true;
    this.avPlayer.reset();
  }

  // 跳转到指定位置
  private seekTo(positionMs: number): void {
    if (!this.avPlayer) {
      return;
    }
    // SEEK_PREV_SYNC 表示跳转到指定时间前最近的关键帧
    this.avPlayer.seek(positionMs, media.SeekMode.SEEK_PREV_SYNC);
  }

  // 统一的播放/暂停/继续控制
  private togglePlay(): void {
    if (this.player.isPlaying) {
      // 正在播放 → 暂停
      this.pause();
    } else if (this.player.isPaused) {
      // 暂停状态 → 继续播放
      this.resume();
    } else if (this.player.isStopped) {
      // 停止状态 → 重新播放
      this.replay();
    } else if (this.player.isReady) {
      // 已准备就绪 → 开始播放
      this.play();
    }
  }

  aboutToAppear(): void {
    this.initPlayer();
  }

  aboutToDisappear(): void {
    this.releasePlayer();
  }

  build() {
    Column({ space: 12 }) {
      // 视频渲染区
      XComponent({
        id: 'videoPlayer',
        type: 'surface',
        controller: this.xComponentCtrl
      })
        .width('100%')
        .height(260)
        .backgroundColor(Color.Black)
        .onLoad(() => {
          // XComponent 加载完成后获取 surfaceId
          this.surfaceId = this.xComponentCtrl.getXComponentSurfaceId();
          console.info(`XComponent loaded, surfaceId: ${this.surfaceId}`);
          // 若 AVPlayer 已创建，设置播放源触发状态机流转
          if (this.avPlayer && this.surfaceId) {
            this.avPlayer.url = this.testUri;
          }
        })
        .onDestroy(() => {
          console.info('XComponent destroyed');
        })

      // 进度条区域
      Row() {
        Text(this.formatTime(this.player.currentTime))
          .fontSize(12)
          .fontColor('#888888')
          .width(44)

        Slider({
          value: this.player.currentTime,
          min: 0,
          max: this.player.duration > 0 ? this.player.duration : 1,
          style: SliderStyle.OutSet
        })
          .layoutWeight(1)
          .trackColor('#E0E0E0')
          .selectedColor('#007DFF')
          .blockColor('#007DFF')
          .trackThickness(4)
          .onChange((value: number, mode: SliderChangeMode) => {
            switch (mode) {
              case SliderChangeMode.Begin:
                // 开始拖拽，标记正在 seek，暂停 timeUpdate 更新
                this.player.isSeeking = true;
                break;
              case SliderChangeMode.Moving:
                // 拖拽中，实时更新显示时间
                this.player.currentTime = value;
                break;
              case SliderChangeMode.End:
              case SliderChangeMode.Click:
                // 拖拽结束或点击，执行跳转
                this.player.currentTime = value;
                this.player.isSeeking = false;
                this.seekTo(value);
                break;
              default:
                break;
            }
          })

        Text(this.formatTime(this.player.duration))
          .fontSize(12)
          .fontColor('#888888')
          .textAlign(TextAlign.End)
          .width(44)
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      // 控制按钮区域
      Row() {
        // 播放/暂停/继续按钮，根据状态动态显示文本
        Button(this.player.isPlaying ? '暂停' : (this.player.isPaused ? '继续' : '播放'))
          .fontSize(14)
          .enabled(this.player.isReady || this.player.isPaused || this.player.isStopped)
          .onClick(() => this.togglePlay())

        // 停止按钮
        Button('停止')
          .fontSize(14)
          .margin({ left: 12 })
          .enabled(this.player.isPlaying || this.player.isPaused)
          .onClick(() => this.stop())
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
