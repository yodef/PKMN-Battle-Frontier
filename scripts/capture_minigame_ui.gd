extends Control
class_name CaptureMinigameUI

# ==============================================================================
#  BONUS EXTRA-COPY CAPTURE MINIGAME (TRIGGERED FOR NEW POKEMON IN BOOSTER PACKS)
#  Spend Gold (3 G / 7 G / 15 G) to throw Poké Balls with ring-timing bonus!
#  Catching grants +1 bonus duplicate copy (never risks losing the original pull).
# ==============================================================================

signal capture_session_finished(captured_ids: Array)

const _UIStyle = preload("res://scripts/ui_style.gd")

class _CaptureRingCanvas extends Control:
	var ring_phase: float = 1.0 # 1.0 (outer) -> 0.15 (tight bullseye)
	var active: bool = true
	var show_ball: bool = false
	var ball_color: Color = Color("#DC2626")
	var ball_shake_angle: float = 0.0
	var caught_glow: bool = false

	func _draw() -> void:
		var center = size * 0.5
		var max_r = minf(size.x, size.y) * 0.44
		if max_r < 12.0:
			return
		if active and not show_ball:
			# Outer white guide circle
			draw_arc(center, max_r, 0.0, TAU, 48, Color(1, 1, 1, 0.35), 2.5, true)
			# Inner shrinking precision ring
			var cur_r = max_r * clampf(ring_phase, 0.15, 1.0)
			var ring_col = Color("#4ADE80") if ring_phase <= 0.34 else (Color("#FACC15") if ring_phase <= 0.62 else Color("#38BDF8"))
			draw_arc(center, cur_r, 0.0, TAU, 48, ring_col, 4.0, true)
		elif show_ball:
			# Drawn Pokéball with tilt animation
			var br = 28.0
			var offset = Vector2(sin(ball_shake_angle) * 10.0, -absf(sin(ball_shake_angle)) * 4.0)
			var bc = center + offset
			if caught_glow:
				draw_circle(bc, br + 10.0, Color(1.0, 0.88, 0.25, 0.35))
			# Top half (colored)
			draw_circle(bc, br, Color.WHITE)
			var pts := PackedVector2Array()
			var segs := 24
			for i in range(segs + 1):
				var ang = PI + (float(i) / float(segs)) * PI + ball_shake_angle * 0.45
				pts.append(bc + Vector2(cos(ang), sin(ang)) * br)
			draw_colored_polygon(pts, ball_color)
			# Center band + button
			var dir = Vector2(cos(ball_shake_angle * 0.45), sin(ball_shake_angle * 0.45))
			draw_line(bc - dir * br, bc + dir * br, Color("#0F172A"), 5.0, true)
			draw_arc(bc, br, 0.0, TAU, 36, Color("#0F172A"), 3.0, true)
			draw_circle(bc, 8.5, Color("#0F172A"))
			draw_circle(bc, 5.5, Color("#FDE047") if caught_glow else Color.WHITE)

var _queue: Array[Dictionary] = []
var _cur_idx: int = 0
var _attempts_left: int = GameData.CAPTURE_MAX_ATTEMPTS
var _captured_ids: Array[int] = []
var _is_throwing: bool = false
var _ring_t: float = 0.0

var _panel: PanelContainer
var _title_lbl: Label
var _sub_lbl: Label
var _gold_lbl: Label
var _pkmn_name_lbl: Label
var _pkmn_rarity_lbl: Label
var _pkmn_tex: TextureRect
var _ring_canvas: _CaptureRingCanvas
var _timing_lbl: Label
var _status_lbl: Label
var _attempts_lbl: Label
var _ball_buttons: Array[Button] = []
var _btn_skip: Button
var _btn_skip_all: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()

func _process(delta: float) -> void:
	if not visible or _is_throwing or not _ring_canvas:
		return
	_ring_t += delta * 1.15
	# Smooth sawtooth shrink from 1.0 down to 0.16 and reset
	var cycle = fmod(_ring_t, 1.0)
	_ring_canvas.ring_phase = lerpf(1.0, 0.16, cycle)
	_ring_canvas.queue_redraw()

