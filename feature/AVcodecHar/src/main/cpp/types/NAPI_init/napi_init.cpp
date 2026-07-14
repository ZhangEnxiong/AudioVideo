#include "../capabilities/include/ImageSourceH.h"
#include "../capabilities/include/video_decoder.h"
#include "../capabilities/include/media_player.h"
#include "napi/native_api.h"
//#include <OH_NativeWindow.h>
#include <string>
#include <hilog/log.h>
#include <multimedia/image_framework/image/image_source_native.h>
#include <multimedia/image_framework/image/image_common.h>
#include <multimedia/image_framework/image/pixelmap_native.h>

const int MAX_STRING_LENGTH = 1024;
static ImageSourceNative *g_thisImageSource = ImageSourceNative::GetInstance();


// todo 图像解码相关
// todo 获取解码能力范围
napi_value GetSupportedFormats(napi_env env) {
    Image_MimeType *mimeType = nullptr;
    size_t length = 0;
    Image_ErrorCode errCode = OH_ImageSourceNative_GetSupportedFormats(&mimeType, &length);
    if (errCode != IMAGE_SUCCESS) {
        OH_LOG_ERROR(LOG_APP, "OH_ImageSourceNative_GetSupportedFormats failed, errCode: %{public}d.", errCode);
        return ImageSourceNative::GetInstance()->GetJsResult(env, errCode);
    }
    for (size_t count = 0; count < length; count++) {
        OH_LOG_INFO(LOG_APP, "Decode supportedFormats: %{public}s", mimeType[count].data);
    }
    return ImageSourceNative::GetInstance()->GetJsResult(env, errCode);
}

// todo 创建ImageSource实例
napi_value CreateImageSource(napi_env env, napi_callback_info info) {
    GetSupportedFormats(env);
    napi_value argValue[1] = {nullptr};
    size_t argCount = 1;
    if (napi_get_cb_info(env, info, &argCount, argValue, nullptr, nullptr) != napi_ok || argValue[0] == nullptr) {
        OH_LOG_ERROR(LOG_APP, "CreateImageSource napi_get_cb_info failed!");
        return g_thisImageSource->GetJsResult(env, IMAGE_BAD_PARAMETER);
    }

    char name[MAX_STRING_LENGTH];
    size_t nameSize = MAX_STRING_LENGTH;
    napi_get_value_string_utf8(env, argValue[0], name, MAX_STRING_LENGTH, &nameSize);

    Image_ErrorCode errCode = OH_ImageSourceNative_CreateFromUri(name, nameSize, &(g_thisImageSource->source));
    return g_thisImageSource->ReturnErrorCode(env, errCode, "OH_ImageSourceNative_CreateFromUri");
}

// todo 通过图片解码参数创建PixelMap对象
napi_value CreatePixelMap(napi_env env, napi_callback_info info) {
    CreateImageSource(env, info);
    OH_DecodingOptions *ops = nullptr;
    OH_DecodingOptions_Create(&ops);
    OH_DecodingOptions_SetDesiredDynamicRange(ops, IMAGE_DYNAMIC_RANGE_AUTO);
    if (g_thisImageSource->resPixMap != nullptr) {
        OH_PixelmapNative_Release(g_thisImageSource->resPixMap);
        g_thisImageSource->resPixMap = nullptr;
    }

    Image_ErrorCode errCode =
        OH_ImageSourceNative_CreatePixelmap(g_thisImageSource->source, ops, &g_thisImageSource->resPixMap);
    OH_DecodingOptions_Release(ops);
    ops = nullptr;
    if (errCode != IMAGE_SUCCESS) {
        OH_LOG_ERROR(LOG_APP, "OH_ImageSourceNative_CreatePixelmap failed, errCode: %{public}d.", errCode);
        return g_thisImageSource->GetJsResult(env, errCode);
    }
    OH_PixelmapNative_Opacity(g_thisImageSource->resPixMap, 0.1);
    napi_value pixelmapNapi = nullptr;
    Image_ErrorCode convertErr =
        OH_PixelmapNative_ConvertPixelmapNativeToNapi(env, g_thisImageSource->resPixMap, &pixelmapNapi);
    if (convertErr != IMAGE_SUCCESS) {
        OH_LOG_ERROR(LOG_APP, "OH_PixelmapNative_ConvertPixelmapNativeToNapi failed, errCode: %{public}d.", convertErr);
        return g_thisImageSource->GetJsResult(env, convertErr);
    }
    return pixelmapNapi;
}

