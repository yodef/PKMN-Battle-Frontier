extends Control
class_name LeaderboardUI

# ==============================================================================
#  BATTLE FRONTIER LEADERBOARD MODAL (GBA THEME — 8 CATEGORIES + GLOBAL/FRIENDS + 30D ACTIVE)
# ==============================================================================

const _UIStyle = preload("res://scripts/ui_style.gd")

const ACTIVE_WINDOW_SECONDS: int = 30 * 24 * 3600

const CATEGORIES: Array[Dictionary] = [
	{"id": "frontier", "icon": "🌟", "en": "Frontier",  "es": "Frontier"},
	{"id": "mastery",  "icon": "👑", "en": "Mastery",   "es": "Maestría"},
	{"id": "pvp",      "icon": "🌐", "en": "PvP",       "es": "PvP"},
	{"id": "combat",   "icon": "⚔️", "en": "Battles",   "es": "Combates"},
	{"id": "stadium",  "icon": "🏟️", "en": "Stadium",   "es": "Stadium"},
	{"id": "power",    "icon": "⏫", "en": "Power",     "es": "Mejoras"},
	{"id": "pokedex",  "icon": "📖", "en": "Pokédex",   "es": "Pokédex"},
	{"id": "coop",     "icon": "🤝", "en": "Co-op 2v2", "es": "Co-op 2v2"}
]

var _panel: PanelContainer
var _title_lbl: Label
var _subtitle_lbl: Label
var _btn_refresh: Button
var _btn_global: Button
var _btn_friends: Button
var _btn_all_time: Button
var _btn_active_30d: Button
var _tab_buttons: Dictionary = {}
var _list_box: VBoxContainer
var _status_lbl: Label
var _my_rank_panel: PanelContainer
var _my_rank_box: HBoxContainer

var _all_entries: Array[Dictionary] = []
var _active_cat: String = "frontier"
var _friends_only: bool = false
var _active_30d_only: bool = false
var _is_loading: bool = false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	_refresh_labels()

