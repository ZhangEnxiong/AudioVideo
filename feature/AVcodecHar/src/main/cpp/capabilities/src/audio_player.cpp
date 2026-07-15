// 音频播放器实现 - 使用AudioStreamBuilder API
#include "../include/audio_player.h"
#include <hilog/log.h>
#include <ohaudio/native_audiostreambuilder.h>

#undef LOG_TAG
#define LOG_TAG "AudioPlayer"
#define LOGI(...) OH_LOG_Print(LOG_APP, LOG_INFO, 0xFF00, LOG_TAG, __VA_ARGS__)
#define LOGE(...) OH_LOG_Print(LOG_APP, LOG_ERROR, 0xFF00, LOG_TAG, __VA_ARGS__)

AudioPlayer::AudioPlayer() {
    LOGI("AudioPlayer constructed");
}

AudioPlayer::~AudioPlayer() {
    Stop();
    LOGI("AudioPlayer destroyed");
}

void AudioPlayer::Start(const char *uri, void * /*window*/, ProgressCallback progressCb) {
    LOGI("AudioPlayer::Start - uri: %{public}s", uri);
    progressCallback_ = std::move(progressCb);

    // 1. 创建AVSource
    source_ = OH_AVSource_CreateWithURI(const_cast<char *>(uri));
    if (!source_) {
        LOGE("Failed to create AVSource");
        return;
    }

    // 2. 创建AVDemuxer
    demuxer_ = OH_AVDemuxer_CreateWithSource(source_);
    if (!demuxer_) {
        LOGE("Failed to create AVDemuxer");
        return;
    }

    // 3. 获取轨道信息
    OH_AVFormat *sourceFormat = OH_AVSource_GetSourceFormat(source_);
    int32_t trackCount = 0;
    OH_AVFormat_GetIntValue(sourceFormat, OH_MD_KEY_TRACK_COUNT, &trackCount);
    OH_AVFormat_GetLongValue(sourceFormat, OH_MD_KEY_DURATION, &durationUs_);
    OH_AVFormat_Destroy(sourceFormat);

    LOGI("Track count: %{public}d, duration: %{public}lld us", trackCount, (long long)durationUs_);

    // 4. 查找音频轨道
    for (int32_t i = 0; i < trackCount; i++) {
        OH_AVFormat *trackFormat = OH_AVSource_GetTrackFormat(source_, i);
        int32_t trackType = 0;
        OH_AVFormat_GetIntValue(trackFormat, OH_MD_KEY_TRACK_TYPE, &trackType);

        if (trackType == MEDIA_TYPE_AUD) {
            audioTrackIndex_ = i;
            LOGI("Found audio track at index: %{public}d", i);
            OH_AVFormat_Destroy(trackFormat);
            break;
        }
        OH_AVFormat_Destroy(trackFormat);
    }

    if (audioTrackIndex_ < 0) {
        LOGI("No audio track found, audio playback disabled");
        return;
    }

    // 5. 获取音频轨道格式信息
    OH_AVFormat *audioTrackFormat = OH_AVSource_GetTrackFormat(source_, audioTrackIndex_);
    OH_AVFormat_GetIntValue(audioTrackFormat, OH_MD_KEY_AUD_SAMPLE_RATE, &sampleRate_);
    OH_AVFormat_GetIntValue(audioTrackFormat, OH_MD_KEY_AUD_CHANNEL_COUNT, &channels_);
    // bitsPerSample默认为16位

    LOGI("Audio format - sample rate: %{public}d, channels: %{public}d", sampleRate_, channels_);

    // 6. 选择音频轨道
    OH_AVDemuxer_SelectTrackByID(demuxer_, audioTrackIndex_);

    // 7. 创建音频解码器
    const char *mimeType = nullptr;
    OH_AVFormat_GetStringValue(audioTrackFormat, OH_MD_KEY_CODEC_MIME, &mimeType);
    LOGI("Audio mime type: %{public}s", mimeType ? mimeType : "unknown");

    if (mimeType) {
        audioDecoder_ = OH_AudioDecoder_CreateByMime(mimeType);
        if (!audioDecoder_) {
            LOGE("Failed to create audio decoder");
            OH_AVFormat_Destroy(audioTrackFormat);
            return;
        }

        // 打印audioTrackFormat的详细内容用于调试
        LOGI("Configuring AudioDecoder with format from demuxer");

        // 8. 配置解码器
        OH_AVCodecAsyncCallback callback = {
            .onError = OnError,
            .onStreamChanged = OnStreamChanged,
            .onNeedInputData = OnNeedInputBuffer,
            .onNeedOutputData = OnNewOutputBuffer
        };

        OH_AVErrCode ret = OH_AudioDecoder_SetCallback(audioDecoder_, callback, this);
        LOGI("OH_AudioDecoder_SetCallback result: %{public}d", ret);

        // 创建解码器配置格式，从audioTrackFormat复制所有关键参数
        OH_AVFormat *decoderFormat = OH_AVFormat_Create();
        OH_AVFormat_SetIntValue(decoderFormat, OH_MD_KEY_AUD_SAMPLE_RATE, sampleRate_);
        OH_AVFormat_SetIntValue(decoderFormat, OH_MD_KEY_AUD_CHANNEL_COUNT, channels_);
        OH_AVFormat_SetStringValue(decoderFormat, OH_MD_KEY_CODEC_MIME, mimeType);

        // 尝试提取codec config data（对AAC很重要）
        uint8_t *codecConfigData = nullptr;
        size_t codecConfigSize = 0;
        if (OH_AVFormat_GetBuffer(audioTrackFormat, OH_MD_KEY_CODEC_CONFIG, &codecConfigData, &codecConfigSize)) {
            LOGI("Found codec config data, size=%{public}zu", codecConfigSize);
            OH_AVFormat_SetBuffer(decoderFormat, OH_MD_KEY_CODEC_CONFIG, codecConfigData, codecConfigSize);
        } else {
            LOGI("No codec config data found in track format");
        }

        // 尝试复制AAC相关参数
        int32_t aacIsAdts = 0;
        if (OH_AVFormat_GetIntValue(audioTrackFormat, OH_MD_KEY_AAC_IS_ADTS, &aacIsAdts)) {
            LOGI("AAC_IS_ADTS=%{public}d", aacIsAdts);
            OH_AVFormat_SetIntValue(decoderFormat, OH_MD_KEY_AAC_IS_ADTS, aacIsAdts);
        }

        ret = OH_AudioDecoder_Configure(audioDecoder_, decoderFormat);
        LOGI("OH_AudioDecoder_Configure result: %{public}d", ret);

        OH_AVFormat_Destroy(decoderFormat);

        ret = OH_AudioDecoder_Prepare(audioDecoder_);
        LOGI("OH_AudioDecoder_Prepare result: %{public}d", ret);

        ret = OH_AudioDecoder_Start(audioDecoder_);
        LOGI("OH_AudioDecoder_Start result: %{public}d", ret);

        LOGI("Audio decoder created and started");
    }

    OH_AVFormat_Destroy(audioTrackFormat);

    // 9. 创建AudioRenderer
    OH_AudioStreamBuilder *builder = nullptr;
    OH_AudioStreamBuilder_Create(&builder, AUDIOSTREAM_TYPE_RENDERER);
    OH_AudioStreamBuilder_SetSamplingRate(builder, sampleRate_);
    OH_AudioStreamBuilder_SetChannelCount(builder, channels_);
    OH_AudioStreamBuilder_SetSampleFormat(builder, AUDIOSTREAM_SAMPLE_S16LE);
    OH_AudioStreamBuilder_SetEncodingType(builder, AUDIOSTREAM_ENCODING_TYPE_RAW);
    OH_AudioStreamBuilder_SetRendererInfo(builder, AUDIOSTREAM_USAGE_UNKNOWN);

    // 设置写数据回调 - 使用正确的API名称
    OH_AudioStreamBuilder_SetRendererWriteDataCallback(builder, OnWriteData, this);

    OH_AudioStream_Result result = OH_AudioStreamBuilder_GenerateRenderer(builder, &renderer_);
    OH_AudioStreamBuilder_Destroy(builder);

    if (result != AUDIOSTREAM_SUCCESS || !renderer_) {
        LOGE("Failed to create AudioRenderer: %{public}d", result);
        return;
    }

    // 启动AudioRenderer
    OH_AudioRenderer_Start(renderer_);
    LOGI("AudioRenderer created and started with write callback");

    // 启动解码线程不再需要，因为AudioDecoder使用回调机制
    isRunning_ = true;
    LOGI("AudioPlayer started successfully with callback-based decoding");
}

