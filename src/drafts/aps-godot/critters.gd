extends Node3D
## Ambient life: the campus cats and the maya birds. Their sheets are PixelLab frames made
## from Mikko's references and cleaned in pxl (assets/drafts/characters/critters/pxl/),
## side-on, at the characters' density, edged in a darker tone of their own colour like the
## cast, and lit and shadowed like them.
##
## Cats: a dozen strays with names: five at their own spots, the rest scattered over the
## campus's open ground. They sit (now and then flicking the tail, blinking, grooming a paw or
## yawning), stroll, and curl up asleep, breathing (more at noon, at night and in the rain),
## and wake with a stretch. Stand still near one and it may come over; press E beside it to
## pet it (eyes closed, it leans into the hand and purrs). Run at one and it gallops off.
## Nonox, a blue-grey Persian kitten, lives on the APS canteen's patio (see "Nonox" below), and
## Lenox, a grey Persian, beside him (see "Loungers").
## Birds: flocks of maya (tree sparrows) hopping and pecking on the open ground by day.
## Come close, or run, and the whole flock flutters up and away; it lands again a while
## later. More flocks are scattered over the open ground, and small groups fly over the
## campus now and then. They are gone at night and in the rain.

const World := preload("res://world.gd")
const Npc := preload("res://npc.gd")
const Npcs := preload("res://npcs.gd")
const Opening := preload("res://opening.gd")

## Metres per sprite pixel: the characters' (85 px for 1.83 m).
const DENSITY := 1.83 / 85.0
## How close the student must be to pet a cat.
const PET_REACH := 1.3
## Birds take off when the student comes this close (further when running).
const SCARE := 2.4
const SCARE_RUNNING := 4.5

## name, home (world x, z), coat
const CATS := [
	{"name": "Mingming", "home": Vector2(-6.0, 6.2), "coat": "orange"},
	{"name": "Kiko", "home": Vector2(46.6, 40.0), "coat": "tuxedo"}, # past the canteen's tip: the patio is Nonox's,
	{"name": "Tisay", "home": Vector2(-31.0, 57.0), "coat": "grey"},
	{"name": "Itim", "home": Vector2(-24.0, 118.5), "coat": "black"},
	{"name": "Puti", "home": Vector2(-118.0, 83.0), "coat": "white"},
]
## Where flocks feed (world x, z) and how many birds each.
const FLOCKS := [
	[Vector2(12.0, 7.0), 6], [Vector2(24.0, 11.5), 5], [Vector2(-36.0, 52.5), 8],
	[Vector2(-84.0, 70.5), 6], [Vector2(-150.0, 63.0), 6], [Vector2(-20.0, 108.0), 7],
	[Vector2(52.0, 92.0), 5], [Vector2(-95.0, 56.0), 6],
]

## More cats, scattered over the open ground (the coat cycles); and how many more flocks.
const MORE_CATS := ["Muning", "Tagpi", "Bantot", "Kulot", "Mimi", "Garfield", "Sinta"]
const MORE_FLOCKS := 14
## Scattered spots keep this far (m) from each other and from the fixed ones.
const CAT_SPACING := 22.0
const FLOCK_SPACING := 14.0
## Birds flying over: a group every FLY_EVERY seconds (random within), at most FLYERS at once.
const FLY_EVERY := Vector2(3.0, 8.0)
const FLYERS := 4

var camera: Camera3D
var student: Node3D
var sound: Node
var to_screen: Callable
## Set by the scene each frame.
var hour := 16.5
var rain := 0.0
var cats: Array[Dictionary] = []
var flocks: Array[Dictionary] = []
## Groups flying over now: {birds: [{node, sprite, offset}], at, dir, height, travelled, phase}.
var flyers: Array[Dictionary] = []
var _next_flyers := 1.0
## Times a cat has been petted and a flock has taken off, for the checks.
var pets := 0
var takeoffs := 0
var _rng := RandomNumberGenerator.new()
var _hint := PanelContainer.new()
var _hint_label := Label.new()
var _bubble := PanelContainer.new()
var _bubble_label := Label.new()
var _bubble_cat: Dictionary = {}
var _bubble_age := 0.0
var _time := 0.0
## Hops chosen this frame: each asks the world's collision a few dozen times, so when many
## birds would hop at once the rest wait a frame (HOPS_PER_FRAME) rather than the frame stalling.
const HOPS_PER_FRAME := 4
var _hops := HOPS_PER_FRAME

func _ready() -> void:
	name = "Critters"
	_rng.seed = 7171
	for data in CATS:
		_add_cat(data)
	for data in FLOCKS:
		_add_flock(data[0], data[1])
	# the rest scattered over the open ground, apart from each other and the fixed spots
	var open := _open_ground()
	var taken: Array[Vector2] = []
	for data in CATS:
		taken.append(data.home)
	taken.append(NONOX.home)
	var coats := ["orange", "tuxedo", "grey", "black", "white"]
	for i in MORE_CATS.size():
		var spot := _pick(open, taken, CAT_SPACING)
		if spot != Vector2.INF:
			_add_cat({"name": MORE_CATS[i], "home": spot, "coat": coats[(i + 1) % coats.size()]})
	taken.clear()
	for data in FLOCKS:
		taken.append(data[0])
	for i in MORE_FLOCKS:
		var spot := _pick(open, taken, FLOCK_SPACING)
		if spot != Vector2.INF:
			_add_flock(spot, _rng.randi_range(3, 6))
	# last, so the scattered cats and flocks keep their spots
	_add_nonox()
	_add_lounger(LENOX)

## Open ground on a 4 m grid over the campus: walkable, at ground level, off the roads.
static func _open_ground() -> Array[Vector2]:
	var spots: Array[Vector2] = []
	for gx in range(-170, 92, 4):
		for gz in range(-2, 136, 4):
			var x := float(gx)
			var z := float(gz)
			if World.blocked(x, z) or World.floor_height(x, z) > 0.2:
				continue
			var across := World.across_road(x, z)
			if across > 3.5 and across < 11.5:
				continue # the carriageway and its kerbs
			spots.append(Vector2(x, z))
	return spots

## A random open spot at least `spacing` from every taken one (and taken with it), or INF.
func _pick(open: Array[Vector2], taken: Array[Vector2], spacing: float) -> Vector2:
	for attempt in 40:
		var spot: Vector2 = open[_rng.randi_range(0, open.size() - 1)]
		if taken.all(func(t: Vector2) -> bool: return t.distance_to(spot) >= spacing):
			taken.append(spot)
			return spot
	return Vector2.INF

# --- Sheets -----------------------------------------------------------------------

## The sheets come from pxl (assets/drafts/characters/critters/pxl/, built by its build.ps1):
## PixelLab frames, cleaned and on one palette per animal; the cats' coats are palette swaps.
## Frames per sheet, side by side.
const FRAMES := {"walk": 8, "sit": 1, "sleep": 1, "tail": 7, "blink": 4, "groom": 9, "yawn": 7, "petted": 5,
	"breathe": 6, "stretch": 12, "gallop": 5, "ground": 2, "hop": 3, "fly": 4}
