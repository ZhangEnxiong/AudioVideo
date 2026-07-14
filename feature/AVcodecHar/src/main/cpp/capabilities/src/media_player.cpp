#include "../include/media_player.h"
#include <hilog/log.h>

#undef LOG_TAG
#define LOG_TAG "MediaPlayer"
#define LOGI(...) OH_LOG_Print(LOG_APP, LOG_INFO, 0xFF00, LOG_TAG, __VA_ARGS__)
#define LOGE(...) OH_LOG_Print(LOG_APP, LOG_ERROR, 0xFF00, LOG_TAG, __VA_ARGS__)

// 全局单例
static MediaPlayer *g_mediaPlayerInstance = nullptr;

MediaPlayer* MediaPlayer::GetInstance() {
    if (!g_mediaPlayerInstance) {
        g_mediaPlayerInstance = new MediaPlayer();
    }
    return g_mediaPlayerInstance;
}

void MediaPlayer::DestroyInstance() {
    if (g_mediaPlayerInstance) {
        g_mediaPlayerInstance->Stop();
        delete g_mediaPlayerInstance;
        g_mediaPlayerInstance = nullptr;
    }
}

MediaPlayer::~MediaPlayer() {
    Stop();
}

void MediaPlayer::Start(const char *uri, void *window) {
    LOGI("MediaPlayer 启动：uri=%s", uri);

    // 1. 创建视频解码器
    videoDecoder_ = std::make_unique<VideoDecoder>();

    // 2. 创建音频播放器
    audioPlayer_ = std::make_unique<AudioPlayer>();

    // 3. 创建同步引擎
    syncEngine_ = std::make_unique<AudioSyncEngine>();

    // 4. 构建统一的进度回调
    auto unifiedCallback = [this](int64_t durationMs, int64_t positionMs) {
        if (!this->progressCallback_) return;

        int64_t audioPos = 0;
        if (this->audioPlayer_ && this->audioPlayer_->HasAudioTrack()) {
            audioPos = this->audioPlayer_->GetCurrentPositionMs();
        }

        this->progressCallback_(durationMs, positionMs, this->audioPlayer_->HasAudioTrack(), audioPos);
    };

    // 5. 启动视频解码
    videoDecoder_->SetProgressCallback(unifiedCallback);
    videoDecoder_->Start(uri, static_cast<OHNativeWindow*>(window));

    // 6. 启动音频播放
    audioPlayer_->Start(uri, window, unifiedCallback);

    LOGI("MediaPlayer 启动完成，hasAudio=%d", audioPlayer_->HasAudioTrack() ? 1 : 0);
}

void MediaPlayer::Pause() {
    LOGI("MediaPlayer 暂停");
    if (videoDecoder_) videoDecoder_->Pause();
    if (audioPlayer_) audioPlayer_->Pause();
}

void MediaPlayer::Resume() {
    LOGI("MediaPlayer 恢复");
    if (videoDecoder_) videoDecoder_->Resume();
    if (audioPlayer_) audioPlayer_->Resume();
}

void MediaPlayer::Seek(int64_t positionMs) {
    LOGI("MediaPlayer 寻址到：%lld ms", (long long)positionMs);
    if (syncEngine_) syncEngine_->Reset();
    if (videoDecoder_) videoDecoder_->Seek(positionMs);
    if (audioPlayer_) audioPlayer_->Seek(positionMs);
}

void MediaPlayer::Stop() {
    LOGI("MediaPlayer 停止");
    if (videoDecoder_) {
        videoDecoder_->Stop();
        videoDecoder_.reset();
    }
    if (audioPlayer_) {
        audioPlayer_->Stop();
        audioPlayer_.reset();
    }
    if (syncEngine_) syncEngine_->Reset();
}

int64_t MediaPlayer::GetDurationMs() const {
    if (videoDecoder_) return videoDecoder_->GetDurationMs();
    if (audioPlayer_) return audioPlayer_->GetDurationMs();
    return 0;
}

int64_t MediaPlayer::GetCurrentPositionMs() const {
    if (videoDecoder_) return videoDecoder_->GetCurrentPositionMs();
    if (audioPlayer_) return audioPlayer_->GetCurrentPositionMs();
    return 0;
}

bool MediaPlayer::HasAudio() const {
    return audioPlayer_ && audioPlayer_->HasAudioTrack();
}

void MediaPlayer::SetProgressCallback(UnifiedProgressCallback cb) {
    progressCallback_ = std::move(cb);
}

int32_t MediaPlayer::GetVideoTrackIndex() const {
    // VideoDecoder 不暴露 trackIndex，返回 -1
    return -1;
}

int32_t MediaPlayer::GetAudioTrackIndex() const {
    return (audioPlayer_) ? audioPlayer_->GetAudioTrackIndex() : -1;
}
