#include <multimedia/image_framework/image/image_source_native.h>
#include <multimedia/image_framework/image/pixelmap_native.h>
#include <string>

#ifndef IMAGE_SOURCEH
#define IMAGE_SOURCEH
class ImageSourceNative {
public:
    OH_ImageSource_Info *imageInfo;
    OH_ImageSourceNative *source = nullptr;
    OH_PixelmapNative *resPixMap = nullptr;
    OH_Pixelmap_ImageInfo *pixelmapImageInfo = nullptr;
    uint32_t frameCnt = 0;
    ImageSourceNative() {}
    ~ImageSourceNative() {}
    napi_value GetJsResult(napi_env env, int result);
    napi_value ReturnErrorCode(napi_env env, Image_ErrorCode errCode, std::string funcName);
    static ImageSourceNative *GetInstance() { return &ImageSourceNative::imageSourceNative_; }

private:
    static ImageSourceNative imageSourceNative_;
};
#endif