// todo 创建定义图片信息的结构体对象，并获取图片信息
napi_value GetImageInfo(napi_env env, napi_callback_info info) {
    OH_ImageSourceInfo_Create(&g_thisImageSource->imageInfo);
    Image_ErrorCode errCode =
        OH_ImageSourceNative_GetImageInfo(g_thisImageSource->source, 0, g_thisImageSource->imageInfo);
    if (errCode != IMAGE_SUCCESS) {
        OH_LOG_ERROR(LOG_APP, "OH_ImageSourceInfo_Create failed, errCode: %{public}d.", errCode);
        return g_thisImageSource->GetJsResult(env, errCode);
    }

    uint32_t width;
    uint32_t height;

    errCode = OH_ImageSourceInfo_GetWidth(g_thisImageSource->imageInfo, &width);
    if (errCode != IMAGE_SUCCESS) {
        OH_LOG_ERROR(LOG_APP, "OH_ImageSourceInfo_GetWidth failed, errCode: %{public}d.", errCode);
        OH_ImageSourceInfo_Release(g_thisImageSource->imageInfo);
        g_thisImageSource->imageInfo = nullptr;
        return g_thisImageSource->GetJsResult(env, errCode);
    }
    errCode = OH_ImageSourceInfo_GetHeight(g_thisImageSource->imageInfo, &height);
    if (errCode != IMAGE_SUCCESS) {
        OH_LOG_ERROR(LOG_APP, "OH_ImageSourceInfo_GetHeight failed, errCode: %{public}d.", errCode);
        OH_ImageSourceInfo_Release(g_thisImageSource->imageInfo);
        g_thisImageSource->imageInfo = nullptr;
        return g_thisImageSource->GetJsResult(env, errCode);
    }
    OH_LOG_INFO(LOG_APP, "OH_ImageSourceNative_GetImageInfo success, width: %{public}u, height: %{public}u.", width, height);
    OH_ImageSourceInfo_Release(g_thisImageSource->imageInfo);
    g_thisImageSource->imageInfo = nullptr;
    return g_thisImageSource->GetJsResult(env, width);
}

// todo 获取指定property的value值
napi_value GetImageProperty(napi_env env, napi_callback_info info) {
    CreateImageSource(env, info);
    Image_String getKey;
    getKey.data = "rotation";
    Image_String getValue = {nullptr, 0};
    OH_LOG_INFO(LOG_APP, "OH_ImageSourceNative_GetImageProperty key: %{public}s.", getKey.data);
    Image_ErrorCode errCode =
        OH_ImageSourceNative_GetImagePropertyWithNull(g_thisImageSource->source, &getKey, &getValue);
    if (errCode != IMAGE_SUCCESS) {
        OH_LOG_ERROR(LOG_APP, "OH_ImageSourceNative_GetImageProperty failed, errCode: %{public}d.", errCode);
        if (getValue.data != nullptr) {
            free(getValue.data);
            getValue.data = nullptr;
        }
        return g_thisImageSource->GetJsResult(env, errCode);
    }
    napi_value resultNapi = nullptr;
    napi_create_string_utf8(env, getValue.data, getValue.size, &resultNapi);
    free(getValue.data);
    getValue.data = nullptr;
    return resultNapi;
}

// todo 修改指定property的value值
napi_value ModifyImageProperty(napi_env env, napi_callback_info info) {
    napi_value argValue[2] = {nullptr};
    size_t argCount = 2;
    const size_t minCount = 2;
    if (napi_get_cb_info(env, info, &argCount, argValue, nullptr, nullptr) != napi_ok || argCount < minCount ||
        argValue[0] == nullptr || argValue[1] == nullptr) {
        OH_LOG_ERROR(LOG_APP, "ModifyImageProperty napi_get_cb_info failed!");
        return g_thisImageSource->GetJsResult(env, IMAGE_BAD_PARAMETER);
    }

    char key[MAX_STRING_LENGTH];
    size_t keySize = MAX_STRING_LENGTH;
    napi_get_value_string_utf8(env, argValue[0], (char *)key, sizeof(key), &keySize);
    Image_String setKey;
    setKey.data = key;
    setKey.size = keySize;
    OH_LOG_INFO(LOG_APP, "ModifyImageProperty key: %{public}s.", setKey.data);

    char value[MAX_STRING_LENGTH];
    size_t valueSize;
    napi_get_value_string_utf8(env, argValue[1], (char *)value, MAX_STRING_LENGTH, &valueSize);
    Image_String setValue;
    setValue.data = value;
    setValue.size = valueSize;
    OH_LOG_INFO(LOG_APP, "ModifyImageProperty value: %{public}s.", setValue.data);

    Image_ErrorCode errCode = OH_ImageSourceNative_ModifyImageProperty(g_thisImageSource->source, &setKey, &setValue);
    return g_thisImageSource->GetJsResult(env, errCode);
}

