class_name CoopCampaignData
extends RefCounted

## Static definitions & deterministic match generators for Online Co-op 2v2 Doubles Campaigns:
##   - 2 Human Players (3 Pokémon each = 6 allied Pokémon; 1 active per player -> 2 active allies on field!)
##   - vs 2 AI Trainers (2–3 Pokémon each; 1 active per AI -> 2 active rivals on field, 4 active Pokémon total!)
##   1) "team_rocket" — Team Rocket Raid (6 battles: 4 Rocket duos + Miniboss Giovanni Duo + Random Lv.10 Legendary Raid Boss)
##   2) "duo_league"  — Duo League (9 Stadium-style 2v2 battles with escalating random teams & Gym Leader Foil Aces)

const COOP_MAX_BAG_ITEMS: int = 3
const COOP_TEAM_SIZE_PER_PLAYER: int = 3 # 3 per player -> 2 teams of 3!

const ADVENTURES: Dictionary = {
	"team_rocket": {
		"id": "team_rocket",
		"total_matches": 6,
		"title_en": "Team Rocket Raid (2v2)",
		"title_es": "Invasión Team Rocket (2v2)",
		"subtitle_en": "6 Doubles Battles (3+3 vs AI Duo) • Miniboss Giovanni • Lv.10 Legendary Boss!",
		"subtitle_es": "6 Combates Dobles (3+3 vs Dúo IA) • Minijefe Giovanni • ¡Jefe Legendario Nv.10!",
		"accent": Color("#EF4444"),
		"preview_img": "res://assets/ui/campaign/preview_adventure.jpg"
	},
	"duo_league": {
		"id": "duo_league",
		"total_matches": 9,
		"title_en": "Duo League Stadium (2v2)",
		"title_es": "Liga de Dúos (2v2)",
		"subtitle_en": "9 Doubles Stadium Battles • 2 Teams of 3 vs Escalating AI Duos & Gym Aces!",
		"subtitle_es": "9 Combates Dobles Stadium • 2 Equipos de 3 vs Dúos IA crecientes y Ases de Gym!",
		"accent": Color("#F59E0B"),
		"preview_img": "res://assets/ui/campaign/preview_stadium.jpg"
	}
}

const ROCKET_LEGENDARY_BOSS_POOL: Array[int] = [
	159, 160, 161, 165, # Articuno, Zapdos, Moltres, Mewtwo
	248, 249, 250, 254, 255, # Raikou, Entei, Suicune, Lugia, Ho-oh
	382, 383, 384, 385, 386, 387, 388, 389, 391, # Regis, Lati@s, Weather Trio, Deoxys
	482, 483, 484, 485, 486, 487, 490 # Dialga, Palkia, Heatran, Regigigas, Giratina, Cresselia, Darkrai
]

static func get_total_matches(adv_id: String) -> int:
	return int(ADVENTURES.get(adv_id, ADVENTURES["team_rocket"]).get("total_matches", 6))

static func pick_random_legendary_boss_id(rng_seed: int = 0) -> int:
	var rng := RandomNumberGenerator.new()
	if rng_seed != 0:
		rng.seed = rng_seed
	else:
		rng.randomize()
	return ROCKET_LEGENDARY_BOSS_POOL[rng.randi() % ROCKET_LEGENDARY_BOSS_POOL.size()]

static func pick_random_duo_champion_key(_rng_seed: int = 0) -> String:
	return "random_duo"

