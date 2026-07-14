#ifndef AUDIO_PLAYER_H
#define AUDIO_PLAYER_H

#include <multimedia/player_framework/native_avcodec_base.h>
#include <multimedia/player_framework/native_avcodec_videodecoder.h>
#include <multimedia/player_framework/native_avcodec_audiodecoder.h>
#include <multimedia/player_framework/native_avdemuxer.h>
#include <multimedia/player_framework/native_avsource.h>
#include <multimedia/player_framework/native_avbuffer.h>
#include <ohaudio/native_audiorenderer.h>
#include <functional>
#include <thread>
#include <atomic>
#include <chrono>
#include <queue>
#include <mutex>
#include <condition_variable>
#include <vector>

// 进度回调类型
using ProgressCallback = std::function<void(int64_t durationMs, int64_t positionMs)>;

// 音频输入缓冲区信息
struct AudioInputBufferInfo {
    uint32_t index;
    OH_AVBuffer *buffer;
};

// PCM数据缓冲区
struct PCMBufferData {
    std::vector<uint8_t> data;
    int64_t pts;  // 时间戳
};

// 音频播放器
// 负责：音频轨道选择 -> 解复用 -> 硬解码 -> PCM -> AudioRenderer 输出
class AudioPlayer {
public:
    AudioPlayer();
    ~AudioPlayer();

    // 启动音频播放
    // uri: 媒体文件 URI（HTTP）
    // window: 可选参数，音频不需要 window，保留用于统一接口
    // progressCb: 进度回调
    void Start(const char *uri, void *window, ProgressCallback progressCb);

    void Pause();
    void Resume();
    void Seek(int64_t positionMs);
    void Stop();

    int64_t GetDurationMs() const;
    int64_t GetCurrentPositionMs() const;

    // 获取音频轨道信息
    int32_t GetAudioTrackIndex() const { return audioTrackIndex_; }
    int32_t GetSampleRate() const { return sampleRate_; }
    int32_t GetChannelCount() const { return channels_; }
    bool HasAudioTrack() const { return audioTrackIndex_ >= 0; }

private:
    // ---- OH_AVCodec 回调（静态，AudioDecoder使用OH_AVMemory） ----
    static void OnNeedInputBuffer(OH_AVCodec *codec, uint32_t index, OH_AVMemory *data, void *userData);
    static void OnNewOutputBuffer(OH_AVCodec *codec, uint32_t index, OH_AVMemory *data, OH_AVCodecBufferAttr *attr, void *userData);
    static void OnError(OH_AVCodec *codec, int32_t errorCode, void *userData);
    static void OnStreamChanged(OH_AVCodec *codec, OH_AVFormat *format, void *userData);

    // ---- AudioRenderer 回调 ----
    static OH_AudioData_Callback_Result OnWriteData(OH_AudioRenderer* renderer, void* userData, void* buffer, int32_t length);

    // 成员变量
    OH_AVSource *source_ = nullptr;
    OH_AVDemuxer *demuxer_ = nullptr;
    OH_AVCodec *audioDecoder_ = nullptr;
    OH_AudioRenderer *renderer_ = nullptr;  // 音频渲染器
    int32_t audioTrackIndex_ = -1;

    // 不再需要解码线程 - AudioDecoder使用回调机制
    std::atomic<bool> isRunning_{false};
    std::atomic<bool> isPaused_{false};

    int64_t durationUs_ = 0;
    std::atomic<int64_t> currentPositionUs_{0};

    ProgressCallback progressCallback_;

    // 音频格式信息
    int32_t sampleRate_ = 48000;
    int32_t channels_ = 2;
    int32_t bitsPerSample_ = 16;
    int32_t audioCodecId_ = -1;

    // PCM 数据队列（用于解码器输出到AudioRenderer播放）
    std::queue<PCMBufferData> pcmQueue_;
    std::mutex pcmQueueMutex_;
    std::condition_variable pcmQueueCond_;
    static const size_t MAX_PCM_QUEUE_SIZE = 20;  // 最多缓存20帧PCM数据

    void NotifyProgress();
};

#endif // AUDIO_PLAYER_H
