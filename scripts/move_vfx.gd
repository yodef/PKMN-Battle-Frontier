class_name MoveVFXOverlay
extends Control

## Modular GBA-style Pokémon Move VFX engine.
## Uses crisp nearest-neighbor sprites sliced from the Gen 3 animation sheets
## in res://assets/fx/moves/ to choreograph distinct visual effects for all 313 moves.

const VFX_DIR := "res://assets/fx/moves/"

const ALL_SPRITE_KEYS: Array[String] = [
	"aura_burst", "beam_orb", "beam_ray", "bone", "boom_0", "boom_1", "boom_2",
	"boom_cloud", "bubble", "claw_slash", "cloud", "dark_flame", "fire_0",
	"fire_1", "fire_2", "fire_burst", "fire_comet", "fist", "foot", "ghost",
	"heart", "hypno_eye", "ice_crystal", "ice_cube", "ice_shard", "impact_star",
	"jaw_bot", "jaw_top", "lava_rock", "leaf", "lightning", "moon", "note",
	"palm", "poison_drop", "poison_splat", "pulse_ring", "ring_gold",
	"rock_big", "rock_med", "shadow_orb", "shield", "slash_arc", "slash_burst",
	"spark_0", "spark_star", "sparkle_0", "sparkle_1", "star_gold", "surf_wave",
	"sword", "tornado", "vine", "water_drop", "water_jet", "water_orb",
	"water_splash", "web", "wisp_0", "wisp_1"
]

var _tex_cache: Dictionary = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_rng.randomize()

func _get_tex(key: String) -> Texture2D:
	if _tex_cache.has(key):
		return _tex_cache[key]
	var path := VFX_DIR + key + ".png"
	if ResourceLoader.exists(path):
		var tex = load(path) as Texture2D
		if tex:
			_tex_cache[key] = tex
			return tex
	return null

func _get_type_tint(move_type: String) -> Color:
	match move_type.to_upper():
		"FIRE": return Color(1.0, 0.55, 0.22, 1.0)
		"WATER": return Color(0.32, 0.76, 1.0, 1.0)
		"GRASS": return Color(0.38, 0.95, 0.45, 1.0)
		"ELECTRIC": return Color(1.0, 0.92, 0.25, 1.0)
		"ICE": return Color(0.55, 0.92, 1.0, 1.0)
		"PSYCHIC": return Color(0.95, 0.45, 1.0, 1.0)
		"FIGHTING": return Color(1.0, 0.48, 0.28, 1.0)
		"POISON": return Color(0.75, 0.35, 0.95, 1.0)
		"GROUND": return Color(0.92, 0.72, 0.36, 1.0)
		"FLYING": return Color(0.65, 0.85, 1.0, 1.0)
		"BUG": return Color(0.72, 0.92, 0.28, 1.0)
		"ROCK": return Color(0.84, 0.72, 0.46, 1.0)
		"GHOST": return Color(0.58, 0.42, 0.92, 1.0)
		"DRAGON": return Color(0.48, 0.45, 1.0, 1.0)
		"DARK": return Color(0.55, 0.42, 0.72, 1.0)
		"STEEL": return Color(0.76, 0.82, 0.90, 1.0)
		"FAIRY": return Color(1.0, 0.62, 0.86, 1.0)
		"NORMAL": return Color(1.0, 0.98, 0.92, 1.0)
		_: return Color.WHITE

func _make_sprite(key: String, center_pos: Vector2, pixel_scale: float = 2.0, tint: Color = Color.WHITE) -> TextureRect:
	var tex := _get_tex(key)
	var sp := TextureRect.new()
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	if tex:
		sp.texture = tex
		var sz := tex.get_size() * pixel_scale
		sp.size = sz
		sp.pivot_offset = sz * 0.5
		sp.global_position = center_pos - sz * 0.5
	else:
		sp.size = Vector2(32, 32)
		sp.pivot_offset = Vector2(16, 16)
		sp.global_position = center_pos - Vector2(16, 16)
	sp.modulate = tint
	add_child(sp)
	return sp

func _center_of(node: Control) -> Vector2:
	if node and is_instance_valid(node):
		return node.get_global_rect().get_center()
	return get_viewport_rect().size * 0.5

