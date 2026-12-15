ExternalProject_Add(boost
    URL https://github.com/boostorg/boost/releases/download/boost-1.93.0/boost-1.93.0-b2-nodocs.tar.xz
    URL_HASH SHA256=1baff5ff15cf3a36b09711761b2487bab4ad8a32b752419e60ea0c99ee04320f
    DOWNLOAD_DIR ${SOURCE_LOCATION}
    CONFIGURE_COMMAND ""
    BUILD_COMMAND ""
    INSTALL_COMMAND ""
    LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_CONFIGURE 1 LOG_BUILD 1 LOG_INSTALL 1
)

cleanup(boost install)
