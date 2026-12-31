# Combat effects: art that makes the faster fighting land

The Godot fights now have sprints, strings of up to five blows, counters, clashes of two to four
beats and knockdowns. All body movement is animated in the rig with today's fighter parts, so
**no new fighter, weapon or body pose is needed**. What is missing is the picture at the moment of
contact: today it is a handful of tiny squares. Please draw the effects below.

Look at these first, they show the game as it is now:

- `reference_clash.png`: two weapons meeting, four beats, the last one breaks through
- `reference_string.png`: the end of a five-blow string and the knockdown
- `reference_rush_and_slip.png`: both sprint in, one slips past and counters from behind
- `../style_fighters.png` and `../style_weapons.png`: the art style

## File requirements

- One PNG for each effect, in `codex-art/from-codex/combat-effects/`, named as in the table.
- Transparent RGBA. Alpha is only 0 or 255. No background color, no soft or half transparent edges.
- One row of equal cells, first frame on the left, nothing crossing a cell border, 4 empty art
  pixels all round. **Draw one art pixel as a 4 x 4 block**, aligned to a grid that starts at the
  upper left corner, so a cell of 96 x 96 art pixels is 384 x 384 in the file. Godot scales it down.
- The anchor stays at the same spot in every frame of a sheet (see the table).
- Drawn for a fighter who faces **right**: the blow travels to the right. The game mirrors it.
- For scale: a standing fighter is about 85 art pixels tall, a Heavy Fighter about 100.

## Style

- The same chunky pixel art as the fighters: hard edges, three to four flat tones, no gradient,
  no glow, no blur. A dark brown outline (`#24130d`), one art pixel wide, only around the large shapes.
- Physical and believable: sparks from metal, splinters, sand and dust. No magic, flames,
  elemental colors, lettering, stars with faces, speed lines across the screen or anime symbols.
- Sparks: `#fffaea`, `#fff3c4`, `#ffcf5e`, `#ffb84a`. Dust: `#f0bd88`, `#e0a06c`, `#c58450`, with the
  sand of the arena (`#e98d4b`) behind it, so the lightest tone must stand out from that.
- No blood.

## The sheets, most important first

| File | Cell (art px) | Frames and time | Anchor | What |
|---|---|---|---|---|
| `clash.png` | 96 x 96 | 5: 35, 35, 45, 45, 50 ms | middle | Two blades biting into each other: a sharp four-pointed flare, wider than high, sparks thrown to both sides. Same weight left and right. **Largest in frame 1**, which is held during the hit-stop |
| `clash_break.png` | 144 x 128 | 6: 60, 40, 45, 50, 55, 60 ms | middle | The last beat: twice as strong, with a ring of sparks tearing open. Largest in frames 1 and 2 |
| `hit_blade.png` | 80 x 80 | 4: 35, 35, 40, 45 ms | middle | Cut by blade, short sword, knife or axe: a slim slanted flash with a few sparks to the right |
| `hit_blunt.png` | 80 x 80 | 4: 35, 35, 40, 45 ms | middle | Fist, kick, staff, shield, haft: a compact burst, broken outline, dust instead of sparks |
| `hit_heavy.png` | 128 x 112 | 6: 60, 40, 45, 50, 55, 60 ms | middle | The last blow of a string and class skills: a large burst to the right with splinters |
| `guard.png` | 72 x 88 | 4: 35, 40, 45, 50 ms | middle | A blow stopped: a short upright arc on the defender's side, sparks bouncing back to the **left** |
| `dust_rush.png` | 112 x 56 | 6: 40, 45, 50, 55, 60, 70 ms | bottom middle, where the foot pushes off | Start of a sprint: sand kicked back to the left and low |
| `dust_skid.png` | 96 x 48 | 5: 40, 45, 55, 60, 70 ms | bottom middle | Feet digging in when a sprint or a slip past ends: sand pushed ahead to the right |
| `dust_fall.png` | 144 x 64 | 6: 40, 45, 55, 60, 70, 80 ms | bottom middle | A body landing on its back: a low cloud opening to both sides |

## Who uses them, and when

Times count from contact (0 ms). "Windup" is the time from guard to contact, "in a string" the time
from one contact to the next. An effect therefore has to read within its first two frames.

| Class | Weapon | Windup of a first blow | In a string | Longest string | Contact effect |
|---|---|---|---|---|---|
| Skirmisher | two knives | 270 to 385 ms | 225 to 275 ms | 5 | `hit_blade` |
| Brawler | fists, kick | 250 to 340 ms | 235 to 290 ms | 5 | `hit_blunt` |
| Blade | two-handed blade | 310 to 410 ms | 285 to 345 ms | 4 | `hit_blade` |
| Staff | staff | 360 to 500 ms | 275 to 335 ms | 4 | `hit_blunt` |
| Shield | sword, shield | 360 to 420 ms | 310 to 370 ms | 3 | sword `hit_blade`, shield `hit_blunt` |
| Spear | spear | 440 to 515 ms | 320 to 380 ms | 3 | point `hit_blade`, shaft `hit_blunt` |
| Heavy | great axe | 375 to 555 ms | 400 to 470 ms | 3 | axe `hit_blade`, haft `hit_blunt` |
| Archer, Javelin | up close | 340 to 440 ms | javelin 330 to 390 ms | 1, 2 | by weapon |

| Moment | Key poses (already in the rig) | Effect |
|---|---|---|
| Sprint, 130 px and more | low start, run at up to 890 px a second, blow out of the run | `dust_rush` at the start, `dust_skid` on arrival |
| Clash, all melee classes except Brawlers | both swing for 185 ms, weapons meet between them, a beat every 215 ms | `clash` at 0, 215, 430 ms, `clash_break` on the last beat |
| Won clash | the winner's next blow gets through 270 ms later | `hit_blade` or `hit_blunt` |
| Slip past (Skirmisher, Brawler, Blade, Staff) | ducked at -30 ms, behind the attacker at about 240 ms, counter at 270 to 310 ms | `dust_skid` at 240 ms |
| End of a string | hit-stop 100 ms, thrown back 120 to 150 px | `hit_heavy` |
| Knocked over | off the feet at 80 ms, seated at 320 ms, up at 740 ms, on guard at 980 ms | `dust_fall` at 320 ms |

## Checklist

- [ ] Next to `style_fighters.png` it looks like the same artist and the same pixel size
- [ ] Frame 1 or 2 is the strongest, the last frame is only a few pixels
- [ ] Alpha is 0 or 255 everywhere, the corners are transparent
- [ ] The anchor does not move from frame to frame
- [ ] It reads on orange sand at normal game size
- [ ] No letters, weapons, hands, people or shadows

Claude integrates the sheets (`godot-prototype/scripts/effects.gd`, `_impact`, `_cross` and `_rush` in
`main.gd`) and checks the timing in play. Please change nothing in `godot-prototype/`.
