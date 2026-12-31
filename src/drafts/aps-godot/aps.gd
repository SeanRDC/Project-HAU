extends Node
## APS in Godot: the full browser frontage (wing, canopy, tall block, stair
## tower, canteen) with spatial lighting and an adaptive pixel resolution that
## stays crisp from the entrance close-up out to the whole street.

const World := preload("res://world.gd")
const Student := preload("res://student.gd")
const Sound := preload("res://audio.gd")
const Cars := preload("res://cars.gd")
const Chapel := preload("res://areas/chapel.gd")
const ChapelGrounds := preload("res://areas/chapel_grounds.gd")
const ChapelInside := preload("res://areas/chapel_inside.gd")
const Altar := preload("res://areas/chapel_altar.gd")
const Roads := preload("res://roads.gd")
const CampusPlan := preload("res://campus_plan.gd")
const Plots := preload("res://areas/plots.gd")
const Gym := preload("res://areas/gym.gd")
const GymInterior := preload("res://areas/gym_interior.gd")
const Npcs := preload("res://npcs.gd")
const Critters := preload("res://critters.gd")
const Atmosphere := preload("res://atmosphere.gd")
const Hallway := preload("res://areas/hallway.gd")
const Sjh := preload("res://areas/sjh.gd")
const Mgn := preload("res://areas/mgn.gd")
const MiddleRoad := preload("res://areas/middle_road.gd")
const StudentCenter := preload("res://areas/student_center.gd")
const Djdn := preload("res://areas/djdn.gd")
const SideGate := preload("res://areas/side_gate.gd")
const Epiphany := preload("res://areas/epiphany.gd")
const Kit := preload("res://campus_kit.gd")
const Rotonda := preload("res://areas/rotonda.gd")
const Pgn := preload("res://areas/pgn.gd")
const Formation := preload("res://areas/formation.gd")
const Aero := preload("res://areas/aero.gd")
const CoveredCourt := preload("res://areas/court.gd")
const BesideAps := preload("res://areas/beside_aps.gd")
const SacredHeart := preload("res://areas/sh.gd")
const DevTravel := preload("res://dev_travel.gd")
const DevFreeCam := preload("res://dev_free_cam.gd")
const Opening := preload("res://opening.gd")
const DevBench := preload("res://dev_bench.gd")
const Actor := preload("res://actor.gd")
const ActorViewer := preload("res://actor_viewer.gd")
## Inside the hallway the view closes in to this width, framed on the corridor.
const HALL_WIDTH := 8.5
const HOURS: Array[float] = [5.75, 8.0, 12.0, 16.5, 17.75, 18.5, 21.0]
const FRAMINGS := [[112.0, "APS + canteen"], [56.0, "Whole building"], [36.0, "Corridor"], [28.0, "Canteen"], [10.0, "Close-up"], [32.0, "Chapel"],
	[84.0, "IH Gym"], [44.0, "Gym side"], [64.0, "SJH"], [ARENA_WIDTH, "Gym inside"]]
## Down to about the student and an arm's length around them.
const MIN_WIDTH := 5.0
## The plane the canteen view frames (the wing's open front), as z = 0 frames the APS front.
const CANTEEN_FACE_X := 33.0
## Where the canteen framing brings the student: the patio, in front of the steps.
const CANTEEN_SPOT := Vector2(31.0, 10.3)
## Where the chapel framing (key 6) brings the student: the plaza, by the HAU seal.
const CHAPEL_SPOT := Vector2(-36.0, 59.4)
## Inside it: on the aisle, past the middle doors.
const CHAPEL_IN_SPOT := Vector2(-20.2, 59.4)
## Where the gym framings bring the student: the apron in front, the lane by the side entrance.
const GYM_SPOT := Vector2(50.0, 95.8)
const GYM_SIDE_SPOT := Vector2(79.0, 60.8)
## The middle of the gym, which its wide framings centre on.
const GYM_MIDDLE := Vector2(78.5, 101.5)
## Where the gym's inside framing (key 0) brings the student: centre court, facing the stage.
const GYM_IN_SPOT := Vector2(78.5, 96.3)
## Inside the gym the camera is a low 2.5D view from this pitch and distance, turned
## to face the west stand, the stage or the east stand (GymInterior.face_for).
const ARENA_PITCH := 12.0
const ARENA_DISTANCE := 60.0
## The framing the camera glides to when the student walks in from a wide one, and
## the widest it goes inside (wider, a low view's lower edge would start under the floor).
const ARENA_WIDTH := 33.0
const ARENA_CAP := 40.0
## How far towards the camera the hall's floor runs before the frame's lower edge, for a frame
## `tall` metres high: more floor than that and the stands' windows and the roof would be out of it.
static func arena_floor(tall: float) -> float:
	return clampf(tall * 0.9, 12.0, 19.0)
## The camera's layers: outside it draws everything but the inside-only things of the gym and the chapel; in either
## hall, only what is that hall's (LAYER) and those, the sky dark like a cutaway's cut (display.gdshader).
const OUTSIDE_MASK := 0xFFFFF & ~(GymInterior.LAYER_ONLY | ChapelInside.LAYER_ONLY)
const INSIDE_MASK := GymInterior.LAYER | GymInterior.LAYER_ONLY
const CHAPEL_MASK := ChapelInside.LAYER | ChapelInside.LAYER_ONLY
const CUT_COLOR := Color(0.075, 0.068, 0.062)
## What the sky behind the gym's hall is painted, to come out of the grading as CUT_COLOR.
const DARK_SKY := Color(0.37, 0.355, 0.345)
## Seconds the picture takes to melt from one to the other.
const MELT := 0.45
## Up on the stage, the stands or the balcony it closes in to a low side view.
const PERCH_PITCH := 10.0
const PERCH_DISTANCE := 60.0
const PERCH_WIDTH := 16.0
## Where the SJH framing (key 9) brings the student: the south road, by the parking.
const SJH_SPOT := Vector2(-11.0, 109.0)
## Where --view=mgn brings the student: the west road, in front of MGN's entrance.
const MGN_SPOT := Vector2(-60.5, 96.8)
## Where --view=middle brings the student: the boulevard's south open walk, facing the Main
## Building's side; and (--view=middle-north) the north walk, facing PGN's.
const MIDDLE_SPOT := Vector2(-80.0, 72.0)
const MIDDLE_NORTH_SPOT := Vector2(-80.0, 57.2)
## Where --view=student-center brings the student: the arcade, by Cafe Juan's door.
const STUDENT_CENTER_SPOT := Vector2(-121.0, 83.4)
## Where --view=formation brings the student: the Formation Center's drop-off, by its steps.
const FORMATION_SPOT := Vector2(28.0, 58.0)
const MAX_WIDTH := 140.0
## On the chapel's lawns it looks down at least this steeply; and from the APS road, zoomed out past APS_CUT_WIDTH
## (closer in the lawn and the chapel are cut away), so steeply that the road shows over the chapel's roof.
const LAWN_PITCH := 15.0
const APS_CUT_WIDTH := 68.0
const ROOF_PITCH := 23.6
## On the boulevard the camera looks down at least this steeply, so the hedge along the
## lane does not hide the red-paver walk (or the student's legs) behind it.
const MIDDLE_PITCH := 16.0
## Facing south on the boulevard, the camera cuts away everything north of this z (the
## APS wing and the corner garden, which would stand in front at the mouth); PGN's side of
## the road fades instead (MiddleRoad.NORTH_GROUP), so the ground up to the plot stays.
## Facing north it cuts everything south of the Main Building's face (MGN, the plots).
const MIDDLE_CUT_Z := 50.4
## The most that cut moves in for the view's turn, and how high over the ground its edge leaves the
## frame's foot, clear of the benches and hedges it runs through.
const MIDDLE_SWING := 6.0
const MIDDLE_CLEAR := 1.0
## Sprite texels per metre (85 px over 1.83 m). Auto mode renders near this density.
const SPRITE_DENSITY := 46.4
const PIXEL_MODES := ["auto", "crisp", "pixel"]

var world := World.new()
var viewport := SubViewport.new()
var display := TextureRect.new()
var scene := Node3D.new()
var camera := Camera3D.new()
var sun := DirectionalLight3D.new()
var environment := Environment.new()
var sky_material := ShaderMaterial.new()
var edges := ShaderMaterial.new()
var student: Student
var sound: Sound
var npcs: Npcs
var critters: Critters
var atmosphere: Atmosphere
## E was just used to talk, so holding it does not also turn the camera.
var _e_talk := false
var help: Control
## The F1 fast-travel panel (a dev tool).
var travel: DevTravel
## The F2 free cam (a dev tool).
var free_cam: DevFreeCam
var time_label: Label
var view_label: Label

var hour := 16.5
## The time preset's sun offset, as seen from the APS front view; _aim_sun() turns it
## with the camera so every view's face gets the light the APS front gets.
var _sun_offset := Vector3(-55, 44, 60)
var _sun_turn := INF
const ORBIT_REST := 0.12
var orbit := ORBIT_REST
## Where the player has turned the camera to (Q/E, right-drag); `orbit` eases after it, so
## the turn glides rather than stepping with each mouse event.
var orbit_goal := ORBIT_REST
## The camera turns ORBIT_MAX either way (Q/E, right-drag): the range every view's cuts
## and cutaways were made for. (±45° was tried; turned that far the views broke down.)
const ORBIT_MAX := 0.25
## Holding the right mouse button and dragging turns the angle, like Q/E (radians per pixel).
const DRAG_TURN := 0.0015
var _dragging := false
var _drag_from := Vector2.ZERO
var width := 112.0
var target_width := 112.0
var follow := Vector2.ZERO
## 0 frames the APS front from the road; 1 has turned to face the canteen across the patio.
var leg := 0.0
## 0..1: how far the camera has turned to face the chapel's glass front across its plaza.
var chapel := 0.0
## 0..1: how far it has turned right round to look south at the chapel, from the lawn and the walk along the APS road.
var chapel_north := 0.0
## 1 while the student is in the chapel's hall (_cross_chapel), and how far into one of its side rooms.
var nave := 0.0
var nave_room := 0.0
var _zoom_before_nave := -1.0
var _chapel_lights: Node3D
## The chapel's glass doors, each [leaf, its doorway's middle (x, z), how far open, which way].
var _leaves: Array = []
## 1 while the APS road's view cuts away the lawn and the chapel behind the camera (_update_aps_cut).
var aps_cut := 0.0
## 1 faces the gym's front (east) from the east road and the apron; gable adds a
## further quarter turn to face its north gable from the lane.
var gym := 0.0
var gable := 0.0
## 0..1: how far the camera has glided into the gym's inside view (see arena_for).
var arena := 0.0
## Inside the gym, which way the camera faces in quarter turns past the gym's front
## view: 0 the east stand (L), 1 the stage (F), 2 the west stand (R); eased.
var face := 1.0
## 0..1: how far the gym's hall view has closed in to the low side view (see perch_for).
var perch := 0.0
var _was_perched := false
var _zoom_before_perch := -1.0
## The gym's cut-away groups: {name, alpha, items: [[GeometryInstance3D, its own cast_shadow]]}.
var _cutaways: Array = []
## The Main Building's north wing solid, and with Cafe Juan's room open; what is in that room.
var _wing_solid: Node3D
var _wing_open: Node3D
var _cafe_room: Node3D
## The Student Center's daylight fill, on while the student is under its roof.
var _arcade_lights: Node3D
var _djdn_lights: Node3D
## The Main Building's front block rooms drawn flat dark (see Djdn.sectioned), and the material.
var _djdn_sectioned := false
## Their own overrides meanwhile (a merged mesh carries its material there), to put back.
var _djdn_own := {}
var _section_fill: StandardMaterial3D
var _interior_lights: Node3D
## The reserved plots' floating labels, hidden while the student is inside the gym
## (the annex's would hang in front of the side views).
var _plot_labels: Array[Node] = []
## The reserved plots' painted names and dashed outlines; they and the tags show only with F3 (a dev
## tool), so a plot not built yet is plain ground in play.
var _plot_marks: Array[Node] = []
var show_plots := false
var _was_inside := false
var _zoom_before := -1.0
## 0..1: how far the camera has turned right round to face St. Joseph Hall from the parking.
var sjh := 0.0
## 0..1: how far the camera has turned right round to look west at MGN from the west road.
var mgn := 0.0
## 0..1: how far it has turned to look west at PGN's east face from the west road beside it
## (a quarter turn back from north, not three on: from APS's road it turns the short way).
var pgn_east := 0.0
## 0..1: how far the camera faces the Formation Center (west, from over the east road), and in how many quarter
## turns it gets there: three on, or one back when it comes from or leaves for the chapel's south lawn.
var formation := 0.0
var _formation_turns := 3.0
## 0..1: how far the camera faces east down the Covered Court (on its floor).
var court := 0.0
## 0..1: in the lane behind the canteen, how far the camera faces east at Sacred Heart's
## front (the east half) and west at APS's back (the west half).
var lane_east := 0.0
var lane_west := 0.0
## 0..1: how far the student is on the walk along the chapel's south side (the camera,
## facing north at the chapel, cuts away the parking and SJH behind it).
var south_walk := 0.0
## 0..1: how far the camera has turned to look south across the boulevard at the Main
## Building's side; middle_north, how far it looks north at PGN's (its turn is 0, like APS's).
## Which one is on follows the side of the centre line the student is on.
var middle := 0.0
var middle_north := 0.0
## 0..1: how far the student is under one of the boulevard's covered walkways (the cutaway).
var covered := 0.0
## 0..1: how far the student is under the Student Center's roof (the same cutaway).
var arcade := 0.0
## 0..1: how far the camera faces east at the Main Building's front from its drive and grounds.
var djdn_front := 0.0
## 0..1: how far the student is inside the Main Building (its cutaway, facing east).
var djdn_in := 0.0
## 0..1: how far the camera faces the side gate square to the fence (SideGate.GATE_TURNS), from
## the flag circle, the walk and the parking beside it.
var gate_view := 0.0
## 0..1: how far the student is under the side gate's colonnade (the covered walk's cutaway).
var colonnade := 0.0
## 0..1: how far the camera faces the Sto. Rosario Gate (west) from the Epiphany's street end, and
## how far the Epiphany's north view cuts away what stands nearer than Epiphany.cut_z.
var epi_west := 0.0
var epiphany := 0.0
## 0..1: how far Rotonda 2's north view cuts away what stands nearer than Rotonda.cut_z.
var rotonda := 0.0
## The widest the Main Building's cutaway frames here (Djdn.width_cap), eased.
var djdn_cap := 18.0
## The controls keep the boulevard side they started on while a direction is held, so
## walking across the road does not turn round with the camera halfway (see _control_turns).
var _control_direction := Vector2.ZERO
var _control_south := 0.0
var _control_lane_east := 0.0
var _control_hall := 0.0
var _control_hall_kept := false
var _control_on_lawn := false
var _control_kept := NAN
## 0..1: how far the student is inside SJH's covered walkway (the same cutaway as the hallway).
var walkway := 0.0
## 0..1: how far the student is inside the APS hallway (the cutaway and glide).
var hall := 0.0
## The width actually shown: the chosen zoom, closed in to HALL_WIDTH inside.
var shown_width := 112.0
var pixel_mode := "auto"
var pixel_scale := 0
var view_metres := Vector2(98, 55.125)
var _args := {}
## How long _ready took to build the campus (for --bench).
var startup_ms := 0

func _ready() -> void:
	var started := Time.get_ticks_msec()
	for argument in OS.get_cmdline_user_args():
		var parts := argument.trim_prefix("--").split("=", true, 1)
		_args[parts[0]] = parts[1] if parts.size() > 1 else "true"
	if _args.has("actor-view"):
		set_process(false)
		set_process_input(false)
		set_process_unhandled_input(false)
		add_child(ActorViewer.new(String(_args["actor-view"]) if _args["actor-view"] != "true" else "lance")) # one cutscene model alone
		return
	if Actor.wanted(_args):
		set_process(false)
		set_process_input(false)
		set_process_unhandled_input(false)
		Actor.capture(self, String(_args["actor-capture"])) # the cutscene cast alone, then quit
		return
	_build_display()
	_build_lighting()
	Atmosphere.add_wind()
	world.build(scene)
	_collect_cutaways()
	student = Student.new()
	scene.add_child(student)
	for part: VisualInstance3D in [student.sprite, student.contact]:
		part.layers |= GymInterior.LAYER | ChapelInside.LAYER
	sound = Sound.new()
	add_child(sound)
	student.stepped.connect(_on_step)
	_build_interface()
	travel = DevTravel.new()
	add_child(travel)
	var names: Array = []
	for place in travel_places():
		names.append(place[0])
	travel.setup(names)
	travel.chosen.connect(_travel_to)
	free_cam = DevFreeCam.new()
	free_cam.camera = camera
	add_child(free_cam)
	if _args.has("travel"):
		travel.toggle.call_deferred() # --travel opens the panel, for captures
	if _args.has("free-cam"):
		_look_freely.call_deferred(str(_args["free-cam"])) # --free-cam=<yaw>,<pitch>: a free cam capture
	npcs = Npcs.new()
	npcs.camera = camera
	npcs.student = student
	npcs.to_screen = _to_screen
	npcs.sound = sound
	scene.add_child(npcs)
	npcs.build_ui(self)
	critters = Critters.new()
	critters.camera = camera
	critters.student = student
	critters.to_screen = _to_screen
	critters.sound = sound
	scene.add_child(critters)
	critters.build_ui(self)
	# weather and atmosphere: rain, falling leaves, light shafts
	atmosphere = Atmosphere.new()
	atmosphere.world = world
	atmosphere.camera = camera
	atmosphere.sun = sun
	atmosphere.environment = environment
	atmosphere.sky = sky_material
	atmosphere.sound = sound
	scene.add_child(atmosphere)
	atmosphere.build()
	atmosphere.shelter(StudentCenter.roofed())
	for space in MiddleRoad.roofed() + Djdn.roofed() + Chapel.roofed():
		atmosphere.shelter(space)
	if _args.has("rain"):
		atmosphere.start_raining() # --rain starts in a shower, for captures
	if Atmosphere.WEATHER.has(_args.get("weather", "")):
		atmosphere.auto_weather = false # --weather=clear|overcast|rain|storm|fog|windy, for captures
		atmosphere.set_weather(_args["weather"], true)

	var views := {"canteen": [CANTEEN_SPOT, 28.0], "gym": [GYM_SPOT, 84.0], "gym-side": [GYM_SIDE_SPOT, 44.0],
		"gym-in": [GYM_IN_SPOT, ARENA_WIDTH], "sjh": [SJH_SPOT, 64.0], "sjh-rear": [Sjh.world(0.0, Sjh.BACK - 7.0), 40.0], "mgn": [MGN_SPOT, 56.0], "middle": [MIDDLE_SPOT, 40.0],
		"middle-north": [MIDDLE_NORTH_SPOT, 40.0], "fountain": [Vector2(-159.0, 61.0), 40.0],
		"student-center": [STUDENT_CENTER_SPOT, 22.0], "formation": [FORMATION_SPOT, 40.0], "sjh-walkway": [Sjh.world(25.0, -1.8), 22.0],
		"sjh-lobby": [Sjh.world(0.0, -1.5), 22.0], "sjh-west": [Sjh.world(48.6, -0.8), 22.0],
		"sjh-steps": [Sjh.world(6.0, 4.0), 30.0]}
	var start: Array = views.get(_args.get("view", ""), [Vector2(0.7, 5.3), 112.0])
	var spot: Vector2 = start[0]
	hour = float(_args.get("hour", "16.5"))
	if not HOURS.has(hour):
		hour = 16.5
	pixel_mode = _args.get("pixel", "auto") if PIXEL_MODES.has(_args.get("pixel", "auto")) else "auto"
	orbit = clampf(float(_args.get("angle", "0.12")), -ORBIT_MAX, ORBIT_MAX)
	orbit_goal = orbit
	if _args.has("girl"):
		student.set_character("girl")
	# --level= starts the student on an upper storey inside the gym (the stands, the stage).
	student.place(float(_args.get("x", str(spot.x))), float(_args.get("z", str(spot.y))), float(_args["level"]) if _args.has("level") else NAN)
	_set_zoom(float(_args.get("zoom", str(start[1]))), true)
	if _args.has("hide-help"):
		help.visible = false
	_snap_follow()
	_set_hour(hour)
	get_window().size_changed.connect(_resize)
	_resize()
	_update_camera(1.0)
	_was_inside = arena_for(student.position.x, student.position.z) > 0.5
	_was_perched = _was_inside and perch > 0.5
	_update_cutaways(0.0, true)
	startup_ms = Time.get_ticks_msec() - started
	if _args.has("bench"):
		DevBench.run.call_deferred(self, str(_args["bench"]))
	elif _args.has("test") or _args.has("capture"):
		_verify_and_capture.call_deferred()
	elif Opening.wanted(_args):
		_play_opening()

## The opening plays over the game, which waits paused behind it (the music keeps playing).
func _play_opening() -> void:
	var opening := Opening.new()
	opening.sound = sound
	opening.args = _args
	add_child(opening)
	get_tree().paused = true
	sound.process_mode = Node.PROCESS_MODE_ALWAYS
	opening.finished.connect(func() -> void:
		get_tree().paused = false
		sound.process_mode = Node.PROCESS_MODE_INHERIT
		opening.queue_free())

# --- Rendering setup --------------------------------------------------------

func _build_display() -> void:
	viewport.name = "PixelWorld"
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.msaa_3d = Viewport.MSAA_4X
	viewport.use_debanding = true
	viewport.positional_shadow_atlas_size = 4096
	add_child(viewport)
	display.name = "PixelDisplay"
	display.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	display.texture = viewport.get_texture()
	display.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	display.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var grade := ShaderMaterial.new()
	grade.shader = preload("res://shaders/display.gdshader")
	display.material = grade
	add_child(display)
	scene.name = "APSStreet"
	viewport.add_child(scene)

func _build_lighting() -> void:
	sky_material.shader = preload("res://shaders/sky.gdshader")
	sky_material.set_shader_parameter("cloud_heaps", _cloud_noise(false))
	sky_material.set_shader_parameter("cloud_lumps", _cloud_noise(true))
	var sky := Sky.new()
	sky.sky_material = sky_material
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_white = 6.0
	environment.ssao_enabled = true
	environment.ssao_radius = 0.9
	environment.ssao_intensity = 1.6
	environment.ssao_power = 1.3
	environment.ssao_detail = 0.6
	environment.ssao_light_affect = 0.15
	environment.glow_enabled = true
	environment.glow_normalized = true
	environment.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	environment.glow_strength = 1.0
	environment.glow_bloom = 0.0
	environment.fog_enabled = true
	environment.fog_mode = Environment.FOG_MODE_DEPTH
	environment.fog_density = 0.6
	environment.fog_depth_curve = 1.4
	environment.fog_sky_affect = 0.0
	environment.adjustment_enabled = true
	environment.adjustment_contrast = 1.04
	environment.adjustment_saturation = 1.05
	var background := WorldEnvironment.new()
	background.environment = environment
	scene.add_child(background)

	sun.name = "Sun"
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.shadow_bias = 0.03
	sun.shadow_normal_bias = 0.6
	# Tight, fixed-size filtering: crisp pixel-art shadow edges without the screen-space
	# grain a wide kernel leaves (it crawls when the camera pans). Contact-hardening
	# (light_angular_distance) lost the GPU device at close canteen framings.
	sun.shadow_blur = 0.55
	sun.directional_shadow_fade_start = 1.0
	scene.add_child(sun)

	camera.name = "StreetCamera"
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.near = 0.1
	camera.far = 240.0
	scene.add_child(camera)
	camera.current = true
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	edges.shader = preload("res://shaders/edges.gdshader")
	edges.set_shader_parameter("cloud_cover", _cloud_cover())
	edges.render_priority = 127
	var overlay := MeshInstance3D.new()
	overlay.name = "PixelEdges"
	overlay.mesh = quad
	overlay.material_override = edges
	overlay.extra_cull_margin = 16384.0
	overlay.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	camera.add_child(overlay)

## Picks the render scale. Close framings render near the sprite's own texel
## density so every pixel is a whole, even block; wide framings render at the
## window's full resolution so thin rails and frames survive.
func _choose_scale() -> int:
	var window := Vector2(get_window().size)
	if pixel_mode == "crisp" or (free_cam and free_cam.active and pixel_mode == "auto"):
		return 1 # the free cam's perspective has no one framing width to match
	if pixel_mode == "pixel":
		return maxi(1, roundi(window.y / 360.0))
	var ideal := window.y / view_metres.y / SPRITE_DENSITY
	# Hysteresis keeps the scale from flickering while zooming across a boundary.
	if pixel_scale > 0 and absf(ideal - pixel_scale) < 0.65:
		return pixel_scale
	return clampi(roundi(ideal), 1, 8)

func _resize() -> void:
	shown_width = lerpf(width, minf(width, HALL_WIDTH), smoothstep(0.0, 1.0, clampf(hall + walkway + covered + arcade + colonnade, 0.0, 1.0)))
	shown_width = lerpf(shown_width, minf(shown_width, djdn_cap), smoothstep(0.0, 1.0, djdn_in))
	var window := Vector2(get_window().size)
	var aspect := window.x / maxf(window.y, 1.0)
	# The framing width is for a 16:9 frame: keep that whole frame on any window shape.
	if aspect >= 16.0 / 9.0:
		camera.keep_aspect = Camera3D.KEEP_HEIGHT
		camera.size = shown_width * 9.0 / 16.0
		view_metres = Vector2(camera.size * aspect, camera.size)
	else:
		camera.keep_aspect = Camera3D.KEEP_WIDTH
		camera.size = shown_width
		view_metres = Vector2(shown_width, shown_width / aspect)
	pixel_scale = _choose_scale()
	var size := Vector2i(ceili(window.x / pixel_scale), ceili(window.y / pixel_scale))
	if viewport.size != size:
		viewport.size = size
	# Outlines are one render pixel wide: full strength on chunky pixels, lighter at native resolution.
	edges.set_shader_parameter("strength", 1.0 if pixel_scale > 1 else 0.7)
	_update_labels()

# --- Camera ------------------------------------------------------------------

func _set_zoom(value: float, immediate := false) -> void:
	# Inside the gym the low view only goes out to ARENA_CAP: wider, its frame's lower
	# edge would start under the floor.
	var inside_gym := student != null and arena_for(student.position.x, student.position.z) > 0.5
	var in_chapel := student != null and Chapel.inside(student.position.x, student.position.z)
	var widest := ARENA_CAP if inside_gym else (ChapelInside.CAP if in_chapel else MAX_WIDTH)
	target_width = clampf(value, MIN_WIDTH, widest)
	if immediate:
		width = target_width
		_resize()
	_update_labels()

## How far round the corner the camera should be for a spot: the APS front up to
## the tall block, the canteen view once on the patio or the road's leg past it.
## Past the canteen's tip, and on the strip beside it, it looks north again.
static func leg_for(x: float, z: float) -> float:
	var turn := clampf(smoothstep(16.0, 26.0, x) + smoothstep(4.0, 12.0, z) * smoothstep(12.0, 18.0, x), 0.0, 1.0)
	turn *= (1.0 - Hallway.hall_for(x, z)) * (1.0 - BesideAps.lane_for(x, z))
	return turn * (1.0 - smoothstep(30.0, 34.0, z)) * (1.0 - smoothstep(42.6, 43.8, x)) * (1.0 - ChapelGrounds.over_kerb(x, z))

## How far the camera should turn to face the gym's front: on the east road past the
## canteen's tip (where it looked north) and on the apron in front of the gym.
static func gym_for(x: float, z: float) -> float:
	return smoothstep(38.0, 46.0, z) * smoothstep(34.0, 38.0, x) * (1.0 - Sjh.view_for(x, z)) * (1.0 - Formation.view_for(x, z)) \
			* (1.0 - Sjh.rear_for(x, z)) * (1.0 - CoveredCourt.view_for(x, z))

## The further turn to face the gym's north gable, once past its north-west corner into
## the lane; it hands over to the hall view in the side entrance.
static func gable_for(x: float, z: float) -> float:
	return smoothstep(Gym.FRONT_X, Gym.FRONT_X + 4.0, x) * (1.0 - _side_door_for(z)) * (1.0 - CoveredCourt.view_for(x, z)) 		* smoothstep(38.0, 46.0, z) # only on the gym's side, not north of the court (Sacred Heart)

## 0 in the lane, 1 once through the side entrance (the gable is at z 66.8).
static func _side_door_for(z: float) -> float:
	return smoothstep(Gym.NORTH + Gym.SHIFT - 0.8, Gym.NORTH + Gym.SHIFT, z)

## How far into the gym's inside view: 1 anywhere inside its walls, rising across the
## last 0.8 m in front of a front doorway or the side entrance; 0 elsewhere outside.
## The camera eases towards it, so walking in glides it round.
static func arena_for(x: float, z: float) -> float:
	if Gym.inside(x, z):
		return 1.0
	var p := Gym.gym_local(x, z)
	if p.y >= 0.0 and p.y < 0.8:
		for door in Gym.OPENINGS:
			if absf(p.x - door[0]) < door[1] / 2.0 + 0.3:
				return 1.0 - smoothstep(0.0, 0.8, p.y)
	if p.x > Gym.NORTH - 0.8 and p.x <= Gym.NORTH and absf(p.y - Gym.SIDE_DOOR) < 3.0:
		return _side_door_for(z)
	return 0.0

## Inside the gym, which way to face (see GymInterior.face_for): the student's half of
## the hall, or the stage.
static func face_for(x: float, z: float) -> float:
	var p := Gym.gym_local(x, z)
	return GymInterior.face_for(p.x, p.y)

## 1 with the student up on the gym's stage, stands or balcony (at height level).
static func perch_for(x: float, z: float, level: float) -> float:
	var p := Gym.gym_local(x, z)
	return 1.0 if GymInterior.perched(p.x, p.y, level) else 0.0

## How far the camera should turn to face the chapel's front: on its parking, the ring and the front terrace, inside
## it, and on the west road beside them.
static func chapel_for(x: float, z: float) -> float:
	return ChapelGrounds.front_for(x, z) * (1.0 - Sjh.view_for(x, z)) * (1.0 - Mgn.reach(x, z)) \
		* (1.0 - MiddleRoad.view_for(x, z)) * (1.0 - Pgn.lane_for(x, z)) * (1.0 - Pgn.east_for(x, z)) * (1.0 - Sjh.rear_for(x, z)) \
		* (1.0 - Djdn.view_for(x, z)) * (1.0 - SideGate.view_for(x, z)) * (1.0 - Epiphany.view_for(x, z)) * (1.0 - Rotonda.view_for(x, z))

## Facing the chapel's north side, or its south side, from the lawn there: what the Formation Center's view leaves.
static func chapel_north_for(x: float, z: float) -> float:
	return ChapelGrounds.north_for(x, z) * (1.0 - Formation.view_for(x, z))

static func chapel_south_for(x: float, z: float) -> float:
	return ChapelGrounds.south_for(x, z) * (1.0 - Formation.view_for(x, z))

## Facing the Main Building's front from its drive (east), or east inside it: what the
## boulevard's and the side gate's views leave.
static func djdn_front_for(x: float, z: float) -> float:
	return Djdn.view_for(x, z) * (1.0 - MiddleRoad.view_for(x, z)) * (1.0 - gate_for(x, z))

## Facing the side gate from the flag circle and the walk: what the boulevard's view leaves (it
## keeps the circle's north apron).
static func gate_for(x: float, z: float) -> float:
	return SideGate.view_for(x, z) * (1.0 - MiddleRoad.view_for(x, z))

## The MGN view (facing west from the west road) yields to the middle road's.
static func mgn_for(x: float, z: float) -> float:
	return Mgn.view_for(x, z) * (1.0 - MiddleRoad.view_for(x, z)) * (1.0 - Sjh.rear_for(x, z)) * (1.0 - Djdn.view_for(x, z)) * (1.0 - SideGate.view_for(x, z)) 		* (1.0 - Epiphany.view_for(x, z)) * (1.0 - Rotonda.view_for(x, z))

func _snap_follow() -> void:
	follow = Vector2(student.position.x - 0.15, student.position.z)
	leg = leg_for(student.position.x, student.position.z)
	chapel = chapel_for(student.position.x, student.position.z)
	chapel_north = chapel_north_for(student.position.x, student.position.z)
	aps_cut = _aps_cut_for()
	gym = gym_for(student.position.x, student.position.z)
	gable = gable_for(student.position.x, student.position.z)
	arena = arena_for(student.position.x, student.position.z)
	nave = 1.0 if Chapel.inside(student.position.x, student.position.z) else 0.0
	nave_room = ChapelInside.room_for(student.position.x, student.position.z, orbit)
	face = face_for(student.position.x, student.position.z)
	perch = perch_for(student.position.x, student.position.z, student.level())
	hall = Hallway.hall_for(student.position.x, student.position.z)
	sjh = Sjh.view_for(student.position.x, student.position.z)
	mgn = mgn_for(student.position.x, student.position.z)
	pgn_east = Pgn.east_for(student.position.x, student.position.z)
	formation = Formation.view_for(student.position.x, student.position.z)
	_count_formation_turns(true)
	court = CoveredCourt.view_for(student.position.x, student.position.z)
	var in_lane := BesideAps.lane_for(student.position.x, student.position.z)
	lane_east = in_lane * BesideAps.lane_east_for(student.position.x, student.position.z)
	lane_west = in_lane - lane_east
	south_walk = chapel_south_for(student.position.x, student.position.z)
	var on_middle := MiddleRoad.view_for(student.position.x, student.position.z)
	middle = on_middle * MiddleRoad.south_for(student.position.z)
	middle_north = on_middle - middle
	walkway = Sjh.walkway_for(student.position.x, student.position.z)
	covered = MiddleRoad.covered_for(student.position.x, student.position.z)
	arcade = StudentCenter.covered_for(student.position.x, student.position.z)
	djdn_front = djdn_front_for(student.position.x, student.position.z)
	djdn_in = Djdn.inside_for(student.position.x, student.position.z)
	djdn_cap = Djdn.width_cap(student.position.x, student.position.z)
	gate_view = gate_for(student.position.x, student.position.z)
	colonnade = SideGate.colonnade_for(student.position.x, student.position.z)
	epi_west = Epiphany.west_for(student.position.x, student.position.z)
	epiphany = Epiphany.view_for(student.position.x, student.position.z)
	rotonda = Rotonda.view_for(student.position.x, student.position.z) * (1.0 - SideGate.view_for(student.position.x, student.position.z))

## The camera's turn about the vertical: 0 looks north at APS, -90° east at the
## canteen or the chapel (their views never overlap: one is east of x 12, one west of -18),
## -180° south at the gym's gable from the lane or down its hall from inside, and
## -180° south at St. Joseph Hall (it takes over from the chapel and gym views), and
## -270° west at MGN from the west road (it takes over from the chapel view; at the
## corner it hands a quarter turn on to SJH's), and on the boulevard -180° south at the
## Main Building's side or 0° north at PGN's (crossing the median it glides round through east).
func _yaw() -> float:
	return orbit - PI / 2.0 * _turns()