## Frames a second of the cats' animations.
const FPS := {"tail": 8.0, "blink": 8.0, "groom": 6.0, "yawn": 6.0, "petted": 4.0, "breathe": 3.0, "stretch": 6.0}
## While it sits, a cat now and then flicks its tail, blinks, grooms a paw or yawns
## (each played once): the chances, and the seconds between.
const FIDGETS := {"tail": 0.35, "blink": 0.35, "groom": 0.15, "yawn": 0.15}
const FIDGET_EVERY := Vector2(2.5, 6.0)

static func _load(name: String, frames: int) -> Array:
	return [load("res://sprites/critters/%s.png" % name), frames]

static func _cat_sheets(coat: String) -> Dictionary:
	var sheets := {}
	for pose in ["walk", "gallop", "sit", "sleep", "tail", "blink", "groom", "yawn", "petted", "breathe", "stretch"]:
		sheets[pose] = _load("cat_%s_%s" % [pose, coat], FRAMES[pose])
	return sheets

static var _bird_sheets: Dictionary = {}
static func _birds() -> Dictionary:
	if _bird_sheets.is_empty():
		_bird_sheets = {"ground": _load("maya_ground", FRAMES.ground), "hop": _load("maya_hop", FRAMES.hop),
			"fly": _load("maya_fly", FRAMES.fly)}
	return _bird_sheets

static func _sprite(texture: Texture2D, frames: int) -> Sprite3D:
	var sprite := Sprite3D.new()
	sprite.shaded = true
	sprite.double_sided = true
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.alpha_scissor_threshold = 0.35
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	sprite.pixel_size = DENSITY
	sprite.texture = texture
	sprite.hframes = frames
	return sprite

static func _show(sprite: Sprite3D, sheet: Array, frame: int) -> void:
	if sprite.texture != sheet[0]:
		sprite.texture = sheet[0]
		sprite.hframes = sheet[1]
	sprite.frame = posmod(frame, sheet[1])
	sprite.position.y = sprite.texture.get_height() * sprite.pixel_size * 0.5

# --- Cats -------------------------------------------------------------------------

func _add_cat(data: Dictionary) -> void:
	var sheets := _cat_sheets(data.coat)
	var sprite := _sprite(sheets.sit[0], sheets.sit[1])
	sprite.name = "Cat_" + data.name
	var body := Node3D.new()
	body.name = "Cat_" + data.name
	body.add_child(sprite)
	add_child(body)
	var home := Npcs.free_spot(data.home)
	var cat := {"name": data.name, "node": body, "sprite": sprite, "sheets": sheets, "home": home, "at": home,
		"state": "sit", "timer": _rng.randf_range(2.0, 6.0), "target": home, "facing": 1.0, "phase": 0.0, "walked": 0.0,
		"fidget": "", "fidget_t": 0.0, "next_fidget": _rng.randf_range(FIDGET_EVERY.x, FIDGET_EVERY.y), "fidgets": 0}
	_place(body, home, 0.0)
	cats.append(cat)

func _update_cat(cat: Dictionary, delta: float, at: Vector2, still: bool, running: bool, right: Vector2) -> void:
	var toward: Vector2 = at - cat.at
	var near := toward.length()
	cat.timer -= delta
	cat.phase += delta
	var sleepy := 0.6 if (hour >= 18.0 or hour < 6.0 or (hour >= 11.0 and hour < 14.0) or rain > 0.35) else 0.2
	if running and near < 2.2 and cat.state != "dash":
		# startled: dash away from the student
		cat.state = "dash"
		cat.timer = 1.4
		cat.target = _clear_spot(cat.at, cat.at - toward.normalized() * 3.5)
	# seconds in this state; a fidget stops when the cat does something else
	if cat.state != cat.get("was", ""):
		cat.was = cat.state
		cat.t = 0.0
		cat.fidget = ""
	cat.t += delta
	match cat.state:
		"petted":
			# eyes closed, the head lifting into the hand and back
			_show(cat.sprite, cat.sheets.petted, 1 + int(cat.t * FPS.petted) % 4)
			if cat.timer <= 0.0:
				cat.state = "sit"
				cat.timer = _rng.randf_range(2.0, 5.0)
		"sleep":
			_show(cat.sprite, cat.sheets.breathe, int(cat.t * FPS.breathe))
			if cat.timer <= 0.0:
				cat.state = "stretch" # it wakes with a stretch, then strolls off
		"stretch":
			var frame := int(cat.t * FPS.stretch)
			_show(cat.sprite, cat.sheets.stretch, mini(frame, FRAMES.stretch - 1))
			if frame >= FRAMES.stretch:
				cat.state = "walk"
				cat.target = _clear_spot(cat.at, cat.home + Vector2(_rng.randf_range(-5.0, 5.0), _rng.randf_range(-3.0, 3.0)))
		"sit":
			_sit(cat, delta)
			if near < 6.0 and absf(toward.dot(right)) > 0.05:
				cat.facing = signf(toward.dot(right))
			if still and near < 4.5 and near > 1.0 and _rng.randf() < delta * 0.25:
				cat.state = "come" # curious: it walks over to a student standing still
			elif cat.timer <= 0.0:
				if _rng.randf() < sleepy:
					cat.state = "sleep"
					cat.timer = _rng.randf_range(8.0, 20.0)
				else:
					cat.state = "walk"
					cat.target = _clear_spot(cat.at, cat.home + Vector2(_rng.randf_range(-5.0, 5.0), _rng.randf_range(-3.0, 3.0)))
		"come":
			cat.target = cat.at + toward - toward.normalized() * 0.7
			if not still or near < 0.8 or near > 6.0:
				cat.state = "sit"
				cat.timer = _rng.randf_range(4.0, 8.0)
				if near < 1.2 and sound != null:
					sound.meow()
					_say(cat, NONOX.meows[_rng.randi_range(0, NONOX.meows.size() - 1)])
			else:
				_walk(cat, delta, 0.9, right)
		"walk", "dash":
			if _walk(cat, delta, 2.6 if cat.state == "dash" else 0.6, right) or cat.timer < -12.0:
				cat.state = "sit"
				cat.timer = _rng.randf_range(3.0, 8.0)

## Sitting: still, with now and then a tail flick, a blink, a groom or a yawn, played once.
func _sit(cat: Dictionary, delta: float) -> void:
	if cat.fidget != "":
		cat.fidget_t += delta
		var frame := int(cat.fidget_t * FPS[cat.fidget])
		if frame < FRAMES[cat.fidget]:
			_show(cat.sprite, cat.sheets[cat.fidget], frame)
			return
		cat.fidget = ""
		cat.next_fidget = _rng.randf_range(FIDGET_EVERY.x, FIDGET_EVERY.y)
	_show(cat.sprite, cat.sheets.sit, 0)
	cat.next_fidget -= delta
	if cat.next_fidget <= 0.0:
		var roll := _rng.randf()
		for fidget in FIDGETS:
			roll -= FIDGETS[fidget]
			if roll <= 0.0 or fidget == FIDGETS.keys()[-1]:
				cat.fidget = fidget
				break
		cat.fidget_t = 0.0
		cat.fidgets += 1

