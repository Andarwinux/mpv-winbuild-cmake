include(CheckCCompilerFlag)
string(TOLOWER "${CMAKE_HOST_SYSTEM_PROCESSOR}" host_arch)
if(LLVM_ENABLE_PGO STREQUAL "GEN")
    set(llvm_pgo "-fprofile-generate=${LLVM_PROFILE_DATA_DIR} -fprofile-update=atomic -mllvm -vp-counters-per-site=64")
elseif(LLVM_ENABLE_PGO STREQUAL "CSGEN")
    set(llvm_pgo "-fcs-profile-generate=${LLVM_PROFILE_DATA_DIR} -fprofile-update=atomic -mllvm -vp-counters-per-site=64 -fprofile-use=${LLVM_PROFDATA_FILE}")
elseif(LLVM_ENABLE_PGO STREQUAL "USE")
    set(llvm_pgo "-fprofile-use=${LLVM_PROFDATA_FILE}")
endif()
set(tc_cflags "-Wno-unused-command-line-argument -g0 -fno-ident -fno-temp-file -fPIC -fno-plt -Wa,--crel,--allow-experimental-crel -fdata-sections -ffunction-sections -fseparate-named-sections -fno-unique-section-names -fno-semantic-interposition -fvisibility=hidden -fvisibility-global-new-delete=force-hidden -fstrict-flex-arrays=3 -fdevirtualize-speculatively -O3 -fno-signed-zeros -fno-trapping-math -mrecip=all -freciprocal-math -fapprox-func -ffp-contract=fast -fno-math-errno -ftls-model=local-exec -fno-unwind-tables -fno-asynchronous-unwind-tables -fno-exceptions -fno-rtti -fsized-deallocation -fnew-infallible -faligned-allocation -Xclang -mlong-double-64 -UHAS_80_BIT_LONG_DOUBLE -DHAS_80_BIT_LONG_DOUBLE=0 -mllvm -enable-vtable-value-profiling -mllvm -enable-vtable-profile-use")
set(tc_ldflags "-fuse-ld=lld -flto-jobs=${MAKEJOBS} -Wl,--lto-whole-program-visibility,-Bsymbolic,--build-id=none,-O3,--lto-O3,--lto-CGO3,--icf=all,--gc-sections,-znow,-zrodynamic,-zpack-relative-relocs,-zcommon-page-size=2097152,-zmax-page-size=2097152,-zseparate-loadable-segments,-zkeep-text-section-prefix,-zstart-stop-visibility=hidden,-mllvm,-enable-vtable-value-profiling,-mllvm,-enable-vtable-profile-use")
if(host_arch STREQUAL "x86_64" OR host_arch STREQUAL "amd64")
    check_c_compiler_flag("-mtls-dialect=gnu2" TLSDESC_AVAILABLE)
    check_c_compiler_flag("-Wa,-msse2avx" SSE2AVX_AVAILABLE)
    if(TLSDESC_AVAILABLE)
        set(tc_cflags "${tc_cflags} -mtls-dialect=gnu2")
    endif()
    if(SSE2AVX_AVAILABLE)
        set(tc_cflags "${tc_cflags} -Wa,-msse2avx -mno-vzeroupper -mllvm -x86-use-vzeroupper=false")
        set(tc_ldflags "${tc_ldflags} -Wl,-mllvm,-x86-use-vzeroupper=false")
    endif()
    if(TOOLCHAIN_HOST_NATIVE)
        set(tc_cflags "${tc_cflags} -march=native")
    else()
        set(tc_cflags "${tc_cflags} -march=skylake -mtune=generic")
    endif()
elseif(host_arch STREQUAL "aarch64" OR host_arch STREQUAL "arm64")
    if(TOOLCHAIN_HOST_NATIVE)
        set(tc_cflags "${tc_cflags} -mcpu=native+crypto")
    else()
        set(tc_cflags "${tc_cflags} -march=armv8.2-a+crypto")
    endif()