static func get_match_info(adv_id: String, match_num: int, is_es: bool, boss_leg_id: int = 165, _duo_champ_key: String = "", gd = null) -> Dictionary:
	if adv_id == "team_rocket":
		match match_num:
			1:
				return {
					"title": "Reclutas Jessie y James" if is_es else "Rocket Duo Jessie & James",
					"phase": "Infiltración (2v2)" if is_es else "Infiltration (2v2)",
					"reward_gold": 15, "reward_diamonds": 2,
					"enemy_a_name": "Jessie", "enemy_a_ids": [23, 43], # Ekans, Zubat
					"enemy_b_name": "James", "enemy_b_ids": [114, 55], # Koffing, Meowth
					"ace_a": false, "ace_b": false, "ace_level": 1, "ace_foil": "", "boss_hp_mult": 1.0
				}
			2:
				return {
					"title": "Patrulla Rocket Doble" if is_es else "Rocket Patrol Duo",
					"phase": "Infiltración (2v2)" if is_es else "Infiltration (2v2)",
					"reward_gold": 22, "reward_diamonds": 3,
					"enemy_a_name": "Recluta Alfa" if is_es else "Grunt Alpha", "enemy_a_ids": [20, 44], # Raticate, Golbat
					"enemy_b_name": "Recluta Beta" if is_es else "Grunt Beta", "enemy_b_ids": [24, 92], # Arbok, Grimer
					"ace_a": false, "ace_b": false, "ace_level": 1, "ace_foil": "", "boss_hp_mult": 1.0
				}
			3:
				return {
					"title": "Laboratorio Rocket" if is_es else "Rocket Lab Duo",
					"phase": "Cuartel Rocket (2v2)" if is_es else "Rocket HQ (2v2)",
					"reward_gold": 30, "reward_diamonds": 4,
					"enemy_a_name": "Científico Mitch" if is_es else "Scientist Mitch", "enemy_a_ids": [115, 24], # Weezing, Arbok
					"enemy_b_name": "Científico Ross" if is_es else "Scientist Ross", "enemy_b_ids": [44, 93, 209], # Golbat, Muk, Murkrow
					"ace_a": false, "ace_b": false, "ace_level": 1, "ace_foil": "", "boss_hp_mult": 1.0
				}
			4:
				return {
					"title": "Ejecutivos Archer y Ariana" if is_es else "Executives Archer & Ariana",
					"phase": "Cuartel Rocket (2v2)" if is_es else "Rocket HQ (2v2)",
					"reward_gold": 40, "reward_diamonds": 6,
					"enemy_a_name": "Ejecutivo Archer" if is_es else "Executive Archer", "enemy_a_ids": [115, 93, 238], # Weezing, Muk, Houndoom
					"enemy_b_name": "Ejecutiva Ariana" if is_es else "Executive Ariana", "enemy_b_ids": [24, 209, 45], # Arbok, Murkrow, Crobat (Lv.5 Foil)
					"ace_a": false, "ace_b": true, "ace_level": 5, "ace_foil": "gym_leader_ace", "boss_hp_mult": 1.0
				}
			5:
				return {
					"title": "⚠️ Minijefe Giovanni y Guardia Élite" if is_es else "⚠️ Miniboss Giovanni & Elite Guard",
					"phase": "Despacho del Jefe (2v2)" if is_es else "Boss Office (2v2)",
					"reward_gold": 55, "reward_diamonds": 10,
					"enemy_a_name": "Jefe Giovanni" if is_es else "Boss Giovanni", "enemy_a_ids": [56, 34, 118], # Persian, Nidoking, Rhyperior (Lv.5 Foil)
					"enemy_b_name": "Guardia Élite" if is_es else "Elite Guard", "enemy_b_ids": [54, 238, 45], # Dugtrio, Houndoom, Crobat
					"ace_a": true, "ace_b": false, "ace_level": 5, "ace_foil": "gym_leader_ace", "boss_hp_mult": 1.0
				}
			6:
				var leg_id = boss_leg_id if boss_leg_id in ROCKET_LEGENDARY_BOSS_POOL else 165
				var leg_name = "Legendario"
				if gd and gd.pokemon_catalog.has(leg_id):
					leg_name = str(gd.pokemon_catalog[leg_id].get("name", "Legendary"))
				return {
					"title": ("👑 JEFE FINAL: %s (Lv.10)" % leg_name) if is_es else ("👑 FINAL BOSS: %s (Lv.10)" % leg_name),
					"phase": "Incursión Legendaria (2v1 Raid)" if is_es else "Legendary Raid (2v1)",
					"reward_gold": 100, "reward_diamonds": 30,
					"enemy_a_name": leg_name, "enemy_a_ids": [leg_id],
					"enemy_b_name": "", "enemy_b_ids": [],
					"ace_a": true, "ace_b": false, "ace_level": 10, "ace_foil": "boss", "boss_hp_mult": 2.8
				}
			_:
				return {
					"title": "Team Rocket", "phase": "Incursión",
					"reward_gold": 15, "reward_diamonds": 2,
					"enemy_a_name": "Jessie", "enemy_a_ids": [23, 43],
					"enemy_b_name": "James", "enemy_b_ids": [114, 55],
					"ace_a": false, "ace_b": false, "ace_level": 1, "ace_foil": "", "boss_hp_mult": 1.0
				}
	else:
		# duo_league: 9 Doubles Stadium battles (2 AI trainers with 2-3 Pokémon each, escalating random teams, NO League Champions!)
		match match_num:
			1:
				return {"title": "Dúo Novato" if is_es else "Rookie Duo", "phase": "Clasificación (2v2)" if is_es else "Classification (2v2)", "reward_gold": 14, "reward_diamonds": 2, "size_a": 2, "size_b": 2, "tiers": ["D", "C"], "stage": "basic", "allow_s": false, "ace_a": false, "ace_b": false, "ace_level": 1, "ace_foil": "", "boss_hp_mult": 1.0, "enemy_a_name": "Entrenador Kai" if is_es else "Trainer Kai", "enemy_b_name": "Entrenadora Mia" if is_es else "Trainer Mia"}
			2:
				return {"title": "Dúo Explorador" if is_es else "Scout Duo", "phase": "Clasificación (2v2)" if is_es else "Classification (2v2)", "reward_gold": 18, "reward_diamonds": 2, "size_a": 2, "size_b": 2, "tiers": ["D", "C"], "stage": "basic", "allow_s": false, "ace_a": false, "ace_b": false, "ace_level": 1, "ace_foil": "", "boss_hp_mult": 1.0, "enemy_a_name": "Explorador Leo" if is_es else "Scout Leo", "enemy_b_name": "Exploradora Zoe" if is_es else "Scout Zoe"}
			3:
				return {"title": "Finalistas de Clasificación" if is_es else "Classification Finalists", "phase": "Clasificación (2v2)" if is_es else "Classification (2v2)", "reward_gold": 25, "reward_diamonds": 5, "size_a": 3, "size_b": 2, "tiers": ["C", "B"], "stage": "any", "allow_s": false, "ace_a": false, "ace_b": false, "ace_level": 1, "ace_foil": "", "boss_hp_mult": 1.0, "enemy_a_name": "Táctico Ian" if is_es else "Tactician Ian", "enemy_b_name": "Táctica Eva" if is_es else "Tactician Eva"}
			4:
				return {"title": "Dúo Táctico" if is_es else "Tactical Duo", "phase": "Eliminatoria (2v2)" if is_es else "Elimination (2v2)", "reward_gold": 28, "reward_diamonds": 3, "size_a": 3, "size_b": 2, "tiers": ["C", "B"], "stage": "stage 1", "allow_s": false, "ace_a": false, "ace_b": false, "ace_level": 1, "ace_foil": "", "boss_hp_mult": 1.0, "enemy_a_name": "Veterano Roy" if is_es else "Veteran Roy", "enemy_b_name": "Veterana Nao" if is_es else "Veteran Nao"}
			5:
				return {"title": "Dúo Veterano" if is_es else "Veteran Duo", "phase": "Eliminatoria (2v2)" if is_es else "Elimination (2v2)", "reward_gold": 35, "reward_diamonds": 4, "size_a": 3, "size_b": 3, "tiers": ["B", "A"], "stage": "stage 1", "allow_s": false, "ace_a": false, "ace_b": false, "ace_level": 1, "ace_foil": "", "boss_hp_mult": 1.0, "enemy_a_name": "Retador Axel" if is_es else "Challenger Axel", "enemy_b_name": "Retadora Lyra" if is_es else "Challenger Lyra"}
			6:
				return {"title": "Ases de Eliminatoria" if is_es else "Elimination Aces", "phase": "Eliminatoria (2v2)" if is_es else "Elimination (2v2)", "reward_gold": 45, "reward_diamonds": 8, "size_a": 3, "size_b": 3, "tiers": ["B", "A"], "stage": "any", "allow_s": false, "ace_a": false, "ace_b": false, "ace_level": 1, "ace_foil": "", "boss_hp_mult": 1.0, "enemy_a_name": "Entrenador Guay Ren" if is_es else "Ace Trainer Ren", "enemy_b_name": "Entrenadora Guay Vera" if is_es else "Ace Trainer Vera"}
			7:
				return {"title": "Cuartos de Dúos" if is_es else "Duo Quarterfinals", "phase": "Gran Final (2v2)" if is_es else "Grand Finale (2v2)", "reward_gold": 50, "reward_diamonds": 5, "size_a": 3, "size_b": 3, "tiers": ["B", "A", "S"], "stage": "any", "allow_s": true, "ace_a": true, "ace_b": false, "ace_level": 5, "ace_foil": "gym_leader_ace", "boss_hp_mult": 1.0, "enemy_a_name": "As de Estadio Drake" if is_es else "Stadium Ace Drake", "enemy_b_name": "As de Estadio Cora" if is_es else "Stadium Ace Cora"}
			8:
				return {"title": "Semifinal de Dúos" if is_es else "Duo Semifinals", "phase": "Gran Final (2v2)" if is_es else "Grand Finale (2v2)", "reward_gold": 60, "reward_diamonds": 7, "size_a": 3, "size_b": 3, "tiers": ["A", "S"], "stage": "any", "allow_s": true, "ace_a": true, "ace_b": true, "ace_level": 5, "ace_foil": "gym_leader_ace", "boss_hp_mult": 1.0, "enemy_a_name": "Finalista Dante" if is_es else "Finalist Dante", "enemy_b_name": "Finalista Selene" if is_es else "Finalist Selene"}
			9:
				return {
					"title": "👑 Gran Final de Dúos" if is_es else "👑 Duo Grand Final",
					"phase": "Gran Final (2v2)" if is_es else "Grand Finale (2v2)",
					"reward_gold": 100, "reward_diamonds": 30,
					"size_a": 3, "size_b": 3, "tiers": ["A", "S", "S+"], "stage": "stage 2", "allow_s": true,
					"ace_a": true, "ace_b": true, "ace_level": 5, "ace_foil": "gym_leader_ace", "boss_hp_mult": 1.0,
					"enemy_a_name": "Maestro Dúo Orion" if is_es else "Duo Master Orion",
					"enemy_b_name": "Maestra Dúo Nova" if is_es else "Duo Master Nova"
				}
			_:
				return {"title": "Liga de Dúos", "phase": "Liga", "reward_gold": 14, "reward_diamonds": 2, "size_a": 2, "size_b": 2, "tiers": ["D", "C"], "stage": "basic", "allow_s": false, "ace_a": false, "ace_b": false, "ace_level": 1, "ace_foil": "", "boss_hp_mult": 1.0, "enemy_a_name": "IA 1", "enemy_b_name": "IA 2"}

