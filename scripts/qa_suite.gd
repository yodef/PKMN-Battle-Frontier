extends SceneTree

## Automated Headless QA & Regression Suite for Pokémon Battle Frontier.
## Run before every release:
##   godot --headless --path <project> --script res://scripts/qa_suite.gd

const EXPECTED_TYPES: Array[String] = [
	"NORMAL", "FIRE", "WATER", "GRASS", "ELECTRIC", "ICE",
	"FIGHTING", "POISON", "GROUND", "FLYING", "PSYCHIC", "BUG",
	"ROCK", "GHOST", "DRAGON", "DARK", "STEEL", "FAIRY"
]

var errors: Array[String] = []
var warnings: Array[String] = []
var passed_suites: int = 0
var total_suites: int = 6

func _init() -> void:
	call_deferred("_run_all")

func _fail(suite: String, msg: String) -> void:
	errors.append("[%s] %s" % [suite, msg])

func _warn(suite: String, msg: String) -> void:
	warnings.append("[%s] %s" % [suite, msg])

func _run_all() -> void:
	var t0 = Time.get_ticks_msec()
	var gd = root.get_node_or_null("GameData")
	var bm = root.get_node_or_null("BugMonitor")
	if not gd:
		print("FATAL: GameData autoload missing!")
		quit(1)
		return
	if not bm:
		_fail("BOOT", "BugMonitor autoload missing!")

	print("============================================================")
	print("  POKEMON BATTLE FRONTIER - AUTOMATED HEADLESS QA SUITE")
	print("============================================================")

	_test_1_data_and_assets(gd)
	_test_2_type_chart_matrix(gd)
	_test_3_campaigns_and_bosses(gd)
	await _test_4_combat_engine_fuzz(gd, bm)
	_test_5_bug_monitor_self_check(bm)
	await _test_6_scenes_and_cards(gd)

	var elapsed_ms = Time.get_ticks_msec() - t0
	print("------------------------------------------------------------")
	print("QA RESULT: %d/%d suites passed | Errors: %d | Warnings: %d | Time: %.2fs" % [
		passed_suites, total_suites, errors.size(), warnings.size(), float(elapsed_ms) / 1000.0
	])
	for w in warnings:
		print("  WARN : " + w)
	for e in errors:
		print("  ERROR: " + e)
	print("============================================================")
	quit(1 if errors.size() > 0 else 0)

func _test_1_data_and_assets(gd) -> void:
	var before = errors.size()
	var AssembledCardScript = load("res://scripts/assembled_card.gd")
	var MoveVFXScript = load("res://scripts/move_vfx.gd")

	# Types, icons, themes
	for t in EXPECTED_TYPES:
		if not gd.global_type_chart.has(t):
			_fail("DATA", "Type missing in global_type_chart: " + t)
		if gd.get_type_icon_texture(t) == null:
			_fail("DATA", "Missing type icon: " + t)
		if not AssembledCardScript.TYPE_THEMES.has(t):
			_fail("DATA", "Missing AssembledCard.TYPE_THEMES: " + t)

	# All Pokemon
	var pkmn_checked := 0
	var missing_tex := 0
	for pid in gd.pokemon_catalog:
		pkmn_checked += 1
		var inst = gd.create_pokemon_instance(pid)
		if not inst:
			_fail("DATA", "Null Pokemon instance for id=%s" % str(pid))
			continue
		var pt = gd.normalize_type_key(inst.type)
		if not EXPECTED_TYPES.has(pt):
			_fail("DATA", "Invalid type '%s' on %s" % [pt, inst.name])
		if inst.max_hp <= 0 or inst.speed <= 0:
			_fail("DATA", "Invalid stats on %s (hp=%d spd=%d)" % [inst.name, inst.max_hp, inst.speed])
		if inst.moves.size() < 2 or inst.moves[0] == null or inst.moves[1] == null:
			_fail("DATA", "Missing move slot on %s" % inst.name)
		if gd.get_pokemon_texture(inst.texture_path) == null:
			missing_tex += 1
			_fail("DATA", "Missing card texture '%s' for %s" % [inst.texture_path, inst.name])

	# All Moves
	var seen_moves := {}
	for mk in gd.moves_catalog:
		var md = gd.moves_catalog[mk]
		var mn = str(md.get("name", ""))
		if seen_moves.has(mn):
			continue
		seen_moves[mn] = true
		var mt = gd.normalize_type_key(str(md.get("type", "")))
		if not EXPECTED_TYPES.has(mt):
			_fail("DATA", "Invalid move type '%s' on %s" % [mt, mn])
		var cost = int(md.get("cost", 0))
		var min_req = int(md.get("req", 0))
		var dmg = int(md.get("dmg", 0))
		if min_req > cost and cost > 0:
			_fail("DATA", "Move %s has req (%d) > cost (%d)" % [mn, min_req, cost])
		if dmg == 0 and cost > 0 and min_req == 0:
			_fail("DATA", "0-DMG status move %s allows 0-energy use" % mn)
		if gd.get_move_sfx_stream(mn) == null:
			_fail("DATA", "Missing SFX stream for move: " + mn)
		if MoveVFXScript.resolve_archetype(mn, mt, str(md.get("effect_type", "")), dmg) == "":
			_fail("DATA", "Empty VFX archetype for move: " + mn)

	if errors.size() == before:
		passed_suites += 1
	print("[1/6] Data & Assets: %d PKMN, %d Moves, %d Types (missing_tex=%d)" % [pkmn_checked, seen_moves.size(), EXPECTED_TYPES.size(), missing_tex])