endif()
set(mllvm_options
    -force-widen-divrem-via-masked-intrinsic
    -enable-masked-interleaved-mem-accesses
    -enable-interleaved-mem-accesses
    -slp-vectorize-hor-store
    -enable-early-exit-vectorization-with-side-effects
    -loop-interchange-reduction-to-mem
    -enable-loop-distribute
    -enable-unroll-and-jam
    -allow-unroll-and-jam
    -enable-loop-flatten
    -aggressive-ext-opt
    -enable-double-float-shrink
    -adce-remove-loops
    -enable-ext-tsp-block-placement
    -vectorizer-maximize-bandwidth
    -vectorizer-consider-reg-pressure
    -prefer-predicated-reduction-select
    -combiner-global-alias-analysis
    -misched-postra
    -enable-gc-empty-basic-blocks
    -enable-merge-functions
    -enable-jump-table-to-switch
    -enable-loop-versioning-licm=false
    -slp-vectorize-non-power-of-2
    -slp-enable-strided-stores
    -slp-runtime-alias-checks-max-scalar-cost-percent=100
    -enable-dfa-jump-thread
    -force-ordered-reductions=false
    -enable-spill-copy-elim
    -enable-local-reassign
    -loop-idiom-force-memset-pattern-intrinsic
    -loop-idiom-crc-strategy=clmul
    -enable-partial-inlining
    -inline-enable-cost-benefit-analysis
    -inline-priority-mode=cost-benefit
    -inline-threshold=360
    -inlinedefault-threshold=360
    -inlinehint-threshold=525
    -import-cold-multiplier=0.05
    -partial-unrolling-threshold=0
    -jump-is-expensive
)
list(TRANSFORM mllvm_options PREPEND "-mllvm " OUTPUT_VARIABLE mllvm_options_cc)
list(JOIN mllvm_options_cc " " mllvm_options_cc)
list(TRANSFORM mllvm_options PREPEND "-mllvm," OUTPUT_VARIABLE mllvm_options_ld)
list(JOIN mllvm_options_ld "," mllvm_options_ld)
set(llvm_mllvm "${mllvm_options_cc}")
set(llvm_mllvm_lto "-Wl,-mllvm,-disable-auto-upgrade-debug-info,${mllvm_options_ld}")
if(LLVM_ENABLE_LTO STREQUAL "Thin")
    set(tc_cflags "${tc_cflags} -flto=thin -fwhole-program-vtables -fstrict-vtable-pointers -fsplit-lto-unit -funique-source-file-names")
    set(tc_ldflags "${tc_ldflags} ${llvm_mllvm_lto}")
elseif(LLVM_ENABLE_LTO STREQUAL "Full")
    set(tc_cflags "${tc_cflags} -flto=full -fwhole-program-vtables -fstrict-vtable-pointers -fsplit-lto-unit")
    set(tc_ldflags "${tc_ldflags} ${llvm_mllvm_lto}")
else()
    set(tc_cflags "${tc_cflags} ${llvm_mllvm}")
endif()
if(TOOLCHAIN_FLAGS)
    set(tc_cflags "${tc_cflags} ${TOOLCHAIN_FLAGS}")
endif()
if(CUSTOM_LIBCXX)
    set(tc_libcxx "-cxx-isystem ${CMAKE_INSTALL_PREFIX}/include/${HOST_ARCH}/c++/v1 -stdlib++-isystem ${CMAKE_INSTALL_PREFIX}/include/c++/v1 -L ${CMAKE_INSTALL_PREFIX}/lib/${HOST_ARCH}")
    set(tc_cflags "${tc_cflags} -fexperimental-relative-c++-abi-vtables -fexperimental-library -stdlib=libc++ --unwindlib=none")
endif()

if(CUSTOM_COMPILER_RT)
    set(tc_compiler_rt "-resource-dir=${CMAKE_INSTALL_PREFIX}/lib/clang/${clang_version} -rtlib=compiler-rt")
endif()