static napi_value imageDecode(napi_env env, napi_callback_info info) { return CreatePixelMap(env, info); }


// todo VideoDecoder 测试接口
// todo 健康检查：构造 -> Stop() -> 析构
static napi_value VideoDecoderHealthCheck(napi_env env, napi_callback_info info) {
    try {
        // 造一个解码器对象
        VideoDecoder vd;
        vd.Stop();
        napi_value result;
        napi_create_string_utf8(env, "VideoDecoder OK", 15, &result);
        return result;
    } catch (const std::exception &e) {
        napi_value result;
        napi_create_string_utf8(env, e.what(), strlen(e.what()), &result);
        return result;
    }
}

// todo 从 ArkTS surfaceId 获取 OHNativeWindow*
static OHNativeWindow *GetNativeWindowFromSurfaceId(napi_env env, uint64_t surfaceId) {
    if (surfaceId == 0) {
        OH_LOG_ERROR(LOG_APP, "Invalid surfaceId: 0");
        return nullptr;
    }

    // 使用鸿蒙系统API从surfaceId创建NativeWindow
    OHNativeWindow *window = nullptr;
    int32_t ret = OH_NativeWindow_CreateNativeWindowFromSurfaceId(surfaceId, &window);
    if (ret != 0 || window == nullptr) {
        OH_LOG_ERROR(LOG_APP, "Failed to create NativeWindow from surfaceId: %{public}llu, ret=%{public}d",
                     (unsigned long long)surfaceId, ret);
        return nullptr;
    }

    OH_LOG_INFO(LOG_APP, "Successfully created NativeWindow from surfaceId: %{public}llu",
                (unsigned long long)surfaceId);
    return window;
}

// todo 完整播放测试：创建 VideoDecoder -> Start(uri, surfaceId) -> Stop()
static napi_value VideoDecoderTestStartStop(napi_env env, napi_callback_info info) {
    napi_value args[2] = {nullptr};
    size_t argc = 2;
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    if (argc < 1 || args[0] == nullptr) {
        napi_value result;
        napi_create_string_utf8(env, "Bad parameter: uri required", 27, &result);
        return result;
    }

    char uri[MAX_STRING_LENGTH];
    size_t uriLen = MAX_STRING_LENGTH;
    napi_get_value_string_utf8(env, args[0], uri, MAX_STRING_LENGTH, &uriLen);

    int64_t surfaceId = 0;
    if (argc >= 2 && args[1] != nullptr) {
        napi_get_value_int64(env, args[1], &surfaceId);
    }

    OH_LOG_INFO(LOG_APP, "VideoDecoderTestStartStop uri=%{public}s, surfaceId=%{public}lld", uri, (long long)surfaceId);

    try {
        // 全局单例持有 VideoDecoder
        static VideoDecoder *g_decoder = nullptr;
        if (g_decoder) {
            g_decoder->Stop();
            delete g_decoder;
            g_decoder = nullptr;
        }
        g_decoder = new VideoDecoder();

        // 尝试通过 surfaceId 获取 window
        OHNativeWindow *window = GetNativeWindowFromSurfaceId(env, (uint64_t)surfaceId);
        g_decoder->Start(uri, window);
        g_decoder->Stop();

        napi_value result;
        napi_create_string_utf8(env, "VideoDecoder test passed", 24, &result);
        return result;
    } catch (const std::exception &e) {
        napi_value result;
        napi_create_string_utf8(env, e.what(), strlen(e.what()), &result);
        return result;
    }
}