## Steps the cat towards its target; true once it has arrived (or is stuck).
func _walk(cat: Dictionary, delta: float, speed: float, right: Vector2) -> bool:
	var to: Vector2 = cat.target - cat.at
	if to.length() < 0.06:
		return true
	var step := to.limit_length(speed * delta)
	var next: Vector2 = cat.at + step
	if World.blocked(next.x, next.y) or absf(World.floor_height(next.x, next.y) - World.floor_height(cat.at.x, cat.at.y)) > 0.2:
		return true
	cat.at = next
	cat.walked += step.length()
	# Nonox keeps his facing when he walks mostly into or out of the screen
	if absf(step.dot(right)) > (0.3 * step.length() if cat.has("nonox") else 0.0001):
		cat.facing = signf(step.dot(right))
	# dashing off it gallops, a longer stride per frame
	if cat.state == "dash":
		_show(cat.sprite, cat.sheets.gallop, int(cat.walked / 0.2))
	else:
		_show(cat.sprite, cat.sheets.walk, int(cat.walked / cat.get("stride", 0.09)))
	_place(cat.node, cat.at, 0.0)
	return false

## The furthest spot towards `wish` reachable in a straight line.
static func _clear_spot(from: Vector2, wish: Vector2) -> Vector2:
	var best := from
	var best_floor := NAN # the last spot's height, carried on (each query is ~0.1 ms)
	for i in range(1, 13):
		var spot := from.lerp(wish, i / 12.0)
		if World.blocked(spot.x, spot.y):
			break
		if is_nan(best_floor):
			best_floor = World.floor_height(best.x, best.y)
		var floor := World.floor_height(spot.x, spot.y)
		if absf(floor - best_floor) > 0.2:
			break
		best = spot
		best_floor = floor
	return best

func cat_in_reach() -> Dictionary:
	for cat in cats:
		if (cat.at as Vector2).distance_to(Vector2(student.position.x, student.position.z)) < PET_REACH:
			return cat
	return {}

## E beside a cat: it sits for a pet and purrs. False when no cat is near.
func pet() -> bool:
	var cat := cat_in_reach()
	if cat.is_empty():
		return false
	if cat.has("nonox"):
		if cat.pet_cd <= 0.0:
			_pet_nonox(cat, _rng.randf() < NONOX.blep_chance)
		return true
	if cat.has("lounger"):
		_pet_lounger(cat)
		return true
	cat.state = "petted"
	cat.timer = 2.2
	pets += 1
	if sound != null:
		sound.purr()
	_say(cat, "Prrr...")
	return true

# --- Nonox ------------------------------------------------------------------------

## Nonox, a 6-month-old blue-grey Persian kitten from a real cat (the handoff, with its sheet,
## mockups and spec, is in assets/drafts/characters/critters/nonox/). He lives on the APS
## canteen's herringbone patio, between the umbrella tables and the kerb, loafing or sitting
## and now and then wandering a few metres about it; no other cat lives near. Every so often
## he walks up to the student, says mao and waits to be petted; ignored, he gives them the
## stink-eye or just goes. Pet him (E) and he mews or trills twice, purring (now and then with
## a blep); then he loafs a while beside the student, still purring. His mao and prr are
## kitten sounds of their own (audio.gd's mew and trill), longer for each o or r. Times are seconds, distances metres; ranges are random within.
const NONOX := {
	"name": "Nonox",
	"home": Vector2(27.3, 21.6), # world: on the canteen patio's south end, by the umbrella table at (29.8, 21.0)
	"shade": 0.78, # multiplies his sheet: the handoff's grey read too light on the brick
	"scale": 0.92, # of DENSITY: he sits 21 px against Mingming's 31 at hers, ~0.68 of her height
	"speed": 1.44, # 0.6 of the student's walk
	"stride": 0.18, # metres a walk frame: 8 frames a second at his speed
	"sit_chance": 0.3, # resting, he sits up; else he loafs
	"wander_every": Vector2(6.0, 12.0),
	"wander_reach": Vector2(1.5, 5.0), # from home, on the patio's brick
	"approach_every": Vector2(45.0, 90.0),
	"approach_range": 12.0,
	"approach_stop": 1.0,
	"approach_give_up": 3.0, # the student has walked this far from where he set off for them
	"greet_time": 8.0,
	"sulk_chance": 0.3,
	"sulk_time": 1.5,
	"petted_time": 4.0, # two lines, a purr with each
	"pet_cooldown": 4.0, # E again within this (the whole pet) does nothing
	"linger": Vector2(5.0, 8.0), # loafing beside the student after a pet, still purring
	"blep_chance": 0.05,
	"meows": ["maoo", "mao", "maoooo"],
	"lines": ["mao", "maoo", "maooo", "prr", "prrrr"], # petted
}

static func _leg_clear(a: Vector2, b: Vector2) -> bool:
	return _clear_spot(a, b).distance_to(b) < 0.06

var _quiet := false

static func _nonox_sheets() -> Dictionary:
	var sheets := {}
	for pose in ["walk", "front", "loaf", "sit", "petted", "blep"]:
		sheets[pose] = _load("nonox_" + pose, 4 if pose == "walk" else 1)
	return sheets

func _roll(range: Vector2) -> float:
	return _rng.randf_range(range.x, range.y)

func _add_nonox() -> void:
	var sheets := _nonox_sheets()
	var sprite := _sprite(sheets.loaf[0], 1)
	sprite.pixel_size = DENSITY * NONOX.scale
	sprite.modulate = Color(NONOX.shade, NONOX.shade, NONOX.shade)
	sprite.name = "Cat_Nonox"
	var body := Node3D.new()
	body.name = "Cat_Nonox"
	body.add_child(sprite)
	add_child(body)
	var home: Vector2 = NONOX.home
	cats.append({"name": NONOX.name, "nonox": true, "node": body, "sprite": sprite, "sheets": sheets, "home": home,
		"at": home, "base": home, "state": "idle", "pose": "loaf", "timer": _roll(NONOX.wander_every), "target": home,
		"facing": 1.0, "phase": 0.0, "walked": 0.0, "stride": NONOX.stride, "route": [], "left_from": Vector2.INF,
		"met_at": home, "approach_t": _roll(NONOX.approach_every), "pet_cd": 0.0, "blep": false})
	_place(body, home, 0.0)

func _nonox() -> Dictionary:
	return cat_named(NONOX.name)

## Resting: he loafs, or now and then sits up, until he wanders again.
func _rest(cat: Dictionary) -> void:
	cat.state = "idle"
	cat.pose = "sit" if _rng.randf() < NONOX.sit_chance else "loaf"
	cat.timer = _roll(NONOX.wander_every)

## Somewhere on the patio a few metres from home, as far as he can get in a line, and in a
## line back home; the brick only (not down the kerb, nor up into the canteen).
func _wander_to(cat: Dictionary) -> Vector2:
	var home: Vector2 = cat.home
	var spot := _clear_spot(cat.at, home + Vector2.from_angle(_rng.randf() * TAU) * _roll(NONOX.wander_reach))
	if not _on_patio(spot) or not _leg_clear(spot, home):
		return cat.at
	return spot