if(TARGET_CPU STREQUAL "x86_64")
    set(ld_m_flag "i386pep")
    set(crt_lib "--disable-lib32 --enable-lib64")
    set(libprefix "lib64")
    set(ARCH_FLAGS "-march=${MARCH}")
    set(ARCH_FLAGS_FORCE "-mtune=${MTUNE} ${MARCH_EXTRA_FEATURES} -mavx -mavx2 -mfma -mbmi -mbmi2 -mf16c -mlzcnt -mmovbe -mpopcnt -maes -mpclmul")
    set(OPT_FLAGS "-fveclib=libmvec")
    set(MLLVM_FLAGS "${llvm_mllvm} -mllvm -pgso=false")
    set(libc_strlen_builtin "0")
    set(libc_memchr_vector_type "arch_vector")
    set(OPT_FLAGS "${OPT_FLAGS} -Wa,-msse2avx -mno-vzeroupper -Xclang -target-feature -Xclang -slow-3ops-lea -Xclang -target-feature -Xclang +fast-lzcnt -Xclang -target-feature -Xclang +fast-bextr -Xclang -target-feature -Xclang +fast-movbe -Xclang -target-feature -Xclang +fast-imm16")
    set(MLLVM_FLAGS "${MLLVM_FLAGS} -mllvm -x86-use-vzeroupper=false")
    if(MARCH_HAS_AVX512)
        set(MLLVM_FLAGS "${MLLVM_FLAGS} -mllvm -lv-strided-pointer-ivs -mllvm -enable-loadstore-runtime-interleave=false")
        set(OPT_FLAGS "${OPT_FLAGS} -mprefer-vector-width=512")
        set(ARCH_FLAGS_FORCE "${ARCH_FLAGS_FORCE} -mavx512f -mavx512vl -mavx512cd -mavx512bw -mavx512dq")
        set(libc_strlen_builtin "1")
        if(MARCH_HAS_AVX512VNNI)
            set(OPT_FLAGS "${OPT_FLAGS} -Xclang -target-feature -Xclang +fast-dpwssd")
            set(ARCH_FLAGS_FORCE "${ARCH_FLAGS_FORCE} -mavx512vnni")
        endif()
        if(MARCH_HAS_AVX512ICL)
            set(ARCH_FLAGS_FORCE "${ARCH_FLAGS_FORCE} -mavx512ifma -mavx512vbmi -mavx512vbmi2 -mavx512vpopcntdq -mavx512bitalg -mgfni -mvaes -mvpclmulqdq")
        endif()
        if(MARCH_HAS_AVX512SPR)
            set(ARCH_FLAGS_FORCE "${ARCH_FLAGS_FORCE} -mavx10.1")
        endif()
        set(libcxx_vector_width
            COMMAND ${EXEC} sed -i [['s/__native_vector_size = 32/__native_vector_size = 64/g']] <SOURCE_DIR>/libcxx/include/__algorithm/simd_utils.h
            COMMAND ${EXEC} sed -i [['s/__native_vector_size = 32/__native_vector_size = 64/g']] <SOURCE_DIR>/libcxx/include/__cxx03/__algorithm/simd_utils.h
        )
    else()
        set(LLVM_ENABLE_UNSAFE_X86_AVX512_VFABI OFF)
        if(MARCH_HAS_AVXADL)
            set(OPT_FLAGS "${OPT_FLAGS} -Xclang -target-feature -Xclang +fast-dpwssd")
            set(ARCH_FLAGS_FORCE "${ARCH_FLAGS_FORCE} -mavxvnni -mgfni -mvaes -mvpclmulqdq")
        else()
            set(OPT_FLAGS "${OPT_FLAGS} -mno-gather")
        endif()
        set(libcxx_vector_width
            COMMAND true
        )
    endif()
    if(MARCH_HAS_APX)
        set(ARCH_FLAGS_FORCE "${ARCH_FLAGS_FORCE} -fwinx64-eh-unwind=v3 -mapxf -mavx10.2 -mavxifma -mavxvnni -mavxvnniint16 -mavxvnniint8 -mavxneconvert -mapx-features=egpr,push2pop2,ppx,ndd,ccmp,nf,cf,zu,jmpabs -mtune=diamondrapids")
        set(OPT_FLAGS "${OPT_FLAGS} -Xclang -target-feature -Xclang +prefer-ndd-mem -Xclang -target-feature -Xclang +prefer-cf-mem-operand -Xclang -target-feature -Xclang -prefer-legacy-setcc")
        set(MLLVM_FLAGS "${MLLVM_FLAGS} -mllvm -x86-enable-apx-for-relocation")
    else()
        if(FORCE_UNWINDV3)
            set(ARCH_FLAGS_FORCE "${ARCH_FLAGS_FORCE} -fwinx64-eh-unwind=v3")
        else()
            set(ARCH_FLAGS_FORCE "${ARCH_FLAGS_FORCE} -fwinx64-eh-unwind=v2-best-effort")
            set(MLLVM_FLAGS "${MLLVM_FLAGS} -mllvm -x86-wineh-unwindv2-instruction-count-threshold=500")
            set(MLLVM_FLAGS_WHEN_CONF "-mllvm -x86-wineh-unwindv2-instruction-count-threshold=500")
        endif()
    endif()
