#!/bin/sh
cmake -DTARGET_ARCH=x86_64-w64-mingw32 \
-DMARCH=native \
-DMTUNE=native \
-DFORCE_UNWINDV3=ON \
-DUSE_FULLLTO_FOR_DEVIRT=OFF \
-DMARCH_EXTRA_FEATURES="" \
-DMARCH_NAME=-native \
-DLLVM_ENABLE_LTO=Thin \
-DLLVM_ENABLE_UNSAFE_X86_AVX512_VFABI=ON \
-DLLVM_HOST_LIBCXX_FORCE_VECTOR_SIZE_512=ON \
-DENABLE_CCACHE=OFF \
-DCCACHE_MAXSIZE=8G \
-DCLANG_PACKAGES_PGO=USE \
-DCLANG_PACKAGES_PROFDATA_FILE="/build/pgo.profdata" \
-DCLANG_FLAGS="" \
-DTOOLCHAIN_FLAGS="-mprefer-vector-width=512 -Xclang -target-feature -Xclang +fast-dpwssd -Xclang -target-feature -Xclang +fast-lzcnt -Xclang -target-feature -Xclang +fast-bextr -Xclang -target-feature -Xclang +fast-movbe -Xclang -target-feature -Xclang +fast-imm16 -Wl,-mllvm,-lv-strided-pointer-ivs,-mllvm,-enable-loadstore-runtime-interleave=false" \
-DCUSTOM_LIBCXX=ON \
-DCUSTOM_COMPILER_RT=ON \
-DQT_DISABLE_CCACHE=ON \
-G Ninja \
-B /build
./utils/download.sh