static func _on_patio(at: Vector2) -> bool:
	var home: Vector2 = NONOX.home
	return at.distance_to(home) <= NONOX.wander_reach.y + 0.1 \
		and absf(World.floor_height(at.x, at.y) - World.floor_height(home.x, home.y)) < 0.05

## Back along the line he came by to wherever he left from to see the student.
func _walk_back(cat: Dictionary) -> void:
	if cat.left_from == Vector2.INF:
		_rest(cat)
		return
	cat.route = [cat.left_from]
	cat.left_from = Vector2.INF
	cat.state = "walk_route"

## Off to the student, if he can get to a metre from them in a line; else he tries again soon.
func _approach(cat: Dictionary, at: Vector2) -> bool:
	var stop: Vector2 = at + (cat.at - at).normalized() * NONOX.approach_stop
	if (cat.at as Vector2).distance_to(at) <= NONOX.approach_stop:
		stop = cat.at
	if not _leg_clear(cat.at, stop):
		cat.approach_t = 2.0
		return false
	cat.left_from = cat.at
	cat.met_at = at
	cat.target = stop
	cat.state = "approach"
	return true

## A pet: he stops where he is, faces the student, mews or trills and purrs (now and then
## blepping). On his way back to where he was, he carries on after; else he rests.
func _pet_nonox(cat: Dictionary, blep: bool) -> void:
	var right := Vector2(camera.global_transform.basis.x.x, camera.global_transform.basis.x.z).normalized()
	_face(cat, Vector2(student.position.x, student.position.z), right)
	cat.pet_cd = NONOX.pet_cooldown
	cat.approach_t = _roll(NONOX.approach_every)
	cat.blep = blep
	cat.state = "petted"
	cat.timer = NONOX.petted_time
	pets += 1
	_show(cat.sprite, cat.sheets.blep if blep else cat.sheets.petted, 0)
	_nonox_says(cat, NONOX.lines)

## A line said, with its sound: a mew for each mao, a trill for each prr; purring when petted.
func _nonox_says(cat: Dictionary, lines: Array) -> void:
	var line: String = lines[_rng.randi_range(0, lines.size() - 1)]
	_say(cat, line)
	if sound == null:
		return
	if line.begins_with("m"):
		sound.mew(line.count("o"))
	else:
		sound.trill(line.count("r"))
	if cat.state == "petted":
		sound.purr()

func _face(cat: Dictionary, at: Vector2, right: Vector2) -> void:
	var side: float = (at - cat.at).dot(right)
	if absf(side) > 0.05:
		cat.facing = signf(side)

## A frame of Nonox; `at` is the student's ground position.
func _update_nonox(cat: Dictionary, delta: float, at: Vector2, right: Vector2) -> void:
	cat.timer -= delta
	cat.approach_t -= delta
	cat.pet_cd -= delta
	match cat.state:
		"idle":
			_show(cat.sprite, cat.sheets[cat.pose], 0)
			if cat.approach_t <= 0.0 and not _quiet and (cat.at as Vector2).distance_to(at) < NONOX.approach_range \
					and _approach(cat, at):
				pass
			elif cat.timer <= 0.0:
				cat.state = "wander"
				cat.target = _wander_to(cat)
		"wander":
			if _walk(cat, delta, NONOX.speed, right) or cat.timer < -12.0:
				_rest(cat)
		"walk_route":
			if cat.route.is_empty():
				_rest(cat)
				return
			cat.target = cat.route[0]
			if _walk(cat, delta, NONOX.speed, right):
				# shortcut: the way back is the line he came by, so a stuck leg is a bug; he hops to its
				# end rather than standing stuck for good
				cat.at = cat.route.pop_front()
				_place(cat.node, cat.at, 0.0)
		"approach":
			if at.distance_to(cat.met_at) > NONOX.approach_give_up:
				cat.approach_t = _roll(NONOX.approach_every) # not straight after them again
				_walk_back(cat)
			elif _walk(cat, delta, NONOX.speed, right):
				if (cat.at as Vector2).distance_to(cat.target) < 0.1:
					cat.state = "greet"
					cat.timer = NONOX.greet_time
					_face(cat, at, right)
					_show(cat.sprite, cat.sheets.front, 0)
					_nonox_says(cat, NONOX.meows)
				else:
					_walk_back(cat)
		"greet":
			_face(cat, at, right)
			_show(cat.sprite, cat.sheets.front, 0)
			if cat.timer <= 0.0:
				cat.approach_t = _roll(NONOX.approach_every)
				if _rng.randf() < NONOX.sulk_chance:
					cat.state = "sulk" # the stink-eye
					cat.timer = NONOX.sulk_time
				else:
					_walk_back(cat)
		"sulk":
			_face(cat, at, right)
			_show(cat.sprite, cat.sheets.blep, 0)
			if cat.timer <= 0.0:
				_walk_back(cat)
		"petted":
			_face(cat, at, right)
			_show(cat.sprite, cat.sheets.blep if cat.blep else cat.sheets.petted, 0)
			var half: float = NONOX.petted_time * 0.5
			if cat.timer <= half and cat.timer + delta > half:
				_nonox_says(cat, NONOX.lines) # the second line, halfway through
			if cat.timer <= 0.0:
				cat.state = "linger"
				cat.timer = _roll(NONOX.linger)
				if sound != null:
					sound.purr()
		"linger":
			_show(cat.sprite, cat.sheets.loaf, 0)
			if cat.timer > 0.0:
				pass
			elif not cat.route.is_empty():
				cat.state = "walk_route"
			else:
				_walk_back(cat)

# --- Loungers: Lenox ----------------------------------------------------------------

