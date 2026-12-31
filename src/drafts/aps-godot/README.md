# Project HAU in Godot (2.5D)

**This is the game, and the art style everyone continues in.** Every rule and
value (shadows, lighting, weather, shaders, materials, pixel pipeline, characters,
camera, checks) is written down in
[`docs/godot-art-style.md`](../../../docs/godot-art-style.md). Read it before changing
anything here, and update it when you change a style value.

It started as the Archbishop Pedro Santos Building, moved from the browser
Three.js trial (`src/drafts/aps-browser/`) into Godot 4, and is now the campus.
Everything stands on the team's campus plan (`campus_plan.gd`); a building not
built yet is a reserved plot, and a building is merged on its plot as
`areas/<id>.gd`. Built so far:

- **APS:** the whole frontage (the long classroom wing and its corridors, the
  entrance canopy and stone piers, the taller balcony block, the stair tower),
  the five-floor canteen wing with its open hall, three stalls, blue awning,
  brick patio, umbrellas and fire escape, and the ground-floor hallway you can
  walk into.
- **The chapel**, outside and inside, from its photos: its parking with the seal, the terraces, the walks and lawns
  all the way round it inside the road loop; through its glass doors the hall, the altar and the two side rooms.
- **The IH Gym**, outside at its real size and walkable inside.
- **St. Joseph Hall**, its raised ground floor (the walkway, the elevator lobby, the west side entrance and ramp, the lane to MGN), the Mary statue garden and parking.
- **MGN** from outside, walkable up to the turnstile, and **HAU Boulevard** (the
  middle road) between PGN and the Main Building out to the angel fountain.
- **The Student Center**, the open arcade along the Main Building beside the
  boulevard, from its photos: the floor of terracotta circles, Cafe Juan behind its glass, the
  courtyard gate, study desks, the BDO ATM, and a brick apron with a vine arch at its west
  end out to the fountain.
- **The Main Building (DJDN)**, from the photos: its symmetric front with the portico,
  the terrazzo steps, the drive, the empty grass-paved parking and the garden (its walls lit from
  the lawn at night); walk in through the doors to the lobby
  (the bust, the display boards), on through the arcade into the courtyard (the stage,
  the LAUS DEO SEMPER theatre front, the ivy-hung masts under the glass roof), and
  up the four stairs to the galleries and the lobby's mezzanine. The Student Center's
  courtyard gate leads through into it.
- **The side gate**: the flag circle across the drive (the star, the flag, the chained
  posts, the royal palms), the walk square to the fence, the gatehouse with its glass
  pyramid and turnstiles, the colonnade and terracotta pavilions along the fence, the
  iron fence, the closed car gate and the bronze angel. Nothing past the fence.