## The camera's turn in quarter turns (SJH's and the boulevard's south half turns count
## two, MGN's three; the boulevard's north view adds none); the controls use it too.
func _turns() -> float:
	return leg + chapel + 2.0 * chapel_north + gym + gable + arena * face + 2.0 * sjh + 3.0 * mgn + 2.0 * middle - pgn_east + _formation_turns * formation + court + lane_east - lane_west + djdn_front + SideGate.GATE_TURNS * gate_view - epi_west

## The Formation Center's front is three quarter turns on from the APS front, or one back: the same picture, so the
## count can change over while the view is all its own, to whichever way out is near. It then turns the short way.
func _count_formation_turns(anew := false) -> void:
	if anew or formation > 0.9995 or formation < 0.0005:
		var z := student.position.z
		_formation_turns = -1.0 if z > (56.0 if _formation_turns < 0.0 else 62.0) else 3.0

## The turn the controls use: the camera's, except that on the boulevard the side it faces
## stays the one it faced when the current direction was pressed, until it is let go or
## changed. Holding S from PGN's side then walks straight across to the Main Building's,
## although the camera turns round to face that side on the way. The gym does the same at its doors
## and across the hall's middle line, where the camera swings half way round, and so does stepping over the kerb
## between the APS road and the chapel's lawn.
func _control_turns(direction: Vector2) -> float:
	var on_lawn := ChapelGrounds.north_for(student.position.x, student.position.z) > 0.5
	if direction == Vector2.ZERO or direction != _control_direction:
		_control_kept = NAN
	elif on_lawn != _control_on_lawn and is_nan(_control_kept) and chapel + leg + formation < 0.5:
		_control_kept = 0.0 if on_lawn else 2.0
	_control_on_lawn = on_lawn
	var in_hall := gable + arena * face
	if direction == Vector2.ZERO or direction != _control_direction:
		_control_hall_kept = false
	_control_hall_kept = _control_hall_kept or arena > 0.01
	if not _control_hall_kept or direction == Vector2.ZERO or direction != _control_direction:
		_control_hall = in_hall
	var on_middle := middle + middle_north
	var on_lane := lane_east + lane_west
	var pressed := direction == Vector2.ZERO or direction != _control_direction
	if pressed or on_middle < 0.01:
		_control_south = middle / on_middle if on_middle > 0.01 else 0.0
	# The same in the lane behind the canteen, where the camera turns right round crossing it.
	if pressed or on_lane < 0.01:
		_control_lane_east = lane_east / on_lane if on_lane > 0.01 else 0.0
	_control_direction = direction
	if not is_nan(_control_kept):
		return _control_kept
	return _turns() - in_hall + _control_hall - 2.0 * middle + 2.0 * on_middle * _control_south - lane_east + lane_west \
		+ on_lane * (2.0 * _control_lane_east - 1.0)

func _update_camera(delta: float) -> void:
	var was_inside := hall + walkway + covered + arcade + djdn_in + djdn_cap * 0.01 + colonnade
	hall = lerpf(hall, Hallway.hall_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.5))
	walkway = lerpf(walkway, Sjh.walkway_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.5))
	covered = lerpf(covered, MiddleRoad.covered_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.5))
	arcade = lerpf(arcade, StudentCenter.covered_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.5))
	djdn_in = lerpf(djdn_in, Djdn.inside_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.5))
	djdn_cap = lerpf(djdn_cap, Djdn.width_cap(student.position.x, student.position.z), 1.0 - exp(-delta * 3.0))
	colonnade = lerpf(colonnade, SideGate.colonnade_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.5))
	if absf(hall + walkway + covered + arcade + djdn_in + djdn_cap * 0.01 + colonnade - was_inside) > 0.0005 or absf(width - target_width) > 0.001:
		if absf(width - target_width) > 0.001:
			width = lerpf(width, target_width, 1.0 - exp(-delta * 10.0))
			if absf(width - target_width) < 0.02:
				width = target_width
		_resize()
	follow = follow.lerp(Vector2(student.position.x - 0.15, student.position.z), 1.0 - exp(-delta * 4.0))
	leg = lerpf(leg, leg_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.0))
	chapel = lerpf(chapel, chapel_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.0))
	chapel_north = lerpf(chapel_north, chapel_north_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.0))
	gym = lerpf(gym, gym_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.0))
	gable = lerpf(gable, gable_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.0))
	arena = lerpf(arena, arena_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.0))
	perch = lerpf(perch, perch_for(student.position.x, student.position.z, student.level()), 1.0 - exp(-delta * 3.0))
	nave_room = lerpf(nave_room, ChapelInside.room_for(student.position.x, student.position.z, orbit), 1.0 - exp(-delta * 3.0))
	face = lerpf(face, face_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.0))
	sjh = lerpf(sjh, Sjh.view_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.0))
	mgn = lerpf(mgn, mgn_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.0))
	pgn_east = lerpf(pgn_east, Pgn.east_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.0))
	formation = lerpf(formation, Formation.view_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.0))
	_count_formation_turns()
	court = lerpf(court, CoveredCourt.view_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.0))
	djdn_front = lerpf(djdn_front, djdn_front_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.0))
	gate_view = lerpf(gate_view, gate_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.0))
	epi_west = lerpf(epi_west, Epiphany.west_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.0))
	epiphany = lerpf(epiphany, Epiphany.view_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.0))
	rotonda = lerpf(rotonda, Rotonda.view_for(student.position.x, student.position.z) * (1.0 - SideGate.view_for(student.position.x, student.position.z)), 1.0 - exp(-delta * 3.0))
	var lane_now := BesideAps.lane_for(student.position.x, student.position.z)
	var east_now := lane_now * BesideAps.lane_east_for(student.position.x, student.position.z)
	lane_east = lerpf(lane_east, east_now, 1.0 - exp(-delta * 3.0))
	lane_west = lerpf(lane_west, lane_now - east_now, 1.0 - exp(-delta * 3.0))
	south_walk = lerpf(south_walk, chapel_south_for(student.position.x, student.position.z), 1.0 - exp(-delta * 3.0))
	var on_middle := MiddleRoad.view_for(student.position.x, student.position.z)
	var south := on_middle * MiddleRoad.south_for(student.position.z)
	middle = lerpf(middle, south, 1.0 - exp(-delta * 3.0))
	middle_north = lerpf(middle_north, on_middle - south, 1.0 - exp(-delta * 3.0))
	var wide := clampf((width - 22.0) / 34.0, 0.0, 1.0)
	var campus := clampf((width - 56.0) / 42.0, 0.0, 1.0)
	var close := clampf((22.0 - width) / 14.0, 0.0, 1.0)
	# Along the APS front the camera slides in x; along the canteen and the chapel in z.
	# Each view frames its building's face, or stays ahead of a student who walks
	# away from it (down the lawn path, along the strip, onto the west road).
	var front := lerpf(lerpf(follow.x, 5.5 + follow.x * 0.1, wide), -8.0, campus)
	var side := lerpf(lerpf(follow.y, 12.6, wide), 12.0, campus)
	var aisle := lerpf(lerpf(follow.y, 59.5, wide), 59.5, campus)
	var depth := maxf(0.0, follow.y - 5.3)
	var reach := minf(Chapel.FACE_X, follow.x + 6.0)
	# Move in whole render pixels so facade and shadow edges do not crawl.
	var pixel := view_metres.x / float(viewport.size.x) / cos(orbit)
	front = roundf(front / pixel) * pixel
	side = roundf(side / pixel) * pixel
	aisle = roundf(aisle / pixel) * pixel
	var target_y := lerpf(lerpf(lerpf(3.65, 8.4, wide), 10.0, campus), 1.05, close)
	var distance := lerpf(lerpf(23.0, 60.0, wide), 90.0, campus)
	var lift := lerpf(lerpf(3.15, width * 0.24, wide), 1.4, close)
	lift = lerpf(lift, maxf(lift, distance * tan(deg_to_rad(MIDDLE_PITCH))), clampf(middle + middle_north, 0.0, 1.0))
	# On the chapel's lawns too, over the parked cars and the kerbs; and zoomed far out from the APS road, over its roof.
	lift = lerpf(lift, maxf(lift, distance * tan(deg_to_rad(LAWN_PITCH))), clampf(south_walk + chapel_north, 0.0, 1.0))
	var over_roof := smoothstep(APS_CUT_WIDTH, APS_CUT_WIDTH + 10.0, width) * _on_aps_road(follow.x, follow.y)
	lift = lerpf(lift, maxf(lift, distance * tan(deg_to_rad(ROOF_PITCH))), over_roof)
	# Facing the gym it frames the front (sliding in z), or from the lane the north
	# gable (sliding in x); close up it frames the student's own depth on the road.
	var gym_face := minf(lerpf(Gym.FRONT_X, follow.x, close), follow.x + 18.0)
	var gym_side := lerpf(lerpf(follow.y, clampf(follow.y, 88.0, 112.0), wide), GYM_MIDDLE.y, campus)
	var gable_x := roundf(lerpf(follow.x, GYM_MIDDLE.x, wide) / pixel) * pixel
	var gable_z := lerpf(Gym.NORTH + Gym.SHIFT, follow.y, close)
	gym_side = roundf(gym_side / pixel) * pixel
	var gym_focus := Vector3(gym_face, target_y, gym_side).lerp(Vector3(gable_x, target_y, gable_z), gable)
	# Inside the gym it is a low 2.5D view on the student, turned to their half of the
	# hall's stand or to the stage (face); up on the stage or the stands it closes in.
	var arena_x := roundf(follow.x / pixel) * pixel
	var arena_z := roundf(follow.y / pixel) * pixel
	gym_focus = gym_focus.lerp(Vector3(arena_x, student.position.y + 1.0, arena_z), arena)
	var inside_distance := lerpf(ARENA_DISTANCE, PERCH_DISTANCE, perch)
	var inside_lift := lerpf(ARENA_DISTANCE * tan(deg_to_rad(ARENA_PITCH)), PERCH_DISTANCE * tan(deg_to_rad(PERCH_PITCH)), perch)
	distance = lerpf(distance, inside_distance, arena)
	lift = lerpf(lift, inside_lift, arena)
	# In the chapel's hall it looks down on the student, facing the altar, the roof cut away.
	var nave_focus := Vector3(arena_x, student.position.y + 1.0, arena_z)
	distance = lerpf(distance, ChapelInside.DISTANCE, nave)
	lift = lerpf(lift, ChapelInside.DISTANCE * tan(deg_to_rad(ChapelInside.PITCH)), nave)
	# Facing SJH it frames the front (sliding along it); wide, it centres on the building.
	var along := Sjh.local(follow.x, follow.y).x
	along = lerpf(lerpf(along, along * 0.4, wide), 0.0, campus)
	# Close up it stands far enough behind the student for the frame's lower edge (kept 0.5 over the ground
	# at the camera, below) to pass under their feet, out on the road between the parked cars too.
	var sjh_y := lerpf(target_y, target_y + 4.0, wide)
	var sjh_ahead := maxf(0.0, distance - (0.5 + view_metres.y * 0.1) * distance / lift)
	var sjh_face := Sjh.world(along, maxf(0.5, Sjh.local(follow.x, follow.y).y - sjh_ahead))
	var sjh_focus := Vector3(sjh_face.x, sjh_y, sjh_face.y)
	# Facing MGN it frames the long block's corridor front (sliding along it); wide, it
	# centres on the building; close up it frames the student's own depth on the road.
	var mgn_at := Mgn.local(follow.x, follow.y)
	var mgn_along := lerpf(lerpf(mgn_at.x, 6.0, wide), 5.0, campus)
	var mgn_face := Mgn.world(mgn_along, lerpf(0.0, mgn_at.y, close))
	var mgn_focus := Vector3(mgn_face.x, lerpf(target_y, target_y + 3.0, wide), roundf(mgn_face.y / pixel) * pixel)
	# Facing across the boulevard at the student's side it slides along it with them; wide,
	# it frames that side's walks and covered walkway.
	var middle_x := roundf(follow.x / pixel) * pixel
	var middle_z := lerpf(lerpf(follow.y, MiddleRoad.LANE_S.x + 1.0, wide), MiddleRoad.WALK_S.x, campus)
	var middle_focus := Vector3(middle_x, lerpf(target_y, target_y + 2.0, wide), roundf(middle_z / pixel) * pixel)
	var north_z := lerpf(lerpf(follow.y, MiddleRoad.LANE_N.y - 1.0, wide), MiddleRoad.WALK_N.y, campus)
	var north_focus := Vector3(middle_x, lerpf(target_y, target_y + 2.0, wide), roundf(north_z / pixel) * pixel)
	# Facing PGN's east face it frames that face (sliding along it); close up, the student's
	# own depth on the road.
	var pgn_focus := Vector3(lerpf(Pgn.EAST, follow.x, close), lerpf(target_y, target_y + 3.0, wide), roundf(follow.y / pixel) * pixel)
	# Facing the Formation Center it frames the front (sliding along it); wide, it centres on
	# the building; close up it frames the student's own depth on the drop-off.
	var formation_z := lerpf(lerpf(follow.y, 56.5, wide), 56.5, campus)
	var formation_focus := Vector3(lerpf(Formation.FRONT_X, follow.x, close), lerpf(target_y, target_y + 3.0, wide), roundf(formation_z / pixel) * pixel)
	# Down the Covered Court it frames the student's own depth across it.
	var court_focus := Vector3(roundf(follow.x / pixel) * pixel, target_y, roundf(follow.y / pixel) * pixel)
	# In the lane behind the canteen it frames the face across from the student's side (sliding
	# along it); close up, their own depth in the lane.
	var lane_z := roundf(follow.y / pixel) * pixel
	var lane_y := lerpf(target_y, target_y + 3.0, wide)
	var sh_focus := Vector3(lerpf(BesideAps.east_side(follow.y), follow.x, close), lane_y, lane_z)
	var aps_back_focus := Vector3(lerpf(BesideAps.west_side(follow.y), follow.x, close), lane_y, lane_z)
	# Facing the Main Building's front it frames the front (sliding along it), or close up a
	# student out on the drive at their own depth.
	var djdn_x := minf(lerpf(Djdn.FRONT, follow.x, close), follow.x + 14.0)
	var djdn_focus := Vector3(roundf(djdn_x / pixel) * pixel, lerpf(target_y, target_y + 2.5, wide), roundf(follow.y / pixel) * pixel)
	# Facing the chapel's north side it frames the lawn ahead of the student, as facing APS or its south side.
	var lawn_focus := Vector3(roundf(follow.x / pixel) * pixel, target_y, roundf((follow.y + 5.3) / pixel) * pixel)
	var focus := Vector3(front, target_y, depth) * (1.0 - leg - chapel - chapel_north - gym - sjh - mgn - middle - middle_north - pgn_east - formation - court - lane_east - lane_west - djdn_front - gate_view - epi_west)
	focus += Vector3(CANTEEN_FACE_X, target_y, side) * leg + Vector3(reach, target_y, aisle).lerp(nave_focus, nave) * chapel + lawn_focus * chapel_north + gym_focus * gym
	focus += sjh_focus * sjh + mgn_focus * mgn + middle_focus * middle + north_focus * middle_north + pgn_focus * pgn_east + formation_focus * formation + court_focus * court
	focus += sh_focus * lane_east + aps_back_focus * lane_west + djdn_focus * djdn_front
	# Facing the side gate it frames the student at their own depth on the walk or the circle.
	var gate_focus := Vector3(roundf(follow.x / pixel) * pixel, lerpf(target_y, target_y + 2.5, wide), roundf(follow.y / pixel) * pixel)
	focus += gate_focus * gate_view
	# Facing the Sto. Rosario Gate it frames the road ahead of the student; wide, the gate itself.
	var epi_x := lerpf(lerpf(follow.x - 5.3, Epiphany.WEST + 9.0, wide), Epiphany.WEST + 14.0, campus)
	var epi_focus := Vector3(roundf(epi_x / pixel) * pixel, lerpf(target_y, target_y + 1.0, wide), roundf(follow.y / pixel) * pixel)
	focus += epi_focus * epi_west
	# Every framing, the wide ones too, keeps the student in the middle across the screen:
	# the focus slides sideways onto them and keeps the depth its view frames.
	var yaw := _yaw()
	var across := Vector2(cos(yaw), -sin(yaw))
	var flat := Vector2(focus.x, focus.z)
	flat += across * (roundf(follow.dot(across) / pixel) * pixel - flat.dot(across))
	focus.x = flat.x
	focus.z = flat.y
	# Inside a covered corridor (the APS hallway, SJH's walkway, the boulevard's covered
	# walkways, the Student Center): glide in close and look a little down along it. Each
	# gives the corridor's middle, how far in front of it the cut goes, and its ceiling.
	var inside_weight := clampf(hall + walkway + covered + arcade + djdn_in + colonnade, 0.0, 1.0)
	var inside := smoothstep(0.0, 1.0, inside_weight)
	var corridor := Vector3(roundf(follow.x / pixel) * pixel, 1.35, -1.9)
	var cut_offset := Hallway.CUT_Z + 1.9
	var ceiling := Hallway.CEILING
	var band_back := 0.4
	if walkway > hall:
		var middle := Sjh.world(Sjh.local(follow.x, follow.y).x, Sjh.WALL_Z / 2.0)
		corridor = Vector3(middle.x, Sjh.WALK_Y + 1.35, middle.y)
		cut_offset = Sjh.CUT_OFFSET + Sjh.WALL_Z / 2.0 + 1.8
		ceiling = Sjh.CEILING
	if covered + arcade > maxf(hall, walkway):
		# Through an opening from the boulevard's south walkway into the Student Center the
		# two blend by their weights, so the corridor glides across rather than jumping.
		var share := arcade / (covered + arcade)
		var walk_z := lerpf(MiddleRoad.covered_middle(follow.y), StudentCenter.MIDDLE, share)
		corridor = Vector3(roundf(follow.x / pixel) * pixel, lerpf(MiddleRoad.WALK_Y, StudentCenter.FLOOR_Y, share) + 1.35, walk_z)
		cut_offset = lerpf(MiddleRoad.CUT_OFFSET, StudentCenter.CUT_OFFSET, share)
		ceiling = lerpf(MiddleRoad.CEILING, StudentCenter.CEILING, share)
		band_back = lerpf(band_back, StudentCenter.BAND_BACK, share)
	if djdn_in > maxf(maxf(hall, walkway), covered + arcade):
		# Inside the Main Building, facing east: the corridor is the student's own spot (the lobby
		# and the courtyard are wide, not a corridor), the cut CUT_AHEAD in front of them but never
		# short of the front wall's inside face, the band's top over the galleries' roofs.
		corridor = Vector3(roundf(follow.x / pixel) * pixel, student.level() + Djdn.focus_lift(shown_width), roundf(follow.y / pixel) * pixel)
		cut_offset = Djdn.cut_ahead(follow.x, follow.y)
		ceiling = maxf(Djdn.CEILING_BAND, student.level() + Djdn.CEILING_BAND - Djdn.YARD_Y)
		band_back = Djdn.BAND_BACK
	if colonnade > maxf(maxf(hall, walkway), maxf(covered + arcade, djdn_in)):
		# Under the side gate's colonnade, facing the fence across it: its middle line level with
		# the student, the near plane at its inner row of pillars, its slatted ceiling as the band's top.
		var middle_at := SideGate.colonnade_middle(follow.x, follow.y)
		corridor = Vector3(roundf(middle_at.x / pixel) * pixel, SideGate.GATE_Y + 1.35, roundf(middle_at.y / pixel) * pixel)
		cut_offset = SideGate.COL_CUT
		ceiling = SideGate.COL_CEILING
		band_back = SideGate.COL_BAND
	focus = focus.lerp(corridor, inside)
	# (Close views of the side gate step back past the circle's palms: orthographic, it looks the same.)
	if gate_view > 0.0 and distance < SideGate.GATE_BACK:
		var step_back := lerpf(1.0, SideGate.GATE_BACK / distance, gate_view * (1.0 - inside))
		distance *= step_back
		lift *= step_back
	distance = lerpf(distance, 20.0, inside)
	lift = lerpf(lift, 5.0, inside)
	var toward := Vector3(sin(yaw), 0.0, cos(yaw))
	camera.position = focus + Vector3(sin(yaw) * distance, lift, cos(yaw) * distance)
	camera.look_at(focus)
	# The cutaway: the near plane sweeps in from the camera to just behind the front
	# piers or railing, so the road, the lawn and the piers fall away and the corridor stays.
	var forward := -camera.global_basis.z
	var cut := corridor + toward * absf(cut_offset)
	var cut_depth := (Vector3(cut.x, focus.y, cut.z) - camera.position).dot(forward)
	camera.near = maxf(0.1, cut_depth * inside)
	var inside_near := camera.near
	# Facing St. Joseph Hall the camera stands north of the chapel: everything north of
	# the parking (the chapel, its trees) is cut away the same way as it turns round.
	if sjh > 0.0:
		var parking_edge := (Vector3(focus.x, focus.y, Sjh.PARKING.position.y - 0.6) - camera.position).dot(forward)
		camera.near = maxf(camera.near, parking_edge * smoothstep(0.0, 1.0, sjh))
	# On the walk along the chapel's south side, facing north at it, the camera stands over
	# the road and SJH: everything past the road (SJH and its row of cars) is cut away, so
	# the cars nosed in to the grass stay in front, as in the photos. It fades out as the
	# chapel's or the gym's view takes over at either end.
	var facing_north := clampf(1.0 - leg - chapel - chapel_north - gym - sjh - mgn - middle - middle_north - pgn_east - formation - court - lane_east - lane_west - djdn_front - gate_view - epi_west, 0.0, 1.0)
	if south_walk * facing_north > 0.0:
		# (through the ground line, as the plane leans with the camera: then nothing of the
		# front row's cars stands above it)
		var road_edge := (Vector3(focus.x, 0.0, Sjh.FRONT_ROW.position.y - 0.5) - camera.position).dot(forward)
		camera.near = maxf(camera.near, road_edge * smoothstep(0.0, 1.0, south_walk * facing_north))
	# Facing the chapel's front it stands over PGN, MGN and the boulevard, facing its north side over APS: all beyond
	# the road between is cut away. On the APS road, facing APS, it stands over the chapel's lawn: the lawn from
	# APS_CUT on, the chapel with it, is cut away (not zoomed far out: then the student is seen over the roof).
	if chapel > 0.0:
		var west_kerb := (Vector3(ChapelGrounds.FRONT_CUT, 0.0, focus.z) - camera.position).dot(forward)
		camera.near = maxf(camera.near, west_kerb * smoothstep(0.0, 1.0, chapel) * (1.0 - nave))
	# In one of the chapel's side rooms the hall stands before it: all up to the room is cut away.
	if nave_room * nave > 0.0:
		# (through the foot of the hall's last pillar on that side, but never through the student, head to foot)
		var pillar := Chapel.to_world(Vector2(ChapelInside.ROOM_CUT, 7.0 * signf(student.position.z - Chapel.ORIGIN.y)))
		var room_edge := minf((Vector3(pillar.x, Chapel.FLOOR, pillar.y) - camera.position).dot(forward), (student.position + Vector3(0, 1.83, 0) - camera.position).dot(forward) - 0.3)
		camera.near = maxf(camera.near, room_edge * smoothstep(0.0, 1.0, nave_room * nave))
	if chapel_north > 0.0:
		var aps_kerb := (Vector3(focus.x, 0.0, ChapelGrounds.north_cut(follow.x)) - camera.position).dot(forward)
		camera.near = maxf(camera.near, aps_kerb * smoothstep(0.0, 1.0, chapel_north))
	if aps_cut * facing_north > 0.0:
		var lawn_line := (Vector3(focus.x, 0.0, ChapelGrounds.APS_CUT) - camera.position).dot(forward)
		camera.near = maxf(camera.near, lawn_line * aps_cut * smoothstep(0.0, 1.0, facing_north))
	# Behind SJH, facing north at its back, it stands over the perimeter wall and the trees
	# along it: everything past the lane's far kerb is cut away (through the ground line), but
	# never the back itself: turned and pitched, the top corners of the part in frame can
	# stand nearer than the kerb.
	var rear := Sjh.rear_for(follow.x, follow.y) * facing_north
	if rear > 0.0:
		var kerb := Sjh.world(Sjh.local(follow.x, follow.y).x, Sjh.LANE_EDGE)
		var kerb_edge := (Vector3(focus.x, 0.0, kerb.y) - camera.position).dot(forward)
		var rear_along := Sjh.local(focus.x, focus.z).x
		var half := view_metres.x / 2.0 / cos(orbit) + 1.0
		var top := minf(Sjh.ROOF + 0.7, focus.y + view_metres.y)
		for end in [clampf(rear_along - half, -Sjh.HALF, Sjh.HALF), clampf(rear_along + half, -Sjh.HALF, Sjh.HALF)]:
			var corner := Sjh.world(end, Sjh.BACK - 1.0)
			kerb_edge = minf(kerb_edge, (Vector3(corner.x, top, corner.y) - camera.position).dot(forward) - 0.5)
		camera.near = maxf(camera.near, kerb_edge * smoothstep(0.0, 1.0, rear))
	# Facing MGN it stands over the chapel lawn: everything east of the west road (the
	# lawn's trees, the chapel) is cut away.
	if mgn > 0.0:
		var lawn_edge := (Vector3(Mgn.CUT_X, focus.y, focus.z) - camera.position).dot(forward)
		camera.near = maxf(camera.near, lawn_edge * smoothstep(0.0, 1.0, mgn))
	# Facing PGN's east face it stands over the corner garden: everything east of the west
	# road's middle (the bamboo, the chapel lawn's trees) is cut away.
	if pgn_east > 0.0:
		var garden_edge := (Vector3(Pgn.CUT_X, focus.y, focus.z) - camera.position).dot(forward)
		camera.near = maxf(camera.near, garden_edge * smoothstep(0.0, 1.0, pgn_east))

	# Facing the Formation Center it stands over the east road: everything east of it (the
	# Covered Court's plot, the gym) is cut away.
	if formation > 0.0:
		var court_edge := (Vector3(Formation.CUT_X, focus.y, focus.z) - camera.position).dot(forward)
		camera.near = maxf(camera.near, court_edge * smoothstep(0.0, 1.0, formation))

	# Facing the gym's front from beside Aero Hall it would stand inside SJH: everything west
	# of SJH's east face is cut away (only out past the road's end, not on the road).
	# (Not inside the gym: facing the stage the same line took the floor before the student away.)
	if gym > 0.0 and Aero.cut_for(follow.y) > 0.0:
		var sjh_edge := (Vector3(Aero.CUT_X, focus.y, focus.z) - camera.position).dot(forward)
		camera.near = maxf(camera.near, sjh_edge * smoothstep(0.0, 1.0, gym) * Aero.cut_for(follow.y) * (1.0 - arena))

	# Facing south at the gym from the lane (or inside it), the camera stands over the
	# Covered Court: its roof and columns, north of the lane, are cut away. (Only at the gym: the
	# boulevard's south view stands on this line too, and it sliced the hedge along PGN's lane.)
	if gym > 0.0 and forward.z > 0.3 and focus.z > CoveredCourt.CUT_Z and camera.position.z < CoveredCourt.CUT_Z:
		var court_edge := (Vector3(focus.x, focus.y, CoveredCourt.CUT_Z) - camera.position).dot(forward)
		camera.near = maxf(camera.near, court_edge * smoothstep(0.0, 1.0, gym))
	# In the lane behind the canteen, facing Sacred Heart the camera stands inside APS, facing
	# APS's back inside Sacred Heart: everything behind the student's side of the lane is cut away.
	if lane_east > 0.0:
		var aps_edge := (Vector3(BesideAps.west_side(follow.y) + 2.7, focus.y, focus.z) - camera.position).dot(forward)
		camera.near = maxf(camera.near, aps_edge * smoothstep(0.0, 1.0, lane_east))
	if lane_west > 0.0:
		var sh_edge := (Vector3(BesideAps.east_side(follow.y) - 1.0, focus.y, focus.z) - camera.position).dot(forward)
		camera.near = maxf(camera.near, sh_edge * smoothstep(0.0, 1.0, lane_west))
	# In Sacred Heart's square and its covered walkway, facing north, the camera stands over
	# the Covered Court: everything south of the fence along it is cut away.
	var square_cut := SacredHeart.court_cut_for(follow.x, follow.y) * facing_north
	if square_cut > 0.0:
		var fence_edge := (Vector3(focus.x, focus.y, SacredHeart.FENCE_Z + 0.3) - camera.position).dot(forward)
		camera.near = maxf(camera.near, fence_edge * smoothstep(0.0, 1.0, square_cut))
	# Facing east down the Covered Court (its roof fades) the camera stands over the parking
	# lane's trees and the pergola: everything west of the court's front (its gable too) is cut away.
	if court > 0.0 and forward.x > 0.3 and camera.position.x < CoveredCourt.SHED.position.x:
		var west_edge := (Vector3(CoveredCourt.SHED.position.x + 0.3, focus.y, focus.z) - camera.position).dot(forward)
		camera.near = maxf(camera.near, west_edge * smoothstep(0.0, 1.0, court))
	# Facing south across the boulevard the camera stands over PGN's plot: everything
	# north of it (the APS wing, the corner garden) is cut away. Facing north it stands
	# over the Main Building and MGN: everything south of their faces is cut away.
	# Facing the Main Building's front from the drive it stands over the flag circle and its
	# palms: everything west of the drive is cut away (through the ground line, as the plane
	# leans with the camera, so a student at the drive's kerb keeps their head).
	if djdn_front > 0.0:
		var drive_edge := (Vector3(Djdn.CUT_X, 0.0, focus.z) - camera.position).dot(forward)
		camera.near = maxf(camera.near, drive_edge * smoothstep(0.0, 1.0, djdn_front))
	# Facing the side gate it stands over the boulevard and the Student Center: everything past the
	# flag circle and its palms (SideGate.CUT_LZ from the fence, through the ground line) is cut
	# away. (The walk's palms and trees stay whole: cut through, their crowns would float.)
	if gate_view > 0.0:
		var cut_at := SideGate.fence_world(SideGate.fence_local(follow.x, follow.y).x, SideGate.CUT_LZ)
		var gate_edge := (Vector3(cut_at.x, 0.0, cut_at.y) - camera.position).dot(forward)
		camera.near = maxf(camera.near, gate_edge * smoothstep(0.0, 1.0, gate_view))
	# Along the Epiphany, facing north, it stands over the south lawn, the trees and the fence:
	# everything nearer than Epiphany.cut_z (through the ground line) is cut away.
	var epi_cut := epiphany * facing_north
	if epi_cut > 0.0:
		var line_z := Epiphany.cut_z(follow.x, follow.y)
		var south_edge := (Vector3(focus.x, 0.0, line_z) - camera.position).dot(forward)
		camera.near = maxf(camera.near, south_edge * smoothstep(0.0, 1.0, epi_cut))
	# On Rotonda 2's drive, facing north at the fountain and SFJ, it stands over the side gate's
	# lawns and colonnade: everything past the drive's rim is cut away the same way.
	var rot_cut := rotonda * facing_north
	if rot_cut > 0.0:
		var rim_edge := (Vector3(focus.x, 0.0, Rotonda.cut_z(follow.x, follow.y)) - camera.position).dot(forward)
		camera.near = maxf(camera.near, rim_edge * smoothstep(0.0, 1.0, rot_cut))
	# On the boulevard, both ways: through the ground line, as the plane leans with the camera (then
	# nothing behind it stands above it), and moved in by what the view's turn swings it out at the
	# frame's side, so it never slices the building behind the camera into the corner of the view.
	var swing := minf(absf(sin(yaw)) * view_metres.x / 2.0, MIDDLE_SWING)
	if middle > 0.0:
		var north_edge := (Vector3(focus.x, 0.0, MIDDLE_CUT_Z + swing) - camera.position).dot(forward)
		camera.near = maxf(camera.near, north_edge * smoothstep(0.0, 1.0, middle))
	if middle_north > 0.0:
		# (at the fountain nearer in: the side gate's circle comes up to the boulevard's south walk)
		var south_edge := (Vector3(focus.x, 0.0, MiddleRoad.FACE_S - 0.2 - swing - 2.6 * MiddleRoad.west_end(focus.x)) - camera.position).dot(forward)
		camera.near = maxf(camera.near, south_edge * smoothstep(0.0, 1.0, middle_north))
	# Every framing keeps the student in the middle top to bottom too: the camera moves
	# straight up or down the screen onto their middle (in whole render pixels; the cuts
	# stay put). Not in a cutaway, which frames its corridor. Zoomed far out it stops where
	# the frame's lower edge would start under the ground (that shows as an empty band, and
	# stepping the camera back to avoid it puts things behind it into the view), so there the
	# student sits a little low.
	var up := camera.global_basis.y
	var middle_of := Vector3(follow.x, student.position.y + 0.9, follow.y)
	var onto := (middle_of - camera.position).dot(up)
	var lowest := (0.5 - camera.position.y + up.y * view_metres.y / 2.0) / up.y
	onto = maxf(onto, lowest)
	# In the gym's hall the frame's lower edge lies on the floor some way in front of the student (the
	# hall's near side is cut away there), so the far stand, its windows and the roof fill the view.
	var in_hall := arena * (1.0 - perch)
	if in_hall > 0.001:
		var near_floor := Vector3(follow.x, student.position.y, follow.y) + toward * arena_floor(view_metres.y)
		onto = lerpf(onto, maxf(onto, (near_floor - camera.position).dot(up) + view_metres.y / 2.0), in_hall)
	# In the chapel it lies on the terrace before the glass (in a side room on that room's edge), or as far
	# under the student as FRAME_FEET: so the altar and the vaults over it fill the view.
	if nave > 0.0:
		var edge_x := Chapel.ORIGIN.x + lerpf(ChapelInside.FRAME_FROM, ChapelInside.ROOM_CUT, smoothstep(0.0, 1.0, nave_room))
		var sill := (Vector3(edge_x, Chapel.FLOOR, follow.y) - camera.position).dot(up)
		var feet := (Vector3(follow.x, student.position.y, follow.y) - camera.position).dot(up)
		var low := minf(maxf(sill, feet - ChapelInside.FRAME_FEET * view_metres.y), feet - ChapelInside.FRAME_LEAST * view_metres.y)
		onto = lerpf(onto, low + view_metres.y / 2.0, nave)
	onto = roundf(onto / pixel) * pixel * (1.0 - inside)
	camera.position += up * onto
	# Those cuts take the near ground away too; zoomed out, the frame would reach past the
	# cut's edge and show an empty band at the bottom. Raise the frame (straight up the
	# screen, so the cut stays where it is) until the edge sits on its bottom.
	if camera.near > inside_near + 0.01:
		var level := Vector3(forward.x, 0.0, forward.z).normalized()
		# (On the boulevard the edge's line is taken over the hedges and benches it runs through.)
		var below := lerpf(-0.2, MIDDLE_CLEAR, clampf(middle + middle_north, 0.0, 1.0)) - camera.position.y
		var ahead := (camera.near - below * forward.y) / level.dot(forward)
		var edge := ahead * level.dot(up) + below * up.y
		var raise := ceilf((edge + view_metres.y / 2.0) / pixel) * pixel
		if raise > 0.0:
			camera.position += up * raise
	var grade := display.material as ShaderMaterial
	grade.set_shader_parameter("cut", inside)
	if inside > 0.0:
		var size := Vector2(viewport.size)
		var back := corridor - toward * band_back
		grade.set_shader_parameter("cut_top", camera.unproject_position(Vector3(back.x, ceiling, back.z)).y / size.y)
		var floor_y := corridor.y - (Djdn.focus_lift(shown_width) if djdn_in > maxf(maxf(hall, walkway), covered + arcade) else 1.35)
		grade.set_shader_parameter("cut_bottom", camera.unproject_position(Vector3(cut.x, floor_y, cut.z)).y / size.y)
	# Shadow and fog ranges follow the camera so the wide views stay sharp and unhazed.
	sun.directional_shadow_max_distance = distance + 45.0
	environment.fog_depth_begin = distance + 14.0
	environment.fog_depth_end = distance + 170.0
	# Where nothing is built behind an area, the bare ground goes into the haze and ends where it is all
	# haze, so the sky stands right behind what is built. (Not zoomed far out over the campus.)
	var ends := _open_ends(focus)
	var open := 0.0
	for end in ends:
		open += end[0]
	var haze := minf(open, 1.0) * (1.0 - smoothstep(60.0, 100.0, shown_width))
	var far := 240.0
	var horizon_at := 0.05
	if haze > 0.0:
		var begins := 0.0
		var stops := 0.0
		for end in ends:
			begins += end[0] / open * (Vector3(end[1].x, 0.0, end[1].y) - camera.position).dot(forward)
			stops += end[0] / open * (Vector3(end[2].x, 0.0, end[2].y) - camera.position).dot(forward)
		environment.fog_depth_begin = lerpf(environment.fog_depth_begin, begins, haze)
		environment.fog_depth_end = lerpf(environment.fog_depth_end, stops, haze)
		far = lerpf(far, stops + 0.5, haze)
		# The sky's gradient starts at the height on the screen where the ground ends.
		var ahead_of := Vector3(forward.x, 0.0, forward.z).normalized()
		var under := -0.2 - camera.position.y
		var last := (far - under * forward.y) / ahead_of.dot(forward)
		horizon_at = lerpf(horizon_at, clampf(0.5 + (last * ahead_of.dot(up) + under * up.y) / view_metres.y, 0.0, 1.0), haze)
	# On the boulevard and at the Main Building the view ends just past where the top of the frame meets the ground: nothing beyond
	# that can be seen, and the smaller shadow map does for what is left (4 ms a frame less, and side by
	# side the shadows look the same).
	var street := clampf(middle + middle_north + djdn_front, 0.0, 1.0) * (1.0 - haze)
	# (so do the views round the chapel, whose lawns are full of leaves)
	var churchyard := clampf(chapel + chapel_north + south_walk + formation, 0.0, 1.0) * (1.0 - haze) * (1.0 - nave)
	if street + churchyard > 0.0 and forward.y < -0.05:
		var top := camera.position.y + up.y * view_metres.y / 2.0
		# (from the chapel's parking the widest view reaches a little past 240 m)
		far = lerpf(far, minf(far + 25.0 * churchyard, (-1.5 - top) / forward.y), clampf(street + churchyard, 0.0, 1.0))
	# Inside the gym it ends past the hall's far wall.
	far = lerpf(far, distance + GymInterior.SPAN, arena if _indoors == "gym" else nave)
	camera.far = far
	_shadow_map(far, street > 0.5 or _indoors != "" or (churchyard > 0.5 and far < width * (4.6 if _short_shadows else 4.3)))
	edges.set_shader_parameter("haze", Vector2(environment.fog_depth_begin, environment.fog_depth_end) if haze > 0.5 else Vector2(1e5, 2e5))
	sky_material.set_shader_parameter("horizon_at", horizon_at)
	_haze_here(snappedf(haze, 0.01))
	student.face(camera)
	_aim_sun()

