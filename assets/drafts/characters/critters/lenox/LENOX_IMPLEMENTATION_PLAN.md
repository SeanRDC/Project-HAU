# Lenox: Implementation Plan (Project HAU)

Lenox is a fluffy grey Persian, a male. He's **Sasha's sprite recoloured**: the same 17 poses and pixel grid, with grey fur as dark as Nonox looks in game, light-cyan eyes, and a plain forehead (no tabby stripes). He's drawn **a little bigger than Sasha** because he's the bigger cat. He behaves like Sasha, as a **calm adult lounger**. He keeps to one favourite spot, naps, wanders a little, greets the player with a look and a meow, and can be petted with **E** ("Hawakan si Lenox").

```
assets/drafts/characters/critters/lenox/
├── LENOX_IMPLEMENTATION_PLAN.md   ← this file
├── lenox_spritesheet.png          ← 288×144, 6×3 grid of 48 px cells, transparent
├── lenox_spritesheet.json         ← frame rects + animations (same layout as Sasha's)
├── recolor_from_sasha.py          ← the palette map used to make him from Sasha's sheet
└── reference/
    ├── lenox_poses_labeled.png    ← all 17 frames, labelled, 8× zoom
    ├── sasha_vs_lenox.png         ← Sasha, Lenox at 1.0 and at 1.05 (his in-game size)
    └── nonox_vs_lenox.png         ← Lenox beside Nonox as he looks in game (shade 0.78)
```

---

## Prompt to paste into Claude Code

> Read `assets/drafts/characters/critters/lenox/LENOX_IMPLEMENTATION_PLAN.md` and add Lenox to the Godot game.
> Read `history/CONTEXT.md`, `history/sessions/2026-11-25-nonox.md` and `docs/godot-art-style.md` first. Lenox is one more entry in `critters.gd` next to Mingming and Nonox. Reuse the cats' sprite setup, lighting, shadows, prompt, bubble, meow and purr. If Sasha is already in, share her state machine and give Lenox his own config dict. Before writing code, tell me which files you'll touch and which spot you'll use as Lenox's home, then implement it and run `--test`.

---

## 1. Sprite sheet

**File:** `lenox_spritesheet.png`, **288×144**: 6 columns × 3 rows of **48×48 px** cells. Feet rest on **y = 46** in every cell, with a bottom-centre pivot.

| Row | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|
| 0 | `sit_front` | `sit_front_tail` | `sit_tail_flick` | `side_sit` | `side_sit_look` | `side_idle` |
| 1 | `side_blink` | `side_look_up` | `side_happy` | `side_meow` | `walk_1` | `walk_2` |
| 2 | `walk_3` | `walk_4` | `sleep` | `stretch` | `yawn` | (empty) |

