#include "capabilities/include/ImageSourceH.h"

ImageSourceNative ImageSourceNative::imageSourceNative_;
napi_value ImageSourceNative::GetJsResult(napi_env env, int result){
    napi_value resultNapi = nullptr;
    napi_create_int32(env, result, &resultNapi);
    return resultNapi;
}

// todo 返回ErrorCode。
napi_value ImageSourceNative::ReturnErrorCode(napi_env env, Image_ErrorCode errCode, std::string funcName)
{
    if (errCode != IMAGE_SUCCESS) {
        return GetJsResult(env, errCode);
    }
    return GetJsResult(env, errCode);
}