## The sun's shadow map: 8192 over a view that reaches 240 m (about 2.5 cm a texel), 4096 over one that
## ends in the haze (about 1.5 cm). An orthographic view's shadows are spread from its near plane to its
## far one, whatever the light's own distance says; at 8192 a short view pays 5 ms for texels far finer
## than its pixels. The boulevard's views and the Main Building's (about 150 m deep) take the small one too:
## 3.7 cm a texel. Those round the chapel take it when they are wide enough for its texels: one to 1.7 pixels.
func _shadow_map(far: float, on_boulevard := false) -> void:
	var short := on_boulevard or far < (130.0 if _short_shadows else 110.0)
	if short != _short_shadows:
		_short_shadows = short
		RenderingServer.directional_shadow_atlas_set_size(4096 if short else 8192, true)

## The views that look past the last thing built: [how far each applies (0..1), the point on the ground
## where the haze starts, the one where it is full and the ground stops]. An area gives its own two lines
## (HAZE_...); move them out when something is built behind it.
func _open_ends(focus: Vector3) -> Array:
	var ends := []
	var along := SideGate.fence_local(focus.x, focus.z).x
	for end in [
			[epiphany * (1.0 - epi_west), Vector2(focus.x, Epiphany.HAZE_NORTH[0]), Vector2(focus.x, Epiphany.HAZE_NORTH[1])],
			[epiphany * epi_west, Vector2(Epiphany.HAZE_WEST[0], focus.z), Vector2(Epiphany.HAZE_WEST[1], focus.z)],
			[rotonda, Vector2(focus.x, Rotonda.HAZE_NORTH[0]), Vector2(focus.x, Rotonda.HAZE_NORTH[1])],
			[middle_north * MiddleRoad.west_end(focus.x), Vector2(focus.x, MiddleRoad.HAZE_NORTH[0]), Vector2(focus.x, MiddleRoad.HAZE_NORTH[1])],
			[gate_view, SideGate.fence_world(along, SideGate.HAZE_LZ[0]), SideGate.fence_world(along, SideGate.HAZE_LZ[1])]]:
		if end[0] > 0.001:
			ends.append(end)
	return ends

# --- Time of day ---------------------------------------------------------------

## The view's turn the sun follows: every zone's but the canteen's (its patio was tuned
## under the APS sun, and turned, the tall block shades the wing) and the gym's inside
## faces (inside, the sun stays where the gym's front view puts it, so the hall's light
## does not swing).
func _sun_turns() -> float:
	return _turns() - arena * face - leg

## Turns the preset's sun offset with the camera's view, so the face a view looks at is
## lit the way the APS front is (from the camera's side, slanting in from the left or
## right with the time of day). Re-aimed only when the turn changes.
func _aim_sun(force := false) -> void:
	var turn := -PI / 2.0 * _sun_turns()
	# Facing MGN the sun slants in from the other side: from the usual side SJH's slab
	# shades most of MGN's front. (mgn is folded into the key so the swap re-aims too.)
	var key := turn + mgn * 10.0
	if not force and absf(key - _sun_turn) < 0.0005:
		return
	_sun_turn = key
	var offset := _sun_offset * Vector3(1.0 - 2.0 * mgn, 1.0, 1.0)
	var target := Vector3(22, 7, 0)
	sun.look_at_from_position(target + Basis(Vector3.UP, turn) * offset, target)
	edges.set_shader_parameter("sun_dir", sun.basis.z.normalized())
	# At night the light is the moon's: the sky draws the moon where it comes from.
	sky_material.set_shader_parameter("moon_dir", sun.basis.z.normalized())

## The time-of-day presets (T steps through them): the sun's offset as seen from the APS
## front (`_aim_sun` turns it with the view), its colour and strength, the ambient fill,
## haze, grade, glow, sky, the display's light and shade tints, cloud shadows, the clouds' lit and
## shaded colours, whether the
## lamps and lit windows are on, stars, the crickets, the light shafts' strength and the
## dawn mist.
const PRESETS := {
	5.75: {"label": "Dawn · 5:45 AM", "sun_offset": Vector3(60, 16, 60), "sun": "ffb39a", "energy": 0.5,
		"ambient": "9aa4c8", "ambient_energy": 0.42, "fog": 1.0, "saturation": 0.96, "contrast": 1.02,
		"glow": 0.55, "glow_threshold": 1.1, "top": "3f527f", "horizon": "f1b5a3", "ground": "5e6371",
		"light_tint": "ffe9e4", "shade_tint": "d4daf2", "clouds": 0.35, "lamps": true, "stars": 0.3,
		"crickets": false, "shafts": 0.06, "shaft_colour": "ffc9b0", "mist": 0.7, "cloud_light": "f9c9b6", "cloud_shade": "8f8fb4"},
	8.0: {"label": "Morning · 8:00 AM", "sun_offset": Vector3(55, 44, 60), "sun": "ffdcae", "energy": 1.18,
		"ambient": "b8bec6", "ambient_energy": 0.42, "fog": 0.6, "saturation": 1.05, "contrast": 1.04,
		"glow": 0.25, "glow_threshold": 1.6, "top": "5597d2", "horizon": "e8e6dc", "ground": "8a8a7c",
		"light_tint": "fff6e4", "shade_tint": "eceef4", "clouds": 0.85, "lamps": false, "stars": 0.0,
		"crickets": false, "shafts": 0.085, "shaft_colour": "ffd59a", "mist": 0.15, "cloud_light": "fff6e6", "cloud_shade": "bcc8d8"},
	# Noon is a clear, sunny Philippine midday: a strong white sun a little off overhead so
	# the shadows still read, a blue sky fill in the shade, almost no haze.
	12.0: {"label": "Noon · 12:00 PM", "sun_offset": Vector3(-55, 80, 34), "sun": "fff4de", "energy": 1.42,
		"ambient": "a9bdd8", "ambient_energy": 0.32, "fog": 0.1, "saturation": 1.18, "contrast": 1.08,
		"glow": 0.25, "glow_threshold": 1.6, "top": "3f86d0", "horizon": "cfe8f8", "ground": "8a8a7c",
		"light_tint": "fff6e4", "shade_tint": "eceef4", "clouds": 0.5, "lamps": false, "stars": 0.0,
		"crickets": false, "shafts": 0.045, "shaft_colour": "fff1d6", "mist": 0.0, "cloud_light": "ffffff", "cloud_shade": "b4c9e2"},
	# The game's default: a mid-afternoon like the campus photos (about 3:30 PM), a white-gold sun, a
	# clear blue sky filling the shade.
	16.5: {"label": "Afternoon · 4:30 PM", "sun_offset": Vector3(-55, 44, 60), "sun": "ffe0b0", "energy": 1.3,
		"ambient": "b4c6de", "ambient_energy": 0.5, "fog": 0.6, "saturation": 1.14, "contrast": 1.06,
		"glow": 0.25, "glow_threshold": 1.6, "top": "3f8ad6", "horizon": "d2e9f7", "ground": "8a8a7c",
		"light_tint": "fff7e6", "shade_tint": "eceef4", "clouds": 0.7, "lamps": false, "stars": 0.0,
		"crickets": false, "shafts": 0.085, "shaft_colour": "ffd59a", "mist": 0.0, "cloud_light": "fff8ea", "cloud_shade": "b3c3d6"},
	# Golden hour: the sun low in the west, deep warm light, long shadows, glowing edges,
	# strong shafts and dust in them.
	17.75: {"label": "Golden hour · 5:45 PM", "sun_offset": Vector3(-62, 17, 50), "sun": "ffa257", "energy": 1.2,
		"ambient": "d6b08c", "ambient_energy": 0.36, "fog": 0.75, "saturation": 1.16, "contrast": 1.07,
		"glow": 0.5, "glow_threshold": 1.15, "top": "6a84b6", "horizon": "ffbd76", "ground": "8a7862",
		"light_tint": "fff0d6", "shade_tint": "e6d8d6", "clouds": 0.6, "lamps": false, "stars": 0.0,
		"crickets": false, "shafts": 0.16, "shaft_colour": "ffb866", "mist": 0.0, "cloud_light": "ffdca6", "cloud_shade": "cf957f"},
	# Dusk: the sun just under the horizon, the sky orange to deep blue, the lamps and
	# windows coming on, the first stars.
	18.5: {"label": "Dusk · 6:30 PM", "sun_offset": Vector3(-62, 9, 50), "sun": "ff8e6e", "energy": 0.32,
		"ambient": "7c86b6", "ambient_energy": 0.42, "fog": 0.8, "saturation": 1.0, "contrast": 1.04,
		"glow": 0.8, "glow_threshold": 0.9, "top": "1f2d5c", "horizon": "e2896a", "ground": "3a3c4a",
		"light_tint": "f4e4ea", "shade_tint": "cfd6f4", "clouds": 0.25, "lamps": true, "stars": 0.45,
		"crickets": true, "shafts": 0.0, "shaft_colour": "ff9a70", "mist": 0.2, "cloud_light": "e8967a", "cloud_shade": "665a84"},
	21.0: {"label": "Night · 9:00 PM", "sun_offset": Vector3(55, 58, 60), "sun": "a7bee5", "energy": 0.2,
		"ambient": "6f86c2", "ambient_energy": 0.3, "fog": 0.6, "saturation": 1.05, "contrast": 1.04,
		"glow": 0.9, "glow_threshold": 0.85, "top": "101c39", "horizon": "364566", "ground": "2a3040",
		"light_tint": "e6eeff", "shade_tint": "c9d6ff", "clouds": 0.0, "lamps": true, "stars": 1.0,
		"crickets": true, "shafts": 0.0, "shaft_colour": "ffd59a", "mist": 0.0, "cloud_light": "39446a", "cloud_shade": "20284a"},
}

var _haze_weight := -1.0
var _short_shadows := false

## The clouds' shapes for sky.gdshader, made once: smooth heaps, or folded lumps.
func _cloud_noise(lumps: bool) -> NoiseTexture2D:
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.seed = 21
	noise.frequency = 0.022 if lumps else 0.012
	noise.fractal_type = FastNoiseLite.FRACTAL_RIDGED if lumps else FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 4 if lumps else 2
	var picture := NoiseTexture2D.new()
	picture.width = 512
	picture.height = 512
	picture.seamless = true
	picture.noise = noise
	return picture

## The cover of the clouds whose shadows cross the campus (edges.gdshader): three octaves of soft value
## noise over 16 x 16 cells that repeat, drawn once.
static func _cloud_cover() -> ImageTexture:
	const CELLS := 16
	const SIZE := 256
	var random := RandomNumberGenerator.new()
	random.seed = 4801
	var total := PackedFloat32Array()
	total.resize(SIZE * SIZE)
	for octave in [[1, 0.55], [2, 0.3], [4, 0.15]]:
		var cells: int = CELLS * int(octave[0])
		var values := PackedFloat32Array()
		for i in cells * cells:
			values.append(random.randf() * float(octave[1]))
		var step := float(cells) / SIZE
		for y in SIZE:
			var fy := y * step
			var y0 := int(fy)
			var ty := fy - y0
			ty = ty * ty * (3.0 - 2.0 * ty)
			var low := y0 * cells
			var high := (y0 + 1) % cells * cells
			for x in SIZE:
				var fx := x * step
				var x0 := int(fx)
				var x1 := (x0 + 1) % cells
				var tx := fx - x0
				tx = tx * tx * (3.0 - 2.0 * tx)
				total[y * SIZE + x] += lerpf(lerpf(values[low + x0], values[low + x1], tx), lerpf(values[high + x0], values[high + x1], tx), ty)
	return ImageTexture.create_from_image(Image.create_from_data(SIZE, SIZE, false, Image.FORMAT_RF, total.to_byte_array()))

## Thickens the hour's fog by `weight` (0..1) until it is full at the haze's far end, where the ground
## stops (_open_ends).
func _haze_here(weight: float) -> void:
	if weight == _haze_weight or atmosphere == null:
		return
	_haze_weight = weight
	atmosphere.relight({"fog": lerpf(PRESETS[hour].fog, 1.0, weight), "haze": weight})

func _set_hour(value: float) -> void:
	_haze_weight = -1.0
	hour = value if PRESETS.has(value) else 16.5
	var p: Dictionary = PRESETS[hour]
	var lamps: bool = p.lamps
	_sun_offset = p.sun_offset
	_aim_sun(true)
	sun.light_color = Color(p.sun)
	sun.light_energy = p.energy
	environment.ambient_light_color = Color(p.ambient)
	environment.ambient_light_energy = p.ambient_energy
	environment.fog_density = p.fog
	environment.adjustment_saturation = p.saturation
	environment.adjustment_contrast = p.contrast
	environment.glow_intensity = p.glow
	environment.glow_hdr_threshold = p.glow_threshold
	var horizon := Color(p.horizon)
	sky_material.set_shader_parameter("top_color", Color(p.top))
	sky_material.set_shader_parameter("horizon_color", horizon)
	sky_material.set_shader_parameter("ground_color", Color(p.ground))
	sky_material.set_shader_parameter("stars", p.stars)
	sky_material.set_shader_parameter("cloud_light", Color(p.cloud_light))
	sky_material.set_shader_parameter("cloud_shade", Color(p.cloud_shade))
	environment.fog_light_color = horizon
	var grade := display.material as ShaderMaterial
	grade.set_shader_parameter("light_tint", Color(p.light_tint))
	grade.set_shader_parameter("shade_tint", Color(p.shade_tint))
	# Cloud shadows by day, a touch lighter in the slanting light; few at a clear noon.
	edges.set_shader_parameter("clouds", p.clouds)
	world.set_night(lamps)
	if _chapel_lights:
		ChapelInside.by_hour(_chapel_lights.get_node(ChapelInside.WINDOW_LIGHT), p)
	if atmosphere:
		atmosphere.set_hour(hour, lamps, p)
	if sound:
		sound.night = p.crickets
		sound.hour = hour
	if time_label:
		time_label.text = p.label

# --- Interface -----------------------------------------------------------------

func _badge(text: String, preset: int) -> Label:
	var label := Label.new()
	label.text = text
	label.set_anchors_and_offsets_preset(preset)
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", Color("fff1d8"))
	label.add_theme_color_override("font_shadow_color", Color("263548"))
	label.add_theme_constant_override("shadow_offset_y", 2)
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.05, 0.08, 0.11, 0.72)
	box.set_content_margin_all(8)
	box.content_margin_left = 12
	box.content_margin_right = 12
	box.set_corner_radius_all(4)
	label.add_theme_stylebox_override("normal", box)
	label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	return label

func _build_interface() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	help = PanelContainer.new()
	help.position = Vector2(24, 20)
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.05, 0.08, 0.11, 0.74)
	panel.set_content_margin_all(12)
	panel.content_margin_left = 16
	panel.content_margin_right = 16
	panel.set_corner_radius_all(4)
	help.add_theme_stylebox_override("panel", panel)
	ui.add_child(help)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 8)
	help.add_child(stack)
	var title := Label.new()
	title.text = "APS, the chapel, the IH Gym and St. Joseph Hall"
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color("fff1d8"))
	title.add_theme_color_override("font_shadow_color", Color("272d39"))
	title.add_theme_constant_override("shadow_offset_y", 2)
	stack.add_child(title)
	var controls := Label.new()
	controls.text = "A/D  Walk    W/S  Depth    Shift  Run    T  Time    G  Weather    C  Character    M  Mute\n" + \
		"E/Space  Talk (near someone)\n" + \
		"Wheel or +/-  Zoom    1-9, 0  Framings    Q/E or right-drag  Angle    P  Pixels\n" + \
		"R  Reset    F11  Fullscreen    F1  Fast travel (dev)    F2  Free cam (dev)    F3  Plots (dev)    Tab  Hide controls    Esc  Close"
	controls.add_theme_font_size_override("font_size", 14)
	controls.add_theme_color_override("font_color", Color("e7e2d6"))
	stack.add_child(controls)
	var corner := VBoxContainer.new()
	corner.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	corner.offset_left = -320
	corner.offset_right = -24
	corner.offset_top = 20
	corner.alignment = BoxContainer.ALIGNMENT_BEGIN
	corner.add_theme_constant_override("separation", 6)
	ui.add_child(corner)
	time_label = _badge("", Control.PRESET_TOP_RIGHT)
	time_label.size_flags_horizontal = Control.SIZE_SHRINK_END
	corner.add_child(time_label)
	view_label = _badge("", Control.PRESET_TOP_RIGHT)
	view_label.size_flags_horizontal = Control.SIZE_SHRINK_END
	corner.add_child(view_label)

func _framing_name() -> String:
	for framing in FRAMINGS:
		if absf(target_width - float(framing[0])) < 0.01:
			return framing[1]
	return "Custom zoom"

func _update_labels() -> void:
	if view_label:
		var mode := {"auto": "Auto pixels", "crisp": "Crisp", "pixel": "Chunky pixels"}[pixel_mode] as String
		view_label.text = "%s · %s %d×%d" % [_framing_name(), mode, viewport.size.x, viewport.size.y]

# --- Input -------------------------------------------------------------------

func _choose_framing(index: int) -> void:
	var value: float = FRAMINGS[index][0]
	# Same jumps as the browser trial: the canteen view brings the student to the canteen.
	if value == 28.0:
		student.place(CANTEEN_SPOT.x, CANTEEN_SPOT.y)
		_snap_follow()
	elif value == 32.0:
		student.place(CHAPEL_SPOT.x, CHAPEL_SPOT.y)
		_snap_follow()
	elif value == 84.0:
		student.place(GYM_SPOT.x, GYM_SPOT.y)
		_snap_follow()
	elif value == 44.0:
		student.place(GYM_SIDE_SPOT.x, GYM_SIDE_SPOT.y)
		_snap_follow()
	elif value == ARENA_WIDTH:
		student.place(GYM_IN_SPOT.x, GYM_IN_SPOT.y)
		_snap_follow()
		_was_inside = true
		_zoom_before = -1.0
	elif value == 64.0:
		student.place(SJH_SPOT.x, SJH_SPOT.y)
		_snap_follow()
	elif value <= 56.0 and value > 10.0 and (leg > 0.5 or chapel > 0.5 or gym > 0.5 or sjh > 0.5 or mgn > 0.5 or pgn_east > 0.5 or formation > 0.5):
		student.place(0.7, 5.3)
		_snap_follow()
	_set_zoom(value)

func _reset() -> void:
	student.place(0.7, 5.3)
	orbit = 0.12
	orbit_goal = orbit
	_snap_follow()
	_set_hour(16.5)
	_set_zoom(112.0)

## Fast-travel places (dev, F1): name, where the student stands, the framing width, and (upstairs)
## the level it stands at.
## Each spot is walkable ground (a check makes sure); add new buildings here.
static func travel_places() -> Array:
	return [
		["APS entrance", Vector2(0.7, 5.3), 22.0],
		["APS hallway", Vector2(-6.0, -2.0), 22.0],
		["Corner garden", Vector2(-52.0, 10.0), 30.0],
		["Canteen patio", CANTEEN_SPOT, 28.0],
		["Nonox, canteen patio", Critters.NONOX.home + Vector2(0.0, -1.5), 22.0],
		["Lenox, canteen patio", Critters.LENOX.home + Vector2(0.0, -1.5), 22.0],
		["Canteen hall", World.canteen_world(51.0, 0.0), 22.0],
		["Lane beside APS", Vector2(45.5, 10.0), 26.0],
		["Pergola beside APS", Vector2(43.6, 31.0), 24.0],
		["Covered Court", Vector2(70.0, 40.0), 40.0],
		["Sacred Heart, lane", Vector2(49.5, 8.0), 40.0],
		["Sacred Heart square", Vector2(83.5, 14.0), 40.0],
		["Sacred Heart walkway", Vector2(62.0, 18.6), 28.0],
		["Chapel plaza", CHAPEL_SPOT, 32.0],
		["Chapel, inside", CHAPEL_IN_SPOT, ChapelInside.WIDTH],
		["Chapel terrace, south side", Vector2(-10.0, 70.6), 22.0],
		["Chapel south walk", Vector2(-10.5, 89.6), 36.0],
		["Chapel north lawn", Vector2(-8.0, 28.0), 36.0],
		["Picnic corner", Vector2(29.0, 88.0), 30.0],
		["IH Gym front", GYM_SPOT, 84.0],
		["IH Gym side", GYM_SIDE_SPOT, 44.0],
		["IH Gym inside", GYM_IN_SPOT, ARENA_WIDTH],
		["St. Joseph Hall", SJH_SPOT, 64.0],
		["SJH walkway", Sjh.world(25.0, -1.8), 22.0],
		["SJH lobby", Sjh.world(0.0, -1.5), 22.0],
		["SJH west entrance", Sjh.world(48.6, -0.8), 22.0],
		["SJH back lane", Sjh.world(0.0, Sjh.BACK - 7.0), 40.0],
		["Mary statue", Vector2(-48.5, 113.6), 26.0],
		["MGN", MGN_SPOT, 56.0],
		["MGN entrance", Mgn.world(21.0, 2.5), 18.0],
		["Boulevard, Main Bldg side", MIDDLE_SPOT, 40.0],
		["Boulevard, PGN side", MIDDLE_NORTH_SPOT, 40.0],
		["Boulevard covered walkway", Vector2(-92.1, 51.9), 22.0],
		["Angel fountain", Vector2(-159.0, 61.0), 40.0],
		["Student Center", STUDENT_CENTER_SPOT, 22.0],
		["Student Center, west end", Vector2(-158.0, 84.0), 30.0],
		["Main Building front", Vector2(-164.0, 107.7), 40.0],
		["Main Building lobby", Vector2(-152.5, 104.5), Djdn.INSIDE_WIDTH],
		["Main Building courtyard", Vector2(-125.0, 108.0), Djdn.YARD_WIDTH],
		["Main Building gallery", Vector2(-125.0, 95.9), Djdn.YARD_WIDTH, Djdn.UPPER_Y],
		["Flag circle", Vector2(-178.5, 82.3), 30.0],
		["Side gate walk", SideGate.fence_world(0.0, 13.0), 30.0],
		["Side gate", SideGate.fence_world(0.0, 4.5), 26.0],
		["Side gate colonnade", SideGate.fence_world(8.5, 2.0), 22.0],
		["Epiphany of Angels", Vector2(-233.5, Epiphany.AXIS + 2.0), 36.0],
		["Sto. Rosario Gate", Vector2(-255.0, Epiphany.AXIS), 30.0],
		["Main Gate covered walk", Vector2(-236.0, 101.8), 24.0],
		["Epiphany north walk", Vector2(-236.0, 68.75), 24.0],
		["Guardian Angel gate", Vector2(-210.2, 99.0), 26.0],
		["Rotonda 2 fountain", Rotonda.CENTER + Vector2(0.0, 6.0), 30.0],
	]

## Jumps the student to a fast-travel place, with every camera zone, the gym's
## cutaways and the zoom snapped there at once (the panel fades it in from black).
func _travel_to(index: int) -> void:
	var place: Array = travel_places()[index]
	var spot: Vector2 = place[1]
	if not student.place(spot.x, spot.y, place[3] if place.size() > 3 else NAN):
		push_warning("Fast travel: %s is not walkable" % place[0])
		return
	_snap_follow()
	# Where the student lands decides the zoom's cap (inside the gym, ARENA_CAP), so
	# set it first.
	_was_inside = arena_for(student.position.x, student.position.z) > 0.5
	_zoom_before = -1.0
	_was_perched = false
	_zoom_before_perch = -1.0
	_set_zoom(place[2], true)
	_update_cutaways(0.0, true)
	_update_camera(1.0)
	sound.select()

## Right-drag turns the angle: the cursor hides while the button is held and comes back
## where it was. Mouse right looks right, as Q/E do with E.
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		if event.pressed and not free_cam.active and not (travel and travel.is_open()):
			_dragging = true
			_drag_from = event.position
			if DisplayServer.get_name() != "headless":
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif not event.pressed:
			_end_drag()
	elif event is InputEventMouseMotion and _dragging:
		orbit_goal = clampf(orbit_goal - event.relative.x * DRAG_TURN, -ORBIT_MAX, ORBIT_MAX)
		get_viewport().set_input_as_handled()

func _end_drag() -> void:
	if not _dragging:
		return
	_dragging = false
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		Input.warp_mouse(_drag_from)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F1:
		_end_drag()
		_leave_free_cam()
		travel.toggle()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F2 and not travel.is_open():
		if free_cam.active:
			_leave_free_cam()
		else:
			_end_drag()
			free_cam.enter()
			sky_material.set_shader_parameter("free_look", true) # the stars by direction, staying put as it turns
			pixel_scale = 0
			_resize()
		sound.select()
		return
	if free_cam.active:
		if free_cam.handle(event):
			return
		# Flying, only the keys that change the look still work (time, rain, pixels...).
		if not event is InputEventKey or not event.pressed or event.echo:
			return
		match event.physical_keycode:
			KEY_ESCAPE:
				_leave_free_cam()
				sound.select()
				return
			KEY_T, KEY_G, KEY_M, KEY_P, KEY_TAB, KEY_F3, KEY_F11:
				pass
			_:
				return
	if travel and travel.is_open():
		if event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
			travel.close()
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_set_zoom(target_width / 1.12)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_set_zoom(target_width * 1.12)
		return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	# replies on offer: W/S or the arrows move, 1-3 says one straight away
	if npcs.choosing():
		match event.physical_keycode:
			KEY_W, KEY_UP:
				npcs.move_choice(-1)
				return
			KEY_S, KEY_DOWN:
				npcs.move_choice(1)
				return
			KEY_1, KEY_2, KEY_3:
				if npcs.pick(event.physical_keycode - KEY_1):
					sound.select()
				return
	match event.physical_keycode:
		KEY_ESCAPE:
			get_tree().quit()
		KEY_T:
			_set_hour(HOURS[(HOURS.find(hour) + 1) % HOURS.size()])
			sound.select()
		KEY_C:
			student.set_character("girl" if student.who == "boy" else "boy")
			sound.select()
		KEY_G:
			atmosphere.toggle_rain()
			sound.select()
		KEY_M:
			sound.toggle_mute()
		KEY_E:
			if npcs.interact():
				_e_talk = true
				sound.select()
			elif critters.pet():
				_e_talk = true
		KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
			if npcs.interact():
				sound.select()
			else:
				critters.pet()
		KEY_P:
			pixel_mode = PIXEL_MODES[(PIXEL_MODES.find(pixel_mode) + 1) % PIXEL_MODES.size()]
			pixel_scale = 0
			_resize()
		KEY_TAB:
			help.visible = not help.visible
		KEY_R:
			_reset()
		KEY_EQUAL, KEY_KP_ADD:
			_set_zoom(target_width / 1.2)
		KEY_MINUS, KEY_KP_SUBTRACT:
			_set_zoom(target_width * 1.2)
		KEY_F3:
			_show_plots(not show_plots)
			sound.select()
		KEY_F11:
			var full := get_window().mode == Window.MODE_FULLSCREEN
			get_window().mode = Window.MODE_WINDOWED if full else Window.MODE_FULLSCREEN
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9:
			_choose_framing(event.physical_keycode - KEY_1)
			sound.select()
		KEY_0:
			_choose_framing(9) # the gym inside, after SJH on 9
			sound.select()

## Tiles, kerbs and the canteen floor click; the road and the patio thud.
func _on_step() -> void:
	sound.footstep(World.floor_height(student.position.x, student.position.z, student.level()) > 0.0)

## A world point on the UI layer: through the camera into the pixel viewport,
## then out through the display, which covers the window keeping its aspect.
func _to_screen(point: Vector3) -> Vector2:
	var p := camera.unproject_position(point)
	var ui := get_viewport().get_visible_rect().size
	var pixels := Vector2(viewport.size)
	var scale := maxf(ui.x / pixels.x, ui.y / pixels.y)
	return p * scale + (ui - pixels * scale) * 0.5

## Where the student is, for the campus sounds: how near the busy spots where students gather.
const BUSY_SPOTS: Array[Vector2] = [Vector2(0.7, 5.3), Vector2(28.0, 12.0), Vector2(-34.0, 55.0), Vector2(50.0, 95.8)]
func _listen() -> void:
	var at := Vector2(student.position.x, student.position.z)
	var busy := 0.0
	for spot in BUSY_SPOTS:
		busy = maxf(busy, 1.0 - at.distance_to(spot) / 22.0)
	sound.crowd = clampf(busy, 0.0, 1.0)

func night_now() -> bool:
	return hour >= 19.0 or hour < 6.0

func _held(keys: Array) -> bool:
	for key in keys:
		if Input.is_physical_key_pressed(key):
			return true
	return false

## --free-cam=<yaw>,<pitch> (degrees): starts in the free cam looking that way from where
## the camera stands, for captures of the sky.
func _look_freely(angles: String) -> void:
	var parts := angles.split(",")
	free_cam.enter()
	free_cam.yaw = deg_to_rad(float(parts[0]))
	free_cam.pitch = deg_to_rad(float(parts[1]) if parts.size() > 1 else 20.0)
	if parts.size() >= 5:
		# --free-cam=<yaw>,<pitch>,<x>,<y>,<z>: from that spot, for captures of any place.
		camera.position = Vector3(float(parts[2]), float(parts[3]), float(parts[4]))
	free_cam._aim()
	sky_material.set_shader_parameter("free_look", true)
	pixel_scale = 0
	_resize()

## Lands the free cam back on the student's camera, snapped there at once.
func _leave_free_cam() -> void:
	if not free_cam.active:
		return
	free_cam.leave()
	sky_material.set_shader_parameter("free_look", false)
	pixel_scale = 0
	_resize()
	_update_camera(1.0)

