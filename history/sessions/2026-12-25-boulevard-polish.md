# 2026-12-25: HAU Boulevard brought to the campus standard

**Who:** Sean, with Claude Code. On branch `polish-boulevard`, **waiting for Sean's before and after review**;
not pushed.

## What was asked

- "Continue from the session log": step 3 of the graphics polish, HAU Boulevard, as queued in
  `2026-12-24-side-entrance-polish.md`.

## Decisions

- **The walkable shapes and levels did not change**, but for a ROUNDABOUT board by the fountain's basin (it is
  in the photo), which is solid.
- **The angel fountain's statue is untouched**; its plinth is new, the same height.
- The planters at the buildings hold only low plants now: the old palms there were taller than the walkway's
  roof and grew through it. Those were the fronds floating without a trunk.
- The lampposts' arms and banners still face across the road, not along it as in the photos, so they read in
  the side views. The road signs are turned towards the views, and painted on both sides at the ends.
- The boulevard's views end where the ground leaves the top of the frame and use the 4096 shadow map (see
  "Shadows" in the style guide). It pays for the new planting; side by side the shadows look the same.

## What changed

- `areas/middle_road.gd` rebuilt from the kit and the 16 photos: brushed lanes with gutters, joints and a long
  crack, worn zebras and arrows, cast kerbs with drains; octagon pavers at the sprites' density; the mosaic;
  red and green hedges, shade trees, the median's urns, bougainvillea and cloud-pruned trees, palms and ti
  plants at the ends; the covered walks (block pillars, sloping joists and sheets, washed benches); scrolled
  lampposts with drawn banners, flagpoles, signs, bins; the fountain's brick basin, thin streams and
  eight-sided plinth, a kerb round its apron. It is off `BEFORE_STANDARD`.
- `campus_kit.gd`: `kerb`, `long_crack`, `balls`, `cloud_tree`, `bougainvilleas`, `clump_palms`, `bowl_urn`,
  `bowl_pot`, `scroll_lamp`, `steel_pole`, `bins`, `streams` (new shader `stream`). Textures `octagon`
  (redrawn; MGN's and Sacred Heart's pavers use it too), `paint`, `whitesheet`.
- Camera: the Covered Court's cut also ran on the boulevard and sliced the hedge along PGN's lane; it is only
  at the gym now. Both boulevard cuts allow for the view's turn, so no building is sliced at the frame's side.
  Behind the fountain the bare ground goes into the haze.
- `areas/djdn.gd`: the side gate's drive lay over the fountain's apron at the same level; it now ends on its
  curve.

## Checked

- All 185 headless checks true, `npm run check` and `npm run build` pass.
- Twelve views before and after at 8:00, 12:00, 16:30 and 21:00
  (`builds/aps-godot-review/boulevard/pairs/`, not in git). Rain, dawn and dusk were not looked at.
- Frames a second on a Vega 8 at 16:30, the number to keep and now: Main Building side 32 to 33, angel
  fountain 43 to 53; **PGN side 33 to 32, covered walkway 117 to 112, Student Center's west end 35 to 34**.

## Left unfinished / known problems

- The first time a side of the boulevard fades there is one frame of about 45 ms on the PGN side (`main` has
  none); not on later visits.
- A flagpole can stand in front of the student on the open walks, as in the old version.
- PGN, MGN, the Student Center and the Main Building still have their old look and now stand out.
- SFJ stays a reserved plot: bare ground up to the haze behind the fountain.

## Next session: start here

1. Sean looks through the pairs and says what to change on the boulevard; fix that first.
2. When it is approved: pull request or push, as Sean says.
3. Then, suggested: the Main Building's front and grounds (`areas/djdn.gd`), the same way: branch, photos,
   before pictures, part by part from the kit, after pictures, frame rates, stop for review.
