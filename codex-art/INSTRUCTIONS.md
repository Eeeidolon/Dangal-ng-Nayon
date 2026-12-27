# Equipment that looks better with every tier: art for Dangal ng Nayon

A 2D pixel art fighting game about precolonial Filipino village warriors. Every weapon, shield
and piece of armor has four tiers: Plain, Fine, Master and Heirloom. Plain exists. Please draw
the other three so that they look made by the same artist. This round is only for the village
Olive Rattan.

## Background requirement

Use a transparent RGBA background for all sheets, not a pink/magenta screen.
All 22 delivered sheets in `from-codex/` have transparent backgrounds. Source
templates remain unchanged; when copying their first columns, preserve the artwork
and convert only the magenta background and its color fringes to transparency.

## How to work

1. Use image generation or image editing with reference images. Do not draw with code, SVG, or
   canvas, and do not only recolor or filter the existing picture.
2. Before each sheet, look at these and attach them as references:
   - `style_weapons.png`: how weapons are drawn. The most important one.
   - `style_fighters.png`: who carries them.
   - `style_village.png`: only for the training yard.
3. For each sheet, open its file in `templates/`. The first column is today's art, enlarged.
   Preserve its artwork exactly, convert its magenta background to transparency, and fill the empty columns.
4. Save the result as PNG with the same file name in `from-codex/`, 1536 x 1024. Do not change
   anything in `templates/`, and nothing else in the repository.
5. Look at your result next to `style_weapons.png` and go through the checklist at the end.
   Do it again if one point fails.

## The art style, the same for every sheet

- Chunky pixel art. One art pixel is a visible square block, as large as in the first column of
  the same sheet. Nothing finer than one block.
- A thick black outline, two blocks wide, around the whole object. Thin darker lines inside.
- Hard edges: no blur, glow, soft shadow, smooth gradient or half transparent edge.
- Three to five shades for each material. Light comes from the upper left.
- Warm, natural colors, taken from the reference pictures: honey and brown wood, golden rattan,
  dark brown wrapping, warm grey steel with a cream edge, muted olive green.
- Flat side view, exactly like the first column. No perspective and no turning.
- Background: fully transparent (RGBA alpha 0), including empty spaces and openings.
  Do not use a pink/magenta screen. No shadow on the ground, no frame, no letters,
  no numbers, no hands and no people.

## What must stay the same in every column

- The same object: a curved blade stays that curved blade, an axe stays that axe.
- The same angle, the same height on the page, and the same length from end to end.
- The grip in the same place, equally thick and plain, because the game draws a hand over it.
- Blades, axe heads and shields may grow by up to about 15 percent. Shafts keep their thickness.
- Everything is one connected piece. No floating bits.

## The four tiers

Each tier should be recognizable by its shape and material even when the game shows it small.
Not only a new color.

| Column | Tier | Look |
|---|---|---|
| 1 | Plain | Today's art. Do not touch. |
| 2 | Fine | Careful work: a cleaner and slightly wider blade, neat tight rattan binding, a better guard or collar, one small olive cloth or leaf tassel. |
| 3 | Master | Work of a master smith: a stronger silhouette, dark polished hardwood instead of pale wood or bamboo, brass collars and end caps, one row of simple carved leaf or weave pattern. |
| 4 | Heirloom | Old, precious and cared for: a distinctive outline, very dark carved hardwood, gold inlay along the spine or rim, a gold leaf-shaped guard, collar or boss, and one small green stone or carved tusk detail. |

No magic, glow, flames, skulls, spikes everywhere, European knight, Chinese or Japanese details.
Not more bamboo than today. It should be believable that a village smith made it.

## The sheets

Weapons and shields: four columns, one object in each.

| File | Object | Notes |
|---|---|---|
| `blade-a_weapon`, `blade-b_weapon` | Two-handed blades | Long grip stays plain |
| `spear-a_weapon`, `spear-b_weapon` | Spears | Only the head, collar, binding and the lower end change much |
| `shield-a_weapon`, `shield-b_weapon` | Short swords | Keep the tilt |
| `shield-a_shield` | Tall woven shield | Seen half from the side, as in column 1 |
| `shield-b_shield` | Round shield | The boss and rim carry the tier |
| `skirmisher-a_weapon`, `skirmisher-b_weapon` | Hooked and straight knives | Small: few, clear details |
| `heavy-a_weapon`, `heavy-b_weapon` | Great axes | The most impressive weapons of all |
| `staff-a_weapon`, `staff-b_weapon` | Fighting staffs | No blade. End caps, bindings and carving only |
| `archer-a_weapon`, `archer-b_weapon` | Bows | No string, the game draws it. Both tips stay exactly where they are |
| `javelin-a_weapon`, `javelin-b_weapon` | Javelins | Lighter than spears, slimmer heads |

Armor, `armor_slim` and `armor_big`: four columns and three rows. Column 1 shows a chest, an
upper arm and a forearm **only as a measure**. In columns 2 to 4 draw the **armor alone, without
body, skin or cloth**, at the size and angle that would fit on that body part:

- Row 1, chest guard: Fine is woven rattan, Master is hardened leather with rattan and brass
  studs, Heirloom is dark carved hide plates with a gold leaf in the middle.
- Row 2, shoulder guard, open below so that the arm can move.
- Row 3, forearm guard. It ends before the hand.

Brawlers have no weapon, so their forearm guards must look good on their own.

Training yard, `yard_targets`: three columns and two rows, a straw dummy and a round target.
Column 1 is today's. Column 2 is after the first improvement: sturdier wood, neat rope, a small
olive cloth. Column 3 is after the second: solid carved hardwood posts, a leather covered dummy
with a wooden practice shield, and a larger painted target with a small thatched roof. Feet at the same height.

Training yard, `yard_extras`: there is no template. One transparent RGBA sheet, 1536 x 1024, with two
objects well apart, blocks as large as in `yard_targets` and buildings like those in
`style_village.png`:

- Left, about 500 wide and 380 high: a wooden rack with a few practice spears, a staff and a round shield.
- Right, about 850 wide and 700 high: a small open shelter on four carved posts with a thatched
  roof and an olive banner with a leaf. It must be possible to look through it.

## Checklist for every sheet

- [ ] Next to `style_weapons.png` it looks like the same artist and the same pixel size
- [ ] Column 1 is unchanged
- [ ] The black outline is equally thick everywhere and has no gaps
- [ ] The grip, angle, length and height match column 1
- [ ] The tiers can be told apart when the sheet is made very small
- [ ] The background is fully transparent (alpha 0), right up to the outline and through openings
- [ ] No letters, hands, people, shadows or loose bits
