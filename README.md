<p align="center">
  <img src="assets/dictation.gif" width="100%" alt="Murmur offline dictation demo. Hold Fn to record, then release to insert the transcript in a note.">
</p>

<h1 align="center">Murmur · Offline dictation for Mac</h1>

<p align="center">Hold <kbd>Fn</kbd> to speak. Release to type at your cursor.<br>Three Whisper models run on your Mac, even with Wi-Fi off.</p>

<p align="center">
  <strong><a href="https://drive.google.com/uc?export=download&amp;id=1MYuEfX2tEiDmPP_HFTVS4kaJ2tUfID75">↓ Download Murmur 1.4.1</a></strong> &nbsp; · &nbsp; Apple silicon &nbsp; · &nbsp; macOS 14+ &nbsp; · &nbsp; 4.9 GB
</p>

<p align="center">
  <a href="#install">Install</a> &nbsp; · &nbsp; <a href="#voice-snippets-and-corrections">Voice snippets</a> &nbsp; · &nbsp; <a href="#privacy">Privacy</a> &nbsp; · &nbsp; <a href="#build-from-source">Build from source</a> &nbsp; · &nbsp; <a href="https://github.com/Gaurvendra/Murmur/releases/tag/v1.4.1">Release notes</a> &nbsp; · &nbsp; <a href="CHANGELOG.md">Changelog</a>
</p>

## Install

