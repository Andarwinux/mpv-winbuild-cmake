ExternalProject_Add(openssl
    DEPENDS
        zlib
        zstd
        brotli
    GIT_REPOSITORY https://github.com/openssl/openssl.git
    SOURCE_DIR ${SOURCE_LOCATION}
    GIT_CLONE_FLAGS "--depth=1 --sparse --filter=tree:0"
    GIT_PROGRESS TRUE
    GIT_CLONE_POST_COMMAND "sparse-checkout set --no-cone /* !test !demos !fuzz !VMS !dev !os-dep !doc doc/build.info fuzz/build.info"
    GIT_SUBMODULES ""
    GIT_CONFIG "submodule.recurse=false"
    UPDATE_COMMAND ""
    CONFIGURE_ENVIRONMENT_MODIFICATION
        _IS_CONFIGURE=set:1
    CONFIGURE_COMMAND ${CMAKE_COMMAND} -E copy_directory <SOURCE_DIR> <BINARY_DIR>/source/${package}
    COMMAND ${EXEC} echo > <BINARY_DIR>/source/${package}/doc/build.info
    COMMAND ${EXEC} echo > <BINARY_DIR>/source/${package}/fuzz/build.info
    COMMAND ${EXEC} sed -i [['/no-builtin/d']] <BINARY_DIR>/source/${package}/Configurations/10-main.conf
    COMMAND ${CMAKE_COMMAND} -E make_directory <BINARY_DIR>/apps/include
    COMMAND ${EXEC} ${GIT_EXECUTABLE} -C <BINARY_DIR>/source/${package} am --3way ${CMAKE_CURRENT_SOURCE_DIR}/openssl-*.patch
    COMMAND ${EXEC} sed -i [['s/(\$avx)/(114514)/g']] <BINARY_DIR>/source/${package}/crypto/*/asm/*.pl
    COMMAND ${EXEC} sed -i [['s/(\$avx2)/(114514)/g']] <BINARY_DIR>/source/${package}/crypto/*/asm/*.pl
    COMMAND ${EXEC} sed -i [['s/(\$avxifma)/(114514)/g']] <BINARY_DIR>/source/${package}/crypto/*/asm/*.pl
    COMMAND ${EXEC} sed -i [['s/(\$avx512ifma)/(114514)/g']] <BINARY_DIR>/source/${package}/crypto/*/asm/*.pl
    COMMAND ${EXEC} sed -i [['s/(\$avx512vaes)/(114514)/g']] <BINARY_DIR>/source/${package}/crypto/*/asm/*.pl
    COMMAND ${EXEC} sed -i [['s/(\$avx>[0-9]/(114514/g']] <BINARY_DIR>/source/${package}/crypto/*/asm/*.pl
    COMMAND ${EXEC} sed -i [['s/(\$avx2>[0-9]/(114514/g']] <BINARY_DIR>/source/${package}/crypto/*/asm/*.pl
    COMMAND ${EXEC} sed -i [['s/(\$avxifma>[0-9]/(114514/g']] <BINARY_DIR>/source/${package}/crypto/*/asm/*.pl
    COMMAND ${EXEC} sed -i [['s/(\$avx512ifma>[0-9]/(114514/g']] <BINARY_DIR>/source/${package}/crypto/*/asm/*.pl
    COMMAND ${EXEC} sed -i [['s/(\$avx512vaes>[0-9]/(114514/g']] <BINARY_DIR>/source/${package}/crypto/*/asm/*.pl
    COMMAND ${EXEC} <BINARY_DIR>/source/${package}/Configure
        "CFLAGS='-DOPENSSL_NO_INLINE_ASM -DOSSL_CORE_NAMES_C'"
        --cross-compile-prefix=${TARGET_ARCH}-
        --prefix=${MINGW_INSTALL_PREFIX}
        --libdir=lib
        --release
        enable-ec_nistp_64_gcc_128
        no-tls-deprecated-ec
        no-autoload-config
        ${openssl_target}
        no-tls1_2-method
        no-tls1_1-method
        no-dtls1-method
        no-tls1-method
        no-ssl3-method
        no-makedepend
        enable-brotli
        no-whirlpool
        no-filenames
        no-camellia
        enable-zstd
        no-capieng
        no-shared
        no-rmd160
        no-module
        no-legacy
        no-engine
        no-tls1_2
        no-tls1_1
        no-dtls1
        no-tests
        threads
        no-docs
        no-apps
        no-ocsp
        no-ssl3
        no-tls1
        no-cmac
        no-mdc2
        no-idea
        no-cast
        no-seed
        no-aria
        no-fips
        no-err
        no-dso
        #no-dsa
        no-srp
        no-rc2
        no-rc4
        no-sm2
        no-sm3
        no-sm4
        no-md4
        no-cms
        no-cmp
        #no-dh
        no-bf
        zlib
    BUILD_ENVIRONMENT_MODIFICATION
        _PACKAGE_NAME=set:${package}
        _BINARY_DIR=set:<BINARY_DIR>
    BUILD_COMMAND ${MAKE} MODULESDIR= ENGINESDIR= OPENSSLDIR= build_sw
    INSTALL_COMMAND ${MAKE} install_sw
    LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_CONFIGURE 1 LOG_BUILD 1 LOG_INSTALL 1
)

force_rebuild_git(openssl)
cleanup(openssl install)
