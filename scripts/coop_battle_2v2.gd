extends Control

## Dedicated Online Co-op 2v2 Doubles Battle Arena:
## - 4 Active Pokémon on the field simultaneously:
##     Top:    E1 (AI Trainer 1) & E2 (AI Trainer 2) — with Target Selector right above/on rivals
##     Center: Compact 1-round Turn/Initiative + Combat Log
##     Bottom: P1 (Host, 3 PKMN) & P2 (Guest, 3 PKMN)
##     Controls: Clearly separated MOVES (with always-visible energy chips), Quick Actions, and YOUR BENCH panel
## - Real attack animations via MoveVFXOverlay + per-card StatusFXOverlay + card inspection modal
## - Host-authoritative AI + full 4-team state snapshot sync via OnlineManager.send_coop_action()

const _CoopData = preload("res://scripts/coop_campaign_data.gd")
const _UIStyle = preload("res://scripts/ui_style.gd")
const _CardMiniScript = preload("res://scripts/combat_card_miniature.gd")
const _MoveVFXScript = preload("res://scripts/move_vfx.gd")
const _StatusFXScript = preload("res://scripts/status_fx_overlay.gd")

const WEAKNESS_MULTIPLIER: float = 2.0
const RESISTANCE_MULTIPLIER: float = 0.5
const MIN_DAMAGE_AFTER_RESIST: int = 1

# --- 4-TEAM STATE ("P1", "P2", "E1", "E2") ---
var teams: Dictionary = {"P1": [], "P2": [], "E1": [], "E2": []}
var active_idx: Dictionary = {"P1": 0, "P2": 0, "E1": 0, "E2": 0}
var trainer_names: Dictionary = {"P1": "Host", "P2": "Partner", "E1": "Rival A", "E2": "Rival B"}
var enemy_super_potions: Dictionary = {"E1": 0, "E2": 0}

var my_slot: String = "P1"
var partner_slot: String = "P2"
var selected_target_slot: String = "E1"
var selected_energy_move: Array[int] = [-1, -1]

# --- TURN / ROUND / SYNC STATE ---
var round_number: int = 0
var round_order: Array[String] = []
var round_step: int = 0
var current_actor_slot: String = ""
var is_busy: bool = false
var can_local_act: bool = false
var is_battle_over: bool = false
var is_victory: bool = false
var _partner_disconnected: bool = false

var pending_coop_actions: Array[Dictionary] = []
var is_waiting_for_remote: bool = false
var is_processing_remote: bool = false
var _action_counter: int = 0

var sandstorm_turns: int = 0
var hail_turns: int = 0
var grassy_terrain_turns: int = 0
var trick_room_turns: int = 0

var combat_earned_gold: int = 0
var combat_earned_diamonds: int = 0
var defeated_enemy_keys: Dictionary = {}
var _current_round_log_lines: Array[String] = []

# --- UI REFERENCES ---
var _title_lbl: Label
var _turn_banner_lbl: Label
var _order_lbl: Label
var _log_rtl: RichTextLabel
var _slot_ui: Dictionary = {} # slot_key -> {panel, card, status_fx, name_lbl, owner_lbl, type_ico, type_lbl, hp_bar, hp_lbl, en_lbl, st_lbl, bench_lbl, target_pill}
var _target_btn_e1: Button
var _target_btn_e2: Button
var _move_btns: Array[Button] = []
var _move_slot_boxes: Array[HBoxContainer] = []
var _btn_recover: Button
var _btn_bag: Button
var _bench_cards: Array[Dictionary] = [] # [{btn, pb_ico, type_ico, name_lbl, hp_bar, hp_lbl, en_lbl}]
var _bag_modal: Control
var _bag_list_box: VBoxContainer
var _bag_cap_lbl: Label
var _inspect_modal: Control
var _inspect_title_lbl: Label
var _inspect_body_rtl: RichTextLabel
var _game_over_modal: Control
var _go_title_lbl: Label
var _go_body_lbl: Label
var _go_btn: Button
var _move_vfx_overlay: Control
var _floating_layer: Control
var _bgm_player: AudioStreamPlayer

func _ready() -> void:
	Engine.time_scale = 1.0
	my_slot = "P1" if OnlineManager.coop_my_role == "HOST" else "P2"
	partner_slot = "P2" if my_slot == "P1" else "P1"
	_build_arena_ui()
	_setup_bgm()
	_connect_signals()
	_start_coop_battle()

func _exit_tree() -> void:
	Engine.time_scale = 1.0
	if OnlineManager.coop_action_received.is_connected(_on_coop_action_received):
		OnlineManager.coop_action_received.disconnect(_on_coop_action_received)
	if OnlineManager.coop_partner_left.is_connected(_on_coop_partner_left):
		OnlineManager.coop_partner_left.disconnect(_on_coop_partner_left)

func _connect_signals() -> void:
	if not OnlineManager.coop_action_received.is_connected(_on_coop_action_received):
		OnlineManager.coop_action_received.connect(_on_coop_action_received)
	if not OnlineManager.coop_partner_left.is_connected(_on_coop_partner_left):
		OnlineManager.coop_partner_left.connect(_on_coop_partner_left)

func _setup_bgm() -> void:
	_bgm_player = AudioStreamPlayer.new()
	add_child(_bgm_player)
	var bgm_path = "res://assets/audio/bgm_boss.mp3" if GameData.coop_match_number >= _CoopData.get_total_matches(GameData.coop_adventure_id) else "res://assets/audio/bgm_battle.mp3"
	if not ResourceLoader.exists(bgm_path):
		bgm_path = "res://assets/audio/bgm_battle.mp3"
	if ResourceLoader.exists(bgm_path):
		var strm = load(bgm_path)
		if strm is AudioStreamMP3:
			strm.loop = true
		_bgm_player.stream = strm
		_bgm_player.volume_db = GameData.get_music_db()
		_bgm_player.play()

# ==============================================================================
#  UI CONSTRUCTION (PROPORTIONAL CARDS, TOP TARGETING, COMPACT LOG, SPLIT BENCH)
# ==============================================================================
func _build_arena_ui() -> void:
	var is_es = GameData.is_spanish()

	var base_bg := ColorRect.new()
	base_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	base_bg.color = Color(0.05, 0.07, 0.11, 1.0)
	add_child(base_bg)

	# Thematic background art matching Solo Stadium / Adventure / Boss arenas!
	var bg_path := "res://assets/ui/battle_bg01.jpg"
	if GameData.coop_adventure_id == "duo_league":
		bg_path = "res://assets/ui/campaign/preview_league.jpg" if GameData.coop_match_number >= 9 else "res://assets/ui/campaign/preview_stadium.jpg"
	elif GameData.coop_adventure_id == "team_rocket":
		bg_path = "res://assets/ui/campaign/preview_chaos.jpg" if GameData.coop_match_number >= 6 else "res://assets/ui/campaign/preview_adventure.jpg"
	if not ResourceLoader.exists(bg_path):
		bg_path = "res://assets/ui/battle_bg01.jpg"
	if ResourceLoader.exists(bg_path):
		var bg_art := TextureRect.new()
		bg_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg_art.texture = load(bg_path)
		bg_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg_art.modulate = Color(1, 1, 1, 0.42)
		add_child(bg_art)

	var bg_overlay := ColorRect.new()
	bg_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_overlay.color = Color(0.04, 0.06, 0.10, 0.56)
	bg_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg_overlay)

	if ResourceLoader.exists("res://assets/ui/scanline_tile.png"):
		var scanlines := TextureRect.new()
		scanlines.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		scanlines.texture = load("res://assets/ui/scanline_tile.png")
		scanlines.stretch_mode = TextureRect.STRETCH_TILE
		scanlines.modulate = Color(1, 1, 1, 0.14)
		scanlines.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(scanlines)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 7)
	margin.add_theme_constant_override("margin_right", 7)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	add_child(margin)

	var root_vb := VBoxContainer.new()
	root_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vb.add_theme_constant_override("separation", 5)
	margin.add_child(root_vb)

	# 1. Top Bar
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 6)
	root_vb.add_child(top_bar)

	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.clip_text = true
	_title_lbl.add_theme_font_size_override("font_size", 12)
	_title_lbl.add_theme_color_override("font_color", Color("#FACC15"))
	top_bar.add_child(_title_lbl)

	var btn_settings := Button.new()
	btn_settings.name = "BtnCoopSettings"
	btn_settings.text = "⚙️"
	btn_settings.custom_minimum_size = Vector2(32, 28)
	btn_settings.add_theme_font_size_override("font_size", 12)
	btn_settings.focus_mode = Control.FOCUS_NONE
	GameData.apply_gba_button_style(btn_settings, Color("#5E4B9E"), Color("#B4A0F8"))
	btn_settings.pressed.connect(_open_coop_settings_modal)
	top_bar.add_child(btn_settings)

	var btn_leave := Button.new()
	btn_leave.text = "⬅ SALIR" if is_es else "⬅ LEAVE"
	btn_leave.custom_minimum_size = Vector2(74, 28)
	btn_leave.add_theme_font_size_override("font_size", 10)
	GameData.apply_gba_button_style(btn_leave, Color("#882828"), Color("#F47878"))
	btn_leave.pressed.connect(_on_leave_battle_pressed)
	top_bar.add_child(btn_leave)

	# 2. GBA Enemy Section Frame (Target Selector + 2 Rivals inside player's chosen GBA frame!)
	var enemy_frame := PanelContainer.new()
	enemy_frame.name = "EnemySectionFrame"
	enemy_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	GameData.apply_gba_frame(enemy_frame, "", 8, 6, 0.90)
	root_vb.add_child(enemy_frame)

	var enemy_vb := VBoxContainer.new()
	enemy_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	enemy_vb.add_theme_constant_override("separation", 5)
	enemy_frame.add_child(enemy_vb)

	var tgt_row := HBoxContainer.new()
	tgt_row.add_theme_constant_override("separation", 6)
	enemy_vb.add_child(tgt_row)

	var tgt_lbl := Label.new()
	tgt_lbl.text = "🎯 Objetivo:" if is_es else "🎯 Target:"
	tgt_lbl.add_theme_font_size_override("font_size", 10)
	tgt_lbl.add_theme_color_override("font_color", Color("#FBBF24"))
	tgt_row.add_child(tgt_lbl)

	_target_btn_e1 = Button.new()
	_target_btn_e1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_target_btn_e1.custom_minimum_size = Vector2(0, 24)
	_target_btn_e1.add_theme_font_size_override("font_size", 10)
	_target_btn_e1.pressed.connect(func(): _select_target("E1"))
	tgt_row.add_child(_target_btn_e1)

	_target_btn_e2 = Button.new()
	_target_btn_e2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_target_btn_e2.custom_minimum_size = Vector2(0, 24)
	_target_btn_e2.add_theme_font_size_override("font_size", 10)
	_target_btn_e2.pressed.connect(func(): _select_target("E2"))
	tgt_row.add_child(_target_btn_e2)

	var enemy_row := HBoxContainer.new()
	enemy_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	enemy_row.add_theme_constant_override("separation", 6)
	enemy_vb.add_child(enemy_row)
	enemy_row.add_child(_build_combatant_slot_panel("E1", true))
	enemy_row.add_child(_build_combatant_slot_panel("E2", true))

	# 3. GBA Center Log Frame (Turn + 4-Way Initiative + Compact 1-Round Log)
	var mid_panel := PanelContainer.new()
	mid_panel.name = "CenterLogFrame"
	mid_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_panel.custom_minimum_size = Vector2(0, 96)
	GameData.apply_gba_frame(mid_panel, "", 10, 6, 0.91)
	root_vb.add_child(mid_panel)

	var mid_vb := VBoxContainer.new()
	mid_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_vb.add_theme_constant_override("separation", 2)
	mid_panel.add_child(mid_vb)

	_turn_banner_lbl = Label.new()
	_turn_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_turn_banner_lbl.add_theme_font_size_override("font_size", 12)
	_turn_banner_lbl.add_theme_color_override("font_color", Color("#FACC15"))
	mid_vb.add_child(_turn_banner_lbl)

	_order_lbl = Label.new()
	_order_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_order_lbl.clip_text = true
	_order_lbl.add_theme_font_size_override("font_size", 10)
	_order_lbl.add_theme_color_override("font_color", Color("#94A3B8"))
	mid_vb.add_child(_order_lbl)

	_log_rtl = RichTextLabel.new()
	_log_rtl.bbcode_enabled = true
	_log_rtl.scroll_following = true
	_log_rtl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_log_rtl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log_rtl.add_theme_font_size_override("normal_font_size", 10)
	mid_vb.add_child(_log_rtl)

	# 4. GBA Player Section Frame (Allies + Separated Your Bench inside player's chosen GBA frame!)
	var ally_frame := PanelContainer.new()
	ally_frame.name = "PlayerSectionFrame"
	ally_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	GameData.apply_gba_frame(ally_frame, "", 8, 6, 0.90)
	root_vb.add_child(ally_frame)

	var ally_vb := VBoxContainer.new()
	ally_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ally_vb.add_theme_constant_override("separation", 5)
	ally_frame.add_child(ally_vb)

	var ally_row := HBoxContainer.new()
	ally_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ally_row.add_theme_constant_override("separation", 6)
	ally_vb.add_child(ally_row)
	ally_row.add_child(_build_combatant_slot_panel("P1", false))
	ally_row.add_child(_build_combatant_slot_panel("P2", false))

	var bench_panel := PanelContainer.new()
	bench_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bench_panel.add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.05, 0.09, 0.15, 0.92), Color("#2A6888"), 6, 1, 6, 4))
	ally_vb.add_child(bench_panel)

	var bench_vb := VBoxContainer.new()
	bench_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bench_vb.add_theme_constant_override("separation", 3)
	bench_panel.add_child(bench_vb)

	var bench_hdr := Label.new()
	bench_hdr.text = "👥 TU BANCA (Toca para relevar a tu Pokémon activo):" if is_es else "👥 YOUR BENCH (Tap to switch your active Pokémon):"
	bench_hdr.add_theme_font_size_override("font_size", 10)
	bench_hdr.add_theme_color_override("font_color", Color("#7DD3FC"))
	bench_vb.add_child(bench_hdr)

	var bench_row := HBoxContainer.new()
	bench_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bench_row.add_theme_constant_override("separation", 6)
	bench_vb.add_child(bench_row)

	_bench_cards.clear()
	for bi in range(2):
		var bc = _build_bench_card_button(bi)
		bench_row.add_child(bc["btn"])
		_bench_cards.append(bc)

	# 5. Moves & Energy Deck (GBA Tactile Controls)
	var moves_panel := PanelContainer.new()
	moves_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	moves_panel.add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.06, 0.09, 0.14, 0.94), Color("#2A6888"), 8, 2, 8, 6))
	root_vb.add_child(moves_panel)

	var moves_vb := VBoxContainer.new()
	moves_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	moves_vb.add_theme_constant_override("separation", 5)
	moves_panel.add_child(moves_vb)

	var mv_hdr_row := HBoxContainer.new()
	mv_hdr_row.add_theme_constant_override("separation", 6)
	moves_vb.add_child(mv_hdr_row)

	var mv_hdr := Label.new()
	mv_hdr.text = "⚔️ MOVIMIENTOS Y ENERGÍA:" if is_es else "⚔️ MOVES & ENERGY:"
	mv_hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mv_hdr.add_theme_font_size_override("font_size", 10)
	mv_hdr.add_theme_color_override("font_color", Color("#86EFAC"))
	mv_hdr_row.add_child(mv_hdr)

	_btn_recover = Button.new()
	_btn_recover.custom_minimum_size = Vector2(96, 28)
	_btn_recover.add_theme_font_size_override("font_size", 10)
	GameData.apply_gba_button_style(_btn_recover, Color("#24884E"), Color("#78F0A8"))
	_btn_recover.pressed.connect(_on_recover_pressed)
	mv_hdr_row.add_child(_btn_recover)

	_btn_bag = Button.new()
	_btn_bag.custom_minimum_size = Vector2(100, 28)
	_btn_bag.add_theme_font_size_override("font_size", 10)
	GameData.apply_gba_button_style(_btn_bag, Color("#604C9E"), Color("#B4A0F8"))
	_btn_bag.pressed.connect(_open_bag_modal)
	mv_hdr_row.add_child(_btn_bag)

	var moves_row := HBoxContainer.new()
	moves_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	moves_row.add_theme_constant_override("separation", 6)
	moves_vb.add_child(moves_row)
	_move_btns.clear()
	_move_slot_boxes.clear()
	for mi in range(2):
		var mv_col := VBoxContainer.new()
		mv_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mv_col.add_theme_constant_override("separation", 4)
		moves_row.add_child(mv_col)

		var mb := Button.new()
		mb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mb.custom_minimum_size = Vector2(0, 44)
		mb.add_theme_font_size_override("font_size", 11)
		var m_idx_capture = mi
		mb.pressed.connect(func(): _on_move_button_pressed(m_idx_capture))
		mv_col.add_child(mb)
		_move_btns.append(mb)

		var sbox := HBoxContainer.new()
		sbox.alignment = BoxContainer.ALIGNMENT_CENTER
		sbox.custom_minimum_size = Vector2(0, 26)
		sbox.add_theme_constant_override("separation", 4)
		mv_col.add_child(sbox)
		_move_slot_boxes.append(sbox)

	# Real Attack Animations Overlay (MoveVFXOverlay — same sheet engine as 1v1!)
	_move_vfx_overlay = _MoveVFXScript.new()
	_move_vfx_overlay.name = "MoveVFXOverlay"
	_move_vfx_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_move_vfx_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_move_vfx_overlay.z_index = 22
	add_child(_move_vfx_overlay)

	# Floating Numbers Layer
	_floating_layer = Control.new()
	_floating_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_floating_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_floating_layer.z_index = 28
	add_child(_floating_layer)

	_build_bag_modal()
	_build_inspect_modal()
	_build_game_over_modal()

