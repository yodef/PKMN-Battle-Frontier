class_name CoopCampUI
extends Control

## Self-contained Online Co-op 2v2 Lobby & Shared Camp UI.
## Supports Team Rocket Raid (6 battles) and Duo League (9 battles),
## 2-Pokémon team selection (no Legendaries), 3-item personal bag cap,
## in-camp shop/heal/evolution, and synchronized Dual-Ready battle launch.

const _CoopData = preload("res://scripts/coop_campaign_data.gd")
const _UIStyle = preload("res://scripts/ui_style.gd")
const _TrackScript = preload("res://scripts/campaign_track_diagram.gd")
const _RoomChatUIScript = preload("res://scripts/room_chat_ui.gd")

signal request_team_edit
signal request_close

var selected_adv_id: String = "team_rocket"
var _my_ready: bool = false
var _launching_battle: bool = false
var _create_is_private: bool = false
var _privacy_sel: Dictionary = {}
var _room_chat: PanelContainer = null

# UI nodes
var _panel: PanelContainer
var _title_lbl: Label
var _status_lbl: Label
var _lobby_box: VBoxContainer
var _camp_box: VBoxContainer
var _code_input: LineEdit
var _adv_rocket_btn: Button
var _adv_duo_btn: Button
var _camp_code_lbl: Label
var _camp_track: Control
var _camp_next_lbl: RichTextLabel
var _my_team_box: VBoxContainer
var _partner_team_box: VBoxContainer
var _bag_lbl: Label
var _shop_row: HBoxContainer
var _btn_ready: Button
var _adv_banner_tex: TextureRect

func _ready() -> void:
	name = "OnlineCoopModal"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 55
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	_connect_online_signals()
	refresh_ui()

func _exit_tree() -> void:
	_disconnect_online_signals()

func _connect_online_signals() -> void:
	if not OnlineManager.coop_state_updated.is_connected(_on_coop_state_updated):
		OnlineManager.coop_state_updated.connect(_on_coop_state_updated)
	if not OnlineManager.coop_battle_launch.is_connected(_on_coop_battle_launch):
		OnlineManager.coop_battle_launch.connect(_on_coop_battle_launch)
	if not OnlineManager.coop_partner_left.is_connected(_on_coop_partner_left):
		OnlineManager.coop_partner_left.connect(_on_coop_partner_left)
	if not OnlineManager.coop_error.is_connected(_on_coop_error):
		OnlineManager.coop_error.connect(_on_coop_error)
	if not OnlineManager.kicked_from_room.is_connected(_on_kicked_from_room):
		OnlineManager.kicked_from_room.connect(_on_kicked_from_room)

