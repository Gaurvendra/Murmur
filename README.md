<p align="center"><img src="assets/icon.png" width="96" alt="Murmur waveform"></p>

# Murmur

**Hold Fn, speak, and release to type.** Murmur is a native macOS menu bar app for offline dictation. Use it to draft a message, write notes, or fill a text field without switching windows or sending audio to a transcription service.

[**Download Murmur 1.3 for Mac (.dmg, 4.9 GB)**](https://drive.google.com/uc?export=download&id=1fDG5WKOBKdrYeDLYANNcjeT9EwQN1Y3b) · [All installer files](https://github.com/Gaurvendra/Murmur/releases/tag/v1.3.0) · [Release history](CHANGELOG.md) · [Build from source](#build-from-source)

**Apple silicon · macOS 14 or later · No API key, subscription or runtime downloads**

## Install

[**Download Murmur 1.3 for Mac (.dmg, 4.9 GB)**](https://drive.google.com/uc?export=download&id=1fDG5WKOBKdrYeDLYANNcjeT9EwQN1Y3b)

Requires macOS 14 or later and an Apple silicon Mac. The DMG includes the transcription engine and all three Whisper models. After downloading, you can transfer the DMG to an offline Mac and install it there.

1. If Google Drive says the file is too large to scan, choose **Download anyway**.
2. Quit any running copy of Murmur. Open **Murmur-1.3-Offline.dmg**, drag **Murmur** into **Applications**, and open it from Applications.

### First launch on macOS

This build is not Apple-notarized. If macOS says it cannot verify the developer or check Murmur for malicious software, dismiss the alert. If you trust the release download, go to **System Settings → Privacy & Security**, scroll to **Security**, choose **Open Anyway** for Murmur, and confirm. This creates an exception for Murmur. If macOS says the app is damaged or will damage your computer, stop. [Apple’s guidance on opening apps safely](https://support.apple.com/en-us/102445)

### Give Murmur permission

1. **Microphone** lets Murmur record while you hold Fn. In Murmur, choose **Allow microphone** and select **Allow** in the macOS prompt. You can also enable Murmur under **System Settings → Privacy & Security → Microphone**.
2. **Accessibility** lets Murmur detect the global Fn shortcut and insert the transcript in the focused app. In Murmur, choose **Allow Accessibility** and open System Settings. Under **Privacy & Security → Accessibility**, turn on **Murmur**. If it is missing, click **+**, select **Applications → Murmur**, and turn it on. Authenticate if macOS asks.
3. When Murmur says **Ready to dictate**, click a text field, hold **Fn / 🌐**, speak, and release to insert the text.

### Split installer from GitHub

If you prefer GitHub-hosted files, download and unzip [Download-Murmur-1.3.zip](https://github.com/Gaurvendra/Murmur/releases/download/v1.3.0/Download-Murmur-1.3.zip), then double-click **Download-Murmur.command**. The helper downloads and verifies six parts, assembles **Murmur-1.3.pkg**, and opens Installer. Allow about 20 GB of free space for download, assembly, and installation.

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

## Edit your dictation with Refine

[Refine](https://github.com/Gaurvendra/Refine) is a separate offline English writing app for Apple silicon Macs. Murmur works as usual without it. Refine also works with typed text and needs no microphone access.

**To review a transcript before pasting it elsewhere**

1. Install [Refine](https://github.com/Gaurvendra/Refine#get-refine). In Refine, open **Advanced** and turn on **Enable Murmur handoff**.
2. Start with an empty Refine draft and click **Dictate with Murmur**. Keep the draft focused, hold **Fn**, speak, then release.
3. Murmur inserts the transcript into Refine. Refine automatically edits the next text entered in that field. Review the suggestion, click **Copy** and paste it where you need it.

**To edit text already in another app**, select the words Murmur inserted and press **Option–Command–R**. Choose **Replace** or **Copy**. Refine needs its own Accessibility permission for selected text. If the app does not expose the selection, paste the text into Refine manually.

The handoff is off by default. It does not intercept Fn or automatically rewrite dictation across other apps. To turn it off, disable the handoff in Refine's Advanced settings.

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
