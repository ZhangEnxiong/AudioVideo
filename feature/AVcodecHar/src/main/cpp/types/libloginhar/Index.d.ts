// 视频信息结构
export interface VideoInfo {
  durationMs: number;     // 时长（毫秒）
  width: number;          // 视频宽度
  height: number;         // 视频高度
  bitRate: number;        // 码率（bps）
  videoCodecId: number;   // 视频编码 ID
  audioCodecId: number;   // 音频编码 ID（无音频时为 -1）
  sampleRate: number;     // 采样率（Hz）
  channelCount: number;   // 声道数
  videoStreamIdx: number; // 视频流索引
  audioStreamIdx: number; // 音频流索引
}

// 播放位置信息
export interface PositionInfo {
  positionMs: number;     // 当前位置（毫秒）
}

// 回调类型枚举
export enum CallbackType {
  PROGRESS = 0,
  ERROR = 1,
  RESULT = 2,
  FRAME = 3
}
//  todo    视频播放测试
// todo 健康检查：构造 -> Stop() -> 析构，验证 VideoDecoder 类基本可用：@returns "VideoDecoder OK" 或异常信息
export function videoDecoderHealthCheck(): string;
// todo 完整播放测试：创建 VideoDecoder -> Start(uri) -> Stop()
export function videoDecoderTestStartStop(uri: string, surfaceId: number): string;
// todo 启动视频播放（长期运行，不自动 Stop）
// surfaceId 支持 number 或 string 类型（string 避免大整数精度损失）
export function videoDecoderStart(uri: string, surfaceId?: number | string): string;
// todo 停止并释放视频播放器
export function videoDecoderStop(): string;
// todo 获取视频总时长（毫秒）
export function videoDecoderGetDuration(): number;
// todo 获取当前播放位置（毫秒）
export function videoDecoderGetPosition(): number;
