class_name OpenRoomsUI
extends Control

## Full-screen GBA Active Rooms Browser ("Salas Abiertas / Open Rooms").
## Lists all live PvP 1v1, Co-op 2v2, and 8-Player Tourney rooms with room code,
## owner alias, mode, player count, privacy padlock (🔒), and 1-tap Join / Invite Accept.

const _UIStyle = preload("res://scripts/ui_style.gd")

signal request_join_room(room_info: Dictionary)
signal request_close

var _active_filter: String = "ALL" # "ALL", "PVP", "COOP", "TOURNEY"
var _all_rooms: Array = []
var _loading: bool = false

var _title_lbl: Label
var _subtitle_lbl: Label
var _count_lbl: Label
var _filter_btns: Dictionary = {}
var _list_vbox: VBoxContainer
var _refresh_btn: Button

func _ready() -> void:
	name = "OpenRoomsModal"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 52
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()

func open_modal() -> void:
	visible = true
	_refresh_labels()
	refresh_rooms()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.03, 0.05, 0.09, 0.90)
	add_child(bg)

	var outer := MarginContainer.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("margin_left", 14)
	outer.add_theme_constant_override("margin_right", 14)
	outer.add_theme_constant_override("margin_top", 22)
	outer.add_theme_constant_override("margin_bottom", 22)
	add_child(outer)

	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if GameData:
		GameData.apply_gba_frame(panel, "", 12, 12, 0.97)
	outer.add_child(panel)

	var root_vb := VBoxContainer.new()
	root_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vb.add_theme_constant_override("separation", 8)
	panel.add_child(root_vb)

	# Header
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 6)
	root_vb.add_child(hdr)

	var hdr_left := VBoxContainer.new()
	hdr_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_left.add_theme_constant_override("separation", 2)
	hdr.add_child(hdr_left)

	_title_lbl = Label.new()
	_title_lbl.add_theme_font_size_override("font_size", 16)
	_title_lbl.add_theme_color_override("font_color", Color("#38BDF8"))
	hdr_left.add_child(_title_lbl)

	_subtitle_lbl = Label.new()
	_subtitle_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle_lbl.add_theme_font_size_override("font_size", 10)
	_subtitle_lbl.add_theme_color_override("font_color", Color("#94A3B8"))
	hdr_left.add_child(_subtitle_lbl)

	_refresh_btn = Button.new()
	_refresh_btn.name = "BtnRefreshOpenRooms"
	_refresh_btn.custom_minimum_size = Vector2(36, 32)
	_refresh_btn.add_theme_font_size_override("font_size", 13)
	_refresh_btn.text = "🔄"
	_refresh_btn.focus_mode = Control.FOCUS_NONE
	if GameData:
		GameData.apply_gba_button_style(_refresh_btn, Color("#1D5E8A"), Color("#60B8F8"))
	_refresh_btn.pressed.connect(refresh_rooms)
	hdr.add_child(_refresh_btn)

	var btn_close := Button.new()
	btn_close.name = "BtnCloseOpenRooms"
	btn_close.custom_minimum_size = Vector2(34, 32)
	btn_close.add_theme_font_size_override("font_size", 13)
	btn_close.text = "✕"
	btn_close.focus_mode = Control.FOCUS_NONE
	if GameData:
		GameData.apply_gba_button_style(btn_close, Color("#882828"), Color("#F47878"))
	btn_close.pressed.connect(func():
		visible = false
		request_close.emit()
	)
	hdr.add_child(btn_close)

	# Filter Row
	var filter_row := HBoxContainer.new()
	filter_row.add_theme_constant_override("separation", 5)
	root_vb.add_child(filter_row)

	for fk in ["ALL", "PVP", "COOP", "TOURNEY"]:
		var fb := Button.new()
		fb.name = "Filter_" + fk
		fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fb.custom_minimum_size = Vector2(0, 30)
		fb.add_theme_font_size_override("font_size", 10)
		fb.clip_text = true
		fb.focus_mode = Control.FOCUS_NONE
		var fk_snap: String = fk
		fb.pressed.connect(func():
			_active_filter = fk_snap
			_update_filter_styles()
			_render_rooms()
		)
		filter_row.add_child(fb)
		_filter_btns[fk] = fb

	_count_lbl = Label.new()
	_count_lbl.add_theme_font_size_override("font_size", 11)
	_count_lbl.add_theme_color_override("font_color", Color("#CBD5E1"))
	root_vb.add_child(_count_lbl)

	# Scrollable Rooms List
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vb.add_child(scroll)

	_list_vbox = VBoxContainer.new()
	_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(_list_vbox)

	# Legend Footer
	var legend := Label.new()
	legend.name = "OpenRoomsLegend"
	legend.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	legend.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	legend.add_theme_font_size_override("font_size", 10)
	legend.add_theme_color_override("font_color", Color("#94A3B8"))
	root_vb.add_child(legend)

	_refresh_labels()

