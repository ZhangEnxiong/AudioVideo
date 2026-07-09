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

// 音视频工具类
// 基于鸿蒙 AVDemuxer + AVCodec + OHAudio 的完整播放器
export namespace videoTool {

}