func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	if free_cam.active:
		_fly(delta)
		return
	var direction := Vector2(float(_held([KEY_D, KEY_RIGHT])) - float(_held([KEY_A, KEY_LEFT])),
		float(_held([KEY_S, KEY_DOWN])) - float(_held([KEY_W, KEY_UP])))
	if travel.is_open():
		direction = Vector2.ZERO # the arrows pick a place instead
	# Keys are relative to the camera, so D keeps walking screen-right round the corner.
	var turn := -PI / 2.0 * _control_turns(direction)
	var right := Vector2(cos(turn), -sin(turn))
	var away := Vector2(-sin(turn), -cos(turn))
	# like the browser game, the student stands still while someone is talking
	if npcs.talking_to != null:
		direction = Vector2.ZERO
	student.move(right * direction.x - away * direction.y, _held([KEY_SHIFT]), delta, direction.x)
	var out_on_steps := Chapel.walkable(student.position.x, student.position.z) and nave < 0.5 # (as high as a room's floor)
	sound.indoor = (World.floor_height(student.position.x, student.position.z, student.level()) >= 0.45 and not out_on_steps) or hall > 0.5 or walkway > 0.5
	_listen()
	if not _held([KEY_E]):
		_e_talk = false
	if _dragging and not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_end_drag() # released while the window was not listening

	orbit_goal = clampf(orbit_goal + (float(_held([KEY_E]) and not _e_talk) - float(_held([KEY_Q]))) * delta * 0.25, -ORBIT_MAX, ORBIT_MAX)
	orbit = lerpf(orbit, orbit_goal, 1.0 - exp(-delta * 16.0))
	_glide_zoom()
	_update_camera(delta)
	_update_cutaways(delta)
	_swing_doors(delta)
	npcs.update(delta)
	critters.hour = hour
	critters.rain = atmosphere.rain
	critters.update(delta, direction == Vector2.ZERO, direction != Vector2.ZERO and _held([KEY_SHIFT]), npcs.talking_to != null, npcs.in_reach() != null)
	atmosphere.focus = student.position
	atmosphere.view_width = width
	atmosphere.indoor = sound.indoor
	atmosphere.update(delta)
	sound.rain = atmosphere.rain
	npcs.rain = atmosphere.rain
	npcs.hour = hour
	_show_weather()

## The time badge also names the weather when it is not clear.
func _show_weather() -> void:
	if time_label == null or not PRESETS.has(hour):
		return
	var text: String = PRESETS[hour].label
	if atmosphere.weather != "clear":
		text += " · " + {"overcast": "Overcast", "rain": "Rain", "storm": "Thunderstorm", "windy": "Windy"}[atmosphere.weather]
	if time_label.text != text:
		time_label.text = text

## A frame of the free cam: the student waits, the world goes on round the camera.
func _fly(delta: float) -> void:
	student.move(Vector2.ZERO, false, delta)
	free_cam.fly(delta)
	var ahead := camera.position - camera.global_basis.z * 30.0
	sun.directional_shadow_max_distance = 160.0
	_shadow_map(INF)
	environment.fog_depth_begin = 80.0
	environment.fog_depth_end = 520.0
	(display.material as ShaderMaterial).set_shader_parameter("cut", 0.0)
	student.face(camera)
	_update_cutaways(delta)
	npcs.update(delta)
	critters.update(delta, true, false, true, false) # as if talking: no cat comes to a student left waiting
	atmosphere.focus = Vector3(ahead.x, 0.0, ahead.z)
	atmosphere.view_width = 60.0
	atmosphere.update(delta)
	sound.rain = atmosphere.rain
	npcs.rain = atmosphere.rain
	npcs.hour = hour

## Walking into the gym from a wide framing glides the zoom in to the hall's; walking
## out again glides back, unless the zoom was changed inside.
func _glide_zoom() -> void:
	_update_aps_cut()
	var inside := arena_for(student.position.x, student.position.z) > 0.5
	if inside and not _was_inside:
		_zoom_before = target_width if target_width > ARENA_WIDTH + 8.0 else -1.0
		if _zoom_before > 0.0:
			_set_zoom(ARENA_WIDTH)
	elif not inside and _was_inside:
		if _zoom_before > 0.0 and is_equal_approx(target_width, ARENA_WIDTH):
			_set_zoom(_zoom_before)
		_zoom_before = -1.0
	_was_inside = inside
	# Up onto the stage or the stands: in to the side view's framing, and back down after.
	var perched := inside and perch_for(student.position.x, student.position.z, student.level()) > 0.5
	if perched and not _was_perched:
		_zoom_before_perch = target_width if target_width > PERCH_WIDTH + 2.0 else -1.0
		if _zoom_before_perch > 0.0:
			_set_zoom(PERCH_WIDTH)
	elif not perched and _was_perched:
		_was_perched = false
		if _zoom_before_perch > 0.0 and is_equal_approx(target_width, PERCH_WIDTH):
			_set_zoom(_zoom_before_perch)
		_zoom_before_perch = -1.0
	_was_perched = perched

# --- The gym's cutaway ----------------------------------------------------------------

## Which hall the view is inside of: "", "gym" or "chapel".
var _indoors := ""
var _melt := 0.0

## Lets the picture melt over from what it shows now to what it shows next.
func _melt_over() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var last := viewport.get_texture().get_image()
	if last != null and not last.is_empty():
		(display.material as ShaderMaterial).set_shader_parameter("last_view", ImageTexture.create_from_image(last))
		_melt = 1.0

## 1 on the road before APS (its sidewalk and kerbs too) where the chapel stands behind the camera.
static func _on_aps_road(x: float, z: float) -> float:
	return 1.0 if z > 1.0 and z < 24.0 and x > ChapelGrounds.APS_CUT_X.x and x < ChapelGrounds.APS_CUT_X.y and ChapelGrounds.over_kerb(x, z) < 0.5 else 0.0

func _aps_cut_for() -> float:
	return _on_aps_road(student.position.x, student.position.z) if target_width < APS_CUT_WIDTH else 0.0

## The APS road's cut comes and goes at once, under a melt: swept in and out it would slice through the chapel.
func _update_aps_cut() -> void:
	var now := _aps_cut_for()
	if now == aps_cut:
		return
	if clampf(1.0 - leg - chapel - chapel_north - arena, 0.0, 1.0) > 0.05:
		_melt_over()
	aps_cut = now

## Puts the gym and the chapel each on its own camera layer too, and what is always there with the student.
func _layer_gym(gym_node: Node3D) -> void:
	_layer(gym_node, GymInterior.LAYER, GymInterior.LAYER_ONLY, GymInterior.ONLY_INSIDE, [GymInterior.OUTDOORS])
	var chapel_node := scene.get_node(Chapel.GROUP)
	_layer(chapel_node, ChapelInside.LAYER, ChapelInside.LAYER_ONLY, ChapelInside.ONLY, [Chapel.OUTSIDE, Chapel.FRONT_LEAVES])
	_layer(scene.get_node(ChapelInside.GROUP), ChapelInside.LAYER, ChapelInside.LAYER_ONLY, ChapelInside.ONLY, [])
	for always: VisualInstance3D in [sun, camera.get_node("PixelEdges")]:
		always.layers |= GymInterior.LAYER
	(camera.get_node("PixelEdges") as VisualInstance3D).layers |= ChapelInside.LAYER # (no sun in there: its lamps light it)
	camera.cull_mask = OUTSIDE_MASK
	_chapel_lights = scene.get_node(ChapelInside.GROUP).get_node(ChapelInside.LIGHTS)
	ChapelInside.by_hour(_chapel_lights.get_node(ChapelInside.WINDOW_LIGHT), PRESETS[hour])
	for leaf: Node3D in chapel_node.find_children("ChapelLeaf*", "Node3D", true, false):
		var closed: float = leaf.get_meta("shut")
		var middle := leaf.position + Vector3(cos(closed), 0.0, -sin(closed)) * float(leaf.get_meta("wide"))
		_leaves.append([leaf, Vector2(middle.x, middle.z), 0.0, 1.0])

## All that is drawn under `top` goes on the layer `shared` as well; what lies in a node named `only_name`, on `only`
## alone. Nodes whose names begin with one of `leave` stay as they are.
func _layer(top: Node, shared: int, only: int, only_name: String, leave: Array) -> void:
	var stack: Array = [[top, false]]
	while not stack.is_empty():
		var entry: Array = stack.pop_back()
		var node: Node = entry[0]
		if leave.any(func(begin: String) -> bool: return str(node.name).begins_with(begin)):
			continue
		var alone: bool = entry[1] or str(node.name) == only_name
		if node is VisualInstance3D:
			(node as VisualInstance3D).layers = only if alone else (node as VisualInstance3D).layers | shared
		for child in node.get_children():
			stack.append([child, alone])

## Inside the gym or the chapel only that hall is drawn, against the dark. The change melts over from the last picture.
func _update_indoors(immediate: bool) -> void:
	var now := ""
	if not free_cam.active:
		if Gym.inside(student.position.x, student.position.z):
			now = "gym"
		elif Chapel.inside(student.position.x, student.position.z, 0.0 if immediate else (DOOR_SLACK if _indoors == "chapel" else -DOOR_SLACK)):
			now = "chapel"
	if now == _indoors:
		return
	var turns := _turns()
	var chapel_too := "chapel" in [now, _indoors]
	_indoors = now
	if not immediate:
		_melt_over()
	camera.cull_mask = {"": OUTSIDE_MASK, "gym": INSIDE_MASK, "chapel": CHAPEL_MASK}[now]
	environment.background_mode = Environment.BG_SKY if now == "" else Environment.BG_COLOR
	environment.background_color = DARK_SKY
	edges.set_shader_parameter("open_air", 1.0 if now == "" else 0.0)
	if chapel_too:
		_cross_chapel(immediate, turns)

## Through one of the chapel's doors: the view in there is another one altogether, so it stands at once and the last
## picture melts over into it. A key held on the way through keeps its way, whichever side the door is on.
const DOOR_SLACK := 0.15
func _cross_chapel(immediate: bool, turns: float) -> void:
	nave = 1.0 if _indoors == "chapel" else 0.0
	if immediate or free_cam.active:
		_zoom_before_nave = -1.0
		return
	if nave > 0.0:
		_zoom_before_nave = target_width if target_width > ChapelInside.WIDTH + 2.0 else -1.0
		if _zoom_before_nave > 0.0:
			_set_zoom(ChapelInside.WIDTH, true)
	elif _zoom_before_nave > 0.0:
		if is_equal_approx(target_width, ChapelInside.WIDTH):
			_set_zoom(_zoom_before_nave, true)
		_zoom_before_nave = -1.0
	if is_nan(_control_kept):
		_control_kept = roundf(turns)
	_snap_follow()
	_update_camera(0.0)

## The chapel's glass doors swing away from the student who comes up to them, and shut again behind.
const DOOR_NEAR := 1.7
const DOOR_OPEN := 1.45
func _swing_doors(delta: float, at_once := false) -> void:
	if not at_once and not Chapel.REACH.grow(3.0).has_point(Chapel.to_chapel(student.position.x, student.position.z)):
		return
	for door in _leaves:
		var leaf: Node3D = door[0]
		var goal := DOOR_OPEN if Vector2(student.position.x, student.position.z).distance_to(door[1]) < DOOR_NEAR else 0.0
		if goal == door[2]:
			continue
		if door[2] == 0.0:
			door[3] = -1.0 if Chapel.inside(student.position.x, student.position.z) else 1.0
		door[2] = goal if at_once else move_toward(door[2], goal, delta * (4.5 if goal > 0.0 else 2.2))
		leaf.rotation.y = float(leaf.get_meta("shut")) + float(leaf.get_meta("opens")) * door[3] * door[2]

func _collect_cutaways() -> void:
	var gym_node := scene.find_child("IHGym", false, false) as Node3D
	_interior_lights = gym_node.get_node("InteriorLights")
	_layer_gym(gym_node)
	_plot_labels = scene.find_children("Plot *", "Label3D", false, false)
	_plot_marks = scene.find_children("Ground *", "Label3D", false, false)
	_plot_marks.append(scene.get_node(Plots.OUTLINES))
	_show_plots(false)
	for group in GymInterior.cuts():
		var items := []
		var stack: Array[Node] = [gym_node.get_node(group)]
		while not stack.is_empty():
			var node: Node = stack.pop_back()
			if node is GeometryInstance3D:
				items.append([node, (node as GeometryInstance3D).cast_shadow])
			stack.append_array(node.get_children())
		_cutaways.append({"name": group, "alpha": 1.0, "items": items})
	# Each side of the boulevard fades the same way while the camera faces the other across
	# it, the Student Center's roof while the student is under it, and the Main Building's front
	# and its front block's rooms while the student is inside (those two are under the building).
	_arcade_lights = scene.find_child(StudentCenter.LIGHTS_GROUP, false, false)
	_djdn_lights = scene.find_child(Djdn.LIGHTS_GROUP, false, false)
	_wing_solid = scene.find_child(Djdn.WING_SOLID, true, false)
	_wing_open = scene.find_child(Djdn.WING_OPEN, true, false)
	_cafe_room = scene.find_child(StudentCenter.CAFE_GROUP, true, false)
	for group in [MiddleRoad.NORTH_GROUP, MiddleRoad.SOUTH_GROUP, StudentCenter.ROOF_GROUP, StudentCenter.FRONT_GROUP, CoveredCourt.ROOF_GROUP, SacredHeart.WALK_ROOF,
			Pgn.GROUP] + Djdn.FADES + Epiphany.FADES + SideGate.FADES + StudentCenter.FADES + ChapelInside.FADES:
		var items := []
		var stack: Array[Node] = [scene.find_child(group, group.begins_with("Djdn") or group in Epiphany.FADES or group in SideGate.FADES, false)]
		if group in ChapelInside.FADES: # (a wall's last bay lies in four places)
			stack = scene.find_children(group, "Node3D", true, false)
		while not stack.is_empty():
			var node: Node = stack.pop_back()
			if node is GeometryInstance3D:
				items.append([node, (node as GeometryInstance3D).cast_shadow])
			stack.append_array(node.get_children())
		_cutaways.append({"name": group, "alpha": 1.0, "items": items})
	# The trees, bamboo and picnic sheds on the chapel's lawns, each on its own.
	var grounds := scene.get_node(ChapelGrounds.GROUP)
	for prop in ChapelGrounds.props():
		var items := []
		for part in grounds.get_node(String(prop["name"])).get_children():
			if part is GeometryInstance3D:
				items.append([part, (part as GeometryInstance3D).cast_shadow])
		_cutaways.append({"name": prop["name"], "alpha": 1.0, "items": items, "prop": prop, "covers": false})
	# The parked cars, each on its own too: the points of each that the cut may not pass, its ends low and its roof further in.
	for car: MeshInstance3D in scene.find_children("Car *", "MeshInstance3D", true, false):
		var box := car.get_aabb()
		var points: Array[Vector3] = []
		for corner in 8:
			var at := box.get_endpoint(corner)
			var up := at.y > box.get_center().y
			points.append(car.global_transform * Vector3(at.x * (0.7 if up else 0.85), box.size.y if up else 0.3, at.z * (0.6 if up else 1.0)))
			if up:
				points.append(car.global_transform * Vector3(at.x * 0.85, box.size.y * 0.6, at.z))
		_cutaways.append({"name": String(car.name), "alpha": 1.0, "items": [[car, car.cast_shadow]], "car": points})

## Whether a cutaway's near plane would slice through such a thing (or leaves it out altogether).
func _sliced(prop: Dictionary) -> bool:
	var back := camera.global_basis.z
	var depth := (camera.position - Vector3(prop["at"].x, 0.0, prop["at"].y)).dot(back)
	var top: float = prop["top"]
	var middle := (float(prop["foot"]) + top) / 2.0 # (where it is widest)
	return minf(depth - middle * back.y - float(prop["half"]), depth - top * back.y) < camera.near

## Whether a cutaway's near plane would slice a parked car (or leaves it out altogether).
func _car_sliced(points: Array[Vector3]) -> bool:
	var back := camera.global_basis.z
	var line := camera.position.dot(back) - camera.near - 0.05
	return points.any(func(point: Vector3) -> bool: return point.dot(back) > line)

## Whether PGN reaches into the frame of the view south over the chapel's lawn, whose near plane would slice it.
func _pgn_in_frame() -> bool:
	return [Pgn.NORTH, Pgn.FACE].any(func(z: float) -> bool:
		return absf((Vector3(Pgn.EAST + Pgn.BAND_OUT, 0.0, z) - camera.position).dot(camera.global_basis.x)) < view_metres.x / 2.0 + 0.5)

## Whether a thing standing on the ground (ChapelGrounds.props) covers the student on the screen: nearer to the
## camera, and its crown or roof over them. Once it does, they must be well clear of it before it stops.
func _covers(prop: Dictionary, did: bool) -> bool:
	var axes := camera.global_basis
	var at: Vector2 = prop["at"]
	var from := Vector3(at.x - student.position.x, 0.0, at.y - student.position.z)
	var margin := 0.7 if did else 0.25
	if from.dot(axes.z) < 0.3 or absf(from.dot(axes.x)) > prop["half"] + margin:
		return false
	var over := from.dot(axes.y)
	var round_ := absf(axes.z.y) * float(prop["half"])
	return over + float(prop["top"]) * axes.y.y + round_ > (student.position.y + 0.1) * axes.y.y - margin \
		and over + float(prop["foot"]) * axes.y.y - round_ < (student.position.y + 1.75) * axes.y.y + margin

## Fades the groups standing between the camera and the student out (they keep casting
## shadows) and back in, and lights the hall while the student is in it.
func _update_cutaways(delta: float, immediate := false) -> void:
	_update_indoors(immediate)
	if _melt > 0.0 or immediate:
		_melt = 0.0 if immediate else maxf(0.0, _melt - delta / MELT)
		(display.material as ShaderMaterial).set_shader_parameter("melt", smoothstep(0.0, 1.0, _melt))
	var p := Gym.gym_local(student.position.x, student.position.z)
	var y := student.level()
	# Which side of the hall the camera is looking at now (it glides between them).
	var side := GymInterior.side_for(face)
	var on_middle := MiddleRoad.view_for(student.position.x, student.position.z) > 0.5
	var facing_south := MiddleRoad.south_for(student.position.z) > 0.5
	var under_arcade := StudentCenter.covered_for(student.position.x, student.position.z) > 0.5
	for cut in _cutaways:
		var hidden: bool
		if cut.has("prop"):
			cut["covers"] = _covers(cut["prop"], cut["covers"])
			hidden = cut["covers"] or _sliced(cut["prop"]) or ChapelGrounds.cleared(cut["prop"]["kind"], student.position.x, student.position.z)
		elif cut.has("car"):
			hidden = _car_sliced(cut["car"])
		elif cut["name"] == MiddleRoad.NORTH_GROUP or cut["name"] == MiddleRoad.SOUTH_GROUP:
			hidden = on_middle and facing_south == (cut["name"] == MiddleRoad.NORTH_GROUP)
		elif cut["name"] == StudentCenter.ROOF_GROUP or cut["name"] == StudentCenter.FRONT_GROUP:
			hidden = under_arcade
		elif cut["name"] == Pgn.GROUP:
			hidden = chapel > 0.4 or (chapel_north > 0.5 and _pgn_in_frame())
		elif cut["name"] == CoveredCourt.ROOF_GROUP:
			hidden = CoveredCourt.under_roof(student.position.x, student.position.z)
		elif cut["name"] == SacredHeart.WALK_ROOF:
			hidden = SacredHeart.in_walk(student.position.x, student.position.z)
		elif cut["name"] in Epiphany.FADES:
			hidden = Epiphany.roof_hidden(cut["name"], student.position.x, student.position.z)
		elif cut["name"] in StudentCenter.FADES:
			hidden = StudentCenter.roof_hidden(cut["name"], student.position.x, student.position.z)
		elif cut["name"] in SideGate.FADES:
			hidden = SideGate.roof_hidden(cut["name"], student.position.x, student.position.z, djdn_front > 0.5)
		elif cut["name"] in ChapelInside.FADES:
			hidden = ChapelInside.hidden(cut["name"], orbit, student.position.x - Chapel.ORIGIN.x if _indoors == "chapel" else -INF)
		elif cut["name"] in Djdn.FADES:
			hidden = Djdn.hidden(cut["name"], student.position.x, student.position.z, student.level())
		else:
			hidden = GymInterior.hidden(cut["name"], p.x, p.y, y, side)
		hidden = hidden and not free_cam.active # flying, everything stands
		var target := 0.0 if hidden else 1.0
		var alpha: float = target if immediate else move_toward(cut["alpha"], target, delta * 2.5)
		if alpha == cut["alpha"] and not immediate:
			continue
		cut["alpha"] = alpha
		for item in cut["items"]:
			var instance: GeometryInstance3D = item[0]
			var cast: int = item[1]
			instance.visible = alpha > 0.0 or (cast != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and not cut.has("car")) # (a car takes its shadow with it)
			instance.transparency = 0.0 if alpha <= 0.0 or alpha >= 1.0 else 1.0 - alpha
			instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if alpha <= 0.0 else cast
	_interior_lights.visible = GymInterior.inside(p.x, p.y)
	# (the free cam flown from in there keeps the lamps, not the windows' light: that would fall on all of the campus)
	_chapel_lights.visible = _indoors == "chapel" or (free_cam.active and Chapel.inside(student.position.x, student.position.z))
	(_chapel_lights.get_node(ChapelInside.WINDOW_LIGHT) as Node3D).visible = _indoors == "chapel"
	_arcade_lights.visible = under_arcade
	_djdn_lights.visible = Djdn.inside(student.position.x, student.position.z)
	var closed := djdn_in > 0.5 and not free_cam.active
	_wing_solid.visible = closed
	_wing_open.visible = not closed
	_cafe_room.visible = not closed
	var sectioned := Djdn.sectioned(student.position.x, student.position.z) and not free_cam.active
	if sectioned != _djdn_sectioned:
		_djdn_sectioned = sectioned
		if _section_fill == null:
			_section_fill = StandardMaterial3D.new()
			_section_fill.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			_section_fill.albedo_color = CUT_COLOR
			_section_fill.cull_mode = BaseMaterial3D.CULL_DISABLED
			_section_fill.disable_fog = true
		for cut in _cutaways:
			if cut["name"] == Djdn.ROOMS_GROUP:
				for item in cut["items"]:
					var part: GeometryInstance3D = item[0]
					if sectioned:
						_djdn_own[part] = part.material_override
					part.material_override = _section_fill if sectioned else _djdn_own.get(part)
	# The plots' tags hide inside the gym and on the middle road (PGN's would hang in front).
	for label in _plot_labels:
		(label as Label3D).visible = show_plots and not _interior_lights.visible and not on_middle

## Shows or hides the reserved plots' names and outlines (F3).
func _show_plots(on: bool) -> void:
	show_plots = on
	for mark in _plot_marks:
		(mark as Node3D).visible = on
	for label in _plot_labels:
		(label as Label3D).visible = on

func _cut_alpha(group: String) -> float:
	for cut in _cutaways:
		if cut["name"] == group:
			return cut["alpha"]
	return -1.0

# --- Checks and captures ----------------------------------------------------------

## The material overrides of a fade group's meshes, in order (checks).
func _overrides(group: String) -> Array:
	var found := []
	for cut in _cutaways:
		if cut["name"] == group:
			for item in cut["items"]:
				found.append((item[0] as GeometryInstance3D).material_override)
	return found

## Walks the student in a direction (world x/z) until done() says so, for at most 20 s (checks).
func _walk_until(direction: Vector2, done: Callable) -> void:
	for i in 600:
		if done.call():
			return
		student.move(direction, false, 1.0 / 30.0, 0.0)

## Walks with a direction key held for some frames, steered as the game steers it (checks).
func _hold(direction: Vector2, frames: int) -> void:
	for i in frames:
		var turn := -PI / 2.0 * _control_turns(direction)
		student.move(Vector2(cos(turn), -sin(turn)) * direction.x + Vector2(sin(turn), cos(turn)) * direction.y, false, 1.0 / 30.0, 0.0)
		_update_camera(1.0 / 30.0)

func _all_visible(xs: Array, ys: Array, zs: Array) -> bool:
	for x in xs:
		for y in ys:
			for z in zs:
				var p := camera.unproject_position(Vector3(x, y, z))
				if p.x < 0 or p.y < 0 or p.x > viewport.size.x or p.y > viewport.size.y:
					return false
	return true

## The mean of an outline's points (a plot's rough middle, for the checks).
static func _centre(outline: Array) -> Vector2:
	var sum := Vector2.ZERO
	for p in outline:
		sum += p
	return sum / maxf(1.0, outline.size())

## World x/z of a point in the gym's local frame.
static func _gym_world(lx: float, lz: float) -> Vector2:
	return Vector2(Gym.FRONT_X - lz, lx + Gym.SHIFT)

## Walks the student in world direction for steps of 0.05 s, the camera following.
func _walk(direction: Vector2, steps: int) -> void:
	for i in steps:
		student.move(direction, false, 0.05)
		_update_camera(0.05)

## The views round the chapel: its two sides from its lawns, the trees that step aside, the APS road before it.
func _chapel_view_checks(checks: Dictionary) -> void:
	var stand := func(x: float, z: float, zoom: float) -> Vector3:
		student.place(x, z)
		_set_zoom(zoom, true)
		_snap_follow()
		_update_camera(1.0)
		_update_cutaways(0.0, true)
		return -camera.global_basis.z
	var depth := func(at: Vector3) -> float: return (at - camera.position).dot(-camera.global_basis.z)
	var alpha := func(group: String) -> float:
		for cut in _cutaways:
			if cut["name"] == group:
				return cut["alpha"]
		return -1.0
	# From the north lawn it faces south at the chapel, all of APS behind the camera cut away.
	var ahead: Vector3 = stand.call(-8.0, 28.0, 40.0)
	checks.chapel_north_view = ahead.dot(Vector3.BACK) > 0.9 and camera.near > depth.call(Vector3(-8.0, 0.0, 5.0)) \
		and camera.near < depth.call(Vector3(-8.0, 1.0, 24.0)) and _all_visible([-8.0], [0.0, 1.7], [28.0])
	# From its parking PGN is gone (it would stand before the camera), its shadow stays.
	stand.call(CHAPEL_SPOT.x, CHAPEL_SPOT.y, 56.0)
	var pgn_gone: bool = alpha.call(Pgn.GROUP) == 0.0
	stand.call(-58.0, 34.0, 40.0)
	var pgn_back: bool = alpha.call(Pgn.GROUP) == 1.0
	# (and from the north lawn once the frame is wide enough to reach it)
	stand.call(-36.0, 13.2, 84.0)
	pgn_gone = pgn_gone and alpha.call(Pgn.GROUP) == 0.0
	stand.call(-20.0, 13.2, 40.0)
	checks.pgn_steps_aside = pgn_gone and pgn_back and alpha.call(Pgn.GROUP) == 1.0
	# On the APS road the chapel behind the camera is cut away; zoomed far out it is there, seen from high enough
	# that the road shows over its roof.
	ahead = stand.call(0.0, 7.5, 40.0)
	var cut_away: bool = aps_cut == 1.0 and camera.near > depth.call(Vector3(0.0, Chapel.FLOOR, 45.0)) and camera.near < depth.call(Vector3(0.0, 0.0, 12.0))
	ahead = stand.call(0.0, 7.5, 84.0)
	checks.aps_road_clear = cut_away and aps_cut == 0.0 and camera.near < 1.0 and rad_to_deg(asin(-ahead.y)) > ROOF_PITCH - 0.5
	# A tree of the south lawn fades while the student is behind it, and only then.
	var tree := ChapelGrounds.props().filter(func(prop: Dictionary) -> bool: return prop["kind"] == "south tree")[3] as Dictionary
	stand.call(tree["at"].x, tree["at"].y - 1.6, 40.0)
	var gone: float = alpha.call(tree["name"])
	stand.call(tree["at"].x + 6.0, 89.6, 40.0)
	checks.trees_step_aside = gone == 0.0 and alpha.call(tree["name"]) == 1.0
	# Holding S walks from the APS road over the kerb and on across the lawn, although the camera turns right round;
	# pressed anew it leads back the other way, now towards the camera.
	var x := -24.0
	while range(32, 90).any(func(k: int) -> bool: return World.blocked(x, k / 4.0)):
		x += 0.25
	stand.call(x, 8.0, 40.0)
	_control_turns(Vector2.ZERO)
	_hold(Vector2(0, 1), 200)
	var over := student.position.z > 15.0 and absf(student.position.x - x) < 0.6 and chapel_north > 0.9
	_control_turns(Vector2.ZERO)
	_hold(Vector2(0, 1), 200)
	_control_turns(Vector2.ZERO)
	checks.lawn_keys_hold = over and student.position.z < 9.0 and chapel_north < 0.1
	# From the end of the south walk to the Formation Center's front it turns the short way, by the west.
	var last: Vector2 = ChapelGrounds.SOUTH_WALK[-1]
	stand.call(last.x, last.y + 2.5, 40.0)
	var short_way := true
	for i in 200:
		student.move(Vector2(-0.4 if student.position.x > 30.4 else 0.0, -1), false, 1.0 / 30.0, 0.0)
		_update_camera(1.0 / 30.0)
		short_way = short_way and _turns() < 0.05 and _turns() > -1.05
	checks.formation_short_way = short_way and formation > 0.95 and (-camera.global_basis.z).dot(Vector3.LEFT) > 0.9

## The same with all that a frame of the game does on the way through a door (checks).
func _hold_through(direction: Vector2, frames: int) -> void:
	for i in frames:
		_hold(direction, 1)
		_update_cutaways(1.0 / 30.0)
		_swing_doors(1.0 / 30.0)

## The chapel inside: built, entered by its glass doors, its own view, the altar and the side rooms reached.
func _chapel_inside_checks(checks: Dictionary) -> void:
	var stand := func(x: float, z: float, zoom: float) -> void:
		var there := Chapel.to_world(Vector2(x, z))
		student.place(there.x, there.y)
		_set_zoom(zoom, true)
		_control_turns(Vector2.ZERO)
		_snap_follow()
		_update_camera(1.0)
		_update_cutaways(0.0, true)
		_swing_doors(0.0, true)
	var here := func() -> Vector2: return Chapel.to_chapel(student.position.x, student.position.z)
	var hall_node := scene.get_node(ChapelInside.GROUP)
	checks.chapel_inside_built = hall_node.get_node_or_null(ChapelInside.ONLY) != null and _chapel_lights.get_child_count() > 10 and _leaves.size() == 22
	# In at the middle door with one key, up to the pews, the view already the hall's own: turned as everywhere, looking down
	# into it, the altar's saints in it. The door swings open before the student and shuts behind.
	stand.call(-9.0, 0.0, 40.0)
	var outside_mask := camera.cull_mask
	var door: Array = _leaves.filter(func(leaf: Array) -> bool: return leaf[1].distance_to(Chapel.to_world(Vector2(Chapel.GLASS_X, 0.0))) < 0.3)[0]
	var opened := false
	for i in 60:
		_hold_through(Vector2(0, -1), 4)
		opened = opened or door[2] > 1.2
	var forward := -camera.global_basis.z
	checks.walk_into_chapel = _indoors == "chapel" and (here.call() as Vector2).x > 8.0 and absf((here.call() as Vector2).y) < 0.3 \
		and absf(student.position.y - Chapel.FLOOR) < 0.05 and _chapel_lights.visible
	checks.chapel_doors_swing = opened and door[2] == 0.0
	checks.chapel_inside_view = is_equal_approx(target_width, ChapelInside.WIDTH) and absf(atan2(-forward.z, forward.x) - orbit) < 0.01 \
		and absf(rad_to_deg(asin(-forward.y)) - ChapelInside.PITCH) < 0.5 \
		and _all_visible([Chapel.ORIGIN.x + Altar.WALL], [Chapel.FLOOR, Chapel.FLOOR + 4.5], [Chapel.ORIGIN.y - 6.0, Chapel.ORIGIN.y + 6.0]) \
		and _all_visible([student.position.x], [student.position.y, student.position.y + 1.83], [student.position.z])
	# In there only the hall is drawn, against the dark, and nothing of the outside but the glass storey.
	var alone := outside_mask == OUTSIDE_MASK and camera.cull_mask == CHAPEL_MASK and environment.background_mode == Environment.BG_COLOR
	for shown: VisualInstance3D in [student.sprite, student.contact, camera.get_node("PixelEdges")]:
		alone = alone and shown.layers & CHAPEL_MASK != 0
	var chapel_node := scene.get_node(Chapel.GROUP)
	for part in chapel_node.get_node(Chapel.OUTSIDE).find_children("*", "VisualInstance3D", true, false):
		alone = alone and (part as VisualInstance3D).layers & CHAPEL_MASK == 0
	for part in hall_node.get_node(ChapelInside.ONLY).find_children("*", "VisualInstance3D", true, false):
		alone = alone and (part as VisualInstance3D).layers & OUTSIDE_MASK == 0
	checks.chapel_alone_inside = alone and sun.layers & CHAPEL_MASK == 0
	# Turned either way with Q and E, the wall seen edge on is without its windows and lamps, which would hang before the altar.
	var rest := orbit
	var swapped := true
	for turn: float in [-ORBIT_MAX, ORBIT_MAX]:
		orbit = turn
		_update_cutaways(0.0, true)
		swapped = swapped and _cut_alpha(ChapelInside.SOUTH) == (0.0 if turn > 0.0 else 1.0) and _cut_alpha(ChapelInside.NORTH) == (1.0 if turn > 0.0 else 0.0)
	orbit = rest
	_update_cutaways(0.0, true)
	checks.chapel_windows_swap = swapped
	# The same key back out again, and the width from before.
	_control_turns(Vector2.ZERO)
	_hold_through(Vector2(0, 1), 200)
	checks.walk_out_of_chapel = _indoors == "" and (here.call() as Vector2).x < -3.0 and is_equal_approx(target_width, 40.0) \
		and camera.cull_mask == OUTSIDE_MASK and not _chapel_lights.visible
	# Out by a side door and in again, one key held each way although the camera turns round to that side.
	var by_door := Chapel.beside((Chapel.side_door(1).x + Chapel.side_door(1).y) / 2.0, -1.6)
	stand.call(by_door.x, by_door.y, ChapelInside.WIDTH)
	_hold_through(Vector2(1, 0), 45)
	var out: Vector2 = here.call()
	var went_out := _indoors == "" and Chapel.by_wall(out).y > 0.4 and absf(out.x - by_door.x) < 0.4
	stand.call(out.x, out.y, 30.0)
	_hold_through(Vector2(0, -1), 45)
	checks.chapel_side_doors = went_out and _indoors == "chapel" and absf((here.call() as Vector2).x - out.x) < 0.4
	# Everywhere in there can be walked to from the middle door: both side aisles, the platform behind the table, each
	# side door, both rooms to their far ends; the pews, the altar and the furniture stand in the way.
	var seen := {Vector2i(2, 0): true}
	var next: Array[Vector2i] = [Vector2i(2, 0)]
	while not next.is_empty():
		var cell: Vector2i = next.pop_back()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var to := cell + step
			var p := Vector2(to) * 0.25
			if seen.has(to) or not Chapel.in_hall(p):
				continue
			var there := Chapel.to_world(p)
			if not World.blocked(there.x, there.y):
				seen[to] = true
				next.append(to)
	var reached := func(p: Vector2) -> bool: return range(-1, 2).any(func(i: int) -> bool: return range(-1, 2).any(func(k: int) -> bool: return seen.has(Vector2i((p * 4.0).round()) + Vector2i(i, k))))
	var free := true
	var solid := true
	for side: float in [-1.0, 1.0]:
		for bay in Chapel.BAYS:
			free = free and reached.call(Chapel.beside((Chapel.side_door(bay).x + Chapel.side_door(bay).y) / 2.0, -0.7, side))
		for p: Vector2 in [Vector2(29.3, 1.0), Vector2(26.0, 5.5), Vector2(28.75, 9.0), Vector2(28.75, 16.4)]:
			free = free and reached.call(Vector2(p.x, p.y * side))
		for p: Vector2 in [Vector2(6.0, 4.0), Vector2(20.0, 3.0), Vector2(27.7, 0.8), Vector2(32.0, 1.5), Vector2(31.9, Altar.SIDE_ALTAR), Vector2(30.4, 11.8), Vector2(32.1, 12.0)]:
			var there := Chapel.to_world(Vector2(p.x, p.y * side))
			solid = solid and World.blocked(there.x, there.y)
	checks.chapel_hall_walkable = free and solid
	# Up the platform's steps from the aisle, and into the south room: the hall's side wall cut away, the student whole.
	# Before the platform the altar stands whole in the view, up to the stars.
	stand.call(22.0, 0.0, ChapelInside.WIDTH)
	checks.chapel_altar_framed = _all_visible([Chapel.ORIGIN.x + Altar.WALL], [Chapel.FLOOR, Chapel.FLOOR + ChapelInside.ALTAR_CROWN], [Chapel.ORIGIN.y - 6.0, Chapel.ORIGIN.y + 6.0])
	_hold_through(Vector2(0, -1), 40)
	checks.chapel_platform = absf(student.position.y - Chapel.FLOOR - Altar.STAGE_TOP) < 0.05 and (here.call() as Vector2).x < Altar.TABLE.position.x
	stand.call(24.9, 5.6, ChapelInside.WIDTH)
	_hold_through(Vector2(1, 0), 80)
	_hold_through(Vector2.ZERO, 60)
	var in_room: Vector2 = here.call()
	var toward := -camera.global_basis.z
	checks.chapel_side_room = in_room.y > 8.5 and _indoors == "chapel" and nave_room > 0.9 \
		and (student.position - camera.position).dot(toward) > camera.near and _all_visible([student.position.x], [student.position.y, student.position.y + 1.83], [student.position.z]) \
		and (Vector3(Chapel.ORIGIN.x + 23.0, Chapel.FLOOR + 1.0, student.position.z) - camera.position).dot(toward) < camera.near
	# Wherever they stand by the end of the hall's side walls, however the view is turned, no wall is left before them
	# (from the knees up: right beside a pillar its foot stands before their shoes).
	var rest_turn := orbit
	var open := true
	for turn: float in [-ORBIT_MAX, 0.0, rest_turn, ORBIT_MAX]:
		orbit = turn
		for p: Vector2 in [Vector2(24.6, 5.9), Vector2(25.3, 6.6), Vector2(26.5, 6.0), Vector2(31.0, 5.0), Vector2(24.6, 7.4), Vector2(28.75, 9.0)]:
			for side: float in [-1.0, 1.0]:
				stand.call(p.x, p.y * side, ChapelInside.WIDTH)
				var back := camera.global_basis.z
				for up: float in [0.6, 1.7]:
					for aside: float in [-0.3, 0.3]:
						var from := student.position + Vector3(0, up, 0) + camera.global_basis.x * aside
						for i in range(1, 60):
							var at := from + back * i * 0.25
							var q := Chapel.to_chapel(at.x, at.z)
							if (at - camera.position).dot(-back) < camera.near:
								break
							if q.x < 24.0 and q.x > 1.0 and at.y < Chapel.FLOOR + 4.8 and absf(q.y) > Chapel.beside(0.0, 0.0).y - 0.222 * (q.x - Chapel.SIDE.x) - 0.45 and absf(q.y) < Chapel.beside(0.0, 0.0).y - 0.222 * (q.x - Chapel.SIDE.x) + 0.3:
								open = false
	orbit = rest_turn
	checks.chapel_openings_clear = open
	# From halfway up the aisle on, however the view is turned, no side wall stands before a side altar; outside they are whole.
	var altars_clear := true
	for turn: float in [-ORBIT_MAX, -rest_turn, rest_turn, ORBIT_MAX]:
		orbit = turn
		for x: float in [12.5, 18.0, 22.5]:
			stand.call(x, 0.0, ChapelInside.WIDTH)
			var back := camera.global_basis.z
			for across: float in [3.7, 5.04, 6.4]:
				for side: float in [-1.0, 1.0]:
					for up: float in [0.2, 1.0, 2.5, 4.0]: # (its plinth's outer corner may touch a pillar's top)
						var from := Vector3(Chapel.ORIGIN.x + 31.45, Chapel.FLOOR + up, Chapel.ORIGIN.y + across * side)
						for i in range(1, 80):
							var at := from + back * i * 0.2
							var q := Chapel.to_chapel(at.x, at.z)
							var by := Chapel.by_wall(q)
							var stands := _cut_alpha(Chapel.END_SOUTH if q.y > 0.0 else Chapel.END_NORTH) > 0.0
							if at.y < Chapel.FLOOR + 4.82 and by.y > -0.5 and by.y < 0.3 and by.x > 0.0 and by.x < (Chapel.BAY * Chapel.BAYS + 0.1 if stands else ChapelInside.END_AT):
								altars_clear = false
	orbit = rest_turn
	stand.call(-14.0, 0.0, 56.0)
	checks.chapel_side_altars_clear = altars_clear and _cut_alpha(Chapel.END_SOUTH) == 1.0 and _cut_alpha(Chapel.END_NORTH) == 1.0