func _refresh_labels() -> void:
	var is_es: bool = GameData.is_spanish() if GameData else false
	_title_lbl.text = "📡 SALAS ABIERTAS" if is_es else "📡 OPEN ROOMS"
	_subtitle_lbl.text = "Explora salas activas de PvP, Co-op 2v2 y Torneos en tiempo real" if is_es else "Browse live PvP, Co-op 2v2, and Tourney rooms in real time"
	var legend: Label = find_child("OpenRoomsLegend", true, false)
	if legend:
		legend.text = "🌐 Pública: acceso libre  •  🔒 Privada: solo con invitación" if is_es else "🌐 Public: open access  •  🔒 Private: invite only"
	_update_filter_styles()

func _update_filter_styles() -> void:
	var is_es: bool = GameData.is_spanish() if GameData else false
	var labels := {
		"ALL": "Todas" if is_es else "All",
		"PVP": "⚔️ PvP",
		"COOP": "🤝 Co-op",
		"TOURNEY": "🏆 Torneo" if is_es else "🏆 Tourney"
	}
	for fk in _filter_btns.keys():
		var btn: Button = _filter_btns[fk]
		btn.text = str(labels.get(fk, fk))
		var active = (_active_filter == fk)
		if GameData:
			GameData.apply_gba_button_style(btn, Color("#1D5E8A") if active else Color("#162032"), Color("#38BDF8") if active else Color("#334155"))

func refresh_rooms() -> void:
	if _loading or OnlineManager == null:
		return
	_loading = true
	if is_instance_valid(_refresh_btn):
		_refresh_btn.disabled = true
	_render_loading()
	OnlineManager.fetch_all_active_rooms(func(ok: bool, rooms: Array):
		_loading = false
		if is_instance_valid(_refresh_btn):
			_refresh_btn.disabled = false
		if not is_instance_valid(self):
			return
		_all_rooms = rooms if ok else []
		_render_rooms(not ok)
	)

func set_rooms_for_preview(rooms_list: Array) -> void:
	_all_rooms = rooms_list.duplicate(true)
	_refresh_labels()
	_render_rooms(false)

func _render_loading() -> void:
	for c in _list_vbox.get_children():
		c.queue_free()
	var is_es: bool = GameData.is_spanish() if GameData else false
	_count_lbl.text = "⏳ Buscando salas activas..." if is_es else "⏳ Searching active rooms..."
	var lbl := Label.new()
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", Color("#94A3B8"))
	lbl.text = "⏳ Cargando salas en Google Cloud..." if is_es else "⏳ Loading live rooms from Google Cloud..."
	_list_vbox.add_child(lbl)