func open_modal(force_refresh: bool = false) -> void:
	visible = true
	_refresh_labels()
	_load_data(force_refresh)

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.03, 0.04, 0.08, 0.84)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	_panel = PanelContainer.new()
	_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	GameData.apply_gba_frame(_panel, "", 12, 10, 0.96)
	margin.add_child(_panel)

	var root_vb := VBoxContainer.new()
	root_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vb.add_theme_constant_override("separation", 8)
	_panel.add_child(root_vb)

	# 1. Header Row
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 6)
	root_vb.add_child(hdr)

	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.add_theme_font_size_override("font_size", 15)
	_title_lbl.add_theme_color_override("font_color", Color("#FACC15"))
	hdr.add_child(_title_lbl)

	_btn_refresh = Button.new()
	_btn_refresh.text = "🔄"
	_btn_refresh.custom_minimum_size = Vector2(36, 30)
	_btn_refresh.add_theme_font_size_override("font_size", 13)
	GameData.apply_gba_button_style(_btn_refresh, Color("#245E8A"), Color("#60B8F8"))
	_btn_refresh.pressed.connect(func(): _load_data(true))
	hdr.add_child(_btn_refresh)

	var btn_close := Button.new()
	btn_close.text = "✕"
	btn_close.custom_minimum_size = Vector2(36, 30)
	btn_close.add_theme_font_size_override("font_size", 14)
	GameData.apply_gba_button_style(btn_close, Color("#882828"), Color("#F47878"))
	btn_close.pressed.connect(func(): visible = false)
	hdr.add_child(btn_close)

	# 2. Scope Switch (Global vs Friends)
	var scope_row := HBoxContainer.new()
	scope_row.add_theme_constant_override("separation", 6)
	root_vb.add_child(scope_row)

	_btn_global = Button.new()
	_btn_global.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_global.custom_minimum_size = Vector2(0, 32)
	_btn_global.add_theme_font_size_override("font_size", 12)
	_btn_global.pressed.connect(func():
		_friends_only = false
		_render_entries()
	)
	scope_row.add_child(_btn_global)

	_btn_friends = Button.new()
	_btn_friends.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_friends.custom_minimum_size = Vector2(0, 32)
	_btn_friends.add_theme_font_size_override("font_size", 12)
	_btn_friends.pressed.connect(func():
		_friends_only = true
		_render_entries()
	)
	scope_row.add_child(_btn_friends)

	# 2b. Timeframe Switch (All-Time vs Active 30d)
	var time_row := HBoxContainer.new()
	time_row.add_theme_constant_override("separation", 6)
	root_vb.add_child(time_row)

	_btn_all_time = Button.new()
	_btn_all_time.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_all_time.custom_minimum_size = Vector2(0, 30)
	_btn_all_time.add_theme_font_size_override("font_size", 12)
	_btn_all_time.pressed.connect(func():
		_active_30d_only = false
		_render_entries()
	)
	time_row.add_child(_btn_all_time)

	_btn_active_30d = Button.new()
	_btn_active_30d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_active_30d.custom_minimum_size = Vector2(0, 30)
	_btn_active_30d.add_theme_font_size_override("font_size", 12)
	_btn_active_30d.pressed.connect(func():
		_active_30d_only = true
		_render_entries()
	)
	time_row.add_child(_btn_active_30d)

	# 3. 8 Category Tabs (2 clean rows of 4 on portrait)
	var tabs_vb := VBoxContainer.new()
	tabs_vb.add_theme_constant_override("separation", 4)
	root_vb.add_child(tabs_vb)

	var row1 := HBoxContainer.new()
	row1.add_theme_constant_override("separation", 4)
	tabs_vb.add_child(row1)
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 4)
	tabs_vb.add_child(row2)

	for i in range(CATEGORIES.size()):
		var cat: Dictionary = CATEGORIES[i]
		var cid: String = cat["id"]
		var tb := Button.new()
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size = Vector2(0, 32)
		tb.clip_text = true
		tb.add_theme_font_size_override("font_size", 12)
		tb.pressed.connect(func():
			_active_cat = cid
			_render_entries()
		)
		_tab_buttons[cid] = tb
		if i < 4:
			row1.add_child(tb)
		else:
			row2.add_child(tb)

	_subtitle_lbl = Label.new()
	_subtitle_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle_lbl.add_theme_font_size_override("font_size", 13)
	_subtitle_lbl.add_theme_color_override("font_color", Color("#94A3B8"))
	root_vb.add_child(_subtitle_lbl)

	# 4. Status / Loading indicator
	_status_lbl = Label.new()
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.add_theme_font_size_override("font_size", 13)
	_status_lbl.add_theme_color_override("font_color", Color("#38BDF8"))
	root_vb.add_child(_status_lbl)

	# 5. Scrollable Top 50 List
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 260)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vb.add_child(scroll)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 5)
	scroll.add_child(_list_box)

	# 6. Pinned Bottom "Your Rank" Card
	_my_rank_panel = PanelContainer.new()
	_my_rank_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_my_rank_panel.add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.11, 0.16, 0.24, 0.98), Color("#FACC15"), 8, 2, 10, 6))
	root_vb.add_child(_my_rank_panel)

	_my_rank_box = HBoxContainer.new()
	_my_rank_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_my_rank_box.add_theme_constant_override("separation", 8)
	_my_rank_panel.add_child(_my_rank_box)

func _refresh_labels() -> void:
	var is_es = GameData.is_spanish()
	_title_lbl.text = "👑 RANKING BATTLE FRONTIER" if is_es else "👑 BATTLE FRONTIER LEADERBOARD"
	_btn_global.text = "🌍 Global"
	_btn_friends.text = "👥 Solo Amigos" if is_es else "👥 Friends Only"
	if _btn_all_time:
		_btn_all_time.text = "🏛️ Histórico" if is_es else "🏛️ All-Time"
	if _btn_active_30d:
		_btn_active_30d.text = "🗓️ Activos (30d)" if is_es else "🗓️ Active (30d)"
	for cat in CATEGORIES:
		var cid: String = cat["id"]
		if _tab_buttons.has(cid):
			_tab_buttons[cid].text = "%s %s" % [cat["icon"], cat["es"] if is_es else cat["en"]]

