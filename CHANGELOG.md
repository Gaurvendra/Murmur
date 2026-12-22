# Release history

## 1.4.1 · Voice snippets, local history and per-app dictation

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

## 1.3.0 · First public release

- Keep the selected model in memory and release it before switching models.
- Start transcription at pauses in Quick mode. Full context waits for the complete recording.
- Process microphone audio in memory, without temporary recording files.
- Reuse the first audio encoding for language detection and transcription. Clear attention buffers between recordings of different lengths.
- Walk through microphone and Accessibility setup one permission at a time.
- Display the loaded model and processor. Show English translation when Large v3 is selected.

## 1.2 · Local preview

Added three bundled models, model switching, translation and an in-app dictation test.

## 1.1 · Local preview

Added language selection, decoding controls, processor preferences and offline packaging.

## 1.0 · Local preview

Introduced hold-to-dictate with Fn, a floating waveform and insertion at the cursor.