**Palette** (recoloured from Sasha's 17 colours, so every pose stays identical):

| Role | Sasha | Lenox |
|---|---|---|
| Fur, highlight → base → shadow | cream → ginger → rust | `#9B9A9C` `#77767B` `#67666C` `#5A5A5F` `#4D4C52` `#3F3E46` |
| Outline / darkest | `#5C281E` | `#22222A` |
| Forehead | two dark stripes with a light streak | cleared to base fur on the three front poses |
| Eyes (iris, highlight, pupil) | yellow-green | light cyan `#6ECEE0`, `#AAECF4`, pupil `#1C2838` |
| Blush, nose | pink, red-brown | pink `#F0A0AC`, rose `#C46E80` |

His grey already matches Nonox **as he shows in game** (Nonox's sheet is darkened to 0.78 by `NONOX.shade`). The darkness is baked into Lenox's sheet, so draw him at **shade 1.0**. Don't apply 0.78 again, or he'll come out much darker than Nonox. He stays easy to tell apart by his light-cyan eyes, blush, longer coat and bigger size.

**Size:** draw him at **1.05× Sasha's density** (Sasha is planned at 0.95× Mingming, so Lenox ends up about Mingming's height). Do this with the per-cat draw scale, the same way Nonox is drawn at 0.92 of `DENSITY`, not by redrawing. A nearest-neighbour upscale of the PNG doubled rows through his eyes in tests. Note the 1.05 in `docs/godot-art-style.md` next to Nonox's 0.92.

**Import:** nearest filter, no mipmaps, no compression, same as the other cats.

**Animations** (also in the JSON):

| Animation | Frames | Use |
|---|---|---|
| `idle_front` | `sit_front_tail` ×5, `sit_tail_flick` | 5 fps loop, default facing the camera |
| `idle_side` | `side_idle` ×5, `side_blink` | 5 fps loop, default facing left or right |
| `look_around` | `side_sit`, `side_sit_look`, `side_look_up`, `side_sit_look` | 3 fps, once; idle variation |
| `meow` | `side_meow` | Hold 0.8 s; greeting |
| `petted` | `side_happy` | Hold 2 s |
| `walk_right` / `walk_left` | `walk_1`–`walk_4` | Advance by distance like Nonox; flip for left |
| `sleep` | `sleep` | Loop; slow Y-scale 1.00→1.03 for breathing |
| `stretch` | `stretch` | Hold 1.2 s, after waking |
| `yawn` | `yawn` | Hold 1.0 s, before napping or after waking |

Known nit inherited from Sasha: the face sits about 1 px differently in `sit_front_tail` and `sit_tail_flick`, so it twitches once per `idle_front` loop. It's minor. If it bothers anyone, fix the art in both cats' sheets at the same time.

---

## 2. Behaviour

The same lounger as Sasha. Put every timing in a config dict (section 3).

- **Home spot (~85% of the time).** A cosy spot such as a bench, a ledge or a corner. **Open decision:** not on the canteen patio (Nonox) and not at Sasha's spot. Until someone decides, suggest 2–3 spots and ask Jorel.
- **Wander** every 12–25 s to a point 2–3 m from home with a straight line back. Then idle, with an occasional `look_around`.
- **Nap.** After 60–120 s with no player contact, there's a 50% chance he naps: `yawn` → `sleep` for 30–60 s → `stretch` → idle. While he sleeps, the player approaching doesn't wake him; E does (`stretch`, then `petted`).
- **Visit.** Every 3–5 min, a 25% chance to walk a fixed route to a nearby hangout spot, stay 20–40 s, then return. There's no navmesh, so use straight legs like `_nonox_routes()`, checked both ways in `--test`.
- **Notice.** Within ~3 m (not while asleep), he turns to the player, meows with a bubble, then holds `idle_front` and shows the prompt. 20 s cooldown.
- **Petting (E).** Prompt "Hawakan si Lenox". He faces the player and plays `petted` for 2 s with a bubble from his lines and the shared purr, then `idle_side` for 3 s. Pet cooldown 3 s. Every 5th pet in a row, he yawns with a "..." bubble.
- **Movement.** Half the student's walk speed (a heavy, slow cat). He never blocks the student and keeps at least 1.5 m from Nonox and Sasha.

---

## 3. Config (defaults)

```gdscript
const LENOX := {
	"name": "Lenox",
	"home": Vector3.ZERO,            # TBD: not Nonox's patio, not Sasha's spot
	"draw_scale": 1.05,              # × Sasha's density; ~Mingming's height
	"shade": 1.0,                    # darkness is baked into the sheet
	"walk_speed_mult": 0.5,          # × the student's walk speed
	"wander_interval": [12.0, 25.0],
	"wander_radius": [2.0, 3.0],
	"look_around_interval": [8.0, 15.0],
	"nap_after_idle": [60.0, 120.0],
	"nap_chance": 0.5,
	"nap_duration": [30.0, 60.0],
	"visit_interval": [180.0, 300.0],
	"visit_chance": 0.25,
	"visit_stay": [20.0, 40.0],
	"hangouts": [],                  # 2–3 points with straight routes from home
	"notice_range": 3.0,
	"greet_cooldown": 20.0,
	"petted_duration": 2.0,
	"pet_cooldown": 3.0,
	"enough_pets": 5,
	"prompt": "Hawakan si Lenox",
	"lines": ["Mrrrow.", "Meow!", "Prrr..."],
	"min_gap_to_other_cats": 1.5,
}
```

---

## 4. Test checklist

- [ ] Lenox appears at his home spot, about Mingming's height (a touch bigger than Sasha), crisp with no blur.
- [ ] His grey matches Nonox's beside him (not darker), his forehead is plain, and his eyes read light cyan.
- [ ] His feet stay planted across idle, walk and sleep frames.
- [ ] He blinks, flicks his tail, looks around, wanders a few metres and comes back.
- [ ] He yawns, naps with breathing, and stretches on waking. E wakes him.
- [ ] He sometimes visits a hangout and returns, and every route leg passes `--test` both ways.
- [ ] Walking up makes him turn, meow and show "E – Hawakan si Lenox", with a 20 s cooldown.
- [ ] Spamming E doesn't break him, and the 5th pet in a row yawns.
- [ ] He never blocks the student and keeps his distance from Nonox and Sasha.
- [ ] `tools\run-aps-godot.cmd --headless -- --test`: all checks `true` (add `lenox_*` checks).

---

## 5. Open decisions

| Decision | Default if nobody decides |
|---|---|
| Home spot? | Ask Jorel; not the canteen patio, not Sasha's spot. |
| Hangout spots? | 2–3 points within ~15 m with straight routes. |
| Does he approach the player on his own? | No. Like Sasha, he waits to be found. |
| His bubble lines? | "Mrrrow." (a deeper meow, since he's the big one), "Meow!", "Prrr...". |
