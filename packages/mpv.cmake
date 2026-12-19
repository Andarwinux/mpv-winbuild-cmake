if(NOT DEFINED CMAKE_SCRIPT_MODE_FILE)
    set(mpv_conf
        ${meson_conf_args}
        -Damf=enabled
        -Dbuild-date=true
        -Dcplugins=enabled
        -Dcuda-hwaccel=enabled
        -Dcuda-interop=enabled
        -Dd3d-hwaccel=enabled
        -Dd3d11=enabled
        -Dd3d9-hwaccel=enabled
        -Ddvda=enabled
        -Ddvdnav=enabled
        -Dgl=disabled
        -Diconv=enabled
        -Djavascript=enabled
        -Djpeg=enabled
        -Dlcms2=enabled
        -Dlibarchive=enabled
        -Dlibavdevice=enabled
        -Dlibbluray=enabled
        -Dlibcurl=enabled
        -Dlua=lua5.2
        -Dopenal=enabled
        -Drubberband=enabled
        -Dsdl2-gamepad=enabled
        -Dshaderc=enabled
        -Dspirv-cross=enabled
        -Duchardet=enabled
        -Dvaapi-win32=enabled
        -Dvaapi=enabled
        -Dvapoursynth=enabled
        -Dvector=enabled
        -Dvulkan=enabled
        -Dwasapi=enabled
        -Dwin32-smtc=enabled
        -Dwin32-subsystem=console
        -Dwin32-threads=enabled
        -Dzimg=enabled
        -Dzlib=enabled
    )
    ExternalProject_Add(mpv
        DEPENDS
            nvcodec-headers
            ffmpeg
            fribidi
            lcms2
            libarchive
            libass
            libdvdnav
            libdvdread
            libiconv
            libjpeg
            libpng
            lua5.2
            rubberband
            uchardet
            openal-soft
            mujs
            vulkan
            shaderc
            libplacebo
            spirv-cross
            vapoursynth
            libsdl2
            curl
        GIT_REPOSITORY https://github.com/mpv-player/mpv.git
        SOURCE_DIR ${SOURCE_LOCATION}
        GIT_CLONE_FLAGS "--depth=1 --filter=tree:0"
        GIT_PROGRESS TRUE
        UPDATE_COMMAND ""
        PATCH_COMMAND ${EXEC} ${GIT_EXECUTABLE} am --3way ${CMAKE_CURRENT_SOURCE_DIR}/mpv-*.patch
        CONFIGURE_ENVIRONMENT_MODIFICATION
            _IS_CONFIGURE=set:1
        CONFIGURE_COMMAND ${CMAKE_COMMAND} -E copy_directory <SOURCE_DIR> <BINARY_DIR>/source/${package}
        COMMAND ${EXEC} meson setup --reconfigure <BINARY_DIR>/build <BINARY_DIR>/source/${package}
            ${mpv_conf}
            -Dlibmpv=false
            -Dcplayer=true
        ${trim_path} <BINARY_DIR>/build/config.h
        BUILD_ENVIRONMENT_MODIFICATION
            _PACKAGE_NAME=set:${package}
            _BINARY_DIR=set:<BINARY_DIR>
            _IS_HONOR_NANS_ENABLED=set:1
            _IS_UNWIND_ALLOWED=set:1
            _IS_EXCEPTIONS_ALLOWED=set:1
            _FORCE_HIDE_DLLEXPORT=set:1
            _PDB_GENERATE=set:1
        BUILD_COMMAND ${EXEC} meson install -C <BINARY_DIR>/build --only-changed --tags devel
        INSTALL_COMMAND ""
        LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_PATCH 1 LOG_CONFIGURE 1 LOG_BUILD 1 LOG_INSTALL 1
    )

    ExternalProject_Add_Step(mpv copy-binary
        DEPENDEES install
        COMMAND ${CMAKE_COMMAND} -E copy <BINARY_DIR>/build/mpv.exe <BINARY_DIR>/mpv-package/mpv.exe
        COMMAND ${CMAKE_COMMAND} -E copy <BINARY_DIR>/build/mpv.pdb <BINARY_DIR>/mpv-package/mpv.pdb
        COMMAND ${CMAKE_COMMAND} -E copy <SOURCE_DIR>/etc/mpv-register.bat <BINARY_DIR>/mpv-package/mpv-register.bat
        COMMAND ${CMAKE_COMMAND} -E copy <SOURCE_DIR>/etc/mpv-unregister.bat <BINARY_DIR>/mpv-package/mpv-unregister.bat
        COMMENT "Copying mpv binaries"
    )

    get_property(mpv_src TARGET mpv PROPERTY _EP_SOURCE_DIR)

    ExternalProject_Add_Step(mpv copy-package-dir
        DEPENDEES copy-binary
        COMMAND ${CMAKE_COMMAND}
        -DGIT_EXECUTABLE=${GIT_EXECUTABLE}
        -Dmpv_src=${mpv_src}
        -DSOURCE=<BINARY_DIR>/mpv-package
        -DTARGET=${CMAKE_BINARY_DIR}/mpv-${TARGET_CPU}${MARCH_NAME}-${BUILDDATE}-git
        -P${CMAKE_CURRENT_LIST_FILE}
        COMMENT "Moving mpv package folder"
        LOG 1
    )

    force_rebuild_git(mpv)
    cleanup(mpv copy-package-dir)
else()
    execute_process(COMMAND ${GIT_EXECUTABLE} -C ${mpv_src} rev-parse --short=10 HEAD OUTPUT_VARIABLE GIT OUTPUT_STRIP_TRAILING_WHITESPACE)
    execute_process(COMMAND ${CMAKE_COMMAND} -E copy_directory_if_different  ${SOURCE} ${TARGET}-${GIT})
endif()
