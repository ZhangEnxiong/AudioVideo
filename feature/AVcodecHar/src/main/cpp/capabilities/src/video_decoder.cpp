#include "../include/video_decoder.h"
#include <hilog/log.h>
#include <multimedia/player_framework/native_avbuffer.h>
#include <multimedia/player_framework/native_avcodec_base.h>
#include <multimedia/player_framework/native_avcodec_videodecoder.h>
#include <string>
#include <queue>
#include <condition_variable>

// todo 日志宏
#undef LOG_TAG
#define LOG_TAG "VideoDecoder"
#define LOGI(...) OH_LOG_Print(LOG_APP, LOG_INFO, 0xFF00, LOG_TAG, __VA_ARGS__)
#define LOGE(...) OH_LOG_Print(LOG_APP, LOG_ERROR, 0xFF00, LOG_TAG, __VA_ARGS__)
//  todo 输入buffer队列（回调 -> 解码线程） 
struct InputBufferInfo {
    uint32_t index;
    OH_AVBuffer *buffer;
};
// todo 用队列 + 锁 + 条件变量做生产者 - 消费者模型
// todo 生产者：解码器回调（给空 buffer）
// todo 消费者：解码线程（填数据、送给解码器）
static std::queue<InputBufferInfo> g_inputQueue;
static std::mutex g_inputMutex;
static std::condition_variable g_inputCond;

