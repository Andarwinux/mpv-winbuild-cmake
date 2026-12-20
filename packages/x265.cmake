ExternalProject_Add(x265
    GIT_REPOSITORY https://github.com/Multicorewareinc/x265.git
    SOURCE_DIR ${SOURCE_LOCATION}
    GIT_CLONE_FLAGS "--sparse --filter=tree:0"
    GIT_CLONE_POST_COMMAND "sparse-checkout set --no-cone /* !/doc !/build !/.github !/source/test !/source/models !/source/common/arm !/source/common/loongarch64 !/source/common/ppc !/source/common/riscv64"
    GIT_REMOTE_NAME origin
    GIT_TAG master
    GIT_PROGRESS TRUE
    UPDATE_COMMAND ""
    PATCH_COMMAND ${EXEC} ${GIT_EXECUTABLE} am --3way ${CMAKE_CURRENT_SOURCE_DIR}/x265-*.patch
    CONFIGURE_ENVIRONMENT_MODIFICATION
        _IS_CONFIGURE=set:1
    CONFIGURE_COMMAND ${EXEC} ${CMAKE_COMMAND} -S<SOURCE_DIR>/source -B<BINARY_DIR>/10b
        ${cmake_conf_args}
        -DENABLE_CLI=OFF
        -DENABLE_HDR10_PLUS=ON
        -DENABLE_SHARED=OFF
        -DEXPORT_C_API=OFF
        -DHIGH_BIT_DEPTH=ON
        -DENABLE_ALPHA=ON
        -DENABLE_MULTIVIEW=ON
        -DENABLE_SCC_EXT=ON
    COMMAND ${EXEC} ${CMAKE_COMMAND} -S<SOURCE_DIR>/source -B<BINARY_DIR>
        ${cmake_conf_args}
        -DENABLE_CLI=OFF
        -DENABLE_HDR10_PLUS=ON
        -DENABLE_SHARED=OFF
        -DLINKED_10BIT=ON
        -DENABLE_ALPHA=ON
        -DENABLE_MULTIVIEW=ON
        -DENABLE_SCC_EXT=ON
        -DEXTRA_LIB=ON
    BUILD_ENVIRONMENT_MODIFICATION
        _PACKAGE_NAME=set:${package}
        _BINARY_DIR=set:<BINARY_DIR>
        _IS_RTTI_ALLOWED=set:1
        _IS_REASSOC_ALLOWED=set:1
        _LTO_FULL=set:${use_fulllto}
    BUILD_COMMAND ${EXEC} ninja -C <BINARY_DIR>/10b & ${EXEC} ninja -C <BINARY_DIR>
    COMMAND ${EXEC} ${TARGET_ARCH}-llvm-lib /out:libx265.a {.,10b}/libx265.a
    INSTALL_COMMAND ${EXEC} ${CMAKE_COMMAND} --install <BINARY_DIR>
    LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_PATCH 1 LOG_CONFIGURE 1 LOG_BUILD 1 LOG_INSTALL 1
)

force_rebuild_git(x265)
cleanup(x265 install)
