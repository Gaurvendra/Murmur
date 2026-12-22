set -eu
app=work/prod/Murmur.app
c=$app/Contents
mkdir -p "$c/MacOS" "$c/Resources"
cp work/murmur-engine "$c/MacOS/"
cp work/large-v3.bin work/large-v3-turbo.bin licenses/OpenAI-LICENSE.txt work/model.bin licenses/Whisper-LICENSE.txt assets/Murmur.icns "$c/Resources/"
cp Info.plist "$c/"
swiftc -target arm64-apple-macos14.0 -O Engine.swift Benchmark.swift Settings.swift Library.swift Dashboard.swift Languages.swift -module-cache-path work/shortcut-cache main.swift Shortcut.swift -o "$c/MacOS/Murmur"
codesign --force --sign - "$c/MacOS/murmur-engine"
codesign --force --sign - "$app"
codesign --verify --deep --strict "$app"