## Lenox, a fluffy grey Persian, a male (assets/drafts/characters/critters/lenox/, with the plan):
## Sasha's sheet recoloured, so the loungers share their frames, their animations and this state
## machine, each with a config dict of its own. He lives on the canteen patio beside Nonox. A calm
## grown cat: he keeps to his home spot, wanders a few metres and comes back, looks about, naps
## (yawning first, waking with a stretch), and now and then visits a spot nearby by fixed straight
## legs (no navmesh). Walk up and he turns, meows and waits to be petted (E); the 5th pet in a row
## he yawns. He never comes to the student, and keeps clear of the other patio cats.
## Times are seconds, distances metres; [a, b] is random within.
const LENOX := {
	"name": "Lenox",
	"sheet": "lenox", # sprites/critters/lenox_poses.png and lenox_walk.png (split.mjs)
	"home": Vector2(27.8, 19.7), # world: the canteen patio's south end, ~2 m from Nonox's home, clear of the street light
	"draw_scale": 1.05, # of DENSITY (Sasha's): he sits 30 px, ~1.02 of Mingming's height
	"shade": 1.0, # his darkness is in the sheet; not Nonox's 0.78
	"walk_speed_mult": 0.5, # of the student's walk (2.4 m/s)
	"stride": 0.15, # metres a walk frame: 8 frames a second at his speed
	"front_chance": 0.5, # resting, he faces the camera; else side-on
	"wander_interval": [12.0, 25.0], # at home, before he wanders
	"wander_radius": [2.0, 3.0],
	"away_stay": [3.0, 6.0], # off home, before he walks back
	"look_around_interval": [8.0, 15.0],
	"nap_after_idle": [60.0, 120.0], # with no one near
	"nap_chance": 0.5,
	"nap_duration": [30.0, 60.0],
	"yawn_hold": 1.0,
	"stretch_hold": 1.2,
	"visit_interval": [180.0, 300.0],
	"visit_chance": 0.25,
	"visit_stay": [20.0, 40.0],
	"hangouts": [ # each the legs from home; the way back is the same legs reversed
		[Vector2(28.0, 13.5), Vector2(29.0, 7.0)], # by the canteen steps
		[Vector2(27.0, 13.0), Vector2(27.0, 8.0), Vector2(22.5, 7.0)], # the APS front
	],
	"notice_range": 3.0,
	"greet_cooldown": 20.0,
	"meow_hold": 0.8,
	"petted_duration": 2.0,
	"after_pet": 3.0, # side-on, content, after a pet
	"pet_cooldown": 3.0,
	"pet_streak_gap": 10.0, # pets closer than this are "in a row"
	"enough_pets": 5,
	"meows": ["Mrrrow.", "Meow!"],
	"lines": ["Mrrrow.", "Meow!", "Prrr..."],
	"min_gap_to_other_cats": 1.5, # from Nonox and the other loungers
}

## Frames of the loungers' sheet (split.mjs keeps the JSON's order): sit_front 0, sit_front_tail 1,
## sit_tail_flick 2, side_sit 3, side_sit_look 4, side_idle 5, side_blink 6, side_look_up 7,
## side_happy 8, side_meow 9, walk 10-13, sleep 14, stretch 15, yawn 16. [frames, fps, loops]
const LOUNGER_ANIMS := {
	"idle_front": [[1, 1, 1, 1, 1, 2], 5.0, true],
	"idle_side": [[5, 5, 5, 5, 5, 6], 5.0, true],
	"look_around": [[3, 4, 7, 4], 3.0, false],
	"meow": [[9], 1.0, false],
	"petted": [[8], 1.0, false],
	"sleep": [[14], 1.0, false],
	"stretch": [[15], 1.0, false],
	"yawn": [[16], 1.0, false],
}

func _r(range: Array) -> float:
	return _rng.randf_range(range[0], range[1])

func _add_lounger(cfg: Dictionary) -> void:
	var sheets := {"poses": _load(cfg.sheet + "_poses", 17), "walk": _load(cfg.sheet + "_walk", 4)}
	var sprite := _sprite(sheets.poses[0], 17)
	sprite.pixel_size = DENSITY * cfg.draw_scale
	sprite.modulate = Color(cfg.shade, cfg.shade, cfg.shade)
	sprite.name = "Cat_" + cfg.name
	var body := Node3D.new()
	body.name = "Cat_" + cfg.name
	body.add_child(sprite)
	add_child(body)
	var home: Vector2 = cfg.home
	var cat := {"name": cfg.name, "lounger": cfg, "node": body, "sprite": sprite, "sheets": sheets, "home": home,
		"at": home, "target": home, "facing": 1.0, "walked": 0.0, "stride": cfg.stride, "route": [], "visit": [],
		"state": "idle", "anim": "idle_front", "anim_t": 0.0, "timer": _r(cfg.wander_interval),
		"look_t": _r(cfg.look_around_interval), "lonely": _r(cfg.nap_after_idle), "visit_t": _r(cfg.visit_interval),
		"greet_cd": 0.0, "pet_cd": 0.0, "streak": 0, "since_pet": INF, "resume": "", "woken_by_pet": false}
	_place(body, home, 0.0)
	cats.append(cat)

func cat_named(cat_name: String) -> Dictionary:
	for cat in cats:
		if cat.name == cat_name:
			return cat
	return {}

func _play(cat: Dictionary, anim: String) -> void:
	cat.anim = anim
	cat.anim_t = 0.0

## Shows the lounger's animation; asleep, he breathes (Y-scale 1.00-1.03, feet kept on the ground).
func _show_lounger(cat: Dictionary, delta: float) -> void:
	cat.anim_t += delta
	var anim: Array = LOUNGER_ANIMS[cat.anim]
	var frames: Array = anim[0]
	var i := int(cat.anim_t * anim[1])
	_show(cat.sprite, cat.sheets.poses, frames[posmod(i, frames.size()) if anim[2] else mini(i, frames.size() - 1)])
	cat.sprite.scale.y = 1.015 - 0.015 * cos(cat.anim_t * 1.6) if cat.anim == "sleep" else 1.0
	cat.sprite.position.y *= cat.sprite.scale.y

## Resting where he is, facing the camera or side-on.
func _lounge(cat: Dictionary) -> void:
	var cfg: Dictionary = cat.lounger
	cat.state = "idle"
	_play(cat, "idle_front" if _rng.randf() < cfg.front_chance else "idle_side")
	cat.timer = _r(cfg.wander_interval) if _at_home(cat) else _r(cfg.away_stay)

func _at_home(cat: Dictionary) -> bool:
	return (cat.at as Vector2).distance_to(cat.home) < 0.3

## True when `spot` keeps min_gap from Nonox and every other lounger.
func _clear_of_cats(cat: Dictionary, spot: Vector2) -> bool:
	for other in cats:
		if other != cat and (other.has("nonox") or other.has("lounger")) \
				and (other.at as Vector2).distance_to(spot) < cat.lounger.min_gap_to_other_cats:
			return false
	return true

## A few metres from home in a line, on home's floor, with a line back and clear of the cats.
func _lounger_wander(cat: Dictionary) -> Vector2:
	var home: Vector2 = cat.home
	var spot := _clear_spot(cat.at, home + Vector2.from_angle(_rng.randf() * TAU) * _r(cat.lounger.wander_radius))
	if absf(World.floor_height(spot.x, spot.y) - World.floor_height(home.x, home.y)) > 0.05 \
			or not _leg_clear(spot, home) or not _clear_of_cats(cat, spot):
		return cat.at
	return spot

## Walks the route's legs; true once at the last one. A step that would bring him within the gap of
## another cat waits (the cats move on soon); a blocked leg is a bug the check catches, so he hops
## to its end rather than stand stuck.
func _walk_legs(cat: Dictionary, delta: float, right: Vector2) -> bool:
	if cat.route.is_empty():
		return true
	cat.target = cat.route[0]
	var next: Vector2 = (cat.at as Vector2).move_toward(cat.target, 0.3)
	if not _clear_of_cats(cat, next) and _clear_of_cats(cat, cat.at):
		_show(cat.sprite, cat.sheets.walk, int(cat.walked / cat.stride))
		return false
	if _walk(cat, delta, 2.4 * cat.lounger.walk_speed_mult, right):
		cat.at = cat.route.pop_front()
		_place(cat.node, cat.at, 0.0)
	return cat.route.is_empty()