func _update_button_styles() -> void:
	if _friends_only:
		GameData.apply_gba_button_style(_btn_global, Color("#1E293B"), Color("#475569"))
		GameData.apply_gba_button_style(_btn_friends, Color("#24884E"), Color("#78F0A8"))
	else:
		GameData.apply_gba_button_style(_btn_global, Color("#245E8A"), Color("#60B8F8"))
		GameData.apply_gba_button_style(_btn_friends, Color("#1E293B"), Color("#475569"))

	if _btn_all_time and _btn_active_30d:
		if _active_30d_only:
			GameData.apply_gba_button_style(_btn_all_time, Color("#1E293B"), Color("#475569"))
			GameData.apply_gba_button_style(_btn_active_30d, Color("#6D28D9"), Color("#C084FC"))
		else:
			GameData.apply_gba_button_style(_btn_all_time, Color("#334155"), Color("#94A3B8"))
			GameData.apply_gba_button_style(_btn_active_30d, Color("#1E293B"), Color("#475569"))

	for cat in CATEGORIES:
		var cid: String = cat["id"]
		var tb: Button = _tab_buttons.get(cid)
		if tb:
			if cid == _active_cat:
				GameData.apply_gba_button_style(tb, Color("#B47A14"), Color("#FFE066"))
			else:
				GameData.apply_gba_button_style(tb, Color("#1E293B"), Color("#475569"))

func _load_data(force_refresh: bool) -> void:
	if _is_loading:
		return
	_is_loading = true
	var is_es = GameData.is_spanish()
	_status_lbl.visible = true
	_status_lbl.text = "⏳ Cargando clasificación en la nube..." if is_es else "⏳ Loading cloud leaderboard..."
	_btn_refresh.disabled = true
	_update_button_styles()

	CloudSync.fetch_leaderboard(func(ok: bool, entries: Array, err_msg: String):
		_is_loading = false
		if not is_instance_valid(self):
			return
		_btn_refresh.disabled = false
		_all_entries.clear()
		for e in entries:
			if e is Dictionary:
				_all_entries.append(e)
		if ok:
			_status_lbl.visible = false
		else:
			_status_lbl.visible = true
			_status_lbl.text = ("⚠️ Modo sin conexión (%s) — mostrando tu perfil local" if is_es else "⚠️ Offline mode (%s) — showing local profile") % err_msg
		_render_entries()
	, force_refresh)

func _is_friend_entry(e: Dictionary) -> bool:
	if bool(e.get("is_self", false)):
		return true
	var e_email = str(e.get("email", "")).strip_edges().to_lower()
	var e_pid = str(e.get("profile_id", "")).strip_edges().to_lower()
	var e_alias = str(e.get("trainer_alias", "")).strip_edges().to_lower()
	for fr in GameData.player_friends:
		if fr is Dictionary:
			var fe = str(fr.get("email", "")).strip_edges().to_lower()
			var fid = str(fr.get("id", "")).strip_edges().to_lower()
			var fa = str(fr.get("alias", "")).strip_edges().to_lower()
			if (not fe.is_empty() and fe == e_email) or (not fid.is_empty() and fid == e_pid) or (not fa.is_empty() and fa == e_alias):
				return true
	return false

func _category_sort_key(e: Dictionary, cat_id: String) -> Array:
	match cat_id:
		"mastery":
			var me = int(e.get("master_episodes", 0))
			var hw = int(e.get("hard_wins", 0))
			var ni = int(e.get("no_item_wins", 0))
			var m_pts = me * 100 + hw * 15 + ni * 10
			return [m_pts, me, hw, ni]
		"pvp":
			var tw = int(e.get("tournaments_won", 0))
			var pw = int(e.get("pvp_wins", 0))
			var pwr = int(e.get("pvp_win_rate_x10", 0)) if int(e.get("pvp_total", 0)) >= 5 else 0
			var pvp_pts = tw * 100 + pw * 12
			return [pvp_pts, pw, tw, pwr]
		"combat":
			var bw = int(e.get("battles_won", 0))
			var wr = int(e.get("win_rate_x10", 0)) if int(e.get("battles_total", 0)) >= 15 else 0
			var tw = int(e.get("tournaments_won", 0))
			return [bw, tw, wr, int(e.get("frontier_score", 0))]
		"stadium":
			var sw = int(e.get("stadium_wins", 0))
			var ch = int(e.get("championships_won", 0))
			var ep = int(e.get("episodes_cleared", 0))
			var pve_pts = sw * 100 + ch * 120 + ep * 12
			return [pve_pts, sw, ch, ep]
		"power":
			var mx = int(e.get("maxed_lines", 0))
			var ul = int(e.get("upgrade_levels", 0))
			var lg = int(e.get("legendary_count", 0))
			var p_pts = mx * 50 + ul * 5 + lg * 15
			return [p_pts, mx, ul, int(e.get("pokedex_count", 0))]
		"pokedex":
			return [
				int(e.get("pokedex_count", 0)),
				int(e.get("legendary_count", 0)),
				int(e.get("maxed_lines", 0)),
				int(e.get("upgrade_levels", 0))
			]
		"coop":
			return [
				int(e.get("coop_clears", 0)),
				int(e.get("coop_battles_won", 0)),
				int(e.get("frontier_score", 0)),
				int(e.get("battles_won", 0))
			]
		_: # frontier
			return [
				int(e.get("frontier_score", 0)),
				int(e.get("pokedex_count", 0)),
				int(e.get("battles_won", 0)),
				int(e.get("achievements_count", 0))
			]

