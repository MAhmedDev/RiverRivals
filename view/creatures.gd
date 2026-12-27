class_name Creatures extends RefCounted
## Loads what tools/make_creatures.py sculpts: kitchen hands, street animals, bosses, oven towers, the Great Ovens, coffee bars, the scooter.
## People who look different in every city: name-iquitos is who does that in Iquitos.
const NATIVES := ["sweeper", "signora", "player", "musician", "supporter", "strillone", "kid_a", "kid_b", "taxi", "customer", "p_sheet"]
static var town := "naples"
static var _mesh: Dictionary = {}
static var _mat: Dictionary = {}

const LOOK := {
	"melee": {"bob": 0.055, "leg_swing": 0.85, "grain": 1.6}, "ranged": {"bob": 0.045, "leg_swing": 0.7, "grain": 1.6}, "siege": {"bob": 0.02, "grain": 1.4},
	"gatto": {"curl": 2.6, "chin": 0.62, "lids": Vector4(0.792, 1.115, 0.126, 0.082), "lid": Vector3(0.3, 0.07, 0.008), "beast": 1.0, "bob": 0.07, "leg_swing": 0.55}, "gabbiano": {"lids": Vector4(0.455, 1.342, 0.103, 0.050), "lid": Vector3(0.55, 0.55, 0.53), "beast": 1.0, "bob": 0.12, "leg_swing": 0.6}, "granchio": {"beast": 1.0, "bob": 0.03, "leg_swing": 0.35},
	"capitone": {"beast": 1.0, "bob": 0.06, "leg_swing": 0.0, "grain": 0.5},
	"siren": {"bob": 0.05, "leg_swing": 0.0, "grain": 0.6}, "mountain": {"painted": 1.0, "bob": 0.10, "leg_swing": 0.45, "grain": 0.55},
	"tigrillo": {"curl": 2.6, "chin": 0.26, "lids": Vector4(0.765, 1.07, 0.1, 0.072), "lid": Vector3(0.55, 0.22, 0.03), "beast": 1.0, "bob": 0.07, "leg_swing": 0.55}, "lobo": {"lids": Vector4(0.62, 0.925, 0.101, 0.056), "lid": Vector3(0.12, 0.038, 0.008), "beast": 1.0, "bob": 0.08, "leg_swing": 0.60}, "motelo": {"beast": 1.0, "bob": 0.02, "leg_swing": 0.30},
	"yacumama": {"beast": 1.0, "bob": 0.04, "leg_swing": 0.0, "grain": 0.6}, "isla": {"beast": 1.0, "bob": 0.04, "leg_swing": 0.32, "grain": 0.6}, "goat": {"lids": Vector4(0.6, 1.155, 0.116, 0.068), "lid": Vector3(0.23, 0.052, 0.006), "beast": 1.0, "bob": 0.08, "leg_swing": 0.60}, "shoebill": {"lids": Vector4(0.29, 1.465, 0.114, 0.062), "lid": Vector3(0.1, 0.15, 0.21), "beast": 1.0, "bob": 0.05, "leg_swing": 0.45}, "pangolin": {"beast": 1.0, "bob": 0.05, "leg_swing": 0.45},
	"mokele": {"beast": 1.0, "bob": 0.04, "leg_swing": 0.0, "grain": 0.6}, "engine": {"beast": 1.0, "bob": 0.05, "leg_swing": 0.30, "grain": 0.6}, "minibus": {}, "buspark": {"building": 1.0}, "busload": {"building": 1.0, "leg_swing": 0.0, "bob": 0.02},
	"mototaxi": {}, "motopark": {"building": 1.0}, "aboard": {"building": 1.0, "leg_swing": 0.0, "bob": 0.02},
	"tower": {"painted": 1.0, "building": 1.0, "moss": 0.12, "grain": 0.75}, "core": {"painted": 1.0, "building": 1.0, "moss": 0.08, "grain": 0.7}, "post": {"building": 1.0}, "lotto": {"building": 1.0},
	"baker": {"building": 1.0, "leg_swing": 0.7, "bob": 0.03}, "customer": {"building": 1.0}, "taxi": {"building": 1.0}, "p_box": {}, "p_whistle": {}, "p_wave": {}, "p_parcel": {}, "p_rose": {}, "p_heart": {}, "p_spout": {}, "p_lick": {}, "p_tongue": {}, "p_news": {}, "p_coat": {}, "p_word": {}, "p_word_y": {}, "p_word_r": {}, "p_front": {}, "p_wall": {}, "p_wall_w": {}, "p_anchor": {}, "p_rope": {}, "p_hammock": {}, "p_nightboat": {}, "p_paw": {}, "p_reach": {}, "lights": {}, "lamp_r": {}, "lamp_a": {}, "lamp_g": {}, "zebra": {}, "glove": {}, "sweeper": {"building": 1.0, "leg_swing": 0.1, "bob": 0.01}, "signora": {"building": 1.0, "leg_swing": 0.0, "bob": 0.0}, "panaro": {"building": 1.0}, "player": {"building": 1.0, "hip": 0.26}, "musician": {"building": 1.0, "leg_swing": 0.15, "bob": 0.03}, "zampognaro": {"building": 1.0, "leg_swing": 0.12, "bob": 0.03}, "supporter": {"building": 1.0, "leg_swing": 0.2}, "scooter": {}, "strillone": {"building": 1.0, "leg_swing": 0.0, "bob": 0.02}, "tourist": {"building": 1.0, "leg_swing": 0.0, "bob": 0.01}, "kid": {"building": 1.0, "leg_swing": 0.95, "bob": 0.10}, "parked": {"building": 1.0}, "riders": {"building": 1.0, "leg_swing": 0.0, "bob": 0.025}, "chandelier": {}, "drum": {}, "hoof": {},
	"p_cheese": {}, "p_sheet": {}, "p_ball": {}, "p_tomato": {}, "p_calzone": {}, "p_cutter": {}, "p_rocket": {}, "p_shard": {}, "p_writ": {}, "p_keys": {}, "p_card": {}, "p_thorns": {}, "p_drop": {}, "p_cloud": {}, "p_bolt": {}, "p_low": {}, "p_cap": {}, "p_cap_y": {}, "p_cap_b": {}, "p_cap_g": {}, "p_lid": {}, "p_tchalk": {}, "p_glove": {}, "p_carpet": {}, "p_note": {}, "p_lemon": {}, "coatman": {"building": 1.0}, "brick": {}, "p_mozzarella": {}, "p_anchovies": {}, "p_clams": {}, "piano": {}, "horn": {}, "haunt": {}, "pot": {}}