func _test_2_type_chart_matrix(gd) -> void:
	var before = errors.size()
	# No type can be simultaneously weak and resistant to the same attack type
	for def_t in EXPECTED_TYPES:
		var w = gd.get_default_weakness_for_type(def_t)
		var r = gd.get_default_resistance_for_type(def_t)
		for atk_t in EXPECTED_TYPES:
			var is_w = gd.types_match(w, atk_t)
			var is_r = gd.is_attack_resisted(def_t, r, atk_t)
			if is_w and is_r:
				_fail("TYPES", "Contradiction: %s is both weak AND resistant to %s" % [def_t, atk_t])

	# Key design assertions
	var rules = [
		["FIGHTING", "FIGHTING", true, false],
		["FIGHTING", "PSYCHIC", true, false],
		["FIGHTING", "FAIRY", true, false],
		["GHOST", "GHOST", true, false],
		["DRAGON", "DRAGON", true, false],
		["DRAGON", "ICE", true, false],
		["DRAGON", "FAIRY", true, false],
		["FAIRY", "DRAGON", false, true],
		["FAIRY", "POISON", true, false],
		["FAIRY", "STEEL", true, false],
		["NORMAL", "NORMAL", false, false],
		["NORMAL", "GHOST", false, true],
		["PSYCHIC", "BUG", true, false],
		["DARK", "BUG", true, false],
		["STEEL", "DRAGON", false, true],
		["STEEL", "FIRE", true, false]
	]
	for rule in rules:
		var def_t: String = rule[0]
		var atk_t: String = rule[1]
		var exp_w: bool = rule[2]
		var exp_r: bool = rule[3]
		var got_w = gd.types_match(gd.get_default_weakness_for_type(def_t), atk_t)
		var got_r = gd.is_attack_resisted(def_t, gd.get_default_resistance_for_type(def_t), atk_t)
		if got_w != exp_w or got_r != exp_r:
			_fail("TYPES", "Rule fail %s->%s: got w=%s r=%s, exp w=%s r=%s" % [atk_t, def_t, got_w, got_r, exp_w, exp_r])

	if errors.size() == before:
		passed_suites += 1
	print("[2/6] 18-Type Matrix (324 matchups verified)")