func _build_bench_card_button(bench_idx: int) -> Dictionary:
	var btn := Button.new()
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0, 42)
	btn.focus_mode = Control.FOCUS_NONE
	_UIStyle.apply_button(btn, Color("#0F1D32"), Color("#38BDF8"), 6, 1)
	var cap_b = bench_idx
	btn.pressed.connect(func(): _on_bench_switch_pressed(cap_b))

	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_theme_constant_override("margin_left", 6)
	m.add_theme_constant_override("margin_right", 6)
	m.add_theme_constant_override("margin_top", 3)
	m.add_theme_constant_override("margin_bottom", 3)
	btn.add_child(m)

	var hb := HBoxContainer.new()
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_theme_constant_override("separation", 5)
	m.add_child(hb)

	var pb_ico := TextureRect.new()
	pb_ico.custom_minimum_size = Vector2(20, 20)
	pb_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pb_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pb_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pb_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(pb_ico)

	var det := VBoxContainer.new()
	det.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	det.mouse_filter = Control.MOUSE_FILTER_IGNORE
	det.add_theme_constant_override("separation", 2)
	hb.add_child(det)

	var top_r := HBoxContainer.new()
	top_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_r.add_theme_constant_override("separation", 4)
	det.add_child(top_r)

	var t_ico := TextureRect.new()
	t_ico.custom_minimum_size = Vector2(13, 13)
	t_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_r.add_child(t_ico)

	var n_lbl := Label.new()
	n_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	n_lbl.clip_text = true
	n_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	n_lbl.add_theme_font_size_override("font_size", 10)
	n_lbl.add_theme_color_override("font_color", Color.WHITE)
	top_r.add_child(n_lbl)

	var en_lbl := Label.new()
	en_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	en_lbl.add_theme_font_size_override("font_size", 9)
	en_lbl.add_theme_color_override("font_color", Color("#FACC15"))
	top_r.add_child(en_lbl)

	var hp_r := HBoxContainer.new()
	hp_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_r.add_theme_constant_override("separation", 4)
	det.add_child(hp_r)

	var hp_bar := ProgressBar.new()
	hp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hp_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hp_bar.custom_minimum_size = Vector2(0, 7)
	hp_bar.show_percentage = false
	hp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_r.add_child(hp_bar)

	var hp_lbl := Label.new()
	hp_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_lbl.add_theme_font_size_override("font_size", 9)
	hp_lbl.add_theme_color_override("font_color", Color("#CBD5E1"))
	hp_r.add_child(hp_lbl)

	return {
		"btn": btn, "pb_ico": pb_ico, "type_ico": t_ico,
		"name_lbl": n_lbl, "hp_bar": hp_bar, "hp_lbl": hp_lbl, "en_lbl": en_lbl
	}

func _build_combatant_slot_panel(slot_key: String, is_enemy: bool) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = "Slot_" + slot_key
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var border_col = Color("#EF4444") if is_enemy else (Color("#4ADE80") if slot_key == my_slot else Color("#38BDF8"))
	panel.add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.08, 0.11, 0.17, 0.94), border_col, 8, 2, 5, 5))

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 3)
	panel.add_child(vb)

	# Owner + Target Pill row
	var top_r := HBoxContainer.new()
	top_r.add_theme_constant_override("separation", 4)
	vb.add_child(top_r)

	var owner_lbl := Label.new()
	owner_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	owner_lbl.clip_text = true
	owner_lbl.add_theme_font_size_override("font_size", 10)
	owner_lbl.add_theme_color_override("font_color", Color("#FCA5A5") if is_enemy else (Color("#86EFAC") if slot_key == my_slot else Color("#7DD3FC")))
	top_r.add_child(owner_lbl)

	var target_pill := Label.new()
	target_pill.add_theme_font_size_override("font_size", 10)
	target_pill.add_theme_color_override("font_color", Color("#FACC15"))
	target_pill.visible = false
	top_r.add_child(target_pill)

	# Body: Proportional TCG Card (92x132, art_h=78) + Info Column
	var body_hb := HBoxContainer.new()
	body_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_hb.add_theme_constant_override("separation", 6)
	vb.add_child(body_hb)

	var card = _CardMiniScript.new()
	card.set_compact_size(92.0, 132.0, 78.0)
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sk_cap = slot_key
	card.inspect_requested.connect(func(): _open_inspect_modal(sk_cap))
	if is_enemy:
		card.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				_select_target(sk_cap)
		)
	body_hb.add_child(card)

	var status_fx = _StatusFXScript.new()
	status_fx.name = "StatusFX_" + slot_key
	status_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	status_fx.z_as_relative = true
	status_fx.z_index = 2
	card.add_child(status_fx)

	var info_vb := VBoxContainer.new()
	info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info_vb.add_theme_constant_override("separation", 3)
	body_hb.add_child(info_vb)

	var name_lbl := Label.new()
	name_lbl.clip_text = true
	name_lbl.add_theme_font_size_override("font_size", 11)
	name_lbl.add_theme_color_override("font_color", Color.WHITE)
	info_vb.add_child(name_lbl)

	var type_row := HBoxContainer.new()
	type_row.add_theme_constant_override("separation", 4)
	info_vb.add_child(type_row)

	var type_ico := TextureRect.new()
	type_ico.custom_minimum_size = Vector2(14, 14)
	type_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	type_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	type_row.add_child(type_ico)

	var type_lbl := Label.new()
	type_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	type_lbl.clip_text = true
	type_lbl.add_theme_font_size_override("font_size", 10)
	type_row.add_child(type_lbl)

	var hp_bar := ProgressBar.new()
	hp_bar.custom_minimum_size = Vector2(0, 10)
	hp_bar.show_percentage = false
	info_vb.add_child(hp_bar)

	var hp_lbl := Label.new()
	hp_lbl.add_theme_font_size_override("font_size", 10)
	hp_lbl.add_theme_color_override("font_color", Color("#E2E8F0"))
	info_vb.add_child(hp_lbl)

	var en_lbl := Label.new()
	en_lbl.add_theme_font_size_override("font_size", 10)
	en_lbl.add_theme_color_override("font_color", Color("#FACC15"))
	info_vb.add_child(en_lbl)

	var exp_bar: ProgressBar = null
	var exp_lbl: Label = null
	if not is_enemy:
		exp_bar = ProgressBar.new()
		exp_bar.custom_minimum_size = Vector2(0, 6)
		exp_bar.show_percentage = false
		info_vb.add_child(exp_bar)

		exp_lbl = Label.new()
		exp_lbl.clip_text = true
		exp_lbl.add_theme_font_size_override("font_size", 9)
		exp_lbl.add_theme_color_override("font_color", Color("#93C5FD"))
		info_vb.add_child(exp_lbl)

	var st_lbl := Label.new()
	st_lbl.clip_text = true
	st_lbl.add_theme_font_size_override("font_size", 9)
	st_lbl.add_theme_color_override("font_color", Color("#FDBA74"))
	info_vb.add_child(st_lbl)

	var bench_lbl := Label.new()
	bench_lbl.clip_text = true
	bench_lbl.add_theme_font_size_override("font_size", 9)
	bench_lbl.add_theme_color_override("font_color", Color("#94A3B8"))
	info_vb.add_child(bench_lbl)

	if is_enemy:
		panel.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				_select_target(sk_cap)
		)

	_slot_ui[slot_key] = {
		"panel": panel, "card": card, "status_fx": status_fx, "owner_lbl": owner_lbl, "target_pill": target_pill,
		"name_lbl": name_lbl, "type_ico": type_ico, "type_lbl": type_lbl,
		"hp_bar": hp_bar, "hp_lbl": hp_lbl, "en_lbl": en_lbl,
		"exp_bar": exp_bar, "exp_lbl": exp_lbl,
		"st_lbl": st_lbl, "bench_lbl": bench_lbl
	}
	return panel

func _apply_hp_bar_style(bar: ProgressBar, cur_hp: int, max_hp: int) -> void:
	if not bar:
		return
	var safe_max = max(1, max_hp)
	bar.max_value = safe_max
	bar.value = clampi(cur_hp, 0, safe_max)
	var ratio = float(cur_hp) / float(safe_max)
	var bg_sb := StyleBoxFlat.new()
	bg_sb.bg_color = Color(0.10, 0.13, 0.19, 1.0)
	bg_sb.border_color = Color(0.25, 0.32, 0.42, 0.9)
	bg_sb.set_border_width_all(1)
	bg_sb.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", bg_sb)

	var fill_sb := StyleBoxFlat.new()
	if ratio > 0.50:
		fill_sb.bg_color = Color("#22C55E")
	elif ratio > 0.22:
		fill_sb.bg_color = Color("#EAB308")
	else:
		fill_sb.bg_color = Color("#EF4444")
	fill_sb.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("fill", fill_sb)

func _build_inspect_modal() -> void:
	_inspect_modal = Control.new()
	_inspect_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_inspect_modal.visible = false
	_inspect_modal.z_index = 50
	add_child(_inspect_modal)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.04, 0.08, 0.82)
	_inspect_modal.add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_inspect_modal.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(400, 310)
	GameData.apply_gba_frame(panel, "", 12, 10, 0.97)
	center.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	panel.add_child(vb)

	var hdr := HBoxContainer.new()
	vb.add_child(hdr)
	_inspect_title_lbl = Label.new()
	_inspect_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inspect_title_lbl.add_theme_font_size_override("font_size", 14)
	_inspect_title_lbl.add_theme_color_override("font_color", Color("#FACC15"))
	hdr.add_child(_inspect_title_lbl)

	var bx := Button.new()
	bx.text = "✕"
	bx.custom_minimum_size = Vector2(30, 26)
	_UIStyle.apply_button(bx, Color("#7F1D1D"), Color("#EF4444"), 6, 1)
	bx.pressed.connect(func(): _inspect_modal.visible = false)
	hdr.add_child(bx)

	_inspect_body_rtl = RichTextLabel.new()
	_inspect_body_rtl.bbcode_enabled = true
	_inspect_body_rtl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_inspect_body_rtl.add_theme_font_size_override("normal_font_size", 11)
	vb.add_child(_inspect_body_rtl)

func _open_inspect_modal(slot_key: String) -> void:
	var pk = _get_active(slot_key)
	if not pk:
		return
	var is_es = GameData.is_spanish()
	var lvl_s = " Lv.%d" % pk.level if ("level" in pk and int(pk.level) > 1) else ""
	_inspect_title_lbl.text = "🔍 %s%s (%s)" % [pk.name, lvl_s, pk.type]
	var lines: Array[String] = []
	lines.append("[b]HP:[/b] %d / %d  |  [b]⚡:[/b] %d / %d  |  [b]SPD:[/b] %d" % [pk.current_hp, pk.max_hp, pk.current_energy, pk.max_energy, _effective_speed(pk)])
	lines.append("[b]%s:[/b] [color=#FCA5A5]%s[/color]" % ["Débil (x2)" if is_es else "Weak (x2)", pk.weakness if pk.weakness != "" else "—"])
	lines.append("[b]%s:[/b] [color=#86EFAC]%s[/color]" % ["Resiste (x0.5)" if is_es else "Resists (x0.5)", pk.resistant if pk.resistant != "" else "—"])
	if pk.has_passive and pk.passive_name != "":
		lines.append("[b]✨ %s:[/b] %s" % ["Pasiva" if is_es else "Passive", pk.passive_name])
	lines.append("")
	lines.append("[b]⚔️ %s:[/b]" % ("Movimientos" if is_es else "Moves"))
	for m in pk.moves:
		if not m: continue
		var rng_s = "%d–%d⚡" % [m.min_energy_req, m.cost] if m.cost > m.min_energy_req else "%d⚡" % m.cost
		lines.append("• [b]%s[/b] [%s] — %d DMG (%s)" % [m.name, m.type, m.base_damage, rng_s])
	_inspect_body_rtl.text = "\n".join(lines)
	_inspect_modal.visible = true

func _build_bag_modal() -> void:
	_bag_modal = Control.new()
	_bag_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bag_modal.visible = false
	_bag_modal.z_index = 45
	add_child(_bag_modal)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.04, 0.08, 0.86)
	_bag_modal.add_child(bg)

	var outer := MarginContainer.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("margin_left", 24)
	outer.add_theme_constant_override("margin_right", 24)
	outer.add_theme_constant_override("margin_top", 80)
	outer.add_theme_constant_override("margin_bottom", 80)
	_bag_modal.add_child(outer)

	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	GameData.apply_gba_frame(card, "", 12, 10, 0.97)
	outer.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	card.add_child(vb)

	var hdr := HBoxContainer.new()
	vb.add_child(hdr)
	var tl := Label.new()
	tl.text = "🎒 MOCHILA CO-OP (Máx. 3)" if GameData.is_spanish() else "🎒 CO-OP BAG (Max 3)"
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl.add_theme_font_size_override("font_size", 14)
	tl.add_theme_color_override("font_color", Color("#C4B5FD"))
	hdr.add_child(tl)

	var bx := Button.new()
	bx.text = "✕"
	bx.custom_minimum_size = Vector2(30, 28)
	_UIStyle.apply_button(bx, Color("#7F1D1D"), Color("#EF4444"), 6, 1)
	bx.pressed.connect(func(): _bag_modal.visible = false)
	hdr.add_child(bx)

	_bag_cap_lbl = Label.new()
	_bag_cap_lbl.add_theme_font_size_override("font_size", 11)
	_bag_cap_lbl.add_theme_color_override("font_color", Color("#94A3B8"))
	vb.add_child(_bag_cap_lbl)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)

	_bag_list_box = VBoxContainer.new()
	_bag_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bag_list_box.add_theme_constant_override("separation", 6)
	sc.add_child(_bag_list_box)

func _build_game_over_modal() -> void:
	_game_over_modal = Control.new()
	_game_over_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_game_over_modal.visible = false
	_game_over_modal.z_index = 60
	add_child(_game_over_modal)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.04, 0.08, 0.88)
	_game_over_modal.add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_game_over_modal.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(420, 260)
	GameData.apply_gba_frame(panel, "", 14, 12, 0.97)
	center.add_child(panel)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 12)
	panel.add_child(vb)

	_go_title_lbl = Label.new()
	_go_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_go_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_go_title_lbl.add_theme_font_size_override("font_size", 18)
	_go_title_lbl.add_theme_color_override("font_color", Color("#FACC15"))
	vb.add_child(_go_title_lbl)

	_go_body_lbl = Label.new()
	_go_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_go_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_go_body_lbl.add_theme_font_size_override("font_size", 12)
	_go_body_lbl.add_theme_color_override("font_color", Color("#E2E8F0"))
	vb.add_child(_go_body_lbl)

	_go_btn = Button.new()
	_go_btn.custom_minimum_size = Vector2(240, 42)
	_go_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_go_btn.add_theme_font_size_override("font_size", 13)
	GameData.apply_gba_button_style(_go_btn, Color("#24884E"), Color("#78F0A8"))
	_go_btn.pressed.connect(_return_to_camp_or_menu)
	vb.add_child(_go_btn)