func start_capture_queue(new_cards: Array) -> void:
	_queue.clear()
	_captured_ids.clear()
	var seen := {}
	for c in new_cards:
		if c is Dictionary:
			var cid = int(c.get("id", -1))
			if cid >= 0 and not seen.has(cid):
				seen[cid] = true
				_queue.append(c)
	if _queue.is_empty():
		visible = false
		capture_session_finished.emit([])
		return
	_cur_idx = 0
	visible = true
	_load_current_card()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.04, 0.08, 0.88)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(360, 490)
	GameData.apply_gba_frame(_panel, "", 14, 12, 0.97)
	center.add_child(_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_panel.add_child(vb)

	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.add_theme_font_size_override("font_size", 15)
	_title_lbl.add_theme_color_override("font_color", Color("#FACC15"))
	vb.add_child(_title_lbl)

	_sub_lbl = Label.new()
	_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sub_lbl.add_theme_font_size_override("font_size", 10)
	_sub_lbl.add_theme_color_override("font_color", Color("#CBD5E1"))
	vb.add_child(_sub_lbl)

	var top_info := HBoxContainer.new()
	top_info.add_theme_constant_override("separation", 8)
	vb.add_child(top_info)

	_gold_lbl = Label.new()
	_gold_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gold_lbl.add_theme_font_size_override("font_size", 12)
	_gold_lbl.add_theme_color_override("font_color", Color("#FDE047"))
	top_info.add_child(_gold_lbl)

	_attempts_lbl = Label.new()
	_attempts_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_attempts_lbl.add_theme_font_size_override("font_size", 11)
	_attempts_lbl.add_theme_color_override("font_color", Color("#38BDF8"))
	top_info.add_child(_attempts_lbl)

	# Pokemon Name + Rarity
	_pkmn_name_lbl = Label.new()
	_pkmn_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pkmn_name_lbl.add_theme_font_size_override("font_size", 16)
	_pkmn_name_lbl.add_theme_color_override("font_color", Color.WHITE)
	vb.add_child(_pkmn_name_lbl)

	_pkmn_rarity_lbl = Label.new()
	_pkmn_rarity_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pkmn_rarity_lbl.add_theme_font_size_override("font_size", 11)
	vb.add_child(_pkmn_rarity_lbl)

	# Interactive Capture Arena (Pokemon sprite + shrinking timing ring + shaking Pokeball)
	var stage_panel := PanelContainer.new()
	stage_panel.custom_minimum_size = Vector2(0, 176)
	stage_panel.add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.06, 0.09, 0.16, 0.96), Color("#38BDF8"), 10, 1, 6, 6))
	vb.add_child(stage_panel)

	var stage_box := Control.new()
	stage_box.custom_minimum_size = Vector2(0, 164)
	stage_panel.add_child(stage_box)

	_pkmn_tex = TextureRect.new()
	_pkmn_tex.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_pkmn_tex.custom_minimum_size = Vector2(118, 118)
	_pkmn_tex.offset_left = -59
	_pkmn_tex.offset_top = -59
	_pkmn_tex.offset_right = 59
	_pkmn_tex.offset_bottom = 59
	_pkmn_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pkmn_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	stage_box.add_child(_pkmn_tex)

	_ring_canvas = _CaptureRingCanvas.new()
	_ring_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ring_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_box.add_child(_ring_canvas)

	_timing_lbl = Label.new()
	_timing_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_timing_lbl.add_theme_font_size_override("font_size", 11)
	_timing_lbl.add_theme_color_override("font_color", Color("#4ADE80"))
	vb.add_child(_timing_lbl)

	_status_lbl = Label.new()
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.custom_minimum_size = Vector2(0, 32)
	_status_lbl.add_theme_font_size_override("font_size", 11)
	_status_lbl.add_theme_color_override("font_color", Color("#E2E8F0"))
	vb.add_child(_status_lbl)

	# 3 Pokeball Throw Buttons (3 G / 7 G / 15 G)
	var balls_row := HBoxContainer.new()
	balls_row.add_theme_constant_override("separation", 6)
	vb.add_child(balls_row)

	_ball_buttons.clear()
	for b in GameData.POKEBALL_TIERS:
		var bid: String = str(b["id"])
		var btn := Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 52)
		btn.add_theme_font_size_override("font_size", 10)
		btn.pressed.connect(func(): _on_throw_ball(bid))
		balls_row.add_child(btn)
		_ball_buttons.append(btn)

	# Footer Skip Controls
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	vb.add_child(foot)

	_btn_skip = Button.new()
	_btn_skip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_skip.custom_minimum_size = Vector2(0, 34)
	_btn_skip.add_theme_font_size_override("font_size", 11)
	GameData.apply_gba_button_style(_btn_skip, Color("#334155"), Color("#94A3B8"))
	_btn_skip.pressed.connect(_advance_next_or_finish)
	foot.add_child(_btn_skip)

	_btn_skip_all = Button.new()
	_btn_skip_all.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_skip_all.custom_minimum_size = Vector2(0, 36)
	_btn_skip_all.add_theme_font_size_override("font_size", 12)
	GameData.apply_gba_button_style(_btn_skip_all, Color("#7F1D1D"), Color("#FCA5A5"))
	_btn_skip_all.pressed.connect(_finish_session)
	foot.add_child(_btn_skip_all)
	_UIStyle.enforce_modal_readability(self, 13, 12)

