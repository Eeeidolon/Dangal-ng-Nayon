# Music handoff for Claude

These five MP3s were uploaded by the user for Dangal ng Nayon. Original filenames and file bytes are preserved. They are staged for integration into the Godot 4.8 standard project; no playback code or loop settings have been added.

## Intended track mapping

| Use | Source file | Playback | Source duration |
| --- | --- | --- | --- |
| Main menu | `Island Menu Theme.mp3` | Loop | 184.680 s |
| Village and management screens | `Island Game Loop.mp3` | Loop | 199.920 s |
| Arena combat | `Pixelated Kulintang Clash.mp3` | Loop | 60.048 s |
| Player victory | `Pride of the Village.mp3` | Play once | 7.560 s |
| Player defeat | `The Final Pitch.mp3` | Play once | 6.840 s |

## Integration requested by the user

- Use a persistent music controller and a music bus separate from combat/interface sound effects. Save separate music and sound-effects volume preferences.
- Play the appropriate looping track for the main menu, village/management screens, and arena combat. Do not restart a track when moving between related screens that share it, and prevent overlapping tracks. Crossfade between looping tracks.
- Stop arena music when combat ends. Play the appropriate victory or defeat cue once, then resume the appropriate looping track when the player leaves the results screen. Include campaign, quick battle, rematches, replays, and return-to-menu transitions in verification; avoid duplicate result cues.
- Audition loop boundaries and inspect encoder delay, padding, silence, or an outro before configuring loop points. The uploaded tracks are source material, not verified seamless loops. Preserve these originals if derived, trimmed or crossfaded loop files are needed. Keep victory and defeat non-looping.
- Balance the music against existing weapon impacts and interface sounds, and test persisted volume controls and clean loop transitions in Godot and the supported export.

## Checks already performed

All five files report stereo MP3 audio at 48 kHz, were fully decoded with FFmpeg without errors, and match the uploaded source bytes by SHA-256. Embedded cover art/metadata is preserved. Playback in Godot, loudness, musical loop seams, and gameplay integration have not been validated in this asset handoff.
