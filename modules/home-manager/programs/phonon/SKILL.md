---
name: phonon
description: Generate spoken audio (WAV) from text with the local Phonon text-to-speech model, and play it aloud. Use when asked to speak, read aloud, narrate, or make a voiceover or audio file.
---

# Phonon text-to-speech

Run the `phonon` command with bash. It is offline and fast, and speaks English only.

```sh
phonon --voice Zoey -o speech.wav -- "Text to speak."
```

- Save inside the workspace; output is always a 24 kHz mono WAV, whatever the extension.
- `--voice NAME` is optional. `phonon --list-voices` prints each voice with a description; pick one that fits.
- Speaking rate: `--condition duration_delta=-0.3` is faster, `0.3` slower. Keep it small.
- `--seed N` gives a different take of the same text.
- Write plain prose. Strip markdown, code, and URLs, which do not read well aloud.
- Long text: write it to a file and pass `"$(cat script.txt)"`.

Play a file only when the user wants to hear it:

```sh
pw-play speech.wav
```

Phonon only makes speech: no music, sound effects, or voice cloning.
