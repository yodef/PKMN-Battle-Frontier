class_name UIStyle
extends RefCounted

## Reusable StyleBoxFlat helpers to avoid repeating StyleBox boilerplate across UI scripts.

static func flat(
	bg_color: Color,
	border_color: Color = Color.TRANSPARENT,
	radius: int = 6,
	border_width: int = 0,
	pad_x: int = -1,
	pad_y: int = -1
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	if radius > 0:
		sb.set_corner_radius_all(radius)
	if border_width > 0:
		sb.border_color = border_color
		sb.set_border_width_all(border_width)
	if pad_x >= 0:
		sb.content_margin_left = pad_x
		sb.content_margin_right = pad_x
	if pad_y >= 0:
		sb.content_margin_top = pad_y
		sb.content_margin_bottom = pad_y
	return sb

static func apply_button(
	btn: Button,
	bg_color: Color,
	border_color: Color = Color.TRANSPARENT,
	radius: int = 6,
	border_width: int = 1,
	pad_x: int = -1,
	pad_y: int = -1
) -> StyleBoxFlat:
	var normal_sb := flat(bg_color, border_color, radius, border_width, pad_x, pad_y)
	var hover_sb := flat(bg_color.lightened(0.10), border_color.lightened(0.12), radius, border_width, pad_x, pad_y)
	var pressed_sb := flat(bg_color.darkened(0.12), border_color, radius, border_width, pad_x, pad_y)
	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", pressed_sb)
	return normal_sb

static func style_slider(slider: HSlider, accent_color: Color = Color("#38BDF8")) -> void:
	if not slider or not is_instance_valid(slider):
		return
	var track := flat(Color(0.08, 0.12, 0.20, 0.96), Color(0.24, 0.34, 0.48, 0.9), 5, 1, 0, 5)
	var fill := flat(accent_color.darkened(0.08), accent_color.lightened(0.25), 5, 1, 0, 5)
	var fill_hi := flat(accent_color.lightened(0.12), Color("#FFFFFF"), 5, 1, 0, 5)
	slider.add_theme_stylebox_override("slider", track)
	slider.add_theme_stylebox_override("grabber_area", fill)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill_hi)