## The gym inside: built, entered by its doorways and side entrance, its storeys,
## stairs, bleacher rows, stage and backstage reachable, the cutaway and the hall view.
func _gym_inside_checks(checks: Dictionary, gym_node: Node3D) -> void:
	var interior := gym_node.find_child("Interior", false, false)
	var lights := gym_node.find_child("InteriorLights", false, false)
	checks.gym_interior_built = interior != null and interior.find_child("Court", false, false) != null \
		and interior.find_child("WELCOME ANGELITES", false, false) != null and lights.get_child_count() > 20
	# In through the left doorway from its landing: in the west half the camera glides
	# round to face the west stand, the roof is cut away and the hall is lit.
	var door := _gym_world(Gym.LEFT_DOOR, 0.4)
	student.place(door.x, door.y)
	_snap_follow()
	_walk(Vector2(1, 0), 60)
	_update_cutaways(0.0, true)
	var inside := Gym.gym_local(student.position.x, student.position.z)
	checks.walk_into_gym = Gym.inside(student.position.x, student.position.z) and inside.y < -3.0 \
		and is_equal_approx(student.level(), GymInterior.FLOOR) and arena > 0.9 \
		and (-camera.global_basis.z).dot(Vector3.LEFT) > 0.75 and _cut_alpha("Roof") == 0.0 and _interior_lights.visible
	# The lobby and the stand above it are two storeys at one spot; the back has two
	# open doorways like the front.
	var aisle := _gym_world(90.0, -10.0)
	var back_door := _gym_world(Gym.LEFT_DOOR, -40.8)
	checks.gym_floor_levels = is_equal_approx(World.floor_height(aisle.x, aisle.y, GymInterior.FLOOR), GymInterior.FLOOR) \
		and is_equal_approx(World.floor_height(aisle.x, aisle.y, GymInterior.DECK), GymInterior.DECK) \
		and is_equal_approx(World.floor_height(aisle.x, aisle.y), GymInterior.FLOOR) \
		and not World.blocked(back_door.x, back_door.y) and is_equal_approx(World.floor_height(back_door.x, back_door.y), GymInterior.FLOOR)
	# Up the stair on the right of the entry corridor (as in the photo), away from the
	# door to the stand's aisle by the court rail (no falling off).
	var foot := _gym_world(83.0, -1.0)
	student.place(foot.x, foot.y)
	_walk(Vector2(1, 0), 160)
	inside = Gym.gym_local(student.position.x, student.position.z)
	checks.gym_stairs_to_stand = is_equal_approx(student.level(), GymInterior.DECK) and inside.y < -10.5
	# Along the aisle, then up the rows (one run between the stairs) to the top.
	_walk(Vector2(0, 1), 30)
	_walk(Vector2(-1, 0), 120)
	checks.gym_bleacher_rows = student.level() > GymInterior.DECK + 3.9 \
		and not is_nan(GymInterior.deck_at(90.0, -5.0)) and not is_nan(GymInterior.deck_at(100.0, -35.0))
	# Up there the camera closes in to the low side view, facing the stand (west).
	for i in 90:
		_glide_zoom()
		_update_camera(1.0 / 30.0)
	_update_cutaways(0.0, true)
	var pitch := rad_to_deg(asin(camera.global_basis.z.y))
	checks.gym_side_view_on_stands = perch > 0.95 and absf(pitch - PERCH_PITCH) < 1.5 and is_equal_approx(target_width, PERCH_WIDTH) \
		and (-camera.global_basis.z).dot(Vector3.LEFT) > 0.75
	var stand_cut := _cut_alpha("WestStands") == 1.0 and _cut_alpha("EastStands") == 0.0
	# Down the east stand's north stair, away from the court to the back doorway's passage.
	var top := _gym_world(83.0, -31.0)
	student.place(top.x, top.y, GymInterior.DECK)
	_walk(Vector2(1, 0), 100)
	inside = Gym.gym_local(student.position.x, student.position.z)
	checks.gym_east_stair = is_equal_approx(student.level(), GymInterior.FLOOR) and inside.y < -39.4
	# The camera faces the student's own half: the east stand from the west half's side
	# of the hall when in the east half (L), the west stand when in the west half (R).
	var east_half := _gym_world(100.5, -26.0)
	student.place(east_half.x, east_half.y)
	_snap_follow()
	_update_camera(1.0)
	var faces_east := (-camera.global_basis.z).dot(Vector3.RIGHT) > 0.9
	var west_half := _gym_world(100.5, -15.0)
	student.place(west_half.x, west_half.y)
	_snap_follow()
	_update_camera(1.0)
	checks.gym_faces_sides = faces_east and (-camera.global_basis.z).dot(Vector3.LEFT) > 0.9
	# The cutaway: what stands between the camera and the student goes, by side.
	checks.gym_cutaway = stand_cut and GymInterior.hidden("WestWalls", 90.0, -6.0, GymInterior.FLOOR, "R") \
		and not GymInterior.hidden("WestStands", 90.0, -6.0, GymInterior.FLOOR, "R") \
		and GymInterior.hidden("WestStands", 100.0, -25.0, GymInterior.FLOOR, "L") \
		and GymInterior.hidden("FrontWall", 100.0, -25.0, GymInterior.FLOOR, "L") \
		and not GymInterior.hidden("FrontWall", 100.0, -15.0, GymInterior.FLOOR, "R") \
		and GymInterior.hidden("BackWall", 100.0, -15.0, GymInterior.FLOOR, "R") \
		and GymInterior.hidden("Ceiling5W", 100.0, -25.0, GymInterior.FLOOR, "L") \
		and not GymInterior.hidden("Ceiling5E", 100.0, -25.0, GymInterior.FLOOR, "L") \
		and GymInterior.hidden("Ceiling2W", 100.0, -20.5, GymInterior.FLOOR, "F") \
		and not GymInterior.hidden("Ceiling10E", 100.0, -20.5, GymInterior.FLOOR, "F") \
		and not GymInterior.hidden("Roof", 60.0, 5.0, 0.0, "F")
	# Up the long stair along the west side wall onto the stage; the stage front curves.
	var steps := _gym_world(127.0, -11.8)
	student.place(steps.x, steps.y)
	_snap_follow()
	_walk(Vector2(0, 1), 60)
	var middle_front := GymInterior.stage_front(GymInterior.SIDE_DOOR)
	checks.gym_stage_reachable = is_equal_approx(student.level(), GymInterior.STAGE_TOP) \
		and middle_front < GymInterior.stage_front(-13.0) and is_equal_approx(GymInterior.stage_front(-11.2), GymInterior.STAGE_CORNER) \
		and GymInterior.end_wall(-0.4) < GymInterior.end_wall(-8.0) and is_equal_approx(GymInterior.end_wall(GymInterior.WEST), GymInterior.STAGE_CORNER)
	for i in 90:
		_glide_zoom()
		_update_camera(1.0 / 30.0)
	pitch = rad_to_deg(asin(camera.global_basis.z.y))
	checks.gym_side_view_on_stage = perch > 0.95 and absf(pitch - PERCH_PITCH) < 1.5 \
		and (-camera.global_basis.z).dot(Vector3.BACK) > 0.75 \
		and _all_visible([student.position.x], [student.position.y, student.position.y + 1.83], [student.position.z])
	# From the stage through the west door, down into the backstage room.
	var wing := _gym_world(137.0, -12.0)
	student.place(wing.x, wing.y, GymInterior.STAGE_TOP)
	_walk(Vector2(-1, 0), 40)
	inside = Gym.gym_local(student.position.x, student.position.z)
	checks.gym_backstage = is_equal_approx(student.level(), GymInterior.FLOOR) and inside.y > -8.6
	# From the lane up the side entrance's steps under the balcony.
	student.place(78.5, 64.0)
	_snap_follow()
	_walk(Vector2(0, 1), 60)
	# The ramp up to it is one slope, its sides let down to the lane: no step anywhere on it.
	var smooth := true
	for lz: float in [Gym.SIDE_DOOR, Gym.SIDE_DOOR - 2.7, Gym.SIDE_DOOR + 2.7]:
		for k in 40:
			var here := _gym_world(66.0 + k * 0.2, lz)
			var next := _gym_world(66.2 + k * 0.2, lz)
			smooth = smooth and absf(World.floor_height(next.x, next.y) - World.floor_height(here.x, here.y)) < 0.06
	var flare := _gym_world(70.0, Gym.SIDE_DOOR + 4.3)
	checks.gym_side_ramp = smooth and is_equal_approx(World.floor_height(78.5, 62.0), Gym.APRON_Y) \
		and World.floor_height(flare.x, flare.y) < Gym.APRON_Y + 0.1
	# Inside, only the gym is drawn, against the dark; outside, all but what belongs in there.
	_update_cutaways(0.0, true)
	var hall_node := gym_node.get_node("Interior").get_child(0) as VisualInstance3D
	var only_gym := camera.cull_mask == INSIDE_MASK and environment.background_mode == Environment.BG_COLOR
	for shown: VisualInstance3D in [student.sprite, student.contact, sun, camera.get_node("PixelEdges"), _interior_lights.get_child(0)]:
		only_gym = only_gym and shown.layers & INSIDE_MASK != 0
	var elsewhere := scene.find_child("PGN", false, false)
	for part in ([] if elsewhere == null else elsewhere.find_children("*", "VisualInstance3D", true, false)):
		only_gym = only_gym and (part as VisualInstance3D).layers & INSIDE_MASK == 0
	var entrance := Vector2(student.position.x, student.position.z)
	student.place(GYM_SPOT.x, GYM_SPOT.y)
	_update_cutaways(0.0, true)
	checks.gym_alone_inside = only_gym and (hall_node == null or hall_node.layers & INSIDE_MASK != 0) \
		and camera.cull_mask == OUTSIDE_MASK and environment.background_mode == Environment.BG_SKY \
		and gym_node.find_child(GymInterior.ONLY_INSIDE, true, false) != null
	student.place(entrance.x, entrance.y)
	# Holding one key walks straight in at the left door, on across the hall's middle line and, turned
	# round, straight out again, although the camera swings round on the way.
	var outside := _gym_world(Gym.LEFT_DOOR, 3.0)
	student.place(outside.x, outside.y)
	_snap_follow()
	_control_turns(Vector2.ZERO)
	_hold(Vector2(0, -1), 90)
	var came_in := Gym.gym_local(student.position.x, student.position.z)
	var mid_hall := _gym_world(100.5, -14.0)
	student.place(mid_hall.x, mid_hall.y)
	_snap_follow()
	_control_turns(Vector2.ZERO)
	_hold(Vector2(0, 1), 170) # (the camera faces west here: S walks east)
	var went_over := Gym.gym_local(student.position.x, student.position.z)
	var by_door := _gym_world(Gym.LEFT_DOOR, -3.0)
	student.place(by_door.x, by_door.y)
	_snap_follow()
	_control_turns(Vector2.ZERO)
	_hold(Vector2(0, -1), 110)
	var went_out := Gym.gym_local(student.position.x, student.position.z)
	_control_turns(Vector2.ZERO)
	checks.gym_keys_hold_straight = came_in.y < -3.0 and absf(came_in.x - Gym.LEFT_DOOR) < 0.6 \
		and went_over.y < -26.0 and absf(went_over.x - 100.5) < 0.6 and went_out.y > 3.0 and absf(went_out.x - Gym.LEFT_DOOR) < 0.6
	# The hall's side view takes in the court's edge, the far stand and its windows; on the stage the
	# floor before the student stays, and the hoop in front of the banner goes.
	student.place(east_half.x, east_half.y)
	_snap_follow()
	_set_zoom(ARENA_WIDTH, true)
	_update_camera(1.0)
	var top_window := _gym_world(100.5, GymInterior.E_IN)
	var hall_framed := _all_visible([student.position.x], [student.position.y, student.position.y + 1.83], [student.position.z]) \
		and _all_visible([top_window.x], [6.0, 10.3], [top_window.y])
	var on_stage := _gym_world(133.0, Gym.SIDE_DOOR)
	student.place(on_stage.x, on_stage.y, GymInterior.STAGE_TOP)
	_snap_follow()
	_update_camera(1.0)
	_update_cutaways(0.0, true)
	var before_stage := _gym_world(125.0, Gym.SIDE_DOOR)
	checks.gym_views_framed = hall_framed and _cut_alpha("SouthHoop") == 0.0 \
		and (Vector3(before_stage.x, GymInterior.FLOOR, before_stage.y) - camera.position).dot(-camera.global_basis.z) > camera.near + 1.0
	student.place(78.5, 64.0)
	_snap_follow()
	_walk(Vector2(0, 1), 60)
	checks.gym_side_entrance = Gym.inside(student.position.x, student.position.z) \
		and is_equal_approx(student.level(), GymInterior.FLOOR) and arena > 0.9 and gable < 0.1
	# Key 0: centre court, the low view facing the stage.
	_choose_framing(9)
	_set_zoom(ARENA_WIDTH, true)
	_update_camera(1.0)
	var forward := -camera.global_basis.z
	checks.gym_inside_view = arena > 0.99 and forward.dot(Vector3.BACK) > 0.75 \
		and absf(rad_to_deg(asin(-forward.y)) - ARENA_PITCH) < 1.5 \
		and _all_visible([student.position.x], [student.position.y, student.position.y + 1.83], [student.position.z])