void AudioPlayer::Pause() {
    LOGI("AudioPlayer::Pause");
    isPaused_ = true;
}

void AudioPlayer::Resume() {
    LOGI("AudioPlayer::Resume");
    isPaused_ = false;
}

void AudioPlayer::Seek(int64_t positionMs) {
    LOGI("AudioPlayer::Seek to %{public}lld ms", (long long)positionMs);

    // 1. 停止音频解码器，清空内部缓冲
    if (audioDecoder_) {
        OH_AudioDecoder_Stop(audioDecoder_);
        OH_AudioDecoder_Prepare(audioDecoder_);
        OH_AudioDecoder_Start(audioDecoder_);
    }

    // 2. 重置 demuxer 到目标位置
    if (demuxer_) {
        int64_t seekTimeUs = positionMs * 1000;
        OH_AVSeekMode seekMode = SEEK_MODE_CLOSEST_SYNC;
        OH_AVErrCode ret = OH_AVDemuxer_SeekToTime(demuxer_, seekTimeUs, seekMode);
        if (ret != AV_ERR_OK) {
            LOGE("Audio seek failed: %{public}d", ret);
        }
    }

    // 3. 清空 PCM 队列
    {
        std::lock_guard<std::mutex> lock(pcmQueueMutex_);
        while (!pcmQueue_.empty()) {
            pcmQueue_.pop();
        }
    }

    // 4. 更新当前位置
    currentPositionUs_.store(positionMs * 1000, std::memory_order_relaxed);
}

