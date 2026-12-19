extends Node

## Lightweight internal runtime bug monitor, invariant checker, turn watchdog,
## and in-game QA Diagnostics overlay for Pokémon Battle Frontier.

const _UIStyle = preload("res://scripts/ui_style.gd")
const LOG_PATH := "user://bug_monitor_log.json"
const MAX_EVENTS := 120

var events: Array[Dictionary] = []
var error_count: int = 0
var warning_count: int = 0
var _missing_assets_seen: Dictionary = {}
var _dirty_log: bool = false
var _flush_timer: float = 0.0

# Turn softlock watchdog
var _watchdog_active: bool = false
var _watchdog_paused: bool = false
var _watchdog_elapsed: float = 0.0
var _watchdog_limit: float = 20.0
var _watchdog_label: String = ""
var _watchdog_fired: bool = false

var _overlay_ref: Control = null

func _ready() -> void:
	_load_persisted_log()
	record_event("INFO", "BOOT", "Session started (%s, OS=%s)" % [_get_version(), OS.get_name()])

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_watchdog_paused = true
	elif what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_watchdog_paused = false

func _process(delta: float) -> void:
	if _dirty_log:
		_flush_timer += delta
		if _flush_timer >= 2.5:
			_flush_timer = 0.0
			_dirty_log = false
			_save_persisted_log()

	if _watchdog_active and not _watchdog_paused and not _watchdog_fired:
		# Cap single-frame delta so returning from background/sleep never causes false positives
		_watchdog_elapsed += minf(delta, 1.0)
		if _watchdog_elapsed >= _watchdog_limit:
			_watchdog_fired = true
			record_event("ERROR", "WATCHDOG", "Potential softlock/hang (>%.0fs) during: %s" % [_watchdog_limit, _watchdog_label])

func _get_version() -> String:
	var gd = get_node_or_null("/root/GameData")
	if gd and "GAME_VERSION" in gd:
		return str(gd.GAME_VERSION)
	return "unknown"

func record_event(severity: String, category: String, message: String) -> void:
	var sev = severity.strip_edges().to_upper()
	var entry := {
		"t": Time.get_datetime_string_from_system(),
		"sev": sev,
		"cat": category.strip_edges().to_upper(),
		"msg": message
	}
	events.append(entry)
	if events.size() > MAX_EVENTS:
		events.pop_front()
	if sev in ["ERROR", "INVARIANT"]:
		error_count += 1
		_dirty_log = true
		push_warning("[BugMonitor:%s] %s" % [entry["cat"], message])
	elif sev == "WARN":
		warning_count += 1
		_dirty_log = true
	if OS.is_debug_build() and sev in ["ERROR", "INVARIANT", "WARN"]:
		print("[BugMonitor][%s][%s] %s" % [sev, entry["cat"], message])

func record_missing_asset(kind: String, id_or_path: String) -> void:
	var key = "%s::%s" % [kind, id_or_path]
	if _missing_assets_seen.has(key):
		return
	_missing_assets_seen[key] = true
	record_event("WARN", "ASSET", "Missing %s: %s" % [kind, id_or_path])

func arm_turn_watchdog(label: String, timeout_sec: float = 20.0) -> void:
	_watchdog_active = true
	_watchdog_elapsed = 0.0
	_watchdog_limit = timeout_sec
	_watchdog_label = label
	_watchdog_fired = false

func disarm_turn_watchdog() -> void:
	_watchdog_active = false
	_watchdog_elapsed = 0.0
	_watchdog_fired = false