// todo 完整视频播放生命周期 API（Start / Stop / GetDuration / GetPosition）
// todo 全局单例：整个模块生命周期内持有一个 VideoDecoder
static VideoDecoder *g_videoDecoderInstance = nullptr;

// todo 启动播放
static napi_value VideoDecoderStart(napi_env env, napi_callback_info info) {
    napi_value args[2] = {nullptr};
    size_t argc = 2;
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    if (argc < 1 || args[0] == nullptr) {
        napi_value result;
        napi_create_string_utf8(env, "Bad parameter: uri required", 27, &result);
        return result;
    }

    char uri[MAX_STRING_LENGTH];
    size_t uriLen = MAX_STRING_LENGTH;
    napi_get_value_string_utf8(env, args[0], uri, MAX_STRING_LENGTH, &uriLen);

    // surfaceId 支持 number 或 string 类型
    uint64_t surfaceId = 0;
    if (argc >= 2 && args[1] != nullptr) {
        napi_valuetype valueType;
        napi_typeof(env, args[1], &valueType);

        if (valueType == napi_string) {
            // 从字符串解析 surfaceId
            char surfaceIdStr[64];
            size_t strLen = 0;
            napi_get_value_string_utf8(env, args[1], surfaceIdStr, sizeof(surfaceIdStr), &strLen);
            surfaceId = strtoull(surfaceIdStr, nullptr, 10);
            OH_LOG_INFO(LOG_APP, "VideoDecoderStart surfaceId from string: %{public}s -> %{public}llu",
                       surfaceIdStr, (unsigned long long)surfaceId);
        } else if (valueType == napi_number) {
            // 从 number 获取 surfaceId
            int64_t surfaceIdSigned = 0;
            napi_get_value_int64(env, args[1], &surfaceIdSigned);
            surfaceId = (uint64_t)surfaceIdSigned;
            OH_LOG_INFO(LOG_APP, "VideoDecoderStart surfaceId from number: %{public}lld -> %{public}llu",
                       (long long)surfaceIdSigned, (unsigned long long)surfaceId);
        }
    }

    OH_LOG_INFO(LOG_APP, "VideoDecoderStart uri=%{public}s, surfaceId=%{public}llu", uri, (unsigned long long)surfaceId);

    try {
        if (g_videoDecoderInstance) {
            // 先停掉上一次
            g_videoDecoderInstance->Stop();
            delete g_videoDecoderInstance;
            g_videoDecoderInstance = nullptr;
        }

        g_videoDecoderInstance = new VideoDecoder();
        OHNativeWindow *window = GetNativeWindowFromSurfaceId(env, (uint64_t)surfaceId);

        if (window == nullptr) {
            napi_value result;
            napi_create_string_utf8(env, "Error: Failed to get NativeWindow from surfaceId", 49, &result);
            return result;
        }

        g_videoDecoderInstance->Start(uri, window);

        napi_value result;
        napi_create_string_utf8(env, "started", 7, &result);
        return result;
    } catch (const std::exception &e) {
        napi_value result;
        napi_create_string_utf8(env, e.what(), strlen(e.what()), &result);
        return result;
    }
}

// todo 暂停播放
static napi_value VideoDecoderPause(napi_env env, napi_callback_info info) {
    OH_LOG_INFO(LOG_APP, "VideoDecoderPause called");

    try {
        if (g_videoDecoderInstance) {
            g_videoDecoderInstance->Pause();
        }

        napi_value result;
        napi_create_string_utf8(env, "paused", 6, &result);
        return result;
    } catch (const std::exception &e) {
        napi_value result;
        napi_create_string_utf8(env, e.what(), strlen(e.what()), &result);
        return result;
    }
}

// todo 恢复播放
static napi_value VideoDecoderResume(napi_env env, napi_callback_info info) {
    OH_LOG_INFO(LOG_APP, "VideoDecoderResume called");

    try {
        if (g_videoDecoderInstance) {
            g_videoDecoderInstance->Resume();
        }

        napi_value result;
        napi_create_string_utf8(env, "resumed", 7, &result);
        return result;
    } catch (const std::exception &e) {
        napi_value result;
        napi_create_string_utf8(env, e.what(), strlen(e.what()), &result);
        return result;
    }
}