# ==============================================================================
#  BATTLE INITIALIZATION (2x3 ALLIES vs 2x(2-3) AI)
# ==============================================================================
func _start_coop_battle() -> void:
	is_battle_over = false
	is_victory = false
	_partner_disconnected = false
	round_number = 0
	round_step = 0
	combat_earned_gold = 0
	combat_earned_diamonds = 0
	defeated_enemy_keys.clear()
	pending_coop_actions.clear()
	_current_round_log_lines.clear()

	var is_es = GameData.is_spanish()
	var st = OnlineManager.coop_state
	trainer_names["P1"] = str(st.get("host_name", GameData.profile_name if my_slot == "P1" else "Host"))
	trainer_names["P2"] = str(st.get("guest_name", GameData.profile_name if my_slot == "P2" else (GameData.coop_partner_name if GameData.coop_partner_name != "" else "Partner")))

	var h_raw: Array = st.get("host_team", [])
	var g_raw: Array = st.get("guest_team", [])
	if h_raw.is_empty() and my_slot == "P1":
		h_raw = GameData.coop_my_team_state
	if g_raw.is_empty() and my_slot == "P2":
		g_raw = GameData.coop_my_team_state

	teams["P1"] = _instantiate_ally_team(h_raw)
	teams["P2"] = _instantiate_ally_team(g_raw)
	if teams["P1"].is_empty():
		teams["P1"] = [GameData.create_pokemon_instance(0, false), GameData.create_pokemon_instance(3, false), GameData.create_pokemon_instance(6, false)]
	if teams["P2"].is_empty():
		teams["P2"] = [GameData.create_pokemon_instance(25, false), GameData.create_pokemon_instance(1, false), GameData.create_pokemon_instance(4, false)]

	var adv_id = GameData.coop_adventure_id
	var m_num = GameData.coop_match_number
	var total_m = _CoopData.get_total_matches(adv_id)
	var m_info = _CoopData.get_match_info(adv_id, m_num, is_es, GameData.coop_boss_legendary_id, "", GameData)
	var duo_data = _CoopData.generate_enemy_duo_teams(GameData, adv_id, m_num, GameData.coop_room_seed, GameData.coop_boss_legendary_id, is_es)

	trainer_names["E1"] = str(duo_data["enemy_a"]["name"])
	trainer_names["E2"] = str(duo_data["enemy_b"]["name"])
	teams["E1"] = _instantiate_enemy_team(duo_data["enemy_a"])
	teams["E2"] = _instantiate_enemy_team(duo_data["enemy_b"])
	var c_diff_pot = GameData.get_effective_battle_difficulty()
	if c_diff_pot == GameData.DIFFICULTY_EASY:
		enemy_super_potions["E1"] = 0
		enemy_super_potions["E2"] = 0
	elif c_diff_pot == GameData.DIFFICULTY_HARD:
		enemy_super_potions["E1"] = 2 if (m_num >= total_m - 1) else 1
		enemy_super_potions["E2"] = 2 if (m_num == total_m and not teams["E2"].is_empty()) else (1 if (m_num >= total_m - 1 and not teams["E2"].is_empty()) else 0)
	else:
		enemy_super_potions["E1"] = 1 if (m_num >= total_m - 1) else 0
		enemy_super_potions["E2"] = 1 if (m_num == total_m and not teams["E2"].is_empty()) else 0

	for sk in ["P1", "P2", "E1", "E2"]:
		active_idx[sk] = _find_first_alive(sk)

	var e2_panel: Control = _slot_ui["E2"]["panel"]
	e2_panel.visible = not teams["E2"].is_empty()
	_target_btn_e2.visible = not teams["E2"].is_empty()

	selected_target_slot = "E1" if _get_alive_active("E1") != null else "E2"
	var icon_c = "🚀" if adv_id == "team_rocket" else "🏆"
	_title_lbl.text = "%s CO-OP 2v2 (%d/%d): %s" % [icon_c, m_num, total_m, str(m_info.get("title", "Co-op 2v2"))]

	_log("🤝 [color=#86EFAC]%s & %s[/color] vs [color=#FCA5A5]%s%s[/color]" % [
		trainer_names["P1"], trainer_names["P2"], trainer_names["E1"],
		(" & " + trainer_names["E2"]) if not teams["E2"].is_empty() else ""
	])

	_update_ui()
	_set_controls_enabled(false)
	var t = get_tree().create_timer(0.9)
	t.timeout.connect(_start_new_round)

func _instantiate_ally_team(raw_arr: Array) -> Array:
	var res: Array = []
	for p_st in raw_arr:
		var inst = GameData.create_pokemon_instance(int(p_st.get("id", 0)), false)
		if inst:
			inst.current_hp = clampi(int(p_st.get("current_hp", inst.max_hp)), 0, inst.max_hp)
			var req = inst.get_required_exp()
			inst.current_exp = min(req, int(p_st.get("current_exp", 0))) if req > 0 else 0
			inst.max_exp = req
			inst.burn_turns = int(p_st.get("burn_turns", 0))
			inst.is_poisoned = bool(p_st.get("is_poisoned", false))
			inst.is_flinched = false
			inst.held_item = str(p_st.get("held_item", ""))
			res.append(inst)
	return res

func _instantiate_enemy_team(cfg: Dictionary) -> Array:
	var res: Array = []
	var ids: Array = cfg.get("ids", [])
	for eid in ids:
		var inst = GameData.create_pokemon_instance(int(eid), false)
		if inst:
			res.append(inst)
	var c_diff = GameData.get_effective_battle_difficulty()
	var ace_i: int = int(cfg.get("ace_idx", -1))
	var ace_lvl: int = int(cfg.get("ace_level", 1))
	var ace_foil: String = str(cfg.get("ace_foil", ""))
	var hp_mult: float = float(cfg.get("boss_hp_mult", 1.0))
	for i in range(res.size()):
		var inst = res[i]
		var is_ace = (i == ace_i)
		var is_final = is_ace and (ace_foil in ["champion_ace", "elite_four_ace", "boss"] or hp_mult > 1.0)
		if is_ace:
			if ace_lvl > 1:
				inst.level = ace_lvl
				inst.nature = GameData.coop_ace_nature
			if ace_foil != "":
				inst.foil_type = ace_foil
				if ace_foil == "gym_leader_ace":
					inst.is_gym_leader_ace = true
				elif ace_foil == "champion_ace" or ace_foil == "elite_four_ace":
					inst.is_elite_four_ace = true
		GameData.apply_difficulty_to_enemy_instance(inst, c_diff, is_ace, is_final)
		if is_ace and hp_mult > 1.0:
			inst.max_hp = int(round(float(inst.max_hp) * hp_mult))
			inst.current_hp = inst.max_hp
	return res

# ==============================================================================
#  4-WAY ROUND & TURN ORCHESTRATION
# ==============================================================================
func _get_active(slot_key: String):
	var t: Array = teams.get(slot_key, [])
	var idx: int = int(active_idx.get(slot_key, -1))
	if idx < 0 or idx >= t.size():
		return null
	return t[idx]

func _get_alive_active(slot_key: String):
	var p = _get_active(slot_key)
	if p and p.current_hp > 0:
		return p
	return null

func _find_first_alive(slot_key: String, exclude_idx: int = -1) -> int:
	var t: Array = teams.get(slot_key, [])
	for i in range(t.size()):
		if i != exclude_idx and t[i] and t[i].current_hp > 0:
			return i
	return -1

func _is_ally_slot(slot_key: String) -> bool:
	return slot_key == "P1" or slot_key == "P2"

func _effective_speed(pkmn) -> int:
	if not pkmn:
		return 0
	var base_s = max(1, int(pkmn.speed))
	var spd = base_s + int(pkmn.temp_speed_mod)
	var is_clear_body = (pkmn.has_passive and pkmn.passive_name == "Clear Body")
	if is_clear_body and int(pkmn.temp_speed_mod) < 0:
		spd -= int(pkmn.temp_speed_mod)
	if pkmn.has_passive:
		var pn = pkmn.passive_name
		var weather_act = (sandstorm_turns > 0 or hail_turns > 0 or grassy_terrain_turns > 0)
		if pn in ["Chlorophyll", "Swift Swim", "Weather Rush", "Sand Rush"] and weather_act:
			spd += GameData.scale_speed_delta(base_s, 0.25, 6)
		elif pn == "Speed Boost":
			var sb = mini(5, maxi(0, int(pkmn.speed_boost_stacks)))
			if sb > 0:
				spd += GameData.scale_speed_delta(base_s, 0.10 * float(sb), sb * 3)
		elif pn == "Prankster":
			spd += GameData.scale_speed_delta(base_s, 0.20, 5)
		elif pn == "Run Away":
			spd += GameData.scale_speed_delta(base_s, 0.15, 4)
		elif pn == "Slow Start" and round_number <= 2:
			spd = max(1, spd - GameData.scale_speed_delta(base_s, 0.25, 6))
	if pkmn.is_paralyzed:
		spd = max(1, int(round(float(spd) * 0.5)))
	return max(1, spd)

func _start_new_round() -> void:
	if is_battle_over or _check_battle_end():
		return
	round_number += 1
	round_step = 0
	# Clear expired temporary speed modifiers for all active fighters
	for sk_exp in ["P1", "P2", "E1", "E2"]:
		var p_exp = _get_alive_active(sk_exp)
		if p_exp and p_exp.temp_speed_mod != 0 and round_number > int(p_exp.speed_mod_expires_round):
			p_exp.temp_speed_mod = 0
	# Compact 1-round log: clear previous round so only the active round is shown cleanly!
	_current_round_log_lines.clear()

	var entries: Array[Dictionary] = []
	for sk in ["P1", "P2", "E1", "E2"]:
		var p = _get_alive_active(sk)
		if p:
			var tie_rng := RandomNumberGenerator.new()
			tie_rng.seed = hash("%s|%d|%s" % [OnlineManager.coop_code, round_number, sk])
			entries.append({"slot": sk, "spd": _effective_speed(p), "tie": tie_rng.randi()})

	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["spd"]) != int(b["spd"]):
			return (int(a["spd"]) < int(b["spd"])) if trick_room_turns > 0 else (int(a["spd"]) > int(b["spd"]))
		return int(a["tie"]) > int(b["tie"])
	)

	round_order.clear()
	var ord_names: Array[String] = []
	for i in range(entries.size()):
		var sk: String = entries[i]["slot"]
		round_order.append(sk)
		var ap = _get_alive_active(sk)
		ord_names.append("%d° %s" % [i + 1, ap.name if ap else sk])

	_order_lbl.text = "⚡ " + " → ".join(ord_names)
	_log("[color=#94A3B8]• %s %d[/color]" % ["Ronda" if GameData.is_spanish() else "Round", round_number])
	_update_ui()
	_execute_next_turn()

func _execute_next_turn() -> void:
	if is_battle_over or _check_battle_end():
		return
	while round_step < round_order.size():
		var sk = round_order[round_step]
		if _get_alive_active(sk) != null:
			break
		round_step += 1

	if round_step >= round_order.size():
		_finish_round()
		return

	current_actor_slot = round_order[round_step]
	var actor = _get_alive_active(current_actor_slot)
	if not actor:
		round_step += 1
		_execute_next_turn()
		return

	is_busy = false
	can_local_act = false
	is_waiting_for_remote = false
	selected_energy_move = [-1, -1]
	_ensure_valid_target()

	if _process_turn_start_ticks(current_actor_slot, actor):
		return

	var is_es = GameData.is_spanish()
	if current_actor_slot == my_slot:
		_turn_banner_lbl.text = ("RONDA %d • 🟢 TU TURNO (%s)" if is_es else "ROUND %d • 🟢 YOUR TURN (%s)") % [round_number, actor.name]
		_turn_banner_lbl.add_theme_color_override("font_color", Color("#4ADE80"))
		can_local_act = true
		_update_ui()
		_set_controls_enabled(true)
	elif current_actor_slot == partner_slot:
		_turn_banner_lbl.text = ("RONDA %d • 🤝 TURNO DE %s (%s)..." if is_es else "ROUND %d • 🤝 %s'S TURN (%s)...") % [round_number, trainer_names[partner_slot].to_upper(), actor.name]
		_turn_banner_lbl.add_theme_color_override("font_color", Color("#38BDF8"))
		is_waiting_for_remote = true
		_update_ui()
		_set_controls_enabled(false)
		_try_process_next_remote_action()
	else:
		_turn_banner_lbl.text = ("RONDA %d • 🔴 TURNO DE %s (%s)" if is_es else "ROUND %d • 🔴 %s'S TURN (%s)") % [round_number, trainer_names[current_actor_slot].to_upper(), actor.name]
		_turn_banner_lbl.add_theme_color_override("font_color", Color("#F87171"))
		_update_ui()
		_set_controls_enabled(false)
		if OnlineManager.coop_my_role == "HOST":
			var t = get_tree().create_timer(1.0)
			t.timeout.connect(func(): _run_enemy_ai_turn(current_actor_slot))
		else:
			is_waiting_for_remote = true
			_try_process_next_remote_action()

func _advance_turn_after(delay_sec: float = 1.4) -> void:
	can_local_act = false
	is_busy = true
	_set_controls_enabled(false)
	var t = get_tree().create_timer(delay_sec)
	t.timeout.connect(func():
		is_busy = false
		if is_battle_over or _check_battle_end():
			return
		round_step += 1
		_execute_next_turn()
	)

func _finish_round() -> void:
	if is_battle_over or _check_battle_end():
		return
	if sandstorm_turns > 0:
		sandstorm_turns -= 1
		for sk in ["P1", "P2", "E1", "E2"]:
			var p = _get_alive_active(sk)
			if p and not (p.type in ["ROCK", "GROUND", "STEEL"]):
				var sd = max(2, int(round(float(p.max_hp) * 0.06)))
				p.current_hp = max(0, p.current_hp - sd)
				_handle_ko_replacement(sk)
		_log("🏜️ %s" % GameData.tr_text("Sandstorm buffets the field!", "¡Tormenta de Arena!"))
	if hail_turns > 0:
		hail_turns -= 1
		for sk in ["P1", "P2", "E1", "E2"]:
			var p = _get_alive_active(sk)
			if p and p.type != "ICE":
				var hd = max(2, int(round(float(p.max_hp) * 0.06)))
				p.current_hp = max(0, p.current_hp - hd)
				_handle_ko_replacement(sk)
		_log("🌨️ %s" % GameData.tr_text("Hail pelts the field!", "¡Granizo!"))
	if grassy_terrain_turns > 0:
		grassy_terrain_turns -= 1
		for sk in ["P1", "P2", "E1", "E2"]:
			var p = _get_alive_active(sk)
			if p and p.current_hp < p.max_hp:
				p.current_hp = min(p.max_hp, p.current_hp + max(3, int(round(float(p.max_hp) * 0.06))))
	if trick_room_turns > 0:
		trick_room_turns -= 1

	for sk in ["P1", "P2", "E1", "E2"]:
		var act_i = int(active_idx.get(sk, -1))
		var t_arr: Array = teams[sk]
		for i in range(t_arr.size()):
			var pk = t_arr[i]
			if not pk:
				continue
			pk.was_flinched_last_round = pk.flinched_this_round
			pk.flinched_this_round = false
			pk.is_flinched = false
			if pk.shield_turns > 0:
				pk.shield_turns -= 1
				if pk.shield_turns == 0:
					pk.shield_reduction = 0
			if pk.damage_buff_turns > 0:
				pk.damage_buff_turns -= 1
				if pk.damage_buff_turns == 0:
					pk.damage_buff = 0
			if pk.immune_burn_rounds > 0 and pk.burn_turns <= 0:
				pk.immune_burn_rounds -= 1
			if pk.immune_poison_rounds > 0 and not pk.is_poisoned:
				pk.immune_poison_rounds -= 1
			if pk.immune_paralyze_rounds > 0 and not pk.is_paralyzed:
				pk.immune_paralyze_rounds -= 1
			if pk.immune_sleep_rounds > 0 and pk.is_asleep_turns <= 0:
				pk.immune_sleep_rounds -= 1
			if pk.immune_freeze_rounds > 0 and not pk.is_frozen:
				pk.immune_freeze_rounds -= 1
			if pk.immune_confusion_rounds > 0 and not pk.is_confused:
				pk.immune_confusion_rounds -= 1
			if i != act_i and pk.current_hp > 0 and pk.current_energy < pk.max_energy:
				pk.current_energy = min(pk.max_energy, pk.current_energy + 1)

	_update_ui()
	if _check_battle_end():
		return
	var t = get_tree().create_timer(0.9)
	t.timeout.connect(_start_new_round)

