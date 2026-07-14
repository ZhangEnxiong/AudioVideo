#ifndef MEDIA_PLAYER_H
#define MEDIA_PLAYER_H

#include "video_decoder.h"
#include "audio_player.h"
#include "audio_sync_engine.h"
#include <memory>

// MediaPlayer 统一协调器
// 组合 VideoDecoder + AudioPlayer + AudioSyncEngine，统一管理音视频生命周期
// 与现有 VideoDecoder 独立，不修改任何现有代码

class MediaPlayer {
public:
    static MediaPlayer* GetInstance();
    static void DestroyInstance();

    // 统一启动：同时初始化视频解码器和音频播放器
    // uri: 媒体文件 URI（HTTP）
    // window: 视频渲染 Surface
    void Start(const char *uri, void *window);

    void Pause();
    void Resume();
    void Seek(int64_t positionMs);
    void Stop();

    int64_t GetDurationMs() const;
    int64_t GetCurrentPositionMs() const;

    // 查询是否有音频轨道
    bool HasAudio() const;

    // 设置进度回调（统一回调，同时传入音视频位置）
    using UnifiedProgressCallback = std::function<void(int64_t durationMs, int64_t positionMs,
                                                        bool hasAudio, int64_t audioPositionMs)>;
    void SetProgressCallback(UnifiedProgressCallback cb);

    // 获取轨道信息
    int32_t GetVideoTrackIndex() const;
    int32_t GetAudioTrackIndex() const;

private:
    MediaPlayer() = default;
    ~MediaPlayer();

    // 禁止拷贝
    MediaPlayer(const MediaPlayer&) = delete;
    MediaPlayer& operator=(const MediaPlayer&) = delete;

    std::unique_ptr<VideoDecoder> videoDecoder_;
    std::unique_ptr<AudioPlayer> audioPlayer_;
    std::unique_ptr<AudioSyncEngine> syncEngine_;

    UnifiedProgressCallback progressCallback_;
};

#endif // MEDIA_PLAYER_H
