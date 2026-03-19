#!/bin/sh

mkdir -p ./build/{macos,ios,ios-simulator}

(cd ./build/macos && \
  cmake ../../third-party/CTranslate2 \
    -DWITH_ACCELERATE=ON \
    -DBUILD_SHARED_LIBS=OFF \
    -DOPENMP_RUNTIME=NONE \
    -DWITH_MKL=OFF \
    -DWITH_OPENBLAS=OFF \
    -DWITH_RUY=ON \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5
)

(cd ./build/ios && \
  cmake ../../third-party/CTranslate2 \
  -DCMAKE_TOOLCHAIN_FILE=../../third-party/ios-cmake/ios.toolchain.cmake \
  -DPLATFORM=OS64 \
  -DCPUINFO_BUILD_TOOLS=OFF \
  -DENABLE_BITCODE=OFF \
  -DWITH_ACCELERATE=ON \
  -DBUILD_SHARED_LIBS=OFF \
  -DOPENMP_RUNTIME=NONE \
  -DWITH_MKL=OFF \
  -DWITH_OPENBLAS=OFF \
  -DWITH_RUY=ON \
  -DCMAKE_POLICY_VERSION_MINIMUM=3.5
)

(cd ./build/ios-simulator && \
  cmake ../../third-party/CTranslate2 \
  -DCMAKE_TOOLCHAIN_FILE=../../third-party/ios-cmake/ios.toolchain.cmake \
  -DPLATFORM=SIMULATORARM64 \
  -DCPUINFO_BUILD_TOOLS=OFF \
  -DENABLE_BITCODE=OFF \
  -DWITH_ACCELERATE=ON \
  -DBUILD_SHARED_LIBS=OFF \
  -DOPENMP_RUNTIME=NONE \
  -DWITH_MKL=OFF \
  -DWITH_OPENBLAS=OFF \
  -DWITH_RUY=ON \
  -DCMAKE_POLICY_VERSION_MINIMUM=3.5
)

for arch in macos ios ios-simulator; do
  (cd ./build/$arch && make -j8) && \
  mkdir -p ./build/xc-tmp/$arch && \

  # this will warn on duplicate symbols
  libtool -static -o ./build/xc-tmp/$arch/libctranslate2.a $(find ./build/$arch -name '*.a' | sort)
done

# This could remove duplicate symbol conflicts and generate
# slightly smaller binaries.
# mkdir tmp && cd tmp
# for f in ../libs/*.a; do ar x $f; done
# ar rcs ../libmerged.a *.o
# cd .. && rm -rf tmp

# We can't have a module.modulemap in the root directory,
# it confuses the swift package manager.
cp ./module.modulemap.in ./third-party/CTranslate2/include/module.modulemap

rm -rf ./ctranslate2.xcframework

xcodebuild -create-xcframework \
  -library ./build/xc-tmp/macos/libctranslate2.a \
  -headers ./third-party/CTranslate2/include \
  -library ./build/xc-tmp/ios/libctranslate2.a \
  -headers ./third-party/CTranslate2/include \
  -library ./build/xc-tmp/ios-simulator/libctranslate2.a \
  -headers ./third-party/CTranslate2/include \
  -output ctranslate2.xcframework
