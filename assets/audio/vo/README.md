# Voiceover (.mp3 / .wav), satu file per halaman.

- `page1-english.wav` — halaman 1 (durasi ±14,2 detik).
- `page2-english.mp3` — halaman 2 (durasi ±16,7 detik).

Naskah subtitle tiap halaman disimpan di `assets/srt/` dan disalin manual ke
`lib/features/story/story_configs.dart` (file .srt tidak dibaca otomatis oleh
app). Setiap mengganti audio, samakan juga cue subtitle-nya.
