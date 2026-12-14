set(SRC_DIR ${CMAKE_CURRENT_LIST_DIR})

# GameMaker iOS integration (optional)
set(EXT_GM_XCODEPROJ_OVERRIDE "/ABS/PATH/TO/GAME.xcodeproj" CACHE STRING "" FORCE)
set(EXT_GM_APP_TARGET_OVERRIDE "" CACHE STRING "" FORCE)

# Public headers of the iOS xcframework
set(EXT_PUBLIC_HEADERS_IOS
    "${CMAKE_SOURCE_DIR}/src/ios/${PROJECT_NAME}_ios.h;${CMAKE_SOURCE_DIR}/code_gen/ios/${PROJECT_NAME}Internal_ios.h"
    CACHE STRING "Semicolon-separated list of public headers to embed in the iOS xcframework")
set(EXT_PUBLIC_HEADERS_TVOS "" CACHE STRING "Semicolon-separated list of public headers to embed in the tvOS xcframework")

# The engine is the same everywhere; each platform has one file that knows how large the screen is
file(GLOB TARGET_SRCS CONFIGURE_DEPENDS "${SRC_DIR}/native/*.cpp" "${SRC_DIR}/core/*.cpp")
list(APPEND TARGET_SRCS "${SRC_DIR}/platform/gps_net.cpp")
if(EXTGEN_IS_IOS)
  list(APPEND TARGET_SRCS "${SRC_DIR}/ios/${PROJECT_NAME}_ios.mm" "${SRC_DIR}/platform/gps_ios.mm")
elseif(APPLE)
  list(APPEND TARGET_SRCS "${SRC_DIR}/platform/gps_mac.mm")
elseif(ANDROID)
  list(APPEND TARGET_SRCS "${SRC_DIR}/platform/gps_android.cpp")
elseif(WIN32)
  list(APPEND TARGET_SRCS "${SRC_DIR}/platform/gps_windows.cpp")
else()
  list(APPEND TARGET_SRCS "${SRC_DIR}/platform/gps_linux.cpp")
endif()
target_sources(${PROJECT_NAME} PRIVATE ${TARGET_SRCS})
target_include_directories(${PROJECT_NAME} PRIVATE "${SRC_DIR}" "${SRC_DIR}/native" "${SRC_DIR}/core")

# Android 15+ devices with 16 KB memory pages (required by Google Play)
if(ANDROID)
  target_link_options(${PROJECT_NAME} PRIVATE "-Wl,-z,max-page-size=16384")
endif()
if(UNIX AND NOT APPLE AND NOT ANDROID)
  find_package(Threads REQUIRED)
  target_link_libraries(${PROJECT_NAME} PRIVATE Threads::Threads)
endif()
if(WIN32)
  target_link_libraries(${PROJECT_NAME} PRIVATE ws2_32 iphlpapi shcore user32)
endif()
if(APPLE AND NOT EXTGEN_IS_IOS)
  target_link_libraries(${PROJECT_NAME} PRIVATE "-framework CoreGraphics")
endif()