// todo 输入buffer可用：放入队列，由解码线程消费； 解码器饿了，要喂数据
static void OnNeedInputBuffer(OH_AVCodec *codec, uint32_t index, OH_AVBuffer *buffer, void *userData) {
    // todo 存的是不同的帧对应不同的buffer
    g_inputQueue.push({index, buffer});
    g_inputCond.notify_one();
}
// todo输出buffer可用：Surface模式直接送显；解码器吐出一帧画面
static void OnNewOutputBuffer(OH_AVCodec *codec, uint32_t index, OH_AVBuffer *buffer, void *userData) {
    if (codec == nullptr || buffer == nullptr) {
        LOGE("新输出缓冲区回调：无效的编解码器或缓冲区");
        return;
    }
    OH_AVErrCode ret = OH_VideoDecoder_RenderOutputBuffer(codec, index);
    if (ret != AV_ERR_OK) {
        LOGE("渲染输出缓冲区操作失败：%{public} d", ret);
    }
}
// todo 错误回调；解码错误
static void OnError(OH_AVCodec *codec, int32_t errorCode, void *userData) {
    LOGE("解码器错误：%{public} d", errorCode);
}
// todo 格式变更回调;视频分辨率/格式变了
static void OnStreamChanged(OH_AVCodec *codec, OH_AVFormat *format, void *userData) { LOGI("流式格式已变更"); }
// todo VideoDecoder 实现
VideoDecoder::~VideoDecoder() { Stop(); }
// todo 开启视频播放功能
void VideoDecoder::Start(const char *uri, OHNativeWindow *window) {
    window_ = window;

    // todo 1. 通过 URI 创建 AVSource（支持 HTTP 渐进式流播放 MP4）创建资源
    source_ = OH_AVSource_CreateWithURI(const_cast<char *>(uri));
    if (!source_) {
        LOGE("无法通过地址 %{public} s 创建音视频源", uri);
        return;
    }
    // todo 基于AVSource资源创建解复用器，可以用于分离媒体数据(如：视频轨道流，音频轨道流，字幕轨道流...)
    demuxer_ = OH_AVDemuxer_CreateWithSource(source_);
    if (!demuxer_) {
        LOGE("无法创建音频视频分离器");
        return;
    }

    // todo 2. OH_AVSource_GetSourceFormat 是获取媒体轨道元数据的关键 API，用于识别轨道类型和获取解码必需信息
    OH_AVFormat *sourceFormat = OH_AVSource_GetSourceFormat(source_);
    // todo 当前轨道个数
    int32_t trackCount = 0;
    // todo 获取当前资源的轨道数量
    OH_AVFormat_GetIntValue(sourceFormat, OH_MD_KEY_TRACK_COUNT, &trackCount);
    // todo 获取视频轨道时长（微秒）,当作AVPlayer中的duration
    OH_AVFormat_GetLongValue(sourceFormat, OH_MD_KEY_DURATION, &durationUs_);

    NotifyProgress();
    OH_AVFormat_Destroy(sourceFormat);
    // todo 获取视频信息
    int32_t width = 0, height = 0;
    // todo 原始 MIME 字符串（如 "video/avc"）
    const char *mimeRaw = nullptr;
    // todo 将 mimeRaw 转换为 C++ 的 std::string，方便字符串操作
    std::string mimeStr;
    // todo videoTrackFormat：指向找到的视频轨道的格式对象（包含 SPS/PPS 等解码必需信息）
    OH_AVFormat *videoTrackFormat = nullptr;
    // todo 创造并配置解码器    
    for (int32_t i = 0; i < trackCount; i++) {
        // todo 用于获取媒体源中指定索引的轨道格式信息
        OH_AVFormat *trackFormat = OH_AVSource_GetTrackFormat(source_, i);
        int32_t trackType = 0;
        // todo 获取轨道类型，1 表示视频轨道
        OH_AVFormat_GetIntValue(trackFormat, OH_MD_KEY_TRACK_TYPE, &trackType);

        if (trackType == MEDIA_TYPE_VID) {
            videoTrackIndex_ = i;
            // todo 获取轨道的 MIME 字符串（如 "video/avc"）
            OH_AVFormat_GetStringValue(trackFormat, OH_MD_KEY_CODEC_MIME, &mimeRaw);
            if (mimeRaw != nullptr) {
                mimeStr = std::string(mimeRaw); // todo 在trackFormat销毁前拷贝mime字符串
            }
            // todo 获取视频轨道的宽度和高度
            OH_AVFormat_GetIntValue(trackFormat, OH_MD_KEY_WIDTH, &width);
            OH_AVFormat_GetIntValue(trackFormat, OH_MD_KEY_HEIGHT, &height);
            LOGI("视频轨道：索引 =%{public} d，媒体类型 =%{public} s，分辨率 %{public} d×%{public} d，时长 =%{public} lld 毫秒", i,
                 mimeStr.c_str(), width, height, (long long)(durationUs_ / 1000));
            // todo 时长就绪，立即回调通知前端
            // todo 保留视频轨道信息
            videoTrackFormat = trackFormat; // todo 保留，Configure时需要SPS/PPS等codec-specific data
            break;
        }
        OH_AVFormat_Destroy(trackFormat);
    }

    if (videoTrackIndex_ < 0 || mimeStr.empty()) {
        LOGE("未找到视频轨道或媒体类型无效");
        if (videoTrackFormat)
            OH_AVFormat_Destroy(videoTrackFormat);
        return;
    }

    // todo 解复用器和解码器：（解复用器用于分离轨道，选择指定的轨道，解码器用于：将选择的轨道进行解码操作）
    // todo OH_AVDemuxer_SelectTrackByID 用于通过轨道 ID 选择指定的轨道。选择后，解复用器（Demuxer）只会从该轨道读取数据
    OH_AVDemuxer_SelectTrackByID(demuxer_, videoTrackIndex_);

    // todo 用于根据 MIME 类型创建视频解码器实例
    decoder_ = OH_VideoDecoder_CreateByMime(mimeStr.c_str());
    if (!decoder_) {
        LOGE("无法为MIME类型创建解码器：%{public}s", mimeStr.c_str());
        if (videoTrackFormat)
            OH_AVFormat_Destroy(videoTrackFormat);
        return;
    }

    // todo OH_AVFormat_SetIntValue 用于向 OH_AVFormat
    // todo 对象中设置整数值。在你的代码中，它用于配置解码参数，如设置解码后的像素格式为 NV12(视频渲染、GPU)
    OH_AVFormat_SetIntValue(videoTrackFormat, OH_MD_KEY_PIXEL_FORMAT, AV_PIXEL_FORMAT_NV12);
    // todo OH_VideoDecoder_Configure
    // todo 用于配置解码器参数。它告诉解码器：输入格式是什么、输出格式是什么、分辨率多少、SPS/PPS
    // todo 等解码必需参数。配置成功后解码器才能正常工作。
    OH_AVErrCode ret = OH_VideoDecoder_Configure(decoder_, videoTrackFormat);
    OH_AVFormat_Destroy(videoTrackFormat); // Configure完成后销毁
    videoTrackFormat = nullptr;
    if (ret != AV_ERR_OK) {
        LOGE("配置失败：%{public} d", ret);
        return;
    }

    // todo 3. 用于将解码器绑定到渲染窗口（Surface）。设置后，解码器解码完成的视频帧会直接渲染到这个 Surface 上显示
    ret = OH_VideoDecoder_SetSurface(decoder_, window_);
    if (ret != AV_ERR_OK) {
        LOGE("设置表面失败：%{public} d", ret);
        return;
    }
    // todo OnNeedInputBuffer:解码器需要输入数据;送入编码数据	
    // todo OnNewOutputBuffer:解码完成一帧;渲染输出帧
    // todo OnError:发生错误；错误处理	    
    OH_AVCodecCallback callback = {OnError, OnStreamChanged, OnNeedInputBuffer, OnNewOutputBuffer};
    ret = OH_VideoDecoder_RegisterCallback(decoder_, callback, this);
    if (ret != AV_ERR_OK) {
        LOGE("注册回调函数失败：%{public} d", ret);
        return;
    }

    // todo 解码器进入就绪阶段
    ret = OH_VideoDecoder_Prepare(decoder_);
    if (ret != AV_ERR_OK) {
        LOGE("准备失败：%{public} d", ret);
        return;
    }


    isRunning_ = true;
    // todo 创建并启动一个新线程来执行视频解码任务
    decodeThread_ = std::thread(&VideoDecoder::DecodeLoop, this);
    ret = OH_VideoDecoder_Start(decoder_);
    if (ret != AV_ERR_OK) {
        LOGE("启动失败：%{public} d", ret);
        isRunning_ = false;
        g_inputCond.notify_all();
        if (decodeThread_.joinable()) {
            decodeThread_.join();
        }
        return;
    }

    LOGI("视频解码器已启动");
}
void VideoDecoder::Pause() {
    if (isRunning_ && !isPaused_) {
        isPaused_ = true;
        LOGI("视频解码器暂停于位置：% lld 毫秒", (long long)GetCurrentPositionMs());
    }
}