func _disconnect_online_signals() -> void:
	if OnlineManager.coop_state_updated.is_connected(_on_coop_state_updated):
		OnlineManager.coop_state_updated.disconnect(_on_coop_state_updated)
	if OnlineManager.coop_battle_launch.is_connected(_on_coop_battle_launch):
		OnlineManager.coop_battle_launch.disconnect(_on_coop_battle_launch)
	if OnlineManager.coop_partner_left.is_connected(_on_coop_partner_left):
		OnlineManager.coop_partner_left.disconnect(_on_coop_partner_left)
	if OnlineManager.coop_error.is_connected(_on_coop_error):
		OnlineManager.coop_error.disconnect(_on_coop_error)
	if OnlineManager.kicked_from_room.is_connected(_on_kicked_from_room):
		OnlineManager.kicked_from_room.disconnect(_on_kicked_from_room)

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.03, 0.05, 0.09, 0.90)
	add_child(bg)

	var outer := MarginContainer.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("margin_left", 14)
	outer.add_theme_constant_override("margin_right", 14)
	outer.add_theme_constant_override("margin_top", 20)
	outer.add_theme_constant_override("margin_bottom", 20)
	add_child(outer)

	_panel = PanelContainer.new()
	_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	GameData.apply_gba_frame(_panel, "", 14, 12, 0.96)
	outer.add_child(_panel)

	var root_vb := VBoxContainer.new()
	root_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vb.add_theme_constant_override("separation", 8)
	_panel.add_child(root_vb)

	# Header
	var hdr := HBoxContainer.new()
	root_vb.add_child(hdr)
	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.add_theme_font_size_override("font_size", 16)
	_title_lbl.add_theme_color_override("font_color", Color("#FACC15"))
	hdr.add_child(_title_lbl)

	var btn_x := Button.new()
	btn_x.text = "✖"
	btn_x.custom_minimum_size = Vector2(32, 28)
	GameData.apply_gba_button_style(btn_x, Color("#882828"), Color("#F47878"))
	btn_x.pressed.connect(_on_leave_pressed)
	hdr.add_child(btn_x)

	# Thematic Campaign Art Banner (Stadium / Adventure)
	var banner_frame := PanelContainer.new()
	banner_frame.custom_minimum_size = Vector2(0, 76)
	banner_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	banner_frame.clip_contents = true
	banner_frame.add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.04, 0.06, 0.10, 1.0), Color("#38BDF8"), 6, 1, 0, 0))
	root_vb.add_child(banner_frame)

	_adv_banner_tex = TextureRect.new()
	_adv_banner_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_adv_banner_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_adv_banner_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/ui/campaign/preview_adventure.jpg"):
		_adv_banner_tex.texture = load("res://assets/ui/campaign/preview_adventure.jpg")
	banner_frame.add_child(_adv_banner_tex)

	_status_lbl = Label.new()
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.add_theme_font_size_override("font_size", 11)
	_status_lbl.add_theme_color_override("font_color", Color("#93C5FD"))
	root_vb.add_child(_status_lbl)

	# Scroll body
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 420)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vb.add_child(scroll)

	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 8)
	scroll.add_child(body)

	# === LOBBY BOX (Before creating/joining room) ===
	_lobby_box = VBoxContainer.new()
	_lobby_box.add_theme_constant_override("separation", 10)
	body.add_child(_lobby_box)

	var adv_hdr := Label.new()
	adv_hdr.name = "AdvHdr"
	adv_hdr.add_theme_font_size_override("font_size", 13)
	adv_hdr.add_theme_color_override("font_color", Color("#FDE047"))
	_lobby_box.add_child(adv_hdr)

	_adv_rocket_btn = Button.new()
	_adv_rocket_btn.custom_minimum_size = Vector2(0, 62)
	_adv_rocket_btn.add_theme_font_size_override("font_size", 12)
	_adv_rocket_btn.pressed.connect(func():
		selected_adv_id = "team_rocket"
		refresh_ui()
	)
	_lobby_box.add_child(_adv_rocket_btn)

	_adv_duo_btn = Button.new()
	_adv_duo_btn.custom_minimum_size = Vector2(0, 62)
	_adv_duo_btn.add_theme_font_size_override("font_size", 12)
	_adv_duo_btn.pressed.connect(func():
		selected_adv_id = "duo_league"
		refresh_ui()
	)
	_lobby_box.add_child(_adv_duo_btn)

	var diff_res = _UIStyle.build_difficulty_selector(false)
	var diff_node: Control = diff_res["root"]
	diff_node.name = "CoopLobbyDiffSelector"
	set_meta("lobby_diff_refresh", diff_res["refresh"])
	_lobby_box.add_child(diff_node)

	var btn_edit_team := Button.new()
	btn_edit_team.name = "BtnEditTeam"
	btn_edit_team.custom_minimum_size = Vector2(0, 38)
	btn_edit_team.add_theme_font_size_override("font_size", 12)
	GameData.apply_gba_button_style(btn_edit_team, Color("#245E8A"), Color("#60B8F8"))
	btn_edit_team.pressed.connect(func():
		request_team_edit.emit()
	)
	_lobby_box.add_child(btn_edit_team)

	_privacy_sel = _RoomChatUIScript.build_privacy_selector(false, func(priv: bool):
		_create_is_private = priv
	)
	_lobby_box.add_child(_privacy_sel["root"])

	var btn_create := Button.new()
	btn_create.name = "BtnCreateCoop"
	btn_create.custom_minimum_size = Vector2(0, 44)
	btn_create.add_theme_font_size_override("font_size", 14)
	GameData.apply_gba_button_style(btn_create, Color("#24884E"), Color("#78F0A8"))
	btn_create.pressed.connect(_on_create_room_pressed)
	_lobby_box.add_child(btn_create)

	var join_panel := PanelContainer.new()
	join_panel.add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.09, 0.13, 0.21, 0.95), Color("#334155"), 8, 1, 10, 8))
	_lobby_box.add_child(join_panel)
	var join_vb := VBoxContainer.new()
	join_vb.add_theme_constant_override("separation", 6)
	join_panel.add_child(join_vb)
	var join_lbl := Label.new()
	join_lbl.name = "JoinLbl"
	join_lbl.add_theme_font_size_override("font_size", 12)
	join_lbl.add_theme_color_override("font_color", Color("#CBD5E1"))
	join_vb.add_child(join_lbl)

	var join_row := HBoxContainer.new()
	join_row.add_theme_constant_override("separation", 6)
	join_vb.add_child(join_row)
	_code_input = LineEdit.new()
	_code_input.placeholder_text = "XXXX"
	_code_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_code_input.custom_minimum_size = Vector2(0, 36)
	join_row.add_child(_code_input)

	var btn_join := Button.new()
	btn_join.name = "BtnJoinCoop"
	btn_join.custom_minimum_size = Vector2(120, 36)
	btn_join.add_theme_font_size_override("font_size", 12)
	GameData.apply_gba_button_style(btn_join, Color("#245E8A"), Color("#60B8F8"))
	btn_join.pressed.connect(_on_join_room_pressed)
	join_row.add_child(btn_join)

	# === SHARED CO-OP CAMP BOX ===
	_camp_box = VBoxContainer.new()
	_camp_box.add_theme_constant_override("separation", 8)
	_camp_box.visible = false
	body.add_child(_camp_box)

	var code_row := HBoxContainer.new()
	code_row.add_theme_constant_override("separation", 6)
	_camp_box.add_child(code_row)
	_camp_code_lbl = Label.new()
	_camp_code_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_camp_code_lbl.add_theme_font_size_override("font_size", 13)
	_camp_code_lbl.add_theme_color_override("font_color", Color("#FACC15"))
	code_row.add_child(_camp_code_lbl)

	var btn_copy := Button.new()
	btn_copy.name = "BtnCopyCode"
	btn_copy.text = "📋"
	btn_copy.custom_minimum_size = Vector2(74, 28)
	btn_copy.add_theme_font_size_override("font_size", 11)
	_UIStyle.apply_button(btn_copy, Color("#1E293B"), Color("#38BDF8"), 6, 1)
	btn_copy.pressed.connect(func():
		DisplayServer.clipboard_set(OnlineManager.coop_code)
		_status_lbl.text = GameData.tr_text("Code copied: %s" % OnlineManager.coop_code, "Código copiado: %s" % OnlineManager.coop_code)
	)
	code_row.add_child(btn_copy)

	_camp_track = _TrackScript.new()
	_camp_box.add_child(_camp_track)

	var camp_diff_lbl := Label.new()
	camp_diff_lbl.name = "CoopCampDiffLbl"
	camp_diff_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	camp_diff_lbl.add_theme_font_size_override("font_size", 11)
	_camp_box.add_child(camp_diff_lbl)

	var next_panel := PanelContainer.new()
	next_panel.add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.11, 0.08, 0.16, 0.96), Color("#A855F7"), 8, 1, 8, 6))
	_camp_box.add_child(next_panel)
	_camp_next_lbl = RichTextLabel.new()
	_camp_next_lbl.bbcode_enabled = true
	_camp_next_lbl.fit_content = true
	_camp_next_lbl.add_theme_font_size_override("normal_font_size", 11)
	next_panel.add_child(_camp_next_lbl)

	# My Team Panel
	var my_panel := PanelContainer.new()
	my_panel.add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.08, 0.13, 0.19, 0.96), Color("#22C55E"), 8, 1, 8, 6))
	_camp_box.add_child(my_panel)
	_my_team_box = VBoxContainer.new()
	_my_team_box.add_theme_constant_override("separation", 5)
	my_panel.add_child(_my_team_box)

	# Partner Team Panel
	var part_panel := PanelContainer.new()
	part_panel.add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.09, 0.11, 0.18, 0.96), Color("#38BDF8"), 8, 1, 8, 6))
	_camp_box.add_child(part_panel)
	_partner_team_box = VBoxContainer.new()
	_partner_team_box.add_theme_constant_override("separation", 5)
	part_panel.add_child(_partner_team_box)

	# Mini Camp Shop & Bag (MAX 3 ITEMS!)
	var shop_panel := PanelContainer.new()
	shop_panel.add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.10, 0.12, 0.16, 0.96), Color("#F59E0B"), 8, 1, 8, 6))
	_camp_box.add_child(shop_panel)
	var shop_vb := VBoxContainer.new()
	shop_vb.add_theme_constant_override("separation", 5)
	shop_panel.add_child(shop_vb)
	_bag_lbl = Label.new()
	_bag_lbl.add_theme_font_size_override("font_size", 11)
	_bag_lbl.add_theme_color_override("font_color", Color("#FDE047"))
	shop_vb.add_child(_bag_lbl)
	_shop_row = HBoxContainer.new()
	_shop_row.add_theme_constant_override("separation", 5)
	shop_vb.add_child(_shop_row)

	# In-Room Chat + Host Moderation (Kick/Mute/Invite)
	_room_chat = _RoomChatUIScript.new()
	_room_chat.name = "CoopRoomChatUI"
	_camp_box.add_child(_room_chat)
	_room_chat.configure("COOP")

	# Bottom Ready Button
	_btn_ready = Button.new()
	_btn_ready.custom_minimum_size = Vector2(0, 44)
	_btn_ready.add_theme_font_size_override("font_size", 14)
	_btn_ready.pressed.connect(_on_toggle_ready_pressed)
	_camp_box.add_child(_btn_ready)

