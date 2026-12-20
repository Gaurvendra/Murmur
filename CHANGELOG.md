# Release history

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
