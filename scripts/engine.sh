set -eu
s=work/whisper.cpp-1.8.2
b=work/portable
g=$b/ggml/src
cmake -S "$s" -B "$b" -DCMAKE_BUILD_TYPE=Release -DCMAKE_OSX_DEPLOYMENT_TARGET=14.0 -DGGML_NATIVE=OFF -DGGML_METAL_EMBED_LIBRARY=ON -DBUILD_SHARED_LIBS=OFF -DWHISPER_BUILD_TESTS=OFF
cmake --build $b --target whisper -j 6
clang++ -std=c++17 -O3 -mmacosx-version-min=14.0 -I$s/include -I$s/ggml/include worker.cpp $b/src/libwhisper.a $g/libggml.a $g/libggml-cpu.a $g/ggml-blas/libggml-blas.a $g/ggml-metal/libggml-metal.a $g/libggml-base.a -framework Accelerate -framework Metal -framework Foundation -framework MetalKit -o work/murmur-engine