func _render_rooms(had_error: bool = false) -> void:
	for c in _list_vbox.get_children():
		c.queue_free()
	var is_es: bool = GameData.is_spanish() if GameData else false

	if had_error:
		_count_lbl.text = "⚠️ Error de conexión" if is_es else "⚠️ Connection error"
		var err_l := Label.new()
		err_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		err_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		err_l.add_theme_font_size_override("font_size", 12)
		err_l.add_theme_color_override("font_color", Color("#FCA5A5"))
		err_l.text = "No se pudieron cargar las salas. Revisa tu conexión y toca 🔄." if is_es else "Could not load rooms. Check your connection and tap 🔄."
		_list_vbox.add_child(err_l)
		return

	var filtered: Array = []
	for r in _all_rooms:
		if typeof(r) != TYPE_DICTIONARY:
			continue
		if _active_filter != "ALL" and str(r.get("room_type", "")) != _active_filter:
			continue
		filtered.append(r)

	_count_lbl.text = ("Salas activas encontradas: %d" if is_es else "Active rooms found: %d") % filtered.size()

	if filtered.is_empty():
		var empty_panel := PanelContainer.new()
		empty_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		empty_panel.add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.07, 0.10, 0.16, 0.92), Color("#334155"), 8, 1, 14, 18))
		_list_vbox.add_child(empty_panel)

		var empty_l := Label.new()
		empty_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_l.add_theme_font_size_override("font_size", 12)
		empty_l.add_theme_color_override("font_color", Color("#94A3B8"))
		empty_l.text = "No hay salas activas en esta categoría ahora.\n¡Crea una desde Online Battle para que aparezca aquí!" if is_es else "No active rooms in this category right now.\nCreate one in Online Battle so players can see it here!"
		empty_panel.add_child(empty_l)
		return

	for room in filtered:
		_list_vbox.add_child(_build_room_card(room, is_es))
	_UIStyle.enforce_modal_readability(self, 13, 12)