## Builds a prominent GBA Window Frame picker where every frame tile shows a large, unobstructed
## 9-slice border preview on top and its title cleanly underneath the frame (never overlaid in the middle).
static func build_gba_frame_picker(compact: bool = false, on_selected: Callable = Callable()) -> Dictionary:
	var panel := PanelContainer.new()
	panel.name = "GbaFramePanel"
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	GameData.apply_gba_frame(panel, "", 14 if not compact else 10, 12 if not compact else 8, 0.98)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 8 if not compact else 6)
	panel.add_child(vb)

	# Header row: Title + Active Badge
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 6)
	vb.add_child(hdr)

	var title_lbl := Label.new()
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.add_theme_font_size_override("font_size", 14 if not compact else 13)
	title_lbl.add_theme_color_override("font_color", Color("#FFE066"))
	hdr.add_child(title_lbl)

	var active_badge_panel := PanelContainer.new()
	hdr.add_child(active_badge_panel)
	var active_badge_lbl := Label.new()
	active_badge_lbl.add_theme_font_size_override("font_size", 12)
	active_badge_lbl.add_theme_color_override("font_color", Color("#FFFFFF"))
	active_badge_panel.add_child(active_badge_lbl)

	var sub_lbl := Label.new()
	sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub_lbl.add_theme_font_size_override("font_size", 13)
	sub_lbl.add_theme_color_override("font_color", Color("#94A3B8"))
	vb.add_child(sub_lbl)

	# Featured Live Preview Banner (full mode in Lobby)
	var preview_frame: PanelContainer = null
	var preview_lbl: Label = null
	if not compact:
		preview_frame = PanelContainer.new()
		preview_frame.name = "GbaLivePreview"
		preview_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		preview_frame.custom_minimum_size = Vector2(0, 56)
		vb.add_child(preview_frame)

		preview_lbl = Label.new()
		preview_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		preview_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		preview_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		preview_lbl.add_theme_font_size_override("font_size", 13)
		preview_lbl.add_theme_color_override("font_color", Color("#F8FAFC"))
		preview_frame.add_child(preview_lbl)

	# 3-Column Frame Cards Grid (Large Border Sample ON TOP, Title CLEANLY BELOW)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8 if not compact else 6)
	grid.add_theme_constant_override("v_separation", 8 if not compact else 6)
	vb.add_child(grid)

	var cards: Dictionary = {}
	for entry in GameData.GBA_UI_FRAMES:
		var f_key: String = str(entry["key"])
		var f_accent: Color = entry.get("accent", Color("#38BDF8"))

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(card)

		var overlay_root := Control.new()
		overlay_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		overlay_root.size_flags_vertical = Control.SIZE_EXPAND_FILL
		overlay_root.custom_minimum_size = Vector2(0, 82 if not compact else 66)
		card.add_child(overlay_root)

		var tile_vb := VBoxContainer.new()
		tile_vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tile_vb.add_theme_constant_override("separation", 4)
		tile_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		overlay_root.add_child(tile_vb)

		# Frame swatch (completely unobstructed so the 9-slice border art shines)
		var frame_box := PanelContainer.new()
		frame_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		frame_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
		frame_box.custom_minimum_size = Vector2(0, 56 if not compact else 42)
		frame_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame_box.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		frame_box.add_theme_stylebox_override("panel", GameData.create_gba_frame_stylebox(f_key, 4, 4, 1.0))
		tile_vb.add_child(frame_box)

		# Subtle corner check badge ONLY shown when active (never blocks the center of the border)
		var badge_holder := Control.new()
		badge_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame_box.add_child(badge_holder)
		var check_lbl := Label.new()
		check_lbl.text = "✓"
		check_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		check_lbl.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		check_lbl.offset_left = -22
		check_lbl.offset_right = -2
		check_lbl.offset_top = -2
		check_lbl.offset_bottom = 14
		check_lbl.add_theme_font_size_override("font_size", 12)
		check_lbl.add_theme_color_override("font_color", Color("#FFE066"))
		check_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge_holder.add_child(check_lbl)

		# Frame Title placed BELOW the border (not inside/middle)
		var name_lbl := Label.new()
		name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name_lbl.clip_text = true
		name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		name_lbl.add_theme_font_size_override("font_size", 12 if not compact else 11)
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile_vb.add_child(name_lbl)

		# Full-tile click button overlay
		var hit_btn := Button.new()
		hit_btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hit_btn.flat = true
		hit_btn.focus_mode = Control.FOCUS_NONE
		hit_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var empty_sb := StyleBoxEmpty.new()
		var hover_sb := flat(Color(1.0, 1.0, 1.0, 0.08), f_accent.lightened(0.2), 6, 1, 0, 0)
		var press_sb := flat(Color(0.0, 0.0, 0.0, 0.16), Color("#FFE066"), 6, 1, 0, 0)
		hit_btn.add_theme_stylebox_override("normal", empty_sb)
		hit_btn.add_theme_stylebox_override("hover", hover_sb)
		hit_btn.add_theme_stylebox_override("pressed", press_sb)
		hit_btn.pressed.connect(func():
			GameData.set_ui_frame(f_key, true)
			GameData.play_combat_sfx("hit_normal")
			if on_selected.is_valid():
				on_selected.call(f_key)
		)
		overlay_root.add_child(hit_btn)

		cards[f_key] = {
			"card": card,
			"name_lbl": name_lbl,
			"check_lbl": check_lbl,
			"accent": f_accent,
			"entry": entry
		}

	var refresh_fn := func() -> void:
		var is_es: bool = GameData.is_spanish()
		var cur_info: Dictionary = GameData.get_gba_frame_info()
		var cur_key: String = str(cur_info["key"])
		var cur_name: String = str(cur_info["name_es" if is_es else "name_en"])
		var cur_accent: Color = cur_info.get("accent", Color("#38BDF8"))

		GameData.apply_gba_frame(panel, "", 14 if not compact else 10, 12 if not compact else 8, 0.98)
		title_lbl.text = "🎨 BORDES PERSONALIZABLES GBA" if is_es else "🎨 CUSTOM GBA WINDOW FRAMES"
		sub_lbl.text = (
			"Elige el borde clásico de tus menús, tarjetas y arenas de combate:"
			if is_es else
			"Choose the classic border for all menus, cards & battle arenas:"
		)
		active_badge_lbl.text = "★ " + cur_name
		active_badge_panel.add_theme_stylebox_override(
			"panel",
			flat(cur_accent.darkened(0.55), cur_accent.lightened(0.15), 6, 1, 7, 2)
		)

		if preview_frame and is_instance_valid(preview_frame):
			GameData.apply_gba_frame(preview_frame, cur_key, 12, 8, 1.0)
		if preview_lbl and is_instance_valid(preview_lbl):
			preview_lbl.text = (
				"✨ Vista previa en vivo · Marco activo: %s" % cur_name
				if is_es else
				"✨ Live Preview · Active Frame: %s" % cur_name
			)

		for f_key in cards.keys():
			var c: Dictionary = cards[f_key]
			var entry: Dictionary = c["entry"]
			var is_sel: bool = (cur_key == f_key)
			var acc: Color = c["accent"]
			var card_p: PanelContainer = c["card"]
			var n_lbl: Label = c["name_lbl"]
			var chk_lbl: Label = c["check_lbl"]
			var raw_name: String = str(entry["name_es" if is_es else "name_en"])
			# Strip leading "1. " number prefix so the title below the frame looks super clean
			var dot_idx = raw_name.find(". ")
			var clean_name = raw_name.substr(dot_idx + 2) if dot_idx != -1 else raw_name
			n_lbl.text = clean_name
			n_lbl.add_theme_color_override("font_color", Color("#FFE066") if is_sel else Color("#CBD5E1"))
			chk_lbl.visible = is_sel
			if is_sel:
				card_p.add_theme_stylebox_override(
					"panel",
					flat(acc.darkened(0.68), Color("#FFE066"), 7, 2, 5, 5)
				)
			else:
				card_p.add_theme_stylebox_override(
					"panel",
					flat(Color(0.05, 0.08, 0.14, 0.92), Color(0.20, 0.28, 0.40, 0.75), 7, 1, 5, 5)
				)

	refresh_fn.call()
	return {"root": panel, "refresh": refresh_fn}

