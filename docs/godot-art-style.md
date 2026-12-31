# Godot Art Style and Workflow

From now on, campus work moves to **Godot 4**, in the style set by the APS scene in
[`src/drafts/aps-godot/`](../src/drafts/aps-godot/README.md). This document is the
single source of truth for that style: shadows, lighting, shaders, materials,
the pixel pipeline, the camera and the way we build. If you (or your AI assistant)
add anything to the Godot project, follow this file so every machine stays in sync.

The browser game (`npm run dev`) still runs and is not deleted. New 2.5D/3D work
does not go into the browser or the Three.js trial (`aps-3d.html`); those are
frozen references.

**Contents:** [Quick start](#quick-start) · [Style pillars](#style-pillars) · [World conventions](#world-conventions) · [Campus plan and merging buildings](#campus-plan-and-merging-buildings) · [Pixel pipeline](#pixel-pipeline) · [Materials and textures](#materials-and-textures) · [Geometry](#geometry) · [Trees and grass (2.5D foliage)](#trees-and-grass-25d-foliage) · [Lighting](#lighting) · [Shadows](#shadows) · [Environment](#environment) · [Shaders](#shaders) · [Characters](#characters) · [Camera](#camera) · [Collision and floors](#collision-and-floors) · [Adding a new building or area](#adding-a-new-building-or-area) · [Before you open a pull request](#before-you-open-a-pull-request) · [Do not](#do-not) · [Prompt for your AI assistant](#prompt-for-your-ai-assistant)

---

## Quick start

| What | How |
| --- | --- |
| Engine | **Godot 4.7.2 stable**, Forward+ renderer. Put the portable editor at `builds/godot-tools/4.7.2/Godot_v4.7.2-stable_win64.exe` (ignored by git), set `GODOT` to your executable, or have `godot` in PATH. On macOS set `GODOT` to the app's binary (`Godot.app/Contents/MacOS/Godot`) and run the same commands with it, e.g. `"$GODOT" --path src/drafts/aps-godot --headless -- --test`; macOS has no `timeout`, so run captures one at a time. Download: <https://godotengine.org/download/> |
| Play | `tools\run-aps-godot.cmd` (Windows), or open `src/drafts/aps-godot/project.godot` in Godot and press F5 |
| Editor | `tools\run-aps-godot.cmd -e` |
| Checks | `tools\run-aps-godot.cmd --headless -- --test` prints JSON; every check must be `true` and `checks_pass` must be `true` |
| Review shots | `sh tools/capture-aps-godot.sh` writes shots to the ignored `builds/aps-godot-review/port/`. One shot: `-- --hour=16.5 --hide-help --zoom=28 --capture=<absolute .png path>` |
| Preview flags | `--hour=5.75\|8\|12\|16.5\|17.75\|18.5\|21`, `--weather=clear\|overcast\|rain\|storm\|windy`, `--girl`, `--x=`, `--z=`, `--level=` (start on an upper storey inside the gym, e.g. `4.95` the stands' aisle, `1.95` the stage), `--zoom=`, `--angle=`, `--view=canteen\|gym\|gym-side\|gym-in\|sjh\|mgn\|middle\|middle-north\|fountain\|student-center\|formation`, `--pixel=auto\|crisp\|pixel`, `--walk=<seconds>`, `--free-cam=<yaw>,<pitch>` (degrees: start in the free cam looking that way, e.g. `--hour=21 --free-cam=200,30` for the night sky), `--hide-help`, `--capture=<path>` (all after `--`). The chapel plaza: `--x=-34 --z=55 --zoom=32` |
| Campus plan | `npm run export:godot-plan` regenerates `campus_plan.gd` from `src/game/campus/plan.ts` (run it whenever the plan or `osm.ts` changes) |

Files:

| File | Owns |
| --- | --- |
| `aps.gd` | The pixel buffer, camera, time of day, environment, UI, input, the headless checks and captures |
| `dev_travel.gd` | **Dev tool:** the F1 fast-travel panel. Places live in `travel_places()` in `aps.gd`; when you merge a building, add its spots there (the `fast_travel` check makes sure each is walkable). `--travel` opens it for captures |
| `dev_free_cam.gd` | **Dev tool:** the F2 free cam. The camera leaves the student and flies anywhere (mouse look, WASD, Space/Ctrl up and down, Shift fast, wheel speed); it turns perspective while flying, the camera zones and cutaways stop, and F2 or Esc hands it back. Not a game view: don't tune the style from it (the `free_cam` check) |
| `world.gd` | APS, the canteen and patio, the street, the helpers, materials, procedural textures, and the collision rules and floor heights that tie every area together |
| `campus_plan.gd` | **Generated, do not edit.** Every building's real outline and the named places from the team's plan, in Godot metres |
| `roads.gd` | The campus loop road (centre line as straights and turns) and `across()`, the distance across the road at any point |
| `campus_kit.gd` | **The parts every polished area is built from** (see [The campus standard](#the-campus-standard)): paving, steps, pillars, roofs, iron, piers, lamps, benches, hedges, palms, ground cover, water, flags; and the check that new areas use it |
| `cars.gd` | The parked cars that are real models (see [Cars from Blender](#cars-from-blender)): their sizes, materials and `park()` |
| `areas/chapel.gd` | The chapel's outside, from Sean's photos and the measured drawing approved on 2026-12-31, in chapel metres (x back from the front glass, y up from its floor, z south of its middle line): the roof shell with its three fins and the cross, the glass front, seven curved steps, along each side four bays with a glass door in the middle and a gold panel in a pointed arch, terraces with the air conditioners' boxes and stairs between them, the two wings; its shape for the others (`beside`, `by_wall`, `in_hall`) |
| `areas/chapel_inside.gd` | The chapel inside: aisle and pews, the yellow windows, the starred vault over the altar, lamps, saints on stands, the pierced frieze, the aisle's polish, the two side rooms, its lights and the view's values |
| `areas/chapel_altar.gd` | The altar: the carved screen in its niche, the side altars, the round platform and what stands on it |
| `areas/chapel_figures.gd` | The chapel's statues: saints in embroidered habits, the Guardian Angel, the crucifix, gilt angels and flowers, all of one part's in one mesh coloured at its corners |
| `areas/chapel_grounds.gd` | The ground round the chapel: the parking and its seal, the paved ring and ramps, both walks, the lawns with their trees, bamboo, sheds and cages and what lies about on them, the street lamps, the bays' kerb by SJH; which side of the chapel is looked at from where, and what steps aside |
| `areas/plots.gd` | Reserved plots for everything on the layout not built yet: dashed white outlines, painted names and tags, all hidden in play and shown with **F3** (dev) |
| `areas/gym.gd` | The Immaculate Heart Gymnasium from outside, under its own pivot, with its porch, steps, tents, props, apron and lane, and the ramp up to its side entrance; its doorways are open. What only shows from outside is in groups named `Outdoors...`. The lane by the north gable is flat past the side entrance, then rises east (`LANE_RISE` x 86..97) to `LANE_TOP` 0.55 m at the back, a low retaining wall along its court side |
| `areas/gym_interior.gd` | Inside the gym: the court, stands, balcony, lobby, rooms, stage and roof structure, its storeys and collision, and which groups the camera cuts away; what only shows in there is in nodes named `OnlyInside` |
| `areas/hallway.gd` | The APS ground-floor hallway, the bust and the campus map, and its cutaway zone |
| `areas/sjh.gd` | St. Joseph Hall under its own pivot (facing north), set back 12 m (`SETBACK`) from its OSM outline to match the team's map and leave room for its front, and 2 m east of it (`EAST_SHIFT`) so the drive to MGN is ~4.7 m wide as in the photos; its raised ground floor (the walkway on a plinth; in front, along the whole building, grass with shrubs and bamboo at 0.5 m from the plinth to a low stone wall at the kerb (the front row of cars parks against it), and through it the brown paver sidewalk winding from side to side and sloping to the ground at both ends; at the centre tower the long stair out to the kerb: the steps up to the elevator lobby across the tower, a deep brown landing where the sidewalk meets it, the flight down between its handrails with grass and shrubs either side, and a planter box; clad piers, bar tables and bins, the diamond-tiled floor), the west end (the passage through the terracotta block and its steps, the ramp, the yard, the lane to MGN under the bridge), the Mary statue (a square white pedestal with a moulded cap and the black plaque, a white rose with a blush-pink heart on her chest, a pale-blue mantle) on one big lawn behind a rounded yellow-painted kerb (`lawn()`), the concrete drive off the road's bend round it along MGN's garden into the lane (`DRIVE`, ~4.4 m), and two rows of parked cars (by the chapel, and in front of SJH); the back from the rear photos (`assets/SJH BUILDING/rear/`) and the lane behind it, reached round the east end |
| `areas/mgn.gd` | The Mamerto G. Nepomuceno Building from outside, under its own pivot (facing east onto the west road): the open-corridor long block, the box-window wing over the entrance and open stair, the north block, the south wing with its service block and roof tank (its front flush with the long block's, ~9 m from SJH under the bridge, which joins the two buildings' third floors and rises 0.5 m to SJH's taller storeys), the raised garden in front, running on past the south wing, with the brown paver walk from the drive opposite the Mary statue angled north in to the corridor (`WALK_X`, `WALK_SLANT` 3 m), the garden split into two beds either side of it (grass wedges filling the slant), the walk sunk between their white-kerbed faces and rising from the drive's level to the corridor floor (`WALK_Y`), the north entrance on the north block's road face (a raised forecourt of pale grey squares in dark grout bands at 0.25 m behind a white kerb, under the overhang on two pillars, a grated drain, bins and potted plants; red octagon pavers beside it to the boulevard's covered walkway, running on over the west road's sidewalk to the boulevard's corner, where the kerb curves into the south lane (`MiddleRoad.CORNER_R` 2.5 m, painted yellow)); walkable up to the turnstile |
| `areas/student_center.gd` | The Student Center: the open arcade between the boulevard's south covered walkway and the Main Building, all from the campus kit: the floor, the planter of lady palms, the posts and pipes, the sheet roof with the vault over Cafe Juan's door, the cafe (its glass, the room behind it, the steps and carved sign), the courtyard gate, the offices, the study desks, the west end, the brick apron with its vine arch and garden fence, the lawn at its east end; its camera weights (`view_for`, `covered_for`) and its fade groups (`ROOF_GROUP`, `FRONT_GROUP`, `FADES`) |
| `areas/djdn.gd` | The Main Building (DJDN), from `assets/MAIN BUILDINGS DJDN/`: the front (`_front`, `_pavilion`, `_porch`, `_portico`, `_steps`: two storeys of sash pairs between cornices, the pavilion 2.5 m proud with its attic, four Ionic columns, terrazzo steps), the drive, the forecourt and the empty bays (their edge slopes up from the drive over `RAMP`, no kerb), the garden with its lamps (`LAMPS`, `LANTERNS`) and the floodlights on the walls at night, all from the campus kit; inside, the lobby (travertine, the bust, the glass case, the boards, two mirrored stairs, the mezzanine with its bay), the arcade (`_arcade`: two yellow marbled columns between arched piers), the courtyard (red tiles in a grey frame, the five-step stage, the theatre front with its raised lettering, the lattice masts hung with ivy, the glass roof), the galleries on both storeys and the stair up either side of the stage; its storeys (`floors`, `floor_at`), its views (`front_for`, `inside_for`, `width_cap`, `focus_lift`) and its fade groups |
| `areas/side_gate.gd` | The side entrance, all from the campus kit. The flag circle: a grass bank with a low kerb (yellow by the steps) up to a round plaza of pale and dark washed stone, white cobble rings and an eight-point star of ground cover, the flag on its granite pedestal, six yellow and black posts on chains, clipped hedges, royal palms wound with rope; four flights of washed-stone steps between sloped cheeks. The walk to the gate: diamonds of pale stone in dark bands with a white stone at each crossing, slab benches, bollard lights, low iron fences. The gatehouse (white piers, the band with its words, stepped cornice, glass pyramid in a diagonal lattice, turnstiles, iron gates), the colonnade and its two clay-roofed pavilions, the street fence, the car gate, the guardhouse, the empty parking, the bronze angel (a stand-in, one of the Epiphany's figures, until there are photos). The fence's frame (`fence_local`, `fence_world`), the gate view (`view_for`, `GATE_TURNS`, at least `GATE_BACK` 46 m back so the palms stay whole), its haze (`HAZE_LZ`) and its fade groups (`FADES`: palms another view would slice, the colonnade's inner row while the student is under it) |
| `areas/epiphany.gd` | The Epiphany of Angels, from `assets/epiphany of angels/` and the gate's photos, square to the grid (axis z 86, `AXIS`): the road of dark octagon pavers (`octagon_grey`) from the Sto. Rosario fence (x -261, `WEST`) to the road by Rotonda 2 (x -213.5, `EAST`), pairs of white diamonds along its bands, the seal near the gate (`_seal_texture`, its top to the gate so it reads upright in the gate view); raised curb walks of pebble-wash slabs with ochre panels; the lawns with eight stone angels on panelled pedestals (four a side, sculpted in Blender, see "Statues from Blender"), carved benches on paved beds, rust-brown crook lamps, fluted urns; the Sto. Rosario Gate: carved piers (`_carving`, one relief surface of 2.8 cm steps built from little hills, shared by every pier) with lantern clusters, the double gate's leaves sweeping up to the middle, wings and pedestrian gates (`_curved_iron`, square bars), the street fence, papal flags, the dark LED board; north the bed of heliconias and the covered walk with its pavilion, both under low roofs of old red-brown sheets (`sheet`); south the spreading trees, wild bushes, the fallen trunk, the Memorare stone, the path, the planted gutter along the road by Rotonda 2, and the Main Gate covered walk along the avenue fence; the black swing gate, the Guardian Angel car gate, the hatched crossing and four yellow-nosed steps up to the side gate colonnade's west pavilion. Its camera: facing north with everything nearer than `cut_z` cut away (`view_for`), turning west to the gate near the street end (`west_for`). No cars |
| `areas/rotonda.gd` | Rotonda 2, the fountain plaza in front of SFJ, from the campus kit, on the plan's plot (middle `CENTER` (-196.6, 84.3), rim 9.6 m): a band of dark washed stone and a pale rim round an inner disc of pale stone with a star drawn in cobbles (from the drone shot "FOUNTAIN IN FRONT OF SFJ.png"), bollard lights, swan-neck lamps at the rim; in the middle a ring of clipped ground cover round the pool: rough stone slabs for its rim, moving water (`water.gdshader`), the stone bowl and eight foaming jets (`spray.gdshader`). An apron west to the Epiphany's road (its kerb opens there) and the flag circle's west flight (`SideGate.FLIGHTS`, four risers) down to it. Facing north there everything nearer than `CUT_Z` (z 94.6) is cut away; past `HAZE_NORTH` the bare ground goes into the haze |
| `areas/pgn.gd` | The Peter G. Nepomuceno Building (world coordinates, the plot squared to x): an L, the long block's face on the boulevard at z 49.2 and the wing beside APS on the west road. A dark grey ground floor (`4e555b`, 4.2 m) set back 1 m under the first band; nine 3.3 m floors, each a white band (`f4f5f1`, 1.1 m tall, standing out 1.1 m, rounded at the outside corners) over a row of blue windows (`3c63b4`) in white frames, grey ribbed louvres angled at the bands' edge; a white louvred stair screen, the name in gold, an orange strip over the covered walkway; the roof box with its vents. At the west end a blue glass stair tower (`2648d8`) and a dark louvred corner with the name in steel, beside the paver lane (`MiddleRoad.PGN_LANE`) with potted trees up to the courtyard. In the lane the camera looks north (`lane_for`); the boulevard's south view cuts at `MIDDLE_CUT_Z` 50.4, in front of PGN's bands |
| `areas/formation.gd` | The Sister Josefina G. Nepomuceno Formation Center (world coordinates, front at x 25 facing the east road), set back inside its plot, two plain blocks at its back against the chapel's (`SOUTH_BACK`, `NORTH_BACK`): the north wing 2.3 m clear of the lawn-side sidewalk round the bend (`SIDEWALK_FAR`, from the kerb to 13.5 across), the drop-off between the steps and the road. Cream stucco (`f1e8cb`) with white bands (`f7f1dc`); a 4.4 m ground floor whose open colonnade (raised 0.45 m, three steps) has white grilles over dark doors and the name in grey steel letters on the sign band; two 3.5 m floors of windows between slim fins; a white fabric barrel-vault canopy on steel arches over the roof terrace; the 16.2 m stair tower with two green-glass strips behind white louvres; the curved wings (half discs: north r 6.2 full height, south r 7.5 a storey lower). A concrete way in at the north end, grey stamped pavers on the apron and the way out round the island (its two-trunked tree, lime hedges, grey bollard lamps), the gabled green kiosks (`World._kiosk`). Facing it (`view_for`, turn 3 like MGN) the camera cuts away everything east of `CUT_X` 44.8 |
| `areas/aero.gd` | Aero Hall (the plan's annex; only its front part is built, the strips behind the gym are bare): one storey of navy ribbed walls (`2d3548`) on a white base under dark grey ribbed gable roofs with black fascias; the taller front block's gable faces the gym's GYM doorway. The concrete beside it starts at x 38.8 (SJH's east face, with room for SJH's 2 m shift east). Facing the gym from out here the camera cuts away everything west of `CUT_X` 38.6, past the road's end only (`cut_for`) |
| `areas/beside_aps.gd` | Beside APS, from `assets/Fix beside aps/`: between the canteen wing's east wall (x 43.45) and the Covered Court (x 53). North of the tip a paved lane (`LANE_Y` -0.05) between the canteen's back and Sacred Heart's front (x 51.2), on past APS's east block (`APS_EAST`, x 36.8..46.7, white, 21 m, sunshade slabs and windows on its lane face) to the gate under the bridge (`GATE_Z` -13.8, the new north bound). In the lane the camera faces the side the student is on, like the boulevard: west at APS's back from the west half (`lane_west`), east at Sacred Heart's front from the east half (`lane_east`), north up the lane in the middle; behind the student's side is cut away, and the controls keep their side while a key is held; past the tip a kerbed island of interlocking pavers (`ISLAND`, x 44.4..48.8, z 23.5..47.5, at 0.0) on the east road: the pergola at its north end (cream stone-block pillars 2.85 m in two rows 3.3 m apart, dark steel frame and ribbed roof, wire mesh, hanging roots, the vine roof and fringe, red concrete tables `b04a33` with benches, palms in stone bowls, clay pots), then green picnic sheds under two tall trees, a palm bowl and a big pot. At the tip's foot round wooden tables under square brown umbrellas (`8e4c38`) and two bins; east of the island an empty parking lane (`PARKING`, 3.8 m, at the road's height) down to the gym's apron. No cars |
| `areas/court.gd` | The Covered Court, from `assets/images/buildings/covered court beside IH/` (world coordinates; the plot is drawn in `plan.ts`, 4 m east and 3 m south of OSM, the shed x 53..99, z 22..59): floor at 0.3 m; a gabled nave on grey steel portal frames (`7c8186`, columns every 5 m at z 26.3 and 54.7, knee 9.2, ridge 15.2) and a low aisle each side on lattice girders (eave 5.4, top 6.3); pale ribbed roofs; both gables white ribbed sheet round a big arched window grid with louvre panels. Inside: the maroon basketball court across the west end (`7a2e30`, olive border `8a7a47`, grey keys, the winged seal, HOLY ANGEL UNIVERSITY painted beside it), two red volleyball courts (`a03f2f`, orange edges) with black net posts and ladders, white monobloc chairs, concrete bleachers under the north aisle, a concrete parapet along the south side, the west front's steel railing and small stands; the yellow AERO LABORATORY gate at x 93.5 (the lab behind it closed). The roof is its own node (`ROOF_GROUP`), faded while the student is under it; on the floor the camera faces east down the courts (`view_for`) and cuts away everything west of the front. Facing south from the lane the camera cuts away everything north of `CUT_Z` |
| `areas/sh.gd` | The Sacred Heart Building, from `assets/Sacred  Heart and APS/`: the west block on the lane (x 51.2, grey-beige exposed aggregate `bdb4a3`, four storeys: 3.6 m then 3.3 m; piers, spandrel bands, dark-framed windows, aircons, the name in steel letters, a planter of shrubs, a breeze-block screen at the recessed north bay), the covered bridge to APS at the third floor and the pale green gate past it; the north block on the square (z -5.9, three open galleries behind cream parapets `e3dccb` and columns every 4.5 m, the name on the top parapet, a cream ground floor with grey-blue doors, notice boards and windows); the white east wing (x 94.1) with its blue glass stair (`2f4f9a`). The covered walkway (z 17..21.15) along the west block's south side: lady palms, a concrete path, teal picnic tables on red pavers, a curved amber roof on a steel truss (`WALK_ROOF`, faded while under it), white pillars and black iron bars along the court. The square (`herringbone` pavers, maroon bands): the brick fountain with the statue of the Sacred Heart on its pedestal (lion's head) facing the court, navy twin-lantern lampposts, trees, palms, bins, flowering shrubs along the fence. In the square and the walkway the camera faces north and cuts away the court past the fence (`court_cut_for`) |
| `student.gd` | The player sprite, its animation, foot contact shadow and movement |
| `shaders/edges.gdshader` | Pixel outlines, crease highlights and drifting cloud shadows over the 3D world |
| `shaders/weathering.gdshader` | The grime band and paint patches on every wall material (a second pass) |
| `shaders/leaves.gdshader` | Foliage cards |
| `shaders/water.gdshader`, `spray.gdshader`, `stream.gdshader`, `flag.gdshader` | A pool's moving water, a fountain's foaming jets, its thin arcing streams, a flag in the wind (all through the campus kit) |
| `shaders/sky.gdshader` | Screen-graded sky; at night the stars, the Milky Way and the moon |
| `shaders/display.gdshader` | Final colour grade and vignette |

Everything is built from code. There are no imported 3D models and no photo
textures. `main.tscn` is one node with `aps.gd`; keep it that way so diffs stay
readable and merges stay easy.

---

## Style pillars

The look is **Until Then-inspired**: crisp pixel art in a real 3D space.

1. **Real campus, 1:1.** Every building is drawn from the reference photos in
   `assets/images/buildings/` (APS: `PANERGO AND GIL APS BUILDING/`, the corner,
   patio and canteen in its `corner, patio and canteen/` subfolder) and placed
   from the aerial map. Proportions come from photos; write "approximate, from
   the photos" in the code when they are not measured.
2. **Pixels are whole blocks at every zoom.** The world renders into a small
   buffer and is enlarged with nearest-neighbour sampling. No smoothing, no
   sub-pixel crawl. Wide shots stay sharp; close shots match the sprites' own
   pixel density.
3. **Warm sun, cool shade.** Light is cream to amber; shade is a readable
   blue-grey, never black. Night is deep blue with warm windows and lamps.
4. **Directional shadows from one sun.** Buildings, trees, umbrellas and the
   student all cast real, crisp shadows in the same direction. Morning and
   afternoon cast opposite ways; noon is short.
5. **Dimension through form, not texture.** Slabs, sills, piers, rails and
   window frames are real geometry with thickness. Textures stay quiet (low
   grain) so the form and the outlines carry the detail.
6. **Restrained atmosphere.** Light SSAO, soft glow only on emissive things,
   gentle fog in the distance, a mild vignette. Nothing glossy, nothing bloomy
   in daylight.
7. **Matte materials.** Lambert diffuse, specular off (glass is the only
   exception). Nothing should look wet or plastic, **except while it rains**
   (see Weather and atmosphere): then the hard ground goes dark and glossy and
   dries again when the rain stops.

---

## The campus standard

The Epiphany of Angels set the look (approved by Sean, 2026-12-24), Rotonda 2, the side entrance,
HAU Boulevard, the Main Building (outside and in) and the Student Center follow it, and **every further area, change or repair does too**. A new area is built this way from the
start; an older one is brought to it when it is next worked on.

1. **Build from the campus kit** (`campus_kit.gd`): `const Kit := preload("res://campus_kit.gd")`, then
   `Kit.new(w)`, or `Kit.new(w, turn, origin)` for an area turned off the grid. Don't make a second
   pillar, fence, lamp or hedge. When a part is missing and another area could use it, add it to the kit.

   | For | Use |
   | --- | --- |
   | Paving | `w.worn("washed", ...)` (pebble-washed stone, pale and dark), `cobbles`, `ground_ring`, `rim_slabs`, `strip`, `crack`; `flat` for any outline; `bare_ground` (earth worn through a lawn, drifts of dry grass) |
   | Steps and edges | `prism` for sloped cheeks, `block` for treads with a pale worn nosing; paint only at the ends by the steps; `slab` (a raised floor or step on any outline) |
   | Curved things | `smooth` (a line through points) and `aside` (its other edge) for walks and kerbs; `sweep` (a bar along a line in space: a kerb round a bend, a vault's rib, a coping); `surface` (a bent sheet from a function: a roof's shell, a vault); `gothic` (a pointed arch's outline) |
   | Roads | `w.worn("broomed", ...)` with joints and a `long_crack` down each lane; `kerb` (cast, its road edge taken off, joints, a worn lip); markings laid flat in `w.material("paint", ...)` |
   | Covered walks | `walk_pillar` (waist moulding, dark carved panels), `hip_roof` and `slope` with `covering("clay")` or `covering("sheet")`, rafters' ends under the eaves |
   | Inside | `w.worn("travertine", ...)` and `w.worn("cotto")` floors (they stay dry in rain), `patterned_rail` (the iron balustrade with ringed drops, its handrail in wood or steel, also up a stair), `arch` (the wall over a flattened or full arch), `hung_lantern`, `form` (a modelled shape from oval rings: a bust, a statue), `ivy` (curtains of it from a truss or a wall's top), `plastic_chair` (single or stacked), `seal` (the university's shield, painted), `clear_glass` with `panes` (see-through glass, for a room behind it) |
   | Walls | `mouldings` (cornices and bands from rows of [bottom, top, how far out, material], returned round the ends), `dentils`, `ionic` columns with `ionic_head`, `pierced_rail` (a low wall of pierced panels), `letters` (raised serif capitals, only those in `GLYPHS`), `garland`, `clad` (metal panels with open joints), `box_canopy` (panels round a canopy, its underside drawn in), `awning_grid` (a window grid with some panes pushed out, fins before it), `mural` (leaning painted bands, on a curved wall too; given one `origin`, the pieces of a cut wall line up), `stains` (black runs under an edge, damp at a foot, blotches on a flat top: many strips in one draw), `picture` (a painted image on a wall or a board; small letters for it in `SMALL`); in a `Kit.new(w, turn, point)` turned to the wall, x along it and z out of it |
   | Fences and gates | `pipe_rail` (steel tube, up a slope too), `grille`, `scissor_gate`, `pier`, `iron_line`, `curved_iron`, `chain`, `picket_fence` (low, for gardens) |
   | Things standing about | `bowl_urn` and `vase_urn` (carved stone), `bowl_pot` (terracotta), `slab_bench`, `bollard`, `swan_lamp`, `scroll_lamp` and `lantern_post` (their lights are in `world.lamps`), `lantern` (the old glass one, to hang), `steel_pole`, `bins`, `flag`, `banner` (hung from a bar), `square_bollard`, `picnic_shed`, `bulbs` (a string of them), `spot_lamp` (a can on a yoke) |
   | Clipped plants | `hedges` in the photos' colours (`HEDGE_GREENS`, `RED_TIPS`, `LIME`), `clipped_tree` (`WHITE_TOPS`), `balls` and `cloud_tree` (balls on one stem), `cones` (small conifers), `ground_cover` |
   | Trees and wild plants | `royal_palms`, `young_palms` (short stems, for beds under windows), `clump_palms` (arecas, MacArthur palms), `bamboo`, `lady_palms` (fans on thin canes, for planters and pots), `bougainvilleas`; `_strap_bed` in `TI_REDS` for ti plants; in `world.gd` `_spreading_tree`, `_bush`, `_strap_bed` |
   | Lawns | `w.worn("lawn", Color("dcebb4"))` with `tufts` at the edges and fallen leaves (`_litter`) |
   | Water | `water`, `jets` (foaming columns) and `streams` (thin arcs) |

2. **Nothing is brand new.** Ground, stone and roofs use `w.worn(...)`; borders have joints, edges
   have a lip or a kerb, leaves gather along them.
3. **Work from the photos**, part by part, and put in what stands there: signs, bins, chains, ropes.
4. **Light and sky are the campus's**, never an area's own (see Lighting). At the campus's edge the bare
   ground goes into the haze (`HAZE_...`, `_open_ends()`); no scenery past the fence.
5. **Nothing is cut in half.** What another view's cut would slice, or what would hide the student, is
   a fade group: list it in the area's `FADES` and answer for it in `roof_hidden()`.
6. **It stays fast.** Leaves are MultiMeshes, cards are cut to their leaves, random placement is seeded.
   Measure the view before and after on a small graphics chip (a Vega 8 is the yardstick): none slower
   than the Main Building's front, about 35 ms a frame.
7. **The old look is closed.** `_tree`, `_shrub` and `_cards` are only for the areas in
   `BEFORE_STANDARD` (`campus_kit.gd`). The `campus_standard` check fails when any other area uses them or
   does not build from the kit; take an area off the list when it is redone, never add one.

---

## World conventions

- **Units:** metres. **Y up.** **+Z points to the road (towards the camera).**
- **The grid is the team's campus plan** (`src/game/campus/plan.ts`, metres from
  the chapel), moved but not turned: **x = u + 4.7, z = v + 58.8**. x runs along
  APS (west to east), z from APS towards the chapel and SJH. The origin stays at
  the APS main entrance, at ground level.
- **APS on the grid:** the classroom wing x −63..18 (its real west end, beside
  PGN), the tall balcony block x 18..31, the stair tower x 31.3..36.5, the
  canteen wing x 32.7..43.3 and z −4.2..24.95 (its tip on the plan's z 24.9).
- **The chapel**'s own zero, its front glass on its middle line, is at (−21.9, 59.4) (`Chapel.ORIGIN`); it faces
  west, and its roof runs from x −27.5 at the lowest fin's middle back to 10.3.
- **Ground levels:** lawn −0.2 (the base under everything), road −0.19, kerb
  top 0.0, sidewalk −0.04, canopy tile 0.03, patio
  −0.05, canteen hall floor 0.45, chapel floor 1.06 (`Chapel.FLOOR`; its parking −0.04, its walks −0.15), gym hall floor 0.75 (the
  stands' deck and the balcony 4.95, bleacher rows +0.4 each, the stage 1.95), SJH's
  raised ground floor 0.9 (`Sjh.WALK_Y`: the cars park at road level) and the brown
  sidewalk and stair landing along its front 0.5 (`Sjh.LANDING_Y`); risers 0.1, treads 0.33.
- **Storeys:** APS wing 3.05 m, tall block 3.0 m, canteen 3.05 m over a
  ~5.3 m open hall.
- **Plan:** APS is an L. The canteen wing stands forward from the stair tower,
  its stalls facing **west** (−X) onto the herringbone-brick patio in the corner.
- **Roads** (`roads.gd`): one loop round the chapel lawn, drawn as straights and
  quarter turns. It runs along the APS front at z 4..11, round the patio bend
  (centre (8.5, 20.5), radius 13), past the canteen's tip, down the east road
  (x 37..44, by the Covered Court and the Formation Center), along the south road
  (z 106.5..113.5, by SJH), and back up the west road (x −62..−55, by PGN). The
  lawn is always on the road's right and the buildings on its left. Everything
  asks `across()`: under 4 is the building side, 4..11 the carriageway, over 11
  the lawn. Change the road only by editing `PIECES`; the surface, kerbs,
  sidewalks and paint follow. A side road opens the loop's building-side sidewalk
  and kerb with a rect in `OPENINGS` (`Roads.opened()`).
- **HAU Boulevard, the middle road** (`areas/middle_road.gd`), from the boulevard
  photos and Sean's labelled aerial: a divided road from the west road's mouth
  (x −62) straight west to the angel fountain (−165.6, 64.6), between PGN's face
  (z 49.3) and the Main Building's and MGN's faces (z 79.9), 30.6 m apart (plan.ts
  moves those three outlines to make room, `SHIFT_V`). It is the same on both sides
  of the median (centre line z 64.6). North to south: planter 49.3..50.1, PGN's
  covered walkway 50.1..53.6, concrete edging, the shrub strip 53.9..55.7, the open
  walk 55.7..58.7, the hedge strip 58.7..60.2, the north lane 60.2..63.8 (one car;
  traffic runs west), the grass median 63.8..65.4, the south lane 65.4..69 (east),
  the hedge strip 69..70.5, the open walk 70.5..73.5, the shrub strip 73.5..75.3,
  edging, the south covered walkway 75.6..79.1, planter 79.1..79.9.
  - **Covered walkways:** cream 60 cm tiles (`slab`, floor 0) between two strips of dark
    pebble wash: two rows of terracotta pillars 3.0 m apart (front at z 53.35 / 75.85,
    back at 50.35 / 78.85), a bay of 3.2 m from x −64.9 (28 pairs), each pillar six rough
    blocks with a groove between to 2.34 m and a white steel post on it; the roof rises
    towards the road (beams' undersides 2.74 at the back, 3.1 at the front), close white
    joists every 36 cm with their ends out past both beams, corrugated `whitesheet` with
    leaves on it; honey washed-stone benches against the back row in every other bay, a
    mosaic every seven bays, a jar lamp per bay, tube lights and number plates on the back
    pillars. The planters behind hold only low plants (under the roof). The roof runs
    x −64.4..−151.8.
  - **Lanes and walks:** brushed concrete with a joint every 4.5 m, a paler gutter and one
    long crack wandering down each lane; cast kerbs, yellow only at the crossings and the
    noses; `octagon` pavers (−0.04) on the open walks, with the bronze `scroll_lamp`s every
    12.8 m, 0.75 m in from the hedge. In the photos their arms and banners face along the
    road; here they face across it, so they read in the side views.
  - **Strips:** a tall hedge along each covered walk in lengths, most of it red at the tips,
    with shade trees (`TREES`, clear of the lampposts) and the bins; a clipped hedge 0.64 m
    high along the lanes (low, so the camera sees the walk behind it) with steel poles
    between the lampposts; open ground with palms, ti plants and clipped balls by the mouth
    on PGN's side and at the west end; the median a bright low mat with stone urns of
    bougainvillea, cloud-pruned trees and taller poles, yellow noses at x −69.6 and −155.8
    with the round SLOW DOWN 10 KPH signs.
  - **Crossings** (yellow zebras, from the black marks on the aerial) at x −69..−66
    (the mouth), −107.5..−104.5 (the courtyard gate), −131.5..−128.5 and
    −146.5..−143.5, through paved gaps in every strip and the median, so each joins
    the two covered walkways. East of x −69 the open walks widen into paved plazas.
  - **The west end:** the walks end at x −157.5 with a kerb; the lanes run onto a
    round apron (radius 11.5, kerbed where nothing joins it) round the angel fountain: a
    wall of thin rosy bricks under a stone coping (radius 2.9), dark water, thirty thin
    streams arching in from the wall, a dark stepped foot, the eight-sided sandstone plinth
    with its plaque and a lamb's head at each corner, and the sandstone angel (wings raised,
    swept back) behind a girl and a boy, facing east down the boulevard. A ROUNDABOUT board
    stands by the basin (solid). Seen from the south the ground behind goes into the haze
    (`HAZE_NORTH`).
- **The Student Center** (`areas/student_center.gd`, from `assets/images/buildings/student
  center/`): the open arcade on its plot between the boulevard's south face (z 79.9) and
  the Main Building's (z 88.4), x −156.2..−89.6 (the last 5 m of the plot, to MGN, are a
  lawn with a tree). Across it: a red tiled planter of lady palms 79.9..80.6 with a steel
  rail on its inner edge, open at the boulevard's three western crossings (the
  boulevard's own south planter opens there too, tiled through); slim cream posts with
  their drain pipes on z 80.75 every 6.4 m; the floor (`circles` between plain red borders,
  0.12, one low step up from the walkway's tiles) to the back wall's face at z 88.0; a
  low roof of old white sheets (the ceiling, 3.3, is white 60 cm tiles with fans and light
  panels), broken by an arched one on trusses over Cafe Juan's door (`VAULT`). The back
  wall is the Main Building's ground floor in cream over a red tiled dado (to `DADO` 0.86).
  Going west along it: grilled office windows, lockers, the courtyard gate at
  −107.1..−104.1 (where the courtyard crossing comes in), Cafe Juan's steps and carved
  sign at −119.5..−115.1 with potted arecas beside them, its three bays of glass with
  the room behind (wood wall, shelves, high tables, bulbs on brass arms; back to
  `CAFE_BACK` 91.6 in the Main Building's north wing), stacked black chairs, a fire
  cabinet, pigeonholes under glass-block vents, a closet, more grilled windows, the teal
  screen, the BDO machine and the water dispenser. Study desks with dividers run
  along the wall (z 86.6) with white monobloc chairs; iron cafe tables and a red bench at
  the west end. Past it a herringbone-brick apron (−0.04) with a ring of dark pavers runs
  to x −166 and down to the fountain's round apron: a shade tree, the vine arch, iron
  chairs, clipped hedges on its outer edges, and the Main Building's garden fence with
  its urns at the back. **There are no photos east of the courtyard gate: that part is a guess.**
- **Local frames:** a wing that is not aligned with the frontage is built in its
  own straight coordinates under a turned `Node3D` (see `CanteenWing` in
  `world.gd` and `canteen_local()` / `canteen_world()`). Collision for it is
  tested in the same local frame. Reuse this pattern; do not hand-rotate every box.

---

## Campus plan and merging buildings

Everyone builds on the same grid, so buildings line up when they are merged.

- `campus_plan.gd` is **generated** by `npm run export:godot-plan` from
  `plan.ts` (`GODOT_PLOTS`). Never edit it by hand: fix `plan.ts` and regenerate.
- **The layout is Sean's labelled reference,** `assets/MAIN CAMPUS LAYOUT
  REFERENCE.jpg` (2026-10-18): black = buildings, orange = covered walks and
  student gates, pink = car gates, yellow = ground-level areas. `GODOT_PLOTS`
  traces it in that picture's pixels (`onLayout`), fitted to what is built (the
  angel fountain, the boulevard's mouth, the road loop's kerbs; 3-4 m at worst).
  Built buildings stay on their surveyed outlines. SFJ and STL keep their OSM shapes
  but sit where the picture puts them (SFJ 20.7 m south, STL 12.2 m, its pavilion on
  the boulevard's face line); the Student Center is the strip between the boulevard
  (z 79.9) and the Main Building (from z 88.4), built now (`areas/student_center.gd`); St. Gabriel and St. Raphael are one
  plot, "St. Gabriel"; the Gym Annex is "Aero Hall". Plaza de Corazon, outside the
  campus line, has no plot. The browser game keeps `BUILDINGS`, unchanged.
- Each plot has a **kind**: `building`, `walk` (a covered walk), `gate` (a student
  gate) or `ground` (Epiphany of Angels, Rotonda 2, the Flag Circle).
- Everything not drawn yet is a **reserved plot** (`areas/plots.gd`): a flat pad on
  its footprint (pale ground for a building, pale paving for the rest), a **dashed
  white outline** (1.2 m dashes, 0.8 m gaps, 0.24 m wide) and its short name
  **painted on the pad** in white, as big as fits (along z on a long, thin plot),
  with a small tag of its full name standing over it. In play the outline, the name and
  the tag are hidden, so an empty plot is plain ground; **F3** (dev) shows them. No two plots overlap each
  other or a built building, and none covers walkable ground (the `plots_clear`
  check). The student cannot walk into a plot.
- **To merge your building:**
  1. Build it in `areas/<id>.gd` (`<id>` as in `plan.ts`: `sh`, `court`, `gym`,
     `sjh`, `pgn`, `mgn`, `formation`...), on the plot's outline from
     `CampusPlan.PLOTS["<id>"]`, using `world.gd`'s helpers the way
     `areas/chapel.gd` does (`build(world)` gets the builder; call
     `world.box()`, `world.material()`...).
  2. Call it from `world.gd`'s `build()` next to `Chapel.new().build(self)`.
  3. Add `<id>` to `BUILT` in `tools/export-godot-plan.mjs` and run
     `npm run export:godot-plan`. The plot disappears.
  4. Give it static `blocked(x, z)` / `walkable(x, z)` / `floor_height(x, z)`
     functions and call them from `world.gd`, like the chapel's (with a `level`
     if it has storeys you can walk under, like the gym's; see Collision).
  5. If the student walks round it, give it a **camera zone** (see Camera), and
     check that the camera never stands inside or behind another building there.
  6. Add headless checks and captures, as below.
- Photos go in `assets/images/buildings/<BUILDING>/` (or the building folders
  already in `assets/`); the chapel's are in `assets/CHAPEL/`.

---

## Pixel pipeline

All in `aps.gd`, `_build_display()` and `_resize()`:

- The 3D world renders in a `SubViewport` ("PixelWorld") shown by a
  full-screen `TextureRect` with **`TEXTURE_FILTER_NEAREST`**.
- **Sprite density:** 46.4 texels per metre (85 px over 1.83 m). This is the
  anchor for the whole style.
- **Auto pixel scale:** `ideal = window_height / view_height_m / 46.4`,
  rounded and clamped to **1..8**, with **0.65 hysteresis** so it does not
  flicker while zooming. Close framings therefore render at the sprite's own
  density (chunky, even pixels); wide framings render at full window resolution
  (thin rails survive). **P** cycles Auto / Crisp (always 1) / Chunky (~360 lines).
- **4x MSAA** on the 3D viewport, **debanding** on.
- **Camera snapping:** the camera centre moves in whole render pixels
  (`roundf(center / pixel) * pixel`) so edges and shadows do not crawl.
- Every texture uses **`TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC`**
  (mipmaps stop distant shimmer; nearest keeps texels square).

---

## Materials and textures

Always get materials through `material(kind, tint)` in `world.gd`; it caches
them so equal materials batch together.

- `diffuse_mode = LAMBERT`, `specular_mode = DISABLED`, `roughness = 0.9`.
- **Triplanar world mapping** (`uv1_triplanar`, `uv1_world_triplanar`,
  sharpness 40) at a fixed size per material, so a 36 m wall and a 0.5 m pier
  have the same texel density. Never stretch UVs per box.
- `kind = "plain"`: flat colour, no texture (small props, frames, metal).
- `kind = "glass"`: the only shiny material (GGX specular, roughness 0.3,
  metallic 0.12), a vertical gradient with diagonal sheen, mapped once per face.
- `tint` multiplies the texture; use it for variants (cream vs white stucco,
  red patio brick) instead of new textures.

Textures are **procedural, 128 × 128 px**, generated in `_texture()` with a
fixed seed (`61015 + kind.hash()`), so every machine gets identical pixels.

| Kind | Metres per tile | Base colour | Pattern |
| --- | --- | --- | --- |
| stucco | 4.0 | `#d7d6cb` | 2/255 grain, faint vertical weathering streaks |
| stone | 1.1 | `#b6a385` | running-bond blocks, lit top edge |
| road | 5.0 | `#899093` | 2/255 grain, light and dark aggregate flecks |
| tile | 3.2 | `#d6d1c3` | diagonal maroon inlay lines, grey joints |
| brick | 2.0 | `#a7957b` | herringbone; the patio uses tint `#f0b49a` for red brick |
| wood | 1.5 | `#8b6b4e` | planks every 13 px |
| metal | 2.0 | `#8c9b9e` | grain only |
| grass | 3.0 | `#7c8a5f` | 9/255 grain, 70 soft lighter (`#93a868`) and darker (`#5c7243`) patches wrapped round the tile, 2200 vertical blade flecks in six greens, 40 clover dots; mown bands tint `#f3f5ec` |
| lawn | 4.0 | `#6f8a4b` | 4/255 grain, 50 very soft broad patches (`#86a25a` / `#67824a`), 3600 short 1-2 px blade flecks in four close greens: the mown chapel lawn inside the road loop (`_grasses` lays it over the campus grass) |
| dirt | 2.5 | `#9a8566` | pebbles in four browns and darker trodden patches (the picnic strip, the corner garden; building plots tinted `#e8e1cb`) |
| floor | 2.4 | `#d9bfa9` | peach 30 cm ceramic tiles, light grout, the odd paler tile (the APS hallway, stair treads tinted `#eee9e2`) |
| ledge | 1.2 | `#8a7d6a` | ledgestone: thin stacked slates in browns and greys with dark gaps (the hallway's front piers) |
| pavers | 2.4 | `#a69b8d` | stamped concrete: 16 px slabs of slightly different tone with dark joints (the side gate's walks, PGN's lane) |
| slates | 3.2 | `#8a8074` | the chapel's parking: stones of many sizes (20 to 80 cm) stamped in brown concrete round each other, ochre, brown and grey-green, dark joints, pale upper edges, blots of lichen and rust |
| stamped | 2.4 | `#85755a` | the ring round it: ochre-brown cobbles about 22 by 15 cm in broken courses, moss in some joints |
| gilded | 4.0 | `#c99d54` | the chapel's gold arch panels: ochre gold gone cloudy, brown where the damp got in, pale flakes |
| concrete | 4.0 | `#a3a49c` | faint stains, a saw-cut joint at each tile edge (the gym's apron, lane and walk) |
| slate | 2.4 | `#605e5c` | grey stone tiles in staggered 16 px courses (the gym's lower walls) |
| solar | 1.0 | `#26364f` | 16 px cells with lighter lines and a faint sheen (the gym's roof panels) |
| ribbed | 1.6 | `#a9aeae` | roof sheeting, a lit and a dark line every 8 px |
| octagon | 2.4 | `#946352` | octagon pavers 30 cm across, 16 px each like the grey ones, fired red and gone brown and grey in eight worn tones, a small square where four meet, moss in the joints of one in three (the boulevard's open walks, plazas and crossings) |
| paint | 2.4 | `#f4f4f2` | road paint, tinted (fresh yellow `#f2b632`, old `#dcb45e`): rubbed patches, and chips cut right through (alpha scissor), so the ground under it shows |
| travertine | 2.4 | `#cdb99c` | the Main Building's lobby: polished stones 60 by 30 cm, long side along z, each row broken over the last, creams and tans with a few browns, fine veins |
| cotto | 3.2 | `#c4674a` | the Main Building's courtyard and corridors: red tiles 40 cm square, a dark cloud on a paler ground, orange or rose, dark grout; the joints across the inside view are two texels wide, one is lost at its slant |
| marble | 1.6 | `#efede7` | painted marble, near white, to be tinted (yellow columns, grey columns, the portal's stones): soft slanting clouds |
| ashlar | 3.2 | `#4a4c52` | the gym's lower walls: charcoal stone in three sizes and broken courses, thin open joints, a few tiles gone to their grey bed |
| cladding | 4.0 | `#e6e8ea` | coated metal panels, near white, to be tinted; the joints between panels are geometry (`clad`, `box_canopy`) |
| epoxy | 4.0 | `#5b6469` | the gym's hall floor and stands: grey-green floor paint, scuffed pale where people walk |
| chipped | 2.8 | `#e4e6e3` | white floor paint scratched through to dark boards: the gym's practice floor and stage |
| turfstone | 2.4 | `#5f6150` | parking pavers with grass in them: dark weathered stones 11 cm square, grass and moss in the wide joints, thicker in places (the Main Building's bays) |
| setts | 2.4 | `#565b60` | rough blue-grey setts about 15 x 20 cm in broken courses, their upper edges light, earth in the joints (the bands round the bays) |
| whitesheet | 2.0 | `#d0cdc1` | white corrugated roof sheets gone cream: a rib every 12.5 cm, laps, dirt washed down the pans, lichen (the boulevard's covered walks) |
| slab | 2.4 | `#ddd2bf` | cream ceramic tiles 60 cm square, light grout, faint stains (the boulevard's covered walkways; tinted `#f6f4ec`, the Student Center's ceiling) |
| octagon_grey | 2.4 | `#55524e` | the Epiphany's dark grey octagon pavers 30 cm across, 16 px each (about the sprites' density), a thin dark joint, a small square where four meet, the top edge lit |
| washed | 2.8 | `#c3b8ac` | pebble wash: small pale and brown stones in pinkish grey concrete (curb walks, kerb lips, bench tops) |
| broomed | 2.8 | `#a39f95` | worn road concrete brushed across: fine lines, stones coming through, scuffs |
| sheet | 2.0 | `#8d6152` | old painted roof sheets: a raised rib every 25 cm down the slope, laps across, bleached and rusty patches (the Epiphany's covered walks) |
| bark | 1.4 | `#77685a` | broken upright ridges of grey-brown bark, dark cracks, a few pale scales (spreading trees) |
| herringbone | 1.6 | `#5f5c55` | dark grey concrete pavers 20 x 10 cm in a herringbone (16 x 8 px, turned alternately along the diagonals), five weathered tones, mossy joints (Sacred Heart's square) |
| circles | 2.6 | `#a4523b` | small terracotta tiles in chains of circles 1.1 m across, each lying over the last (a dark middle, a wide pale ring, a dark rim): two chains, then a band of small dark squares. Drawn half as big again as the real ones, since smaller rings run together into streaks at the game's low angle (the Student Center's floor) |

To add a kind: add it to `TILE_METRES`, `PALETTE` and a `match` branch in
`_texture()`. Keep grain low (2–9/255). Keep colours slightly desaturated and
warm; the grade adds the final warmth.

**Worn paving.** `worn(kind, tint)` is `material(kind, tint)` with
`shaders/ground_wear.gdshader` as its `next_pass`: broad darker and paler patches and small
stains, multiplied in hard steps (0.07 to 0.08 each) on faces looking up, world-mapped on a
2-texel grid so they never repeat with the paving. Use it for roads, walks and kerb tops.

**Weathering.** The wall kinds in `WEATHERED` (stucco, concrete, brick, stone, ledge)
get `shaders/weathering.gdshader` as a `next_pass`, multiplied over the wall: a grime
band at the foot of every vertical face (`grime 0.22`, mean height `grime_height 1.15`
m above world 0, wavering along the wall, in three hard steps) and faint paint patches
(`patches 0.06`). It needs nothing from a building: use those kinds for walls and the
weathering comes free. Under every `window()` and `framed_window()` sill, `streak()`
lays a multiplied rain-streak card (two procedural 24×32 patterns, nearest filtered, 0.8
m long); call `streak(top, width, normal)` yourself under other ledges, AC units or
slabs.

**Emissive** materials come from `glow(color, day, night)`, which registers the
day and night energy so `set_night()` switches them. Lit windows use one shared
warm glass (`#ffc281`, night energy 1.35) on about one window in four, chosen
by position so it never changes between runs.

Common colours: white stucco `#fffef5`, cream canteen `#fff8e8`, slab
`#f3f0e5`, kerb `#bfc4bc`, sidewalk `#cfcdc1`, window frame `#333e49`, frame
trim `#bbbcb3`, steel `#414b50`, awning blue `#526e8a`, awning trim `#8c4843`,
umbrellas `#b96058` / `#9c6250`, lamp metal `#66503b`, lamp glass `#f2cc92`,
patio chair steel `#2f3133` and slats `#e39a5a`, table top `#c98a5c`, street light
pole `#8a9093` and head `#4c5254`, picnic-shed green `#2f7a55` / `#245f43`,
pergola timber `#c9b39a`.

---

## Geometry

Helpers in `world.gd`:

| Helper | Use |
| --- | --- |
| `box(size, at, material, turn := 0.0, tilt := 0.0)` | Every wall, slab, pier, rail and prop. Boxes with equal size and material become **one MultiMesh** at `_flush()`, and small batches are then baked by `merge_static()` (below); keep using it, it is why thousands of boxes run fast. `turn` rotates about Y; `tilt` then leans the box about its own X (roof slopes, solar panels, open awning panes) |
| `room_glass(lit)` | Window glass; `true` is the shared warm glass that glows at night |
| `window(x, y, z, w, h)` | A full window: dark frame, glass (sometimes lit at night), mullions, sill |
| `streak(top, width, normal, length)` | A rain-streak card down a wall from under a sill or ledge; `window()` and `framed_window()` add one each |
| `framed_window(at, w, h, normal, lit, mullions)` | The same window on any face (`normal` ±X or ±Z), plus a head over it. Use it for every new building's windows, never a bare glass box: the frame, sill and head are what make a wall read in depth like the APS front |
| `panel(text, at, width, height, ink, board)` | A sign: a board and a shaded `Label3D`, readable at every zoom |
| `rod(from, to, radius, color)` | Poles, branches, trusses, rails at angles |
| `_ground(triangles, y, material)` | Flat curved ground (lawn inside a bend, patio, sidewalk rings). It does not cast shadows |
| `_ring(inner, outer)`, `_along_bend(radius, size, y, material, steps, piece)`, `bend_point()` | Surfaces, kerbs and road paint that follow the bend |
| `_tree(at, height, seed)` | A 2.5D tree: trunk, fork, limbs and a round crown of 15 leaf clusters (see below) |
| `_spreading_tree(at, height, seed, colors)`, `_bush(at, size, seed, colors)`, `_strap_bed(places, width, height, seed, colors)`, `_blades(...)`, `_litter(places, seed)` | The newer plants (see "Spreading trees and beds" below): open branching shade trees, wild bushes, beds of strap leaves, a single spiky plant, fallen leaves |
| `_cards(width, height, lift, cross, cap)` | Crossed alpha-cut quads with UVs: leaf clusters, grass tufts, vine roofs. Cached by shape |
| `_umbrella(x, z, color)`, `_chair(at, facing)`, `pot(x, z)`, `_lantern(x, z)`, `_street_light(x, z)` | Patio and street props: umbrella sets with four armchairs, the ornate double lantern, the tall LED street light |
| `_yard()`, `_shed(x, z)` | Past the canteen: vine pergola, green picnic sheds, dirt yard. More sheds stand on the lawn opposite the entrance (`LAWN_SHEDS`), west of x 0, out of the canteen camera's sightline |
| `_grasses()` | Every grass tuft, as one MultiMesh |
| `_left_garden()`, `_bamboo(at, radius, culms, seed)`, `_shrub(at, size, seed)` | The planted garden left of the wing ("APS LEFT SIDE"): dirt to the kerb, bamboo, shade trees, red-tipped shrubs, a green-netted enclosure (`#2d8a5c`) behind a yellow mesh fence (`#d8b23c`). Not walkable; the road in front is |
| `_omni(at, color, energy, reach, shadows)`, `_lamp(light, at)` | Night lights (hidden by day) |

**Static batching.** At the end of `build()`, `merge_static()` bakes every small
static mesh and box batch (under 20 boxes) into one mesh per material, shadow mode
and 24 m square, under the same parent: about 11,000 separate meshes become about
2,800, and the draw calls halve. It looks exactly the same (textures are world-mapped;
baked leaf cards keep their own sway direction in their vertex colour). Two rules
follow for new code:

- **Name a node** (`node.name = "..."`) if code finds it or changes it at run time
  (moves, hides, fades or swaps its material). Unnamed nodes may be baked away.
  Cut-away groups are fine: their children are baked within the group.
- **Build custom meshes with `w.commit(tool)`**, not `tool.commit()`, so the merge can
  bake them without reading each one back from the GPU (that took ~10 s at start-up).

Rules:

- Give things **thickness**: slabs 0.26–0.32, parapets 0.19–0.25, sills, lips
  and drip edges. Thin flat planes look like paper under the edge shader.
- Put the street side's details (frames, sills, rails) a few centimetres in
  front of the wall so the outline shader finds them.
- Ground layers must differ by at least 5 mm in height (and kerbs hide the
  seams) or they z-fight.
- Keep the camera's sightlines clear: anything between the camera and the
  subject (lawn trees, for example) renders in front of it. At the Canteen
  framing the camera sits ~30 m back over the lawn; keep tall props out of that strip.

**No flush faces.** Two faces at exactly the same depth flicker as the camera moves
(z-fighting). Stack layers a little apart (SJH's front: stone base 0.03 under the grass,
pavers 0.02 over it), build a flight of steps one block per tread rather than nested
boxes (their sides would coincide), and stand nosings just proud of the step's front.

---

## Trees and grass (2.5D foliage)

Foliage must look like a volume from **every** camera angle, because the camera
turns 90° at the canteen. Never use single flat cards or camera-facing billboards
for plants.

(`_tree`, `_shrub` and `_cards` below are the old look, kept for the areas not redone yet; new work uses
the plants in [The campus standard](#the-campus-standard).)

- **Trees** (`_tree`): a trunk to a fork at 42 % of the height, then a crown centred
  at 68 %. The crown is **15 leaf clusters** placed at random (seeded) in the outer
  shell of an ellipsoid with radii 0.26 / 0.2 / 0.26 × height. Each cluster is
  `_cards(size, size, -size / 2, 3, true)`: three vertical quads 60° apart plus a
  level one, `size = 0.3 × height`, turned at random. Five limbs run from the fork
  into the crown. Leaves cast **double-sided** shadows, so the shade is dappled.
- **Leaf lighting** (`leaves.gdshader`): each tree's material has `center` set to the
  crown's middle and `roundness 1.0`. The normal is worked out **per pixel** from
  the world position, so the crown lights like one ball: bright on the sun side,
  darker underneath, with no seams where cards cross. Cards that turn edge-on to
  the view fade out (`smoothstep(0.1, 0.3, |card · view|)`), so no straight lines
  of leaves cut through the crown.
- **Spreading trees and beds** (used at the Epiphany of Angels first; `_tree` still stands
  everywhere else). `_spreading_tree`: a stout `bark` trunk that forks at 27 to 33 % of the
  height into four bending limbs of three branches each and a leader, one mesh of tapered
  limbs (`_limb`); on every branch end a flat domed layer of 8 leaf clusters, so the limbs and
  the light show between the layers. A cluster (`_cluster_mesh`) is **four cards facing the
  corners of a tetrahedron**, a different drawn sprig on each, so some face the camera from
  anywhere; all of a tree's clusters are one `MultiMesh` (`_clusters`). Sprigs
  (`_sprig_material`) are drawn at the sprites' density (`SPRITE_TEXELS` 46.4 a metre): single
  pointed leaves with a midrib and a darker lower edge, dark ones behind, sunlit ones in front,
  in `SHADE_GREENS` (`#22361f` to `#8ea662`) or `SUNNY_GREENS` (`#2c4020` to `#aeb868`).
  `_bush` covers a rounded body with 0.62 m clusters of small leaves (`BUSH_GREENS`);
  `_strap_bed` is a bed of heliconias drawn as long arching leaves on three crossed cards
  (`STRAP_GREENS`), one `MultiMesh` for each of its three drawings; `_litter` scatters fallen
  leaves as small curled cards in yellows and browns, one `MultiMesh`, no shadows.
  **Shade:** clusters cast no shadows (hundreds of small cards in the 8192 map cost twice what
  drawing the tree does). Each layer adds two large shadow-only cards of many leaves
  (`_shade_layers`), so the shade stays dappled; a bush casts a plain round body, a strap bed nothing.
- **Grass** (`_grasses`): three tuft kinds (`Tuft`), each one `MultiMesh` of two
  crossed cards (`TUFT_CARDS`) with its own `_grass_material(kind)`, a 48 × 32 px
  pixel image:
  - "Grass", the lawn clump (0.7 × 0.36 m): about 80 short blades fanning out from a
    solid base, shortest at the edges. Every small spot (carpet, moss) is one.
  - "GrassWild" (0.56 × 0.62 m): tall thin blades, a fifth with pale seed heads
    (`#cbbf8c`), sway 0.05.
  - "GrassClover" (0.5 × 0.24 m): low three-leaf clusters on stems and a few tiny
    white (`#f2efdc`) and yellow (`#e9cf4b`) flowers.

  Blades run through `BLADE_COLORS` from `#4f673c` at the base (the lawn's own green, so
  a tuft grows out of the floor) to `#b2c37a` at the tip, two pixels wide at the foot
  and curving towards the tip (`_blade`). Larger spots are 60% clumps, 25% wild, 15%
  clover. Sway 0.03, `center` far below so they light like the lawn; tufts never cast
  shadows. Seeded placement: a thick band along the lawn's kerbs, scattered tufts across
  the lawn, a carpet of half-size clumps between them, rings round tree roots, half-size
  moss where the patio meets walls, the rail and the sidewalk, and grass round the dirt
  yard. The chapel's lawns inside the road loop have their own "lawn" floor, worn through to bare earth
  under the trees (`kit.bare_ground`, places in `ChapelGrounds.BARE`), with small clumps (no wild
  grass or clover) where `ChapelGrounds.grassy()` allows them, and fallen leaves (`_fallen_leaves`,
  drawn by `_litter`) round the trunks. Decals use
  nearest filtering (`rendering/textures/decals/filter=0` in `project.godot`): with
  mipmaps the low camera blurs small pixel details on the ground away. Keep the tufts
  under 10 000.
- **Bamboo**, new work: `kit.bamboo`, the culms with the trees' clusters of small leaves (`BAMBOO_GREENS`), shaded by a
  few large cards. **Before the standard** (`_bamboo`, still by APS and SJH): culms are thin rods leaning out from a tight base,
  with six small blade clusters each along their upper two thirds, arching out and
  drooping a little, in one `MultiMesh` per clump. Its leaf texture is
  `_leaf_material(seed, center, BAMBOO_COLORS, true)`: thin drooping blades in
  yellow-greens. Avoid big round puffs at the tips; they read as balls on sticks.
- **Shrubs** (`_shrub`): six clusters in a low dome, `SHRUB_COLORS` (greens with
  red-orange new growth, the "Philippine red tip" hedges).
- **Vines** (the pergola): leaf cards laid level over the rafters, with a fringe
  hanging off the edge, lit round a centre far below the roof.
- Planting rules: keep trees out of the camera's sightline to the subject (see
  Geometry), keep grass off roads and patio walking lines, and seed every random
  placement so all machines get the same plants.

---

## Lighting

`_set_hour()` in `aps.gd` has four presets (**T** cycles them). The sun aims at
(22, 7, 0) from the offset below, as seen from the APS front view.

**The sun turns with the view** (`_aim_sun()`): the offset is turned about the
vertical by the camera zone's turn, so whatever face a view looks at (SJH's
north front, MGN's east front, the gym's front, the chapel's glass, the middle
road's MGN side) is lit the way the APS front is: from the camera's side,
slanting in from the left or right with the time of day. Two exceptions: the
canteen view keeps the APS sun (it was tuned under it, and turned, the tall
block shades the wing), and inside the gym the sun stays where the gym's front
view puts it. Facing MGN the slant comes from the other side (its x is
mirrored), because from the usual side SJH's slab shades most of MGN's front.
Shadows therefore fall differently in each view; that is intended (2.5D, lit
for the camera), not a bug. A new building's view gets this for free through
its zone's turn.

| Preset | Hour | Sun offset (x, y, z) | Sun colour | Energy | Ambient | Sky top / horizon | Grade light / shade |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Dawn | 5:45 | (60, 16, 60) | `#ffb39a` | 0.5 | `#9aa4c8` × 0.42 | `#3f527f` / `#f1b5a3` + faint stars | `#ffe9e4` / `#d4daf2` |
| Morning | 8:00 | (55, 44, 60) | `#ffdcae` | 1.18 | `#b8bec6` × 0.42 | `#5597d2` / `#e8e6dc` | `#fff6e4` / `#eceef4` |
| Noon | 12:00 | (−55, 80, 34) | `#fff4de` | 1.42 | `#a9bdd8` × 0.32 | `#3f86d0` / `#cfe8f8` | `#fff6e4` / `#eceef4` |
| Afternoon (default) | 16:30 | (−55, 44, 60) | `#ffe0b0` | 1.3 | `#b4c6de` × 0.5 | `#3f8ad6` / `#d2e9f7` | `#fff7e6` / `#eceef4` |
| Golden hour | 17:45 | (−62, 17, 50) | `#ffa257` | 1.2 | `#d6b08c` × 0.36 | `#6a84b6` / `#ffbd76` | `#fff0d6` / `#e6d8d6` |
| Dusk | 18:30 | (−62, 9, 50) | `#ff8e6e` | 0.32 | `#7c86b6` × 0.42 | `#1f2d5c` / `#e2896a` + stars 0.45 | `#f4e4ea` / `#cfd6f4` |
| Night | 21:00 | (55, 58, 60) | `#a7bee5` | 0.2 | `#6f86c2` × 0.3 | `#101c39` / `#364566` + stars | `#e6eeff` / `#c9d6ff` |

All the values are in `PRESETS` in `aps.gd` (T steps through them). Lamps and lit
windows are on at dawn, dusk and night; the crickets at dusk and night. Light shafts:
0.085 morning and afternoon, 0.045 noon, **0.16 at golden hour** (`#ffb866`), with drifting
dust specks round the student in the low clear sun. Dawn has a low mist (`mist` 0.7).
Glow: intensity 0.25 by day (HDR threshold 1.6), 0.5 at golden hour (1.15), 0.55 at dawn,
0.8 at dusk, 0.9 at night (threshold 0.85). Fog colour follows the horizon colour. Noon is a clear, sunny Philippine
midday: fog density 0.1 (0.6 at other hours), saturation 1.18 and contrast 1.08
(1.05 and 1.04 otherwise), so it never reads flat or hazy.

The afternoon is the campus standard since the Epiphany (2026-12): a clear mid-afternoon like the walk's
photos, saturation 1.14, contrast 1.06. It is the same in every area; do not give an area its own light.

**Clouds** (`sky.gdshader`, every game view): hard-edged fair-weather clouds in four tones, drifting
slowly, their lit and shaded colours per hour (`cloud_light`, `cloud_shade` in `PRESETS`).

**The haze where nothing is built** (`_open_ends()` in `aps.gd`): a view that looks past the last thing built
must not show an empty field, and no scenery is added there (Sean). The area gives two lines on the
ground (`HAZE_...`: where the haze starts and where it is full), and the fog runs between them, the
camera's far plane stands just past the second, and the sky's gradient starts at that height on the
screen (`horizon_at`): bare ground turns into sky. Lines and cloud shadows fade over the same range
(`haze` in `edges.gdshader`). Not zoomed out past 60 to 100 m. Used by the Epiphany (north and west),
Rotonda 2 (north) and the side gate (over the fence). A new area at the campus's edge adds its row
to `_open_ends()`; when something is built behind an area, move its lines out. (Look at it in rain too.)

Cloud shadows (in `edges.gdshader`): `clouds` 0.5 at noon (a clear day), 0.85 morning and afternoon,
0 at night. Each pixel follows the ray towards the sun (`sun_dir`, set by `_aim_sun()`)
up to a cloud deck at 70 m, samples a 3-octave noise 48 m across (`_cloud_cover`, drawn once at the start) drifting with `wind`
(1.1, 0.45) m/s, and darkens in two hard steps (0.1 past 0.55 cover, 0.09 more past
0.62), so the shadows read as pixel shapes and slide across roofs and roads.

Night lights (in `world.lamps`, visible only at night):

- Street and patio lanterns: `SpotLight3D` pointing down, `#ffd194`, energy
  4.0, range 9, angle 62°, attenuation 0.8, **shadows on**.
- LED street lights: `SpotLight3D` from the lamp head, `#fff0d9`, energy 5.0,
  range 12, angle 68°, shadows on; the head glows `#fff3dc` (day 0.2, night 3.5).
- Stall lights: omni `#ffd79d`, 1.6, reach 7.5.
- Gym entrance lights: omni `#ffd79d`, 1.2, reach 6.0 (front doors, and MGN's porch); 1.0,
  reach 6.5 (two under the side canopy). Gym wall lamps are emissive only
  (`glow(#f6f1e1, 0, 1.6)`), no light.
- Path bollards (`kit.square_bollard`, the chapel's walks): emissive only, no light, so a row of them costs nothing.
- What shows by day only (the front's reflection in the chapel's glass) is in `world.by_day`; `set_night` hides it.
- Canopy strips: omni `#ffcf92`, 0.55, reach 4.6, plus emissive strips (also the
  Student Center's ceiling, one at every other light panel).
- Student Center daylight fill, on at every hour while the student is under its roof:
  omni `#fff1dc`, 0.95, reach 7, attenuation 1.2, and with it
  four lamps in Cafe Juan's room, omni `#ffb566`, 1.5, reach 3.9.
- Gym inside, on at every hour while the student is in: omni `#fff3e0`, attenuation 1.1, no shadows; 6.2, reach 18
  under the hall's roof, 3.4, reach 13 over the stage, 1.8, reach 6.5 in the rooms and corridors.
- Omni attenuation is 1.4 everywhere else.

New areas use these presets as they are. Add new light types to this table
before using them.

---

## Weather and atmosphere

`atmosphere.gd` (made in `aps.gd` after the NPCs). **Rule exception, added
2026-10-16 at Mclaren's request; Sean, please confirm.** Rain is the only time
anything is wet or has specular other than glass.

- **Weather** (`WEATHER` in `atmosphere.gd`): clear, overcast, rain, thunderstorm and windy
  come and go on their own (clear spells 80-160 s, others 50-100 s, by `WEATHER_ODDS`);
  **G** steps through them, `--weather=<name>` starts in one, `--rain` in rain. Each sets
  rain, **gloom** (overcast's flat light: the sun down to 20%, ambient up and grey, contrast
  down, so shadows soften away) and **wind** (the global shader value `wind`, 1 to 3.6,
  makes the foliage sway harder and lean; falling leaves come down thicker and blow
  sideways). A fog weather was tried and taken out (2026-10-21); only dawn keeps its low
  mist (height fog, `mist` in the preset). A **thunderstorm** is rain with wind and
  lightning every 5-14 s: a double flash that lifts the ambient light and whitens the sky,
  and the thunder (`audio.gd` `thunder`) 0.6-2.2 s later. The time badge names the weather
  when it is not clear.
- **Rain** fades in and out over about 6 s. Streaks are `QuadMesh` 0.03 x 0.55 at alpha
  0.24 (4000 at full rain), splashes 0.1 x 0.035 at alpha 0.28 (320). Both
  follow the student, and both vanish against a roofed space given to `Atmosphere.shelter()`
  (a particle collision box: the Student Center's arcade, `StudentCenter.roofed()`, and the
  boulevard's two covered walkways, `MiddleRoad.roofed()`, the chapel, `Chapel.roofed()`), so it stays dry under a roof also
  while the roof is faded. The box reaches about 1 m over the roof: drops fall 0.6 m into it
  before they go.
- **Wet ground** only while it rains, on the kinds in `WET_KINDS` (`road`, `stone`, `brick`, `pavers`,
  `concrete`, `slate`, `slates`, `stamped`; add a new outdoor paving there): albedo down to 70%, roughness 0.18, Schlick-GGX
  specular, `metallic_specular` 0.6. The sun dims, ambient and sky go grey, the clouds close over in greys near the sky's own, and where
  the ground ends in the haze the fog is exactly the sky's horizon colour and never denser than 1,
  fog comes closer. Everything returns to the preset when it dries.
- **Puddles:** 120 soft oval decals on open ground, shown once the rain is past
  a quarter, tinted from the horizon colour (`#4d5779`-ish at night).
- **Lamp reflections at night:** an orthographic camera gets no screen-space
  reflections, and a ground decal is squashed flat by the low camera, so each
  lamp gets an upright additive card (`#ffd08a`, `shaft.gdshader`) standing
  9 m towards the camera from the lamp's foot, as tall as that ground looks.
- **Light shafts** (`shaft.gdshader`, additive, unshaded, no depth write):
  one card under each tree crown along the sun, turned to face the camera.
  Morning and afternoon only; hidden at night, in rain and indoors.
- **No floating specks.** Dust motes by day and fireflies at night were tried
  and dropped: they read as white and green dots over everything.
- **Falling leaves** from every tree in `world.trees`, stopping in heavy rain.
- **No foreground layer.** Dark posts and branches sliding past in front
  were tried and dropped.
- Sound: rain is a looped filtered noise (low-pass 5200 Hz outside, 700 Hz
  indoors); it halves the murmur and stops the birds.

---

## Shadows

- One `DirectionalLight3D` "Sun", **orthogonal** shadow mode, **8192**
  directional shadow size, soft shadow filter quality 4 (project setting). A view that ends in the
  haze (`camera.far` under about 120 m) uses **4096** (`_shadow_map`): Godot spreads an orthographic
  view's shadows from its near plane to its far one, whatever the light's own distance says, so a
  short view's texels are still finer (1.5 cm against 2.5) and it costs 5 ms less. The boulevard's views and the Main Building's
  take it too: they end just past where the top of the frame meets the ground (about 150 m; nothing
  beyond can be seen), 3.7 cm a texel, and side by side the shadows look the same.
  The views round the chapel end there as well (up to 25 m further, to where the ground really stops) and take it only
  while they are wide enough for its texels (`far` under 4.3 times the width, 4.6 to leave it again).
- **Little leaves are the dearest thing in the sun's map.** On the chapel's lawns they made views up to 10 ms slower until the
  bamboo cast its shade from a few large cards, as the trees do. In the chapel's hall only what stands at its true height casts, not what is left of the vault.
- `shadow_bias 0.03`, `shadow_normal_bias 0.6`, **`shadow_blur 0.55`** (tight,
  crisp edges that do not grain or crawl while panning), `fade_start 1.0`.
- `directional_shadow_max_distance = camera distance + 45` counts only in the free cam (perspective).
- Positional shadow atlas 4096 (lantern spotlights).
- The student sprite and the foliage cast **double-sided** shadows of their real
  alpha-cut silhouette. A soft **decal** under the feet gives contact on steps.
- Ground meshes (`_ground`) do not cast shadows.
- **Do not enable contact-hardening shadows** (`light_angular_distance`). At
  close canteen framings they lost the Vulkan device on an RX 5600 XT, because
  their kernel grows with zoom.

---

## Environment

`_build_lighting()` in `aps.gd`:

- Tonemap **Filmic**, white 6.0. Adjustments: contrast 1.04, saturation 1.05.
- **SSAO:** radius 0.9, intensity 1.6, power 1.3, detail 0.6, light affect 0.15, worked out at
  half resolution and medium quality (project settings; both look the same as full and high: the
  first saves 2 to 3 ms a frame on a Vega 8, the second about half of one).
- **Glow:** normalized, **soft light** blend, strength 1.0, bloom 0.0.
- **Fog:** depth fog, density 0.6, curve 1.4, sky affect 0. Begin/end follow
  the camera (`distance + 14` / `distance + 170`) so wide views are not hazy.
- Ambient from colour (the presets), reflections from the sky, sky radiance 64.

---

## Shaders

| Shader | What it does | Parameters (defaults) | Rules |
| --- | --- | --- | --- |
| `edges.gdshader` | A full-screen quad on the camera (render priority 127) reads depth and normals. It draws a dark line where something sits in front of a farther surface and lightens convex creases by one pixel, and lays the drifting cloud shadows (see Lighting). It is **multiplied** over the image, so lighting, fog and glow stay intact | `line_dark 0.32`, `crease_light 0.16`, `depth_gap 0.45`, `strength` 1.0 when the pixel scale > 1, 0.7 at native resolution; `clouds`, `sun_dir`, `wind`, `haze` (off by default) | The sky gets no lines. Don't add per-object outlines; this handles everything (the one exception: the 3D cutscene characters' black line, `outline.gdshader`) |
| `weathering.gdshader` | A multiplied second pass (`next_pass`) on the `WEATHERED` wall materials: a stepped grime band at the foot of vertical faces and faint paint patches, in world space | `grime 0.22`, `grime_height 1.15`, `patches 0.06` | Don't paint dirt into the wall colours; this keeps every wall consistent |
| `leaves.gdshader` | Alpha-cut foliage cards (leaves, grass, vines) that sway (shadows follow), are lit as a round volume and glow when backlit; edge-on cards fade out, and in orthographic views those faded away entirely are folded to a point in `vertex()`, so they cost nothing | `sway 0.045` (grass 0.03), `phase` per tree, `center` (crown middle; far below for grass), `roundness` (1.0 trees, 0.9 grass), `lumps` 0 (1.0 for clusters in a `MultiMesh`, 0.8 strap beds: each cluster also lights as its own clump, +12 % on top, -24 % and -40 % underneath in steps; its plant's middle comes from the instance's custom data), `edge_fade` (0.3, 0.1) (clusters (0.62, 0.34), strap beds (0.5, 0.25)), scissor 0.4, backlight 0.45 × leaf colour | Leaf images are procedural (`_leaf_material(seed, center)`), five greens from `#3a5650` to `#a8ab70`. Round normals are per pixel |
| `sky.gdshader` | An orthographic camera sees one direction, so the sky grades over the screen instead. Lighting probes use a direction-based gradient. At night: stars in three tints and a range of brightnesses, the brightest (1 in ~1400) with a one-cell pixel cross, about half twinkling slowly (each at its own pace); a faint patchy Milky Way band with more stars in it; the moon (drawn ~4x real size) with a soft glow, dark patches and a darker limb, where the night light comes from; stars thin out near it and fade at the horizon. In the F2 free cam (`free_look`) it is laid out by direction on a cube of 512 cells a face, so it stays put as the camera turns; in the game views over the screen (2-px cells, the moon high on the right). Hashes avoid `sin()`, which streaks at large cell numbers on the GPU | `top_color`, `horizon_color`, `ground_color`, `horizon_at` (0.05), `cloud_cover` (1: hard-edged fair-weather clouds in four tones, in 2-px cells, drifting slowly, their shapes from two seamless noise textures, `_cloud_noise`), `cloud_light`, `cloud_shade`, `stars` (set by `_set_hour`), `overcast` (the rain, from atmosphere.gd: hides the night sky), `free_look` (F2), `moon_dir` (set with the sun in `_aim_sun`) | |
| `shaft.gdshader` | Light shafts under trees and the lamp reflections on wet ground: an additive card, brightest in the middle, fading at its edges and ends | `color`, `strength` (0.08) | Unshaded, no fog, never writes depth |
| `water.gdshader` | A pool's water (`Kit.water`): ripples moving in a few flat tones, churned white round each jet | `deep`, `light`, the jets' places | Flat tones in pixel cells, no reflections or gloss |
| `stream.gdshader` | Thin arcing streams of water (`Kit.streams`): white threads that break into beads as they fall | set by the kit | One draw for all of them; the angel fountain's ring |
| `spray.gdshader` | A fountain's foaming jets (`Kit.jets`): lumpy strands climbing and falling back, single specks round them | set by the kit | Never a smooth cone: from afar it must read as water, not ice |
| `flag.gdshader` | A flag on its pole (`Kit.flag`), waving with the global `wind`; or a banner hung from a bar (`Kit.banner`), which only sways | the picture, at the sprites' density; `hangs` 0 (banners 1) | |
| `bare_ground.gdshader` | One ground worn through another in soft ragged patches (`Kit.bare_ground`): the rim breaks up in four steps on the sprites' texel grid, tufts stand on inside it | `ground` and `metres` (the kind's texture and tile), `tint`, `strength`, `clouds` (128 px of random values) | One draw for all patches of a call. Its noise is looked up, not worked out: seven values a pixel cost 1 ms a frame |
| `stains.gdshader` | Rain's marks on pale walls (`Kit.stains`), multiplied over the wall in hard steps on the sprites' texel grid: black runs, damp, blotches | `grime`, `clouds`; a strip's strength, kind and reach are in its vertex colour | Strips lie right on their wall; the shader lifts them 3 cm towards the camera |
| `display.gdshader` | Final grade on the enlarged image: shade towards `shade_tint`, light towards `light_tint`, soft vignette | `warmth 0.06`, `vignette 0.22`, tints from `_set_hour` | Keep this the only colour grade |
| `manga.gdshader` | The opening's panels only (a canvas shader, not the world). A stand-in photo becomes pen and ink: Sobel edges as ink lines, deep shadow black, shadow diagonal hatching, mid-tones screentone dots, the rest paper | `ink` 1 (photos) or 0 (drawn panels: greyed onto the paper only), `paper #f4f1ea`, `pen #1c1b19`, `tone 4.0` px | Tone and hatching are in screen pixels, like real screentone. Keep it mostly paper: light lines, few blacks |
| `toon.gdshader` | The 3D cutscene characters (`actor.gd`): every part is exactly its base colour where the light reaches it and its shadow colour where it does not (turned away, or in the sun's cast shadow). The light's colour and strength still tint both, so a character sits in the hour; lamps fall off with distance. The face is a strip of expression textures; `face` picks one | `base_color`, `shade_color` (from `Actor.CAST`), `threshold 0.12` (skin and face -0.35: an anime face stays lit but for its edge; curls 0.3: each curl gets a dark crescent), `light_color` and `highlight` (an optional third tone where the light hits straight on; off at 2.0, curls 0.72), `textured`, `faces`, `face`, `face_count 8` | Two tones a part, never a gradient (the curls' highlight is the one third tone, as the sprite has). Colours come from the portraits' palette, the hair from the sprite |
| `outline.gdshader` | The 3D cutscene characters' black line: the model again, inside out (`cull_front`), pushed out along its normals by whole screen pixels and set back from the camera by `depth_gap`, so touching parts (lock on lock of hair) draw no line, only real steps in depth | `width_px 1.0`, `depth_gap 0.035` m (curls 0.006 m: a line round every curl, as the sprite has), `color #000000` (the hair: the sprite's dark brown `#46201f`) | The `next_pass` of every `toon` material. Only for the cutscene characters |

---

## The opening (cutscenes)

`opening.gd` plays before the game on a plain launch, the game paused behind it: a
black-and-white manga memory of the campus, page by page, in Tagalog. The look:

- Paper `#f4f1ea`, pen `#1c1b19`, 3 px panel borders, pages inside 5% / 7% margins.
  Blank "remembered" pages have no border and scattered pencil specks.
- Panels fade in one at a time (0.9 s) and drift across a 10% slack over 14 s.
- The lettering font is Comic Sans (`Opening.lettering()`, a system font with Comic Neue
  and Chalkboard SE as fallbacks). The NPCs' talk uses it too: the hint, the speech
  bubble, the name tag and the replies (`npcs.gd`).
- Narration: upper-case, the lettering font, 3.3% of the page height,
  paper outline 16, in a narrow column in a panel corner; types at 32 characters a
  second with a 260 Hz blip, then holds 1.4 s plus 0.04 s a character.
- Pictures are drawn panels (`opening/panels/<id>.png`), else inked campus photos, else a
  grey card naming the picture to make. What to draw: `opening/README.md`.

---

## Statues from Blender

Statues and cars ([below](#cars-from-blender)) are the only things modelled in Blender instead of built
from code (the campus's buildings, ground and plants stay in GDScript).

The boulevard's angel fountain group is a model built in Blender (`tools/blender/angel_fountain.py`
writes `models/angel_fountain.glb` and `assets/drafts/3d/angel_fountain.blend`), not boxes:
metaballs (one family per figure, threshold 0.12, so a part shows at about three quarters of
its radius; the script grows the written sizes by `GROW`), mesh wing blades with metaball
feathers, a little cloud-noise roughness, decimated to about 116,000 triangles (faces, locks of hair, feathers as overlapping scales, robe grooves, fingers, collars and seams from negative and small metaballs). `middle_road.gd`
loads it, turns it a quarter to face east and gives every mesh the stucco sandstone material,
so it lights and weathers like the rest.

The Epiphany's eight angels (`tools/blender/epiphany_angels.py` writes
`models/epiphany_angels.glb` and `assets/drafts/3d/epiphany_angels.blend`) follow the photos, one
pose each (the script lists them: N1..N4, S1..S4 from the gate inwards; S4 is made up until there is
a photo). Every part is a closed mesh (drapery lofted with sharp folds, limbs, curls, one leaf per
feather in four layers); a 12 mm voxel remesh melts them into one piece, decimated to 14,000
triangles each. The weathering is baked in their vertex colours: clean stone `#ccc6b6`, grime
`#545249` in the hollows and in streaks, lichen `#949182` on what faces the sky.

Run Godot's import (`--headless --import`) after changing a model.

### Small statues built in code

The chapel's (`areas/chapel_figures.gd`) are 0.4 to 2 m tall, 20 to 100 px in the closest view, so they are not from
Blender: each is a few pleated rings (`shell`), limbs and balls, and **its colours sit on its corners**. A robe carries
its embroidery (`VINE`, `SPRIG`) and a face its eyes at about one pixel each, with no texture. All the statues of one
part are one mesh and one draw. Two things to keep: such a mesh needs a name (`merge_static` bakes unnamed ones and
drops their colours), and what a mantle or a niche hides gets no triangles (that took 54,000 away).

## Cars from Blender

Every parked car is a model of a real car common in the Philippines, at the car's true size: Toyota Fortuner, Innova,
Vios, HiAce and Hilux, Honda City and Civic. Each has a script (`tools/blender/fortuner.py` writes
`models/car_fortuner.glb` and `assets/drafts/3d/car_fortuner.blend`), about 113,000 to 119,000 triangles. `preview_car.py` renders a car from all sides;
magenta there is a face turned inside out, which the game would not draw, and `--backs` lists such faces. `CAR_COUNT=1`
before the build prints which lines of a car's script cost the most triangles.

- **Measured, not guessed:** length, width, height and wheelbase from the maker's figures, outlines from photos taken
  square from the side, front and back. The photos stay out of the repository.
- **`tools/blender/car_kit.py` is shared by every car.** The body is a function that is negative inside; a net is laid
  over it, and glass, lamps, chrome and door gaps lie on that same surface as patches a few millimetres up. An opening's
  crisp edge is a `rim()`; the net itself is too coarse for it. The build stops when the net leaves the body by more than
  15 mm: raise its triangle limit then.
- **A new car starts from `tools/blender/car_body.py`:** the body from its outlines, glass, wheels, cabin, mirrors and
  gaps, for saloons, vans and pickups. The car's own script holds its measures, lamps, grille, bumpers and signs. (The
  Fortuner, the first, has all of it in its own script.)
- **Lamps sit in pockets:** the net is left open there, a dark floor lies a few centimetres in, reflectors, lenses and
  light strips stand on it, and a clear or red cover closes it. Lamps painted flat on the body look like stickers.
- **The glass is see-through, so the cabin is there:** a tub, dashboard, steering wheel (left-hand drive), ribbed seats in all
  rows, a light lining. Windscreens are the clearest (0.42 solid), rear windows the darkest (0.74).
- **Five surfaces, by name:** Paint (each car's own colour, under a clear lacquer), Glass, Chrome, Gloss and Trim. `cars.gd`
  gives them their materials. The lacquer is thin (clearcoat 0.06, specular 0.25, roughness 0.28): a strong one turns every
  side seen at a slant white with sky, whatever the car's colour. All carry colours at their corners: on Paint the dust low down and the shade round the
  wheels and in the gaps (`car.tint`, `groove()`), on Glass how solid it is. Paint, glass and lamps shine, unlike the campus's other surfaces; glass keeps its reflection low (0.24), or side
  windows turn white at the game's flat camera angle.
- **Door gaps are a `groove()`:** a dark line 9 mm wide with 12 mm of paint darkening into it on both sides. A plain thin
  line breaks up into dots at the game's pixel size, a plain wide one looks drawn on.
- **Number plates are invented** ("HAU 1933"), never one from a photo. Parked cars have their lamps off.
- **In the game:** `Cars.park()`, nose to -z. `Cars.MODELS` holds each model's half width and length, which parking and
  `blocked()` use. The `parked_cars_modelled` check covers it.
- **Most bays stay empty** (Sean): 12 cars scattered over the 42 before SJH and the chapel (`PARKED` in `areas/sjh.gd`: model,
  row, bay, colour, backed in or not, how crooked), 14 behind SJH (`REAR_CARS`). `parking_mostly_free` checks it.
- **A car is never sliced:** when a view's near cut would run through one, it fades out whole, its shadow too
  (`_car_sliced()`; the `road_between_parked_cars` check).
- **Speed:** all 26 together add up to 4 ms a frame, 34 ms in all on the slowest PC measured (1600x900). 35 is the limit: no car may be
  heavier than the Fortuner (118,486 triangles).

## Cutscene characters (3D)

The characters that matter in cutscenes (Lance first; Pat and Ysha next) are low-poly 3D
models drawn like the pixel portraits, so cutscenes need no AI-generated pictures:

- **Built in Blender by script:** `tools/blender/<id>.py` (`blender --background
  --factory-startup --python tools/blender/lance.py`) writes `models/<id>.glb` and
  `assets/drafts/3d/<id>.blend` to open and edit. `tools/blender/preview.py` renders quick
  front, three-quarter, side and back looks. Lance is about 3,200 triangles.
- **The design is the portrait sheet:** `assets/drafts/characters/portraits/src/<id>-sheet.png`;
  Lance's hair is the game's student sprite (`sprites/boy`). Lance: a mop of round curls
  (loose, lumpy low-poly balls about 5 cm across, piled high on top and standing out so the
  outline is bumpy, a curly fringe down to the brows sweeping lower to his left, the ears
  showing, and from just behind the ears down to the jaw at the back), a round, full face with a soft
  U chin (no pointed anime jaw), a slim, young build (shoulders only a little wider than
  the head, a narrow chest, thin arms close to the sides, slim legs, big round shoes), the
  white shirt with a pointed collar and fitted short sleeves, the dark tie, the dark red backpack with straps over
  both shoulders, black trousers and shoes.
- **Parts are material names:** `skin`, `face`, `hair`, `shirt`, `tie`, `bag`, `pants`,
  `shoes`. `actor.gd` gives each one its two tones from `Actor.CAST` (`base`, `shade`, and optional `wrap`, `light`, `line`, `gap`) (the portraits'
  palette, the hair the sprite's own: hair `#7f4733`/`#572b23`, highlight `#ac5b3d`, lines `#46201f`, skin `#ecbba1`/`#cf9580`, shirt `#efe3d6`/`#cdb2a5`,
  bag `#7d2c33`/`#511f26`, tie `#3d3436`/`#2a2326`, trousers `#2e2a31`/`#1c191e`), the
  `toon` shading and the one-pixel black `outline`.
- **Faces are pixel textures:** the face is a front patch of the head mapped flat to a
  32 x 36 texture (7.4 mm a pixel), one per expression in a strip, `models/<id>_faces.png`,
  drawn by `assets/drafts/characters/portraits/<id>-face.mjs`: neutral, smile, laugh,
  sad, surprised, worried, annoyed, away (the portrait sheet's order).
  `set_expression("laugh")` swaps them. The eyes are small dark ovals, 5 px wide and 7 high,
  with a full black outline and the lower part lighter, under a thick black lid (wider than
  the eye) that flicks up at the outer corner. They sit about a third of the face width
  apart, with thin brows showing under the bangs and a one-pixel nose.
- **Close-ups at the portraits' density:** 136 px a metre (`Actor.CLOSE_DENSITY`; a
  0.6 m bust is 82 px, like the portraits). In the world at the game's zoom they render
  at the world's own density like everything else.
- **Check them:** `--actor-capture=<dir>` renders the cast alone into `<dir>` (each
  expression in a close-up, a turned close-up, and the body from the front, turned and
  from the side). `tools\view-actor.cmd` (`--actor-view=<id>`, `actor_viewer.gd`) shows
  one model alone to look round: drag or A/D to turn, the wheel or W/S from the whole
  body to a close-up, 1-8 for the faces, L to swing the light. The models are not in the
  game world. The `actor_lance` check loads him with every part in its palette and swaps
  a face.
- **A full, smooth version (not pixel art):** `tools/blender/lance_hd.py` opens the
  low-poly model and makes `assets/drafts/3d/lance-hd.blend`: every part smoothed
  (subdivision; the collar, tie, bag and straps keep creased edges), the curls melted into
  one sculpted mass, the face drawn smooth at 512 x 576 (`lance_face_hd.png`), the same
  two-tone cel shading by the light's direction with the curls' highlight, and an ink
  outline (an inverted hull; dark brown on the hair). It renders front, three-quarter,
  side, back and two close-ups into `builds/lance-3d/`. It is for looking at and for
  illustrations; the game uses the low-poly model.
- Not yet: a rig and animation (the plan: a skeleton, played stepped at about 12 fps so
  it moves like hand-drawn frames), and Pat and Ysha.

---

## Full pixel art (cutscene portraits)

The pictures of the cast for full-art cutscenes and flashbacks, at a much larger size than
the world's sprites:

- **The canvas is 256 x 384** (2:3, upright), a half-body portrait from the head to the
  waist. Every full pixel art picture is this size so the cast matches side by side.
- **Made from a 1024 x 1536 picture** (the same 2:3, four times the size), converted to
  true pixel art, not redrawn: `node tools/pixellab-convert.mjs <in>.png <out>.png
  --size=256x384 --strength=150` (PixelLab's image-to-pixelart in faithful mode, starting
  from the picture). Redrawing with PixelLab drifts from the picture; don't.
- **The references** are in `assets/drafts/characters/cutscene-art/` (Lance, Lance ten
  years later, Pat, Ysha), each beside its `-source.png`. The eyes are a dark lid line over
  a rounded iris with skin either side, no whites (fixed by hand on older Lance).

---

## Characters

- Sprites are sheets in `sprites/<boy|girl>/<idle|walk>.png` (one row, frames
  side by side). The boy is 85 px tall, the girl 82 px. Frames: boy idle 24,
  walk 12; girl idle 12, walk 6.
- **The boy is a rig, not PixelLab frames.** `assets/drafts/characters/boy/three-quarter/rig/`
  cuts his reference into head, crown of hair, torso, backpack and arms, turns the
  arms with RotSprite (Scale2x three times, then rotate) so they keep their width,
  and draws the legs and shoes at fixed widths. Rebuild with its `build.ps1`; it
  also fills any missing pixels. His feet land at 0.25 and 0.75 of the cycle
  (`CONTACT` in `student.gd`), which is when footsteps play.
- **NPCs** (`npc.gd`, cast in `npcs.gd`) are in the **style reference's look**, the same
  as the boy: characters from `assets/drafts/characters/style-reference.png`, or edits of
  them made at 512 px with PixelLab `edit-images-v2` and shrunk the boy's way (sample the
  centre of each 655/85 block). Never generate small: PixelLab's native pixel art is crisp
  and black-outlined and does not match. Edges are a darker tone of their own colour, no
  black outline and no orange sunset rim (lighting comes from Godot). Girls wear the grey
  HAU plaid (`assets/drafts/characters/npcs/Plaid.cs`). Sheets per NPC, all in one box
  with the feet on the bottom row: `walk` 12 and `wave` 4 are **PixelLab redraws**
  (`animate-with-skeleton-v3`) of the reference drawing, posed by skeletons taken from the
  rig's walk angles (`assets/drafts/characters/npcs/pixellab/animate-all.mjs`, frames kept
  in `pixellab/frames/<id>/`); `idle` 24 and `talk` 4 are the reference drawing itself
  from the rig (`npcs/rig/`, setups in `NpcCast.cs`): breathing, blinking, a breeze in
  the hair, the mouth moving. **Do not turn or stretch drawn limbs** for new poses: the
  rig's rotated arms and code-drawn legs blurred hands and left cut edges; redraw the pose
  instead. `rig/NpcSheets.cs` cleans PixelLab frames the same way every time (solid
  alpha, colours snapped to the drawing's own palette, specks and notches fixed, feet on
  the ground). Rebuild with `rig/build.ps1 <id>` and check with `rig/check.ps1`.
  **Migo is kept in pxl** (`assets/drafts/characters/npcs/pxl/migo/`, the pxl pixel-art
  tool from github.com/crsolver/claude-pxl): his four sheets on one 20-colour palette,
  the smudge under his chin cleaned and his chin the same in every frame, and his hair
  moving in the walk (the crown lands a frame after the body, the tips trail on each
  push-off). `rig/build.ps1` skips him; build him with that folder's `build.ps1`.
  **The player boy is made the same way** (`assets/drafts/characters/boy/pxl/`): his idle
  is his reference drawing from his rig, his walk a PixelLab skeleton redraw, both on one
  20-colour palette in pxl, his chin the same in every frame, his hair moving in the walk,
  stray specks on the legs removed. His rig (`boy/three-quarter/rig/`) now only makes the
  idle frames. Students stroll within `roam` metres of home
  along clear straight lines (no kerbs or steps); posts (`roam` 0) stay put.
- **NPCs react.** Within 3 m of the student they stop, turn to them and wave once
  (again only after the student has gone 6 m away), and **some say hello** (`CHATTY`: how
  likely each is to, Ate Lorna 0.8 down to Paolo 0.25; the prototypes only wave) in a small paper
  bubble over their head that types out in their voice and fades after 2.8 s
  (`HELLO_TIME`); it never stops the student. The line (`npcs.gd` `HELLOS`) is their
  own, "first" until the student has talked to them and "met" after; in rain past 0.35
  mostly a rain line (`RAIN_HELLOS`), and about a third of the time one for the hour
  (`TIME_HELLOS`: morning, noon, afternoon, night, some in Kapampangan). Standing about
  (not walking), they **look the student's way** from 6 m (`LOOK`). In rain past 0.35 they open an
  umbrella (an eight-sided matte canopy in their own colour, a steel rim and shaft,
  springing open over a quarter second) unless they stand under a roof (floor 0.45 m
  or higher, as in the canteen hall).
- **Ambient life** (`critters.gd`): cats and maya birds, **PixelLab frames cleaned in pxl**,
  the way Migo is: `assets/drafts/characters/critters/pxl/` keeps the PixelLab frames
  (`source/`) and requests (`pixellab/`: generate-image-v2 from Mikko's side-view cat and
  sparrow reference, with a Bea frame or the chosen cat as the style image; animate-with-
  text-v3 for the walk, the peck and the flight, and from the sitting cat the tail flick,
  grooming, yawn and petted lean, from the sleeper the breathing, and from a generated stretch
  pose the rise; `pixellab/run.mjs` sends a request, padding the first frame so the pose has
  room). The blink is drawn in `convert.mjs` (the eye's two pixels shut to a lid line), as
  PixelLab kept recolouring the eyes. `convert.mjs` makes alpha solid, lifts
  near-black edge pixels to a darker tone of the colour beside them (no black outlines),
  drops lone pixels, trims each pose's frames to one box (feet on the bottom row; the poses
  that follow each other in place, sit with its fidgets and petting, and sleep with breathing,
  share one) and puts each animal on one palette (16 colours for the cats, 12 for the maya;
  fewer flattened the tabby stripes), writing
  `cats.px.js` and `maya.px.js`; the other cat coats are **palette swaps** of the orange
  tabby (fur and pale ramps per coat). `build.ps1` builds them with pxl into
  `sprites/critters/` (one strip per pose: cat walk 8 x 44x32; sit, tail 7, blink 4, groom 9,
  yawn 7 and petted 5, all 26x34; sleep and breathe 6, 32x17; stretch 12 x 51x31; gallop 5 x
  46x30; maya ground 2 (standing, pecking) and hop 3 (crouch, tucked, landing), 24x24, fly 4 x
  24x28), at the characters' density, side-on facing right and
  flipped, lit and shadowed like the cast. Twelve cats: five at their own spots (`CATS`, coats in `COATS`: Mingming orange tabby at APS,
  Kiko tuxedo past the canteen's tip, Tisay grey tabby on the chapel plaza, Itim black at SJH,
  Puti white at the Student Center) and seven more (`MORE_CATS`, the coats in turn) scattered over
  the open ground (`_open_ground`: a 4 m grid, walkable, at ground level, off the roads; 22 m
  apart): sit, every 2.5-6 s flicking the tail or blinking (35% each), grooming or yawning
  (15% each) once through (`FIDGETS`), stroll within
  5 m of home, curl up asleep breathing (more at noon, at night and in the rain) and wake with
  a stretch before strolling off, walk over to a
  student standing still within 4.5 m, gallop off from a running one (a 0.2 m stride per frame), and lean into a pet, eyes closed
  (E within 1.3 m, "Hawakan si ..." when no one is there to talk to; a purr). **Nonox** (2026-11-25), a blue-grey Persian
  kitten from a real cat, is the one cat drawn outside pxl: the handoff's 32 px sheet
  (`assets/drafts/characters/critters/nonox/`, split by its `split.mjs` into `nonox_walk` 4 x
  32x31 and one 32x31 frame each of front, loaf, sit, petted and blep, the empty row under the
  feet dropped; its side, back, three-quarter and sleep poses are not used yet). **He is drawn
  at 0.92 of the density** (`NONOX.scale`), one of the two exceptions to
  it (Lenox's 1.05 is the other), so he stands ~0.68 of Mingming's height (the team's choice). He lives on the APS canteen's patio
  (`NONOX.home`, world), and no other cat's home is within 22 m of it but the patio loungers' (Lenox); he loafs (70%) or sits,
  wanders 1.5-5 m from home on the patio's brick every 6-12 s; every 45-90 s he walks to a
  student within 12 m to stop 1 m off, faces them and says mao (maoo, mao or maoooo), and after
  8 s ignored leaves (30% with the stink-eye for 1.5 s); a student who walks off before he gets
  there puts him off for another 45-90 s. His mao is a kitten's `mew` and his prr a rolled
  `trill` (`audio.gd`), each longer for every o or r. He walks at 1.44 m/s (0.6 of the student), 0.18 m a
  frame, and keeps his facing when walking mostly into the screen. Petted: 4 s (5% with the blep
  face), a line (mao, maoo, maooo, prr, prrrr) with its sound and a purr, another 2 s in, then
  5-8 s loafing with a last purr; E again within the 4 s does nothing.
  **Lenox** (2026-12-21), a grey Persian, lives on the patio beside him (`LENOX.home`, ~2 m off):
  Sasha's 48 px sheet recoloured (`assets/drafts/characters/critters/lenox/`, split by its
  `split.mjs` into `lenox_poses` 17 x 48x47 and `lenox_walk` 4 x 48x47, the empty row under the
  feet dropped). **He is drawn at 1.05 of the density** (`LENOX.draw_scale`, Sasha's density x
  1.05), sitting 30 px, ~1.02 of Mingming's height, at **shade 1.0**: his darkness is in the
  sheet, so Nonox's 0.78 is not applied. A calm lounger, the loungers' shared state machine
  (`_update_lounger`, `LOUNGER_ANIMS`) driven by his config dict: idle facing the camera or
  side-on (5 fps tail flick or blink), a look-around every 8-15 s, a wander 2-3 m from home
  every 12-25 s and back after 3-6 s, a nap (yawn, sleep breathing 1.00-1.03 in Y with the feet
  kept down, stretch) after 60-120 s with no one within 3 m (50%), and every 3-5 min (25%) a
  visit by fixed straight legs (`LENOX.hangouts`) for 20-40 s. Within 3 m he turns, meows
  (0.8 s, a bubble, `meow`) and watches facing the camera; 20 s cooldown. Petted (E, 3 s
  cooldown): 2 s happy with a line and a purr, 3 s side-on; asleep, E wakes him with a stretch
  first; the 5th pet in a row (each within 10 s) yawns "...". He walks at 1.2 m/s (half the
  student's), 0.15 m a frame, and keeps 1.5 m from Nonox and the other loungers. Flocks
  (`FLOCKS`: eight spots, 5-8 birds; `MORE_FLOCKS` 14 more of 3-6 scattered the same way, 14 m apart) hop (its own frames, with a 0.06 m arc) and peck on open ground from 6:00 to 18:00 when
  it is not raining, and the whole flock flutters up and away when the student comes
  within 2.4 m (4.5 m running): up, across the screen away from the student and towards the
  camera (the open side of every view), each bird hidden only once it is off the screen
  (`is_position_in_frustum`); 10-20 s later, once the student is 7 m off, the birds glide back
  in from off the screen (`_land`, 2.4 s) to their spots.
  **Birds fly over** by day: every 3-8 s (at most four groups) 2-5 maya in a loose V cross the
  view straight along the screen, 2.5-7 m in front of the student (towards the camera, so
  never through the building the view looks at) and 3-8 m up, 6-9 m/s, bobbing, from off
  the screen to off the screen, their shadows on the ground (`flyers`).
  Sounds (`audio.gd`): `meow`, `purr`, `flutter`; Nonox's `mew` and `trill`.
- **Talks are scripts** in `npcs.gd` `CAST`: lines, and questions with two or three
  replies the student picks (W/S or arrows and E, 1-3, or the mouse) on a dark card at
  the bottom of the screen, the picked one in maroon. A reply can be remembered, and
  the next talk is the first that fits what is remembered, so NPCs answer what you
  said before and pass things on (Rica's message reaches Paolo, Bea tells Ate Lorna
  about the turon). Memory lasts the session. Lines stay Taglish with a little Kapampangan.
- `Sprite3D`: `pixel_size = 1.83 / texture height` (1.83 m tall) for everyone, the player too
  (making him bigger made his pixels coarser than everyone else's). **Shaded**,
  `ALPHA_CUT_DISCARD` with scissor 0.35, `TEXTURE_FILTER_NEAREST_WITH_MIPMAPS`,
  double-sided, casts a double-sided shadow. Mipmaps are generated at load.
- **Face the camera's direction, not its position** (`face()`), or the sprite
  and its shadow twist while walking.
- Walk speed 2.4 m/s, run 4.2. **Stride 1.15 m** per walk cycle; the frame comes
  from distance travelled, so feet do not slide.
- Facing flips with the **screen-space** A/D input, not the world X direction,
  so it stays right around the corner.
- New characters or NPCs: same density (~46 px per metre of height), same
  import settings, same `face()` rule.

---

## Camera

- Orthographic. A framing is a **width in metres** of a 16:9 frame. (The F2 dev
  free cam is the one exception: perspective, FOV 65, far 900, crisp pixels in
  Auto, fog from 80 to 520 m and shadows to 160 m while flying. It is for looking
  round, not a game view.)
  `MIN_WIDTH 5` (the student nearly fills the screen) to `MAX_WIDTH 140`.

| Key | Framing | Width (m) |
| --- | --- | --- |
| 1 | APS + canteen (the whole 109 m APS and the L) | 112 |
| 2 | Whole building | 56 |
| 3 | Corridor | 36 |
| 4 | Canteen (moves the student to the patio) | 28 |
| 5 | Close-up | 10 |
| 6 | Chapel (moves the student to its parking) | 32 |
| 7 | IH Gym (moves the student to the apron in front) | 84 |
| 8 | Gym side (moves the student to the lane by the side entrance) | 44 |
| 9 | SJH (moves the student to the south road by the parking) | 64 |
| 0 | Gym inside (moves the student to centre court, facing the stage) | 30 |

- Three blends drive the camera from the width: `close` (22 → 8 m drops the
  target to the student's chest height), `wide` (22 → 56 m) and `campus`
  (56 → 98 m) raise and pull it back.
- **Zones:** the camera has one view per place, blended by the student's
  position (each eases at rate 3):
  - **APS** (default): looks north at the APS front, sliding in X. Its focus
    stays on the front (z 0) until the student walks away from it (the
    strip by the Covered Court), then follows 5.3 m ahead.
  - **Canteen** (`leg_for`): turned −90°, looking east at the canteen front
    (x = 33), sliding in Z. It hands back to APS past the canteen's tip (z > 30)
    and on the strip east of the wing (x > 43).
  - **Chapel, three sides** (`ChapelGrounds.sides`, which hands over round the front corners):
    its **front** (`chapel_for`): turned −90°, looking east at the glass front (x = −26), sliding in Z,
    from the parking, the ring, the front terrace and the west road, all beyond that road cut away
    (`FRONT_CUT`); its **south side** (`chapel_south_for`, `south_walk`): facing north from that terrace,
    lawn and walk, SJH and the south road cut away; its **north side** (`chapel_north_for`): turned right
    round to face south from that lawn and the walk along the APS road, all past the lawn's kerb cut away
    (`north_cut`). On both lawns it looks down at least `LAWN_PITCH` (15°).
    **From the APS road**, facing APS, the chapel stands behind the camera and would hide the road: framed
    closer than `APS_CUT_WIDTH` (68 m) the lawn and the chapel are cut away from `APS_CUT` on (at once, under
    a melt), wider than that it looks down at `ROOF_PITCH` (23.6°), so the road shows over the roof.
    **What stands on the lawns** steps aside one by one: a tree, bamboo or shed (`ChapelGrounds.props()`) fades
    when it covers the student or a view's near plane would slice it (`_covers`, `_sliced` in `aps.gd`). PGN fades
    (`Pgn.GROUP`) when it stands in the north lawn's frame.
  - **Chapel inside** (`nave`): see [Interiors](#interiors-and-the-cutaway).
  - **Gym** (`gym_for`): turned −90°, looking east at the gym's front (x = 58),
    sliding in Z, on the east road past z 38 and the apron. Close up it frames
    the student's own depth so they stay in shot on the road.
  - **Gym gable** (`gable_for`): a further −90° (−180° in all), looking south
    at the north gable (z 66.8) from the lane, sliding in X.
  - **Gym inside** (`arena_for`, `face_for`): a low **2.5D** view, pitched
    **12°** from 60 m (`ARENA_PITCH`, `ARENA_DISTANCE`), centred on the student,
    in three zones (Sean's L / F / R sketch). In the **west half** of the hall
    (R) it faces west, at the west stand across the court; in the **east half**
    (L) east, at the east stand; on the **stage** and behind it (F, from x 128.5
    in the gym's frame) south, at the stage. `face` is the quarter turns past
    the gym's front view (0 east, 1 south, 2 west), eased at rate 3, so crossing
    the middle line glides round through the stage's view. `arena` is 1 inside
    the walls and rises across the last 0.8 m in front of a front doorway or the
    side entrance (where it takes over from the gable), so walking in **glides**
    the camera round. Walking in from a framing wider than 38 m glides the zoom
    to 33 (`ARENA_WIDTH`, key 0) and back on the way out; inside the zoom goes
    out to 40 m at most (`ARENA_CAP`). On the hall's floor the frame is raised so
    that its lower edge lies on the floor 12 to 19 m before the student
    (`arena_floor()`): the roof structure shows above the stand, not the ground
    under the floor.
  - **Only the gym is drawn inside** (`_update_indoors`): the camera's mask goes to the
    gym's own layers (`INSIDE_MASK`), the sky to a dark that comes out of the grading as
    the cutaways' dark (`DARK_SKY`), cloud shadows off. The change is melted over from the
    last picture in 0.45 s (`MELT`, `last_view` in `display.gdshader`).
  - **Held keys keep their direction** through the doors and across the hall's middle line,
    where the camera swings half way round (`_control_turns`, as on the boulevard).
  - **Gym side view** (`perch_for`, `GymInterior.perched`): up on the stage
    (from 1.65 m), the stands or the balcony (from 4.5 m) it closes in: pitched
    **10°** (`PERCH_PITCH`), the zoom gliding to 16 m (`PERCH_WIDTH`) and back
    down after, facing the way its zone does (on a stand, that stand, as in the
    "middle view" photo).
  **Every framing follows the student across the screen,** the wide ones too: after
  the zones are blended, the focus slides sideways (along the screen's horizontal, in
  whole render pixels) onto the student and keeps the depth its view frames. Where a
  zone below says a wide framing "frames" or "centres on" a building, that is now its
  depth and height; to see the whole building, stand at its middle. The checks
  `wide_shows_l`, `whole_building_visible` and `mgn_view_faces_front` stand there.
  **And top to bottom:** the camera then moves straight up or down the screen (whole
  render pixels) onto the student's middle (0.9 m up), except in a cutaway. It stops where
  the frame's lower edge would start under the ground (lower than 0.5 m): at these
  shallow angles that shows as an empty band, and stepping the camera back instead puts
  whatever stands behind it into the view. So close up the student is dead centre, and
  zoomed out (from about 15 m) a little below it. Centring fully when zoomed out would
  need the camera to look down more steeply (over 25° at 112 m); the angles are the
  style's, so that was not done. Where an outdoor cut is in force its raise (below) wins.
  **No empty band under a cut:** the outdoor cuts (SJH, MGN, the boulevard, the chapel's
  lawns) take the near ground away with everything else, so zoomed out the frame
  would show the empty background below the cut's edge. When one is in force the camera
  moves straight up the screen (whole render pixels; the cut stays put) until the edge,
  on the ground at y −0.2, sits on the frame's bottom. The student stands past the cut,
  so they stay in frame, lower down. The interiors' cutaways keep their dark bands.
  A new building gets its own zone the same way: a `*_for(x, z)` weight, a
  facing, and the plane it frames. Make sure the camera's standing spot (focus
  minus 23 m close up, up to 90 m wide) is not inside another building.
- The east road is walkable down past the gym, with the gym's apron and the
  lane to its side entrance. The south road is drawn but not walkable yet: its
  view needs SJH, which is still a plot.
- **SJH zone** (`Sjh.view_for`): on the south road, the parking and the walkway the
  camera turns right round (−180°) to face SJH's front, which faces north; it takes
  over from the chapel and gym zones (their weights are multiplied by
  `1 − view_for`). Because the camera then stands north of the chapel, the near plane
  also cuts everything north of the parking (z < 97), so the chapel and its trees
  never stand in front of SJH. South of the road it also covers SJH's west end (the
  yard, the side entrance's steps, the lane to MGN: z > 119.5, x −66..−50), so the MGN
  view yields there and the camera keeps facing SJH. Inside, the walkway's cutaway
  (`Sjh.walkway_for`) covers the elevator lobby and the passage through the west
  terracotta block too. `--view=sjh-walkway`, `sjh-lobby`, `sjh-west` and `sjh-steps`
  start there; F1 has the walkway, the lobby and the west entrance.
- **SJH back lane** (`Sjh.rear_for`): behind SJH (local z under its back, x within the
  building ± 2..6 m) the camera keeps the plain north view, like the APS front, and the
  SJH, gym, chapel and MGN zones yield to it (`1 − rear_for`). The near plane cuts
  everything past the lane's far kerb (the perimeter wall, the poles), but never nearer
  than 0.5 m in front of the back's nearest top corner: turned and pitched, the slab's
  top corners stand nearer than the kerb, and a deeper cut slices the facade.
- **MGN zone** (`Mgn.view_for`): on the west road from z 66..74 down to the corner, the
  camera turns right round (−270°, three quarter turns, through south) to look west at
  MGN's corridor front, which faces east; the chapel zone yields to it
  (`1 − Mgn.reach`), and at the corner it hands a quarter turn on to the SJH zone. The
  camera then stands over the chapel lawn, so the near plane cuts everything east of
  `Mgn.CUT_X` (x −51.8, just past the road and east of SJH's terracotta end block).
  `--view=mgn` starts on the road at the entrance. Wide, the cut takes the near lawn
  away too, so the frame is raised until the cut's edge sits on its bottom (see the end
  of this list).
- **Boulevard zone** (`MiddleRoad.view_for`, `MiddleRoad.south_for`): once off the
  west road's sidewalk onto the boulevard (x < −62.5, between the two buildings' faces)
  the camera faces **the side of the boulevard the student is on**: south of the centre
  line it turns −180° to look south at the Main Building's side (`middle`, two quarter
  turns); north of it, it looks north at PGN's side (`middle_north`, no turn, like the
  APS view). Crossing the road (z 62.6..66.6) it glides round through east, looking
  down the boulevard at the chapel. It slides in X with the student; wide, it frames
  that side's walks. The chapel and MGN zones yield to it (`chapel_for` and `mgn_for`
  multiply by `1 − view_for`). On the boulevard it looks down at least `MIDDLE_PITCH`
  (16°), so the hedge along the lane does not hide the walk behind it. The side nearer
  the camera, above the ground (its walkway's roof and pillars, trees, lampposts,
  poles and planter palms: `MiddleRoad.NORTH_GROUP` / `SOUTH_GROUP`), fades out and
  keeps its shadows. Facing south the near plane also cuts everything north of
  z 50.4 (`MIDDLE_CUT_Z`: PGN, the APS wing, the corner garden); facing north, everything
  south of the Main Building's face (MGN, the Student Center). Both cuts go through the
  ground line and are moved in by what the view's turn swings the plane out at the frame's
  side (at most `MIDDLE_SWING` 6 m), so neither building is ever sliced into a corner of
  the view; the frame is raised over the cut's edge as in the MGN view, `MIDDLE_CLEAR`
  (1 m) higher, clear of the hedges and benches the edge runs through.
  **The controls keep the side** they started on while a direction is held
  (`_control_turns`), so holding S walks straight across the road although the camera
  turns round halfway; let go and press again, and they follow the new view.
  **Under a covered walkway** (`MiddleRoad.covered_for`, `covered`) it is the hallway
  cutaway: the zoom closes in to `HALL_WIDTH`, the camera glides to the walkway's
  middle, the near plane cuts at `MiddleRoad.CUT_OFFSET` (0.85 m) in front of it (the
  whole road-side pillar row falls away) and the dark bands close above the beams
  (`MiddleRoad.CEILING` 3.05). `--view=middle` starts on the south walk,
  `--view=middle-north` on the north walk, `--view=fountain` by the fountain; F1 has
  them and the covered walkway.
- **Student Center** (`StudentCenter.view_for`, `covered_for`): the boulevard's
  south-facing view carries on across the arcade and the brick apron past its west end
  (`MiddleRoad.view_for` takes the larger of the two, so the chapel and MGN zones keep
  yielding). Under its roof it is the covered walkway's cutaway again (`arcade`, eased
  like `covered`): the near plane cuts at `StudentCenter.CUT_OFFSET` in front of the
  arcade's middle (z 81.3 at chest height, so the posts, rail and planter fall away), the
  ceiling is 3.3, and the top band closes at the back wall (`BAND_BACK`), not just behind
  the middle, so the whole wall shows. The roof (`StudentCenterRoof`) and what stands along
  the front (`FRONT_GROUP`: the posts, pipes, rail, planter palms and the bench's back) are fade
  groups: inside they fade out and keep their shadows, and the daylight fill
  (`StudentCenterLights`) comes on. On the brick apron the vine arch (`StudentCenter.FADES`)
  fades for a student within the 8 m behind it. Walking through an opening from the boulevard's walkway, the corridor's
  middle, cut, ceiling and band blend by the two weights, so the camera glides across.
  `--view=student-center` starts by Cafe Juan's door; F1 has it and the west end.
- **Interiors (cutaway):** walking into a covered space like the APS hallway
  blends in a weight (`hall`, from `Hallway.hall_for`, eased at rate 3.5) that:
  1. closes the view in to `HALL_WIDTH` (8.5 m) and glides the camera to the
     corridor (focus y 1.35, z −1.9, distance 20, lift 5, about 14° down);
  2. sweeps the camera's **near plane** from the camera up to `CUT_Z` (−0.95,
     just behind the front piers), so the road, lawn and piers fall away in
     front of the student;
  3. closes dark bands (`display.gdshader` `cut`, colour `#13110f`) over
     everything above the ceiling (y 3.22) and below the floor's cut edge, so
     only the corridor is seen.
  Walking out reverses all three. The sound treats it as indoors. SJH's covered
  walkway uses the same cutaway (`walkway`, `Sjh.walkway_for`); the cut plane is now
  set relative to the camera (the corridor's middle plus an offset towards it), so
  it works whichever way the corridor faces. Reuse it for any building: a
  `*_for(x, z)` weight, a corridor middle, a cut offset and a ceiling.
- **Controls are camera-relative.** A/D move screen-left/right and W/S move
  away/towards, rotated by the zone's turn, so holding D walks you round the corner.
- **Q/E** orbit ±0.25 rad (`ORBIT_MAX`). Default orbit 0.12. ±45° was tried (2026-10-21)
  and taken back: turned that far, the views' cuts and cutaways broke down. **The turn
  eases** after where it was dragged (`orbit_goal`, rate 16). **Holding the right mouse button and
                         dragging** turns the same orbit (`DRAG_TURN` 0.0015 rad per pixel, mouse right looks
  right), within the same range; the cursor hides while held and comes back where it
  was (the `drag_angle` check). Smooth zoom (rate 10). **R** resets.

---

## Collision and floors

Three static functions in `world.gd` are the whole physics:

- `clamp_position(x, z)`: the outer bounds.
- `blocked(x, z)`: true for columns, piers, the tower, rails (with a gap at the
  steps), stalls, tables, posts, the corner garden, reserved plots, the chapel's walls and pews,
  and anything outside `walkable_ground()` (the north road and APS front, the
  patio, the strip, the west road, the chapel inside and out with its parking, lawns and walks,
  the boulevard's walks, covered walkways, lanes, crossings and the fountain's apron).
  The outer bounds reach x −192 for the boulevard's west end and z 162 for the lane
  behind SJH (its perimeter wall at z ≈ 157..161).
  Canteen rules are tested in its local frame.
- `floor_height(x, z)`: the walking height (hall 0.45, steps 0.3/0.15, kerb 0,
  road −0.19, sidewalk and the chapel's parking −0.04, the chapel's walks −0.15, canopy tile 0.03,
  lawn −0.2). `across_road()` (in `roads.gd`) gives the distance across the
  road anywhere on the loop.

The student moves on X then Z separately and refuses blocked spots, so it slides
along walls. Any new walkable area must extend these three functions **and**
add a headless check.

**Keep them cheap.** The student, every NPC, cat and bird ask `blocked()` and
`floor_height()` thousands of times a second (about 0.1 ms each). Never rebuild an
array from constants inside them: keep it in a `static var` the first time (see
`Gym._blockers()`, `ChapelGrounds._fill()`), and test a bounding rect before walking a
long polyline (`ChapelGrounds.from_south_walk()`). `Roads.across()` looks only at the road
segments near the point (a 12 m grid); the `road_grid_exact` check proves it matches
measuring every segment.

**Storeys.** `blocked()` and `floor_height()` take an optional `level`: the
height the walker stands at now (the student passes its own; without one, as
for a framing's jump, it lands on the ground storey). Where floors overlap (the
gym's lobby under its stands), each point has a list of floors and the walker
takes the highest it can step onto, at most **0.5 m** up. Stepping down more
than **0.6 m** is refused, so deck edges, bleacher rows and the stage stop the
student without rails in the collision. A solid floor (a stair, the stage)
blocks anyone below its top. See `floors()`, `floor_at()` and `blocked()` in
`areas/gym_interior.gd`; walls there carry the range of floor heights they
block (`LOW` under the deck, or up to the roof).

---

## Adding a new building or area

For a building in the plan, follow [Campus plan and merging buildings](#campus-plan-and-merging-buildings).
For anything else (props, gardens, a wing of APS):

1. Put the photos in `assets/images/buildings/<BUILDING>/` (see `assets/README.md`).
2. Take its position from `campus_plan.gd` (outlines and named places) and the
   existing coordinates. Write the reasoning in a comment.
3. Build it in `areas/<name>.gd` (or a `_<name>()` function in `world.gd` for APS) from the campus kit,
   in [the campus standard](#the-campus-standard) (the `campus_standard` check holds it to that). If
   it is turned relative to the frontage, build it straight under its own
   pivot `Node3D`, like `CanteenWing`, and add `<name>_local()` /
   `<name>_world()` helpers.
4. Use existing material kinds and colours. Add a new kind only through
   `TILE_METRES`, `PALETTE` and `_texture()`.
5. Add night lights to `world.lamps` and emissive materials through `glow()`.
6. Extend `blocked()`, `floor_height()` and, if needed, `leg_for()` and the framings.
7. Add headless checks in `_verify_and_capture()` for its collisions, floors
   and framing, and make them pass.
8. Capture morning, noon, afternoon and night, wide and close, and compare them
   side by side with the photos.

New areas go in `areas/`, sharing `world.gd`'s helpers and materials; keep every
rule in this document.

### Interiors and the cutaway

The IH Gym is the first building you can walk into (`areas/gym_interior.gd`).
Build an interior the same way:

- **Open the doorways** in the outer walls (a sill up to the inside floor, a
  lintel over) and let `inside(x, z)` make the inside walkable ground.
- **A camera zone inside** (`arena_for`, and `face_for` for which way it
  looks), blended across the doorways so walking in is a glide, not a cut.
- **Cutaway groups.** Everything that can stand between the camera and the
  student goes in a named group under the building's pivot: the roof, the
  north wall, the front and back walls (with the props on the front walk), each
  stand's deck and rows, the walls under each stand, each side's stairs, each
  half of each bay of the roof structure. A static
  `hidden(group, local x, local z, level, side)` says when each is in the way,
  side being the zone the camera is looking at ("L", "F", "R"); `aps.gd` fades it
  out over 0.4 s and leaves it casting shadows only (`SHADOWS_ONLY`), so the
  inside stays shaded by its roof. A wall that is cut away keeps a **1.2 m
  stub** (`STUB`), so rooms still read as a plan. Floating plot labels hide
  while the student is inside.
- **Section fill** (the Main Building, 2026-11-20). A solid mass the near plane
  slices through would show as a hollow shell. Give it `w.sectioned(kind, tint)`
  instead of `w.material`: a copy whose next pass (`shaders/section.gdshader`)
  draws only its back faces, flat in the cut band's colour (`#13110f`-ish,
  `display.gdshader` `cut_color`), so the cut part reads as solid dark. From
  outside they stand behind the front faces and never show. Where the slanted
  cut still leaves an outside face in view (the Main Building's front rooms seen
  from its lobby), `aps.gd` draws the whole group flat dark while the student is
  there (`Djdn.sectioned`). Facing east inside the Main Building, the front's face,
  porch, portico, garden and the inside of the front wall are one fade group
  (`DjdnFront`); the front block's rooms (`DjdnFrontRooms`) fade once you pass the
  lobby into the corridor. The cutaway closes in to `Djdn.INSIDE_WIDTH` (16 m), the
  focus stands `FOCUS_LIFT` (2.2 m) over the floor, and the cut is `CUT_AHEAD` (3 m)
  in front of the student but never short of the wall behind them (`cut_ahead`).
  Past the arcade, in the courtyard, the cap eases out to `Djdn.YARD_WIDTH` (30 m,
  `width_cap`, eased in `aps.gd` as `djdn_cap`) and the focus rises with the framing
  (`focus_lift`: the floor's cut edge stays `BELOW_FLOOR` 1.7 m over the frame's
  foot), so the theatre's front and its frieze read over the student. The glass roof
  (`DjdnGlassRoof`) fades while inside; its glass casts no shadow, its steel does. In
  the passage from the Student Center's courtyard gate the north wing's rooms west of
  and over it fade (`DjdnNorthWingWest`). Cafe Juan's room is a hole in that wing, so the wing is
  built twice: open (`WING_OPEN`) for the arcade, solid (`WING_SOLID`) while the camera is inside the
  building, whose cut would slice the hole open; the room (`StudentCenter.CAFE_GROUP`) hides with it. The Main Building's windows sit fully proud
  of their walls (`_window`), so a wing seen in section never shows them inside it.
  Upstairs (`UPPER_Y` 5.3) is a ring: both upper galleries, the upper corridor over
  the arcade and the lobby's mezzanine, joined to that corridor by a gallery behind each
  lobby stair (`BEHIND_STAIRS`). Four stairs
  (`Djdn.STAIRS`, 0.2 m risers, solid underneath): the lobby's two along its side walls
  rising west, and one either side of the stage rising east to a landing through a
  gap in the parapet. What the cut would leave as loose slices fades too, all listed in
  `Djdn.FADES`: the mezzanine while the student is under it, the lobby's side walls once they have
  left it, the upper corridor and then the arcade as they walk out, each pair of trees
  (six, three a side) as they pass it. Each upper gallery's floor (`DjdnGalleryUpperN/S`) fades while
  the student walks under it, and its roof (`DjdnGalleryRoofN/S`) while they are
  anywhere in that gallery: from the low west camera both stand in front of them.
  **Two faces on one plane** flicker where the cut opens a block: its dark inside and whatever lies on
  that wall fight for the pixel. The camera inside looks a little north of east and sees every south wall from
  behind, so what stands against one keeps `OFF_WALL` (8 mm) off it, and a floor's solid ends just over the lawn.
  Upstairs the band's ceiling rises with the student. Fast-travel places may carry
  a fourth element, the level to land on.
- **Side gate** (`SideGate.view_for`, eased in `aps.gd` as `gate_view`): on the flag
  circle, the walk and the parking beside it the camera turns `SideGate.GATE_TURNS`
  (2.28 quarter turns) to look at the gate square to the fence, and everything further
  from the fence than `SideGate.CUT_LZ` (38 m, past the circle's palms) is cut away
  through the ground line. A cut a few metres in front of the student was tried: it
  sliced the walk's trees and left their crowns floating. Under the colonnade it is
  the covered walk's cutaway (`colonnade`, `SideGate.colonnade_for`): the near plane at
  the inner row of pillars, the slatted ceiling as the band's top.
  While the view faces the Main Building's front instead, what its cut would slice fades:
  the two east palms, the colonnade, the guardhouse and the fence by them, and the car gate
  once the student is as far south as it (`SideGate.FADES`, `roof_hidden`).
  The boulevard's view keeps the circle's north apron, and the drive stays the
  front's; the chapel, MGN and the front views yield to it.
- **The Epiphany of Angels** (`Epiphany.view_for`, eased as `epiphany`): the camera faces
  north as on the APS front, with the north row of angels and the covered walk behind the
  student, and everything nearer than `Epiphany.cut_z` is cut away through the ground line:
  just past the south curb walk (`ROAD_CUT`) on the road, just inside the fence
  (`FENCE_CUT`) on the path, the Main Gate covered walk and the crossing, just ahead of the
  student on the north path and under the north covered walk. The cuts are fixed lines,
  not a line a few metres in front of the student, so the south trees are never sliced
  into floating crowns while walking the road. Near the street end (`west_for`, x under
  -246) it turns a quarter west (`epi_west`, turn -1) to face the Sto. Rosario Gate down
  the road between the angels, as in the gate's photo. The south covered walk's roof
  (`EpiphanySouthRoof`) fades while the student is under it or on the path beside it, the
  north one's (`EpiphanyNorthRoof`) under it. What stands between the camera and those walks hides
  with them, since sliced by the cut it would hang in pieces: the avenue fence (`EpiphanySouthFence`)
  and the north garden's plants and trees (`EpiphanyNorthGreen`). The beams stay, so the pillars
  never stand with nothing on them. The chapel's and MGN's views, which reach
  this far west, yield to it.
- **Every inside is 2.5D like the outside** (Sean, 2026-12-31): turned the usual `ORBIT_REST`, looking down far enough that the
  floor, the tops of things and two of their sides show, with light that casts shadows. Never square on and nearly level: the
  chapel was that at first (6.5°, straight up the aisle, under a painted-looking ceiling) and read as a flat picture.
- **The chapel** (`nave` in `aps.gd`, `chapel_inside.gd`). At a door its view stands at once and the last picture melts over
  into it: pitched `PITCH` 20°, 32 m wide (42 at most), the student low in the frame so that the altar shows from the doors.
  **Opened like an architect's model:** the roof, the vault and the front are cut away. On the side walls stand only the yellow
  windows, over the altar the back half of the starred vault, which climbs towards the view (`STAR.climb`, steeper than the
  pitch) so that its underside shows. All that is in `ChapelOnlyInside`, which only this view draws; what stands at its true
  height (`ChapelInside`) is drawn from outside too, through the clear glass, and in the free cam.
  **The wall seen edge on loses its windows and lamps** (`ChapelInside.FADES`, `hidden`): they would hang before the altar. Q and E
  past the middle swap the two sides. From halfway up the aisle (`OPEN_FROM`) that wall's last bay goes too (`Chapel.END_NORTH`,
  `END_SOUTH`), down to its foot, so that both side altars stand whole.
  **One light casts the shadows** (`ChapelWindowLight`, `by_hour`), slanting in from the high windows on the north side; the sun
  itself does not reach in there.
  In a side room (`nave_room`) the hall before it is cut away through the foot of its last pillar (`ROOM_CUT`), never through the
  student, from the spot on where that wall would cover them at the view's turn (`room_for`).
  The glass doors swing away from whoever comes within `DOOR_NEAR` and shut behind (`_swing_doors`); each leaf is a node
  with its hinge at its origin. The lights in there are on only with the student inside, but for four at night that shine out
  through the glass.
- **Layers.** `aps.gd` `_layer_gym` puts the gym's nodes on layer 2 as well as 1, leaves out what
  is in `Outdoors...` groups, and keeps what is in a node named `OnlyInside` for the inside view alone
  (layer 4: the daylight in the doorways). A new thing that has to show inside (the student, a lamp, a
  person) needs `GymInterior.LAYER` in its layers, or it is not drawn there. The chapel does the same with
  `ChapelInside.LAYER` (8) and `LAYER_ONLY` (16).
- **Nothing ends on a floor's surface.** A wall under an upper deck stops 0.1 m short of the deck's top;
  one that reached it showed as a white strip on the floor above. A column keeps its stub in `Interior`
  and its shaft goes with the deck it carries, so cutting the deck leaves no lone columns.
- **Lights inside** are plain `OmniLight3D`s in their own group, on at every
  hour but only while the student is in (not in `world.lamps`, which are night
  lamps). Windows inside glow by day through `glow()`.
- **Painted floors** (the court, the practice floor) are flat geometry a few millimetres
  apart over a worn floor (`_paint`, `_line`, `_oblong` in `gym_interior.gd`), so lines
  stay sharp at every zoom. Only the seal is a texture. The striped walls are `kit.mural`.

---

## Before you open a pull request

- [ ] `tools\run-aps-godot.cmd --headless -- --test`: `checks_pass` is `true`.
- [ ] You looked at captures of what you changed at **morning, noon, afternoon,
      night**, at a **wide** framing and at **close-up**, against the photos.
- [ ] No shimmer or crawl while walking and zooming (play it, don't only capture).
- [ ] `npm run check` and `npm run build` pass (the browser game still builds).
- [ ] Session file in `history/sessions/` and `history/CONTEXT.md` updated.
- [ ] This document updated if you changed or added a style rule, value or helper.
- [ ] Commits under your own name, small and plain (`aps-godot: patio umbrellas`),
      **no AI co-author lines**.

---

## Do not

- Do not build a new area without the campus kit, or with the old `_tree`, `_shrub` and `_cards`.
- Do not smooth the upscale, use linear texture filtering or turn off mipmaps.
- Do not import photo textures, PBR material packs or 3D models. Draw from the photos in code.
- Do not use specular or metallic materials except glass (and wet ground while it rains, in `atmosphere.gd`).
- Do not enable contact-hardening shadows, a wide shadow blur, or bloom by day.
- Do not add a second colour grade, LUT or post effect outside `display.gdshader`.
- Do not change the time presets, palette, sprite density or shader parameters
  without updating this document in the same pull request and telling the team.
- Do not commit `.godot/`, `*.import`, `builds/` or engine binaries (already in `.gitignore`).
  Do commit the `*.uid` files Godot creates next to scripts and shaders.
- Do not put new 2.5D work in the browser game or `aps-3d.html`.
- Do not edit `campus_plan.gd` by hand or place a building off its plan outline.
- Do not build on another team member's reserved plot.

---

## Prompt for your AI assistant

Paste this at the start of a session (Claude Code or any other assistant):

> We are building Project HAU's campus in **Godot 4.7.2** in `src/drafts/aps-godot/`.
> Before doing anything, read `history/CONTEXT.md`, the newest file in
> `history/sessions/`, `docs/godot-art-style.md` and `src/drafts/aps-godot/README.md`.
> Follow `docs/godot-art-style.md` exactly: metres, Y up, +Z to the road, on the
> team's campus plan grid (`campus_plan.gd`, generated by `npm run export:godot-plan`;
> x = u + 4.7, z = v + 58.8). Build each building on its plot's real outline in
> `areas/<id>.gd`, mark it built in `tools/export-godot-plan.mjs`, and give it a
> camera zone if the student walks round it; build
> everything in code in "The campus standard" (that section of the style guide), the
> look of the Epiphany of Angels, Rotonda 2 and the side entrance: from the parts in
> `campus_kit.gd` (paving, pillars, roofs, iron, lamps, hedges, palms, water), with
> `world.gd`'s helpers (`box`, `window`, `panel`, `_ground`, `_spreading_tree`, `_bush`)
> and `material(kind, tint)` or `worn(kind, tint)`; the `campus_standard` check fails without
> them. Plants are 2.5D volumes lit by `leaves.gdshader`, never flat cards. Use only procedural 128 px
> triplanar textures, Lambert and no specular (glass excepted), the campus's time
> presets, one orthogonal sun with crisp shadows and blur 0.55 (never
> contact-hardening), the edges/leaves/sky/display shaders as they are, and the
> nearest-upscaled pixel buffer at 46.4 texels per metre. Build turned wings
> under their own pivot with local/world helpers, like `CanteenWing`. Extend
> `blocked()`, `floor_height()` and `leg_for()` for any new walkable area, and
> add headless checks. When you finish, run
> `tools\run-aps-godot.cmd --headless -- --test` (all checks true), capture
> morning/noon/afternoon/night at a wide framing and a close-up and compare
> them with the reference photos in `assets/images/buildings/`, write a session
> file and update `history/CONTEXT.md`. If you change a style value, update
> `docs/godot-art-style.md` in the same change. Commits go under my name, small
> and plain, with no AI co-author lines.