func _test_3_campaigns_and_bosses(gd) -> void:
	var before = errors.size()
	var valid_names := {}
	for pid in gd.pokemon_catalog:
		valid_names[str(gd.pokemon_catalog[pid].get("name", "")).strip_edges().to_lower()] = true

	var validate_stage := func(label: String, st: Dictionary):
		var names = st.get("team_pokemon_names", [])
		var ids = st.get("team_pokemon_ids", [])
		if names.is_empty() and ids.is_empty():
			_fail("CAMPAIGN", "%s has empty team" % label)
			return
		for pname in names:
			var low = str(pname).strip_edges().to_lower()
			if not valid_names.has(low):
				_fail("CAMPAIGN", "%s references unknown Pokemon '%s'" % [label, str(pname)])
		for pid in ids:
			if not gd.pokemon_catalog.has(int(pid)):
				_fail("CAMPAIGN", "%s references invalid Pokemon ID %s" % [label, str(pid)])

	var stage_count := 0
	for ep_id in gd.ADVENTURE_EPISODES:
		var ep = gd.ADVENTURE_EPISODES[ep_id]
		var stages = ep.get("stages", [])
		var routes = ep.get("routes", {})
		if stages.is_empty() and routes.is_empty():
			_fail("CAMPAIGN", "Episode %s has neither stages nor routes" % str(ep_id))
		for st in stages:
			stage_count += 1
			validate_stage.call("Ep %s stage %s" % [str(ep_id), str(st.get("stage_num", "?"))], st)
		for rk in routes:
			var r_stages = routes[rk].get("stages", [])
			if r_stages.is_empty():
				_fail("CAMPAIGN", "Episode %s route %s has empty stages" % [str(ep_id), str(rk)])
			for rst in r_stages:
				stage_count += 1
				validate_stage.call("Ep %s/%s stage %s" % [str(ep_id), str(rk), str(rst.get("stage_num", "?"))], rst)

	for e4_key in gd.ELITE_FOUR_ROSTER:
		var e4 = gd.ELITE_FOUR_ROSTER[e4_key]
		for pname in e4.get("team_pokemon_names", []):
			if not valid_names.has(str(pname).strip_edges().to_lower()):
				_fail("CAMPAIGN", "Elite Four %s unknown Pokemon '%s'" % [e4_key, str(pname)])

	for bid in gd.ALL_BOSS_IDS:
		if not gd.pokemon_catalog.has(int(bid)):
			_fail("CAMPAIGN", "Boss ID %s missing in pokemon_catalog" % str(bid))

	if errors.size() == before:
		passed_suites += 1
	print("[3/6] Campaigns & Bosses: %d episodes, %d stages, %d E4, %d bosses" % [
		gd.ADVENTURE_EPISODES.size(), stage_count, gd.ELITE_FOUR_ROSTER.size(), gd.ALL_BOSS_IDS.size()
	])