// todo 停止播放
static napi_value VideoDecoderStop(napi_env env, napi_callback_info info) {
    OH_LOG_INFO(LOG_APP, "VideoDecoderStop called");

    try {
        if (g_videoDecoderInstance) {
            g_videoDecoderInstance->Stop();
            delete g_videoDecoderInstance;
            g_videoDecoderInstance = nullptr;
        }

        napi_value result;
        napi_create_string_utf8(env, "stopped", 7, &result);
        return result;
    } catch (const std::exception &e) {
        napi_value result;
        napi_create_string_utf8(env, e.what(), strlen(e.what()), &result);
        return result;
    }
}

// todo 获取视频总时长（毫秒）
static napi_value VideoDecoderGetDuration(napi_env env, napi_callback_info info) {
    napi_value result;
    if (!g_videoDecoderInstance) {
        napi_create_int64(env, 0, &result);
        return result;
    }
    int64_t duration = g_videoDecoderInstance->GetDurationMs();
    napi_create_int64(env, duration, &result);
    return result;
}

//todo  获取当前播放位置（毫秒）
static napi_value VideoDecoderGetPosition(napi_env env, napi_callback_info info) {
    napi_value result;
    if (!g_videoDecoderInstance) {
        napi_create_int64(env, 0, &result);
        return result;
    }
    int64_t position = g_videoDecoderInstance->GetCurrentPositionMs();
    napi_create_int64(env, position, &result);
    return result;
}

// todo 跳转到指定位置（毫秒）
static napi_value VideoDecoderSeek(napi_env env, napi_callback_info info) {
    napi_value args[1] = {nullptr};
    size_t argc = 1;
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    if (argc < 1 || args[0] == nullptr) {
        napi_value result;
        napi_create_string_utf8(env, "Bad parameter: position required", 33, &result);
        return result;
    }

    int64_t position = 0;
    napi_get_value_int64(env, args[0], &position);

    OH_LOG_INFO(LOG_APP, "VideoDecoderSeek position=%{public}lld ms", (long long)position);

    try {
        if (g_videoDecoderInstance) {
            g_videoDecoderInstance->Seek(position);
        }

        napi_value result;
        napi_create_string_utf8(env, "seeked", 6, &result);
        return result;
    } catch (const std::exception &e) {
        napi_value result;
        napi_create_string_utf8(env, e.what(), strlen(e.what()), &result);
        return result;
    }
}

// todo 进度回调的持久化引用
static napi_ref g_progressCallbackRef = nullptr;
static napi_env g_progressCallbackEnv = nullptr;

// todo 设置进度回调
static napi_value VideoDecoderSetProgressCallback(napi_env env, napi_callback_info info) {
    napi_value args[1] = {nullptr};
    size_t argc = 1;
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    if (argc < 1 || args[0] == nullptr) {
        napi_value result;
        napi_create_string_utf8(env, "Bad parameter: callback required", 32, &result);
        return result;
    }

    // 检查是否为函数
    napi_valuetype valueType;
    napi_typeof(env, args[0], &valueType);
    if (valueType != napi_function) {
        napi_value result;
        napi_create_string_utf8(env, "Parameter must be a function", 28, &result);
        return result;
    }

    // 删除旧的回调引用
    if (g_progressCallbackRef) {
        napi_delete_reference(g_progressCallbackEnv, g_progressCallbackRef);
        g_progressCallbackRef = nullptr;
    }

    // 创建新的持久化引用
    napi_create_reference(env, args[0], 1, &g_progressCallbackRef);
    g_progressCallbackEnv = env;

    // 设置 C++ 回调
    if (g_videoDecoderInstance) {
        g_videoDecoderInstance->SetProgressCallback([](int64_t durationMs, int64_t positionMs) {
            if (!g_progressCallbackRef || !g_progressCallbackEnv) {
                return;
            }

            napi_value callback;
            napi_get_reference_value(g_progressCallbackEnv, g_progressCallbackRef, &callback);

            napi_value global;
            napi_get_global(g_progressCallbackEnv, &global);

            napi_value args[2];
            napi_create_int64(g_progressCallbackEnv, durationMs, &args[0]);
            napi_create_int64(g_progressCallbackEnv, positionMs, &args[1]);

            napi_value result;
            napi_call_function(g_progressCallbackEnv, global, callback, 2, args, &result);
        });
    }

    napi_value result;
    napi_create_string_utf8(env, "callback set", 12, &result);
    return result;
}