## Maps any of the 313 moves to one of 25 distinct choreographed GBA archetypes.
static func resolve_archetype(move_name: String, move_type: String, effect_type: String = "", base_dmg: int = 0) -> String:
	var n := move_name.strip_edges().to_lower()
	var t := move_type.strip_edges().to_upper()
	var ef := effect_type.strip_edges().to_upper()

	# 1. Explicit signature & keyword matches
	if n in ["swords dance", "dragon dance"]:
		return "SWORD"
	if n in ["explosion", "self-destruct", "blast burn", "giga impact"]:
		return "EXPLOSION"
	if n in ["surf", "hydro pump", "water spout", "muddy water", "waterfall", "liquidation", "aqua tail", "brine", "crabhammer"]:
		return "SURF"
	if n in ["will-o-wisp", "shadow sneak", "nightmare", "astonish", "hex", "ominous wind", "curse"]:
		return "WISP"
	if n in ["bonemerang", "bone rush", "bone club"]:
		return "BONE"
	if n in ["string shot", "spider web", "mean look", "block"]:
		return "WEB"
	if n in ["vine whip", "power whip", "bind", "wrap", "constrict"]:
		return "VINE"
	if n in ["moonblast", "moonlight", "dazzling gleam"]:
		return "MOON"
	if n in ["absorb", "mega drain", "giga drain", "leech life", "dream eater", "draining kiss"] or ef == "LIFE_DRAIN":
		return "DRAIN"
	if n in ["fire blast", "flare blitz", "overheat", "inferno", "sacred fire", "eruption", "v-create", "lava plume"]:
		return "FIRE_COMET"

	# Keyword matching
	if "beam" in n or "cannon" in n or n in ["dragon pulse", "roar of time"]:
		return "BEAM"
	if "bite" in n or "crunch" in n or "fang" in n:
		return "BITE"
	if "slash" in n or "claw" in n or "cut" in n or "scratch" in n or "scissor" in n or "fury swipes" in n or "razor shell" in n or "aerial ace" in n or "leaf blade" in n or "spacial rend" in n:
		return "SLASH"
	if "punch" in n or "chop" in n or "slap" in n or "palm" in n or "hammer" in n or "brick" in n or "arm thrust" in n or "close combat" in n or "sky uppercut" in n or "pound" in n or "karate" in n:
		return "PUNCH"
	if "kick" in n or "stomp" in n or "low sweep" in n or "stomping" in n:
		return "KICK"
	if "thunder" in n or "volt" in n or "spark" in n or "discharge" in n or "shock" in n or "electro" in n or "zap" in n:
		if t == "ELECTRIC" or "thunder" in n or "volt" in n or "electro" in n:
			return "ELECTRIC"
	if "ice" in n or "blizzard" in n or "icy" in n or "frost" in n or "snow" in n or "icicle" in n or "freeze" in n or "avalanche" in n or "sheer cold" in n or "hail" in n:
		return "ICE"
	if "fire" in n or "flame" in n or "ember" in n or "burn" in n or "heat" in n or "incinerate" in n or "blaze" in n or "sunny" in n:
		return "FIRE"
	if "water" in n or "aqua" in n or "bubble" in n or "rain" in n or "octazooka" in n or "whirlpool" in n or "dive" in n or "clamp" in n:
		return "WATER"
	if "leaf" in n or "petal" in n or "seed" in n or "grass" in n or "wood" in n or "spore" in n or "needle" in n or "solar" in n or "razor" in n or "ingrain" in n or "synthesis" in n:
		if n in ["synthesis", "ingrain", "grassy terrain"]:
			return "HEAL"
		return "GRASS"
	if "poison" in n or "sludge" in n or "acid" in n or "toxic" in n or "venom" in n or "venoshock" in n or "smog" in n or "belch" in n or "gunk" in n:
		return "POISON"
	if "rock" in n or "stone" in n or "ancient" in n or "meteor" in n or "rollout" in n or "smack down" in n or "head smash" in n or "power gem" in n:
		if n == "rock polish":
			return "BUFF"
		return "ROCK"
	if "quake" in n or "earth" in n or "dig" in n or "mud" in n or "sand" in n or "bulldoze" in n or "magnitude" in n or "fissure" in n or "drill run" in n:
		return "GROUND"
	if "gust" in n or "twister" in n or "hurricane" in n or "whirlwind" in n or "wind" in n or "wing" in n or "peck" in n or "pluck" in n or "fly" in n or "bounce" in n or "sky" in n or "aero" in n or "tailwind" in n or "dragon breath" in n:
		return "WIND"
	if "voice" in n or "sing" in n or "screech" in n or "growl" in n or "roar" in n or "sonic" in n or "uproar" in n or "heal bell" in n or "song" in n or "buzz" in n or "chatter" in n or "metal sound" in n or "whistle" in n:
		return "SOUND"
	if "sphere" in n or "ball" in n or "pulse" in n or "blast" in n or "shadow" in n or "night shade" in n or "doom desire" in n or "dragon rush" in n or "focus" in n:
		return "ORB"
	if "psy" in n or "confus" in n or "hypno" in n or "mind" in n or "future sight" in n or "mirror" in n or "trick room" in n or "extrasensory" in n or "zen" in n or "luster" in n or "mist ball" in n or "gravity" in n or "amnesia" in n:
		if n in ["calm mind", "amnesia"]:
			return "BUFF"
		return "PSYCHIC"
	if "protect" in n or "detect" in n or "reflect" in n or "screen" in n or "barrier" in n or "defense" in n or "harden" in n or "withdraw" in n or "armor" in n or "shell smash" in n or "primal coat" in n or "safeguard" in n or "mist" in n:
		return "SHIELD"
	if "recover" in n or "heal" in n or "rest" in n or "milk" in n or "soft" in n or "roost" in n or "wish" in n or "morning" in n or "refresh" in n or ef in ["HEAL", "HEAL_SELF", "REST"]:
		return "HEAL"
	if "charm" in n or "attract" in n or "kiss" in n or "play rough" in n or "sweet" in n or "captivate" in n:
		return "HEART"

	# 2. Support / 0-DMG status moves
	if base_dmg <= 0:
		if ef in ["BUFF_ATK", "BUFF_DEF", "BUFF_SPD", "RUSH", "FOCUS", "CHARGE", "BELLY_DRUM", "SHELL_SMASH", "CALM_MIND", "BULK_UP", "GROWTH", "TAIL_GLOW", "MEDITATE", "SWORDS_DANCE"]:
			return "BUFF"
		if ef in ["SHIELD", "PROTECT", "REFLECT", "LIGHT_SCREEN", "COUNTER"]:
			return "SHIELD"
		if t == "PSYCHIC":
			return "PSYCHIC"
		if t == "DARK":
			return "WISP"
		if t == "GRASS":
			return "GRASS"
		if t == "ELECTRIC":
			return "ELECTRIC"
		if t == "WATER":
			return "WATER"
		if t == "FIRE":
			return "FIRE"
		return "BUFF"

	# 3. Elemental fallback for any remaining damaging move
	match t:
		"FIRE": return "FIRE"
		"WATER": return "WATER"
		"GRASS": return "GRASS"
		"ELECTRIC": return "ELECTRIC"
		"PSYCHIC": return "PSYCHIC"
		"GROUND": return "ROCK"
		"DARK": return "ORB"
		"FIGHTING": return "PUNCH"
		_: return "IMPACT"

