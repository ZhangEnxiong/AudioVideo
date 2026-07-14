#文件是 CMake 构建脚本，专门用于鸿蒙 ArkUI NAPI / C/C++ 原生模块编译，
#作用：把 cpp 源码编译成 .so 原生动态库，给 JS/ArkTS 通过 NAPI 调用，多用于视频渲染、音视频编解码、OpenGL 渲染这类底层多媒体项目
# 指定 CMake 最低版本要求
cmake_minimum_required(VERSION 3.5.0)
# 定义项目名称为 NDK
project(NDK)
# 设置原生渲染器的根路径为当前源码目录
set(NATIVERENDER_ROOT_PATH ${CMAKE_CURRENT_SOURCE_DIR})

# 如果定义了 PACKAGE_FIND_FILE 变量，则包含该文件
  if(DEFINED PACKAGE_FIND_FILE)
      include(${PACKAGE_FIND_FILE})
  endif()

# 将原生渲染器根路径及其 include 子目录添加到头文件搜索路径中
 include_directories(${NATIVERENDER_ROOT_PATH}
                      ${NATIVERENDER_ROOT_PATH}/include
                      ${NATIVERENDER_ROOT_PATH}/../capabilities/include
                      ${NATIVERENDER_ROOT_PATH}/../capabilities/src)

# 创建一个名为 loginhar的共享库（动态链接库）
add_library(
             # 库名，ArkTS里用 import_napi("xxx") 加载
            loginhar
             # 库类型：SHARED 动态库 .so
            SHARED
            #源码
            NAPI_init/napi_init.cpp ../capabilities/src/ImageSource.cpp  ../capabilities/src/video_decoder.cpp ../capabilities/src/audio_player.cpp ../capabilities/src/audio_sync_engine.cpp ../capabilities/src/media_player.cpp)
# 链接鸿蒙系统原生媒体库（系统内置，DevEco SDK 自带）
target_link_libraries(loginhar PUBLIC native_media_codecbase native_media_core native_media_venc native_media_vdec native_media_avsource native_media_avdemuxer native_media_acodec native_media_adec)
# 链接 NAPI/系统基础库（添加 native_window 用于视频渲染，ohaudio 用于音频播放）
target_link_libraries(loginhar PUBLIC ace_napi.z hilog_ndk.z image_source pixelmap native_window ohaudio)


#  编译选项
#指定全局 C++ 语言标准为 C++17
set(CMAKE_CXX_STANDARD 17)
#强制要求必须使用设定的 C++ 标准，不自动降级
set(CMAKE_CXX_STANDARD_REQUIRED ON)
#指定 C 语言标准为 C11
set(CMAKE_C_STANDARD 11)
#给 C++ 编译器追加全局编译参数
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -std=c++17 -fPIC")
set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -fPIC")