//
// ============================================================
// MediaPlayer NAPI 接口（音频功能已启用）
// ============================================================

// todo MediaPlayer 进度回调持久化引用
static napi_ref g_mediaPlayerProgressCallbackRef = nullptr;
static napi_env g_mediaPlayerProgressCallbackEnv = nullptr;

// todo 启动 MediaPlayer（音视频同时播放）
static napi_value MediaPlayerStart(napi_env env, napi_callback_info info) {
    napi_value args[2] = {nullptr};
    size_t argc = 2;
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    if (argc < 1 || args[0] == nullptr) {
        napi_value result;
        napi_create_string_utf8(env, "Bad parameter: uri required", 27, &result);
        return result;
    }

    char uri[MAX_STRING_LENGTH];
    size_t uriLen = MAX_STRING_LENGTH;
    napi_get_value_string_utf8(env, args[0], uri, MAX_STRING_LENGTH, &uriLen);

    uint64_t surfaceId = 0;
    if (argc >= 2 && args[1] != nullptr) {
        napi_valuetype valueType;
        napi_typeof(env, args[1], &valueType);

        if (valueType == napi_string) {
            char surfaceIdStr[64];
            size_t strLen = 0;
            napi_get_value_string_utf8(env, args[1], surfaceIdStr, sizeof(surfaceIdStr), &strLen);
            surfaceId = strtoull(surfaceIdStr, nullptr, 10);
        } else if (valueType == napi_number) {
            int64_t surfaceIdSigned = 0;
            napi_get_value_int64(env, args[1], &surfaceIdSigned);
            surfaceId = (uint64_t)surfaceIdSigned;
        }
    }

    OH_LOG_INFO(LOG_APP, "MediaPlayerStart uri=%{public}s, surfaceId=%{public}llu", uri, (unsigned long long)surfaceId);

    try {
        // 先停掉上一次的 MediaPlayer
        MediaPlayer::DestroyInstance();

        // 创建 MediaPlayer 并启动
        MediaPlayer *mp = MediaPlayer::GetInstance();

        OHNativeWindow *window = GetNativeWindowFromSurfaceId(env, (uint64_t)surfaceId);
        if (window == nullptr) {
            napi_value result;
            napi_create_string_utf8(env, "Error: Failed to get NativeWindow from surfaceId", 49, &result);
            return result;
        }

        mp->Start(uri, window);

        napi_value result;
        napi_create_string_utf8(env, "mediaplayer started", 21, &result);
        return result;
    } catch (const std::exception &e) {
        napi_value result;
        napi_create_string_utf8(env, e.what(), strlen(e.what()), &result);
        return result;
    }
}

// todo 暂停 MediaPlayer
static napi_value MediaPlayerPause(napi_env env, napi_callback_info info) {
    OH_LOG_INFO(LOG_APP, "MediaPlayerPause called");

    try {
        MediaPlayer *mp = MediaPlayer::GetInstance();
        if (mp) {
            mp->Pause();
        }

        napi_value result;
        napi_create_string_utf8(env, "mediaplayer paused", 18, &result);
        return result;
    } catch (const std::exception &e) {
        napi_value result;
        napi_create_string_utf8(env, e.what(), strlen(e.what()), &result);
        return result;
    }
}

// todo 恢复 MediaPlayer
static napi_value MediaPlayerResume(napi_env env, napi_callback_info info) {
    OH_LOG_INFO(LOG_APP, "MediaPlayerResume called");

    try {
        MediaPlayer *mp = MediaPlayer::GetInstance();
        if (mp) {
            mp->Resume();
        }

        napi_value result;
        napi_create_string_utf8(env, "mediaplayer resumed", 19, &result);
        return result;
    } catch (const std::exception &e) {
        napi_value result;
        napi_create_string_utf8(env, e.what(), strlen(e.what()), &result);
        return result;
    }
}

// todo 停止 MediaPlayer
static napi_value MediaPlayerStop(napi_env env, napi_callback_info info) {
    OH_LOG_INFO(LOG_APP, "MediaPlayerStop called");

    try {
        MediaPlayer::DestroyInstance();

        napi_value result;
        napi_create_string_utf8(env, "mediaplayer stopped", 19, &result);
        return result;
    } catch (const std::exception &e) {
        napi_value result;
        napi_create_string_utf8(env, e.what(), strlen(e.what()), &result);
        return result;
    }
}