func _process_turn_start_ticks(slot_key: String, actor) -> bool:
	if actor.is_seeded_turns > 0:
		actor.is_seeded_turns -= 1
		var s_dmg = max(4, int(round(float(actor.max_hp) * 0.08)))
		actor.current_hp = max(0, actor.current_hp - s_dmg)
		var opp_slots = ["E1", "E2"] if _is_ally_slot(slot_key) else ["P1", "P2"]
		var healer = _get_alive_active(opp_slots[0])
		if not healer:
			healer = _get_alive_active(opp_slots[1])
		if healer:
			healer.current_hp = min(healer.max_hp, healer.current_hp + s_dmg)
		_log("🌱 [b]%s[/b] -%d HP (Leech Seed)" % [actor.name, s_dmg])
		_spawn_floating(slot_key, "-%d" % s_dmg, Color("#4ADE80"))
		if actor.current_hp <= 0:
			_handle_ko_replacement(slot_key)
			_update_ui()
			_advance_turn_after(1.2)
			return true
	if actor.burn_turns > 0:
		actor.burn_turns -= 1
		var bd = actor.burn_dmg if actor.burn_dmg >= 3 else max(3, int(round(float(actor.max_hp) * 0.06)))
		actor.current_hp = max(0, actor.current_hp - bd)
		_log("🔥 [b]%s[/b] -%d HP" % [actor.name, bd])
		_spawn_floating(slot_key, "-%d" % bd, Color("#FB923C"))
		if actor.burn_turns <= 0 and actor.current_hp > 0:
			actor.burn_turns = 0
			actor.immune_burn_rounds = 1
			_log("✨ [b]%s[/b] %s" % [actor.name, GameData.tr_text("burn wore off!", "¡se curó de la quemadura!")])
		if actor.current_hp <= 0:
			_handle_ko_replacement(slot_key)
			_update_ui()
			_advance_turn_after(1.2)
			return true
	if actor.is_poisoned:
		if actor.has_passive and actor.passive_name == "Poison Heal":
			var ph = min(max(4, int(round(float(actor.max_hp) * 0.12))), actor.max_hp - actor.current_hp)
			if ph > 0:
				actor.current_hp += ph
				_log("💚 [b]%s[/b] +%d HP (Poison Heal)" % [actor.name, ph])
				_spawn_floating(slot_key, "+%d" % ph, Color("#4ADE80"))
		else:
			var p_pct: float = 0.08
			if actor.toxic_envenomed:
				actor.toxic_counter = min(3, actor.toxic_counter + 1)
				p_pct = 0.06 if actor.toxic_counter == 1 else (0.10 if actor.toxic_counter == 2 else 0.14)
			var pd = max(3, int(round(float(actor.max_hp) * p_pct)))
			actor.current_hp = max(0, actor.current_hp - pd)
			_log("🟣 [b]%s[/b] -%d HP" % [actor.name, pd])
			_spawn_floating(slot_key, "-%d" % pd, Color("#C084FC"))
		if actor.poison_turns <= 0:
			actor.poison_turns = 1
		actor.poison_turns -= 1
		if actor.poison_turns <= 0 and actor.current_hp > 0:
			actor.is_poisoned = false
			actor.poison_turns = 0
			actor.toxic_envenomed = false
			actor.toxic_counter = 0
			actor.immune_poison_rounds = 1
			_log("✨ [b]%s[/b] %s" % [actor.name, GameData.tr_text("recovered from poison!", "¡se curó del veneno!")])
		if actor.current_hp <= 0:
			_handle_ko_replacement(slot_key)
			_update_ui()
			_advance_turn_after(1.2)
			return true
	if actor.is_flinched:
		actor.is_flinched = false
		var rec = min(actor.recover_amount, actor.max_energy - actor.current_energy)
		actor.current_energy += rec
		_log("💫 [b]%s[/b] %s (+%d⚡)" % [actor.name, GameData.tr_text("flinched!", "¡retrocedió!"), rec])
		_update_ui()
		_advance_turn_after(1.1)
		return true
	return false

# ==============================================================================
#  COMBAT CALCULATIONS & REAL MOVE VFX / STATUS FX
# ==============================================================================
func _predict_damage(att, def, move, spend: int) -> int:
	if not att or not def or not move or move.base_damage <= 0:
		return 0
	var cost = max(1, int(move.cost))
	var ratio = clampf(float(spend) / float(cost), 0.25, 1.0) if int(move.cost) > 0 else 1.0
	var dmg: float = float(move.base_damage) * ratio
	if att.burn_turns > 0 and not (att.has_passive and att.passive_name == "Guts"):
		dmg *= 0.70
	if att.damage_buff > 0:
		dmg += float(att.damage_buff)
	if att.temp_attack_mod != 0:
		dmg += float(att.temp_attack_mod)
	if def.temp_defense_mod != 0:
		dmg -= float(def.temp_defense_mod)
	if def.shield_reduction > 0:
		dmg -= float(def.shield_reduction)
	if def.has_passive and def.passive_name == "Wonder Guard":
		if not GameData.types_match(def.weakness, move.type):
			return 0
	if def.has_passive and def.passive_name == "Levitate" and move.type == "GROUND":
		dmg = max(float(MIN_DAMAGE_AFTER_RESIST), dmg * RESISTANCE_MULTIPLIER)
	elif GameData.types_match(def.weakness, move.type):
		dmg *= WEAKNESS_MULTIPLIER
	elif GameData.is_attack_resisted(def.type, def.resistant, move.type):
		dmg = max(float(MIN_DAMAGE_AFTER_RESIST), dmg * RESISTANCE_MULTIPLIER)
	return max(1, int(round(dmg)))

func _check_impeding_status(slot_key: String, actor) -> Dictionary:
	if actor.is_asleep_turns > 0:
		actor.is_asleep_turns -= 1
		if actor.is_asleep_turns > 0:
			_log("💤 [b]%s[/b] %s" % [actor.name, GameData.tr_text("is asleep!", "¡dormido!")])
			return {"blocked": true, "reason": "ASLEEP"}
		actor.immune_sleep_rounds = 1
		_log("✨ [b]%s[/b] %s" % [actor.name, GameData.tr_text("woke up!", "¡despertó!")])
	if actor.is_frozen:
		actor.frozen_turns += 1
		if actor.frozen_turns >= 2 or randf() < 0.25:
			actor.is_frozen = false
			actor.frozen_turns = 0
			actor.immune_freeze_rounds = 1
			_log("🔥 [b]%s[/b] %s" % [actor.name, GameData.tr_text("thawed out!", "¡se descongeló!")])
		else:
			_log("❄️ [b]%s[/b] %s (%d/2)" % [actor.name, GameData.tr_text("frozen solid!", "¡congelado!"), actor.frozen_turns])
			return {"blocked": true, "reason": "FROZEN"}
	if actor.is_paralyzed:
		if actor.paralyze_turns <= 0:
			actor.paralyze_turns = 1
		actor.paralyze_turns -= 1
		var par_expired = (actor.paralyze_turns <= 0)
		if randf() < 0.25:
			_log("⚡ [b]%s[/b] %s" % [actor.name, GameData.tr_text("paralyzed!", "¡paralizado!")])
			if par_expired:
				actor.is_paralyzed = false
				actor.paralyze_turns = 0
				actor.immune_paralyze_rounds = 1
				_log("✨ [b]%s[/b] %s" % [actor.name, GameData.tr_text("recovered from paralysis!", "¡se recuperó de la parálisis!")])
			return {"blocked": true, "reason": "PARALYZED"}
		elif par_expired:
			actor.is_paralyzed = false
			actor.paralyze_turns = 0
			actor.immune_paralyze_rounds = 1
			_log("✨ [b]%s[/b] %s" % [actor.name, GameData.tr_text("recovered from paralysis!", "¡se recuperó de la parálisis!")])
	if actor.is_confused:
		actor.confused_turns += 1
		if actor.confused_turns >= 3 or randf() < 0.35:
			actor.is_confused = false
			actor.confused_turns = 0
			actor.immune_confusion_rounds = 1
			_log("✨ [b]%s[/b] %s" % [actor.name, GameData.tr_text("snapped out!", "¡salió de confusión!")])
		elif randf() < 0.35:
			var sd = max(2, int(round(float(actor.max_hp) * 0.08)))
			actor.current_hp = max(0, actor.current_hp - sd)
			_log("🌀 [b]%s[/b] -%d HP (%s)" % [actor.name, sd, GameData.tr_text("Confused", "Confuso")])
			_spawn_floating(slot_key, "-%d" % sd, Color("#E879F9"))
			_handle_ko_replacement(slot_key)
			return {"blocked": true, "reason": "CONFUSED"}
		else:
			_log("🌀 [b]%s[/b] %s" % [actor.name, GameData.tr_text("pushed through confusion!", "¡atacó pese a la confusión!")])
	return {"blocked": false, "reason": ""}

func _try_apply_status_2v2(att, def, status_key: String, move_name: String) -> bool:
	if not def or def.current_hp <= 0:
		return false
	match status_key:
		"SLEEP":
			if def.has_major_status() or def.immune_sleep_rounds > 0 or (def.has_passive and def.passive_name in ["Insomnia", "Vital Spirit"]):
				return false
			def.is_asleep_turns = 1 if (def.has_passive and def.passive_name == "Early Bird") else 2
			_log("💤 [b]%s[/b] → %s: %s %s" % [att.name, move_name, def.name, GameData.tr_text("asleep!", "¡dormido!")])
			return true
		"PARALYZE":
			if def.has_major_status() or def.immune_paralyze_rounds > 0 or def.is_type_immune_to_status("PARALYZE"):
				return false
			def.is_paralyzed = true
			def.paralyze_turns = 3
			_log("⚡ [b]%s[/b] → %s: %s %s" % [att.name, move_name, def.name, GameData.tr_text("paralyzed!", "¡paralizado!")])
			return true
		"BURN":
			if def.has_major_status() or def.immune_burn_rounds > 0 or def.is_type_immune_to_status("BURN"):
				return false
			def.burn_turns = 3
			var is_heavy = move_name in ["Inferno", "Burn Up", "Fire Fang", "Fire Blast", "Sacred Fire", "Flamethrower"]
			def.burn_dmg = max(3, int(round(float(def.max_hp) * (0.08 if is_heavy else 0.06))))
			_log("🔥 [b]%s[/b] → %s: %s %s" % [att.name, move_name, def.name, GameData.tr_text("burned!", "¡quemado!")])
			return true
		"POISON":
			if def.has_major_status() or def.immune_poison_rounds > 0 or def.is_type_immune_to_status("POISON"):
				return false
			def.is_poisoned = true
			def.poison_turns = 4
			def.toxic_counter = 0
			_log("🟣 [b]%s[/b] → %s: %s %s" % [att.name, move_name, def.name, GameData.tr_text("poisoned!", "¡envenenado!")])
			return true
		"TOXIC":
			if def.is_type_immune_to_status("POISON") or (def.has_major_status() and not def.is_poisoned) or (def.immune_poison_rounds > 0 and not def.is_poisoned):
				return false
			def.is_poisoned = true
			def.toxic_envenomed = true
			def.poison_turns = 4
			def.toxic_counter = 0
			_log("☠️ [b]%s[/b] → %s: %s %s" % [att.name, move_name, def.name, GameData.tr_text("badly poisoned!", "¡intoxicado!")])
			return true
		"FREEZE":
			if def.has_major_status() or def.immune_freeze_rounds > 0 or def.is_type_immune_to_status("FREEZE"):
				return false
			def.is_frozen = true
			def.frozen_turns = 0
			_log("❄️ [b]%s[/b] → %s: %s %s" % [att.name, move_name, def.name, GameData.tr_text("frozen!", "¡congelado!")])
			return true
		"CONFUSION":
			if def.is_confused or def.immune_confusion_rounds > 0 or (def.has_passive and def.passive_name in ["Own Tempo", "Oblivious"]):
				return false
			def.is_confused = true
			def.confused_turns = 0
			_log("🌀 [b]%s[/b] → %s: %s %s" % [att.name, move_name, def.name, GameData.tr_text("confused!", "¡confuso!")])
			return true
		"SEEDED":
			if def.is_seeded_turns > 0 or def.is_type_immune_to_status("SEEDED"):
				return false
			def.is_seeded_turns = 3
			_log("🌱 [b]%s[/b] → %s: %s (Leech Seed)" % [att.name, move_name, def.name])
			return true
		"FLINCH":
			if def.was_flinched_last_round or (def.has_passive and def.passive_name in ["Inner Focus", "Oblivious"]):
				return false
			def.is_flinched = true
			def.flinched_this_round = true
			return true
	return false