## Builds a compact 3-option AI Difficulty Selector (🟢 Easy 50% / 🟡 Normal 100% / 🔴 Hard 150%).
## When locked=true, displays the active run's locked difficulty so players cannot exploit mid-run switches.
static func build_difficulty_selector(locked: bool = false, locked_diff: String = "", on_change: Callable = Callable()) -> Dictionary:
	var box := PanelContainer.new()
	box.name = "DifficultySelectorCard"
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_stylebox_override("panel", flat(Color(0.05, 0.08, 0.14, 0.94), Color("#334155"), 8, 1, 10, 8))

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 5)
	box.add_child(vb)

	var hdr := Label.new()
	hdr.add_theme_font_size_override("font_size", 13)
	hdr.add_theme_color_override("font_color", Color("#FFE066"))
	vb.add_child(hdr)

	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 6)
	vb.add_child(row)

	var btns: Dictionary = {}
	var specs: Array[Dictionary] = [
		{"key": "EASY",   "en": "🟢 Easy\n50%",   "es": "🟢 Fácil\n50%",   "base": Color("#1E7A48"), "hi": Color("#4ADE80")},
		{"key": "NORMAL", "en": "🟡 Normal\n100%", "es": "🟡 Normal\n100%", "base": Color("#9A6B12"), "hi": Color("#FACC15")},
		{"key": "HARD",   "en": "🔴 Hard\n150%",  "es": "🔴 Difícil\n150%","base": Color("#962626"), "hi": Color("#F87171")}
	]
	var state := {"locked": locked, "locked_diff": locked_diff}

	var desc_lbl := Label.new()
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desc_lbl.add_theme_font_size_override("font_size", 13)
	desc_lbl.add_theme_color_override("font_color", Color("#CBD5E1"))

	var refresh_fn: Callable
	refresh_fn = func(new_locked: Variant = null, new_locked_diff: String = "") -> void:
		if new_locked != null:
			state["locked"] = bool(new_locked)
		if not new_locked_diff.is_empty():
			state["locked_diff"] = new_locked_diff
		var is_es: bool = GameData.is_spanish()
		var is_locked: bool = bool(state["locked"])
		var cur: String = GameData.normalize_difficulty(str(state["locked_diff"]) if (is_locked and not str(state["locked_diff"]).is_empty()) else GameData.selected_difficulty)
		if is_locked:
			hdr.text = ("🔒 DIFICULTAD DE ESTA RUN (BLOQUEADA)" if is_es else "🔒 ACTIVE RUN DIFFICULTY (LOCKED)")
		else:
			hdr.text = ("🎚️ DIFICULTAD DE IA Y RECOMPENSAS" if is_es else "🎚️ AI DIFFICULTY & REWARDS")
		for sp in specs:
			var k: String = str(sp["key"])
			var b: Button = btns[k]
			b.text = str(sp["es" if is_es else "en"])
			b.disabled = is_locked
			var is_sel: bool = (k == cur)
			if is_sel:
				GameData.apply_gba_button_style(b, sp["base"], sp["hi"])
				b.modulate = Color(1.0, 1.0, 1.0, 1.0)
			else:
				GameData.apply_gba_button_style(b, Color("#1E293B"), Color("#475569"))
				b.modulate = Color(0.70, 0.75, 0.82, 0.72 if is_locked else 0.90)
		desc_lbl.text = GameData.get_difficulty_summary_text(cur)
		desc_lbl.add_theme_color_override("font_color", GameData.get_difficulty_color(cur).lightened(0.25))

	for sp in specs:
		var k: String = str(sp["key"])
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 44)
		b.add_theme_font_size_override("font_size", 12)
		b.clip_text = true
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func():
			if bool(state["locked"]):
				return
			GameData.set_selected_difficulty(k, true)
			GameData.play_combat_sfx("hit_normal")
			refresh_fn.call()
			if on_change.is_valid():
				on_change.call(k)
		)
		row.add_child(b)
		btns[k] = b

	vb.add_child(desc_lbl)
	refresh_fn.call()
	return {"root": box, "refresh": refresh_fn}