func _verify_and_capture() -> void:
	var checks := {}
	var wait := int(_args.get("frames", "20"))
	for i in wait:
		await get_tree().process_frame
	var walk_time := float(_args.get("walk", "0"))
	while walk_time > 0.0:
		student.move(Vector2(1, 0), false, 1.0 / 60.0)
		_update_camera(1.0 / 60.0)
		walk_time -= 1.0 / 60.0
		await get_tree().process_frame
	if _args.has("test"):
		checks.sprite_lit_alpha_cut = student.sprite.shaded and student.sprite.alpha_cut == SpriteBase3D.ALPHA_CUT_DISCARD
		checks.sprite_casts_shadow = student.sprite.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		checks.sun_shadows = sun.shadow_enabled
		var wing := scene.find_child("CanteenWing", false, false) as Node3D
		checks.canteen_built = wing != null and wing.find_child("APS CANTEEN", false, false) != null
		checks.stall_signs = wing != null and wing.find_child("GRANNY JINGS", false, false) != null
		# The canteen's sign faces west, across the patio.
		checks.canteen_faces_patio = wing != null and (wing.global_basis * Vector3.BACK).dot(Vector3.LEFT) > 0.99
		checks.box_count = world.box_count > 1000
		checks.entrance_column_blocks = World.blocked(3.4, 3.05) and not World.blocked(0, 3.05)
		var pier := World.canteen_world(46.25, 1.45)
		checks.canteen_pier_blocks = World.blocked(pier.x, pier.y)
		var gap := World.canteen_world(51, 2.68)
		var rail := World.canteen_world(45, 2.68)
		checks.rail_gap_open = not World.blocked(gap.x, gap.y) and World.blocked(rail.x, rail.y)
		checks.stair_tower_solid = World.blocked(33.9, -1.0)
		var canteen_hall := World.canteen_world(51, 0)
		checks.canteen_floor = is_equal_approx(World.floor_height(canteen_hall.x, canteen_hall.y), 0.45)
		# Road in the bend, lawn inside it, patio outside it.
		checks.bend_is_road = is_equal_approx(World.floor_height(17.7, 11.3), -0.19) and not World.blocked(17.7, 11.3)
		checks.bend_lawn_walkable = not World.blocked(12.5, 18.0) and is_equal_approx(World.floor_height(12.5, 18.0), ChapelGrounds.GRASS_Y)
		checks.patio_walkable = not World.blocked(25.0, 2.0) and not World.blocked(30.6, 24.0)
		# Beside APS: the paved lane north of the canteen's tip and the parking lane by the
		# Covered Court are walkable at their heights; the patio's street lights are solid.
		checks.yard_walkable = not World.blocked(45.5, 10.0) and is_equal_approx(World.floor_height(45.5, 10.0), BesideAps.LANE_Y) 			and not World.blocked(50.7, 30.0) and is_equal_approx(World.floor_height(50.7, 30.0), BesideAps.PARKING_Y)
		checks.yard_props_block = World.blocked(26.9, 18.4)
		# The pergola island: walkable at its height between the pillars and the tables;
		# the pillars, the tables and the palm bowls are solid.
		checks.pergola_island = not World.blocked(45.8, 27.2) and is_equal_approx(World.floor_height(45.8, 27.2), BesideAps.ISLAND_Y) 			and World.blocked(BesideAps.PILLAR_X[0], BesideAps.PILLAR_Z[1]) and World.blocked(BesideAps.TABLE_X, BesideAps.TABLES[0]) 			and World.blocked(BesideAps.BOWLS[0].x, BesideAps.BOWLS[0].y) and World.blocked(BesideAps.TABLE_X, BesideAps.SHEDS[1]) \
			and not World.blocked(45.0, BesideAps.SHEDS[1] + 1.6)
		# The corner at the canteen tip's foot: walkable on its pavers, the umbrella tables solid.
		checks.tip_corner = not World.blocked(43.2, 25.6) and is_equal_approx(World.floor_height(43.2, 25.6), BesideAps.PATIO_Y) \
			and World.blocked(BesideAps.UMBRELLAS[0].x, BesideAps.UMBRELLAS[0].y) and World.blocked(38.0, 24.0)
		# The corner garden is planted, not walkable; the road turning past it is.
		checks.left_garden_blocks = World.blocked(-58.0, 8.0) and not World.blocked(-52.0, 10.0)
		# The shared campus plan: every building, the closed road loop, reserved plots.
		checks.plan_loaded = CampusPlan.PLOTS.size() == 29 and CampusPlan.PLOTS["aps"]["built"] \
			and not CampusPlan.PLOTS.has("corazon") and not CampusPlan.PLOTS.has("srh")
		checks.road_loop_closed = Roads.points()[0].distance_to(Roads.points()[-1]) < 0.01
		# The road's lookup grid gives what measuring every segment gives, on campus and off it.
		var grid_exact := true
		var scatter := RandomNumberGenerator.new()
		scatter.seed = 11
		for i in 4000:
			var p := Vector2(scatter.randf_range(-230.0, 160.0), scatter.randf_range(-50.0, 190.0))
			grid_exact = grid_exact and Roads.across(p.x, p.y) == Roads.across_all(p.x, p.y)
		checks.road_grid_exact = grid_exact
		checks.plots_reserved = Plots.occupied(-197.1, 43.6) and not Plots.occupied(76.8, -7.1) and not Plots.occupied(-8.7, 58.1)
		# The layout reference: the Student Center (built now, so no longer a plot) between
		# the boulevard and the Main Building, and every plot painted with its name and
		# outlined in dashes.
		checks.plots_layout = not Plots.occupied(-120.0, 84.0) and not Plots.occupied(-120.0, 100.0) and Plots.occupied(-117.1, 139.5) \
			and CampusPlan.PLOTS["student"]["built"] and CampusPlan.PLOTS["mainGate"]["kind"] == "gate" \
			and CampusPlan.PLOTS["annex"]["short"] == "Aero Hall"
		var painted := scene.find_children("Ground *", "Label3D", false, false).size()
		checks.plots_named = painted == Plots.shapes().size()
		# No two plots overlap each other or a built building (shared edges allowed), and
		# none covers ground the student walks on.
		var overlap := false
		var ids: Array = CampusPlan.PLOTS.keys()
		for i in ids.size():
			for j in range(i + 1, ids.size()):
				var a: Dictionary = CampusPlan.PLOTS[ids[i]]
				var b: Dictionary = CampusPlan.PLOTS[ids[j]]
				if a["built"] and b["built"]:
					continue
				for piece in Geometry2D.intersect_polygons(PackedVector2Array(a["outline"]), PackedVector2Array(b["outline"])):
					var area := 0.0
					for k in piece.size():
						area += piece[k].cross(piece[(k + 1) % piece.size()])
					if absf(area) / 2.0 > 1.0:
						overlap = true
		var walked_on := false
		for spot in [Vector2(-90.0, 57.2), Vector2(-90.0, 72.0), Vector2(-92.1, 51.9), Vector2(-92.1, 77.3), Vector2(-159.0, 61.0),
				Vector2(-176.0, 64.6), Vector2(-58.5, 40.0), Vector2(-60.0, 90.0), MGN_SPOT, CHAPEL_SPOT, SJH_SPOT, GYM_SPOT]:
			walked_on = walked_on or Plots.occupied(spot.x, spot.y)
		checks.plots_clear = not overlap and not walked_on
		# The chapel's glass, pillars, boxes, wings and the kerbs round its steps are solid; its doors, terraces and
		# stairs, the parking, the ring and its ramps, the lawns and the walks are not.
		var by_chapel := func(x: float, z: float) -> Vector2: return Chapel.to_world(Vector2(x, z))
		var all_shut := true
		var all_open := true
		for side: float in [-1.0, 1.0]:
			for p: Vector2 in [Vector2(Chapel.GLASS_X, 3.0), Vector2(0.6, 11.5), Chapel.CHEEK[1], Vector2(28.0, 17.0), Chapel.beside(1.2, 0.0), Chapel.beside(5.2, 5.0)]:
				var there: Vector2 = by_chapel.call(p.x, p.y * side)
				all_shut = all_shut and World.blocked(there.x, there.y)
			for p: Vector2 in [Vector2(Chapel.GLASS_X, 6.2), Vector2(-3.0, 4.0), Chapel.beside(9.0, 0.0), Chapel.beside(9.0, 1.8), Chapel.beside(8.4, 4.6)]:
				var there: Vector2 = by_chapel.call(p.x, p.y * side)
				all_open = all_open and not World.blocked(there.x, there.y)
		checks.chapel_blocks = all_shut and all_open
		var plaza_floor := World.floor_height(CHAPEL_SPOT.x, CHAPEL_SPOT.y)
		checks.chapel_plaza_walkable = not World.blocked(CHAPEL_SPOT.x, CHAPEL_SPOT.y) and is_equal_approx(plaza_floor, -0.04) \
			and not World.blocked(-54.0, 70.0) and not World.blocked(-54.0, 46.0) and not World.blocked(-45.0, 60.0)
		var lawn_tree := ChapelGrounds.ROW[3]
		checks.chapel_lawns_walkable = not World.blocked(-20.0, 11.9) and not World.blocked(-23.4, 19.0) and not World.blocked(-14.4, 89.6) \
			and not World.blocked(9.4, 87.0) and World.blocked(lawn_tree.x, lawn_tree.y) and World.blocked(ChapelGrounds.SOUTH_TREES[2].x, ChapelGrounds.SOUTH_TREES[2].y) \
			and World.blocked(ChapelGrounds.SHEDS[1].x, ChapelGrounds.SHEDS[1].y) and World.blocked(ChapelGrounds.SHEDS[6].x, ChapelGrounds.SHEDS[6].y)
		# (the chapel lawn is mown, with only a few clumps; the wilder lawns elsewhere add more)
		checks.grass_built = (scene.find_child("Grass", false, false) as MultiMeshInstance3D).multimesh.instance_count > 400
		var saved := student.position
		_set_hour(21.0)
		checks.night_lamps = world.lamps.all(func(l: Light3D) -> bool: return l.visible) and sun.light_energy < 0.3
		_set_hour(12.0)
		checks.noon_no_lamps = not world.lamps[0].visible
		_set_hour(hour if HOURS.has(hour) else 16.5)
		student.set_character("girl")
		student.move(Vector2(1, 0), false, 0.05)
		checks.girl_walk_sheet = student.animation == "girl:walk" and student.sprite.hframes == 6
		student.set_character("boy")
		student.place(0.7, 5.3)
		checks.ground_contact = absf(student.position.y - World.floor_height(0.7, 5.3) - 0.015) < 0.001
		student.place(3.4, 3.7)
		for i in 10:
			student.move(Vector2(0, -1), false, 0.05)
		checks.column_stops_walk = student.position.z > 3.53
		# Walk from the patio up the canteen steps through the rail gap (east, into the hall).
		student.place(CANTEEN_SPOT.x, CANTEEN_SPOT.y)
		for i in 60:
			student.move(Vector2(1, 0), false, 0.05)
		checks.walk_into_canteen = student.position.x > 35.0 and is_equal_approx(student.position.y, 0.465)
		# The canteen's back is open: out through a gap to the strip behind the wing, the low
		# wall solid elsewhere; HAU COOP and RINA'S FOOD face the back.
		var back_gap := World.canteen_world((World.BACK_GAPS[0].x + World.BACK_GAPS[0].y) / 2.0, World.BACK_EDGE)
		var low_wall := World.canteen_world(50.0, World.BACK_EDGE)
		var wing_node := scene.find_child("CanteenWing", false, false)
		checks.canteen_open_back = not World.blocked(back_gap.x, back_gap.y) and World.blocked(low_wall.x, low_wall.y) 			and wing_node != null and wing_node.find_child("HAU COOP", false, false) != null
		var steps_before := sound.steps
		for i in 20:
			student.move(Vector2(-1, 0), false, 0.05)
		checks.footsteps_while_walking = sound.steps - steps_before >= 3
		checks.ambience_playing = AudioServer.get_bus_index("Music") >= 0
		checks.opening_panels = Opening.panels_ready() and not Opening.wanted(_args)
		# The 3D cutscene Lance: every part in its palette, and the faces swap.
		var lance := Actor.new("lance")
		scene.add_child(lance)
		lance.set_expression("laugh")
		checks.actor_lance = lance.parts().size() == Actor.CAST["lance"]["parts"].size() and lance.expression == "laugh" \
			and not Actor.wanted(_args) and scene.find_children("Lance", "", true, false).size() == 1
		lance.queue_free()
		# Holding D from the APS front walks round the corner onto the patio.
		student.place(14.0, 2.5)
		_snap_follow()
		for i in 160:
			var turn := -PI / 2.0 * _turns()
			student.move(Vector2(cos(turn), -sin(turn)), true, 1.0 / 30.0, 1.0)
			_update_camera(1.0 / 30.0)
		checks.walk_round_corner = leg > 0.9 and student.position.z > 8.0
		# Down the west road and into the chapel's parking: the camera turns to face it.
		student.place(-56.6, 26.0)
		_snap_follow()
		for i in 330:
			student.move(Vector2(0, 1) if student.position.z < 57.6 else Vector2(1, 0), true, 1.0 / 30.0, 0.0)
			_update_camera(1.0 / 30.0)
		checks.walk_to_chapel = student.position.x > -46.0 and chapel > 0.9 and (-camera.global_basis.z).dot(Vector3.RIGHT) > 0.9
		# Along the walk by the chapel's south side: facing north at the chapel, with the
		# road and SJH behind the camera cut away.
		student.place(-16.9, 89.6)
		_set_zoom(56.0, true)
		_snap_follow()
		for i in 240:
			student.move(Vector2(1, 0), false, 1.0 / 30.0, 0.0)
			_update_camera(1.0 / 30.0)
		var south_forward := -camera.global_basis.z
		checks.walk_chapel_south = student.position.x > -2.0 and ChapelGrounds.on_south_walk(student.position.x, student.position.z) \
			and south_forward.dot(Vector3.FORWARD) > 0.9 and camera.near > 20.0
		# From the bay kept free in the chapel-side parking, out along its slant onto the end of the south walk, and up it.
		student.place(Sjh.WALK_BAY, Sjh.PARKING.position.y + 3.6)
		_snap_follow()
		for i in 150:
			var out := Vector2(-sin(Sjh.SLANT), -cos(Sjh.SLANT))
			if i >= 45: # (towards the walk's next bend)
				var next := ChapelGrounds.SOUTH_WALK[1 if student.position.z > 95.4 else (2 if student.position.z > 93.0 else 3)]
				out = (next - Vector2(student.position.x, student.position.z)).normalized()
			student.move(out, false, 1.0 / 30.0, 0.0)
			_update_camera(1.0 / 30.0)
		checks.parking_to_chapel_walk = student.position.z < ChapelGrounds.SOUTH_WALK[1].y and ChapelGrounds.on_south_walk(student.position.x, student.position.z) \
			and is_equal_approx(student.position.y, ChapelGrounds.WALK_Y + 0.015)
		student.position = saved
		# The wide framings follow the student: from the middle of the L (where the 112 m
		# frame used to stay) the whole APS and the canteen fit.
		student.place(-7.85, 5.3)
		_set_zoom(112.0, true)
		_snap_follow()
		_update_camera(1.0)
		checks.wide_shows_l = _all_visible([-62.5, 43.3], [0.0, 13.4], [-3.4, 0.3]) and _all_visible([33.0, 43.3], [0.0, 18.4], [24.9])
		student.place(5.72, 5.3)
		_set_zoom(56.0, true)
		_snap_follow()
		_update_camera(1.0)
		checks.whole_building_visible = _all_visible([-18.3, 31.3], [0.0, 21.5], [-4.2, 4.2])
		student.place(CANTEEN_SPOT.x, CANTEEN_SPOT.y)
		_set_zoom(28.0, true)
		_snap_follow()
		_update_camera(1.0)
		checks.canteen_view_faces_stalls = leg > 0.99 and (-camera.global_basis.z).dot(Vector3.RIGHT) > 0.95
		student.place(CHAPEL_SPOT.x, CHAPEL_SPOT.y)
		_set_zoom(32.0, true)
		_snap_follow()
		_update_camera(1.0)
		var facing_front := (-camera.global_basis.z).dot(Vector3.RIGHT) > 0.95
		checks.chapel_view_faces_front = chapel > 0.99 and facing_front and _all_visible([Chapel.ORIGIN.x], [1.2, 10.0], [Chapel.ORIGIN.y - 11.0, Chapel.ORIGIN.y + 11.0])
		_chapel_view_checks(checks)
		_chapel_inside_checks(checks)
		# The IH Gym: built on its plot at its surveyed size, facing the east road, solid,
		# with its walk, steps, apron and lane, and framings that face the right way.
		var gym_node := scene.find_child("IHGym", false, false) as Node3D
		checks.gym_built = gym_node != null and gym_node.find_child("HOLY ANGEL UNIVERSITY", true, false) != null \
			and gym_node.find_child("GYM", true, false) != null and not Plots.shapes().has("gym")
		checks.gym_faces_road = gym_node != null and (gym_node.global_basis * Vector3.BACK).dot(Vector3.LEFT) > 0.99
		checks.gym_real_size = is_equal_approx(Gym.DEPTH, 41.0) and is_equal_approx(Gym.SOUTH - Gym.NORTH, 69.5)
		# Its walls are solid (front, back, north gable) away from the doorways.
		checks.gym_solid = World.blocked(58.2, 86.0) and World.blocked(98.8, 130.0) and World.blocked(63.0, 67.0)
		var left_door := Gym.LEFT_DOOR + Gym.SHIFT
		checks.gym_walk_and_steps = is_equal_approx(World.floor_height(56.0, 86.0), 0.15) \
			and is_equal_approx(World.floor_height(57.8, left_door), 0.75) and not World.blocked(57.8, left_door) \
			and is_equal_approx(World.floor_height(50.0, 86.0), -0.185) and not World.blocked(50.0, 86.0)
		var east_road := not World.blocked(GYM_SIDE_SPOT.x, GYM_SIDE_SPOT.y)
		for z in range(40, 100, 5):
			east_road = east_road and not World.blocked(40.5, z) and is_equal_approx(World.floor_height(40.5, z), -0.19)
		checks.east_road_and_lane_open = east_road
		# The lane by the north gable: flat past the side entrance, rising east to the back.
		checks.gym_lane_rises = is_equal_approx(World.floor_height(70.0, 62.0), Gym.APRON_Y) and not World.blocked(92.0, 62.0) \
			and World.floor_height(92.0, 62.0) > Gym.APRON_Y + 0.1 and is_equal_approx(World.floor_height(99.5, 62.0), Gym.LANE_TOP)
		_choose_framing(6)
		_set_zoom(84.0, true)
		_update_camera(1.0)
		checks.gym_front_visible = gym > 0.99 and gable < 0.01 and (-camera.global_basis.z).dot(Vector3.RIGHT) > 0.95 \
			and _all_visible([Gym.FRONT_X], [0.0, Gym.EAVE], [Gym.NORTH + Gym.SHIFT, Gym.SOUTH + Gym.SHIFT])
		_set_zoom(MIN_WIDTH, true)
		_update_camera(1.0)
		checks.gym_close_shows_student = _all_visible([student.position.x], [student.position.y, student.position.y + 1.83], [student.position.z])
		_choose_framing(7)
		_set_zoom(44.0, true)
		_update_camera(1.0)
		checks.gym_side_faces_gable = gable > 0.99 and (-camera.global_basis.z).dot(Vector3.BACK) > 0.95 \
			and _all_visible([Gym.FRONT_X, 99.0], [0.0, 12.0], [Gym.NORTH + Gym.SHIFT])
		_gym_inside_checks(checks, gym_node)
		# St. Joseph Hall: built on its plot, solid, its walkway, parking and south road walkable.
		var sjh_node := scene.find_child("SJH", false, false) as Node3D
		checks.sjh_built = sjh_node != null and sjh_node.find_child("*JOSEPH HALL", false, false) != null \
			and not Plots.shapes().has("sjh")
		checks.sjh_faces_north = sjh_node != null and (sjh_node.global_basis * Vector3.BACK).dot(Vector3.FORWARD) > 0.99
		var deep := Sjh.world(20.0, -10.0)
		var walk := Sjh.world(25.0, -1.8)
		checks.sjh_solid = World.blocked(deep.x, deep.y) and World.blocked(Sjh.MARY.x, Sjh.MARY.y)
		# The parked cars: real models of every kind, whole, in their colours, each in a bay of its own, solid from end to end
		# and no further; most bays are free to walk through.
		var models := scene.find_children("Car *", "MeshInstance3D", true, false)
		var parked := Sjh.cars()
		var parked_ok := parked.size() >= 10 and models.size() == parked.size() + Sjh.REAR_CARS.size() \
			and Cars.MODELS.keys().all(func(model: String) -> bool: return parked.any(func(car: Vector3) -> bool: return Sjh.model_of(car) == model))
		for car in parked:
			var ends := Sjh.half_of(car)
			var turn := Sjh.turn_of(car)
			var middle := Vector2(car.x, car.y)
			var nose := Vector2(-sin(turn), -cos(turn))
			var road := nose if nose.y * (109.0 - car.y) > 0.0 else -nose # (its end towards the road between the rows)
			var end := middle + road * (ends.y - 0.1)
			var past := middle + road * (ends.y + 0.4)
			var beside := middle + road * 1.0 + nose.orthogonal() * 1.3
			parked_ok = parked_ok and World.blocked(end.x, end.y) and not World.blocked(past.x, past.y) \
				and Sjh.on_parking(end.x, end.y) and not World.blocked(beside.x, beside.y) \
				and Sjh.bays().filter(func(bay: Vector2) -> bool: return bay.distance_to(middle) < ends.y - Sjh.BOX_HALF + 0.2).size() == 1
		checks.parking_mostly_free = Sjh.bays().filter(func(bay: Vector2) -> bool: return not World.blocked(bay.x, bay.y)).size() == Sjh.bays().size() - parked.size() \
			and parked.size() * 3 < Sjh.bays().size() and not World.blocked(Sjh.WALK_BAY, Sjh.PARKING.position.y + 2.2)
		for car: MeshInstance3D in models:
			var box := car.get_aabb()
			var size := Cars.half_size(car.name.get_slice(" ", 1)) * 2.0
			parked_ok = parked_ok and box.size.x < size.x + 0.5 and absf(box.size.z - size.y) < 0.1 and absf(box.position.y) < 0.03 and box.size.y > 1.2 \
				and range(car.mesh.get_surface_count()).all(func(i: int) -> bool: return car.get_surface_override_material(i) != null)
		checks.parked_cars_modelled = parked_ok
		# On the road between the rows, close up: the student whole in the frame, and no car sliced by the cut: it is gone or stands clear.
		var stood := student.position
		var on_road := true
		var gone := 0
		for spot in [[0.0, 104.4, 14.0], [6.7, 103.4, 11.0], [0.0, 104.4, 24.0], [-10.0, 107.0, 18.0], [3.5, 99.6, 11.0], [13.2, 113.6, 14.0]]:
			student.place(spot[0], spot[1])
			_snap_follow()
			_set_zoom(spot[2], true)
			_update_camera(1.0)
			_update_cutaways(0.0, true)
			on_road = on_road and _all_visible([student.position.x], [student.position.y + 0.05, student.position.y + 1.8], [student.position.z])
			for cut in _cutaways:
				if cut.has("car"):
					var node: MeshInstance3D = cut["items"][0][0]
					on_road = on_road and node.visible != _car_sliced(cut["car"])
					gone += 0 if node.visible else 1
		checks.road_between_parked_cars = on_road and gone > 0 and (scene.find_child("Car fortuner 132 1206", true, false) as MeshInstance3D).visible
		student.place(stood.x, stood.z)
		_snap_follow()
		checks.sjh_walkway_and_parking = not World.blocked(walk.x, walk.y) \
			and is_equal_approx(World.floor_height(walk.x, walk.y), Sjh.WALK_Y) and not World.blocked(-11.0, 109.0) \
			and is_equal_approx(World.floor_height(-11.0, 109.0), -0.19) and Sjh.on_parking(-30.0, 99.0)
		_choose_framing(8)
		_set_zoom(64.0, true)
		_update_camera(1.0)
		checks.sjh_view_faces_front = sjh > 0.99 and (-camera.global_basis.z).dot(Vector3.BACK) > 0.95 \
			and _all_visible([Sjh.world(0, 1).x], [0.0, 20.0], [Sjh.world(0, 1).y])
		# Walking into SJH's lobby up the front stairs: the cutaway again.
		var sjh_gap := Sjh.world(3.0, Sjh.LOBBY_FOOT + 0.4)
		student.place(sjh_gap.x, sjh_gap.y)
		_set_zoom(36.0, true)
		_snap_follow()
		for i in 120:
			var turn := -PI / 2.0 * _turns()
			var away := Vector2(-sin(turn), -cos(turn))
			student.move(away, false, 1.0 / 30.0, 0.0)
			_update_camera(1.0 / 30.0)
		var inside_local := Sjh.local(student.position.x, student.position.z)
		checks.walk_into_sjh_walkway = inside_local.y < -1.0 and walkway > 0.95 and shown_width < HALL_WIDTH + 0.2 \
			and camera.near > 5.0 and is_equal_approx(student.level(), Sjh.WALK_Y) 			and _all_visible([student.position.x], [student.position.y + 0.3, student.position.y + 1.9], [student.position.z])
		# SJH's raised ground floor: the lobby and the passage are on the walkway's floor, the
		# steps and the ramp climb to it, the planter terrace, the piers, the tables and the lift
		# wall stop the walk, the yard and the lane at the west end are open, and walking
		# from the yard up the west steps leads into the corridor.
		var deck := func(u: float, v: float) -> bool:
			var at := Sjh.world(u, v)
			return not World.blocked(at.x, at.y) and is_equal_approx(World.floor_height(at.x, at.y), Sjh.WALK_Y)
		var solid := func(u: float, v: float) -> bool:
			var at := Sjh.world(u, v)
			return World.blocked(at.x, at.y)
		var height := func(u: float, v: float) -> float:
			var at := Sjh.world(u, v)
			return World.floor_height(at.x, at.y)
		var up := func(u: float, v: float, low: float, high: float) -> bool:
			return height.call(u, v) > low and height.call(u, v) < high
		var climbs: bool = is_equal_approx(height.call(25.0, Sjh._walk_middle(25.0)), Sjh.LANDING_Y) and up.call(-38.0, Sjh._walk_middle(-38.0), -0.04, Sjh.LANDING_Y) and solid.call(25.0, Sjh.KERB_Z - 0.1) and solid.call(25.0, Sjh._walk_middle(25.0) - 1.3) and solid.call(8.3, 5.0) 			and up.call(0.0, 1.5, Sjh.LANDING_Y, Sjh.WALK_Y) and is_equal_approx(height.call(0.0, 3.5), Sjh.LANDING_Y) 			and up.call(0.0, 5.0, 0.0, Sjh.LANDING_Y) and height.call(44.0, 1.5) > height.call(48.0, 1.5) 			and height.call(48.0, 1.5) > 0.0 and not solid.call(25.0, Sjh._walk_middle(25.0))
		var west := Sjh.world(48.6, -0.8)
		student.place(west.x, west.y)
		_snap_follow()
		var east := Sjh.world(-1.0, -0.8) - Sjh.world(0.0, -0.8)
		for i in 200:
			student.move(east, false, 1.0 / 30.0, 0.0)
			_update_camera(1.0 / 30.0)
		var up_the_west_steps := Sjh.local(student.position.x, student.position.z).x < Sjh.WALK_END - 2.0 			and is_equal_approx(student.level(), Sjh.WALK_Y)
		checks.sjh_ground_floor = deck.call(0.0, -1.5) and deck.call(0.0, 0.6) and deck.call(43.0, -0.8) and deck.call(39.5, 1.5) 			and climbs and solid.call(25.0, 1.1) and solid.call(Sjh.PIERS[1], -0.5) and solid.call(Sjh.TABLES[1], Sjh.TABLE_Z) 			and solid.call(0.0, Sjh.WALL_Z) and solid.call(8.5, 0.5) and solid.call(25.0, Sjh.RAIL_Z) 			and not solid.call(48.6, -0.8) and not solid.call(51.2, -8.0) and not solid.call(49.4, -17.0) 			and is_equal_approx(height.call(51.2, -8.0), -0.04) and up_the_west_steps
		# Behind SJH: the lane along its back and the lane down to it round the east end
		# walkable; the back wall, a parked van and the perimeter wall solid; the camera faces
		# the back.
		var lane := Sjh.world(0.0, Sjh.BACK - 7.0)
		var back := Sjh.world(0.0, Sjh.BACK + 0.5)
		var van := Sjh.world(-8.2, Sjh.BACK - 2.8)
		var beyond := Sjh.world(0.0, Sjh.BOUNDARY - 0.5)
		checks.sjh_rear_lane = not World.blocked(lane.x, lane.y) and not World.blocked(41.0, 130.0) \
			and not World.blocked(42.0, 152.0) and is_equal_approx(World.floor_height(lane.x, lane.y), -0.04) \
			and World.blocked(back.x, back.y) and World.blocked(van.x, van.y) and World.blocked(beyond.x, beyond.y)
		student.place(lane.x, lane.y)
		_set_zoom(64.0, true)
		_snap_follow()
		_update_camera(1.0)
		checks.sjh_rear_view_faces_back = sjh < 0.01 and gym < 0.01 and chapel < 0.01 and mgn < 0.01 \
			and (-camera.global_basis.z).dot(Vector3.FORWARD) > 0.95 and _all_visible([back.x], [1.0, 6.0], [back.y - 0.6])
		# MGN: built on its plot facing the west road, solid, its garden planted, the entry
		# walk under the wing open up to the turnstile, the road beside it walkable.
		var mgn_node := scene.find_child("MGN", false, false) as Node3D
		checks.mgn_built = mgn_node != null and mgn_node.find_child("MGN 09", false, false) != null and not Plots.shapes().has("mgn")
		checks.mgn_faces_road = mgn_node != null and (mgn_node.global_basis * Vector3.BACK).dot(Vector3.RIGHT) > 0.99
		var mgn_solid := true
		for spot in [Vector2(0, -8), Vector2(35, -10), Vector2(-24, -10), Vector2(-24, 4), Vector2(12, -1.5), Vector2(5.0, 2.0)]: # (5, 2): the garden, clear of the walk
			var p := Mgn.world(spot.x, spot.y)
			mgn_solid = mgn_solid and World.blocked(p.x, p.y)
		checks.mgn_solid_and_garden = mgn_solid
		# the north entrance's forecourt: walkable at its height, its pillars and bins solid, the
		# paver corner and the drain at the ground beside it
		var court := Mgn.world(Mgn.FORECOURT.get_center().x, 2.0)
		var court_pillar := Mgn.world(Mgn.FORECOURT_PILLARS[0], Mgn.PILLAR_Z)
		var bin := Mgn.world(Mgn.BINS[0].x, Mgn.BINS[0].y)
		var corner := Mgn.world((Mgn.CORNER.x + Mgn.CORNER.y) / 2.0, 1.0)
		checks.mgn_north_entrance = not World.blocked(court.x, court.y) and absf(World.floor_height(court.x, court.y) - Mgn.FORECOURT_Y) < 0.01 			and World.blocked(court_pillar.x, court_pillar.y) and World.blocked(bin.x, bin.y) and not World.blocked(corner.x, corner.y) 			and absf(World.floor_height(corner.x, corner.y)) < 0.05
		# the drive off the road's bend round the Mary lawn into the lane: walkable all along,
		# the lawn solid round her
		var drive_open := true
		for at in Sjh.drive_line():
			drive_open = drive_open and not World.blocked(at.x, at.y)
		var lawn_mid := Vector2(-55.0, 122.5)
		checks.mary_drive_and_lawn = drive_open and World.blocked(lawn_mid.x, lawn_mid.y) 			and Geometry2D.is_point_in_polygon(Sjh.MARY, Sjh.lawn())
		# the paver walk through the garden: walkable at its height from the drive to the corridor
		var walk_mid := Mgn.world((Mgn.WALK_FROM.x + Mgn.WALK_TO.x) / 2.0, (Mgn.WALK_FROM.y + Mgn.WALK_TO.y) / 2.0)
		var walk_in := Mgn.world(Mgn.WALK_FROM.x, Mgn.WALK_FROM.y - 0.3)
		var beside := Mgn.world((Mgn.WALK_FROM.x + Mgn.WALK_TO.x) / 2.0 - 2.0, (Mgn.WALK_FROM.y + Mgn.WALK_TO.y) / 2.0)
		var drive := Mgn.world(Mgn.WALK_FROM.x, Mgn.GARDEN + 0.9)
		checks.mgn_front_walk = not World.blocked(walk_mid.x, walk_mid.y) and not World.blocked(walk_in.x, walk_in.y) 			and absf(World.floor_height(walk_mid.x, walk_mid.y) - Mgn.walk_height(walk_mid.x, walk_mid.y)) < 0.01 and World.blocked(beside.x, beside.y) 			and not World.blocked(drive.x, drive.y)
		var porch := Mgn.world(21.0, 2.5)
		var turnstile := Mgn.world(21.0, 0.4)
		var column := Mgn.world(Mgn.PORCH_COLUMNS[0], Mgn.COLUMN_Z)
		var stair := Mgn.world(27.0, 2.0)
		checks.mgn_entry_to_turnstile = not World.blocked(porch.x, porch.y) and is_equal_approx(World.floor_height(porch.x, porch.y), Mgn.FLOOR_Y) \
			and World.blocked(turnstile.x, turnstile.y) and World.blocked(column.x, column.y) and World.blocked(stair.x, stair.y)
		var west_road := true
		for z in range(70, 102, 4):
			west_road = west_road and not World.blocked(-58.5, z) and not World.blocked(-63.0, z)
		checks.west_road_beside_mgn = west_road
		# Walking in from the sidewalk under the wing, up to the turnstile.
		var sidewalk := Mgn.world(21.0, 5.6)
		student.place(sidewalk.x, sidewalk.y)
		for i in 90:
			student.move(Vector2(-1, 0), false, 1.0 / 30.0, 0.0)
		var walked_in := Mgn.local(student.position.x, student.position.z)
		checks.mgn_walk_in = walked_in.y < 1.2 and walked_in.y > Mgn.TURNSTILE_Z and is_equal_approx(student.position.y, Mgn.FLOOR_Y + 0.015)
		# Down the west road from the walkway end: the camera turns right round to face MGN,
		# stands over the lawn (cut away up to the road), never inside a building.
		student.place(-58.5, 58.0)
		_set_zoom(36.0, true)
		_snap_follow()
		for i in 240:
			student.move(Vector2(0, 1), true, 1.0 / 30.0, 0.0)
			_update_camera(1.0 / 30.0)
		var forward := -camera.global_basis.z
		var lawn_cut := (Vector3(Chapel.ORIGIN.x - 5.0, 1.0, Chapel.ORIGIN.y) - camera.position).dot(forward) < camera.near
		checks.walk_past_mgn = student.position.z > 85.0 and mgn > 0.95 and forward.dot(Vector3.LEFT) > 0.9 \
			and camera.position.x > Mgn.CUT_X and camera.near > (Vector3(Mgn.CUT_X, 0, student.position.z) - camera.position).dot(forward) - 1.0
		# from the middle of its front, on the road (the frame follows the student)
		var mgn_middle := Mgn.world(6.0, Mgn.local(MGN_SPOT.x, MGN_SPOT.y).y)
		student.position = Vector3(mgn_middle.x, student.position.y, mgn_middle.y)
		_was_perched = false # left over from the gym checks, it would cap the zoom
		_set_zoom(56.0, true)
		_snap_follow()
		_update_camera(1.0)
		forward = -camera.global_basis.z
		var north := Mgn.world(Mgn.WING.y, Mgn.WING_FRONT)
		var south := Mgn.world(-Mgn.LONG, 0.0)
		checks.mgn_view_faces_front = mgn > 0.99 and forward.dot(Vector3.LEFT) > 0.95 and lawn_cut \
			and _all_visible([north.x, south.x], [0.0, Mgn.ROOF], [north.y, south.y]) \
			and not Mgn.inside(Mgn.local(camera.position.x, camera.position.z).x, Mgn.local(camera.position.x, camera.position.z).y)
		_set_zoom(MIN_WIDTH, true)
		_update_camera(1.0)
		checks.mgn_close_shows_student = _all_visible([student.position.x], [student.position.y, student.position.y + 1.83], [student.position.z])
		# PGN: built on its plot, solid, the lane along its west end open from the boulevard's
		# covered walkway (through the planter) up to the courtyard, the planter still solid
		# elsewhere; in the lane the camera looks north up it; facing south across the
		# boulevard the cut is in front of PGN's face, so PGN never stands in the way.
		checks.pgn_built = scene.find_child("PGN NAME", true, false) != null and not Plots.shapes().has("pgn") 			and World.blocked(-100.0, 35.0) and World.blocked(-75.0, 0.0) and World.blocked(-110.0, 49.7) 			and not World.blocked(-134.0, 49.7) and not World.blocked(-134.0, 30.0) and not World.blocked(-125.0, 17.0) 			and is_equal_approx(World.floor_height(-134.0, 30.0), Pgn.LANE_Y) and World.blocked(Pgn.POTS[0].x, Pgn.POTS[0].y)
		student.place(-134.0, 30.0)
		_snap_follow()
		checks.pgn_lane_view = chapel < 0.01 and _turns() < 0.01 and MIDDLE_CUT_Z > Pgn.FACE + Pgn.BAND_OUT
		# The east face's ground floor: the raised walk walkable behind its railing (open at
		# the steps), the columns solid; on the west road beside it the camera faces it from
		# over the road, standing outside PGN, not inside it facing the chapel.
		checks.pgn_east_ground = not World.blocked(-64.8, 30.0) and is_equal_approx(World.floor_height(-64.8, 30.0), Pgn.EAST_WALK_Y) 			and World.blocked(Pgn.RAIL_X, 30.0) and not World.blocked(Pgn.RAIL_X, Pgn.DOOR_Z) and World.blocked(Pgn.EAST, Pgn.east_columns()[2])
		student.place(-58.5, 35.0)
		_set_zoom(40.0, true)
		_snap_follow()
		_update_camera(1.0)
		checks.pgn_east_view = pgn_east > 0.99 and chapel < 0.01 and (-camera.global_basis.z).dot(Vector3.LEFT) > 0.9 			and camera.position.x > Pgn.EAST + Pgn.BAND_OUT

		# The Formation Center: built on its plot facing the east road and set back from the
		# sidewalk round the bend; the building, its columns, the island and the kiosks solid;
		# the colonnade, the drop-off, its ways in and out and the sidewalk walkable.
		var sign := scene.find_child("SISTER JOSEFINA G* NEPOMUCENO FORMATION CENTER", true, false) # (a node name drops the ".")
		checks.formation_built = sign != null and scene.find_child("CMO RESERVED", true, false) != null and not Plots.shapes().has("formation") and World.blocked(15.0, 56.0) 			and World.blocked(Formation.FRONT_X - 0.25, Formation.COLUMNS[2]) and World.blocked(Formation.ISLAND.x, Formation.ISLAND.y) 			and World.blocked(Formation.KIOSK.x, Formation.KIOSK.y) and World.blocked(12.0, 77.0) and World.blocked(12.0, 42.0)
		checks.formation_walkable = not World.blocked(24.0, 52.7) and is_equal_approx(World.floor_height(24.0, 52.7), Formation.TERRACE_Y) 			and not World.blocked(28.0, 58.0) and not World.blocked(33.0, 52.0) and not World.blocked(32.0, 71.0) 			and not World.blocked(32.2, 74.0) and not World.blocked(35.6, 80.0)
		checks.formation_sidewalk = not World.blocked(30.0, 35.3) and is_equal_approx(World.floor_height(30.0, 35.3), Formation.SIDEWALK_Y) 			and not World.blocked(35.6, 41.0) and Formation.NORTH_WING.y - Formation.NORTH_WING.z > 38.0
		# In front of it the camera turns to face it from over the east road; on the road it
		# still faces the gym.
		student.place(FORMATION_SPOT.x, FORMATION_SPOT.y)
		_set_zoom(40.0, true)
		_snap_follow()
		_update_camera(1.0)
		var facing := -camera.global_basis.z
		var faces_front := formation > 0.99 and facing.dot(Vector3.LEFT) > 0.9 and camera.position.x > Formation.FRONT_X
		student.place(40.5, 60.0)
		_snap_follow()
		checks.formation_view = faces_front and formation < 0.01 and gym > 0.99

		# Aero Hall: built in front of the gym's south end, solid; the concrete beside it and the
		# yard behind the green wall walkable; facing the gym from out here the camera stands
		# west of SJH's east face, with SJH cut away.
		checks.aero_built = scene.find_child("AERO NO PARKING", true, false) != null and not Plots.shapes().has("annex") 			and World.blocked(51.0, 128.0) and World.blocked(Aero.PLANTER.get_center().x, Aero.PLANTER.get_center().y) 			and not World.blocked(42.0, 128.0) and not World.blocked(46.5, 140.0) and not World.blocked(60.0, 140.0) 			and World.blocked(Aero.GREEN_WALL.x, 140.0) and is_equal_approx(World.floor_height(42.0, 128.0), Aero.GROUND_Y)
		student.place(42.0, 128.0)
		_set_zoom(40.0, true)
		_snap_follow()
		_update_camera(1.0)
		checks.aero_view = gym > 0.9 and camera.near > 1.0

		# The Covered Court: built on its plot, its floor and the ramp up from the gym's lane
		# walkable, the columns, bleachers and the things in front of it solid; facing south at
		# the gym from the lane, its roof is cut away.
		# Its inside: the courts' lettering and the AERO gate, the gate solid, the floor clear
		# between the courts; on the floor the camera faces east and the roof fades.
		checks.court_inside = scene.find_child("COURT LETTERING", true, false) != null and scene.find_child("AERO LABORATORY", true, false) != null 			and World.blocked(CoveredCourt.GATE_X + 1.0, CoveredCourt.centre_z()) and not World.blocked(80.0, 41.5) 			and is_equal_approx(CoveredCourt.view_for(70.0, 40.0), 1.0) and CoveredCourt.under_roof(70.0, 40.0)
		# Sacred Heart: built on its plot, solid; its square and the covered walkway walkable at
		# their heights, the fountain, the fence along the court and the walkway's tables solid;
		# in the square the camera faces north and the court behind is cut away.
		checks.sh_built = not Plots.shapes().has("sh") and scene.find_child("SACRED HEART BUILDING", true, false) != null 			and scene.find_child("SH SQUARE NAME", true, false) != null and World.blocked(60.0, 5.0) and World.blocked(80.0, -10.0) 			and World.blocked(100.0, 0.0)
		checks.sh_square = not World.blocked(83.5, 12.0) and is_equal_approx(World.floor_height(83.5, 12.0), SacredHeart.SQUARE_Y) 			and World.blocked(SacredHeart.FOUNTAIN.x, SacredHeart.FOUNTAIN.y) and World.blocked(80.0, SacredHeart.FENCE_Z) 			and not World.blocked(62.0, 18.6) and is_equal_approx(World.floor_height(62.0, 18.6), SacredHeart.WALK_Y) 			and World.blocked(SacredHeart.WALK_TABLES[1], SacredHeart.WALK_TABLE_Z) and not World.blocked(52.0, 18.6) 			and is_equal_approx(SacredHeart.court_cut_for(83.5, 12.0), 1.0) and is_equal_approx(gable_for(83.5, 12.0), 0.0)
		# The lane behind the canteen: walkable up to the gate past APS's east block, which is
		# solid; the camera faces Sacred Heart from its east half and APS's back from its west.
		checks.lane_beside_sh = not World.blocked(49.0, -12.0) and World.blocked(45.0, -8.0) and World.blocked(49.0, SacredHeart.GATE_Z - 0.5) 			and is_equal_approx(BesideAps.lane_east_for(50.5, 8.0), 1.0) and is_equal_approx(BesideAps.lane_east_for(44.0, 8.0), 0.0) 			and is_equal_approx(BesideAps.lane_for(47.0, 8.0), 1.0) and leg_for(43.6, 8.0) < 0.01
		checks.court_built = not Plots.shapes().has("court") 			and not World.blocked(70.0, 40.0) and is_equal_approx(World.floor_height(70.0, 40.0), CoveredCourt.FLOOR_Y) 			and not World.blocked(70.0, CoveredCourt.SHED.end.y + 0.8) and World.blocked(CoveredCourt.columns()[2], CoveredCourt.SHED.end.y - 0.3) 			and World.blocked(70.0, CoveredCourt.STANDS.x + 1.0)
		student.place(GYM_SIDE_SPOT.x, GYM_SIDE_SPOT.y)
		_set_zoom(44.0, true)
		_snap_follow()
		_update_camera(1.0)
		checks.court_cut_from_lane = gable > 0.9 and camera.near > 1.0
		_set_zoom(MIN_WIDTH, true)
		_update_camera(1.0)
		# HAU Boulevard: walkable from the west road to the fountain, both lanes, both covered
		# walkways, both open walks and the crossings; the strips, median, planters, pillars
		# and the fountain solid.
		var lanes := true
		for x in range(-64, -158, -8):
			lanes = lanes and not World.blocked(x, 62.0) and not World.blocked(x, 67.2) \
				and is_equal_approx(World.floor_height(x, 62.0), -0.19) and is_equal_approx(World.floor_height(x, 67.2), -0.19)
		checks.middle_road_walkable = lanes and not World.blocked(-92.1, 51.9) and not World.blocked(-92.1, 77.3) \
			and not World.blocked(-90.0, 57.2) and not World.blocked(-90.0, 72.0) and not World.blocked(-106.0, 54.8) \
			and not World.blocked(-106.0, 64.6) and not World.blocked(-159.0, 61.0) \
			and is_equal_approx(World.floor_height(-92.1, 51.9), MiddleRoad.WALK_Y) and is_equal_approx(World.floor_height(-90.0, 57.2), -0.04) \
			and is_equal_approx(World.floor_height(-106.0, 64.6), -0.04)
		var pillar: Vector2 = MiddleRoad.pillars()[5]
		checks.middle_road_solid = World.blocked(-90.0, 64.6) and World.blocked(-90.0, 59.2) and World.blocked(-90.0, 54.8) \
			and World.blocked(-90.0, 70.0) and World.blocked(-90.0, 74.4) and World.blocked(-90.0, 49.7) and World.blocked(-90.0, 79.5) \
			and World.blocked(pillar.x, pillar.y) and World.blocked(MiddleRoad.FOUNTAIN.x, MiddleRoad.FOUNTAIN.y)
		checks.middle_road_kerbs = is_equal_approx(World.floor_height(-90.0, MiddleRoad.LANE_N.x), 0.0) \
			and is_equal_approx(World.floor_height(-90.0, MiddleRoad.MEDIAN.y), 0.0)
		# The west road's sidewalk and kerb open across the lanes, and stay either side of them.
		checks.west_road_opening = Roads.opened(Vector2(-62.0, 63.5)) and is_equal_approx(World.floor_height(-62.0, 63.5), -0.19) \
			and not Roads.opened(Vector2(-62.0, 54.0)) and is_equal_approx(World.floor_height(-62.0, 54.0), 0.0)
		# Walking in off the west road on the south lane: the camera turns to face south
		# across the boulevard, PGN's side behind the student fades, and they stay in view.
		student.place(-60.0, 67.2)
		_set_zoom(36.0, true)
		_snap_follow()
		for i in 240:
			student.move(Vector2(-1, 0), true, 1.0 / 30.0, 0.0)
			_update_camera(1.0 / 30.0)
		forward = -camera.global_basis.z
		_update_cutaways(1.0, true)
		checks.walk_down_middle_road = student.position.x < -75.0 and middle > 0.95 and mgn < 0.05 and chapel < 0.05 \
			and forward.dot(Vector3.BACK) > 0.95 and _cut_alpha(MiddleRoad.NORTH_GROUP) < 0.05 and _cut_alpha(MiddleRoad.SOUTH_GROUP) > 0.95 \
			and _all_visible([student.position.x], [student.position.y, student.position.y + 1.83], [student.position.z])
		# On the north lane it faces north at PGN's side instead: the Main Building's side
		# fades, MGN is cut away behind the camera.
		student.place(-60.0, 62.0)
		_snap_follow()
		for i in 240:
			student.move(Vector2(-1, 0), true, 1.0 / 30.0, 0.0)
			_update_camera(1.0 / 30.0)
		forward = -camera.global_basis.z
		_update_cutaways(1.0, true)
		var mgn_cut := (Vector3(student.position.x, 0.2, MiddleRoad.FACE_S + 0.3) - camera.position).dot(forward) < camera.near
		checks.walk_down_pgn_side = student.position.x < -75.0 and middle_north > 0.95 and middle < 0.05 and mgn < 0.05 \
			and forward.dot(Vector3.FORWARD) > 0.95 and _cut_alpha(MiddleRoad.SOUTH_GROUP) < 0.05 and _cut_alpha(MiddleRoad.NORTH_GROUP) > 0.95 \
			and mgn_cut and _all_visible([student.position.x], [student.position.y, student.position.y + 1.83], [student.position.z])
		# Holding S from the north walk walks straight across to the south one, although the
		# camera turns round to face that side on the way.
		student.place(-106.0, 57.2)
		_snap_follow()
		for i in 330:
			var turn := -PI / 2.0 * _control_turns(Vector2(0, 1))
			var away := Vector2(-sin(turn), -cos(turn))
			student.move(-away, false, 1.0 / 30.0, 0.0)
			_update_camera(1.0 / 30.0)
		forward = -camera.global_basis.z
		checks.cross_the_boulevard = student.position.z > 71.0 and middle > 0.9 and forward.dot(Vector3.BACK) > 0.9
		_control_turns(Vector2.ZERO)
		# From the north walk through the crossing's gap into PGN's covered walkway: the
		# camera glides in close and the road-side pillars and the road are cut away.
		student.place(-106.0, 57.2)
		_set_zoom(36.0, true)
		_snap_follow()
		for i in 150:
			var turn := -PI / 2.0 * _turns()
			var away := Vector2(-sin(turn), -cos(turn))
			student.move(away, false, 1.0 / 30.0, 0.0)
			_update_camera(1.0 / 30.0)
		forward = -camera.global_basis.z
		checks.walk_into_covered_walkway = student.position.z < MiddleRoad.FRONT_N - 0.6 and covered > 0.95 \
			and shown_width < HALL_WIDTH + 0.2 and camera.near > 5.0 and forward.dot(Vector3.FORWARD) > 0.9 \
			and _all_visible([student.position.x], [0.3, 1.9], [student.position.z])
		for i in 150:
			var turn := -PI / 2.0 * _turns()
			var away := Vector2(-sin(turn), -cos(turn))
			student.move(-away, false, 1.0 / 30.0, 0.0)
			_update_camera(1.0 / 30.0)
		checks.walk_out_of_covered_walkway = covered < 0.05 and student.position.z > MiddleRoad.PAVE_N.x and absf(shown_width - 36.0) < 0.2
		# The Student Center: its floor, the openings through both planters from the
		# boulevard's south walkway, and the brick apron past its west end are walkable; the
		# planters and rail, the tables and chairs, the ATM, the back wall and the lawn at
		# its east end are solid.
		checks.student_center_walkable = not World.blocked(-121.0, 83.4) and not World.blocked(-140.0, 82.0) \
			and not World.blocked(-106.0, 79.5) and not World.blocked(-106.0, 80.4) and not World.blocked(-145.0, 81.0) \
			and not World.blocked(-158.0, 84.0) and not World.blocked(-162.0, 77.5) \
			and is_equal_approx(World.floor_height(-121.0, 83.4), StudentCenter.FLOOR_Y) \
			and is_equal_approx(World.floor_height(-106.0, 79.5), MiddleRoad.WALK_Y) \
			and is_equal_approx(World.floor_height(-158.0, 84.0), -0.04)
		checks.student_center_solid = World.blocked(-120.0, 80.3) and World.blocked(-120.0, 81.1) and World.blocked(-120.0, 79.5) \
			and World.blocked(-130.0, StudentCenter.TABLE_Z) and World.blocked(-130.0, StudentCenter.CHAIR_Z) \
			and World.blocked(-153.5, 87.5) and World.blocked(-120.0, 88.1) and World.blocked(-87.0, 84.0) \
			and World.blocked(-120.0, 92.0)
		# From the boulevard's south walkway through the courtyard crossing's openings into
		# the arcade: the camera keeps facing south, glides into the cutaway, and the posts,
		# rail and planter in front of the student are cut away.
		student.place(-106.0, 77.3)
		_set_zoom(36.0, true)
		_snap_follow()
		for i in 150:
			if student.position.z > StudentCenter.INNER + 2.5:
				break # (in the arcade; this line goes on through the courtyard gate)
			var turn := -PI / 2.0 * _turns()
			var away := Vector2(-sin(turn), -cos(turn))
			student.move(away, false, 1.0 / 30.0, 0.0)
			_update_camera(1.0 / 30.0)
		for i in 60:
			_update_camera(1.0 / 30.0)
		forward = -camera.global_basis.z
		var post_cut := (Vector3(student.position.x, 1.0, StudentCenter.POST_Z) - camera.position).dot(forward) < camera.near
		checks.walk_into_student_center = student.position.z > StudentCenter.INNER + 1.0 and arcade > 0.95 and middle > 0.95 \
			and shown_width < HALL_WIDTH + 0.2 and forward.dot(Vector3.BACK) > 0.9 and post_cut \
			and _all_visible([student.position.x], [StudentCenter.FLOOR_Y + 0.3, StudentCenter.FLOOR_Y + 1.9], [student.position.z])
		for i in 150:
			var turn := -PI / 2.0 * _turns()
			var away := Vector2(-sin(turn), -cos(turn))
			student.move(-away, false, 1.0 / 30.0, 0.0)
			_update_camera(1.0 / 30.0)
		checks.walk_out_of_student_center = arcade < 0.05 and student.position.z < StudentCenter.FACE - 1.0 and middle > 0.95
		# Past the west end, on the brick apron, the camera still faces south (the chapel
		# view, which would otherwise take any spot this far south, stays off).
		student.place(-158.0, 84.0)
		_snap_follow()
		for i in 60:
			_update_camera(1.0 / 30.0)
		checks.student_center_west_end = middle > 0.95 and chapel < 0.05 and arcade < 0.05
		# Cafe Juan's room is a hole in the Main Building's north wing: shut while the camera is inside the
		# building (its cut would slice the hole open), open from the arcade.
		student.place(-125.0, 108.0)
		_snap_follow()
		_update_cutaways(0.0, true)
		var shut := _wing_solid.visible and not _wing_open.visible and not _cafe_room.visible
		student.place(-125.0, 83.4)
		_snap_follow()
		_update_cutaways(0.0, true)
		checks.cafe_shut_from_inside = shut and _wing_open.visible and _cafe_room.visible and not _wing_solid.visible
		# The vine arch on the brick apron fades for whoever is behind it, seen from the fountain, and for no one else.
		checks.vine_arch_fades = StudentCenter.roof_hidden(StudentCenter.ARCH_GROUP, -160.0, 82.0) \
			and StudentCenter.roof_hidden(StudentCenter.ARCH_GROUP, -158.6, 77.0) and not StudentCenter.roof_hidden(StudentCenter.ARCH_GROUP, -160.0, 74.0) \
			and not StudentCenter.roof_hidden(StudentCenter.ARCH_GROUP, -152.6, 84.4)
		# Back out from under the roof, whose cap on the view would else hold for the next check's zoom.
		student.place(-158.0, 84.0)
		_snap_follow()
		_update_cutaways(0.0, true)
		# The Main Building and the side gate's plots: built, and the flag circle, the walk, the
		# gate and Rotonda 2 moved 5.4 m west of the layout picture (the photos' spacing from the
		# portico); Rotonda 2 is built on its plot (areas/rotonda.gd, 2026-11-21).
		checks.plots_moved = CampusPlan.PLOTS["djdn"]["built"] and CampusPlan.PLOTS["flagCircle"]["built"] \
			and CampusPlan.PLOTS["gateWalk"]["built"] and CampusPlan.PLOTS["sideGate1"]["built"] \
			and absf(_centre(CampusPlan.PLOTS["flagCircle"]["outline"]).x + 178.5) < 0.6 and CampusPlan.PLOTS["rotonda2"]["built"] \
			and _centre(CampusPlan.PLOTS["rotonda2"]["outline"]).distance_to(Rotonda.CENTER) < 0.6
		# The Main Building stands, and its front is symmetric about the portico: every window,
		# column and door has its mirror across the middle (the drone shot), 18 windows a floor.
		checks.djdn_built = scene.find_child(Djdn.BUILT_NAME, true, false) != null and World.blocked(-150.0, 95.0)
		var mirrored := Djdn.front_windows().size() == 18
		for row in [Djdn.front_windows(), Djdn.COLUMNS, Djdn.DOORS]:
			for z in row:
				mirrored = mirrored and (row as Array).any(func(other: float) -> bool: return absf(other - (2.0 * Djdn.CENTRE_Z - z)) < 0.01)
		checks.djdn_front_symmetric = mirrored and is_equal_approx((Djdn.PAVILION.x + Djdn.PAVILION.y) / 2.0, Djdn.CENTRE_Z) \
			and is_equal_approx((Djdn.NORTH + Djdn.SOUTH) / 2.0, Djdn.CENTRE_Z)
		# The grounds in front: the drive at road level, the bays and the forecourt at walk level,
		# the steps tread by tread up to the porch; the garden, the lamps, the columns, the cheek
		# walls and the fence solid; the zebra's gap in the brick apron's hedge open, the rest not.
		var tread := (Djdn.PORCH - Djdn.STEPS_FOOT) / Djdn.STEP_COUNT
		var rise := (Djdn.FLOOR_Y - Djdn.WALK_Y) / Djdn.STEP_COUNT
		checks.djdn_grounds = not World.blocked(-169.4, 100.0) and is_equal_approx(World.floor_height(-169.4, 100.0), Djdn.DRIVE_Y) \
			and not World.blocked(-164.0, 95.0) and is_equal_approx(World.floor_height(-164.0, 95.0), Djdn.WALK_Y) \
			and not World.blocked(-163.5, Djdn.CENTRE_Z) \
			and is_equal_approx(World.floor_height(Djdn.STEPS_FOOT + tread * 2.5, Djdn.CENTRE_Z), Djdn.WALK_Y + rise * 3.0) \
			and is_equal_approx(World.floor_height(-157.8, Djdn.CENTRE_Z), Djdn.FLOOR_Y) and World.blocked(-158.5, 95.0) \
			and World.blocked(Djdn.LAMPS[0].x, Djdn.LAMPS[0].y) and World.blocked(Djdn.COLUMN_X, Djdn.COLUMNS[0]) \
			and World.blocked(-160.0, Djdn.STEPS_Z.x - 0.4) and not World.blocked(-166.4, 87.0) and World.blocked(-166.4, 84.0) \
			and World.blocked(-169.4, Djdn.fence_z(-169.4) + 0.5)
		# On the forecourt the camera faces east at the front, everything west of the drive cut away.
		student.place(-164.0, Djdn.CENTRE_Z)
		_set_zoom(40.0, true)
		_snap_follow()
		for i in 60:
			_update_camera(1.0 / 30.0)
		forward = -camera.global_basis.z
		var circle_cut := (Vector3(Djdn.CUT_X - 1.0, 0.0, Djdn.CENTRE_Z) - camera.position).dot(forward) < camera.near
		checks.djdn_view_faces_front = djdn_front > 0.95 and forward.dot(Vector3.RIGHT) > 0.9 and circle_cut and chapel < 0.05 \
			and _all_visible([Djdn.PORCH], [1.0, 8.0], [Djdn.CENTRE_Z]) \
			and _all_visible([student.position.x], [0.3, 1.9], [student.position.z])
		# From the Student Center's brick apron west through the hedge's gap onto the drive and down
		# it: the camera turns from the boulevard's south view to the front's east view, never
		# through north or west.
		student.place(-164.0, 87.0)
		_snap_follow()
		var turns_ok := middle > 0.95
		for i in 70:
			if student.position.x < -169.4:
				break # (on the drive; straight on is the flag circle's east flight)
			student.move(Vector2(-1, 0), false, 0.05)
			_update_camera(0.05)
			turns_ok = turns_ok and _turns() > 0.9 and _turns() < 2.1
		for i in 90:
			student.move(Vector2(0, 1), false, 0.05)
			_update_camera(0.05)
			turns_ok = turns_ok and _turns() > 0.9 and _turns() < 2.1
		checks.walk_onto_drive = turns_ok and student.position.x < -167.0 and student.position.z > 95.0 and djdn_front > 0.9
		# The lobby: its floor walkable through the doors, the bust, the case, the boards and the
		# arcade's columns solid, the front wall between the doorways solid.
		checks.lobby_props = not World.blocked(-153.5, 106.0) and is_equal_approx(World.floor_height(-153.5, 106.0), Djdn.FLOOR_Y) \
			and not World.blocked(-156.5, Djdn.DOORS[1]) and World.blocked(-156.5, (Djdn.DOORS[0] + Djdn.DOORS[1]) / 2.0) \
			and World.blocked(Djdn.BUST.x, Djdn.BUST.y) and World.blocked(Djdn.CASE.get_center().x, Djdn.CASE.get_center().y) \
			and World.blocked(Djdn.BOARDS[0].get_center().x, Djdn.BOARDS[0].get_center().y) \
			and World.blocked(Djdn.BACK, Djdn.ARCADE[0])
		# Walking in from the forecourt up the steps through the middle door: the camera keeps facing
		# east, closes in, the front fades, the portico's columns fall in front of the cut, and the
		# student stays in frame; walking back out undoes it all, the front rooms' own materials too.
		student.place(-163.0, Djdn.CENTRE_Z - 0.6)
		_set_zoom(40.0, true)
		_snap_follow()
		_update_cutaways(0.0, true)
		var rooms_own := _overrides(Djdn.ROOMS_GROUP)
		for i in 240:
			if student.position.x > -153.5:
				break # (in the lobby, before the corridor)
			student.move(Vector2(1, 0), false, 1.0 / 30.0, 0.0)
			_update_camera(1.0 / 30.0)
			_update_cutaways(1.0 / 30.0)
		for i in 60:
			_update_camera(1.0 / 30.0)
			_update_cutaways(1.0 / 30.0)
		forward = -camera.global_basis.z
		var column_cut := (Vector3(Djdn.COLUMN_X, 4.0, Djdn.COLUMNS[1]) - camera.position).dot(forward) < camera.near
		checks.walk_into_lobby = student.position.x > Djdn.FRONT + 1.0 and absf(student.level() - Djdn.FLOOR_Y) < 0.02 \
			and djdn_in > 0.95 and forward.dot(Vector3.RIGHT) > 0.9 and shown_width < Djdn.INSIDE_WIDTH + 0.2 and column_cut \
			and _cut_alpha(Djdn.FRONT_GROUP) == 0.0 and _cut_alpha(Djdn.ROOMS_GROUP) == 1.0 and _djdn_sectioned \
			and _djdn_lights.visible and _all_visible([student.position.x], [student.level() + 0.2, student.level() + 1.8], [student.position.z])
		for i in 180:
			student.move(Vector2(-1, 0), false, 1.0 / 30.0, 0.0)
			_update_camera(1.0 / 30.0)
			_update_cutaways(1.0 / 30.0)
		checks.walk_out_of_lobby = student.position.x < Djdn.PORCH and djdn_in < 0.05 and djdn_front > 0.9 \
			and _cut_alpha(Djdn.FRONT_GROUP) == 1.0 and not _djdn_sectioned and not _djdn_lights.visible and camera.near < 40.0 \
			and rooms_own.any(func(made: Material) -> bool: return made != null) and _overrides(Djdn.ROOMS_GROUP) == rooms_own
		_update_cutaways(0.0, true)
		# The courtyard: its tiles, the ground galleries a step up, the stage up its curved steps;
		# the trees, the masts, the bins and the theatre's front solid.
		var stage_rise := (Djdn.STAGE_Y - Djdn.YARD_Y) / Djdn.STAGE_STEPS
		checks.courtyard_walkable = not World.blocked(-125.0, 105.0) and is_equal_approx(World.floor_height(-125.0, 105.0), Djdn.YARD_Y) \
			and not World.blocked(-125.0, 96.0) and is_equal_approx(World.floor_height(-125.0, 96.0), Djdn.FLOOR_Y) \
			and not World.blocked(-125.0, 119.5) and is_equal_approx(World.floor_height(-125.0, 119.5), Djdn.FLOOR_Y) \
			and is_equal_approx(World.floor_height(-106.0, Djdn.CENTRE_Z), Djdn.STAGE_Y) \
			and is_equal_approx(World.floor_height(Djdn.STAGE.position.x - Djdn.STAGE_TREAD * 0.5, Djdn.CENTRE_Z), Djdn.STAGE_Y - stage_rise) \
			and Djdn.TREES.size() == 6 and Djdn.TREES.filter(func(at: Vector2) -> bool: return at.y < Djdn.CENTRE_Z).size() == 3 \
			and Djdn.TREES.all(func(at: Vector2) -> bool: return World.blocked(at.x, at.y)) and World.blocked(Djdn.MASTS[0].x, Djdn.MASTS[0].y) \
			and World.blocked(Djdn.BINS[0].get_center().x, Djdn.BINS[0].get_center().y) and World.blocked(Djdn.THEATRE_X - 0.1, Djdn.CENTRE_Z)
		# Walking up onto the stage from the ring, one step at a time.
		student.place(-116.0, Djdn.CENTRE_Z)
		for i in 120:
			student.move(Vector2(1, 0), false, 1.0 / 30.0, 0.0)
		checks.stage_reachable = is_equal_approx(student.level(), Djdn.STAGE_Y) and student.position.x > Djdn.STAGE.position.x
		# In the courtyard the camera faces east at the theatre, framing it wider, the glass roof
		# faded (its shadow kept), the near plane in front of the student.
		student.place(-125.0, 108.0)
		_set_zoom(Djdn.YARD_WIDTH, true)
		_snap_follow()
		_update_cutaways(0.0, true)
		for i in 60:
			_update_camera(1.0 / 30.0)
		forward = -camera.global_basis.z
		var behind := (Vector3(-128.5, student.level() + Djdn.focus_lift(shown_width), 108.0) - camera.position).dot(forward) < camera.near
		checks.courtyard_cutaway = djdn_in > 0.95 and forward.dot(Vector3.RIGHT) > 0.9 and _cut_alpha(Djdn.ROOF_GROUP) == 0.0 \
			and _cut_alpha(Djdn.ROOMS_GROUP) == 0.0 and behind and shown_width > Djdn.YARD_WIDTH - 0.5 \
			and _all_visible([Djdn.THEATRE_X], [Djdn.STAGE_Y + 1.0, Djdn.STAGE_Y + 7.0], [Djdn.CENTRE_Z]) \
			and _all_visible([student.position.x], [student.level() + 0.2, student.level() + 1.8], [student.position.z])
		# From the Student Center's arcade through its courtyard gate, up the passage's ramp, across
		# the north gallery and down into the courtyard (it used to be a dead end).
		student.place(-105.6, 86.0)
		_set_zoom(22.0, true)
		_snap_follow()
		_update_cutaways(0.0, true)
		var passage_ok := true
		for i in 180:
			student.move(Vector2(0, 1), false, 1.0 / 30.0, 0.0)
			_update_camera(1.0 / 30.0)
			_update_cutaways(1.0 / 30.0)
			if student.position.z > 90.0 and student.position.z < 93.0:
				passage_ok = passage_ok and _cut_alpha(Djdn.WING_GROUP) < 1.0 \
					and _all_visible([student.position.x], [student.level() + 0.2, student.level() + 1.8], [student.position.z])
		checks.courtyard_gate_through = student.position.z > 98.0 and passage_ok and djdn_in > 0.95
		# The flag circle: its plaza three steps up, the lawn, pedestal and posts in the middle solid,
		# the walk and the north apron at walk level, the lawns beside the walk not walkable; up the
		# east flight from the zebra on the drive.
		var post := SideGate.CIRCLE + Vector2(cos(PI / 8.0), sin(PI / 8.0)) * SideGate.POSTS_R
		var gate_walk := SideGate.fence_world(0.0, 13.0)
		var lawn := SideGate.fence_world(-4.2, 13.0)
		checks.flag_circle = not World.blocked(-178.5, 82.3) and is_equal_approx(World.floor_height(-178.5, 82.3), SideGate.CIRCLE_Y) \
			and World.blocked(SideGate.CIRCLE.x, SideGate.CIRCLE.y) and World.blocked(post.x, post.y) \
			and not World.blocked(gate_walk.x, gate_walk.y) and is_equal_approx(World.floor_height(gate_walk.x, gate_walk.y), SideGate.WALK_Y) \
			and World.blocked(lawn.x, lawn.y) and not World.blocked(-178.5, 79.8) and is_equal_approx(World.floor_height(-178.5, 79.8), SideGate.WALK_Y)
		student.place(-170.0, SideGate.CIRCLE.y)
		_walk_until(Vector2(-1, 0), func() -> bool: return student.position.x < -174.4)
		checks.flag_circle = checks.flag_circle and absf(student.level() - SideGate.CIRCLE_Y) < 0.02 and student.position.x < -174.3
		# From the circle's plaza straight down its south flight, along the walk and up the gatehouse's
		# steps to the turnstiles, where it stops (nothing past the fence).
		var head := SideGate.fence_world(0.0, SideGate.CIRCLE_LZ - 4.6)
		student.place(head.x, head.y)
		var last_z := 1000.0
		for i in 600:
			student.move(-SideGate.INWARD, false, 1.0 / 30.0, 0.0)
			if absf(student.position.z - last_z) < 0.0001:
				break
			last_z = student.position.z
		var at_gate := SideGate.fence_local(student.position.x, student.position.z)
		checks.walk_to_gate = at_gate.y < SideGate.TURNSTILES + 0.3 and at_gate.y >= SideGate.TURNSTILES - 0.01 and absf(at_gate.x) < 0.2 \
			and Vector2(student.position.x, student.position.z).distance_to(SideGate.GATE) < 4.0 \
			and absf(student.level() - SideGate.GATE_Y) < 0.02
		# On the walk the camera faces the gate square to the fence; past the circle (the boulevard, the
		# Student Center) is cut away, the circle stays; the gate and the student are in frame.
		student.place(gate_walk.x, gate_walk.y)
		_set_zoom(30.0, true)
		_snap_follow()
		for i in 60:
			_update_camera(1.0 / 30.0)
		forward = -camera.global_basis.z
		var to_gate := Vector3(-SideGate.INWARD.x, 0.0, -SideGate.INWARD.y)
		var gate_beyond := SideGate.fence_world(0.0, SideGate.CUT_LZ + 2.0)
		var gate_circle_cut := (Vector3(gate_beyond.x, 0.5, gate_beyond.y) - camera.position).dot(forward) < camera.near \
			and (Vector3(SideGate.CIRCLE.x, 3.0, SideGate.CIRCLE.y) - camera.position).dot(forward) > camera.near
		checks.gate_view_faces_gate = gate_view > 0.95 and Vector3(forward.x, 0.0, forward.z).normalized().dot(to_gate) > 0.95 \
			and djdn_front < 0.05 and chapel < 0.05 and gate_circle_cut \
			and _all_visible([SideGate.GATE.x], [1.0, 3.0], [SideGate.GATE.y]) \
			and _all_visible([student.position.x], [student.level() + 0.2, student.level() + 1.8], [student.position.z])
		# The gate strip stands: the gatehouse, the colonnade, the fence and the car gate (closed); the
		# fence line is solid along its length, and the drive stops at the car gate.
		var strip_ok := scene.find_child(SideGate.GATEHOUSE_NAME, true, false) != null and scene.find_child(SideGate.COLONNADE_NAME, true, false) != null \
			and scene.find_child(SideGate.FENCE_NAME, true, false) != null and scene.find_child(SideGate.CAR_GATE_NAME, true, false) != null
		for lx in [-18.0, -9.0, 0.0, 9.0, 16.0, 22.5, 30.0]:
			var at := SideGate.fence_world(lx, 0.1)
			strip_ok = strip_ok and World.blocked(at.x, at.y)
		var on_drive := SideGate.fence_world(22.5, 0.8)
		strip_ok = strip_ok and not World.blocked(on_drive.x, on_drive.y) # (the drive runs up to the car gate)
		var colonnade_at := SideGate.fence_world(8.5, 2.0)
		strip_ok = strip_ok and not World.blocked(colonnade_at.x, colonnade_at.y) and is_equal_approx(World.floor_height(colonnade_at.x, colonnade_at.y), SideGate.GATE_Y)
		checks.side_gate_built = strip_ok
		# Under the colonnade: the covered walk's cutaway, still facing the gate, the inner row of
		# pillars in front of the cut, the student in frame.
		student.place(colonnade_at.x, colonnade_at.y)
		_snap_follow()
		_set_zoom(30.0, true)
		for i in 90:
			_update_camera(1.0 / 30.0)
		forward = -camera.global_basis.z
		var inner := SideGate.fence_world(SideGate.PILLARS[2], SideGate.ROWS.y)
		var pillar_cut := (Vector3(inner.x, SideGate.GATE_Y + 1.5, inner.y) - camera.position).dot(forward) < camera.near
		checks.colonnade_cutaway = colonnade > 0.95 and gate_view > 0.95 and pillar_cut and shown_width < HALL_WIDTH + 0.2 \
			and Vector3(forward.x, 0.0, forward.z).normalized().dot(Vector3(-SideGate.INWARD.x, 0.0, -SideGate.INWARD.y)) > 0.95 \
			and _all_visible([student.position.x], [student.level() + 0.2, student.level() + 1.8], [student.position.z])
		# The Epiphany of Angels: built; the road, the curb walks and the covered walks walkable at their
		# levels, the lawns, the pedestals, the fences and the gate solid.
		var epi_ok := scene.find_child(Epiphany.BUILT_NAME, true, false) != null and scene.find_child(Epiphany.GATE_NAME, true, false) != null \
			and scene.find_child(Epiphany.SOUTH_ROOF, true, false) != null and scene.find_child(Epiphany.NORTH_ROOF, true, false) != null
		var on_levels := [[-233.5, Epiphany.AXIS, Epiphany.ROAD_Y], [-233.5, Epiphany.AXIS + 4.6, Epiphany.CURB_Y], [-233.5, Epiphany.AXIS - 4.6, Epiphany.CURB_Y],
			[-236.0, 98.7, Epiphany.PATH_Y], [-236.0, 101.8, Epiphany.COVER_Y], [-236.0, 68.75, Epiphany.COVER_Y], [-210.2, 90.0, Epiphany.ROAD_Y]]
		for spot in on_levels:
			epi_ok = epi_ok and not World.blocked(spot[0], spot[1]) and is_equal_approx(World.floor_height(spot[0], spot[1]), spot[2])
		for wall in [Vector2(-233.5, Epiphany.AXIS + Epiphany.PEDESTAL_OUT), Vector2(-233.5, Epiphany.AXIS - Epiphany.PEDESTAL_OUT), Vector2(-240.0, 96.0),
				Vector2(-240.0, Epiphany.FENCE_Z + 0.2), Vector2(Epiphany.WEST - 0.3, Epiphany.AXIS), Vector2(-210.2, Epiphany.FENCE_Z - 0.6)]:
			epi_ok = epi_ok and World.blocked(wall.x, wall.y)
		checks.epiphany_built = epi_ok
		# Along the road the camera faces north: the north row of angels in frame, the south row (nearer
		# the camera than Epiphany.cut_z) cut away.
		student.place(-233.5, Epiphany.AXIS + 2.0)
		_set_zoom(36.0, true)
		_snap_follow()
		_update_cutaways(0.0, true)
		for i in 60:
			_update_camera(1.0 / 30.0)
		forward = -camera.global_basis.z
		var south_angel := Vector3(-233.5, Epiphany.PEDESTAL_TOP + 1.5, Epiphany.AXIS + Epiphany.PEDESTAL_OUT)
		checks.epiphany_view = Vector3(forward.x, 0.0, forward.z).normalized().dot(Vector3(0, 0, -1)) > 0.95 \
			and (south_angel - camera.position).dot(forward) < camera.near \
			and _all_visible([-233.5], [Epiphany.PEDESTAL_TOP + 1.0], [Epiphany.AXIS - Epiphany.PEDESTAL_OUT]) \
			and _all_visible([student.position.x], [student.level() + 0.2, student.level() + 1.8], [student.position.z])
		# Near the street end it faces the Sto. Rosario Gate down the road, the gate and the student in frame.
		student.place(-255.0, Epiphany.AXIS)
		_snap_follow()
		_set_zoom(30.0, true)
		for i in 60:
			_update_camera(1.0 / 30.0)
		forward = -camera.global_basis.z
		checks.epiphany_gate_view = epi_west > 0.95 and Vector3(forward.x, 0.0, forward.z).normalized().dot(Vector3(-1, 0, 0)) > 0.95 \
			and _all_visible([Epiphany.WEST], [1.0, 3.5], [Epiphany.AXIS]) \
			and _all_visible([student.position.x], [student.level() + 0.2, student.level() + 1.8], [student.position.z])
		# From the side gate's colonnade down the four steps to the road, across to the Main Gate covered
		# walk and along it under its faded roof; and from the Epiphany's north walk up the path into
		# the north covered walk.
		var start := SideGate.fence_world(-15.0, 2.2)
		student.place(start.x, start.y)
		_walk_until(-SideGate.ALONG, func() -> bool: return student.position.x < -207.6)
		var down_ok := absf(student.level() - Epiphany.ROAD_Y) < 0.02
		_walk_until(Vector2(0, 1), func() -> bool: return student.position.z > 101.2)
		_walk_until(Vector2(-1, 0), func() -> bool: return student.position.x < -220.0)
		_update_cutaways(0.0, true)
		checks.epiphany_from_side_gate = down_ok and student.position.x < -219.9 and Epiphany.in_south_walk(student.position.x, student.position.z) \
			and absf(student.level() - Epiphany.COVER_Y) < 0.02 and _cut_alpha(Epiphany.SOUTH_ROOF) == 0.0
		student.place(-216.4, Epiphany.AXIS - 4.6)
		_walk_until(Vector2(0, -1), func() -> bool: return student.position.z < 69.0)
		checks.epiphany_north_walk = student.position.z < 69.1 and Epiphany.in_north_walk(student.position.x, student.position.z) \
			and absf(student.level() - Epiphany.COVER_Y) < 0.02
		# Rotonda 2: the drive walkable, the fountain solid; down the flag circle's west flight onto it,
		# and across from the road by the Epiphany; facing north there, the side gate's lawns cut away.
		var rot_ok := scene.find_child(Rotonda.BUILT_NAME, true, false) != null 			and not World.blocked(Rotonda.CENTER.x, Rotonda.CENTER.y - 6.0) and is_equal_approx(World.floor_height(Rotonda.CENTER.x, Rotonda.CENTER.y - 6.0), Rotonda.DRIVE_Y) 			and World.blocked(Rotonda.CENTER.x, Rotonda.CENTER.y) and World.blocked(Rotonda.CENTER.x + 2.0, Rotonda.CENTER.y)
		student.place(-183.0, SideGate.CIRCLE.y)
		_walk_until(Vector2(-1, 0), func() -> bool: return student.position.x < -190.0)
		rot_ok = rot_ok and student.position.x < -189.9 and absf(student.level() - Rotonda.DRIVE_Y) < 0.02
		student.place(-210.0, Epiphany.AXIS)
		_walk_until(Vector2(1, 0), func() -> bool: return student.position.x > -203.0)
		rot_ok = rot_ok and student.position.x > -203.1 and Rotonda.walkable(student.position.x, student.position.z)
		checks.rotonda_built = rot_ok
		# Every area is built in the campus standard, but for those still waiting to be redone.
		var off := Kit.off_standard()
		for line in off:
			print("campus standard: ", line)
		checks.campus_standard = off.is_empty()
		student.place(Rotonda.CENTER.x, Rotonda.CENTER.y + 6.5)
		_set_zoom(30.0, true)
		_snap_follow()
		for i in 60:
			_update_camera(1.0 / 30.0)
		forward = -camera.global_basis.z
		checks.rotonda_view = Vector3(forward.x, 0.0, forward.z).normalized().dot(Vector3(0, 0, -1)) > 0.95 			and (Vector3(Rotonda.CENTER.x, 2.0, Rotonda.CUT_Z + 3.0) - camera.position).dot(forward) < camera.near 			and _all_visible([Rotonda.CENTER.x], [0.5], [Rotonda.CENTER.y]) 			and _all_visible([student.position.x], [student.level() + 0.2, student.level() + 1.8], [student.position.z])
		# Upstairs: up the lobby's stair to the mezzanine, through the gallery behind the other stair to the front corridor, along
		# it and the north upper gallery; up each courtyard stair onto its gallery; and under the
		# upper gallery the student is still seen (its floor fades).
		student.place(-148.2, 102.8, Djdn.FLOOR_Y)
		_walk_until(Vector2(-1, 0), func() -> bool: return student.position.x < -155.5)
		var up_ok := absf(student.level() - Djdn.UPPER_Y) < 0.02
		_walk_until(Vector2(0, 1), func() -> bool: return student.position.z > 113.9)
		_walk_until(Vector2(1, 0), func() -> bool: return student.position.x > -147.5)
		up_ok = up_ok and absf(student.level() - Djdn.UPPER_Y) < 0.02 and student.position.x > -147.6
		_walk_until(Vector2(0, -1), func() -> bool: return student.position.z < 95.9)
		_walk_until(Vector2(1, 0), func() -> bool: return student.position.x > -125.0)
		up_ok = up_ok and absf(student.level() - Djdn.UPPER_Y) < 0.02 and student.position.x > -125.1
		_snap_follow()
		_update_cutaways(0.0, true)
		for i in 60:
			_update_camera(1.0 / 30.0)
		# The lobby's other stair, its mirror image; and every part that fades in here is there to fade.
		var there := student.position
		student.place(-148.2, 112.6, Djdn.FLOOR_Y)
		_walk_until(Vector2(-1, 0), func() -> bool: return student.position.x < -155.5)
		up_ok = up_ok and absf(student.level() - Djdn.UPPER_Y) < 0.02 \
			and Djdn.FADES.all(func(group: String) -> bool: return _cut_alpha(group) >= 0.0)
		student.place(there.x, there.z, Djdn.UPPER_Y)
		_snap_follow()
		_update_cutaways(0.0, true)
		for i in 60:
			_update_camera(1.0 / 30.0)
		up_ok = up_ok and _cut_alpha(Djdn.ROOF_N) == 0.0 and _cut_alpha(Djdn.UPPER_N) == 1.0 \
			and _all_visible([student.position.x], [student.level() + 0.2, student.level() + 1.8], [student.position.z])
		for flight in [[Vector2(-116.0, 98.8), Vector2(0, -1), 96.0], [Vector2(-116.0, 116.6), Vector2(0, 1), 119.5]]:
			var foot: Vector2 = flight[0]
			var onto: Vector2 = flight[1]
			student.place(foot.x, foot.y)
			_walk_until(Vector2(1, 0), func() -> bool: return student.position.x > foot.x + 7.6)
			var aim: float = flight[2]
			_walk_until(onto, func() -> bool: return absf(student.position.z - aim) < 0.2)
			up_ok = up_ok and absf(student.level() - Djdn.UPPER_Y) < 0.02 and absf(student.position.z - aim) < 0.2
		student.place(-125.0, 96.0)
		_snap_follow()
		_update_cutaways(0.0, true)
		for i in 60:
			_update_camera(1.0 / 30.0)
		checks.gallery_upstairs = up_ok and absf(student.level() - Djdn.FLOOR_Y) < 0.02 and _cut_alpha(Djdn.UPPER_N) == 0.0 \
			and _all_visible([student.position.x], [student.level() + 0.2, student.level() + 1.8], [student.position.z])
		# No stepping off upstairs: past the galleries' parapets, the arcade's, the mezzanine's edges
		# (a 4.4 m drop); the slab, the landings' gaps and the stair tops are fine.
		checks.gallery_no_drop = World.blocked(-125.0, Djdn.NORTH_WING + 0.3, Djdn.UPPER_Y) and World.blocked(-125.0, Djdn.NORTH_WING + 1.0, Djdn.UPPER_Y) \
			and World.blocked(-125.0, Djdn.SOUTH_WING - 1.0, Djdn.UPPER_Y) and World.blocked(Djdn.BACK + 0.6, Djdn.CENTRE_Z, Djdn.UPPER_Y) \
			and World.blocked(Djdn.FRONT + Djdn.MEZZANINE + 0.3, 104.6, Djdn.UPPER_Y) and World.blocked(Djdn.BAY_OUT.end.x + 0.3, Djdn.CENTRE_Z, Djdn.UPPER_Y) and World.blocked(-152.0, Djdn.PAVILION.y - 1.7, Djdn.UPPER_Y) \
			and not World.blocked(-125.0, 96.0, Djdn.UPPER_Y) and not World.blocked(-108.1, Djdn.NORTH_WING, Djdn.UPPER_Y) \
			and not World.blocked(-155.4, Djdn.CENTRE_Z, Djdn.UPPER_Y) and not World.blocked(-152.0, 113.9, Djdn.UPPER_Y) and not World.blocked(-152.0, 101.5, Djdn.UPPER_Y) and World.blocked(-152.0, 113.9, Djdn.FLOOR_Y)
		student.place(-164.0, Djdn.CENTRE_Z)
		_snap_follow()
		_update_cutaways(0.0, true)
		# The hallway: walkable behind the piers, its stairs, piers, bust and map solid.
		checks.hallway_walkable = not World.blocked(-30.0, -2.0) and is_equal_approx(World.floor_height(-30.0, -2.0), 0.03)
		checks.hallway_props_block = World.blocked(-60.0, -2.4) and World.blocked(-24.0, -0.2) \
			and World.blocked(Hallway.BUST.x, Hallway.BUST.y) and World.blocked(Hallway.MAP.x, Hallway.MAP.y)
		# Walking in from the sidewalk: the camera glides in and cuts away the outside.
		student.place(-21.0, 1.6)
		_set_zoom(36.0, true)
		_snap_follow()
		for i in 120:
			student.move(Vector2(0, -1), false, 1.0 / 30.0, 0.0)
			_update_camera(1.0 / 30.0)
		var cut_plane := (Vector3(follow.x, 1.35, Hallway.CUT_Z) - camera.position).dot(-camera.global_basis.z)
		checks.walk_into_hallway = student.position.z < -1.5 and hall > 0.95 and shown_width < HALL_WIDTH + 0.2 \
			and camera.near > cut_plane - 0.5 and _all_visible([student.position.x], [0.2, 1.8], [student.position.z])
		for i in 120:
			student.move(Vector2(0, 1), false, 1.0 / 30.0, 0.0)
			_update_camera(1.0 / 30.0)
		# (out on the road the lawn behind the camera is cut away, and nothing nearer)
		var lawn_plane := (Vector3(follow.x, 0.0, ChapelGrounds.APS_CUT) - camera.position).dot(-camera.global_basis.z)
		checks.walk_out_of_hallway = hall < 0.05 and absf(camera.near - lawn_plane) < 0.5 and absf(shown_width - 36.0) < 0.2
		student.place(CANTEEN_SPOT.x, CANTEEN_SPOT.y)
		_snap_follow()
		_set_zoom(MIN_WIDTH, true)
		_update_camera(1.0)
		checks.close_zoom_shows_student = _all_visible([student.position.x], [student.position.y, student.position.y + 1.83], [student.position.z])
		# NPCs: all spawned on walkable ground, the strollers stroll without walking
		# into anything, and talking opens the bubble and walking away closes it.
		checks.npcs_spawned = npcs.cast.size() == Npcs.CAST.size()
		checks.npcs_on_walkable_ground = npcs.cast.all(func(n: Node3D) -> bool: return not World.blocked(n.position.x, n.position.z))
		# (the student well away, or the strollers would stop to look at them)
		var student_was := student.position
		student.position = Vector3(-70.0, 0.0, 30.0)
		for i in 900:
			npcs.update(1.0 / 30.0)
		checks.npcs_wander = npcs.cast.filter(func(n: Node3D) -> bool: return n.roam > 0.0).all(func(n: Node3D) -> bool: return n.walked > 0.5) \
			and npcs.cast.all(func(n: Node3D) -> bool: return not World.blocked(n.position.x, n.position.z) and n.ground().distance_to(n.home) <= n.roam + 0.6)
		var guard: Node3D = npcs.cast.filter(func(n: Node3D) -> bool: return n.id == "kuya-ben")[0]
		student.place(guard.position.x + 0.9, guard.position.z)
		# like the browser game: the line types out with the mouth moving, a key shows it
		# all, the next key moves on; a question offers replies once it is all out
		var opening: Array = npcs.script_for(guard)
		var talked: bool = npcs.interact() and npcs.bubble.visible and npcs.said() == opening[0] and guard.talking
		npcs.update(1.0 / 30.0)
		talked = talked and npcs.typing() and npcs.shown > 0.0 and guard.animation == "talk"
		npcs.interact()
		npcs.update(1.0 / 30.0)
		talked = talked and not npcs.typing() and not npcs.choosing() and guard.animation == "idle"
		npcs.interact()
		talked = talked and npcs.said() == opening[1].ask and npcs.typing() and not npcs.choosing()
		npcs.interact()
		npcs.update(1.0 / 30.0)
		checks.npc_talks = talked and npcs.choosing() and npcs.choice_panel.visible and npcs.choice_list.get_child_count() == 2
		# picking a reply: their answer, then the talk ends; next time they remember it
		npcs.move_choice(1)
		var picked: bool = npcs.choice == 1 and npcs.pick(npcs.choice) and npcs.memory.has("ben.no_id") and not npcs.choice_panel.visible
		for i in 6:
			if npcs.talking_to != null:
				npcs.interact()
		picked = picked and not npcs.bubble.visible and not guard.talking and npcs.memory.has("met.kuya-ben")
		npcs.interact()
		picked = picked and npcs.said().begins_with("Bukas, dala mo na ID mo")
		for i in 4:
			if npcs.talking_to != null:
				npcs.interact()
		# one NPC's words reach another: Rica's message for Paolo
		var paolo: Node3D = npcs.cast.filter(func(n: Node3D) -> bool: return n.id == "paolo")[0]
		var before: String = npcs.script_for(paolo)[0]
		npcs.memory["rica.asked"] = true
		checks.dialogue_choices = picked and npcs.talking_to == null and npcs.script_for(paolo)[0] != before
		npcs.memory.clear()
		# and walking off mid-line closes it
		npcs.interact()
		student.place(guard.position.x + 6.0, guard.position.z + 1.5)
		npcs.update(1.0 / 30.0)
		checks.npc_talk_closes_when_away = not npcs.bubble.visible
		# NPCs notice the student: a stroller stops, turns to them and waves, once
		var bea: Node3D = npcs.cast.filter(func(n: Node3D) -> bool: return n.id == "bea")[0]
		student.position = Vector3(-70.0, 0.0, 30.0)
		npcs.update(1.0 / 30.0)
		var side := Vector2(camera.global_transform.basis.x.x, camera.global_transform.basis.x.z).normalized()
		var by_bea: Vector2 = bea.ground() + side * 2.2
		student.position = Vector3(by_bea.x, bea.position.y, by_bea.y)
		npcs.update(1.0 / 30.0)
		if not npcs.hellos.any(func(h: Dictionary) -> bool: return h.npc == bea):
			npcs._say_hello(bea) # she says hello only some of the time (CHATTY); the bubble is what is checked
		var waving: bool = bea.noticed and bea.animation == "wave" and bea.waved == 1 and not bea.sprite.flip_h
		var greeted: bool = npcs.hellos.any(func(h: Dictionary) -> bool: return h.npc == bea and not (h.label as Label).text.is_empty())
		var walked_before: float = bea.walked
		for i in 90:
			npcs.update(1.0 / 30.0)
		checks.npc_notices_and_waves = waving and bea.animation == "idle" and bea.waved == 1 and bea.walked == walked_before 			and greeted
		# Standing about, an NPC looks the student's way from further off than it notices them.
		var ben: Node3D = npcs.cast.filter(func(n: Node3D) -> bool: return n.id == "kuya-ben")[0]
		var by_ben: Vector2 = ben.ground() + side * 4.5
		student.position = Vector3(by_ben.x, ben.position.y, by_ben.y)
		npcs.update(1.0 / 30.0)
		var looks_right: bool = not ben.noticed and not ben.sprite.flip_h
		by_ben = ben.ground() - side * 4.5
		student.position = Vector3(by_ben.x, ben.position.y, by_ben.y)
		npcs.update(1.0 / 30.0)
		# Ambient life: the cats and the flocks are there; a flock takes off when the student
		# comes close and lands again later; a cat can be petted.
		critters.hour = 12.0
		critters.rain = 0.0
		var flock: Dictionary = critters.flocks[0]
		var first: Dictionary = flock.birds[0]
		var by_bird: Vector2 = first.at + Vector2(1.0, 0.0)
		student.position = Vector3(by_bird.x, 0.0, by_bird.y)
		critters.update(1.0 / 30.0, true, false, false, false)
		var took_off: bool = flock.state == "flying" and critters.takeoffs >= 1
		# it flies off the screen before it is gone (never vanishing in view), and lands again
		# gliding in to the ground
		var vanished_in_view := false
		for i in 600:
			var was: bool = (first.node as Node3D).visible
			critters.update(1.0 / 30.0, true, false, false, false)
			if was and not (first.node as Node3D).visible and camera.is_position_in_frustum((first.node as Node3D).position):
				vanished_in_view = true
			if flock.state == "away":
				break
		var flew_away: bool = flock.state == "away" and not (first.node as Node3D).visible and not vanished_in_view
		student.position = Vector3(by_bird.x + 40.0, 0.0, by_bird.y)
		flock.timer = 0.0
		for i in 150:
			critters.update(1.0 / 30.0, true, false, false, false)
		var landed: bool = flock.state == "feeding" and (first.node as Node3D).visible 			and absf((first.node as Node3D).position.y - World.floor_height((first.at as Vector2).x, (first.at as Vector2).y)) < 0.2
		var tisay: Dictionary = critters.cats[2]
		var by_cat: Vector2 = tisay.at + Vector2(0.6, 0.0)
		student.position = Vector3(by_cat.x, World.floor_height(by_cat.x, by_cat.y), by_cat.y)
		var petted: bool = critters.pet() and tisay.state == "petted" and critters.pets == 1
		# petted, it leans into the hand (its own frames); sitting, it fidgets now and then; asleep
		# it breathes; it wakes with a stretch and strolls off
		var leans := {}
		for i in 40:
			critters._update_cat(tisay, 1.0 / 30.0, by_cat, true, false, side)
			if tisay.state == "petted":
				leans[tisay.sprite.frame] = tisay.sprite.texture == tisay.sheets.petted[0]
		var kiko: Dictionary = critters.cats[1]
		var away: Vector2 = kiko.at + Vector2(30.0, 0.0)
		kiko.state = "sit"
		kiko.timer = 99.0
		kiko.next_fidget = 0.0
		var fidgeted := false
		for i in 30:
			critters._update_cat(kiko, 1.0 / 30.0, away, false, false, side)
			fidgeted = fidgeted or (kiko.fidget != "" and kiko.sprite.texture == kiko.sheets[kiko.fidget][0])
		kiko.state = "sleep"
		kiko.timer = 2.0
		var breaths := {}
		var stretched := false
		for i in 180:
			critters._update_cat(kiko, 1.0 / 30.0, away, false, false, side)
			if kiko.state == "sleep" and kiko.sprite.texture == kiko.sheets.breathe[0]:
				breaths[kiko.sprite.frame] = true
			stretched = stretched or (kiko.state == "stretch" and kiko.sprite.texture == kiko.sheets.stretch[0])
		var woke: bool = kiko.state in ["walk", "sit"]
		# run at a cat and it gallops off; a feeding maya hops with its own frames
		kiko.state = "sit"
		var galloped := false
		for i in 20:
			critters._update_cat(kiko, 1.0 / 30.0, kiko.at + Vector2(1.0, 0.0), false, true, side)
			galloped = galloped or (kiko.state == "dash" and kiko.sprite.texture == kiko.sheets.gallop[0])
		var hopper: Dictionary = critters.flocks[1].birds[0]
		hopper.hop = 0.0
		hopper.from = hopper.at
		hopper.to = hopper.at + Vector2(0.2, 0.0)
		var hops := {}
		for i in 6:
			critters._feed(hopper, 1.0 / 30.0, critters.flocks[1].spot, side)
			if hopper.sprite.texture == critters._birds().hop[0]:
				hops[hopper.sprite.frame] = true
		var cat_animates: bool = galloped and hops.size() >= 3 and leans.size() >= 3 and leans.values().all(func(v: bool) -> bool: return v) and fidgeted 			and breaths.size() >= 3 and stretched and woke
		# birds flying over cross between the camera and the student, above the ground
		var screen_right := Vector2(camera.global_transform.basis.x.x, camera.global_transform.basis.x.z).normalized()
		critters._launch(Vector2(student.position.x, student.position.z), screen_right)
		critters.update(1.0 / 30.0, true, false, false, false)
		var over: Node3D = critters.flyers[-1].birds[0].node
		var flying_over: bool = over != null and over.position.y > World.floor_height(over.position.x, over.position.z) + 2.0 			and (over.position - student.position).dot(camera.global_transform.basis.z) > 1.0
		checks.cats_and_birds = critters.cats.size() >= 10 and critters.flocks.size() >= 16 and flying_over and took_off and flew_away and landed and petted and cat_animates 			and critters.cats.all(func(c: Dictionary) -> bool: return not World.blocked((c.at as Vector2).x, (c.at as Vector2).y))
		# Nonox: at home on the canteen patio, no other cat living near, ~0.68 of Mingming's
		# height, wandering it without leaving it and facing the way he walks.
		var nonox: Dictionary = critters._nonox()
		var far := Vector2(0.0, 0.0)
		# from a known start: the frames before the checks leave him anywhere
		critters._rng.seed = 2511
		nonox.at = nonox.home
		critters._rest(nonox)
		nonox.approach_t = 999.0
		var start_at: Vector2 = nonox.at
		var stayed_in := true
		var faced := {}
		for i in 30 * 60:
			var walked: float = nonox.walked
			critters._update_nonox(nonox, 1.0 / 30.0, far, side)
			stayed_in = stayed_in and Critters._on_patio(nonox.at)
			if nonox.walked > walked:
				faced[nonox.facing] = nonox.sprite.texture == nonox.sheets.walk[0]
		var mingming: Dictionary = critters.cats[0]
		var size: float = (23.0 * nonox.sprite.pixel_size) / (31.0 * mingming.sprite.pixel_size)
		var alone: bool = critters.cats.all(func(c: Dictionary) -> bool: return c.has("nonox") or c.has("lounger") or (c.home as Vector2).distance_to(nonox.home) > 15.0)
		var at_home: bool = nonox.name == "Nonox" and not World.blocked(start_at.x, start_at.y) and alone and size > 0.65 and size < 0.7
		checks.nonox_home = at_home and stayed_in and faced.size() == 2 and faced.values().all(func(v: bool) -> bool: return v) \
			and nonox.walked > 4.0
		if not checks.nonox_home:
			print("nonox: at home %s alone %s stayed in %s faced %s walked %.1f" % [at_home, alone, stayed_in, faced, nonox.walked])
		# He comes to a student nearby, stops ~1 m off, faces them and says mao; not while
		# they talk; he leaves after 8 s ignored, and gives up if they walk off.
		var by_nonox: Vector2 = nonox.home + Vector2(1.2, 2.8)
		nonox.at = nonox.home
		critters._rest(nonox)
		critters._quiet = true
		nonox.approach_t = 0.0
		for i in 60:
			critters._update_nonox(nonox, 1.0 / 30.0, by_nonox, side)
		var waited: bool = nonox.state == "idle"
		critters._quiet = false
		for i in 30 * 8:
			critters._update_nonox(nonox, 1.0 / 30.0, by_nonox, side)
			if nonox.state == "greet":
				break
		var greeted_me: bool = nonox.state == "greet" and absf(nonox.at.distance_to(by_nonox) - 1.0) < 0.3 \
			and nonox.sprite.texture == nonox.sheets.front[0] and critters._bubble_label.text in Critters.NONOX.meows
		for i in 30 * 10:
			critters._update_nonox(nonox, 1.0 / 30.0, by_nonox, side)
		var lost_interest: bool = nonox.state not in ["greet", "sulk"]
		critters._rest(nonox)
		nonox.approach_t = 0.0
		var set_off_from: Vector2 = nonox.at
		critters._update_nonox(nonox, 1.0 / 30.0, by_nonox, side)
		var set_off: bool = nonox.state == "approach"
		for i in 10:
			critters._update_nonox(nonox, 1.0 / 30.0, by_nonox + Vector2(0.0, -6.0), side)
		checks.nonox_greets = waited and greeted_me and lost_interest and set_off and nonox.state == "idle" \
			and nonox.at.distance_to(set_off_from) < 0.1
		if not checks.nonox_greets:
			print("nonox: waited %s greeted %s lost interest %s set off %s state %s" % [waited, greeted_me, lost_interest, set_off, nonox.state])
		# E pets him: the petted pose (or now and then the blep), a mao or prr and another
		# halfway; E again within the pet does nothing more; then he loafs a while and goes
		# about his day.
		var by_him: Vector2 = nonox.at + Vector2(0.8, 0.0)
		student.position = Vector3(by_him.x, World.floor_height(by_him.x, by_him.y), by_him.y)
		var pets_before: int = critters.pets
		var first_pet: bool = critters.cat_in_reach().get("nonox", false) and critters.pet() and nonox.state == "petted" \
			and nonox.sprite.texture in [nonox.sheets.petted[0], nonox.sheets.blep[0]] \
			and critters._bubble_label.text in Critters.NONOX.lines
		var petted_for: float = nonox.timer
		var spam_ignored: bool = critters.pet() and critters.pets == pets_before + 1 and nonox.timer == petted_for
		var lingered := false
		critters._bubble_label.text = ""
		for i in 30 * 6:
			critters._update_nonox(nonox, 1.0 / 30.0, by_him, side)
			lingered = lingered or (nonox.state == "linger" and nonox.sprite.texture == nonox.sheets.loaf[0])
		var twice: bool = critters._bubble_label.text in Critters.NONOX.lines # the second line, halfway
		critters._pet_nonox(nonox, true)
		var blepped: bool = nonox.sprite.texture == nonox.sheets.blep[0] and critters._bubble_label.text in Critters.NONOX.lines
		for i in 30 * 14: # the pet (4 s) and the loaf after (5-8 s)
			critters._update_nonox(nonox, 1.0 / 30.0, by_him, side)
		checks.nonox_petted = first_pet and spam_ignored and twice and lingered and blepped and nonox.state not in ["petted", "linger"]
		if not checks.nonox_petted:
			print("nonox: petted %s spam ignored %s twice %s lingered %s blepped %s state %s" % [first_pet, spam_ignored, twice, lingered, blepped, nonox.state])
		_check_lenox(checks, critters, nonox, side)
		checks.npc_looks_and_says_hello = looks_right and ben.sprite.flip_h and not ben.noticed and greeted 			and not npcs.hello_for(bea).is_empty()
		# in the rain, umbrellas open outside, and not under the canteen roof
		npcs.rain = 1.0
		for i in 15:
			npcs.update(1.0 / 30.0)
		var lorna: Node3D = npcs.cast.filter(func(n: Node3D) -> bool: return n.id == "ate-lorna")[0]
		checks.npc_umbrellas = bea.umbrella.visible and lorna.sheltered and not lorna.umbrella.visible
		npcs.rain = 0.0
		for i in 15:
			npcs.update(1.0 / 30.0)
		checks.npc_umbrellas = checks.npc_umbrellas and not bea.umbrella.visible
		student.position = student_was
		# the campus sounds: busy by the APS front, and birds by day
		sound.warm_all()
		student.place(0.7, 5.3)
		_listen()
		sound.indoor = false
		var calls := sound.bird_calls
		for i in 600:
			sound._process(1.0 / 30.0)
		# weather: a shower wets the ground (glossy) and is heard, and the ground dries matte after
		atmosphere.start_raining()
		atmosphere.indoor = false
		atmosphere.focus = student.position
		for i in 5:
			atmosphere.update(0.1)
		sound.rain = atmosphere.rain
		var raining := atmosphere.rain > 0.99 and atmosphere.rain_fx.emitting and atmosphere.wet_count() > 0 and atmosphere.puddles.size() > 50 and atmosphere.puddles[0].visible
		atmosphere.rain_target = 0.0
		atmosphere.rain = 0.0
		atmosphere.update(0.1)
		sound.rain = 0.0
		checks.rain_wets_then_dries = raining and atmosphere.wet_count() == 0 and not atmosphere.puddles[0].visible
		# It stays dry under the Student Center's roof (end to end, back through the cafe's room) and under both of the
		# boulevard's covered walkways, and in the Main Building (lobby, corridor, the courtyard under its glass, the
		# galleries, the passage), and rains on the road, the crossings' pavers and the brick apron.
		var dry := func(x: float, y: float, z: float) -> bool:
			return atmosphere.shelters.any(func(box: GPUParticlesCollisionBox3D) -> bool:
				return AABB(box.position - box.size / 2.0, box.size).has_point(Vector3(x, y, z)))
		checks.roofs_dry_in_rain = dry.call(-156.0, 0.15, 81.0) and dry.call(-90.0, 3.2, 87.9) \
			and dry.call(-125.0, 1.0, StudentCenter.CAFE_BACK - 0.1) \
			and dry.call(Djdn.BUST.x, 1.0, Djdn.BUST.y) and dry.call(-147.5, 1.0, 96.0) and dry.call(-125.0, 0.5, Djdn.CENTRE_Z) and dry.call(-125.0, 5.4, 119.5) \
			and dry.call(-105.6, 0.6, 91.0) and dry.call(-151.0, 0.1, 76.0) and dry.call(-65.0, 3.0, 79.0) and dry.call(-151.0, 0.1, 53.3) and dry.call(-65.0, 3.0, 50.0) \
			and not dry.call(-160.0, 1.0, 82.0) and not dry.call(-106.0, 1.0, 72.0) and not dry.call(-106.0, 1.0, 57.0) and not dry.call(-106.0, 1.0, 64.6) \
			and [atmosphere.rain_fx, atmosphere.splash_fx].all(func(fx: GPUParticles3D) -> bool:
				return (fx.process_material as ParticleProcessMaterial).collision_mode == ParticleProcessMaterial.COLLISION_HIDE_ON_CONTACT)
		# The weathers: a storm flashes lightning and blows hard, overcast dims the sun; G
		# steps through them; then clear again.
		atmosphere.set_weather("clear", true)
		atmosphere.update(0.1)
		var sun_before := sun.light_energy
		atmosphere.set_weather("storm", true)
		for i in 200:
			atmosphere.update(0.1)
		var stormy: bool = atmosphere.strikes > 0 and atmosphere.rain > 0.99 and atmosphere.wind > 0.75
		atmosphere.set_weather("overcast", true)
		atmosphere.update(0.1)
		var dull := sun.light_energy < sun_before * 0.6
		var stepped := Atmosphere.WEATHERS.size() == 5 and not Atmosphere.WEATHER.has("fog")
		atmosphere.toggle_rain()
		stepped = stepped and atmosphere.weather == "rain"
		atmosphere.set_weather("clear", true)
		atmosphere.update(0.1)
		var hours_ok := HOURS.all(func(h: float) -> bool: return PRESETS.has(h))
		checks.weather_and_light = stormy and dull and stepped and hours_ok and environment.fog_height_density < 0.05
		# light: every tree drops leaves and (by day) casts shafts
		checks.leaves_and_shafts = world.trees.size() > 10 and atmosphere.leaves.size() == world.trees.size() 			and (night_now() or atmosphere.shafts.get_child_count() >= world.trees.size())
		checks.campus_sounds = sound.crowd > 0.9 and (sound.night or sound.bird_calls > calls)
		# Fast travel (dev): every place is walkable and the jump lands there, framed.
		var travelled := travel.panel.get_child(0).get_child(1).get_child_count() == travel_places().size()
		for i in travel_places().size():
			var place: Array = travel_places()[i]
			_travel_to(i)
			var spot: Vector2 = place[1]
			travelled = travelled and Vector2(student.position.x, student.position.z).distance_to(spot) < 0.01 \
				and is_equal_approx(target_width, place[2]) and (place.size() < 4 or absf(student.level() - place[3]) < 0.02)
		checks.fast_travel = travelled
		student.position = saved
		_snap_follow()
		_set_zoom(float(_args.get("zoom", "112")), true)
		_update_camera(1.0)
		_update_cutaways(0.0, true)
		# The free cam: F2 starts it where the camera stands, looking the same way, in
		# perspective; it flies along the view, and hands back the orthographic camera.
		var looking := -camera.global_basis.z
		var from := camera.position
		free_cam.enter()
		var same_view := camera.position.is_equal_approx(from) and (-camera.global_basis.z).dot(looking) > 0.999 			and camera.projection == Camera3D.PROJECTION_PERSPECTIVE
		free_cam.step(1.0, Vector3(0, 0, -1))
		var flown := absf(camera.position.distance_to(from) - free_cam.speed()) < 0.01 			and (camera.position - from).normalized().dot(looking) > 0.999
		var low := camera.position.y
		free_cam.step(1.0, Vector3(0, 1, 0))
		var risen := is_equal_approx(camera.position.y, low + free_cam.speed())
		var still := student.position
		_fly(0.5)
		_leave_free_cam()
		checks.free_cam = same_view and flown and risen and student.position == still and not free_cam.active 			and camera.projection == Camera3D.PROJECTION_ORTHOGONAL and is_equal_approx(camera.far, 240.0) 			and camera.position.distance_to(from) < 0.01
		# Right-drag turns the angle while the button is held, within the Q/E range.
		var saved_orbit := orbit
		orbit_goal = 0.12
		var right := InputEventMouseButton.new()
		right.button_index = MOUSE_BUTTON_RIGHT
		right.pressed = true
		_input(right)
		var drag := InputEventMouseMotion.new()
		drag.relative = Vector2(20, 0)
		_input(drag)
		var turned := is_equal_approx(orbit_goal, 0.12 - 20.0 * DRAG_TURN)
		drag.relative = Vector2(-1000, 0)
		_input(drag)
		var clamped := is_equal_approx(orbit_goal, ORBIT_MAX)
		right.pressed = false
		_input(right)
		_input(drag)
		checks.drag_angle = turned and clamped and not _dragging and is_equal_approx(orbit_goal, ORBIT_MAX)
		orbit = saved_orbit
		orbit_goal = saved_orbit
		_update_camera(1.0)
	var okay := not checks.values().has(false)
	print(JSON.stringify({"scene": "APS 2.5D", "checks": checks, "checks_pass": okay, "boxes": world.box_count,
		"nodes": scene.get_child_count(), "viewport": [viewport.size.x, viewport.size.y], "pixel_scale": pixel_scale,
		"renderer": RenderingServer.get_current_rendering_method()}))
	if _args.has("capture"):
		# --talk: open a conversation with whoever is in reach, to review the bubble
		if _args.has("talk") and npcs.interact():
			npcs.update(float(_args.get("talk-time", "0.6")))
			await get_tree().process_frame
			npcs.update(1.0 / 60.0)
		await RenderingServer.frame_post_draw
		var path: String = _args["capture"]
		var image := viewport.get_texture().get_image() if _args.has("raw") else get_viewport().get_texture().get_image()
		var result := image.save_png(path)
		print("Capture: ", path, " result=", result)
		okay = okay and result == OK
	get_tree().quit(0 if okay else 1)