- **Eight NPCs** (Migo, Bea, Rica, Paolo, Bianca, Kuya Ben, Ate Lorna, Coach
  Gab) who stroll or keep their posts, look your way, wave when you come near, and the
  friendlier ones say hi (their own line, another once you've met, or one for the hour or the rain), open umbrellas
  in the rain and talk: their lines type out with a blip in their voice, they ask
  questions, and they remember your replies for the session.
- **Weather and sound:** rain that comes and goes, with wet ground, puddles and
  lamp reflections; light shafts and falling leaves; the student murmur, birds,
  crickets, wind and footsteps, all synthesised.

It is not yet joined to the browser game's story or saves; nothing is saved
between runs.

The plan is an L, as on campus: the canteen wing stands forward from the stair
tower towards the road, with its stalls facing west onto the herringbone-brick
patio in the corner. The road bends a quarter turn round the patio, with a kerb
and sidewalk on the patio side and lawn inside the bend. Walking past the tall
block turns the camera to face the stalls, and A/D/W/S stay relative to the
camera, so holding D walks you round the corner.

West off the west road, between PGN and the Main Building, HAU Boulevard runs to
the angel fountain: one lane each way either side of a grass median with urns and
topiary, then on each side a hedge strip with tall white poles, an open walk of red
octagon pavers with bronze lampposts and banners, a strip of red-tipped shrubs and
shade trees, and a covered walkway (cream tiles, terracotta block pillars, a white
slatted roof, granite benches). Four yellow zebras cross it. The camera faces the
side the student is on (PGN's from the north half, the Main Building's from the south
half) and glides round as they cross; under a covered walkway it closes in and cuts
the road away, as in the APS hallway.

On the Main Building's side, behind the covered walkway, the Student Center runs the
length of the building: step in through the planter where the three western zebras
lead, or from the brick apron at the west end by the fountain. Inside, the camera
closes in the same way, the roof fades so you see the whole back wall (Cafe Juan's
tall windows and doorway, the courtyard gate, the offices), and the posts and planter
in front are cut away (`--view=student-center`).

South of the Student Center, the drive runs along the Main Building's front: the camera
turns to face it from over the drive. Inside, it keeps facing east in a cutaway (the
front and the rooms in front of you fade, the solid rooms beside you show as a dark
section); in the courtyard it opens out so the theatre's front reads, and the galleries'
upper floor and roof fade while you are under or in them. Across the zebra from the
portico, on the flag circle and the walk to the side gate, it turns to look at the gate
square to the fence; under the colonnade it is the covered-walk cutaway again. F1 has
the front, the lobby, the courtyard, the gallery upstairs, the flag circle, the walk,
the gatehouse and the colonnade.

The chapel can be walked round and into. From the parking the camera faces its front, from the lawn and walk on either
side that side of it; trees, bamboo and picnic sheds step aside when they would cover you. Its glass doors, three in
front and four along each side, swing open as you come near; inside, the roof is cut away and the camera looks down into the hall, towards the altar. F1 has
the parking, the inside, a terrace, both lawns' walks and the picnic corner.

Behind the chapel, the Formation Center faces the east road: walk up from the road onto
its drop-off, round the island with the big tree, and up the steps into the colonnade;
the camera turns to face its front from over the road (`--view=formation`). The sidewalk
on the lawn side runs round the bend north of it, and south of it the green kiosks stand
in a row along the road.

The IH Gym down the east road can be walked into, through either front doorway
or the side entrance (the back has two open doorways too). Inside, the camera is
a low 2.5D view that faces the student's own half of the hall: the west stand
from the west half, the east stand from the east half, the stage from the stage.
It glides round as the student crosses the middle, and whatever stands in front
fades away (it still casts its shadow). Only the gym is drawn while you are in it, against the dark;
the view melts over at the door, and a held key keeps walking the same way while the camera turns. Inside: the court, the bleachers upstairs
on both sides (climb the rows; the camera closes in on them, as on the stage),
each stand's two stairs beside its exits, the balcony over the side entrance,
the lobby and equipment room, the corridors under the stands, the curved stage
with its side stairs, and the backstage rooms. Key 0 jumps to centre court.

## Run

```powershell
.\tools\run-aps-godot.cmd
```

On macOS: `"$GODOT" --path src/drafts/aps-godot` with `GODOT` set to `Godot.app/Contents/MacOS/Godot`.

Or open `project.godot` in Godot 4.7 and press F5. The portable editor lives in
the ignored `builds/godot-tools/4.7.2/`. Other machines can
[download Godot](https://godotengine.org/download/windows/) or set `GODOT`.

After pulling new sprites, open the project in the editor once (or run Godot with
`--headless --import`) so they are imported; otherwise they fail to load and the
NPC checks fail.

## Controls

| Key | Action |
| --- | --- |
| A/D, W/S (or arrows) | Walk along the building / towards it and the road |
| Shift | Run |
| Mouse wheel, +/- | Zoom (smooth), in to about the student's own height |
| 1-6 | APS + canteen, Whole building, Corridor, Canteen (patio), Close-up, Chapel (its parking) |
| 7-9, 0 | IH Gym (front), Gym side (the side entrance from the lane), SJH, Gym inside (the court) |
| Q/E, or right-drag | Camera angle (hold the right mouse button and drag) |
| T | Dawn, morning, noon, afternoon, golden hour, dusk, night |
| G | Weather: clear, overcast, rain, thunderstorm, windy (it also changes on its own) |
| C | Boy / girl |
| E, Space or Enter | Talk to someone in reach, like the browser game: the line types out with a blip in their voice; press again to show it all, again for the next line (E turns the camera when nobody is near). When they ask something, pick a reply with W/S (or the arrows) and E, 1-3, or the mouse; they remember what you said |
| M | Mute |
| P | Pixels: Auto, Crisp, Chunky |
| R | Reset |
| F11 | Fullscreen |
| F1 | Fast travel (dev): a panel of places; click one (or arrows + Enter) to jump there |
| F2 | Free cam (dev): fly anywhere to look round. Mouse looks, W/A/S/D (or arrows) fly along the view, Space/E rise, Ctrl/Q sink, Shift fast, the wheel sets the speed (3 to 96 m/s). The student waits; T, G, P, M, Tab and F11 still work. F2 or Esc lands back on the student |
| F3 | Plots (dev): shows or hides the reserved plots' names and outlines (hidden in play) |
| Tab / Esc | Hide controls / close |

## Clear at every zoom

The world renders into its own buffer and is enlarged with nearest-neighbour
sampling, so pixels are always whole blocks. The badge at the top right shows
the buffer size.

- **Auto** (default) picks the buffer from the zoom. Close framings render near
  the students' own texel density (about 46 px per metre), so the sprite and
  textures read as pixel art. Wide framings render at the window's full
  resolution, so window frames and rails stay sharp. The switch has hysteresis
  so it does not flicker while zooming.
- **Crisp** always renders at full resolution. **Chunky** always renders at
  about 360 lines.
- 4x MSAA, mipmapped nearest textures and anisotropic filtering keep thin
  geometry and distant ground from shimmering when zoomed out.
- Textures are mapped in world space (triplanar) at a fixed size per material,
  so a 36 m wall and a 0.5 m pier have the same pixel density.
- The camera moves in whole render pixels, so edges do not crawl while it follows.
- Fog and the sun's shadow range follow the camera distance, so the wide views
  are not hazy and their shadows keep their resolution.

## Lighting and shaders

- Sun with an 8192 shadow map (4096 over the short views that end in haze), tight soft
  filtering (crisp, steady edges), seven hours of the day, with SSAO and filmic tone mapping.
- The students are lit, alpha-cut sprites that cast their real animated
  silhouette. A decal contact shadow drapes over steps. The sprite faces the
  camera's direction, not its position, so neither it nor its shadow twists while walking.
- `shaders/edges.gdshader`: one-pixel dark lines where an object sits in front
  of something farther away, plus a faint highlight on convex corners. It is
  read from depth and normals and multiplied over the image. It also lays cloud
  shadows that drift across the campus by day.
- `shaders/weathering.gdshader`: a second pass on every wall material, a stepped
  grime band at the foot of the walls and faint paint patches. Windows also get
  rain streaks under their sills (`streak()` in `world.gd`).
- `shaders/leaves.gdshader`: pixel foliage that sways a little (shadows follow)
  and glows when backlit.
- `shaders/sky.gdshader`: a screen gradient for the orthographic camera, with
  drifting clouds by day and pixel stars at night.
- `shaders/water.gdshader`, `spray.gdshader`, `stream.gdshader`, `flag.gdshader`: a pool's water, a fountain's
  foaming jets and a flag in the wind.
- `shaders/display.gdshader`: warm-light / cool-shade grade and a soft vignette.
- Night: lit classrooms, canopy strips, lantern spotlights with shadows, stall
  lights, and glow on emissive surfaces.

Contact-hardening soft shadows (`light_angular_distance`) were tried and dropped.
At close canteen framings they lost the Vulkan device on the RX 5600 XT,
because their kernel grows with zoom.

## Files

| File | What |
| --- | --- |
| `aps.gd` | Display buffer, camera, time of day, UI, input, checks/captures, the fast-travel places |
| `dev_travel.gd` | The F1 fast-travel panel and its fade (dev tool) |
| `dev_bench.gd` | `--bench`: frame, CPU and GPU times at every fast-travel place (dev tool) |
| `world.gd` | APS, the canteen, patio and street, the shared helpers, materials, procedural textures, collisions and floor heights |
| `campus_plan.gd` | Generated by `npm run export:godot-plan` from `src/game/campus/plan.ts`: every building's real outline, in Godot metres. Do not edit |
| `roads.gd` | The campus loop road round the chapel lawn, and the distance across it |
| `campus_kit.gd` | The campus kit: the parts every polished area is built from (paving, steps, pillars, roofs, iron, piers, lamps, benches, hedges, palms, ground cover, water, flags), and the check that new areas use it (`docs/godot-art-style.md`, "The campus standard") |
| `cars.gd` | The parked cars that are models from Blender (Toyota Fortuner, Innova, Vios, HiAce, Hilux, Honda City, Civic): sizes, materials, `park()` |
| `areas/chapel.gd` | The Chapel of the Holy Guardian Angel from outside: the white roof shell with its fins and cross, the glass front and curved steps, the glass bays with their doors and gold arches, the terraces with the air conditioners' boxes and stairs, the two wings; its shape, floors and solids |
| `areas/chapel_inside.gd` | Inside the chapel: the aisle and pews, the yellow windows, the starred vault over the altar, the lamps, the saints, the side rooms, its lights; the values of the view in there |
| `areas/chapel_altar.gd` | Its altar: the carved screen, the side altars, the round platform with the table, the desk and the chairs |
| `areas/chapel_figures.gd` | The chapel's statues: the saints, the Guardian Angel, the crucifix, gilt angels, flowers |
| `areas/chapel_grounds.gd` | The ground round the chapel: the parking with its seal and banners, the paved ring and ramps, the south and the north walk, the lawns with bare earth, trees, bamboo, palms, picnic sheds, the generator and the pumps in their cages, the evacuation sign, two street lamps, stumps, stones and leaves; which side of the chapel the camera faces from where |
| `areas/plots.gd` | Reserved plots for everything on the campus layout not built yet (buildings, covered walks, gates, ground areas): a dashed white outline and the name painted on each |
| `areas/gym.gd` | The Immaculate Heart Gymnasium from outside at its real size (41 x 69.5 m, about 12 m to the fascia, 16.6 m to the ridge): the front with HOLY ANGEL UNIVERSITY, both open doorways, the north gable and side entrance, the back, the solar roof, its porch, tents, apron and lane (rising east past the side entrance), the ramp up to the side entrance |
| `areas/gym_interior.gd` | Inside the gym, walkable everywhere a student could go: the court with the seal, the bleachers upstairs on both sides, the balcony, the lobby, equipment room and corridors, the stage and backstage, the roof structure; its storeys, collision and cutaway groups |
| `areas/hallway.gd` | The APS ground-floor hallway (walk in from the sidewalk: the outside cuts away), the bust and the campus map |
| `areas/sjh.gd` | St. Joseph Hall: the slab, its raised ground floor (the walkway behind its railing, the planter, brown sidewalk and grass strip in front, the elevator lobby up the long stair in the middle, the side entrance and ramp at the west end, the lane to MGN under the bridge), the Mary statue garden, the parking and cars; the back facade and the lane behind it (sheds, carports, the HAU vans, the basement ramp), reached round the east end |
| `areas/mgn.gd` | The Mamerto G. Nepomuceno Building from outside: the open-corridor block, the box-window wing over the entrance (walk in up to the turnstile), the open stair, the north block, the south wing with its roof tank, the raised garden. The camera turns to face it on the west road |
| `areas/djdn.gd` | The Main Building (DJDN): the front, the portico and steps, the drive, forecourt, parking bays and garden; the lobby, the arcade, the courtyard (stage, theatre front, masts, glass roof), the galleries on both storeys, the four stairs and the mezzanine, all from the campus kit; its storeys, views and fade groups |
| `areas/side_gate.gd` | The side gate: the flag circle, the walk, the lawns and parking beside it, the gatehouse, the colonnade, the pavilions, the fence, the car gate, the guardhouse and the angel; the fence's frame and the gate view |
| `areas/epiphany.gd` | The Epiphany of Angels: the road with its seal, the curb walks, the eight angels, benches and lamps; the Sto. Rosario Gate and street fence; the north covered walk and pavilion; the Main Gate covered walk, the avenue fence, the swing and Guardian Angel gates, the crossing and the steps from the side gate; its camera (north with a cut, west at the gate) |
| `areas/rotonda.gd` | Rotonda 2, the fountain plaza by SFJ: the round drive with its star and rings, the lawn, the pool with its bowl and jets, the bollards and lamps; the apron to the Epiphany's road and the flag circle's west flight down to it |
| `areas/student_center.gd` | The Student Center, the open arcade between the boulevard and the Main Building: the planter of lady palms and rail (open at the crossings), the cream posts and the sheet roof with its vault (they fade while you are under it), Cafe Juan's glass, room, steps and carved sign, the courtyard gate, the offices, the study desks, the ATM and iron tables at the west end, the brick apron with its vine arch out to the fountain, the lawn at the east end. Its camera weights and fade groups |
| `areas/pgn.gd` | The Peter G. Nepomuceno Building: the tall white L along the boulevard and beside APS, its dark ground floor, nine banded floors with blue windows and grey louvres, the stair screen, the gold name, the box on the roof, the blue glass stair tower and the paver lane with potted trees along its west end |
| `areas/formation.gd` | The Sister Josefina G. Nepomuceno Formation Center, facing the east road behind the chapel: the colonnade under the steel name, two window floors, the roof canopy, the stair tower with its green strips, the curved wings, the drop-off round the tree island (with the bell post, the RESERVED CMO GUEST-PRIEST board and a rock at its north end), the north lawn's kiosk, the lawn-side sidewalk round the bend and down the road, and its camera view |
| `areas/aero.gd` | Aero Hall, between SJH and the gym: the navy corrugated hall in front of the gym's south end (gabled front block with the HAU seal, windows with aircon units, the NO PARKING sign, a planter), the signs on the concrete, and the yard behind the green wall with the skip, bins and shelter |
| `areas/court.gd` | The Covered Court beside the gym, outside and in: the nave on grey steel portal frames and its two low aisles, both gables' arched window grids, the basketball court with the winged seal, the two volleyball courts, the bleachers, the parapet, the west railing, the AERO LABORATORY gate; its roof fades while you are under it and the camera faces east down the courts (4 m east and 3 m south of its OSM outline) |
| `areas/sh.gd` | The Sacred Heart Building round its square: the west block on the lane behind the canteen, the galleried north block, the white east wing with its blue glass stair, the bridge to APS and the gate, the covered walkway along the court, the square with the fountain and the statue of the Sacred Heart, lampposts, trees and palms |
| `areas/beside_aps.gd` | Beside APS, between the canteen wing and the Covered Court: the paved lane behind the canteen up to the gate (the camera faces APS's back or Sacred Heart's front, the side you are on), APS's east block, the kerbed island with the vine pergola (stone pillars, red concrete tables, palms in bowls) and the green picnic sheds under tall trees, the round umbrella tables at the tip's foot, the empty parking lane by the court |
| `areas/middle_road.gd` | HAU Boulevard between PGN and the Main Building, from the west road to the angel fountain: the lanes and grass median, the hedge strips and poles, the octagon-paver walks and bronze lampposts, the shrub strips and trees, both covered walkways (pillars, slatted roofs, benches), the zebras, signs, bins and urns, and the fountain. Its camera weights (which side it faces, the covered walkway cutaway) |
| `student.gd` | Sprite, animation, contact shadow, movement, footstep timing |
| `critters.gd` | Ambient life: a dozen campus cats (Mingming, Kiko, Tisay, Itim, Puti and seven more scattered about) who sit (flicking the tail, blinking, grooming, yawning), stroll, sleep breathing and wake with a stretch, come to a student standing still, gallop off from a running one and lean into a pet (E), flocks of maya birds scattered over the open ground that hop and peck by day and flutter off when you come close, and little groups flying over; their side-on sheets are PixelLab frames cleaned in pxl (`assets/drafts/characters/critters/pxl/`, `build.ps1`) |
| `npc.gd` | One NPC: a sheet animated by the boy's rig, strolling near home, talking, looking at the student when standing about, stopping to wave and say hello, an umbrella in the rain |
| `npcs.gd` | The cast and their talk scripts (questions, replies, what they remember), the talk hint, speech bubble and reply card |
| `audio.gd` | Synthesised music, footsteps, blips, crickets, the student murmur, birds and rain (no audio files) |
| `atmosphere.gd` | Rain and wet ground, puddles and lamp reflections, light shafts, falling leaves |
| `opening.gd` | The opening on a plain launch: a manga-style memory of the campus in Tagalog, page by page (`opening/README.md`) |
| `opening/` | The opening's pictures: `panels/` (drawn), `photos/` (campus photos standing in until drawn) |
| `shaders/` | Edges, leaves, sky, display grade, light shafts, water, fountain spray, flags |
| `sprites/` | The sheets the game loads: `boy/`, `girl/` (idle, walk) and `npcs/<id>/` (idle, walk, talk, wave, portrait). Built from `assets/drafts/characters/`; don't edit them by hand |
| `main.tscn` | One node with `aps.gd`. Keep it that way so diffs stay readable |

Boxes that share a size and material are batched into MultiMeshes (about 34,500 boxes), and
`merge_static()` then bakes the small batches and every small unnamed mesh into one mesh per
material and 24 m square (about 11,000 separate meshes become about 2,800). Name a node if code
changes it at run time, and build meshes with `w.commit(tool)` (see the style guide, Geometry).

## Performance

`--bench=<absolute JSON path>` (windowed, not headless) visits every fast-travel place, then
holds Shift+D for 8 s, with vsync off, and writes frame times, CPU, GPU and draw calls per place
(`dev_bench.gd`). On a Ryzen 5 3600 and a GTX 1660 Super at 1600x900 it averages about 167 fps
(about 71 before the November 2026 performance pass); see `PERFORMANCE_REPORT.md` at the repo root.
Close other games while measuring: they share the GPU and inflate its times.

## Checks

```powershell
.\tools\run-aps-godot.cmd --headless -- --test
```

Checks the canteen and signs, that the wing faces the patio, the road bend, lawn and patio, walking round the corner, the canteen view facing the stalls, the closest zoom, column/pier/stall/tower/table collisions, the
rail gap, walking up the canteen steps, floor heights, lights per time, sheet
switching, sprite shadows, and that the wide/whole-building framings contain
the frontage, and the gym inside (walking in through a doorway and the side entrance, its two storeys, the stairs and bleacher rows, the stage and backstage, the cutaway and the hall view), SJH, MGN, the middle road, the chapel (its levels, both walks, the view of each side, the trees that step aside, in and out through its doors, the hall, the platform and a side room), every fast-travel place being walkable, the NPCs (spawned on walkable ground, wandering, noticing and waving, umbrellas, talking, choices, the talk closing when you walk away), the campus sounds, rain wetting the ground and drying, and the Main Building and the side gate (the front and its grounds, walking into the lobby and out, the courtyard and its cutaway, the stage, the Student Center's gate through to the courtyard, the stairs and the ring upstairs with no stepping off, the flag circle, the walk to the turnstiles, the gate view, the gate strip and the colonnade's cutaway), and the Epiphany of Angels (built, its levels and solids, the north view and its cut, the gate view, the walk from the side gate down the steps into the Main Gate covered walk, the north covered walk). Rendered pixels need the GPU: `sh tools/capture-aps-godot.sh`
writes review shots into the ignored `builds/aps-godot-review/port/`.

Optional arguments after `--`: `--hour=5.75|8|12|16.5|17.75|18.5|21`, `--weather=clear|overcast|rain|storm|windy`, `--girl`, `--x=`, `--z=`,
`--level=` (an upper storey inside the gym), `--zoom=`, `--angle=`, `--view=canteen|gym|gym-side|gym-in|sjh|sjh-rear|mgn|middle|middle-north|fountain|student-center|formation`, `--pixel=auto|crisp|pixel`,
`--walk=<seconds>`, `--rain`, `--bench=<absolute JSON path>` (see Performance), `--talk` (start a conversation with whoever is in reach), `--travel` (open the fast-travel panel), `--hide-help`, `--capture=<absolute PNG path>`.

Geometry is approximate, from the walk photos, not a survey. The far sidewalk,
verge, road markings, the bend's exact radius, drain grates, rooftop tanks/vents, AC units and the
canteen's rear wall are additions made in Godot, not taken from photos.