void AudioPlayer::Stop() {
    LOGI("AudioPlayer::Stop");
    isRunning_ = false;
    isPaused_ = false;

    // 通知所有等待的线程
    pcmQueueCond_.notify_all();

    // 停止并销毁AudioRenderer
    if (renderer_) {
        OH_AudioRenderer_Stop(renderer_);
        OH_AudioRenderer_Release(renderer_);
        renderer_ = nullptr;
        LOGI("AudioRenderer stopped and released");
    }

    // 停止并销毁AudioDecoder
    if (audioDecoder_) {
        OH_AudioDecoder_Stop(audioDecoder_);
        OH_AudioDecoder_Destroy(audioDecoder_);
        audioDecoder_ = nullptr;
    }

    // 销毁Demuxer和Source
    if (demuxer_) {
        OH_AVDemuxer_Destroy(demuxer_);
        demuxer_ = nullptr;
    }
    if (source_) {
        OH_AVSource_Destroy(source_);
        source_ = nullptr;
    }

    // 清空PCM队列
    {
        std::lock_guard<std::mutex> lock(pcmQueueMutex_);
        while (!pcmQueue_.empty()) {
            pcmQueue_.pop();
        }
    }

    LOGI("AudioPlayer stopped and cleaned up");
}

int64_t AudioPlayer::GetDurationMs() const {
    return durationUs_ / 1000;
}

int64_t AudioPlayer::GetCurrentPositionMs() const {
    return currentPositionUs_.load(std::memory_order_relaxed) / 1000;
}

void AudioPlayer::NotifyProgress() {
    if (!progressCallback_) return;
    int64_t durationMs = durationUs_ / 1000;
    int64_t positionMs = currentPositionUs_.load(std::memory_order_relaxed) / 1000;
    progressCallback_(durationMs, positionMs);
}

// 静态回调函数
void AudioPlayer::OnNeedInputBuffer(OH_AVCodec *codec, uint32_t index, OH_AVMemory *data, void *userData) {
    AudioPlayer *player = static_cast<AudioPlayer *>(userData);
    if (!player || !player->isRunning_ || !player->demuxer_ || !data) {
        return;
    }

    // 从demuxer读取音频数据包
    OH_AVBuffer *sampleBuffer = OH_AVBuffer_Create(1024 * 1024);  // 1MB buffer
    if (!sampleBuffer) {
        LOGE("Failed to create sample buffer");
        return;
    }

    int32_t ret = OH_AVDemuxer_ReadSampleBuffer(player->demuxer_, player->audioTrackIndex_, sampleBuffer);

    if (ret != AV_ERR_OK) {
        LOGI("End of audio stream or read error: %{public}d", ret);
        OH_AVBuffer_Destroy(sampleBuffer);
        // 通知解码器输入结束
        OH_AVCodecBufferAttr attr = {0};
        attr.flags = AVCODEC_BUFFER_FLAGS_EOS;
        OH_AudioDecoder_PushInputData(codec, index, attr);
        return;
    }

    // 获取样本属性
    OH_AVCodecBufferAttr sampleAttr;
    OH_AVBuffer_GetBufferAttr(sampleBuffer, &sampleAttr);

    // 将数据拷贝到解码器输入缓冲区
    uint8_t *inputAddr = static_cast<uint8_t*>(OH_AVMemory_GetAddr(data));
    const uint8_t *sampleAddr = OH_AVBuffer_GetAddr(sampleBuffer);

    if (inputAddr && sampleAddr && sampleAttr.size <= OH_AVMemory_GetSize(data)) {
        memcpy(inputAddr, sampleAddr, sampleAttr.size);

        // 送入解码器
        OH_AudioDecoder_PushInputData(codec, index, sampleAttr);

        LOGI("OnNeedInputBuffer: pushed %{public}d bytes, pts=%{public}lld",
             sampleAttr.size, (long long)sampleAttr.pts);
    } else {
        LOGE("OnNeedInputBuffer: invalid buffer addresses or size");
    }

    OH_AVBuffer_Destroy(sampleBuffer);
}