func _execute_move_core(actor_slot: String, target_slot: String, move, spend: int) -> void:
	var att = _get_alive_active(actor_slot)
	var def = _get_alive_active(target_slot)
	if not att or not move:
		return
	if not def:
		var alt = ("E2" if target_slot == "E1" else "E1") if not _is_ally_slot(target_slot) else ("P2" if target_slot == "P1" else "P1")
		def = _get_alive_active(alt)
		if def:
			target_slot = alt
	if not def:
		return

	var real_spend = min(att.current_energy, max(0, spend))
	att.current_energy = max(0, att.current_energy - real_spend)
	att.last_move_used = move.name
	GameData.play_move_sfx(move.name)

	var att_card: Control = _slot_ui[actor_slot]["card"] if _slot_ui.has(actor_slot) else null
	var def_card: Control = _slot_ui[target_slot]["card"] if _slot_ui.has(target_slot) else null

	# Accuracy check -> MISS! + ceil(spend/2) energy refund (min 1)
	var acc = int(move.accuracy) if ("accuracy" in move and int(move.accuracy) > 0) else 100
	if acc < 100 and (randi() % 100) >= acc:
		var refund = max(1, int(ceil(float(real_spend) * 0.5))) if real_spend > 0 else 0
		att.current_energy = min(att.max_energy, att.current_energy + refund)
		_log("💨 [b]%s[/b] → %s: [color=#94A3B8][b]MISS![/b][/color] (+%d⚡)" % [att.name, move.name, refund])
		_spawn_floating(target_slot, "MISS!", Color("#CBD5E1"))
		_update_ui()
		return

	# Trigger real sprite-sheet attack animation via MoveVFXOverlay!
	if _move_vfx_overlay and is_instance_valid(_move_vfx_overlay) and att_card and def_card:
		var vfx_tgt = att_card if (move.base_damage <= 0 and str(move.effect_type) in ["HEAL", "REST_HEAL", "SHIELD", "BLOCK", "VEIL", "COVER", "RAISE_DEF", "DMG_BOOST", "RELAXED", "GROWING"]) else def_card
		_move_vfx_overlay.play_move_vfx(move.name, move.type, move.effect_type, move.base_damage, att_card, vfx_tgt)

	# Status / Support moves (0 base damage)
	if move.base_damage <= 0:
		var eff = str(move.effect_type)
		if eff in ["HEAL", "REST_HEAL"]:
			var heal_amt = max(12, int(round(float(att.max_hp) * 0.40)))
			var real_h = min(heal_amt, att.max_hp - att.current_hp)
			att.current_hp += real_h
			_log("💚 [b]%s[/b] → %s (+%d HP)" % [att.name, move.name, real_h])
			_spawn_floating(actor_slot, "+%d" % real_h, Color("#4ADE80"))
		elif eff in ["SHIELD", "BLOCK", "VEIL", "COVER", "RAISE_DEF"]:
			att.shield_reduction = max(att.shield_reduction, 10)
			att.shield_turns = max(att.shield_turns, 2)
			_log("🛡️ [b]%s[/b] → %s" % [att.name, move.name])
		elif eff in ["DMG_BOOST", "RELAXED", "GROWING", "CHEERS", "SUPPORT_BOOST"]:
			att.damage_buff = max(att.damage_buff, 10)
			att.damage_buff_turns = max(att.damage_buff_turns, 2)
			_log("🔥 [b]%s[/b] → %s (+ATK)" % [att.name, move.name])
		elif eff == "SLEEP":
			if not _try_apply_status_2v2(att, def, "SLEEP", move.name):
				_log("🛡️ [b]%s[/b] %s" % [def.name, GameData.tr_text("resisted sleep!", "¡resistió el sueño!")])
		elif eff == "PARALYZE":
			if not _try_apply_status_2v2(att, def, "PARALYZE", move.name):
				_log("🛡️ [b]%s[/b] %s" % [def.name, GameData.tr_text("immune to paralysis!", "¡inmune a parálisis!")])
		elif eff == "BURN":
			if not _try_apply_status_2v2(att, def, "BURN", move.name):
				_log("🛡️ [b]%s[/b] %s" % [def.name, GameData.tr_text("immune to burn!", "¡inmune a quemadura!")])
		elif eff == "POISON":
			if not _try_apply_status_2v2(att, def, "POISON", move.name):
				_log("🛡️ [b]%s[/b] %s" % [def.name, GameData.tr_text("immune to poison!", "¡inmune a veneno!")])
		elif eff == "ENVENOM":
			if not _try_apply_status_2v2(att, def, "TOXIC", move.name):
				_log("🛡️ [b]%s[/b] %s" % [def.name, GameData.tr_text("immune to toxic!", "¡inmune a tóxico!")])
		elif eff == "CONFUSION":
			if not _try_apply_status_2v2(att, def, "CONFUSION", move.name):
				_log("🛡️ [b]%s[/b] %s" % [def.name, GameData.tr_text("immune to confusion!", "¡inmune a confusión!")])
		elif eff == "SEEDED":
			if not _try_apply_status_2v2(att, def, "SEEDED", move.name):
				_log("🛡️ [b]%s[/b] %s" % [def.name, GameData.tr_text("immune to Leech Seed!", "¡inmune a Drenadoras!")])
		elif eff == "RUSH":
			var rg = GameData.scale_speed_delta(att.speed, 0.25, 6)
			att.speed += rg
			_log("💨 [b]%s[/b] → %s (+25%% / +%d VEL)" % [att.name, move.name, rg])
		elif eff == "SHELL_SMASH":
			var rec_hp = max(4, int(round(float(att.max_hp) * 0.10)))
			att.current_hp = max(1, att.current_hp - rec_hp)
			att.damage_buff = min(70, att.damage_buff + 35)
			att.damage_buff_turns = 99
			var ssg = GameData.scale_speed_delta(att.speed, 0.35, 8)
			att.speed += ssg
			_log("💥 [b]%s[/b] → Shell Smash (-%d HP, +35%% DMG, +35%% / +%d VEL)" % [att.name, rec_hp, ssg])
		elif eff == "TRICK_ROOM":
			trick_room_turns = 4
			_log("🌀 [b]%s[/b] → Trick Room!" % att.name)
		elif eff == "WEATHER":
			var ml = move.name.to_lower()
			if "sand" in ml: sandstorm_turns = 4
			elif "hail" in ml: hail_turns = 4
			else: grassy_terrain_turns = 4
			_log("🌦️ [b]%s[/b] → %s!" % [att.name, move.name])
		else:
			att.damage_buff = max(att.damage_buff, 6)
			att.damage_buff_turns = 2
			_log("✨ [b]%s[/b] → %s!" % [att.name, move.name])
		_update_ui()
		return

	# Damaging Move
	var dmg = _predict_damage(att, def, move, real_spend)
	def.current_hp = max(0, def.current_hp - dmg)
	var eff_tag = ""
	var col = Color.WHITE
	if GameData.types_match(def.weakness, move.type):
		eff_tag = " [color=#4ADE80](x2!)[/color]"
		col = Color("#4ADE80")
	elif GameData.is_attack_resisted(def.type, def.resistant, move.type) or (def.has_passive and def.passive_name == "Levitate" and move.type == "GROUND"):
		eff_tag = " [color=#F87171](x0.5)[/color]"
		col = Color("#FCA5A5")

	_log("💥 [b]%s[/b] → [b]%s[/b] (%s): [b]%d DMG[/b]%s" % [att.name, def.name, move.name, dmg, eff_tag])
	_animate_hit(actor_slot, target_slot, dmg, col)

	if def.current_hp > 0:
		var eff = str(move.effect_type)
		# Fire hit thaws Freeze immediately (+1 round immunity)
		if def.is_frozen and (move.type == "FIRE" or eff == "BURN" or move.boost_applies_burn):
			def.is_frozen = false
			def.frozen_turns = 0
			def.immune_freeze_rounds = 1
			_log("🔥 [b]%s[/b] %s" % [def.name, GameData.tr_text("thawed out!", "¡se descongeló!")])
		if eff == "DRAIN" and dmg > 0:
			var drain_h = min(max(2, int(round(float(dmg) * 0.4))), att.max_hp - att.current_hp)
			if drain_h > 0:
				att.current_hp += drain_h
				_spawn_floating(actor_slot, "+%d" % drain_h, Color("#4ADE80"))
		elif eff == "FLINCH" and randf() < 0.35:
			_try_apply_status_2v2(att, def, "FLINCH", move.name)
		elif (eff == "BURN" or move.boost_applies_burn) and randf() < 0.30:
			_try_apply_status_2v2(att, def, "BURN", move.name)
		elif (eff == "POISON" or move.causes_poison) and randf() < 0.35:
			_try_apply_status_2v2(att, def, "POISON", move.name)
		elif eff == "ENVENOM":
			_try_apply_status_2v2(att, def, "TOXIC", move.name)
		elif eff == "PARALYZE" and randf() < 0.30:
			_try_apply_status_2v2(att, def, "PARALYZE", move.name)
		elif eff == "FREEZE" and randf() < 0.20:
			_try_apply_status_2v2(att, def, "FREEZE", move.name)
		elif eff == "CONFUSION" and randf() < 0.30:
			_try_apply_status_2v2(att, def, "CONFUSION", move.name)
		if move.reduces_foe_speed or eff in ["SLOW_FOE", "BLIND"]:
			if not (def.has_passive and def.passive_name == "Clear Body"):
				var d_txt = str(move.description)
				var s_pct = 0.35 if ("-35%" in d_txt or "-3" in d_txt) else (0.25 if ("-25%" in d_txt or "-2" in d_txt) else 0.15)
				var s_min = 8 if s_pct >= 0.34 else (6 if s_pct >= 0.24 else 4)
				var drop_v = GameData.scale_speed_delta(def.speed, s_pct, s_min)
				def.temp_speed_mod = -drop_v
				def.speed_mod_expires_round = round_number + 1
				_log("🐢 [b]%s[/b] (-%d%% / -%d VEL)" % [def.name, int(round(s_pct * 100.0)), drop_v])
		if eff == "SPEED_UP":
			var u_pct = 0.15 if ("+15%" in str(move.description) or "+1" in str(move.description)) else 0.25
			var u_min = 4 if u_pct < 0.20 else 6
			var u_gain = GameData.scale_speed_delta(att.speed, u_pct, u_min)
			att.temp_speed_mod = max(att.temp_speed_mod, u_gain)
			att.speed_mod_expires_round = round_number + 1
			_log("⚡ [b]%s[/b] (+%d%% / +%d VEL)" % [att.name, int(round(u_pct * 100.0)), u_gain])
		elif eff == "SLOW_USER":
			var sl_v = GameData.scale_speed_delta(att.speed, 0.25, 6)
			att.temp_speed_mod = -sl_v
			att.speed_mod_expires_round = round_number + 1
			_log("🐢 [b]%s[/b] (-25%% / -%d VEL)" % [att.name, sl_v])

	if def.current_hp <= 0:
		_handle_ko_replacement(target_slot)
	_update_ui()

func _handle_ko_replacement(slot_key: String) -> void:
	var cur = _get_active(slot_key)
	var cur_i = int(active_idx.get(slot_key, -1))
	if not cur or cur.current_hp > 0:
		return

	GameData.play_combat_sfx("faint")
	_log("💀 [b]%s[/b] (%s) %s" % [cur.name, trainer_names[slot_key], GameData.tr_text("fainted!", "¡KO!")])

	if not _is_ally_slot(slot_key):
		var ko_key = "%s_%d" % [slot_key, cur_i]
		if not defeated_enemy_keys.has(ko_key):
			defeated_enemy_keys[ko_key] = true
			var drop = GameData.calculate_pkmn_defeat_reward(cur.rarity, cur.stage)
			var c_diff_d = GameData.get_effective_battle_difficulty()
			var gd_val = GameData.scale_reward_by_difficulty(int(drop.get("gold", 0)), c_diff_d, false)
			var dm_val = GameData.scale_reward_by_difficulty(int(drop.get("diamonds", 0)), c_diff_d, true)
			combat_earned_gold += gd_val
			combat_earned_diamonds += dm_val
			var my_act = _get_alive_active(my_slot)
			if my_act:
				var req = my_act.get_required_exp()
				if req > 0:
					my_act.current_exp = min(req, my_act.current_exp + 1)
			_log("💰 [color=#FACC15]+%dG%s[/color] (%s KO)" % [gd_val, (" 💎+%d" % dm_val) if dm_val > 0 else "", cur.name])

	var next_i = _find_first_alive(slot_key, cur_i)
	_animate_faint_card(slot_key, next_i >= 0)
	if next_i >= 0:
		active_idx[slot_key] = next_i
		var nxt = teams[slot_key][next_i]
		_log("🔄 [b]%s[/b] → [b]%s[/b]" % [trainer_names[slot_key], nxt.name])
	else:
		active_idx[slot_key] = -1
	_ensure_valid_target()

func _animate_faint_card(slot_key: String, has_replacement: bool) -> void:
	if not _slot_ui.has(slot_key):
		return
	var card: Control = _slot_ui[slot_key]["card"]
	if not is_instance_valid(card):
		return
	var tw = create_tween()
	tw.tween_property(card, "modulate", Color(1.6, 0.35, 0.35, 1.0), 0.12)
	tw.tween_property(card, "modulate", Color(0.5, 0.2, 0.2, 0.0), 0.28)
	tw.chain().tween_callback(func():
		if not is_instance_valid(card):
			return
		if has_replacement:
			card.visible = true
			card.modulate = Color(1.0, 1.0, 1.0, 0.0)
			var tw_in = create_tween()
			tw_in.tween_property(card, "modulate", Color.WHITE, 0.25)
		else:
			card.visible = false
			card.modulate = Color.WHITE
	)

func _ensure_valid_target() -> void:
	if _get_alive_active(selected_target_slot) == null:
		if _get_alive_active("E1") != null:
			selected_target_slot = "E1"
		elif _get_alive_active("E2") != null:
			selected_target_slot = "E2"

# ==============================================================================
#  LOCAL PLAYER ACTIONS (MOVE / RECHARGE / SWITCH / BAG)
# ==============================================================================
func _select_target(slot_key: String) -> void:
	if _get_alive_active(slot_key) == null:
		return
	selected_target_slot = slot_key
	_update_ui()

func _on_move_button_pressed(move_idx: int) -> void:
	if not can_local_act or is_busy or is_battle_over or current_actor_slot != my_slot:
		return
	var att = _get_alive_active(my_slot)
	if not att or move_idx >= att.moves.size():
		return
	var mv = att.moves[move_idx]
	var min_req = max(0, int(mv.min_energy_req))
	if att.current_energy < min_req:
		return
	var spend = selected_energy_move[move_idx]
	if spend < min_req or spend > att.current_energy:
		spend = min(att.current_energy, int(mv.cost))
	_ensure_valid_target()

	can_local_act = false
	is_busy = true
	_set_controls_enabled(false)

	_action_counter += 1
	var rng_seed = int(Time.get_ticks_usec() ^ (round_number * 2654435761) ^ (_action_counter * 40503))
	seed(rng_seed)

	var st_chk = _check_impeding_status(my_slot, att)
	if bool(st_chk["blocked"]):
		OnlineManager.send_coop_action({
			"type": "COOP2V2_SKIP",
			"actor_slot": my_slot,
			"reason": st_chk["reason"],
			"state_sync": _build_full_sync()
		})
		_update_ui()
		_advance_turn_after(1.3)
		return

	_execute_move_core(my_slot, selected_target_slot, mv, spend)
	OnlineManager.send_coop_action({
		"type": "COOP2V2_MOVE",
		"actor_slot": my_slot,
		"target_slot": selected_target_slot,
		"move_idx": move_idx,
		"spend": spend,
		"rng_seed": rng_seed,
		"state_sync": _build_full_sync()
	})
	_advance_turn_after(1.6)

func _on_recover_pressed() -> void:
	if not can_local_act or is_busy or is_battle_over or current_actor_slot != my_slot:
		return
	var att = _get_alive_active(my_slot)
	if not att or att.current_energy >= att.max_energy:
		return
	can_local_act = false
	is_busy = true
	_set_controls_enabled(false)

	var rec = min(att.recover_amount, att.max_energy - att.current_energy)
	att.current_energy += rec
	_log("⚡ [b]%s[/b] +%d⚡ (%d/%d)" % [att.name, rec, att.current_energy, att.max_energy])
	GameData.play_combat_sfx("power up.wav")
	_spawn_floating(my_slot, "+%d⚡" % rec, Color("#FACC15"))
	_update_ui()

	OnlineManager.send_coop_action({
		"type": "COOP2V2_RECHARGE",
		"actor_slot": my_slot,
		"rec": rec,
		"state_sync": _build_full_sync()
	})
	_advance_turn_after(1.2)

func _on_bench_switch_pressed(bench_slot_num: int) -> void:
	if not can_local_act or is_busy or is_battle_over or current_actor_slot != my_slot:
		return
	var b_indices = _get_bench_indices(my_slot)
	if bench_slot_num >= b_indices.size():
		return
	var target_i = b_indices[bench_slot_num]
	var t_arr: Array = teams[my_slot]
	if target_i < 0 or target_i >= t_arr.size() or t_arr[target_i].current_hp <= 0:
		return
	can_local_act = false
	is_busy = true
	_set_controls_enabled(false)

	var old_p = _get_active(my_slot)
	active_idx[my_slot] = target_i
	var new_p = t_arr[target_i]
	GameData.play_combat_sfx("switch")
	_log("🔄 [b]%s[/b]: %s → [b]%s[/b]" % [trainer_names[my_slot], old_p.name if old_p else "PKMN", new_p.name])
	_update_ui()

	OnlineManager.send_coop_action({
		"type": "COOP2V2_SWAP",
		"actor_slot": my_slot,
		"new_idx": target_i,
		"state_sync": _build_full_sync()
	})
	_advance_turn_after(1.2)

func _open_bag_modal() -> void:
	if not can_local_act or is_busy or is_battle_over or current_actor_slot != my_slot:
		return
	var is_es = GameData.is_spanish()
	var cnt = GameData.get_coop_consumable_count()
	_bag_cap_lbl.text = ("📦 Mochila Compartida: %d objetos (puedes curar a tu equipo o al de tu compañero)" if is_es else "📦 Shared Team Bag: %d items (can heal your team or your partner's)") % cnt
	for c in _bag_list_box.get_children():
		c.queue_free()

	var item_defs = [
		["potion", "🧪 " + GameData.get_item_display_name("potion")],
		["super_potion", "🧴 " + GameData.get_item_display_name("super_potion")],
		["revive", "💛 " + GameData.get_item_display_name("revive")],
		["remedy", "💊 " + GameData.get_item_display_name("remedy")],
		["ether", "⚡ " + GameData.get_item_display_name("ether")]
	]
	var any_stock = false
	for idf in item_defs:
		var ik: String = idf[0]
		var stock = int(GameData.coop_inventory.get(ik, 0))
		if stock <= 0:
			continue
		any_stock = true
		var hdr := Label.new()
		hdr.text = "%s (x%d)" % [idf[1], stock]
		hdr.add_theme_font_size_override("font_size", 12)
		hdr.add_theme_color_override("font_color", Color("#FACC15"))
		_bag_list_box.add_child(hdr)

		for ally_sk in [my_slot, partner_slot]:
			var t_arr: Array = teams[ally_sk]
			for idx in range(t_arr.size()):
				var pk = t_arr[idx]
				if not pk:
					continue
				var valid = false
				if ik == "revive":
					valid = (pk.current_hp <= 0)
				elif ik in ["potion", "super_potion"]:
					valid = (pk.current_hp > 0 and pk.current_hp < pk.max_hp)
				elif ik == "ether":
					valid = (pk.current_hp > 0 and pk.current_energy < pk.max_energy)
				elif ik == "remedy":
					valid = (pk.current_hp > 0 and (pk.burn_turns > 0 or pk.is_poisoned or pk.is_paralyzed or pk.is_asleep_turns > 0 or pk.is_frozen or pk.is_confused))
				if not valid:
					continue
				var tb := Button.new()
				tb.custom_minimum_size = Vector2(0, 30)
				tb.add_theme_font_size_override("font_size", 11)
				var owner_tag = ("Tú" if is_es else "You") if ally_sk == my_slot else trainer_names[ally_sk]
				tb.text = "%s [%s]  HP %d/%d  ⚡%d/%d" % [pk.name, owner_tag, pk.current_hp, pk.max_hp, pk.current_energy, pk.max_energy]
				var cap_k = ik
				var cap_sk = ally_sk
				var cap_idx = idx
				tb.pressed.connect(func(): _use_bag_item(cap_k, cap_sk, cap_idx))
				_bag_list_box.add_child(tb)

	if not any_stock:
		var emp := Label.new()
		emp.text = "Mochila vacía (compra en el Campamento)." if is_es else "Bag is empty (buy items at Camp)."
		emp.add_theme_font_size_override("font_size", 12)
		emp.add_theme_color_override("font_color", Color("#94A3B8"))
		_bag_list_box.add_child(emp)
	_bag_modal.visible = true

