# Music handoff for Claude

The five user-uploaded MP3s remain unchanged as source recordings. For the three repeating music tracks, use the edited gapless Ogg Vorbis files below instead of looping the original MP3s. They are played by `scripts/music.gd`; see "Integration" below.

## Playback assets

| Use | Playback file, relative to this folder | Playback | Duration |
| --- | --- | --- | --- |
| Main menu | `loops/menu_loop.ogg` | Loop whole file, offset 0 | 126.195 s |
| Village and management screens | `loops/village_loop.ogg` | Loop whole file, offset 0 | 122.215 s |
| Arena combat | `loops/arena_loop.ogg` | Loop whole file, offset 0 | 44.311 s |
| Player victory | `Pride of the Village.mp3` | Play once | 7.560 s |
| Player defeat | `The Final Pitch.mp3` | Play once | 6.840 s |

The Ogg import files enable `loop=true` with `loop_offset=0`. Keep those settings on import. Use one player for the active music track; do not add another overlap or restart the stream at each loop. If loading Ogg files directly from disk rather than through Godot's resource importer, enable `AudioStreamOggVorbis.loop` explicitly.

## Loop edits

- `Island Menu Theme.mp3` → `loops/menu_loop.ogg`.
- `Island Game Loop.mp3` → `loops/village_loop.ogg`.
- `Pixelated Kulintang Clash.mp3` → `loops/arena_loop.ogg`.
- Selected rhythmically aligned, harmonically similar passages and excluded the introductory silence and quiet endings. Estimated phrase lengths are 44, 40 and 24 bars respectively; these are edits of generated performances, not a fixed-tempo score.
- Crossfaded the final estimated bar into the source audio immediately preceding each chosen start. Smooth, correlation-compensated crossfade weights preserve energy and connect the wrap to a continuous source waveform. No fade to silence is applied at the repeat.
- Exported stereo 48 kHz Ogg Vorbis for sample-accurate, gapless whole-file looping. `loops/manifest.json` records sample ranges, source SHA-256 digests, crossfade lengths, gains and decoded boundary checks.
- Rebuild from the original MP3s with `python3 tools/build_music_loops.py` from this Godot project folder (requires NumPy and FFmpeg). Godot's checked-in `.ogg.import` settings retain looping after rebuilding.

## Integration

Done in `scripts/music.gd`, `scripts/sound_board.gd` and `default_bus_layout.tres`, checked by `tests/music.gd`:

- One persistent `Music` node, one player for each loop. `main._music()` names what fits every frame; naming what already plays does nothing. Loops cross in 1.4 s, never more than two at once. The menu and the village go on where they were left, the arena begins with its first bar.
- Menu loop: main menu, and the screens where a quick battle is put together. Village loop: village, village hall, campaign pages, choosing fighters, and "Face to face" before a campaign or free fight. Arena loop: from the first step to the last blow.
- The last blow fades the arena out in half a second. The result tune starts once every loop is silent. Your side is the left one, also in Quick Battle. A replay has the arena loop but no second tune; a rematch is a new fight and has its own.
- Buses: Music; Effects; and Crowd, which goes through Effects and steps back 9 dB while a result tune plays. The harvest drums only play with the music turned off, so that two rhythms never run together.
- In the browser music is streamed, not decoded whole at once, with a 200 ms buffer. Sound effects do not pass through that buffer.

What was asked for:


- Use a persistent music controller and a music bus separate from combat/interface sound effects. Save separate music and sound-effects volume preferences.
- Play the appropriate loop for the menu, village/management screens, and arena. Do not restart it when moving between related screens that share it. Crossfade between different tracks and prevent unintended overlap.
- Stop arena music when combat ends. Play victory or defeat once, then resume the appropriate music when the player leaves the results screen. Verify campaign, quick battle, rematches, replays and return-to-menu transitions, avoiding duplicate result cues.
- Keep the result cues non-looping and balance music against weapon impacts and interface sounds. Audition the edited musical transitions in the actual game mix and supported export when integrating.

## Validation

Original MP3s fully decode and remain byte-identical to their uploads. Each edited Ogg decodes to exactly the expected sample count with no padding gap, clipping or quiet repeat boundary; decoded wrap discontinuities are within local waveform-slope limits. Automated Godot 4.8 checks load all three imported resources, confirm loop settings, and play from near the end through a successful wrap. These checks establish file and playback continuity; gameplay routing, volume controls and the mix are covered by the integration above.