void AudioPlayer::OnNewOutputBuffer(OH_AVCodec * /*codec*/, uint32_t index, OH_AVMemory *data, OH_AVCodecBufferAttr *attr, void *userData) {
    AudioPlayer *player = static_cast<AudioPlayer *>(userData);
    if (!player || !player->isRunning_) {
        return;
    }

    // 获取解码后的PCM数据
    if (attr && attr->size > 0 && data) {
        // 获取PCM数据地址
        uint8_t* pcmData = static_cast<uint8_t*>(OH_AVMemory_GetAddr(data));
        if (pcmData) {
            // 等待队列有空间
            std::unique_lock<std::mutex> lock(player->pcmQueueMutex_);
            player->pcmQueueCond_.wait_for(lock, std::chrono::milliseconds(100), [player] {
                return player->pcmQueue_.size() < MAX_PCM_QUEUE_SIZE;
            });

            // 将PCM数据存入队列
            PCMBufferData pcmBuffer;
            pcmBuffer.data.assign(pcmData, pcmData + attr->size);
            pcmBuffer.pts = attr->pts;
            player->pcmQueue_.push(std::move(pcmBuffer));

            // 更新播放位置
            player->currentPositionUs_.store(attr->pts, std::memory_order_relaxed);
        }
    }

    // 释放输出数据
    OH_AudioDecoder_FreeOutputData(player->audioDecoder_, index);
}

void AudioPlayer::OnError(OH_AVCodec * /*codec*/, int32_t errorCode, void * /*userData*/) {
    LOGE("Audio decoder error: %{public}d", errorCode);
}

void AudioPlayer::OnStreamChanged(OH_AVCodec * /*codec*/, OH_AVFormat *format, void * /*userData*/) {
    // 流格式改变时调用（例如音频参数变化）
    if (format) {
        int32_t sampleRate = 0, channels = 0;
        OH_AVFormat_GetIntValue(format, OH_MD_KEY_AUD_SAMPLE_RATE, &sampleRate);
        OH_AVFormat_GetIntValue(format, OH_MD_KEY_AUD_CHANNEL_COUNT, &channels);
        LOGI("OnStreamChanged: sample rate=%{public}d, channels=%{public}d", sampleRate, channels);
    }
}

// AudioRenderer写数据回调
OH_AudioData_Callback_Result AudioPlayer::OnWriteData(OH_AudioRenderer* /*renderer*/, void* userData, void* buffer, int32_t length) {
    AudioPlayer* player = static_cast<AudioPlayer*>(userData);
    if (!player || !buffer || length <= 0) {
        return AUDIO_DATA_CALLBACK_RESULT_INVALID;
    }

    uint8_t* outputBuffer = static_cast<uint8_t*>(buffer);
    int32_t bytesWritten = 0;

    std::unique_lock<std::mutex> lock(player->pcmQueueMutex_);

    // 从PCM队列中取出数据并填充到AudioRenderer的缓冲区
    while (bytesWritten < length && !player->pcmQueue_.empty()) {
        PCMBufferData& pcmData = player->pcmQueue_.front();
        int32_t remainingBytes = length - bytesWritten;
        int32_t dataSize = static_cast<int32_t>(pcmData.data.size());
        int32_t copySize = std::min(remainingBytes, dataSize);

        memcpy(outputBuffer + bytesWritten, pcmData.data.data(), copySize);
        bytesWritten += copySize;

        // 如果这帧数据已经全部写入，从队列中移除
        if (copySize >= dataSize) {
            player->pcmQueue_.pop();
            player->pcmQueueCond_.notify_one();
        } else {
            // 如果只写入了部分数据，更新剩余数据
            pcmData.data.erase(pcmData.data.begin(), pcmData.data.begin() + copySize);
        }
    }

    // 如果没有数据可写，填充静音
    if (bytesWritten < length) {
        memset(outputBuffer + bytesWritten, 0, length - bytesWritten);
    }

    return AUDIO_DATA_CALLBACK_RESULT_VALID;
}

// DecodeLoop已移除 - AudioDecoder使用回调机制自动处理数据流
// OnNeedInputBuffer: 解码器请求输入数据时调用
// OnNewOutputBuffer: 解码器产生PCM输出时调用