## Helper: prevents enlarged labels/buttons from pushing modal HBox/VBox containers wider than 540px.
static func _guard_horizontal_overflow(ctrl: Control) -> void:
	if ctrl is Label:
		var lbl := ctrl as Label
		if lbl.autowrap_mode == TextServer.AUTOWRAP_OFF and not lbl.clip_text:
			var p := lbl.get_parent()
			if (lbl.size_flags_horizontal & Control.SIZE_EXPAND) != 0:
				if p is HBoxContainer:
					lbl.clip_text = true
					lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
				else:
					lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			elif (p is VBoxContainer or p is MarginContainer or p is PanelContainer) and lbl.custom_minimum_size.x <= 0.0 and lbl.text.length() >= 20:
				lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	elif ctrl is Button:
		var btn := ctrl as Button
		if (btn.size_flags_horizontal & Control.SIZE_EXPAND) != 0 and btn.autowrap_mode == TextServer.AUTOWRAP_OFF and not btn.clip_text:
			btn.clip_text = true
			btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS

## Enforces a consistent, comfortable mobile/desktop typography floor across any modal subtree
## while preserving miniature TCG card frames (AssembledCard) untouched.
## Also respects GameData.settings_text_scale ("normal" / "large" / "xlarge") reversibly.
static func enforce_modal_readability(root: Node, min_body_px: int = 13, min_btn_px: int = 12) -> void:
	if root == null or not is_instance_valid(root):
		return
	if root.has_meta("skip_readability_scale") and bool(root.get_meta("skip_readability_scale")):
		return
	var scr = root.get_script()
	if scr != null and scr is Script:
		var spath: String = str((scr as Script).resource_path).to_lower()
		if spath.contains("assembled_card"):
			return

	var bonus: int = GameData.get_text_scale_bonus() if Engine.get_main_loop() != null and GameData != null else 0
	var btn_bonus: int = (2 if bonus >= 4 else (1 if bonus > 0 else 0))
	var body_cap: int = 20 if bonus >= 4 else 18
	var btn_cap: int = 16 if bonus >= 4 else 15
	var eff_body: int = min_body_px + bonus
	var eff_btn: int = min_btn_px + btn_bonus

	if root is RichTextLabel:
		var rtl := root as RichTextLabel
		rtl.set_meta("_modal_min_body_px", min_body_px)
		for k in ["normal_font_size", "bold_font_size", "italics_font_size", "bold_italics_font_size"]:
			var mk: String = "_orig_rtl_" + str(k)
			if not rtl.has_meta(mk):
				rtl.set_meta(mk, rtl.get_theme_font_size(k))
			var base_sz: int = int(rtl.get_meta(mk))
			var boosted_base: int = base_sz + bonus if (bonus > 0 and base_sz >= 8 and base_sz <= 16) else base_sz
			var target_sz: int = maxi(mini(boosted_base, body_cap) if bonus > 0 else base_sz, eff_body)
			if target_sz != rtl.get_theme_font_size(k):
				rtl.add_theme_font_size_override(k, target_sz)
		var min_ls: int = 4 if bonus > 0 else 3
		if rtl.get_theme_constant("line_separation") < min_ls:
			rtl.add_theme_constant_override("line_separation", min_ls)
	elif root is Label:
		var lbl := root as Label
		lbl.set_meta("_modal_min_body_px", min_body_px)
		if not lbl.has_meta("_orig_text_sz"):
			lbl.set_meta("_orig_text_sz", lbl.get_theme_font_size("font_size"))
		var base_l: int = int(lbl.get_meta("_orig_text_sz"))
		var boosted_l: int = mini(base_l + bonus, body_cap) if (bonus > 0 and base_l >= 8 and base_l <= 16) else base_l
		var target_l: int = maxi(boosted_l, eff_body)
		if target_l != lbl.get_theme_font_size("font_size"):
			lbl.add_theme_font_size_override("font_size", target_l)
		if bonus > 0:
			_guard_horizontal_overflow(lbl)
	elif root is Button:
		var btn := root as Button
		btn.set_meta("_modal_min_btn_px", min_btn_px)
		if not btn.has_meta("_orig_text_sz"):
			btn.set_meta("_orig_text_sz", btn.get_theme_font_size("font_size"))
		var base_b: int = int(btn.get_meta("_orig_text_sz"))
		var b_add: int = btn_bonus if (btn_bonus > 0 and base_b >= 8 and base_b <= 14) else 0
		var boosted_b: int = mini(base_b + b_add, btn_cap) if b_add > 0 else base_b
		var target_b: int = maxi(boosted_b, eff_btn)
		if target_b != btn.get_theme_font_size("font_size"):
			btn.add_theme_font_size_override("font_size", target_b)
		if bonus > 0:
			_guard_horizontal_overflow(btn)
	elif root is LineEdit:
		var le := root as LineEdit
		le.set_meta("_modal_min_body_px", min_body_px)
		if not le.has_meta("_orig_text_sz"):
			le.set_meta("_orig_text_sz", le.get_theme_font_size("font_size"))
		var base_le: int = int(le.get_meta("_orig_text_sz"))
		var boosted_le: int = mini(base_le + bonus, body_cap) if (bonus > 0 and base_le >= 8 and base_le <= 16) else base_le
		var target_le: int = maxi(boosted_le, eff_body)
		if target_le != le.get_theme_font_size("font_size"):
			le.add_theme_font_size_override("font_size", target_le)
	elif root is TextEdit:
		var te := root as TextEdit
		te.set_meta("_modal_min_body_px", min_body_px)
		if not te.has_meta("_orig_text_sz"):
			te.set_meta("_orig_text_sz", te.get_theme_font_size("font_size"))
		var base_te: int = int(te.get_meta("_orig_text_sz"))
		var boosted_te: int = mini(base_te + bonus, body_cap) if (bonus > 0 and base_te >= 8 and base_te <= 16) else base_te
		var target_te: int = maxi(boosted_te, eff_body)
		if target_te != te.get_theme_font_size("font_size"):
			te.add_theme_font_size_override("font_size", target_te)

	for child in root.get_children():
		enforce_modal_readability(child, min_body_px, min_btn_px)