func check_combat_invariants(player_pkmn, enemy_pkmn, round_num: int, context: String = "") -> int:
	var issues: int = 0
	var gd = get_node_or_null("/root/GameData")
	for pair in [["Player", player_pkmn], ["Enemy", enemy_pkmn]]:
		var side: String = pair[0]
		var pkmn = pair[1]
		if pkmn == null:
			record_event("INVARIANT", "COMBAT", "R%d (%s): %s active Pokemon is null" % [round_num, context, side])
			issues += 1
			continue
		if pkmn.max_hp <= 0:
			record_event("INVARIANT", "COMBAT", "R%d (%s): %s %s has max_hp=%d" % [round_num, context, side, pkmn.name, pkmn.max_hp])
			pkmn.max_hp = max(1, pkmn.max_hp)
			issues += 1
		if pkmn.current_hp < 0 or pkmn.current_hp > pkmn.max_hp:
			record_event("INVARIANT", "COMBAT", "R%d (%s): %s %s HP out of bounds (%d/%d)" % [round_num, context, side, pkmn.name, pkmn.current_hp, pkmn.max_hp])
			pkmn.current_hp = clamp(pkmn.current_hp, 0, pkmn.max_hp)
			issues += 1
		if pkmn.current_energy < 0 or pkmn.current_energy > pkmn.max_energy:
			record_event("INVARIANT", "COMBAT", "R%d (%s): %s %s Energy out of bounds (%d/%d)" % [round_num, context, side, pkmn.name, pkmn.current_energy, pkmn.max_energy])
			pkmn.current_energy = clamp(pkmn.current_energy, 0, pkmn.max_energy)
			issues += 1
		if pkmn.moves.is_empty():
			record_event("INVARIANT", "COMBAT", "R%d (%s): %s %s has 0 moves" % [round_num, context, side, pkmn.name])
			issues += 1
		if gd and not gd.global_type_chart.has(gd.normalize_type_key(str(pkmn.type))):
			record_event("INVARIANT", "COMBAT", "R%d (%s): %s %s unknown type '%s'" % [round_num, context, side, pkmn.name, str(pkmn.type)])
			issues += 1
	return issues

func run_quick_self_check() -> Dictionary:
	var gd = get_node_or_null("/root/GameData")
	var findings: Array[String] = []
	if not gd:
		return {"ok": false, "summary": "GameData missing", "findings": ["GameData autoload not found"]}

	# 1. Types
	if gd.global_type_chart.size() < 18:
		findings.append("Expected >=18 types, found %d" % gd.global_type_chart.size())
	if not gd.types_match(gd.get_default_weakness_for_type("FIGHTING"), "FIGHTING"):
		findings.append("FIGHTING is not weak to FIGHTING")
	if gd.is_attack_resisted("FIGHTING", gd.get_default_resistance_for_type("FIGHTING"), "FIGHTING"):
		findings.append("FIGHTING should not resist FIGHTING")

	# 2. Pokemon & Moves
	var bad_pkmn := 0
	for pid in gd.pokemon_catalog:
		var d = gd.pokemon_catalog[pid]
		var pt = gd.normalize_type_key(str(d.get("type", "")))
		if not gd.global_type_chart.has(pt):
			bad_pkmn += 1
		if int(d.get("hp", 0)) <= 0:
			bad_pkmn += 1
	if bad_pkmn > 0:
		findings.append("%d Pokemon have invalid type or HP<=0" % bad_pkmn)

	var bad_moves := 0
	var seen := {}
	for mk in gd.moves_catalog:
		var md = gd.moves_catalog[mk]
		var mn = str(md.get("name", ""))
		if seen.has(mn):
			continue
		seen[mn] = true
		var mt = gd.normalize_type_key(str(md.get("type", "")))
		if not gd.global_type_chart.has(mt):
			bad_moves += 1
	if bad_moves > 0:
		findings.append("%d Moves have invalid type" % bad_moves)

	# 3. Campaign integrity spot check
	var bad_ep := 0
	for ep_id in gd.ADVENTURE_EPISODES:
		var ep = gd.ADVENTURE_EPISODES[ep_id]
		var has_stages = ep.has("stages") and not ep["stages"].is_empty()
		var has_routes = ep.has("routes") and not ep["routes"].is_empty()
		if not has_stages and not has_routes:
			bad_ep += 1
	if bad_ep > 0:
		findings.append("%d Adventure episodes have empty stages/routes" % bad_ep)

	var ok := findings.is_empty()
	var summary := "OK: %d PKMN, %d Moves, 18 Types, %d Episodes" % [gd.pokemon_catalog.size(), seen.size(), gd.ADVENTURE_EPISODES.size()] if ok else ("FAIL: %d issues" % findings.size())
	record_event("INFO" if ok else "ERROR", "SELF_CHECK", summary)
	return {"ok": ok, "summary": summary, "findings": findings}