## How a beaten animal takes its leave, see UnitView._flee.
const GOES := {"gatto": "leaps", "tigrillo": "leaps", "lobo": "leaps", "goat": "leaps", "gabbiano": "flies", "shoebill": "flies", "granchio": "digs", "motelo": "digs", "pangolin": "digs",
	"siren": "dives", "yacumama": "dives", "isla": "sleeps", "mokele": "dives", "mountain": "sleeps", "engine": "rolls"}

## Which way an animal stands while nobody bothers it: towards whoever is watching, but the long ones a good way round, or a body hides
## behind its own head and a tail behind the body. East and west turn opposite ways, like everything on the map.
const TURNED := {"gatto": 0.85, "tigrillo": 0.85, "goat": 0.70, "lobo": 0.85, "pangolin": 0.90, "motelo": 0.45, "gabbiano": 0.95, "shoebill": 0.35, "granchio": 0.30}
static func rests(key: String, at: Vector2, nap := 0.0) -> float:
	var side := 1.0 if (at.x < 80.0) == (at.y < 50.0) else -1.0
	if float(LOOK[key].get("curl", 0.0)) > 0.0:      # rolled up, its face has gone round with the rest of it
		return -PI * 0.5 + lerpf(TURNED[key] * side, 1.15 + 0.2 * side, nap)
	return -PI * 0.5 + float(TURNED.get(key, 0.0)) * side