func _load_current_card() -> void:
	if _cur_idx < 0 or _cur_idx >= _queue.size():
		_finish_session()
		return
	var is_es = GameData.is_spanish()
	var card: Dictionary = _queue[_cur_idx]
	_attempts_left = GameData.CAPTURE_MAX_ATTEMPTS
	_is_throwing = false
	_ring_t = 0.0
	_ring_canvas.active = true
	_ring_canvas.show_ball = false
	_ring_canvas.caught_glow = false
	_ring_canvas.ball_shake_angle = 0.0
	_ring_canvas.queue_redraw()
	_pkmn_tex.visible = true
	_pkmn_tex.modulate = Color.WHITE
	_pkmn_tex.scale = Vector2.ONE

	_title_lbl.text = ("🔴 ¡CAPTURA DE COPIA EXTRA! (%d/%d)" if is_es else "🔴 BONUS EXTRA COPY CAPTURE! (%d/%d)") % [_cur_idx + 1, _queue.size()]
	_sub_lbl.text = "Ya desbloqueaste esta carta. ¡Atrápala para ganar +1 copia extra (útil para subir a Lv.4/7/10)!" if is_es else "You already unlocked this card. Catch it to earn +1 extra duplicate copy (great for Lv.4/7/10 upgrades)!"

	var p_num = str(card.get("pokedex_num", "1")).pad_zeros(3)
	var p_name = str(card.get("name", "PKMN"))
	var r_str = str(card.get("rarity", "Common"))
	var r_info = GameData.get_rarity_display_info(r_str)
	_pkmn_name_lbl.text = "#%s %s" % [p_num, p_name]
	_pkmn_rarity_lbl.text = "%s • %s" % [r_info.get("stars", "⭐"), r_info.get("name", r_str)]
	_pkmn_rarity_lbl.add_theme_color_override("font_color", r_info.get("color", Color.WHITE))
	_pkmn_tex.texture = GameData.get_pokemon_texture(str(card.get("texture_path", "")))
	_timing_lbl.text = "🎯 Toca una Pokébola cuando el aro sea pequeño para +25%!" if is_es else "🎯 Tap a Poké Ball when the ring is tight for +25% bonus!"
	_status_lbl.text = ""
	_btn_skip.text = "⏭️ Saltar" if is_es else "⏭️ Skip"
	_btn_skip_all.text = "⏭️ Saltar todos" if is_es else "⏭️ Skip All"
	_btn_skip_all.visible = (_queue.size() - _cur_idx) > 1
	_refresh_ball_buttons()

func _refresh_ball_buttons() -> void:
	if _cur_idx < 0 or _cur_idx >= _queue.size():
		return
	var is_es = GameData.is_spanish()
	var card: Dictionary = _queue[_cur_idx]
	var r_str = str(card.get("rarity", "Common"))
	var cur_gold = GameData.get_active_campaign_gold()
	_gold_lbl.text = ("💰 Oro: %d G" if is_es else "💰 Gold: %d G") % cur_gold
	_attempts_lbl.text = ("🔴 Intentos: %d/%d" if is_es else "🔴 Tries: %d/%d") % [_attempts_left, GameData.CAPTURE_MAX_ATTEMPTS]

	for i in range(GameData.POKEBALL_TIERS.size()):
		var b: Dictionary = GameData.POKEBALL_TIERS[i]
		var btn: Button = _ball_buttons[i]
		var cost = int(b["cost"])
		var base_pct = int(round(GameData.compute_capture_chance(r_str, str(b["id"]), 0.0) * 100.0))
		btn.text = "%s %s\n%d G (%d%%)" % [b["icon"], b["name_es" if is_es else "name_en"], cost, base_pct]
		var can_use = (not _is_throwing) and (_attempts_left > 0) and (cur_gold >= cost)
		btn.disabled = not can_use
		if can_use:
			GameData.apply_gba_button_style(btn, b["col"], b["brd"])
		else:
			GameData.apply_gba_button_style(btn, Color("#334155"), Color("#64748B"))