## Lenox, the grey Persian lounger beside Nonox on the canteen patio (critters.gd, "Loungers").
func _check_lenox(checks: Dictionary, critters: Node, nonox: Dictionary, side: Vector2) -> void:
	var lenox: Dictionary = critters.cat_named("Lenox")
	var cfg: Dictionary = Critters.LENOX
	var mingming: Dictionary = critters.cats[0]
	var dt := 1.0 / 30.0
	var far := Vector2(0.0, 0.0)
	critters._rng.seed = 2112
	student.position = Vector3(far.x, World.floor_height(far.x, far.y), far.y)
	var feet := func() -> bool: # the sprite's bottom row on the ground, breathing or not
		var s: Sprite3D = lenox.sprite
		return absf(s.position.y - s.texture.get_height() * s.pixel_size * 0.5 * s.scale.y) < 0.001
	# Home: on the patio by Nonox, ~Mingming's height (1.05 of the density, the sheet's own
	# shade), wandering a few metres from home and back, never within the gap of Nonox.
	var home: Vector2 = cfg.home
	var size: float = (30.0 * lenox.sprite.pixel_size) / (31.0 * mingming.sprite.pixel_size)
	var by_nonox: float = home.distance_to(nonox.home)
	var at_home: bool = not lenox.is_empty() and not World.blocked(home.x, home.y) and lenox.sprite.modulate == Color.WHITE \
		and absf(World.floor_height(home.x, home.y) - World.floor_height(nonox.home.x, nonox.home.y)) < 0.05 \
		and by_nonox > cfg.min_gap_to_other_cats and by_nonox < 5.0 and size > 0.98 and size < 1.08
	nonox.at = nonox.home
	critters._place(nonox.node, nonox.at, 0.0)
	lenox.at = home
	critters._lounge(lenox)
	lenox.visit_t = 9999.0
	lenox.lonely = 9999.0
	var stayed := true
	var planted := true
	var faced := {}
	var looked := false
	for i in 30 * 120:
		var walked: float = lenox.walked
		critters._update_lounger(lenox, dt, far, side)
		stayed = stayed and (lenox.at as Vector2).distance_to(home) <= cfg.wander_radius[1] + 0.1 \
			and (lenox.at as Vector2).distance_to(nonox.at) >= cfg.min_gap_to_other_cats - 0.01
		planted = planted and feet.call()
		looked = looked or lenox.anim == "look_around"
		if lenox.walked > walked:
			faced[lenox.facing] = lenox.sprite.texture == lenox.sheets.walk[0]
	checks.lenox_home = at_home and stayed and planted and looked and lenox.walked > 4.0 and faced.size() == 2 \
		and faced.values().all(func(v: bool) -> bool: return v)
	if not checks.lenox_home:
		print("lenox: at home %s (size %.2f, %.1f m from Nonox) stayed %s planted %s looked %s walked %.1f faced %s" \
			% [at_home, size, by_nonox, stayed, planted, looked, lenox.walked, faced])
	# Visits: every hangout's legs are clear both ways, and he goes there, stays and comes home.
	var legs_clear := true
	for hangout in cfg.hangouts:
		var points: Array = [home] + hangout
		for i in points.size() - 1:
			if not (Critters._leg_clear(points[i], points[i + 1]) and Critters._leg_clear(points[i + 1], points[i])):
				legs_clear = false
				print("lenox: blocked leg %s - %s" % [points[i], points[i + 1]])
	# (he only sets off from home, and the two minutes above may have ended on a wander)
	lenox.at = home
	var visited := true
	for hangout in cfg.hangouts:
		critters._lounge(lenox)
		lenox.visit_t = 0.0
		lenox.timer = 9999.0
		var tries := 0
		while lenox.state == "idle" and tries < 200:
			lenox.visit_t = 0.0
			critters._update_lounger(lenox, dt, far, side)
			tries += 1
		lenox.visit = hangout # whichever he rolled, walk each in turn
		lenox.route = hangout.duplicate()
		for i in 30 * 40:
			critters._update_lounger(lenox, dt, far, side)
			if lenox.state == "stay":
				break
		var there: bool = lenox.state == "stay" and (lenox.at as Vector2).distance_to(hangout[-1]) < 0.1
		lenox.timer = 0.0
		for i in 30 * 40:
			critters._update_lounger(lenox, dt, far, side)
			if lenox.state == "idle":
				break
		visited = visited and tries < 200 and there and (lenox.at as Vector2).distance_to(home) < 0.1
	checks.lenox_visits = legs_clear and visited
	if not checks.lenox_visits:
		print("lenox: legs clear %s visited %s state %s at %s" % [legs_clear, visited, lenox.state, lenox.at])
	# Notice: walk up and he turns, meows with a bubble, then watches facing the camera; not again
	# for the cooldown.
	lenox.at = home
	critters._place(lenox.node, home, 0.0)
	critters._lounge(lenox)
	lenox.greet_cd = 0.0
	var up: Vector2 = home + Vector2(2.0, 0.0)
	critters._bubble_label.text = ""
	critters._update_lounger(lenox, dt, up, side)
	var meowed: bool = lenox.state == "meow" and lenox.anim == "meow" and critters._bubble_label.text in cfg.meows \
		and lenox.facing == signf((up - home).dot(side))
	for i in 30 * 2:
		critters._update_lounger(lenox, dt, up, side)
	var watching: bool = lenox.state == "idle" and lenox.anim == "idle_front"
	critters._bubble_label.text = ""
	for i in 30 * 10:
		critters._update_lounger(lenox, dt, up, side)
	checks.lenox_greets = meowed and watching and critters._bubble_label.text == "" and lenox.state == "idle"
	if not checks.lenox_greets:
		print("lenox: meowed %s watching %s quiet after %s state %s" % [meowed, watching, critters._bubble_label.text == "", lenox.state])
	# Petting: E plays petted with a line, spam is ignored, then side-on and back to idle; the 5th
	# pet in a row yawns "...".
	var by_him: Vector2 = home + Vector2(0.8, 0.0)
	student.position = Vector3(by_him.x, World.floor_height(by_him.x, by_him.y), by_him.y)
	var pets_before: int = critters.pets
	var first: bool = critters.cat_in_reach().name == "Lenox" and critters.pet() and lenox.state == "petted" \
		and lenox.anim == "petted" and critters._bubble_label.text in cfg.lines
	var spam_ignored: bool = critters.pet() and critters.pets == pets_before + 1
	for i in 30 * 3:
		critters._update_lounger(lenox, dt, by_him, side)
	var content: bool = lenox.state == "content" and lenox.anim == "idle_side"
	for i in 30 * 3:
		critters._update_lounger(lenox, dt, by_him, side)
	var back_idle: bool = lenox.state == "idle"
	for k in 3: # pets 2..4, each after the cooldown
		critters.pet()
		for i in int(30 * (cfg.pet_cooldown + 0.1)):
			critters._update_lounger(lenox, dt, by_him, side)
	critters._lounge(lenox)
	lenox.pet_cd = 0.0
	critters.pet()
	var tired: bool = lenox.streak % int(cfg.enough_pets) == 0 and lenox.state == "tired" and lenox.anim == "yawn" \
		and critters._bubble_label.text == "..."
	checks.lenox_petted = first and spam_ignored and content and back_idle and tired
	if not checks.lenox_petted:
		print("lenox: first %s spam ignored %s content %s idle %s tired %s (streak %d)" % [first, spam_ignored, content, back_idle, tired, lenox.streak])
	# Naps: alone long enough he may yawn and sleep, breathing with his feet planted; the student
	# walking up does not wake him, E does (a stretch, then the pet).
	student.position = Vector3(far.x, World.floor_height(far.x, far.y), far.y)
	critters._lounge(lenox)
	var tries := 0
	while lenox.state != "yawn" and tries < 50:
		lenox.lonely = 0.0
		critters._update_lounger(lenox, dt, far, side)
		tries += 1
	for i in 30 * 2:
		critters._update_lounger(lenox, dt, far, side)
	var scales := {}
	var breathing_planted := true
	for i in 30 * 4:
		critters._update_lounger(lenox, dt, by_him, side) # the student close by: he sleeps on
		scales[snappedf(lenox.sprite.scale.y, 0.005)] = true
		breathing_planted = breathing_planted and feet.call()
	var slept: bool = lenox.state == "sleep" and lenox.anim == "sleep" and scales.size() >= 3 and breathing_planted
	student.position = Vector3(by_him.x, World.floor_height(by_him.x, by_him.y), by_him.y)
	lenox.pet_cd = 0.0
	critters.pet()
	var stretched: bool = lenox.state == "stretch" and lenox.anim == "stretch"
	for i in int(30 * (cfg.stretch_hold + 0.1)):
		critters._update_lounger(lenox, dt, by_him, side)
	checks.lenox_naps = tries < 50 and slept and stretched and lenox.state == "petted" and lenox.sprite.scale.y == 1.0
	if not checks.lenox_naps:
		print("lenox: tries %d slept %s (scales %d planted %s) stretched %s state %s" % [tries, slept, scales.size(), breathing_planted, stretched, lenox.state])
	critters._lounge(lenox)
	lenox.at = home
	critters._place(lenox.node, home, 0.0)