## Kitchen hands come in three faces each, so that a wave looks like a crew.
static func hand(kind: String, team: int, n: int) -> String:
	return "%s%d%s" % [kind, team, ["", "b", "c"][n % 3] if kind != "siege" else ""]

static func exists(key: String) -> bool:
	return FileAccess.file_exists("res://art/creatures/%s.bin" % key)

## Reads every model once (a tenth of a second), so that no first wave or boss makes a match stutter.
static func warm() -> void:
	var foreign := TownWords.models_elsewhere(town)
	for f: String in DirAccess.get_files_at("res://art/creatures"):
		if f.ends_with(".bin") and (not f.contains("-") or f.ends_with("-%s.bin" % town)) and not foreign.has(f.trim_suffix(".bin")):
			_load(f.trim_suffix(".bin"))

## Every model that warm() has read.
static func keys() -> Array:
	return _mesh.keys()

static func _load(key: String) -> Dictionary:
	if _mesh.has(key):
		return _mesh[key]
	var f := FileAccess.open("res://art/creatures/%s.bin" % key, FileAccess.READ)
	var head: Dictionary = JSON.parse_string(f.get_buffer(f.get_32()).get_string_from_utf8())
	var n := int(head.verts)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = Sculpts.floats(f, head, n, 3).to_vector3_array()
	arr[Mesh.ARRAY_NORMAL] = Sculpts.floats(f, head, n, 3).to_vector3_array()
	arr[Mesh.ARRAY_COLOR] = Sculpts.floats(f, head, n, 4).to_color_array()
	arr[Mesh.ARRAY_TEX_UV] = Sculpts.floats(f, head, n, 2).to_vector2_array()
	arr[Mesh.ARRAY_TEX_UV2] = Sculpts.floats(f, head, n, 2).to_vector2_array()
	arr[Mesh.ARRAY_CUSTOM1] = Sculpts.floats(f, head, n, 4).to_float32_array()
	arr[Mesh.ARRAY_INDEX] = f.get_buffer(int(head.tris) * 12).to_int32_array()
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
	m.custom_aabb = m.get_aabb().grow(0.6)   # limbs reach past the resting shape
	_mesh[key] = {"mesh": m, "hip": head.hip, "top": head.top, "fires": head.get("fires", [])}
	if LOOK.get(key.rstrip("01"), {}).get("painted", 0.0) > 0.0:        # where the foot of each fire is
		var feet := []
		var pin: PackedFloat32Array = arr[Mesh.ARRAY_CUSTOM1]
		for fire: Array in head.fires:
			for i in n:
				if floori(pin[i * 4 + 3] + 0.005) == 7 and absf(pin[i * 4] - fire[0]) + absf(pin[i * 4 + 2] - fire[1]) < 0.01:
					feet.append(Vector3(pin[i * 4], pin[i * 4 + 1], pin[i * 4 + 2]))
					break
		_mesh[key].feet = feet
	return _mesh[key]

static var _still: Dictionary = {}        # the same materials without settings for each single object
static var _plain: Shader

## For what never strikes, walks or gets hurt. A browser has room for only 256 objects with settings of their own, so those are for the others.
static func still(key: String) -> ShaderMaterial:
	var own := material(key)
	if not _still.has(own):
		if _plain == null:
			_plain = Shader.new()
			_plain.code = own.shader.code.replace("instance uniform", "uniform")
		var sm: ShaderMaterial = own.duplicate()
		sm.shader = _plain
		_still[own] = sm
	return _still[own]

