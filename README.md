<p align="center"><img src="assets/icon.png" width="96" alt="Murmur waveform"></p>

# Murmur

**Hold Fn, speak, and release to type.** Murmur is a native macOS menu bar app for offline dictation. Use it to draft a message, write notes, or fill a text field without switching windows or sending audio to a transcription service.

[**Download for Mac**](https://github.com/Gaurvendra/Murmur/releases/download/v1.3.0/Download-Murmur-1.3.zip) · [All installer files](https://github.com/Gaurvendra/Murmur/releases/tag/v1.3.0) · [Release history](CHANGELOG.md) · [Build from source](#build-from-source)

**Apple silicon · macOS 14 or later · No API key, subscription or runtime downloads**

## Install

The download above is a small Mac helper. It fetches a **4.88 GB offline installer** in six parts from this release, checks each part and the assembled package, then opens Apple Installer. GitHub limits individual release assets to [under 2 GiB](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases#storage-and-bandwidth-quotas). All three models and the transcription engine are inside the package.

1. Download and unzip **Download-Murmur-1.3.zip** in a writable folder. Allow about 20 GB of free space for download, assembly and installation. The installed app uses about 5.3 GB.
2. Double-click **Download-Murmur.command**. Keep Terminal open until the installer appears. You can [inspect the helper](Download-Murmur.command) first. If interrupted, run it again in the same folder.
3. Follow the installer, then open **Applications → Murmur**. Quit any earlier copy before upgrading.
4. Choose **Allow microphone** and approve the macOS prompt.
5. Choose **Allow Accessibility → Open System Settings**. Turn on the switch next to **Murmur**. This enables the global Fn shortcut and text insertion. Look for **Ready to dictate**.

The app is locally signed. The installer and helper are not Apple-notarized. macOS may block them. Verify the download and follow [Apple’s instructions for opening trusted apps](https://support.apple.com/en-us/102445) if you choose to proceed. Keep Gatekeeper enabled.

### Install on a Mac with no internet

Run the helper on a connected Mac. When Installer opens, quit it and copy **Murmur-1.3.pkg** to the offline Mac using a drive that supports files larger than 4 GB, such as exFAT or APFS. Double-click the package there. Once installed, you can delete the downloaded parts.

Alternatively, download **part01 through part06** and **SHA256SUMS.txt** from the [release](https://github.com/Gaurvendra/Murmur/releases/tag/v1.3.0) into one empty folder. Open Terminal in that folder and run:

```bash
cat Murmur-1.3.pkg.part0{1,2,3,4,5,6} > Murmur-1.3.pkg
shasum -a 256 -c SHA256SUMS.txt && open Murmur-1.3.pkg
```

The complete package SHA-256 is `bfa45e294bf1fb0e43d63572cd955a4b305414cf92591b520d098edcf7d5539b`. GitHub’s **Source code** archives contain the project files. Use the release assets for the offline installer.

## Dictate

Click an editable text field, hold **Fn / 🌐**, speak while the waveform is visible, then release. Keep the destination app focused while the transcript finishes. Use the waveform menu to reopen **Settings** or **Copy Last Transcript** if focus changed. **Test dictation** lets you try a recording inside Murmur before enabling global insertion.

| Model | Weight size | Choose it for |
| --- | ---: | --- |
| Turbo Original · Q5_0 | 574 MB | Compact multilingual dictation with the smallest memory footprint |
| Turbo · FP16 | 1.62 GB | Everyday dictation with full-precision Turbo weights |
| Large v3 · FP16 | 3.10 GB | Full decoder and optional translation into English |

Only the selected model runs. Switching models releases the previous engine. Wait for the model name and processor to appear before dictating.

- **Spoken language** supports auto-detection or a manual choice from 100 languages. Select a language for short prompts.
- **Quick** processes phrases during pauses. **Full context** waits until release and can help with missed or repeated words.
- **Large v3** exposes **Dictate** and **Translate to English**. Both Turbo variants keep the spoken language.
- **Advanced** offers Fast, Balanced and Thorough decoding, automatic Metal acceleration and CPU-only operation.

## Performance

Median processing time over three warmed runs on a 16 GB M3 MacBook Air with Fast decoding and automatic language detection. Each run used a complete recording. These measurements exclude model loading and pasting into the target app.

| Model | 11 s English, v1.2 → v1.3 Quick | 3.63 s Spanish, v1.2 → v1.3 Quick |
| --- | ---: | ---: |
| Turbo Original | 3.26 → 0.73 s | 3.25 → 0.48 s |
| Turbo | 3.33 → 0.72 s | 3.30 → 0.50 s |
| Large v3 | 5.49 → 1.41 s | 5.24 → 0.89 s |

Two short clips do not establish general recognition accuracy. Results vary with language, noise, pauses and hardware. Review important text before sending it.

## Privacy

Speech is processed locally in memory. The app keeps the latest transcript in memory until you quit. Automatic insertion temporarily uses the system clipboard and attempts to restore its prior contents. Clipboard managers and the destination app may retain pasted text. No cloud transcription account is needed.

## Troubleshooting

| Symptom | What to do |
| --- | --- |
| Fn opens emoji | In System Settings → Keyboard, change the Globe key action to **Do Nothing**. Check for other dictation apps using Fn. |
| Accessibility is on but Fn fails after an update | Quit Murmur. In Privacy & Security → Accessibility, remove the old Murmur entry using **−**, add **Applications/Murmur.app** with **+**, enable it and reopen Murmur. |
| No audio | Check Privacy & Security → Microphone and the input device in Sound. Try **Test dictation**. |
| Unexpected words | Choose a specific language, switch to Full context, or try Large v3. |
| Download fails verification | Delete only the failed part or its incomplete .partial file and retry. Never install a package that fails verification. |

## Build from source

Use an Apple silicon Mac with Xcode Command Line Tools, CMake, Python 3 and a recent Swift compiler. The first build fetches three checksum-pinned weights from [whisper.cpp’s model collection](https://huggingface.co/ggerganov/whisper.cpp). For offline builds, copy the three .bin files from an installed Murmur.app/Contents/Resources into the project’s work/ directory first.

```bash
git clone https://github.com/Gaurvendra/Murmur.git
cd Murmur
./build.sh
open work/prod/Murmur.app
```

Run `./build.sh --package` to create `outputs/Murmur-1.3.pkg`. Building and packaging need extra disk space. Use one installed copy at a time to avoid conflicting permissions.

The Swift app handles recording, settings and Fn events. [Engine.swift](Engine.swift) sends PCM audio through a local pipe to [worker.cpp](worker.cpp). The project includes the upstream whisper.cpp v1.8.2 source archive and a [small patch](patches/whisper.patch) for encoder reuse and attention-buffer clearing. See the [OpenAI Whisper](licenses/OpenAI-LICENSE.txt) and [whisper.cpp](licenses/Whisper-LICENSE.txt) licenses for third-party terms.