func _compare_entries(a: Dictionary, b: Dictionary) -> bool:
	var ka = _category_sort_key(a, _active_cat)
	var kb = _category_sort_key(b, _active_cat)
	for i in range(mini(ka.size(), kb.size())):
		if ka[i] != kb[i]:
			return ka[i] > kb[i]
	return str(a.get("trainer_alias", "")).to_lower() < str(b.get("trainer_alias", "")).to_lower()

func _format_metric(e: Dictionary, cat_id: String, is_es: bool) -> Dictionary:
	match cat_id:
		"mastery":
			var me = int(e.get("master_episodes", 0))
			var hw = int(e.get("hard_wins", 0))
			var ni = int(e.get("no_item_wins", 0))
			var m_pts = me * 100 + hw * 15 + ni * 10
			return {
				"main": "%d pts" % m_pts,
				"sub": ("👑 %d/32 Master  ·  🔴 %d Difícil  ·  🛡️ %d Sin Obj." if is_es else "👑 %d/32 Master  ·  🔴 %d Hard  ·  🛡️ %d No-Item") % [me, hw, ni],
				"col": Color("#FB7185")
			}
		"pvp":
			var tw = int(e.get("tournaments_won", 0))
			var pw = int(e.get("pvp_wins", 0))
			var pt = int(e.get("pvp_total", 0))
			var pwr_s = ("%.0f%% WR" % (float(int(e.get("pvp_win_rate_x10", 0))) / 10.0)) if pt >= 5 else (("%d/%d" % [pw, pt]) if pt > 0 else "0%")
			var pvp_pts = tw * 100 + pw * 12
			return {
				"main": "%d pts" % pvp_pts,
				"sub": ("🌐 %d PvP (%s)  ·  🏆 %d Torneos" if is_es else "🌐 %d PvP (%s)  ·  🏆 %d Tourneys") % [pw, pwr_s, tw],
				"col": Color("#60A5FA")
			}
		"combat":
			var bw = int(e.get("battles_won", 0))
			var bt = int(e.get("battles_total", 0))
			var wr_s = ("%.0f%% WR" % (float(int(e.get("win_rate_x10", 0))) / 10.0)) if bt >= 15 else (("%d/%d" % [bw, bt]) if bt > 0 else "0%")
			var hw = int(e.get("hard_wins", 0))
			return {
				"main": "%d %s" % [bw, "V" if is_es else "W"],
				"sub": "%s  ·  🔴 %d %s" % [wr_s, hw, "Difícil" if is_es else "Hard"],
				"col": Color("#F87171")
			}
		"stadium":
			var sw = int(e.get("stadium_wins", 0))
			var ch = int(e.get("championships_won", 0))
			var ep = int(e.get("episodes_cleared", 0))
			var pts = sw * 100 + ch * 120 + ep * 12
			return {
				"main": "%d pts" % pts,
				"sub": "🏟️ %d Stadium  ·  👑 %d Liga  ·  🗺️ %d/32" % [sw, ch, ep],
				"col": Color("#C084FC")
			}
		"power":
			var mx = int(e.get("maxed_lines", 0))
			var ul = int(e.get("upgrade_levels", 0))
			var lg = int(e.get("legendary_count", 0))
			var p_pts = mx * 50 + ul * 5 + lg * 15
			return {
				"main": "%d PWR" % p_pts,
				"sub": ("⏫ %d Máx.  ·  +%d Niveles  ·  ⭐ %d Leg." if is_es else "⏫ %d Maxed  ·  +%d Lvls  ·  ⭐ %d Leg.") % [mx, ul, lg],
				"col": Color("#F59E0B")
			}
		"pokedex":
			var pk = int(e.get("pokedex_count", 0))
			var lg = int(e.get("legendary_count", 0))
			var mx = int(e.get("maxed_lines", 0))
			return {
				"main": "%d/503" % pk,
				"sub": "⭐ %d %s  ·  ⬆️ %d Máx." % [lg, "Legend." if is_es else "Legend.", mx],
				"col": Color("#38BDF8")
			}
		"coop":
			var cl = int(e.get("coop_clears", 0))
			var cb = int(e.get("coop_battles_won", 0))
			return {
				"main": "%d 🏆" % cl,
				"sub": ("🤝 %d Campañas  ·  ⚔️ %d Combates 2v2" if is_es else "🤝 %d Runs  ·  ⚔️ %d 2v2 Wins") % [cl, cb],
				"col": Color("#4ADE80")
			}
		_:
			var fs = int(e.get("frontier_score", 0))
			var pk = int(e.get("pokedex_count", 0))
			var me = int(e.get("master_episodes", 0))
			var ac = int(e.get("achievements_count", 0))
			return {
				"main": "%d pts" % fs,
				"sub": "📖 %d/503  ·  👑 %d Master  ·  🏅 %d" % [pk, me, ac],
				"col": Color("#FACC15")
			}