## Applies reversible global text scale (+bonus px on small/medium UI text, +1/+2px on buttons)
## across any scene subtree while preserving miniature TCG cards and respecting modal floors.
static func apply_global_text_scale(root: Node, bonus: int) -> void:
	if root == null or not is_instance_valid(root):
		return
	if root.has_meta("skip_readability_scale") and bool(root.get_meta("skip_readability_scale")):
		return
	var scr = root.get_script()
	if scr != null and scr is Script:
		var spath: String = str((scr as Script).resource_path).to_lower()
		if spath.contains("assembled_card"):
			return

	var eff_bonus: int = maxi(0, bonus)
	var btn_bonus: int = (2 if eff_bonus >= 4 else (1 if eff_bonus > 0 else 0))
	var body_cap: int = 20 if eff_bonus >= 4 else 18
	var btn_cap: int = 16 if eff_bonus >= 4 else 15
	if root is RichTextLabel:
		var rtl := root as RichTextLabel
		var min_floor: int = int(rtl.get_meta("_modal_min_body_px")) + eff_bonus if rtl.has_meta("_modal_min_body_px") else 0
		for k in ["normal_font_size", "bold_font_size", "italics_font_size", "bold_italics_font_size"]:
			var mk: String = "_orig_rtl_" + str(k)
			if not rtl.has_meta(mk):
				if eff_bonus <= 0:
					continue
				rtl.set_meta(mk, rtl.get_theme_font_size(k))
			var base_sz: int = int(rtl.get_meta(mk))
			var target_sz: int = mini(base_sz + eff_bonus, body_cap) if (eff_bonus > 0 and base_sz >= 8 and base_sz <= 16) else base_sz
			if min_floor > 0:
				target_sz = maxi(target_sz, min_floor)
			if target_sz != rtl.get_theme_font_size(k):
				rtl.add_theme_font_size_override(k, target_sz)
	elif root is Label:
		var lbl := root as Label
		var min_floor_l: int = int(lbl.get_meta("_modal_min_body_px")) + eff_bonus if lbl.has_meta("_modal_min_body_px") else 0
		if not lbl.has_meta("_orig_text_sz"):
			if eff_bonus > 0:
				lbl.set_meta("_orig_text_sz", lbl.get_theme_font_size("font_size"))
		if lbl.has_meta("_orig_text_sz"):
			var base_l: int = int(lbl.get_meta("_orig_text_sz"))
			var target_l: int = mini(base_l + eff_bonus, body_cap) if (eff_bonus > 0 and base_l >= 8 and base_l <= 16) else base_l
			if min_floor_l > 0:
				target_l = maxi(target_l, min_floor_l)
			if target_l != lbl.get_theme_font_size("font_size"):
				lbl.add_theme_font_size_override("font_size", target_l)
		if eff_bonus > 0:
			_guard_horizontal_overflow(lbl)
	elif root is Button:
		var btn := root as Button
		var min_floor_b: int = int(btn.get_meta("_modal_min_btn_px")) + btn_bonus if btn.has_meta("_modal_min_btn_px") else 0
		if not btn.has_meta("_orig_text_sz"):
			if eff_bonus > 0:
				btn.set_meta("_orig_text_sz", btn.get_theme_font_size("font_size"))
		if btn.has_meta("_orig_text_sz"):
			var base_b: int = int(btn.get_meta("_orig_text_sz"))
			var b_add: int = btn_bonus if (btn_bonus > 0 and base_b >= 8 and base_b <= 14) else 0
			var target_b: int = mini(base_b + b_add, btn_cap) if b_add > 0 else base_b
			if min_floor_b > 0:
				target_b = maxi(target_b, min_floor_b)
			if target_b != btn.get_theme_font_size("font_size"):
				btn.add_theme_font_size_override("font_size", target_b)
		if eff_bonus > 0:
			_guard_horizontal_overflow(btn)
	elif root is LineEdit:
		var le := root as LineEdit
		var min_floor_le: int = int(le.get_meta("_modal_min_body_px")) + eff_bonus if le.has_meta("_modal_min_body_px") else 0
		if not le.has_meta("_orig_text_sz"):
			if eff_bonus > 0:
				le.set_meta("_orig_text_sz", le.get_theme_font_size("font_size"))
		if le.has_meta("_orig_text_sz"):
			var base_le: int = int(le.get_meta("_orig_text_sz"))
			var target_le: int = mini(base_le + eff_bonus, body_cap) if (eff_bonus > 0 and base_le >= 8 and base_le <= 16) else base_le
			if min_floor_le > 0:
				target_le = maxi(target_le, min_floor_le)
			if target_le != le.get_theme_font_size("font_size"):
				le.add_theme_font_size_override("font_size", target_le)
	elif root is TextEdit:
		var te := root as TextEdit
		var min_floor_te: int = int(te.get_meta("_modal_min_body_px")) + eff_bonus if te.has_meta("_modal_min_body_px") else 0
		if not te.has_meta("_orig_text_sz"):
			if eff_bonus > 0:
				te.set_meta("_orig_text_sz", te.get_theme_font_size("font_size"))
		if te.has_meta("_orig_text_sz"):
			var base_te: int = int(te.get_meta("_orig_text_sz"))
			var target_te: int = mini(base_te + eff_bonus, body_cap) if (eff_bonus > 0 and base_te >= 8 and base_te <= 16) else base_te
			if min_floor_te > 0:
				target_te = maxi(target_te, min_floor_te)
			if target_te != te.get_theme_font_size("font_size"):
				te.add_theme_font_size_override("font_size", target_te)

	for child in root.get_children():
		apply_global_text_scale(child, eff_bonus)