## Plays the choreographed GBA animation from attacker_node -> target_node.
func play_move_vfx(move_name: String, move_type: String, effect_type: String, base_dmg: int, attacker_node: Control, target_node: Control) -> void:
	if not is_inside_tree():
		return
	var arch := resolve_archetype(move_name, move_type, effect_type, base_dmg)
	var src := _center_of(attacker_node)
	var dst := _center_of(target_node)
	var tint := _get_type_tint(move_type)

	match arch:
		"BEAM": _fx_beam(src, dst, tint)
		"SLASH": _fx_slash(dst, tint, move_name.to_lower())
		"BITE": _fx_bite(dst, tint, move_type)
		"PUNCH": _fx_punch(src, dst, tint, move_name.to_lower())
		"KICK": _fx_kick(src, dst, tint)
		"FIRE": _fx_fire(src, dst)
		"FIRE_COMET": _fx_fire_comet(src, dst)
		"WISP": _fx_wisp(src, dst)
		"EXPLOSION": _fx_explosion(dst)
		"SURF": _fx_surf(dst)
		"WATER": _fx_water(src, dst)
		"ICE": _fx_ice(src, dst)
		"ELECTRIC": _fx_electric(dst)
		"ROCK": _fx_rock(dst, move_name.to_lower())
		"GROUND": _fx_ground(dst)
		"BONE": _fx_bone(src, dst)
		"GRASS": _fx_grass(src, dst)
		"VINE": _fx_vine(src, dst)
		"DRAIN": _fx_drain(src, dst, tint)
		"POISON": _fx_poison(src, dst)
		"PSYCHIC": _fx_psychic(src, dst, tint)
		"ORB": _fx_orb(src, dst, move_type, move_name.to_lower())
		"MOON": _fx_moon(dst)
		"WIND": _fx_wind(src, dst, tint)
		"SOUND": _fx_sound(src, dst, tint)
		"WEB": _fx_web(src, dst)
		"SWORD": _fx_sword(src)
		"SHIELD": _fx_shield(src, tint)
		"HEAL": _fx_heal(src)
		"BUFF": _fx_buff(src, tint)
		"HEART": _fx_heart(src, dst)
		_: _fx_impact(src, dst, tint)

# ==============================================================================
# CHOREOGRAPHED GBA VFX ARCHETYPES
# ==============================================================================