## A frame of a lounger; `at` is the student's ground position.
func _update_lounger(cat: Dictionary, delta: float, at: Vector2, right: Vector2) -> void:
	var cfg: Dictionary = cat.lounger
	cat.timer -= delta
	cat.greet_cd -= delta
	cat.pet_cd -= delta
	cat.since_pet += delta
	cat.visit_t -= delta
	var near: bool = (cat.at as Vector2).distance_to(at) < cfg.notice_range and not _quiet
	if near:
		cat.lonely = _r(cfg.nap_after_idle)
	else:
		cat.lonely -= delta
	match cat.state:
		"idle":
			cat.look_t -= delta
			if cat.anim == "look_around" and cat.anim_t * LOUNGER_ANIMS.look_around[1] >= LOUNGER_ANIMS.look_around[0].size():
				_play(cat, "idle_side")
			if near and cat.greet_cd <= 0.0:
				cat.greet_cd = cfg.greet_cooldown
				cat.state = "meow"
				cat.timer = cfg.meow_hold
				_face(cat, at, right)
				_play(cat, "meow")
				_say(cat, cfg.meows[_rng.randi_range(0, cfg.meows.size() - 1)])
				if sound != null:
					sound.meow()
			elif near and cat.anim != "idle_front":
				_play(cat, "idle_front") # watching the student, waiting to be petted
			elif cat.lonely <= 0.0:
				cat.lonely = _r(cfg.nap_after_idle)
				if _rng.randf() < cfg.nap_chance:
					cat.state = "yawn"
					cat.timer = cfg.yawn_hold
					_play(cat, "yawn")
			elif cat.visit_t <= 0.0 and _at_home(cat) and not near:
				cat.visit_t = _r(cfg.visit_interval)
				if _rng.randf() < cfg.visit_chance and not cfg.hangouts.is_empty():
					cat.visit = cfg.hangouts[_rng.randi_range(0, cfg.hangouts.size() - 1)]
					cat.route = cat.visit.duplicate()
					cat.state = "visit"
			elif cat.timer <= 0.0 and not near:
				cat.route = [cat.home if not _at_home(cat) else _lounger_wander(cat)]
				cat.state = "wander"
			elif cat.look_t <= 0.0 and not near:
				cat.look_t = _r(cfg.look_around_interval)
				_play(cat, "look_around")
		"wander":
			if _walk_legs(cat, delta, right):
				_lounge(cat)
		"visit":
			if _walk_legs(cat, delta, right):
				cat.state = "stay"
				cat.timer = _r(cfg.visit_stay)
				_play(cat, "idle_side")
		"stay":
			if cat.timer <= 0.0 and not near:
				var back: Array = cat.visit.duplicate()
				back.reverse()
				back.pop_front() # he stands at the last leg's end
				back.append(cat.home)
				cat.route = back
				cat.state = "come_home"
		"come_home":
			if _walk_legs(cat, delta, right):
				_lounge(cat)
		"meow":
			if cat.timer <= 0.0:
				cat.state = "idle"
				cat.timer = _r(cfg.away_stay)
				_play(cat, "idle_front")
		"yawn":
			if cat.timer <= 0.0:
				cat.state = "sleep"
				cat.timer = _r(cfg.nap_duration)
				_play(cat, "sleep")
		"sleep":
			if cat.timer <= 0.0:
				cat.state = "stretch"
				cat.timer = cfg.stretch_hold
				_play(cat, "stretch")
		"stretch":
			if cat.timer <= 0.0:
				if cat.woken_by_pet:
					cat.woken_by_pet = false
					_lounger_petted(cat)
				else:
					_lounge(cat)
		"petted":
			_face(cat, at, right)
			if cat.timer <= 0.0:
				cat.state = "content"
				cat.timer = cfg.after_pet
				_play(cat, "idle_side")
		"content":
			if cat.timer <= 0.0:
				if cat.resume == "":
					_lounge(cat)
				else:
					cat.state = cat.resume # carries on with the trip he was petted on
					cat.timer = 0.0 # at the hangout, he heads home
					cat.resume = ""
		"tired":
			if cat.timer <= 0.0:
				_lounge(cat)
	if cat.state not in ["wander", "visit", "come_home"]:
		_show_lounger(cat, delta)

## E beside a lounger: asleep, he wakes with a stretch first; the 5th pet in a row he yawns.
func _pet_lounger(cat: Dictionary) -> void:
	var cfg: Dictionary = cat.lounger
	if cat.pet_cd > 0.0 or cat.state in ["stretch", "yawn", "tired"]:
		return
	cat.pet_cd = cfg.pet_cooldown
	cat.streak = cat.streak + 1 if cat.since_pet < cfg.pet_streak_gap else 1
	cat.since_pet = 0.0
	pets += 1
	if cat.state == "sleep":
		cat.woken_by_pet = true
		cat.state = "stretch"
		cat.timer = cfg.stretch_hold
		_play(cat, "stretch")
		return
	cat.resume = cat.state if cat.state in ["wander", "visit", "stay", "come_home"] else ""
	_lounger_petted(cat)

func _lounger_petted(cat: Dictionary) -> void:
	var cfg: Dictionary = cat.lounger
	var right := Vector2(camera.global_transform.basis.x.x, camera.global_transform.basis.x.z).normalized()
	_face(cat, Vector2(student.position.x, student.position.z), right)
	if cat.streak > 0 and cat.streak % int(cfg.enough_pets) == 0:
		cat.state = "tired" # enough for now
		cat.timer = cfg.yawn_hold
		_play(cat, "yawn")
		_say(cat, "...")
		return
	cat.state = "petted"
	cat.timer = cfg.petted_duration
	_play(cat, "petted")
	_say(cat, cfg.lines[_rng.randi_range(0, cfg.lines.size() - 1)])
	if sound != null:
		sound.purr()

# --- Birds ------------------------------------------------------------------------

func _add_flock(spot: Vector2, count: int) -> void:
	var flock := {"spot": Npcs.free_spot(spot), "birds": [], "state": "feeding", "timer": 0.0}
	for i in count:
		var sprite := _sprite(_birds().ground[0], _birds().ground[1])
		var node := Node3D.new()
		node.name = "Bird"
		node.add_child(sprite)
		add_child(node)
		var at: Vector2 = flock.spot + Vector2(_rng.randf_range(-1.6, 1.6), _rng.randf_range(-1.0, 1.0))
		at = _clear_spot(flock.spot, at)
		var bird := {"node": node, "sprite": sprite, "at": at, "y": 0.0, "hop": 0.0, "from": at, "to": at,
			"timer": _rng.randf_range(0.2, 2.0), "peck": 0.0, "vel": Vector3.ZERO, "facing": 1.0}
		_place(node, at, 0.0)
		flock.birds.append(bird)
	flocks.append(flock)