func clear_log() -> void:
	events.clear()
	error_count = 0
	warning_count = 0
	_missing_assets_seen.clear()
	_save_persisted_log()

func build_diagnostic_report() -> String:
	var gd = get_node_or_null("/root/GameData")
	var lines: Array[String] = []
	lines.append("=== Pokemon Battle Frontier QA Report ===")
	lines.append("Version: %s | OS: %s | Time: %s" % [_get_version(), OS.get_name(), Time.get_datetime_string_from_system()])
	if gd:
		lines.append("Mode: campaign=%s submode=%s ep=%d st=%d | pkmn=%d | types=%d" % [
			str(gd.is_campaign_mode), str(gd.campaign_submode),
			int(gd.adventure_current_episode), int(gd.adventure_current_stage),
			gd.pokemon_catalog.size(), gd.global_type_chart.size()
		])
	lines.append("Errors: %d | Warnings: %d | Buffered Events: %d" % [error_count, warning_count, events.size()])
	lines.append("--- Recent Events (last 25) ---")
	var start_idx = max(0, events.size() - 25)
	for i in range(start_idx, events.size()):
		var ev = events[i]
		lines.append("[%s] %s/%s: %s" % [ev.get("t", ""), ev.get("sev", ""), ev.get("cat", ""), ev.get("msg", "")])
	return "\n".join(lines)

func _save_persisted_log() -> void:
	var f = FileAccess.open(LOG_PATH, FileAccess.WRITE)
	if not f:
		return
	var payload := {
		"version": _get_version(),
		"error_count": error_count,
		"warning_count": warning_count,
		"events": events
	}
	f.store_string(JSON.stringify(payload))
	f.close()

func _load_persisted_log() -> void:
	if not FileAccess.file_exists(LOG_PATH):
		return
	var f = FileAccess.open(LOG_PATH, FileAccess.READ)
	if not f:
		return
	var txt = f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(txt)
	if parsed is Dictionary:
		error_count = int(parsed.get("error_count", 0))
		warning_count = int(parsed.get("warning_count", 0))
		var raw_ev = parsed.get("events", [])
		if raw_ev is Array:
			for item in raw_ev:
				if item is Dictionary:
					events.append(item)
			while events.size() > MAX_EVENTS:
				events.pop_front()