func _build_room_card(room: Dictionary, is_es: bool) -> PanelContainer:
	var r_type: String = str(room.get("room_type", "PVP"))
	var r_code: String = str(room.get("code", "----"))
	var host_name: String = str(room.get("host_name", "Host"))
	var is_priv: bool = bool(room.get("is_private", false))
	var is_mine: bool = bool(room.get("is_mine", false))
	var is_inv: bool = bool(room.get("is_invited_me", false))
	var is_kicked: bool = bool(room.get("is_kicked_me", false))
	var can_join: bool = bool(room.get("can_join", false))
	var has_slot: bool = bool(room.get("has_open_slot", false))
	var p_cnt: int = int(room.get("players_count", 1))
	var max_p: int = int(room.get("max_players", 2))
	var mode_lbl_txt: String = str(room.get("mode_label_es" if is_es else "mode_label_en", r_type))

	var border_col: Color = Color("#38BDF8")
	if is_inv:
		border_col = Color("#4ADE80")
	elif is_priv:
		border_col = Color("#F59E0B")
	elif r_type == "COOP":
		border_col = Color("#A855F7")
	elif r_type == "TOURNEY":
		border_col = Color("#FACC15")

	var card := PanelContainer.new()
	card.name = "RoomCard_" + r_code
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.08, 0.12, 0.20, 0.96), border_col, 8, 2 if is_inv else 1, 10, 8))

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 5)
	card.add_child(vb)

	# Row 1: Mode + Player Capacity Pill (👥 X/Y) + Privacy Lock Badge
	var r1 := HBoxContainer.new()
	r1.add_theme_constant_override("separation", 6)
	vb.add_child(r1)

	var mode_l := Label.new()
	mode_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mode_l.clip_text = true
	mode_l.text = mode_lbl_txt
	mode_l.add_theme_font_size_override("font_size", 12)
	mode_l.add_theme_color_override("font_color", border_col.lightened(0.20))
	r1.add_child(mode_l)

	var is_full: bool = (p_cnt >= max_p) or (not has_slot)
	var slots_col: Color = Color("#F87171") if is_full else (Color("#FBBF24") if (max_p > 2 and p_cnt >= max_p - 1) else Color("#4ADE80"))
	var slots_pill := PanelContainer.new()
	slots_pill.name = "SlotsPill_" + r_code
	slots_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slots_pill.add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.05, 0.08, 0.14, 0.96), slots_col.darkened(0.15), 6, 1, 6, 2))
	var slots_lbl := Label.new()
	slots_lbl.name = "SlotsLbl_" + r_code
	slots_lbl.text = "👥 %d/%d" % [p_cnt, max_p]
	slots_lbl.add_theme_font_size_override("font_size", 11)
	slots_lbl.add_theme_color_override("font_color", slots_col)
	slots_pill.add_child(slots_lbl)
	r1.add_child(slots_pill)

	var priv_lbl := Label.new()
	priv_lbl.add_theme_font_size_override("font_size", 10)
	if is_priv:
		priv_lbl.text = "🔒 Privada" if is_es else "🔒 Private"
		priv_lbl.add_theme_color_override("font_color", Color("#FCD34D"))
	else:
		priv_lbl.text = "🌐 Pública" if is_es else "🌐 Public"
		priv_lbl.add_theme_color_override("font_color", Color("#86EFAC"))
	r1.add_child(priv_lbl)

	# Row 2: Code + Host Alias + Status + Action Button
	var r2 := HBoxContainer.new()
	r2.add_theme_constant_override("separation", 8)
	vb.add_child(r2)

	var info_vb := VBoxContainer.new()
	info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vb.add_theme_constant_override("separation", 2)
	r2.add_child(info_vb)

	var code_host := Label.new()
	code_host.clip_text = true
	code_host.text = ("🔑 #%s  •  👤 %s" % [r_code, host_name])
	code_host.add_theme_font_size_override("font_size", 12)
	code_host.add_theme_color_override("font_color", Color.WHITE)
	info_vb.add_child(code_host)

	var sub_stat := Label.new()
	sub_stat.clip_text = true
	sub_stat.add_theme_font_size_override("font_size", 10)
	var st_txt := ""
	if not has_slot:
		st_txt = "⚔️ En curso / Llena" if is_es else "⚔️ In Progress / Full"
		sub_stat.add_theme_color_override("font_color", Color("#94A3B8"))
	elif is_inv:
		st_txt = "📩 ¡Estás invitado!" if is_es else "📩 You're invited!"
		sub_stat.add_theme_color_override("font_color", Color("#4ADE80"))
	else:
		st_txt = "🟢 Esperando jugadores" if is_es else "🟢 Waiting for players"
		sub_stat.add_theme_color_override("font_color", Color("#93C5FD"))
	sub_stat.text = st_txt
	info_vb.add_child(sub_stat)

	var act_btn := Button.new()
	act_btn.name = "BtnAction_" + r_code
	act_btn.custom_minimum_size = Vector2(114, 34)
	act_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	act_btn.add_theme_font_size_override("font_size", 11)
	act_btn.focus_mode = Control.FOCUS_NONE

	if is_mine:
		act_btn.disabled = true
		act_btn.text = "🏠 Tu Sala" if is_es else "🏠 Your Room"
		if GameData:
			GameData.apply_gba_button_style(act_btn, Color("#334155"), Color("#64748B"))
	elif is_kicked:
		act_btn.disabled = true
		act_btn.text = "👢 Expulsado" if is_es else "👢 Kicked"
		if GameData:
			GameData.apply_gba_button_style(act_btn, Color("#7F1D1D"), Color("#F87171"))
	elif is_priv and is_inv and has_slot:
		act_btn.disabled = false
		act_btn.text = "📩 Aceptar" if is_es else "📩 Accept"
		if GameData:
			GameData.apply_gba_button_style(act_btn, Color("#15803D"), Color("#4ADE80"))
		var snap_room = room.duplicate(true)
		act_btn.pressed.connect(func():
			visible = false
			request_join_room.emit(snap_room)
		)
	elif is_priv and not is_inv:
		act_btn.disabled = true
		act_btn.text = "🔒 Privada" if is_es else "🔒 Locked"
		if GameData:
			GameData.apply_gba_button_style(act_btn, Color("#451A03"), Color("#B45309"))
	elif can_join:
		act_btn.disabled = false
		act_btn.text = "▶ Unirse" if is_es else "▶ Join"
		if GameData:
			GameData.apply_gba_button_style(act_btn, Color("#1D6E46"), Color("#6EE7B7"))
		var snap_room2 = room.duplicate(true)
		act_btn.pressed.connect(func():
			visible = false
			request_join_room.emit(snap_room2)
		)
	else:
		act_btn.disabled = true
		act_btn.text = "⚔️ En curso" if is_es else "⚔️ Busy"
		if GameData:
			GameData.apply_gba_button_style(act_btn, Color("#1E293B"), Color("#475569"))

	r2.add_child(act_btn)
	return card