elseif(TARGET_CPU STREQUAL "aarch64")
    set(ld_m_flag "arm64pe")
    set(crt_lib "--disable-lib32 --disable-lib64 --enable-libarm64")
    set(libprefix "libarm64")
    if(MARCH_IS_CPU)
        set(ARCH_FLAGS "-mcpu=${MARCH}+crypto${MARCH_EXTRA_FEATURES}")
    else()
        set(ARCH_FLAGS "-march=${MARCH}+crypto${MARCH_EXTRA_FEATURES}")
    endif()
    set(OPT_FLAGS "-fveclib=SLEEF")
    set(MLLVM_FLAGS "${llvm_mllvm} -mllvm -pgso=false")
    set(libc_strlen_builtin "0")
    set(libc_memchr_vector_type "clang_vector")
    set(ARCH_FLAGS_FORCE "-mtune=${MTUNE} -Xclang -target-feature -Xclang +crypto -Xclang -target-feature -Xclang +aggressive-fma")
    if(MARCH_HAS_FP16)
        set(ARCH_FLAGS_FORCE "${ARCH_FLAGS_FORCE} -Xclang -target-feature -Xclang +fullfp16")
    endif()
    if(MARCH_HAS_BF16)
        set(ARCH_FLAGS_FORCE "${ARCH_FLAGS_FORCE} -Xclang -target-feature -Xclang +bf16")
    endif()
    if(MARCH_HAS_DOTPROD)
        set(ARCH_FLAGS_FORCE "${ARCH_FLAGS_FORCE} -Xclang -target-feature -Xclang +dotprod")
    endif()
    if(MARCH_HAS_I8MM)
        set(ARCH_FLAGS_FORCE "${ARCH_FLAGS_FORCE} -Xclang -target-feature -Xclang +i8mm")
    endif()
    if(MARCH_HAS_JSVT)
        set(ARCH_FLAGS_FORCE "${ARCH_FLAGS_FORCE} -Xclang -target-feature -Xclang +jsconv")
    endif()
    if(MARCH_HAS_FP16_FML)
        set(ARCH_FLAGS_FORCE "${ARCH_FLAGS_FORCE} -Xclang -target-feature -Xclang +fp16fml")
    endif()
    if(MARCH_HAS_AES)
        set(ARCH_FLAGS_FORCE "${ARCH_FLAGS_FORCE} -Xclang -target-feature -Xclang +aes")
    endif()
    if(MARCH_HAS_SHA3)
        set(ARCH_FLAGS_FORCE "${ARCH_FLAGS_FORCE} -Xclang -target-feature -Xclang +sha3")
    endif()
    if(MARCH_HAS_SVE)
        set(ARCH_FLAGS_FORCE "${ARCH_FLAGS_FORCE} -Xclang -target-feature -Xclang +sve")
        set(MLLVM_FLAGS "${MLLVM_FLAGS} -mllvm -tail-folding-policy=prefer-fold-tail -mllvm -sve-tail-folding=all -mllvm -lv-strided-pointer-ivs")
        set(OPT_FLAGS "${OPT_FLAGS} -msve-vector-bits=128")
        set(libc_strlen_builtin "1")
    endif()
    if(MARCH_HAS_SVE2)
        set(ARCH_FLAGS_FORCE "${ARCH_FLAGS_FORCE} -Xclang -target-feature -Xclang +sve2 -Xclang -target-feature -Xclang +sve-bitperm -Xclang -target-feature -Xclang +v9a")
        set(MLLVM_FLAGS "${MLLVM_FLAGS} -mllvm -enable-histogram-loop-vectorization")
    endif()
    if(MARCH_HAS_CSSC)
        set(ARCH_FLAGS_FORCE "${ARCH_FLAGS_FORCE} -Xclang -target-feature -Xclang +cssc")
    endif()
    set(libcxx_vector_width
        COMMAND true
    )
endif()

if(LLVM_ENABLE_UNSAFE_X86_AVX512_VFABI)
    set(llvm_patch "llvm-custom-VecFuncs-changes-avx512.patch")
else()
    set(llvm_patch "llvm-custom-VecFuncs-changes.patch")
endif()
if(LLVM_HOST_LIBCXX_FORCE_VECTOR_SIZE_512)
    set(libcxx_host_vector_width
        COMMAND ${EXEC} sed -i [['s/__native_vector_size = 32/__native_vector_size = 64/g']] <SOURCE_DIR>/libcxx/include/__algorithm/simd_utils.h
        COMMAND ${EXEC} sed -i [['s/__native_vector_size = 32/__native_vector_size = 64/g']] <SOURCE_DIR>/libcxx/include/__cxx03/__algorithm/simd_utils.h
    )
else()
    set(libcxx_host_vector_width
        COMMAND true
    )
endif()

set(cmake_conf_args
    -GNinja
    -DCMAKE_BUILD_TYPE=Release
    -DCMAKE_INSTALL_PREFIX=${MINGW_INSTALL_PREFIX}
    -DCMAKE_TOOLCHAIN_FILE=${TOOLCHAIN_FILE}
    -DBUILD_SHARED_LIBS=OFF
    -DBUILD_TESTING=OFF
    -DCMAKE_C_STANDARD=17
    -DCMAKE_CXX_STANDARD=20
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5
    -DCMAKE_TRY_COMPILE_TARGET_TYPE=STATIC_LIBRARY
)