[**Download Murmur 1.4.1 for Mac (.dmg, 4.9 GB)**](https://drive.google.com/uc?export=download&id=1MYuEfX2tEiDmPP_HFTVS4kaJ2tUfID75)

The DMG includes the transcription engine and all three Whisper models. After downloading, you can transfer the DMG to an offline Mac and install it there.

1. If Google Drive says the file is too large to scan, choose **Download anyway**.
2. Quit any running copy of Murmur. Open **Murmur-1.4.1-Offline.dmg**, drag **Murmur** into **Applications**, and open it from Applications.

The installed app uses about 5.3 GB. For an offline install, copy the DMG to an exFAT or APFS drive. The file exceeds the FAT32 size limit. [Verify the DMG checksum](SHA256SUMS.txt).

### First launch on macOS

This build is not Apple-notarized. If macOS says it cannot verify the developer or check Murmur for malicious software, dismiss the alert. If you trust the release download, go to **System Settings → Privacy & Security**, scroll to **Security**, choose **Open Anyway** for Murmur, and confirm. This creates an exception for Murmur. If macOS says the app is damaged or will damage your computer, stop. [Apple’s guidance on opening apps safely](https://support.apple.com/en-us/102445)

### Give Murmur permission

1. **Microphone** lets Murmur record while you hold Fn. In Murmur, choose **Allow microphone** and select **Allow** in the macOS prompt. You can also enable Murmur under **System Settings → Privacy & Security → Microphone**.
2. **Accessibility** lets Murmur detect the global Fn shortcut and insert the transcript in the focused app. In Murmur, choose **Allow Accessibility** and open System Settings. Under **Privacy & Security → Accessibility**, turn on **Murmur**. If it is missing, click **+**, select **Applications → Murmur**, and turn it on. Authenticate if macOS asks.
3. When Murmur says **Ready to dictate**, click a text field, hold **Fn / 🌐**, speak, and release to insert the text.

**Upgrading from 1.3?** If Murmur still says **Setup needed** with Accessibility enabled, quit Murmur. Select the old Murmur entry in Accessibility, click **−**, then **+**, choose **Applications → Murmur**, enable it and reopen the app.

## What's new in 1.4.1

A waveform shows which model is loading when Murmur starts. Once it loads, Home shows readiness or guides you through permissions. Sidebar hover effects, smooth page transitions and animated counters respect Reduce Motion. The resizable window supports light and dark appearances and includes a recording indicator. Click the menu bar waveform and choose **Open Murmur** to return to it.

| Page | What you can do |
| --- | --- |
| Home | Check readiness and the loaded model and processor. Pause or resume Fn dictation, record a test, and see recent text, today's words, dictation count and estimated time saved. Pause is also available in the menu bar. |
| History | Search by text or app, copy a transcript, fix a mistake, delete one entry or clear the list. |
| Dictionary | Save names, capitalization and phrase replacements. Search, edit or remove rules. Matching ignores case and uses whole words or phrases. |
| Snippets | Say a saved phrase on its own to insert a multiline template, including the current date or time. Create, copy, edit or delete snippets locally. |
| Styles | Preview the default style and choose separate styles and insertion methods for individual apps. |
| Speech model | Select one of three bundled models, check its precision and size, and choose language, decoding accuracy, response mode and GPU or CPU processing. Large v3 also translates speech into English. |
| Settings | Control local history, reveal the storage folder, adjust typing speed and open macOS permission settings. |
| About | Check the installed version and read the bundled OpenAI and whisper.cpp licenses. |

**History is on by default.** Murmur saves text, destination app, timestamp and duration in plain text on your Mac. It discards microphone audio after processing. Turn off **Settings → Save dictations on this Mac** to stop saving new entries. Use **Clear history** to erase previous entries. Tests are excluded. Daily totals use saved entries, and estimated time saved subtracts recording time from typing time at your chosen speed (40 words per minute by default).

## Voice snippets and corrections

![Illustration of a custom daily update voice snippet inserting Completed and Next fields](assets/snippet.gif)

In **Snippets → Customize example**, save the daily update template. Hold Fn and say “daily update” by itself to insert a checklist with today's date. Customize the trigger and text for sign-offs, meeting notes or recurring prompts. Use `{{date}}` and `{{time}}` for local values. Snippets match the entire transcript, ignoring case and surrounding punctuation. Verbatim bypasses them.

If Whisper writes “cloud code” when you say “Claude Code”, open **History → Fix**, correct the transcript, and select **Remember a replacement for future dictations**. Enter `cloud code` and `Claude Code`, then choose **Save fix**. This updates your local copy and adds a Dictionary rule. To fix just one entry, leave the checkbox off. Changes apply to saved text and future output. Text already pasted into other apps stays as it was.

## Choose how text appears

In **Styles**, choose a default or use **Add application** to set an override for the app in front when you press Fn.

- **Neutral** applies the dictionary and preserves Whisper's punctuation.
- **Formal** expands common English contractions and adds a final period where appropriate.
- **Casual** shortens common English phrases and removes a single trailing period.
- **Verbatim** delivers the model's own output, skipping style and dictionary changes.

These edits use local rules. Saving a replacement does not retrain Whisper. Choose **⌘V** to paste normally, **⌥⇧⌘V** to match formatting in compatible apps, **Type directly** for keyboard input or **Copy only** to paste later.

## Dictate

Click an editable text field, hold **Fn / 🌐**, speak while the waveform is visible, then release. Keep the destination app focused while the transcript finishes. Open the waveform menu and choose **Copy Last Transcript** if focus changed. **Home → Record test** lets you try a recording inside Murmur before enabling global insertion.

| Model | Weight size | Choose it for |
| --- | ---: | --- |
| Turbo Original · Q5_0 | 574 MB | Compact multilingual dictation with the smallest memory footprint |
| Turbo · FP16 | 1.62 GB | Everyday dictation with full-precision Turbo weights |
| Large v3 · FP16 | 3.10 GB | Full decoder and optional translation into English |

Only the selected model runs. Switching models releases the previous engine. Wait for the model name and processor to appear before dictating.

- **Spoken language** supports auto-detection or a manual choice from 100 languages. Select a language for short prompts.
- **Quick** processes phrases during pauses. **Full context** waits until release and can help with missed or repeated words.
- **Large v3** exposes **Dictate** and **Translate to English**. Both Turbo variants keep the spoken language.
- **Speech model** offers Fast, Balanced and Thorough decoding, automatic Metal acceleration and CPU-only operation.

## Edit your dictation with Refine

[Refine](https://github.com/Gaurvendra/Refine) is a separate offline English writing app for Apple silicon Macs. Murmur works as usual without it. Refine also works with typed text and needs no microphone access.

**To review a transcript before pasting it elsewhere**

1. Install [Refine](https://github.com/Gaurvendra/Refine#get-refine). In Refine, open **Advanced** and turn on **Enable Murmur handoff**.
2. Start with an empty Refine draft and click **Dictate with Murmur**. Keep the draft focused, hold **Fn**, speak, then release.
3. Murmur inserts the transcript into Refine. Refine automatically edits the next text entered in that field. Review the suggestion, click **Copy** and paste it where you need it.

**To edit text already in another app**, select the words Murmur inserted and press **Option–Command–R**. Choose **Replace** or **Copy**. Refine needs its own Accessibility permission for selected text. If the app does not expose the selection, paste the text into Refine manually.

The handoff is off by default. It does not intercept Fn or automatically rewrite dictation across other apps. To turn it off, disable the handoff in Refine's Advanced settings.

## Earlier benchmarks (1.2 and 1.3)

Median processing time over three warmed runs on a 16 GB M3 MacBook Air with Fast decoding and automatic language detection. Each run used a complete recording. These measurements exclude model loading and pasting into the target app.

| Model | 11 s English, v1.2 → v1.3 Quick | 3.63 s Spanish, v1.2 → v1.3 Quick |
| --- | ---: | ---: |
| Turbo Original | 3.26 → 0.73 s | 3.25 → 0.48 s |
| Turbo | 3.33 → 0.72 s | 3.30 → 0.50 s |
| Large v3 | 5.49 → 1.41 s | 5.24 → 0.89 s |

Two short clips do not establish general recognition accuracy. Results vary with language, noise, pauses and hardware. Review important text before sending it.

## Privacy

History is enabled by default. Turn it off under **Settings → Save dictations on this Mac**. No API key or subscription is required. The local library is stored in `~/Library/Application Support/Murmur/Library.json`. Speech is processed locally in memory. The app keeps the latest transcript in memory until you quit. Standard paste temporarily uses the system clipboard and attempts to restore its prior contents. Clipboard managers and the destination app may retain pasted text. No cloud transcription account is needed.

## Troubleshooting

| Symptom | What to do |
| --- | --- |
| Fn opens emoji | In System Settings → Keyboard, change the Globe key action to **Do Nothing**. Check for other dictation apps using Fn. |
| Accessibility is on but Fn fails after an update | Quit Murmur. In Privacy & Security → Accessibility, remove the old Murmur entry using **−**, add **Applications/Murmur.app** with **+**, enable it and reopen Murmur. |
| No audio | Check Privacy & Security → Microphone and the input device in Sound. Try **Home → Record test**. |
| Unexpected words | Choose a specific language, switch to Full context, or try Large v3. |

## Build from source

Use an Apple silicon Mac with Xcode Command Line Tools, CMake, Python 3 and a recent Swift compiler. The first build fetches three checksum-pinned weights from [whisper.cpp’s model collection](https://huggingface.co/ggerganov/whisper.cpp). For offline builds, copy the three .bin files from an installed Murmur.app/Contents/Resources into the project’s work/ directory first.

```bash
git clone https://github.com/Gaurvendra/Murmur.git
cd Murmur
./build.sh
open work/prod/Murmur.app
```

Run `./build.sh --package` to create `outputs/Murmur-1.4.1.pkg`. Building and packaging need extra disk space. Use one installed copy at a time to avoid conflicting permissions.

The Swift app handles recording, settings and Fn events. [Engine.swift](Engine.swift) sends PCM audio through a local pipe to [worker.cpp](worker.cpp). The project includes the upstream whisper.cpp v1.8.2 source archive and a [small patch](patches/whisper.patch) for encoder reuse and attention-buffer clearing. See the [OpenAI Whisper](licenses/OpenAI-LICENSE.txt) and [whisper.cpp](licenses/Whisper-LICENSE.txt) licenses for third-party terms.
