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
		b.custom_minimum_size = Vector2(0, 42)
		b.add_theme_font_size_override("font_size", 12)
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

## Enforces a consistent, comfortable mobile typography floor across any modal subtree
## while preserving miniature TCG card frames (AssembledCard) untouched.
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

	if root is RichTextLabel:
		var rtl := root as RichTextLabel
		for k in ["normal_font_size", "bold_font_size", "italics_font_size", "bold_italics_font_size"]:
			var cur_sz: int = rtl.get_theme_font_size(k)
			if cur_sz < min_body_px:
				rtl.add_theme_font_size_override(k, min_body_px)
		if rtl.get_theme_constant("line_separation") < 3:
			rtl.add_theme_constant_override("line_separation", 3)
	elif root is Label:
		var lbl := root as Label
		var cur_l: int = lbl.get_theme_font_size("font_size")
		if cur_l < min_body_px:
			lbl.add_theme_font_size_override("font_size", min_body_px)
	elif root is Button:
		var btn := root as Button
		var cur_b: int = btn.get_theme_font_size("font_size")
		if cur_b < min_btn_px:
			btn.add_theme_font_size_override("font_size", min_btn_px)
	elif root is LineEdit:
		var le := root as LineEdit
		var cur_le: int = le.get_theme_font_size("font_size")
		if cur_le < min_body_px:
			le.add_theme_font_size_override("font_size", min_body_px)
	elif root is TextEdit:
		var te := root as TextEdit
		var cur_te: int = te.get_theme_font_size("font_size")
		if cur_te < min_body_px:
			te.add_theme_font_size_override("font_size", min_body_px)

	for child in root.get_children():
		enforce_modal_readability(child, min_body_px, min_btn_px)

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
