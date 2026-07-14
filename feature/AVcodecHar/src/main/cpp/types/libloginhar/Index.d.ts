// 桥接 NAPI 原生模块 libloginhar.so，供 ArkTS 侧 import 使用

// ==================== VideoDecoder API（原有，向后兼容）====================

// todo 视频播放测试
// todo 健康检查：构造 -> Stop() -> 析构，验证 VideoDecoder 类基本可用
export function videoDecoderHealthCheck(): string;

// todo 完整播放测试：创建 VideoDecoder -> Start(uri) -> Stop()
export function videoDecoderTestStartStop(uri: string, surfaceId: number): string;

// todo 启动视频播放（长期运行，不自动 Stop）
// surfaceId 支持 number 或 string 类型（string 避免大整数精度损失）
export function videoDecoderStart(uri: string, surfaceId?: number | string): string;

// todo 暂停视频播放（不释放资源，可恢复）
export function videoDecoderPause(): string;

// todo 恢复视频播放（从暂停位置继续）
export function videoDecoderResume(): string;

// todo 停止并释放视频播放器
export function videoDecoderStop(): string;

// todo 获取视频总时长（毫秒）
export function videoDecoderGetDuration(): number;

// todo 获取当前播放位置（毫秒）
export function videoDecoderGetPosition(): number;

// todo 跳转到指定位置（毫秒）
export function videoDecoderSeek(positionMs: number): string;

// todo 设置进度回调（参数：总时长毫秒，当前位置毫秒）
export function videoDecoderSetProgressCallback(callback: (durationMs: number, positionMs: number) => void): string;

// ==================== MediaPlayer API（音视频统一播放）====================

// MediaPlayer 进度回调类型
export type MediaPlayerProgressCallback = (
  durationMs: number,
  positionMs: number,
  hasAudio: boolean,
  audioPositionMs: number
) => void;

// 启动 MediaPlayer（同时播放视频和音频）
export function mediaPlayerStart(uri: string, surfaceId: string): string;

// 暂停 MediaPlayer
export function mediaPlayerPause(): string;

// 恢复 MediaPlayer
export function mediaPlayerResume(): string;

// 停止并释放 MediaPlayer
export function mediaPlayerStop(): string;

// 获取媒体总时长（毫秒）
export function mediaPlayerGetDuration(): number;

// 获取当前位置（毫秒）
export function mediaPlayerGetPosition(): number;

// 跳转到指定位置（毫秒）
export function mediaPlayerSeek(positionMs: number): string;

// 查询媒体是否包含音频轨道
export function mediaPlayerHasAudio(): boolean;

// 设置进度回调
export function mediaPlayerSetProgressCallback(callback: MediaPlayerProgressCallback): string;
