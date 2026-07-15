#ifndef AUDIO_SYNC_ENGINE_H
#define AUDIO_SYNC_ENGINE_H

#include <atomic>
#include <chrono>
#include <mutex>

// 音视频同步引擎
// 策略：以音频为时钟主（audio clock master），视频跟随音频同步
// 当视频落后音频超过阈值时，提示丢帧；当视频超前音频超过阈值时，提示重复帧

class AudioSyncEngine {
public:
    enum class Adjustment { NORMAL, DROP_FRAMES, REPEAT_FRAME };

    AudioSyncEngine();
    ~AudioSyncEngine() = default;

    // 每次进度回调时调用，传入当前音视频位置（毫秒）
    void OnProgress(int64_t videoPositionMs, int64_t audioPositionMs); 

    // 获取当前视频调整建议
    Adjustment GetVideoAdjustment() const;

    // Seek 或停止/开始时重置同步状态
    void Reset();

    // 获取音频时钟（毫秒）
    int64_t GetAudioClockMs() const;

    // 获取视频时钟（毫秒）
    int64_t GetVideoClockMs() const;

private:
    std::atomic<int64_t> audioClockUs_{0};
    std::atomic<int64_t> videoClockUs_{0};

    // 同步阈值（微秒）
    static constexpr int64_t SYNC_THRESHOLD_US = 50000;   // 50ms
    static constexpr int64_t REPEAT_THRESHOLD_US = -30000; // 视频落后 30ms

    mutable std::mutex mutex_;
    Adjustment currentAdjustment_ = Adjustment::NORMAL;
};

#endif // AUDIO_SYNC_ENGINE_H