void VideoDecoder::Resume() {
    if (isRunning_ && isPaused_) {
        isPaused_ = false;
        g_inputCond.notify_all();
        LOGI("视频解码器从该位置恢复运行：% lld 毫秒", (long long)GetCurrentPositionMs());
    }
}

void VideoDecoder::Seek(int64_t positionMs) {
    if (!demuxer_ || !isRunning_) {
        LOGE("寻址失败：解复用器未就绪或未运行");
        return;
    }

    // 1. 清空全局输入队列，避免 DecodeLoop 处理旧的 buffer
    {
        std::lock_guard<std::mutex> lock(g_inputMutex);
        while (!g_inputQueue.empty()) {
            g_inputQueue.pop();
        }
    }

    // 2. 停止解码器，清空内部缓冲
    if (decoder_) {
        OH_VideoDecoder_Stop(decoder_);
        OH_VideoDecoder_Prepare(decoder_);
        OH_VideoDecoder_Start(decoder_);
    }

    // 3. 移动解复用器到目标位置
    int64_t seekTimeUs = positionMs * 1000;
    OH_AVSeekMode seekMode = SEEK_MODE_CLOSEST_SYNC;
    OH_AVErrCode ret = OH_AVDemuxer_SeekToTime(demuxer_, seekTimeUs, seekMode);
    if (ret != AV_ERR_OK) {
        LOGE("查找失败：%{public} d", ret);
        return;
    }

    // 4. 更新当前位置
    currentPositionUs_.store(seekTimeUs, std::memory_order_relaxed);
    NotifyProgress();

    // 5. 唤醒 DecodeLoop（如果正在等待）
    g_inputCond.notify_all();

    LOGI("定位耗时：% lld 毫秒", (long long)positionMs);
}

void VideoDecoder::Stop() {
    // todo 停止线程
    isRunning_ = false;
    isPaused_ = false;
    currentPositionUs_.store(0, std::memory_order_relaxed);
    lastNotifiedDurationMs_ = 0; // todo 重置时长通知状态，下次播放重新通知
    g_inputCond.notify_all();
    if (decodeThread_.joinable()) {
        decodeThread_.join();
    }
    // todo 清空全局输入队列，防止残留旧buffer指针
    {
        std::lock_guard<std::mutex> lock(g_inputMutex);
        std::queue<InputBufferInfo> emptyQueue;
        std::swap(g_inputQueue, emptyQueue);
    }
    // todo 销毁解码器、解复用器、数据源
    if (decoder_) {
        OH_VideoDecoder_Stop(decoder_);
        OH_VideoDecoder_Destroy(decoder_);
        decoder_ = nullptr;
    }
    if (demuxer_) {
        OH_AVDemuxer_Destroy(demuxer_);
        demuxer_ = nullptr;
    }
    if (source_) {
        OH_AVSource_Destroy(source_);
        source_ = nullptr;
    }
    // todo 释放 NativeWindow
    if (window_) {
        OH_NativeWindow_DestroyNativeWindow(window_);
        window_ = nullptr;
    }
}

