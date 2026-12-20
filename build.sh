#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p work
fetch() {
    local dest="$1" hash="$2" url="$3"
    if [[ ! -f "$dest" ]]; then
        curl --fail --location --retry 3 --output "$dest.partial" "$url"
        echo "$hash  $dest.partial" | shasum -a 256 -c -
        mv "$dest.partial" "$dest"
    else
        echo "$hash  $dest" | shasum -a 256 -c -
    fi
}
echo "bcee25589bb8052d9e155369f6759a05729a2022d2a8085c1aa4345108523077  vendor/whisper.cpp-v1.8.2.tar.gz" | shasum -a 256 -c -
tar -xzf vendor/whisper.cpp-v1.8.2.tar.gz -C work
(cd work/whisper.cpp-1.8.2 && patch -p1 < ../../patches/whisper.patch)
sh scripts/engine.sh
base=https://huggingface.co/ggerganov/whisper.cpp/resolve/main
fetch work/model.bin 394221709cd5ad1f40c46e6031ca61bce88931e6e088c188294c6d5a55ffa7e2 "$base/ggml-large-v3-turbo-q5_0.bin"
fetch work/large-v3-turbo.bin 1fc70f774d38eb169993ac391eea357ef47c88757ef72ee5943879b7e8e2bc69 "$base/ggml-large-v3-turbo.bin"
fetch work/large-v3.bin 64d182b440b98d5203c4f9bd541544d84c605196c4f7b845dfa11fb23594d1e2 "$base/ggml-large-v3.bin"
sh scripts/app.sh
if [[ "${1:-}" == --package ]]; then sh scripts/package.sh; fi