// todo 获取 MediaPlayer 总时长
static napi_value MediaPlayerGetDuration(napi_env env, napi_callback_info info) {
    napi_value result;
    MediaPlayer *mp = MediaPlayer::GetInstance();
    if (!mp) {
        napi_create_int64(env, 0, &result);
        return result;
    }
    int64_t duration = mp->GetDurationMs();
    napi_create_int64(env, duration, &result);
    return result;
}

// todo 获取 MediaPlayer 当前位置
static napi_value MediaPlayerGetPosition(napi_env env, napi_callback_info info) {
    napi_value result;
    MediaPlayer *mp = MediaPlayer::GetInstance();
    if (!mp) {
        napi_create_int64(env, 0, &result);
        return result;
    }
    int64_t position = mp->GetCurrentPositionMs();
    napi_create_int64(env, position, &result);
    return result;
}

// todo MediaPlayer 跳转到指定位置
static napi_value MediaPlayerSeek(napi_env env, napi_callback_info info) {
    napi_value args[1] = {nullptr};
    size_t argc = 1;
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    if (argc < 1 || args[0] == nullptr) {
        napi_value result;
        napi_create_string_utf8(env, "Bad parameter: position required", 33, &result);
        return result;
    }

    int64_t position = 0;
    napi_get_value_int64(env, args[0], &position);

    OH_LOG_INFO(LOG_APP, "MediaPlayerSeek position=%{public}lld ms", (long long)position);

    try {
        MediaPlayer *mp = MediaPlayer::GetInstance();
        if (mp) {
            mp->Seek(position);
        }

        napi_value result;
        napi_create_string_utf8(env, "mediaplayer seeked", 18, &result);
        return result;
    } catch (const std::exception &e) {
        napi_value result;
        napi_create_string_utf8(env, e.what(), strlen(e.what()), &result);
        return result;
    }
}

// todo 查询是否有音频轨道
static napi_value MediaPlayerHasAudio(napi_env env, napi_callback_info info) {
    napi_value result;
    MediaPlayer *mp = MediaPlayer::GetInstance();
    bool hasAudio = (mp && mp->HasAudio());
    napi_get_boolean(env, hasAudio, &result);
    return result;
}

// todo 设置 MediaPlayer 进度回调
static napi_value MediaPlayerSetProgressCallback(napi_env env, napi_callback_info info) {
    napi_value args[1] = {nullptr};
    size_t argc = 1;
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    if (argc < 1 || args[0] == nullptr) {
        napi_value result;
        napi_create_string_utf8(env, "Bad parameter: callback required", 32, &result);
        return result;
    }

    napi_valuetype valueType;
    napi_typeof(env, args[0], &valueType);
    if (valueType != napi_function) {
        napi_value result;
        napi_create_string_utf8(env, "Parameter must be a function", 28, &result);
        return result;
    }

    // 删除旧的回调引用
    if (g_mediaPlayerProgressCallbackRef) {
        napi_delete_reference(g_mediaPlayerProgressCallbackEnv, g_mediaPlayerProgressCallbackRef);
        g_mediaPlayerProgressCallbackRef = nullptr;
    }

    // 创建新的持久化引用
    napi_create_reference(env, args[0], 1, &g_mediaPlayerProgressCallbackRef);
    g_mediaPlayerProgressCallbackEnv = env;

    // 设置 C++ 回调
    MediaPlayer *mp = MediaPlayer::GetInstance();
    if (mp) {
        mp->SetProgressCallback([env](int64_t durationMs, int64_t positionMs, bool hasAudio, int64_t audioPositionMs) {
            if (!g_mediaPlayerProgressCallbackRef || !g_mediaPlayerProgressCallbackEnv) {
                return;
            }

            napi_value callback;
            napi_get_reference_value(g_mediaPlayerProgressCallbackEnv, g_mediaPlayerProgressCallbackRef, &callback);

            napi_value global;
            napi_get_global(g_mediaPlayerProgressCallbackEnv, &global);

            napi_value args[4];
            napi_create_int64(g_mediaPlayerProgressCallbackEnv, durationMs, &args[0]);
            napi_create_int64(g_mediaPlayerProgressCallbackEnv, positionMs, &args[1]);
            napi_get_boolean(g_mediaPlayerProgressCallbackEnv, hasAudio, &args[2]);
            napi_create_int64(g_mediaPlayerProgressCallbackEnv, audioPositionMs, &args[3]);

            napi_value result;
            napi_call_function(g_mediaPlayerProgressCallbackEnv, global, callback, 4, args, &result);
        });
    }

    napi_value result;
    napi_create_string_utf8(env, "mediaplayer callback set", 24, &result);
    return result;
}