func _fx_beam(src: Vector2, dst: Vector2, tint: Color) -> void:
	var orb := _make_sprite("beam_orb", src, 1.5, tint.lerp(Color.WHITE, 0.35))
	orb.scale = Vector2(0.3, 0.3)
	var tw_o := create_tween()
	tw_o.tween_property(orb, "scale", Vector2(1.4, 1.4), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw_o.tween_property(orb, "modulate:a", 0.0, 0.25).set_delay(0.16)
	tw_o.finished.connect(orb.queue_free)

	var dir := dst - src
	var dist := maxf(40.0, dir.length())
	var angle := dir.angle() - PI * 0.5 # beam_ray sprite is vertical
	var mid := src.lerp(dst, 0.5)
	var ray := _make_sprite("beam_ray", mid, 1.8, tint.lerp(Color.WHITE, 0.25))
	var ray_h := maxf(24.0, ray.size.y)
	ray.rotation = angle
	ray.scale = Vector2(0.4, 0.1)
	var stretch_y := clampf(dist / ray_h, 1.0, 4.0)
	var tw_r := create_tween()
	tw_r.set_parallel(true)
	tw_r.tween_property(ray, "scale", Vector2(1.6, stretch_y), 0.12).set_delay(0.08).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw_r.tween_property(ray, "modulate:a", 0.0, 0.22).set_delay(0.24)
	tw_r.chain().tween_callback(ray.queue_free)

	# Expanding pulse rings along the beam
	for i in range(3):
		var frac := 0.28 + float(i) * 0.28
		var ring := _make_sprite("pulse_ring", src.lerp(dst, frac), 1.4, tint)
		ring.modulate.a = 0.0
		ring.scale = Vector2(0.4, 0.4)
		var tw_p := create_tween()
		tw_p.tween_property(ring, "modulate:a", 0.95, 0.05).set_delay(0.08 + float(i) * 0.05)
		tw_p.parallel().tween_property(ring, "scale", Vector2(1.45, 1.45), 0.18).set_delay(0.08 + float(i) * 0.05)
		tw_p.tween_property(ring, "modulate:a", 0.0, 0.14)
		tw_p.finished.connect(ring.queue_free)

	_spawn_hit_star(dst, tint, 0.18, 2.2)

func _fx_slash(dst: Vector2, tint: Color, name_l: String) -> void:
	var use_arc := ("air" in name_l or "psycho" in name_l or "cut" in name_l or "scissor" in name_l or "blade" in name_l)
	var key := "slash_arc" if use_arc else "claw_slash"
	var cuts := 2 if ("scissor" in name_l or "cross" in name_l or "fury" in name_l) else 1
	for i in range(cuts):
		var offset := Vector2(-14 if i == 0 else 14, -10 if i == 0 else 10)
		var sp := _make_sprite(key, dst + offset, 2.2, tint.lerp(Color.WHITE, 0.3))
		sp.rotation_degrees = -25.0 if i == 0 else 65.0
		sp.scale = Vector2(0.2, 1.4)
		var tw := create_tween()
		var d := float(i) * 0.10
		tw.tween_property(sp, "scale", Vector2(1.35, 1.25), 0.11).set_delay(d).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(sp, "global_position", sp.global_position + Vector2(22 if i == 0 else -22, 18), 0.14).set_delay(d)
		tw.tween_property(sp, "modulate:a", 0.0, 0.18)
		tw.finished.connect(sp.queue_free)
	_spawn_hit_star(dst, tint, 0.10, 1.9, "slash_burst")

func _fx_bite(dst: Vector2, tint: Color, move_type: String) -> void:
	var col := Color.WHITE if move_type.to_upper() in ["NORMAL", "DARK"] else tint.lerp(Color.WHITE, 0.35)
	var top := _make_sprite("jaw_top", dst + Vector2(0, -44), 2.1, col)
	var bot := _make_sprite("jaw_bot", dst + Vector2(0, 44), 2.1, col)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(top, "global_position:y", top.global_position.y + 34.0, 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(bot, "global_position:y", bot.global_position.y - 34.0, 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(top, "modulate:a", 0.0, 0.22).set_delay(0.24)
	tw.tween_property(bot, "modulate:a", 0.0, 0.22).set_delay(0.24)
	tw.chain().tween_callback(func():
		if is_instance_valid(top): top.queue_free()
		if is_instance_valid(bot): bot.queue_free()
	)
	_spawn_hit_star(dst, col, 0.13, 2.0)

func _fx_punch(src: Vector2, dst: Vector2, tint: Color, name_l: String) -> void:
	var key := "palm" if ("palm" in name_l or "slap" in name_l or "brick" in name_l or "chop" in name_l) else "fist"
	var hits := 3 if ("close combat" in name_l or "comet" in name_l or "arm thrust" in name_l or "double slap" in name_l) else 1
	for i in range(hits):
		var jitter := Vector2(_rng.randf_range(-24, 24), _rng.randf_range(-20, 20)) if hits > 1 else Vector2.ZERO
		var start_p := src.lerp(dst, 0.55) + jitter
		var sp := _make_sprite(key, start_p, 2.0, tint.lerp(Color.WHITE, 0.45))
		sp.scale = Vector2(0.5, 0.5)
		var d := float(i) * 0.09
		var tw := create_tween()
		tw.tween_property(sp, "global_position", (dst + jitter) - sp.size * 0.5, 0.11).set_delay(d).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(sp, "scale", Vector2(1.45, 1.45), 0.11).set_delay(d)
		tw.tween_property(sp, "modulate:a", 0.0, 0.18).set_delay(0.05)
		tw.finished.connect(sp.queue_free)
		_spawn_hit_star(dst + jitter, tint, d + 0.10, 1.8)

func _fx_kick(src: Vector2, dst: Vector2, tint: Color) -> void:
	var sp := _make_sprite("foot", src.lerp(dst, 0.5) + Vector2(-28, -28), 2.1, tint.lerp(Color.WHITE, 0.4))
	sp.rotation_degrees = -30.0
	var tw := create_tween()
	tw.tween_property(sp, "global_position", dst - sp.size * 0.5, 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(sp, "rotation_degrees", 12.0, 0.13)
	tw.parallel().tween_property(sp, "scale", Vector2(1.4, 1.4), 0.13)
	tw.tween_property(sp, "modulate:a", 0.0, 0.20).set_delay(0.06)
	tw.finished.connect(sp.queue_free)
	_spawn_hit_star(dst, tint, 0.12, 2.1)

func _fx_fire(src: Vector2, dst: Vector2) -> void:
	var frames := ["fire_0", "fire_1", "fire_2"]
	for i in range(6):
		var key: String = frames[i % frames.size()]
		var sp := _make_sprite(key, src, 1.8)
		sp.scale = Vector2(0.5, 0.5)
		var jitter := Vector2(_rng.randf_range(-28, 28), _rng.randf_range(-24, 24))
		var d := float(i) * 0.045
		var tw := create_tween()
		tw.tween_property(sp, "global_position", (dst + jitter) - sp.size * 0.5, 0.24).set_delay(d).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(sp, "scale", Vector2(1.35, 1.35), 0.24).set_delay(d)
		tw.tween_property(sp, "modulate:a", 0.0, 0.18)
		tw.finished.connect(sp.queue_free)
	_spawn_hit_star(dst, Color(1.0, 0.72, 0.25), 0.22, 2.1, "fire_burst")

func _fx_fire_comet(src: Vector2, dst: Vector2) -> void:
	var comet := _make_sprite("fire_comet", src, 2.0)
	var dir := dst - src
	comet.rotation = dir.angle() - PI * 0.75
	comet.scale = Vector2(0.6, 0.6)
	var tw := create_tween()
	tw.tween_property(comet, "global_position", dst - comet.size * 0.5, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(comet, "scale", Vector2(1.5, 1.5), 0.22)
	tw.tween_property(comet, "modulate:a", 0.0, 0.15)
	tw.finished.connect(comet.queue_free)
	_spawn_hit_star(dst, Color(1.0, 0.65, 0.2), 0.20, 2.5, "boom_1")
	_spawn_hit_star(dst + Vector2(14, -12), Color(1.0, 0.85, 0.3), 0.25, 2.0, "fire_burst")

func _fx_wisp(src: Vector2, dst: Vector2) -> void:
	for i in range(4):
		var key := "wisp_0" if (i % 2 == 0) else "wisp_1"
		var angle := float(i) * PI * 0.5
		var start_p := dst + Vector2(cos(angle), sin(angle)) * 64.0
		var sp := _make_sprite(key, start_p, 2.1)
		sp.modulate.a = 0.0
		var d := float(i) * 0.05
		var tw := create_tween()
		tw.tween_property(sp, "modulate:a", 1.0, 0.08).set_delay(d)
		tw.parallel().tween_property(sp, "global_position", dst - sp.size * 0.5, 0.28).set_delay(d).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(sp, "scale", Vector2(1.5, 1.5), 0.12)
		tw.parallel().tween_property(sp, "modulate:a", 0.0, 0.16)
		tw.finished.connect(sp.queue_free)

func _fx_explosion(dst: Vector2) -> void:
	var seq := ["boom_0", "boom_1", "boom_2"]
	for i in range(seq.size()):
		var sp := _make_sprite(seq[i], dst, 2.4 + float(i) * 0.4)
		sp.modulate.a = 0.0
		var d := float(i) * 0.09
		var tw := create_tween()
		tw.tween_property(sp, "modulate:a", 1.0, 0.03).set_delay(d)
		tw.parallel().tween_property(sp, "scale", Vector2(1.35, 1.35), 0.14).set_delay(d)
		tw.tween_property(sp, "modulate:a", 0.0, 0.12)
		tw.finished.connect(sp.queue_free)
	for c in range(4):
		var ang := float(c) * PI * 0.5 + 0.4
		var cl := _make_sprite("boom_cloud", dst, 1.9)
		var tw_c := create_tween()
		tw_c.set_parallel(true)
		tw_c.tween_property(cl, "global_position", (dst + Vector2(cos(ang), sin(ang)) * 52.0) - cl.size * 0.5, 0.34).set_delay(0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw_c.tween_property(cl, "modulate:a", 0.0, 0.24).set_delay(0.22)
		tw_c.chain().tween_callback(cl.queue_free)

func _fx_surf(dst: Vector2) -> void:
	var wave := _make_sprite("surf_wave", dst + Vector2(-95, 18), 1.65)
	wave.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(wave, "modulate:a", 0.95, 0.08)
	tw.parallel().tween_property(wave, "global_position", (dst + Vector2(55, -6)) - wave.size * 0.5, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(wave, "modulate:a", 0.0, 0.16)
	tw.finished.connect(wave.queue_free)

	var splash := _make_sprite("water_splash", dst + Vector2(0, 12), 2.3)
	splash.scale = Vector2(0.3, 0.3)
	var tw_s := create_tween()
	tw_s.tween_property(splash, "scale", Vector2(1.45, 1.45), 0.18).set_delay(0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw_s.tween_property(splash, "modulate:a", 0.0, 0.20)
	tw_s.finished.connect(splash.queue_free)

func _fx_water(src: Vector2, dst: Vector2) -> void:
	for i in range(5):
		var key := "bubble" if (i % 2 == 0) else "water_drop"
		var sp := _make_sprite(key, src, 1.8)
		var jitter := Vector2(_rng.randf_range(-24, 24), _rng.randf_range(-20, 20))
		var d := float(i) * 0.045
		var tw := create_tween()
		tw.tween_property(sp, "global_position", (dst + jitter) - sp.size * 0.5, 0.22).set_delay(d).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(sp, "modulate:a", 0.0, 0.16)
		tw.finished.connect(sp.queue_free)
	var splash := _make_sprite("water_splash", dst, 2.0)
	splash.scale = Vector2(0.4, 0.4)
	var tw_s := create_tween()
	tw_s.tween_property(splash, "scale", Vector2(1.3, 1.3), 0.16).set_delay(0.18)
	tw_s.tween_property(splash, "modulate:a", 0.0, 0.18)
	tw_s.finished.connect(splash.queue_free)

func _fx_ice(src: Vector2, dst: Vector2) -> void:
	for i in range(4):
		var key := "ice_shard" if (i % 2 == 0) else "ice_cube"
		var sp := _make_sprite(key, src + Vector2(_rng.randf_range(-18, 18), 0), 1.5)
		var jitter := Vector2(_rng.randf_range(-26, 26), _rng.randf_range(-22, 22))
		var d := float(i) * 0.05
		var tw := create_tween()
		tw.tween_property(sp, "global_position", (dst + jitter) - sp.size * 0.5, 0.20).set_delay(d).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(sp, "rotation_degrees", _rng.randf_range(-160, 160), 0.22).set_delay(d)
		tw.tween_property(sp, "modulate:a", 0.0, 0.18)
		tw.finished.connect(sp.queue_free)
	var cry := _make_sprite("ice_crystal", dst, 2.2)
	cry.scale = Vector2(0.3, 0.3)
	var tw_c := create_tween()
	tw_c.tween_property(cry, "scale", Vector2(1.35, 1.35), 0.15).set_delay(0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw_c.tween_property(cry, "modulate:a", 0.0, 0.22)
	tw_c.finished.connect(cry.queue_free)

func _fx_electric(dst: Vector2) -> void:
	var bolt := _make_sprite("lightning", dst + Vector2(0, -30), 1.9)
	bolt.modulate = Color(1.2, 1.2, 1.0, 0.0)
	var tw := create_tween()
	tw.tween_property(bolt, "modulate:a", 1.0, 0.04)
	tw.tween_property(bolt, "modulate:a", 0.3, 0.05)
	tw.tween_property(bolt, "modulate:a", 1.0, 0.05)
	tw.tween_property(bolt, "modulate:a", 0.0, 0.18).set_delay(0.08)
	tw.finished.connect(bolt.queue_free)

	for i in range(4):
		var jitter := Vector2(_rng.randf_range(-34, 34), _rng.randf_range(-28, 28))
		var sk := _make_sprite("spark_0" if (i % 2 == 0) else "spark_star", dst + jitter, 1.8)
		var d := 0.06 + float(i) * 0.04
		var tw_s := create_tween()
		tw_s.tween_property(sk, "scale", Vector2(1.3, 1.3), 0.12).set_delay(d)
		tw_s.tween_property(sk, "modulate:a", 0.0, 0.16)
		tw_s.finished.connect(sk.queue_free)

func _fx_rock(dst: Vector2, name_l: String) -> void:
	var is_lava := ("ancient" in name_l or "meteor" in name_l)
	for i in range(4):
		var key := "lava_rock" if is_lava else ("rock_big" if i % 2 == 0 else "rock_med")
		var jitter_x := _rng.randf_range(-36, 36)
		var sp := _make_sprite(key, dst + Vector2(jitter_x, -95.0), 1.9)
		var d := float(i) * 0.055
		var tw := create_tween()
		tw.tween_property(sp, "global_position:y", (dst.y + _rng.randf_range(-16, 18)) - sp.size.y * 0.5, 0.20).set_delay(d).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(sp, "rotation_degrees", _rng.randf_range(-180, 180), 0.24).set_delay(d)
		tw.tween_property(sp, "modulate:a", 0.0, 0.16)
		tw.finished.connect(sp.queue_free)
	_spawn_hit_star(dst, Color(0.95, 0.78, 0.45), 0.20, 2.0)

func _fx_ground(dst: Vector2) -> void:
	for i in range(5):
		var offset_x := -48.0 + float(i) * 24.0
		var key := "rock_big" if i % 2 == 0 else "rock_med"
		var sp := _make_sprite(key, dst + Vector2(offset_x, 42.0), 1.8)
		var d := float(i) * 0.04
		var tw := create_tween()
		tw.tween_property(sp, "global_position:y", (dst.y - 26.0) - sp.size.y * 0.5, 0.16).set_delay(d).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(sp, "global_position:y", (dst.y + 34.0) - sp.size.y * 0.5, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(sp, "modulate:a", 0.0, 0.16)
		tw.finished.connect(sp.queue_free)
	_spawn_hit_star(dst, Color(0.92, 0.72, 0.36), 0.14, 2.3)

func _fx_bone(src: Vector2, dst: Vector2) -> void:
	var sp := _make_sprite("bone", src, 2.0)
	var tw := create_tween()
	tw.tween_property(sp, "global_position", dst - sp.size * 0.5, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(sp, "rotation_degrees", 540.0, 0.36)
	tw.tween_property(sp, "global_position", src.lerp(dst, 0.4) - sp.size * 0.5, 0.16)
	tw.parallel().tween_property(sp, "modulate:a", 0.0, 0.16)
	tw.finished.connect(sp.queue_free)
	_spawn_hit_star(dst, Color.WHITE, 0.19, 1.8)

func _fx_grass(src: Vector2, dst: Vector2) -> void:
	for i in range(6):
		var sp := _make_sprite("leaf", src + Vector2(_rng.randf_range(-16, 16), 0), 2.2)
		var jitter := Vector2(_rng.randf_range(-30, 30), _rng.randf_range(-24, 24))
		var d := float(i) * 0.04
		var tw := create_tween()
		tw.tween_property(sp, "global_position", (dst + jitter) - sp.size * 0.5, 0.22).set_delay(d).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(sp, "rotation_degrees", _rng.randf_range(240, 520), 0.26).set_delay(d)
		tw.tween_property(sp, "modulate:a", 0.0, 0.15)
		tw.finished.connect(sp.queue_free)
	_spawn_hit_star(dst, Color(0.45, 1.0, 0.45), 0.20, 1.8, "slash_burst")

func _fx_vine(src: Vector2, dst: Vector2) -> void:
	for i in range(2):
		var sp := _make_sprite("vine", dst + Vector2(-18 if i == 0 else 18, 0), 2.2)
		sp.flip_h = (i == 1)
		sp.scale = Vector2(0.2, 0.2)
		var d := float(i) * 0.09
		var tw := create_tween()
		tw.tween_property(sp, "scale", Vector2(1.4, 1.4), 0.13).set_delay(d).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(sp, "rotation_degrees", 25.0 if i == 0 else -25.0, 0.14).set_delay(d)
		tw.tween_property(sp, "modulate:a", 0.0, 0.18)
		tw.finished.connect(sp.queue_free)
	_spawn_hit_star(dst, Color(0.4, 0.95, 0.4), 0.12, 1.8)

func _fx_drain(src: Vector2, dst: Vector2, tint: Color) -> void:
	# Orbs fly FROM target BACK TO attacker!
	var col := tint.lerp(Color(0.35, 1.0, 0.55), 0.45)
	for i in range(5):
		var jitter := Vector2(_rng.randf_range(-20, 20), _rng.randf_range(-20, 20))
		var sp := _make_sprite("water_orb", dst + jitter, 1.5, col)
		var d := float(i) * 0.055
		var tw := create_tween()
		tw.tween_property(sp, "global_position", src - sp.size * 0.5, 0.28).set_delay(d).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(sp, "scale", Vector2(0.3, 0.3), 0.10)
		tw.parallel().tween_property(sp, "modulate:a", 0.0, 0.10)
		tw.finished.connect(sp.queue_free)
	_fx_heal(src)

func _fx_poison(src: Vector2, dst: Vector2) -> void:
	for i in range(4):
		var sp := _make_sprite("poison_drop", src, 2.0)
		var jitter := Vector2(_rng.randf_range(-26, 26), _rng.randf_range(-22, 22))
		var d := float(i) * 0.05
		var tw := create_tween()
		tw.tween_property(sp, "global_position", (dst + jitter) - sp.size * 0.5, 0.20).set_delay(d).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(sp, "modulate:a", 0.0, 0.12)
		tw.finished.connect(sp.queue_free)
	var splat := _make_sprite("poison_splat", dst, 2.4)
	splat.scale = Vector2(0.3, 0.3)
	var tw_s := create_tween()
	tw_s.tween_property(splat, "scale", Vector2(1.4, 1.4), 0.15).set_delay(0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw_s.tween_property(splat, "modulate:a", 0.0, 0.24)
	tw_s.finished.connect(splat.queue_free)

func _fx_psychic(src: Vector2, dst: Vector2, tint: Color) -> void:
	for i in range(3):
		var ring := _make_sprite("pulse_ring", dst, 1.6, tint.lerp(Color(0.95, 0.45, 1.0), 0.5))
		ring.scale = Vector2(0.35, 0.35)
		ring.modulate.a = 0.0
		var d := float(i) * 0.08
		var tw := create_tween()
		tw.tween_property(ring, "modulate:a", 0.95, 0.05).set_delay(d)
		tw.parallel().tween_property(ring, "scale", Vector2(1.85, 1.85), 0.26).set_delay(d).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(ring, "rotation_degrees", 120.0, 0.26).set_delay(d)
		tw.tween_property(ring, "modulate:a", 0.0, 0.14)
		tw.finished.connect(ring.queue_free)

func _fx_orb(src: Vector2, dst: Vector2, move_type: String, name_l: String) -> void:
	var key := "shadow_orb" if (move_type.to_upper() == "DARK" or "shadow" in name_l or "dark" in name_l) else "aura_burst"
	var tint := Color.WHITE if key == "shadow_orb" else _get_type_tint(move_type).lerp(Color.WHITE, 0.35)
	var sp := _make_sprite(key, src, 1.7, tint)
	sp.scale = Vector2(0.45, 0.45)
	var tw := create_tween()
	tw.tween_property(sp, "scale", Vector2(1.35, 1.35), 0.10)
	tw.tween_property(sp, "global_position", dst - sp.size * 0.5, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(sp, "rotation_degrees", 240.0, 0.22)
	tw.tween_property(sp, "scale", Vector2(1.8, 1.8), 0.09)
	tw.parallel().tween_property(sp, "modulate:a", 0.0, 0.14)
	tw.finished.connect(sp.queue_free)
	_spawn_hit_star(dst, _get_type_tint(move_type), 0.26, 2.0)

func _fx_moon(dst: Vector2) -> void:
	var m := _make_sprite("moon", dst + Vector2(0, -48), 1.9, Color(1.0, 0.85, 0.98, 0.0))
	var tw := create_tween()
	tw.tween_property(m, "modulate:a", 1.0, 0.12)
	tw.parallel().tween_property(m, "scale", Vector2(1.25, 1.25), 0.22)
	tw.tween_property(m, "modulate:a", 0.0, 0.22).set_delay(0.14)
	tw.finished.connect(m.queue_free)
	_spawn_hit_star(dst, Color(1.0, 0.72, 0.95), 0.18, 2.1, "sparkle_1")

func _fx_wind(src: Vector2, dst: Vector2, tint: Color) -> void:
	var tor := _make_sprite("tornado", src.lerp(dst, 0.35), 1.7, tint.lerp(Color.WHITE, 0.65))
	tor.scale = Vector2(0.5, 0.5)
	var tw := create_tween()
	tw.tween_property(tor, "global_position", dst - tor.size * 0.5, 0.26).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(tor, "scale", Vector2(1.35, 1.35), 0.26)
	tw.tween_property(tor, "modulate:a", 0.0, 0.18)
	tw.finished.connect(tor.queue_free)

func _fx_sound(src: Vector2, dst: Vector2, tint: Color) -> void:
	for i in range(4):
		var sp := _make_sprite("note", src + Vector2(_rng.randf_range(-16, 16), 0), 2.3, tint.lerp(Color.WHITE, 0.4))
		var jitter := Vector2(_rng.randf_range(-28, 28), _rng.randf_range(-22, 22))
		var d := float(i) * 0.06
		var tw := create_tween()
		tw.tween_property(sp, "global_position", (dst + jitter) - sp.size * 0.5, 0.28).set_delay(d).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(sp, "modulate:a", 0.0, 0.15)
		tw.finished.connect(sp.queue_free)
	_fx_psychic(src, dst, tint)

func _fx_web(src: Vector2, dst: Vector2) -> void:
	var sp := _make_sprite("web", dst, 2.0, Color(0.95, 0.98, 1.0, 0.0))
	sp.scale = Vector2(0.3, 0.3)
	var tw := create_tween()
	tw.tween_property(sp, "modulate:a", 0.92, 0.08)
	tw.parallel().tween_property(sp, "scale", Vector2(1.35, 1.35), 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(sp, "modulate:a", 0.0, 0.24).set_delay(0.18)
	tw.finished.connect(sp.queue_free)

func _fx_sword(src: Vector2) -> void:
	for i in range(3):
		var ang := float(i) * (TAU / 3.0)
		var p1 := src + Vector2(cos(ang), sin(ang)) * 42.0
		var p2 := src + Vector2(cos(ang + 2.2), sin(ang + 2.2)) * 42.0
		var sp := _make_sprite("sword", p1, 1.7)
		var tw := create_tween()
		tw.tween_property(sp, "global_position", p2 - sp.size * 0.5, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.parallel().tween_property(sp, "rotation_degrees", 360.0, 0.32)
		tw.tween_property(sp, "modulate:a", 0.0, 0.14)
		tw.finished.connect(sp.queue_free)

func _fx_shield(src: Vector2, tint: Color) -> void:
	var sp := _make_sprite("shield", src, 1.85, tint.lerp(Color(0.5, 0.95, 1.0), 0.5))
	sp.modulate.a = 0.0
	sp.scale = Vector2(0.5, 0.5)
	var tw := create_tween()
	tw.tween_property(sp, "modulate:a", 0.85, 0.10)
	tw.parallel().tween_property(sp, "scale", Vector2(1.25, 1.25), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(sp, "modulate:a", 0.0, 0.25).set_delay(0.18)
	tw.finished.connect(sp.queue_free)

func _fx_heal(src: Vector2) -> void:
	for i in range(5):
		var key := "sparkle_0" if (i % 2 == 0) else "sparkle_1"
		var jitter := Vector2(_rng.randf_range(-34, 34), _rng.randf_range(10, 34))
		var sp := _make_sprite(key, src + jitter, 1.7, Color(0.45, 1.0, 0.65, 1.0))
		var d := float(i) * 0.055
		var tw := create_tween()
		tw.tween_property(sp, "global_position:y", sp.global_position.y - 54.0, 0.34).set_delay(d).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(sp, "modulate:a", 0.0, 0.20).set_delay(d + 0.16)
		tw.finished.connect(sp.queue_free)

func _fx_buff(src: Vector2, tint: Color) -> void:
	var ring := _make_sprite("ring_gold", src + Vector2(0, 26), 1.9, tint.lerp(Color(1.0, 0.9, 0.35), 0.55))
	var tw := create_tween()
	tw.tween_property(ring, "global_position:y", ring.global_position.y - 58.0, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(ring, "scale", Vector2(1.4, 1.4), 0.32)
	tw.parallel().tween_property(ring, "modulate:a", 0.0, 0.22).set_delay(0.14)
	tw.finished.connect(ring.queue_free)

	for i in range(3):
		var sp := _make_sprite("sparkle_0", src + Vector2(_rng.randf_range(-32, 32), _rng.randf_range(-10, 26)), 1.6, Color(1.0, 0.95, 0.5))
		var tw_s := create_tween()
		tw_s.tween_property(sp, "global_position:y", sp.global_position.y - 44.0, 0.30).set_delay(float(i) * 0.06)
		tw_s.parallel().tween_property(sp, "modulate:a", 0.0, 0.18).set_delay(0.14 + float(i) * 0.06)
		tw_s.finished.connect(sp.queue_free)

func _fx_heart(src: Vector2, dst: Vector2) -> void:
	for i in range(4):
		var sp := _make_sprite("heart", src + Vector2(_rng.randf_range(-16, 16), 0), 1.8)
		var jitter := Vector2(_rng.randf_range(-24, 24), _rng.randf_range(-22, 22))
		var d := float(i) * 0.06
		var tw := create_tween()
		tw.tween_property(sp, "global_position", (dst + jitter) - sp.size * 0.5, 0.26).set_delay(d).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(sp, "scale", Vector2(1.3, 1.3), 0.10)
		tw.parallel().tween_property(sp, "modulate:a", 0.0, 0.14)
		tw.finished.connect(sp.queue_free)

func _fx_impact(src: Vector2, dst: Vector2, tint: Color) -> void:
	_spawn_hit_star(dst, tint.lerp(Color.WHITE, 0.35), 0.04, 2.2, "impact_star")
	for i in range(3):
		var ang := float(i) * (TAU / 3.0) + 0.3
		var st := _make_sprite("star_gold", dst, 1.6, tint.lerp(Color.WHITE, 0.5))
		var tw := create_tween()
		tw.tween_property(st, "global_position", (dst + Vector2(cos(ang), sin(ang)) * 46.0) - st.size * 0.5, 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(st, "rotation_degrees", 240.0, 0.26)
		tw.parallel().tween_property(st, "modulate:a", 0.0, 0.18).set_delay(0.10)
		tw.finished.connect(st.queue_free)

func _spawn_hit_star(dst: Vector2, tint: Color, delay_sec: float, pixel_scale: float, key: String = "impact_star") -> void:
	var sp := _make_sprite(key, dst, pixel_scale, tint)
	sp.scale = Vector2(0.25, 0.25)
	sp.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(sp, "modulate:a", 1.0, 0.03).set_delay(delay_sec)
	tw.parallel().tween_property(sp, "scale", Vector2(1.35, 1.35), 0.11).set_delay(delay_sec).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(sp, "modulate:a", 0.0, 0.16)
	tw.finished.connect(sp.queue_free)
