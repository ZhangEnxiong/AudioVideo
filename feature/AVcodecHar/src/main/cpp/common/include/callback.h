#ifndef LOGINHar_CALLBACK_H
#define LOGINHar_CALLBACK_H

#include <cstdint>
#include <cstdio>
#include <cstring>
#include <unistd.h>

//  回调数据结构 

// 回调类型枚举
enum CallbackType {
    CALLBACK_PROGRESS,    // 进度回调
    CALLBACK_ERROR,       // 错误回调
    CALLBACK_RESULT,      // 结果回调
    CALLBACK_FRAME        // 帧数据回调
};

// 回调事件结构体
struct CallbackData {
    CallbackType type;
    int32_t code;
    int32_t requestId;
    double value;
    int32_t intValue;
    const uint8_t* data;
    uint32_t dataSize;
};

//  视频信息 

// 视频信息结构体
struct VideoInfo {
    int64_t durationMs;     // 时长（毫秒）
    int32_t width;          // 视频宽度
    int32_t height;         // 视频高度
    int64_t bitRate;        // 码率（bps）
    int32_t videoCodecId;   // 视频编码 ID
    int32_t audioCodecId;   // 音频编码 ID（无音频时为 -1）
    int32_t sampleRate;     // 采样率（Hz）
    int32_t channelCount;   // 声道数
    int32_t videoStreamIdx; // 视频流索引
    int32_t audioStreamIdx; // 音频流索引
};

//  资源管理 

// 解码器上下文封装
// 管理 AVDemuxer/AVCodec/OHAudio 的生命周期
struct DecodeContext {
    FILE* fileHandle;       // 文件句柄
    int32_t fileDescriptor; // 原始文件描述符
    uint64_t surfaceId;     // 渲染 Surface ID（来自 ArkTS）

    // ---- AVDemuxer 相关 ----
    void* demuxer;          // AVDemuxer* (鸿蒙 AVDemuxer)
    void* muxerSource;      // MuxerSource* (底层数据源)

    // ---- 视频解码相关 ----
    void* videoCodecCtx;    // AVCodecContext* (软解)
    void* videoDecoder;     // AVDecoder* (硬解)
    int32_t videoStreamIdx; // 视频流索引
    int32_t videoWidth;     // 视频宽
    int32_t videoHeight;    // 视频高
    bool videoHardDecode;   // 是否使用硬解

    // ---- 音频解码相关 ----
    void* audioCodecCtx;    // AVCodecContext*
    int32_t audioStreamIdx; // 音频流索引（-1 表示无音频）
    int32_t audioSampleRate;// 采样率
    int32_t audioChannels;  // 声道数
    int32_t audioBitsPerSample; // 位深

    // ---- 播放状态 ----
    bool isPlaying;
    bool isSeeking;
    int64_t currentPositionMs; // 当前播放位置（毫秒）

    DecodeContext()
        : fileHandle(nullptr), fileDescriptor(-1), surfaceId(0),
          demuxer(nullptr), muxerSource(nullptr),
          videoCodecCtx(nullptr), videoDecoder(nullptr),
          videoStreamIdx(-1), videoWidth(0), videoHeight(0), videoHardDecode(true),
          audioCodecCtx(nullptr), audioStreamIdx(-1),
          audioSampleRate(0), audioChannels(0), audioBitsPerSample(0),
          isPlaying(false), isSeeking(false), currentPositionMs(0) {}
};

//  FD 传递工具 

inline int safe_dup(int fd) {
    int duplicatedFd = dup(fd);
    if (duplicatedFd < 0) {
        return -1;
    }
    return duplicatedFd;
}

inline void safe_close(int fd) {
    if (fd >= 0) {
        ::close(fd);
    }
}

// 从文件描述符创建 FILE* 句柄
inline FILE* CreateFileFromFd(int32_t fd) {
    int duplicatedFd = safe_dup(fd);
    if (duplicatedFd < 0) {
        return nullptr;
    }
    FILE* file = fdopen(duplicatedFd, "rb");
    if (!file) {
        safe_close(duplicatedFd);
        return nullptr;
    }
    return file;
}

inline void CloseFileFromFd(FILE* file, int32_t fd) {
    if (file) {
        fclose(file);
    }
    safe_close(fd);
}

#endif // LOGINHar_CALLBACK_H
