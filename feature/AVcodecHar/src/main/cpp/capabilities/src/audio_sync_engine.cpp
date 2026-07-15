
#include "../include/audio_sync_engine.h"

AudioSyncEngine::AudioSyncEngine() {}

void AudioSyncEngine::OnProgress(int64_t videoPositionMs, int64_t audioPositionMs) {
    audioClockUs_.store(audioPositionMs * 1000, std::memory_order_relaxed);
    videoClockUs_.store(videoPositionMs * 1000, std::memory_order_relaxed);

    int64_t drift = audioClockUs_.load() - videoClockUs_.load();

    if (drift > SYNC_THRESHOLD_US) {
        // 视频落后音频超过 50ms，需要丢帧追赶
        currentAdjustment_ = Adjustment::DROP_FRAMES;
    } else if (drift < REPEAT_THRESHOLD_US) {
        // 视频超前音频超过 30ms，需要重复帧等待
        currentAdjustment_ = Adjustment::REPEAT_FRAME;
    } else {
        currentAdjustment_ = Adjustment::NORMAL;
    }
}

AudioSyncEngine::Adjustment AudioSyncEngine::GetVideoAdjustment() const {
    std::lock_guard<std::mutex> lock(mutex_);
    return currentAdjustment_;
}

void AudioSyncEngine::Reset() {
    audioClockUs_.store(0, std::memory_order_relaxed);
    videoClockUs_.store(0, std::memory_order_relaxed);
    currentAdjustment_ = Adjustment::NORMAL;
}

int64_t AudioSyncEngine::GetAudioClockMs() const {
    return audioClockUs_.load() / 1000;
}

int64_t AudioSyncEngine::GetVideoClockMs() const {
    return videoClockUs_.load() / 1000;
}