static func material(key: String) -> ShaderMaterial:
	key = key.get_slice("-", 0)
	var base := key.get_slice("_", 0) if key.begins_with("riders_") or key.begins_with("scooter_") or key.begins_with("kid_") or key.begins_with("parked") or key.begins_with("mototaxi") or key.begins_with("motopark") or key.begins_with("aboard_") or key.begins_with("minibus") or key.begins_with("buspark") or key.begins_with("busload_") else key.rstrip("bc").rstrip("01") if key.begins_with("melee") or key.begins_with("ranged") else key.trim_suffix("0").trim_suffix("1")
	if not _mat.has(base):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://view/creature.gdshader")
		for t: Array in [["cloth_n", "cloth_normal"], ["metal_n", "metal_normal"], ["metal_o", "metal_orm"], ["rock_a", "rock_albedo"], ["rock_n", "rock_normal"], ["noise_tex", "noise"]]:
			sm.set_shader_parameter(t[0], Scenery.tex(t[1]))
		sm.set_shader_parameter("hip", _load(key).hip)
		var fires := PackedVector3Array()          # where each fire stands and how high it burns, for the shader to colour it from foot to tip
		for fire: Array in _load(key).fires:
			fires.append(Vector3(fire[0], fire[1], fire[2]))
		fires.resize(6)
		sm.set_shader_parameter("fires", fires)
		var look: Dictionary = LOOK[base]
		for k: String in look:
			sm.set_shader_parameter(k, look[k])
		_mat[base] = sm
	return _mat[base]

static func spawn(key: String, never_moves := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _load(key + "-" + town if town != "naples" and key in NATIVES else key).mesh
	mi.material_override = still(key) if never_moves else material(key)
	if _load(key).has("feet"):
		mi.add_child(_painted(key))
	return mi

static var _flame: ShaderMaterial
## One for all painted fires; the scenery tells it where heroes stand.
static func flame_mat() -> ShaderMaterial:
	if _flame == null:
		_flame = Fx.shader_mat("flame")
	return _flame

static func _painted(key: String) -> MultiMeshInstance3D:
	var feet: Array = _load(key).feet
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	var q := QuadMesh.new()
	q.size = Vector2(2.0, 1.16)
	q.center_offset = Vector3(0.0, 0.42, 0.0)
	mm.mesh = q
	mm.instance_count = feet.size()
	for i in feet.size():
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, feet[i]))
	var out := MultiMeshInstance3D.new()
	out.name = "Fires"
	out.multimesh = mm
	out.material_override = flame_mat()
	out.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	out.set_meta("key", key)
	burn(out, 1.0)
	return out

## Painted fires on a body that walks and strikes go along with it, as creature.gdshader moves the body.
static func lean(fires_: MultiMeshInstance3D, pose: Vector4, stun: bool) -> void:
	var key: String = fires_.get_meta("key")
	var sm := material(key)
	var hip: float = sm.get_shader_parameter("hip")
	var bob: float = sm.get_shader_parameter("bob")
	var raise := smoothstep(0.0, 0.32, pose.z) * (1.0 - smoothstep(0.34, 0.46, pose.z))
	var hit := smoothstep(0.34, 0.46, pose.z) * (1.0 - smoothstep(0.55, 1.0, pose.z))
	var a := -0.10 * pose.y + raise * 0.10 - hit * 0.22 - (0.12 * sin(Time.get_ticks_msec() * 0.003) if stun else 0.0)
	var foot: Vector3 = _load(key).feet[0]
	var to := Vector3(0, hip, 0) + (foot - Vector3(0, hip, 0)).rotated(Vector3.BACK, a)
	fires_.position = to - foot + Vector3(hit * bob * 1.2, absf(sin(pose.x)) * bob * pose.y, sin(pose.x) * bob * 0.5 * pose.y * (to.y - hip))

## How strongly painted fires burn, 0 to 1.
static func burn(fires_: MultiMeshInstance3D, power: float) -> void:
	var key: String = fires_.get_meta("key")
	for i in fires_.multimesh.instance_count:
		fires_.multimesh.set_instance_custom_data(i, Color(_load(key).fires[i][2], fposmod(i * 0.618 + fires_.get_instance_id() % 97 * 0.31, 1.0), power, 0.0))

## How high its tallest fire burns.
static func flame(key: String) -> float:
	var most := 0.0
	for f: Array in _load(key).fires:
		most = maxf(most, f[2])
	return most

static func top(key: String) -> float:
	return _load(key).top
