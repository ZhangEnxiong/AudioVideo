#ifndef VIDEO_DECODER_H
#define VIDEO_DECODER_H
#include <multimedia/player_framework/native_avcodec_videodecoder.h>
#include <multimedia/player_framework/native_avcodec_base.h>
#include <multimedia/player_framework/native_avcapability.h>
#include <multimedia/player_framework/native_avdemuxer.h>
#include <multimedia/player_framework/native_avsource.h>
#include <native_window/external_window.h>
#include <functional>
#include <thread>
#include <atomic>
#include <chrono>

// todo 进度回调类型：参数为 (总时长ms, 当前进度ms)
using ProgressCallback = std::function<void(int64_t durationMs, int64_t positionMs)>;
// todo 视频解码器 Demo流程: HTTP URI -> AVSource -> AVDemuxer -> AVCodec(Surface模式) -> XComponent显示
// todo 视频解码器类：网络视频拉流 → 解封装 → 硬解码 → 界面渲染
class VideoDecoder {
public:
    VideoDecoder() = default;
    ~VideoDecoder();
    // todo 初始化并开始播放（uri 为网络视频 HTTP 地址）
    void Start(const char *uri, OHNativeWindow *window);
    // todo 停止播放
    void Stop();
    // todo 暂停播放
    void Pause();
    // todo 恢复播放
    void Resume();
    // todo 跳转到指定位置（毫秒）
    void Seek(int64_t positionMs);
    // todo 获取视频总时长（毫秒）
    int64_t GetDurationMs() const;
    // todo 获取当前播放位置（毫秒）
    int64_t GetCurrentPositionMs() const;
    // todo 设置进度回调（durationMs, positionMs 均为毫秒）
    void SetProgressCallback(ProgressCallback cb);

private:
    // todo 解码线程函数
    void DecodeLoop();
    OH_AVSource *source_ = nullptr;
    OH_AVDemuxer *demuxer_ = nullptr;
    OH_AVCodec *decoder_ = nullptr;
    OHNativeWindow *window_ = nullptr;
    int32_t videoTrackIndex_ = -1;
    std::thread decodeThread_;
    std::atomic<bool> isRunning_{false};
    std::atomic<bool> isPaused_{false};
    // todo 视频总时长（微秒）
    int64_t durationUs_ = 0; 
    // todo 当前播放位置（微秒）
    std::atomic<int64_t> currentPositionUs_{0}; 
    // todo 进度回调相关
    // todo 进度回调函数
    ProgressCallback progressCallback_;  
    // todo 上次回调时间（节流）
    std::chrono::steady_clock::time_point lastCallbackTime_; 
    // todo 上次通知的时长（用于检测duration变化）
    int64_t lastNotifiedDurationMs_ = 0;                     
    // todo 触发进度回调（内部带200ms节流，duration变化时立即触发）
    void NotifyProgress();
};

#endif 
// todo VIDEO_DECODER_H