// todo 原有辅助函数
static napi_value Add(napi_env env, napi_callback_info info) {
    size_t argc = 2;
    napi_value args[2] = {nullptr};

    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    napi_valuetype valuetype0;
    napi_typeof(env, args[0], &valuetype0);

    napi_valuetype valuetype1;
    napi_typeof(env, args[1], &valuetype1);

    double value0;
    napi_get_value_double(env, args[0], &value0);

    double value1;
    napi_get_value_double(env, args[1], &value1);

    napi_value sum;
    napi_create_double(env, value0 + value1, &sum);

    return sum;
}

// todo 模块注册
EXTERN_C_START
static napi_value Init(napi_env env, napi_value exports) {

    napi_property_descriptor desc[] = {
        // todo VideoDecoder 测试接口
        {"videoDecoderHealthCheck", nullptr, VideoDecoderHealthCheck, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"videoDecoderTestStartStop", nullptr, VideoDecoderTestStartStop, nullptr, nullptr, nullptr, napi_default, nullptr},
        //  todo VideoDecoder 完整播放生命周期
        {"videoDecoderStart", nullptr, VideoDecoderStart, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"videoDecoderPause", nullptr, VideoDecoderPause, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"videoDecoderResume", nullptr, VideoDecoderResume, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"videoDecoderStop", nullptr, VideoDecoderStop, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"videoDecoderGetDuration", nullptr, VideoDecoderGetDuration, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"videoDecoderGetPosition", nullptr, VideoDecoderGetPosition, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"videoDecoderSeek", nullptr, VideoDecoderSeek, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"videoDecoderSetProgressCallback", nullptr, VideoDecoderSetProgressCallback, nullptr, nullptr, nullptr, napi_default, nullptr},
        // todo MediaPlayer 接口（新增）
        {"mediaPlayerStart", nullptr, MediaPlayerStart, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"mediaPlayerPause", nullptr, MediaPlayerPause, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"mediaPlayerResume", nullptr, MediaPlayerResume, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"mediaPlayerStop", nullptr, MediaPlayerStop, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"mediaPlayerGetDuration", nullptr, MediaPlayerGetDuration, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"mediaPlayerGetPosition", nullptr, MediaPlayerGetPosition, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"mediaPlayerSeek", nullptr, MediaPlayerSeek, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"mediaPlayerHasAudio", nullptr, MediaPlayerHasAudio, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"mediaPlayerSetProgressCallback", nullptr, MediaPlayerSetProgressCallback, nullptr, nullptr, nullptr, napi_default, nullptr},
        // todo 原有接口
        {"add", nullptr, Add, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"imageDecode", nullptr, CreatePixelMap, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"imageGetInfo", nullptr, GetImageProperty, nullptr, nullptr, nullptr, napi_default, nullptr},
    };
    napi_define_properties(env, exports, sizeof(desc) / sizeof(desc[0]), desc);
    return exports;
}
EXTERN_C_END

// todo 定义一个静态的 N-API 模块结构体变量
static napi_module demoModule = {
    .nm_version = 1,        // N-API 模块版本号，固定用 1 保证兼容性
    .nm_flags = 0,          // 模块标志位，0 表示无特殊配置
    .nm_filename = nullptr, // 模块文件名，nullptr 表示自动识别
    .nm_register_func = Init,// 模块初始化函数：Node.js 加载模块时，自动执行 Init()
    .nm_modname = "loginhar",// 模块名 → Node.js 中 require('loginhar') 加载的就是它
    .nm_priv = ((void *)0), // 私有数据指针，0 表示不使用
    .reserved = {0}         // 保留字段，固定填 0
};

extern "C" __attribute__((constructor)) void RegisterEntryModule(void) { napi_module_register(&demoModule); }
