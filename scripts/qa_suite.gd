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

	# Backup original user://profile_save.json so running QA NEVER overwrites the developer's local save!
	var save_path: String = gd.SAVE_FILE_PATH
	var had_orig_save: bool = FileAccess.file_exists(save_path)
	var orig_save_bytes: PackedByteArray = FileAccess.get_file_as_bytes(save_path) if had_orig_save else PackedByteArray()

	_test_1_data_and_assets(gd)
	_test_2_type_chart_matrix(gd)
	_test_3_campaigns_and_bosses(gd)
	await _test_4_combat_engine_fuzz(gd, bm)
	_test_5_bug_monitor_self_check(bm)
	await _test_6_scenes_and_cards(gd)

	# Restore original user://profile_save.json verbatim on disk
	if had_orig_save:
		var rf := FileAccess.open(save_path, FileAccess.WRITE)
		if rf:
			rf.store_buffer(orig_save_bytes)
			rf.close()
	elif FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))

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

	var es_leak_words := ["Domador", "Montañista", "Montañero", "Exorcista", "Luchador", "Cazabichos", "Recluta", "Alto Mando", "Líder ", "Psíquico ", "Esquiadora", "Marinero", "Caballero", "Karateka"]
	var validate_stage := func(label: String, st: Dictionary):
		var names = st.get("team_pokemon_names", [])
		var ids = st.get("team_pokemon_ids", [])
		if names.is_empty() and ids.is_empty():
			_fail("CAMPAIGN", "%s has empty team" % label)
			return
		var tn_en = str(st.get("trainer_name", ""))
		var tt_en = str(st.get("trainer_title", ""))
		if tn_en != "" and str(st.get("trainer_name_es", "")) == "":
			_fail("CAMPAIGN", "%s missing trainer_name_es for '%s'" % [label, tn_en])
		if tt_en != "" and str(st.get("trainer_title_es", "")) == "":
			_fail("CAMPAIGN", "%s missing trainer_title_es for '%s'" % [label, tt_en])
		for bad_w in es_leak_words:
			if bad_w in tn_en or bad_w in tt_en:
				_fail("CAMPAIGN", "%s has Spanish text '%s' in EN trainer field (%s / %s)" % [label, bad_w, tt_en, tn_en])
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

	# Verify Stadium 10-Match progression (zero 3v1, Lv.5 Aces in 7-9, 5 Champions Lv.10 Foil Ace in 10)
	if gd.TOURNAMENT_TOTAL_MATCHES != 10:
		_fail("CAMPAIGN", "TOURNAMENT_TOTAL_MATCHES expected 10, got %d" % gd.TOURNAMENT_TOTAL_MATCHES)
	if gd.STADIUM_CHAMPIONS.size() != 5:
		_fail("CAMPAIGN", "Expected 5 Stadium Champions, got %d" % gd.STADIUM_CHAMPIONS.size())
	for c_key in gd.STADIUM_CHAMPIONS:
		var c_data = gd.STADIUM_CHAMPIONS[c_key]
		var c_ids = c_data.get("team_ids", [])
		if c_ids.size() != 3:
			_fail("CAMPAIGN", "Champion %s expected 3 team_ids, got %d" % [c_key, c_ids.size()])
		for cid in c_ids:
			if not gd.pokemon_catalog.has(int(cid)):
				_fail("CAMPAIGN", "Champion %s invalid Pokemon ID %s" % [c_key, str(cid)])
	for m_num in range(1, 11):
		var m_team = gd.generate_tournament_rival_team(m_num)
		var exp_sz = gd.get_tournament_expected_team_size(m_num)
		if m_team.size() < 2 or m_team.size() != exp_sz:
			_fail("CAMPAIGN", "Stadium match %d invalid team size: got %d, exp %d (must be >=2)" % [m_num, m_team.size(), exp_sz])
		var ace_cfg = gd.get_tournament_ace_config(m_num)
		if m_num <= 6 and bool(ace_cfg.get("has_ace", false)):
			_fail("CAMPAIGN", "Stadium match %d should not have Foil Ace" % m_num)
		elif m_num >= 7 and m_num <= 9:
			if int(ace_cfg.get("level", 0)) != 5 or str(ace_cfg.get("foil_type", "")) != "gym_leader_ace":
				_fail("CAMPAIGN", "Stadium match %d expected Lv.5 gym_leader_ace" % m_num)
		elif m_num == 10:
			if int(ace_cfg.get("level", 0)) != gd.MAX_CARD_LEVEL or str(ace_cfg.get("foil_type", "")) != "champion_ace":
				_fail("CAMPAIGN", "Stadium match 10 expected Lv.%d champion_ace" % gd.MAX_CARD_LEVEL)
			var ace_test = gd.create_pokemon_instance(int(m_team[2]), false)
			var base_bst = ace_test.max_hp + ace_test.attack + ace_test.defense
			gd.apply_upgrade_level_to_instance(ace_test, gd.MAX_CARD_LEVEL, str(ace_cfg.get("nature", "")))
			var upg_bst = ace_test.max_hp + ace_test.attack + ace_test.defense
			if ace_test.level != gd.MAX_CARD_LEVEL or upg_bst <= base_bst:
				_fail("CAMPAIGN", "Champion Ace Lv.10 upgrade failed on %s (bst %d -> %d)" % [ace_test.name, base_bst, upg_bst])

	# Verify Online Co-op 2v2 Doubles Adventures (2x3 vs 2x(2-3) AI, Team Rocket 6 + Duo League 9 + 3-item cap)
	var coop_script = load("res://scripts/coop_campaign_data.gd")
	if not coop_script:
		_fail("CAMPAIGN", "Failed to load res://scripts/coop_campaign_data.gd")
	else:
		if coop_script.COOP_MAX_BAG_ITEMS != 3 or coop_script.COOP_TEAM_SIZE_PER_PLAYER != 3:
			_fail("CAMPAIGN", "Co-op constants mismatch (expected bag=3, team=3)")
		if coop_script.get_total_matches("team_rocket") != 6 or coop_script.get_total_matches("duo_league") != 9:
			_fail("CAMPAIGN", "Co-op total match counts mismatch (expected 6 and 9)")
		for leg_id in coop_script.ROCKET_LEGENDARY_BOSS_POOL:
			if not gd.pokemon_catalog.has(int(leg_id)):
				_fail("CAMPAIGN", "Co-op Legendary boss ID %s missing in catalog" % str(leg_id))
		var test_seed := 13579
		var test_leg = coop_script.pick_random_legendary_boss_id(test_seed)
		for rm in range(1, 7):
			var duo_h = coop_script.generate_enemy_duo_teams(gd, "team_rocket", rm, test_seed, test_leg, false)
			var duo_g = coop_script.generate_enemy_duo_teams(gd, "team_rocket", rm, test_seed, test_leg, false)
			var a_ids: Array = duo_h["enemy_a"]["ids"]
			var b_ids: Array = duo_h["enemy_b"]["ids"]
			if a_ids != duo_g["enemy_a"]["ids"] or b_ids != duo_g["enemy_b"]["ids"]:
				_fail("CAMPAIGN", "Co-op Team Rocket match %d non-deterministic" % rm)
			if rm < 6 and (a_ids.size() < 2 or b_ids.size() < 2):
				_fail("CAMPAIGN", "Co-op Team Rocket match %d expected 2 AI trainers with 2-3 PKMN each" % rm)
			if rm == 6 and (a_ids.size() != 1 or not b_ids.is_empty()):
				_fail("CAMPAIGN", "Co-op Team Rocket match 6 expected 1 Legendary Raid Boss")
			for eid in (a_ids + b_ids):
				if not gd.pokemon_catalog.has(int(eid)):
					_fail("CAMPAIGN", "Co-op Team Rocket match %d invalid enemy ID %s" % [rm, str(eid)])
		var r6_info = coop_script.get_match_info("team_rocket", 6, false, test_leg, "", gd)
		if int(r6_info.get("ace_level", 0)) != gd.MAX_CARD_LEVEL or float(r6_info.get("boss_hp_mult", 1.0)) <= 2.0:
			_fail("CAMPAIGN", "Co-op Team Rocket Battle 6 Boss expected Lv.%d and >2.0x HP" % gd.MAX_CARD_LEVEL)
		for dm in range(1, 10):
			var d_h = coop_script.generate_enemy_duo_teams(gd, "duo_league", dm, test_seed, test_leg, false)
			var d_g = coop_script.generate_enemy_duo_teams(gd, "duo_league", dm, test_seed, test_leg, false)
			var da: Array = d_h["enemy_a"]["ids"]
			var db: Array = d_h["enemy_b"]["ids"]
			if da != d_g["enemy_a"]["ids"] or db != d_g["enemy_b"]["ids"]:
				_fail("CAMPAIGN", "Co-op Duo League match %d non-deterministic" % dm)
			if da.size() < 2 or da.size() > 3 or db.size() < 2 or db.size() > 3:
				_fail("CAMPAIGN", "Co-op Duo League match %d expected 2-3 PKMN per AI trainer (got %d & %d)" % [dm, da.size(), db.size()])
			for eid in (da + db):
				if not gd.pokemon_catalog.has(int(eid)):
					_fail("CAMPAIGN", "Co-op Duo League match %d invalid enemy ID %s" % [dm, str(eid)])
		var d9_info = coop_script.get_match_info("duo_league", 9, false, test_leg, "", gd)
		if d9_info.has("enemy_a_ids") or str(d9_info.get("ace_foil", "")) != "gym_leader_ace":
			_fail("CAMPAIGN", "Co-op Duo League match 9 must be random teams with gym_leader_ace (not fixed Champions)")
		var d9_a = coop_script.generate_enemy_team_ids(gd, "duo_league", 9, 11111, test_leg, "")
		var d9_b = coop_script.generate_enemy_team_ids(gd, "duo_league", 9, 99999, test_leg, "")
		if d9_a.size() != 6 or d9_b.size() != 6 or d9_a == d9_b:
			_fail("CAMPAIGN", "Co-op Duo League match 9 should generate 6 random PKMN (3+3) varying across room seeds")
		# Validate Legendary ban in Co-op team validation (3 PKMN team)
		var saved_unlocked = gd.player_unlocked_ids.duplicate()
		for uid_t in [0, 3, test_leg]:
			if not (uid_t in gd.player_unlocked_ids):
				gd.player_unlocked_ids.append(uid_t)
		var v_leg = gd.validate_coop_team([0, 3, test_leg])
		if bool(v_leg.get("ok", true)):
			_fail("CAMPAIGN", "validate_coop_team failed to ban Legendary ID %d" % test_leg)
		gd.player_unlocked_ids = saved_unlocked

	if errors.size() == before:
		passed_suites += 1
	print("[3/6] Campaigns, Stadium & Co-op 2v2: %d episodes, %d stages, 10 Stadium + 6 Rocket + 9 Duo League" % [
		gd.ADVENTURE_EPISODES.size(), stage_count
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

	# Verify proportional Speed modifiers (slow 24 SPD vs fast 70 SPD)
	var slow_d = gd.scale_speed_delta(24, 0.25, 6)
	var fast_d = gd.scale_speed_delta(70, 0.25, 6)
	if slow_d != 6 or fast_d != 18 or fast_d <= slow_d:
		_fail("COMBAT", "Proportional speed scaling failed: slow=%d fast=%d" % [slow_d, fast_d])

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

	var coop_ui_script = load("res://scripts/coop_camp_ui.gd")
	if not coop_ui_script:
		_fail("SCENES", "Failed to load res://scripts/coop_camp_ui.gd")
	else:
		var cui = coop_ui_script.new()
		root.add_child(cui)
		await process_frame
		cui.refresh_ui()
		cui.queue_free()
		await process_frame

	var coop_battle_scn = load("res://scenes/coop_battle_2v2.tscn")
	if not coop_battle_scn:
		_fail("SCENES", "Failed to load res://scenes/coop_battle_2v2.tscn")
	else:
		gd.coop_adventure_id = "duo_league"
		gd.coop_match_number = 9
		gd.coop_room_seed = 42424
		var cb2 = coop_battle_scn.instantiate()
		root.add_child(cb2)
		await process_frame
		if cb2.teams["P1"].size() != 3 or cb2.teams["P2"].size() != 3 or cb2.teams["E1"].size() != 3 or cb2.teams["E2"].size() != 3:
			_fail("SCENES", "CoopBattle2v2 Match 9 expected 3+3 vs 3+3 active teams")
		var active_count := 0
		for sk in ["P1", "P2", "E1", "E2"]:
			if cb2._get_alive_active(sk) != null:
				active_count += 1
		if active_count != 4:
			_fail("SCENES", "CoopBattle2v2 expected 4 active Pokemon on field, got %d" % active_count)
		# Simulate a 2v2 attack & target switch
		cb2._select_target("E2")
		if cb2.selected_target_slot != "E2":
			_fail("SCENES", "CoopBattle2v2 failed to switch target to E2")
		var p1_act = cb2._get_alive_active("P1")
		if p1_act and not p1_act.moves.is_empty():
			p1_act.current_energy = p1_act.max_energy
			cb2._execute_move_core("P1", "E2", p1_act.moves[0], int(p1_act.moves[0].cost))
		cb2.queue_free()
		await process_frame

	var lb_script = load("res://scripts/leaderboard_ui.gd")
	if not lb_script:
		_fail("SCENES", "Failed to load res://scripts/leaderboard_ui.gd")
	else:
		var lb_entry = gd.get_my_leaderboard_entry()
		if not lb_entry.has("frontier_score") or int(lb_entry["frontier_score"]) < 0:
			_fail("SCENES", "GameData.get_my_leaderboard_entry() missing valid frontier_score")
		var lb_ui = lb_script.new()
		root.add_child(lb_ui)
		await process_frame
		lb_ui._all_entries.assign([lb_entry])
		for cat in lb_script.CATEGORIES:
			lb_ui._active_cat = cat["id"]
			lb_ui._render_entries()
		lb_ui.queue_free()
		await process_frame

	# Verify Hidden Shop Boss/Event Exclusion & Card Upgrade Copy/Legendary Rules
	for boss_id in gd.ALL_BOSS_IDS:
		if not gd.is_card_excluded_from_hidden_shop(boss_id):
			_fail("SCENES", "Boss/Event card ID %d must be excluded from Hidden Shop" % boss_id)
		var buy_res = gd.buy_card_from_hidden_shop(boss_id)
		if bool(buy_res.get("success", true)):
			_fail("SCENES", "buy_card_from_hidden_shop must reject Boss/Event ID %d" % boss_id)

	var norm_id := 0 # Bulbasaur (Initial/Common -> Ivysaur Rare -> Venusaur Epic, max Lv.10)
	var leg_id := 165 # Mewtwo (Legendary, max Lv.5, 1 copy at Lv.3->4)
	if gd.get_card_max_level(norm_id) != 10 or gd.get_card_max_level(leg_id) != 5:
		_fail("SCENES", "Card max level mismatch (expected normal=10, legendary=5)")
	var req3 = gd.get_card_level_up_copy_requirement(norm_id, 3)
	var req6 = gd.get_card_level_up_copy_requirement(norm_id, 6)
	var req9 = gd.get_card_level_up_copy_requirement(norm_id, 9)
	if int(req3.get("required_copies", 0)) != 3 or int(req3.get("stage_depth", -1)) != 0:
		_fail("SCENES", "Lv.3->4 Bulbasaur expected 3x Basic (depth 0), got: %s" % str(req3))
	if int(req6.get("required_copies", 0)) != 1 or int(req6.get("stage_depth", -1)) != 1:
		_fail("SCENES", "Lv.6->7 Bulbasaur line expected 1x Stage 1 (depth 1), got: %s" % str(req6))
	if int(req9.get("required_copies", 0)) != 1 or int(req9.get("stage_depth", -1)) != 2:
		_fail("SCENES", "Lv.9->10 Bulbasaur line expected 1x Stage 2 (depth 2), got: %s" % str(req9))
	if gd.get_card_level_up_required_copies(norm_id, 2) != 0:
		_fail("SCENES", "Lv.2->3 must require 0 copies")
	if gd.get_card_level_up_required_copies(leg_id, 3) != 1 or gd.get_card_level_up_required_copies(leg_id, 4) != 0 or gd.get_card_level_up_required_copies(leg_id, 5) != 0:
		_fail("SCENES", "Legendary card copy milestone schedule mismatch")
	if gd.get_card_level_up_required_copies(gd.RED_GYARADOS_CARD_ID, 3) != 0:
		_fail("SCENES", "Unique event card Red Gyarados must not require duplicate copies")
	var rm_chk = gd.get_card_upgrade_roadmap_text(norm_id, true)
	if not rm_chk.contains("Lv.4:") or not rm_chk.contains("Lv.7:") or not rm_chk.contains("Lv.10:"):
		_fail("SCENES", "Upgrade roadmap text incomplete: %s" % rm_chk)

	# Test live stage-gated multi-copy upgrade consumption (snapshot & restore so profile stays clean)
	var snap_gold = gd.get_active_campaign_gold()
	var snap_upg = gd.player_line_upgrades.duplicate(true)
	var snap_stocks = gd.player_card_stocks.duplicate(true)
	var root_norm = gd.get_root_pokemon_id(norm_id)
	gd.set_active_campaign_gold(15000)
	gd.player_line_upgrades[str(root_norm)] = {"level": 3, "nature": "neutral"}
	for mid in gd.get_pokemon_line_member_ids(norm_id):
		gd.player_card_stocks[mid] = 1
	# Only 2 extra Bulbasaurs (stock=3) should fail when 3 extra copies are required
	gd.player_card_stocks[norm_id] = 3
	var fail_u = gd.upgrade_pokemon_line_level(norm_id)
	if bool(fail_u.get("success", true)) or str(fail_u.get("error", "")) != "NOT_ENOUGH_COPIES":
		_fail("SCENES", "Expected NOT_ENOUGH_COPIES for Lv.3->4 with only 2 extras (need 3), got: %s" % str(fail_u))
	# 3 extra Bulbasaurs (stock=4) succeeds and leaves stock=1
	gd.player_card_stocks[norm_id] = 4
	var ok_u = gd.upgrade_pokemon_line_level(norm_id)
	if not bool(ok_u.get("success", false)) or int(ok_u.get("new_level", 0)) != 4 or gd.get_card_stock(norm_id) != 1:
		_fail("SCENES", "Expected Lv.3->4 upgrade to consume 3 copies (stock 4->1), got: %s" % str(ok_u))
	# At Lv.6->7, extra Basic copies must NOT satisfy Stage 1 requirement!
	gd.player_line_upgrades[str(root_norm)] = {"level": 6, "nature": "neutral"}
	gd.player_card_stocks[norm_id] = 10
	var fail_s1 = gd.upgrade_pokemon_line_level(norm_id)
	if bool(fail_s1.get("success", true)) or str(fail_s1.get("error", "")) != "NOT_ENOUGH_COPIES":
		_fail("SCENES", "Expected Basic copies to NOT satisfy Lv.6->7 Stage 1 requirement, got: %s" % str(fail_s1))
	var s1_ids: Array = req6.get("stage_ids", [])
	if not s1_ids.is_empty():
		var s1_id: int = int(s1_ids[0])
		gd.player_card_stocks[s1_id] = 2
		var ok_s1 = gd.upgrade_pokemon_line_level(norm_id)
		if not bool(ok_s1.get("success", false)) or int(ok_s1.get("new_level", 0)) != 7 or gd.get_card_stock(s1_id) != 1:
			_fail("SCENES", "Expected Stage 1 extra copy to satisfy Lv.6->7 (stock 2->1), got: %s" % str(ok_s1))
	gd.set_active_campaign_gold(snap_gold)
	gd.player_line_upgrades = snap_upg
	gd.player_card_stocks = snap_stocks

	# Verify Diamond -> Gold Exchange packs (230G/10D, 1200G/50D, 2500G/100D)
	var snap_d = gd.player_diamonds
	var snap_g2 = gd.get_active_campaign_gold()
	gd.player_diamonds = 160
	gd.set_active_campaign_gold(0)
	var gx1 = gd.buy_gold_with_diamonds("gold_small")
	var gx2 = gd.buy_gold_with_diamonds("gold_medium")
	var gx3 = gd.buy_gold_with_diamonds("gold_large")
	var gx_fail = gd.buy_gold_with_diamonds("gold_small")
	if not bool(gx1.get("success", false)) or not bool(gx2.get("success", false)) or not bool(gx3.get("success", false)) or bool(gx_fail.get("success", true)):
		_fail("SCENES", "Diamond->Gold exchange check failed")
	if gd.player_diamonds != 0 or gd.get_active_campaign_gold() != (230 + 1200 + 2500):
		_fail("SCENES", "Diamond->Gold totals mismatch: d=%d g=%d" % [gd.player_diamonds, gd.get_active_campaign_gold()])
	gd.player_diamonds = snap_d
	gd.set_active_campaign_gold(snap_g2)

	# Verify Legendary Hidden Shop exclusion & 1.0% Legendary booster rate across regions
	if not gd.is_card_excluded_from_hidden_shop(165) or bool(gd.buy_card_from_hidden_shop(165).get("success", true)):
		_fail("SCENES", "Legendary ID 165 (Mewtwo) must be excluded from Hidden Shop")
	for reg_chk in ["Kanto", "Johto", "Hoenn", "Sinnoh"]:
		var r_list = gd.get_booster_rarity_rates(reg_chk)
		var leg_pct := -1.0
		for r_it in r_list:
			if str(r_it.get("name", "")) == "Legendary":
				leg_pct = float(r_it.get("percent", -1.0))
		if absf(leg_pct - 1.0) > 0.05:
			_fail("SCENES", "Booster Legendary rate in %s expected 1.0%%, got %.2f%%" % [reg_chk, leg_pct])

	# Verify per-item caps (10/5/3/5/5/5) & Camp Shop timing (Start + Pre-Final only)
	if gd.get_item_max_cap("potion") != 10 or gd.get_item_max_cap("super_potion") != 5 or gd.get_item_max_cap("hyper_potion") != 3 or gd.get_item_max_cap("revive") != 5 or gd.get_item_max_cap("remedy") != 5 or gd.get_item_max_cap("ether") != 5:
		_fail("SCENES", "Per-item bag caps mismatch")
	var snap_sub = gd.campaign_submode
	var snap_cm = gd.campaign_match_number
	gd.is_online_coop_mode = false
	gd.campaign_submode = "TOURNAMENT"
	gd.campaign_match_number = 1
	var shop_m1 = gd.get_camp_shop_phase()
	gd.campaign_match_number = 5
	var shop_m5 = gd.get_camp_shop_phase()
	gd.campaign_match_number = 6
	var shop_m6 = gd.get_camp_shop_phase()
	gd.campaign_match_number = 10
	var shop_m10 = gd.get_camp_shop_phase()
	gd.campaign_submode = snap_sub
	gd.campaign_match_number = snap_cm
	if shop_m1 != "START" or shop_m5 != "CLOSED" or shop_m6 != "MID" or shop_m10 != "PRE_FINAL":
		_fail("SCENES", "Camp Shop timing mismatch for Stadium (m1=%s m5=%s m6=%s m10=%s)" % [shop_m1, shop_m5, shop_m6, shop_m10])

	# Verify CaptureMinigameUI & Pokeball tiers (3/7/15 G)
	if gd.POKEBALL_TIERS.size() != 3 or int(gd.POKEBALL_TIERS[0]["cost"]) != 3 or int(gd.POKEBALL_TIERS[1]["cost"]) != 7 or int(gd.POKEBALL_TIERS[2]["cost"]) != 15:
		_fail("SCENES", "Pokeball tiers expected costs 3, 7, 15 G")
	var c_pb = gd.compute_capture_chance("Rare", "pokeball", 0.0)
	var c_gb = gd.compute_capture_chance("Rare", "greatball", 0.0)
	var c_ub = gd.compute_capture_chance("Rare", "ultraball", 0.0)
	if not (c_pb < c_gb and c_gb < c_ub):
		_fail("SCENES", "Pokeball capture ratios not strictly increasing")
	if int(round(gd.compute_capture_chance("Uncommon", "pokeball", 0.0) * 100.0)) != 50:
		_fail("SCENES", "Expected Uncommon + Pokeball = 50%%")
	if int(round(gd.compute_capture_chance("Legendary", "pokeball", 0.0) * 100.0)) != 10:
		_fail("SCENES", "Expected Legendary + Pokeball = 10%%")
	if int(round(gd.compute_capture_chance("Legendary", "ultraball", 0.0) * 100.0)) != 25:
		_fail("SCENES", "Expected Legendary + Ultraball = 25%%")
	var cap_script = load("res://scripts/capture_minigame_ui.gd")
	if not cap_script:
		_fail("SCENES", "Failed to load res://scripts/capture_minigame_ui.gd")
	else:
		var cap_ui = cap_script.new()
		root.add_child(cap_ui)
		await process_frame
		cap_ui.start_capture_queue([gd.pokemon_catalog[0]])
		cap_ui.queue_free()
		await process_frame

	# Verify Bilingual TrainerGuideUI (all 5 tabs in EN & ES) & onboarding tips state
	var snap_lang = gd.settings_language
	var snap_tips = gd.seen_onboarding_tips.duplicate(true)
	gd.seen_onboarding_tips = {}
	if gd.has_seen_tip("tip_qa_test"):
		_fail("SCENES", "Expected unseen tip_qa_test to return false")
	gd.seen_onboarding_tips["tip_qa_test"] = true
	if not gd.has_seen_tip("tip_qa_test"):
		_fail("SCENES", "Expected marked tip_qa_test to return true")
	var save_chk = gd.get_save_dict()
	var saved_tips = save_chk.get("campaign", {}).get("seen_onboarding_tips", {})
	if not (saved_tips is Dictionary and bool(saved_tips.get("tip_qa_test", false))):
		_fail("SCENES", "seen_onboarding_tips missing from get_save_dict()")
	gd.seen_onboarding_tips = snap_tips

	var guide_script = load("res://scripts/trainer_guide_ui.gd")
	if not guide_script:
		_fail("SCENES", "Failed to load res://scripts/trainer_guide_ui.gd")
	else:
		var guide_ui = guide_script.new()
		root.add_child(guide_ui)
		await process_frame
		for lang_code in ["en", "es"]:
			gd.settings_language = lang_code
			for tab_info in guide_ui.TABS:
				var tid: String = str(tab_info["id"])
				guide_ui.open_guide(tid)
				if guide_ui._body_rtl.text.strip_edges().length() < 120:
					_fail("SCENES", "TrainerGuideUI tab '%s' (%s) body unexpectedly short" % [tid, lang_code])
		guide_ui.queue_free()
		await process_frame
	gd.settings_language = snap_lang

	# Verify Status Overhaul (Elemental Immunities, 1 Major Status, -30% Burn ATK w/ Guts bypass, clear_all_statuses)
	var st_p = gd.create_pokemon_instance(gd.pokemon_catalog[0]["id"])
	if st_p:
		st_p.type = "FIRE"
		if not st_p.is_type_immune_to_status("BURN") or st_p.is_type_immune_to_status("PARALYZE"):
			_fail("SCENES", "FIRE elemental immunity check failed")
		st_p.type = "ELECTRIC"
		if not st_p.is_type_immune_to_status("PARALYZE"):
			_fail("SCENES", "ELECTRIC elemental immunity check failed")
		st_p.type = "ICE"
		if not st_p.is_type_immune_to_status("FREEZE"):
			_fail("SCENES", "ICE elemental immunity check failed")
		st_p.type = "STEEL"
		if not st_p.is_type_immune_to_status("POISON") or not st_p.is_type_immune_to_status("TOXIC"):
			_fail("SCENES", "STEEL poison/toxic immunity check failed")
		st_p.type = "GRASS"
		if not st_p.is_type_immune_to_status("SEEDED"):
			_fail("SCENES", "GRASS Leech Seed immunity check failed")
		st_p.attack = 100
		st_p.has_passive = false
		st_p.burn_turns = 3
		if not st_p.has_major_status() or st_p.get_effective_attack() != 70:
			_fail("SCENES", "Expected Burn to trigger has_major_status and -30%% ATK (70), got %d" % st_p.get_effective_attack())
		st_p.has_passive = true
		st_p.passive_name = "Guts"
		if st_p.get_effective_attack() != 100:
			_fail("SCENES", "Expected Guts to bypass Burn -30%% ATK penalty, got %d" % st_p.get_effective_attack())
		st_p.is_confused = true
		st_p.lock_foe_move = "Tackle"
		st_p.lock_foe_move_turns = 2
		st_p.clear_all_statuses()
		if st_p.has_major_status() or st_p.is_confused or st_p.lock_foe_move != "" or st_p.lock_foe_move_turns != 0:
			_fail("SCENES", "clear_all_statuses() failed to reset all status fields")

	# Verify UIStyle GBA Frame Picker (full Lobby & compact Battle modes)
	var uistyle_s = load("res://scripts/ui_style.gd")
	if not uistyle_s:
		_fail("SCENES", "Failed to load res://scripts/ui_style.gd")
	else:
		for is_cmp in [false, true]:
			var pk_res: Dictionary = uistyle_s.build_gba_frame_picker(is_cmp)
			var pk_root: Control = pk_res.get("root", null)
			var pk_ref: Callable = pk_res.get("refresh", Callable())
			if not pk_root or not pk_ref.is_valid():
				_fail("SCENES", "UIStyle.build_gba_frame_picker(%s) returned invalid structure" % str(is_cmp))
			else:
				root.add_child(pk_root)
				await process_frame
				pk_ref.call()
				pk_root.queue_free()
				await process_frame

		# Verify 3-Tier AI Difficulty System (scaling, optimal nature, enemy upgrades, Mastery save, selector UI)
		var snap_diff = gd.selected_difficulty
		var snap_run_diff = gd.active_run_difficulty
		var snap_best_eps = gd.adventure_episode_best_difficulty.duplicate(true)
		var snap_hard_w = gd.stats_hard_wins
		if gd.scale_reward_by_difficulty(100, gd.DIFFICULTY_EASY) != 50:
			_fail("SCENES", "Easy reward scaling expected 50 for 100")
		if gd.scale_reward_by_difficulty(100, gd.DIFFICULTY_NORMAL) != 100:
			_fail("SCENES", "Normal reward scaling expected 100 for 100")
		if gd.scale_reward_by_difficulty(100, gd.DIFFICULTY_HARD) != 150:
			_fail("SCENES", "Hard reward scaling expected 150 for 100")
		if gd.scale_reward_by_difficulty(5, gd.DIFFICULTY_EASY, true) != 0:
			_fail("SCENES", "Easy zero_on_easy scaling expected 0")
		var test_id: int = int(gd.pokemon_catalog[0]["id"])
		var opt_nat: String = gd.pick_optimal_nature_key(test_id)
		if opt_nat == "" or opt_nat == "neutral" or not gd.NATURES.has(opt_nat):
			_fail("SCENES", "pick_optimal_nature_key() returned invalid nature: %s" % opt_nat)
		var e_easy = gd.create_pokemon_instance(test_id)
		var e_hard = gd.create_pokemon_instance(test_id)
		if e_easy and e_hard:
			gd.apply_difficulty_to_enemy_instance(e_easy, gd.DIFFICULTY_EASY, false, false)
			if e_easy.nature != "neutral" or e_easy.level != 1:
				_fail("SCENES", "Easy enemy expected neutral Lv.1, got %s Lv.%d" % [e_easy.nature, e_easy.level])
			gd.apply_difficulty_to_enemy_instance(e_hard, gd.DIFFICULTY_HARD, true, true)
			if e_hard.nature != opt_nat or e_hard.level < 5 or e_hard.held_item == "":
				_fail("SCENES", "Hard champion ace expected optimal nature, Lv>=5, and held item; got %s Lv.%d item=%s" % [e_hard.nature, e_hard.level, e_hard.held_item])
			var badge_str = gd.format_pokemon_upgrade_badge(e_hard, false)
			if not badge_str.contains("Lv.") or not badge_str.contains("🍃"):
				_fail("SCENES", "format_pokemon_upgrade_badge() missing Lv. or Nature: %s" % badge_str)
		var snap_dia_diff = gd.player_diamonds
		gd.adventure_episode_best_difficulty.erase("999")
		var m_easy: int = gd.record_episode_difficulty_clear(999, gd.DIFFICULTY_EASY)
		var m_norm: int = gd.record_episode_difficulty_clear(999, gd.DIFFICULTY_NORMAL)
		var m_hard: int = gd.record_episode_difficulty_clear(999, gd.DIFFICULTY_HARD)
		if m_easy != 0 or m_norm != 3 or m_hard != 6:
			_fail("SCENES", "Mastery episode diamond bonuses unexpected: easy=%d norm=%d hard=%d" % [m_easy, m_norm, m_hard])
		var diff_save = gd.get_save_dict()
		if str(diff_save.get("adventure", {}).get("episode_best_difficulty", {}).get("999", "")) != gd.DIFFICULTY_HARD:
			_fail("SCENES", "episode_best_difficulty missing from get_save_dict().adventure")
		if not diff_save.get("campaign", {}).has("selected_difficulty") or not diff_save.get("campaign", {}).has("active_run_difficulty"):
			_fail("SCENES", "selected_difficulty / active_run_difficulty missing from get_save_dict().campaign")
		gd.player_diamonds = snap_dia_diff
		for lock_flag in [false, true]:
			var ds_res: Dictionary = uistyle_s.build_difficulty_selector(lock_flag, gd.DIFFICULTY_HARD)
			var ds_root: Control = ds_res.get("root", null)
			var ds_ref: Callable = ds_res.get("refresh", Callable())
			if not ds_root or not ds_ref.is_valid():
				_fail("SCENES", "UIStyle.build_difficulty_selector(%s) invalid" % str(lock_flag))
			else:
				root.add_child(ds_root)
				await process_frame
				ds_ref.call()
				ds_root.queue_free()
				await process_frame
		gd.selected_difficulty = snap_diff
		gd.active_run_difficulty = snap_run_diff
		gd.adventure_episode_best_difficulty = snap_best_eps
		gd.stats_hard_wins = snap_hard_w

		# Verify 8-Category Leaderboard (Mastery, PvP, Power, 30d Active filter) & Level Sort
		var lb8_script = load("res://scripts/leaderboard_ui.gd")
		if not lb8_script:
			_fail("SCENES", "Failed to load res://scripts/leaderboard_ui.gd")
		else:
			var lb8_ui = lb8_script.new()
			root.add_child(lb8_ui)
			await process_frame
			var now_u = int(Time.get_unix_time_from_system())
			lb8_ui._all_entries.assign([
				{
					"trainer_alias": "MasterPro", "avatar": "red", "is_self": true,
					"frontier_score": 2500, "master_episodes": 12, "hard_wins": 40, "no_item_wins": 8,
					"pvp_wins": 15, "pvp_total": 20, "pvp_win_rate_x10": 750, "tournaments_won": 2,
					"battles_won": 80, "battles_total": 100, "win_rate_x10": 800,
					"stadium_wins": 5, "championships_won": 3, "episodes_cleared": 28,
					"maxed_lines": 6, "upgrade_levels": 45, "legendary_count": 4, "pokedex_count": 210,
					"coop_clears": 3, "coop_battles_won": 22, "achievements_count": 14,
					"last_active_unix": now_u
				},
				{
					"trainer_alias": "OldVeteran", "avatar": "leaf", "is_self": false,
					"frontier_score": 1800, "master_episodes": 2, "hard_wins": 5, "no_item_wins": 1,
					"pvp_wins": 4, "pvp_total": 10, "pvp_win_rate_x10": 400, "tournaments_won": 0,
					"battles_won": 40, "battles_total": 60, "win_rate_x10": 667,
					"stadium_wins": 2, "championships_won": 1, "episodes_cleared": 15,
					"maxed_lines": 2, "upgrade_levels": 18, "legendary_count": 2, "pokedex_count": 120,
					"coop_clears": 1, "coop_battles_won": 6, "achievements_count": 8,
					"last_active_unix": now_u - (60 * 24 * 3600)
				}
			])
			if lb8_ui.CATEGORIES.size() != 8:
				_fail("SCENES", "Expected 8 Leaderboard categories, got %d" % lb8_ui.CATEGORIES.size())
			for cat in lb8_ui.CATEGORIES:
				lb8_ui._active_cat = str(cat["id"])
				lb8_ui._active_30d_only = false
				lb8_ui._render_entries()
				await process_frame
				if lb8_ui._list_box.get_child_count() != 2:
					_fail("SCENES", "Leaderboard cat '%s' All-Time expected 2 rows, got %d" % [cat["id"], lb8_ui._list_box.get_child_count()])
				lb8_ui._active_30d_only = true
				lb8_ui._render_entries()
				await process_frame
				if lb8_ui._list_box.get_child_count() != 1:
					_fail("SCENES", "Leaderboard cat '%s' Active 30d expected 1 row, got %d" % [cat["id"], lb8_ui._list_box.get_child_count()])
			lb8_ui.queue_free()
			await process_frame

		var sample_save = gd.get_save_dict()
		sample_save["stats"]["hard_wins"] = 7
		sample_save["stats"]["pvp_wins"] = 5
		sample_save["stats"]["pvp_total"] = 8
		sample_save["adventure"]["episode_best_difficulty"] = {"1": "HARD", "2": "NORMAL", "3": "HARD"}
		var lb_ex = gd.extract_leaderboard_entry_from_save_dict(sample_save, "qa_doc")
		if int(lb_ex.get("master_episodes", -1)) != 2 or int(lb_ex.get("pvp_wins", -1)) != 5 or int(lb_ex.get("hard_wins", -1)) != 7:
			_fail("SCENES", "extract_leaderboard_entry_from_save_dict() unexpected Mastery/PvP values: %s" % str(lb_ex))

		# Verify Highest-Form Selection -> Spawns Basic Locked to Evolution Path (including multi-branch Eevee & Wurmple)
		var snap_unl_ep = gd.player_unlocked_ids.duplicate()
		var snap_camp_team = gd.campaign_player_team_state.duplicate(true)
		var snap_coop_team = gd.coop_my_team_state.duplicate(true)
		var eevee_id = gd.get_pokemon_id_by_name("Eevee")
		var vap_id = gd.get_pokemon_id_by_name("Vaporeon")
		var jolt_id = gd.get_pokemon_id_by_name("Jolteon")
		var charm_id = gd.get_pokemon_id_by_name("Charmander")
		var charmeleon_id = gd.get_pokemon_id_by_name("Charmeleon")
		var charizard_id = gd.get_pokemon_id_by_name("Charizard")
		for uid_t in [eevee_id, vap_id, jolt_id, charm_id, charmeleon_id, charizard_id]:
			if uid_t != -1 and not (uid_t in gd.player_unlocked_ids):
				gd.player_unlocked_ids.append(uid_t)
		var sel_ids = gd.get_evolution_mode_selectable_ids(true, false)
		if not (vap_id in sel_ids) or not (jolt_id in sel_ids) or (eevee_id in sel_ids):
			_fail("SCENES", "Expected Vaporeon & Jolteon (not Eevee) in selectable evolution targets")
		if not (charizard_id in sel_ids) or (charm_id in sel_ids) or (charmeleon_id in sel_ids):
			_fail("SCENES", "Expected only highest unlocked form Charizard (not Charmander/Charmeleon) in selectable targets")
		# Selecting [Vaporeon, Jolteon, Charizard] spawns [Eevee->Vaporeon, Eevee->Jolteon, Charmander->Charizard]
		gd.campaign_submode = "TOURNAMENT"
		gd.init_campaign_team([vap_id, jolt_id, charizard_id])
		if gd.campaign_player_team_state.size() != 3:
			_fail("SCENES", "Expected 3 spawned team members for [Vaporeon, Jolteon, Charizard], got %d" % gd.campaign_player_team_state.size())
		else:
			var slot0 = gd.campaign_player_team_state[0]
			var slot1 = gd.campaign_player_team_state[1]
			var slot2 = gd.campaign_player_team_state[2]
			if int(slot0["id"]) != eevee_id or int(slot1["id"]) != eevee_id or int(slot2["id"]) != charm_id:
				_fail("SCENES", "Expected spawned Basics [Eevee, Eevee, Charmander], got [%s, %s, %s]" % [slot0["name"], slot1["name"], slot2["name"]])
			var opts0 = gd.get_evolution_options_for_team_member(slot0)
			var opts1 = gd.get_evolution_options_for_team_member(slot1)
			var opts2 = gd.get_evolution_options_for_team_member(slot2)
			if opts0.size() != 1 or int(opts0[0]["to_id"]) != vap_id:
				_fail("SCENES", "Slot 0 Eevee must ONLY evolve to Vaporeon, got: %s" % str(opts0))
			if opts1.size() != 1 or int(opts1[0]["to_id"]) != jolt_id:
				_fail("SCENES", "Slot 1 Eevee must ONLY evolve to Jolteon, got: %s" % str(opts1))
			if opts2.size() != 1 or int(opts2[0]["to_id"]) != charmeleon_id:
				_fail("SCENES", "Slot 2 Charmander must evolve to Charmeleon first, got: %s" % str(opts2))
			# Evolve Slot 0 into Vaporeon -> must now have 0 options and 0 required EXP
			gd.apply_single_campaign_evolution({"index": 0, "to_id": vap_id})
			if int(gd.campaign_player_team_state[0]["id"]) != vap_id or gd.get_required_exp_for_team_member(gd.campaign_player_team_state[0]) != 0 or not gd.get_evolution_options_for_team_member(gd.campaign_player_team_state[0]).is_empty():
				_fail("SCENES", "Evolved Vaporeon should be locked at MAX with 0 further evolution options")
		# Verify Co-op 2v2 accepts [Vaporeon, Jolteon, Charizard] and spawns Basics with locked targets
		var v_coop_br = gd.validate_coop_team([vap_id, jolt_id, charizard_id])
		if not bool(v_coop_br.get("ok", false)):
			_fail("SCENES", "validate_coop_team rejected [Vaporeon, Jolteon, Charizard]: %s" % str(v_coop_br))
		gd.init_coop_my_team([vap_id, jolt_id, charizard_id])
		if gd.coop_my_team_state.size() != 3 or int(gd.coop_my_team_state[0]["id"]) != eevee_id or int(gd.coop_my_team_state[0]["target_evo_id"]) != vap_id:
			_fail("SCENES", "init_coop_my_team did not spawn Basic Eevee locked to Vaporeon")
		gd.player_unlocked_ids = snap_unl_ep
		gd.campaign_player_team_state = snap_camp_team
		gd.coop_my_team_state = snap_coop_team

		# Verify Legendary Pity (pack #36), Dupe Protection & Late-Game Rare Candy Exchanges
		var snap_pity = gd.packs_since_last_legendary
		var snap_candies_ex = gd.player_rare_candies
		var snap_mints_ex = gd.player_mints
		var snap_unl_pity = gd.player_unlocked_ids.duplicate()
		var snap_stocks_pity = gd.player_card_stocks.duplicate(true)
		var snap_packs_cnt = gd.stats_packs_opened
		gd.packs_since_last_legendary = gd.LEGENDARY_PITY_THRESHOLD
		var pity_cards = gd.open_booster_pack("kanto", 0)
		var has_pity_leg := false
		for pc in pity_cards:
			if gd._is_id_legendary_tier(int(pc.get("id", -1))):
				has_pity_leg = true
				break
		if not has_pity_leg or gd.packs_since_last_legendary != 0:
			_fail("SCENES", "Legendary Pity at threshold %d failed (has_leg=%s, pity_after=%d)" % [gd.LEGENDARY_PITY_THRESHOLD, str(has_pity_leg), gd.packs_since_last_legendary])
		var pity_save = gd.get_save_dict()
		if not pity_save.get("stats", {}).has("packs_since_last_legendary"):
			_fail("SCENES", "packs_since_last_legendary missing from get_save_dict().stats")
		gd.player_rare_candies = 399
		if bool(gd.buy_mint_with_candies().get("success", true)):
			_fail("SCENES", "buy_mint_with_candies should reject with 399 candies")
		gd.player_rare_candies = 400
		var mint_buy = gd.buy_mint_with_candies()
		if not bool(mint_buy.get("success", false)) or gd.player_rare_candies != 0 or gd.player_mints != snap_mints_ex + 1:
			_fail("SCENES", "buy_mint_with_candies failed with 400 candies: %s" % str(mint_buy))
		gd.player_rare_candies = 499
		if bool(gd.buy_special_pack_with_candies().get("success", true)):
			_fail("SCENES", "buy_special_pack_with_candies should reject with 499 candies")
		gd.player_rare_candies = 500
		var sp_buy = gd.buy_special_pack_with_candies()
		var sp_cards: Array = sp_buy.get("cards", [])
		if not bool(sp_buy.get("success", false)) or gd.player_rare_candies != 0 or sp_cards.size() != gd.SPECIAL_BOOSTER_PACK_CARD_COUNT:
			_fail("SCENES", "buy_special_pack_with_candies failed with 500 candies: %s" % str(sp_buy))
		gd.packs_since_last_legendary = snap_pity
		gd.player_rare_candies = snap_candies_ex
		gd.player_mints = snap_mints_ex
		gd.player_unlocked_ids = snap_unl_pity
		gd.player_card_stocks = snap_stocks_pity
		gd.stats_packs_opened = snap_packs_cnt

		# Verify v1.0 Launch Reset, Pioneer (+250 Diamonds) & Start Adventure (+25 Diamonds + 20 Gold)
		if gd.is_v1_launch_active("v0.9.8") or not gd.is_v1_launch_active("v1.0.0"):
			_fail("SCENES", "is_v1_launch_active() version detection failed")
		var start_def = gd.get_achievement_def("start_adventure")
		var pio_def = gd.get_achievement_def("pioneer_v1")
		if start_def.is_empty() or pio_def.is_empty() or int(pio_def.get("reward_amount", 0)) != 250:
			_fail("SCENES", "start_adventure or pioneer_v1 achievement definition missing or invalid")
		var snap_full_save = gd.get_save_dict()
		var pre_v1_mock = snap_full_save.duplicate(true)
		pre_v1_mock["profile"]["name"] = "BetaHero"
		pre_v1_mock["profile"]["trainer_alias"] = "BetaHero"
		pre_v1_mock["profile"]["created_at"] = "2026-12-01T10:00:00"
		pre_v1_mock["profile"]["v1_launch_reset_done"] = false
		pre_v1_mock["profile"]["played_pre_v1"] = true
		pre_v1_mock["economy"]["diamonds"] = 999
		pre_v1_mock["economy"]["gold"] = 8888
		pre_v1_mock["stats"]["battles_won"] = 77
		pre_v1_mock["collection"]["unlocked_ids"] = [0, 1, 2, 165]
		gd.apply_save_dict(pre_v1_mock, true) # force_v1_check simulates launching v1.0.0 on a pre-1.0 profile
		if gd.profile_name != "BetaHero":
			_fail("SCENES", "v1.0 reset failed to preserve trainer identity")
		if not gd.profile_is_pioneer or not gd.profile_v1_launch_reset_done:
			_fail("SCENES", "v1.0 reset failed to set pioneer/reset flags")
		if gd.player_diamonds != 275 or gd.get_active_campaign_gold() != 20:
			_fail("SCENES", "v1.0 Pioneer reset expected 275 Diamonds (25+250) & 20 Gold, got %dD / %dG" % [gd.player_diamonds, gd.get_active_campaign_gold()])
		if gd.stats_battles_won != 0 or not gd.player_unlocked_ids.is_empty():
			_fail("SCENES", "v1.0 reset failed to clear stats/collection to 0")
		if not gd.is_achievement_unlocked("start_adventure") or not gd.is_achievement_unlocked("pioneer_v1"):
			_fail("SCENES", "v1.0 Pioneer reset failed to unlock start_adventure & pioneer_v1")
		if gd.pending_achievement_notifications.size() < 2 or gd.pending_achievement_notifications[0] != "start_adventure" or gd.pending_achievement_notifications[1] != "pioneer_v1":
			_fail("SCENES", "v1.0 Pioneer pending notifications order mismatch: %s" % str(gd.pending_achievement_notifications))
		# Second load with v1_launch_reset_done=true must NOT wipe again!
		var post_v1_mock = gd.get_save_dict()
		post_v1_mock["economy"]["diamonds"] = 400
		gd.apply_save_dict(post_v1_mock, true)
		if gd.player_diamonds != 400:
			_fail("SCENES", "v1.0 reset unexpectedly re-wiped an already migrated profile!")
		# Restore original profile snapshot cleanly (without triggering v1 reset)
		snap_full_save["profile"]["v1_launch_reset_done"] = false
		gd.apply_save_dict(snap_full_save, false)

		# Verify Open Rooms Browser, Room Privacy, Kick/Mute Moderation & In-Room Chat UI
		var om = root.get_node_or_null("OnlineManager")
		if om == null:
			_fail("SCENES", "OnlineManager autoload missing")
		else:
			var chk_pub = om.can_user_join_room(false, "host@x.com", "HostOne", [], [], "", "", [], "GuestA", "guesta@x.com")
			if not bool(chk_pub.get("allowed", false)):
				_fail("SCENES", "Public room should allow non-kicked guest")
			var chk_priv_deny = om.can_user_join_room(true, "host@x.com", "HostOne", ["other@x.com"], ["Other"], "", "", [], "GuestA", "guesta@x.com")
			if bool(chk_priv_deny.get("allowed", true)) or str(chk_priv_deny.get("reason_code", "")) != "PRIVATE":
				_fail("SCENES", "Private room should reject uninvited guest")
			var chk_priv_ok = om.can_user_join_room(true, "host@x.com", "HostOne", ["guesta@x.com"], [], "", "", [], "GuestA", "guesta@x.com")
			if not bool(chk_priv_ok.get("allowed", false)):
				_fail("SCENES", "Private room should accept invited guest by email")
			var chk_priv_alias = om.can_user_join_room(true, "host@x.com", "HostOne", [], ["GuestA"], "", "", [], "GuestA", "other@x.com")
			if not bool(chk_priv_alias.get("allowed", false)):
				_fail("SCENES", "Private room should accept invited guest by alias")
			var chk_kicked = om.can_user_join_room(false, "host@x.com", "HostOne", [], [], "", "", ["guesta@x.com"], "GuestA", "guesta@x.com")
			if bool(chk_kicked.get("allowed", true)) or str(chk_kicked.get("reason_code", "")) != "KICKED":
				_fail("SCENES", "Kicked user should be blocked from rejoining")

		var open_rooms_s = load("res://scripts/open_rooms_ui.gd")
		var room_chat_s = load("res://scripts/room_chat_ui.gd")
		if not open_rooms_s or not room_chat_s:
			_fail("SCENES", "Failed to load open_rooms_ui.gd or room_chat_ui.gd")
		else:
			var or_ui = open_rooms_s.new()
			root.add_child(or_ui)
			await process_frame
			or_ui.set_rooms_for_preview([
				{"code": "AB12", "room_type": "PVP", "mode_label_en": "⚔️ PvP 1v1 Duel", "mode_label_es": "⚔️ Duelo PvP 1v1", "host_name": "Red", "is_private": false, "is_mine": false, "is_invited_me": false, "is_kicked_me": false, "has_open_slot": true, "can_join": true, "players_count": 1, "max_players": 2},
				{"code": "CD34", "room_type": "COOP", "mode_label_en": "🤝 Co-op 2v2", "mode_label_es": "🤝 Co-op 2v2", "host_name": "Blue", "is_private": true, "is_mine": false, "is_invited_me": false, "is_kicked_me": false, "has_open_slot": true, "can_join": false, "players_count": 1, "max_players": 2},
				{"code": "EF56", "room_type": "TOURNEY", "mode_label_en": "🏆 Online Tourney", "mode_label_es": "🏆 Torneo Online", "host_name": "Cynthia", "is_private": true, "is_mine": false, "is_invited_me": true, "is_kicked_me": false, "has_open_slot": true, "can_join": true, "players_count": 3, "max_players": 8}
			])
			await process_frame
			var btn_pub_a: Button = or_ui.find_child("BtnAction_AB12", true, false)
			var btn_priv_l: Button = or_ui.find_child("BtnAction_CD34", true, false)
			var btn_priv_i: Button = or_ui.find_child("BtnAction_EF56", true, false)
			var slots_pvp: Label = or_ui.find_child("SlotsLbl_AB12", true, false)
			var slots_trn: Label = or_ui.find_child("SlotsLbl_EF56", true, false)
			if not slots_pvp or slots_pvp.text != "👥 1/2":
				_fail("SCENES", "OpenRoomsUI PvP capacity badge mismatch: %s" % (slots_pvp.text if slots_pvp else "null"))
			if not slots_trn or slots_trn.text != "👥 3/8":
				_fail("SCENES", "OpenRoomsUI Tourney capacity badge mismatch: %s" % (slots_trn.text if slots_trn else "null"))
			if not btn_pub_a or btn_pub_a.disabled:
				_fail("SCENES", "OpenRoomsUI public room action button should be enabled")
			if not btn_priv_l or not btn_priv_l.disabled:
				_fail("SCENES", "OpenRoomsUI uninvited private room button should be locked/disabled")
			if not btn_priv_i or btn_priv_i.disabled:
				_fail("SCENES", "OpenRoomsUI invited private room accept button should be enabled")
			or_ui.queue_free()
			await process_frame

			var priv_sel = room_chat_s.build_privacy_selector(false)
			var priv_root: Control = priv_sel.get("root", null)
			if not priv_root:
				_fail("SCENES", "RoomChatUI.build_privacy_selector failed")
			else:
				root.add_child(priv_root)
				await process_frame
				priv_sel["set_private"].call(true)
				if not bool(priv_sel["state"]["is_private"]):
					_fail("SCENES", "Privacy selector failed to toggle to private")
				priv_root.queue_free()
				await process_frame

			var chat_ui = room_chat_s.new()
			root.add_child(chat_ui)
			await process_frame
			chat_ui.apply_state(
				[{"sender": "HostRed", "role": "HOST", "text": "Ready?", "ts": 100}],
				{"room_kind": "PVP", "room_code": "AB12", "is_host": true, "is_private": false, "muted_users": [], "kicked_users": [], "invited_emails": [], "invited_aliases": [], "participants": [{"alias": "GuestGary", "email": "gary@x.com", "uid": ""}]}
			)
			await process_frame
			var b_mute: Button = chat_ui.find_child("BtnMute_GuestGary", true, false)
			var b_kick: Button = chat_ui.find_child("BtnKick_GuestGary", true, false)
			if not b_mute or not b_kick:
				_fail("SCENES", "RoomChatUI host moderation buttons (Mute/Kick) missing for connected guest")
			# Test muted guest disables chat input
			var snap_p_name = gd.profile_name
			gd.profile_name = "GuestGary"
			chat_ui.apply_state(
				[],
				{"room_kind": "PVP", "room_code": "AB12", "is_host": false, "is_private": false, "muted_users": ["guestgary"], "kicked_users": [], "invited_emails": [], "invited_aliases": [], "participants": []}
			)
			await process_frame
			var c_inp: LineEdit = chat_ui.find_child("RoomChatInput", true, false)
			if not c_inp or c_inp.editable:
				_fail("SCENES", "RoomChatUI should disable chat input when local guest is muted")
			gd.profile_name = snap_p_name
			chat_ui.queue_free()
			await process_frame

		# Verify 2-Category Random BGM Pools (MENU & BATTLE) and no-immediate-repeat logic
		var menu_pool: Array[String] = gd.get_bgm_pool("MENU")
		var battle_pool: Array[String] = gd.get_bgm_pool("BATTLE")
		if menu_pool.size() < 8:
			_fail("SCENES", "Expected >= 8 MENU BGM tracks, found %d" % menu_pool.size())
		if battle_pool.size() < 7:
			_fail("SCENES", "Expected >= 7 BATTLE BGM tracks, found %d" % battle_pool.size())
		var m_pick1: String = gd.pick_random_bgm_path("MENU")
		var m_pick2: String = gd.pick_random_bgm_path("MENU")
		var b_pick1: String = gd.pick_random_bgm_path("BATTLE")
		var b_pick2: String = gd.pick_random_bgm_path("BATTLE")
		if m_pick1.is_empty() or m_pick2.is_empty() or m_pick1 == m_pick2:
			_fail("SCENES", "MENU random BGM repeated consecutively or returned empty (%s vs %s)" % [m_pick1, m_pick2])
		if b_pick1.is_empty() or b_pick2.is_empty() or b_pick1 == b_pick2:
			_fail("SCENES", "BATTLE random BGM repeated consecutively or returned empty (%s vs %s)" % [b_pick1, b_pick2])

		# Verify UIStyle.enforce_modal_readability enforces 13px body / 12px buttons across modals
		var rd_root := VBoxContainer.new()
		var rd_lbl := Label.new()
		rd_lbl.add_theme_font_size_override("font_size", 9)
		var rd_btn := Button.new()
		rd_btn.add_theme_font_size_override("font_size", 10)
		var rd_rtl := RichTextLabel.new()
		rd_rtl.add_theme_font_size_override("normal_font_size", 10)
		rd_root.add_child(rd_lbl)
		rd_root.add_child(rd_btn)
		rd_root.add_child(rd_rtl)
		root.add_child(rd_root)
		uistyle_s.enforce_modal_readability(rd_root, 13, 12)
		if rd_lbl.get_theme_font_size("font_size") < 13 or rd_btn.get_theme_font_size("font_size") < 12 or rd_rtl.get_theme_font_size("normal_font_size") < 13:
			_fail("SCENES", "UIStyle.enforce_modal_readability failed to bump tiny modal fonts")
		rd_root.queue_free()
		await process_frame

		# Verify cross-device Cloud Sync achievement merge: no duplicate popups, no double rewards, exp_share restored
		var snap_sync_test = gd.get_save_dict()
		var local_pc_mock = snap_sync_test.duplicate(true)
		local_pc_mock["profile"]["email"] = "sync_qa@test.com"
		local_pc_mock["profile"]["id"] = "PKMN-SYNC01"
		local_pc_mock["economy"]["diamonds"] = 100
		local_pc_mock["stats"]["battles_won"] = 2
		local_pc_mock["achievements"] = {
			"unlocked": ["start_adventure"],
			"pending_notifications": [],
			"has_exp_share": false
		}
		gd.apply_save_dict(local_pc_mock, false, false)

		var cloud_android_mock = snap_sync_test.duplicate(true)
		cloud_android_mock["profile"]["email"] = "sync_qa@test.com"
		cloud_android_mock["profile"]["id"] = "PKMN-SYNC01"
		cloud_android_mock["economy"]["diamonds"] = 150
		cloud_android_mock["stats"]["battles_won"] = 30
		cloud_android_mock["adventure"]["has_twisted_spoon"] = false
		cloud_android_mock["achievements"] = {
			"unlocked": ["win_10_battles"],
			"pending_notifications": ["win_10_battles", "start_adventure"],
			"has_exp_share": true
		}
		gd.apply_save_dict(cloud_android_mock, false, true)
		if not gd.is_achievement_unlocked("start_adventure") or not gd.is_achievement_unlocked("win_10_battles"):
			_fail("SCENES", "Cloud sync failed to union local + cloud unlocked_achievements")
		if not gd.pending_achievement_notifications.is_empty():
			_fail("SCENES", "Cloud sync replayed pending achievement notifications: %s" % str(gd.pending_achievement_notifications))
		if gd.player_diamonds != 150:
			_fail("SCENES", "Cloud sync double-granted achievement diamond rewards: expected 150, got %d" % gd.player_diamonds)
		if int(gd.adventure_inventory.get("exp_share", 0)) != 1 or int(gd.chaos_inventory.get("exp_share", 0)) != 1:
			_fail("SCENES", "has_unlocked_exp_share did not populate adventure/chaos inventories independently of twisted_spoon")

		var cs_node = root.get_node_or_null("CloudSync")
		if cs_node:
			var parsed_doc = cs_node.parse_trainer_doc_to_save_data({
				"email": {"stringValue": "sync_qa@test.com"},
				"trainer_alias": {"stringValue": "SyncHero"},
				"last_active_unix": {"integerValue": 1800000123},
				"save_json": {"stringValue": "{\"profile\":{\"last_active_unix\":1700000000}}"}
			})
			if int(parsed_doc.get("profile", {}).get("last_active_unix", 0)) != 1800000123:
				_fail("SCENES", "CloudSync.parse_trainer_doc_to_save_data failed to prefer newer root last_active_unix")
		gd.apply_save_dict(snap_sync_test, false, true)

		# Verify PC Window Size Presets (strictly distinct, 9:16 locked, chrome-safe) & 3-tier Reversible Text Scale
		var sz_cmp = gd.compute_pc_window_size_for_mode("compact", Vector2i(1920, 1040))
		var sz_med = gd.compute_pc_window_size_for_mode("medium", Vector2i(1920, 1040))
		var sz_lrg = gd.compute_pc_window_size_for_mode("large", Vector2i(1920, 1040))
		var sz_clamp = gd.compute_pc_window_size_for_mode("large", Vector2i(1366, 728))
		if not (sz_cmp.y < sz_med.y and sz_med.y < sz_lrg.y):
			_fail("SCENES", "PC window presets on 1080p must be strictly distinct (compact < medium < large): %s / %s / %s" % [str(sz_cmp), str(sz_med), str(sz_lrg)])
		for sz_chk in [sz_cmp, sz_med, sz_lrg, sz_clamp]:
			if absf((float(sz_chk.x) / float(sz_chk.y)) - (9.0 / 16.0)) > 0.02:
				_fail("SCENES", "PC window size lost 9:16 aspect ratio: %s" % str(sz_chk))
		if sz_clamp.y > 728 - 54:
			_fail("SCENES", "PC large window on 768p laptop left insufficient titlebar clearance: %s" % str(sz_clamp))

		var ts_root := VBoxContainer.new()
		var ts_lbl := Label.new()
		ts_lbl.add_theme_font_size_override("font_size", 12)
		var ts_btn := Button.new()
		ts_btn.add_theme_font_size_override("font_size", 12)
		var ts_skip := Label.new()
		ts_skip.set_meta("skip_readability_scale", true)
		ts_skip.add_theme_font_size_override("font_size", 10)
		ts_root.add_child(ts_lbl)
		ts_root.add_child(ts_btn)
		ts_root.add_child(ts_skip)
		root.add_child(ts_root)
		uistyle_s.apply_global_text_scale(ts_root, 2)
		if ts_lbl.get_theme_font_size("font_size") != 14 or ts_btn.get_theme_font_size("font_size") != 13 or ts_skip.get_theme_font_size("font_size") != 10:
			_fail("SCENES", "apply_global_text_scale(+2) unexpected sizes: lbl=%d btn=%d skip=%d" % [ts_lbl.get_theme_font_size("font_size"), ts_btn.get_theme_font_size("font_size"), ts_skip.get_theme_font_size("font_size")])
		uistyle_s.apply_global_text_scale(ts_root, 4)
		if ts_lbl.get_theme_font_size("font_size") != 16 or ts_btn.get_theme_font_size("font_size") != 14 or ts_skip.get_theme_font_size("font_size") != 10:
			_fail("SCENES", "apply_global_text_scale(+4) unexpected sizes: lbl=%d btn=%d skip=%d" % [ts_lbl.get_theme_font_size("font_size"), ts_btn.get_theme_font_size("font_size"), ts_skip.get_theme_font_size("font_size")])
		uistyle_s.apply_global_text_scale(ts_root, 0)
		if ts_lbl.get_theme_font_size("font_size") != 12 or ts_btn.get_theme_font_size("font_size") != 12:
			_fail("SCENES", "apply_global_text_scale(0) failed to revert cleanly: lbl=%d btn=%d" % [ts_lbl.get_theme_font_size("font_size"), ts_btn.get_theme_font_size("font_size")])
		ts_root.queue_free()

		var disp_panel_res: Dictionary = uistyle_s.build_display_settings_panel(false, Callable(), true)
		var disp_node: PanelContainer = disp_panel_res.get("root", null)
		if disp_node == null:
			_fail("SCENES", "UIStyle.build_display_settings_panel returned null")
		else:
			root.add_child(disp_node)
			await process_frame
			for req_btn in ["BtnTextScale_normal", "BtnTextScale_large", "BtnTextScale_xlarge", "BtnPcWindow_compact", "BtnPcWindow_medium", "BtnPcWindow_large", "BtnPcWindow_maximized", "BtnPcWindow_fullscreen"]:
				if disp_node.find_child(req_btn, true, false) == null:
					_fail("SCENES", "DisplaySettingsPanel missing expected button: %s" % req_btn)
			disp_node.queue_free()
			await process_frame

		# Verify NO modal overflows 540px horizontally when default text_scale = "xlarge" (+4px)
		if gd.normalize_text_scale("") != "xlarge":
			_fail("SCENES", "Default text scale should be xlarge (+4)")
		var snap_ts_mode: String = gd.settings_text_scale
		var snap_unl_audit: Array = gd.player_unlocked_ids.duplicate()
		gd.settings_text_scale = "xlarge"
		for k_id in [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]:
			if gd.pokemon_catalog.has(k_id) and not (k_id in gd.player_unlocked_ids):
				gd.player_unlocked_ids.append(k_id)
		var mm_res = load("res://scenes/main_menu.tscn")
		if mm_res:
			var mm_inst: Control = mm_res.instantiate()
			root.add_child(mm_inst)
			await process_frame
			await process_frame
			uistyle_s.apply_global_text_scale(mm_inst, 4)
			mm_inst._on_quick_battle_pressed()
			await process_frame
			await process_frame
			var modal_boxes: Array = [
				["TeamSelectModal", "TeamSelectModal/Box"],
				["SettingsModal", "SettingsModal/SettingsBox"],
				["CollectionModal", "CollectionModal/GridView"],
				["ShopModal", "ShopModal/Box"],
				["CampaignHubModal", "CampaignHubModal/Box"],
				["DailyModal", "DailyModal/DailyBox"],
				["FriendsModal", "FriendsModal/FriendsBox"],
				["ProfileModal", "ProfileModal/ProfileBox"],
				["AchievementsModal", "AchievementsModal/Box"]
			]
			for mb in modal_boxes:
				var m_root = mm_inst.get_node_or_null(str(mb[0]))
				var m_box = mm_inst.get_node_or_null(str(mb[1]))
				if m_root and m_box and m_box is Control:
					m_root.visible = true
					await process_frame
					var box_ctrl := m_box as Control
					var min_w: float = box_ctrl.get_combined_minimum_size().x
					if box_ctrl.size.x > 544.0 or min_w > 544.0:
						_fail("SCENES", "Modal horizontal overflow at xlarge (+4) text: %s width=%.1f min_w=%.1f (>540)" % [str(mb[1]), box_ctrl.size.x, min_w])
					m_root.visible = false

			# Verify NO notifications appear while tutorial_completed == false,
			# multi-page tutorial modals split cleanly, and final step opens Trainer's Guide
			var snap_tut_done: bool = gd.tutorial_completed
			var snap_tut_step: int = gd.tutorial_step
			gd.tutorial_completed = false
			gd.tutorial_step = 2
			mm_inst._refresh_notifications_from_local_state(true)
			mm_inst._check_pending_achievement_notifications()
			if mm_inst._can_show_notif_toast_now() or not mm_inst._notif_items.is_empty():
				_fail("SCENES", "Notifications leaked before tutorial completion!")
			if mm_inst.achievement_notif_modal != null and mm_inst.achievement_notif_modal.visible:
				_fail("SCENES", "Achievement notification modal appeared before tutorial completion!")
			mm_inst._show_tutorial_step1_intro_guidance()
			await process_frame
			if not mm_inst.tutorial_confirm_modal or not mm_inst.tutorial_confirm_modal.visible or not mm_inst.tutorial_confirm_title_lbl.text.contains("(1/2)"):
				_fail("SCENES", "Step 1 tutorial did not open as multi-page card (1/2): %s" % (mm_inst.tutorial_confirm_title_lbl.text if mm_inst.tutorial_confirm_title_lbl else "null"))
			mm_inst._on_confirm_start_tutorial_pressed()
			await process_frame
			if not mm_inst.tutorial_confirm_modal.visible or not mm_inst.tutorial_confirm_title_lbl.text.contains("(2/2)"):
				_fail("SCENES", "Step 1 tutorial failed to advance to card (2/2): %s" % (mm_inst.tutorial_confirm_title_lbl.text if mm_inst.tutorial_confirm_title_lbl else "null"))
			mm_inst.tutorial_confirm_modal.visible = false
			gd.tutorial_completed = true
			mm_inst._show_tutorial_completed_lobby_map()
			await process_frame
			if mm_inst._trainer_guide_modal == null or not mm_inst._trainer_guide_modal.visible:
				_fail("SCENES", "Final tutorial step did not open Trainer's Guide modal!")
			if mm_inst.tutorial_confirm_modal.visible:
				_fail("SCENES", "Old final tutorial prompt modal should not appear when redirecting to Trainer's Guide!")
			var g_banner = mm_inst._trainer_guide_modal.find_child("TutorialDoneGuideBanner", true, false)
			if g_banner == null or not g_banner.visible:
				_fail("SCENES", "Trainer's Guide did not show TutorialDoneGuideBanner after tutorial completion")

			# Verify Skip Tutorial button & rewards (30 Diamonds, 20 Gold, Starter + Stage 1 unlocked)
			var snap_skip_save = gd.get_save_dict()
			gd.tutorial_completed = false
			gd.tutorial_reward_claimed = false
			gd.tutorial_step = 1
			gd.tutorial_starter_id = -1
			gd.player_diamonds = 0
			gd.set_active_campaign_gold(0)
			gd.player_unlocked_ids.clear()
			mm_inst._show_tutorial_step1_intro_guidance()
			await process_frame
			if not mm_inst.btn_skip_tutorial or not mm_inst.btn_skip_tutorial.visible:
				_fail("SCENES", "Skip Tutorial button missing or hidden during Step 1 tutorial")
			var skip_res: Dictionary = gd.complete_tutorial_via_skip(1) # Charmander -> Charmeleon (id 6)
			if not gd.tutorial_completed or gd.tutorial_step != 6:
				_fail("SCENES", "complete_tutorial_via_skip did not mark tutorial completed")
			if gd.player_diamonds < 30 or gd.get_active_campaign_gold() < 20:
				_fail("SCENES", "complete_tutorial_via_skip expected >=30 Diamonds & >=20 Gold, got %dD / %dG" % [gd.player_diamonds, gd.get_active_campaign_gold()])
			if not gd.is_pokemon_unlocked(1) or not gd.is_pokemon_unlocked(6):
				_fail("SCENES", "complete_tutorial_via_skip failed to unlock both Starter (1) and Stage 1 (6): %s" % str(skip_res))
			gd.apply_save_dict(snap_skip_save, false, true)
			gd.tutorial_completed = snap_tut_done
			gd.tutorial_step = snap_tut_step

			mm_inst.queue_free()
			await process_frame
		gd.player_unlocked_ids.clear()
		for uid in snap_unl_audit:
			gd.player_unlocked_ids.append(int(uid))
		gd.settings_text_scale = snap_ts_mode

	if errors.size() == before:
		passed_suites += 1
	print("[6/6] Scenes, Co-op 2v2 Doubles Arena & 18-Type Card Rendering: OK")