func _use_bag_item(item_id: String, target_slot: String, member_idx: int) -> void:
	var stock = int(GameData.coop_inventory.get(item_id, 0))
	if stock <= 0:
		return
	var t_arr: Array = teams[target_slot]
	if member_idx < 0 or member_idx >= t_arr.size():
		return
	var pk = t_arr[member_idx]
	GameData.coop_inventory[item_id] = stock - 1
	_bag_modal.visible = false
	can_local_act = false
	is_busy = true
	_set_controls_enabled(false)

	var healed = 0
	if item_id == "potion":
		healed = min(25, pk.max_hp - pk.current_hp)
		pk.current_hp += healed
	elif item_id == "super_potion":
		healed = min(60, pk.max_hp - pk.current_hp)
		pk.current_hp += healed
	elif item_id == "revive":
		pk.current_hp = max(1, int(round(float(pk.max_hp) * 0.5)))
		healed = pk.current_hp
		if _get_alive_active(target_slot) == null:
			active_idx[target_slot] = member_idx
	elif item_id == "ether":
		pk.current_energy = pk.max_energy
	elif item_id == "remedy":
		pk.clear_all_statuses()

	GameData.play_combat_sfx("use")
	_log("🎒 [b]%s[/b]: %s → [b]%s[/b]%s" % [trainer_names[my_slot], GameData.get_item_display_name(item_id), pk.name, (" (+%d HP)" % healed) if healed > 0 else ""])
	if healed > 0:
		_spawn_floating(target_slot, "+%d" % healed, Color("#4ADE80"))
	_update_ui()

	OnlineManager.send_coop_action({
		"type": "COOP2V2_ITEM",
		"actor_slot": my_slot,
		"item_id": item_id,
		"target_slot": target_slot,
		"member_idx": member_idx,
		"healed": healed,
		"state_sync": _build_full_sync()
	})
	_advance_turn_after(1.3)

# ==============================================================================
#  HOST-AUTHORITATIVE 2v2 AI (EVALUATES BOTH P1 & P2 TARGETS)
# ==============================================================================
func _run_enemy_ai_turn(e_slot: String) -> void:
	if is_battle_over or _check_battle_end():
		return
	var e = _get_alive_active(e_slot)
	if not e:
		_advance_turn_after(0.4)
		return

	_action_counter += 1
	var rng_seed = int(Time.get_ticks_usec() ^ (round_number * 2654435761) ^ (_action_counter * 40503))
	seed(rng_seed)

	var ai_diff = GameData.get_effective_battle_difficulty()
	var is_ai_easy = (ai_diff == GameData.DIFFICULTY_EASY)
	var is_ai_hard = (ai_diff == GameData.DIFFICULTY_HARD)

	if not is_ai_easy and int(enemy_super_potions.get(e_slot, 0)) > 0 and (e.max_hp - e.current_hp) >= (25 if is_ai_hard else 35):
		enemy_super_potions[e_slot] = int(enemy_super_potions[e_slot]) - 1
		var healed = min(60, e.max_hp - e.current_hp)
		e.current_hp += healed
		_log("🧪 [b]%s[/b]: Super Potion → [b]%s[/b] (+%d HP)" % [trainer_names[e_slot], e.name, healed])
		GameData.play_combat_sfx("use")
		_spawn_floating(e_slot, "+%d" % healed, Color("#4ADE80"))
		_update_ui()
		OnlineManager.send_coop_action({
			"type": "COOP2V2_AI_POTION", "actor_slot": e_slot, "healed": healed, "state_sync": _build_full_sync()
		})
		_advance_turn_after(1.3)
		return

	var st_chk = _check_impeding_status(e_slot, e)
	if bool(st_chk["blocked"]):
		OnlineManager.send_coop_action({
			"type": "COOP2V2_SKIP", "actor_slot": e_slot, "reason": st_chk["reason"], "state_sync": _build_full_sync()
		})
		_update_ui()
		_advance_turn_after(1.2)
		return

	var targets: Array[String] = []
	if _get_alive_active("P1") != null: targets.append("P1")
	if _get_alive_active("P2") != null: targets.append("P2")
	if targets.is_empty():
		_check_battle_end()
		return

	var best_score: float = -1.0
	var best_mi: int = -1
	var best_tgt: String = targets[0]
	var best_spend: int = 0
	var valid_opts: Array = []

	for mi in range(e.moves.size()):
		var mv = e.moves[mi]
		if not mv or e.current_energy < max(0, int(mv.min_energy_req)):
			continue
		var spend = min(e.current_energy, int(mv.cost))
		for t_sk in targets:
			var def = _get_alive_active(t_sk)
			if not def: continue
			valid_opts.append([mi, t_sk, spend])
			var sc: float = 0.0
			if mv.base_damage > 0:
				var pred = _predict_damage(e, def, mv, spend)
				sc = float(pred)
				if pred >= def.current_hp:
					sc += 100.0
			else:
				if mv.effect_type in ["HEAL", "REST_HEAL"] and e.current_hp < int(float(e.max_hp) * 0.55):
					sc = 35.0
				elif mv.name != e.last_move_used and spend == int(mv.cost):
					sc = 14.0
			if sc > best_score:
				best_score = sc
				best_mi = mi
				best_tgt = t_sk
				best_spend = spend

	if is_ai_easy and not valid_opts.is_empty() and randf() < 0.38:
		var rpick = valid_opts[randi() % valid_opts.size()]
		best_mi = int(rpick[0])
		best_tgt = str(rpick[1])
		best_spend = int(rpick[2])
		best_score = maxf(best_score, 1.0)

	if best_mi == -1 or (best_score <= 0.0 and e.current_energy < e.max_energy):
		var rec = min(e.recover_amount, e.max_energy - e.current_energy)
		e.current_energy += rec
		_log("⚡ [b]%s[/b] +%d⚡ (%d/%d)" % [e.name, rec, e.current_energy, e.max_energy])
		GameData.play_combat_sfx("power up.wav")
		_spawn_floating(e_slot, "+%d⚡" % rec, Color("#FACC15"))
		_update_ui()
		OnlineManager.send_coop_action({
			"type": "COOP2V2_RECHARGE", "actor_slot": e_slot, "rec": rec, "state_sync": _build_full_sync()
		})
		_advance_turn_after(1.2)
		return

	_execute_move_core(e_slot, best_tgt, e.moves[best_mi], best_spend)
	OnlineManager.send_coop_action({
		"type": "COOP2V2_MOVE",
		"actor_slot": e_slot,
		"target_slot": best_tgt,
		"move_idx": best_mi,
		"spend": best_spend,
		"rng_seed": rng_seed,
		"state_sync": _build_full_sync()
	})
	_advance_turn_after(1.6)

# ==============================================================================
#  ONLINE SYNC (FULL 4-TEAM SNAPSHOT + REMOTE REPLAY)
# ==============================================================================
func _ser_pkmn(p) -> Dictionary:
	if not p: return {}
	return {
		"hp": int(p.current_hp), "en": int(p.current_energy), "exp": int(p.current_exp),
		"bt": int(p.burn_turns), "bd": int(p.burn_dmg), "ibr": int(p.immune_burn_rounds),
		"psn": bool(p.is_poisoned), "psnt": int(p.poison_turns), "tox": bool(p.toxic_envenomed), "tc": int(p.toxic_counter), "ipnr": int(p.immune_poison_rounds),
		"par": bool(p.is_paralyzed), "pt": int(p.paralyze_turns), "ipr": int(p.immune_paralyze_rounds),
		"slp": int(p.is_asleep_turns), "isr": int(p.immune_sleep_rounds),
		"frz": bool(p.is_frozen), "fzt": int(p.frozen_turns), "ifr": int(p.immune_freeze_rounds),
		"cnf": bool(p.is_confused), "cft": int(p.confused_turns), "icr": int(p.immune_confusion_rounds),
		"sd": int(p.is_seeded_turns),
		"fl": bool(p.is_flinched), "sr": int(p.shield_reduction), "st": int(p.shield_turns),
		"db": int(p.damage_buff), "dbt": int(p.damage_buff_turns),
		"spd": int(p.speed), "ts": int(p.temp_speed_mod), "smr": int(p.speed_mod_expires_round)
	}

func _apply_ser_pkmn(p, d: Dictionary) -> void:
	if not p or d.is_empty(): return
	p.current_hp = clampi(int(d.get("hp", p.current_hp)), 0, p.max_hp)
	p.current_energy = clampi(int(d.get("en", p.current_energy)), 0, p.max_energy)
	p.burn_turns = int(d.get("bt", p.burn_turns))
	p.burn_dmg = int(d.get("bd", p.burn_dmg))
	p.immune_burn_rounds = int(d.get("ibr", p.immune_burn_rounds))
	p.is_poisoned = bool(d.get("psn", p.is_poisoned))
	p.poison_turns = int(d.get("psnt", p.poison_turns))
	p.toxic_envenomed = bool(d.get("tox", p.toxic_envenomed))
	p.toxic_counter = int(d.get("tc", p.toxic_counter))
	p.immune_poison_rounds = int(d.get("ipnr", p.immune_poison_rounds))
	p.is_paralyzed = bool(d.get("par", p.is_paralyzed))
	p.paralyze_turns = int(d.get("pt", p.paralyze_turns))
	p.immune_paralyze_rounds = int(d.get("ipr", p.immune_paralyze_rounds))
	p.is_asleep_turns = int(d.get("slp", p.is_asleep_turns))
	p.immune_sleep_rounds = int(d.get("isr", p.immune_sleep_rounds))
	p.is_frozen = bool(d.get("frz", p.is_frozen))
	p.frozen_turns = int(d.get("fzt", p.frozen_turns))
	p.immune_freeze_rounds = int(d.get("ifr", p.immune_freeze_rounds))
	p.is_confused = bool(d.get("cnf", p.is_confused))
	p.confused_turns = int(d.get("cft", p.confused_turns))
	p.immune_confusion_rounds = int(d.get("icr", p.immune_confusion_rounds))
	p.is_seeded_turns = int(d.get("sd", p.is_seeded_turns))
	p.is_flinched = bool(d.get("fl", p.is_flinched))
	p.shield_reduction = int(d.get("sr", p.shield_reduction))
	p.shield_turns = int(d.get("st", p.shield_turns))
	p.damage_buff = int(d.get("db", p.damage_buff))
	p.damage_buff_turns = int(d.get("dbt", p.damage_buff_turns))
	if d.has("spd"): p.speed = int(d["spd"])
	if d.has("ts"): p.temp_speed_mod = int(d["ts"])
	if d.has("smr"): p.speed_mod_expires_round = int(d["smr"])

func _build_full_sync() -> Dictionary:
	var t_snap: Dictionary = {}
	for sk in ["P1", "P2", "E1", "E2"]:
		var arr: Array = []
		for p in teams[sk]:
			arr.append(_ser_pkmn(p))
		t_snap[sk] = arr
	return {
		"teams": t_snap,
		"active": active_idx.duplicate(),
		"shared_inv": GameData.coop_inventory.duplicate(),
		"sand": sandstorm_turns, "hail": hail_turns, "grass": grassy_terrain_turns, "trick": trick_room_turns
	}

func _apply_full_sync(sync: Dictionary) -> void:
	if sync.is_empty(): return
	if sync.has("shared_inv") and typeof(sync["shared_inv"]) == TYPE_DICTIONARY:
		GameData.apply_shared_coop_inventory(sync["shared_inv"])
	var t_snap = sync.get("teams", {})
	if typeof(t_snap) == TYPE_DICTIONARY:
		for sk in ["P1", "P2", "E1", "E2"]:
			var arr = t_snap.get(sk, [])
			if typeof(arr) == TYPE_ARRAY:
				for i in range(min(arr.size(), teams[sk].size())):
					if typeof(arr[i]) == TYPE_DICTIONARY:
						_apply_ser_pkmn(teams[sk][i], arr[i])
	var act_s = sync.get("active", {})
	if typeof(act_s) == TYPE_DICTIONARY:
		for sk in ["P1", "P2", "E1", "E2"]:
			if act_s.has(sk):
				active_idx[sk] = int(act_s[sk])
	sandstorm_turns = int(sync.get("sand", sandstorm_turns))
	hail_turns = int(sync.get("hail", hail_turns))
	grassy_terrain_turns = int(sync.get("grass", grassy_terrain_turns))
	trick_room_turns = int(sync.get("trick", trick_room_turns))
	# Ensure local player also receives KO drops & EXP for any enemy defeated in remote snapshot
	for esk in ["E1", "E2"]:
		var e_arr: Array = teams[esk]
		for ei in range(e_arr.size()):
			var ep = e_arr[ei]
			var ko_key = "%s_%d" % [esk, ei]
			if ep and ep.current_hp <= 0 and not defeated_enemy_keys.has(ko_key):
				defeated_enemy_keys[ko_key] = true
				var drop = GameData.calculate_pkmn_defeat_reward(ep.rarity, ep.stage)
				var c_diff_r = GameData.get_effective_battle_difficulty()
				combat_earned_gold += GameData.scale_reward_by_difficulty(int(drop.get("gold", 0)), c_diff_r, false)
				combat_earned_diamonds += GameData.scale_reward_by_difficulty(int(drop.get("diamonds", 0)), c_diff_r, true)
				var my_act = _get_alive_active(my_slot)
				if my_act:
					var req = my_act.get_required_exp()
					if req > 0:
						my_act.current_exp = min(req, my_act.current_exp + 1)
	_ensure_valid_target()
	_update_ui()

func _on_coop_action_received(action: Dictionary) -> void:
	if is_battle_over:
		return
	pending_coop_actions.append(action)
	_try_process_next_remote_action()

func _try_process_next_remote_action() -> void:
	if is_battle_over or is_processing_remote or not is_waiting_for_remote or pending_coop_actions.is_empty():
		return
	var act: Dictionary = pending_coop_actions.pop_front()
	is_processing_remote = true
	is_waiting_for_remote = false

	var a_type = str(act.get("type", ""))
	var a_slot = str(act.get("actor_slot", current_actor_slot))
	var sync_d: Dictionary = act.get("state_sync", {}) if typeof(act.get("state_sync", {})) == TYPE_DICTIONARY else {}

	if a_type == "COOP2V2_MOVE":
		var rng_s = int(act.get("rng_seed", 0))
		if rng_s != 0: seed(rng_s)
		var att = _get_alive_active(a_slot)
		var mi = int(act.get("move_idx", 0))
		var tgt = str(act.get("target_slot", "E1"))
		var sp = int(act.get("spend", 0))
		if att and mi >= 0 and mi < att.moves.size():
			_execute_move_core(a_slot, tgt, att.moves[mi], sp)
		_apply_full_sync(sync_d)
	elif a_type == "COOP2V2_RECHARGE":
		var rec = int(act.get("rec", 0))
		var att = _get_alive_active(a_slot)
		if att:
			_log("⚡ [b]%s[/b] +%d⚡" % [att.name, rec])
			GameData.play_combat_sfx("power up.wav")
			_spawn_floating(a_slot, "+%d⚡" % rec, Color("#FACC15"))
		_apply_full_sync(sync_d)
	elif a_type == "COOP2V2_SWAP":
		var new_i = int(act.get("new_idx", 0))
		if new_i >= 0 and new_i < teams[a_slot].size():
			_log("🔄 [b]%s[/b] → [b]%s[/b]" % [trainer_names[a_slot], teams[a_slot][new_i].name])
			GameData.play_combat_sfx("switch")
		_apply_full_sync(sync_d)
	elif a_type == "COOP2V2_ITEM":
		var item_id = str(act.get("item_id", "potion"))
		var tgt_sk = str(act.get("target_slot", a_slot))
		var healed = int(act.get("healed", 0))
		_log("🎒 [b]%s[/b]: %s" % [trainer_names[a_slot], GameData.get_item_display_name(item_id)])
		GameData.play_combat_sfx("use")
		if healed > 0:
			_spawn_floating(tgt_sk, "+%d" % healed, Color("#4ADE80"))
		_apply_full_sync(sync_d)
	elif a_type == "COOP2V2_AI_POTION":
		var healed = int(act.get("healed", 60))
		_log("🧪 [b]%s[/b]: Super Potion (+%d HP)" % [trainer_names[a_slot], healed])
		GameData.play_combat_sfx("use")
		_spawn_floating(a_slot, "+%d" % healed, Color("#4ADE80"))
		_apply_full_sync(sync_d)
	else:
		_apply_full_sync(sync_d)

	is_processing_remote = false
	_advance_turn_after(1.4)