func _category_subtitle(cat_id: String, is_es: bool) -> String:
	match cat_id:
		"mastery":
			return "Maestría en 🔴 Difícil: episodios 👑 MASTER (x100) + victorias Difícil (x15) + Sin Objetos (x10)." if is_es else "🔴 Hard Mastery: 👑 MASTER episodes (x100) + Hard wins (x15) + No-Item wins (x10)."
		"pvp":
			return "Competitivo Online vs humanos: Torneos Online ganados (x100) + victorias PvP 1v1 (x12)." if is_es else "Online PvP vs players: Online Tourney wins (x100) + Online 1v1 wins (x12)."
		"combat":
			return "Ordenado por victorias rankeadas (Normal/Difícil/PvP; WR% validado con 15+ combates)." if is_es else "Ranked by competitive wins (Normal/Hard/PvP; WR% shown at 15+ battles)."
		"stadium":
			return "Combina copas de Stadium, campeonatos de Liga y episodios de Aventura." if is_es else "Combines Stadium cups, League championships, and Adventure episodes."
		"power":
			return "Poder de colección: líneas al máximo (x50) + niveles subidos (x5) + Legendarios (x15)." if is_es else "Collection Power: maxed upgrade lines (x50) + upgrade levels (x5) + Legendaries (x15)."
		"pokedex":
			return "Cartas únicas de la Pokédex (desempata por Legendarios y líneas al máximo)." if is_es else "Unique Pokédex cards (tie-breakers: Legendaries & maxed lines)."
		"coop":
			return "Campañas Co-op 2v2 completadas (Team Rocket y Liga de Dúos)." if is_es else "Co-op 2v2 campaigns cleared (Team Rocket Raid & Duo League)."
		_:
			return "Puntaje global: Pokédex + Mejoras + Maestría Difícil + PvP + Stadium + Co-op + Logros." if is_es else "Global rating: Pokédex + Upgrades + Hard Mastery + PvP + Stadium + Co-op + Trophies."

func _is_entry_active_30d(e: Dictionary) -> bool:
	if bool(e.get("is_self", false)):
		return true
	var ts = int(e.get("last_active_unix", 0))
	if ts <= 0:
		return false
	var now_u = int(Time.get_unix_time_from_system())
	return (now_u - ts) <= ACTIVE_WINDOW_SECONDS

func _render_entries() -> void:
	var is_es = GameData.is_spanish()
	_refresh_labels()
	_update_button_styles()
	var sub_txt = _category_subtitle(_active_cat, is_es)
	if _active_30d_only:
		sub_txt += (" [Últimos 30 días]" if is_es else " [Last 30 days]")
	_subtitle_lbl.text = sub_txt

	for c in _list_box.get_children():
		c.queue_free()
	for c in _my_rank_box.get_children():
		c.queue_free()

	var filtered: Array[Dictionary] = []
	for e in _all_entries:
		if _friends_only and not _is_friend_entry(e):
			continue
		if _active_30d_only and not _is_entry_active_30d(e):
			continue
		filtered.append(e)

	filtered.sort_custom(_compare_entries)

	if filtered.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_lbl.text = "No hay jugadores en esta vista todavía." if is_es else "No players in this view yet."
		empty_lbl.add_theme_font_size_override("font_size", 12)
		empty_lbl.add_theme_color_override("font_color", Color("#94A3B8"))
		_list_box.add_child(empty_lbl)
		return

	var my_rank := -1
	var my_entry: Dictionary = {}
	var max_show = mini(50, filtered.size())

	for i in range(filtered.size()):
		var e: Dictionary = filtered[i]
		var rank_num = i + 1
		if bool(e.get("is_self", false)):
			my_rank = rank_num
			my_entry = e
		if i < max_show:
			_list_box.add_child(_build_row_card(e, rank_num, is_es))

	# Pinned footer showing player's own rank
	if not my_entry.is_empty():
		_populate_row_contents(_my_rank_box, my_entry, my_rank, is_es, true)