func _update_flock(flock: Dictionary, delta: float, at: Vector2, running: bool, right: Vector2, seen := true) -> void:
	var day := hour >= 6.0 and hour < 18.0 and rain < 0.35
	match flock.state:
		"feeding":
			var scared := not day
			for bird in flock.birds:
				if (bird.at as Vector2).distance_to(at) < (SCARE_RUNNING if running else SCARE):
					scared = true
			if scared:
				_take_off(flock, at)
				return
			if not seen:
				return
			for bird in flock.birds:
				_feed(bird, delta, flock.spot, right)
		"flying":
			# up, across and towards the camera (the open side of every view), until each is
			# off the screen; only then gone
			flock.timer += delta
			var all_gone := true
			for bird in flock.birds:
				var node: Node3D = bird.node
				if not node.visible:
					continue
				bird.vel.y += delta * 0.8
				node.position += bird.vel * delta
				_show(bird.sprite, _birds().fly, int(flock.timer * 14.0 + bird.peck * 7.0))
				bird.sprite.flip_h = bird.facing < 0.0
				if flock.timer > 0.5 and not camera.is_position_in_frustum(node.position + Vector3(0, 0.3, 0)):
					node.visible = false
				else:
					all_gone = false
			if all_gone or flock.timer > 14.0:
				flock.state = "away"
				flock.timer = _rng.randf_range(10.0, 20.0)
				for bird in flock.birds:
					bird.node.visible = false
		"away":
			flock.timer -= delta
			if flock.timer <= 0.0 and day and (flock.spot as Vector2).distance_to(at) > 7.0:
				_land(flock, right)
		"landing":
			# gliding in from off the screen to their spots, then feeding
			flock.timer += delta
			var t := clampf(flock.timer / 2.4, 0.0, 1.0)
			var ease := 1.0 - (1.0 - t) * (1.0 - t)
			for bird in flock.birds:
				var ground := Vector3(bird.at.x, World.floor_height(bird.at.x, bird.at.y) + 0.015, bird.at.y)
				(bird.node as Node3D).position = (bird.from3 as Vector3).lerp(ground, ease)
				_show(bird.sprite, _birds().fly, int(flock.timer * 14.0 + bird.peck * 7.0))
				bird.sprite.flip_h = bird.facing < 0.0
			if t >= 1.0:
				flock.state = "feeding"
				for bird in flock.birds:
					bird.to = bird.at
					bird.hop = 1.0
					_place(bird.node, bird.at, 0.0)

## The camera's flat directions: across the screen, and from the view towards the camera.
func _screen() -> Array:
	var b := camera.global_transform.basis
	return [Vector2(b.x.x, b.x.z).normalized(), Vector2(b.z.x, b.z.z).normalized()]

func _take_off(flock: Dictionary, from: Vector2) -> void:
	flock.state = "flying"
	flock.timer = 0.0
	takeoffs += 1
	var near := false
	var dirs := _screen()
	var across: Vector2 = dirs[0]
	var toward: Vector2 = dirs[1]
	# the whole flock goes the same way across the screen, away from the student
	var side := signf((flock.spot - from).dot(across))
	if side == 0.0:
		side = 1.0
	for bird in flock.birds:
		var away: Vector2 = (across * side * _rng.randf_range(3.5, 5.0) + toward * _rng.randf_range(1.0, 2.5)).rotated(_rng.randf_range(-0.15, 0.15))
		bird.vel = Vector3(away.x, _rng.randf_range(2.6, 3.6), away.y)
		bird.facing = side
		bird.peck = _rng.randf()
		near = near or (bird.at as Vector2).distance_to(from) < 8.0
	if near and sound != null:
		sound.flutter()

## Back to the spot: each bird starts off the screen, up and to one side, and glides down.
func _land(flock: Dictionary, right: Vector2) -> void:
	flock.state = "landing"
	flock.timer = 0.0
	var dirs := _screen()
	var side := 1.0 if _rng.randf() < 0.5 else -1.0
	for bird in flock.birds:
		var node: Node3D = bird.node
		bird.at = _clear_spot(flock.spot, flock.spot + Vector2(_rng.randf_range(-1.6, 1.6), _rng.randf_range(-1.0, 1.0)))
		var ground := Vector3(bird.at.x, World.floor_height(bird.at.x, bird.at.y), bird.at.y)
		var out := Vector3((dirs[0] as Vector2).x * side, 0.45, (dirs[0] as Vector2).y * side).normalized()
		bird.from3 = _off_screen(ground + Vector3(0, 1.0, 0), out)
		bird.facing = -side
		node.position = bird.from3
		node.visible = true

## The first point along `dir` from `from` that the camera does not see (searching to 250 m).
func _off_screen(from: Vector3, dir: Vector3) -> Vector3:
	var d := 4.0
	while d < 250.0 and camera.is_position_in_frustum(from + dir * d):
		d += 4.0
	return from + dir * (d + 4.0)

## A feeding bird: pecks, now and then hops a little way (its own frames), a small arc off the ground.
func _feed(bird: Dictionary, delta: float, spot: Vector2, right: Vector2) -> void:
	bird.timer -= delta
	if bird.hop < 1.0:
		bird.hop = minf(1.0, bird.hop + delta * 5.0)
		bird.at = (bird.from as Vector2).lerp(bird.to, bird.hop)
		# crouch, legs tucked, landing (the frames lift the bird a little themselves)
		_place(bird.node, bird.at, sin(PI * bird.hop) * 0.06)
		_show(bird.sprite, _birds().hop, mini(int(bird.hop * FRAMES.hop), FRAMES.hop - 1))
	else:
		bird.peck -= delta
		_show(bird.sprite, _birds().ground, 1 if bird.peck > 0.0 else 0)
		if bird.timer <= 0.0 and _hops > 0:
			bird.timer = _rng.randf_range(0.4, 2.2)
			if _rng.randf() < 0.45:
				bird.peck = 0.25
			else:
				_hops -= 1
				var wish: Vector2 = bird.at + Vector2(_rng.randf_range(-0.5, 0.5), _rng.randf_range(-0.4, 0.4))
				if wish.distance_to(spot) > 2.5:
					wish = bird.at.lerp(spot, 0.3)
				bird.from = bird.at
				bird.to = _clear_spot(bird.at, wish)
				bird.hop = 0.0
				if absf((bird.to - bird.from).dot(right)) > 0.001:
					bird.facing = signf((bird.to - bird.from).dot(right))
	bird.sprite.flip_h = bird.facing < 0.0

# --- Birds flying over ---------------------------------------------------------------

## By day, now and then a little group of maya flies over: in from one side of the view,
## across above the student at 5-14 m, out the other side, wings beating, bobbing a little.
func _update_flyers(delta: float, at: Vector2, right: Vector2) -> void:
	var day := hour >= 6.0 and hour < 18.0 and rain < 0.35
	_next_flyers -= delta
	if day and _next_flyers <= 0.0 and flyers.size() < FLYERS:
		_next_flyers = _rng.randf_range(FLY_EVERY.x, FLY_EVERY.y)
		_launch(at, right)
	for group in flyers.duplicate():
		group.travelled += group.speed * delta
		group.phase += delta
		var centre: Vector2 = group.start + group.dir * group.travelled
		for bird in group.birds:
			var offset: Vector2 = bird.offset
			var p: Vector2 = centre + group.dir * offset.x + Vector2(-group.dir.y, group.dir.x) * offset.y
			var bob := sin(group.phase * 3.0 + offset.x) * 0.25
			(bird.node as Node3D).position = Vector3(p.x, group.height + bob + offset.y * 0.15, p.y)
			_show(bird.sprite, _birds().fly, int(group.phase * 14.0 + offset.x * 3.0))
			bird.sprite.flip_h = group.dir.dot(right) < 0.0
		if group.travelled > group.length:
			for bird in group.birds:
				(bird.node as Node3D).queue_free()
			flyers.erase(group)

