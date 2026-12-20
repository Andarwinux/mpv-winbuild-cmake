ExternalProject_Add(frei0r
    GIT_REPOSITORY https://github.com/dyne/frei0r.git
    SOURCE_DIR ${SOURCE_LOCATION}
    GIT_CLONE_FLAGS "--depth=1 --sparse --filter=tree:0"
    GIT_CLONE_POST_COMMAND "sparse-checkout set --no-cone /* !src src/CMakeLists.txt"
    GIT_PROGRESS TRUE
    UPDATE_COMMAND ""
    CONFIGURE_ENVIRONMENT_MODIFICATION
        _IS_CONFIGURE=set:1
    CONFIGURE_COMMAND ""
    COMMAND ${EXEC} echo > <SOURCE_DIR>/src/CMakeLists.txt
    COMMAND ${EXEC} echo > <SOURCE_DIR>/test/CMakeLists.txt
    COMMAND ${EXEC} ${CMAKE_COMMAND} -S<SOURCE_DIR> -B<BINARY_DIR>
        ${cmake_conf_args}
        -DWITHOUT_OPENCV=ON
        -DWITHOUT_CAIRO=ON
        -DWITHOUT_GAVL=ON
    BUILD_ENVIRONMENT_MODIFICATION
        _PACKAGE_NAME=set:${package}
        _BINARY_DIR=set:<BINARY_DIR>
    BUILD_COMMAND ${EXEC} ninja -C <BINARY_DIR>
    INSTALL_COMMAND ${EXEC} ${CMAKE_COMMAND} --install <BINARY_DIR>
    LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_CONFIGURE 1 LOG_BUILD 1 LOG_INSTALL 1
)

force_rebuild_git(frei0r)
cleanup(frei0r install)