func _on_coop_partner_left() -> void:
	if is_battle_over:
		return
	_partner_disconnected = true
	is_battle_over = true
	is_victory = false
	GameData.online_coop_return_to_camp = false
	_show_game_over(
		GameData.tr_text("🤝 PARTNER DISCONNECTED", "🤝 COMPAÑERO DESCONECTADO"),
		GameData.tr_text("Your Co-op partner left the room.", "Tu compañero Co-op salió de la sala."),
		GameData.tr_text("⬅ Online Hub", "⬅ Menú Online")
	)

# ==============================================================================
#  VICTORY / DEFEAT / FULL INDIVIDUAL REWARDS
# ==============================================================================
func _team_has_alive(slot_key: String) -> bool:
	for p in teams[slot_key]:
		if p and p.current_hp > 0:
			return true
	return false

func _check_battle_end() -> bool:
	if is_battle_over:
		return true
	var allies_alive = _team_has_alive("P1") or _team_has_alive("P2")
	var enemies_alive = _team_has_alive("E1") or _team_has_alive("E2")
	if not allies_alive:
		_finish_battle(false)
		return true
	if not enemies_alive:
		_finish_battle(true)
		return true
	return false

func _sync_my_team_to_gamedata(won: bool) -> void:
	var my_arr: Array = teams[my_slot]
	var out: Array = []
	for i in range(my_arr.size()):
		var p = my_arr[i]
		if not p: continue
		var prev_dict: Dictionary = GameData.coop_my_team_state[i] if i < GameData.coop_my_team_state.size() else {}
		var keep_target = int(prev_dict.get("target_evo_id", -1))
		var keep_path = prev_dict.get("evo_path", []).duplicate() if (prev_dict.get("evo_path") is Array) else []
		var entry := {
			"id": p.id, "target_evo_id": keep_target, "evo_path": keep_path,
			"name": p.name, "stage": p.stage, "type": p.type,
			"speed": p.speed, "texture_path": p.texture_path,
			"max_hp": p.max_hp, "current_hp": max(0, p.current_hp),
			"current_exp": p.current_exp,
			"burn_turns": 0, "is_poisoned": false,
			"is_flinched": false, "held_item": p.held_item
		}
		var req = GameData.get_required_exp_for_team_member(entry)
		var new_exp = p.current_exp
		if won and req > 0 and p.current_hp > 0:
			new_exp = min(req, new_exp + 1)
		entry["current_exp"] = new_exp
		entry["max_exp"] = req
		out.append(GameData.normalize_campaign_pokemon_state(entry))
	if not out.is_empty():
		GameData.coop_my_team_state = out

func _finish_battle(won: bool) -> void:
	is_battle_over = true
	is_victory = won
	_set_controls_enabled(false)
	_sync_my_team_to_gamedata(won)

	var is_es = GameData.is_spanish()
	var adv_id = GameData.coop_adventure_id
	var m_num = GameData.coop_match_number
	var total_m = _CoopData.get_total_matches(adv_id)
	var m_info = _CoopData.get_match_info(adv_id, m_num, is_es, GameData.coop_boss_legendary_id, "", GameData)

	GameData.stats_battles_total += 1
	var win_diff = GameData.get_effective_battle_difficulty()
	var is_ranked_win = (win_diff != GameData.DIFFICULTY_EASY)
	if won:
		if is_ranked_win:
			GameData.stats_battles_won += 1
			GameData.stats_coop_battles_won += 1
			if win_diff == GameData.DIFFICULTY_HARD:
				GameData.stats_hard_wins += 1
		var s_gold = GameData.scale_reward_by_difficulty(int(m_info.get("reward_gold", 20)), win_diff, false)
		var s_diam = GameData.scale_reward_by_difficulty(int(m_info.get("reward_diamonds", 2)), win_diff, false)
		var total_g = combat_earned_gold + s_gold
		var total_d = combat_earned_diamonds + s_diam
		GameData.add_active_campaign_gold(total_g)
		GameData.player_diamonds += total_d
		var is_final = (m_num >= total_m)
		if is_final:
			GameData.coop_run_completed = true
			if is_ranked_win:
				GameData.stats_coop_clears += 1
		OnlineManager.finish_coop_battle_to_camp(true, GameData.coop_my_team_state, total_m)
		GameData.online_coop_return_to_camp = true
		GameData.save_profile()
		var hdr = ("👑 ¡CAMPAÑA CO-OP 2v2 COMPLETADA!" if is_es else "👑 CO-OP 2v2 CAMPAIGN CONQUERED!") if is_final else (("🤝 ¡COMBATE 2v2 (%d/%d) SUPERADO!" if is_es else "🤝 CO-OP 2v2 BATTLE (%d/%d) CLEARED!") % [m_num, total_m])
		var diff_line = "\n🎚️ " + GameData.get_difficulty_badge_short(win_diff)
		var body = (
			"¡Victoria cooperativa contra %s!%s\n💰 Recompensa: +%dG (Oro total: %dG)\n💎 Diamantes: +%d💎 (Total: %d💎)\n\nRegresen al Campamento para curar, evolucionar y marcar Listo." if is_es else
			"Co-op victory over %s!%s\n💰 Reward: +%dG (Total Gold: %dG)\n💎 Diamonds: +%d💎 (Total: %d💎)\n\nReturn to Camp to heal, evolve, and Ready Up."
		) % [str(m_info.get("title", "")), diff_line, total_g, GameData.get_active_campaign_gold(), total_d, GameData.player_diamonds]
		_show_game_over(hdr, body, "⛺ Volver al Campamento Co-op" if is_es else "⛺ Return to Co-op Camp")
	else:
		GameData.add_active_campaign_gold(combat_earned_gold)
		GameData.player_diamonds += combat_earned_diamonds
		OnlineManager.finish_coop_battle_to_camp(false, GameData.coop_my_team_state, total_m)
		GameData.online_coop_return_to_camp = true
		GameData.save_profile()
		var body = (
			"Ambos equipos aliados cayeron en el Combate %d/%d.\n💰 Botín conservado: +%dG | 💎 +%d💎\n\nRegresen al Campamento para usar Revivir/Pociones y reintentarlo." if is_es else
			"Both allied teams fell in Battle %d/%d.\n💰 Preserved Loot: +%dG | 💎 +%d💎\n\nReturn to Camp to Revive/Heal and retry together."
		) % [m_num, total_m, combat_earned_gold, combat_earned_diamonds]
		_show_game_over("💀 DERROTA EN 2v2" if is_es else "💀 2v2 DEFEAT", body, "⛺ Volver al Campamento Co-op" if is_es else "⛺ Return to Co-op Camp")

func _show_game_over(title: String, body: String, btn_txt: String) -> void:
	_go_title_lbl.text = title
	_go_body_lbl.text = body
	_go_btn.text = btn_txt
	_game_over_modal.visible = true

func _on_leave_battle_pressed() -> void:
	if not is_battle_over:
		OnlineManager.leave_coop_room()
		GameData.online_coop_return_to_camp = false
	_return_to_camp_or_menu()

func _return_to_camp_or_menu() -> void:
	GameData.is_online_coop_mode = false
	GameData.is_campaign_mode = false
	if _bgm_player and _bgm_player.playing:
		_bgm_player.stop()
	get_tree().call_deferred("change_scene_to_file", "res://scenes/main_menu.tscn")

# ==============================================================================
#  UI UPDATES & VISUAL FEEDBACK
# ==============================================================================
func _get_bench_indices(slot_key: String) -> Array[int]:
	var res: Array[int] = []
	var act_i = int(active_idx.get(slot_key, -1))
	var t_arr: Array = teams[slot_key]
	for i in range(t_arr.size()):
		if i != act_i:
			res.append(i)
	return res

func _update_ui() -> void:
	var is_es = GameData.is_spanish()
	for sk in ["P1", "P2", "E1", "E2"]:
		var ui: Dictionary = _slot_ui[sk]
		var panel: PanelContainer = ui["panel"]
		var is_enemy = not _is_ally_slot(sk)
		var pk = _get_active(sk)
		var is_acting = (sk == current_actor_slot and not is_battle_over)
		var is_targeted = (is_enemy and sk == selected_target_slot and pk != null and pk.current_hp > 0)

		var border_col = Color("#FACC15") if is_acting else (Color("#F87171") if is_targeted else (Color("#475569") if (pk == null or pk.current_hp <= 0) else (Color("#4ADE80") if sk == my_slot else (Color("#38BDF8") if not is_enemy else Color("#991B1B")))))
		panel.add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.08, 0.11, 0.17, 0.94), border_col, 8, 3 if (is_acting or is_targeted) else 1, 5, 5))

		var owner_tag = trainer_names[sk]
		if sk == my_slot:
			owner_tag = ("🟢 TÚ (%s)" if is_es else "🟢 YOU (%s)") % owner_tag
		elif sk == partner_slot:
			owner_tag = "🤝 %s" % owner_tag
		else:
			owner_tag = "🔴 %s" % owner_tag
		(ui["owner_lbl"] as Label).text = owner_tag

		var tpill: Label = ui["target_pill"]
		tpill.visible = is_targeted
		tpill.text = "🎯"

		var card: Control = ui["card"]
		var exp_bar: ProgressBar = ui.get("exp_bar", null)
		var exp_lbl: Label = ui.get("exp_lbl", null)
		if pk and pk.current_hp > 0:
			panel.modulate = Color.WHITE
			if card:
				card.visible = true
				if card.has_method("setup"):
					card.setup(pk, is_enemy)
			var sfx = ui["status_fx"]
			if sfx and sfx.has_method("update_statuses"):
				sfx.update_statuses(pk)
			var lvl_tag = " Lv.%d" % maxi(1, int(pk.level)) if ("level" in pk) else ""
			(ui["name_lbl"] as Label).text = "%s%s • %d" % [pk.name, lvl_tag, _effective_speed(pk)]
			(ui["type_ico"] as TextureRect).texture = GameData.get_type_icon_texture(pk.type)
			var tlbl: Label = ui["type_lbl"]
			var nat_short = GameData.get_nature_display_name(str(pk.nature) if ("nature" in pk) else "neutral")
			tlbl.text = "%s · 🍃 %s" % [pk.type, nat_short]
			tlbl.add_theme_color_override("font_color", GameData.get_type_primary_color(pk.type))

			_apply_hp_bar_style(ui["hp_bar"], pk.current_hp, pk.max_hp)
			(ui["hp_lbl"] as Label).text = "❤️ %d / %d" % [pk.current_hp, pk.max_hp]
			(ui["en_lbl"] as Label).text = "⚡ %d / %d" % [pk.current_energy, pk.max_energy]

			if exp_bar and exp_lbl:
				var req_exp = pk.get_required_exp()
				var exp_bg := StyleBoxFlat.new()
				exp_bg.bg_color = Color(0.08, 0.12, 0.20, 1.0)
				exp_bg.set_corner_radius_all(2)
				exp_bar.add_theme_stylebox_override("background", exp_bg)
				var exp_fill := StyleBoxFlat.new()
				exp_fill.set_corner_radius_all(2)
				if req_exp <= 0:
					exp_bar.max_value = 1
					exp_bar.value = 1
					exp_fill.bg_color = Color("#38BDF8")
					exp_lbl.text = "⭐ EXP: MÁX" if is_es else "⭐ EXP: MAX"
					exp_lbl.add_theme_color_override("font_color", Color("#7DD3FC"))
				else:
					exp_bar.max_value = req_exp
					exp_bar.value = min(req_exp, pk.current_exp)
					if pk.current_exp >= req_exp:
						exp_fill.bg_color = Color("#FACC15")
						exp_lbl.text = "⭐ EXP %d/%d (¡Evo!)" % [req_exp, req_exp]
						exp_lbl.add_theme_color_override("font_color", Color("#FACC15"))
					else:
						exp_fill.bg_color = Color("#60A5FA")
						exp_lbl.text = "⭐ EXP: %d / %d" % [pk.current_exp, req_exp]
						exp_lbl.add_theme_color_override("font_color", Color("#93C5FD"))
				exp_bar.add_theme_stylebox_override("fill", exp_fill)

			var sts: Array[String] = []
			if pk.burn_turns > 0: sts.append("🔥")
			if pk.is_poisoned: sts.append("🟣")
			if pk.is_paralyzed: sts.append("⚡")
			if pk.is_asleep_turns > 0: sts.append("💤")
			if pk.is_frozen: sts.append("❄️")
			if pk.is_confused: sts.append("🌀")
			if pk.shield_turns > 0: sts.append("🛡️")
			(ui["st_lbl"] as Label).text = " ".join(sts)
		else:
			panel.modulate = Color(0.60, 0.60, 0.66, 0.72)
			if card:
				card.visible = false
			var sfx_ko = ui["status_fx"]
			if sfx_ko and sfx_ko.has_method("clear_all"):
				sfx_ko.clear_all()
			(ui["name_lbl"] as Label).text = "💀 FUERA DE COMBATE" if is_es else "💀 DEFEATED"
			(ui["type_ico"] as TextureRect).texture = null
			(ui["type_lbl"] as Label).text = ""
			_apply_hp_bar_style(ui["hp_bar"], 0, 1)
			(ui["hp_lbl"] as Label).text = "💀 0 / 0"
			(ui["en_lbl"] as Label).text = ""
			if exp_bar and exp_lbl:
				exp_bar.value = 0
				exp_lbl.text = ""
			(ui["st_lbl"] as Label).text = ""

		var b_dots: Array[String] = []
		var b_idxs = _get_bench_indices(sk)
		for bi in b_idxs:
			var bp = teams[sk][bi]
			if bp:
				b_dots.append(("🟢" if bp.current_hp > 0 else "💀") + bp.name.substr(0, 7))
		(ui["bench_lbl"] as Label).text = ("Banca: " if is_es else "Bench: ") + (", ".join(b_dots) if not b_dots.is_empty() else "—")

	# Update Top Target Selector buttons
	for pair in [["E1", _target_btn_e1], ["E2", _target_btn_e2]]:
		var esk: String = pair[0]
		var tbtn: Button = pair[1]
		var ep = _get_alive_active(esk)
		tbtn.disabled = (ep == null)
		tbtn.text = ("🎯 " if selected_target_slot == esk else "") + (ep.name if ep else "KO")
		if selected_target_slot == esk and ep != null:
			_UIStyle.apply_button(tbtn, Color("#991B1B"), Color("#FACC15"), 6, 2)
		else:
			_UIStyle.apply_button(tbtn, Color("#1E293B"), Color("#475569"), 6, 1)

	# Update Moves & ALWAYS-VISIBLE Energy Option Chips!
	var my_p = _get_alive_active(my_slot)
	var tgt_p = _get_alive_active(selected_target_slot)
	for mi in range(2):
		var mb: Button = _move_btns[mi]
		var sbox: HBoxContainer = _move_slot_boxes[mi]
		for c in sbox.get_children():
			c.queue_free()
		if my_p and mi < my_p.moves.size():
			var mv = my_p.moves[mi]
			var min_req = max(0, int(mv.min_energy_req))
			var max_c = max(min_req, int(mv.cost))
			if selected_energy_move[mi] < min_req or selected_energy_move[mi] > min(my_p.current_energy, max_c):
				selected_energy_move[mi] = min(my_p.current_energy, max_c)
			var sp = max(min_req, selected_energy_move[mi])
			var pred = _predict_damage(my_p, tgt_p, mv, sp) if (tgt_p and mv.base_damage > 0) else 0
			var eff_s = ""
			if tgt_p and mv.base_damage > 0:
				if GameData.types_match(tgt_p.weakness, mv.type): eff_s = " (x2!)"
				elif GameData.is_attack_resisted(tgt_p.type, tgt_p.resistant, mv.type): eff_s = " (x0.5)"
			mb.text = "%s [%s]\n%s • %d⚡" % [mv.name, mv.type, ("%d DMG%s" % [pred, eff_s]) if mv.base_damage > 0 else ("Efecto" if is_es else "Effect"), sp]
			var t_col = GameData.get_type_primary_color(mv.type)
			GameData.apply_gba_button_style(mb, t_col.darkened(0.45), t_col.lightened(0.25))
			mb.disabled = (not can_local_act) or (my_p.current_energy < min_req)

			# ALWAYS show clear energy option chips below every move!
			if max_c == 0:
				var eb0 := Button.new()
				eb0.text = "0⚡ %s" % ("Gratis" if is_es else "Free")
				eb0.custom_minimum_size = Vector2(64, 24)
				eb0.add_theme_font_size_override("font_size", 10)
				eb0.disabled = not can_local_act
				_UIStyle.apply_button(eb0, Color("#0F766E"), Color("#2DD4BF"), 5, 1)
				sbox.add_child(eb0)
			else:
				var start_opt = max(1, min_req)
				for e_opt in range(start_opt, max_c + 1):
					var eb := Button.new()
					eb.text = "%d⚡" % e_opt
					eb.custom_minimum_size = Vector2(36, 24)
					eb.add_theme_font_size_override("font_size", 10)
					var affordable = (my_p.current_energy >= e_opt)
					eb.disabled = (not can_local_act) or (not affordable)
					var is_sel = (sp == e_opt and affordable)
					if is_sel:
						_UIStyle.apply_button(eb, Color("#B45309"), Color("#FACC15"), 5, 2)
					elif affordable:
						_UIStyle.apply_button(eb, Color("#1E3A5F"), Color("#60A5FA"), 5, 1)
					else:
						_UIStyle.apply_button(eb, Color("#1E293B"), Color("#475569"), 5, 1)
					var cap_mi = mi
					var cap_e = e_opt
					eb.pressed.connect(func():
						selected_energy_move[cap_mi] = cap_e
						_update_ui()
					)
					sbox.add_child(eb)
		else:
			mb.text = "—"
			mb.disabled = true

	# Update Recharge & Bag
	if my_p:
		_btn_recover.text = "⚡ +%d⚡" % my_p.recover_amount
		_btn_recover.disabled = (not can_local_act) or (my_p.current_energy >= my_p.max_energy)
	else:
		_btn_recover.disabled = true

	_btn_bag.text = "🎒 %s (%d)" % ["Mochila" if is_es else "Bag", GameData.get_coop_consumable_count()]
	_btn_bag.disabled = not can_local_act

	# Update Separated Bench Panel Cards
	var my_b = _get_bench_indices(my_slot)
	for bi in range(_bench_cards.size()):
		var bc: Dictionary = _bench_cards[bi]
		var btn: Button = bc["btn"]
		if bi < my_b.size():
			var bp = teams[my_slot][my_b[bi]]
			var alive = (bp.current_hp > 0)
			btn.visible = true
			btn.disabled = (not can_local_act) or (not alive)
			var pb_path = "res://assets/ui/pokeball_faint.png" if not alive else ("res://assets/ui/pokeball_active.png" if (can_local_act and alive) else "res://assets/ui/pokeball_normal.png")
			if ResourceLoader.exists(pb_path):
				(bc["pb_ico"] as TextureRect).texture = load(pb_path)
			(bc["type_ico"] as TextureRect).texture = GameData.get_type_icon_texture(bp.type)
			(bc["name_lbl"] as Label).text = bp.name
			(bc["en_lbl"] as Label).text = "⚡%d/%d" % [bp.current_energy, bp.max_energy] if alive else ""
			_apply_hp_bar_style(bc["hp_bar"], bp.current_hp, bp.max_hp)
			(bc["hp_lbl"] as Label).text = ("%d/%d" % [bp.current_hp, bp.max_hp]) if alive else "💀 KO"
			_UIStyle.apply_button(btn, Color("#0F233D") if (can_local_act and alive) else Color("#111827"), Color("#38BDF8") if alive else Color("#475569"), 6, 1)
		else:
			btn.visible = false