func _test_4_combat_engine_fuzz(gd, bm) -> void:
	var before = errors.size()
	var battle_scene = load("res://scenes/battle.tscn")
	if not battle_scene:
		_fail("COMBAT", "Failed to load res://scenes/battle.tscn")
		return

	var battle = battle_scene.instantiate()
	root.add_child(battle)
	await process_frame

	# Verify 18x18 type chart matrix
	if battle.type_chart_cell_buttons.size() != 18 * 18:
		_fail("COMBAT", "TypeChartModal expected 324 cells, got %d" % battle.type_chart_cell_buttons.size())

	# Verify MISS energy refund math (rounded UP, min 1, clamped at max_energy)
	var test_p = gd.create_pokemon_instance(0)
	test_p.max_energy = 10
	var refund_cases = {1: 1, 2: 1, 3: 2, 4: 2, 5: 3}
	for spent in refund_cases:
		test_p.current_energy = 0
		var got = battle._refund_missed_energy(test_p, spent, null)
		if got != refund_cases[spent]:
			_fail("COMBAT", "Miss refund failed for spent=%d: got=%d exp=%d" % [spent, got, refund_cases[spent]])

	# Fuzz 60 real attacks covering all 18 types + signature edge cases
	var edge_pairs = [
		[71, 452],  # Machamp (FIGHTING) vs Lucario (FIGHTING)
		[37, 164],  # Clefable (FAIRY) vs Dragonite (DRAGON)
		[467, 449], # Togekiss (FAIRY) vs Garchomp (DRAGON)
		[133, 165], # Scizor (BUG) vs Mewtwo (PSYCHIC)
		[223, 490], # Heracross (BUG) vs Darkrai (DARK)
		[98, 476],  # Gengar (GHOST) vs Dusknoir (GHOST)
		[381, 389], # Metagross (STEEL) vs Rayquaza (DRAGON)
		[146, 378], # Lapras (ICE) vs Salamence (DRAGON)
		[297, 164], # Shedinja (Wonder Guard) vs Dragonite
		[493, 387], # Crystal Onix vs Kyogre
		[45, 5],    # Crobat (POISON) vs Venusaur (GRASS)
		[253, 6],   # Tyranitar (ROCK) vs Charizard (FIRE)
		[18, 223],  # Pidgeot (FLYING) vs Heracross (BUG)
		[158, 98],  # Snorlax (Thick Fat/NORMAL) vs Gengar (GHOST)
		[195, 388], # Azumarill (FAIRY) vs Groudon (GROUND)
	]
	var attacks_sim := 0
	var rng = RandomNumberGenerator.new()
	rng.seed = 424242

	# Add 15 more seeded random pairs
	var all_ids = gd.pokemon_catalog.keys()
	for _i in range(15):
		var a = int(all_ids[rng.randi() % all_ids.size()])
		var b = int(all_ids[rng.randi() % all_ids.size()])
		edge_pairs.append([a, b])

	for pair in edge_pairs:
		var att = gd.create_pokemon_instance(pair[0])
		var def = gd.create_pokemon_instance(pair[1])
		if not att or not def:
			continue
		battle.player_team = [att]
		battle.enemy_team = [def]
		battle.active_player_idx = 0
		battle.active_enemy_idx = 0
		battle.is_battle_over = false
		att.current_energy = att.max_energy
		def.current_energy = def.max_energy
		for m in att.moves:
			if not m:
				continue
			att.current_hp = att.max_hp
			def.current_hp = def.max_hp
			att.current_energy = att.max_energy
			var eff_c = battle.get_effective_move_cost(m, att, def)
			var spend = min(att.current_energy, max(m.min_energy_req, eff_c))
			battle.perform_attack(att, def, m, false, spend, battle.player_card_img, battle.enemy_card_img)
			attacks_sim += 1
			if bm:
				var inv_issues = bm.check_combat_invariants(att, def, attacks_sim, "%s->%s (%s)" % [att.name, def.name, m.name])
				if inv_issues > 0:
					_fail("COMBAT", "Invariant violation on %s -> %s (%s)" % [att.name, def.name, m.name])

	if bm:
		bm.disarm_turn_watchdog()
	battle.queue_free()
	await process_frame

	if errors.size() == before:
		passed_suites += 1
	print("[4/6] Combat Fuzz & Edge Cases: %d live attacks simulated cleanly" % attacks_sim)

func _test_5_bug_monitor_self_check(bm) -> void:
	var before = errors.size()
	if not bm:
		_fail("MONITOR", "BugMonitor missing")
		return
	var res = bm.run_quick_self_check()
	if not res.get("ok", false):
		for fd in res.get("findings", []):
			_fail("MONITOR", fd)
	var rep = bm.build_diagnostic_report()
	if not ("QA Report" in rep):
		_fail("MONITOR", "Diagnostic report malformed")
	if errors.size() == before:
		passed_suites += 1
	print("[5/6] BugMonitor Self-Check: " + str(res.get("summary", "")))

func _test_6_scenes_and_cards(gd) -> void:
	var before = errors.size()
	var mm_scene = load("res://scenes/main_menu.tscn")
	if not mm_scene:
		_fail("SCENES", "Failed to load main_menu.tscn")
	var card_scene = load("res://scenes/assembled_card.tscn")
	if not card_scene:
		_fail("SCENES", "Failed to load assembled_card.tscn")
	else:
		var card = card_scene.instantiate()
		root.add_child(card)
		# Render one card of EVERY one of the 18 types
		var tested_types := {}
		for pid in gd.pokemon_catalog:
			var d = gd.pokemon_catalog[pid]
			var t = gd.normalize_type_key(str(d.get("type", "")))
			if not tested_types.has(t):
				card.setup(d, true)
				tested_types[t] = true
			if tested_types.size() >= 18:
				break
		if tested_types.size() < 18:
			_fail("SCENES", "Only tested %d/18 card types" % tested_types.size())
		card.queue_free()
		await process_frame

	if errors.size() == before:
		passed_suites += 1
	print("[6/6] Scenes & 18-Type Card Rendering: OK")