func _on_throw_ball(ball_id: String) -> void:
	if _is_throwing or _attempts_left <= 0 or _cur_idx >= _queue.size():
		return
	var b = GameData.get_pokeball_tier(ball_id)
	var cost = int(b["cost"])
	var cur_gold = GameData.get_active_campaign_gold()
	if cur_gold < cost:
		return

	var is_es = GameData.is_spanish()
	var card: Dictionary = _queue[_cur_idx]
	var cid = int(card.get("id", -1))
	var r_str = str(card.get("rarity", "Common"))

	# Evaluate shrinking ring timing bonus!
	var phase = _ring_canvas.ring_phase
	var bonus: float = 0.0
	var timing_txt := ""
	if phase <= 0.34:
		bonus = 0.25
		timing_txt = "✨ ¡EXCELENTE! (+25%)" if is_es else "✨ EXCELLENT! (+25%)"
		_timing_lbl.add_theme_color_override("font_color", Color("#4ADE80"))
	elif phase <= 0.62:
		bonus = 0.15
		timing_txt = "🌟 ¡GENIAL! (+15%)" if is_es else "🌟 GREAT! (+15%)"
		_timing_lbl.add_theme_color_override("font_color", Color("#FACC15"))
	elif phase <= 0.85:
		bonus = 0.05
		timing_txt = "👍 BIEN (+5%)" if is_es else "👍 NICE (+5%)"
		_timing_lbl.add_theme_color_override("font_color", Color("#38BDF8"))
	else:
		timing_txt = "🎯 Lanzamiento normal" if is_es else "🎯 Standard throw"
		_timing_lbl.add_theme_color_override("font_color", Color("#94A3B8"))

	var final_chance = GameData.compute_capture_chance(r_str, ball_id, bonus)
	GameData.add_active_campaign_gold(-cost)
	GameData.save_profile()
	_attempts_left -= 1
	_is_throwing = true
	_btn_skip.disabled = true
	_btn_skip_all.disabled = true
	_timing_lbl.text = "%s  →  %d%%" % [timing_txt, int(round(final_chance * 100.0))]
	_status_lbl.text = "🔴 Lanzando %s..." % b["name_es" if is_es else "name_en"] if is_es else "🔴 Throwing %s..." % b["name_en"]
	_refresh_ball_buttons()
	GameData.play_combat_sfx("pick")

	# Animate Pokemon entering Pokeball + 3 classic shakes
	var caught = (randf() < final_chance)
	_pkmn_tex.visible = false
	_ring_canvas.active = false
	_ring_canvas.show_ball = true
	_ring_canvas.ball_color = b["col"]
	_ring_canvas.caught_glow = false
	_ring_canvas.queue_redraw()

	var shakes = 3 if caught else randi_range(1, 2)
	var tw = create_tween()
	for s in range(shakes):
		tw.tween_method(func(v: float):
			if is_instance_valid(_ring_canvas):
				_ring_canvas.ball_shake_angle = v
				_ring_canvas.queue_redraw()
		, 0.0, 0.75, 0.14)
		tw.tween_method(func(v: float):
			if is_instance_valid(_ring_canvas):
				_ring_canvas.ball_shake_angle = v
				_ring_canvas.queue_redraw()
		, 0.75, -0.75, 0.22)
		tw.tween_method(func(v: float):
			if is_instance_valid(_ring_canvas):
				_ring_canvas.ball_shake_angle = v
				_ring_canvas.queue_redraw()
		, -0.75, 0.0, 0.14)
		tw.tween_interval(0.18)

	tw.tween_callback(func():
		if not is_instance_valid(self):
			return
		_btn_skip.disabled = false
		_btn_skip_all.disabled = false
		if caught:
			_ring_canvas.caught_glow = true
			_ring_canvas.queue_redraw()
			var new_stock = GameData.add_card_copy(cid)
			GameData.save_profile()
			_captured_ids.append(cid)
			GameData.play_combat_sfx("level_up")
			_status_lbl.text = ("🎉 ¡ATRAPADO! Ganaste +1 copia extra de %s (Stock x%d)" if is_es else "🎉 CAUGHT! Earned +1 extra copy of %s (Stock x%d)") % [str(card.get("name", "PKMN")), new_stock]
			_status_lbl.add_theme_color_override("font_color", Color("#4ADE80"))
			get_tree().create_timer(1.25).timeout.connect(func():
				if is_instance_valid(self) and visible:
					_advance_next_or_finish()
			)
		else:
			_pkmn_tex.visible = true
			_ring_canvas.show_ball = false
			_ring_canvas.active = (_attempts_left > 0)
			_ring_canvas.queue_redraw()
			GameData.play_combat_sfx("faint")
			if _attempts_left <= 0:
				_status_lbl.text = ("💨 ¡%s escapó! (Conservas tu carta original del sobre)" if is_es else "💨 %s fled! (You keep your original card from the pack)") % str(card.get("name", "PKMN"))
				_status_lbl.add_theme_color_override("font_color", Color("#F87171"))
				get_tree().create_timer(1.25).timeout.connect(func():
					if is_instance_valid(self) and visible:
						_advance_next_or_finish()
				)
			else:
				_is_throwing = false
				_status_lbl.text = ("💨 ¡Se liberó! Te quedan %d intentos." if is_es else "💨 It broke free! %d tries left.") % _attempts_left
				_status_lbl.add_theme_color_override("font_color", Color("#FBBF24"))
				_refresh_ball_buttons()
	)

func _advance_next_or_finish() -> void:
	_cur_idx += 1
	if _cur_idx >= _queue.size():
		_finish_session()
	else:
		_load_current_card()

func _finish_session() -> void:
	visible = false
	_is_throwing = false
	capture_session_finished.emit(_captured_ids.duplicate())