## Builds a unified Display & Readability settings card (Text Size on all platforms +
## PC Window Resolution & Fullscreen controls on Desktop).
static func build_display_settings_panel(compact: bool = false, on_changed: Callable = Callable(), force_show_pc: bool = false) -> Dictionary:
	var show_pc: bool = force_show_pc or GameData.is_desktop_platform()
	var panel := PanelContainer.new()
	panel.name = "DisplaySettingsPanel"
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	GameData.apply_gba_frame(panel, "", 12 if not compact else 10, 10 if not compact else 8, 0.96)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 7 if not compact else 6)
	panel.add_child(vb)

	var title_lbl := Label.new()
	title_lbl.add_theme_font_size_override("font_size", 14 if not compact else 13)
	title_lbl.add_theme_color_override("font_color", Color("#38BDF8"))
	vb.add_child(title_lbl)

	# --- 1. Text Size Selector (All Platforms: Normal / Grande / Extra) ---
	var txt_hdr := Label.new()
	txt_hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	txt_hdr.add_theme_font_size_override("font_size", 13)
	txt_hdr.add_theme_color_override("font_color", Color("#E2E8F0"))
	vb.add_child(txt_hdr)

	var txt_row := HBoxContainer.new()
	txt_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	txt_row.add_theme_constant_override("separation", 6)
	vb.add_child(txt_row)

	var text_btns: Dictionary = {}
	for t_key in ["normal", "large", "xlarge"]:
		var tb := Button.new()
		tb.name = "BtnTextScale_" + t_key
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size = Vector2(0, 32)
		tb.add_theme_font_size_override("font_size", 12)
		tb.focus_mode = Control.FOCUS_NONE
		tb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var cap_k: String = t_key
		tb.pressed.connect(func():
			GameData.set_text_scale(cap_k, true)
			GameData.play_combat_sfx("hit_normal")
			if on_changed.is_valid():
				on_changed.call()
		)
		txt_row.add_child(tb)
		text_btns[t_key] = tb

	# --- 2. PC Window Size, Maximized & Fullscreen Selector (Desktop only) ---
	var pc_sep: HSeparator = null
	var pc_hdr: Label = null
	var pc_grid: GridContainer = null
	var pc_hint: Label = null
	var pc_btns: Dictionary = {}

	if show_pc:
		pc_sep = HSeparator.new()
		pc_sep.modulate = Color(1, 1, 1, 0.22)
		vb.add_child(pc_sep)

		pc_hdr = Label.new()
		pc_hdr.add_theme_font_size_override("font_size", 13)
		pc_hdr.add_theme_color_override("font_color", Color("#FFE066"))
		vb.add_child(pc_hdr)

		pc_grid = GridContainer.new()
		pc_grid.columns = 2
		pc_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pc_grid.add_theme_constant_override("h_separation", 6)
		pc_grid.add_theme_constant_override("v_separation", 6)
		vb.add_child(pc_grid)

		for p_key in ["compact", "medium", "large", "maximized", "fullscreen"]:
			var pb := Button.new()
			pb.name = "BtnPcWindow_" + p_key
			pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			pb.custom_minimum_size = Vector2(0, 34 if not compact else 32)
			pb.add_theme_font_size_override("font_size", 12)
			pb.focus_mode = Control.FOCUS_NONE
			pb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			var cap_pk: String = p_key
			pb.pressed.connect(func():
				GameData.set_pc_window_mode(cap_pk, true)
				GameData.play_combat_sfx("hit_normal")
				if on_changed.is_valid():
					on_changed.call()
			)
			pc_grid.add_child(pb)
			pc_btns[p_key] = pb

		pc_hint = Label.new()
		pc_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pc_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pc_hint.add_theme_font_size_override("font_size", 12)
		pc_hint.add_theme_color_override("font_color", Color("#94A3B8"))
		vb.add_child(pc_hint)

	var refresh_fn := func() -> void:
		var is_es: bool = GameData.is_spanish()
		GameData.apply_gba_frame(panel, "", 12 if not compact else 10, 10 if not compact else 8, 0.96)
		if show_pc:
			title_lbl.text = "🖥️ PANTALLA Y LECTURA (PC)" if is_es else "🖥️ DISPLAY & READABILITY (PC)"
		else:
			title_lbl.text = "🔤 LECTURA Y TEXTO" if is_es else "🔤 READABILITY & TEXT"
		txt_hdr.text = "🔤 Tamaño de texto:" if is_es else "🔤 Text Size:"

		var cur_ts: String = GameData.settings_text_scale
		for tk in text_btns.keys():
			var tb: Button = text_btns[tk]
			if tk == "normal":
				tb.text = "Normal"
			elif tk == "large":
				tb.text = "Grande (+2)" if is_es else "Large (+2)"
			else:
				tb.text = "Extra (+4)" if is_es else "X-Large (+4)"
			if tk == cur_ts:
				GameData.apply_gba_button_style(tb, Color("#1E7A48"), Color("#4ADE80"))
			else:
				GameData.apply_gba_button_style(tb, Color("#1E293B"), Color("#475569"))

		if show_pc and pc_hdr and is_instance_valid(pc_hdr):
			pc_hdr.text = "📐 Tamaño de Ventana (9:16 estable):" if is_es else "📐 Window Size (Locked 9:16):"
			var presets: Array[Dictionary] = GameData.get_pc_window_presets()
			var cur_pm: String = GameData.settings_pc_window_mode
			for pr in presets:
				var pk: String = str(pr["key"])
				if not pc_btns.has(pk):
					continue
				var pb: Button = pc_btns[pk]
				pb.text = str(pr["es" if is_es else "en"])
				if pk == cur_pm:
					GameData.apply_gba_button_style(pb, Color("#245E8A"), Color("#60B8F8"))
				else:
					GameData.apply_gba_button_style(pb, Color("#1E293B"), Color("#475569"))
			if pc_hint and is_instance_valid(pc_hint):
				var w_sz := DisplayServer.window_get_size() if DisplayServer.get_name() != "headless" else Vector2i(540, 960)
				if is_es:
					pc_hint.text = "Ventana actual: %dx%d • Usa Maximizada o Pantalla Completa (F11 / Alt+Enter) para el tamaño máximo en tu monitor." % [w_sz.x, w_sz.y]
				else:
					pc_hint.text = "Current window: %dx%d • Use Maximized or Fullscreen (F11 / Alt+Enter) for maximum size on your monitor." % [w_sz.x, w_sz.y]

	refresh_fn.call()
	return {"root": panel, "refresh": refresh_fn}

## Attaches automatic readability enforcement to a modal whenever it opens (and immediately once).
static func attach_auto_readability(modal: Control, min_body_px: int = 13, min_btn_px: int = 12) -> void:
	if modal == null or not is_instance_valid(modal):
		return
	enforce_modal_readability(modal, min_body_px, min_btn_px)
	if not modal.has_meta("_readability_hooked"):
		modal.set_meta("_readability_hooked", true)
		modal.visibility_changed.connect(func():
			if is_instance_valid(modal) and modal.visible:
				modal.call_deferred("set_meta", "_readability_pass_ts", Time.get_ticks_msec())
				Callable(UIStyle, "enforce_modal_readability").call_deferred(modal, min_body_px, min_btn_px)
		)