func refresh_ui() -> void:
	if str(OnlineManager.coop_state.get("status", "")) != "COOP_BATTLE":
		_launching_battle = false
	var is_es = GameData.is_spanish()
	var in_room = OnlineManager.is_in_coop and not OnlineManager.coop_code.is_empty()
	_lobby_box.visible = not in_room
	_camp_box.visible = in_room

	_title_lbl.text = "🤝 CO-OP 2v2 CAMPAIGNS" if not is_es else "🤝 CAMPAÑAS CO-OP 2v2"
	var active_adv = GameData.coop_adventure_id if in_room else selected_adv_id
	var adv_meta = _CoopData.ADVENTURES.get(active_adv, _CoopData.ADVENTURES["team_rocket"])
	var b_img = str(adv_meta.get("preview_img", "res://assets/ui/campaign/preview_adventure.jpg"))
	if _adv_banner_tex and ResourceLoader.exists(b_img):
		_adv_banner_tex.texture = load(b_img)

	if not in_room:
		var l_ref = get_meta("lobby_diff_refresh", Callable())
		if l_ref is Callable and l_ref.is_valid():
			l_ref.call()
		if _privacy_sel.has("refresh") and _privacy_sel["refresh"] is Callable:
			_privacy_sel["refresh"].call()
		var team_names: Array[String] = []
		for p in GameData.coop_my_team_state:
			var p_nm = str(p.get("name", "PKMN"))
			var t_nm = GameData.get_target_evo_display_name(p)
			team_names.append(("%s➜%s" % [p_nm, t_nm]) if t_nm != "" else p_nm)
		var team_str = ", ".join(team_names) if not team_names.is_empty() else ("(Sin equipo)" if is_es else "(No team)")
		_status_lbl.text = ("Tu equipo actual: %s  |  Sin Legendarios  |  Mochila compartida (topes por objeto)" if is_es else "Your team: %s  |  No Legendaries  |  Shared team bag (per-item caps)") % team_str

		var adv_hdr = _lobby_box.find_child("AdvHdr", true, false) as Label
		if adv_hdr:
			adv_hdr.text = "1. Elige la Aventura Cooperativa:" if is_es else "1. Choose Co-op Adventure:"

		var r_info = _CoopData.ADVENTURES["team_rocket"]
		var d_info = _CoopData.ADVENTURES["duo_league"]
		_adv_rocket_btn.text = ("🚀 %s\n%s" % [r_info["title_es" if is_es else "title_en"], r_info["subtitle_es" if is_es else "subtitle_en"]])
		_adv_duo_btn.text = ("🏆 %s\n%s" % [d_info["title_es" if is_es else "title_en"], d_info["subtitle_es" if is_es else "subtitle_en"]])
		_UIStyle.apply_button(_adv_rocket_btn, Color("#450A0A") if selected_adv_id == "team_rocket" else Color("#1E293B"), Color("#F87171") if selected_adv_id == "team_rocket" else Color("#475569"), 8, 2 if selected_adv_id == "team_rocket" else 1)
		_UIStyle.apply_button(_adv_duo_btn, Color("#451A03") if selected_adv_id == "duo_league" else Color("#1E293B"), Color("#FBBF24") if selected_adv_id == "duo_league" else Color("#475569"), 8, 2 if selected_adv_id == "duo_league" else 1)

		var btn_edit = _lobby_box.find_child("BtnEditTeam", true, false) as Button
		if btn_edit:
			btn_edit.text = "✏️ Cambiar mi Equipo (3 PKMN sin Legendarios)" if is_es else "✏️ Change My Team (3 PKMN, No Legendaries)"
		var btn_cr = _lobby_box.find_child("BtnCreateCoop", true, false) as Button
		if btn_cr:
			btn_cr.text = "🏠 CREAR SALA CO-OP" if is_es else "🏠 CREATE CO-OP ROOM"
		var j_lbl = _lobby_box.find_child("JoinLbl", true, false) as Label
		if j_lbl:
			j_lbl.text = "O únete a la sala de tu amigo por código:" if is_es else "Or join your friend's Co-op room by code:"
		var btn_jn = _lobby_box.find_child("BtnJoinCoop", true, false) as Button
		if btn_jn:
			btn_jn.text = "🤝 Unirse" if is_es else "🤝 Join"
	else:
		_refresh_camp_ui()

