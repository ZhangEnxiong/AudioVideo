import loginhar from 'libloginhar.so';

// MediaPlayer 进度回调类型
export type MediaPlayerProgressCallback = (
  durationMs: number,
  positionMs: number,
  hasAudio: boolean,
  audioPositionMs: number
) => void;

// MediaPlayer ArkTS 封装类
// 对外暴露统一的音视频播放接口
export class MediaPlayer {
  private surfaceId: string = '';
  private isPlaying: boolean = false;

  /**
   * 启动播放
   * @param uri 媒体文件 URI（HTTP）
   * @param surfaceId XComponent surfaceId
   */
  async start(uri: string, surfaceId: string): Promise<string> {
    this.surfaceId = surfaceId;
    this.isPlaying = true;
    return await loginhar.mediaPlayerStart(uri, surfaceId);
  }

  pause(): string {
    this.isPlaying = false;
    return loginhar.mediaPlayerPause();
  }

  resume(): string {
    this.isPlaying = true;
    return loginhar.mediaPlayerResume();
  }

  stop(): string {
    this.isPlaying = false;
    return loginhar.mediaPlayerStop();
  }

  seek(positionMs: number): string {
    return loginhar.mediaPlayerSeek(positionMs);
  }

  getDuration(): number {
    return loginhar.mediaPlayerGetDuration();
  }

  getPosition(): number {
    return loginhar.mediaPlayerGetPosition();
  }

  hasAudio(): boolean {
    return loginhar.mediaPlayerHasAudio();
  }

  setProgressCallback(callback: MediaPlayerProgressCallback): string {
    return loginhar.mediaPlayerSetProgressCallback(callback);
  }
}