static func generate_enemy_duo_teams(gd, adv_id: String, match_num: int, room_seed: int, boss_leg_id: int, is_es: bool = false) -> Dictionary:
	var info = get_match_info(adv_id, match_num, is_es, boss_leg_id, "", gd)
	var ace_lvl = int(info.get("ace_level", 1))
	var ace_foil = str(info.get("ace_foil", ""))
	var boss_mult = float(info.get("boss_hp_mult", 1.0))

	if info.has("enemy_a_ids"):
		var a_ids: Array[int] = []
		for x in info["enemy_a_ids"]:
			a_ids.append(int(x))
		var b_ids: Array[int] = []
		for y in info.get("enemy_b_ids", []):
			b_ids.append(int(y))
		return {
			"enemy_a": {
				"name": str(info.get("enemy_a_name", "Rival A")),
				"ids": a_ids,
				"ace_idx": (a_ids.size() - 1) if (bool(info.get("ace_a", false)) and not a_ids.is_empty()) else -1,
				"ace_level": ace_lvl, "ace_foil": ace_foil, "boss_hp_mult": boss_mult
			},
			"enemy_b": {
				"name": str(info.get("enemy_b_name", "Rival B")),
				"ids": b_ids,
				"ace_idx": (b_ids.size() - 1) if (bool(info.get("ace_b", false)) and not b_ids.is_empty()) else -1,
				"ace_level": ace_lvl, "ace_foil": ace_foil, "boss_hp_mult": 1.0
			}
		}

	# Deterministic seeded generation for Duo League (matches 1-9) so Host & Guest get IDENTICAL 2 AI teams!
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("COOP2V2_%s_%d_%d" % [adv_id, room_seed, match_num])

	var size_a: int = int(info.get("size_a", 2))
	var size_b: int = int(info.get("size_b", 2))
	var tiers: Array = info.get("tiers", ["C", "B"])
	var stage_t: String = str(info.get("stage", "any"))
	var allow_s: bool = bool(info.get("allow_s", false))

	var pool: Array[int] = gd.get_tournament_candidates(stage_t, "any", tiers, allow_s)
	if pool.size() < (size_a + size_b):
		pool = gd.get_tournament_candidates("any", "any", tiers, allow_s)
	if pool.size() < (size_a + size_b):
		pool = gd.get_tournament_candidates("any", "any", ["D", "C", "B", "A"], false)

	var shuffled = pool.duplicate()
	for i in range(shuffled.size() - 1, 0, -1):
		var j = rng.randi() % (i + 1)
		var tmp = shuffled[i]
		shuffled[i] = shuffled[j]
		shuffled[j] = tmp

	var used: Dictionary = {}
	var ace_pool: Array[int] = []
	if bool(info.get("ace_a", false)) or bool(info.get("ace_b", false)):
		ace_pool = gd.get_tournament_candidates("stage 2", "any", ["S", "S+"] if match_num >= 8 else ["A", "S"], true)
		for i in range(ace_pool.size() - 1, 0, -1):
			var j = rng.randi() % (i + 1)
			var tmp = ace_pool[i]
			ace_pool[i] = ace_pool[j]
			ace_pool[j] = tmp

	var pick_ace := func() -> int:
		for cid in ace_pool:
			if not used.has(cid):
				used[cid] = true
				return cid
		return -1

	var ace_a_id = pick_ace.call() if bool(info.get("ace_a", false)) else -1
	var ace_b_id = pick_ace.call() if bool(info.get("ace_b", false)) else -1

	var build_team := func(target_sz: int, ace_id: int) -> Array[int]:
		var arr: Array[int] = []
		var non_ace = target_sz - (1 if ace_id >= 0 else 0)
		for cid in shuffled:
			if used.has(cid):
				continue
			used[cid] = true
			arr.append(cid)
			if arr.size() >= non_ace:
				break
		if ace_id >= 0:
			arr.append(ace_id)
		return arr

	var ids_a: Array[int] = build_team.call(size_a, ace_a_id)
	var ids_b: Array[int] = build_team.call(size_b, ace_b_id)

	return {
		"enemy_a": {
			"name": str(info.get("enemy_a_name", "Rival A")),
			"ids": ids_a,
			"ace_idx": (ids_a.size() - 1) if (ace_a_id >= 0 and not ids_a.is_empty()) else -1,
			"ace_level": ace_lvl, "ace_foil": ace_foil, "boss_hp_mult": 1.0
		},
		"enemy_b": {
			"name": str(info.get("enemy_b_name", "Rival B")),
			"ids": ids_b,
			"ace_idx": (ids_b.size() - 1) if (ace_b_id >= 0 and not ids_b.is_empty()) else -1,
			"ace_level": ace_lvl, "ace_foil": ace_foil, "boss_hp_mult": 1.0
		}
	}

static func generate_enemy_team_ids(gd, adv_id: String, match_num: int, room_seed: int, boss_leg_id: int, _duo_champ_key: String = "") -> Array[int]:
	var duo = generate_enemy_duo_teams(gd, adv_id, match_num, room_seed, boss_leg_id, false)
	var all_ids: Array[int] = []
	for x in duo["enemy_a"]["ids"]:
		all_ids.append(int(x))
	for y in duo["enemy_b"]["ids"]:
		all_ids.append(int(y))
	return all_ids
