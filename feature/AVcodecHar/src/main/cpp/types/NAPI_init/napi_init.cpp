#include "capabilities/include/ImageSourceH.h"
#include "napi/native_api.h"
#include <string>
#include <hilog/log.h>
#include <multimedia/image_framework/image/image_source_native.h>
#include <multimedia/image_framework/image/image_common.h>
#include <multimedia/image_framework/image/pixelmap_native.h>


const int MAX_STRING_LENGTH = 1024;
static ImageSourceNative *g_thisImageSource = ImageSourceNative::GetInstance();

// todo 获取解码能力范围。
napi_value GetSupportedFormats(napi_env env) {
    Image_MimeType *mimeType = nullptr;
    size_t length = 0;
    Image_ErrorCode errCode = OH_ImageSourceNative_GetSupportedFormats(&mimeType, &length);
    if (errCode != IMAGE_SUCCESS) {
        OH_LOG_ERROR(LOG_APP,
                     "OH_ImageSourceNative_GetSupportedFormats failed, "
                     "errCode: %{public}d.",
                     errCode);
        return ImageSourceNative::GetInstance()->GetJsResult(env, errCode);
    }
    for (size_t count = 0; count < length; count++) {
        OH_LOG_INFO(LOG_APP, "Decode supportedFormats: %{public}s", mimeType[count].data);
    }
    return ImageSourceNative::GetInstance()->GetJsResult(env, errCode);
}

// todo 创建ImageSource实例。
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
// todo 通过图片解码参数创建PixelMap对象。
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

// todo 创建定义图片信息的结构体对象，并获取图片信息。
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
    OH_LOG_INFO(LOG_APP,
                "OH_ImageSourceNative_GetImageInfo success,"
                "width: %{public}u, height: %{public}u.",
                width, height);
    OH_ImageSourceInfo_Release(g_thisImageSource->imageInfo);
    g_thisImageSource->imageInfo = nullptr;
    return g_thisImageSource->GetJsResult(env, width); // 返回获取到info信息的width。
}

// todo 获取指定property的value值。
napi_value GetImageProperty(napi_env env, napi_callback_info info) {
//    napi_value argValue[1] = {nullptr};
//    size_t argCount = 1;
//    if (napi_get_cb_info(env, info, &argCount, argValue, nullptr, nullptr) != napi_ok || argCount < 1 ||
//        argValue[0] == nullptr) {
//        OH_LOG_ERROR(LOG_APP, "GetImageProperty napi_get_cb_info failed!");
//        return GetJsResult(env, IMAGE_BAD_PARAMETER);
//    }
//    // 修改指定属性键的值。
//    char key[MAX_STRING_LENGTH];
//    size_t keySize = MAX_STRING_LENGTH;
//    napi_get_value_string_utf8(env, argValue[0], (char *)key, sizeof(key), &keySize);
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

// 修改指定property的value值。
napi_value ModifyImageProperty(napi_env env, napi_callback_info info) {
    napi_value argValue[2] = {nullptr};
    size_t argCount = 2;
    const size_t minCount = 2;
    if (napi_get_cb_info(env, info, &argCount, argValue, nullptr, nullptr) != napi_ok || argCount < minCount ||
        argValue[0] == nullptr || argValue[1] == nullptr) {
        OH_LOG_ERROR(LOG_APP, "ModifyImageProperty napi_get_cb_info failed!");
        return g_thisImageSource->GetJsResult(env, IMAGE_BAD_PARAMETER);
    }

    // 获取要修改的key值。
    char key[MAX_STRING_LENGTH];
    size_t keySize = MAX_STRING_LENGTH;
    napi_get_value_string_utf8(env, argValue[0], (char *)key, sizeof(key), &keySize);
    Image_String setKey;
    setKey.data = key;
    setKey.size = keySize;
    OH_LOG_INFO(LOG_APP, "ModifyImageProperty key: %{public}s.", setKey.data);

    // 获取要修改的value值。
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


static napi_value Add(napi_env env, napi_callback_info info) {
    size_t argc = 2;
    napi_value args[2] = {nullptr};

    // todo 将napi_callback_info中的数据转变为napi_value类型（arkts侧数据类型在c++侧的表现形式）
    // todo 大体上看到napi带get基本上是将napi转变为c++侧数据类型,带create是c++侧数据类型转变为napi_value类型
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    napi_valuetype valuetype0;
    // todo 当成arkts中的typeof 获取arkts的数据类型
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

EXTERN_C_START
static napi_value Init(napi_env env, napi_value exports) {

    napi_property_descriptor desc[] = {
        {"add", nullptr, Add, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"imageDecode", nullptr, CreatePixelMap, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"imageGetInfo", nullptr, GetImageProperty, nullptr, nullptr, nullptr, napi_default, nullptr},
    };
    napi_define_properties(env, exports, sizeof(desc) / sizeof(desc[0]), desc);
    return exports;
}
EXTERN_C_END
static napi_module demoModule = {
    .nm_version = 1,
    .nm_flags = 0,
    .nm_filename = nullptr,
    .nm_register_func = Init,
    .nm_modname = "loginhar",
    .nm_priv = ((void *)0),
    .reserved = {0},
};

extern "C" __attribute__((constructor)) void RegisterEntryModule(void) { napi_module_register(&demoModule); }