func _build_row_card(e: Dictionary, rank_num: int, is_es: bool) -> PanelContainer:
	var is_self = bool(e.get("is_self", false))
	var bg_col = Color(0.11, 0.17, 0.26, 0.96) if is_self else (
		Color(0.16, 0.14, 0.08, 0.95) if rank_num == 1 else (
		Color(0.12, 0.14, 0.19, 0.95) if rank_num <= 3 else Color(0.08, 0.10, 0.16, 0.92))
	)
	var brd_col = Color("#FACC15") if (is_self or rank_num == 1) else (
		Color("#CBD5E1") if rank_num == 2 else (
		Color("#D97706") if rank_num == 3 else Color("#283448"))
	)
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _UIStyle.flat(bg_col, brd_col, 7, 2 if (is_self or rank_num <= 3) else 1, 8, 5))

	var hb := HBoxContainer.new()
	hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_theme_constant_override("separation", 8)
	card.add_child(hb)

	_populate_row_contents(hb, e, rank_num, is_es, false)
	return card

func _populate_row_contents(hb: HBoxContainer, e: Dictionary, rank_num: int, is_es: bool, is_footer: bool) -> void:
	var rank_lbl := Label.new()
	rank_lbl.custom_minimum_size = Vector2(36, 0)
	rank_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rank_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if rank_num == 1:
		rank_lbl.text = "🥇"
		rank_lbl.add_theme_font_size_override("font_size", 18)
	elif rank_num == 2:
		rank_lbl.text = "🥈"
		rank_lbl.add_theme_font_size_override("font_size", 18)
	elif rank_num == 3:
		rank_lbl.text = "🥉"
		rank_lbl.add_theme_font_size_override("font_size", 18)
	else:
		rank_lbl.text = "#%d" % rank_num
		rank_lbl.add_theme_font_size_override("font_size", 12)
		rank_lbl.add_theme_color_override("font_color", Color("#FACC15") if is_footer else Color("#94A3B8"))
	hb.add_child(rank_lbl)

	var av_tex := TextureRect.new()
	av_tex.custom_minimum_size = Vector2(34, 34)
	av_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	av_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	av_tex.texture = GameData.get_avatar_texture(str(e.get("avatar", "leaf")))
	hb.add_child(av_tex)

	var info_vb := VBoxContainer.new()
	info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vb.add_theme_constant_override("separation", 1)
	hb.add_child(info_vb)

	var alias = str(e.get("trainer_alias", "Trainer"))
	var is_self = bool(e.get("is_self", false))
	var tag = (" (TÚ)" if is_es else " (YOU)") if is_self else ((" · 👥" if _is_friend_entry(e) and not _friends_only else ""))
	var name_lbl := Label.new()
	name_lbl.text = ("%s%s" % [alias, tag]) if not is_footer else (("TU POSICIÓN: %s" if is_es else "YOUR RANK: %s") % alias)
	name_lbl.clip_text = true
	name_lbl.add_theme_font_size_override("font_size", 13)
	name_lbl.add_theme_color_override("font_color", Color("#FDE047") if is_self else Color("#F1F5F9"))
	info_vb.add_child(name_lbl)

	var m_fmt = _format_metric(e, _active_cat, is_es)
	var sub_lbl := Label.new()
	sub_lbl.text = str(m_fmt["sub"])
	sub_lbl.clip_text = true
	sub_lbl.add_theme_font_size_override("font_size", 12)
	sub_lbl.add_theme_color_override("font_color", Color("#94A3B8"))
	info_vb.add_child(sub_lbl)

	var val_lbl := Label.new()
	val_lbl.text = str(m_fmt["main"])
	val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	val_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	val_lbl.add_theme_font_size_override("font_size", 14)
	val_lbl.add_theme_color_override("font_color", m_fmt["col"])
	hb.add_child(val_lbl)