func open_diagnostics_overlay(host: Node) -> void:
	if _overlay_ref and is_instance_valid(_overlay_ref):
		_overlay_ref.queue_free()
	var gd = get_node_or_null("/root/GameData")
	var is_es: bool = (gd != null and gd.is_spanish())

	var root_ctl := Control.new()
	root_ctl.name = "BugMonitorOverlay"
	root_ctl.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_ctl.z_index = 120
	root_ctl.mouse_filter = Control.MOUSE_FILTER_STOP

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.03, 0.05, 0.09, 0.88)
	root_ctl.add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_ctl.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(410, 520)
	panel.add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.09, 0.12, 0.18, 0.98), Color("#38bdf8"), 10, 2, 12, 12))
	center.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	panel.add_child(vb)

	var hdr := HBoxContainer.new()
	vb.add_child(hdr)
	var title := Label.new()
	title.text = "🛠️ QA & Diagnóstico Interno" if is_es else "🛠️ Internal QA & Diagnostics"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", Color("#facc15"))
	hdr.add_child(title)

	var btn_x := Button.new()
	btn_x.text = "✖"
	btn_x.custom_minimum_size = Vector2(30, 26)
	btn_x.pressed.connect(func(): root_ctl.queue_free())
	hdr.add_child(btn_x)

	var status_lbl := RichTextLabel.new()
	status_lbl.bbcode_enabled = true
	status_lbl.fit_content = true
	status_lbl.add_theme_font_size_override("normal_font_size", 11)
	vb.add_child(status_lbl)

	var log_box := RichTextLabel.new()
	log_box.bbcode_enabled = true
	log_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_box.scroll_following = true
	log_box.add_theme_font_size_override("normal_font_size", 10)
	var log_panel := PanelContainer.new()
	log_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_panel.add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.05, 0.07, 0.11, 1.0), Color("#1e293b"), 6, 1, 8, 6))
	log_panel.add_child(log_box)
	vb.add_child(log_panel)

	var refresh_view := func():
		var col_ok = "#4ade80" if error_count == 0 else "#f87171"
		status_lbl.text = "[color=%s][b]%s[/b][/color]  |  Errors: [b]%d[/b]  |  Warnings: [b]%d[/b]  |  v%s" % [
			col_ok,
			("Estado Saludable" if is_es else "Healthy") if error_count == 0 else ("Anomalías detectadas" if is_es else "Anomalies Detected"),
			error_count, warning_count, _get_version()
		]
		var out_lines: Array[String] = []
		var s_i = max(0, events.size() - 40)
		for i in range(s_i, events.size()):
			var ev = events[i]
			var sev = str(ev.get("sev", "INFO"))
			var c = "#f87171" if sev in ["ERROR", "INVARIANT"] else ("#facc15" if sev == "WARN" else "#94a3b8")
			out_lines.append("[color=%s][%s/%s][/color] %s" % [c, sev, ev.get("cat", ""), ev.get("msg", "")])
		log_box.text = "\n".join(out_lines) if not out_lines.is_empty() else ("[color=#94a3b8]%s[/color]" % ("Sin eventos registrados." if is_es else "No events recorded."))

	refresh_view.call()

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 6)
	vb.add_child(btn_row)

	var btn_check := Button.new()
	btn_check.text = "🧪 Auto-Check" if not is_es else "🧪 Checar Todo"
	btn_check.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_check.custom_minimum_size = Vector2(0, 34)
	_UIStyle.apply_button(btn_check, Color("#0f766e"), Color("#2dd4bf"), 6, 1)
	btn_check.pressed.connect(func():
		var res = run_quick_self_check()
		for fd in res["findings"]:
			record_event("ERROR", "SELF_CHECK", fd)
		refresh_view.call()
	)
	btn_row.add_child(btn_check)

	var btn_copy := Button.new()
	btn_copy.text = "📋 Copiar" if is_es else "📋 Copy Log"
	btn_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_copy.custom_minimum_size = Vector2(0, 34)
	_UIStyle.apply_button(btn_copy, Color("#1d4ed8"), Color("#60a5fa"), 6, 1)
	btn_copy.pressed.connect(func():
		DisplayServer.clipboard_set(build_diagnostic_report())
		btn_copy.text = "✅ Copiado" if is_es else "✅ Copied!"
	)
	btn_row.add_child(btn_copy)

	var btn_clear := Button.new()
	btn_clear.text = "🧹 Limpiar" if is_es else "🧹 Clear"
	btn_clear.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_clear.custom_minimum_size = Vector2(0, 34)
	_UIStyle.apply_button(btn_clear, Color("#334155"), Color("#64748b"), 6, 1)
	btn_clear.pressed.connect(func():
		clear_log()
		refresh_view.call()
	)
	btn_row.add_child(btn_clear)

	host.add_child(root_ctl)
	_overlay_ref = root_ctl