func _refresh_camp_ui() -> void:
	var is_es = GameData.is_spanish()
	var st = OnlineManager.coop_state
	var adv_id = GameData.coop_adventure_id
	var adv = _CoopData.ADVENTURES.get(adv_id, _CoopData.ADVENTURES["team_rocket"])
	var total_m = _CoopData.get_total_matches(adv_id)
	var cur_m = GameData.coop_match_number
	var completed = (cur_m > total_m) or str(st.get("status", "")) == "COOP_VICTORY"

	_camp_code_lbl.text = "🔑 %s: %s  •  %s" % [
		"Sala" if is_es else "Room",
		OnlineManager.coop_code,
		adv["title_es" if is_es else "title_en"]
	]
	if _camp_track and _camp_track.has_method("set_campaign_progress"):
		_camp_track.set_campaign_progress(total_m, min(cur_m, total_m), completed, adv_id == "team_rocket")

	var camp_diff_lbl = _camp_box.find_child("CoopCampDiffLbl", true, false) as Label
	if camp_diff_lbl:
		var r_diff = GameData.normalize_difficulty(GameData.active_run_difficulty)
		var r_badge = GameData.get_difficulty_badge_short(r_diff)
		camp_diff_lbl.text = ("🔒 Dificultad de la Sala: %s" if is_es else "🔒 Room Difficulty: %s") % r_badge
		camp_diff_lbl.add_theme_color_override("font_color", GameData.get_difficulty_color(r_diff))

	var btn_copy = _camp_box.find_child("BtnCopyCode", true, false) as Button
	if btn_copy:
		btn_copy.text = "📋 Copiar" if is_es else "📋 Copy"

	if completed:
		_camp_next_lbl.text = "[color=#4ADE80][b]👑 %s[/b][/color]" % (
			"¡AVENTURA CO-OP COMPLETADA! Ambos jugadores recibieron todas las recompensas." if is_es else "CO-OP ADVENTURE COMPLETE! Both players received full rewards."
		)
	else:
		var m_info = _CoopData.get_match_info(adv_id, cur_m, is_es, GameData.coop_boss_legendary_id, GameData.coop_duo_champion_key, GameData)
		var scaled_g = GameData.scale_reward_by_difficulty(int(m_info.get("reward_gold", 0)), GameData.active_run_difficulty, false)
		var scaled_d = GameData.scale_reward_by_difficulty(int(m_info.get("reward_diamonds", 0)), GameData.active_run_difficulty, false)
		_camp_next_lbl.text = "[color=#FACC15][b]⚔️ %s %d/%d — %s[/b][/color]\n[color=#CBD5E1]%s • 💰 +%d G  |  💎 +%d[/color]" % [
			"Combate" if is_es else "Battle", cur_m, total_m, str(m_info.get("title", "")),
			str(m_info.get("phase", "")), scaled_g, scaled_d
		]

	# My team cards
	for c in _my_team_box.get_children():
		c.queue_free()
	var my_hdr := Label.new()
	my_hdr.text = ("🟢 TU EQUIPO (%s) — %s" if is_es else "🟢 YOUR TEAM (%s) — %s") % [
		GameData.profile_name,
		("✅ LISTO" if _my_ready else "⏳ Ajustando...") if is_es else ("✅ READY" if _my_ready else "⏳ Preparing...")
	]
	my_hdr.add_theme_font_size_override("font_size", 12)
	my_hdr.add_theme_color_override("font_color", Color("#4ADE80"))
	_my_team_box.add_child(my_hdr)

	for i in range(GameData.coop_my_team_state.size()):
		var p = GameData.coop_my_team_state[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		_my_team_box.add_child(row)

		var lbl := Label.new()
		var hp = int(p.get("current_hp", 0))
		var mhp = max(1, int(p.get("max_hp", 20)))
		var c_exp = int(p.get("current_exp", 0))
		var evo_opts = GameData.get_evolution_options_for_team_member(p)
		var req_exp = GameData.get_required_exp_for_team_member(p)
		var exp_s = ""
		if req_exp > 0 and not evo_opts.is_empty():
			exp_s = " • ⭐EXP %d/%d" % [min(c_exp, req_exp), req_exp]
			if c_exp >= req_exp and not bool(evo_opts[0].get("is_unlocked", false)):
				exp_s += " 🔒"
		else:
			exp_s = " • ⭐MAX"
		var t_disp = GameData.get_target_evo_display_name(p)
		var name_disp = ("%s➜%s" % [str(p.get("name", "PKMN")), t_disp]) if t_disp != "" else str(p.get("name", "PKMN"))
		lbl.text = "%s%s  ❤️ %d/%d%s" % ["⭐ " if i == 0 else "• ", name_disp, hp, mhp, exp_s]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", Color("#F87171") if hp <= 0 else Color.WHITE)
		row.add_child(lbl)

		if i > 0 and hp > 0 and not _my_ready:
			var b_lead := Button.new()
			b_lead.text = "⬆"
			b_lead.custom_minimum_size = Vector2(28, 24)
			var idx_swap = i
			b_lead.pressed.connect(func():
				var tmp = GameData.coop_my_team_state[0]
				GameData.coop_my_team_state[0] = GameData.coop_my_team_state[idx_swap]
				GameData.coop_my_team_state[idx_swap] = tmp
				OnlineManager.sync_coop_my_camp(GameData.coop_my_team_state, _my_ready)
				_refresh_camp_ui()
			)
			row.add_child(b_lead)

		# Heal or Revive directly from Co-op Bag
		if hp <= 0 and int(GameData.coop_inventory.get("revive", 0)) > 0 and not _my_ready:
			var b_rev := Button.new()
			b_rev.text = "💛 Revive"
			b_rev.custom_minimum_size = Vector2(72, 24)
			b_rev.add_theme_font_size_override("font_size", 10)
			var idx_r = i
			b_rev.pressed.connect(func():
				GameData.coop_inventory["revive"] = max(0, int(GameData.coop_inventory.get("revive", 0)) - 1)
				GameData.coop_my_team_state[idx_r]["current_hp"] = max(1, int(round(float(mhp) * 0.50)))
				OnlineManager.sync_coop_my_camp(GameData.coop_my_team_state, _my_ready)
				_refresh_camp_ui()
			)
			row.add_child(b_rev)
		elif hp > 0 and hp < mhp and (int(GameData.coop_inventory.get("potion", 0)) > 0 or int(GameData.coop_inventory.get("super_potion", 0)) > 0) and not _my_ready:
			var use_super = int(GameData.coop_inventory.get("super_potion", 0)) > 0
			var b_heal := Button.new()
			b_heal.text = "🧴+60" if use_super else "🧪+25"
			b_heal.custom_minimum_size = Vector2(58, 24)
			b_heal.add_theme_font_size_override("font_size", 10)
			var idx_h = i
			b_heal.pressed.connect(func():
				var k = "super_potion" if use_super else "potion"
				var amt = 60 if use_super else 25
				GameData.coop_inventory[k] = max(0, int(GameData.coop_inventory.get(k, 0)) - 1)
				GameData.coop_my_team_state[idx_h]["current_hp"] = min(mhp, hp + amt)
				OnlineManager.sync_coop_my_camp(GameData.coop_my_team_state, _my_ready)
				_refresh_camp_ui()
			)
			row.add_child(b_heal)

		# Evolution button if ready & unlocked along locked path!
		if req_exp > 0 and c_exp >= req_exp and hp > 0 and not _my_ready and not evo_opts.is_empty() and bool(evo_opts[0].get("is_unlocked", false)):
			var next_id = int(evo_opts[0].get("to_id", -1))
			var next_nm = str(evo_opts[0].get("to_name", ""))
			if next_id != -1:
				var b_evo := Button.new()
				b_evo.text = ("✨ ➜ %s" % next_nm) if next_nm != "" else "✨ Evolve"
				b_evo.custom_minimum_size = Vector2(78, 24)
				b_evo.add_theme_font_size_override("font_size", 10)
				_UIStyle.apply_button(b_evo, Color("#7E22CE"), Color("#E879F9"), 5, 1)
				var idx_e = i
				var keep_target = int(p.get("target_evo_id", -1))
				var keep_path = p.get("evo_path", []).duplicate() if (p.get("evo_path") is Array) else []
				b_evo.pressed.connect(func():
					var new_inst = GameData.create_pokemon_instance(next_id, true)
					if new_inst:
						var next_entry := {
							"id": next_id, "target_evo_id": keep_target, "evo_path": keep_path,
							"name": new_inst.name, "stage": new_inst.stage, "type": new_inst.type,
							"speed": new_inst.speed, "texture_path": new_inst.texture_path,
							"current_hp": new_inst.max_hp, "max_hp": new_inst.max_hp,
							"current_exp": 0, "burn_turns": 0, "is_poisoned": false, "is_flinched": false, "held_item": ""
						}
						next_entry["max_exp"] = GameData.get_required_exp_for_team_member(next_entry)
						GameData.coop_my_team_state[idx_e] = GameData.normalize_campaign_pokemon_state(next_entry)
						OnlineManager.sync_coop_my_camp(GameData.coop_my_team_state, _my_ready)
						_refresh_camp_ui()
				)
				row.add_child(b_evo)

	# Partner Team Box
	for c in _partner_team_box.get_children():
		c.queue_free()
	var partner_name = GameData.coop_partner_name
	var partner_ready = bool(st.get("guest_ready" if OnlineManager.coop_is_host else "host_ready", false))
	var host_left = bool(st.get("host_left", false)) or str(st.get("status", "")) == "CLOSED"
	var guest_left = bool(st.get("guest_left", false)) and partner_name == ""
	var partner_has_left = (not OnlineManager.coop_is_host and host_left) or (OnlineManager.coop_is_host and guest_left)
	var left_disp_name = str(st.get("guest_left_name", "")) if OnlineManager.coop_is_host else (partner_name if partner_name != "" else "Host")
	var part_hdr := Label.new()
	if partner_has_left:
		var who_s = (" (%s)" % left_disp_name) if left_disp_name != "" else ""
		part_hdr.text = ("🔵 COMPAÑERO%s — 🚪 Salió de la sala" if is_es else "🔵 PARTNER%s — 🚪 Left the room") % who_s
		part_hdr.add_theme_color_override("font_color", Color("#F87171"))
	elif partner_name == "":
		part_hdr.text = "🔵 COMPAÑERO: ⏳ Esperando a que se una con el código..." if is_es else "🔵 PARTNER: ⏳ Waiting for teammate to join with code..."
		part_hdr.add_theme_color_override("font_color", Color("#38BDF8"))
	else:
		part_hdr.text = ("🔵 COMPAÑERO (%s) — %s" if is_es else "🔵 PARTNER (%s) — %s") % [
			partner_name,
			("✅ LISTO" if partner_ready else "⏳ Preparando...") if is_es else ("✅ READY" if partner_ready else "⏳ Preparing...")
		]
		part_hdr.add_theme_color_override("font_color", Color("#4ADE80") if partner_ready else Color("#38BDF8"))
	part_hdr.add_theme_font_size_override("font_size", 12)
	_partner_team_box.add_child(part_hdr)

	for pp in GameData.coop_partner_team_state:
		var pl := Label.new()
		var php = int(pp.get("current_hp", 0))
		var pmhp = max(1, int(pp.get("max_hp", 20)))
		pl.text = "• %s  ❤️ %d/%d" % [str(pp.get("name", "PKMN")), php, pmhp]
		pl.add_theme_font_size_override("font_size", 11)
		pl.add_theme_color_override("font_color", Color("#94A3B8") if php <= 0 else Color("#E2E8F0"))
		_partner_team_box.add_child(pl)

	# Shared Co-op Pool & Shop (Start, Mid-Run & Pre-Final Match; per-item caps shared by both players!)
	var cur_gold = GameData.get_active_campaign_gold()
	var mid_m = GameData.get_camp_shop_mid_stage(total_m)
	var shop_phase = "START" if cur_m <= 1 else ("PRE_FINAL" if cur_m >= total_m else ("MID" if (mid_m > 1 and cur_m == mid_m) else "CLOSED"))
	var shop_open = (shop_phase != "CLOSED")
	var next_m_shop = mid_m if (mid_m > 1 and cur_m < mid_m) else total_m
	var shop_tag = (
		("🏪 Tienda Inicial" if is_es else "🏪 Start Shop") if shop_phase == "START" else (
		("🏪 Tienda (Mitad)" if is_es else "🏪 Mid-Run Shop") if shop_phase == "MID" else (
		("🏪 Tienda Pre-Final" if is_es else "🏪 Pre-Final Shop") if shop_phase == "PRE_FINAL" else
		(("🔒 Próxima tienda: Combate %d" if is_es else "🔒 Next shop: Match %d") % next_m_shop)))
	)
	_bag_lbl.text = ("🎒 Pool Compartido (%s)  |  💰 Oro: %d G\nPot:%d/%d · Sup:%d/%d · Rev:%d/%d · Rem:%d/%d · Et:%d/%d" if is_es else "🎒 Shared Bag (%s)  |  💰 Gold: %d G\nPot:%d/%d · Sup:%d/%d · Rev:%d/%d · Rem:%d/%d · Eth:%d/%d") % [
		shop_tag, cur_gold,
		int(GameData.coop_inventory.get("potion", 0)), GameData.get_item_max_cap("potion"),
		int(GameData.coop_inventory.get("super_potion", 0)), GameData.get_item_max_cap("super_potion"),
		int(GameData.coop_inventory.get("revive", 0)), GameData.get_item_max_cap("revive"),
		int(GameData.coop_inventory.get("remedy", 0)), GameData.get_item_max_cap("remedy"),
		int(GameData.coop_inventory.get("ether", 0)), GameData.get_item_max_cap("ether")
	]
	for c in _shop_row.get_children():
		c.queue_free()
	if not shop_open:
		var locked_lbl := Label.new()
		locked_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		locked_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		locked_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		locked_lbl.text = ("🏕️ Campamento de ruta: cura, revive y evoluciona. La tienda volverá en el combate %d/%d." if is_es else "🏕️ Route Camp: heal, revive & evolve. Shop reopens at match %d/%d.") % [next_m_shop, total_m]
		locked_lbl.add_theme_font_size_override("font_size", 10)
		locked_lbl.add_theme_color_override("font_color", Color("#94A3B8"))
		_shop_row.add_child(locked_lbl)
	else:
		var shop_items = [
			["potion", "🧪 Pot", GameData.ITEM_COST_POTION],
			["super_potion", "🧴 Super", GameData.ITEM_COST_SUPER_POTION],
			["revive", "💛 Rev", GameData.ITEM_COST_REVIVE],
			["remedy", "💊 Cura", GameData.ITEM_COST_REMEDY],
			["ether", "⚡ Éter", GameData.ITEM_COST_ETHER]
		]
		for si in shop_items:
			var item_k: String = si[0]
			var item_cost: int = int(si[2])
			var cur_it_cnt = int(GameData.coop_inventory.get(item_k, 0))
			var cap_it = GameData.get_item_max_cap(item_k)
			var at_cap = cur_it_cnt >= cap_it
			var b_buy := Button.new()
			b_buy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b_buy.custom_minimum_size = Vector2(0, 30)
			b_buy.add_theme_font_size_override("font_size", 9)
			b_buy.text = ("%s MAX" % si[1]) if at_cap else ("%s (%dG)" % [si[1], item_cost])
			var can_buy = (not at_cap) and (cur_gold >= item_cost) and (not _my_ready)
			b_buy.disabled = not can_buy
			b_buy.pressed.connect(func():
				var g_now = GameData.get_active_campaign_gold()
				if GameData.is_coop_item_at_cap(item_k) or g_now < item_cost:
					return
				GameData.set_active_campaign_gold(g_now - item_cost)
				GameData.coop_inventory[item_k] = int(GameData.coop_inventory.get(item_k, 0)) + 1
				GameData.save_profile()
				GameData.play_combat_sfx("purchase")
				OnlineManager.sync_coop_my_camp(GameData.coop_my_team_state, _my_ready)
				_refresh_camp_ui()
			)
			_shop_row.add_child(b_buy)

	# Ready button
	var any_alive = false
	for p in GameData.coop_my_team_state:
		if int(p.get("current_hp", 0)) > 0:
			any_alive = true
			break
	if completed:
		_btn_ready.disabled = false
		_btn_ready.text = "🏆 Volver al Menú Online" if is_es else "🏆 Return to Online Hub"
		GameData.apply_gba_button_style(_btn_ready, Color("#A05C14"), Color("#FCD34D"))
	elif not OnlineManager.coop_is_host and host_left:
		_btn_ready.disabled = false
		_btn_ready.text = "🚪 Host salió — Volver al Menú Online" if is_es else "🚪 Host Left — Return to Online Hub"
		GameData.apply_gba_button_style(_btn_ready, Color("#882828"), Color("#F47878"))
	elif partner_name == "":
		_btn_ready.disabled = true
		_btn_ready.text = ("🚪 Compañero salió — Esperando nuevo jugador..." if guest_left else "⏳ Esperando al 2.º Jugador...") if is_es else ("🚪 Partner left — Waiting for a player..." if guest_left else "⏳ Waiting for Partner...")
		GameData.apply_gba_button_style(_btn_ready, Color("#334155"), Color("#64748B"))
	elif not any_alive:
		_btn_ready.disabled = true
		_btn_ready.text = "💀 Usa Revive para continuar" if is_es else "💀 Use Revive to continue"
		GameData.apply_gba_button_style(_btn_ready, Color("#882828"), Color("#F47878"))
	elif _my_ready:
		_btn_ready.disabled = false
		_btn_ready.text = "⏳ LISTO (Esperando compañero... tocar para cancelar)" if is_es else "⏳ READY (Waiting for partner... tap to cancel)"
		GameData.apply_gba_button_style(_btn_ready, Color("#14786E"), Color("#4CE6D0"))
	else:
		_btn_ready.disabled = false
		_btn_ready.text = "✅ MARCAR LISTO PARA COMBATE" if is_es else "✅ READY FOR BATTLE"
		GameData.apply_gba_button_style(_btn_ready, Color("#24884E"), Color("#78F0A8"))

func _on_create_room_pressed() -> void:
	if GameData.coop_my_team_state.size() != _CoopData.COOP_TEAM_SIZE_PER_PLAYER:
		request_team_edit.emit()
		return
	var saved_team = GameData.coop_my_team_state.duplicate(true)
	GameData.lock_active_run_difficulty()
	GameData.reset_coop_run_state(selected_adv_id)
	GameData.coop_my_team_state = saved_team
	_my_ready = false
	_status_lbl.text = GameData.tr_text("Creating Co-op room...", "Creando sala Co-op...")
	OnlineManager.create_coop_room(selected_adv_id, GameData.profile_name, GameData.coop_my_team_state, func(ok: bool, info: String):
		if ok:
			_status_lbl.text = GameData.tr_text("Room %s created! Share the code." % info, "¡Sala %s creada! Comparte el código." % info)
			refresh_ui()
			if _room_chat:
				_room_chat.refresh_from_online_manager()
		else:
			_status_lbl.text = info
	, _create_is_private)

func join_room_direct(target_code: String) -> void:
	if _code_input:
		_code_input.text = target_code.strip_edges().to_upper()
	_on_join_room_pressed()

func _on_join_room_pressed() -> void:
	if GameData.coop_my_team_state.size() != _CoopData.COOP_TEAM_SIZE_PER_PLAYER:
		request_team_edit.emit()
		return
	var code = _code_input.text.strip_edges().to_upper()
	if code == "":
		_status_lbl.text = GameData.tr_text("Enter a room code first.", "Ingresa un código de sala primero.")
		return
	var saved_team = GameData.coop_my_team_state.duplicate(true)
	GameData.reset_coop_run_state("team_rocket")
	GameData.coop_my_team_state = saved_team
	_my_ready = false
	_status_lbl.text = GameData.tr_text("Joining room %s..." % code, "Uniéndose a la sala %s..." % code)
	OnlineManager.join_coop_room(code, GameData.profile_name, GameData.coop_my_team_state, func(ok: bool, info: String):
		if ok:
			_status_lbl.text = GameData.tr_text("Joined Co-op room %s!" % info, "¡Unido a la sala Co-op %s!" % info)
			refresh_ui()
			if _room_chat:
				_room_chat.refresh_from_online_manager()
		else:
			_status_lbl.text = info
	)

func _on_toggle_ready_pressed() -> void:
	var total_m = _CoopData.get_total_matches(GameData.coop_adventure_id)
	var st_s = str(OnlineManager.coop_state.get("status", ""))
	if GameData.coop_match_number > total_m or st_s == "COOP_VICTORY" or st_s == "CLOSED" or bool(OnlineManager.coop_state.get("host_left", false)):
		_on_leave_pressed()
		return
	_my_ready = not _my_ready
	OnlineManager.sync_coop_my_camp(GameData.coop_my_team_state, _my_ready)
	_refresh_camp_ui()

func _on_coop_state_updated(_st: Dictionary) -> void:
	if visible:
		refresh_ui()
		if _room_chat:
			_room_chat.refresh_from_online_manager()

func _on_kicked_from_room(kind: String, reason: String) -> void:
	if kind.to_upper() != "COOP":
		return
	_my_ready = false
	_launching_battle = false
	_status_lbl.text = "👢 " + reason
	refresh_ui()

func _on_coop_battle_launch(_st: Dictionary) -> void:
	if _launching_battle:
		return
	_launching_battle = true
	_my_ready = false
	GameData.is_campaign_mode = true
	GameData.campaign_submode = "COOP"
	GameData.is_online_coop_mode = true
	GameData.is_online_pvp = false
	GameData.is_pvp_mode = false
	GameData.is_online_tourney_mode = false
	GameData.online_coop_return_to_camp = true
	get_tree().change_scene_to_file("res://scenes/coop_battle_2v2.tscn")

func _on_coop_partner_left() -> void:
	_my_ready = false
	_status_lbl.text = GameData.tr_text("Partner disconnected or room closed.", "El compañero se desconectó o la sala cerró.")
	refresh_ui()

func _on_coop_error(msg: String) -> void:
	_status_lbl.text = "⚠️ " + msg

func _on_leave_pressed() -> void:
	OnlineManager.leave_coop_room()
	GameData.is_online_coop_mode = false
	GameData.online_coop_return_to_camp = false
	_my_ready = false
	visible = false
	request_close.emit()