func _set_controls_enabled(enabled: bool) -> void:
	var allow = enabled and can_local_act and not is_busy and not is_battle_over and (current_actor_slot == my_slot)
	for mb in _move_btns:
		if not allow: mb.disabled = true
	if _btn_recover and not allow: _btn_recover.disabled = true
	if _btn_bag: _btn_bag.disabled = not allow
	for bc in _bench_cards:
		if not allow:
			(bc["btn"] as Button).disabled = true
	if allow:
		_update_ui()

func _animate_hit(actor_slot: String, target_slot: String, dmg: int, col: Color) -> void:
	if _slot_ui.has(target_slot):
		var card: Control = _slot_ui[target_slot]["card"]
		if is_instance_valid(card):
			var orig_x = card.position.x
			var tw = create_tween()
			tw.tween_property(card, "modulate", Color(1.8, 0.4, 0.4), 0.10)
			tw.parallel().tween_property(card, "position:x", orig_x + 6.0, 0.06)
			tw.tween_property(card, "position:x", orig_x - 6.0, 0.06)
			tw.tween_property(card, "position:x", orig_x, 0.06)
			tw.parallel().tween_property(card, "modulate", Color.WHITE, 0.22)
	_spawn_floating(target_slot, "-%d" % dmg, col)
	if _slot_ui.has(actor_slot):
		var acard: Control = _slot_ui[actor_slot]["card"]
		if is_instance_valid(acard):
			var orig_y = acard.position.y
			var dy = -12.0 if _is_ally_slot(actor_slot) else 12.0
			var tw2 = create_tween()
			tw2.tween_property(acard, "position:y", orig_y + dy, 0.10)
			tw2.tween_property(acard, "position:y", orig_y, 0.14)

func _spawn_floating(slot_key: String, txt: String, col: Color) -> void:
	if not _slot_ui.has(slot_key) or not is_instance_valid(_floating_layer):
		return
	var card: Control = _slot_ui[slot_key]["card"]
	if not is_instance_valid(card):
		return
	var lbl := Label.new()
	lbl.text = txt
	lbl.add_theme_font_size_override("font_size", 16)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl.add_theme_constant_override("outline_size", 4)
	_floating_layer.add_child(lbl)
	lbl.global_position = card.global_position + Vector2(card.size.x * 0.25, card.size.y * 0.25)
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 36.0, 0.85)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.85)
	tw.chain().tween_callback(lbl.queue_free)

func _log(bbcode_line: String) -> void:
	_current_round_log_lines.append(bbcode_line)
	if _current_round_log_lines.size() > 14:
		_current_round_log_lines.pop_front()
	if _log_rtl:
		_log_rtl.text = "\n".join(_current_round_log_lines)

# ==============================================================================
#  POLISHED IN-BATTLE SETTINGS MODAL (CO-OP 2v2 — LIVE AUDIO, LANG & GBA FRAMES)
# ==============================================================================
var _coop_settings_modal: Control = null
var _coop_settings_panel: PanelContainer = null
var _coop_settings_refresh_cb: Callable = Callable()

func _refresh_coop_arena_frames() -> void:
	var ef = find_child("EnemySectionFrame", true, false)
	if ef is PanelContainer:
		GameData.apply_gba_frame(ef, "", 8, 6, 0.90)
	var cf = find_child("CenterLogFrame", true, false)
	if cf is PanelContainer:
		GameData.apply_gba_frame(cf, "", 10, 6, 0.91)
	var pf = find_child("PlayerSectionFrame", true, false)
	if pf is PanelContainer:
		GameData.apply_gba_frame(pf, "", 8, 6, 0.90)
	if _coop_settings_panel and is_instance_valid(_coop_settings_panel):
		GameData.apply_gba_frame(_coop_settings_panel, "", 14, 12, 0.98)

func _open_coop_settings_modal() -> void:
	GameData.play_combat_sfx("hit_normal")
	if _coop_settings_modal and is_instance_valid(_coop_settings_modal):
		if _coop_settings_refresh_cb.is_valid():
			_coop_settings_refresh_cb.call()
		_coop_settings_modal.visible = true
		return

	_coop_settings_modal = Control.new()
	_coop_settings_modal.name = "CoopSettingsModal"
	_coop_settings_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_coop_settings_modal.z_index = 65
	_coop_settings_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_coop_settings_modal)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.04, 0.08, 0.86)
	_coop_settings_modal.add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_coop_settings_modal.add_child(center)

	var vp_w = get_viewport_rect().size.x
	var panel_w = clampf(vp_w - 24.0, 320.0, 450.0) if vp_w > 0 else 420.0
	_coop_settings_panel = PanelContainer.new()
	_coop_settings_panel.custom_minimum_size = Vector2(panel_w, 0)
	GameData.apply_gba_frame(_coop_settings_panel, "", 14, 12, 0.98)
	center.add_child(_coop_settings_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_coop_settings_panel.add_child(vb)

	# Header
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 6)
	vb.add_child(hdr)

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 2)
	hdr.add_child(title_box)

	var title_lbl := Label.new()
	title_lbl.add_theme_font_size_override("font_size", 15)
	title_lbl.add_theme_color_override("font_color", Color("#FFE066"))
	title_box.add_child(title_lbl)

	var sub_lbl := Label.new()
	sub_lbl.add_theme_font_size_override("font_size", 10)
	sub_lbl.add_theme_color_override("font_color", Color("#94A3B8"))
	title_box.add_child(sub_lbl)

	var x_btn := Button.new()
	x_btn.text = "✕"
	x_btn.custom_minimum_size = Vector2(34, 30)
	x_btn.focus_mode = Control.FOCUS_NONE
	GameData.apply_gba_button_style(x_btn, Color("#882828"), Color("#F47878"))
	x_btn.pressed.connect(func():
		_coop_settings_modal.visible = false
		GameData.play_combat_sfx("hit_normal")
	)
	hdr.add_child(x_btn)

	# Scroll container for Audio/Lang + GBA Frame Picker below
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 350)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)

	var inner := VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("separation", 10)
	scroll.add_child(inner)

	# Card 1: Audio & Language
	var gen_card := PanelContainer.new()
	gen_card.add_theme_stylebox_override("panel", UIStyle.flat(Color(0.05, 0.08, 0.14, 0.94), Color("#334155"), 8, 1, 10, 10))
	inner.add_child(gen_card)

	var gen_vb := VBoxContainer.new()
	gen_vb.add_theme_constant_override("separation", 8)
	gen_card.add_child(gen_vb)

	var gen_hdr := Label.new()
	gen_hdr.add_theme_font_size_override("font_size", 11)
	gen_hdr.add_theme_color_override("font_color", Color("#38BDF8"))
	gen_vb.add_child(gen_hdr)

	var row_lang := HBoxContainer.new()
	gen_vb.add_child(row_lang)
	var lbl_lang := Label.new()
	lbl_lang.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_lang.add_theme_font_size_override("font_size", 12)
	row_lang.add_child(lbl_lang)
	var btn_lang := Button.new()
	btn_lang.custom_minimum_size = Vector2(114, 30)
	btn_lang.add_theme_font_size_override("font_size", 11)
	btn_lang.focus_mode = Control.FOCUS_NONE
	row_lang.add_child(btn_lang)

	var row_bgm := HBoxContainer.new()
	gen_vb.add_child(row_bgm)
	var lbl_bgm := Label.new()
	lbl_bgm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_bgm.add_theme_font_size_override("font_size", 12)
	row_bgm.add_child(lbl_bgm)
	var btn_bgm := Button.new()
	btn_bgm.custom_minimum_size = Vector2(114, 30)
	btn_bgm.add_theme_font_size_override("font_size", 11)
	btn_bgm.focus_mode = Control.FOCUS_NONE
	row_bgm.add_child(btn_bgm)

	var row_sfx := HBoxContainer.new()
	gen_vb.add_child(row_sfx)
	var lbl_sfx := Label.new()
	lbl_sfx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_sfx.add_theme_font_size_override("font_size", 12)
	row_sfx.add_child(lbl_sfx)
	var btn_sfx := Button.new()
	btn_sfx.custom_minimum_size = Vector2(114, 30)
	btn_sfx.add_theme_font_size_override("font_size", 11)
	btn_sfx.focus_mode = Control.FOCUS_NONE
	row_sfx.add_child(btn_sfx)

	# Card 2 (Placed lower with high visual priority): GBA Frames Picker
	var picker_res: Dictionary = UIStyle.build_gba_frame_picker(true, func(_k: String):
		_refresh_coop_arena_frames()
		if _coop_settings_refresh_cb.is_valid():
			_coop_settings_refresh_cb.call()
	)
	var picker_refresh: Callable = picker_res["refresh"]
	inner.add_child(picker_res["root"])

	var btn_close := Button.new()
	btn_close.custom_minimum_size = Vector2(0, 40)
	btn_close.add_theme_font_size_override("font_size", 12)
	btn_close.focus_mode = Control.FOCUS_NONE
	GameData.apply_gba_button_style(btn_close, Color("#24884E"), Color("#78F0A8"))
	btn_close.pressed.connect(func():
		_coop_settings_modal.visible = false
		GameData.play_combat_sfx("hit_normal")
	)
	vb.add_child(btn_close)

	_coop_settings_refresh_cb = func() -> void:
		var is_sp: bool = GameData.is_spanish()
		title_lbl.text = "⚙️ AJUSTES CO-OP 2v2" if is_sp else "⚙️ CO-OP 2v2 SETTINGS"
		sub_lbl.text = "Audio, idioma y bordes GBA en vivo" if is_sp else "Live audio, language & GBA frames"
		gen_hdr.text = "🎛️ AUDIO E IDIOMA" if is_sp else "🎛️ AUDIO & LANGUAGE"
		lbl_lang.text = "🌐 Idioma:" if is_sp else "🌐 Language:"
		lbl_bgm.text = "🎵 Música:" if is_sp else "🎵 Music:"
		lbl_sfx.text = "🔊 Efectos SFX:" if is_sp else "🔊 SFX Effects:"
		btn_lang.text = "🇪🇸 Español" if is_sp else "🇺🇸 English"
		GameData.apply_gba_button_style(btn_lang, Color("#245E8A"), Color("#60B8F8"))
		btn_bgm.text = (("🔇 Silenciado" if GameData.settings_music_muted else "🔊 Activo") if is_sp else ("🔇 Muted" if GameData.settings_music_muted else "🔊 Active"))
		if GameData.settings_music_muted:
			GameData.apply_gba_button_style(btn_bgm, Color("#7F2632"), Color("#F87171"))
		else:
			GameData.apply_gba_button_style(btn_bgm, Color("#1E8855"), Color("#5EF2A5"))
		btn_sfx.text = (("🔇 Silenciado" if GameData.settings_sfx_muted else "🔊 Activo") if is_sp else ("🔇 Muted" if GameData.settings_sfx_muted else "🔊 Active"))
		if GameData.settings_sfx_muted:
			GameData.apply_gba_button_style(btn_sfx, Color("#7F2632"), Color("#F87171"))
		else:
			GameData.apply_gba_button_style(btn_sfx, Color("#1E8855"), Color("#5EF2A5"))
		btn_close.text = "✅ Volver al Combate" if is_sp else "✅ Back to Battle"
		if picker_refresh.is_valid():
			picker_refresh.call()
		_refresh_coop_arena_frames()

	btn_lang.pressed.connect(func():
		GameData.set_language("en" if GameData.is_spanish() else "es")
		GameData.save_profile()
		_coop_settings_refresh_cb.call()
		_update_ui()
		GameData.play_combat_sfx("hit_normal")
	)
	btn_bgm.pressed.connect(func():
		GameData.settings_music_muted = not GameData.settings_music_muted
		if _bgm_player:
			_bgm_player.volume_db = GameData.get_music_db()
		GameData.save_profile()
		_coop_settings_refresh_cb.call()
		GameData.play_combat_sfx("hit_normal")
	)
	btn_sfx.pressed.connect(func():
		GameData.settings_sfx_muted = not GameData.settings_sfx_muted
		GameData.save_profile()
		_coop_settings_refresh_cb.call()
		if not GameData.settings_sfx_muted:
			GameData.play_combat_sfx("hit_normal")
	)
	_coop_settings_refresh_cb.call()