func _launch(at: Vector2, right: Vector2) -> void:
	# straight across the view on its open side, between the camera and the student (the
	# views look across open ground at a building), from off the screen to off the screen
	var side := 1.0 if _rng.randf() < 0.5 else -1.0
	var dir := right * side
	var toward: Vector2 = _screen()[1]
	var line := at + toward * _rng.randf_range(2.5, 7.0)
	var height := _rng.randf_range(3.0, 8.0)
	var floor_y := World.floor_height(at.x, at.y)
	var half := (_off_screen(Vector3(line.x, floor_y + height, line.y), Vector3(-dir.x, 0, -dir.y)) - Vector3(line.x, floor_y + height, line.y)).length()
	var group := {"start": line - dir * half, "dir": dir, "length": half * 2.0 + 6.0, "travelled": 0.0, "phase": _rng.randf() * 4.0,
		"speed": _rng.randf_range(6.0, 9.0), "height": floor_y + height, "birds": []}
	for i in _rng.randi_range(2, 5):
		var node := Node3D.new()
		node.name = "Flying"
		var sprite := _sprite(_birds().fly[0], _birds().fly[1])
		node.add_child(sprite)
		add_child(node)
		# a loose V: each one a little behind and to the side of the one before
		var offset := Vector2(-1.1 * i + _rng.randf_range(-0.3, 0.3), (1.0 if i % 2 == 0 else -1.0) * 0.8 * ceilf(i / 2.0))
		group.birds.append({"node": node, "sprite": sprite, "offset": offset})
	flyers.append(group)

# --- Each frame -------------------------------------------------------------------

## On the screen (with a margin for a flock spread round its spot), or near the student.
func _awake(p: Vector3, at: Vector2) -> bool:
	return Vector2(p.x, p.z).distance_squared_to(at) < 144.0 or camera.is_position_in_frustum(p) \
		or camera.is_position_in_frustum(p + camera.global_basis.x * 3.0) or camera.is_position_in_frustum(p - camera.global_basis.x * 3.0)

static func _place(node: Node3D, at: Vector2, lift: float) -> void:
	node.position = Vector3(at.x, World.floor_height(at.x, at.y) + 0.015 + lift, at.y)

func update(delta: float, still: bool, running: bool, talking: bool, npc_near: bool) -> void:
	_time += delta
	_hops = HOPS_PER_FRAME
	var right := Vector2(camera.global_transform.basis.x.x, camera.global_transform.basis.x.z).normalized()
	var forward := -camera.global_transform.basis.z
	var at := Vector2(student.position.x, student.position.z)
	# Off the screen and away from the student, cats and feeding flocks wait where they are:
	# their walks and hops query the world's collision many times a frame, for ~120 animals.
	_quiet = talking
	for cat in cats:
		if not _awake((cat.node as Node3D).position, at):
			continue
		elif cat.has("nonox"):
			_update_nonox(cat, delta, at, right)
		elif cat.has("lounger"):
			_update_lounger(cat, delta, at, right)
		else:
			_update_cat(cat, delta, at, still, running, right)
		cat.sprite.flip_h = cat.facing < 0.0
		cat.sprite.rotation.y = atan2(-forward.x, -forward.z)
	for flock in flocks:
		var spot: Vector2 = flock.spot
		var seen: bool = flock.state != "feeding" or _awake(Vector3(spot.x, (flock.birds[0].node as Node3D).position.y, spot.y), at)
		_update_flock(flock, delta, at, running, right, seen)
		if not seen:
			continue
		for bird in flock.birds:
			bird.sprite.rotation.y = atan2(-forward.x, -forward.z)
	_update_flyers(delta, at, right)
	for group in flyers:
		for bird in group.birds:
			bird.sprite.rotation.y = atan2(-forward.x, -forward.z)
	# the pet prompt, when no one is there to talk to
	var cat := cat_in_reach()
	_hint.visible = not cat.is_empty() and not talking and not npc_near and to_screen.is_valid() and cat.state != "dash"
	if _hint.visible:
		_hint_label.text = "Hawakan si " + cat.name
		_hint.reset_size()
		var p: Vector2 = to_screen.call(cat.node.position + Vector3(0, 0.95, 0))
		_hint.position = p - Vector2(_hint.size.x * 0.5, _hint.size.y + 4.0 - sin(_time * 3.0) * 3.0)
	if _bubble.visible:
		_bubble_age += delta
		_bubble.modulate.a = clampf((2.0 - _bubble_age) / 0.5, 0.0, 1.0)
		_bubble.visible = _bubble_age < 2.0 and to_screen.is_valid()
		if _bubble.visible:
			_bubble.reset_size()
			var p: Vector2 = to_screen.call(_bubble_cat.node.position + Vector3(0, 0.95, 0))
			_bubble.position = p - Vector2(_bubble.size.x * 0.5, _bubble.size.y + (34.0 if _hint.visible else 4.0))

func _say(cat: Dictionary, words: String) -> void:
	if not to_screen.is_valid():
		return
	_bubble_cat = cat
	_bubble_label.text = words
	_bubble_age = 0.0
	_bubble.visible = true

## The pet prompt and the cat's little bubble, in the talk's style, on the UI layer.
func build_ui(parent: Node) -> void:
	var layer := CanvasLayer.new()
	layer.name = "Critters"
	parent.add_child(layer)
	var lettering := Theme.new()
	lettering.default_font = Opening.lettering()
	_hint.theme = lettering
	_hint.add_theme_stylebox_override("panel", Npcs._box(Color(22 / 255.0, 16 / 255.0, 34 / 255.0, 0.78), 16, 5))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_hint.add_child(row)
	var key := PanelContainer.new()
	var cap := Npcs._box(Npcs.PAPER, 5)
	cap.content_margin_left = 7
	cap.content_margin_right = 7
	key.add_theme_stylebox_override("panel", cap)
	var key_label := Label.new()
	key_label.text = "E"
	key_label.add_theme_font_size_override("font_size", 13)
	key_label.add_theme_color_override("font_color", Npcs.INK)
	key.add_child(key_label)
	row.add_child(key)
	_hint_label.add_theme_font_size_override("font_size", 15)
	_hint_label.add_theme_color_override("font_color", Npcs.PAPER)
	row.add_child(_hint_label)
	_hint.visible = false
	layer.add_child(_hint)
	_bubble.theme = lettering
	_bubble.add_theme_stylebox_override("panel", Npcs._box(Npcs.PAPER, 10, 6))
	_bubble_label.add_theme_font_size_override("font_size", 14)
	_bubble_label.add_theme_color_override("font_color", Npcs.INK)
	_bubble.add_child(_bubble_label)
	_bubble.visible = false
	layer.add_child(_bubble)