void VideoDecoder::DecodeLoop() {
    while (isRunning_) {
        // todo 暂停时等待恢复或停止
        if (isPaused_) {
            std::unique_lock<std::mutex> lock(g_inputMutex);
            g_inputCond.wait(lock, [this]() { return !isPaused_ || !isRunning_; });
            if (!isRunning_)
                break;
        }

        // todo 等待输入buffer可用
        InputBufferInfo bufferInfo;
        {
            std::unique_lock<std::mutex> lock(g_inputMutex);
            g_inputCond.wait(lock, [this]() { return !g_inputQueue.empty() || !isRunning_; });
            if (!isRunning_)
                break;
            bufferInfo = g_inputQueue.front();
            g_inputQueue.pop();
        }

        // todo 从解复用器提取视频 buffer:从解复用器读取一帧压缩数据（H.264）
        OH_AVErrCode ret = OH_AVDemuxer_ReadSampleBuffer(demuxer_, videoTrackIndex_, bufferInfo.buffer);
        if (ret != AV_ERR_OK) {
            // 读完了，发送EOS
            LOGI("读完了，发送EOS");
            OH_AVCodecBufferAttr eosAttr = {0, 0, 0, AVCODEC_BUFFER_FLAGS_EOS};
            OH_AVBuffer_SetBufferAttr(bufferInfo.buffer, &eosAttr);
            OH_VideoDecoder_PushInputBuffer(decoder_, bufferInfo.index);
            break;
        }

        // todo 更新当前播放位置（从 buffer 的 PTS 获取）
        OH_AVCodecBufferAttr attr;
        if (OH_AVBuffer_GetBufferAttr(bufferInfo.buffer, &attr) == AV_ERR_OK) {
            LOGI("输入帧显示时间戳：%{public} lld 微秒", (long long)attr.pts); // 诊断日志
            currentPositionUs_.store(attr.pts, std::memory_order_relaxed);
            // todo 位置更新后通知前端（内部带200ms节流）
            NotifyProgress();
        }

        // todo 将填充好的buffer送入解码器
        ret = OH_VideoDecoder_PushInputBuffer(decoder_, bufferInfo.index);
        if (ret != AV_ERR_OK) {
            LOGE("推送输入缓冲区失败：%{public} d", ret);
            break;
        }
    }

    LOGI("DecodeLoop exit");
}
// todo 视频解码器的进度通知函数
void VideoDecoder::NotifyProgress() {
    if (!progressCallback_)
        return;

    int64_t durationMs = durationUs_ / 1000;
    int64_t positionMs = currentPositionUs_.load(std::memory_order_relaxed) / 1000;

    // todo duration 发生变化时立即回调（网络视频元数据可能延迟加载）
    bool durationChanged = (durationMs != lastNotifiedDurationMs_);

    auto now = std::chrono::steady_clock::now();
    auto elapsed = std::chrono::duration_cast<std::chrono::milliseconds>(now - lastCallbackTime_);

    // todo 节流策略：duration变化立即回调，否则至少间隔200ms
    if (durationChanged || elapsed.count() >= 200) {
        lastCallbackTime_ = now;
        lastNotifiedDurationMs_ = durationMs;
        progressCallback_(durationMs, positionMs);
    }
}
// todo 视频解码器的获取毫秒时长
int64_t VideoDecoder::GetDurationMs() const {
    return durationUs_ / 1000;
}
// todo 视频解码器的获取当前毫秒级时间戳
int64_t VideoDecoder::GetCurrentPositionMs() const {
    return currentPositionUs_.load(std::memory_order_relaxed) / 1000;
}
// todo 视频解码器的设置进度回调函数
void VideoDecoder::SetProgressCallback(ProgressCallback cb) {
    progressCallback_ = std::move(cb);
}
