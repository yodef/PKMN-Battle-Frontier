extends Node

# --- VERSION DEL JUEGO & ACTUALIZACIONES ---
const GAME_VERSION: String = "v0.9.81"
var update_direct_fallback_url: String = ""

# --- CLASES DE DATOS ---
class MoveData:
	var name: String
	var type: String
	var base_damage: int # Power
	var power: int:
		get: return base_damage
		set(v): base_damage = v
	var accuracy: int = 100
	var cost: int
	var min_energy_req: int
	var can_boost: bool
	var boost_cost: int
	var boost_damage: int
	var boost_applies_burn: bool
	var effect_type: String = "NONE"
	var is_squirtle_shell: bool = false
	var is_pichu_shock: bool = false
	var reduces_foe_speed: bool = false
	var causes_poison: bool = false
	var description: String
	var description_es: String = ""

	func _init(p_name: String, p_type: String, p_dmg: int, p_cost: int, p_min_req: int, p_can_boost: bool, p_boost_cost: int, p_boost_dmg: int, p_burn: bool, p_desc: String, p_acc: int = 100, p_desc_es: String = ""):
		name = p_name
		type = p_type
		base_damage = p_dmg
		cost = p_cost
		min_energy_req = p_min_req
		can_boost = p_can_boost
		boost_cost = p_boost_cost
		boost_damage = p_boost_dmg
		boost_applies_burn = p_burn
		description = p_desc
		accuracy = p_acc
		description_es = p_desc_es

	func get_description() -> String:
		if GameData.is_spanish():
			if description_es != "":
				return description_es
			return GameData.GameLocalizationScript.translate_en_to_es(description)
		return description

func format_move_boost_summary(b_cost: int, b_dmg: int, eff_type: String, desc: String) -> String:
	if b_cost <= 0:
		return ""
	var parts: Array[String] = []
	if b_dmg > 0:
		parts.append("+%d Extra DMG" % b_dmg)
	var d_low = desc.to_lower()
	if eff_type == "FLINCH":
		parts.append("Inflicts Flinch")
	elif eff_type == "BURN" and b_dmg == 0:
		if "3 dmg" in d_low:
			parts.append("Inflicts Burn (3 DMG x 2 rds)")
		elif "2 dmg" in d_low:
			parts.append("Inflicts Burn (2 DMG x 2 rds)")
		else:
			parts.append("Inflicts Burn (1 DMG x 2 rds)")
	elif eff_type == "CONFUSION" and b_dmg == 0:
		parts.append("Inflicts Confusion")
	elif eff_type == "FREEZE" and b_dmg == 0:
		parts.append("Inflicts Freeze")
	elif eff_type == "PARALYZE" and b_dmg == 0:
		parts.append("Inflicts Paralyze")
	elif eff_type == "RECOIL":
		parts.append("Avoids Recoil DMG")
	elif eff_type == "DOUBLE_DMG":
		parts.append("Deals X2 DMG")
	elif eff_type == "LIFE_DRAIN" and "100%" in d_low:
		parts.append("100% HP Drain")
	elif eff_type == "SLOW_FOE" and ("extra energy" in d_low and "reduce" in d_low):
		parts.append("-15% Foe Speed")
	if parts.is_empty():
		return "Boosted Effect"
	return " & ".join(parts)

class PokemonData:
	var id: int
	var pokedex_num: String
	var stage: String = "Basic"
	var name: String
	var max_hp: int
	var current_hp: int
	var attack: int = 10
	var defense: int = 10
	var temp_attack_mod: int = 0
	var temp_defense_mod: int = 0
	var temp_accuracy_mod: int = 0
	var temp_evasion_mod: int = 0
	var stat_mod_turns: int = 0
	var max_energy: int
	var current_energy: int
	var speed: int
	var temp_speed_mod: int = 0
	var speed_mod_expires_round: int = 0
	var recover_amount: int = 1
	var type: String
	var weakness: String
	var resistant: String
	var burn_turns: int = 0
	var burn_dmg: int = 1
	var immune_burn_rounds: int = 0
	var shield_breaker_bonus: int = 0
	var is_poisoned: bool = false
	var poison_turns: int = 0
	var toxic_envenomed: bool = false
	var toxic_counter: int = 0
	var immune_poison_rounds: int = 0
	var is_flinched: bool = false
	var was_flinched_last_round: bool = false
	var flinched_this_round: bool = false
	var took_damage_last_turn: bool = false
	var is_paralyzed: bool = false
	var paralyze_turns: int = 0
	var immune_paralyze_rounds: int = 0
	var is_asleep_turns: int = 0
	var immune_sleep_rounds: int = 0
	var is_frozen: bool = false
	var frozen_turns: int = 0
	var immune_freeze_rounds: int = 0
	var is_confused: bool = false
	var confused_turns: int = 0
	var immune_confusion_rounds: int = 0
	var is_seeded_turns: int = 0
	var is_constricted_dmg: int = 0
	var constricted_turns: int = 0
	var shield_reduction: int = 0
	var shield_turns: int = 0
	var wall_hp: int = 0
	var is_evasive: bool = false
	var evasive_reflects_dmg: int = 0
	var is_digging: bool = false
	var rest_next_turn: bool = false
	var charging_move: String = ""
	var last_move_used: String = ""
	var consecutive_move_count: int = 0
	var damage_buff: int = 0
	var damage_buff_turns: int = 0
	var foe_damage_debuff: int = 0
	var foe_damage_debuff_turns: int = 0
	var lock_foe_move: String = ""
	var lock_foe_move_turns: int = 0
	var amnesia_active: bool = false
	var payday_used: bool = false
	var ground_boost_turns: int = 0
	var celestial_enraged: bool = false
	var speed_boost_stacks: int = 0
	var flash_fire_boosted: bool = false
	var color_change_guard: bool = false
	var intimidate_pct_debuff: float = 0.0
	var texture_path: String
	var passive_name: String = ""
	var passive_desc: String = ""
	var has_passive: bool = false
	var rarity: String = "Common"
	var tier: String = "C"
	var region: String = "Kanto"
	var foil_type: String = ""
	var is_gym_leader_ace: bool = false
	var is_elite_four_ace: bool = false
	var evolves_from: String = ""
	var evolves_to: String = ""
	var required_stone: String = ""
	var required_exp: int = 0
	var current_exp: int = 0
	var max_exp: int = 10
	var held_item: String = ""
	var level: int = 1
	var nature: String = "neutral"
	var moves: Array = [] # Siempre 2 movimientos activos

	func get_required_exp() -> int:
		if evolves_to.strip_edges() == "":
			return 0
		if required_exp > 0:
			return required_exp
		var st = stage.strip_edges().to_lower()
		if st == "basic":
			return 50
		elif st == "stage 1":
			return 120
		return 0 # Stage 2 u otras fases no evolucionan más

	func can_evolve_exp() -> bool:
		var req = get_required_exp()
		return req > 0 and current_exp >= req

	func get_effective_speed() -> int:
		var spd = max(1, speed + temp_speed_mod)
		if is_paralyzed or paralyze_turns > 0:
			spd = max(1, int(round(spd * 0.5)))
		return spd

	func get_effective_attack() -> int:
		var atk = max(1, attack + temp_attack_mod)
		if burn_turns > 0 and not (has_passive and passive_name == "Guts"):
			atk = max(1, int(round(atk * 0.70)))
		return atk

	func get_effective_defense() -> int:
		return max(1, defense + temp_defense_mod)

	# 1 Major Status rule (Burn, Poison, Paralysis, Sleep, Freeze are mutually exclusive)
	func has_major_status() -> bool:
		return (burn_turns > 0 or is_poisoned or is_paralyzed or is_asleep_turns > 0 or is_frozen)

	func get_major_status_key() -> String:
		if burn_turns > 0: return "BURN"
		if is_poisoned: return "POISON"
		if is_paralyzed: return "PARALYZE"
		if is_asleep_turns > 0: return "SLEEP"
		if is_frozen: return "FREEZE"
		return ""

	# Classic elemental status immunities
	func is_type_immune_to_status(status_key: String) -> bool:
		var t_up = type.strip_edges().to_upper()
		match status_key.to_upper():
			"BURN":
				return t_up == "FIRE"
			"PARALYZE":
				return t_up == "ELECTRIC"
			"FREEZE":
				return t_up == "ICE"
			"POISON", "TOXIC":
				return t_up in ["POISON", "STEEL"]
			"SEEDED":
				return t_up == "GRASS"
		return false

	func clear_all_statuses() -> void:
		burn_turns = 0
		burn_dmg = 1
		is_poisoned = false
		poison_turns = 0
		toxic_envenomed = false
		toxic_counter = 0
		is_paralyzed = false
		paralyze_turns = 0
		is_asleep_turns = 0
		is_frozen = false
		frozen_turns = 0
		is_confused = false
		confused_turns = 0
		is_seeded_turns = 0
		is_constricted_dmg = 0
		constricted_turns = 0
		is_flinched = false
		lock_foe_move = ""
		lock_foe_move_turns = 0

	func reset_stat_modifiers() -> void:
		temp_attack_mod = 0
		temp_defense_mod = 0
		temp_speed_mod = 0
		temp_accuracy_mod = 0
		temp_evasion_mod = 0
		stat_mod_turns = 0

# Base de datos de movimientos cargada desde poke_moves.csv
var moves_catalog: Dictionary = {}

const PASSIVE_DESCS: Dictionary = {
	"Agility": {
		"en": "Permanently increases Speed by +20% SPD.",
		"es": "Aumenta permanentemente la Velocidad en +20% VEL."
	},
	"Air Lock": {
		"en": "Negates all weather & terrain effects; +15% DMG on all moves.",
		"es": "Anula el clima y terreno; +15% DMG en todos los ataques."
	},
	"Bad Dreams": {
		"en": "Sleeping foes lose 15% max HP at the end of each round.",
		"es": "Rivales dormidos pierden 15% de su HP máx. al final de cada ronda."
	},
	"Charm": {
		"en": "Takes 30% less DMG from Normal moves.",
		"es": "Recibe 30% menos DMG de ataques tipo Normal."
	},
	"Chlorophyll": {
		"en": "+25% SPD during Weather/Terrain; +15% DMG on Grass moves.",
		"es": "+25% VEL durante Clima/Terreno; +15% DMG en ataques Planta."
	},
	"Clear Body": {
		"en": "Immune to Attack, Speed, and Accuracy debuffs.",
		"es": "Inmune a reducciones de Ataque, Velocidad y Precisión."
	},
	"Color Change": {
		"en": "Changes type to match incoming hit and reduces next hit by 15%.",
		"es": "Cambia al tipo del ataque recibido y reduce el siguiente golpe 15%."
	},
	"Conversion": {
		"en": "Changes type to match any incoming attack.",
		"es": "Cambia su tipo al del ataque recibido."
	},
	"Diamond Hoard": {
		"en": "Invincible crystal titan. Deal damage to mine 20–50 Diamonds!",
		"es": "Titán de cristal invencible. ¡Inflige daño para minar 20–50 Diamantes!"
	},
	"Download": {
		"en": "+20% DMG when foe's HP is above 50%.",
		"es": "+20% DMG cuando el rival tiene más del 50% de HP."
	},
	"Drizzle": {
		"en": "+25% DMG on Water moves.",
		"es": "+25% DMG en ataques tipo Agua."
	},
	"Drought": {
		"en": "+25% DMG on Fire & Ground moves.",
		"es": "+25% DMG en ataques tipo Fuego y Tierra."
	},
	"Early Bird": {
		"en": "Wakes up from Sleep twice as fast (max 1 turn).",
		"es": "Despierta del Sueño el doble de rápido (máx. 1 turno)."
	},
	"Escalada Furiosa": {
		"en": "Gains +4 DMG for each elapsed round in battle.",
		"es": "Gana +4 DMG adicional por cada ronda transcurrida."
	},
	"Flame Body": {
		"en": "30% chance to Burn the attacker when hit.",
		"es": "30% de probabilidad de Quemar al atacante al recibir un golpe."
	},
	"Flash Fire": {
		"en": "Immune to Fire; being hit by Fire grants +30% Fire DMG.",
		"es": "Inmune a Fuego; recibir Fuego otorga +30% DMG en ataques Fuego."
	},
	"Focus Energy": {
		"en": "+25% DMG when faster than the opposing Pokémon.",
		"es": "+25% DMG cuando es más rápido que el rival."
	},
	"Forecast": {
		"en": "+25% DMG during Weather/Terrain (+10% DMG otherwise).",
		"es": "+25% DMG durante Clima/Terreno (+10% DMG normalmente)."
	},
	"Furia": {
		"en": "+25% DMG when at ≤50% HP or after taking damage.",
		"es": "+25% DMG con ≤50% HP o tras recibir daño."
	},
	"Furia Desatada": {
		"en": "+25% DMG on all attacks.",
		"es": "+25% DMG en todos los ataques."
	},
	"Guts": {
		"en": "+30% DMG under any status ailment; ignores Poison DMG penalty.",
		"es": "+30% DMG bajo cualquier estado alterado; ignora penalización de Veneno."
	},
	"Huge Power": {
		"en": "+35% DMG on all attacks.",
		"es": "+35% DMG en todos los ataques."
	},
	"Hustle": {
		"en": "+30% DMG on all attacks, -15% Accuracy.",
		"es": "+30% DMG en todos los ataques, -15% Precisión."
	},
	"Hydration": {
		"en": "40% chance each round to cleanse status and heal 10% max HP.",
		"es": "40% prob. por ronda de curar estados alterados y recuperar 10% HP."
	},
	"Hyper Cutter": {
		"en": "Immune to Attack debuffs; +15% DMG on all attacks.",
		"es": "Inmune a reducciones de Ataque; +15% DMG en ataques."
	},
	"Inner Focus": {
		"en": "Immune to Flinching.",
		"es": "Inmune al Retroceso (Flinch)."
	},
	"Insomnia": {
		"en": "Immune to Sleep.",
		"es": "Inmune al Sueño."
	},
	"Intimidate": {
		"en": "On entry, cuts foe's attack DMG by 25% for 2 turns.",
		"es": "Al entrar, reduce el DMG del rival en 25% durante 2 turnos."
	},
	"Ira Celestial": {
		"en": "When partner faints, permanently gains +30% DMG and +10 SPD.",
		"es": "Si cae su compañero, gana +30% DMG y +10 VEL permanentemente."
	},
	"Keen Eye": {
		"en": "Attacks never miss and ignore evasion & accuracy debuffs.",
		"es": "Sus ataques nunca fallan e ignoran evasión y reducciones de precisión."
	},
	"Levitate": {
		"en": "Takes 50% less DMG from Ground moves and is immune to Sandstorm.",
		"es": "Recibe 50% menos DMG de ataques tipo Tierra y es inmune a Tormenta de Arena."
	},
	"Magic Bounce": {
		"en": "Negates enemy status ailments and reflects them back.",
		"es": "Bloquea estados alterados enemigos y los refleja al atacante."
	},
	"Multiscale": {
		"en": "Takes 35% less DMG while at full HP.",
		"es": "Recibe 35% menos DMG mientras tiene el HP al máximo."
	},
	"Multitype": {
		"en": "+20% DMG on all moves; takes 25% less super-effective DMG.",
		"es": "+20% DMG en todos los ataques; recibe 25% menos daño supereficaz."
	},
	"Natural Cure": {
		"en": "Cleanses all status ailments upon switching out.",
		"es": "Cura todos los estados alterados al salir del combate."
	},
	"Oblivious": {
		"en": "Immune to Confusion, Flinch, and Attack debuffs.",
		"es": "Inmune a Confusión, Retroceso y reducciones de Ataque."
	},
	"Overcoat": {
		"en": "Immune to weather damage and takes 15% less DMG.",
		"es": "Inmune al daño climático y recibe 15% menos DMG."
	},
	"Own Tempo": {
		"en": "Immune to Confusion.",
		"es": "Inmune a la Confusión."
	},
	"Pickup": {
		"en": "Earns +5 extra Gold and heals 10% HP when defeating a foe.",
		"es": "Gana +5 Oro extra y cura 10% HP al derrotar a un rival."
	},
	"Poison Heal": {
		"en": "Heals 12% max HP each round instead of taking Poison damage.",
		"es": "Cura 12% HP máx. cada ronda en lugar de sufrir daño por Veneno."
	},
	"Poison Point": {
		"en": "30% chance to Poison the attacker when hit.",
		"es": "30% de probabilidad de Envenenar al atacante al recibir un golpe."
	},
	"Prankster": {
		"en": "+20% SPD; status moves gain priority.",
		"es": "+20% VEL; movimientos de estado ganan prioridad."
	},
	"Pressure": {
		"en": "Foe's moves cost +1 extra Energy (up to foe's max Energy).",
		"es": "Los ataques del rival cuestan +1⚡ extra (hasta su energía máx.)."
	},
	"Protect": {
		"en": "After taking a super-effective hit, removes its weakness for the battle.",
		"es": "Al recibir un golpe supereficaz, elimina su debilidad el resto del combate."
	},
	"Regenerator": {
		"en": "Restores 25% max HP upon switching out.",
		"es": "Recupera 25% de su HP máx. al cambiar de Pokémon."
	},
	"Rock Head": {
		"en": "Immune to recoil damage from moves.",
		"es": "Inmune al daño de retroceso (recoil)."
	},
	"Run Away": {
		"en": "Cannot be trapped; +15% SPD and +1⚡ when switching in.",
		"es": "No puede ser atrapado; +15% VEL y +1⚡ al entrar al combate."
	},
	"Sand Stream": {
		"en": "Summons Sandstorm (4 rounds) on entry; immune to Sandstorm.",
		"es": "Invoca Tormenta de Arena (4 rondas) al entrar; inmune a ella."
	},
	"Serene Grace": {
		"en": "Doubles secondary status effect chances; +15% DMG on status moves.",
		"es": "Duplica probabilidad de efectos secundarios; +15% DMG en ataques con estado."
	},
	"Shadow Tag": {
		"en": "Prevents the opposing Pokémon from switching out.",
		"es": "Impide que el Pokémon rival cambie."
	},
	"Shed Skin": {
		"en": "35% chance each round to cure any status ailment.",
		"es": "35% de probabilidad cada ronda de curar cualquier estado alterado."
	},
	"Slimy": {
		"en": "Takes 50% less DMG from all attacks.",
		"es": "Recibe 50% menos DMG de todos los ataques."
	},
	"Slow Start": {
		"en": "-25% DMG & -25% SPD in rounds 1–2; +25% DMG from round 3 onward.",
		"es": "-25% DMG y -25% VEL en rondas 1–2; +25% DMG desde la ronda 3."
	},
	"Sniper": {
		"en": "+10% crit chance; Critical hits deal x2.0 DMG instead of x1.5.",
		"es": "+10% prob. crítico; los golpes críticos hacen x2.0 DMG."
	},
	"Snow Warning": {
		"en": "Summons Hail (4 rounds) on entry; +15% DMG on Water moves.",
		"es": "Invoca Granizo (4 rondas) al entrar; +15% DMG en ataques Agua."
	},
	"Solar Power": {
		"en": "+30% DMG during Weather/Terrain.",
		"es": "+30% DMG durante Clima/Terreno."
	},
	"Speed Boost": {
		"en": "Gains +10% SPD at the end of every round (up to +50%).",
		"es": "Gana +10% VEL al final de cada ronda (máx. +50%)."
	},
	"Static": {
		"en": "30% chance to Paralyze the attacker when hit.",
		"es": "30% de probabilidad de Paralizar al atacante al recibir un golpe."
	},
	"String Shot": {
		"en": "Passively reduces opposing active Pokémon's Speed by -15% SPD.",
		"es": "Reduce pasivamente la Velocidad del rival activo en -15% VEL."
	},
	"Sturdy": {
		"en": "Endures a lethal hit from full HP with 1 HP remaining.",
		"es": "Resiste un golpe letal con HP lleno quedando con 1 HP."
	},
	"Super Luck": {
		"en": "+25% critical hit chance (+50% DMG on crits).",
		"es": "+25% prob. de golpe crítico (+50% DMG en críticos)."
	},
	"Swarm": {
		"en": "+35% DMG when HP is at or below 50%.",
		"es": "+35% DMG cuando el HP está al 50% o menos."
	},
	"Swift Swim": {
		"en": "+25% SPD during Weather/Terrain; +15% DMG on Water moves.",
		"es": "+25% VEL durante Clima/Terreno; +15% DMG en ataques Agua."
	},
	"Synchronize": {
		"en": "Mirrors Burn, Poison, Paralysis, or Confusion back to the attacker.",
		"es": "Refleja Quemadura, Veneno, Parálisis o Confusión al atacante."
	},
	"Technician": {
		"en": "+35% DMG on moves with ≤20 base DMG.",
		"es": "+35% DMG en ataques con ≤20 de daño base."
	},
	"Thick Fat": {
		"en": "Takes 35% less DMG from Fire & Water moves.",
		"es": "Recibe 35% menos DMG de ataques tipo Fuego y Agua."
	},
	"Truant": {
		"en": "+40% DMG on attacks, but rests 1 turn after attacking (+2⚡).",
		"es": "+40% DMG al atacar, pero descansa 1 turno después (+2⚡)."
	},
	"Unaware": {
		"en": "Ignores foe's damage buffs and debuffs.",
		"es": "Ignora los aumentos y reducciones de daño del rival."
	},
	"Vital Spirit": {
		"en": "Immune to Sleep; starts battle with +1⚡ extra Energy.",
		"es": "Inmune al Sueño; inicia el combate con +1⚡ extra."
	},
	"Volt Absorb": {
		"en": "Immune to Electric moves; heals 20% max HP when hit by Electric.",
		"es": "Inmune a Eléctrico; cura 20% HP máx. al recibir Eléctrico."
	},
	"Water Absorb": {
		"en": "Immune to Water moves; heals 20% max HP when hit by Water.",
		"es": "Inmune a Agua; cura 20% HP máx. al recibir Agua."
	},
	"Wonder Guard": {
		"en": "Only takes damage from super-effective moves (weakness type).",
		"es": "Solo recibe daño de ataques supereficaces (su debilidad)."
	}
}

func get_localized_passive_desc(passive_name: String, fallback: String = "") -> String:
	var key = passive_name.strip_edges()
	if PASSIVE_DESCS.has(key):
		var entry = PASSIVE_DESCS[key]
		return str(entry.get("es" if is_spanish() else "en", fallback))
	return fallback

# Catálogo completo de Pokémon cargado desde poke_stats.csv
var pokemon_catalog: Dictionary = {} # id -> raw_dict
var all_pokemon_ids: Array[int] = []

# Colección desbloqueada del jugador (todos disponibles)
var player_unlocked_ids: Array[int] = []

# Cartas favoritas marcadas por el jugador
var player_favorites: Array[int] = []
# Top 3 Pokémon favoritos elegidos para exhibir en el perfil
var profile_showcase_ids: Array[int] = []

func is_pokemon_favorite(id: int) -> bool:
	return id in player_favorites

func set_pokemon_favorite(id: int, is_fav: bool) -> void:
	if is_fav:
		if id not in player_favorites:
			player_favorites.append(id)
	else:
		player_favorites.erase(id)

func toggle_pokemon_favorite(id: int) -> bool:
	var new_state = not is_pokemon_favorite(id)
	set_pokemon_favorite(id, new_state)
	return new_state

func set_profile_showcase(ids: Array) -> void:
	profile_showcase_ids.clear()
	for id in ids:
		var int_id = int(id)
		if int_id not in profile_showcase_ids and profile_showcase_ids.size() < 3:
			profile_showcase_ids.append(int_id)

func get_profile_showcase() -> Array[int]:
	if profile_showcase_ids.is_empty():
		for fid in player_favorites:
			if profile_showcase_ids.size() < 3 and fid not in profile_showcase_ids:
				profile_showcase_ids.append(fid)
		if profile_showcase_ids.is_empty():
			for uid in player_unlocked_ids:
				if profile_showcase_ids.size() < 3 and uid not in profile_showcase_ids:
					profile_showcase_ids.append(uid)
	return profile_showcase_ids

# --- PERFIL Y PROGRESO DEL JUGADOR ---
const SAVE_FILE_PATH: String = "user://profile_save.json"

var profile_name: String = "Trainer"
var profile_email: String = ""
var profile_id: String = ""
var profile_auth_provider: String = "Guest" # "Guest", "Google Cloud", "Local"
var profile_is_logged_in: bool = false
var profile_created_at: String = ""
var profile_cloud_key: String = ""
var profile_welcome_claimed: bool = false
var profile_is_pioneer: bool = false
var profile_played_pre_v1: bool = false
var profile_v1_launch_reset_done: bool = false

func is_v1_launch_active(version_override: String = "") -> bool:
	var ver_s = (version_override if not version_override.is_empty() else GAME_VERSION).strip_edges().to_lower()
	if ver_s.begins_with("v"):
		ver_s = ver_s.substr(1)
	var parts = ver_s.split(".")
	if parts.size() > 0 and parts[0].is_valid_int():
		return int(parts[0]) >= 1
	return false
var profile_avatar: String = "leaf"
var profile_last_activity_at: String = ""
var profile_last_active_unix: int = 0

func touch_profile_activity() -> void:
	profile_last_activity_at = Time.get_datetime_string_from_system(true)
	profile_last_active_unix = int(Time.get_unix_time_from_system())

func get_seconds_since_activity(activity_val) -> int:
	if activity_val == null:
		return -1
	var now_unix = int(Time.get_unix_time_from_system())
	if typeof(activity_val) == TYPE_INT or typeof(activity_val) == TYPE_FLOAT:
		var act_int = int(activity_val)
		if act_int <= 0:
			return -1
		return maxi(0, now_unix - act_int)
	
	var s = str(activity_val).strip_edges()
	if s.is_empty():
		return -1
	
	if s.ends_with("Z"):
		s = s.substr(0, s.length() - 1)
	if "." in s:
		s = s.split(".")[0]
		
	var act_unix = Time.get_unix_time_from_datetime_string(s)
	if act_unix <= 0:
		return -1
	
	var diff = now_unix - act_unix
	if diff < 0 and abs(diff) < 86400:
		return 0
	return maxi(0, diff)

func format_relative_activity_time(activity_val) -> String:
	var secs = get_seconds_since_activity(activity_val)
	var es = is_spanish()
	if secs < 0:
		return "Desconocido" if es else "Unknown"
	if secs < 60:
		return "Hace un momento" if es else "Just now"
	var mins = int(secs / 60)
	if mins < 60:
		return ("Hace %d min" % mins) if es else ("%d min ago" % mins)
	var hours = int(mins / 60)
	if hours < 24:
		return ("Hace %d h" % hours) if es else ("%d h ago" % hours)
	var days = int(hours / 24)
	if days == 1:
		return "Hace 1 día" if es else "1 day ago"
	if days < 30:
		return ("Hace %d días" % days) if es else ("%d days ago" % days)
	var months = int(days / 30)
	if months == 1:
		return "Hace 1 mes" if es else "1 month ago"
	return ("Hace %d meses" % months) if es else ("%d months ago" % months)

func is_trainer_active(activity_val, threshold_secs: int = 600) -> bool:
	var secs = get_seconds_since_activity(activity_val)
	if secs < 0:
		return false
	return secs <= threshold_secs

# --- SISTEMA DE AMIGOS (FRIENDS) ---
signal friends_updated()
var player_friends: Array = [] # Array de diccionarios: [{ "alias": String, "email": String, "id": String, "added_at": String }]

func is_friend(identifier: String) -> bool:
	var clean = identifier.strip_edges().to_lower()
	if clean.is_empty():
		return false
	for f in player_friends:
		if f.get("email", "").to_lower() == clean or f.get("id", "").to_lower() == clean or f.get("alias", "").to_lower() == clean:
			return true
	return false

func add_friend(alias: String, email: String, p_id: String = "", last_activity_at: String = "") -> bool:
	var clean_email = email.strip_edges()
	var clean_alias = alias.strip_edges()
	var clean_id = p_id.strip_edges()
	
	if clean_alias.is_empty():
		clean_alias = "Trainer"
		
	# Verificar si ya existe en la lista de amigos
	for f in player_friends:
		var match_found = false
		if not clean_email.is_empty() and f.get("email", "").to_lower() == clean_email.to_lower():
			match_found = true
		elif not clean_id.is_empty() and f.get("id", "").to_lower() == clean_id.to_lower():
			match_found = true
		elif clean_alias.to_lower() != "trainer" and f.get("alias", "").to_lower() == clean_alias.to_lower():
			match_found = true
			
		if match_found:
			if not last_activity_at.is_empty() and f.get("last_activity_at", "") != last_activity_at:
				f["last_activity_at"] = last_activity_at
				save_profile()
				friends_updated.emit()
			return false
			
	var new_friend = {
		"alias": clean_alias,
		"email": clean_email,
		"id": clean_id,
		"last_activity_at": last_activity_at,
		"added_at": Time.get_datetime_string_from_system()
	}
	player_friends.append(new_friend)
	save_profile()
	friends_updated.emit()
	print("[GameData] 👥 Friend added: %s (%s). Total friends: %d" % [clean_alias, clean_email, player_friends.size()])
	return true

func remove_friend(identifier: String) -> bool:
	var clean = identifier.strip_edges().to_lower()
	if clean.is_empty():
		return false
	var found_idx = -1
	for i in range(player_friends.size()):
		var f = player_friends[i]
		if f.get("email", "").to_lower() == clean or f.get("id", "").to_lower() == clean or f.get("alias", "").to_lower() == clean:
			found_idx = i
			break
	if found_idx != -1:
		var removed = player_friends[found_idx]
		player_friends.remove_at(found_idx)
		save_profile()
		friends_updated.emit()
		print("[GameData] 👥 Friend removed: %s" % removed.get("alias", ""))
		return true
	return false

# Estadísticas personales registradas
var stats_tournaments_won: int = 0
var stats_championships_won: int = 0
var stats_battles_won: int = 0
var stats_battles_total: int = 0
var stats_packs_opened: int = 0
var stats_campaign_battles: int = 0
var stats_campaign_faints: int = 0
var stats_campaign_items_used: int = 0
var stats_stadium_tournaments_completed: int = 0
var stats_campaign_no_item_wins: int = 0
var stats_online_tourney_battles: int = 0
var stats_super_effective_hits: int = 0
var stats_coop_battles_won: int = 0
var stats_coop_clears: int = 0

# Ajustes de configuración
const GameLocalizationScript = preload("res://scripts/localization.gd")
var _ui_style_script_cache = null
signal language_changed(new_lang: String)
signal ui_frame_changed(new_frame: String)
signal display_settings_changed()
var settings_language: String = "en" # "en" (English) or "es" (Español)
var settings_ui_frame: String = "firered" # GBA 9-slice window frame chosen by player in Settings
var settings_pc_window_mode: String = "large" # "compact", "medium", "large", "maximized", "fullscreen"
var _last_windowed_pc_mode: String = "large"
var settings_text_scale: String = "xlarge" # "normal", "large", "xlarge" (default: xlarge +4)
var settings_notif_invites: bool = true
var settings_notif_friends: bool = true
var settings_notif_daily: bool = true
var settings_notif_events: bool = true
var settings_notif_sound: bool = true
var settings_music_volume: float = 0.8 # 0.0 to 1.0
var settings_music_muted: bool = false

const GBA_UI_FRAMES: Array[Dictionary] = [
	{"key": "firered",    "name_en": "1. FireRed",       "name_es": "1. FireRed",      "path": "res://assets/ui/gba_frame_firered.png",    "accent": Color("#e85040")},
	{"key": "emerald",    "name_en": "2. Emerald",       "name_es": "2. Esmeralda",    "path": "res://assets/ui/gba_frame_emerald.png",    "accent": Color("#38b86c")},
	{"key": "waterblue",  "name_en": "3. WaterBlue",     "name_es": "3. WaterBlue",    "path": "res://assets/ui/gba_frame_waterblue.png",  "accent": Color("#3898e8")},
	{"key": "gold",       "name_en": "4. Champion Gold", "name_es": "4. Campeón Oro",  "path": "res://assets/ui/gba_frame_gold.png",       "accent": Color("#f6c238")},
	{"key": "silver",     "name_en": "5. Silver Tech",   "name_es": "5. Plata Tech",   "path": "res://assets/ui/gba_frame_silver.png",     "accent": Color("#cbd5e1")},
	{"key": "orange",     "name_en": "6. Blaze Orange",  "name_es": "6. Naranja",      "path": "res://assets/ui/gba_frame_orange.png",     "accent": Color("#f08030")},
	{"key": "pokeball",   "name_en": "7. Pokéball RSE",  "name_es": "7. Pokébola RSE", "path": "res://assets/ui/gba_frame_pokeball.png",   "accent": Color("#e03c30")},
	{"key": "classic",    "name_en": "8. Classic GBA",   "name_es": "8. Clásico GBA",  "path": "res://assets/ui/gba_frame_classic.png",    "accent": Color("#e2e8f0")},
	{"key": "dark_slate", "name_en": "9. Dark Slate",    "name_es": "9. Pizarra Osc.", "path": "res://assets/ui/gba_frame_dark_slate.png", "accent": Color("#64748b")}
]

var _gba_frame_tex_cache: Dictionary = {}

func get_gba_frame_info(frame_key: String = "") -> Dictionary:
	var k = frame_key.strip_edges().to_lower() if not frame_key.is_empty() else settings_ui_frame
	for entry in GBA_UI_FRAMES:
		if str(entry["key"]) == k:
			return entry
	return GBA_UI_FRAMES[0]

func set_ui_frame(frame_key: String, persist: bool = true) -> void:
	var info = get_gba_frame_info(frame_key)
	var clean_key = str(info["key"])
	var changed = (settings_ui_frame != clean_key)
	settings_ui_frame = clean_key
	if changed:
		ui_frame_changed.emit(settings_ui_frame)
	if persist:
		save_profile()

# --- PANTALLA PC (RESOLUCIÓN / PANTALLA COMPLETA) Y ESCALA DE TEXTO ---
func is_desktop_platform() -> bool:
	if OS.has_feature("web") or OS.has_feature("android") or OS.has_feature("ios"):
		return false
	return OS.has_feature("windows") or OS.has_feature("macos") or OS.has_feature("linuxbsd")

func normalize_pc_window_mode(raw_mode: String) -> String:
	var m := raw_mode.strip_edges().to_lower()
	match m:
		"compact", "medium", "large", "maximized", "fullscreen":
			return m
		"auto", "hd":
			return "large"
		"standard":
			return "medium"
		"fhd":
			return "maximized"
	return "large"

func normalize_text_scale(raw_scale: String) -> String:
	var s := raw_scale.strip_edges().to_lower()
	if s in ["normal", "large", "xlarge"]:
		return s
	return "xlarge"

func get_text_scale_bonus() -> int:
	if settings_text_scale == "xlarge":
		return 4
	if settings_text_scale == "large":
		return 2
	return 0

func _get_pc_window_chrome_padding() -> Vector2i:
	if not is_desktop_platform() or DisplayServer.get_name() == "headless":
		return Vector2i(16, 48)
	var client_sz := DisplayServer.window_get_size()
	var dec_sz := DisplayServer.window_get_size_with_decorations()
	var cw: int = clampi(dec_sz.x - client_sz.x, 12, 48)
	var ch: int = clampi(dec_sz.y - client_sz.y, 44, 110)
	return Vector2i(cw, ch)

func compute_pc_window_size_for_mode(mode_key: String, usable_size: Vector2i, chrome_pad: Vector2i = Vector2i(16, 54)) -> Vector2i:
	var m := normalize_pc_window_mode(mode_key)
	var max_w: int = maxi(360, usable_size.x - chrome_pad.x - 16)
	var max_h: int = maxi(600, usable_size.y - chrome_pad.y - 16)
	var target_h: int = max_h
	match m:
		"compact":
			target_h = int(floor(float(max_h) * 0.72))
		"medium":
			target_h = int(floor(float(max_h) * 0.84))
		"large":
			target_h = int(floor(float(max_h) * 0.96))
		"maximized", "fullscreen":
			return usable_size

	target_h = clampi(target_h, 580, max_h)
	var target_w: int = int(round(float(target_h) * 9.0 / 16.0))
	if target_w > max_w:
		target_w = max_w
		target_h = int(round(float(target_w) * 16.0 / 9.0))
	return Vector2i(maxi(326, target_w), maxi(580, target_h))

func get_pc_window_presets() -> Array[Dictionary]:
	var usable_sz := Vector2i(1920, 1040)
	var chrome_pad := Vector2i(16, 54)
	if is_desktop_platform() and DisplayServer.get_name() != "headless":
		var scr := DisplayServer.window_get_current_screen()
		var urect := DisplayServer.screen_get_usable_rect(scr)
		if urect.size.x > 0 and urect.size.y > 0:
			usable_sz = urect.size
		chrome_pad = _get_pc_window_chrome_padding()
	var cmp_sz := compute_pc_window_size_for_mode("compact", usable_sz, chrome_pad)
	var med_sz := compute_pc_window_size_for_mode("medium", usable_sz, chrome_pad)
	var lrg_sz := compute_pc_window_size_for_mode("large", usable_sz, chrome_pad)
	return [
		{"key": "compact",    "en": "🪟 Compact (%dx%d)" % [cmp_sz.x, cmp_sz.y], "es": "🪟 Compacta (%dx%d)" % [cmp_sz.x, cmp_sz.y], "size": cmp_sz},
		{"key": "medium",     "en": "🪟 Medium (%dx%d)" % [med_sz.x, med_sz.y],  "es": "🪟 Mediana (%dx%d)" % [med_sz.x, med_sz.y],  "size": med_sz},
		{"key": "large",      "en": "🖥️ Large (%dx%d)" % [lrg_sz.x, lrg_sz.y],   "es": "🖥️ Grande (%dx%d)" % [lrg_sz.x, lrg_sz.y],   "size": lrg_sz},
		{"key": "maximized",  "en": "🗖 Maximized Window",                        "es": "🗖 Ventana Maximizada",                        "size": usable_sz},
		{"key": "fullscreen", "en": "⛶ Fullscreen (F11)",                        "es": "⛶ Pantalla Completa (F11)",                   "size": usable_sz}
	]

func apply_pc_window_settings() -> void:
	if not is_desktop_platform() or DisplayServer.get_name() == "headless":
		return
	# Color de barras laterales elegante en maximizado/pantalla completa (con aspect=keep)
	RenderingServer.set_default_clear_color(Color(0.03, 0.05, 0.09, 1.0))
	var m := normalize_pc_window_mode(settings_pc_window_mode)
	settings_pc_window_mode = m
	if m != "fullscreen":
		_last_windowed_pc_mode = m
	var scr := DisplayServer.window_get_current_screen()
	var usable := DisplayServer.screen_get_usable_rect(scr)
	if usable.size.x <= 0 or usable.size.y <= 0:
		usable = Rect2i(0, 0, 1920, 1040)

	# Garantizar que la ventana siempre sea manipulable y redimensionable en modo ventana
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_RESIZE_DISABLED, false)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)

	if m == "fullscreen":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		return

	if m == "maximized":
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN or DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
		return

	var chrome_pad := _get_pc_window_chrome_padding()
	var target := compute_pc_window_size_for_mode(m, usable.size, chrome_pad)
	if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_min_size(Vector2i(326, 580))
	DisplayServer.window_set_size(target)
	# Dejar margen superior suficiente para que la barra de título de Windows SIEMPRE sea visible y arrastrable
	var top_safe: int = maxi(48, chrome_pad.y)
	var avail_h: int = maxi(0, usable.size.y - target.y - top_safe)
	var cx: int = usable.position.x + maxi(8, int((usable.size.x - target.x) / 2.0))
	var cy: int = usable.position.y + top_safe + int(avail_h / 2.0)
	DisplayServer.window_set_position(Vector2i(cx, cy))

func set_pc_window_mode(mode_key: String, persist: bool = true) -> void:
	var clean := normalize_pc_window_mode(mode_key)
	settings_pc_window_mode = clean
	if clean != "fullscreen":
		_last_windowed_pc_mode = clean
	apply_pc_window_settings()
	display_settings_changed.emit()
	if persist:
		save_profile(true, false)

func toggle_desktop_fullscreen() -> void:
	if not is_desktop_platform() or DisplayServer.get_name() == "headless":
		return
	var cur_mode := DisplayServer.window_get_mode()
	if cur_mode == DisplayServer.WINDOW_MODE_FULLSCREEN or cur_mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN or settings_pc_window_mode == "fullscreen":
		set_pc_window_mode(_last_windowed_pc_mode if _last_windowed_pc_mode != "fullscreen" else "large", true)
	else:
		set_pc_window_mode("fullscreen", true)

func _get_ui_style_script():
	if _ui_style_script_cache == null:
		_ui_style_script_cache = load("res://scripts/ui_style.gd")
	return _ui_style_script_cache

func apply_text_scale_to_scene_tree() -> void:
	var bonus := get_text_scale_bonus()
	var tree := get_tree()
	var uis = _get_ui_style_script()
	if tree and tree.current_scene and is_instance_valid(tree.current_scene) and uis:
		uis.apply_global_text_scale(tree.current_scene, bonus)

func set_text_scale(scale_key: String, persist: bool = true) -> void:
	var clean := normalize_text_scale(scale_key)
	var changed := (settings_text_scale != clean)
	settings_text_scale = clean
	apply_text_scale_to_scene_tree()
	if changed:
		display_settings_changed.emit()
	if persist:
		save_profile(true, false)

func create_gba_frame_stylebox(frame_key: String = "", pad_h: int = 12, pad_v: int = 10, alpha: float = 0.96) -> StyleBoxTexture:
	var info = get_gba_frame_info(frame_key)
	var path = str(info["path"])
	var tex: Texture2D = null
	if _gba_frame_tex_cache.has(path):
		tex = _gba_frame_tex_cache[path]
	elif ResourceLoader.exists(path):
		tex = load(path)
		_gba_frame_tex_cache[path] = tex
	var sb = StyleBoxTexture.new()
	if tex:
		sb.texture = tex
	sb.texture_margin_left = 14.0
	sb.texture_margin_top = 14.0
	sb.texture_margin_right = 14.0
	sb.texture_margin_bottom = 14.0
	sb.content_margin_left = float(pad_h)
	sb.content_margin_right = float(pad_h)
	sb.content_margin_top = float(pad_v)
	sb.content_margin_bottom = float(pad_v)
	sb.modulate_color = Color(1.0, 1.0, 1.0, clampf(alpha, 0.25, 1.0))
	return sb

func apply_gba_frame(panel: Control, frame_key: String = "", pad_h: int = 12, pad_v: int = 10, alpha: float = 0.96) -> void:
	if not panel or not is_instance_valid(panel):
		return
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.add_theme_stylebox_override("panel", create_gba_frame_stylebox(frame_key, pad_h, pad_v, alpha))

func apply_gba_button_style(btn: Button, base_col: Color, hover_col: Color = Color.TRANSPARENT) -> void:
	if not btn or not is_instance_valid(btn):
		return
	var hi = hover_col if hover_col.a > 0.05 else base_col.lightened(0.28)
	# Luminancia percibida: los colores claros (dorado, amarillo, cyan, verde claro) se oscurecen más
	# en el relleno para garantizar máximo contraste del texto blanco + borde oscuro, manteniendo
	# el borde exterior vibrante y el estilo vivo GBA.
	var luma = base_col.r * 0.299 + base_col.g * 0.587 + base_col.b * 0.114
	var darken_amt = clampf(0.38 + luma * 0.34, 0.40, 0.64)
	var bg_norm = base_col.darkened(darken_amt).lerp(Color(0.05, 0.08, 0.13), 0.16)
	bg_norm.a = 0.97
	var bg_hov = bg_norm.lightened(0.14)
	bg_hov.a = 0.99
	var bg_press = bg_norm.darkened(0.26)
	bg_press.a = 0.99
	var dark_edge = base_col.darkened(0.62)

	var sb_n = StyleBoxFlat.new()
	sb_n.bg_color = bg_norm
	sb_n.border_color = hi
	sb_n.border_width_left = 2
	sb_n.border_width_right = 2
	sb_n.border_width_top = 2
	sb_n.border_width_bottom = 4
	sb_n.set_corner_radius_all(6)
	sb_n.shadow_color = Color(0.02, 0.04, 0.08, 0.65)
	sb_n.shadow_size = 2
	sb_n.shadow_offset = Vector2(0, 2)
	sb_n.content_margin_left = 10
	sb_n.content_margin_right = 10
	sb_n.content_margin_top = 6
	sb_n.content_margin_bottom = 8

	var sb_h = sb_n.duplicate()
	sb_h.bg_color = bg_hov
	sb_h.border_color = hi.lightened(0.22)

	var sb_p = sb_n.duplicate()
	sb_p.bg_color = bg_press
	sb_p.border_color = dark_edge
	sb_p.border_width_top = 3
	sb_p.border_width_bottom = 2
	sb_p.content_margin_top = 8
	sb_p.content_margin_bottom = 6
	sb_p.shadow_offset = Vector2(0, 1)

	var sb_d = sb_n.duplicate()
	sb_d.bg_color = Color(0.12, 0.15, 0.20, 0.84)
	sb_d.border_color = Color(0.28, 0.34, 0.42, 0.78)
	sb_d.shadow_size = 0

	btn.add_theme_stylebox_override("normal", sb_n)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("pressed", sb_p)
	btn.add_theme_stylebox_override("disabled", sb_d)
	btn.add_theme_stylebox_override("focus", sb_h)
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_hover_color", Color("#FFF8DC"))
	btn.add_theme_color_override("font_pressed_color", Color("#E2E8F0"))
	btn.add_theme_color_override("font_disabled_color", Color(0.62, 0.68, 0.76))
	btn.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.98))
	btn.add_theme_constant_override("outline_size", 4)
var settings_sfx_volume: float = 0.9 # 0.0 to 1.0
var settings_sfx_muted: bool = false
var initial_settings_shown: bool = false
var battle_log_max_messages: int = 6 # 3 to 12
var battle_log_fade_strength: int = 4 # 0 (no dilution) to 5 (80% dilution max)
var battle_log_font_size: String = "medium" # "small", "medium", "big"

func normalize_language_code(lang: String) -> String:
	var c = lang.strip_edges().to_lower()
	if c in ["es", "esp", "español", "espanol", "spanish", "1"]:
		return "es"
	return "en"

func is_spanish() -> bool:
	return settings_language == "es"

func get_current_language() -> String:
	return settings_language

func tr_text(en_text: String, es_text: String = "") -> String:
	if settings_language == "es":
		if es_text != "":
			return es_text
		return GameLocalizationScript.translate_en_to_es(en_text)
	return en_text

func get_localized_trainer_name(info: Dictionary, fallback: String = "") -> String:
	var fb = fallback if fallback != "" else tr_text("Trainer", "Entrenador")
	if is_spanish():
		var es_v = str(info.get("trainer_name_es", "")).strip_edges()
		if es_v != "":
			return es_v
	var en_v = str(info.get("trainer_name", "")).strip_edges()
	return en_v if en_v != "" else fb

func get_localized_trainer_title(info: Dictionary, fallback: String = "") -> String:
	var fb = fallback if fallback != "" else get_localized_trainer_name(info)
	if is_spanish():
		var es_v = str(info.get("trainer_title_es", "")).strip_edges()
		if es_v != "":
			return es_v
	var en_v = str(info.get("trainer_title", "")).strip_edges()
	return en_v if en_v != "" else fb

func set_language(lang: String, persist: bool = true) -> void:
	var norm = normalize_language_code(lang)
	var changed = (settings_language != norm)
	settings_language = norm
	apply_language_to_scene_tree()
	if changed:
		language_changed.emit(settings_language)
	if persist:
		save_profile()

func apply_language_to_scene_tree() -> void:
	var tree = get_tree()
	if tree and tree.root:
		GameLocalizationScript.translate_node_tree(tree.root, settings_language)

func _on_scene_node_added(node: Node) -> void:
	if settings_language == "es" and node:
		GameLocalizationScript.translate_node_tree(node, settings_language)
	if settings_text_scale != "normal" and node is Control:
		var uis = _get_ui_style_script()
		if uis:
			Callable(uis, "apply_global_text_scale").call_deferred(node, get_text_scale_bonus())

# Sesión activa (para mostrar el Login Screen en el primer acceso)
var session_entered_lobby: bool = false

# Selección para Combate Libre
var player_team_ids: Array[int] = [0, 1, 2]
var player_team_held_items: Array[String] = ["", "", ""]
var enemy_team_ids: Array[int] = [4, 6, 5]

# --- ESTADO DE CAMPAÑA (TORNEO Y AVENTURA) ---
const TOURNAMENT_TOTAL_MATCHES: int = 10

var is_campaign_mode: bool = false
var campaign_submode: String = "TOURNAMENT" # "TOURNAMENT" or "ADVENTURE"
var is_pvp_mode: bool = false
var is_online_pvp: bool = false
var online_rival_name: String = "Rival"

# Modo Tutorial de Combate:
var is_tutorial_mode: bool = false
var tutorial_completed: bool = false
var tutorial_reward_claimed: bool = false
var just_completed_tutorial: bool = false
var just_completed_tutorial_combat1: bool = false
var tutorial_step: int = 0
var tutorial_starter_id: int = -1
var tutorial_stage1_id: int = -1
var tutorial_rival_id: int = -1
var tutorial_rival_stage1_id: int = -1
var tutorial_combat_phase: int = 1
var seen_onboarding_tips: Dictionary = {}

# ==============================================================================
#  AI DIFFICULTY SYSTEM (EASY 50% / NORMAL 100% / HARD 150%)
# ==============================================================================
signal difficulty_changed(new_difficulty: String)

const DIFFICULTY_EASY: String = "EASY"
const DIFFICULTY_NORMAL: String = "NORMAL"
const DIFFICULTY_HARD: String = "HARD"
const DIFFICULTY_ORDER: Array[String] = ["EASY", "NORMAL", "HARD"]

var selected_difficulty: String = "NORMAL"
var active_run_difficulty: String = "NORMAL"
var adventure_episode_best_difficulty: Dictionary = {} # { str(ep_id): "EASY" | "NORMAL" | "HARD" }
var stats_hard_wins: int = 0
var stats_pvp_wins: int = 0
var stats_pvp_total: int = 0
var packs_since_last_legendary: int = 0

func normalize_difficulty(diff: String) -> String:
	var u = diff.strip_edges().to_upper()
	if u == "EASY" or u == "FACIL" or u == "FÁCIL":
		return DIFFICULTY_EASY
	if u == "HARD" or u == "DIFICIL" or u == "DIFÍCIL" or u == "MASTER":
		return DIFFICULTY_HARD
	return DIFFICULTY_NORMAL

func set_selected_difficulty(diff: String, persist: bool = true) -> void:
	var clean = normalize_difficulty(diff)
	if selected_difficulty != clean:
		selected_difficulty = clean
		difficulty_changed.emit(selected_difficulty)
		if persist:
			save_profile(true, false)

func lock_active_run_difficulty(diff: String = "") -> void:
	active_run_difficulty = normalize_difficulty(diff if not diff.is_empty() else selected_difficulty)

func get_effective_battle_difficulty() -> String:
	if is_tutorial_mode or is_pvp_mode or is_online_pvp:
		return DIFFICULTY_NORMAL
	if is_campaign_mode or is_online_coop_mode:
		return normalize_difficulty(active_run_difficulty)
	return normalize_difficulty(selected_difficulty)

func get_difficulty_reward_multiplier(diff: String = "") -> float:
	var d = normalize_difficulty(diff if not diff.is_empty() else get_effective_battle_difficulty())
	match d:
		DIFFICULTY_EASY: return 0.50
		DIFFICULTY_HARD: return 1.50
		_: return 1.00

func scale_reward_by_difficulty(base_amount: int, diff: String = "", allow_zero_on_easy: bool = false) -> int:
	if base_amount <= 0:
		return 0
	var d = normalize_difficulty(diff if not diff.is_empty() else get_effective_battle_difficulty())
	match d:
		DIFFICULTY_EASY:
			if allow_zero_on_easy:
				return 0
			return maxi(1, int(floor(float(base_amount) * 0.50)))
		DIFFICULTY_HARD:
			return maxi(base_amount + 1, int(ceil(float(base_amount) * 1.50)))
		_:
			return base_amount

func get_difficulty_exp_multiplier(diff: String = "") -> float:
	var d = normalize_difficulty(diff if not diff.is_empty() else get_effective_battle_difficulty())
	return 1.25 if d == DIFFICULTY_HARD else 1.00

func get_difficulty_display_name(diff: String = "") -> String:
	var d = normalize_difficulty(diff if not diff.is_empty() else selected_difficulty)
	var is_es = (settings_language == "es")
	match d:
		DIFFICULTY_EASY: return "🟢 Fácil" if is_es else "🟢 Easy"
		DIFFICULTY_HARD: return "🔴 Difícil" if is_es else "🔴 Hard"
		_: return "🟡 Normal"

func get_difficulty_badge_short(diff: String = "") -> String:
	var d = normalize_difficulty(diff if not diff.is_empty() else get_effective_battle_difficulty())
	var is_es = (settings_language == "es")
	match d:
		DIFFICULTY_EASY: return "🟢 FÁCIL (50%)" if is_es else "🟢 EASY (50%)"
		DIFFICULTY_HARD: return "🔴 DIFÍCIL (150%)" if is_es else "🔴 HARD (150%)"
		_: return "🟡 NORMAL (100%)"

func get_difficulty_color(diff: String = "") -> Color:
	var d = normalize_difficulty(diff if not diff.is_empty() else selected_difficulty)
	match d:
		DIFFICULTY_EASY: return Color("#4ADE80")
		DIFFICULTY_HARD: return Color("#F87171")
		_: return Color("#FACC15")

func get_difficulty_summary_text(diff: String = "") -> String:
	var d = normalize_difficulty(diff if not diff.is_empty() else selected_difficulty)
	var is_es = (settings_language == "es")
	match d:
		DIFFICULTY_EASY:
			return (
				"🟢 Fácil: IA casual · Naturaleza neutra · 50% Oro/💎 de fase (0 💎 de combate, no cuenta para Ranking)."
				if is_es else
				"🟢 Easy: Casual AI · Neutral natures · 50% Gold/💎 rewards (0 combat bonus 💎, unranked)."
			)
		DIFFICULTY_HARD:
			return (
				"🔴 Difícil: IA Master · Naturaleza óptima + Mejoras Lv.3–10 · 150% recompensas +25% EXP y sello 👑."
				if is_es else
				"🔴 Hard: Master AI · Optimal natures + Lv.3–10 Upgrades · 150% rewards, +25% EXP & 👑 Master badge."
			)
		_:
			return (
				"🟡 Normal: IA táctica estándar · Naturalezas al azar · 100% recompensas y Ranking."
				if is_es else
				"🟡 Normal: Standard tactical AI · Random natures · 100% rewards & Ranking."
			)

func get_episode_best_difficulty(ep_id: int) -> String:
	var k = str(ep_id)
	if adventure_episode_best_difficulty.has(k):
		return normalize_difficulty(str(adventure_episode_best_difficulty[k]))
	if ep_id in adventure_completed_episodes:
		return DIFFICULTY_NORMAL
	return ""

func _diff_rank(diff: String) -> int:
	match normalize_difficulty(diff):
		DIFFICULTY_EASY: return 1
		DIFFICULTY_NORMAL: return 2
		DIFFICULTY_HARD: return 3
	return 0

## Records episode clear difficulty and returns any first-time Mastery Diamond bonus
## (NORMAL upgrade from EASY = +3💎; first HARD Master clear = +6💎).
func record_episode_difficulty_clear(ep_id: int, diff: String) -> int:
	var clean = normalize_difficulty(diff)
	var prev = get_episode_best_difficulty(ep_id)
	var prev_rank = _diff_rank(prev) if not prev.is_empty() else 0
	var new_rank = _diff_rank(clean)
	var bonus_diamonds: int = 0
	if new_rank > prev_rank:
		adventure_episode_best_difficulty[str(ep_id)] = clean
		if prev_rank == 1 and new_rank >= 2:
			bonus_diamonds += 3
		if new_rank == 3:
			bonus_diamonds += 6
		if bonus_diamonds > 0:
			player_diamonds += bonus_diamonds
			diamonds_changed.emit(player_diamonds)
	return bonus_diamonds

func has_seen_tip(tip_key: String) -> bool:
	return bool(seen_onboarding_tips.get(tip_key, false))

func mark_tip_seen(tip_key: String) -> void:
	if not bool(seen_onboarding_tips.get(tip_key, false)):
		seen_onboarding_tips[tip_key] = true
		save_profile()

const TUTORIAL_STARTERS: Dictionary = {
	# Kanto
	0: { "name": "Bulbasaur", "region": "Kanto", "type": "GRASS", "stage1_id": 4, "weak_rival_id": 2, "weak_rival_stage1_id": 8, "stone_type": "Leaf" },
	1: { "name": "Charmander", "region": "Kanto", "type": "FIRE", "stage1_id": 6, "weak_rival_id": 0, "weak_rival_stage1_id": 4, "stone_type": "Fire" },
	2: { "name": "Squirtle", "region": "Kanto", "type": "WATER", "stage1_id": 8, "weak_rival_id": 1, "weak_rival_stage1_id": 6, "stone_type": "Water" },
	# Johto
	167: { "name": "Chikorita", "region": "Johto", "type": "GRASS", "stage1_id": 168, "weak_rival_id": 173, "weak_rival_stage1_id": 174, "stone_type": "Leaf" },
	170: { "name": "Cyndaquil", "region": "Johto", "type": "FIRE", "stage1_id": 171, "weak_rival_id": 167, "weak_rival_stage1_id": 168, "stone_type": "Fire" },
	173: { "name": "Totodile", "region": "Johto", "type": "WATER", "stage1_id": 174, "weak_rival_id": 170, "weak_rival_stage1_id": 171, "stone_type": "Water" },
	# Hoenn
	257: { "name": "Treecko", "region": "Hoenn", "type": "GRASS", "stage1_id": 258, "weak_rival_id": 263, "weak_rival_stage1_id": 264, "stone_type": "Leaf" },
	260: { "name": "Torchic", "region": "Hoenn", "type": "FIRE", "stage1_id": 261, "weak_rival_id": 257, "weak_rival_stage1_id": 258, "stone_type": "Fire" },
	263: { "name": "Mudkip", "region": "Hoenn", "type": "WATER", "stage1_id": 264, "weak_rival_id": 260, "weak_rival_stage1_id": 261, "stone_type": "Water" },
	# Sinnoh
	392: { "name": "Turtwig", "region": "Sinnoh", "type": "GRASS", "stage1_id": 393, "weak_rival_id": 398, "weak_rival_stage1_id": 399, "stone_type": "Leaf" },
	395: { "name": "Chimchar", "region": "Sinnoh", "type": "FIRE", "stage1_id": 396, "weak_rival_id": 392, "weak_rival_stage1_id": 393, "stone_type": "Fire" },
	398: { "name": "Piplup", "region": "Sinnoh", "type": "WATER", "stage1_id": 399, "weak_rival_id": 395, "weak_rival_stage1_id": 396, "stone_type": "Water" }
}

func set_tutorial_starter(starter_id: int) -> void:
	if not TUTORIAL_STARTERS.has(starter_id):
		starter_id = 1
	tutorial_starter_id = starter_id
	var info: Dictionary = TUTORIAL_STARTERS[starter_id]
	tutorial_stage1_id = int(info["stage1_id"])
	tutorial_rival_id = int(info["weak_rival_id"])
	tutorial_rival_stage1_id = int(info["weak_rival_stage1_id"])
	unlock_pokemon(starter_id)

func get_tutorial_starter_info(starter_id: int) -> Dictionary:
	return TUTORIAL_STARTERS.get(starter_id, {})

## Completa el tutorial vía opción "Saltar Tutorial":
## otorga las recompensas iniciales (💎 25 + 💰 20 G) + bono del tutorial (+💎 5),
## desbloquea al Pokémon Inicial elegido y regala también su evolución Fase 1.
func complete_tutorial_via_skip(starter_id: int) -> Dictionary:
	if not TUTORIAL_STARTERS.has(starter_id):
		starter_id = 1
	ensure_start_adventure_achievement()
	if player_diamonds < 25:
		player_diamonds = 25
	if get_active_campaign_gold() < 20:
		set_active_campaign_gold(20)

	var bonus_diamonds: int = 0
	if not tutorial_reward_claimed:
		bonus_diamonds = 5
		player_diamonds += bonus_diamonds
		tutorial_reward_claimed = true
	diamonds_changed.emit(player_diamonds)

	set_tutorial_starter(starter_id)
	var s1_id: int = tutorial_stage1_id
	if s1_id >= 0:
		unlock_pokemon(s1_id)

	tutorial_completed = true
	tutorial_step = 6
	tutorial_combat_phase = 2
	is_tutorial_mode = false
	just_completed_tutorial = false
	just_completed_tutorial_combat1 = false
	initial_settings_shown = true
	if not (1 in adventure_unlocked_episodes):
		adventure_unlocked_episodes.append(1)

	save_profile()

	var starter_name: String = str(pokemon_catalog.get(starter_id, {}).get("name", "Starter"))
	var stage1_name: String = str(pokemon_catalog.get(s1_id, {}).get("name", "Stage 1"))
	return {
		"starter_id": starter_id,
		"starter_name": starter_name,
		"stage1_id": s1_id,
		"stage1_name": stage1_name,
		"bonus_diamonds": bonus_diamonds,
		"total_diamonds": player_diamonds,
		"total_gold": get_active_campaign_gold()
	}

# Modo Torneo:
const ITEM_COST_POTION: int = 5
const ITEM_COST_SUPER_POTION: int = 9
const ITEM_COST_HYPER_POTION: int = 15
const ITEM_COST_POKE_FLUTE: int = 20
const ITEM_COST_REVIVE: int = 9
const ITEM_COST_REMEDY: int = 3
const ITEM_COST_ETHER: int = 5
const ITEM_COST_STONE: int = 10

const MAX_CONSUMABLE_ITEMS: int = 33
const ITEM_MAX_CAPS: Dictionary = {
	"potion": 10,
	"super_potion": 5,
	"hyper_potion": 3,
	"revive": 5,
	"remedy": 5,
	"ether": 5
}
const CONSUMABLE_ITEM_IDS: Array[String] = [
	"potion", "super_potion", "hyper_potion", "revive", "remedy", "ether"
]
const KEY_ITEM_IDS: Array[String] = [
	"poke_flute", "exp_share", "wise_glasses", "quick_claw", "leftovers", "dragon_fang", "twisted_spoon"
]

func get_item_display_name(item_id: String) -> String:
	match item_id:
		"exp_share":
			return tr_text("Exp Share", "Repartir Experiencia")
		"poke_flute":
			return tr_text("Poké Flute", "Poké Flauta")
		"wise_glasses":
			return tr_text("Wise Glasses", "Lentes Especiales")
		"quick_claw":
			return tr_text("Quick Claw", "Garra Rápida")
		"leftovers":
			return tr_text("Leftovers", "Restos")
		"dragon_fang":
			return tr_text("Dragon Fang", "Colmillo Dragón")
		"twisted_spoon":
			return tr_text("Twisted Spoon", "Cuchara Torcida")
		"diamonds":
			return tr_text("Diamonds", "Diamantes")
		"potion":
			return tr_text("Potion", "Poción")
		"super_potion":
			return tr_text("Super Potion", "Superpoción")
		"hyper_potion":
			return tr_text("Hyper Potion", "Hiperpoción")
		"revive":
			return tr_text("Revive", "Revivir")
		"remedy":
			return tr_text("Remedy", "Cura Total")
		"ether":
			return tr_text("Ether", "Éter")
		_:
			return item_id.capitalize()

func get_held_item_desc(item_id: String) -> String:
	match item_id:
		"exp_share":
			return tr_text(
				"The Pokémon holding this item on the bench receives 30% of the effective damage dealt by the active Pokémon as EXP, even if the active Pokémon is at MAX EXP or cannot evolve.",
				"El PKMN que lleva este objeto en banca recibe un 30% del daño efectivo provocado por el PKMN activo como EXP, incluso si el activo ya está al máximo o no evoluciona."
			)
		"poke_flute":
			return tr_text(
				"If a Pokémon on your team holds this item, you have the option to consume your turn to awaken an active Pokémon under Sleep.",
				"Si un PKMN en tu equipo lleva este objeto, tienes la opción de consumir tu turno para despertar a un PKMN activo que esté bajo el efecto de Sleep."
			)
		"wise_glasses":
			return tr_text(
				"The holding Pokémon deals +1 DMG with any move it uses.",
				"El PKMN que lleva este objeto, aumenta +1 DMG en cualquier Move que utilice."
			)
		"quick_claw":
			return tr_text(
				"The holding Pokémon has a 25% chance to move first even if it has lower Speed.",
				"El PKMN que lleva este objeto, tiene 25% de empezar primero aunque tenga menos velocidad."
			)
		"leftovers":
			return tr_text(
				"The holding Pokémon recovers 1/8 of its max HP (minimum 1) at the start of the turn.",
				"El PKMN que lo lleva recupera 1/8 de su HP (mínimo 1) al inicio del turno."
			)
		"dragon_fang":
			return tr_text(
				"If the holding Pokémon is a Dragon, its attacks always deal damage as if having type advantage.",
				"El PKMN que lo lleva, si es un Dragón siempre hace DMG como si tuviese ventaja de tipo."
			)
		"twisted_spoon":
			return tr_text(
				"The holding Pokémon deals +2 DMG with any Psychic-type move.",
				"El PKMN que lleva este objeto, provoca +2 DMG con cualquier Move Psíquico."
			)
		_:
			return ""

func get_key_items_definitions(inv: Dictionary = {}) -> Array[Dictionary]:
	var cur_inv = inv if not inv.is_empty() else get_active_campaign_inventory()
	return [
		{
			"id": "poke_flute",
			"name": get_item_display_name("poke_flute"),
			"desc": get_held_item_desc("poke_flute"),
			"icon": "poke_flute",
			"stock": 1 if (int(cur_inv.get("poke_flute", 0)) > 0 or ("pokemon_tower" in adventure_ep5_cleared_routes)) else 0
		},
		{
			"id": "exp_share",
			"name": get_item_display_name("exp_share"),
			"desc": get_held_item_desc("exp_share"),
			"icon": "exp_share",
			"stock": 1 if (has_unlocked_exp_share or int(cur_inv.get("exp_share", 0)) > 0) else 0
		},
		{
			"id": "wise_glasses",
			"name": get_item_display_name("wise_glasses"),
			"desc": get_held_item_desc("wise_glasses"),
			"icon": "wise_glasses",
			"stock": 1 if (has_unlocked_wise_glasses or int(cur_inv.get("wise_glasses", 0)) > 0) else 0
		},
		{
			"id": "quick_claw",
			"name": get_item_display_name("quick_claw"),
			"desc": get_held_item_desc("quick_claw"),
			"icon": "quick_claw",
			"stock": 1 if (has_unlocked_quick_claw or int(cur_inv.get("quick_claw", 0)) > 0) else 0
		},
		{
			"id": "leftovers",
			"name": get_item_display_name("leftovers"),
			"desc": get_held_item_desc("leftovers"),
			"icon": "leftovers",
			"stock": 1 if (has_unlocked_leftovers or int(cur_inv.get("leftovers", 0)) > 0) else 0
		},
		{
			"id": "dragon_fang",
			"name": get_item_display_name("dragon_fang"),
			"desc": get_held_item_desc("dragon_fang"),
			"icon": "dragon_fang",
			"stock": 1 if (has_unlocked_dragon_fang or int(cur_inv.get("dragon_fang", 0)) > 0) else 0
		},
		{
			"id": "twisted_spoon",
			"name": get_item_display_name("twisted_spoon"),
			"desc": get_held_item_desc("twisted_spoon"),
			"icon": "twisted_spoon",
			"stock": 1 if (has_unlocked_twisted_spoon or int(cur_inv.get("twisted_spoon", 0)) > 0) else 0
		}
	]

func get_consumable_items_count(inv: Dictionary = {}) -> int:
	var target_inv = inv if not inv.is_empty() else get_active_campaign_inventory()
	var total: int = 0
	for it_id in CONSUMABLE_ITEM_IDS:
		total += int(target_inv.get(it_id, 0))
	return total

func get_item_max_cap(item_id: String) -> int:
	return int(ITEM_MAX_CAPS.get(item_id, 5))

func is_item_at_cap(item_id: String, inv: Dictionary = {}) -> bool:
	var target_inv = inv if not inv.is_empty() else get_active_campaign_inventory()
	return int(target_inv.get(item_id, 0)) >= get_item_max_cap(item_id)

func get_active_max_consumables() -> int:
	return MAX_CONSUMABLE_ITEMS

func is_consumable_inventory_full(inv: Dictionary = {}) -> bool:
	var target_inv = inv if not inv.is_empty() else get_active_campaign_inventory()
	for it_id in CONSUMABLE_ITEM_IDS:
		if int(target_inv.get(it_id, 0)) < get_item_max_cap(it_id):
			return false
	return true

func get_camp_shop_mid_stage(total_stages: int) -> int:
	if total_stages < 4:
		return -1
	return int(floor(float(total_stages) / 2.0)) + 1

func _get_active_campaign_stage_and_total() -> Dictionary:
	if is_online_coop_mode or campaign_submode == "COOP":
		return {"cur": coop_match_number, "total": _CoopData.get_total_matches(coop_adventure_id)}
	match campaign_submode:
		"ADVENTURE":
			return {"cur": adventure_current_stage, "total": get_adventure_total_stages(adventure_current_episode)}
		"TOURNAMENT":
			return {"cur": campaign_match_number, "total": 10}
		"CHAMPIONSHIP":
			return {"cur": championship_match_number, "total": 5}
		"CHAOS":
			return {"cur": chaos_match_number, "total": CHAOS_TOTAL_MATCHES}
		"PSYCHIC_DUEL":
			return {"cur": psychic_duel_current_round, "total": 3}
		"CELESTIAL_FLIGHT":
			return {"cur": celestial_flight_current_round, "total": 3}
		"PRIMAL_CALL":
			return {"cur": primal_call_current_round, "total": 3}
		"LAKE_OF_RAGE":
			return {"cur": 1, "total": 1}
		_:
			return {"cur": campaign_match_number, "total": 10}

func get_camp_shop_phase() -> String:
	var st = _get_active_campaign_stage_and_total()
	var cur = int(st["cur"])
	var tot = int(st["total"])
	if cur <= 1:
		return "START"
	if cur >= tot:
		return "PRE_FINAL"
	var mid = get_camp_shop_mid_stage(tot)
	if mid > 1 and cur == mid:
		return "MID"
	return "CLOSED"

func get_next_camp_shop_stage() -> int:
	var st = _get_active_campaign_stage_and_total()
	var cur = int(st["cur"])
	var tot = int(st["total"])
	var mid = get_camp_shop_mid_stage(tot)
	if mid > 1 and cur < mid:
		return mid
	return tot

func is_camp_shop_open_now() -> bool:
	return get_camp_shop_phase() != "CLOSED"

func is_camp_shop_pre_final() -> bool:
	return get_camp_shop_phase() == "PRE_FINAL"

const EVOLUTION_STONE_TYPES: Array[String] = [
	"Fire", "Water", "Leaf", "Thunder", "Ground",
	"Heart", "Night", "Psyche", "Punch", "Scale"
]

const DEFAULT_INVENTORY: Dictionary = {
	"potion": 0,
	"super_potion": 0,
	"hyper_potion": 0,
	"revive": 0,
	"remedy": 0,
	"ether": 0,
	"poke_flute": 0,
	"exp_share": 0,
	"wise_glasses": 0,
	"quick_claw": 0,
	"leftovers": 0,
	"dragon_fang": 0,
	"twisted_spoon": 0
}

# --- SISTEMA DE ACHIEVEMENTS / LOGROS ---
const _StaticContent = preload("res://scripts/static_content_data.gd")
const _CoopData = preload("res://scripts/coop_campaign_data.gd")
const ACHIEVEMENTS_DEF: Array[Dictionary] = _StaticContent.ACHIEVEMENTS_DEF

var unlocked_achievements: Array[String] = []
var pending_achievement_notifications: Array[String] = []
var has_unlocked_exp_share: bool = false

var campaign_match_number: int = 1 # 1 to 10 (11 = Stadium Champion)
var campaign_gold: int = 0
var campaign_inventory: Dictionary = DEFAULT_INVENTORY.duplicate()
var campaign_player_team_state: Array = []
var current_tournament_rival_team: Array[int] = []
var current_tournament_rival_match: int = -1
var current_tournament_champion_key: String = ""
var current_tournament_ace_nature: String = ""
var tournament_rewards_last_date: String = ""
var tournament_claimed_matches_today: Array[int] = []

const STADIUM_CHAMPIONS: Dictionary = {
	"blue": {
		"key": "blue",
		"name_en": "Champion Blue",
		"name_es": "Campeón Azul",
		"region": "Kanto",
		"team_ids": [68, 62, 9], # Alakazam, Arcanine, Ace: Blastoise
		"ace_name": "Blastoise"
	},
	"lance": {
		"key": "lance",
		"name_en": "Champion Lance",
		"name_es": "Campeón Lance",
		"region": "Johto",
		"team_ids": [145, 157, 164], # Gyarados, Aerodactyl, Ace: Dragonite
		"ace_name": "Dragonite"
	},
	"steven": {
		"key": "steven",
		"name_en": "Champion Steven",
		"name_es": "Campeón Máximo",
		"region": "Hoenn",
		"team_ids": [236, 311, 381], # Skarmory, Aggron, Ace: Metagross
		"ace_name": "Metagross"
	},
	"cynthia": {
		"key": "cynthia",
		"name_en": "Champion Cynthia",
		"name_es": "Campeona Cintia",
		"region": "Sinnoh",
		"team_ids": [446, 452, 449], # Spiritomb, Lucario, Ace: Garchomp
		"ace_name": "Garchomp"
	},
	"red": {
		"key": "red",
		"name_en": "Legend Red",
		"name_es": "Leyenda Rojo",
		"region": "Kanto",
		"team_ids": [158, 146, 7], # Snorlax, Lapras, Ace: Charizard
		"ace_name": "Charizard"
	}
}

# Modo Aventura (Episodios):
var adventure_current_episode: int = 1
var adventure_current_stage: int = 1 # 1 to 4
var adventure_gold: int = 0
var adventure_inventory: Dictionary = DEFAULT_INVENTORY.duplicate()
var adventure_player_team_state: Array = []
var adventure_completed_episodes: Array[int] = []
var adventure_unlocked_episodes: Array[int] = [1]
var last_adventure_episode_conquered: bool = false
var adventure_ep5_selected_route: String = "rocket_hideout"
var adventure_ep5_cleared_routes: Array[String] = []
var adventure_ep6_selected_route: String = "silph_co"
var adventure_ep6_cleared_routes: Array[String] = []
var adventure_ep7_selected_route: String = "pokemon_mansion"
var adventure_ep7_cleared_routes: Array[String] = []

# Johto Branching Routes & Special Event:
var adventure_ep106_selected_route: String = "subway"
var adventure_ep106_cleared_routes: Array[String] = []
var adventure_ep107_selected_route: String = "rocket_hideout"
var adventure_ep107_cleared_routes: Array[String] = []
var adventure_ep108_selected_route: String = "ice_path"
var adventure_ep108_cleared_routes: Array[String] = []
var adventure_ep204_selected_route: String = "jagged_pass"
var adventure_ep204_cleared_routes: Array[String] = []
var adventure_ep206_selected_route: String = "weather_institute"
var adventure_ep206_cleared_routes: Array[String] = []
var adventure_ep208_selected_route: String = "cave_of_origin"
var adventure_ep208_cleared_routes: Array[String] = []
# Sinnoh Branching Routes:
var adventure_ep304_selected_route: String = "great_marsh"
var adventure_ep304_cleared_routes: Array[String] = []
var adventure_ep306_selected_route: String = "iron_island"
var adventure_ep306_cleared_routes: Array[String] = []
var adventure_ep308_selected_route: String = "spear_pillar"
var adventure_ep308_cleared_routes: Array[String] = []
var lake_of_rage_completed: bool = false
const LAKE_OF_RAGE_BOSS_ID: int = 495
const RED_GYARADOS_BOSS_ID: int = 495
const RED_GYARADOS_CARD_ID: int = 494
# Estandar de recompensas de Diamantes por Liga/Region (base para Johto, Hoenn, Sinnoh, etc.):
# - Tier 1 (Medallas 1-2, Basic/Stage 1): ~4.0 Diamantes/combate, redondeado a multiplos de 5 (15-20 Diamantes por 4-5 combates)
# - Tier 2 (Medallas 3-5, Stage 1-2): ~4.5 Diamantes/combate, redondeado a multiplos de 5 (20-35 Diamantes segun combates)
# - Tier 3 (Medallas 6-8 / Rutas finales): ~5.0-5.5 Diamantes/combate (min 10 en rutas cortas de 1-2 combates; 15 si incluye Jefe/Gimnasio de 2+ combates; 20-35 en rutas largas de 4-6 combates)
# - Evento Jefe Post-Liga con Carta Legendaria exclusiva: 30 Diamantes + Carta exclusiva
const LAKE_OF_RAGE_REWARD_DIAMONDS: int = 30
var adventure_selected_region: String = "KANTO"

# Modo Chaos Odyssey:
const CHAOS_TOTAL_MATCHES: int = 7
const CRYSTAL_ONIX_ID: int = 493
var chaos_match_number: int = 1 # 1 to 7
var chaos_inventory: Dictionary = DEFAULT_INVENTORY.duplicate()
var chaos_player_team_state: Array = []
var current_chaos_rival_team: Array[int] = []
var current_chaos_rival_match: int = -1
var chaos_boss_damage_record: int = 0
var chaos_last_played_date: String = ""

# Modo Liga de Campeonato:
const CHAMPIONSHIP_TOTAL_MATCHES: int = 5
const CHAMPIONSHIP_DIAMOND_REWARDS: Array[int] = [2, 3, 4, 5, 10]

var championship_match_number: int = 1 # 1 to 5
var championship_inventory: Dictionary = DEFAULT_INVENTORY.duplicate()
var championship_player_team_state: Array = []
var championship_active_e4_keys: Array[String] = []
var championship_rival_team: Array[int] = []
var championship_last_cleared_date: String = ""
var championship_first_clear_claimed: bool = false
var championship_hall_of_fame: Array[Dictionary] = []
var has_unlocked_leftovers: bool = false
var has_unlocked_dragon_fang: bool = false
var has_unlocked_twisted_spoon: bool = false
var has_unlocked_quick_claw: bool = false
var has_unlocked_wise_glasses: bool = false

# Evento Especial de Kanto: Duelo contra los Psíquicos
const ENRAGED_MEWTWO_BOSS_ID: int = 496
const PSYCHIC_DUEL_REWARD_DIAMONDS: int = 50
var psychic_duel_completed: bool = false
var psychic_duel_first_clear_claimed: bool = false
var psychic_duel_current_round: int = 1
var psychic_duel_inventory: Dictionary = DEFAULT_INVENTORY.duplicate()
var psychic_duel_player_team_state: Array[Dictionary] = []

# Evento Especial de Johto: El Vuelo Celestial
const CELESTIAL_LUGIA_BOSS_ID: int = 497
const CELESTIAL_HOOH_BOSS_ID: int = 498
const CELESTIAL_FLIGHT_REWARD_DIAMONDS: int = 50
var celestial_flight_completed: bool = false
var celestial_flight_first_clear_claimed: bool = false
var celestial_flight_current_round: int = 1
var celestial_flight_inventory: Dictionary = DEFAULT_INVENTORY.duplicate()
var celestial_flight_player_team_state: Array[Dictionary] = []

# Evento Especial de Hoenn: Llamado Primigenio
const PRIMAL_KYOGRE_BOSS_ID: int = 499
const PRIMAL_GROUDON_BOSS_ID: int = 500
const PRIMAL_RAYQUAZA_BOSS_ID: int = 501
const COSMIC_DEOXYS_BOSS_ID: int = 502
const PRIMAL_CALL_REWARD_DIAMONDS: int = 50
var primal_call_completed: bool = false
var primal_call_first_clear_claimed: bool = false
var primal_call_current_round: int = 1
var primal_call_inventory: Dictionary = DEFAULT_INVENTORY.duplicate()
var primal_call_player_team_state: Array[Dictionary] = []

const ALL_BOSS_IDS: Array[int] = [
	CRYSTAL_ONIX_ID,
	RED_GYARADOS_BOSS_ID,
	RED_GYARADOS_CARD_ID,
	ENRAGED_MEWTWO_BOSS_ID,
	CELESTIAL_LUGIA_BOSS_ID,
	CELESTIAL_HOOH_BOSS_ID,
	PRIMAL_KYOGRE_BOSS_ID,
	PRIMAL_GROUDON_BOSS_ID,
	PRIMAL_RAYQUAZA_BOSS_ID,
	COSMIC_DEOXYS_BOSS_ID
]

const ELITE_FOUR_ROSTER: Dictionary = _StaticContent.ELITE_FOUR_ROSTER

const STARTER_STAGE2_NAMES: Array[String] = [
	"Venusaur", "Charizard", "Blastoise",
	"Meganium", "Typhlosion", "Feraligatr",
	"Sceptile", "Blaziken", "Swampert",
	"Torterra", "Infernape", "Empoleon"
]

const DRAGON_STAGE1_2_NAMES: Array[String] = [
	"Dragonair", "Dragonite",
	"Kingdra",
	"Vibrava", "Flygon",
	"Altaria",
	"Shelgon", "Salamence",
	"Gabite", "Garchomp"
]

const ADVENTURE_EPISODES: Dictionary = _StaticContent.ADVENTURE_EPISODES

# --- TABLA GLOBAL DE TIPOS ELEMENTALES (18 TIPOS: DEBILIDADES Y RESISTENCIAS) ---
# Regla de combate: sin inmunidades absolutas (las inmunidades pasan a x0.5),
# sin acumulación de multiplicadores (máx. x2, mín. x0.5), y FIGHTING es débil a sí mismo.
var global_type_chart: Dictionary = {
	"NORMAL": { "weakness": "FIGHTING", "resistance": "GHOST" },
	"FIRE": { "weakness": "WATER|GROUND|ROCK", "resistance": "FIRE|GRASS|ICE|BUG|STEEL|FAIRY" },
	"WATER": { "weakness": "ELECTRIC|GRASS", "resistance": "FIRE|WATER|ICE|STEEL" },
	"GRASS": { "weakness": "FIRE|ICE|POISON|FLYING|BUG", "resistance": "WATER|ELECTRIC|GRASS|GROUND" },
	"ELECTRIC": { "weakness": "GROUND", "resistance": "ELECTRIC|FLYING|STEEL" },
	"THUNDER": { "weakness": "GROUND", "resistance": "ELECTRIC|FLYING|STEEL" },
	"ICE": { "weakness": "FIRE|FIGHTING|ROCK|STEEL", "resistance": "ICE" },
	"FIGHTING": { "weakness": "FIGHTING|FLYING|PSYCHIC|FAIRY", "resistance": "BUG|ROCK|DARK" },
	"POISON": { "weakness": "GROUND|PSYCHIC", "resistance": "GRASS|FIGHTING|POISON|BUG|FAIRY" },
	"GROUND": { "weakness": "WATER|GRASS|ICE", "resistance": "ELECTRIC|POISON|ROCK" },
	"FLYING": { "weakness": "ELECTRIC|ICE|ROCK", "resistance": "GRASS|FIGHTING|GROUND|BUG" },
	"PSYCHIC": { "weakness": "BUG|GHOST|DARK", "resistance": "FIGHTING|PSYCHIC" },
	"BUG": { "weakness": "FIRE|FLYING|ROCK", "resistance": "GRASS|FIGHTING|GROUND" },
	"ROCK": { "weakness": "WATER|GRASS|FIGHTING|GROUND|STEEL", "resistance": "NORMAL|FIRE|POISON|FLYING" },
	"GHOST": { "weakness": "GHOST|DARK", "resistance": "NORMAL|FIGHTING|POISON|BUG" },
	"DRAGON": { "weakness": "ICE|DRAGON|FAIRY", "resistance": "FIRE|WATER|GRASS|ELECTRIC" },
	"DARK": { "weakness": "FIGHTING|BUG|FAIRY", "resistance": "PSYCHIC|GHOST|DARK" },
	"STEEL": { "weakness": "FIRE|FIGHTING|GROUND", "resistance": "NORMAL|GRASS|ICE|POISON|FLYING|PSYCHIC|BUG|ROCK|DRAGON|STEEL|FAIRY" },
	"FAIRY": { "weakness": "POISON|STEEL", "resistance": "FIGHTING|BUG|DRAGON|DARK" }
}

func normalize_type_key(t: String) -> String:
	var up = t.strip_edges().to_upper()
	if up == "THUNDER":
		return "ELECTRIC"
	return up

func parse_type_list(raw: String) -> Array[String]:
	var result: Array[String] = []
	var s = raw.strip_edges()
	if s == "":
		return result
	var unified = s.replace(",", "|").replace("/", "|").replace(";", "|")
	for token in unified.split("|", false):
		var norm = normalize_type_key(token)
		if norm == "" or norm == "NONE" or norm == "VARIABLE":
			continue
		if not result.has(norm):
			result.append(norm)
	return result

func format_type_list_full(raw: String) -> String:
	var items = parse_type_list(raw)
	if items.is_empty():
		return "NONE"
	return ", ".join(items)

func format_type_list_compact(raw: String, max_items: int = 3) -> String:
	var items = parse_type_list(raw)
	if items.is_empty():
		return "NONE"
	if items.size() <= max_items:
		return ", ".join(items)
	var shown: Array[String] = []
	for i in range(max_items):
		shown.append(items[i])
	return "%s (+%d)" % [", ".join(shown), items.size() - max_items]

func types_match(type1: String, type2: String) -> bool:
	var list1 = parse_type_list(type1)
	var list2 = parse_type_list(type2)
	if list1.is_empty() or list2.is_empty():
		return false
	for t1 in list1:
		if list2.has(t1):
			return true
	return false

func get_effective_resistances(pkmn_type: String, pkmn_resistant: String) -> Array[String]:
	var norm_type = normalize_type_key(pkmn_type)
	var list: Array[String] = parse_type_list(pkmn_resistant)
	if list.is_empty() and pkmn_resistant.strip_edges().to_upper() != "NONE":
		list = parse_type_list(get_default_resistance_for_type(norm_type))
	# Nunca resistir un tipo frente al que el defensor es débil por tabla global
	var def_weaks = parse_type_list(get_default_weakness_for_type(norm_type))
	var filtered: Array[String] = []
	for r in list:
		if not def_weaks.has(r) and not filtered.has(r):
			filtered.append(r)
	return filtered

func is_attack_resisted(def_type: String, def_resistant: String, atk_type: String) -> bool:
	var atk_list = parse_type_list(atk_type)
	if atk_list.is_empty():
		return false
	var resists = get_effective_resistances(def_type, def_resistant)
	for at in atk_list:
		if resists.has(at):
			return true
	return false

func get_default_weakness_for_type(type_key: String) -> String:
	var norm = normalize_type_key(type_key)
	if global_type_chart.has(norm):
		var w = str(global_type_chart[norm].get("weakness", "")).strip_edges().to_upper()
		if w != "" and w != "VARIABLE" and w != "NONE":
			return w
	return ""

func get_default_resistance_for_type(type_key: String) -> String:
	var norm = normalize_type_key(type_key)
	if global_type_chart.has(norm):
		var r = str(global_type_chart[norm].get("resistance", "")).strip_edges().to_upper()
		if r != "" and r != "VARIABLE" and r != "NONE":
			return r
	return ""

func load_types_from_csv() -> void:
	var paths_to_try = [
		"res://data/poke_types.csv"
	]
	var chosen_path = ""
	var file: FileAccess = null
	
	for p in paths_to_try:
		if not FileAccess.file_exists(p):
			continue
		var candidate = FileAccess.open(p, FileAccess.READ)
		if candidate:
			chosen_path = p
			file = candidate
			break
			
	if not file:
		print("Using default global type chart.")
		return
		
	print("Loading type chart from: ", chosen_path)
	var headers = file.get_csv_line()
	var col_map: Dictionary = {}
	for i in range(headers.size()):
		col_map[headers[i].strip_edges().to_lower()] = i
		
	if not col_map.has("type") or not col_map.has("weakness") or not col_map.has("resistance"):
		file.close()
		print("WARNING: poke_types.csv does not have expected columns (type, weakness, resistance).")
		return
		
	while not file.eof_reached():
		var row = file.get_csv_line()
		if row.size() < 3 or row[col_map["type"]].strip_edges() == "":
			continue
		var t = row[col_map["type"]].strip_edges().to_upper()
		var w = row[col_map["weakness"]].strip_edges().to_upper()
		var r = row[col_map["resistance"]].strip_edges().to_upper()
		
		global_type_chart[t] = { "weakness": w, "resistance": r }
		if t == "ELECTRIC":
			global_type_chart["THUNDER"] = { "weakness": w, "resistance": r }
		elif t == "THUNDER":
			global_type_chart["ELECTRIC"] = { "weakness": w, "resistance": r }
			
	file.close()
	print("Global type chart loaded successfully. Total registered types: ", global_type_chart.size())

var _loc_sync_accum: float = 0.0

# ==============================================================================
# GLOBAL DRAG-TO-SCROLL & TOUCH GESTURE SYSTEM
# ==============================================================================
var _drag_scroll_active: bool = false
var _drag_scroll_container: ScrollContainer = null
var _drag_inertia_container: ScrollContainer = null
var _drag_start_pos: Vector2 = Vector2.ZERO
var _drag_start_scroll_v: int = 0
var _drag_start_scroll_h: int = 0
var _drag_has_moved: bool = false
var _drag_just_finished_ticks: int = 0
var _drag_velocity: Vector2 = Vector2.ZERO
var _drag_last_pos: Vector2 = Vector2.ZERO
var _drag_last_time: int = 0
const DRAG_SCROLL_THRESHOLD: float = 8.0 # Pixels before initiating drag scroll

func is_drag_scrolling() -> bool:
	if _drag_has_moved:
		return true
	if _drag_just_finished_ticks > 0 and (Time.get_ticks_msec() - _drag_just_finished_ticks < 180):
		return true
	return false

func find_scroll_container_at_pos(pos: Vector2) -> ScrollContainer:
	var root = get_tree().root
	if not root:
		return null
	return _search_scroll_container_recursive(root, pos)

func _search_scroll_container_recursive(node: Node, pos: Vector2) -> ScrollContainer:
	if node is CanvasItem and not (node as CanvasItem).is_visible_in_tree():
		return null
	var child_count = node.get_child_count()
	for i in range(child_count - 1, -1, -1):
		var child = node.get_child(i)
		var res = _search_scroll_container_recursive(child, pos)
		if res != null:
			return res
	if node is ScrollContainer:
		var sc = node as ScrollContainer
		if sc.get_global_rect().has_point(pos):
			return sc
	return null

func _input(event: InputEvent) -> void:
	if is_desktop_platform() and event is InputEventKey:
		var kev := event as InputEventKey
		if kev.pressed and not kev.echo:
			if kev.keycode == KEY_F11 or (kev.alt_pressed and (kev.keycode == KEY_ENTER or kev.keycode == KEY_KP_ENTER)):
				toggle_desktop_fullscreen()
				var vp := get_viewport()
				if vp:
					vp.set_input_as_handled()
				return

	var is_down = false
	var is_up = false
	var pos = Vector2.ZERO
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		is_down = event.pressed
		is_up = not event.pressed
		pos = event.position
	elif event is InputEventScreenTouch:
		is_down = event.pressed
		is_up = not event.pressed
		pos = event.position
		
	if is_down:
		_drag_velocity = Vector2.ZERO
		var sc = find_scroll_container_at_pos(pos)
		if sc and sc.is_visible_in_tree():
			_drag_scroll_active = true
			_drag_scroll_container = sc
			_drag_start_pos = pos
			_drag_start_scroll_v = sc.scroll_vertical
			_drag_start_scroll_h = sc.scroll_horizontal
			_drag_has_moved = false
			_drag_last_pos = pos
			_drag_last_time = Time.get_ticks_msec()
	elif is_up:
		if _drag_scroll_active:
			if _drag_has_moved:
				_drag_just_finished_ticks = Time.get_ticks_msec()
				var elapsed = Time.get_ticks_msec() - _drag_last_time
				if elapsed < 120 and _drag_velocity.length() > 60.0:
					_drag_inertia_container = _drag_scroll_container
				else:
					_drag_velocity = Vector2.ZERO
				get_viewport().set_input_as_handled()
			_drag_scroll_active = false
			_drag_scroll_container = null
			_drag_has_moved = false

	elif event is InputEventMouseMotion or event is InputEventScreenDrag:
		var m_pos = event.position
		if _drag_scroll_active and is_instance_valid(_drag_scroll_container) and _drag_scroll_container.is_visible_in_tree():
			var diff = m_pos - _drag_start_pos
			if not _drag_has_moved:
				if diff.length() >= DRAG_SCROLL_THRESHOLD:
					_drag_has_moved = true
			if _drag_has_moved:
				var now = Time.get_ticks_msec()
				var dt = float(now - _drag_last_time) / 1000.0
				if dt > 0.005:
					_drag_velocity = (m_pos - _drag_last_pos) / dt
					_drag_last_pos = m_pos
					_drag_last_time = now
				
				if _drag_scroll_container.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
					_drag_scroll_container.scroll_vertical = _drag_start_scroll_v - int(diff.y)
				if _drag_scroll_container.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
					_drag_scroll_container.scroll_horizontal = _drag_start_scroll_h - int(diff.x)
				get_viewport().set_input_as_handled()

func _ready() -> void:
	_setup_global_font_fallbacks()
	if OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios"):
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT)
	load_types_from_csv()
	load_moves_from_csv()
	load_pokemon_from_csv()
	load_profile()
	if is_desktop_platform():
		call_deferred("apply_pc_window_settings")
	if settings_text_scale != "normal":
		call_deferred("apply_text_scale_to_scene_tree")
	var tree = get_tree()
	if tree and not tree.node_added.is_connected(_on_scene_node_added):
		tree.node_added.connect(_on_scene_node_added)
	if settings_language == "es":
		call_deferred("apply_language_to_scene_tree")

func _process(delta: float) -> void:
	if settings_language == "es":
		_loc_sync_accum += delta
		if _loc_sync_accum >= 0.12:
			_loc_sync_accum = 0.0
			apply_language_to_scene_tree()

	# Inercia y deslizamiento cinetico suave al soltar el arrastre
	if not _drag_scroll_active and _drag_velocity.length_squared() > 100.0:
		if is_instance_valid(_drag_inertia_container) and _drag_inertia_container.is_visible_in_tree():
			if _drag_inertia_container.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
				_drag_inertia_container.scroll_vertical -= int(_drag_velocity.y * delta)
			if _drag_inertia_container.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
				_drag_inertia_container.scroll_horizontal -= int(_drag_velocity.x * delta)
			_drag_velocity = _drag_velocity.move_toward(Vector2.ZERO, 3500.0 * delta)
		else:
			_drag_velocity = Vector2.ZERO
	else:
		_drag_velocity = Vector2.ZERO

func _setup_global_font_fallbacks() -> void:
	var emoji_path = "res://assets/fonts/emoji_font.ttf"
	if ResourceLoader.exists(emoji_path):
		var emoji_font = load(emoji_path)
		if emoji_font:
			var default_font = ThemeDB.fallback_font
			if default_font is Font and not default_font.fallbacks.has(emoji_font):
				default_font.fallbacks.append(emoji_font)
				print("[GameData] 🔤 Global emoji font fallback registered on ThemeDB!")

func load_moves_from_csv() -> void:
	moves_catalog.clear()
	var paths_to_try = [
		"res://data/poke_moves.csv"
	]
	var chosen_path = ""
	var file: FileAccess = null
	
	for p in paths_to_try:
		if not FileAccess.file_exists(p):
			continue
		var candidate = FileAccess.open(p, FileAccess.READ)
		if candidate:
			chosen_path = p
			file = candidate
			break
			
	if not file:
		print("ERROR: poke_moves.csv not found!")
		return
		
	print("Loading moves database from: ", chosen_path)
	var raw_headers = file.get_csv_line()
	var col_map: Dictionary = {}
	for i in range(raw_headers.size()):
		col_map[raw_headers[i].strip_edges().to_lower()] = i
		
	while not file.eof_reached():
		var row = file.get_csv_line()
		if row.size() < 2 or row[0].strip_edges() == "":
			continue
			
		var get_val = func(col_name: String, fallback_idx: int, def_val: String = "") -> String:
			var k = col_name.to_lower()
			if col_map.has(k):
				var idx = col_map[k]
				if idx < row.size():
					var v = row[idx].strip_edges()
					if v != "": return v
			elif fallback_idx >= 0 and fallback_idx < row.size():
				var v = row[fallback_idx].strip_edges()
				if v != "": return v
			return def_val
			
		var m_id = int(get_val.call("id", 0, "0"))
		var m_name = get_val.call("name", 1, "")
		if m_name == "":
			continue
		var m_type = get_val.call("type", 2, "NORMAL").to_upper()
		var raw_pow = get_val.call("power", -1, "")
		var m_dmg = int(raw_pow) if raw_pow != "" else int(get_val.call("base_dmg", 3, "3"))
		var m_cost = int(get_val.call("cost", 4, "0"))
		var m_req = int(get_val.call("min_energy_req", 5, "1"))
		var m_boost_cost = int(get_val.call("boost_cost", 6, "0"))
		var m_boost_dmg = int(get_val.call("boost_dmg", 7, "0"))
		var m_effect_type = get_val.call("effect_type", 8, "NONE").to_upper()
		var m_desc = get_val.call("description", 9, "")
		var m_desc_es = get_val.call("description_es", 12, "")
		var m_sfx = get_val.call("sfx", 10, "")
		var m_acc = int(get_val.call("accuracy", 11, "100"))
		
		var move_entry = {
			"id": m_id,
			"name": m_name,
			"type": m_type,
			"dmg": m_dmg,
			"power": m_dmg,
			"cost": m_cost,
			"req": m_req,
			"boost_cost": m_boost_cost,
			"boost_dmg": m_boost_dmg,
			"effect_type": m_effect_type,
			"desc": m_desc,
			"desc_es": m_desc_es,
			"description": m_desc,
			"description_es": m_desc_es,
			"sfx": m_sfx,
			"accuracy": m_acc
		}
		var clean_name = m_name.strip_edges().to_lower()
		moves_catalog[clean_name] = move_entry
		moves_catalog[str(m_id)] = move_entry
		if clean_name == "poison powder":
			moves_catalog["posion powder"] = move_entry
		elif clean_name == "posion powder":
			moves_catalog["poison powder"] = move_entry
			
	file.close()
	print("Moves loaded successfully. Total: ", moves_catalog.size())

func get_move_data(identifier: String) -> Dictionary:
	var key = identifier.strip_edges().to_lower()
	if moves_catalog.has(key):
		return moves_catalog[key]
	return {
		"id": 0,
		"name": identifier if identifier != "" else "Tackle",
		"type": "NORMAL",
		"dmg": 3,
		"power": 3,
		"cost": 0,
		"req": 1,
		"boost_cost": 0,
		"boost_dmg": 0,
		"effect_type": "NONE",
		"desc": "",
		"desc_es": "",
		"description": "",
		"description_es": "",
		"sfx": "",
		"accuracy": 100
	}

func get_move_description(move_or_data) -> String:
	if move_or_data == null:
		return ""
	if move_or_data is MoveData:
		return move_or_data.get_description()
	elif typeof(move_or_data) == TYPE_DICTIONARY:
		if is_spanish():
			var es = str(move_or_data.get("desc_es", move_or_data.get("description_es", "")))
			if es != "":
				return es
			return GameLocalizationScript.translate_en_to_es(str(move_or_data.get("desc", move_or_data.get("description", ""))))
		return str(move_or_data.get("desc", move_or_data.get("description", "")))
	return ""

func get_move_instance(identifier: String) -> MoveData:
	var d = get_move_data(identifier)
	if d.is_empty():
		return null
	var acc = int(d.get("accuracy", d.get("acc", 100)))
	var desc_es = str(d.get("desc_es", d.get("description_es", "")))
	var m = MoveData.new(
		str(d.get("name", identifier)), str(d.get("type", "NORMAL")), int(d.get("dmg", 0)), int(d.get("cost", 0)), int(d.get("req", 0)),
		int(d.get("boost_cost", 0)) > 0, int(d.get("boost_cost", 0)), int(d.get("boost_dmg", 0)),
		str(d.get("effect_type", "")) == "BURN", str(d.get("desc", "")), acc, desc_es
	)
	m.description_es = desc_es
	m.effect_type = str(d.get("effect_type", "NONE"))
	m.accuracy = acc
	m.reduces_foe_speed = (m.effect_type == "SLOW_FOE")
	m.is_pichu_shock = (m.effect_type == "PICHU_SHOCK")
	m.causes_poison = (m.effect_type == "POISON_IF_FASTER" or m.effect_type == "POISON")
	return m

func load_pokemon_from_csv() -> void:
	pokemon_catalog.clear()
	all_pokemon_ids.clear()
	
	var paths_to_try = [
		"res://data/poke_stats.csv"
	]
	
	var chosen_path = ""
	var file: FileAccess = null
	var col_map: Dictionary = {}
	
	for p in paths_to_try:
		if not FileAccess.file_exists(p):
			continue
		var candidate = FileAccess.open(p, FileAccess.READ)
		if not candidate:
			continue
		var raw_headers = candidate.get_csv_line()
		var temp_map: Dictionary = {}
		for i in range(raw_headers.size()):
			temp_map[raw_headers[i].strip_edges().to_lower()] = i
		if temp_map.has("name") and temp_map.has("type") and temp_map.has("hp"):
			chosen_path = p
			file = candidate
			col_map = temp_map
			break
		else:
			print("Warning: '%s' does not contain required columns (name, type, hp). Searching fallback..." % p)
			candidate.close()
			
	if not file:
		print("ERROR: No valid poke_stats.csv file found!")
		return
		
	print("Loading Pokémon catalog from: ", chosen_path)
		
	while not file.eof_reached():
		var row = file.get_csv_line()
		if row.size() < 4 or row[0].strip_edges() == "":
			continue
			
		var get_val = func(col_name: String, default_val: String = "") -> String:
			var key = col_name.to_lower()
			if col_map.has(key):
				var idx = col_map[key]
				if idx < row.size():
					var v = row[idx].strip_edges()
					if v != "":
						return v
			return default_val
			
		var raw_name = get_val.call("name", "")
		if raw_name == "":
			continue
			
		var pkmn_id = int(get_val.call("id", "0"))
		var p_num = get_val.call("pokedex_num", "1")
		var p_stage = get_val.call("stage", "Basic")
		if p_stage == "":
			p_stage = "Basic"
		var p_name = raw_name
		
		# Fallback inteligente de estadísticas si aún no se han configurado en el CSV
		var st_low = p_stage.strip_edges().to_lower()
		var def_hp = 10
		var def_energy = 3
		var def_speed = 2
		var def_recover = 1
		var def_atk = 10
		var def_def = 10
		
		if st_low == "stage 1":
			def_hp = 20
			def_energy = 5
			def_speed = 2
			def_recover = 2
			def_atk = 18
			def_def = 18
		elif st_low == "stage 2":
			def_hp = 30
			def_energy = 8
			def_speed = 3
			def_recover = 3
			def_atk = 28
			def_def = 28
		elif st_low in ["legendary", "legendaria"]:
			def_hp = 35
			def_energy = 8
			def_speed = 4
			def_recover = 3
			def_atk = 34
			def_def = 32
			
		var raw_hp_val = get_val.call("hp", "")
		var raw_m1_val = get_val.call("move1", "")
		# Omitir filas de plantilla (Gen 2-4) que aún no tienen estadísticas ni movimientos configurados
		if raw_hp_val == "" or raw_m1_val == "":
			continue
		var p_hp = int(raw_hp_val) if raw_hp_val != "" and int(raw_hp_val) > 0 else def_hp
		
		var raw_atk_val = get_val.call("attack", "")
		var p_atk = int(raw_atk_val) if raw_atk_val != "" and int(raw_atk_val) > 0 else def_atk
		
		var raw_def_val = get_val.call("defense", "")
		var p_def = int(raw_def_val) if raw_def_val != "" and int(raw_def_val) > 0 else def_def
		
		var raw_energy_val = get_val.call("energy", "")
		var p_energy = int(raw_energy_val) if raw_energy_val != "" and int(raw_energy_val) > 0 else def_energy
		
		var raw_spd_val = get_val.call("speed", "")
		var p_spd = int(raw_spd_val) if raw_spd_val != "" and int(raw_spd_val) > 0 else def_speed
		
		var raw_rec_val = get_val.call("recover", "")
		var p_rec = int(raw_rec_val) if raw_rec_val != "" and int(raw_rec_val) > 0 else def_recover
		
		var p_type = get_val.call("type", "NORMAL").to_upper()
		if p_type == "":
			p_type = "NORMAL"
		var raw_weak = get_val.call("weakness", "").strip_edges().to_upper()
		var raw_res = get_val.call("resistant", "").strip_edges().to_upper()
		
		# Debilidad: Prioridad a datos del PKMN sobre la tabla global
		var p_weak: String = "NONE"
		if raw_weak != "" and raw_weak != "VARIABLE":
			p_weak = raw_weak
		else:
			var def_w = get_default_weakness_for_type(p_type)
			p_weak = def_w if def_w != "" else "NONE"
			
		# Resistencia: Prioridad a datos del PKMN sobre la tabla global
		var p_res: String = "NONE"
		if raw_res != "" and raw_res != "VARIABLE":
			p_res = raw_res
		else:
			var def_r = get_default_resistance_for_type(p_type)
			p_res = def_r if def_r != "" else "NONE"
			
		var p_tex = get_val.call("texture_file", "")
		if p_tex == "":
			p_tex = "%s.png" % str(p_num).pad_zeros(3)
		
		# Movimiento Pasivo (Opcional)
		var pas_name = get_val.call("passive_name", "")
		var pas_desc = get_val.call("passive_desc", "")
		
		# Referencias a Movimientos Activos (con fallback a Tackle si no están definidos)
		var m1_ref = get_val.call("move1", "")
		if m1_ref == "":
			m1_ref = "Tackle"
		var m2_ref = get_val.call("move2", "")
		if m2_ref == "":
			m2_ref = m1_ref
		
		var m1_data = get_move_data(m1_ref)
		var m2_data = get_move_data(m2_ref)
		
		# Parámetro de disponibilidad al inicio (Iniciales / Starter)
		var p_unlocked_start_str = get_val.call("unlocked_start", "")
		if p_unlocked_start_str == "":
			p_unlocked_start_str = get_val.call("starter", "")
		if p_unlocked_start_str == "":
			p_unlocked_start_str = get_val.call("available_start", "")

		var is_starter: bool = false
		if p_unlocked_start_str != "":
			is_starter = p_unlocked_start_str.to_lower() in ["true", "1", "yes", "si"]
		else:
			is_starter = (pkmn_id in [0, 1, 2, 3])
		
		# Parámetro de Evolución
		var p_evolves_from = get_val.call("evolves_from", "").strip_edges()
		var p_evolves_to = get_val.call("evolves_to", "").strip_edges()
		var p_required_stone = get_val.call("required_stone", "").strip_edges()
		var raw_req_exp = get_val.call("required_exp", "")
		if raw_req_exp == "":
			raw_req_exp = get_val.call("required exp", "")
		if raw_req_exp == "":
			raw_req_exp = get_val.call("req_exp", "")
		var p_required_exp = int(raw_req_exp) if raw_req_exp != "" else 0

		# Parámetro de Rareza (Rarity) para apertura de sobres
		var raw_rarity = get_val.call("rarity", "")
		var p_rarity = "Common"
		if raw_rarity != "":
			p_rarity = raw_rarity
		else:
			if st_low in ["legendary", "legendaria"]:
				p_rarity = "Legendary"
			elif st_low == "stage 2":
				p_rarity = "Epic"
			elif st_low == "stage 1":
				p_rarity = "Rare"
			else:
				p_rarity = "Common"

		var p_tier = get_val.call("tier", "C").strip_edges().to_upper()
		if p_tier == "":
			p_tier = "C"

		var p_region = get_val.call("region", "Kanto").strip_edges()
		if p_region == "":
			p_region = "Kanto"

		var raw_dict = {
			"id": pkmn_id,
			"pokedex_num": p_num,
			"stage": p_stage,
			"csv_stage": p_stage,
			"rarity": p_rarity,
			"tier": p_tier,
			"region": p_region,
			"evolves_from": p_evolves_from,
			"evolves_to": p_evolves_to,
			"required_stone": p_required_stone,
			"required_exp": p_required_exp,
			"name": p_name,
			"hp": p_hp,
			"attack": p_atk,
			"defense": p_def,
			"energy": p_energy,
			"speed": p_spd,
			"type": p_type,
			"weakness": p_weak,
			"resistant": p_res,
			"recover": p_rec,
			"texture_file": p_tex,
			"texture_path": "res://assets/cards/" + p_tex,
			"unlocked_start": is_starter,
			
			"passive_name": pas_name,
			"passive_desc": pas_desc,
			
			"m1_name": m1_data["name"],
			"m1_type": m1_data["type"],
			"m1_dmg": m1_data["dmg"],
			"m1_power": m1_data["dmg"],
			"m1_acc": m1_data.get("accuracy", 100),
			"m1_cost": m1_data["cost"],
			"m1_req": m1_data["req"],
			"m1_boost_cost": m1_data["boost_cost"],
			"m1_boost_dmg": m1_data["boost_dmg"],
			"m1_effect_type": m1_data["effect_type"],
			"m1_effect": m1_data["desc"],
			
			"m2_name": m2_data["name"],
			"m2_type": m2_data["type"],
			"m2_dmg": m2_data["dmg"],
			"m2_power": m2_data["dmg"],
			"m2_acc": m2_data.get("accuracy", 100),
			"m2_cost": m2_data["cost"],
			"m2_req": m2_data["req"],
			"m2_boost_cost": m2_data["boost_cost"],
			"m2_boost_dmg": m2_data["boost_dmg"],
			"m2_effect_type": m2_data["effect_type"],
			"m2_effect": m2_data["desc"]
		}
		
		pokemon_catalog[pkmn_id] = raw_dict
		all_pokemon_ids.append(pkmn_id)
		
	file.close()
	# Si algún Pokémon tiene evolves_from hacia una pre-evolución aún no implementada en pokemon_catalog,
	# tratar su stage jugable como Basic hasta que su pre-evolución tenga estadísticas.
	for id in all_pokemon_ids:
		var entry = pokemon_catalog[id]
		var ef = str(entry.get("evolves_from", "")).strip_edges()
		if ef != "" and get_pokemon_id_by_name(ef) == -1 and str(entry.get("stage", "")).strip_edges().to_lower() == "stage 1":
			entry["stage"] = "Basic"
	# Resolver required_exp automático si algún Pokémon nuevo tiene evolves_to pero required_exp vacío/0
	for id in all_pokemon_ids:
		pokemon_catalog[id]["required_exp"] = get_pokemon_required_exp(id)
	player_unlocked_ids.clear()
	player_friends.clear()
	for id in all_pokemon_ids:
		if pokemon_catalog[id].get("unlocked_start", false):
			player_unlocked_ids.append(id)
	print("Catalog loaded successfully. Total Pokémon: %d | Starting unlocked: %d" % [pokemon_catalog.size(), player_unlocked_ids.size()])

func get_pokemon_data(pkmn_id: int) -> Dictionary:
	return pokemon_catalog.get(pkmn_id, {})

func is_pokemon_unlocked(pkmn_id: int) -> bool:
	return pkmn_id in player_unlocked_ids

func unlock_pokemon(pkmn_id: int) -> void:
	if not (pkmn_id in player_unlocked_ids):
		player_unlocked_ids.append(pkmn_id)
		player_unlocked_ids.sort()
		check_all_achievements()

func unlock_all_pokemon() -> void:
	for id in all_pokemon_ids:
		if not (id in player_unlocked_ids):
			player_unlocked_ids.append(id)
	player_unlocked_ids.sort()
	check_all_achievements()
	print("All cards unlocked. Total: ", player_unlocked_ids.size())

# --- MÉTODOS DEL SISTEMA DE ACHIEVEMENTS / LOGROS ---
func get_distinct_cards_count() -> int:
	return player_unlocked_ids.size()

func get_achievements_list() -> Array[Dictionary]:
	return ACHIEVEMENTS_DEF

func get_achievement_def(ach_id: String) -> Dictionary:
	for ach in ACHIEVEMENTS_DEF:
		if ach.get("id", "") == ach_id:
			return ach
	return {}

func is_achievement_unlocked(ach_id: String) -> bool:
	return ach_id in unlocked_achievements

func get_achievement_progress(ach_id: String) -> Dictionary:
	var ach = get_achievement_def(ach_id)
	if ach.is_empty():
		return {"current": 0, "target": 1, "is_completed": false, "percent": 0.0}
	var target = int(ach.get("target", 1))
	var current = 0
	var a_type = ach.get("type", "")
	if a_type == "distinct_cards":
		current = get_distinct_cards_count()
	elif a_type == "campaign_battles":
		current = stats_campaign_battles
	elif a_type == "campaign_faints":
		current = stats_campaign_faints
	elif a_type == "campaign_items_used":
		current = stats_campaign_items_used
	elif a_type == "stadium_tournaments":
		current = stats_stadium_tournaments_completed
	elif a_type == "campaign_no_item_wins":
		current = stats_campaign_no_item_wins
	elif a_type == "online_tourney_battles":
		current = stats_online_tourney_battles
	elif a_type == "total_battles":
		current = stats_battles_total
	elif a_type == "battles_won":
		current = stats_battles_won
	elif a_type == "super_effective_hits":
		current = stats_super_effective_hits
	elif a_type == "start_adventure":
		current = 1 if (is_achievement_unlocked(ach_id) or profile_is_logged_in or not profile_created_at.is_empty()) else 0
	elif a_type == "pioneer":
		current = 1 if (is_achievement_unlocked(ach_id) or (profile_is_pioneer and is_v1_launch_active())) else 0
	var completed = is_achievement_unlocked(ach_id) or (current >= target)
	var pct = clampf(float(current) / float(max(1, target)), 0.0, 1.0)
	return {
		"current": current,
		"target": target,
		"is_completed": completed,
		"percent": pct
	}

func unlock_achievement(ach_id: String, silent_sync: bool = false, trigger_save: bool = true) -> bool:
	if ach_id in unlocked_achievements:
		return false
	var ach = get_achievement_def(ach_id)
	if ach.is_empty():
		return false
	unlocked_achievements.append(ach_id)
	if not silent_sync and not (ach_id in pending_achievement_notifications):
		pending_achievement_notifications.append(ach_id)
	
	var rew_type = ach.get("reward_type", "")
	var rew_id = ach.get("reward_id", "")
	var rew_amount = int(ach.get("reward_amount", 1))
	
	if rew_type == "item" and rew_id == "exp_share":
		has_unlocked_exp_share = true
		campaign_inventory["exp_share"] = 1
		adventure_inventory["exp_share"] = 1
		chaos_inventory["exp_share"] = 1
	elif not silent_sync:
		if rew_type == "gold":
			add_active_campaign_gold(rew_amount)
		elif rew_type == "diamonds":
			player_diamonds += rew_amount
			diamonds_changed.emit(player_diamonds)
		elif rew_type == "starter_pack":
			player_diamonds += rew_amount
			var rew_gold = int(ach.get("reward_gold", 20))
			if rew_gold > 0:
				add_active_campaign_gold(rew_gold)
			diamonds_changed.emit(player_diamonds)
		elif rew_type == "rare_candies":
			player_rare_candies += rew_amount
			rare_candies_changed.emit(player_rare_candies)
		
	if trigger_save:
		save_profile()
	return true

func check_all_achievements(silent_sync: bool = false, trigger_save: bool = true) -> Array[String]:
	var newly_unlocked: Array[String] = []
	for ach in ACHIEVEMENTS_DEF:
		var ach_id = str(ach.get("id", ""))
		if is_achievement_unlocked(ach_id):
			continue
		var a_type = ach.get("type", "")
		var target = int(ach.get("target", 1))
		var is_met = false
		if a_type == "distinct_cards":
			is_met = (get_distinct_cards_count() >= target)
		elif a_type == "campaign_battles":
			is_met = (stats_campaign_battles >= target)
		elif a_type == "campaign_faints":
			is_met = (stats_campaign_faints >= target)
		elif a_type == "campaign_items_used":
			is_met = (stats_campaign_items_used >= target)
		elif a_type == "stadium_tournaments":
			is_met = (stats_stadium_tournaments_completed >= target)
		elif a_type == "campaign_no_item_wins":
			is_met = (stats_campaign_no_item_wins >= target)
		elif a_type == "online_tourney_battles":
			is_met = (stats_online_tourney_battles >= target)
		elif a_type == "total_battles":
			is_met = (stats_battles_total >= target)
		elif a_type == "battles_won":
			is_met = (stats_battles_won >= target)
		elif a_type == "super_effective_hits":
			is_met = (stats_super_effective_hits >= target)
		elif a_type == "start_adventure":
			is_met = (profile_is_logged_in or not profile_created_at.is_empty())
		elif a_type == "pioneer":
			is_met = (profile_is_pioneer and is_v1_launch_active())
			
		if is_met:
			if unlock_achievement(ach_id, silent_sync, trigger_save):
				newly_unlocked.append(ach_id)
	return newly_unlocked

func ensure_start_adventure_achievement() -> bool:
	var unlocked_any := false
	if not is_achievement_unlocked("start_adventure"):
		if unlock_achievement("start_adventure"):
			unlocked_any = true
	if profile_is_pioneer and is_v1_launch_active() and not is_achievement_unlocked("pioneer_v1"):
		if unlock_achievement("pioneer_v1"):
			unlocked_any = true
	return unlocked_any

func record_campaign_battle_participation() -> void:
	if is_tutorial_mode:
		return
	stats_campaign_battles += 1
	save_profile()
	check_all_achievements()

func record_campaign_pkmn_defeated() -> void:
	if is_tutorial_mode:
		return
	stats_campaign_faints += 1
	save_profile()
	check_all_achievements()

func record_campaign_item_used() -> void:
	if is_tutorial_mode:
		return
	stats_campaign_items_used += 1
	save_profile()
	check_all_achievements()

func record_stadium_tournament_completed() -> void:
	if is_tutorial_mode:
		return
	stats_stadium_tournaments_completed += 1
	save_profile()
	check_all_achievements()

func record_campaign_no_item_win() -> void:
	if is_tutorial_mode:
		return
	stats_campaign_no_item_wins += 1
	save_profile()
	check_all_achievements()

func record_online_tourney_battle() -> void:
	if is_tutorial_mode:
		return
	stats_online_tourney_battles += 1
	save_profile()
	check_all_achievements()

func record_super_effective_hit() -> void:
	if is_tutorial_mode:
		return
	stats_super_effective_hits += 1
	check_all_achievements()

func has_pending_achievement_notifications() -> bool:
	return not pending_achievement_notifications.is_empty()

func pop_pending_achievement_notification() -> Dictionary:
	if pending_achievement_notifications.is_empty():
		return {}
	var ach_id = pending_achievement_notifications.pop_front()
	save_profile()
	return get_achievement_def(ach_id)

func peek_pending_achievement_notification() -> Dictionary:
	if pending_achievement_notifications.is_empty():
		return {}
	return get_achievement_def(pending_achievement_notifications[0])

var achievement_textures_cache: Dictionary = {}

func get_achievement_texture(tier_val: Variant) -> Texture2D:
	var tier_num: int = 1
	if tier_val is int:
		tier_num = tier_val
	elif tier_val is float:
		tier_num = int(tier_val)
	elif tier_val is String:
		var s = str(tier_val).strip_edges().to_upper()
		if s in ["1", "I"]: tier_num = 1
		elif s in ["2", "II"]: tier_num = 2
		elif s in ["3", "III"]: tier_num = 3
		elif s in ["4", "IV"]: tier_num = 4
		elif s in ["5", "V"]: tier_num = 5
		elif s in ["6", "VI"]: tier_num = 6
		elif s in ["7", "VII"]: tier_num = 7
		elif int(tier_val) > 0:
			tier_num = int(tier_val)
	tier_num = clampi(tier_num, 1, 7)
	
	if achievement_textures_cache.has(tier_num):
		return achievement_textures_cache[tier_num]
		
	var roman_map = ["I", "II", "III", "IV", "V", "VI", "VII"]
	var roman = roman_map[tier_num - 1]
	
	var candidates: Array[String] = [
		"res://assets/items/Achievements %s.png" % roman,
		"res://assets/items/achievement_tier_%d.png" % tier_num
	]
	
	for path in candidates:
		if path.begins_with("res://") and ResourceLoader.exists(path):
			var res = load(path)
			if res is Texture2D:
				achievement_textures_cache[tier_num] = res
				return res
		elif FileAccess.file_exists(path):
			var img = Image.load_from_file(path)
			if img:
				var itex = ImageTexture.create_from_image(img)
				achievement_textures_cache[tier_num] = itex
				return itex
	return null

func has_exp_share() -> bool:
	var inv = get_active_campaign_inventory()
	if inv and inv.has("exp_share"):
		return int(inv.get("exp_share", 0)) > 0
	return has_unlocked_exp_share or int(campaign_inventory.get("exp_share", 0)) > 0 or int(adventure_inventory.get("exp_share", 0)) > 0

func get_pokemon_id_by_name(pkmn_name: String) -> int:
	var clean = pkmn_name.strip_edges().to_lower()
	if clean == "":
		return -1
	if clean == "onyx":
		clean = "onix"
	if clean == "gastly":
		clean = "ghastly"
	if clean == "ryhorn":
		clean = "rhyhorn"
	if clean == "diglett":
		clean = "digglet"
	if clean == "electrivire":
		clean = "electivire"
	if clean == "mime jr":
		clean = "mime jr."
	if clean == "mr mime":
		clean = "mr. mime"
	for id in all_pokemon_ids:
		var d = pokemon_catalog.get(id, {})
		if str(d.get("name", "")).strip_edges().to_lower() == clean:
			return int(id)
	return -1

func normalize_stone_type(stone_raw: String) -> String:
	var c = stone_raw.strip_edges().to_lower()
	c = c.replace("stone_", "").replace("_stone", "").replace(" stone", "").strip_edges()
	for st in EVOLUTION_STONE_TYPES:
		if st.to_lower() == c:
			return st
	if c == "electric":
		return "Thunder"
	elif c == "grass":
		return "Leaf"
	elif c == "psychic":
		return "Psyche"
	elif c == "dark":
		return "Night"
	elif c == "fighting":
		return "Punch"
	elif c == "normal":
		return "Heart"
	return stone_raw.strip_edges().capitalize() if stone_raw.strip_edges() != "" else "Heart"

func get_stone_inventory_key(stone_type: String) -> String:
	return "stone_" + normalize_stone_type(stone_type).to_lower()

func get_stone_display_name(stone_type: String) -> String:
	var norm = normalize_stone_type(stone_type)
	return "%s Stone" % norm

func get_required_stone_count_for_stage(from_stage: String, to_stage: String = "") -> int:
	var fs = from_stage.strip_edges().to_lower()
	var ts = to_stage.strip_edges().to_lower()
	if fs == "stage 1" or ts == "stage 2":
		return 2
	return 1

func get_evolution_options(pkmn_id: int, only_implemented: bool = true) -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	if not pokemon_catalog.has(pkmn_id):
		return options
	var d = pokemon_catalog[pkmn_id]
	var evo_raw = str(d.get("evolves_to", "")).strip_edges()
	if evo_raw == "":
		return options
	var stone_raw = str(d.get("required_stone", "")).strip_edges()
	var evo_parts = evo_raw.split(",")
	var stone_parts = stone_raw.split(",") if stone_raw != "" else PackedStringArray()
	var from_stage = str(d.get("stage", "Basic")).strip_edges()
	var req_exp = get_pokemon_required_exp(pkmn_id)

	for i in range(evo_parts.size()):
		var t_name = evo_parts[i].strip_edges()
		if t_name == "":
			continue
		var s_part = "Heart"
		if i < stone_parts.size() and stone_parts[i].strip_edges() != "":
			s_part = stone_parts[i].strip_edges()
		elif stone_parts.size() > 0 and stone_parts[0].strip_edges() != "":
			s_part = stone_parts[0].strip_edges()
		var s_type = normalize_stone_type(s_part)
		var t_id = get_pokemon_id_by_name(t_name)
		if only_implemented and t_id == -1:
			continue
		var t_data = pokemon_catalog.get(t_id, {}) if t_id != -1 else {}
		var to_stage = str(t_data.get("stage", "Stage 2" if from_stage.to_lower() == "stage 1" else "Stage 1"))
		var s_count = get_required_stone_count_for_stage(from_stage, to_stage)
		var s_key = get_stone_inventory_key(s_type)
		var unlocked = is_pokemon_unlocked(t_id) if t_id != -1 else false
		options.append({
			"from_id": pkmn_id,
			"from_name": str(d.get("name", "")),
			"from_stage": from_stage,
			"to_id": t_id,
			"to_name": str(t_data.get("name", t_name)),
			"to_stage": to_stage,
			"stone_type": s_type,
			"stone_key": s_key,
			"stone_name": get_stone_display_name(s_type),
			"stone_count": s_count,
			"required_exp": req_exp,
			"is_unlocked": unlocked,
			"is_implemented": (t_id != -1)
		})
	return options

func get_evolution_target_id(current_id: int) -> int:
	if not pokemon_catalog.has(current_id):
		return -1
	var d = pokemon_catalog[current_id]
	var evo_name = str(d.get("evolves_to", "")).strip_edges()
	if evo_name == "":
		return -1
	if "," in evo_name:
		var parts = evo_name.split(",")
		var first_valid = -1
		for part in parts:
			var tid = get_pokemon_id_by_name(part.strip_edges())
			if tid != -1:
				if first_valid == -1:
					first_valid = tid
				if is_pokemon_unlocked(tid):
					return tid
		return first_valid
	return get_pokemon_id_by_name(evo_name)

# --- EVOLUTION-PATH TARGET SELECTION (CHOOSE HIGHEST UNLOCKED FORM -> STARTS BASIC LOCKED TO PATH) ---
func get_evolution_path_from_root(target_id: int) -> Array[int]:
	var path: Array[int] = []
	if not pokemon_catalog.has(target_id):
		return path
	var visited := {}
	var cur := target_id
	while cur != -1 and pokemon_catalog.has(cur) and not visited.has(cur):
		visited[cur] = true
		path.push_front(cur)
		var ev_from = str(pokemon_catalog[cur].get("evolves_from", "")).strip_edges()
		if ev_from == "":
			break
		var prev_id = get_pokemon_id_by_name(ev_from)
		if prev_id == -1:
			break
		cur = prev_id
	return path

func is_valid_evolution_mode_target(target_id: int, exclude_legendary: bool = true, require_coop_valid: bool = false) -> bool:
	if not pokemon_catalog.has(target_id) or not is_pokemon_unlocked(target_id):
		return false
	if target_id in ALL_BOSS_IDS or target_id in [CRYSTAL_ONIX_ID, RED_GYARADOS_CARD_ID, RED_GYARADOS_BOSS_ID]:
		return false
	var path = get_evolution_path_from_root(target_id)
	if path.is_empty():
		return false
	var root_id = path[0]
	if root_id in ALL_BOSS_IDS or root_id in [CRYSTAL_ONIX_ID, RED_GYARADOS_CARD_ID, RED_GYARADOS_BOSS_ID]:
		return false
	var root_d = pokemon_catalog.get(root_id, {})
	var r_st = str(root_d.get("stage", "Basic")).strip_edges().to_lower()
	if r_st != "basic":
		return false
	var r_rar = str(root_d.get("rarity", "Common")).strip_edges().to_lower()
	var is_root_leg = (r_rar in ["legendary", "legendaria", "legendario", "ur", "ultra rare", "boss", "special"]) or (r_st in ["legendary", "boss", "special"])
	if exclude_legendary and is_root_leg:
		return false
	if require_coop_valid and not is_valid_tournament_rival_id(root_id, true):
		return false
	# Every step from Basic root up to target_id must be unlocked so evolution along the path is always valid
	for step_id in path:
		if not is_pokemon_unlocked(step_id):
			return false
	return true

func get_evolution_mode_selectable_ids(exclude_legendary: bool = true, require_coop_valid: bool = false) -> Array[int]:
	var out: Array[int] = []
	var seen_out := {}
	for raw_id in pokemon_catalog.keys():
		var rid: int = int(raw_id)
		if not is_pokemon_unlocked(rid):
			continue
		if rid in ALL_BOSS_IDS or rid in [CRYSTAL_ONIX_ID, RED_GYARADOS_CARD_ID, RED_GYARADOS_BOSS_ID]:
			continue
		var d = pokemon_catalog[rid]
		var st = str(d.get("stage", "Basic")).strip_edges().to_lower()
		var ev_from = str(d.get("evolves_from", "")).strip_edges()
		if st != "basic" or ev_from != "":
			continue
		var rar = str(d.get("rarity", "Common")).strip_edges().to_lower()
		var is_leg = (rar in ["legendary", "legendaria", "legendario", "ur", "ultra rare", "boss", "special"]) or (st in ["legendary", "boss", "special"])
		if exclude_legendary and is_leg:
			continue
		if require_coop_valid and not is_valid_tournament_rival_id(rid, true):
			continue
		# DFS from this Basic root through unlocked evolutions to find highest unlocked form of each branch
		var stack: Array[int] = [rid]
		var visited := {}
		while not stack.is_empty():
			var cur = stack.pop_back()
			if visited.has(cur):
				continue
			visited[cur] = true
			var opts = get_evolution_options(cur, true)
			var unlocked_children: Array[int] = []
			for opt in opts:
				var tid = int(opt.get("to_id", -1))
				if tid != -1 and tid != cur and is_pokemon_unlocked(tid):
					if tid in ALL_BOSS_IDS or tid in [CRYSTAL_ONIX_ID, RED_GYARADOS_CARD_ID, RED_GYARADOS_BOSS_ID]:
						continue
					unlocked_children.append(tid)
			if unlocked_children.is_empty():
				if not seen_out.has(cur):
					seen_out[cur] = true
					out.append(cur)
			else:
				for cid_child in unlocked_children:
					stack.append(cid_child)
	return out

func get_evolution_options_for_team_member(p: Dictionary) -> Array[Dictionary]:
	var cid = int(p.get("id", -1))
	if cid == -1 or not pokemon_catalog.has(cid):
		return []
	var all_opts = get_evolution_options(cid, true)
	if all_opts.is_empty():
		return []
	var target_id = int(p.get("target_evo_id", -1))
	if target_id != -1:
		if cid == target_id:
			return []
		var next_id = -1
		var raw_path = p.get("evo_path", [])
		var path: Array[int] = []
		if raw_path is Array:
			for step in raw_path:
				path.append(int(step))
		if path.is_empty() or not (cid in path) or path[path.size() - 1] != target_id:
			path = get_evolution_path_from_root(target_id)
		var pos = path.find(cid)
		if pos >= 0 and pos + 1 < path.size():
			next_id = path[pos + 1]
		if next_id == -1:
			return []
		for opt in all_opts:
			if int(opt.get("to_id", -1)) == next_id:
				return [opt]
		return []
	# Legacy save fallback (no target_evo_id saved): pick single deterministic unlocked option (no branching UI in camp)
	for opt in all_opts:
		if bool(opt.get("is_unlocked", false)):
			return [opt]
	return [all_opts[0]]

func get_required_exp_for_team_member(p: Dictionary) -> int:
	var cid = int(p.get("id", -1))
	if cid == -1:
		return 0
	var target_id = int(p.get("target_evo_id", -1))
	if target_id != -1 and cid == target_id:
		return 0
	var opts = get_evolution_options_for_team_member(p)
	if opts.is_empty():
		return 0
	return get_pokemon_required_exp(cid)

func get_target_evo_display_name(p: Dictionary) -> String:
	var target_id = int(p.get("target_evo_id", -1))
	if target_id == -1 or target_id == int(p.get("id", -1)):
		return ""
	return str(pokemon_catalog.get(target_id, {}).get("name", ""))

func get_pokemon_required_exp(pkmn_id: int) -> int:
	if not pokemon_catalog.has(pkmn_id):
		return 0
	var d = pokemon_catalog[pkmn_id]
	var evo_name = str(d.get("evolves_to", "")).strip_edges()
	if evo_name == "":
		return 0
	var csv_req = int(d.get("required_exp", 0))
	if csv_req > 0:
		return csv_req
	var st = str(d.get("stage", "Basic")).strip_edges().to_lower()
	if st == "basic":
		var target1_id = get_evolution_target_id(pkmn_id)
		var target2_id = get_evolution_target_id(target1_id) if target1_id != -1 else -1
		return 35 if target2_id != -1 else 80
	elif st == "stage 1":
		return 120
	return 0

# Obtiene el estado de evolución de un Pokémon según las cartas que posee el jugador en su colección
func get_pokemon_evolution_chain_status(pkmn_id: int) -> Dictionary:
	if not pokemon_catalog.has(pkmn_id):
		return {
			"has_evolution": false,
			"status": "NONE",
			"text_badge": "— No Evo",
			"icon": "—",
			"color_hex": "#78909C",
			"tooltip": "No evolution data available.",
			"sort_rank": 4
		}

	# If an evolved target form is displayed in evolution-mode Team Select, show which Basic it starts as!
	var evo_path = get_evolution_path_from_root(pkmn_id)
	if evo_path.size() >= 2 and evo_path[0] != pkmn_id:
		var root_id = evo_path[0]
		var root_name = str(pokemon_catalog.get(root_id, {}).get("name", "Basic"))
		var target_name = str(pokemon_catalog.get(pkmn_id, {}).get("name", "PKMN"))
		var is_s2 = (evo_path.size() >= 3)
		var path_names: Array[String] = []
		for sid in evo_path:
			path_names.append(str(pokemon_catalog.get(sid, {}).get("name", "PKMN")))
		return {
			"has_evolution": true,
			"status": "FULL" if is_s2 else "STAGE1_ONLY",
			"target1_id": evo_path[1],
			"target1_name": str(pokemon_catalog.get(evo_path[1], {}).get("name", "Stage 1")),
			"target1_unlocked": true,
			"has_stage2": is_s2,
			"target2_id": evo_path[2] if is_s2 else -1,
			"target2_name": target_name if is_s2 else "",
			"target2_unlocked": is_s2,
			"text_badge": "🥚 %s ➜" % root_name,
			"icon": "⏫" if is_s2 else "⬆️",
			"color_hex": "#69F0AE" if is_s2 else "#4DD0E1",
			"tooltip": tr_text(
				"Starts as %s and evolves along: %s",
				"Inicia como %s y evoluciona en ruta: %s"
			) % [root_name, " ➜ ".join(path_names)],
			"sort_rank": 1 if is_s2 else 2
		}
		
	var target1_id = get_evolution_target_id(pkmn_id)
	if target1_id == -1:
		return {
			"has_evolution": false,
			"status": "NONE",
			"text_badge": "— No Evo",
			"icon": "—",
			"color_hex": "#78909C",
			"tooltip": "Basic Pokémon with no evolution line.",
			"sort_rank": 4
		}
		
	var t1_data = pokemon_catalog.get(target1_id, {})
	var t1_name = str(t1_data.get("name", "Stage 1"))
	var t1_unlocked = is_pokemon_unlocked(target1_id)
	
	var target2_id = get_evolution_target_id(target1_id)
	var has_stage2 = (target2_id != -1)
	var t2_name = ""
	var t2_unlocked = false
	if has_stage2:
		var t2_data = pokemon_catalog.get(target2_id, {})
		t2_name = str(t2_data.get("name", "Stage 2"))
		t2_unlocked = is_pokemon_unlocked(target2_id)
		
	if has_stage2:
		if t1_unlocked and t2_unlocked:
			return {
				"has_evolution": true,
				"status": "FULL",
				"target1_id": target1_id,
				"target1_name": t1_name,
				"target1_unlocked": true,
				"has_stage2": true,
				"target2_id": target2_id,
				"target2_name": t2_name,
				"target2_unlocked": true,
				"text_badge": "⏫ S1+S2 ✓",
				"icon": "⏫",
				"color_hex": "#69F0AE",
				"tooltip": "Evolution line fully unlocked!\nEvolves into %s and %s." % [t1_name, t2_name],
				"sort_rank": 1
			}
		elif t1_unlocked:
			return {
				"has_evolution": true,
				"status": "STAGE1_ONLY",
				"target1_id": target1_id,
				"target1_name": t1_name,
				"target1_unlocked": true,
				"has_stage2": true,
				"target2_id": target2_id,
				"target2_name": t2_name,
				"target2_unlocked": false,
				"text_badge": "⏫ S1 ✓",
				"icon": "⏫",
				"color_hex": "#4DD0E1",
				"tooltip": "Evolves into %s (Owned).\nNote: %s is not yet unlocked in your collection." % [t1_name, t2_name],
				"sort_rank": 2
			}
		else:
			return {
				"has_evolution": true,
				"status": "LOCKED",
				"target1_id": target1_id,
				"target1_name": t1_name,
				"target1_unlocked": false,
				"has_stage2": true,
				"target2_id": target2_id,
				"target2_name": t2_name,
				"target2_unlocked": t2_unlocked,
				"text_badge": "🔒 Needs S1",
				"icon": "🔒",
				"color_hex": "#FFB74D",
				"tooltip": "Cannot evolve in tournament: %s card is missing from your collection!" % t1_name,
				"sort_rank": 3
			}
	else:
		# Only 1 evolution stage (Basic -> Stage 1)
		if t1_unlocked:
			return {
				"has_evolution": true,
				"status": "STAGE1_ONLY",
				"target1_id": target1_id,
				"target1_name": t1_name,
				"target1_unlocked": true,
				"has_stage2": false,
				"target2_id": -1,
				"target2_name": "",
				"target2_unlocked": false,
				"text_badge": "⏫ S1 ✓",
				"icon": "⏫",
				"color_hex": "#69F0AE",
				"tooltip": "Ready to evolve into %s!" % t1_name,
				"sort_rank": 2
			}
		else:
			return {
				"has_evolution": true,
				"status": "LOCKED",
				"target1_id": target1_id,
				"target1_name": t1_name,
				"target1_unlocked": false,
				"has_stage2": false,
				"target2_id": -1,
				"target2_name": "",
				"target2_unlocked": false,
				"text_badge": "🔒 Needs S1",
				"icon": "🔒",
				"color_hex": "#FFB74D",
				"tooltip": "Cannot evolve in tournament: %s card is missing from your collection!" % t1_name,
				"sort_rank": 3
			}

func get_root_pokemon_id(pkmn_id: int) -> int:
	if not pokemon_catalog.has(pkmn_id):
		return pkmn_id
	var cur_id = pkmn_id
	var visited: Array[int] = [cur_id]
	while true:
		var d = pokemon_catalog.get(cur_id, {})
		var ef = str(d.get("evolves_from", "")).strip_edges()
		if ef == "":
			break
		var pre_id = get_pokemon_id_by_name(ef)
		if pre_id == -1 or pre_id in visited:
			break
		visited.append(pre_id)
		cur_id = pre_id
	return cur_id

func _build_evolution_tree_node(node_id: int, current_view_id: int, visited_ids: Array[int] = []) -> Dictionary:
	if not pokemon_catalog.has(node_id):
		return {}
	var d = pokemon_catalog[node_id]
	var node = {
		"id": node_id,
		"name": str(d.get("name", "")),
		"stage": str(d.get("stage", "Basic")),
		"texture_path": str(d.get("texture_path", "")),
		"texture_file": str(d.get("texture_file", "")),
		"is_unlocked": is_pokemon_unlocked(node_id),
		"is_current": (node_id == current_view_id),
		"children": []
	}
	var new_visited = visited_ids.duplicate()
	new_visited.append(node_id)
	
	var evo_options = get_evolution_options(node_id, false)
	for opt in evo_options:
		var to_id = opt.get("to_id", -1)
		var to_name = opt.get("to_name", "")
		if to_id != -1 and to_id in new_visited:
			continue
		
		var child_dict: Dictionary = {}
		if to_id != -1 and pokemon_catalog.has(to_id):
			child_dict = _build_evolution_tree_node(to_id, current_view_id, new_visited)
		else:
			child_dict = {
				"id": -1,
				"name": to_name,
				"stage": opt.get("to_stage", "Stage 1"),
				"texture_path": "",
				"texture_file": "",
				"is_unlocked": false,
				"is_current": false,
				"children": []
			}
		child_dict["req_exp"] = opt.get("required_exp", 0)
		child_dict["stone_type"] = opt.get("stone_type", "Heart")
		child_dict["stone_name"] = opt.get("stone_name", "Heart Stone")
		child_dict["stone_count"] = opt.get("stone_count", 1)
		child_dict["stone_key"] = opt.get("stone_key", "Heart")
		node["children"].append(child_dict)
		
	return node

func get_full_evolution_chain(pkmn_id: int) -> Dictionary:
	if not pokemon_catalog.has(pkmn_id):
		return {"has_line": false, "root": {}, "target_id": pkmn_id}
	var root_id = get_root_pokemon_id(pkmn_id)
	var root_node = _build_evolution_tree_node(root_id, pkmn_id)
	var has_line = (root_node.get("children", []).size() > 0) or (root_id != pkmn_id)
	return {
		"has_line": has_line,
		"root": root_node,
		"target_id": pkmn_id
	}

func build_evolution_chain_view(pkmn_id: int, on_pokemon_selected: Callable = Callable()) -> Control:
	var chain_data = get_full_evolution_chain(pkmn_id)
	var is_es = (settings_language == "es")
	
	var outer = PanelContainer.new()
	var outer_sb = StyleBoxFlat.new()
	outer_sb.bg_color = Color(0.08, 0.11, 0.17, 0.95)
	outer_sb.border_color = Color(0.22, 0.38, 0.58, 0.7)
	outer_sb.set_border_width_all(1)
	outer_sb.set_corner_radius_all(8)
	outer.add_theme_stylebox_override("panel", outer_sb)
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 10)
	outer.add_child(margin)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	margin.add_child(vbox)
	
	# Header
	var title = Label.new()
	title.text = "🧬 CADENA EVOLUTIVA" if is_es else "🧬 EVOLUTION CHAIN"
	title.add_theme_font_size_override("font_size", 12)
	title.add_theme_color_override("font_color", Color(0.35, 0.85, 1.0))
	vbox.add_child(title)
	
	if not chain_data.get("has_line", false):
		var no_evo_lbl = Label.new()
		no_evo_lbl.text = "🌟 Pokémon de fase única • No tiene evoluciones conocidas." if is_es else "🌟 Single Stage Pokémon • Does not evolve."
		no_evo_lbl.add_theme_font_size_override("font_size", 10)
		no_evo_lbl.add_theme_color_override("font_color", Color(0.7, 0.75, 0.85))
		vbox.add_child(no_evo_lbl)
		return outer
		
	var subtitle = Label.new()
	subtitle.text = "Fases, requisitos de EXP/Piedras y estado en colección:" if is_es else "Stages, EXP/Stone requirements & collection status:"
	subtitle.add_theme_font_size_override("font_size", 9)
	subtitle.add_theme_color_override("font_color", Color(0.65, 0.7, 0.8))
	vbox.add_child(subtitle)
	
	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 135)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	vbox.add_child(scroll)
	
	var root_node = chain_data.get("root", {})
	var tree_ui = _build_evolution_node_ui(root_node, on_pokemon_selected, is_es)
	scroll.add_child(tree_ui)
	
	return outer

func _build_evolution_node_ui(node_dict: Dictionary, on_pokemon_selected: Callable, is_es: bool) -> Control:
	var is_current = node_dict.get("is_current", false)
	var is_unlocked = node_dict.get("is_unlocked", false)
	var pkmn_name = str(node_dict.get("name", "???"))
	var stage_name = str(node_dict.get("stage", "Basic"))
	var pid = int(node_dict.get("id", -1))
	
	# Node Card Container (Button for interactivity)
	var btn = Button.new()
	btn.custom_minimum_size = Vector2(96, 126)
	btn.focus_mode = Control.FOCUS_NONE
	
	var sb = StyleBoxFlat.new()
	if is_current:
		sb.bg_color = Color(0.16, 0.22, 0.32, 0.98)
		sb.border_color = Color(1.0, 0.85, 0.2, 0.95)
		sb.set_border_width_all(2)
	elif is_unlocked:
		sb.bg_color = Color(0.10, 0.14, 0.20, 0.92)
		sb.border_color = Color(0.25, 0.45, 0.65, 0.65)
		sb.set_border_width_all(1)
	else:
		sb.bg_color = Color(0.08, 0.09, 0.12, 0.85)
		sb.border_color = Color(0.35, 0.3, 0.35, 0.5)
		sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	btn.add_theme_stylebox_override("normal", sb)
	
	var sb_hover = sb.duplicate()
	sb_hover.bg_color = sb_hover.bg_color.lightened(0.1)
	btn.add_theme_stylebox_override("hover", sb_hover)
	btn.add_theme_stylebox_override("pressed", sb)
	
	if on_pokemon_selected.is_valid() and pid != -1:
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.pressed.connect(func(): on_pokemon_selected.call(pid))
	
	var card_margin = MarginContainer.new()
	card_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	card_margin.add_theme_constant_override("margin_left", 4)
	card_margin.add_theme_constant_override("margin_right", 4)
	card_margin.add_theme_constant_override("margin_top", 4)
	card_margin.add_theme_constant_override("margin_bottom", 4)
	btn.add_child(card_margin)
	
	var card_vbox = VBoxContainer.new()
	card_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_vbox.add_theme_constant_override("separation", 2)
	card_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	card_margin.add_child(card_vbox)
	
	# 1. Badge Top
	var badge = Label.new()
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.add_theme_font_size_override("font_size", 8)
	if is_current:
		badge.text = "⭐ ACTUAL" if is_es else "⭐ CURRENT"
		badge.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	elif is_unlocked:
		badge.text = "✓ OBTENIDA" if is_es else "✓ OWNED"
		badge.add_theme_color_override("font_color", Color(0.4, 0.9, 0.5))
	else:
		badge.text = "🔒 BLOQUEADA" if is_es else "🔒 LOCKED"
		badge.add_theme_color_override("font_color", Color(0.95, 0.45, 0.45))
	card_vbox.add_child(badge)
	
	# 2. Sprite Thumbnail
	var sprite_rect = TextureRect.new()
	sprite_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sprite_rect.custom_minimum_size = Vector2(48, 48)
	sprite_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sprite_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex = get_pokemon_texture(node_dict.get("texture_path", ""))
	if not tex:
		tex = get_pokemon_texture(node_dict.get("texture_file", ""))
	if tex:
		sprite_rect.texture = tex
	if not is_unlocked and not is_current:
		sprite_rect.modulate = Color(0.18, 0.18, 0.22, 0.85)
	card_vbox.add_child(sprite_rect)
	
	# 3. Name
	var name_lbl = Label.new()
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_lbl.text = pkmn_name
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.add_theme_font_size_override("font_size", 9)
	if is_current:
		name_lbl.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4))
	elif is_unlocked:
		name_lbl.add_theme_color_override("font_color", Color.WHITE)
	else:
		name_lbl.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	card_vbox.add_child(name_lbl)
	
	# 4. Stage & Sub-notice
	var stage_lbl = Label.new()
	stage_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage_lbl.add_theme_font_size_override("font_size", 8)
	if not is_unlocked and not is_current:
		stage_lbl.text = "%s\n(%s)" % [stage_name, "No en Colección" if is_es else "Not in Collection"]
		stage_lbl.add_theme_color_override("font_color", Color(0.9, 0.5, 0.5))
	else:
		stage_lbl.text = stage_name
		stage_lbl.add_theme_color_override("font_color", Color(0.5, 0.8, 1.0))
	card_vbox.add_child(stage_lbl)
	
	var children = node_dict.get("children", [])
	if children.is_empty():
		return btn
		
	# HBox that contains this node and all of its branches
	var branch_hbox = HBoxContainer.new()
	branch_hbox.add_theme_constant_override("separation", 6)
	branch_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	branch_hbox.add_child(btn)
	
	var children_vbox = VBoxContainer.new()
	children_vbox.add_theme_constant_override("separation", 8)
	children_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	branch_hbox.add_child(children_vbox)
	
	for child in children:
		var edge_hbox = HBoxContainer.new()
		edge_hbox.add_theme_constant_override("separation", 6)
		edge_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		
		# Arrow & Requirement Container
		var arrow_vbox = VBoxContainer.new()
		arrow_vbox.custom_minimum_size = Vector2(74, 0)
		arrow_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		arrow_vbox.add_theme_constant_override("separation", 1)
		
		var arrow_lbl = Label.new()
		arrow_lbl.text = "➔"
		arrow_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		arrow_lbl.add_theme_font_size_override("font_size", 16)
		arrow_lbl.add_theme_color_override("font_color", Color(0.4, 0.8, 1.0))
		arrow_vbox.add_child(arrow_lbl)
		
		var req_exp = int(child.get("req_exp", 0))
		if req_exp > 0:
			var exp_lbl = Label.new()
			exp_lbl.text = "%d EXP" % req_exp
			exp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			exp_lbl.add_theme_font_size_override("font_size", 8)
			exp_lbl.add_theme_color_override("font_color", Color(0.95, 0.8, 0.3))
			arrow_vbox.add_child(exp_lbl)
			
		var st_name = str(child.get("stone_name", "")).strip_edges()
		var st_type = str(child.get("stone_type", "")).strip_edges()
		var st_count = int(child.get("stone_count", 1))
		if st_name != "" and st_name.to_lower() != "none":
			var stone_row = HBoxContainer.new()
			stone_row.alignment = BoxContainer.ALIGNMENT_CENTER
			stone_row.add_theme_constant_override("separation", 2)
			
			var st_tex = get_item_texture(st_type)
			if st_tex:
				var st_icon = TextureRect.new()
				st_icon.custom_minimum_size = Vector2(14, 14)
				st_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				st_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				st_icon.texture = st_tex
				stone_row.add_child(st_icon)
				
			var st_lbl = Label.new()
			st_lbl.text = "%dx %s" % [st_count, get_stone_display_name(st_type)]
			st_lbl.add_theme_font_size_override("font_size", 8)
			st_lbl.add_theme_color_override("font_color", Color(0.5, 0.9, 0.6))
			stone_row.add_child(st_lbl)
			arrow_vbox.add_child(stone_row)
			
		edge_hbox.add_child(arrow_vbox)
		
		var child_sub_ui = _build_evolution_node_ui(child, on_pokemon_selected, is_es)
		edge_hbox.add_child(child_sub_ui)
		children_vbox.add_child(edge_hbox)
		
	return branch_hbox

const MAX_CARD_LEVEL: int = 10
const MAX_LEGENDARY_CARD_LEVEL: int = 5
const LEVEL_UP_COPY_REQUIRED_AT: Array[int] = [3, 6, 9] # Requires 1 extra copy at Lv 3->4, 6->7, 9->10 (Legendaries max at Lv 5 -> only 1 copy at 3->4)
const MINT_COST_GOLD: int = 500
const DIAMOND_GOLD_PACKS: Array[Dictionary] = [
	{"id": "gold_small",  "gold": 230,  "diamonds": 10,  "bonus_en": "",          "bonus_es": ""},
	{"id": "gold_medium", "gold": 1200, "diamonds": 50,  "bonus_en": "+4% Bonus", "bonus_es": "+4% Extra"},
	{"id": "gold_large",  "gold": 2500, "diamonds": 100, "bonus_en": "+9% Best!", "bonus_es": "+9% ¡Mejor!"}
]
const CAPTURE_MAX_ATTEMPTS: int = 3
const POKEBALL_TIERS: Array[Dictionary] = [
	{"id": "pokeball",  "name_en": "Poké Ball",  "name_es": "Poké Ball",  "icon": "🔴", "cost": 3,  "mult": 1.0, "col": Color("#DC2626"), "brd": Color("#FCA5A5")},
	{"id": "greatball", "name_en": "Great Ball", "name_es": "Great Ball", "icon": "🔵", "cost": 7,  "mult": 1.7, "col": Color("#2563EB"), "brd": Color("#93C5FD")},
	{"id": "ultraball", "name_en": "Ultra Ball", "name_es": "Ultra Ball", "icon": "🟡", "cost": 15, "mult": 2.5, "col": Color("#CA8A04"), "brd": Color("#FDE047")}
]

func get_capture_base_rate(rarity_str: String) -> float:
	var r = rarity_str.strip_edges().to_lower()
	if r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]:
		return 0.10
	elif r in ["epic", "epica", "epico", "sr", "super rare"]:
		return 0.18
	elif r in ["rare", "rara", "raro", "r"]:
		return 0.30
	elif r in ["uncommon", "poco común", "poco comun"]:
		return 0.50
	return 0.60

func get_pokeball_tier(ball_id: String) -> Dictionary:
	for b in POKEBALL_TIERS:
		if str(b["id"]) == ball_id:
			return b
	return POKEBALL_TIERS[0]

func compute_capture_chance(rarity_str: String, ball_id: String, timing_bonus: float = 0.0) -> float:
	var b = get_pokeball_tier(ball_id)
	var base_r = get_capture_base_rate(rarity_str)
	var mult = float(b.get("mult", 1.0))
	return clampf(base_r * mult * (1.0 + maxf(0.0, timing_bonus)), 0.05, 0.98)

const LEVEL_UP_GOLD_COSTS: Array[int] = [
	0,     # Lv 0 (unused)
	100,   # Lv 1 -> 2
	200,   # Lv 2 -> 3
	350,   # Lv 3 -> 4
	550,   # Lv 4 -> 5
	800,   # Lv 5 -> 6
	1100,  # Lv 6 -> 7
	1500,  # Lv 7 -> 8
	2000,  # Lv 8 -> 9
	2600   # Lv 9 -> 10
]

const NATURES: Dictionary = {
	"neutral": {
		"key": "neutral",
		"name_en": "Hardy",
		"name_es": "Neutra",
		"increased": "",
		"decreased": "",
		"desc_en": "Neutral nature. Balanced growth with no stat modifiers.",
		"desc_es": "Naturaleza neutra. Crecimiento equilibrado sin modificaciones."
	},
	"adamant": {
		"key": "adamant",
		"name_en": "Adamant",
		"name_es": "Firme",
		"increased": "attack",
		"decreased": "defense",
		"desc_en": "+10% ATK, -10% DEF. Prioritizes Attack growth on level-up.",
		"desc_es": "+10% ATK, -10% DEF. Prioriza el aumento de Ataque al subir nivel."
	},
	"brave": {
		"key": "brave",
		"name_en": "Brave",
		"name_es": "Audaz",
		"increased": "attack",
		"decreased": "speed",
		"desc_en": "+10% ATK, -10% SPD. Prioritizes Attack growth on level-up.",
		"desc_es": "+10% ATK, -10% SPD. Prioriza el aumento de Ataque al subir nivel."
	},
	"naughty": {
		"key": "naughty",
		"name_en": "Naughty",
		"name_es": "Pícara",
		"increased": "attack",
		"decreased": "hp",
		"desc_en": "+10% ATK, -10% HP. Prioritizes Attack growth on level-up.",
		"desc_es": "+10% ATK, -10% HP. Prioriza el aumento de Ataque al subir nivel."
	},
	"bold": {
		"key": "bold",
		"name_en": "Bold",
		"name_es": "Osada",
		"increased": "defense",
		"decreased": "attack",
		"desc_en": "+10% DEF, -10% ATK. Prioritizes Defense growth on level-up.",
		"desc_es": "+10% DEF, -10% ATK. Prioriza el aumento de Defensa al subir nivel."
	},
	"relaxed": {
		"key": "relaxed",
		"name_en": "Relaxed",
		"name_es": "Plácida",
		"increased": "defense",
		"decreased": "speed",
		"desc_en": "+10% DEF, -10% SPD. Prioritizes Defense growth on level-up.",
		"desc_es": "+10% DEF, -10% SPD. Prioriza el aumento de Defensa al subir nivel."
	},
	"impish": {
		"key": "impish",
		"name_en": "Impish",
		"name_es": "Agitada",
		"increased": "defense",
		"decreased": "hp",
		"desc_en": "+10% DEF, -10% HP. Prioritizes Defense growth on level-up.",
		"desc_es": "+10% DEF, -10% HP. Prioriza el aumento de Defensa al subir nivel."
	},
	"jolly": {
		"key": "jolly",
		"name_en": "Jolly",
		"name_es": "Alegre",
		"increased": "speed",
		"decreased": "attack",
		"desc_en": "+10% SPD, -10% ATK. Prioritizes Speed growth on level-up.",
		"desc_es": "+10% SPD, -10% ATK. Prioriza el aumento de Velocidad al subir nivel."
	},
	"timid": {
		"key": "timid",
		"name_en": "Timid",
		"name_es": "Miedosa",
		"increased": "speed",
		"decreased": "defense",
		"desc_en": "+10% SPD, -10% DEF. Prioritizes Speed growth on level-up.",
		"desc_es": "+10% SPD, -10% DEF. Prioriza el aumento de Velocidad al subir nivel."
	},
	"naive": {
		"key": "naive",
		"name_en": "Naive",
		"name_es": "Ingenua",
		"increased": "speed",
		"decreased": "hp",
		"desc_en": "+10% SPD, -10% HP. Prioritizes Speed growth on level-up.",
		"desc_es": "+10% SPD, -10% HP. Prioriza el aumento de Velocidad al subir nivel."
	},
	"calm": {
		"key": "calm",
		"name_en": "Calm",
		"name_es": "Serena",
		"increased": "hp",
		"decreased": "attack",
		"desc_en": "+10% HP, -10% ATK. Prioritizes HP growth on level-up.",
		"desc_es": "+10% HP, -10% ATK. Prioriza el aumento de HP al subir nivel."
	},
	"gentle": {
		"key": "gentle",
		"name_en": "Gentle",
		"name_es": "Amable",
		"increased": "hp",
		"decreased": "defense",
		"desc_en": "+10% HP, -10% DEF. Prioritizes HP growth on level-up.",
		"desc_es": "+10% HP, -10% DEF. Prioriza el aumento de HP al subir nivel."
	},
	"careful": {
		"key": "careful",
		"name_en": "Careful",
		"name_es": "Cauta",
		"increased": "hp",
		"decreased": "speed",
		"desc_en": "+10% HP, -10% SPD. Prioritizes HP growth on level-up.",
		"desc_es": "+10% HP, -10% SPD. Prioriza el aumento de HP al subir nivel."
	}
}

func get_nature_data(nature_key: String) -> Dictionary:
	var clean = nature_key.strip_edges().to_lower()
	if NATURES.has(clean):
		return NATURES[clean]
	return NATURES["neutral"]

func get_nature_display_name(nature_key: String) -> String:
	var nd = get_nature_data(nature_key)
	var is_es = (settings_language == "es")
	return str(nd.get("name_es" if is_es else "name_en", "Neutra" if is_es else "Hardy"))

func get_nature_summary(nature_key: String) -> String:
	var nd = get_nature_data(nature_key)
	var inc = str(nd.get("increased", "")).to_upper()
	var dec = str(nd.get("decreased", "")).to_upper()
	if inc == "" or dec == "":
		return "Neutra / Balanced" if settings_language == "es" else "Neutral / Balanced"
	return "+10% " + inc + ", -10% " + dec

func is_legendary_card(pkmn_id: int) -> bool:
	if pkmn_id in ALL_BOSS_IDS:
		return true
	if not pokemon_catalog.has(pkmn_id):
		return false
	var d = pokemon_catalog[pkmn_id]
	var r_low = str(d.get("rarity", "")).strip_edges().to_lower()
	var s_low = str(d.get("stage", "")).strip_edges().to_lower()
	return (r_low in ["legendary", "legendaria", "legendario", "ur", "ultra rare", "boss", "jefe"]) or (s_low in ["legendary", "legendaria", "boss", "jefe"])

func get_card_max_level(pkmn_id: int) -> int:
	return MAX_LEGENDARY_CARD_LEVEL if is_legendary_card(pkmn_id) else MAX_CARD_LEVEL

func get_card_level_up_cost(current_level: int, pkmn_id: int = -1) -> int:
	var max_lvl = get_card_max_level(pkmn_id) if pkmn_id >= 0 else MAX_CARD_LEVEL
	if current_level < 1 or current_level >= max_lvl:
		return 0
	if current_level < LEVEL_UP_GOLD_COSTS.size():
		return LEVEL_UP_GOLD_COSTS[current_level]
	return 2600

func is_unique_event_card(pkmn_id: int) -> bool:
	if pkmn_id in ALL_BOSS_IDS:
		return true
	if not pokemon_catalog.has(pkmn_id):
		return true
	var d = pokemon_catalog[pkmn_id]
	var r_low = str(d.get("rarity", "")).strip_edges().to_lower()
	var s_low = str(d.get("stage", "")).strip_edges().to_lower()
	var reg_low = str(d.get("region", "")).strip_edges().to_lower()
	return (r_low in ["boss", "jefe", "special"]) or (s_low in ["boss", "jefe"]) or (reg_low == "special")

func get_pokemon_line_stage_buckets(pkmn_id: int) -> Dictionary:
	var chain = get_full_evolution_chain(pkmn_id)
	var buckets: Dictionary = {} # depth (int) -> Array[int]
	var max_depth: int = 0
	var queue: Array = []
	var r = chain.get("root", {})
	if typeof(r) == TYPE_DICTIONARY and not r.is_empty():
		queue.append({"node": r, "depth": 0})
	while not queue.is_empty():
		var item: Dictionary = queue.pop_front()
		var node = item.get("node", {})
		var depth: int = int(item.get("depth", 0))
		if typeof(node) == TYPE_DICTIONARY:
			var nid = int(node.get("id", -1))
			if nid >= 0:
				if not buckets.has(depth):
					buckets[depth] = []
				var arr: Array = buckets[depth]
				if not (nid in arr):
					arr.append(nid)
				if depth > max_depth:
					max_depth = depth
			var chs = node.get("children", [])
			if typeof(chs) == TYPE_ARRAY:
				for ch in chs:
					queue.append({"node": ch, "depth": depth + 1})
	if buckets.is_empty() and pkmn_id >= 0:
		buckets[0] = [pkmn_id]
		max_depth = 0
	return {"buckets": buckets, "max_depth": max_depth}

func get_upgrade_copy_count_for_rarity(rarity_str: String, stage_depth: int = 0) -> int:
	var r = rarity_str.strip_edges().to_lower()
	if r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]:
		return 1
	if r in ["epic", "epica", "epico", "sr", "super rare"]:
		return 1
	if r in ["rare", "rara", "raro", "r"]:
		return 2 if stage_depth <= 0 else 1
	if r in ["uncommon", "poco común", "poco comun"]:
		return 2
	return 3 # Common / Initial

func _format_stage_target_label(stage_ids: Array, is_es: bool = false) -> String:
	var names: Array[String] = []
	for sid in stage_ids:
		var nm = str(pokemon_catalog.get(int(sid), {}).get("name", "")).strip_edges()
		if nm != "" and not (nm in names):
			names.append(nm)
	if names.is_empty():
		return "PKMN"
	if names.size() <= 2:
		return " / ".join(names)
	var extra_n = names.size() - 2
	return "%s / %s (+%d %s)" % [names[0], names[1], extra_n, "evol." if is_es else "evols"]

func get_card_level_up_copy_requirement(pkmn_id: int, current_level: int) -> Dictionary:
	var root_id = get_root_pokemon_id(pkmn_id)
	var max_lvl = get_card_max_level(root_id)
	var empty_res := {
		"required_copies": 0,
		"available_copies": 0,
		"stage_depth": 0,
		"stage_ids": [],
		"stage_names": [],
		"stage_target_label_en": "",
		"stage_target_label_es": "",
		"can_satisfy": true
	}
	if current_level < 1 or current_level >= max_lvl:
		return empty_res
	# Unique event/boss reward cards cannot be pulled as duplicates, so they never require extra copies
	if is_unique_event_card(root_id) or is_unique_event_card(pkmn_id):
		return empty_res
	var tier_idx = LEVEL_UP_COPY_REQUIRED_AT.find(current_level)
	if tier_idx < 0:
		return empty_res

	var sb = get_pokemon_line_stage_buckets(root_id)
	var buckets: Dictionary = sb.get("buckets", {})
	var max_depth: int = int(sb.get("max_depth", 0))
	var eff_depth: int = mini(tier_idx, max_depth)
	var stage_ids: Array = buckets.get(eff_depth, [root_id])
	if stage_ids.is_empty():
		stage_ids = [root_id]

	var req_copies: int = 99
	var avail_copies: int = 0
	var stage_names: Array[String] = []
	for sid_v in stage_ids:
		var sid: int = int(sid_v)
		var cat = pokemon_catalog.get(sid, {})
		var rar = str(cat.get("rarity", "Common"))
		req_copies = mini(req_copies, get_upgrade_copy_count_for_rarity(rar, eff_depth))
		avail_copies += maxi(0, get_card_stock(sid) - 1)
		var nm = str(cat.get("name", "")).strip_edges()
		if nm != "" and not (nm in stage_names):
			stage_names.append(nm)
	if req_copies == 99:
		req_copies = 1

	return {
		"required_copies": req_copies,
		"available_copies": avail_copies,
		"stage_depth": eff_depth,
		"stage_ids": stage_ids.duplicate(),
		"stage_names": stage_names,
		"stage_target_label_en": _format_stage_target_label(stage_ids, false),
		"stage_target_label_es": _format_stage_target_label(stage_ids, true),
		"can_satisfy": avail_copies >= req_copies
	}

func get_card_level_up_required_copies(pkmn_id: int, current_level: int) -> int:
	return int(get_card_level_up_copy_requirement(pkmn_id, current_level).get("required_copies", 0))

func get_card_upgrade_roadmap_text(pkmn_id: int, is_es: bool = false) -> String:
	var root_id = get_root_pokemon_id(pkmn_id)
	if is_unique_event_card(root_id) or is_unique_event_card(pkmn_id):
		return ""
	var max_lvl = get_card_max_level(root_id)
	var parts: Array[String] = []
	for ml in LEVEL_UP_COPY_REQUIRED_AT:
		if ml < max_lvl:
			var req = get_card_level_up_copy_requirement(root_id, ml)
			var cnt = int(req.get("required_copies", 0))
			if cnt > 0:
				var lbl = str(req.get("stage_target_label_es" if is_es else "stage_target_label_en", "PKMN"))
				parts.append("Lv.%d: %d× %s" % [ml + 1, cnt, lbl])
	return " · ".join(parts)

func get_pokemon_line_member_ids(pkmn_id: int) -> Array[int]:
	var chain = get_full_evolution_chain(pkmn_id)
	var ids: Array[int] = []
	var queue: Array = []
	var r = chain.get("root", {})
	if typeof(r) == TYPE_DICTIONARY and not r.is_empty():
		queue.append(r)
	while not queue.is_empty():
		var node = queue.pop_front()
		if typeof(node) == TYPE_DICTIONARY:
			var nid = int(node.get("id", -1))
			if nid >= 0 and not (nid in ids):
				ids.append(nid)
			var chs = node.get("children", [])
			if typeof(chs) == TYPE_ARRAY:
				for ch in chs:
					queue.append(ch)
	if ids.is_empty() and pkmn_id >= 0:
		ids.append(pkmn_id)
	return ids

func get_available_upgrade_copy_id(pkmn_id: int, current_level: int = -1) -> int:
	if current_level >= 1:
		var req = get_card_level_up_copy_requirement(pkmn_id, current_level)
		var s_ids: Array = req.get("stage_ids", [])
		if pkmn_id in s_ids and get_card_stock(pkmn_id) >= 2:
			return pkmn_id
		for mid_v in s_ids:
			var mid: int = int(mid_v)
			if get_card_stock(mid) >= 2:
				return mid
		return -1
	if get_card_stock(pkmn_id) >= 2:
		return pkmn_id
	for mid in get_pokemon_line_member_ids(pkmn_id):
		if get_card_stock(mid) >= 2:
			return mid
	return -1

func get_line_extra_copies_count(pkmn_id: int) -> int:
	var total = 0
	for mid in get_pokemon_line_member_ids(pkmn_id):
		total += maxi(0, get_card_stock(mid) - 1)
	return total

func get_pokemon_line_level(pkmn_id: int) -> int:
	var root_id = get_root_pokemon_id(pkmn_id)
	var max_lvl = get_card_max_level(root_id)
	var entry = player_line_upgrades.get(str(root_id), {})
	if typeof(entry) == TYPE_DICTIONARY:
		return clampi(int(entry.get("level", 1)), 1, max_lvl)
	return 1

func get_pokemon_line_nature(pkmn_id: int) -> String:
	var root_id = get_root_pokemon_id(pkmn_id)
	var entry = player_line_upgrades.get(str(root_id), {})
	if typeof(entry) == TYPE_DICTIONARY:
		return str(entry.get("nature", "neutral")).to_lower()
	return "neutral"

func get_pokemon_line_member_names(pkmn_id: int) -> Array[String]:
	var chain = get_full_evolution_chain(pkmn_id)
	var names: Array[String] = []
	var stack: Array = []
	var r = chain.get("root", {})
	if typeof(r) == TYPE_DICTIONARY and not r.is_empty():
		stack.append(r)
	while not stack.is_empty():
		var node = stack.pop_back()
		if typeof(node) == TYPE_DICTIONARY:
			var n = str(node.get("name", "")).strip_edges()
			if n != "" and not (n in names):
				names.append(n)
			var chs = node.get("children", [])
			if typeof(chs) == TYPE_ARRAY:
				for ch in chs:
					stack.push_back(ch)
	return names

func pick_random_nature_key() -> String:
	var keys = NATURES.keys()
	if keys.is_empty():
		return "neutral"
	return str(keys[randi() % keys.size()])

## Picks the optimal competitive Nature for a given Pokémon based on its base stats.
func pick_optimal_nature_key(pkmn_id: int) -> String:
	if not pokemon_catalog.has(pkmn_id):
		return "adamant"
	var d = pokemon_catalog[pkmn_id]
	var hp_s = float(int(d.get("hp", 60))) / 95.0
	var atk_s = float(int(d.get("attack", 30))) / 45.0
	var def_s = float(int(d.get("defense", 30))) / 45.0
	var spd_s = float(int(d.get("speed", 30))) / 45.0
	# Fast attacker: boost ATK or SPD depending on dominance, drop DEF
	if atk_s >= def_s and atk_s >= hp_s:
		if spd_s >= 0.85:
			return "adamant" if atk_s >= spd_s else "timid"
		return "brave" # Slow heavy hitter: +ATK / -SPD
	if spd_s >= atk_s and spd_s >= def_s and spd_s >= hp_s:
		return "timid" # Fast sweeper: +SPD / -DEF
	if def_s >= hp_s:
		return "relaxed" if spd_s < 0.80 else "bold" # Tank: +DEF
	return "careful" if spd_s < 0.80 else "calm" # Bulky wall: +HP

## Applies difficulty-scaled Level, Nature, and (on Hard Aces/Bosses) Held Item to an AI enemy instance.
func apply_difficulty_to_enemy_instance(inst: PokemonData, diff: String = "", is_ace: bool = false, is_final_or_champion: bool = false) -> void:
	if not inst or not pokemon_catalog.has(inst.id):
		return
	var d = normalize_difficulty(diff if not diff.is_empty() else get_effective_battle_difficulty())
	var max_lvl = get_card_max_level(inst.id)
	var is_special_boss = (inst.id in ALL_BOSS_IDS)
	var custom_hp_preserved = inst.max_hp
	var target_lvl = maxi(1, int(inst.level))
	var target_nat = "neutral"

	match d:
		DIFFICULTY_EASY:
			target_lvl = 1
			target_nat = "neutral"
			inst.held_item = ""
		DIFFICULTY_NORMAL:
			target_lvl = clampi(target_lvl, 1, max_lvl)
			target_nat = inst.nature if (inst.nature != "" and inst.nature != "neutral" and NATURES.has(inst.nature)) else pick_random_nature_key()
		DIFFICULTY_HARD:
			target_nat = pick_optimal_nature_key(inst.id)
			if is_final_or_champion:
				target_lvl = max_lvl
			elif is_ace:
				target_lvl = clampi(maxi(target_lvl + 3, 6), 1, max_lvl)
			else:
				target_lvl = clampi(maxi(target_lvl + 2, 3), 1, max_lvl)
			if (is_ace or is_final_or_champion) and inst.held_item.is_empty():
				if target_nat in ["timid", "jolly", "naive"]:
					inst.held_item = "quick_claw"
				elif target_nat in ["relaxed", "bold", "careful", "calm", "gentle", "impish"]:
					inst.held_item = "leftovers"
				else:
					inst.held_item = "wise_glasses"

	if is_special_boss:
		# Preserve custom boss HP pools (Crystal Onix / Enraged Mewtwo / Lugia / etc.) while still scaling ATK/DEF/SPD/Nature
		apply_upgrade_level_to_instance(inst, target_lvl, target_nat)
		if custom_hp_preserved > inst.max_hp:
			inst.max_hp = custom_hp_preserved
			inst.current_hp = custom_hp_preserved
	else:
		apply_upgrade_level_to_instance(inst, target_lvl, target_nat)

## Formats visible Lv + Nature tag for combat UI (compact=true for 2v2 / narrow headers).
func format_pokemon_upgrade_badge(inst: PokemonData, compact: bool = false) -> String:
	if not inst:
		return ""
	var lvl = maxi(1, int(inst.level))
	var nat_key = str(inst.nature).strip_edges().to_lower()
	var nat_name = get_nature_display_name(nat_key)
	var nd = get_nature_data(nat_key)
	var inc = str(nd.get("increased", "")).to_upper()
	var dec = str(nd.get("decreased", "")).to_upper()
	if compact:
		return "Lv.%d · %s" % [lvl, nat_name]
	if inc.is_empty() or dec.is_empty():
		return "Lv.%d · 🍃 %s" % [lvl, nat_name]
	var inc_short = "ATK" if inc == "ATTACK" else ("DEF" if inc == "DEFENSE" else ("SPD" if inc == "SPEED" else inc))
	var dec_short = "ATK" if dec == "ATTACK" else ("DEF" if dec == "DEFENSE" else ("SPD" if dec == "SPEED" else dec))
	return "Lv.%d · 🍃 %s (+%s/-%s)" % [lvl, nat_name, inc_short, dec_short]

func apply_upgrade_level_to_instance(inst: PokemonData, target_level: int, nature_key: String = "") -> void:
	if not inst or not pokemon_catalog.has(inst.id):
		return
	var d = pokemon_catalog[inst.id]
	var base_hp = int(d.get("hp", inst.max_hp))
	var base_atk = int(d.get("attack", inst.attack))
	var base_def = int(d.get("defense", inst.defense))
	var base_spd = int(d.get("speed", inst.speed))

	var lvl = clampi(target_level, 1, MAX_CARD_LEVEL)
	var nat = nature_key.strip_edges().to_lower()
	if nat == "" or not NATURES.has(nat):
		nat = pick_random_nature_key()
	var n_data = get_nature_data(nat)
	var inc_stat = str(n_data.get("increased", "")).to_lower()
	var dec_stat = str(n_data.get("decreased", "")).to_lower()
	var lvl_bonus = lvl - 1

	var calc_val = func(stat_name: String, base_val: int) -> int:
		var growth = 0.02
		var nature_mult = 1.0
		if stat_name == inc_stat:
			growth = 0.03
			nature_mult = 1.10
		elif stat_name == dec_stat:
			growth = 0.01
			nature_mult = 0.90
		return max(1, int(round(float(base_val) * nature_mult * (1.0 + float(lvl_bonus) * growth))))

	var spd_growth = 0
	if lvl >= 5: spd_growth += 1
	if lvl >= 10: spd_growth += 1
	var eff_spd = base_spd + spd_growth
	if inc_stat == "speed":
		eff_spd += 1
	elif dec_stat == "speed":
		eff_spd = max(1, eff_spd - 1)

	inst.level = lvl
	inst.nature = nat
	inst.max_hp = calc_val.call("hp", base_hp)
	inst.current_hp = inst.max_hp
	inst.attack = calc_val.call("attack", base_atk)
	inst.defense = calc_val.call("defense", base_def)
	inst.speed = eff_spd

func get_pokemon_effective_stats(pkmn_id: int) -> Dictionary:
	if not pokemon_catalog.has(pkmn_id):
		return {"hp": 10, "attack": 10, "defense": 10, "speed": 1, "level": 1, "nature": "neutral", "base_hp": 10, "base_atk": 10, "base_def": 10, "base_spd": 1}
	var d = pokemon_catalog[pkmn_id]
	var base_hp = int(d.get("hp", 10))
	var base_atk = int(d.get("attack", 10))
	var base_def = int(d.get("defense", 10))
	var base_spd = int(d.get("speed", 1))
	
	var root_id = get_root_pokemon_id(pkmn_id)
	var level = get_pokemon_line_level(root_id)
	var nature_key = get_pokemon_line_nature(root_id)
	var n_data = get_nature_data(nature_key)
	
	var inc_stat = str(n_data.get("increased", "")).to_lower()
	var dec_stat = str(n_data.get("decreased", "")).to_lower()
	var lvl_bonus = level - 1 # 0 at Lv 1, up to 9 at Lv 10
	
	var calc_val = func(stat_name: String, base_val: int) -> int:
		var growth = 0.02
		var nature_mult = 1.0
		if stat_name == inc_stat:
			growth = 0.03
			nature_mult = 1.10
		elif stat_name == dec_stat:
			growth = 0.01
			nature_mult = 0.90
		var final_v = float(base_val) * nature_mult * (1.0 + float(lvl_bonus) * growth)
		return max(1, int(round(final_v)))
		
	var eff_hp = calc_val.call("hp", base_hp)
	var eff_atk = calc_val.call("attack", base_atk)
	var eff_def = calc_val.call("defense", base_def)
	
	var spd_growth = 0
	if level >= 5: spd_growth += 1
	if level >= 10: spd_growth += 1
	var eff_spd = base_spd + spd_growth
	if inc_stat == "speed":
		eff_spd += 1
	elif dec_stat == "speed":
		eff_spd = max(1, eff_spd - 1)
		
	return {
		"hp": eff_hp,
		"attack": eff_atk,
		"defense": eff_def,
		"speed": eff_spd,
		"level": level,
		"max_level": get_card_max_level(root_id),
		"nature": nature_key,
		"nature_data": n_data,
		"base_hp": base_hp,
		"base_atk": base_atk,
		"base_def": base_def,
		"base_spd": base_spd
	}

func upgrade_pokemon_line_level(pkmn_id: int) -> Dictionary:
	var root_id = get_root_pokemon_id(pkmn_id)
	var max_lvl = get_card_max_level(root_id)
	var cur_lvl = get_pokemon_line_level(root_id)
	if cur_lvl >= max_lvl:
		return {"success": false, "error": "MAX_LEVEL", "level": cur_lvl, "max_level": max_lvl}
	var cost = get_card_level_up_cost(cur_lvl, root_id)
	var cur_gold = get_active_campaign_gold()
	if cur_gold < cost:
		return {"success": false, "error": "NOT_ENOUGH_GOLD", "cost": cost, "current_gold": cur_gold}
	var copy_req = get_card_level_up_copy_requirement(pkmn_id, cur_lvl)
	var req_copies: int = int(copy_req.get("required_copies", 0))
	var avail_copies: int = int(copy_req.get("available_copies", 0))
	var stage_ids: Array = copy_req.get("stage_ids", [])
	if req_copies > 0 and avail_copies < req_copies:
		return {
			"success": false,
			"error": "NOT_ENOUGH_COPIES",
			"required_copies": req_copies,
			"available_copies": avail_copies,
			"stage_ids": stage_ids,
			"stage_target_label_en": str(copy_req.get("stage_target_label_en", "")),
			"stage_target_label_es": str(copy_req.get("stage_target_label_es", ""))
		}

	add_active_campaign_gold(-cost)
	var consumed_ids: Array[int] = []
	var consumed_names: Array[String] = []
	if req_copies > 0:
		var remaining: int = req_copies
		# Build priority list: currently viewed card first (if in required stage), then stage members sorted by highest extra stock
		var order_ids: Array[int] = []
		if pkmn_id in stage_ids:
			order_ids.append(pkmn_id)
		var others: Array[int] = []
		for sid_v in stage_ids:
			var sid: int = int(sid_v)
			if not (sid in order_ids):
				others.append(sid)
		others.sort_custom(func(a, b): return get_card_stock(a) > get_card_stock(b))
		order_ids.append_array(others)
		for mid in order_ids:
			if remaining <= 0:
				break
			var extra = maxi(0, get_card_stock(mid) - 1)
			var take = mini(remaining, extra)
			if take > 0:
				player_card_stocks[mid] = maxi(1, get_card_stock(mid) - take)
				remaining -= take
				for _t in range(take):
					consumed_ids.append(mid)
				var nm = str(pokemon_catalog.get(mid, {}).get("name", "PKMN"))
				consumed_names.append("%d× %s" % [take, nm])
		card_stocks_changed.emit()

	var entry = player_line_upgrades.get(str(root_id), {"level": 1, "nature": "neutral"}).duplicate()
	entry["level"] = cur_lvl + 1
	player_line_upgrades[str(root_id)] = entry
	line_upgrades_changed.emit()
	save_profile()
	return {
		"success": true,
		"new_level": cur_lvl + 1,
		"max_level": max_lvl,
		"cost": cost,
		"root_id": root_id,
		"consumed_copy_id": consumed_ids[0] if not consumed_ids.is_empty() else -1,
		"consumed_copy_ids": consumed_ids,
		"consumed_copy_name": ", ".join(consumed_names)
	}

func set_pokemon_line_nature(pkmn_id: int, new_nature: String, consume_mint: bool = true) -> Dictionary:
	var clean_nat = new_nature.strip_edges().to_lower()
	if not NATURES.has(clean_nat):
		return {"success": false, "error": "INVALID_NATURE"}
	if consume_mint:
		if player_mints <= 0:
			return {"success": false, "error": "NO_MINTS"}
		player_mints -= 1
		
	var root_id = get_root_pokemon_id(pkmn_id)
	var cur_lvl = get_pokemon_line_level(root_id)
	var entry = player_line_upgrades.get(str(root_id), {"level": cur_lvl, "nature": "neutral"}).duplicate()
	entry["nature"] = clean_nat
	player_line_upgrades[str(root_id)] = entry
	line_upgrades_changed.emit()
	save_profile()
	return {"success": true, "nature": clean_nat, "root_id": root_id, "mints_left": player_mints}

func buy_mint_at_camp() -> Dictionary:
	var cur_gold = get_active_campaign_gold()
	if cur_gold < MINT_COST_GOLD:
		return {"success": false, "error": "NOT_ENOUGH_GOLD", "cost": MINT_COST_GOLD}
	add_active_campaign_gold(-MINT_COST_GOLD)
	player_mints += 1
	save_profile()
	return {"success": true, "mints": player_mints, "cost": MINT_COST_GOLD}

const CANDY_MINT_COST: int = 400
const CANDY_SPECIAL_PACK_COST: int = 500
const LEGENDARY_PITY_THRESHOLD: int = 35 # After 35 packs without a Legendary, pack #36 guarantees 1 Legendary
const LEGENDARY_DUPE_PROTECT_CHANCE: float = 0.65 # 65% re-roll into an unowned Legendary if pulled Legendary already has stock >= 2

func buy_mint_with_candies() -> Dictionary:
	if player_rare_candies < CANDY_MINT_COST:
		return {"success": false, "error": "NOT_ENOUGH_CANDIES", "cost": CANDY_MINT_COST, "candies": player_rare_candies}
	player_rare_candies -= CANDY_MINT_COST
	player_mints += 1
	save_profile()
	return {"success": true, "cost": CANDY_MINT_COST, "mints": player_mints, "candies_left": player_rare_candies}

func buy_special_pack_with_candies() -> Dictionary:
	if player_rare_candies < CANDY_SPECIAL_PACK_COST:
		return {"success": false, "error": "NOT_ENOUGH_CANDIES", "cost": CANDY_SPECIAL_PACK_COST, "candies": player_rare_candies}
	player_rare_candies -= CANDY_SPECIAL_PACK_COST
	var opened = open_special_booster_pack()
	if opened.is_empty():
		player_rare_candies += CANDY_SPECIAL_PACK_COST
		return {"success": false, "error": "EMPTY_PACK"}
	return {"success": true, "cost": CANDY_SPECIAL_PACK_COST, "cards": opened, "candies_left": player_rare_candies}

func buy_gold_with_diamonds(pack_id: String) -> Dictionary:
	for pk in DIAMOND_GOLD_PACKS:
		if str(pk["id"]) == pack_id:
			var d_cost = int(pk["diamonds"])
			var g_gain = int(pk["gold"])
			if player_diamonds < d_cost:
				return {"success": false, "error": "NOT_ENOUGH_DIAMONDS", "cost": d_cost, "gold": g_gain}
			player_diamonds -= d_cost
			add_active_campaign_gold(g_gain)
			save_profile()
			return {
				"success": true,
				"cost": d_cost,
				"gold": g_gain,
				"new_gold": get_active_campaign_gold(),
				"new_diamonds": player_diamonds
			}
	return {"success": false, "error": "INVALID_PACK"}

# Recompensa dinámica al derrotar un Pokémon según su rareza y fase
func calculate_pkmn_defeat_reward(rarity_str: String, stage_str: String = "") -> Dictionary:
	var r = rarity_str.strip_edges().to_lower()
	var st = stage_str.strip_edges().to_lower()
	var gold = 0
	var diamonds = 0
	
	if r in ["epic", "epica", "epico", "sr", "super rare"] or st == "stage 2":
		# Epic / Stage 2: 20-30 G (antes 8-12 G), high chance (~75%) for 2-4 Diamonds
		gold = randi_range(20, 30)
		if randf() < 0.75:
			diamonds = randi_range(2, 4)
	elif r in ["rare", "rara", "raro", "r"] or st == "stage 1":
		# Rare / Stage 1: 12-18 G (antes 4-7 G), moderate-high chance (~45%) for 1-3 Diamonds
		gold = randi_range(12, 18)
		if randf() < 0.45:
			diamonds = randi_range(1, 3)
	elif r in ["uncommon", "poco común", "poco comun"]:
		# Uncommon: 7-12 G (antes 2-5 G), moderate chance (~25%) for 1-2 Diamonds
		gold = randi_range(7, 12)
		if randf() < 0.25:
			diamonds = randi_range(1, 2)
	elif r in ["legendary", "legendaria", "legendario", "ur", "ultra rare", "boss"]:
		# Legendary / Boss: 35-50 G (antes 15-25 G), 100% chance for 3-5 Diamonds
		gold = randi_range(35, 50)
		diamonds = randi_range(3, 5)
	else:
		# Common (default): 4-8 G (antes 1-3 G), low chance (~15%) for 1 Diamond
		gold = randi_range(4, 8)
		if randf() < 0.15:
			diamonds = 1
			
	return {
		"gold": gold,
		"diamonds": diamonds
	}

# --- SISTEMA DE RAREZA Y SOBRES (BOOSTER PACKS) ---
signal diamonds_changed(new_diamonds: int)
signal rare_candies_changed(new_candies: int)
signal gold_changed(new_gold: int)
signal card_stocks_changed()

const BOOSTER_PACKS: Dictionary = {
	"kanto": {
		"id": "kanto",
		"name": "Kanto Booster Pack",
		"region": "Kanto",
		"cost": 10,
		"accent_color": Color("#FFD700"),
		"texture_path": "res://assets/Kanto Booster Pack.PNG",
		"fallback_texture": "res://assets/kanto_booster_pack.png",
		"desc": "Discover the original 151 Pokémon from the Kanto region! Classic Starters, powerful Gym favorites, and the Legendary Birds."
	},
	"johto": {
		"id": "johto",
		"name": "Johto Booster Pack",
		"region": "Johto",
		"cost": 10,
		"accent_color": Color("#4FC3F7"),
		"texture_path": "res://assets/Johto Booster Pack.jpg",
		"fallback_texture": "res://assets/Johto Booster Pack.jpg",
		"desc": "Journey through the Johto region! Collect 100 new species, Baby Pokémon, and the Legendary Beasts."
	},
	"hoenn": {
		"id": "hoenn",
		"name": "Hoenn Booster Pack",
		"region": "Hoenn",
		"cost": 10,
		"accent_color": Color("#FF7043"),
		"texture_path": "res://assets/Hoenn Booster Pack.jpg",
		"fallback_texture": "res://assets/Hoenn Booster Pack.jpg",
		"desc": "Venture into the Hoenn region! Ancient weather legends, diverse environments, and heroic Pokémon."
	},
	"sinnoh": {
		"id": "sinnoh",
		"name": "Sinnoh Booster Pack",
		"region": "Sinnoh",
		"cost": 10,
		"accent_color": Color("#BA68C8"),
		"texture_path": "res://assets/Sinnoh Booster Pack.jpg",
		"fallback_texture": "res://assets/Sinnoh Booster Pack.jpg",
		"desc": "Explore the Sinnoh region! Master cross-generational evolutions and mythic space-time Pokémon."
	},
	"overall": {
		"id": "overall",
		"name": "Overall Booster Pack",
		"region": "Overall",
		"cost": 10,
		"accent_color": Color("#00E5FF"),
		"texture_path": "res://assets/Overall Booster Pack.jpg",
		"fallback_texture": "res://assets/Overall Booster Pack.jpg",
		"desc": "The ultimate booster pack! Features Pokémon across all eras and regions: Kanto, Johto, Hoenn, and Sinnoh."
	},
	"special": {
		"id": "special",
		"name": "Special Booster Pack",
		"region": "Special",
		"cost": 0,
		"accent_color": Color("#FFD700"),
		"texture_path": "res://assets/Special Booster Pack.jpg",
		"fallback_texture": "res://assets/Special Booster Pack.jpg",
		"desc": "Exclusive 7-Day Login reward! Contains 5 cards across all regions with a guaranteed Epic or Legendary on the final card."
	}
}

var player_diamonds: int = 0:
	set(val):
		player_diamonds = val
		diamonds_changed.emit(player_diamonds)

var player_rare_candies: int = 0:
	set(val):
		player_rare_candies = max(0, val)
		rare_candies_changed.emit(player_rare_candies)

signal mints_changed(new_count: int)
signal shiny_tokens_changed(new_count: int)
signal line_upgrades_changed()

var player_mints: int = 0:
	set(val):
		player_mints = max(0, val)
		mints_changed.emit(player_mints)

var player_shiny_tokens: int = 0:
	set(val):
		player_shiny_tokens = max(0, val)
		shiny_tokens_changed.emit(player_shiny_tokens)

# ==============================================================================
# --- ONLINE TOURNEY (8-PLAYER BRACKET) STATE, VALIDATOR & 18 PREDEFINED BOTS ---
# ==============================================================================
const ONLINE_TOURNEY_MAX_PLAYERS: int = 8
const ONLINE_TOURNEY_MAX_DIAMONDS_PER_PLAYER: int = 25
const ONLINE_TOURNEY_PRIZE_1ST_DIAMONDS: int = 25
const ONLINE_TOURNEY_PRIZE_2ND_DIAMONDS: int = 15
const ONLINE_TOURNEY_PRIZE_3RD_DIAMONDS: int = 8

var is_online_tourney_mode: bool = false
var online_tourney_return_to_camp: bool = false

# --- MODO CO-OP 2v2 ONLINE (Team Rocket Raid & Liga de Dúos) ---
var is_online_coop_mode: bool = false
var online_coop_return_to_camp: bool = false
var coop_adventure_id: String = "team_rocket" # "team_rocket" (6) o "duo_league" (9)
var coop_match_number: int = 1
var coop_room_seed: int = 1001
var coop_boss_legendary_id: int = 165
var coop_duo_champion_key: String = "kanto_legends"
var coop_ace_nature: String = "neutral"
var coop_gold: int = 20
var coop_inventory: Dictionary = {
	"potion": 1, "super_potion": 0, "hyper_potion": 0, "full_restore": 0, "revive": 0, "max_revive": 0,
	"energy_drink": 0, "mega_energy": 0, "antidote": 0, "burn_heal": 0, "ice_heal": 0, "awakening": 0,
	"paralyze_heal": 0, "full_heal": 0, "poke_flute": 0, "exp_share": 0, "leftovers": 0, "dragon_fang": 0,
	"twisted_spoon": 0, "quick_claw": 0, "wise_glasses": 0
}
var coop_my_team_state: Array = []
var coop_partner_team_state: Array = []
var coop_partner_name: String = ""
var coop_run_completed: bool = false

func get_coop_consumable_count() -> int:
	return get_consumable_items_count(coop_inventory)

func is_coop_item_at_cap(item_id: String) -> bool:
	return is_item_at_cap(item_id, coop_inventory)

func is_coop_bag_full() -> bool:
	return is_consumable_inventory_full(coop_inventory)

func apply_shared_coop_inventory(inv_dict: Dictionary) -> void:
	if inv_dict.is_empty():
		return
	for it_id in CONSUMABLE_ITEM_IDS:
		if inv_dict.has(it_id):
			coop_inventory[it_id] = clampi(int(inv_dict[it_id]), 0, get_item_max_cap(it_id))

func validate_coop_team(ids: Array) -> Dictionary:
	if ids.size() != _CoopData.COOP_TEAM_SIZE_PER_PLAYER:
		return {
			"ok": false,
			"reason": tr_text(
				"Select %d Pokémon for Co-op 2v2 (no Legendaries)." % _CoopData.COOP_TEAM_SIZE_PER_PLAYER,
				"Elige %d Pokémon para Co-op 2v2 (sin Legendarios)." % _CoopData.COOP_TEAM_SIZE_PER_PLAYER
			)
		}
	for raw_id in ids:
		var pid = int(raw_id)
		if not pokemon_catalog.has(pid) or not is_pokemon_unlocked(pid):
			return {"ok": false, "reason": tr_text("Invalid or locked Pokémon selected.", "Pokémon inválido o bloqueado.")}
		if not is_valid_evolution_mode_target(pid, true, true):
			var d_chk = pokemon_catalog[pid]
			var r_chk = str(d_chk.get("rarity", "Common")).strip_edges().to_lower()
			var st_chk = str(d_chk.get("stage", "Basic")).strip_edges().to_lower()
			var is_b_leg = (pid in [CRYSTAL_ONIX_ID, RED_GYARADOS_CARD_ID, RED_GYARADOS_BOSS_ID]) or (r_chk in ["legendary", "legendaria", "legendario", "boss", "special"]) or (st_chk in ["legendary", "boss"])
			if is_b_leg:
				return {"ok": false, "reason": tr_text("Legendaries & Bosses are banned in Co-op 2v2!", "¡Legendarios y Jefes están prohibidos en Co-op 2v2!")}
			return {"ok": false, "reason": tr_text("Unlock the Basic & pre-evolutions of this Pokémon first!", "¡Desbloquea primero la forma Básica y pre-evoluciones de este Pokémon!")}
	return {"ok": true, "reason": ""}

func reset_coop_run_state(adv_id: String = "team_rocket", seed_val: int = 0) -> void:
	coop_adventure_id = adv_id if _CoopData.ADVENTURES.has(adv_id) else "team_rocket"
	coop_match_number = 1
	coop_room_seed = seed_val if seed_val != 0 else randi_range(1000, 999999)
	coop_boss_legendary_id = _CoopData.pick_random_legendary_boss_id(coop_room_seed)
	coop_duo_champion_key = _CoopData.pick_random_duo_champion_key(coop_room_seed)
	coop_ace_nature = pick_random_nature_key()
	coop_gold = campaign_gold
	coop_run_completed = false
	coop_inventory = DEFAULT_INVENTORY.duplicate()
	coop_inventory["potion"] = 1 # Empiezan con 1 Poción (1/3 espacio de mochila)
	coop_my_team_state.clear()
	coop_partner_team_state.clear()

func init_coop_my_team(chosen_ids: Array) -> void:
	coop_my_team_state.clear()
	for raw_id in chosen_ids:
		var target_id = int(raw_id)
		var path = get_evolution_path_from_root(target_id)
		var basic_id = path[0] if not path.is_empty() else target_id
		var inst = create_pokemon_instance(basic_id, true)
		if inst:
			var entry := {
				"id": basic_id,
				"target_evo_id": target_id,
				"evo_path": path.duplicate(),
				"name": inst.name,
				"stage": inst.stage,
				"type": inst.type,
				"speed": inst.speed,
				"texture_path": inst.texture_path,
				"current_hp": inst.max_hp,
				"max_hp": inst.max_hp,
				"current_exp": 0,
				"burn_turns": 0,
				"is_poisoned": false,
				"is_flinched": false,
				"held_item": ""
			}
			entry["max_exp"] = get_required_exp_for_team_member(entry)
			coop_my_team_state.append(normalize_campaign_pokemon_state(entry))
var online_return_to_rematch_lobby: bool = false
var online_tourney_code: String = ""
var online_tourney_match_index: int = -1
var online_tourney_opponent_uid: String = ""
var online_tourney_opponent_name: String = ""
var online_tourney_opponent_is_bot: bool = false
var online_tourney_team_state: Array[Dictionary] = []
var online_tourney_earned_diamonds: int = 0
var online_tourney_earned_gold: int = 0
var online_tourney_prize_claimed: bool = false
var online_tourney_last_match_won: bool = false
var online_tourney_last_match_finished: bool = false

# 18 predefined validated bot teams: [High-Stat Basic, Mid-Tier 2/3-Phase Basic, Legendary or High-Tier 3-Phase Basic]
const ONLINE_TOURNEY_BOT_TEAMS: Array[Dictionary] = [
	{"name": "Bot Red", "team": [146, 61, 1]},          # Lapras, Growlithe, Charmander
	{"name": "Bot Lance", "team": [143, 144, 162]},     # Tauros, Magikarp, Dratini
	{"name": "Bot Cynthia", "team": [446, 451, 447]},   # Spiritomb, Riolu, Gible
	{"name": "Bot Steven", "team": [236, 99, 379]},     # Skarmory, Onix, Beldum
	{"name": "Bot Drake", "team": [122, 354, 376]},     # Kangaskhan, Feebas, Bagon
	{"name": "Bot Blue", "team": [142, 148, 2]},        # Pinsir, Eevee, Squirtle
	{"name": "Bot Karen", "team": [364, 237, 251]},     # Absol, Houndour, Larvitar
	{"name": "Bot Agatha", "team": [478, 224, 96]},     # Rotom, Sneasel, Ghastly
	{"name": "Bot Tucker", "team": [329, 80, 260]},     # Torkoal, Ponyta, Torchic
	{"name": "Bot Noland", "team": [223, 225, 257]},    # Heracross, Teddiursa, Treecko
	{"name": "Bot Greta", "team": [246, 290, 69]},      # Miltank, Shroomish, Machop
	{"name": "Bot Anabel", "team": [214, 128, 66]},     # Girafarig, Staryu, Abra
	{"name": "Bot Eusine", "team": [340, 314, 250]},    # Zangoose, Electrike, Suicune
	{"name": "Bot Volkner", "team": [343, 323, 160]},   # Solrock, Carvanha, Zapdos
	{"name": "Bot Pryce", "team": [342, 94, 159]},      # Lunatone, Shellder, Articuno
	{"name": "Bot Flint", "team": [341, 38, 249]},      # Seviper, Vulpix, Entei
	{"name": "Bot Winona", "team": [362, 423, 386]},    # Tropius, Buizel, Latios
	{"name": "Bot Tobias", "team": [374, 239, 490]}     # Relicanth, Phanpy, Darkrai
]

func get_online_tourney_player_uid() -> String:
	var em = profile_email.strip_edges().to_lower()
	if not em.is_empty():
		return em
	var pid = profile_id.strip_edges().to_lower()
	if not pid.is_empty():
		return pid
	return "local_" + profile_name.strip_edges().to_lower().replace(" ", "_")

func _find_catalog_entry_by_name(p_name: String) -> Dictionary:
	var target = p_name.strip_edges().to_lower()
	if target.is_empty():
		return {}
	for cid in pokemon_catalog.keys():
		var e = pokemon_catalog[cid]
		if str(e.get("name", "")).strip_edges().to_lower() == target:
			return e
	return {}

func get_pokemon_evo_line_info(pkmn_id: int) -> Dictionary:
	var cat = pokemon_catalog.get(pkmn_id, {})
	if cat.is_empty():
		return {"phases": 0, "final_tier": "D", "is_basic_form": false, "is_legendary": false, "bst": 0}
	var st = str(cat.get("stage", "Basic")).strip_edges().to_lower()
	var rar = str(cat.get("rarity", "Common")).strip_edges().to_lower()
	var ev_from = str(cat.get("evolves_from", "")).strip_edges()
	var is_leg = (st == "legendary") or (rar in ["legendary", "legendaria", "legendario"])
	var is_boss = (st == "boss") or (rar == "boss") or (pkmn_id in ALL_BOSS_IDS) or (pkmn_id == CRYSTAL_ONIX_ID) or (pkmn_id == RED_GYARADOS_BOSS_ID)
	var is_basic_form = (ev_from == "" and (st == "basic" or is_leg) and not is_boss)
	var bst = int(cat.get("hp", 0)) + int(cat.get("attack", 0)) + int(cat.get("defense", 0)) + int(cat.get("speed", 0))

	# Walk forward through evolutions to compute phase count and highest final tier
	var tier_rank = {"D": 0, "C": 1, "B": 2, "A": 3, "S": 4, "S+": 5}
	var best_final_tier = str(cat.get("tier", "C")).strip_edges().to_upper()
	var max_phases = 1

	var queue: Array = [[cat, 1]]
	var visited: Dictionary = {str(cat.get("name", "")).to_lower(): true}
	while not queue.is_empty():
		var pair = queue.pop_front()
		var cur: Dictionary = pair[0]
		var depth: int = int(pair[1])
		var ev_to_raw = str(cur.get("evolves_to", "")).strip_edges()
		if ev_to_raw == "":
			if depth > max_phases:
				max_phases = depth
				best_final_tier = str(cur.get("tier", "C")).strip_edges().to_upper()
			elif depth == max_phases:
				var ct = str(cur.get("tier", "C")).strip_edges().to_upper()
				if tier_rank.get(ct, 0) > tier_rank.get(best_final_tier, 0):
					best_final_tier = ct
		else:
			var parts = ev_to_raw.replace("|", ",").split(",")
			var branched = false
			for part in parts:
				var n_name = part.strip_edges()
				if n_name == "" or visited.has(n_name.to_lower()):
					continue
				var next_entry = _find_catalog_entry_by_name(n_name)
				if not next_entry.is_empty():
					visited[n_name.to_lower()] = true
					queue.append([next_entry, depth + 1])
					branched = true
			if not branched and depth > max_phases:
				max_phases = depth
				best_final_tier = str(cur.get("tier", "C")).strip_edges().to_upper()

	return {
		"phases": max_phases,
		"final_tier": best_final_tier,
		"tier": str(cat.get("tier", "C")).strip_edges().to_upper(),
		"is_basic_form": is_basic_form,
		"is_legendary": is_leg,
		"is_boss": is_boss,
		"bst": bst
	}

func get_pokemon_tourney_slot_category(pkmn_id: int) -> String:
	var info = get_pokemon_evo_line_info(pkmn_id)
	if bool(info.get("is_boss", false)):
		return "BOSS_INVALID"
	if not bool(info.get("is_basic_form", false)):
		return "EVOLVED_INVALID"
	var phases = int(info.get("phases", 1))
	var final_tier = str(info.get("final_tier", "C"))
	var base_tier = str(info.get("tier", "C"))
	var is_leg = bool(info.get("is_legendary", false))
	var bst = int(info.get("bst", 0))

	# Rule 3: Legendary OR 3-phase Pokémon whose final form is High Tier (S / S+)
	if is_leg:
		return "HIGH_ACE"
	if phases >= 3 and final_tier in ["S", "S+"]:
		return "HIGH_ACE"

	# Rule 1: Single-stage High-Stat Basic (Tier A/S/S+ or BST >= 195)
	if phases == 1 and (base_tier in ["A", "S", "S+"] or bst >= 195):
		return "HIGH_BASIC"

	# Rule 2: 2- or 3-phase Pokémon of Mid Tier (Final tier A, B, or C)
	if phases >= 2 and final_tier in ["A", "B", "C"]:
		return "MID_EVO"

	return "UNQUALIFIED"

func validate_online_tourney_team(team_ids: Array, require_unlocked: bool = true) -> Dictionary:
	var errors: Array[String] = []
	var has_high_basic = false
	var has_mid_evo = false
	var has_high_ace = false
	var slot_tags: Dictionary = {}
	var seen_ids: Dictionary = {}

	for raw_id in team_ids:
		var cid = int(raw_id)
		var cat = pokemon_catalog.get(cid, {})
		var cname = str(cat.get("name", "#%d" % cid))
		if seen_ids.has(cid):
			errors.append(tr_text("Duplicate Pokémon not allowed: %s", "No se permiten repetidos: %s") % cname)
			continue
		seen_ids[cid] = true
		if require_unlocked and not is_pokemon_unlocked(cid):
			errors.append(tr_text("%s is not unlocked.", "%s no está desbloqueado.") % cname)
			continue
		var t_path = get_evolution_path_from_root(cid)
		var base_id = t_path[0] if not t_path.is_empty() else cid
		if require_unlocked and not is_valid_evolution_mode_target(cid, false, false):
			errors.append(tr_text("%s requires its Basic & pre-evolutions unlocked.", "%s requiere tener desbloqueadas su forma Básica y pre-evoluciones.") % cname)
			continue
		var role = get_pokemon_tourney_slot_category(base_id)
		slot_tags[cid] = role
		if role == "BOSS_INVALID":
			errors.append(tr_text("%s (Boss) is banned in Online Tourney.", "%s (Jefe) está prohibido en Torneo Online.") % cname)
		elif role == "EVOLVED_INVALID":
			errors.append(tr_text("%s must enter in its Basic unevolved form!", "¡%s debe entrar en su forma Básica sin evolucionar!") % cname)
		elif role == "UNQUALIFIED":
			errors.append(tr_text("%s does not fit any Online Tourney slot rule.", "%s no cumple ninguna de las 3 reglas del Torneo.") % cname)
		elif role == "HIGH_BASIC":
			if not has_high_basic:
				has_high_basic = true
			else:
				errors.append(tr_text("Only 1 High-Stat Basic allowed (%s).", "Solo se permite 1 Básico de stats altos (%s).") % cname)
		elif role == "MID_EVO":
			if not has_mid_evo:
				has_mid_evo = true
			else:
				errors.append(tr_text("Only 1 Mid-Tier 2/3-Phase Basic allowed (%s).", "Solo se permite 1 Pokémon de 2-3 fases Tier Medio (%s).") % cname)
		elif role == "HIGH_ACE":
			if not has_high_ace:
				has_high_ace = true
			else:
				errors.append(tr_text("Only 1 Legendary or High-Tier 3-Phase Basic allowed (%s).", "Solo se permite 1 Legendario o 3 fases Tier Alto (%s).") % cname)

	if team_ids.size() != 3:
		errors.append(tr_text("Must select exactly 3 Pokémon (%d/3).", "Debes elegir exactamente 3 Pokémon (%d/3).") % team_ids.size())
	if not has_high_basic:
		errors.append(tr_text("Missing Slot 1: High-Stat single-stage Basic (Tier A).", "Falta Espacio 1: Básico de altos stats (Tier A)."))
	if not has_mid_evo:
		errors.append(tr_text("Missing Slot 2: Basic of a Mid-Tier 2 or 3-phase line.", "Falta Espacio 2: Básico de 2 o 3 fases de Tier Medio."))
	if not has_high_ace:
		errors.append(tr_text("Missing Slot 3: Legendary or Basic of a High-Tier (S/S+) 3-phase line.", "Falta Espacio 3: Legendario o Básico de 3 fases Tier Alto (S/S+)."))

	var is_valid = (team_ids.size() == 3 and has_high_basic and has_mid_evo and has_high_ace and errors.is_empty())
	return {
		"valid": is_valid,
		"has_high_basic": has_high_basic,
		"has_mid_evo": has_mid_evo,
		"has_high_ace": has_high_ace,
		"errors": errors,
		"slot_tags": slot_tags
	}

func init_online_tourney_team_state(team_ids: Array) -> void:
	online_tourney_team_state.clear()
	for raw_id in team_ids:
		var target_id = int(raw_id)
		var path = get_evolution_path_from_root(target_id)
		var basic_id = path[0] if not path.is_empty() else target_id
		var inst = create_pokemon_instance(basic_id)
		if inst:
			var entry := {
				"id": basic_id,
				"target_evo_id": target_id,
				"evo_path": path.duplicate(),
				"name": inst.name,
				"stage": inst.stage,
				"type": inst.type,
				"speed": inst.speed,
				"texture_path": inst.texture_path,
				"max_hp": inst.max_hp,
				"current_hp": inst.max_hp,
				"current_exp": 0,
				"burn_turns": 0,
				"is_poisoned": false,
				"is_flinched": false,
				"held_item": ""
			}
			entry["max_exp"] = get_required_exp_for_team_member(entry)
			online_tourney_team_state.append(entry)
	online_tourney_earned_diamonds = 0
	online_tourney_earned_gold = 0
	online_tourney_prize_claimed = false

func heal_online_tourney_team_full() -> void:
	for p in online_tourney_team_state:
		var cid = int(p.get("id", -1))
		var inst = create_pokemon_instance(cid)
		if inst:
			p["max_hp"] = inst.max_hp
			p["current_hp"] = inst.max_hp
			p["name"] = inst.name
			p["stage"] = inst.stage
			p["type"] = inst.type
			p["speed"] = inst.speed
			p["texture_path"] = inst.texture_path
			p["max_exp"] = inst.get_required_exp()
		else:
			p["current_hp"] = int(p.get("max_hp", 50))
		p["burn_turns"] = 0
		p["is_poisoned"] = false
		p["is_flinched"] = false

func award_online_tourney_post_match_exp(won: bool) -> void:
	# Award generous tourney EXP so Basic -> Stage 1 after QF and Stage 1 -> Stage 2 after SF
	for p in online_tourney_team_state:
		var req = get_required_exp_for_team_member(p)
		if req > 0:
			var cur = int(p.get("current_exp", 0))
			var gain = req if won else int(ceil(float(req) * 0.75))
			p["current_exp"] = min(req, cur + gain)
			p["max_exp"] = req
		else:
			p["max_exp"] = 0

func evolve_online_tourney_member(team_idx: int, next_evo_id: int) -> bool:
	if team_idx < 0 or team_idx >= online_tourney_team_state.size():
		return false
	var target_inst = create_pokemon_instance(next_evo_id)
	if not target_inst:
		return false
	var prev = online_tourney_team_state[team_idx]
	var locked_target = int(prev.get("target_evo_id", -1))
	var locked_path = prev.get("evo_path", [])
	var updated := {
		"id": next_evo_id,
		"target_evo_id": locked_target,
		"evo_path": locked_path.duplicate() if locked_path is Array else [],
		"name": target_inst.name,
		"stage": target_inst.stage,
		"type": target_inst.type,
		"speed": target_inst.speed,
		"texture_path": target_inst.texture_path,
		"max_hp": target_inst.max_hp,
		"current_hp": target_inst.max_hp,
		"current_exp": 0,
		"burn_turns": 0,
		"is_poisoned": false,
		"is_flinched": false,
		"held_item": str(prev.get("held_item", ""))
	}
	updated["max_exp"] = get_required_exp_for_team_member(updated)
	online_tourney_team_state[team_idx] = updated
	return true

func get_online_tourney_team_ids() -> Array[int]:
	var ids: Array[int] = []
	for p in online_tourney_team_state:
		ids.append(int(p.get("id", 0)))
	return ids

func evolve_bot_team_for_round(base_team_ids: Array, round_num: int) -> Array[int]:
	# Round 1 (QF): Basic forms | Round 2 (SF): evolve 1 step | Round 3 (Final/3rd): evolve up to 2 steps
	var steps = clampi(round_num - 1, 0, 2)
	var out: Array[int] = []
	for raw_id in base_team_ids:
		var cur_id = int(raw_id)
		for _s in range(steps):
			var cat = pokemon_catalog.get(cur_id, {})
			var ev_raw = str(cat.get("evolves_to", "")).strip_edges()
			if ev_raw == "":
				break
			var opts = ev_raw.replace("|", ",").split(",")
			if opts.size() > 0:
				var pick_name = opts[0].strip_edges()
				var nxt = _find_catalog_entry_by_name(pick_name)
				if not nxt.is_empty():
					cur_id = int(nxt.get("id", cur_id))
				else:
					break
		out.append(cur_id)
	return out

func get_tourney_next_evo_options(pkmn_id: int) -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var cat = pokemon_catalog.get(pkmn_id, {})
	var ev_raw = str(cat.get("evolves_to", "")).strip_edges()
	if ev_raw == "":
		return options
	for part in ev_raw.replace("|", ",").split(","):
		var n_name = part.strip_edges()
		if n_name == "":
			continue
		var nxt = _find_catalog_entry_by_name(n_name)
		if not nxt.is_empty():
			options.append(nxt)
	return options

func claim_online_tourney_podium_reward(placement: int) -> Dictionary:
	if online_tourney_prize_claimed:
		return {"diamonds": 0, "shiny_tokens": 0}
	online_tourney_prize_claimed = true
	var granted_diamonds = 0
	var tokens = 0
	if placement == 1:
		granted_diamonds = ONLINE_TOURNEY_PRIZE_1ST_DIAMONDS
		tokens = 1
	elif placement == 2:
		granted_diamonds = ONLINE_TOURNEY_PRIZE_2ND_DIAMONDS
	elif placement == 3:
		granted_diamonds = ONLINE_TOURNEY_PRIZE_3RD_DIAMONDS
	if granted_diamonds > 0:
		player_diamonds += granted_diamonds
	if tokens > 0:
		player_shiny_tokens += tokens
	save_profile()
	return {"diamonds": granted_diamonds, "shiny_tokens": tokens}

func reset_online_tourney_runtime() -> void:
	is_online_tourney_mode = false
	online_tourney_return_to_camp = false
	online_tourney_code = ""
	online_tourney_match_index = -1
	online_tourney_opponent_uid = ""
	online_tourney_opponent_name = ""
	online_tourney_opponent_is_bot = false
	online_tourney_team_state.clear()
	online_tourney_earned_diamonds = 0
	online_tourney_earned_gold = 0
	online_tourney_prize_claimed = false
	online_tourney_last_match_won = false
	online_tourney_last_match_finished = false

# Dictionary: String(root_id) -> { "level": int (1..10), "nature": String }
var player_line_upgrades: Dictionary = {}

var player_card_stocks: Dictionary = {} # int pkmn_id -> int stock_count

func get_card_stock(pkmn_id: int) -> int:
	if player_card_stocks.has(pkmn_id):
		return int(player_card_stocks[pkmn_id])
	if pkmn_id in player_unlocked_ids:
		return 1
	return 0

func add_card_copy(pkmn_id: int) -> int:
	var current = get_card_stock(pkmn_id)
	var new_count = current + 1
	player_card_stocks[pkmn_id] = new_count
	if not (pkmn_id in player_unlocked_ids):
		unlock_pokemon(pkmn_id)
	card_stocks_changed.emit()
	return new_count

func get_recycle_candy_value(rarity_str: String) -> int:
	var r = rarity_str.strip_edges().to_lower()
	if r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]:
		return 40
	elif r in ["epic", "epica", "epico", "sr", "super rare"]:
		return 15
	elif r in ["rare", "rara", "raro", "r"]:
		return 5
	elif r in ["uncommon", "poco común", "poco comun"]:
		return 2
	else: # Common / Starter
		return 1

func get_hidden_shop_candy_cost(rarity_str: String) -> int:
	return get_recycle_candy_value(rarity_str) * 10

func get_duplicate_cards() -> Array[Dictionary]:
	var dupes: Array[Dictionary] = []
	for id in player_unlocked_ids:
		var count = get_card_stock(id)
		if count > 1:
			var card_info = pokemon_catalog.get(id, {}).duplicate()
			card_info["stock"] = count
			card_info["dupes_count"] = count - 1
			card_info["candy_value"] = get_recycle_candy_value(str(card_info.get("rarity", "Common")))
			dupes.append(card_info)
	return dupes

func recycle_card_copy(pkmn_id: int) -> int:
	var current = get_card_stock(pkmn_id)
	if current <= 1:
		return 0
	player_card_stocks[pkmn_id] = current - 1
	var cat = pokemon_catalog.get(pkmn_id, {})
	var candies = get_recycle_candy_value(str(cat.get("rarity", "Common")))
	player_rare_candies += candies
	card_stocks_changed.emit()
	add_daily_mission_progress("recycle_cards", 1)
	save_profile()
	return candies

func recycle_all_copies_of_card(pkmn_id: int) -> Dictionary:
	var current = get_card_stock(pkmn_id)
	if current <= 1:
		return { "recycled_count": 0, "candies_earned": 0 }
	var excess = current - 1
	var cat = pokemon_catalog.get(pkmn_id, {})
	var val = get_recycle_candy_value(str(cat.get("rarity", "Common")))
	var total_candies = excess * val
	player_card_stocks[pkmn_id] = 1
	player_rare_candies += total_candies
	card_stocks_changed.emit()
	add_daily_mission_progress("recycle_cards", excess)
	save_profile()
	return {
		"recycled_count": excess,
		"candies_earned": total_candies
	}

func recycle_all_duplicates() -> Dictionary:
	var total_recycled = 0
	var total_candies = 0
	for id in player_unlocked_ids:
		var count = get_card_stock(id)
		if count > 1:
			var excess = count - 1
			var cat = pokemon_catalog.get(id, {})
			var val = get_recycle_candy_value(str(cat.get("rarity", "Common")))
			total_recycled += excess
			total_candies += excess * val
			player_card_stocks[id] = 1
	if total_candies > 0:
		player_rare_candies += total_candies
		card_stocks_changed.emit()
		add_daily_mission_progress("recycle_cards", total_recycled)
		save_profile()
	return {
		"recycled_count": total_recycled,
		"candies_earned": total_candies
	}

func is_card_excluded_from_hidden_shop(pkmn_id: int) -> bool:
	if is_unique_event_card(pkmn_id):
		return true
	if is_legendary_card(pkmn_id):
		return true
	return false

func buy_card_from_hidden_shop(pkmn_id: int) -> Dictionary:
	if not pokemon_catalog.has(pkmn_id):
		return { "success": false, "message": "Card not found in catalog." }
	if is_card_excluded_from_hidden_shop(pkmn_id):
		return { "success": false, "message": tr_text("Legendary, Boss, and unique event cards cannot be crafted in the Hidden Shop!", "¡Las cartas Legendarias, de Jefe y de eventos únicos no se fabrican en la Tienda Oculta!") }
	var cat = pokemon_catalog[pkmn_id]
	var cost = get_hidden_shop_candy_cost(str(cat.get("rarity", "Common")))
	if player_rare_candies < cost:
		return { "success": false, "message": "Not enough Rare Candies! Requires 🍬 %d Candies." % cost }
	player_rare_candies -= cost
	var new_stock = add_card_copy(pkmn_id)
	save_profile()
	return { "success": true, "message": "Purchased successfully!", "card": cat, "cost": cost, "stock": new_stock }

func get_card_rarity_weight(rarity_str: String) -> int:
	var r = rarity_str.strip_edges().to_lower()
	if r in ["boss", "special"]:
		return 0
	elif r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]:
		return 3
	elif r in ["epic", "epica", "epico", "sr", "super rare"]:
		return 8
	elif r in ["rare", "rara", "raro", "r"]:
		return 18
	elif r in ["uncommon", "poco común", "poco comun"]:
		return 35
	else: # Common / Starter
		return 65

func get_rarity_display_info(rarity_str: String) -> Dictionary:
	var r = rarity_str.strip_edges().to_lower()
	if r in ["boss", "jefe"]:
		return { "name": "Boss", "stars": "👑⭐⭐⭐⭐", "color": Color("#00E5FF"), "border": Color("#80D8FF") }
	elif r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]:
		return { "name": "Legendary", "stars": "⭐⭐⭐⭐", "color": Color("#FFD700"), "border": Color("#FFE066") }
	elif r in ["epic", "epica", "epico", "sr", "super rare"]:
		return { "name": "Epic", "stars": "⭐⭐⭐", "color": Color("#BA68C8"), "border": Color("#CE93D8") }
	elif r in ["rare", "rara", "raro", "r"]:
		return { "name": "Rare", "stars": "⭐⭐", "color": Color("#29B6F6"), "border": Color("#81D4FA") }
	elif r in ["uncommon", "poco común", "poco comun"]:
		return { "name": "Uncommon", "stars": "✦✦", "color": Color("#66BB6A"), "border": Color("#81C784") }
	elif r in ["initial", "inicial", "starter"]:
		return { "name": "Starter", "stars": "⭐", "color": Color("#4DD0E1"), "border": Color("#80DEEA") }
	else:
		return { "name": "Common", "stars": "⚪", "color": Color("#B0BEC5"), "border": Color("#90A4AE") }

func get_rarity_sort_rank(rarity_str: String) -> int:
	var r = rarity_str.strip_edges().to_lower()
	if r in ["boss", "jefe"]:
		return 0
	elif r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]:
		return 1
	elif r in ["epic", "epica", "epico", "sr", "super rare"]:
		return 2
	elif r in ["rare", "rara", "raro", "r"]:
		return 3
	elif r in ["uncommon", "poco común", "poco comun"]:
		return 4
	elif r in ["initial", "inicial", "starter"]:
		return 5
	else:
		return 6

func get_tier_color(tier_str: String) -> Color:
	match tier_str.strip_edges().to_upper():
		"S+":
			return Color("#E040FB") # Vivid Magenta / God Tier
		"S":
			return Color("#FFD700") # Pure Gold / Elite
		"A":
			return Color("#00E676") # Emerald Green / Competitive
		"B":
			return Color("#00B0FF") # Electric Blue / Solid
		"C":
			return Color("#FF9100") # Amber / Mid
		"D":
			return Color("#90A4AE") # Cool Slate / Early
		_:
			return Color("#CBD5E1")

# --- SISTEMA DE RECOMPENSAS Y MISIONES DIARIAS ---
signal daily_rewards_changed()

var daily_login_last_date: String = "" # "YYYY-MM-DD"
var daily_login_streak: int = 1 # 1 a 7
var daily_login_claimed_today: bool = false

var daily_missions_date: String = "" # "YYYY-MM-DD"
var daily_missions: Array[Dictionary] = []
var daily_bonus_chest_claimed: bool = false

const DAILY_LOGIN_CALENDAR: Array[Dictionary] = [
	{ "day": 1, "diamonds": 5,  "candies": 0,  "label": "5 💎" },
	{ "day": 2, "diamonds": 0,  "candies": 15, "label": "15 🍬" },
	{ "day": 3, "diamonds": 10, "candies": 0,  "label": "10 💎" },
	{ "day": 4, "diamonds": 0,  "candies": 25, "label": "25 🍬" },
	{ "day": 5, "diamonds": 15, "candies": 0,  "label": "15 💎" },
	{ "day": 6, "diamonds": 0,  "candies": 40, "label": "40 🍬" },
	{ "day": 7, "diamonds": 0,  "candies": 0,  "pack": "special", "label": "Special Pack 🎁" }
]

const DAILY_MISSION_POOL: Array[Dictionary] = [
	{
		"id": "win_battles",
		"icon": "⚔️",
		"title": "Campaign Victory",
		"desc": "Win 2 Battles in Campaign (Adventure or Tournament)",
		"type": "win_battles",
		"target": 2,
		"reward_diamonds": 6
	},
	{
		"id": "clear_stage",
		"icon": "🗺️",
		"title": "Frontier Explorer",
		"desc": "Clear 2 Stages in Campaign Adventure",
		"type": "clear_stage",
		"target": 2,
		"reward_diamonds": 7
	},
	{
		"id": "defeat_pokemon",
		"icon": "🥊",
		"title": "Rival Crusher",
		"desc": "Knock out 5 rival Pokémon in Campaign",
		"type": "defeat_pokemon",
		"target": 5,
		"reward_diamonds": 6
	},
	{
		"id": "defeat_gym",
		"icon": "🏆",
		"title": "Tournament Contender",
		"desc": "Defeat 2 Trainers in Campaign Tournament",
		"type": "defeat_gym",
		"target": 2,
		"reward_diamonds": 7
	},
	{
		"id": "super_effective",
		"icon": "💥",
		"title": "Type Mastery",
		"desc": "Land 4 Super Effective attacks in Campaign",
		"type": "super_effective",
		"target": 4,
		"reward_diamonds": 6
	},
	{
		"id": "play_moves",
		"icon": "🎯",
		"title": "Combat Tactics",
		"desc": "Execute 8 Moves in Campaign Battles",
		"type": "play_moves",
		"target": 8,
		"reward_diamonds": 5
	},
	{
		"id": "recharge_energy",
		"icon": "⚡",
		"title": "Energy Surge",
		"desc": "Recharge Energy 4 times in Campaign Battles",
		"type": "recharge_energy",
		"target": 4,
		"reward_diamonds": 5
	},
	{
		"id": "switch_pkmn",
		"icon": "🔄",
		"title": "Tactical Rotation",
		"desc": "Switch Pokémon from Bench 3 times in Campaign",
		"type": "switch_pkmn",
		"target": 3,
		"reward_diamonds": 5
	},
	{
		"id": "heal_hp",
		"icon": "🩹",
		"title": "Combat Recovery",
		"desc": "Recover HP 3 times in Campaign (Moves, Potions or Camp)",
		"type": "heal_hp",
		"target": 3,
		"reward_diamonds": 6
	},
	{
		"id": "use_camp_items",
		"icon": "🎒",
		"title": "Field Support",
		"desc": "Use 2 Items in Campaign (Bag or Camp)",
		"type": "use_camp_items",
		"target": 2,
		"reward_diamonds": 5
	},
	{
		"id": "buy_camp_shop",
		"icon": "🏪",
		"title": "Camp Provisioner",
		"desc": "Purchase 2 Items from the Camp Shop",
		"type": "buy_camp_shop",
		"target": 2,
		"reward_diamonds": 5
	},
	{
		"id": "earn_gold",
		"icon": "💰",
		"title": "Bounty Hunter",
		"desc": "Earn 150 Gold in Campaign Combat",
		"type": "earn_gold",
		"target": 150,
		"reward_diamonds": 6
	},
	{
		"id": "camp_evolution",
		"icon": "🌟",
		"title": "Camp Evolution",
		"desc": "Evolve 1 Pokémon in Camp during a Campaign run",
		"type": "camp_evolution",
		"target": 1,
		"reward_diamonds": 8
	}
]

func check_and_update_daily_system(allow_save: bool = true) -> void:
	var today = Time.get_date_string_from_system()
	var dirty = false
	
	# 1. Calendario de Login Diario
	if daily_login_last_date != today:
		if daily_login_last_date == "":
			daily_login_streak = 1
			daily_login_claimed_today = false
		else:
			if daily_login_claimed_today:
				daily_login_streak = (daily_login_streak % 7) + 1
			daily_login_claimed_today = false
		daily_login_last_date = today
		dirty = true
		
	# 2. Misiones Diarias (100% exclusivas de Campaña)
	var has_legacy_mission = false
	for m in daily_missions:
		var m_id = m.get("id", "")
		var found = false
		for p in DAILY_MISSION_POOL:
			if p["id"] == m_id:
				found = true
				break
		if not found:
			has_legacy_mission = true
			break
			
	if daily_missions_date != today or daily_missions.is_empty() or has_legacy_mission:
		_generate_daily_missions()
		daily_bonus_chest_claimed = false
		daily_missions_date = today
		dirty = true
		
	if dirty:
		if allow_save:
			save_profile(true, false)
		daily_rewards_changed.emit()

func _generate_daily_missions() -> void:
	var available = DAILY_MISSION_POOL.duplicate()
	available.shuffle()
	daily_missions.clear()
	for i in range(min(3, available.size())):
		var t = available[i]
		daily_missions.append({
			"id": t["id"],
			"icon": t["icon"],
			"title": t["title"],
			"desc": t["desc"],
			"type": t["type"],
			"current": 0,
			"target": t["target"],
			"reward_diamonds": t["reward_diamonds"],
			"claimed": false
		})

func swap_daily_mission(mission_index: int) -> Dictionary:
	if mission_index < 0 or mission_index >= daily_missions.size():
		return { "success": false, "message": "Invalid mission index." }
		
	var m = daily_missions[mission_index]
	if m.get("claimed", false):
		return { "success": false, "message": "Cannot swap an already claimed mission." }
		
	if player_diamonds < 1:
		return { "success": false, "message": "Not enough Diamonds! Requires 💎 1." }
		
	player_diamonds -= 1
	
	var active_ids = []
	for existing in daily_missions:
		active_ids.append(existing.get("id", ""))
		
	var candidates = []
	for c in DAILY_MISSION_POOL:
		if not (c["id"] in active_ids):
			candidates.append(c)
			
	if candidates.is_empty():
		for c in DAILY_MISSION_POOL:
			if c["id"] != m.get("id", ""):
				candidates.append(c)
				
	candidates.shuffle()
	var new_t = candidates[0]
	var new_mission = {
		"id": new_t["id"],
		"icon": new_t["icon"],
		"title": new_t["title"],
		"desc": new_t["desc"],
		"type": new_t["type"],
		"current": 0,
		"target": new_t["target"],
		"reward_diamonds": new_t["reward_diamonds"],
		"claimed": false
	}
	daily_missions[mission_index] = new_mission
	save_profile()
	daily_rewards_changed.emit()
	play_combat_sfx("switch")
	return { "success": true, "message": "Mission swapped!", "new_mission": new_mission }

func claim_daily_login_reward() -> Dictionary:
	check_and_update_daily_system()
	if daily_login_claimed_today:
		return { "success": false, "message": "Today's login reward already claimed!" }
		
	var idx = clampi(daily_login_streak - 1, 0, DAILY_LOGIN_CALENDAR.size() - 1)
	var reward = DAILY_LOGIN_CALENDAR[idx]
	var d_earned = int(reward.get("diamonds", 0))
	var c_earned = int(reward.get("candies", 0))
	var pack_type = str(reward.get("pack", ""))
	var opened_cards: Array[Dictionary] = []
	
	if d_earned > 0:
		player_diamonds += d_earned
	if c_earned > 0:
		player_rare_candies += c_earned
	if pack_type != "":
		if pack_type.to_lower() == "special":
			opened_cards = open_special_booster_pack()
		else:
			opened_cards = open_booster_pack(pack_type, 0)
		
	daily_login_claimed_today = true
	save_profile()
	daily_rewards_changed.emit()
	play_combat_sfx("heal")
	return {
		"success": true,
		"diamonds": d_earned,
		"candies": c_earned,
		"pack": pack_type,
		"opened_cards": opened_cards,
		"streak": daily_login_streak
	}

func claim_daily_mission_reward(mission_index: int) -> Dictionary:
	if mission_index < 0 or mission_index >= daily_missions.size():
		return { "success": false, "message": "Invalid mission index." }
		
	var m = daily_missions[mission_index]
	if m.get("claimed", false):
		return { "success": false, "message": "Mission already claimed." }
		
	if m.get("current", 0) < m.get("target", 1):
		return { "success": false, "message": "Mission objective not yet reached." }
		
	m["claimed"] = true
	var reward = int(m.get("reward_diamonds", 5))
	player_diamonds += reward
	save_profile()
	daily_rewards_changed.emit()
	play_combat_sfx("hit_super")
	return { "success": true, "reward_diamonds": reward }

func claim_daily_bonus_chest() -> Dictionary:
	if daily_bonus_chest_claimed:
		return { "success": false, "message": "Daily bonus chest already claimed today." }
		
	if not are_all_daily_missions_claimed():
		return { "success": false, "message": "Must claim all 3 daily missions first!" }
		
	daily_bonus_chest_claimed = true
	player_diamonds += 10
	save_profile()
	daily_rewards_changed.emit()
	play_combat_sfx("heal")
	return { "success": true, "reward_diamonds": 10 }

func are_all_daily_missions_claimed() -> bool:
	if daily_missions.size() < 3:
		return false
	for m in daily_missions:
		if not m.get("claimed", false):
			return false
	return true

func has_any_daily_reward_ready() -> bool:
	check_and_update_daily_system()
	if not daily_login_claimed_today:
		return true
	for m in daily_missions:
		if not m.get("claimed", false) and m.get("current", 0) >= m.get("target", 1):
			return true
	if not daily_bonus_chest_claimed and are_all_daily_missions_claimed():
		return true
	return false

func add_daily_mission_progress(mission_type: String, amount: int = 1) -> void:
	check_and_update_daily_system()
	var any_updated = false
	for m in daily_missions:
		if m.get("type", "") == mission_type and not m.get("claimed", false):
			var cur = m.get("current", 0)
			var target = m.get("target", 1)
			if cur < target:
				m["current"] = mini(cur + amount, target)
				any_updated = true
				print("Daily Mission Progress [%s]: %d/%d" % [m.get("title", ""), m["current"], target])
	if any_updated:
		save_profile()
		daily_rewards_changed.emit()

# --- PREFERENCIAS DE COMBATE ---
var battle_speed_index: int = 0 # 0=1x, 1=1.5x, 2=2x, 3=3x

# --- MATERIALES Y EFECTOS FOIL HOLOGRÁFICOS ---
var card_foil_shader: Shader = null
var boss_card_foil_shader: Shader = null

const GYM_LEADER_ACES: Array[String] = [
	"Onix", "Starmie", "Raichu", "Vileplume", "Venomoth", "Weezing", "Alakazam", "Arcanine", "Rhydon",
	"Pidgeotto", "Scyther", "Miltank", "Gengar", "Poliwrath", "Steelix", "Piloswine", "Kingdra",
	"Nosepass", "Hariyama", "Manectric", "Torkoal", "Slaking", "Altaria", "Claydol", "Milotic",
	"Cranidos", "Roserade", "Lucario", "Floatzel", "Mismagius", "Bastiodon", "Abomasnow", "Electivire"
]

const ELITE_FOUR_ACES: Array[String] = [
	"Lapras", "Machamp", "Dragonite", "Xatu", "Crobat", "Houndoom", "Metagross", "Salamence", "Milotic", "Garchomp", "Lucario", "Togekiss"
]

func is_gym_leader_ace(pkmn_data) -> bool:
	if pkmn_data == null:
		return false
	if pkmn_data is Dictionary:
		if pkmn_data.get("is_gym_leader_ace", false) or pkmn_data.get("foil_type", "") in ["gym_leader_ace", "gym_ace"]:
			return true
		var name = str(pkmn_data.get("name", ""))
		return pkmn_data.get("is_boss", false) and (name in GYM_LEADER_ACES)
	elif pkmn_data is Object:
		if ("is_gym_leader_ace" in pkmn_data and pkmn_data.is_gym_leader_ace) or ("foil_type" in pkmn_data and pkmn_data.foil_type in ["gym_leader_ace", "gym_ace"]):
			return true
		var name = pkmn_data.name if "name" in pkmn_data else ""
		var is_b = pkmn_data.is_boss if "is_boss" in pkmn_data else false
		return is_b and (name in GYM_LEADER_ACES)
	return false

func is_elite_four_ace(pkmn_data) -> bool:
	if pkmn_data == null:
		return false
	if pkmn_data is Dictionary:
		if pkmn_data.get("is_elite_four_ace", false) or pkmn_data.get("foil_type", "") in ["elite_four_ace", "elite_ace", "champion_ace"]:
			return true
		var name = str(pkmn_data.get("name", ""))
		return pkmn_data.get("is_elite_four", false) and (name in ELITE_FOUR_ACES)
	elif pkmn_data is Object:
		if ("is_elite_four_ace" in pkmn_data and pkmn_data.is_elite_four_ace) or ("foil_type" in pkmn_data and pkmn_data.foil_type in ["elite_four_ace", "elite_ace", "champion_ace"]):
			return true
		var name = pkmn_data.name if "name" in pkmn_data else ""
		var is_e4 = pkmn_data.is_elite_four if "is_elite_four" in pkmn_data else false
		return is_e4 and (name in ELITE_FOUR_ACES)
	return false

func get_card_foil_shader() -> Shader:
	if not card_foil_shader:
		if ResourceLoader.exists("res://assets/shaders/card_foil.gdshader"):
			card_foil_shader = load("res://assets/shaders/card_foil.gdshader")
	return card_foil_shader

func get_boss_card_foil_shader() -> Shader:
	if not boss_card_foil_shader:
		if ResourceLoader.exists("res://assets/shaders/boss_card_foil.gdshader"):
			boss_card_foil_shader = load("res://assets/shaders/boss_card_foil.gdshader")
	return boss_card_foil_shader

func create_card_foil_material(rarity_str: String) -> ShaderMaterial:
	var r = rarity_str.strip_edges().to_lower()
	if r in ["boss", "jefe", "special_boss", "crystal onix"]:
		var bs = get_boss_card_foil_shader()
		if bs:
			var mat = ShaderMaterial.new()
			mat.shader = bs
			mat.set_shader_parameter("star_scale", 16.0)
			mat.set_shader_parameter("star_intensity", 1.45)
			mat.set_shader_parameter("star_density", 0.75)
			mat.set_shader_parameter("shimmer_speed", 0.95)
			mat.set_shader_parameter("sheen_width", 0.24)
			mat.set_shader_parameter("sheen_angle", 0.65)
			mat.set_shader_parameter("boss_primary_color", Color(0.45, 0.85, 1.0, 0.85))
			mat.set_shader_parameter("boss_accent_color", Color(0.78, 0.55, 1.0, 0.75))
			mat.set_shader_parameter("star_glow_color", Color(0.95, 1.0, 1.0, 1.0))
			mat.set_shader_parameter("ambient_glow", 0.12)
			mat.set_shader_parameter("rainbow_prismatic", 0.55)
			return mat

	var s = get_card_foil_shader()
	if not s:
		return null
		
	if r in ["rare", "rara", "raro", "r"]:
		var mat = ShaderMaterial.new()
		mat.shader = s
		mat.set_shader_parameter("foil_style", 0) # 0 = Rare: Brillo metálico plateado puro, sin estrellas ni arcoíris
		mat.set_shader_parameter("foil_color_1", Color("#E6F2FF", 0.65))
		mat.set_shader_parameter("foil_color_2", Color("#FFFFFF", 0.50))
		mat.set_shader_parameter("sheen_width", 0.16)
		mat.set_shader_parameter("rainbow_mix", 0.0)
		mat.set_shader_parameter("sparkle_strength", 0.0)
		mat.set_shader_parameter("ambient_foil", 0.02)
		mat.set_shader_parameter("intensity", 0.75)
		mat.set_shader_parameter("shimmer_speed", 0.85)
		return mat
	elif r in ["epic", "epica", "epico", "sr", "super rare"]:
		var mat = ShaderMaterial.new()
		mat.shader = s
		mat.set_shader_parameter("foil_style", 1) # 1 = Epic: Barrido cósmico violeta/turquesa con estrellas sutiles
		mat.set_shader_parameter("foil_color_1", Color("#BA68C8", 0.70))
		mat.set_shader_parameter("foil_color_2", Color("#00E5FF", 0.55))
		mat.set_shader_parameter("sheen_width", 0.22)
		mat.set_shader_parameter("rainbow_mix", 0.35)
		mat.set_shader_parameter("sparkle_strength", 0.45)
		mat.set_shader_parameter("sparkle_density", 0.85)
		mat.set_shader_parameter("ambient_foil", 0.10)
		mat.set_shader_parameter("intensity", 0.85)
		mat.set_shader_parameter("shimmer_speed", 1.0)
		return mat
	elif r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]:
		var mat = ShaderMaterial.new()
		mat.shader = s
		mat.set_shader_parameter("foil_style", 2) # 2 = Legendary: Supernova dorada radiante, prisma arcoíris completo y lluvia de estrellas
		mat.set_shader_parameter("foil_color_1", Color("#FFD700", 0.90))
		mat.set_shader_parameter("foil_color_2", Color("#FF6D00", 0.75))
		mat.set_shader_parameter("sheen_width", 0.30)
		mat.set_shader_parameter("rainbow_mix", 0.75)
		mat.set_shader_parameter("sparkle_strength", 0.95)
		mat.set_shader_parameter("sparkle_density", 0.70)
		mat.set_shader_parameter("ambient_foil", 0.22)
		mat.set_shader_parameter("intensity", 1.20)
		mat.set_shader_parameter("shimmer_speed", 1.25)
		return mat
	elif r in ["showcase", "holo_common", "subtle"]:
		var mat = ShaderMaterial.new()
		mat.shader = s
		mat.set_shader_parameter("foil_style", 0) # Estilo plateado / prisma sutil
		mat.set_shader_parameter("foil_color_1", Color("#E0F7FA", 0.60))
		mat.set_shader_parameter("foil_color_2", Color("#FFFFFF", 0.45))
		mat.set_shader_parameter("sheen_width", 0.18)
		mat.set_shader_parameter("rainbow_mix", 0.20)
		mat.set_shader_parameter("sparkle_strength", 0.20)
		mat.set_shader_parameter("ambient_foil", 0.05)
		mat.set_shader_parameter("intensity", 0.70)
		mat.set_shader_parameter("shimmer_speed", 0.85)
		return mat
	elif r in ["gym_leader_ace", "gym_ace", "gym_leader", "as_gimnasio", "lider_as", "gym"]:
		var mat = ShaderMaterial.new()
		mat.shader = s
		mat.set_shader_parameter("foil_style", 3) # 3 = Gym Leader Ace: Emblema de Medalla en haz cruzado, ámbar dorado y cian
		mat.set_shader_parameter("foil_color_1", Color("#FFD54F", 0.90))
		mat.set_shader_parameter("foil_color_2", Color("#00E5FF", 0.70))
		mat.set_shader_parameter("sheen_width", 0.25)
		mat.set_shader_parameter("rainbow_mix", 0.45)
		mat.set_shader_parameter("sparkle_strength", 0.85)
		mat.set_shader_parameter("sparkle_density", 0.72)
		mat.set_shader_parameter("ambient_foil", 0.16)
		mat.set_shader_parameter("intensity", 1.15)
		mat.set_shader_parameter("shimmer_speed", 1.10)
		return mat
	elif r in ["elite_four_ace", "elite_ace", "elite_four", "as_alto_mando", "alto_mando_as", "champion_ace", "campeon_as", "elite"]:
		var mat = ShaderMaterial.new()
		mat.shader = s
		mat.set_shader_parameter("foil_style", 4) # 4 = Elite Four Ace: Corona de Campeón, carmesí rubí y violeta imperial supremo
		mat.set_shader_parameter("foil_color_1", Color("#FF1744", 0.94))
		mat.set_shader_parameter("foil_color_2", Color("#7C4DFF", 0.82))
		mat.set_shader_parameter("sheen_width", 0.32)
		mat.set_shader_parameter("rainbow_mix", 0.85)
		mat.set_shader_parameter("sparkle_strength", 1.0)
		mat.set_shader_parameter("sparkle_density", 0.65)
		mat.set_shader_parameter("ambient_foil", 0.25)
		mat.set_shader_parameter("intensity", 1.35)
		mat.set_shader_parameter("shimmer_speed", 1.25)
		return mat
		
	return null

func apply_foil_overlay(target_node: Control, rarity_str: String, force_showcase_foil: bool = false) -> ColorRect:
	if not target_node:
		return null
		
	var existing: ColorRect = target_node.get_node_or_null("FoilOverlay") as ColorRect
	
	# Common and Uncommon cards NEVER have holographic foil
	var r_clean = rarity_str.strip_edges().to_lower()
	if r_clean in ["common", "uncommon"] and not force_showcase_foil:
		if existing:
			existing.visible = false
		return null
		
	var mat = create_card_foil_material(rarity_str)
	if not mat and force_showcase_foil:
		mat = create_card_foil_material("showcase")
	
	if not mat:
		if existing:
			existing.visible = false
		return null
		
	var overlay: ColorRect = existing
	if not overlay:
		overlay = ColorRect.new()
		overlay.name = "FoilOverlay"
		overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		overlay.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		overlay.size_flags_vertical = Control.SIZE_EXPAND_FILL
		overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		target_node.add_child(overlay)
		
	overlay.material = mat
	overlay.visible = true
	return overlay

var booster_pack_foil_shader: Shader = null

func get_booster_pack_foil_shader() -> Shader:
	if not booster_pack_foil_shader:
		if ResourceLoader.exists("res://assets/shaders/booster_pack_foil.gdshader"):
			booster_pack_foil_shader = load("res://assets/shaders/booster_pack_foil.gdshader")
	return booster_pack_foil_shader

func apply_booster_pack_foil_overlay(target_node: Control, region_color: Color) -> ColorRect:
	if not target_node:
		return null
	var s = get_booster_pack_foil_shader()
	if not s:
		return null
		
	var existing: ColorRect = target_node.get_node_or_null("PackFoilOverlay") as ColorRect
	var overlay: ColorRect = existing
	if not overlay:
		overlay = ColorRect.new()
		overlay.name = "PackFoilOverlay"
		overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		overlay.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		overlay.size_flags_vertical = Control.SIZE_EXPAND_FILL
		overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		target_node.add_child(overlay)
		
	var mat = ShaderMaterial.new()
	mat.shader = s
	mat.set_shader_parameter("foil_tint", Color(region_color.r, region_color.g, region_color.b, 0.55))
	mat.set_shader_parameter("shimmer_speed", 0.85)
	mat.set_shader_parameter("holographic_intensity", 1.0)
	overlay.material = mat
	overlay.visible = true
	return overlay

# --- GESTIÓN DE AUDIO SFX (ORIGINALES GBA EN PKMN/MOVES_SFX) ---
var sfx_audio_cache: Dictionary = {} # filename -> AudioStream
var sfx_player_node: AudioStreamPlayer = null
var sfx_player_pool: Array[AudioStreamPlayer] = []
var _sfx_pool_idx: int = 0
const SFX_POOL_SIZE: int = 6

const SFX_THEMATIC_FALLBACKS: Dictionary = {
	"fury attack": "Fury Attack 2hits.mp3",
	"fury swipes": "Fury Swipes 2hits.mp3",
	"double slap": "Double Slap 2hits.mp3",
	"arm thrust": "Arm Thrust 2hits.mp3",
	"comet punch": "Comet Punch 2hits.mp3",
	"barrage": "Barrage 2hits.mp3",
	"spike cannon": "Spike Cannon 2hits.mp3",
	"pin missile": "Pin Missile 2hits.mp3",
	"bone rush": "Bone Rush 2hits.mp3",
	"bullet seed": "Bullet Seed 2hits.mp3",
	"rock blast": "Rock Blast 2hits.mp3",
	"triple kick": "Triple Kick 2hits.mp3",
	"twineedle": "Twineedle 2hits.mp3",
	"double kick": "Double Kick 2hits.mp3",
	"will-o-wisp": "Will O Wisp.mp3",
	"mud-slap": "Mud Slap.mp3",
	"u-turn": "U turn.mp3",
	"x-scissor": "Cut.mp3",
	"v-create": "V create.mp3",
	"soft-boiled": "Softboiled.mp3",
	"hi jump kick": "Hi Jump Kick.mp3",
	"fire fang": "Fire Spin.mp3",
	"inferno": "Blast Burn.mp3",
	"flash cannon": "Zap Cannon.mp3",
	"bug bite": "Bite.mp3",
	"bug buzz": "Silver Wind.mp3",
	"toxic spikes": "Spikes.mp3",
	"poison jab": "Poison Tail.mp3",
	"venoshock": "Sludge Bomb.mp3",
	"hurricane": "Whirlwind.mp3",
	"air slash": "Air Cutter.mp3",
	"discharge": "Thunderbolt.mp3",
	"bulldoze": "Rock Tomb.mp3",
	"earth power": "Earthquake.mp3",
	"stomping tantrum": "Earthquake.mp3",
	"disarming voice": "Hyper Voice.mp3",
	"moonblast": "Swift.mp3",
	"incinerate": "Flame Wheel.mp3",
	"echoed voice": "Hyper Voice.mp3",
	"play rough": "Dizzy Punch.mp3",
	"aqua jet": "Water Pulse.mp3",
	"aqua ring": "Water Sport.mp3",
	"aqua tail": "Waterfall.mp3",
	"assurance": "Feint Attack.mp3",
	"aura sphere": "Psybeam.mp3",
	"belch": "Sludge.mp3",
	"brine": "Bubble Beam.mp3",
	"bullet punch": "Mach Punch.mp3",
	"burn up": "Overheat.mp3",
	"clear smog": "Smog.mp3",
	"close combat": "Cross Chop.mp3",
	"counter-cut": "Cut.mp3",
	"cross poison": "Poison Tail.mp3",
	"double hit": "Double Slap 2hits.mp3",
	"dragon pulse": "Dragon Claw.mp3",
	"dragon rush": "Dragon Claw.mp3",
	"dragon tail": "Slam.mp3",
	"drain punch": "Mega Punch.mp3",
	"drill run": "Drill Peck.mp3",
	"electro ball": "Zap Cannon.mp3",
	"flame charge": "Flame Wheel.mp3",
	"flare blitz": "Overheat.mp3",
	"giga impact": "Hyper Beam.mp3",
	"grassy terrain": "Ingrain.mp3",
	"gyro ball": "Rollout.mp3",
	"hammer arm": "Mega Punch.mp3",
	"high confusion": "Confusion.mp3",
	"ice shard": "Icy Wind.mp3",
	"iron head": "Headbutt.mp3",
	"kinetic beam": "Psybeam.mp3",
	"last resort": "Facade.mp3",
	"lava plume": "Eruption.mp3",
	"leaf tornado": "Twister.mp3",
	"liquidation": "Hydro Pump.mp3",
	"low sweep": "Low Kick.mp3",
	"might sphere": "Psybeam.mp3",
	"mind bending": "Confusion.mp3",
	"payback": "Revenge.mp3",
	"pluck": "Peck.mp3",
	"poison claw": "Crush Claw.mp3",
	"power whip": "Vine Whip.mp3",
	"primal coat": "Ancient Power.mp3",
	"psycho cut": "Slash.mp3",
	"razor shell": "Crabhammer.mp3",
	"rock polish": "Harden.mp3",
	"rock wrecker": "Rock Slide.mp3",
	"seed bomb": "Bullet Seed 2hits.mp3",
	"shell smash": "Withdraw.mp3",
	"smack down": "Rock Throw.mp3",
	"special punch": "Mega Punch.mp3",
	"stone edge": "Rock Slide.mp3",
	"struggle bug": "Leech Life.mp3",
	"tailwind": "Whirlwind.mp3",
	"thunder fang": "Spark.mp3",
	"venom drench": "Toxic.mp3",
	"zen headbutt": "Headbutt.mp3"
}

func get_audio_stream_from_file(filename: String) -> AudioStream:
	if filename == "":
		return null
	var clean_fn = filename.strip_edges()
	var candidates: Array[String] = []
	if clean_fn.ends_with(".mp3") or clean_fn.ends_with(".wav") or clean_fn.ends_with(".ogg"):
		candidates.append(clean_fn)
	else:
		candidates.append(clean_fn + ".mp3")
		candidates.append(clean_fn + ".wav")
		candidates.append(clean_fn + ".ogg")
		
	for c_fn in candidates:
		if sfx_audio_cache.has(c_fn):
			return sfx_audio_cache[c_fn]
			
		var paths = [
			"res://assets/sfx/" + c_fn,
			"res://assets/sfx/moves/" + c_fn
		]
		
		for p in paths:
			if p.begins_with("res://") and ResourceLoader.exists(p):
				var res_stream = load(p) as AudioStream
				if res_stream:
					sfx_audio_cache[c_fn] = res_stream
					return res_stream
			elif FileAccess.file_exists(p):
				if c_fn.ends_with(".mp3"):
					var f = FileAccess.open(p, FileAccess.READ)
					if f:
						var buf = f.get_buffer(f.get_length())
						f.close()
						var stream = AudioStreamMP3.new()
						stream.data = buf
						sfx_audio_cache[c_fn] = stream
						return stream
				elif c_fn.ends_with(".ogg"):
					var stream = AudioStreamOggVorbis.load_from_file(p)
					if stream:
						sfx_audio_cache[c_fn] = stream
						return stream
					
	return null

func get_move_sfx_stream(move_name_or_id: String) -> AudioStream:
	var m_data = get_move_data(move_name_or_id)
	var sfx_name = m_data.get("sfx", "")
	var m_name = m_data.get("name", move_name_or_id)
	var clean_lower = m_name.strip_edges().to_lower()
	
	# 1. Archivo configurado explícitamente en la columna 'sfx'
	if sfx_name != "":
		var s = get_audio_stream_from_file(sfx_name)
		if s: return s
		
	# 2. Nombre del movimiento directo .mp3
	var direct_s = get_audio_stream_from_file(m_name + ".mp3")
	if direct_s: return direct_s
	
	# 3. Mapeo temático o variantes multi-hit (ej: "Fury Attack 2hits.mp3")
	if SFX_THEMATIC_FALLBACKS.has(clean_lower):
		var fallback_fn = SFX_THEMATIC_FALLBACKS[clean_lower]
		var s = get_audio_stream_from_file(fallback_fn)
		if s: return s
		
	# 4. Probar sin guiones
	var no_dash = clean_lower.replace("-", " ")
	if no_dash != clean_lower:
		var s = get_audio_stream_from_file(no_dash.capitalize() + ".mp3")
		if s: return s
		
	var bm = get_node_or_null("/root/BugMonitor")
	if bm and move_name_or_id != "":
		bm.record_missing_asset("sfx", str(move_name_or_id))
	return null

func play_move_sfx(move_name_or_id: String, delay_sec: float = 0.0) -> void:
	var stream = get_move_sfx_stream(move_name_or_id)
	play_custom_sfx(stream, delay_sec)

func play_combat_sfx(sfx_type: String, delay_sec: float = 0.0) -> void:
	var filename = ""
	match sfx_type:
		"hit_normal": filename = "Hit Normal Damage.mp3"
		"hit_super": filename = "Hit Super Effective.mp3"
		"hit_weak": filename = "Hit Weak Not Very Effective.mp3"
		"heal", "potion", "potion.wav": filename = "In-Battle Heal HP Restore.mp3"
		"faint": filename = "In-Battle Faint No Health.mp3"
		"switch": filename = "In-Battle Recall Switch Pokeball.mp3"
		"purchase": filename = "purchase.wav"
		"use": filename = "use.wav"
		"click": filename = "pick.wav"
		"level_up": filename = "EXP.wav"
		"power_up", "power up", "power up.wav", "recharge": filename = "power up.wav"
		"power_down", "power down", "power down.wav": filename = "power down.wav"
		"wrong", "error": filename = "wrong.wav"
		_: filename = sfx_type
		
	var stream = get_audio_stream_from_file(filename)
	play_custom_sfx(stream, delay_sec)

func _get_free_sfx_player() -> AudioStreamPlayer:
	# Limpiar referencias inválidas si las hubiera
	var valid_pool: Array[AudioStreamPlayer] = []
	for p in sfx_player_pool:
		if is_instance_valid(p):
			valid_pool.append(p)
	sfx_player_pool = valid_pool
	
	# Buscar un canal libre primero
	for p in sfx_player_pool:
		if not p.playing:
			return p
			
	# Crear nuevo canal hasta SFX_POOL_SIZE para permitir sonidos simultáneos sin cortes
	if sfx_player_pool.size() < SFX_POOL_SIZE:
		var new_p = AudioStreamPlayer.new()
		new_p.name = "GlobalSFXPlayer_%d" % sfx_player_pool.size()
		add_child(new_p)
		sfx_player_pool.append(new_p)
		if sfx_player_node == null or not is_instance_valid(sfx_player_node):
			sfx_player_node = new_p
		return new_p
		
	# Si todos los canales están ocupados, reciclar por round-robin
	_sfx_pool_idx = (_sfx_pool_idx + 1) % sfx_player_pool.size()
	return sfx_player_pool[_sfx_pool_idx]

func play_custom_sfx(stream: AudioStream, delay_sec: float = 0.0) -> void:
	if not stream:
		return
	if settings_sfx_muted or settings_sfx_volume <= 0.01:
		return
	if delay_sec > 0.0 and is_inside_tree():
		get_tree().create_timer(delay_sec).timeout.connect(func():
			if is_instance_valid(self):
				play_custom_sfx(stream, 0.0)
		)
		return
	var player = _get_free_sfx_player()
	player.stream = stream
	player.volume_db = get_sfx_db()
	player.play()

const BOOSTER_PACK_CARD_COUNT: int = 6
const SPECIAL_BOOSTER_PACK_CARD_COUNT: int = 5
const BOOSTER_TIER_ORDER: Array[String] = ["Common", "Uncommon", "Rare", "Epic", "Legendary"]
const BOOSTER_TIER_RATES: Dictionary = {
	"Common": 43.0,
	"Uncommon": 30.0,
	"Rare": 18.0,
	"Epic": 8.0,
	"Legendary": 1.0
}

func _normalize_booster_tier(rarity_str: String) -> String:
	var r_info = get_rarity_display_info(rarity_str)
	var r_name = str(r_info.get("name", "Common"))
	if r_name == "Starter":
		return "Common"
	return r_name

func _pick_card_from_pool_by_tier(pool_ids: Array[int], tier_rates: Dictionary = BOOSTER_TIER_RATES) -> int:
	if pool_ids.is_empty():
		return -1
	var buckets: Dictionary = {}
	for id in pool_ids:
		var d = pokemon_catalog.get(id, {})
		var tier_k = _normalize_booster_tier(str(d.get("rarity", "Common")))
		if not tier_rates.has(tier_k):
			continue
		if not buckets.has(tier_k):
			buckets[tier_k] = []
		buckets[tier_k].append(id)
	var total_pct: float = 0.0
	for tk in BOOSTER_TIER_ORDER:
		if tier_rates.has(tk) and buckets.has(tk) and not buckets[tk].is_empty():
			total_pct += float(tier_rates[tk])
	if total_pct <= 0.0:
		return pool_ids[randi() % pool_ids.size()]
	var roll = randf() * total_pct
	var acc: float = 0.0
	var chosen_tier: String = ""
	for tk in BOOSTER_TIER_ORDER:
		if tier_rates.has(tk) and buckets.has(tk) and not buckets[tk].is_empty():
			acc += float(tier_rates[tk])
			if roll <= acc:
				chosen_tier = tk
				break
	if chosen_tier == "" or not buckets.has(chosen_tier):
		return pool_ids[randi() % pool_ids.size()]
	var arr: Array = buckets[chosen_tier]
	return int(arr[randi() % arr.size()])

func _is_id_legendary_tier(pkmn_id: int) -> bool:
	if not pokemon_catalog.has(pkmn_id):
		return false
	return _normalize_booster_tier(str(pokemon_catalog[pkmn_id].get("rarity", "Common"))) == "Legendary"

func _apply_legendary_dupe_protection(chosen_id: int, pool_ids: Array[int], exclude_ids: Array[int] = []) -> int:
	if chosen_id < 0 or not _is_id_legendary_tier(chosen_id):
		return chosen_id
	# Only trigger duplicate protection once the player already has >= 2 copies (card + Lv.3->4 upgrade copy)
	if get_card_stock(chosen_id) < 2:
		return chosen_id
	var unowned_legs: Array[int] = []
	for id in pool_ids:
		if id == chosen_id or (id in exclude_ids):
			continue
		if _is_id_legendary_tier(id) and not is_pokemon_unlocked(id):
			unowned_legs.append(id)
	if not unowned_legs.is_empty() and randf() < LEGENDARY_DUPE_PROTECT_CHANCE:
		return int(unowned_legs[randi() % unowned_legs.size()])
	return chosen_id

func _pick_guaranteed_legendary(pool_ids: Array[int], exclude_ids: Array[int] = []) -> int:
	var all_legs: Array[int] = []
	for id in pool_ids:
		if not (id in exclude_ids) and _is_id_legendary_tier(id):
			all_legs.append(id)
	if all_legs.is_empty():
		return -1
	var raw_pick = int(all_legs[randi() % all_legs.size()])
	return _apply_legendary_dupe_protection(raw_pick, pool_ids, exclude_ids)

func open_booster_pack(pack_type: String = "kanto", cost_diamonds: int = 0) -> Array[Dictionary]:
	if player_diamonds < cost_diamonds:
		return []
		
	var key = pack_type.to_lower().strip_edges()
	if key == "special":
		player_diamonds -= cost_diamonds
		return open_special_booster_pack()
		
	player_diamonds -= cost_diamonds
	var result: Array[Dictionary] = []
	if all_pokemon_ids.is_empty():
		return result
		
	var target_region = ""
	if BOOSTER_PACKS.has(key):
		target_region = BOOSTER_PACKS[key].get("region", "")
	else:
		for pid in BOOSTER_PACKS:
			if BOOSTER_PACKS[pid].get("region", "").to_lower() == key:
				target_region = BOOSTER_PACKS[pid].get("region", "")
				break
		if target_region == "":
			target_region = pack_type

	var candidate_ids: Array[int] = []
	if target_region.to_lower() in ["all", "overall", "todas"]:
		for id in all_pokemon_ids:
			if id in ALL_BOSS_IDS:
				continue
			var d = pokemon_catalog.get(id, {})
			var r = str(d.get("rarity", "")).to_lower()
			if not (r in ["boss", "special"]):
				candidate_ids.append(id)
	elif target_region != "":
		for id in all_pokemon_ids:
			if id in ALL_BOSS_IDS:
				continue
			var d = pokemon_catalog.get(id, {})
			if str(d.get("region", "")).to_lower() == target_region.to_lower():
				candidate_ids.append(id)
				
	if candidate_ids.size() < BOOSTER_PACK_CARD_COUNT:
		candidate_ids = []
		for id in all_pokemon_ids:
			if not (id in ALL_BOSS_IDS):
				var d = pokemon_catalog.get(id, {})
				var r = str(d.get("rarity", "")).to_lower()
				if not (r in ["boss", "special"]):
					candidate_ids.append(id)
		
	candidate_ids.shuffle()
	var full_region_pool: Array[int] = candidate_ids.duplicate()
	
	var picked_ids: Array[int] = []
	var pulled_legendary: bool = false
	for step in range(min(BOOSTER_PACK_CARD_COUNT, candidate_ids.size())):
		var chosen_id = _pick_card_from_pool_by_tier(candidate_ids)
		if chosen_id < 0:
			break
		chosen_id = _apply_legendary_dupe_protection(chosen_id, full_region_pool, picked_ids)
		if _is_id_legendary_tier(chosen_id):
			pulled_legendary = true
		picked_ids.append(chosen_id)
		candidate_ids.erase(chosen_id)

	# Soft Legendary Pity: after 35 packs without a Legendary, pack #36 guarantees 1 Legendary!
	if not pulled_legendary and packs_since_last_legendary >= LEGENDARY_PITY_THRESHOLD and not picked_ids.is_empty():
		var pity_leg = _pick_guaranteed_legendary(full_region_pool, picked_ids)
		if pity_leg >= 0:
			picked_ids[picked_ids.size() - 1] = pity_leg
			pulled_legendary = true

	if pulled_legendary:
		packs_since_last_legendary = 0
	else:
		packs_since_last_legendary += 1
		
	for id in picked_ids:
		var d = pokemon_catalog.get(id, {}).duplicate()
		var was_new = not is_pokemon_unlocked(id)
		var new_stock = add_card_copy(id)
		d["is_new"] = was_new
		d["stock"] = new_stock
		result.append(d)
		
	stats_packs_opened += 1
	add_daily_mission_progress("open_packs", 1)
	save_profile()
	return result

func open_special_booster_pack() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if all_pokemon_ids.is_empty():
		return result
		
	# Pool general de candidatos (todas las regiones, excluyendo jefes/eventos)
	var pool_all: Array[int] = []
	var pool_epic_legendary: Array[int] = []
	
	for id in all_pokemon_ids:
		if id in ALL_BOSS_IDS:
			continue
		var d = pokemon_catalog.get(id, {})
		var r = str(d.get("rarity", "")).strip_edges().to_lower()
		if r in ["boss", "special", "jefe"]:
			continue
		pool_all.append(id)
		if r in ["epic", "epica", "epico", "sr", "super rare", "legendary", "legendaria", "legendario", "ur", "ultra rare"]:
			pool_epic_legendary.append(id)
			
	if pool_all.is_empty():
		return result
		
	var picked_ids: Array[int] = []
	var pulled_legendary_sp: bool = false
	
	# Cartas 1 a 4: selección aleatoria por tier exacto (1.0% Legendary + protección anti-duplicado)
	var available_pool = pool_all.duplicate()
	for step in range(SPECIAL_BOOSTER_PACK_CARD_COUNT - 1): # 4 cartas
		if available_pool.is_empty():
			break
		var chosen_id = _pick_card_from_pool_by_tier(available_pool)
		if chosen_id < 0:
			break
		chosen_id = _apply_legendary_dupe_protection(chosen_id, pool_all, picked_ids)
		if _is_id_legendary_tier(chosen_id):
			pulled_legendary_sp = true
		picked_ids.append(chosen_id)
		available_pool.erase(chosen_id)
		
	# Carta 5 (última): GARANTIZADA Épica (85%) o Legendaria (15%) de cualquier región!
	var available_high_tier: Array[int] = []
	for id in pool_epic_legendary:
		if not (id in picked_ids):
			available_high_tier.append(id)
			
	if available_high_tier.is_empty():
		available_high_tier = pool_epic_legendary.duplicate()
		
	if not available_high_tier.is_empty():
		var chosen_high_id = _pick_card_from_pool_by_tier(available_high_tier, {"Epic": 85.0, "Legendary": 15.0})
		if chosen_high_id >= 0:
			chosen_high_id = _apply_legendary_dupe_protection(chosen_high_id, pool_all, picked_ids)
			if _is_id_legendary_tier(chosen_high_id):
				pulled_legendary_sp = true
			picked_ids.append(chosen_high_id)
	elif not available_pool.is_empty():
		picked_ids.append(available_pool[0])

	if pulled_legendary_sp:
		packs_since_last_legendary = 0
	else:
		packs_since_last_legendary += 1
		
	for id in picked_ids:
		var d = pokemon_catalog.get(id, {}).duplicate()
		var was_new = not is_pokemon_unlocked(id)
		var new_stock = add_card_copy(id)
		d["is_new"] = was_new
		d["stock"] = new_stock
		result.append(d)
		
	stats_packs_opened += 1
	add_daily_mission_progress("open_packs", 1)
	save_profile()
	return result

# Genera una instancia viva para combate
func create_pokemon_instance(pkmn_id: int, is_player: bool = true) -> PokemonData:
	if not pokemon_catalog.has(pkmn_id):
		if pokemon_catalog.size() > 0:
			pkmn_id = all_pokemon_ids[0]
		else:
			return null
			
	var d = pokemon_catalog[pkmn_id]
	var p = PokemonData.new()
	p.id = d["id"]
	p.pokedex_num = d["pokedex_num"]
	p.stage = d.get("stage", "Basic")
	p.rarity = d.get("rarity", "Common")
	p.tier = d.get("tier", "C")
	p.region = d.get("region", "Kanto")
	p.evolves_from = d.get("evolves_from", "")
	p.evolves_to = d.get("evolves_to", "")
	p.required_stone = d.get("required_stone", "")
	p.required_exp = get_pokemon_required_exp(pkmn_id)
	p.current_exp = 0
	p.max_exp = p.get_required_exp()
	p.name = d["name"]
	
	if is_player:
		var eff = get_pokemon_effective_stats(pkmn_id)
		p.level = eff.level
		p.nature = eff.nature
		p.max_hp = eff.hp
		p.current_hp = eff.hp
		p.attack = eff.attack
		p.defense = eff.defense
		p.speed = eff.speed
	else:
		p.level = 1
		p.nature = "neutral"
		p.max_hp = d["hp"]
		p.current_hp = d["hp"]
		p.attack = d.get("attack", 10)
		p.defense = d.get("defense", 10)
		p.speed = d["speed"]
		
	p.max_energy = d["energy"]
	p.current_energy = d["energy"]
	p.recover_amount = d["recover"]
	p.type = d["type"]
	p.weakness = d["weakness"]
	p.resistant = d["resistant"]
	p.texture_path = d["texture_path"]
	p.burn_turns = 0
	p.immune_burn_rounds = 0
	p.temp_speed_mod = 0
	p.is_poisoned = false
	p.poison_turns = 0
	p.toxic_envenomed = false
	p.toxic_counter = 0
	p.immune_poison_rounds = 0
	p.is_flinched = false
	p.was_flinched_last_round = false
	p.flinched_this_round = false
	p.took_damage_last_turn = false
	p.burn_dmg = 1
	p.shield_breaker_bonus = 0
	p.is_paralyzed = false
	p.paralyze_turns = 0
	p.immune_paralyze_rounds = 0
	p.is_asleep_turns = 0
	p.immune_sleep_rounds = 0
	p.is_frozen = false
	p.frozen_turns = 0
	p.immune_freeze_rounds = 0
	p.is_confused = false
	p.confused_turns = 0
	p.immune_confusion_rounds = 0
	p.is_seeded_turns = 0
	p.is_constricted_dmg = 0
	p.constricted_turns = 0
	p.shield_reduction = 0
	p.shield_turns = 0
	p.wall_hp = 0
	p.is_evasive = false
	p.evasive_reflects_dmg = 0
	p.is_digging = false
	p.rest_next_turn = false
	p.charging_move = ""
	p.last_move_used = ""
	p.consecutive_move_count = 0
	p.damage_buff = 0
	p.damage_buff_turns = 0
	p.foe_damage_debuff = 0
	p.foe_damage_debuff_turns = 0
	p.lock_foe_move = ""
	p.lock_foe_move_turns = 0
	p.amnesia_active = false
	p.payday_used = false
	p.ground_boost_turns = 0
	
	# Habilidad Pasiva
	p.passive_name = d["passive_name"]
	p.passive_desc = get_localized_passive_desc(p.passive_name, d["passive_desc"])
	p.has_passive = (p.passive_name.strip_edges() != "")
	if p.has_passive and p.passive_name.strip_edges().to_lower() == "agility":
		p.speed += scale_speed_delta(p.speed, 0.20, 5)
	if p.has_passive and p.passive_name == "Vital Spirit":
		p.current_energy = min(p.max_energy, p.current_energy + 1)
	
	# Movimiento Activo 1
	var m1_acc = int(d.get("m1_acc", 100))
	var m1 = MoveData.new(
		d["m1_name"], d["m1_type"], d["m1_dmg"], d["m1_cost"], d["m1_req"],
		d["m1_boost_cost"] > 0, d["m1_boost_cost"], d["m1_boost_dmg"],
		d["m1_effect_type"] == "BURN", d["m1_effect"], m1_acc
	)
	m1.effect_type = d["m1_effect_type"]
	m1.accuracy = m1_acc
	m1.reduces_foe_speed = (m1.effect_type == "SLOW_FOE")
	m1.is_pichu_shock = (m1.effect_type == "PICHU_SHOCK")
	m1.causes_poison = (m1.effect_type == "POISON_IF_FASTER" or m1.effect_type == "POISON")
		
	# Movimiento Activo 2
	var m2_acc = int(d.get("m2_acc", 100))
	var m2 = MoveData.new(
		d["m2_name"], d["m2_type"], d["m2_dmg"], d["m2_cost"], d["m2_req"],
		d["m2_boost_cost"] > 0, d["m2_boost_cost"], d["m2_boost_dmg"],
		d["m2_effect_type"] == "BURN", d["m2_effect"], m2_acc
	)
	m2.effect_type = d["m2_effect_type"]
	m2.accuracy = m2_acc
	m2.reduces_foe_speed = (m2.effect_type == "SLOW_FOE")
	m2.is_pichu_shock = (m2.effect_type == "PICHU_SHOCK")
	m2.causes_poison = (m2.effect_type == "POISON_IF_FASTER" or m2.effect_type == "POISON")
	
	p.moves = [m1, m2]
	p.foil_type = str(d.get("foil_type", ""))
	p.is_gym_leader_ace = bool(d.get("is_gym_leader_ace", false))
	p.is_elite_four_ace = bool(d.get("is_elite_four_ace", false))
	return p

# --- MÉTODOS DE CAMPAÑA (TORNEO Y AVENTURA) ---
# Billetera Global de Campaña: campaign_gold es compartido permanentemente entre Torneo y Aventura
func get_active_campaign_gold() -> int:
	return campaign_gold

func set_active_campaign_gold(val: int) -> void:
	campaign_gold = max(0, val)
	adventure_gold = campaign_gold
	coop_gold = campaign_gold
	gold_changed.emit(campaign_gold)

func add_active_campaign_gold(val: int) -> void:
	campaign_gold = max(0, campaign_gold + val)
	adventure_gold = campaign_gold
	coop_gold = campaign_gold
	gold_changed.emit(campaign_gold)

func get_active_campaign_inventory() -> Dictionary:
	if campaign_submode == "ADVENTURE":
		return adventure_inventory
	elif campaign_submode == "CHAOS":
		return chaos_inventory
	elif campaign_submode == "CHAMPIONSHIP":
		return championship_inventory
	elif campaign_submode == "PSYCHIC_DUEL":
		return psychic_duel_inventory
	elif campaign_submode == "CELESTIAL_FLIGHT":
		return celestial_flight_inventory
	elif campaign_submode == "PRIMAL_CALL":
		return primal_call_inventory
	elif campaign_submode == "COOP" or is_online_coop_mode:
		return coop_inventory
	return campaign_inventory

func normalize_campaign_pokemon_state(p: Dictionary) -> Dictionary:
	var cid = int(p.get("id", -1))
	var cat = pokemon_catalog.get(cid, {})
	var cat_hp = int(cat.get("hp", 20))
	var max_hp = int(p.get("max_hp", cat_hp))
	if max_hp <= 0: max_hp = cat_hp
	
	p["id"] = cid
	if not p.has("name") or str(p.get("name", "")).strip_edges() == "":
		p["name"] = str(cat.get("name", "Unknown"))
	if not p.has("stage") or str(p.get("stage", "")).strip_edges() == "":
		p["stage"] = str(cat.get("stage", "Basic"))
	if not p.has("type") or str(p.get("type", "")).strip_edges() == "":
		p["type"] = str(cat.get("type", "NORMAL"))
	if not p.has("speed"):
		p["speed"] = int(cat.get("speed", 1))
	if not p.has("texture_path") or str(p.get("texture_path", "")).strip_edges() == "":
		p["texture_path"] = str(cat.get("texture_path", ""))
	if not p.has("tier") or str(p.get("tier", "")).strip_edges() == "":
		p["tier"] = str(cat.get("tier", "C"))
	if not p.has("max_hp"):
		p["max_hp"] = max_hp
	if not p.has("current_hp"):
		p["current_hp"] = max_hp
	else:
		p["current_hp"] = clamp(int(p["current_hp"]), 0, int(p["max_hp"]))
	if not p.has("target_evo_id"):
		p["target_evo_id"] = -1
	else:
		p["target_evo_id"] = int(p["target_evo_id"])
	if not p.has("evo_path") or not (p["evo_path"] is Array):
		var tid_norm = int(p["target_evo_id"])
		p["evo_path"] = get_evolution_path_from_root(tid_norm) if tid_norm != -1 else []
	if not p.has("current_exp"):
		p["current_exp"] = 0
	p["max_exp"] = get_required_exp_for_team_member(p)
	if not p.has("burn_turns"):
		p["burn_turns"] = 0
	if not p.has("is_poisoned"):
		p["is_poisoned"] = false
	if not p.has("is_flinched"):
		p["is_flinched"] = false
	if not p.has("held_item"):
		p["held_item"] = ""
	return p

func get_active_campaign_team_state() -> Array:
	var team: Array = []
	if campaign_submode == "ADVENTURE":
		team = adventure_player_team_state
	elif campaign_submode == "CHAOS":
		team = chaos_player_team_state
	elif campaign_submode == "CHAMPIONSHIP":
		team = championship_player_team_state
	elif campaign_submode == "LAKE_OF_RAGE":
		team = []
	elif campaign_submode == "PSYCHIC_DUEL":
		team = psychic_duel_player_team_state
	elif campaign_submode == "CELESTIAL_FLIGHT":
		team = celestial_flight_player_team_state
	elif campaign_submode == "PRIMAL_CALL":
		team = primal_call_player_team_state
	elif campaign_submode == "COOP" or is_online_coop_mode:
		team = coop_my_team_state
	else:
		team = campaign_player_team_state

	for elem in team:
		if elem is Dictionary:
			normalize_campaign_pokemon_state(elem)
	return team

func swap_campaign_team_members(idx_a: int, idx_b: int) -> bool:
	var team = get_active_campaign_team_state()
	if idx_a < 0 or idx_a >= team.size() or idx_b < 0 or idx_b >= team.size():
		return false
	if idx_a == idx_b:
		return false
	var tmp = team[idx_a]
	team[idx_a] = team[idx_b]
	team[idx_b] = tmp
	save_profile()
	return true

func set_campaign_team_leader(index: int) -> bool:
	var team = get_active_campaign_team_state()
	if index <= 0 or index >= team.size():
		return false
	var leader = team.pop_at(index)
	team.insert(0, leader)
	save_profile()
	return true

func set_campaign_team_held_item(slot_idx: int, item_id: String) -> bool:
	var team = get_active_campaign_team_state()
	if slot_idx < 0 or slot_idx >= team.size():
		return false
	var clean_item = item_id.strip_edges()
	# Si otro miembro ya tenía este objeto equipado, se le desequipa (objeto único)
	if clean_item != "":
		for i in range(team.size()):
			if i != slot_idx and str(team[i].get("held_item", "")) == clean_item:
				team[i]["held_item"] = ""
	team[slot_idx]["held_item"] = clean_item
	player_team_held_items.clear()
	for p in team:
		player_team_held_items.append(str(p.get("held_item", "")))
	save_profile()
	return true

func remove_campaign_team_held_item(slot_idx: int) -> bool:
	return set_campaign_team_held_item(slot_idx, "")

func get_campaign_team_held_item_holder(item_id: String) -> int:
	if item_id == "":
		return -1
	var team = get_active_campaign_team_state()
	for i in range(team.size()):
		if str(team[i].get("held_item", "")) == item_id:
			return i
	return -1

func reset_campaign(auto_save: bool = true) -> void:
	is_campaign_mode = false
	campaign_match_number = 1
	# Nota: campaign_gold y player_diamonds se conservan permanentemente entre torneos
	var had_camp_flute = campaign_inventory.get("poke_flute", 0)
	campaign_inventory = DEFAULT_INVENTORY.duplicate()
	if had_camp_flute > 0:
		campaign_inventory["poke_flute"] = had_camp_flute
	if has_unlocked_exp_share:
		campaign_inventory["exp_share"] = 1
	if has_unlocked_leftovers:
		campaign_inventory["leftovers"] = 1
	if has_unlocked_dragon_fang:
		campaign_inventory["dragon_fang"] = 1
	if has_unlocked_twisted_spoon:
		campaign_inventory["twisted_spoon"] = 1
	campaign_player_team_state.clear()
	current_tournament_rival_team.clear()
	current_tournament_rival_match = -1
	current_tournament_champion_key = ""
	current_tournament_ace_nature = ""
	if auto_save:
		save_profile()

func init_campaign_team(chosen_ids: Array, held_items: Array = []) -> void:
	campaign_player_team_state.clear()
	for cid in chosen_ids:
		var target_id = int(cid)
		if not is_valid_evolution_mode_target(target_id, true, false):
			continue
		var path = get_evolution_path_from_root(target_id)
		var basic_id = path[0] if not path.is_empty() else target_id
		var inst = create_pokemon_instance(basic_id)
		if inst:
			var h_item = ""
			var s_idx = campaign_player_team_state.size()
			if s_idx < held_items.size():
				var cand = str(held_items[s_idx])
				var dup = false
				for ex in campaign_player_team_state:
					if ex.get("held_item", "") == cand and cand != "":
						dup = true
						break
				if not dup:
					h_item = cand
			var entry := {
				"id": basic_id,
				"target_evo_id": target_id,
				"evo_path": path.duplicate(),
				"name": inst.name,
				"stage": inst.stage,
				"type": inst.type,
				"current_hp": inst.max_hp,
				"max_hp": inst.max_hp,
				"speed": inst.speed,
				"texture_path": inst.texture_path,
				"current_exp": 0,
				"burn_turns": 0,
				"is_poisoned": false,
				"is_flinched": false,
				"held_item": h_item
			}
			entry["max_exp"] = get_required_exp_for_team_member(entry)
			campaign_player_team_state.append(entry)
	if campaign_player_team_state.is_empty():
		var fb_id = tutorial_starter_id if (tutorial_starter_id >= 0 and is_pokemon_unlocked(tutorial_starter_id)) else 0
		var fb_inst = create_pokemon_instance(fb_id)
		if fb_inst:
			campaign_player_team_state.append({
				"id": fb_id,
				"name": fb_inst.name,
				"stage": fb_inst.stage,
				"type": fb_inst.type,
				"current_hp": fb_inst.max_hp,
				"max_hp": fb_inst.max_hp,
				"speed": fb_inst.speed,
				"texture_path": fb_inst.texture_path,
				"current_exp": 0,
				"max_exp": fb_inst.get_required_exp(),
				"burn_turns": 0,
				"is_poisoned": false,
				"is_flinched": false,
				"held_item": ""
			})
	campaign_match_number = 1
	var had_camp_flute_init = campaign_inventory.get("poke_flute", 0)
	campaign_inventory = DEFAULT_INVENTORY.duplicate()
	if had_camp_flute_init > 0:
		campaign_inventory["poke_flute"] = had_camp_flute_init
	if has_unlocked_exp_share:
		campaign_inventory["exp_share"] = 1
	if has_unlocked_leftovers:
		campaign_inventory["leftovers"] = 1
	if has_unlocked_dragon_fang:
		campaign_inventory["dragon_fang"] = 1
	if has_unlocked_twisted_spoon:
		campaign_inventory["twisted_spoon"] = 1
	current_tournament_rival_team.clear()
	current_tournament_rival_match = -1
	current_tournament_champion_key = ""
	current_tournament_ace_nature = ""
	save_profile()

func change_campaign_team(chosen_ids: Array, held_items: Array = []) -> void:
	# Preserve existing team member state keyed by target_evo_id (so 2 Eevees with different branches never collide!)
	var old_by_target: Dictionary = {}
	for p in campaign_player_team_state:
		var t_k = int(p.get("target_evo_id", -1))
		if t_k == -1:
			t_k = int(p.get("id", -1))
		if t_k != -1 and not old_by_target.has(t_k):
			old_by_target[t_k] = p.duplicate(true)
	campaign_player_team_state.clear()
	for cid in chosen_ids:
		var target_id = int(cid)
		if not is_valid_evolution_mode_target(target_id, true, false):
			continue
		var path = get_evolution_path_from_root(target_id)
		var basic_id = path[0] if not path.is_empty() else target_id
		var prev_p: Dictionary = old_by_target.get(target_id, {})
		var spawn_id = int(prev_p.get("id", basic_id)) if not prev_p.is_empty() else basic_id
		if not pokemon_catalog.has(spawn_id):
			spawn_id = basic_id
		var inst = create_pokemon_instance(spawn_id)
		if inst:
			var hp = int(prev_p.get("current_hp", inst.max_hp)) if not prev_p.is_empty() else inst.max_hp
			var exp_val = int(prev_p.get("current_exp", 0)) if not prev_p.is_empty() else 0
			var burn_val = int(prev_p.get("burn_turns", 0)) if not prev_p.is_empty() else 0
			var poison_val = bool(prev_p.get("is_poisoned", false)) if not prev_p.is_empty() else false
			var flinch_val = bool(prev_p.get("is_flinched", false)) if not prev_p.is_empty() else false
			var h_item = ""
			var s_idx = campaign_player_team_state.size()
			if not held_items.is_empty():
				if s_idx < held_items.size():
					h_item = str(held_items[s_idx])
			elif not prev_p.is_empty():
				h_item = str(prev_p.get("held_item", ""))
			for ex in campaign_player_team_state:
				if ex.get("held_item", "") == h_item and h_item != "":
					h_item = ""
					break
			var entry := {
				"id": spawn_id,
				"target_evo_id": target_id,
				"evo_path": path.duplicate(),
				"name": inst.name,
				"stage": inst.stage,
				"type": inst.type,
				"current_hp": clampi(hp, 0, inst.max_hp),
				"max_hp": inst.max_hp,
				"speed": inst.speed,
				"texture_path": inst.texture_path,
				"current_exp": exp_val,
				"burn_turns": burn_val,
				"is_poisoned": poison_val,
				"is_flinched": flinch_val,
				"held_item": h_item
			}
			entry["max_exp"] = get_required_exp_for_team_member(entry)
			campaign_player_team_state.append(entry)
	if campaign_player_team_state.is_empty():
		var fb_id = tutorial_starter_id if (tutorial_starter_id >= 0 and is_pokemon_unlocked(tutorial_starter_id)) else 0
		var fb_inst = create_pokemon_instance(fb_id)
		if fb_inst:
			campaign_player_team_state.append({
				"id": fb_id,
				"name": fb_inst.name,
				"stage": fb_inst.stage,
				"type": fb_inst.type,
				"current_hp": fb_inst.max_hp,
				"max_hp": fb_inst.max_hp,
				"speed": fb_inst.speed,
				"texture_path": fb_inst.texture_path,
				"current_exp": 0,
				"max_exp": fb_inst.get_required_exp(),
				"burn_turns": 0,
				"is_poisoned": false,
				"is_flinched": false,
				"held_item": ""
			})
	current_tournament_rival_team.clear()
	current_tournament_rival_match = -1
	current_tournament_champion_key = ""
	current_tournament_ace_nature = ""
	save_profile()

# --- MÉTODOS DE MODO AVENTURA ---
func reset_adventure_episode(episode_id: int) -> void:
	adventure_current_episode = episode_id
	adventure_current_stage = 1
	# Nota: campaign_gold y player_diamonds se conservan permanentemente
	var had_adv_flute = adventure_inventory.get("poke_flute", 0)
	adventure_inventory = DEFAULT_INVENTORY.duplicate()
	if had_adv_flute > 0 or ("pokemon_tower" in adventure_ep5_cleared_routes):
		adventure_inventory["poke_flute"] = 1
	if has_unlocked_exp_share:
		adventure_inventory["exp_share"] = 1
	if has_unlocked_leftovers:
		adventure_inventory["leftovers"] = 1
	if has_unlocked_dragon_fang:
		adventure_inventory["dragon_fang"] = 1
	if has_unlocked_twisted_spoon:
		adventure_inventory["twisted_spoon"] = 1
	adventure_player_team_state.clear()

func init_adventure_team(episode_id: int, chosen_ids: Array, held_items: Array = []) -> void:
	adventure_current_episode = episode_id
	adventure_current_stage = 1
	var had_adv_flute_init = adventure_inventory.get("poke_flute", 0)
	adventure_inventory = DEFAULT_INVENTORY.duplicate()
	if had_adv_flute_init > 0 or ("pokemon_tower" in adventure_ep5_cleared_routes):
		adventure_inventory["poke_flute"] = 1
	if has_unlocked_exp_share:
		adventure_inventory["exp_share"] = 1
	if has_unlocked_leftovers:
		adventure_inventory["leftovers"] = 1
	if has_unlocked_dragon_fang:
		adventure_inventory["dragon_fang"] = 1
	if has_unlocked_twisted_spoon:
		adventure_inventory["twisted_spoon"] = 1
	adventure_player_team_state.clear()
	for cid in chosen_ids:
		var target_id = int(cid)
		if not is_valid_evolution_mode_target(target_id, true, false):
			continue
		var path = get_evolution_path_from_root(target_id)
		var basic_id = path[0] if not path.is_empty() else target_id
		var inst = create_pokemon_instance(basic_id)
		if inst:
			var h_item = ""
			var s_idx = adventure_player_team_state.size()
			if s_idx < held_items.size():
				var cand = str(held_items[s_idx])
				var dup = false
				for ex in adventure_player_team_state:
					if ex.get("held_item", "") == cand and cand != "":
						dup = true
						break
				if not dup:
					h_item = cand
			var entry := {
				"id": basic_id,
				"target_evo_id": target_id,
				"evo_path": path.duplicate(),
				"name": inst.name,
				"stage": inst.stage,
				"type": inst.type,
				"current_hp": inst.max_hp,
				"max_hp": inst.max_hp,
				"speed": inst.speed,
				"texture_path": inst.texture_path,
				"current_exp": 0,
				"burn_turns": 0,
				"is_poisoned": false,
				"is_flinched": false,
				"held_item": h_item
			}
			entry["max_exp"] = get_required_exp_for_team_member(entry)
			adventure_player_team_state.append(entry)
	if adventure_player_team_state.is_empty():
		var fb_id = tutorial_starter_id if (tutorial_starter_id >= 0 and is_pokemon_unlocked(tutorial_starter_id)) else 0
		var fb_inst = create_pokemon_instance(fb_id)
		if fb_inst:
			adventure_player_team_state.append({
				"id": fb_id,
				"name": fb_inst.name,
				"stage": fb_inst.stage,
				"type": fb_inst.type,
				"current_hp": fb_inst.max_hp,
				"max_hp": fb_inst.max_hp,
				"speed": fb_inst.speed,
				"texture_path": fb_inst.texture_path,
				"current_exp": 0,
				"max_exp": fb_inst.get_required_exp(),
				"burn_turns": 0,
				"is_poisoned": false,
				"is_flinched": false,
				"held_item": ""
			})
	save_profile()

func change_adventure_team(chosen_ids: Array, held_items: Array = []) -> void:
	var old_by_target: Dictionary = {}
	for p in adventure_player_team_state:
		var t_k = int(p.get("target_evo_id", -1))
		if t_k == -1:
			t_k = int(p.get("id", -1))
		if t_k != -1 and not old_by_target.has(t_k):
			old_by_target[t_k] = p.duplicate(true)
	adventure_player_team_state.clear()
	for cid in chosen_ids:
		var target_id = int(cid)
		if not is_valid_evolution_mode_target(target_id, true, false):
			continue
		var path = get_evolution_path_from_root(target_id)
		var basic_id = path[0] if not path.is_empty() else target_id
		var prev_p: Dictionary = old_by_target.get(target_id, {})
		var spawn_id = int(prev_p.get("id", basic_id)) if not prev_p.is_empty() else basic_id
		if not pokemon_catalog.has(spawn_id):
			spawn_id = basic_id
		var inst = create_pokemon_instance(spawn_id)
		if inst:
			var hp = int(prev_p.get("current_hp", inst.max_hp)) if not prev_p.is_empty() else inst.max_hp
			var exp_val = int(prev_p.get("current_exp", 0)) if not prev_p.is_empty() else 0
			var burn_val = int(prev_p.get("burn_turns", 0)) if not prev_p.is_empty() else 0
			var poison_val = bool(prev_p.get("is_poisoned", false)) if not prev_p.is_empty() else false
			var flinch_val = bool(prev_p.get("is_flinched", false)) if not prev_p.is_empty() else false
			var h_item = ""
			var s_idx = adventure_player_team_state.size()
			if not held_items.is_empty():
				if s_idx < held_items.size():
					h_item = str(held_items[s_idx])
			elif not prev_p.is_empty():
				h_item = str(prev_p.get("held_item", ""))
			for ex in adventure_player_team_state:
				if ex.get("held_item", "") == h_item and h_item != "":
					h_item = ""
					break
			var entry := {
				"id": spawn_id,
				"target_evo_id": target_id,
				"evo_path": path.duplicate(),
				"name": inst.name,
				"stage": inst.stage,
				"type": inst.type,
				"current_hp": clampi(hp, 0, inst.max_hp),
				"max_hp": inst.max_hp,
				"speed": inst.speed,
				"texture_path": inst.texture_path,
				"current_exp": exp_val,
				"burn_turns": burn_val,
				"is_poisoned": poison_val,
				"is_flinched": flinch_val,
				"held_item": h_item
			}
			entry["max_exp"] = get_required_exp_for_team_member(entry)
			adventure_player_team_state.append(entry)
	if adventure_player_team_state.is_empty():
		var fb_id = tutorial_starter_id if (tutorial_starter_id >= 0 and is_pokemon_unlocked(tutorial_starter_id)) else 0
		var fb_inst = create_pokemon_instance(fb_id)
		if fb_inst:
			adventure_player_team_state.append({
				"id": fb_id,
				"name": fb_inst.name,
				"stage": fb_inst.stage,
				"type": fb_inst.type,
				"current_hp": fb_inst.max_hp,
				"max_hp": fb_inst.max_hp,
				"speed": fb_inst.speed,
				"texture_path": fb_inst.texture_path,
				"current_exp": 0,
				"max_exp": fb_inst.get_required_exp(),
				"burn_turns": 0,
				"is_poisoned": false,
				"is_flinched": false,
				"held_item": ""
			})
	save_profile()

func get_adventure_episode_info(episode_id: int) -> Dictionary:
	return ADVENTURE_EPISODES.get(episode_id, {})

func get_adventure_route_info(episode_id: int, route_id: String) -> Dictionary:
	var ep = ADVENTURE_EPISODES.get(episode_id, {})
	if ep.get("is_branching", false):
		var routes = ep.get("routes", {})
		return routes.get(route_id, {})
	return {}

func is_adventure_ep5_route_unlocked(route_id: String) -> bool:
	if not is_adventure_episode_unlocked(5):
		return false
	if route_id == "rocket_hideout":
		return true
	if route_id in ["pokemon_tower", "fuchsia_gym"]:
		return "rocket_hideout" in adventure_ep5_cleared_routes
	return false

func is_adventure_ep5_route_completed(route_id: String) -> bool:
	return route_id in adventure_ep5_cleared_routes

func is_adventure_ep6_route_unlocked(route_id: String) -> bool:
	if not is_adventure_episode_unlocked(6):
		return false
	if route_id == "silph_co":
		return true
	if route_id in ["saffron_gym", "fighting_dojo"]:
		return "silph_co" in adventure_ep6_cleared_routes
	return false

func is_adventure_ep6_route_completed(route_id: String) -> bool:
	return route_id in adventure_ep6_cleared_routes

func is_adventure_ep7_route_unlocked(route_id: String) -> bool:
	if not is_adventure_episode_unlocked(7):
		return false
	if route_id == "pokemon_mansion":
		return true
	if route_id == "blaine_gym":
		return "pokemon_mansion" in adventure_ep7_cleared_routes
	return false

func is_adventure_ep7_route_completed(route_id: String) -> bool:
	return route_id in adventure_ep7_cleared_routes

func is_adventure_ep106_route_unlocked(route_id: String) -> bool:
	if not is_adventure_episode_unlocked(106):
		return false
	if route_id == "subway":
		return true
	if route_id == "radio_tower":
		return "subway" in adventure_ep106_cleared_routes
	if route_id == "olivine_gym":
		return ("subway" in adventure_ep106_cleared_routes) and ("radio_tower" in adventure_ep106_cleared_routes)
	return false

func is_adventure_ep106_route_completed(route_id: String) -> bool:
	return route_id in adventure_ep106_cleared_routes

func is_adventure_ep107_route_unlocked(route_id: String) -> bool:
	if not is_adventure_episode_unlocked(107):
		return false
	if route_id == "rocket_hideout":
		return true
	if route_id == "mahogany_gym":
		return "rocket_hideout" in adventure_ep107_cleared_routes
	return false

func is_adventure_ep107_route_completed(route_id: String) -> bool:
	return route_id in adventure_ep107_cleared_routes

func is_adventure_ep108_route_unlocked(route_id: String) -> bool:
	if not is_adventure_episode_unlocked(108):
		return false
	if route_id == "ice_path":
		return true
	if route_id == "blackthorn_gym":
		return "ice_path" in adventure_ep108_cleared_routes
	if route_id == "dragon_den":
		return "blackthorn_gym" in adventure_ep108_cleared_routes
	return false

func is_adventure_ep108_route_completed(route_id: String) -> bool:
	return route_id in adventure_ep108_cleared_routes

func is_adventure_ep204_route_unlocked(route_id: String) -> bool:
	if not is_adventure_episode_unlocked(204):
		return false
	if route_id == "jagged_pass":
		return true
	if route_id == "lavaridge_gym":
		return "jagged_pass" in adventure_ep204_cleared_routes
	return false

func is_adventure_ep204_route_completed(route_id: String) -> bool:
	return route_id in adventure_ep204_cleared_routes

func is_adventure_ep206_route_unlocked(route_id: String) -> bool:
	if not is_adventure_episode_unlocked(206):
		return false
	if route_id == "weather_institute":
		return true
	if route_id == "fortree_gym":
		return "weather_institute" in adventure_ep206_cleared_routes
	return false

func is_adventure_ep206_route_completed(route_id: String) -> bool:
	return route_id in adventure_ep206_cleared_routes

func is_adventure_ep208_route_unlocked(route_id: String) -> bool:
	if not is_adventure_episode_unlocked(208):
		return false
	if route_id == "cave_of_origin":
		return true
	if route_id == "sky_pillar":
		return "cave_of_origin" in adventure_ep208_cleared_routes
	if route_id == "sootopolis_gym":
		return ("cave_of_origin" in adventure_ep208_cleared_routes) and ("sky_pillar" in adventure_ep208_cleared_routes)
	return false

func is_adventure_ep208_route_completed(route_id: String) -> bool:
	return route_id in adventure_ep208_cleared_routes

func is_adventure_ep304_route_unlocked(route_id: String) -> bool:
	if not is_adventure_episode_unlocked(304):
		return false
	if route_id == "great_marsh":
		return true
	if route_id == "pastoria_gym":
		return "great_marsh" in adventure_ep304_cleared_routes
	return false

func is_adventure_ep304_route_completed(route_id: String) -> bool:
	return route_id in adventure_ep304_cleared_routes

func is_adventure_ep306_route_unlocked(route_id: String) -> bool:
	if not is_adventure_episode_unlocked(306):
		return false
	if route_id == "iron_island":
		return true
	if route_id == "canalave_gym":
		return "iron_island" in adventure_ep306_cleared_routes
	return false

func is_adventure_ep306_route_completed(route_id: String) -> bool:
	return route_id in adventure_ep306_cleared_routes

func is_adventure_ep308_route_unlocked(route_id: String) -> bool:
	if not is_adventure_episode_unlocked(308):
		return false
	if route_id == "spear_pillar":
		return true
	if route_id == "sunyshore_gym":
		return "spear_pillar" in adventure_ep308_cleared_routes
	return false

func is_adventure_ep308_route_completed(route_id: String) -> bool:
	return route_id in adventure_ep308_cleared_routes

func get_adventure_selected_route(episode_id: int) -> String:
	if episode_id == 5:
		return adventure_ep5_selected_route
	elif episode_id == 6:
		return adventure_ep6_selected_route
	elif episode_id == 7:
		return adventure_ep7_selected_route
	elif episode_id == 106:
		return adventure_ep106_selected_route
	elif episode_id == 107:
		return adventure_ep107_selected_route
	elif episode_id == 108:
		return adventure_ep108_selected_route
	elif episode_id == 204:
		return adventure_ep204_selected_route
	elif episode_id == 206:
		return adventure_ep206_selected_route
	elif episode_id == 208:
		return adventure_ep208_selected_route
	elif episode_id == 304:
		return adventure_ep304_selected_route
	elif episode_id == 306:
		return adventure_ep306_selected_route
	elif episode_id == 308:
		return adventure_ep308_selected_route
	return ""

func set_adventure_selected_route(episode_id: int, route_id: String) -> void:
	if episode_id == 5:
		adventure_ep5_selected_route = route_id
	elif episode_id == 6:
		adventure_ep6_selected_route = route_id
	elif episode_id == 7:
		adventure_ep7_selected_route = route_id
	elif episode_id == 106:
		adventure_ep106_selected_route = route_id
	elif episode_id == 107:
		adventure_ep107_selected_route = route_id
	elif episode_id == 108:
		adventure_ep108_selected_route = route_id
	elif episode_id == 204:
		adventure_ep204_selected_route = route_id
	elif episode_id == 206:
		adventure_ep206_selected_route = route_id
	elif episode_id == 208:
		adventure_ep208_selected_route = route_id
	elif episode_id == 304:
		adventure_ep304_selected_route = route_id
	elif episode_id == 306:
		adventure_ep306_selected_route = route_id
	elif episode_id == 308:
		adventure_ep308_selected_route = route_id

func is_adventure_route_unlocked(episode_id: int, route_id: String) -> bool:
	if episode_id == 5: return is_adventure_ep5_route_unlocked(route_id)
	elif episode_id == 6: return is_adventure_ep6_route_unlocked(route_id)
	elif episode_id == 7: return is_adventure_ep7_route_unlocked(route_id)
	elif episode_id == 106: return is_adventure_ep106_route_unlocked(route_id)
	elif episode_id == 107: return is_adventure_ep107_route_unlocked(route_id)
	elif episode_id == 108: return is_adventure_ep108_route_unlocked(route_id)
	elif episode_id == 204: return is_adventure_ep204_route_unlocked(route_id)
	elif episode_id == 206: return is_adventure_ep206_route_unlocked(route_id)
	elif episode_id == 208: return is_adventure_ep208_route_unlocked(route_id)
	elif episode_id == 304: return is_adventure_ep304_route_unlocked(route_id)
	elif episode_id == 306: return is_adventure_ep306_route_unlocked(route_id)
	elif episode_id == 308: return is_adventure_ep308_route_unlocked(route_id)
	return false

func is_adventure_route_completed(episode_id: int, route_id: String) -> bool:
	if episode_id == 5: return is_adventure_ep5_route_completed(route_id)
	elif episode_id == 6: return is_adventure_ep6_route_completed(route_id)
	elif episode_id == 7: return is_adventure_ep7_route_completed(route_id)
	elif episode_id == 106: return is_adventure_ep106_route_completed(route_id)
	elif episode_id == 107: return is_adventure_ep107_route_completed(route_id)
	elif episode_id == 108: return is_adventure_ep108_route_completed(route_id)
	elif episode_id == 204: return is_adventure_ep204_route_completed(route_id)
	elif episode_id == 206: return is_adventure_ep206_route_completed(route_id)
	elif episode_id == 208: return is_adventure_ep208_route_completed(route_id)
	elif episode_id == 304: return is_adventure_ep304_route_completed(route_id)
	elif episode_id == 306: return is_adventure_ep306_route_completed(route_id)
	elif episode_id == 308: return is_adventure_ep308_route_completed(route_id)
	return false

func get_adventure_total_stages(episode_id: int) -> int:
	var ep = ADVENTURE_EPISODES.get(episode_id, {})
	if ep.get("is_branching", false):
		var routes = ep.get("routes", {})
		var r_id = get_adventure_selected_route(episode_id)
		var r_data = routes.get(r_id, {})
		var stages = r_data.get("stages", [])
		return stages.size()
	var stages = ep.get("stages", [])
	return stages.size()

func get_adventure_episode_total_stages_all_routes(episode_id: int) -> int:
	"""Returns the total number of battles across an episode (summing all routes if branching)."""
	var ep = ADVENTURE_EPISODES.get(episode_id, {})
	if ep.get("is_branching", false):
		var total = 0
		var routes = ep.get("routes", {})
		for r_id in routes.keys():
			total += routes[r_id].get("stages", []).size()
		return total
	return ep.get("stages", []).size()

func get_adventure_route_stage_count(episode_id: int, route_id: String) -> int:
	"""Returns the number of battles in a specific branching route."""
	var r_data = get_adventure_route_info(episode_id, route_id)
	return r_data.get("stages", []).size()

func get_adventure_route_diamonds(episode_id: int, route_id: String) -> int:
	"""Returns the first-clear Diamond reward for a branching route from ADVENTURE_EPISODES."""
	var r_data = get_adventure_route_info(episode_id, route_id)
	return int(r_data.get("reward_diamonds_first_clear", 10))

func get_adventure_episode_total_diamonds(episode_id: int) -> int:
	"""Returns the total first-clear Diamonds across all routes (or direct episode reward)."""
	var ep = ADVENTURE_EPISODES.get(episode_id, {})
	if ep.get("is_branching", false):
		var total = 0
		var routes = ep.get("routes", {})
		for r_id in routes.keys():
			total += int(routes[r_id].get("reward_diamonds_first_clear", 10))
		return total
	return int(ep.get("reward_diamonds_first_clear", 20))

func get_adventure_stage_info(episode_id: int, stage_num: int) -> Dictionary:
	var ep = ADVENTURE_EPISODES.get(episode_id, {})
	var stages = []
	if ep.get("is_branching", false):
		var routes = ep.get("routes", {})
		var r_id = get_adventure_selected_route(episode_id)
		var r_data = routes.get(r_id, {})
		stages = r_data.get("stages", [])
	else:
		stages = ep.get("stages", [])
	for s in stages:
		if int(s.get("stage_num", 0)) == stage_num:
			return s
	return {}

func get_adventure_rival_team(episode_id: int, stage_num: int) -> Array[int]:
	var stage = get_adventure_stage_info(episode_id, stage_num)
	var names = stage.get("team_pokemon_names", [])
	var team: Array[int] = []
	for n in names:
		var pid = get_pokemon_id_by_name(n)
		if pid != -1:
			team.append(pid)
	return team

func is_tutorial_completed() -> bool:
	return tutorial_completed

func is_adventure_episode_unlocked(episode_id: int) -> bool:
	if episode_id == 1 or episode_id == 101 or episode_id == 201 or episode_id == 301:
		return tutorial_completed
	return (episode_id in adventure_unlocked_episodes) and tutorial_completed

func is_adventure_episode_completed(episode_id: int) -> bool:
	return episode_id in adventure_completed_episodes

func get_earned_gym_badges_count() -> int:
	# Episodios de Kanto que otorgan medallas de gimnasio:
	# Ep 1: Boulder, Ep 2: Cascade, Ep 3: Thunder, Ep 4: Rainbow,
	# Ep 5: Soul, Ep 6: Marsh, Ep 7: Volcano, Ep 8: Earth
	var count = 0
	for ep in [1, 2, 3, 4, 5, 6, 7, 8]:
		if ep in adventure_completed_episodes:
			count += 1
	return count

func get_johto_gym_badges_count() -> int:
	# Episodios de Johto que otorgan medallas de gimnasio:
	# Ep 101: Zephyr, Ep 102: Hive, Ep 103: Plain, Ep 104: Fog,
	# Ep 105: Storm, Ep 106: Mineral, Ep 107: Glacier, Ep 108: Rising
	var count = 0
	for ep in [101, 102, 103, 104, 105, 106, 107, 108]:
		if ep in adventure_completed_episodes:
			count += 1
	return count

func has_all_johto_gym_badges() -> bool:
	return get_johto_gym_badges_count() >= 8

func is_lake_of_rage_unlocked() -> bool:
	return has_all_johto_gym_badges() and not lake_of_rage_completed

func is_lake_of_rage_completed() -> bool:
	return lake_of_rage_completed

func complete_lake_of_rage() -> void:
	if not lake_of_rage_completed:
		lake_of_rage_completed = true
		add_card_copy(RED_GYARADOS_CARD_ID)
		save_profile()

func get_kanto_gym_badges_count() -> int:
	return get_earned_gym_badges_count()

func has_all_kanto_gym_badges() -> bool:
	return get_kanto_gym_badges_count() >= 8

func is_psychic_duel_unlocked() -> bool:
	return has_all_kanto_gym_badges()

func is_psychic_duel_completed() -> bool:
	return psychic_duel_completed

func complete_psychic_duel() -> void:
	psychic_duel_completed = true
	psychic_duel_current_round = 4
	psychic_duel_player_team_state.clear()
	if not psychic_duel_first_clear_claimed:
		psychic_duel_first_clear_claimed = true
		has_unlocked_twisted_spoon = true
		player_diamonds += PSYCHIC_DUEL_REWARD_DIAMONDS
		campaign_inventory["twisted_spoon"] = 1
		adventure_inventory["twisted_spoon"] = 1
		chaos_inventory["twisted_spoon"] = 1
		championship_inventory["twisted_spoon"] = 1
		psychic_duel_inventory["twisted_spoon"] = 1
		celestial_flight_inventory["twisted_spoon"] = 1
	if has_unlocked_quick_claw:
		campaign_inventory["quick_claw"] = 1
		adventure_inventory["quick_claw"] = 1
		chaos_inventory["quick_claw"] = 1
		championship_inventory["quick_claw"] = 1
		psychic_duel_inventory["quick_claw"] = 1
		celestial_flight_inventory["quick_claw"] = 1
	if has_unlocked_wise_glasses:
		campaign_inventory["wise_glasses"] = 1
		adventure_inventory["wise_glasses"] = 1
		chaos_inventory["wise_glasses"] = 1
		championship_inventory["wise_glasses"] = 1
		psychic_duel_inventory["wise_glasses"] = 1
		celestial_flight_inventory["wise_glasses"] = 1
		primal_call_inventory["wise_glasses"] = 1
	save_profile()

func reset_psychic_duel_run(auto_save: bool = true) -> void:
	psychic_duel_current_round = 1
	psychic_duel_player_team_state.clear()
	psychic_duel_inventory.clear()
	if auto_save:
		save_profile()

func init_psychic_duel_run(chosen_ids: Array, held_items: Array = []) -> void:
	psychic_duel_current_round = 1
	psychic_duel_inventory.clear()
	for k in DEFAULT_INVENTORY.keys():
		psychic_duel_inventory[k] = DEFAULT_INVENTORY[k]
	if has_unlocked_exp_share:
		psychic_duel_inventory["exp_share"] = 1
	if has_unlocked_leftovers:
		psychic_duel_inventory["leftovers"] = 1
	if has_unlocked_dragon_fang:
		psychic_duel_inventory["dragon_fang"] = 1
	if has_unlocked_twisted_spoon:
		psychic_duel_inventory["twisted_spoon"] = 1
		celestial_flight_inventory["twisted_spoon"] = 1
	if has_unlocked_quick_claw:
		campaign_inventory["quick_claw"] = 1
		adventure_inventory["quick_claw"] = 1
		chaos_inventory["quick_claw"] = 1
		championship_inventory["quick_claw"] = 1
		psychic_duel_inventory["quick_claw"] = 1
		celestial_flight_inventory["quick_claw"] = 1
	if has_unlocked_wise_glasses:
		campaign_inventory["wise_glasses"] = 1
		adventure_inventory["wise_glasses"] = 1
		chaos_inventory["wise_glasses"] = 1
		championship_inventory["wise_glasses"] = 1
		psychic_duel_inventory["wise_glasses"] = 1
		celestial_flight_inventory["wise_glasses"] = 1
		primal_call_inventory["wise_glasses"] = 1
	if has_unlocked_wise_glasses:
		campaign_inventory["wise_glasses"] = 1
		adventure_inventory["wise_glasses"] = 1
		chaos_inventory["wise_glasses"] = 1
		championship_inventory["wise_glasses"] = 1
		psychic_duel_inventory["wise_glasses"] = 1
		celestial_flight_inventory["wise_glasses"] = 1
		primal_call_inventory["wise_glasses"] = 1
	psychic_duel_player_team_state.clear()
	for i in range(chosen_ids.size()):
		var pid = int(chosen_ids[i])
		var p_data = pokemon_catalog.get(pid, {})
		var max_hp = int(p_data.get("hp", 20))
		var h_item = ""
		if i < held_items.size():
			h_item = str(held_items[i])
		psychic_duel_player_team_state.append(normalize_campaign_pokemon_state({
			"id": pid,
			"current_hp": max_hp,
			"max_hp": max_hp,
			"held_item": h_item
		}))
	save_profile()

func get_psychic_duel_round_rival_team(round_num: int) -> Array[int]:
	match round_num:
		1:
			return [7, 9, 5] # Charizard (7), Blastoise (9), Venusaur (5)
		2:
			return [166] # Mew (166)
		3:
			return [ENRAGED_MEWTWO_BOSS_ID] # Enraged Mewtwo (496)
		_:
			return [ENRAGED_MEWTWO_BOSS_ID]

func is_celestial_flight_unlocked() -> bool:
	return has_all_johto_gym_badges()

func is_celestial_flight_completed() -> bool:
	return celestial_flight_completed

func complete_celestial_flight() -> void:
	celestial_flight_completed = true
	celestial_flight_current_round = 4
	celestial_flight_player_team_state.clear()
	if not celestial_flight_first_clear_claimed:
		celestial_flight_first_clear_claimed = true
		has_unlocked_quick_claw = true
		player_diamonds += CELESTIAL_FLIGHT_REWARD_DIAMONDS
		campaign_inventory["quick_claw"] = 1
		adventure_inventory["quick_claw"] = 1
		chaos_inventory["quick_claw"] = 1
		championship_inventory["quick_claw"] = 1
		psychic_duel_inventory["quick_claw"] = 1
		celestial_flight_inventory["quick_claw"] = 1
	save_profile()

func reset_celestial_flight_run(auto_save: bool = true) -> void:
	celestial_flight_current_round = 1
	celestial_flight_player_team_state.clear()
	celestial_flight_inventory.clear()
	if auto_save:
		save_profile()

func init_celestial_flight_run(chosen_ids: Array, held_items: Array = []) -> void:
	celestial_flight_current_round = 1
	celestial_flight_inventory.clear()
	for k in DEFAULT_INVENTORY.keys():
		celestial_flight_inventory[k] = DEFAULT_INVENTORY[k]
	if has_unlocked_exp_share:
		celestial_flight_inventory["exp_share"] = 1
	if has_unlocked_leftovers:
		celestial_flight_inventory["leftovers"] = 1
	if has_unlocked_dragon_fang:
		celestial_flight_inventory["dragon_fang"] = 1
	if has_unlocked_twisted_spoon:
		celestial_flight_inventory["twisted_spoon"] = 1
	if has_unlocked_quick_claw:
		celestial_flight_inventory["quick_claw"] = 1
	if has_unlocked_wise_glasses:
		celestial_flight_inventory["wise_glasses"] = 1
	celestial_flight_player_team_state.clear()
	for i in range(chosen_ids.size()):
		var pid = int(chosen_ids[i])
		var p_data = pokemon_catalog.get(pid, {})
		var max_hp = int(p_data.get("hp", 20))
		var h_item = ""
		if i < held_items.size():
			h_item = str(held_items[i])
		celestial_flight_player_team_state.append(normalize_campaign_pokemon_state({
			"id": pid,
			"current_hp": max_hp,
			"max_hp": max_hp,
			"held_item": h_item
		}))
	save_profile()

func get_celestial_flight_round_rival_team(round_num: int) -> Array[int]:
	match round_num:
		1:
			return [179, 22, 18] # Noctowl (179), Fearow (22), Pidgeot (18)
		2:
			return [159, 160, 161] # Articuno (159), Zapdos (160), Moltres (161)
		3:
			return [CELESTIAL_LUGIA_BOSS_ID, CELESTIAL_HOOH_BOSS_ID] # Celestial Lugia (497), Celestial Ho-Oh (498)
		_:
			return [CELESTIAL_LUGIA_BOSS_ID, CELESTIAL_HOOH_BOSS_ID]

func has_all_regions_gym_badges() -> bool:
	# La Liga de Campeonato requiere las medallas de todas las regiones (Kanto [8/8], Johto [8/8], Hoenn [8/8], Sinnoh [8/8]).
	return get_earned_gym_badges_count() >= 8 and get_johto_gym_badges_count() >= 8 and get_hoenn_gym_badges_count() >= 8 and get_sinnoh_gym_badges_count() >= 8

func get_hoenn_gym_badges_count() -> int:
	# Episodios de Hoenn que otorgan medallas de gimnasio:
	# Ep 201: Stone, Ep 202: Knuckle, Ep 203: Dynamo, Ep 204: Heat,
	# Ep 205: Balance, Ep 206: Feather, Ep 207: Mind, Ep 208: Rain
	var count = 0
	for ep in [201, 202, 203, 204, 205, 206, 207, 208]:
		if ep in adventure_completed_episodes:
			count += 1
	return count

func has_all_hoenn_gym_badges() -> bool:
	return get_hoenn_gym_badges_count() >= 8

func is_primal_call_unlocked() -> bool:
	return has_all_hoenn_gym_badges()

func is_primal_call_completed() -> bool:
	return primal_call_completed

func complete_primal_call() -> void:
	primal_call_completed = true
	primal_call_current_round = 5
	primal_call_player_team_state.clear()
	if not primal_call_first_clear_claimed:
		primal_call_first_clear_claimed = true
		has_unlocked_wise_glasses = true
		player_diamonds += PRIMAL_CALL_REWARD_DIAMONDS
		campaign_inventory["wise_glasses"] = 1
		adventure_inventory["wise_glasses"] = 1
		chaos_inventory["wise_glasses"] = 1
		championship_inventory["wise_glasses"] = 1
		psychic_duel_inventory["wise_glasses"] = 1
		celestial_flight_inventory["wise_glasses"] = 1
		primal_call_inventory["wise_glasses"] = 1
	save_profile()

func reset_primal_call_run(auto_save: bool = true) -> void:
	primal_call_current_round = 1
	primal_call_player_team_state.clear()
	primal_call_inventory.clear()
	if auto_save:
		save_profile()

func init_primal_call_run(chosen_ids: Array, held_items: Array = []) -> void:
	primal_call_current_round = 1
	primal_call_inventory.clear()
	for k in DEFAULT_INVENTORY.keys():
		primal_call_inventory[k] = DEFAULT_INVENTORY[k]
	if has_unlocked_exp_share:
		primal_call_inventory["exp_share"] = 1
	if has_unlocked_leftovers:
		primal_call_inventory["leftovers"] = 1
	if has_unlocked_dragon_fang:
		primal_call_inventory["dragon_fang"] = 1
	if has_unlocked_twisted_spoon:
		primal_call_inventory["twisted_spoon"] = 1
	if has_unlocked_quick_claw:
		primal_call_inventory["quick_claw"] = 1
	if has_unlocked_wise_glasses:
		primal_call_inventory["wise_glasses"] = 1
	primal_call_player_team_state.clear()
	for i in range(chosen_ids.size()):
		var pid = int(chosen_ids[i])
		var p_data = pokemon_catalog.get(pid, {})
		var max_hp = int(p_data.get("hp", 20))
		var h_item = ""
		if i < held_items.size():
			h_item = str(held_items[i])
		primal_call_player_team_state.append(normalize_campaign_pokemon_state({
			"id": pid,
			"current_hp": max_hp,
			"max_hp": max_hp,
			"held_item": h_item
		}))
	save_profile()

func get_primal_call_round_rival_team(round_num: int) -> Array[int]:
	match round_num:
		1:
			return [267, 45, 328] # Mightyena (267), Crobat (45), Camerupt (328) - Team Magma
		2:
			return [267, 45, 324] # Mightyena (267), Crobat (45), Sharpedo (324) - Team Aqua
		3:
			return [PRIMAL_KYOGRE_BOSS_ID, PRIMAL_GROUDON_BOSS_ID] # Primal Kyogre (499), Primal Groudon (500)
		4:
			return [PRIMAL_RAYQUAZA_BOSS_ID, COSMIC_DEOXYS_BOSS_ID] # Apex Rayquaza (501), Cosmic Deoxys (502)
		_:
			return [PRIMAL_RAYQUAZA_BOSS_ID, COSMIC_DEOXYS_BOSS_ID]

func get_sinnoh_gym_badges_count() -> int:
	# Episodios de Sinnoh que otorgan medallas de gimnasio:
	# Ep 301: Coal, Ep 302: Forest, Ep 303: Cobble, Ep 304: Fen,
	# Ep 305: Relic, Ep 306: Mine, Ep 307: Icicle, Ep 308: Beacon
	var count = 0
	for ep in [301, 302, 303, 304, 305, 306, 307, 308]:
		if ep in adventure_completed_episodes:
			count += 1
	return count

func _complete_adventure_branch_route(episode_id: int, cur_route: String, cleared_routes: Array[String], final_route: String, next_episode_id: int = -1) -> int:
	"""Grants standardized route diamonds from ADVENTURE_EPISODES and advances branching progression."""
	var bonus = 0
	if not (cur_route in cleared_routes):
		cleared_routes.append(cur_route)
		bonus = get_adventure_route_diamonds(episode_id, cur_route)
		player_diamonds += bonus
		if cur_route == final_route:
			if next_episode_id > 0 and not (next_episode_id in adventure_unlocked_episodes):
				adventure_unlocked_episodes.append(next_episode_id)
			if not (episode_id in adventure_completed_episodes):
				adventure_completed_episodes.append(episode_id)
	save_profile()
	return bonus

func complete_adventure_episode(episode_id: int) -> int:
	# Returns diamonds awarded
	var bonus = 0
	if episode_id == 5:
		var cur_route = adventure_ep5_selected_route
		if not (cur_route in adventure_ep5_cleared_routes):
			adventure_ep5_cleared_routes.append(cur_route)
			if cur_route == "rocket_hideout":
				bonus = 20
				player_diamonds += bonus
			elif cur_route == "pokemon_tower":
				bonus = 15
				player_diamonds += bonus
				adventure_inventory["poke_flute"] = 1
			elif cur_route == "fuchsia_gym":
				bonus = 15
				player_diamonds += bonus
				if not (6 in adventure_unlocked_episodes):
					adventure_unlocked_episodes.append(6)
				if not (5 in adventure_completed_episodes):
					adventure_completed_episodes.append(5)
		save_profile()
		return bonus

	if episode_id == 6:
		var cur_route = adventure_ep6_selected_route
		if not (cur_route in adventure_ep6_cleared_routes):
			adventure_ep6_cleared_routes.append(cur_route)
			if cur_route == "silph_co":
				bonus = 20
				player_diamonds += bonus
			elif cur_route == "fighting_dojo":
				bonus = 20
				player_diamonds += bonus
				add_card_copy(111) # Hitmonlee
				add_card_copy(112) # Hitmonchan
			elif cur_route == "saffron_gym":
				bonus = 20
				player_diamonds += bonus
				if not (7 in adventure_unlocked_episodes):
					adventure_unlocked_episodes.append(7)
				if not (6 in adventure_completed_episodes):
					adventure_completed_episodes.append(6)
		save_profile()
		return bonus

	if episode_id == 7:
		var cur_route = adventure_ep7_selected_route
		if not (cur_route in adventure_ep7_cleared_routes):
			adventure_ep7_cleared_routes.append(cur_route)
			if cur_route == "pokemon_mansion":
				bonus = 35
				player_diamonds += bonus
			elif cur_route == "blaine_gym":
				bonus = 35
				player_diamonds += bonus
				if not (8 in adventure_unlocked_episodes):
					adventure_unlocked_episodes.append(8)
				if not (7 in adventure_completed_episodes):
					adventure_completed_episodes.append(7)
		save_profile()
		return bonus

	# Johto Ramificados (leen recompensas estandarizadas directamente de ADVENTURE_EPISODES):
	if episode_id == 106:
		return _complete_adventure_branch_route(106, adventure_ep106_selected_route, adventure_ep106_cleared_routes, "olivine_gym", 107)

	if episode_id == 107:
		return _complete_adventure_branch_route(107, adventure_ep107_selected_route, adventure_ep107_cleared_routes, "mahogany_gym", 108)

	if episode_id == 108:
		return _complete_adventure_branch_route(108, adventure_ep108_selected_route, adventure_ep108_cleared_routes, "dragon_den", -1)

	# Hoenn Ramificados (leen recompensas estandarizadas directamente de ADVENTURE_EPISODES):
	if episode_id == 204:
		return _complete_adventure_branch_route(204, adventure_ep204_selected_route, adventure_ep204_cleared_routes, "lavaridge_gym", 205)

	if episode_id == 206:
		return _complete_adventure_branch_route(206, adventure_ep206_selected_route, adventure_ep206_cleared_routes, "fortree_gym", 207)

	if episode_id == 208:
		return _complete_adventure_branch_route(208, adventure_ep208_selected_route, adventure_ep208_cleared_routes, "sootopolis_gym", -1)

	# Sinnoh Ramificados (leen recompensas estandarizadas directamente de ADVENTURE_EPISODES):
	if episode_id == 304:
		return _complete_adventure_branch_route(304, adventure_ep304_selected_route, adventure_ep304_cleared_routes, "pastoria_gym", 305)

	if episode_id == 306:
		return _complete_adventure_branch_route(306, adventure_ep306_selected_route, adventure_ep306_cleared_routes, "canalave_gym", 307)

	if episode_id == 308:
		return _complete_adventure_branch_route(308, adventure_ep308_selected_route, adventure_ep308_cleared_routes, "sunyshore_gym", -1)

	if not (episode_id in adventure_completed_episodes):
		adventure_completed_episodes.append(episode_id)
		var ep_info = ADVENTURE_EPISODES.get(episode_id, {})
		bonus = int(ep_info.get("reward_diamonds_first_clear", 20))
		player_diamonds += bonus
		# Unlock next episode
		var next_ep = episode_id + 1
		if not (next_ep in adventure_unlocked_episodes):
			adventure_unlocked_episodes.append(next_ep)
	save_profile()
	return bonus

func get_pending_campaign_evolutions() -> Array[Dictionary]:
	var pending: Array[Dictionary] = []
	var team_state = get_active_campaign_team_state()
	for i in range(team_state.size()):
		var p = team_state[i]
		var cur_hp = int(p.get("current_hp", 0))
		# Si está KO (current_hp <= 0), no evoluciona hasta que se le use un Revive!
		if cur_hp <= 0:
			continue
		var current_id = int(p["id"])
		var req_exp = get_required_exp_for_team_member(p)
		var cur_exp = int(p.get("current_exp", 0))
		if req_exp > 0 and cur_exp >= req_exp:
			var evo_opts = get_evolution_options_for_team_member(p)
			var target_id = int(evo_opts[0].get("to_id", -1)) if not evo_opts.is_empty() else -1
			if target_id != -1 and is_pokemon_unlocked(target_id):
				var target_inst = create_pokemon_instance(target_id)
				if target_inst:
					pending.append({
						"index": i,
						"from_name": p["name"],
						"to_name": target_inst.name,
						"from_id": current_id,
						"to_id": target_id,
						"from_texture": p.get("texture_path", ""),
						"to_texture": target_inst.texture_path,
						"old_hp": cur_hp,
						"new_max_hp": target_inst.max_hp,
						"hp_healed": max(1, target_inst.max_hp - cur_hp),
						"new_stage": target_inst.stage
					})
	return pending

func apply_single_campaign_evolution(evo: Dictionary) -> void:
	var team_state = get_active_campaign_team_state()
	var idx = int(evo.get("index", -1))
	if idx < 0 or idx >= team_state.size():
		return
	var p = team_state[idx]
	var target_id = int(evo.get("to_id", -1))
	if target_id == -1:
		return
	var target_inst = create_pokemon_instance(target_id)
	if not target_inst:
		return
	p["id"] = target_id
	p["name"] = target_inst.name
	p["stage"] = target_inst.stage
	p["type"] = target_inst.type
	p["speed"] = target_inst.speed
	p["texture_path"] = target_inst.texture_path
	p["max_hp"] = target_inst.max_hp
	p["current_hp"] = target_inst.max_hp
	p["current_exp"] = 0
	p["max_exp"] = get_required_exp_for_team_member(p)
	p["burn_turns"] = 0
	p["is_poisoned"] = false
	p["is_flinched"] = false
	unlock_pokemon(target_id)
	player_card_stocks[target_id] = max(1, int(player_card_stocks.get(target_id, 0)))
	save_profile()

func use_potion_on_campaign_pkmn(index: int) -> bool:
	var inv = get_active_campaign_inventory()
	var team_state = get_active_campaign_team_state()
	if inv.get("potion", 0) <= 0:
		return false
	if index < 0 or index >= team_state.size():
		return false
	var p_data = team_state[index]
	if p_data["current_hp"] <= 0:
		return false # No cura si está KO, requiere Revive
	if p_data["current_hp"] >= p_data["max_hp"]:
		return false # Ya está al máximo
		
	p_data["current_hp"] = min(p_data["max_hp"], p_data["current_hp"] + 25)
	inv["potion"] -= 1
	save_profile()
	return true

func use_revive_on_campaign_pkmn(index: int) -> bool:
	var inv = get_active_campaign_inventory()
	var team_state = get_active_campaign_team_state()
	if inv.get("revive", 0) <= 0:
		return false
	if index < 0 or index >= team_state.size():
		return false
	var p_data = team_state[index]
	if p_data["current_hp"] > 0:
		return false # Solo se puede usar en un Pokémon en estado KO (<= 0 HP)
		
	# Revive con el 50% de sus HP máximos (mínimo 1 HP)
	p_data["current_hp"] = max(1, int(p_data["max_hp"] / 2.0))
	inv["revive"] -= 1
	save_profile()
	return true

func buy_campaign_potion() -> bool:
	if not is_camp_shop_open_now():
		return false
	var inv = get_active_campaign_inventory()
	if is_item_at_cap("potion", inv):
		return false
	var cur_gold = get_active_campaign_gold()
	if cur_gold >= ITEM_COST_POTION:
		set_active_campaign_gold(cur_gold - ITEM_COST_POTION)
		inv["potion"] = inv.get("potion", 0) + 1
		save_profile()
		return true
	return false

func buy_campaign_revive() -> bool:
	if not is_camp_shop_open_now():
		return false
	var inv = get_active_campaign_inventory()
	if is_item_at_cap("revive", inv):
		return false
	var cur_gold = get_active_campaign_gold()
	if cur_gold >= ITEM_COST_REVIVE:
		set_active_campaign_gold(cur_gold - ITEM_COST_REVIVE)
		inv["revive"] = inv.get("revive", 0) + 1
		save_profile()
		return true
	return false

func use_remedy_on_campaign_pkmn(index: int) -> bool:
	var inv = get_active_campaign_inventory()
	var team_state = get_active_campaign_team_state()
	if inv.get("remedy", 0) <= 0:
		return false
	if index < 0 or index >= team_state.size():
		return false
	var p_data = team_state[index]
	var has_status = (int(p_data.get("burn_turns", 0)) > 0) or bool(p_data.get("is_poisoned", false)) or bool(p_data.get("is_flinched", false)) or bool(p_data.get("is_paralyzed", false)) or (int(p_data.get("paralyze_turns", 0)) > 0) or (int(p_data.get("is_asleep_turns", 0)) > 0) or bool(p_data.get("is_frozen", false)) or bool(p_data.get("is_confused", false)) or (int(p_data.get("is_constricted_dmg", 0)) > 0)
	if not has_status:
		return false
	p_data["burn_turns"] = 0
	p_data["is_poisoned"] = false
	p_data["toxic_envenomed"] = false
	p_data["is_flinched"] = false
	p_data["is_paralyzed"] = false
	p_data["paralyze_turns"] = 0
	p_data["is_asleep_turns"] = 0
	p_data["is_frozen"] = false
	p_data["frozen_turns"] = 0
	p_data["is_confused"] = false
	p_data["confused_turns"] = 0
	p_data["is_constricted_dmg"] = 0
	p_data["constricted_turns"] = 0
	inv["remedy"] -= 1
	save_profile()
	return true

func buy_campaign_remedy() -> bool:
	if not is_camp_shop_open_now():
		return false
	var inv = get_active_campaign_inventory()
	if is_item_at_cap("remedy", inv):
		return false
	var cur_gold = get_active_campaign_gold()
	if cur_gold >= ITEM_COST_REMEDY:
		set_active_campaign_gold(cur_gold - ITEM_COST_REMEDY)
		inv["remedy"] = inv.get("remedy", 0) + 1
		save_profile()
		return true
	return false

func buy_campaign_ether() -> bool:
	if not is_camp_shop_open_now():
		return false
	var inv = get_active_campaign_inventory()
	if is_item_at_cap("ether", inv):
		return false
	var cur_gold = get_active_campaign_gold()
	if cur_gold >= ITEM_COST_ETHER:
		set_active_campaign_gold(cur_gold - ITEM_COST_ETHER)
		inv["ether"] = inv.get("ether", 0) + 1
		save_profile()
		return true
	return false

func use_super_potion_on_campaign_pkmn(index: int) -> bool:
	var inv = get_active_campaign_inventory()
	var team_state = get_active_campaign_team_state()
	if inv.get("super_potion", 0) <= 0:
		return false
	if index < 0 or index >= team_state.size():
		return false
	var p_data = team_state[index]
	if p_data["current_hp"] <= 0:
		return false # No cura si está KO, requiere Revive
	if p_data["current_hp"] >= p_data["max_hp"]:
		return false # Ya está al máximo
	p_data["current_hp"] = min(p_data["max_hp"], p_data["current_hp"] + 60)
	inv["super_potion"] -= 1
	save_profile()
	return true

func buy_campaign_super_potion() -> bool:
	if not is_camp_shop_open_now():
		return false
	var inv = get_active_campaign_inventory()
	if is_item_at_cap("super_potion", inv):
		return false
	var cur_gold = get_active_campaign_gold()
	if cur_gold >= ITEM_COST_SUPER_POTION:
		set_active_campaign_gold(cur_gold - ITEM_COST_SUPER_POTION)
		inv["super_potion"] = inv.get("super_potion", 0) + 1
		save_profile()
		return true
	return false

func use_hyper_potion_on_campaign_pkmn(index: int) -> bool:
	var inv = get_active_campaign_inventory()
	var team_state = get_active_campaign_team_state()
	if inv.get("hyper_potion", 0) <= 0:
		return false
	if index < 0 or index >= team_state.size():
		return false
	var p_data = team_state[index]
	if p_data["current_hp"] <= 0:
		return false # No cura si está KO, requiere Revive
	if p_data["current_hp"] >= p_data["max_hp"]:
		return false # Ya está al máximo
	p_data["current_hp"] = p_data["max_hp"]
	inv["hyper_potion"] -= 1
	save_profile()
	return true

func buy_campaign_hyper_potion() -> bool:
	if not is_camp_shop_open_now():
		return false
	var inv = get_active_campaign_inventory()
	if is_item_at_cap("hyper_potion", inv):
		return false
	var cur_gold = get_active_campaign_gold()
	if cur_gold >= ITEM_COST_HYPER_POTION:
		set_active_campaign_gold(cur_gold - ITEM_COST_HYPER_POTION)
		inv["hyper_potion"] = inv.get("hyper_potion", 0) + 1
		save_profile()
		return true
	return false

func use_poke_flute_on_campaign_pkmn(index: int) -> bool:
	var inv = get_active_campaign_inventory()
	var team_state = get_active_campaign_team_state()
	if inv.get("poke_flute", 0) <= 0:
		return false
	if index < 0 or index >= team_state.size():
		return false
	var p_data = team_state[index]
	if p_data["current_hp"] <= 0:
		return false
	if int(p_data.get("is_asleep_turns", 0)) <= 0:
		return false # No está dormido
	p_data["is_asleep_turns"] = 0
	# La Poké Flauta no se consume, permanece en la mochila
	save_profile()
	return true

func buy_campaign_poke_flute() -> bool:
	# Key items / Objetos Clave no se pueden comprar en la tienda
	return false

# --- EVOLUTION STONES & INTERACTIVE CAMP EVOLUTION (VARIANT 1) ---
func get_campaign_stone_count(stone_type: String) -> int:
	var inv = get_active_campaign_inventory()
	var k = get_stone_inventory_key(stone_type)
	return int(inv.get(k, 0))

func add_campaign_stone(stone_type: String, amount: int = 1) -> void:
	var inv = get_active_campaign_inventory()
	var k = get_stone_inventory_key(stone_type)
	inv[k] = max(0, int(inv.get(k, 0)) + amount)

func buy_campaign_stone(stone_type: String) -> bool:
	var cur_gold = get_active_campaign_gold()
	if cur_gold >= ITEM_COST_STONE:
		set_active_campaign_gold(cur_gold - ITEM_COST_STONE)
		add_campaign_stone(stone_type, 1)
		save_profile()
		return true
	return false

func get_team_needed_stones() -> Array[String]:
	var needed: Array[String] = []
	var team = get_active_campaign_team_state()
	for p in team:
		var cid = int(p.get("id", -1))
		var opts = get_evolution_options(cid, true)
		for opt in opts:
			var st = str(opt.get("stone_type", ""))
			if st != "" and not (st in needed):
				needed.append(st)
			var tid = int(opt.get("to_id", -1))
			if tid != -1:
				var next_opts = get_evolution_options(tid, true)
				for nopt in next_opts:
					var nst = str(nopt.get("stone_type", ""))
					if nst != "" and not (nst in needed):
						needed.append(nst)
	return needed

func can_evolve_campaign_pokemon_with_option(team_idx: int, to_id: int = -1) -> Dictionary:
	var team = get_active_campaign_team_state()
	if team_idx < 0 or team_idx >= team.size():
		return {"can_evolve": false, "reason": "Invalid team slot."}
	var p = team[team_idx]
	var cur_hp = int(p.get("current_hp", 0))
	if cur_hp <= 0:
		return {"can_evolve": false, "reason": "Pokémon is KO! Use a Revive first."}
	var cid = int(p.get("id", -1))
	var req_exp = get_required_exp_for_team_member(p)
	var cur_exp = int(p.get("current_exp", 0))
	if req_exp <= 0:
		return {"can_evolve": false, "reason": "This Pokémon is at its final stage."}
	if cur_exp < req_exp:
		return {"can_evolve": false, "reason": "Needs %d/%d EXP to evolve." % [cur_exp, req_exp]}
	var opts = get_evolution_options_for_team_member(p)
	if opts.is_empty():
		return {"can_evolve": false, "reason": "No evolution available."}
	for opt in opts:
		if to_id != -1 and int(opt.get("to_id", -1)) != to_id:
			continue
		if not bool(opt.get("is_unlocked", false)):
			if to_id != -1:
				return {"can_evolve": false, "reason": "Requires %s card unlocked in your collection." % str(opt.get("to_name", "target")), "option": opt}
			continue
		var s_type = str(opt.get("stone_type", "Heart"))
		var s_req = int(opt.get("stone_count", 1))
		var s_owned = get_campaign_stone_count(s_type)
		if s_owned < s_req:
			if to_id != -1:
				return {"can_evolve": false, "reason": "Requires %dx %s (Owned: %d)." % [s_req, str(opt.get("stone_name", "Stone")), s_owned], "option": opt}
			continue
		return {"can_evolve": true, "reason": "Ready to evolve!", "option": opt}
	var first_opt = opts[0]
	if not bool(first_opt.get("is_unlocked", false)):
		return {"can_evolve": false, "reason": "Requires %s card unlocked." % str(first_opt.get("to_name", "target")), "option": first_opt}
	return {"can_evolve": false, "reason": "Requires %dx %s." % [int(first_opt.get("stone_count", 1)), str(first_opt.get("stone_name", "Stone"))], "option": first_opt}

func prepare_campaign_pokemon_evolution_with_option(team_idx: int, to_id: int) -> Dictionary:
	var check = can_evolve_campaign_pokemon_with_option(team_idx, to_id)
	if not bool(check.get("can_evolve", false)):
		return {"success": false, "reason": str(check.get("reason", "Cannot evolve."))}
	var opt: Dictionary = check.get("option", {})
	var team = get_active_campaign_team_state()
	var p = team[team_idx]
	var target_inst = create_pokemon_instance(to_id)
	if not target_inst:
		return {"success": false, "reason": "Target Pokémon not found."}
	var s_type = str(opt.get("stone_type", "Heart"))
	var s_count = int(opt.get("stone_count", 1))
	add_campaign_stone(s_type, -s_count)
	var cur_hp = int(p.get("current_hp", 0))
	var evo_info = {
		"success": true,
		"index": team_idx,
		"from_name": str(p.get("name", "")),
		"to_name": target_inst.name,
		"from_id": int(p.get("id", -1)),
		"to_id": to_id,
		"from_texture": str(p.get("texture_path", "")),
		"to_texture": target_inst.texture_path,
		"old_hp": cur_hp,
		"new_max_hp": target_inst.max_hp,
		"hp_healed": max(1, target_inst.max_hp - cur_hp),
		"new_stage": target_inst.stage,
		"stone_type": s_type,
		"stone_name": str(opt.get("stone_name", "")),
		"stone_count": s_count
	}
	save_profile()
	return evo_info

# --- TOURNAMENT STRUCTURE & RIVAL GENERATION ---
func get_active_stadium_champion() -> Dictionary:
	if current_tournament_champion_key == "" or not STADIUM_CHAMPIONS.has(current_tournament_champion_key):
		var keys = STADIUM_CHAMPIONS.keys()
		current_tournament_champion_key = str(keys[randi() % keys.size()])
	return STADIUM_CHAMPIONS[current_tournament_champion_key]

func get_tournament_expected_team_size(match_num: int) -> int:
	if match_num in [1, 2, 4]:
		return 2
	return 3

func get_tournament_ace_config(match_num: int) -> Dictionary:
	if match_num >= 7 and match_num <= 9:
		if current_tournament_ace_nature == "" or not NATURES.has(current_tournament_ace_nature):
			current_tournament_ace_nature = pick_random_nature_key()
		return {
			"has_ace": true,
			"level": 5,
			"foil_type": "gym_leader_ace",
			"nature": current_tournament_ace_nature
		}
	elif match_num == 10:
		if current_tournament_ace_nature == "" or not NATURES.has(current_tournament_ace_nature):
			current_tournament_ace_nature = pick_random_nature_key()
		return {
			"has_ace": true,
			"level": MAX_CARD_LEVEL,
			"foil_type": "champion_ace",
			"nature": current_tournament_ace_nature
		}
	return {"has_ace": false, "level": 1, "foil_type": "", "nature": "neutral"}

func get_tournament_match_info(match_num: int) -> Dictionary:
	match match_num:
		1:
			return {
				"phase_num": 1,
				"phase_name": "Classification",
				"match_in_phase": 1,
				"reward_gold": 12,
				"reward_diamonds": 1,
				"desc": "Battle 1/3 (Warmup Duo): 2 Basic Pokémon (Tier D)"
			}
		2:
			return {
				"phase_num": 1,
				"phase_name": "Classification",
				"match_in_phase": 2,
				"reward_gold": 16,
				"reward_diamonds": 2,
				"desc": "Battle 2/3 (Duo Clash): 2 Basic Pokémon (Tier D/C)"
			}
		3:
			return {
				"phase_num": 1,
				"phase_name": "Classification",
				"match_in_phase": 3,
				"reward_gold": 25,
				"reward_diamonds": 5,
				"desc": "Battle 3/3 (Phase 1 Finale): 3 Pokémon (2 Basic + 1 Stage 1 Tier D/C) (+5 💎 Phase Bonus!)"
			}
		4:
			return {
				"phase_num": 2,
				"phase_name": "Elimination",
				"match_in_phase": 1,
				"reward_gold": 22,
				"reward_diamonds": 2,
				"desc": "Battle 1/3 (Evolved Duo): 2 Stage 1 Pokémon (Tier C/B)"
			}
		5:
			return {
				"phase_num": 2,
				"phase_name": "Elimination",
				"match_in_phase": 2,
				"reward_gold": 30,
				"reward_diamonds": 3,
				"desc": "Battle 2/3 (Full Squad): 3 Pokémon (Mixed Stage 1 / Basic Tier C/B/A)"
			}
		6:
			return {
				"phase_num": 2,
				"phase_name": "Elimination",
				"match_in_phase": 3,
				"reward_gold": 40,
				"reward_diamonds": 8,
				"desc": "Battle 3/3 (Phase 2 Finale): 3 Evolved Pokémon (Tier B/A) (+8 💎 Phase Bonus!)"
			}
		7:
			return {
				"phase_num": 3,
				"phase_name": "Grand Finale",
				"match_in_phase": 1,
				"reward_gold": 35,
				"reward_diamonds": 4,
				"desc": "Battle 1/3 (Quarterfinals): 3 Pokémon (Mid/High + Lv.5 Foil Ace!)"
			}
		8:
			return {
				"phase_num": 3,
				"phase_name": "Grand Finale",
				"match_in_phase": 2,
				"reward_gold": 45,
				"reward_diamonds": 5,
				"desc": "Battle 2/3 (Semifinals): 3 Elite Pokémon (w/ Lv.5 Tier S Foil Ace!)"
			}
		9:
			return {
				"phase_num": 3,
				"phase_name": "Grand Finale",
				"match_in_phase": 3,
				"reward_gold": 60,
				"reward_diamonds": 10,
				"desc": "Battle 3/3 (Grand Finalist): 3 Top Contenders (w/ Lv.5 Tier S Foil Ace!) (+10 💎 Phase Bonus!)"
			}
		10:
			var champ = get_active_stadium_champion()
			var c_name = str(champ.get("name_es" if is_spanish() else "name_en", "League Champion"))
			var ace_n = str(champ.get("ace_name", "Ace"))
			return {
				"phase_num": 4,
				"phase_name": "Champion Match",
				"match_in_phase": 1,
				"reward_gold": 100,
				"reward_diamonds": 25,
				"champion_key": str(champ.get("key", "blue")),
				"champion_name": c_name,
				"ace_name": ace_n,
				"desc": "Final Champion Match vs %s (3 PKMN • %s Lv.10 Foil Ace!) (+25 💎 Trophy Bonus!)" % [c_name, ace_n]
			}
		_:
			return {
				"phase_num": 4,
				"phase_name": "Champion Match",
				"match_in_phase": 1,
				"reward_gold": 0,
				"reward_diamonds": 0,
				"desc": "Tournament Complete"
			}

func is_tournament_match_reward_claimed_today(match_num: int) -> bool:
	var today = Time.get_date_string_from_system()
	if tournament_rewards_last_date != today:
		return false
	return tournament_claimed_matches_today.has(match_num)

func claim_tournament_match_reward_today(match_num: int) -> void:
	var today = Time.get_date_string_from_system()
	if tournament_rewards_last_date != today:
		tournament_rewards_last_date = today
		tournament_claimed_matches_today.clear()
	if not tournament_claimed_matches_today.has(match_num):
		tournament_claimed_matches_today.append(match_num)

func is_valid_tournament_rival_id(pkmn_id: int, allow_tier_s: bool = false) -> bool:
	if pkmn_id in ALL_BOSS_IDS:
		return false
	var d = pokemon_catalog.get(pkmn_id, {})
	if d.is_empty():
		return false
	var r = str(d.get("rarity", "Common")).strip_edges().to_lower()
	var st = str(d.get("stage", "Basic")).strip_edges().to_lower()
	if r in ["legendary", "legendaria", "legendario", "ur", "ultra rare", "boss", "special"] or st in ["legendary", "boss", "special"]:
		return false
	var p_tier = str(d.get("tier", "C")).strip_edges().to_upper()
	if not allow_tier_s and p_tier in ["S", "S+", "SS", "SSS"]:
		return false
	return true

func get_tournament_candidates(stage_target: String = "any", rarity_target: String = "any", allowed_tiers: Array = ["D", "C", "B", "A"], allow_tier_s: bool = false) -> Array[int]:
	var result: Array[int] = []
	var st_clean = stage_target.strip_edges().to_lower()
	var r_clean = rarity_target.strip_edges().to_lower()
	var effective_allow_s = allow_tier_s or ("S" in allowed_tiers) or ("S+" in allowed_tiers)
	
	for id in all_pokemon_ids:
		# 1-2. Strictly ban Red Gyarados, Bosses, Legendaries, and Tier S unless allowed
		if not is_valid_tournament_rival_id(id, effective_allow_s):
			continue
		var d = pokemon_catalog.get(id, {})
		var r = str(d.get("rarity", "Common")).strip_edges().to_lower()
		var st = str(d.get("stage", "Basic")).strip_edges().to_lower()
		var p_tier = str(d.get("tier", "C")).strip_edges().to_upper()
		if not allowed_tiers.is_empty() and not (p_tier in allowed_tiers):
			continue
			
		# 3. Filter stage
		var stage_ok = false
		if st_clean == "basic":
			stage_ok = (st == "basic")
		elif st_clean == "stage 1" or st_clean == "stage1":
			stage_ok = (st == "stage 1" or st == "stage1")
		elif st_clean == "stage 2" or st_clean == "stage2":
			stage_ok = (st == "stage 2" or st == "stage2")
		elif st_clean == "" or st_clean == "any":
			stage_ok = true
			
		if not stage_ok:
			continue
			
		# 4. Filter rarity
		if r_clean != "" and r_clean != "any":
			if r_clean == "common":
				if not (r in ["common", "comun", "común"]):
					continue
			elif r_clean == "uncommon":
				if not (r in ["uncommon", "poco común", "poco comun"]):
					continue
			elif r_clean == "rare":
				if not (r in ["rare", "rara", "raro", "r"]):
					continue
			elif r_clean == "epic":
				if not (r in ["epic", "epica", "épica", "epico"]):
					continue
			elif r != r_clean:
				continue
				
		result.append(id)
	return result

func pick_random_unique(pool: Array[int], count: int, exclude_ids: Array = []) -> Array[int]:
	var available: Array[int] = []
	for id in pool:
		if not (id in exclude_ids):
			available.append(id)
	available.shuffle()
	
	var picked: Array[int] = []
	for i in range(min(count, available.size())):
		picked.append(available[i])
		
	# Fallback if pool had fewer than count
	if picked.size() < count and not pool.is_empty():
		var copy_pool = pool.duplicate()
		copy_pool.shuffle()
		for id in copy_pool:
			if not (id in picked):
				picked.append(id)
				if picked.size() >= count:
					break
		while picked.size() < count:
			picked.append(copy_pool[randi() % copy_pool.size()])
			
	return picked

func generate_tournament_rival_team(match_num: int) -> Array[int]:
	# Roll a fresh random nature for Ace matches (7-10)
	if match_num >= 7:
		current_tournament_ace_nature = pick_random_nature_key()
	else:
		current_tournament_ace_nature = ""

	match match_num:
		1:
			# Match 1 (Phase 1 Warmup): 2 Basic Pokémon (Tier D) - no 3v1!
			var pool = get_tournament_candidates("basic", "any", ["D"])
			return pick_random_unique(pool, 2)
		2:
			# Match 2 (Phase 1 Duo): 2 Basic Pokémon (Tier D/C)
			var pool = get_tournament_candidates("basic", "any", ["D", "C"])
			return pick_random_unique(pool, 2)
		3:
			# Match 3 (Phase 1 Finale): 3 Pokémon (2 Basic Tier D/C + 1 Stage 1 Tier D/C)
			var b = pick_random_unique(get_tournament_candidates("basic", "any", ["D", "C"]), 2)
			var s1 = pick_random_unique(get_tournament_candidates("stage 1", "any", ["D", "C"]), 1, b)
			var team = b + s1
			while team.size() < 3:
				var fill = pick_random_unique(get_tournament_candidates("any", "any", ["D", "C"]), 1, team)
				if fill.is_empty(): break
				team.append_array(fill)
			return team
		4:
			# Match 4 (Phase 2 Evolved Duo): 2 Stage 1 Pokémon (Tier C/B) - no 3v1!
			var pool = get_tournament_candidates("stage 1", "any", ["C", "B"])
			var team = pick_random_unique(pool, 2)
			while team.size() < 2:
				var fill = pick_random_unique(get_tournament_candidates("any", "any", ["C", "B"]), 1, team)
				if fill.is_empty(): break
				team.append_array(fill)
			return team
		5:
			# Match 5 (Phase 2 Full Squad 3v3): 1 Tier C/B + 1 Stage 1 Tier B + 1 Stage 1 Tier B/A
			var p1 = pick_random_unique(get_tournament_candidates("any", "any", ["C", "B"]), 1)
			var p2 = pick_random_unique(get_tournament_candidates("stage 1", "any", ["B"]), 1, p1)
			var p3 = pick_random_unique(get_tournament_candidates("stage 1", "any", ["B", "A"]), 1, p1 + p2)
			var team = p1 + p2 + p3
			while team.size() < 3:
				var fill = pick_random_unique(get_tournament_candidates("any", "any", ["B", "A"]), 1, team)
				if fill.is_empty(): break
				team.append_array(fill)
			return team
		6:
			# Match 6 (Phase 2 Finale 3v3): 2 Stage 1 Tier B/A + 1 Strong Tier A (Stage 1/2)
			var s1 = pick_random_unique(get_tournament_candidates("stage 1", "any", ["B", "A"]), 2)
			var anchor = pick_random_unique(get_tournament_candidates("any", "any", ["A"]), 1, s1)
			var team = s1 + anchor
			while team.size() < 3:
				var fill = pick_random_unique(get_tournament_candidates("any", "any", ["B", "A"]), 1, team)
				if fill.is_empty(): break
				team.append_array(fill)
			return team
		7:
			# Match 7 (Phase 3 Quarterfinals): 1 Mid-Tier B wildcard + 1 Elite Tier A + Ace Lv.5 Foil (Stage 2 Tier A/S)
			var mid = pick_random_unique(get_tournament_candidates("any", "any", ["B"]), 1)
			var high = pick_random_unique(get_tournament_candidates("any", "any", ["A"]), 1, mid)
			var ace = pick_random_unique(get_tournament_candidates("stage 2", "any", ["A", "S"], true), 1, mid + high)
			var team = mid + high + ace
			while team.size() < 3:
				var fill = pick_random_unique(get_tournament_candidates("any", "any", ["A", "S"], true), 1, team)
				if fill.is_empty(): break
				team.append_array(fill)
			return team
		8:
			# Match 8 (Phase 3 Semifinals): 1 Tier B/A wildcard + 1 Elite Tier A/S + Ace Lv.5 Foil (Stage 2 Tier S)
			var mid = pick_random_unique(get_tournament_candidates("any", "any", ["B", "A"]), 1)
			var high = pick_random_unique(get_tournament_candidates("any", "any", ["A", "S"], true), 1, mid)
			var ace = pick_random_unique(get_tournament_candidates("stage 2", "any", ["S", "S+"], true), 1, mid + high)
			var team = mid + high + ace
			while team.size() < 3:
				var fill = pick_random_unique(get_tournament_candidates("any", "any", ["A", "S"], true), 1, team)
				if fill.is_empty(): break
				team.append_array(fill)
			return team
		9:
			# Match 9 (Phase 3 Grand Finalist): 1 Tier B/A wildcard + 1 Tier S + Ace Lv.5 Foil (Stage 2 Tier S/S+)
			var mid = pick_random_unique(get_tournament_candidates("any", "any", ["B", "A"]), 1)
			var elite_s = pick_random_unique(get_tournament_candidates("any", "any", ["S", "S+"], true), 1, mid)
			var ace = pick_random_unique(get_tournament_candidates("stage 2", "any", ["S", "S+"], true), 1, mid + elite_s)
			var team = mid + elite_s + ace
			while team.size() < 3:
				var fill = pick_random_unique(get_tournament_candidates("any", "any", ["A", "S", "S+"], true), 1, team)
				if fill.is_empty(): break
				team.append_array(fill)
			return team
		10:
			# Match 10 (Phase 4 Champion Match): 5 Rotating League Champions (last slot is Lv.10 Foil Signature Ace!)
			var champ = get_active_stadium_champion()
			var raw_ids = champ.get("team_ids", [68, 62, 9])
			var team: Array[int] = []
			for cid in raw_ids:
				team.append(int(cid))
			return team
		_:
			return pick_random_unique(get_tournament_candidates("basic", "any", ["D"]), 2)

func get_campaign_rival_team(match_num: int) -> Array[int]:
	var allow_s = (match_num >= 7)
	var expected_size = get_tournament_expected_team_size(match_num)
	if match_num == 10:
		var champ = get_active_stadium_champion()
		var raw_ids = champ.get("team_ids", [68, 62, 9])
		var team10: Array[int] = []
		for cid in raw_ids:
			team10.append(int(cid))
		if current_tournament_rival_match != 10 or current_tournament_rival_team != team10:
			current_tournament_rival_team = team10
			current_tournament_rival_match = 10
			if current_tournament_ace_nature == "" or not NATURES.has(current_tournament_ace_nature):
				current_tournament_ace_nature = pick_random_nature_key()
		return current_tournament_rival_team
	if match_num == current_tournament_rival_match and current_tournament_rival_team.size() == expected_size:
		var all_legal = true
		for pid in current_tournament_rival_team:
			if not is_valid_tournament_rival_id(int(pid), allow_s):
				all_legal = false
				break
		if all_legal:
			return current_tournament_rival_team
		
	current_tournament_rival_team = generate_tournament_rival_team(match_num)
	current_tournament_rival_match = match_num
	return current_tournament_rival_team

# --- MÉTODOS DE CHAOS ODYSSEY ---

func has_all_preevolutions_unlocked(pkmn_id: int) -> bool:
	if not pokemon_catalog.has(pkmn_id):
		return false
	var cur_id = pkmn_id
	var visited: Array[int] = [cur_id]
	while true:
		var d = pokemon_catalog.get(cur_id, {})
		var ev_from = str(d.get("evolves_from", "")).strip_edges().to_lower()
		if ev_from == "":
			break
		var pre_id = -1
		for check_id in all_pokemon_ids:
			var td = pokemon_catalog.get(check_id, {})
			if str(td.get("name", "")).strip_edges().to_lower() == ev_from:
				pre_id = check_id
				break
		if pre_id == -1 or pre_id in visited:
			break
		if not is_pokemon_unlocked(pre_id):
			return false
		visited.append(pre_id)
		cur_id = pre_id
	return true

func is_valid_chaos_pokemon(pkmn_id: int) -> bool:
	if not pokemon_catalog.has(pkmn_id):
		return false
	if pkmn_id in ALL_BOSS_IDS or pkmn_id in [CRYSTAL_ONIX_ID, RED_GYARADOS_BOSS_ID]:
		return false
	if not is_pokemon_unlocked(pkmn_id):
		return false
	var cat = pokemon_catalog[pkmn_id]
	var r = str(cat.get("rarity", "Common")).strip_edges().to_lower()
	var st = str(cat.get("stage", "Basic")).strip_edges().to_lower()
	var ev_from = str(cat.get("evolves_from", "")).strip_edges()
	var is_legendary = ((r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]) or (st == "legendary")) and ev_from == ""
	var is_stage2_eligible = (st in ["stage 2", "stage2", "fase 2"]) and (is_pokemon_dragon(cat) or is_line_legendary(pkmn_id))
	
	if is_legendary:
		return true
	elif is_stage2_eligible:
		return has_all_preevolutions_unlocked(pkmn_id)
	return false

func is_line_legendary(pkmn_id: int) -> bool:
	if not pokemon_catalog.has(pkmn_id):
		return false
	var visited: Array[int] = []
	var curr_id = pkmn_id
	while curr_id >= 0 and not (curr_id in visited):
		visited.append(curr_id)
		var d = pokemon_catalog.get(curr_id, {})
		var r = str(d.get("rarity", "")).strip_edges().to_lower()
		var st = str(d.get("stage", "")).strip_edges().to_lower()
		if r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"] or st == "legendary":
			return true
		var evo_to = str(d.get("evolves_to", "")).strip_edges().to_lower()
		if evo_to == "":
			break
		var next_id = -1
		for target_id in all_pokemon_ids:
			var td = pokemon_catalog.get(target_id, {})
			if str(td.get("name", "")).strip_edges().to_lower() == evo_to:
				next_id = target_id
				break
		curr_id = next_id
	return false

func get_chaos_legendary_candidates() -> Array[int]:
	var candidates: Array[int] = []
	for id in all_pokemon_ids:
		if id in ALL_BOSS_IDS:
			continue
		var d = pokemon_catalog.get(id, {})
		var r = str(d.get("rarity", "")).strip_edges().to_lower()
		var st = str(d.get("stage", "")).strip_edges().to_lower()
		var ev_from = str(d.get("evolves_from", "")).strip_edges()
		var is_leg = (r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]) or (st == "legendary")
		if is_leg and ev_from == "":
			candidates.append(id)
	return candidates

func can_play_chaos_odyssey_today() -> bool:
	return chaos_last_played_date != Time.get_date_string_from_system()

func reset_chaos_odyssey() -> void:
	chaos_match_number = 1
	chaos_player_team_state.clear()
	chaos_inventory = DEFAULT_INVENTORY.duplicate()
	if has_unlocked_exp_share:
		chaos_inventory["exp_share"] = 1
	if has_unlocked_leftovers:
		chaos_inventory["leftovers"] = 1
	if has_unlocked_dragon_fang:
		chaos_inventory["dragon_fang"] = 1
	if has_unlocked_twisted_spoon:
		chaos_inventory["twisted_spoon"] = 1
	current_chaos_rival_team.clear()
	current_chaos_rival_match = -1
	save_profile()

func change_chaos_team(chosen_ids: Array, held_items: Array = []) -> void:
	var old_hp = {}
	var old_exp = {}
	var old_burn = {}
	var old_poison = {}
	var old_flinch = {}
	var old_held = {}
	for p in chaos_player_team_state:
		old_hp[p["id"]] = p["current_hp"]
		old_exp[p["id"]] = p.get("current_exp", 0)
		old_burn[p["id"]] = p.get("burn_turns", 0)
		old_poison[p["id"]] = p.get("is_poisoned", false)
		old_flinch[p["id"]] = p.get("is_flinched", false)
		old_held[p["id"]] = str(p.get("held_item", ""))
	chaos_player_team_state.clear()
	for cid in chosen_ids:
		if not is_valid_chaos_pokemon(cid):
			continue
		var inst = create_pokemon_instance(cid)
		if inst:
				var hp = old_hp.get(cid, inst.max_hp)
				var exp_val = old_exp.get(cid, 0)
				var burn_val = old_burn.get(cid, 0)
				var poison_val = old_poison.get(cid, false)
				var flinch_val = old_flinch.get(cid, false)
				var h_item = ""
				var s_idx = chaos_player_team_state.size()
				if not held_items.is_empty():
					if s_idx < held_items.size():
						h_item = str(held_items[s_idx])
				else:
					h_item = old_held.get(cid, "")
				for ex in chaos_player_team_state:
					if ex.get("held_item", "") == h_item and h_item != "":
						h_item = ""
						break
				chaos_player_team_state.append({
					"id": cid,
					"name": inst.name,
					"stage": inst.stage,
					"type": inst.type,
					"current_hp": hp,
					"max_hp": inst.max_hp,
					"speed": inst.speed,
					"texture_path": inst.texture_path,
					"current_exp": exp_val,
					"is_poisoned": poison_val,
					"burn_turns": burn_val,
					"is_flinched": flinch_val,
					"held_item": h_item
				})
	save_profile()

func get_chaos_match_info(match_num: int) -> Dictionary:
	match match_num:
		1:
			return {
				"match_num": 1,
				"desc": "Trial 1/7: 2 High-Tier Basic Pokémon",
				"reward_gold": 15,
				"reward_diamonds": 0,
				"super_potions": 0,
				"is_boss": false
			}
		2:
			return {
				"match_num": 2,
				"desc": "Trial 2/7: 2 Stage 1 + 1 High-Tier Basic Pokémon",
				"reward_gold": 20,
				"reward_diamonds": 0,
				"super_potions": 0,
				"is_boss": false
			}
		3:
			return {
				"match_num": 3,
				"desc": "Trial 3/7: 2 Stage 2 Pokémon",
				"reward_gold": 25,
				"reward_diamonds": 0,
				"super_potions": 0,
				"is_boss": false
			}
		4:
			return {
				"match_num": 4,
				"desc": "Trial 4/7: 1 High-Tier Basic + 1 Legendary Pokémon (Super Potion 🧪)",
				"reward_gold": 30,
				"reward_diamonds": 0,
				"super_potions": 1,
				"is_boss": false
			}
		5:
			return {
				"match_num": 5,
				"desc": "Trial 5/7: 1 Stage 1 + 1 Stage 2 + 1 Legendary Pokémon (Super Potion 🧪)",
				"reward_gold": 40,
				"reward_diamonds": 0,
				"super_potions": 1,
				"is_boss": false
			}
		6:
			return {
				"match_num": 6,
				"desc": "Trial 6/7: 2 Legendary Pokémon (Super Potion 🧪)",
				"reward_gold": 50,
				"reward_diamonds": 0,
				"super_potions": 1,
				"is_boss": false
			}
		7:
			return {
				"match_num": 7,
				"desc": "FINAL BOSS: 💎 Crystal Onix (Invincible Titan) — Mine 20-50 Diamonds!",
				"reward_gold": 0,
				"reward_diamonds": 0,
				"super_potions": 0,
				"is_boss": true
			}
		_:
			return {
				"match_num": match_num,
				"desc": "Chaos Complete",
				"reward_gold": 0,
				"reward_diamonds": 0,
				"super_potions": 0,
				"is_boss": false
			}

func generate_chaos_rival_team(match_num: int) -> Array[int]:
	match match_num:
		1:
			# Match 1: 2 Basics de tier alto
			var pool = get_tournament_candidates("basic", "any", ["A", "S"])
			if pool.is_empty():
				pool = get_tournament_candidates("basic", "any", ["B", "A", "S"])
			return pick_random_unique(pool, 2)
		2:
			# Match 2: 2 Stage 1 y un Basic de tier alto
			var s1 = pick_random_unique(get_tournament_candidates("stage 1", "any", ["B", "A"]), 2)
			var b = pick_random_unique(get_tournament_candidates("basic", "any", ["A", "S"]), 1, s1)
			return s1 + b
		3:
			# Match 3: 2 Stage 2
			var pool = get_tournament_candidates("stage 2", "any", ["B", "A"])
			if pool.size() < 2:
				pool = get_tournament_candidates("stage 2", "any", ["B", "A", "S"])
			return pick_random_unique(pool, 2)
		4:
			# Match 4: 1 basic tier alto, 1 legendario (Super Potion 🧪)
			var b = pick_random_unique(get_tournament_candidates("basic", "any", ["A", "S"]), 1)
			var leg = pick_random_unique(get_chaos_legendary_candidates(), 1, b)
			return b + leg
		5:
			# Match 5: 1 stage 1, 1 stage 2 y 1 legendario (Super Potion 🧪)
			var s1 = pick_random_unique(get_tournament_candidates("stage 1", "any", ["B", "A"]), 1)
			var s2_pool = get_tournament_candidates("stage 2", "any", ["B", "A"])
			if s2_pool.is_empty():
				s2_pool = get_tournament_candidates("stage 2", "any", ["B", "A", "S"])
			var s2 = pick_random_unique(s2_pool, 1, s1)
			var leg = pick_random_unique(get_chaos_legendary_candidates(), 1, s1 + s2)
			return s1 + s2 + leg
		6:
			# Match 6: 2 legendarios (Super Potion 🧪)
			return pick_random_unique(get_chaos_legendary_candidates(), 2)
		7:
			# Match 7: Final Boss Crystal Onix (Sin Items)
			return [CRYSTAL_ONIX_ID]
		_:
			return [CRYSTAL_ONIX_ID]

func get_chaos_rival_team(match_num: int) -> Array[int]:
	if match_num == current_chaos_rival_match and not current_chaos_rival_team.is_empty():
		return current_chaos_rival_team
		
	current_chaos_rival_team = generate_chaos_rival_team(match_num)
	current_chaos_rival_match = match_num
	return current_chaos_rival_team

# --- MÉTODOS DE LA LIGA DE CAMPEONATO ---
func is_pokemon_dragon(pkmn) -> bool:
	if not pkmn:
		return false
	var p_type = ""
	var p_name = ""
	if pkmn is Dictionary:
		p_type = str(pkmn.get("type", "")).to_upper()
		p_name = str(pkmn.get("name", ""))
	elif pkmn is int or pkmn is float:
		var d = pokemon_catalog.get(int(pkmn), {})
		p_type = str(d.get("type", "")).to_upper()
		p_name = str(d.get("name", ""))
	elif "type" in pkmn:
		p_type = str(pkmn.type).to_upper()
		p_name = str(pkmn.name) if "name" in pkmn else ""
	if p_type == "DRAGON":
		return true
	const KNOWN_DRAGONS = [
		"Dratini", "Dragonair", "Dragonite",
		"Kingdra",
		"Vibrava", "Flygon", "Swablu", "Altaria", "Bagon", "Shelgon", "Salamence",
		"Latias", "Latios", "Rayquaza", "Apex Rayquaza",
		"Gible", "Gabite", "Garchomp", "Dialga", "Palkia", "Giratina"
	]
	return p_name in KNOWN_DRAGONS

func can_play_championship_today() -> bool:
	var today = Time.get_date_string_from_system()
	return championship_last_cleared_date != today

func generate_championship_e4_selection() -> Array[String]:
	var all_keys = ELITE_FOUR_ROSTER.keys()
	all_keys.shuffle()
	var selected: Array[String] = []
	for i in range(min(4, all_keys.size())):
		selected.append(all_keys[i])
	return selected

func generate_championship_rival_team() -> Array[int]:
	# Slot 1: Cualquier Stage 2 de un inicial de cualquier generación
	var s2_pool = STARTER_STAGE2_NAMES.duplicate()
	s2_pool.shuffle()
	var slot1_id = -1
	for s_name in s2_pool:
		var pid = get_pokemon_id_by_name(s_name)
		if pid >= 0 and pokemon_catalog.has(pid):
			slot1_id = pid
			break
	if slot1_id < 0: slot1_id = 2 # Venusaur fallback
	
	# Slot 2: Un dragón en Stage 1 o 2
	var d_pool = DRAGON_STAGE1_2_NAMES.duplicate()
	d_pool.shuffle()
	var slot2_id = -1
	for d_name in d_pool:
		var pid = get_pokemon_id_by_name(d_name)
		if pid >= 0 and pokemon_catalog.has(pid) and pid != slot1_id:
			slot2_id = pid
			break
	if slot2_id < 0: slot2_id = 164 # Dragonite fallback
	
	# Slot 3: Un Pokémon Tier A o superior (Tier A, S, S+, o Legendario)
	var tier_pool: Array[int] = []
	for pid in pokemon_catalog:
		if pid == slot1_id or pid == slot2_id:
			continue
		if pid in ALL_BOSS_IDS:
			continue
		var cat = pokemon_catalog[pid]
		var tier = str(cat.get("tier", "")).to_upper()
		var rarity = str(cat.get("rarity", "")).to_lower()
		var stage = str(cat.get("stage", "")).to_lower()
		var is_leg = (rarity in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]) or (stage == "legendary")
		if tier in ["A", "S", "S+"] or is_leg:
			tier_pool.append(pid)
	tier_pool.shuffle()
	var slot3_id = tier_pool[0] if not tier_pool.is_empty() else 94 # Gengar fallback
	
	return [slot1_id, slot2_id, slot3_id]

func reset_championship_league(keep_selection: bool = false) -> void:
	championship_match_number = 1
	var had_flute = championship_inventory.get("poke_flute", 0)
	var had_exp = championship_inventory.get("exp_share", 0)
	championship_inventory = DEFAULT_INVENTORY.duplicate()
	if had_flute > 0:
		championship_inventory["poke_flute"] = 1
	if had_exp > 0 or has_unlocked_exp_share:
		championship_inventory["exp_share"] = 1
	if has_unlocked_leftovers:
		championship_inventory["leftovers"] = 1
	if has_unlocked_dragon_fang:
		championship_inventory["dragon_fang"] = 1
	if has_unlocked_twisted_spoon:
		championship_inventory["twisted_spoon"] = 1
	
	if not keep_selection or championship_active_e4_keys.size() < 4:
		championship_active_e4_keys = generate_championship_e4_selection()
		championship_rival_team = generate_championship_rival_team()

func get_championship_rival_team(match_num: int) -> Array[int]:
	if championship_active_e4_keys.size() < 4 or championship_rival_team.is_empty():
		reset_championship_league(false)
		
	if match_num >= 1 and match_num <= 4:
		var e4_key = championship_active_e4_keys[match_num - 1]
		var e4_data = ELITE_FOUR_ROSTER.get(e4_key, {})
		var pkmn_names = e4_data.get("team_pokemon_names", [])
		var result: Array[int] = []
		for p_name in pkmn_names:
			var pid = get_pokemon_id_by_name(p_name)
			if pid >= 0 and pokemon_catalog.has(pid):
				result.append(pid)
		if result.is_empty():
			return [131, 91, 87] # Lapras, Cloyster, Dewgong fallback
		return result
	elif match_num == 5:
		if championship_rival_team.is_empty():
			championship_rival_team = generate_championship_rival_team()
		return championship_rival_team
	return [149, 6, 94]

func get_championship_match_info(match_num: int) -> Dictionary:
	if championship_active_e4_keys.size() < 4 or championship_rival_team.is_empty():
		reset_championship_league(false)
		
	var is_sp = is_spanish()
	if match_num >= 1 and match_num <= 4:
		var e4_key = championship_active_e4_keys[match_num - 1]
		var e4_data = ELITE_FOUR_ROSTER.get(e4_key, {})
		var tname = str(e4_data.get("trainer_name_es" if is_sp else "trainer_name", e4_data.get("trainer_name", "Alto Mando")))
		var ttitle = str(e4_data.get("trainer_title_es" if is_sp else "trainer_title", e4_data.get("trainer_title", "Alto Mando")))
		var intro_txt = str(e4_data.get("intro_es" if is_sp else "intro", e4_data.get("intro", "")))
		return {
			"match_num": match_num,
			"phase_name": "Fase %d: %s %s" % [match_num, ttitle, tname] if is_sp else "Round %d: %s %s" % [match_num, ttitle, tname],
			"trainer_title": ttitle,
			"trainer_title_es": str(e4_data.get("trainer_title", "Alto Mando")),
			"trainer_name": tname,
			"trainer_name_es": str(e4_data.get("trainer_name", "Alto Mando")),
			"region": str(e4_data.get("region", "Kanto")),
			"intro": intro_txt,
			"intro_es": str(e4_data.get("intro", intro_txt)),
			"is_champion": false,
			"reward_diamonds": CHAMPIONSHIP_DIAMOND_REWARDS[match_num - 1]
		}
	else:
		return {
			"match_num": 5,
			"phase_name": "Fase 5: Combate Final del Campeonato" if is_sp else "Round 5: Championship Final Match",
			"trainer_title": "Campeón de la Liga" if is_sp else "League Champion",
			"trainer_title_es": "Campeón de la Liga",
			"trainer_name": "Rival Azul" if is_sp else "Rival Blue",
			"trainer_name_es": "Rival Azul",
			"region": "Championship",
			"intro": "¡Has llegado lejos, pero este es el pináculo de la Liga Pokémon! ¡Demuestra de qué estás hecho!" if is_sp else "You've come far, but this is the pinnacle of the Pokémon League! Show me what you've got!",
			"intro_es": "¡Has llegado lejos, pero este es el pináculo de la Liga Pokémon! ¡Demuestra de qué estás hecho!",
			"is_champion": true,
			"reward_diamonds": CHAMPIONSHIP_DIAMOND_REWARDS[4]
		}

func init_championship_team(selected_ids: Array, selected_held_items: Array = []) -> void:
	championship_player_team_state.clear()
	for i in range(selected_ids.size()):
		var pid = int(selected_ids[i])
		var cat_data = pokemon_catalog.get(pid, {})
		var max_hp = int(cat_data.get("hp", 20))
		var max_nrg = int(cat_data.get("max_energy", 3))
		var held = ""
		if i < selected_held_items.size():
			held = str(selected_held_items[i])
		var p_state = {
			"id": pid,
			"name": cat_data.get("name", "Unknown"),
			"current_hp": max_hp,
			"max_hp": max_hp,
			"current_energy": max_nrg,
			"current_exp": 0,
			"held_item": held,
			"is_fainted": false,
			"burn_turns": 0,
			"is_poisoned": false,
			"is_flinched": false
		}
		championship_player_team_state.append(p_state)
	save_profile()

func change_championship_team(selected_ids: Array, selected_held_items: Array = []) -> void:
	init_championship_team(selected_ids, selected_held_items)

func record_championship_victory(winning_team: Array) -> void:
	stats_championships_won += 1
	var team_records: Array[Dictionary] = []
	for p in winning_team:
		if not p: continue
		var pid = int(p.id if "id" in p else p.get("id", 0))
		var cat = pokemon_catalog.get(pid, {})
		var pname = str(p.name if "name" in p else p.get("name", cat.get("name", "Unknown")))
		var held = str(p.held_item if "held_item" in p else p.get("held_item", ""))
		var hp = int(p.max_hp if "max_hp" in p else p.get("max_hp", 20))
		var p_tex = str(cat.get("texture_path", cat.get("texture_file", "")))
		team_records.append({
			"id": pid,
			"name": pname,
			"hp": hp,
			"held_item": held,
			"texture": p_tex,
			"texture_path": str(cat.get("texture_path", "")),
			"texture_file": str(cat.get("texture_file", ""))
		})
	
	var today = Time.get_date_string_from_system()
	championship_last_cleared_date = today
	var entry = {
		"date": today,
		"team": team_records
	}
	championship_hall_of_fame.push_front(entry)
	if championship_hall_of_fame.size() > 50:
		championship_hall_of_fame.resize(50)
		
	if not championship_first_clear_claimed:
		championship_first_clear_claimed = true
		has_unlocked_leftovers = true
		has_unlocked_dragon_fang = true
		campaign_inventory["leftovers"] = 1
		campaign_inventory["dragon_fang"] = 1
		adventure_inventory["leftovers"] = 1
		adventure_inventory["dragon_fang"] = 1
		chaos_inventory["leftovers"] = 1
		chaos_inventory["dragon_fang"] = 1
		championship_inventory["leftovers"] = 1
		championship_inventory["dragon_fang"] = 1
		
	save_profile()

func get_item_texture(item_name: String) -> Texture2D:
	var clean = item_name.strip_edges().to_lower()
	var file_name = "C Potion.png"
	if clean == "revive":
		file_name = "R Revive.png"
	elif clean == "remedy":
		file_name = "C Remedy.png"
	elif clean == "ether":
		file_name = "C Ether.png"
	elif clean in ["super_potion", "superpotion", "super potion"]:
		file_name = "Superpotion.png"
	elif clean in ["hyper_potion", "hyperpotion", "hyper potion"]:
		file_name = "Hyperpotion.png"
	elif clean in ["menta", "mint", "nature_mint", "nature mint", "menta de naturaleza"]:
		file_name = "Menta.png"
	elif clean in ["poke_flute", "pokeflute", "poke flute", "poke_flauta", "pokeflauta", "poke flauta"]:
		file_name = "poke_flute.png"
	elif clean in ["exp_share", "expshare", "exp share", "repartir_experiencia", "repartir experiencia"]:
		file_name = "exp_share.png"
	elif clean in ["wise_glasses", "wiseglasses", "wise glasses", "gafas_especiales", "gafas especiales", "lentes_especiales", "lentes especiales", "special_glasses", "special glasses"]:
		file_name = "Gafas_especiales.png"
	elif clean in ["quick_claw", "quickclaw", "quick claw", "garra_rapida", "garra_rápida", "garra rapida"]:
		file_name = "Garra_Rápida.png"
	elif clean in ["leftovers", "restos"]:
		file_name = "Leftovers.png"
	elif clean in ["dragon_fang", "dragonfang", "dragon fang", "colmillo_dragon", "colmillo dragon", "colmillo_de_dragon", "colmillo de dragon"]:
		file_name = "Colmillo_de_Dragon.png"
	elif clean in ["twisted_spoon", "twistedspoon", "twisted spoon", "cuchara_torcida", "cuchara torcida"]:
		file_name = "Twisted_Spoon.png"
	elif clean in ["diamonds", "diamond", "diamante", "diamantes"]:
		file_name = "Diamante.png"
	else:
		var stone_clean = clean.replace("stone_", "").replace("_stone", "").replace(" stone", "").strip_edges()
		if stone_clean in ["fire", "water", "leaf", "thunder", "ground", "heart", "night", "psyche", "punch", "scale"]:
			file_name = "%s stone.png" % stone_clean
	var res_path = "res://assets/items/" + file_name
	if ResourceLoader.exists(res_path):
		return load(res_path)
	var paths = [
		ProjectSettings.globalize_path(res_path)
	]
	for p in paths:
		if FileAccess.file_exists(p):
			var img = Image.load_from_file(p)
			if img:
				return ImageTexture.create_from_image(img)
	return null

func get_badge_texture(region: String, badge_name: String) -> Texture2D:
	var reg_lower = region.strip_edges().to_lower()
	var b_clean = badge_name.strip_edges().to_lower().replace(" badge", "").replace("medalla ", "").replace("medalla_", "")
	var file_name = ""
	var badge_files = {
		# Kanto
		"boulder": "Medalla_Roca.png", "roca": "Medalla_Roca.png",
		"cascade": "Medalla_Cascada.png", "cascada": "Medalla_Cascada.png",
		"thunder": "Medalla_Trueno.png", "trueno": "Medalla_Trueno.png",
		"rainbow": "Medalla_Arcoíris.png", "arcoiris": "Medalla_Arcoíris.png", "arcoíris": "Medalla_Arcoíris.png",
		"soul": "Medalla_Alma.png", "alma": "Medalla_Alma.png",
		"marsh": "Medalla_Pantano.png", "pantano": "Medalla_Pantano.png",
		"volcano": "Medalla_Volcán.png", "volcan": "Medalla_Volcán.png", "volcán": "Medalla_Volcán.png",
		"earth": "Medalla_Tierra.png", "tierra": "Medalla_Tierra.png",
		# Johto
		"zephyr": "Medalla_Céfiro.png", "cefiro": "Medalla_Céfiro.png", "céfiro": "Medalla_Céfiro.png",
		"hive": "Medalla_Colmena.png", "colmena": "Medalla_Colmena.png",
		"plain": "Medalla_Planicie.png", "planicie": "Medalla_Planicie.png",
		"fog": "Medalla_Niebla.png", "niebla": "Medalla_Niebla.png",
		"storm": "Medalla_Tormenta.png", "tormenta": "Medalla_Tormenta.png",
		"mineral": "Medalla_Mineral.png",
		"glacier": "Medalla_Glaciar.png", "glaciar": "Medalla_Glaciar.png",
		"rising": "Medalla_Dragón.png", "dragon": "Medalla_Dragón.png", "dragón": "Medalla_Dragón.png",
		# Hoenn
		"stone": "Medalla_Piedra.png", "piedra": "Medalla_Piedra.png",
		"knuckle": "Medalla_Puño.png", "puno": "Medalla_Puño.png", "puño": "Medalla_Puño.png",
		"dynamo": "Medalla_Dinamo.png", "dinamo": "Medalla_Dinamo.png",
		"heat": "Medalla_Calor.png", "calor": "Medalla_Calor.png",
		"balance": "Medalla_Equilibrio.png", "equilibrio": "Medalla_Equilibrio.png",
		"feather": "Medalla_Pluma.png", "pluma": "Medalla_Pluma.png",
		"mind": "Medalla_Mente.png", "mente": "Medalla_Mente.png",
		"rain": "Medalla_Lluvia.png", "lluvia": "Medalla_Lluvia.png",
		# Sinnoh
		"coal": "Medalla_Lignito.png", "lenteja": "Medalla_Lignito.png", "lignito": "Medalla_Lignito.png",
		"forest": "Medalla_Bosque.png", "bosque": "Medalla_Bosque.png",
		"cobble": "Medalla_Adoquín.png", "adoquin": "Medalla_Adoquín.png", "adoquín": "Medalla_Adoquín.png",
		"fen": "Medalla_Ciénaga.png", "cienaga": "Medalla_Ciénaga.png", "ciénaga": "Medalla_Ciénaga.png",
		"relic": "Medalla_Reliquia.png", "reliquia": "Medalla_Reliquia.png",
		"mine": "Medalla_Mina.png",
		"icicle": "Medalla_Carámbano.png", "carambano": "Medalla_Carámbano.png", "carámbano": "Medalla_Carámbano.png",
		"beacon": "Medalla_Faro.png", "faro": "Medalla_Faro.png"
	}
	if badge_files.has(b_clean):
		file_name = badge_files[b_clean]
	if file_name != "":
		for folder in [reg_lower, "kanto", "johto", "hoenn", "sinnoh"]:
			var res_path = "res://assets/items/medals/" + folder + "/" + file_name
			if ResourceLoader.exists(res_path):
				return load(res_path)
			var paths = [
				ProjectSettings.globalize_path(res_path)
			]
			for p in paths:
				if FileAccess.file_exists(p):
					var img = Image.load_from_file(p)
					if img:
						return ImageTexture.create_from_image(img)
	return null

func get_championships_won_count() -> int:
	return maxi(stats_championships_won, championship_hall_of_fame.size())

const REGION_BADGES_DATA: Dictionary = {
	"Kanto": [
		{"id": 1, "name": "Boulder Badge", "name_es": "Medalla Roca", "file_key": "boulder"},
		{"id": 2, "name": "Cascade Badge", "name_es": "Medalla Cascada", "file_key": "cascade"},
		{"id": 3, "name": "Thunder Badge", "name_es": "Medalla Trueno", "file_key": "thunder"},
		{"id": 4, "name": "Rainbow Badge", "name_es": "Medalla Arcoíris", "file_key": "rainbow"},
		{"id": 5, "name": "Soul Badge", "name_es": "Medalla Alma", "file_key": "soul"},
		{"id": 6, "name": "Marsh Badge", "name_es": "Medalla Pantano", "file_key": "marsh"},
		{"id": 7, "name": "Volcano Badge", "name_es": "Medalla Volcán", "file_key": "volcano"},
		{"id": 8, "name": "Earth Badge", "name_es": "Medalla Tierra", "file_key": "earth"}
	],
	"Johto": [
		{"id": 101, "name": "Zephyr Badge", "name_es": "Medalla Céfiro", "file_key": "zephyr"},
		{"id": 102, "name": "Hive Badge", "name_es": "Medalla Colmena", "file_key": "hive"},
		{"id": 103, "name": "Plain Badge", "name_es": "Medalla Planicie", "file_key": "plain"},
		{"id": 104, "name": "Fog Badge", "name_es": "Medalla Niebla", "file_key": "fog"},
		{"id": 105, "name": "Storm Badge", "name_es": "Medalla Tormenta", "file_key": "storm"},
		{"id": 106, "name": "Mineral Badge", "name_es": "Medalla Mineral", "file_key": "mineral"},
		{"id": 107, "name": "Glacier Badge", "name_es": "Medalla Glaciar", "file_key": "glacier"},
		{"id": 108, "name": "Rising Badge", "name_es": "Medalla Dragón", "file_key": "rising"}
	],
	"Hoenn": [
		{"id": 201, "name": "Stone Badge", "name_es": "Medalla Piedra", "file_key": "stone"},
		{"id": 202, "name": "Knuckle Badge", "name_es": "Medalla Puño", "file_key": "knuckle"},
		{"id": 203, "name": "Dynamo Badge", "name_es": "Medalla Dinamo", "file_key": "dynamo"},
		{"id": 204, "name": "Heat Badge", "name_es": "Medalla Calor", "file_key": "heat"},
		{"id": 205, "name": "Balance Badge", "name_es": "Medalla Equilibrio", "file_key": "balance"},
		{"id": 206, "name": "Feather Badge", "name_es": "Medalla Pluma", "file_key": "feather"},
		{"id": 207, "name": "Mind Badge", "name_es": "Medalla Mente", "file_key": "mind"},
		{"id": 208, "name": "Rain Badge", "name_es": "Medalla Lluvia", "file_key": "rain"}
	],
	"Sinnoh": [
		{"id": 301, "name": "Coal Badge", "name_es": "Medalla Lignito", "file_key": "coal"},
		{"id": 302, "name": "Forest Badge", "name_es": "Medalla Bosque", "file_key": "forest"},
		{"id": 303, "name": "Cobble Badge", "name_es": "Medalla Adoquín", "file_key": "cobble"},
		{"id": 304, "name": "Fen Badge", "name_es": "Medalla Ciénaga", "file_key": "fen"},
		{"id": 305, "name": "Relic Badge", "name_es": "Medalla Reliquia", "file_key": "relic"},
		{"id": 306, "name": "Mine Badge", "name_es": "Medalla Mina", "file_key": "mine"},
		{"id": 307, "name": "Icicle Badge", "name_es": "Medalla Carámbano", "file_key": "icicle"},
		{"id": 308, "name": "Beacon Badge", "name_es": "Medalla Faro", "file_key": "beacon"}
	]
}

func get_earned_badges_by_region(custom_completed_episodes = null) -> Dictionary:
	var result: Dictionary = {
		"Kanto": [],
		"Johto": [],
		"Hoenn": [],
		"Sinnoh": []
	}
	var normalized_targets: Array[int] = []
	if custom_completed_episodes != null:
		if typeof(custom_completed_episodes) == TYPE_ARRAY:
			for item in custom_completed_episodes:
				normalized_targets.append(int(item))
	else:
		for item in adventure_completed_episodes:
			normalized_targets.append(int(item))
			
	for reg in REGION_BADGES_DATA:
		for b_info in REGION_BADGES_DATA[reg]:
			if int(b_info.id) in normalized_targets:
				var info_copy = b_info.duplicate()
				info_copy["texture"] = get_badge_texture(reg, b_info.file_key)
				result[reg].append(info_copy)
	return result

func get_badge_info_for_episode(episode_id: int) -> Dictionary:
	for reg in REGION_BADGES_DATA:
		for b_info in REGION_BADGES_DATA[reg]:
			if int(b_info.id) == episode_id:
				var info_copy = b_info.duplicate()
				info_copy["region"] = reg
				info_copy["texture"] = get_badge_texture(reg, b_info.file_key)
				return info_copy
	return {}

var booster_textures_cache: Dictionary = {}

func get_booster_pack_texture(pack_id_or_region: String = "kanto") -> Texture2D:
	var key = pack_id_or_region.strip_edges().to_lower()
	if booster_textures_cache.has(key):
		return booster_textures_cache[key]
		
	var pack_info = BOOSTER_PACKS.get(key, {})
	var candidates: Array[String] = []
	if not pack_info.is_empty():
		candidates.append(str(pack_info.get("texture_path", "")))
		candidates.append(str(pack_info.get("fallback_texture", "")))
	else:
		for pid in BOOSTER_PACKS:
			var p = BOOSTER_PACKS[pid]
			if p.get("region", "").to_lower() == key:
				candidates.append(str(p.get("texture_path", "")))
				candidates.append(str(p.get("fallback_texture", "")))
				break
				
	if candidates.is_empty():
		candidates.append("res://assets/Kanto Booster Pack.PNG")
		candidates.append("res://assets/kanto_booster_pack.png")
		
	for res_path in candidates:
		if res_path.is_empty():
			continue
		if ResourceLoader.exists(res_path):
			var tex = load(res_path)
			if tex:
				booster_textures_cache[key] = tex
				return tex
		var abs_p = ProjectSettings.globalize_path(res_path)
		if FileAccess.file_exists(abs_p):
			var img = Image.load_from_file(abs_p)
			if img:
				var itex = ImageTexture.create_from_image(img)
				booster_textures_cache[key] = itex
				return itex
				
	return null

func get_booster_pack_border_texture() -> Texture2D:
	var path = "res://assets/ui/borderstextures.png"
	if ResourceLoader.exists(path):
		return load(path)
	var abs_p = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_p):
		var img = Image.load_from_file(abs_p)
		if img:
			return ImageTexture.create_from_image(img)
	return null

func get_booster_rarity_rates(region: String = "") -> Array[Dictionary]:
	var counts = {}
	var target_ids: Array[int] = []
	var reg_lower = region.strip_edges().to_lower()
	if reg_lower != "" and not (reg_lower in ["all", "overall", "todas"]):
		for id in all_pokemon_ids:
			if id in ALL_BOSS_IDS:
				continue
			var d = pokemon_catalog.get(id, {})
			if str(d.get("region", "")).to_lower() == reg_lower:
				target_ids.append(id)
	if target_ids.is_empty():
		for id in all_pokemon_ids:
			if not (id in ALL_BOSS_IDS):
				target_ids.append(id)

	for id in target_ids:
		var d = pokemon_catalog.get(id, {})
		var r_name = _normalize_booster_tier(str(d.get("rarity", "Common")))
		counts[r_name] = counts.get(r_name, 0) + 1

	var total_pct = 0.0
	for r_name in BOOSTER_TIER_ORDER:
		if int(counts.get(r_name, 0)) > 0:
			total_pct += float(BOOSTER_TIER_RATES.get(r_name, 0.0))

	var rates: Array[Dictionary] = []
	for r_name in BOOSTER_TIER_ORDER:
		var c_cnt = int(counts.get(r_name, 0))
		var pct = (float(BOOSTER_TIER_RATES.get(r_name, 0.0)) / max(1.0, total_pct)) * 100.0 if c_cnt > 0 else 0.0
		var r_info = get_rarity_display_info(r_name)
		rates.append({
			"name": r_name,
			"stars": r_info.get("stars", "⭐"),
			"color": r_info.get("color", Color.WHITE),
			"border": r_info.get("border", Color.WHITE),
			"percent": pct,
			"count": c_cnt
		})
	return rates

var pokemon_textures_cache: Dictionary = {}

# Carga de texturas segura: busca primero en el proyecto y si no en la carpeta externa PKMN
func get_pokemon_texture(texture_path_or_file: String) -> Texture2D:
	if texture_path_or_file.strip_edges() == "":
		return null
	var key = texture_path_or_file.strip_edges()
	if pokemon_textures_cache.has(key):
		return pokemon_textures_cache[key]
		
	var tex: Texture2D = null
	var file_name = texture_path_or_file.get_file()
	
	# Candidatos a probar dentro de res://
	var res_candidates: Array[String] = []
	if texture_path_or_file.begins_with("res://"):
		res_candidates.append(texture_path_or_file)
	res_candidates.append("res://assets/cards/" + file_name)
	
	# Si tiene paréntesis como "125 (239).png", extraer "239.png" y "0239.png"
	var regex_paren = RegEx.new()
	regex_paren.compile("\\((\\d+)\\)")
	var match_res = regex_paren.search(file_name)
	if match_res:
		var inner_num = match_res.get_string(1)
		res_candidates.append("res://assets/cards/" + inner_num + ".png")
		res_candidates.append("res://assets/cards/%s.png" % inner_num.pad_zeros(3))
	
	for r_path in res_candidates:
		if ResourceLoader.exists(r_path):
			tex = load(r_path)
			if tex:
				break
				
	# Si no se encontró en res://, probar carga directa desde disco (PC)
	if not tex:
		var paths_on_disk = [
			ProjectSettings.globalize_path("res://assets/cards/" + file_name)
		]
		if match_res:
			var inner_num = match_res.get_string(1)
			paths_on_disk.append(ProjectSettings.globalize_path("res://assets/cards/" + inner_num + ".png"))
			paths_on_disk.append(ProjectSettings.globalize_path("res://assets/cards/%s.png" % inner_num.pad_zeros(3)))
			
		for disk_p in paths_on_disk:
			if FileAccess.file_exists(disk_p):
				var img = Image.load_from_file(disk_p)
				if img:
					tex = ImageTexture.create_from_image(img)
					break
					
	if tex:
		pokemon_textures_cache[key] = tex
	return tex

# --- ICONOS OFICIALES DE TIPOS ELEMENTALES ---
const TYPE_ICON_FILES = {
	"GRASS": "20px-Grass_icon.png",
	"FIRE": "20px-Fire_icon.png",
	"WATER": "20px-Water_icon.png",
	"THUNDER": "20px-Electric_icon.png",
	"ELECTRIC": "20px-Electric_icon.png",
	"NORMAL": "20px-Normal_icon.png",
	"DARK": "20px-Dark_icon.png",
	"POISON": "20px-Poison_icon.png",
	"BUG": "20px-Bug_icon.png",
	"FLYING": "20px-Flying_icon.png",
	"PSYCHIC": "20px-Psychic_icon.png",
	"FIGHTING": "20px-Fighting_icon.png",
	"GROUND": "20px-Ground_icon.png",
	"ROCK": "20px-Rock_icon.png",
	"STEEL": "20px-Steel_icon.png",
	"ICE": "20px-Ice_icon.png",
	"DRAGON": "20px-Dragon_icon.png",
	"FAIRY": "20px-Fairy_icon.png",
	"GHOST": "20px-Ghost_icon.png"
}

# --- COLORES PRIMARIOS ELEMENTALES ---
const TYPE_PRIMARY_COLORS: Dictionary = {
	"NORMAL": Color("#B0BEC5"), # Gris plateado brillante
	"FIRE": Color("#FF5722"), # Naranja fuego vibrante
	"WATER": Color("#29B6F6"), # Azul agua celeste vivo
	"GRASS": Color("#4CAF50"), # Verde esmeralda vivo
	"ELECTRIC": Color("#FFD700"), # Amarillo eléctrico puro
	"THUNDER": Color("#FFD700"),
	"ICE": Color("#4DD0E1"), # Cian hielo glaciar
	"FIGHTING": Color("#EF5350"), # Rojo carmesí marcial
	"POISON": Color("#AB47BC"), # Violeta magenta veneno
	"GROUND": Color("#D4A373"), # Tierra ocre cálido
	"FLYING": Color("#81D4FA"), # Celeste aerodinámico
	"PSYCHIC": Color("#F06292"), # Rosa psíquico
	"BUG": Color("#9CCC65"), # Verde lima bicho
	"ROCK": Color("#C49A6C"), # Roca bronce/arena cálido
	"GHOST": Color("#9575CD"), # Púrpura espectral
	"DRAGON": Color("#5C6BC0"), # Azul índigo dragón
	"STEEL": Color("#90A4AE"), # Acero azulado metálico
	"DARK": Color("#A55EEA"), # Amatista oscuro / siniestro legible
	"FAIRY": Color("#F48FB1"), # Rosa pastel hada
}

func get_type_primary_color(type_name: String) -> Color:
	var key = type_name.strip_edges().to_upper()
	if TYPE_PRIMARY_COLORS.has(key):
		return TYPE_PRIMARY_COLORS[key]
	return TYPE_PRIMARY_COLORS["NORMAL"]

var type_icons_cache: Dictionary = {}

func get_type_icon_texture(type_name: String) -> Texture2D:
	var key = type_name.strip_edges().to_upper()
	if type_icons_cache.has(key):
		return type_icons_cache[key]
		
	if not TYPE_ICON_FILES.has(key):
		return null
		
	var file_name = TYPE_ICON_FILES[key]
	var res_path = "res://assets/types/" + file_name
	var img: Image = null
	
	var disk_paths = [
		ProjectSettings.globalize_path(res_path)
	]
	for p in disk_paths:
		if FileAccess.file_exists(p):
			img = Image.load_from_file(p)
			if img:
				break
				
	if not img and ResourceLoader.exists(res_path):
		var src_tex = load(res_path)
		if src_tex is Texture2D:
			img = src_tex.get_image()
			
	var tex: Texture2D = null
	if img:
		img.convert(Image.FORMAT_RGBA8)
		var type_col = get_type_primary_color(key)
		for y in range(img.get_height()):
			for x in range(img.get_width()):
				var px = img.get_pixel(x, y)
				if px.a > 0.0:
					img.set_pixel(x, y, Color(type_col.r * px.r, type_col.g * px.g, type_col.b * px.b, px.a))
		tex = ImageTexture.create_from_image(img)
		type_icons_cache[key] = tex
	return tex

# --- COLORES DE IMPACTO ELEMENTAL PARA ANIMACIÓN DE ATAQUES ---
const TYPE_HIT_COLORS: Dictionary = {
	"NORMAL": Color(2.2, 2.2, 2.2), # Destello blanco de impacto
	"FIRE": Color(2.4, 0.45, 0.15), # Fuego ardiente naranja rojizo
	"WATER": Color(0.2, 1.3, 2.5), # Agua torrente azul celeste
	"GRASS": Color(0.3, 2.3, 0.4), # Planta verde esmeralda
	"ELECTRIC": Color(2.4, 2.2, 0.2), # Eléctrico amarillo relámpago
	"THUNDER": Color(2.4, 2.2, 0.2), # Equivalente
	"ICE": Color(0.8, 2.2, 2.5), # Hielo cian gélido
	"FIGHTING": Color(2.3, 0.65, 0.2), # Lucha rojo ladrillo / impacto marcial
	"POISON": Color(1.9, 0.3, 2.1), # Veneno magenta tóxico
	"GROUND": Color(2.1, 1.25, 0.4), # Tierra arcilla / ámbar
	"FLYING": Color(0.6, 1.8, 2.5), # Volador azul eólico
	"PSYCHIC": Color(2.4, 0.3, 1.4), # Psíquico rosa místico brillante
	"BUG": Color(1.3, 2.1, 0.35), # Bicho verde lima
	"ROCK": Color(1.8, 1.4, 0.7), # Roca ocre arenoso
	"GHOST": Color(1.3, 0.5, 2.2), # Fantasma púrpura espectral
	"DRAGON": Color(1.4, 0.6, 2.4), # Dragón índigo radiante
	"STEEL": Color(1.9, 2.1, 2.4), # Acero destello metálico plateado
	"DARK": Color(1.4, 0.4, 1.7), # Siniestro violeta oscuro
	"FAIRY": Color(2.4, 1.1, 1.8), # Hada rosa radiante
}

func get_type_hit_color(type_name: String) -> Color:
	var key = type_name.strip_edges().to_upper()
	if TYPE_HIT_COLORS.has(key):
		return TYPE_HIT_COLORS[key]
	return TYPE_HIT_COLORS["NORMAL"]

# --- GESTIÓN DE PERFIL, GUARDADO Y AJUSTES DE AUDIO ---
func has_saved_profile() -> bool:
	return FileAccess.file_exists(SAVE_FILE_PATH)

func get_music_db() -> float:
	if settings_music_muted or settings_music_volume <= 0.01:
		return -80.0
	return linear_to_db(clamp(settings_music_volume, 0.01, 1.0))

# --- SISTEMA DE BGM ALEATORIO POR CATEGORÍA (MENÚS Y COMBATES) ---
const BGM_MENU_TRACKS: Array[String] = [
	"res://assets/bgm/1 Title Screen.mp3",
	"res://assets/bgm/menu/1-04. Game Tutorial.mp3",
	"res://assets/bgm/menu/1-05. Welcome to the World of Pokemon.mp3",
	"res://assets/bgm/menu/1-06. Pallet Town.mp3",
	"res://assets/bgm/menu/1-08. Professor Oaks Laboratory.mp3",
	"res://assets/bgm/menu/1-13. Road to Viridian City.mp3",
	"res://assets/bgm/menu/1-21. Pokemon Center.mp3",
	"res://assets/bgm/menu/1-34. Mt Moon.mp3"
]

const BGM_BATTLE_TRACKS: Array[String] = [
	"res://assets/bgm/1-11. Battle! (Trainer).mp3",
	"res://assets/bgm/battle/1-18. Battle Wild Pokemon.mp3",
	"res://assets/bgm/battle/1-27. Battle Gym Leader.mp3",
	"res://assets/bgm/battle/1-53. Battle Legendary Pokemon.mp3",
	"res://assets/bgm/battle/1-68. Battle Mewtwo.mp3",
	"res://assets/bgm/battle/1-70. Final Battle Rival.mp3",
	"res://assets/bgm/battle/2-02. Battle Deoxys.mp3"
]

var _last_bgm_by_category: Dictionary = {}
var current_bgm_path: String = ""

func get_bgm_pool(category: String) -> Array[String]:
	var cat: String = category.strip_edges().to_upper()
	var base_list: Array[String] = BGM_BATTLE_TRACKS if cat == "BATTLE" else BGM_MENU_TRACKS
	var pool: Array[String] = []
	for p in base_list:
		if ResourceLoader.exists(p) and not (p in pool):
			pool.append(p)
	# Also discover any extra .mp3/.ogg dropped into assets/bgm/menu or assets/bgm/battle
	var scan_dir: String = "res://assets/bgm/battle" if cat == "BATTLE" else "res://assets/bgm/menu"
	var da := DirAccess.open(scan_dir)
	if da:
		da.list_dir_begin()
		var fname := da.get_next()
		while fname != "":
			if not da.current_is_dir():
				var low = fname.to_lower()
				if low.ends_with(".mp3") or low.ends_with(".ogg"):
					var full_p = scan_dir + "/" + fname
					if ResourceLoader.exists(full_p) and not (full_p in pool):
						pool.append(full_p)
			fname = da.get_next()
		da.list_dir_end()
	return pool

func pick_random_bgm_path(category: String) -> String:
	var cat: String = category.strip_edges().to_upper()
	var pool: Array[String] = get_bgm_pool(cat)
	if pool.is_empty():
		return ""
	var last_path: String = str(_last_bgm_by_category.get(cat, ""))
	var candidates: Array[String] = []
	if pool.size() > 1 and not last_path.is_empty():
		for p in pool:
			if p != last_path:
				candidates.append(p)
	if candidates.is_empty():
		candidates = pool
	var chosen: String = candidates[randi() % candidates.size()]
	_last_bgm_by_category[cat] = chosen
	current_bgm_path = chosen
	return chosen

func play_random_bgm_on_player(player: AudioStreamPlayer, category: String) -> String:
	if player == null:
		return ""
	var chosen: String = pick_random_bgm_path(category)
	if chosen.is_empty():
		return ""
	var strm = load(chosen)
	if strm == null:
		return ""
	if strm is AudioStreamMP3:
		(strm as AudioStreamMP3).loop = true
	elif strm is AudioStreamOggVorbis:
		(strm as AudioStreamOggVorbis).loop = true
	player.stop()
	player.stream = strm
	player.volume_db = get_music_db()
	player.play()
	return chosen

func get_sfx_db() -> float:
	if settings_sfx_muted or settings_sfx_volume <= 0.01:
		return -80.0
	return linear_to_db(clamp(settings_sfx_volume, 0.01, 1.0))

const WELCOME_GIFT_DIAMONDS: int = 25
const WELCOME_GIFT_RARE_CANDIES: int = 50

func can_claim_welcome_gift() -> bool:
	# Starter gift is now granted through the "start_adventure" ("Iniciar Aventura") achievement!
	return false

func claim_welcome_gift() -> bool:
	if not can_claim_welcome_gift():
		print("[GameData] ⚠️ Regalo de bienvenida ya reclamado o cuenta con actividad previa.")
		return false
	player_diamonds += WELCOME_GIFT_DIAMONDS
	player_rare_candies += WELCOME_GIFT_RARE_CANDIES
	profile_welcome_claimed = true
	save_profile(true)
	diamonds_changed.emit(player_diamonds)
	rare_candies_changed.emit(player_rare_candies)
	print("[GameData] 🎉 Regalo de bienvenida reclamado con éxito: +%d Gemas, +%d Caramelos!" % [WELCOME_GIFT_DIAMONDS, WELCOME_GIFT_RARE_CANDIES])
	return true

func create_new_profile(p_name: String = "Trainer", provider: String = "Guest", p_email: String = "", auto_sync_cloud: bool = false) -> void:
	var clean = p_name.strip_edges()
	profile_name = clean if clean != "" else "Trainer"
	profile_email = p_email.strip_edges()
	profile_id = "PKMN-%d" % (randi() % 900000 + 100000)
	profile_auth_provider = provider
	profile_is_logged_in = true
	profile_created_at = Time.get_datetime_string_from_system()
	if not profile_email.is_empty():
		profile_cloud_key = profile_email
	stats_tournaments_won = 0
	stats_battles_won = 0
	stats_battles_total = 0
	stats_packs_opened = 0
	stats_campaign_battles = 0
	stats_campaign_faints = 0
	stats_campaign_items_used = 0
	stats_stadium_tournaments_completed = 0
	stats_campaign_no_item_wins = 0
	stats_online_tourney_battles = 0
	stats_super_effective_hits = 0
	stats_coop_battles_won = 0
	stats_coop_clears = 0
	stats_hard_wins = 0
	stats_pvp_wins = 0
	stats_pvp_total = 0
	packs_since_last_legendary = 0
	selected_difficulty = DIFFICULTY_NORMAL
	active_run_difficulty = DIFFICULTY_NORMAL
	adventure_episode_best_difficulty.clear()
	player_diamonds = 0
	player_rare_candies = 0
	player_mints = 0
	player_shiny_tokens = 0
	player_unlocked_ids.clear()
	player_card_stocks.clear()
	player_line_upgrades.clear()
	player_favorites.clear()
	profile_showcase_ids.clear()
	unlocked_achievements.clear()
	pending_achievement_notifications.clear()
	set_active_campaign_gold(0)
	profile_welcome_claimed = true
	var is_v1_now = is_v1_launch_active()
	profile_v1_launch_reset_done = is_v1_now
	profile_played_pre_v1 = not is_v1_now
	profile_is_pioneer = not is_v1_now
	reset_campaign(false)
	is_tutorial_mode = false
	tutorial_completed = false
	tutorial_reward_claimed = false
	just_completed_tutorial = false
	just_completed_tutorial_combat1 = false
	tutorial_step = 1
	tutorial_starter_id = -1
	tutorial_stage1_id = -1
	tutorial_rival_id = -1
	tutorial_rival_stage1_id = -1
	tutorial_combat_phase = 1
	seen_onboarding_tips.clear()
	adventure_current_episode = 1
	adventure_current_stage = 1
	adventure_inventory = DEFAULT_INVENTORY.duplicate()
	adventure_player_team_state.clear()
	adventure_completed_episodes.clear()
	adventure_unlocked_episodes = [1]
	adventure_ep5_selected_route = "rocket_hideout"
	adventure_ep5_cleared_routes.clear()
	adventure_ep6_selected_route = "silph_co"
	adventure_ep6_cleared_routes.clear()
	adventure_ep7_selected_route = "pokemon_mansion"
	adventure_ep7_cleared_routes.clear()
	adventure_ep106_cleared_routes.clear()
	adventure_ep107_cleared_routes.clear()
	adventure_ep108_cleared_routes.clear()
	adventure_ep204_cleared_routes.clear()
	adventure_ep206_cleared_routes.clear()
	adventure_ep208_cleared_routes.clear()
	adventure_ep304_cleared_routes.clear()
	adventure_ep306_cleared_routes.clear()
	adventure_ep308_cleared_routes.clear()
	lake_of_rage_completed = false
	psychic_duel_completed = false
	psychic_duel_first_clear_claimed = false
	has_unlocked_twisted_spoon = false
	psychic_duel_current_round = 1
	psychic_duel_player_team_state.clear()
	psychic_duel_inventory = DEFAULT_INVENTORY.duplicate()
	celestial_flight_completed = false
	celestial_flight_first_clear_claimed = false
	has_unlocked_quick_claw = false
	celestial_flight_current_round = 1
	celestial_flight_player_team_state.clear()
	celestial_flight_inventory = DEFAULT_INVENTORY.duplicate()
	primal_call_completed = false
	primal_call_first_clear_claimed = false
	has_unlocked_wise_glasses = false
	primal_call_current_round = 1
	primal_call_player_team_state.clear()
	primal_call_inventory = DEFAULT_INVENTORY.duplicate()
	
	# Conservar cartas si ya existían cartas desbloqueadas en este dispositivo
	if player_unlocked_ids.is_empty():
		player_card_stocks.clear()
		for id in all_pokemon_ids:
			if pokemon_catalog[id].get("unlocked_start", false):
				player_unlocked_ids.append(id)
				player_card_stocks[id] = 1
		player_unlocked_ids.sort()
	else:
		for id in player_unlocked_ids:
			if not player_card_stocks.has(id) or player_card_stocks[id] < 1:
				player_card_stocks[id] = 1
				
	player_favorites.clear()
	profile_showcase_ids.clear()
	for id in player_unlocked_ids:
		if profile_showcase_ids.size() < 3:
			profile_showcase_ids.append(id)
				
	# Otorgar el regalo de inicio mediante el primer logro "Iniciar Aventura" (+25 💎 + 20 G)
	unlock_achievement("start_adventure")
	save_profile(auto_sync_cloud)
	diamonds_changed.emit(player_diamonds)
	rare_candies_changed.emit(player_rare_candies)
	print("Profile created for Trainer '%s' (Email: '%s'). Start Adventure achievement unlocked!" % [profile_name, profile_email])

## Reinicio único de lanzamiento v1.0: limpia todo el progreso a 0 conservando identidad, amigos y ajustes,
## y otorga los logros "Iniciar Aventura" (+25 💎 + 20 G) y "Pionero" (+250 💎) a cuentas creadas antes de v1.0.
func apply_v1_launch_reset(grant_pioneer: bool = true, trigger_cloud_sync: bool = true, save_after: bool = true) -> void:
	stats_tournaments_won = 0
	stats_championships_won = 0
	stats_battles_won = 0
	stats_battles_total = 0
	stats_packs_opened = 0
	stats_campaign_battles = 0
	stats_campaign_faints = 0
	stats_campaign_items_used = 0
	stats_stadium_tournaments_completed = 0
	stats_campaign_no_item_wins = 0
	stats_online_tourney_battles = 0
	stats_super_effective_hits = 0
	stats_coop_battles_won = 0
	stats_coop_clears = 0
	stats_hard_wins = 0
	stats_pvp_wins = 0
	stats_pvp_total = 0
	packs_since_last_legendary = 0
	selected_difficulty = DIFFICULTY_NORMAL
	active_run_difficulty = DIFFICULTY_NORMAL
	adventure_episode_best_difficulty.clear()

	player_diamonds = 0
	player_rare_candies = 0
	player_mints = 0
	player_shiny_tokens = 0
	set_active_campaign_gold(0)

	player_unlocked_ids.clear()
	player_card_stocks.clear()
	for id in all_pokemon_ids:
		if pokemon_catalog[id].get("unlocked_start", false):
			player_unlocked_ids.append(id)
			player_card_stocks[id] = 1
	player_unlocked_ids.sort()
	player_line_upgrades.clear()
	player_favorites.clear()
	profile_showcase_ids.clear()

	has_unlocked_exp_share = false
	has_unlocked_leftovers = false
	has_unlocked_dragon_fang = false
	has_unlocked_twisted_spoon = false
	has_unlocked_quick_claw = false
	has_unlocked_wise_glasses = false

	reset_campaign(false)
	is_tutorial_mode = false
	tutorial_completed = false
	tutorial_reward_claimed = false
	just_completed_tutorial = false
	just_completed_tutorial_combat1 = false
	tutorial_step = 1
	tutorial_starter_id = -1
	tutorial_stage1_id = -1
	tutorial_rival_id = -1
	tutorial_rival_stage1_id = -1
	tutorial_combat_phase = 1
	seen_onboarding_tips.clear()

	adventure_current_episode = 1
	adventure_current_stage = 1
	adventure_inventory = DEFAULT_INVENTORY.duplicate()
	adventure_player_team_state.clear()
	adventure_completed_episodes.clear()
	adventure_unlocked_episodes = [1]
	adventure_ep5_selected_route = "rocket_hideout"
	adventure_ep5_cleared_routes.clear()
	adventure_ep6_selected_route = "silph_co"
	adventure_ep6_cleared_routes.clear()
	adventure_ep7_selected_route = "pokemon_mansion"
	adventure_ep7_cleared_routes.clear()
	adventure_ep106_cleared_routes.clear()
	adventure_ep107_cleared_routes.clear()
	adventure_ep108_cleared_routes.clear()
	adventure_ep204_cleared_routes.clear()
	adventure_ep206_cleared_routes.clear()
	adventure_ep208_cleared_routes.clear()
	adventure_ep304_cleared_routes.clear()
	adventure_ep306_cleared_routes.clear()
	adventure_ep308_cleared_routes.clear()

	chaos_match_number = 1
	chaos_player_team_state.clear()
	chaos_inventory = DEFAULT_INVENTORY.duplicate()
	championship_match_number = 1
	championship_player_team_state.clear()
	championship_inventory = DEFAULT_INVENTORY.duplicate()
	championship_hall_of_fame.clear()
	championship_last_cleared_date = ""
	lake_of_rage_completed = false
	psychic_duel_completed = false
	psychic_duel_first_clear_claimed = false
	psychic_duel_current_round = 1
	psychic_duel_player_team_state.clear()
	psychic_duel_inventory = DEFAULT_INVENTORY.duplicate()
	celestial_flight_completed = false
	celestial_flight_first_clear_claimed = false
	celestial_flight_current_round = 1
	celestial_flight_player_team_state.clear()
	celestial_flight_inventory = DEFAULT_INVENTORY.duplicate()
	primal_call_completed = false
	primal_call_first_clear_claimed = false
	primal_call_current_round = 1
	primal_call_player_team_state.clear()
	primal_call_inventory = DEFAULT_INVENTORY.duplicate()
	coop_my_team_state.clear()
	coop_partner_team_state.clear()
	online_tourney_team_state.clear()
	tournament_rewards_last_date = ""
	tournament_claimed_matches_today.clear()
	daily_login_last_date = ""
	daily_login_streak = 0
	daily_login_claimed_today = false
	daily_missions_date = ""
	daily_missions.clear()
	daily_bonus_chest_claimed = false

	unlocked_achievements.clear()
	pending_achievement_notifications.clear()

	profile_welcome_claimed = true
	profile_v1_launch_reset_done = true
	profile_is_pioneer = grant_pioneer
	profile_played_pre_v1 = grant_pioneer
	initial_settings_shown = false

	# Otorgar los logros iniciales de lanzamiento v1.0
	unlock_achievement("start_adventure")
	if grant_pioneer:
		unlock_achievement("pioneer_v1")

	diamonds_changed.emit(player_diamonds)
	rare_candies_changed.emit(player_rare_candies)
	mints_changed.emit(player_mints)
	card_stocks_changed.emit()
	line_upgrades_changed.emit()

	if save_after:
		save_profile(trigger_cloud_sync)
	print("[GameData] 🚀 v1.0 Launch Reset applied for '%s' (Pioneer=%s, Diamonds=%d, Gold=%d)" % [profile_name, str(profile_is_pioneer), player_diamonds, get_active_campaign_gold()])

func create_or_update_profile(p_name: String, provider: String = "Local", p_email: String = "", auto_sync_cloud: bool = false) -> void:
	var clean = p_name.strip_edges()
	if clean != "" and clean != "Trainer":
		profile_name = clean
	elif profile_name.is_empty() or profile_name == "Trainer":
		if clean != "":
			profile_name = clean
	if p_email.strip_edges() != "":
		profile_email = p_email.strip_edges()
		profile_cloud_key = profile_email
	profile_auth_provider = provider
	profile_is_logged_in = true
	if profile_created_at == "":
		profile_created_at = Time.get_datetime_string_from_system()
	save_profile(auto_sync_cloud)

func get_save_dict() -> Dictionary:
	return {
		"version": 1,
		"profile": {
			"name": profile_name,
			"avatar": profile_avatar,
			"trainer_alias": profile_name,
			"email": profile_email,
			"id": profile_id,
			"auth_provider": profile_auth_provider,
			"is_logged_in": profile_is_logged_in,
			"created_at": profile_created_at,
			"cloud_key": profile_cloud_key,
			"welcome_gift_claimed": profile_welcome_claimed,
			"is_pioneer": profile_is_pioneer,
			"played_pre_v1": profile_played_pre_v1,
			"v1_launch_reset_done": profile_v1_launch_reset_done,
			"last_activity_at": profile_last_activity_at,
			"last_active_unix": profile_last_active_unix,
			"favorite_showcase": profile_showcase_ids.duplicate()
		},
		"favorites": player_favorites.duplicate(),
		"favorite_showcase": profile_showcase_ids.duplicate(),
		"stats": {
			"tournaments_won": stats_tournaments_won,
			"championships_won": stats_championships_won,
			"battles_won": stats_battles_won,
			"battles_total": stats_battles_total,
			"packs_opened": stats_packs_opened,
			"campaign_battles": stats_campaign_battles,
			"campaign_faints": stats_campaign_faints,
			"campaign_items_used": stats_campaign_items_used,
			"stadium_tournaments_completed": stats_stadium_tournaments_completed,
			"campaign_no_item_wins": stats_campaign_no_item_wins,
			"online_tourney_battles": stats_online_tourney_battles,
			"super_effective_hits": stats_super_effective_hits,
			"coop_battles_won": stats_coop_battles_won,
			"coop_clears": stats_coop_clears,
			"hard_wins": stats_hard_wins,
			"pvp_wins": stats_pvp_wins,
			"pvp_total": stats_pvp_total,
			"packs_since_last_legendary": packs_since_last_legendary
		},
		"economy": {
			"diamonds": player_diamonds,
			"rare_candies": player_rare_candies,
			"mints": player_mints,
			"shiny_tokens": player_shiny_tokens,
			"gold": get_active_campaign_gold()
		},
		"line_upgrades": player_line_upgrades.duplicate(true),
		"collection": {
			"unlocked_ids": player_unlocked_ids,
			"stocks": player_card_stocks
		},
		"player_team_held_items": player_team_held_items.duplicate(),
		"campaign": {
			"match_number": campaign_match_number,
			"gold": campaign_gold,
			"inventory": campaign_inventory,
			"team_state": campaign_player_team_state,
			"tutorial_completed": tutorial_completed,
			"tutorial_reward_claimed": tutorial_reward_claimed,
			"tutorial_step": tutorial_step,
			"tutorial_starter_id": tutorial_starter_id,
			"tutorial_stage1_id": tutorial_stage1_id,
			"tutorial_rival_id": tutorial_rival_id,
			"tutorial_rival_stage1_id": tutorial_rival_stage1_id,
			"tutorial_combat_phase": tutorial_combat_phase,
			"seen_onboarding_tips": seen_onboarding_tips.duplicate(),
			"selected_difficulty": selected_difficulty,
			"active_run_difficulty": active_run_difficulty,
			"tournament_rewards_last_date": tournament_rewards_last_date,
			"tournament_claimed_matches_today": tournament_claimed_matches_today.duplicate(),
			"current_tournament_champion_key": current_tournament_champion_key,
			"current_tournament_ace_nature": current_tournament_ace_nature
		},
		"adventure": {
			"current_episode": adventure_current_episode,
			"current_stage": adventure_current_stage,
			"gold": adventure_gold,
			"inventory": adventure_inventory.duplicate(true),
			"team_state": adventure_player_team_state.duplicate(true),
			"completed_episodes": adventure_completed_episodes.duplicate(),
			"episode_best_difficulty": adventure_episode_best_difficulty.duplicate(),
			"unlocked_episodes": adventure_unlocked_episodes.duplicate(),
			"ep5_selected_route": adventure_ep5_selected_route,
			"ep5_cleared_routes": adventure_ep5_cleared_routes.duplicate(),
			"ep6_selected_route": adventure_ep6_selected_route,
			"ep6_cleared_routes": adventure_ep6_cleared_routes.duplicate(),
			"ep7_selected_route": adventure_ep7_selected_route,
			"ep7_cleared_routes": adventure_ep7_cleared_routes.duplicate(),
			"ep106_selected_route": adventure_ep106_selected_route,
			"ep106_cleared_routes": adventure_ep106_cleared_routes.duplicate(),
			"ep107_selected_route": adventure_ep107_selected_route,
			"ep107_cleared_routes": adventure_ep107_cleared_routes.duplicate(),
			"ep108_selected_route": adventure_ep108_selected_route,
			"ep108_cleared_routes": adventure_ep108_cleared_routes.duplicate(),
			"ep204_selected_route": adventure_ep204_selected_route,
			"ep204_cleared_routes": adventure_ep204_cleared_routes.duplicate(),
			"ep206_selected_route": adventure_ep206_selected_route,
			"ep206_cleared_routes": adventure_ep206_cleared_routes.duplicate(),
			"ep208_selected_route": adventure_ep208_selected_route,
			"ep208_cleared_routes": adventure_ep208_cleared_routes.duplicate(),
			"ep304_selected_route": adventure_ep304_selected_route,
			"ep304_cleared_routes": adventure_ep304_cleared_routes.duplicate(),
			"ep306_selected_route": adventure_ep306_selected_route,
			"ep306_cleared_routes": adventure_ep306_cleared_routes.duplicate(),
			"ep308_selected_route": adventure_ep308_selected_route,
			"ep308_cleared_routes": adventure_ep308_cleared_routes.duplicate(),
			"lake_of_rage_completed": lake_of_rage_completed,
			"psychic_duel_completed": psychic_duel_completed,
			"psychic_duel_first_clear_claimed": psychic_duel_first_clear_claimed,
			"has_twisted_spoon": has_unlocked_twisted_spoon,
			"psychic_duel_current_round": psychic_duel_current_round,
			"psychic_duel_team_state": psychic_duel_player_team_state.duplicate(true),
			"psychic_duel_inventory": psychic_duel_inventory.duplicate(true),
			"celestial_flight_completed": celestial_flight_completed,
			"celestial_flight_first_clear_claimed": celestial_flight_first_clear_claimed,
			"has_quick_claw": has_unlocked_quick_claw,
			"celestial_flight_current_round": celestial_flight_current_round,
			"celestial_flight_team_state": celestial_flight_player_team_state.duplicate(true),
			"celestial_flight_inventory": celestial_flight_inventory.duplicate(true),
			"primal_call_completed": primal_call_completed,
			"primal_call_first_clear_claimed": primal_call_first_clear_claimed,
			"has_wise_glasses": has_unlocked_wise_glasses,
			"primal_call_current_round": primal_call_current_round,
			"primal_call_team_state": primal_call_player_team_state.duplicate(true),
			"primal_call_inventory": primal_call_inventory.duplicate(true),
			"selected_region": adventure_selected_region
		},
		"chaos_odyssey": {
			"match_number": chaos_match_number,
			"inventory": chaos_inventory.duplicate(true),
			"team_state": chaos_player_team_state.duplicate(true),
			"boss_damage_record": chaos_boss_damage_record,
			"last_played_date": chaos_last_played_date
		},
		"championship": {
			"match_number": championship_match_number,
			"inventory": championship_inventory.duplicate(true),
			"team_state": championship_player_team_state.duplicate(true),
			"active_e4_keys": championship_active_e4_keys.duplicate(),
			"rival_team": championship_rival_team.duplicate(),
			"last_cleared_date": championship_last_cleared_date,
			"first_clear_claimed": championship_first_clear_claimed,
			"hall_of_fame": championship_hall_of_fame.duplicate(true),
			"has_leftovers": has_unlocked_leftovers,
			"has_dragon_fang": has_unlocked_dragon_fang
		},
		"settings": {
			"language": settings_language,
			"ui_frame": settings_ui_frame,
			"pc_window_mode": settings_pc_window_mode,
			"text_scale": settings_text_scale,
			"notif_invites": settings_notif_invites,
			"notif_friends": settings_notif_friends,
			"notif_daily": settings_notif_daily,
			"notif_events": settings_notif_events,
			"notif_sound": settings_notif_sound,
			"music_volume": settings_music_volume,
			"music_muted": settings_music_muted,
			"sfx_volume": settings_sfx_volume,
			"sfx_muted": settings_sfx_muted,
			"initial_settings_shown": initial_settings_shown,
			"battle_log_max_messages": battle_log_max_messages,
			"battle_log_fade_strength": battle_log_fade_strength,
			"battle_log_font_size": battle_log_font_size
		},
		"daily": {
			"login_last_date": daily_login_last_date,
			"login_streak": daily_login_streak,
			"login_claimed_today": daily_login_claimed_today,
			"missions_date": daily_missions_date,
			"missions": daily_missions,
			"bonus_chest_claimed": daily_bonus_chest_claimed
		},
		"friends": player_friends.duplicate(true),
		"achievements": {
			"unlocked": unlocked_achievements.duplicate(),
			"pending_notifications": pending_achievement_notifications.duplicate(),
			"has_exp_share": has_unlocked_exp_share
		}
	}

func apply_save_dict(data: Dictionary, force_v1_check: bool = false, is_cloud_sync: bool = false) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		return false
		
	# Cargar perfil
	var prof = data.get("profile", {})
	var prev_email_norm := profile_email.strip_edges().to_lower()
	var prev_id_norm := profile_id.strip_edges()
	var incoming_email_norm := str(prof.get("email", "")).strip_edges().to_lower()
	var incoming_id_norm := str(prof.get("id", "")).strip_edges()
	var is_same_account: bool = (
		(not prev_email_norm.is_empty() and prev_email_norm == incoming_email_norm)
		or (not prev_id_norm.is_empty() and prev_id_norm == incoming_id_norm)
	)
	var prev_unlocked_achievements: Array[String] = []
	if is_same_account:
		prev_unlocked_achievements.assign(unlocked_achievements)
	var incoming_name = str(prof.get("trainer_alias", prof.get("name", ""))).strip_edges()
	if incoming_name != "" and incoming_name != "Trainer":
		profile_name = incoming_name
	elif profile_name.is_empty() or profile_name == "Trainer":
		if incoming_name != "":
			profile_name = incoming_name
		else:
			profile_name = "Trainer"
	
	profile_email = prof.get("email", "")
	profile_avatar = str(prof.get("avatar", "leaf"))
	profile_id = prof.get("id", "")
	profile_auth_provider = prof.get("auth_provider", "Guest")
	profile_is_logged_in = prof.get("is_logged_in", false)
	profile_created_at = prof.get("created_at", "")
	profile_cloud_key = prof.get("cloud_key", "")
	profile_welcome_claimed = bool(prof.get("welcome_gift_claimed", false))
	var incoming_v1_done: bool = bool(prof.get("v1_launch_reset_done", false))
	var incoming_pioneer: bool = bool(prof.get("is_pioneer", false))
	var incoming_pre_v1: bool = bool(prof.get("played_pre_v1", false))
	var loaded_act_at = str(prof.get("last_activity_at", ""))
	var loaded_act_u = int(prof.get("last_active_unix", 0))
	profile_last_activity_at = loaded_act_at
	profile_last_active_unix = loaded_act_u
	if profile_cloud_key.is_empty() and not profile_email.is_empty():
		profile_cloud_key = profile_email
		
	# Cargar amigos
	player_friends.clear()
	var raw_friends = data.get("friends", [])
	if typeof(raw_friends) == TYPE_ARRAY:
		for item in raw_friends:
			if typeof(item) == TYPE_DICTIONARY:
				player_friends.append(item.duplicate(true))

	# Detectar migración única de lanzamiento v1.0 para cuentas pre-lanzamiento (conserva identidad, amigos y ajustes)
	if (is_v1_launch_active() or force_v1_check) and not incoming_v1_done:
		var raw_col_chk = data.get("collection", {})
		var raw_st_chk = data.get("stats", {})
		var had_pre_v1_activity: bool = (
			incoming_pre_v1
			or incoming_pioneer
			or not profile_created_at.is_empty()
			or (raw_col_chk is Dictionary and raw_col_chk.get("unlocked_ids", []).size() > 0)
			or (raw_st_chk is Dictionary and (int(raw_st_chk.get("battles_total", 0)) > 0 or int(raw_st_chk.get("packs_opened", 0)) > 0))
		)
		if had_pre_v1_activity:
			var sett_pre = data.get("settings", {})
			if sett_pre is Dictionary and not sett_pre.is_empty():
				settings_language = normalize_language_code(str(sett_pre.get("language", settings_language)))
				settings_ui_frame = str(get_gba_frame_info(str(sett_pre.get("ui_frame", settings_ui_frame)))["key"])
				settings_pc_window_mode = normalize_pc_window_mode(str(sett_pre.get("pc_window_mode", settings_pc_window_mode)))
				settings_text_scale = normalize_text_scale(str(sett_pre.get("text_scale", settings_text_scale)))
				settings_music_volume = float(sett_pre.get("music_volume", 0.8))
				settings_music_muted = bool(sett_pre.get("music_muted", false))
				settings_sfx_volume = float(sett_pre.get("sfx_volume", 0.9))
				settings_sfx_muted = bool(sett_pre.get("sfx_muted", false))
				apply_language_to_scene_tree()
			apply_v1_launch_reset(true, not force_v1_check, not force_v1_check)
			return true

	profile_v1_launch_reset_done = incoming_v1_done
	profile_is_pioneer = incoming_pioneer or incoming_pre_v1 or (not is_v1_launch_active())
	profile_played_pre_v1 = incoming_pre_v1 or (not is_v1_launch_active())
				
	# Cargar favoritos
	player_favorites.clear()
	var raw_favs = data.get("favorites", prof.get("favorites", []))
	if typeof(raw_favs) == TYPE_ARRAY:
		for fid in raw_favs:
			var int_fid = int(fid)
			if int_fid not in player_favorites:
				player_favorites.append(int_fid)

	# Cargar showcase de 3 favoritos
	profile_showcase_ids.clear()
	var raw_showcase = data.get("favorite_showcase", prof.get("favorite_showcase", []))
	if typeof(raw_showcase) == TYPE_ARRAY:
		for sid in raw_showcase:
			var int_sid = int(sid)
			if int_sid not in profile_showcase_ids and profile_showcase_ids.size() < 3:
				profile_showcase_ids.append(int_sid)
				
	# Cargar estadísticas con fusión (mantener el máximo progreso alcanzado)
	var st = data.get("stats", {})
	stats_tournaments_won = maxi(stats_tournaments_won, int(st.get("tournaments_won", 0)))
	stats_championships_won = maxi(stats_championships_won, maxi(int(st.get("championships_won", 0)), championship_hall_of_fame.size()))
	stats_battles_won = maxi(stats_battles_won, int(st.get("battles_won", 0)))
	stats_battles_total = maxi(stats_battles_total, int(st.get("battles_total", 0)))
	stats_packs_opened = maxi(stats_packs_opened, int(st.get("packs_opened", 0)))
	stats_campaign_battles = maxi(stats_campaign_battles, int(st.get("campaign_battles", 0)))
	stats_campaign_faints = maxi(stats_campaign_faints, int(st.get("campaign_faints", 0)))
	stats_campaign_items_used = maxi(stats_campaign_items_used, int(st.get("campaign_items_used", 0)))
	stats_stadium_tournaments_completed = maxi(stats_stadium_tournaments_completed, int(st.get("stadium_tournaments_completed", stats_tournaments_won)))
	stats_campaign_no_item_wins = maxi(stats_campaign_no_item_wins, int(st.get("campaign_no_item_wins", 0)))
	stats_online_tourney_battles = maxi(stats_online_tourney_battles, int(st.get("online_tourney_battles", 0)))
	stats_super_effective_hits = maxi(stats_super_effective_hits, int(st.get("super_effective_hits", 0)))
	stats_coop_battles_won = maxi(stats_coop_battles_won, int(st.get("coop_battles_won", 0)))
	stats_coop_clears = maxi(stats_coop_clears, int(st.get("coop_clears", 0)))
	stats_hard_wins = maxi(stats_hard_wins, int(st.get("hard_wins", 0)))
	stats_pvp_wins = maxi(stats_pvp_wins, int(st.get("pvp_wins", 0)))
	stats_pvp_total = maxi(stats_pvp_total, maxi(stats_pvp_wins, int(st.get("pvp_total", 0))))
	packs_since_last_legendary = clampi(int(st.get("packs_since_last_legendary", 0)), 0, LEGENDARY_PITY_THRESHOLD)
	
	# Cargar economía directa de la partida (sin sobreescribir ni resetear si el jugador tiene 0)
	var econ = data.get("economy", {})
	player_diamonds = int(econ.get("diamonds", 0))
	player_rare_candies = int(econ.get("rare_candies", 0))
	player_mints = int(econ.get("mints", 0))
	player_shiny_tokens = int(econ.get("shiny_tokens", 0))
	diamonds_changed.emit(player_diamonds)
	rare_candies_changed.emit(player_rare_candies)
	mints_changed.emit(player_mints)
	shiny_tokens_changed.emit(player_shiny_tokens)
	
	var raw_upgrades = data.get("line_upgrades", {})
	if typeof(raw_upgrades) == TYPE_DICTIONARY:
		for k in raw_upgrades.keys():
			var entry = raw_upgrades[k]
			if typeof(entry) == TYPE_DICTIONARY:
				var k_max = get_card_max_level(int(k)) if str(k).is_valid_int() else MAX_CARD_LEVEL
				player_line_upgrades[str(k)] = {
					"level": clampi(int(entry.get("level", 1)), 1, k_max),
					"nature": str(entry.get("nature", "neutral")).to_lower()
				}
	line_upgrades_changed.emit()
	
	# Cargar colección (FUSIÓN INTELIGENTE: Jamás perder cartas ya obtenidas)
	var col = data.get("collection", {})
	var unl = col.get("unlocked_ids", [])
	if typeof(unl) == TYPE_ARRAY and unl.size() > 0:
		for id in unl:
			var int_id = int(id)
			if not (int_id in player_unlocked_ids) and pokemon_catalog.has(int_id):
				player_unlocked_ids.append(int_id)
		player_unlocked_ids.sort()
		
	# Si la cuenta ya tiene cartas obtenidas, sobres abiertos, batallas o torneos, el regalo inicial ya expiró o fue usado
	if stats_packs_opened > 0 or stats_battles_total > 0 or stats_tournaments_won > 0 or player_unlocked_ids.size() > 4 or (typeof(unl) == TYPE_ARRAY and unl.size() > 4):
		profile_welcome_claimed = true
		
	# Cargar stocks (mantener la cantidad más alta de cada carta)
	var raw_stocks = col.get("stocks", {})
	if typeof(raw_stocks) == TYPE_DICTIONARY:
		for k in raw_stocks.keys():
			var card_id = int(k)
			var cloud_stock = int(raw_stocks[k])
			player_card_stocks[card_id] = maxi(player_card_stocks.get(card_id, 0), cloud_stock)
	for id in player_unlocked_ids:
		if not player_card_stocks.has(id) or player_card_stocks[id] < 1:
			player_card_stocks[id] = 1
		
	var raw_held = data.get("player_team_held_items", ["", "", ""])
	player_team_held_items = ["", "", ""]
	if raw_held is Array:
		for h_i in range(min(3, raw_held.size())):
			player_team_held_items[h_i] = str(raw_held[h_i])

	# Cargar campaña y economía de oro
	var camp = data.get("campaign", {})
	campaign_match_number = int(camp.get("match_number", 1))
	if econ.has("gold"):
		set_active_campaign_gold(int(econ.get("gold", 0)))
	elif camp.has("gold"):
		set_active_campaign_gold(int(camp.get("gold", 0)))
	elif data.get("adventure", {}).has("gold"):
		set_active_campaign_gold(int(data.get("adventure", {}).get("gold", 0)))
	else:
		set_active_campaign_gold(0)
	campaign_inventory = camp.get("inventory", DEFAULT_INVENTORY.duplicate())
	for k in DEFAULT_INVENTORY.keys():
		if not campaign_inventory.has(k):
			campaign_inventory[k] = 0
	campaign_player_team_state = camp.get("team_state", [])
	tutorial_completed = bool(camp.get("tutorial_completed", false))
	tutorial_reward_claimed = bool(camp.get("tutorial_reward_claimed", false))
	tutorial_step = int(camp.get("tutorial_step", 0 if tutorial_completed else 1))
	tutorial_starter_id = int(camp.get("tutorial_starter_id", -1))
	tutorial_stage1_id = int(camp.get("tutorial_stage1_id", -1))
	tutorial_rival_id = int(camp.get("tutorial_rival_id", -1))
	tutorial_rival_stage1_id = int(camp.get("tutorial_rival_stage1_id", -1))
	tutorial_combat_phase = int(camp.get("tutorial_combat_phase", 1))
	var raw_tips = camp.get("seen_onboarding_tips", {})
	if typeof(raw_tips) == TYPE_DICTIONARY:
		for tk in raw_tips.keys():
			if bool(raw_tips[tk]):
				seen_onboarding_tips[str(tk)] = true
	tournament_rewards_last_date = str(camp.get("tournament_rewards_last_date", ""))
	current_tournament_champion_key = str(camp.get("current_tournament_champion_key", ""))
	current_tournament_ace_nature = str(camp.get("current_tournament_ace_nature", ""))
	var raw_tourn_claimed = camp.get("tournament_claimed_matches_today", [])
	tournament_claimed_matches_today.clear()
	if typeof(raw_tourn_claimed) == TYPE_ARRAY:
		for m in raw_tourn_claimed:
			tournament_claimed_matches_today.append(int(m))
	
	# Cargar aventura
	var adv = data.get("adventure", {})
	adventure_current_episode = int(adv.get("current_episode", 1))
	adventure_current_stage = int(adv.get("current_stage", 1))
	adventure_gold = campaign_gold
	adventure_inventory = adv.get("inventory", DEFAULT_INVENTORY.duplicate())
	for k in DEFAULT_INVENTORY.keys():
		if not adventure_inventory.has(k):
			adventure_inventory[k] = 0
	adventure_player_team_state = adv.get("team_state", [])
	var raw_comp = adv.get("completed_episodes", [])
	adventure_completed_episodes.clear()
	for c in raw_comp:
		adventure_completed_episodes.append(int(c))
	var raw_best_d = adv.get("episode_best_difficulty", {})
	if typeof(raw_best_d) == TYPE_DICTIONARY:
		for bk in raw_best_d.keys():
			var nv = normalize_difficulty(str(raw_best_d[bk]))
			var cur = str(adventure_episode_best_difficulty.get(str(bk), ""))
			if cur.is_empty() or _diff_rank(nv) > _diff_rank(cur):
				adventure_episode_best_difficulty[str(bk)] = nv
	if camp.has("selected_difficulty"):
		selected_difficulty = normalize_difficulty(str(camp.get("selected_difficulty", "NORMAL")))
	if camp.has("active_run_difficulty"):
		active_run_difficulty = normalize_difficulty(str(camp.get("active_run_difficulty", "NORMAL")))
	var raw_unl = adv.get("unlocked_episodes", [1])
	adventure_unlocked_episodes.clear()
	for u in raw_unl:
		adventure_unlocked_episodes.append(int(u))
	if not (1 in adventure_unlocked_episodes):
		adventure_unlocked_episodes.append(1)
	adventure_ep5_selected_route = str(adv.get("ep5_selected_route", "rocket_hideout"))
	var raw_ep5_cleared = adv.get("ep5_cleared_routes", [])
	adventure_ep5_cleared_routes.clear()
	for r in raw_ep5_cleared:
		adventure_ep5_cleared_routes.append(str(r))
	adventure_ep6_selected_route = str(adv.get("ep6_selected_route", "silph_co"))
	var raw_ep6_cleared = adv.get("ep6_cleared_routes", [])
	adventure_ep6_cleared_routes.clear()
	for r in raw_ep6_cleared:
		adventure_ep6_cleared_routes.append(str(r))
	adventure_ep7_selected_route = str(adv.get("ep7_selected_route", "pokemon_mansion"))
	var raw_ep7_cleared = adv.get("ep7_cleared_routes", [])
	adventure_ep7_cleared_routes.clear()
	for r in raw_ep7_cleared:
		adventure_ep7_cleared_routes.append(str(r))
		
	# Johto rutas y evento
	adventure_ep106_selected_route = str(adv.get("ep106_selected_route", "subway"))
	var raw_ep106_cleared = adv.get("ep106_cleared_routes", [])
	adventure_ep106_cleared_routes.clear()
	for r in raw_ep106_cleared:
		adventure_ep106_cleared_routes.append(str(r))
		
	adventure_ep107_selected_route = str(adv.get("ep107_selected_route", "rocket_hideout"))
	var raw_ep107_cleared = adv.get("ep107_cleared_routes", [])
	adventure_ep107_cleared_routes.clear()
	for r in raw_ep107_cleared:
		adventure_ep107_cleared_routes.append(str(r))
		
	adventure_ep108_selected_route = str(adv.get("ep108_selected_route", "ice_path"))
	var raw_ep108_cleared = adv.get("ep108_cleared_routes", [])
	adventure_ep108_cleared_routes.clear()
	for r in raw_ep108_cleared:
		adventure_ep108_cleared_routes.append(str(r))
		
	adventure_ep204_selected_route = str(adv.get("ep204_selected_route", "jagged_pass"))
	var raw_ep204_cleared = adv.get("ep204_cleared_routes", [])
	adventure_ep204_cleared_routes.clear()
	for r in raw_ep204_cleared:
		adventure_ep204_cleared_routes.append(str(r))

	adventure_ep206_selected_route = str(adv.get("ep206_selected_route", "weather_institute"))
	var raw_ep206_cleared = adv.get("ep206_cleared_routes", [])
	adventure_ep206_cleared_routes.clear()
	for r in raw_ep206_cleared:
		adventure_ep206_cleared_routes.append(str(r))

	adventure_ep208_selected_route = str(adv.get("ep208_selected_route", "cave_of_origin"))
	var raw_ep208_cleared = adv.get("ep208_cleared_routes", [])
	adventure_ep208_cleared_routes.clear()
	for r in raw_ep208_cleared:
		adventure_ep208_cleared_routes.append(str(r))

	adventure_ep304_selected_route = str(adv.get("ep304_selected_route", "great_marsh"))
	var raw_ep304_cleared = adv.get("ep304_cleared_routes", [])
	adventure_ep304_cleared_routes.clear()
	for r in raw_ep304_cleared:
		adventure_ep304_cleared_routes.append(str(r))

	adventure_ep306_selected_route = str(adv.get("ep306_selected_route", "iron_island"))
	var raw_ep306_cleared = adv.get("ep306_cleared_routes", [])
	adventure_ep306_cleared_routes.clear()
	for r in raw_ep306_cleared:
		adventure_ep306_cleared_routes.append(str(r))

	adventure_ep308_selected_route = str(adv.get("ep308_selected_route", "spear_pillar"))
	var raw_ep308_cleared = adv.get("ep308_cleared_routes", [])
	adventure_ep308_cleared_routes.clear()
	for r in raw_ep308_cleared:
		adventure_ep308_cleared_routes.append(str(r))
		
	lake_of_rage_completed = bool(adv.get("lake_of_rage_completed", false))
	psychic_duel_completed = bool(adv.get("psychic_duel_completed", false))
	psychic_duel_first_clear_claimed = bool(adv.get("psychic_duel_first_clear_claimed", false))
	has_unlocked_twisted_spoon = bool(adv.get("has_twisted_spoon", false))
	psychic_duel_current_round = int(adv.get("psychic_duel_current_round", 1))
	psychic_duel_player_team_state.clear()
	var raw_p_team = adv.get("psychic_duel_team_state", [])
	if raw_p_team is Array:
		for pt in raw_p_team:
			if pt is Dictionary:
				psychic_duel_player_team_state.append(pt)
	psychic_duel_inventory = adv.get("psychic_duel_inventory", DEFAULT_INVENTORY.duplicate())
	for k in DEFAULT_INVENTORY.keys():
		if not psychic_duel_inventory.has(k):
			psychic_duel_inventory[k] = 0
			
	celestial_flight_completed = bool(adv.get("celestial_flight_completed", false))
	celestial_flight_first_clear_claimed = bool(adv.get("celestial_flight_first_clear_claimed", false))
	has_unlocked_quick_claw = bool(adv.get("has_quick_claw", false))
	celestial_flight_current_round = int(adv.get("celestial_flight_current_round", 1))
	celestial_flight_player_team_state.clear()
	var raw_c_team = adv.get("celestial_flight_team_state", [])
	if raw_c_team is Array:
		for ct in raw_c_team:
			if ct is Dictionary:
				celestial_flight_player_team_state.append(ct)
	celestial_flight_inventory = adv.get("celestial_flight_inventory", DEFAULT_INVENTORY.duplicate())
	for k in DEFAULT_INVENTORY.keys():
		if not celestial_flight_inventory.has(k):
			celestial_flight_inventory[k] = 0
			
	primal_call_completed = bool(adv.get("primal_call_completed", false))
	primal_call_first_clear_claimed = bool(adv.get("primal_call_first_clear_claimed", false))
	has_unlocked_wise_glasses = bool(adv.get("has_wise_glasses", false))
	primal_call_current_round = int(adv.get("primal_call_current_round", 1))
	primal_call_player_team_state.clear()
	var raw_pr_team = adv.get("primal_call_team_state", [])
	if raw_pr_team is Array:
		for prt in raw_pr_team:
			if prt is Dictionary:
				primal_call_player_team_state.append(prt)
	primal_call_inventory = adv.get("primal_call_inventory", DEFAULT_INVENTORY.duplicate())
	for k in DEFAULT_INVENTORY.keys():
		if not primal_call_inventory.has(k):
			primal_call_inventory[k] = 0
	adventure_selected_region = str(adv.get("selected_region", "KANTO"))
		
	# Sanitizar: si el episodio ya fue completado o la etapa excede el total, reiniciar progreso del run
	var total_ep_stages = get_adventure_total_stages(adventure_current_episode)
	if adventure_current_episode in adventure_completed_episodes and adventure_current_stage >= total_ep_stages:
		reset_adventure_episode(adventure_current_episode)
	elif adventure_current_stage > total_ep_stages:
		reset_adventure_episode(adventure_current_episode)
		
	# Cargar Chaos Odyssey
	var chaos = data.get("chaos_odyssey", {})
	chaos_match_number = int(chaos.get("match_number", 1))
	chaos_inventory = chaos.get("inventory", DEFAULT_INVENTORY.duplicate())
	for k in DEFAULT_INVENTORY.keys():
		if not chaos_inventory.has(k):
			chaos_inventory[k] = 0
	chaos_player_team_state = chaos.get("team_state", [])
	chaos_boss_damage_record = int(chaos.get("boss_damage_record", 0))
	chaos_last_played_date = str(chaos.get("last_played_date", ""))

	# Cargar Liga de Campeonato
	var champ = data.get("championship", {})
	championship_match_number = int(champ.get("match_number", 1))
	championship_inventory = champ.get("inventory", DEFAULT_INVENTORY.duplicate())
	for k in DEFAULT_INVENTORY.keys():
		if not championship_inventory.has(k):
			championship_inventory[k] = 0
	championship_player_team_state = champ.get("team_state", [])
	championship_active_e4_keys.clear()
	var raw_e4 = champ.get("active_e4_keys", [])
	if raw_e4 is Array:
		for k in raw_e4:
			championship_active_e4_keys.append(str(k))
	championship_rival_team.clear()
	var raw_riv = champ.get("rival_team", [])
	if raw_riv is Array:
		for rid in raw_riv:
			championship_rival_team.append(int(rid))
	championship_last_cleared_date = str(champ.get("last_cleared_date", ""))
	championship_first_clear_claimed = bool(champ.get("first_clear_claimed", false))
	has_unlocked_leftovers = bool(champ.get("has_leftovers", false))
	has_unlocked_dragon_fang = bool(champ.get("has_dragon_fang", false))
	championship_hall_of_fame.clear()
	var raw_hof = champ.get("hall_of_fame", [])
	if raw_hof is Array:
		for h in raw_hof:
			if h is Dictionary:
				championship_hall_of_fame.append(h)
	
	if has_unlocked_leftovers:
		campaign_inventory["leftovers"] = 1
		adventure_inventory["leftovers"] = 1
		chaos_inventory["leftovers"] = 1
		championship_inventory["leftovers"] = 1
	if has_unlocked_dragon_fang:
		campaign_inventory["dragon_fang"] = 1
		adventure_inventory["dragon_fang"] = 1
		chaos_inventory["dragon_fang"] = 1
		championship_inventory["dragon_fang"] = 1
	if has_unlocked_twisted_spoon:
		campaign_inventory["twisted_spoon"] = 1
		adventure_inventory["twisted_spoon"] = 1
		chaos_inventory["twisted_spoon"] = 1
		championship_inventory["twisted_spoon"] = 1
		psychic_duel_inventory["twisted_spoon"] = 1
		celestial_flight_inventory["twisted_spoon"] = 1
	if has_unlocked_quick_claw:
		campaign_inventory["quick_claw"] = 1
		adventure_inventory["quick_claw"] = 1
		chaos_inventory["quick_claw"] = 1
		championship_inventory["quick_claw"] = 1
		psychic_duel_inventory["quick_claw"] = 1
		celestial_flight_inventory["quick_claw"] = 1
	if has_unlocked_wise_glasses:
		campaign_inventory["wise_glasses"] = 1
		adventure_inventory["wise_glasses"] = 1
		chaos_inventory["wise_glasses"] = 1
		championship_inventory["wise_glasses"] = 1
		psychic_duel_inventory["wise_glasses"] = 1
		celestial_flight_inventory["wise_glasses"] = 1
		primal_call_inventory["wise_glasses"] = 1
		
	if campaign_gold > 0 or adventure_current_episode > 1 or adventure_current_stage > 1:
		profile_welcome_claimed = true
	
	# Cargar ajustes
	var sett = data.get("settings", {})
	settings_language = normalize_language_code(str(sett.get("language", settings_language)))
	settings_ui_frame = str(get_gba_frame_info(str(sett.get("ui_frame", settings_ui_frame)))["key"])
	settings_pc_window_mode = normalize_pc_window_mode(str(sett.get("pc_window_mode", settings_pc_window_mode)))
	if settings_pc_window_mode != "fullscreen":
		_last_windowed_pc_mode = settings_pc_window_mode
	settings_text_scale = normalize_text_scale(str(sett.get("text_scale", settings_text_scale)))
	settings_notif_invites = bool(sett.get("notif_invites", true))
	settings_notif_friends = bool(sett.get("notif_friends", true))
	settings_notif_daily = bool(sett.get("notif_daily", true))
	settings_notif_events = bool(sett.get("notif_events", true))
	settings_notif_sound = bool(sett.get("notif_sound", true))
	settings_music_volume = float(sett.get("music_volume", 0.8))
	settings_music_muted = bool(sett.get("music_muted", false))
	settings_sfx_volume = float(sett.get("sfx_volume", 0.9))
	settings_sfx_muted = bool(sett.get("sfx_muted", false))
	initial_settings_shown = bool(sett.get("initial_settings_shown", false))
	battle_log_max_messages = clampi(int(sett.get("battle_log_max_messages", 6)), 3, 12)
	battle_log_fade_strength = clampi(int(sett.get("battle_log_fade_strength", 4)), 0, 5)
	var fsize = str(sett.get("battle_log_font_size", "medium")).to_lower()
	if fsize not in ["small", "medium", "big"]:
		fsize = "medium"
	battle_log_font_size = fsize
	apply_language_to_scene_tree()
	call_deferred("apply_text_scale_to_scene_tree")
	if is_desktop_platform():
		call_deferred("apply_pc_window_settings")
	# Cargar misiones diarias
	var daily = data.get("daily", {})
	daily_login_last_date = str(daily.get("login_last_date", ""))
	daily_login_streak = int(daily.get("login_streak", 1))
	if daily_login_streak <= 0:
		daily_login_streak = 1
	daily_login_claimed_today = bool(daily.get("login_claimed_today", false))
	daily_missions_date = str(daily.get("missions_date", ""))
	daily_missions.clear()
	var raw_m = daily.get("missions", [])
	if raw_m is Array:
		for item in raw_m:
			if item is Dictionary:
				daily_missions.append(item)
	daily_bonus_chest_claimed = bool(daily.get("bonus_chest_claimed", false))
	
	# No disparar save_profile() en medio de la carga (evita sobrescribir Firestore antes de cargar logros)
	check_and_update_daily_system(false)
	
	# Cargar achievements / logros (unión segura si es la misma cuenta para nunca perder logros entre dispositivos)
	var ach_save = data.get("achievements", {})
	unlocked_achievements.clear()
	if is_same_account:
		for prev_ach_id in prev_unlocked_achievements:
			if not prev_ach_id.is_empty() and not (prev_ach_id in unlocked_achievements):
				unlocked_achievements.append(prev_ach_id)
	var raw_unlocked = ach_save.get("unlocked", [])
	if raw_unlocked is Array:
		for ach_id in raw_unlocked:
			var s_ach := str(ach_id)
			if not s_ach.is_empty() and not (s_ach in unlocked_achievements):
				unlocked_achievements.append(s_ach)
			
	pending_achievement_notifications.clear()
	if not is_cloud_sync:
		var raw_pending = ach_save.get("pending_notifications", [])
		if raw_pending is Array:
			for p_ach in raw_pending:
				var sp_ach := str(p_ach)
				if not sp_ach.is_empty() and not (sp_ach in pending_achievement_notifications) and not get_achievement_def(sp_ach).is_empty():
					pending_achievement_notifications.append(sp_ach)
			
	has_unlocked_exp_share = bool(ach_save.get("has_exp_share", false))
	if "collect_50_cards" in unlocked_achievements:
		has_unlocked_exp_share = true
	
	if has_unlocked_exp_share:
		campaign_inventory["exp_share"] = 1
		adventure_inventory["exp_share"] = 1
		chaos_inventory["exp_share"] = 1
	if has_unlocked_leftovers:
		campaign_inventory["leftovers"] = 1
	if has_unlocked_dragon_fang:
		campaign_inventory["dragon_fang"] = 1
	if has_unlocked_twisted_spoon:
		campaign_inventory["twisted_spoon"] = 1
		
	# Al sincronizar desde la nube, reconciliar logros en silencio (sin repetir popups ni recompensas, ni guardar a mitad de carga)
	check_all_achievements(is_cloud_sync, false)
	
	# Restaurar timestamps de actividad originales del guardado (evitar que sanitizaciones o rollover de login los pisen)
	if loaded_act_at != "":
		profile_last_activity_at = loaded_act_at
	if loaded_act_u > 0:
		profile_last_active_unix = loaded_act_u
	
	return true

func save_profile(trigger_cloud_sync: bool = true, touch_activity: bool = true) -> bool:
	if touch_activity:
		touch_profile_activity()
	var save_dict = get_save_dict()
	var file = FileAccess.open(SAVE_FILE_PATH, FileAccess.WRITE)
	if not file:
		print("ERROR: Could not open save file for writing: ", SAVE_FILE_PATH)
		return false
	var json_str = JSON.stringify(save_dict, "\t")
	file.store_string(json_str)
	file.close()
	print("Profile saved successfully to: ", SAVE_FILE_PATH)
	
	# En Web: Sincronizar sistema de archivos de memoria con IndexedDB del navegador
	if OS.has_feature("web") and ClassDB.class_exists("JavaScriptBridge"):
		JavaScriptBridge.eval("if (window.godotSyncFS) { window.godotSyncFS(); } else if (window.FS && FS.syncfs) { FS.syncfs(false, function(err){}); }")
	
	# Sincronización automática en segundo plano con Google Cloud si la cuenta está ligada
	if trigger_cloud_sync and profile_auth_provider.begins_with("Google"):
		var main_loop = Engine.get_main_loop()
		if main_loop and main_loop is SceneTree and main_loop.root:
			var cs = main_loop.root.get_node_or_null("CloudSync")
			if cs:
				cs.sync_current_profile_to_cloud()
				
	return true

func load_profile() -> bool:
	if not FileAccess.file_exists(SAVE_FILE_PATH):
		return false
	var file = FileAccess.open(SAVE_FILE_PATH, FileAccess.READ)
	if not file:
		return false
	var json_text = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var parse_result = json.parse(json_text)
	if parse_result != OK:
		print("ERROR: Failed to parse save file JSON")
		return false
		
	var data = json.data
	var ok = apply_save_dict(data)
	if ok:
		print("Profile loaded successfully for Trainer: ", profile_name)
	return ok

func erase_profile() -> void:
	if FileAccess.file_exists(SAVE_FILE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_FILE_PATH))
		
	if OS.has_feature("web") and ClassDB.class_exists("JavaScriptBridge"):
		JavaScriptBridge.eval("if (window.godotSyncFS) { window.godotSyncFS(); } else if (window.FS && FS.syncfs) { FS.syncfs(false, function(err){}); }")
		
	profile_name = "Trainer"
	profile_avatar = "leaf"
	profile_email = ""
	profile_id = ""
	profile_auth_provider = "Guest"
	profile_is_logged_in = false
	profile_created_at = ""
	profile_cloud_key = ""
	profile_is_pioneer = false
	profile_played_pre_v1 = false
	profile_v1_launch_reset_done = false
	stats_tournaments_won = 0
	stats_championships_won = 0
	stats_battles_won = 0
	stats_battles_total = 0
	stats_packs_opened = 0
	stats_campaign_battles = 0
	stats_campaign_faints = 0
	stats_campaign_items_used = 0
	stats_stadium_tournaments_completed = 0
	stats_campaign_no_item_wins = 0
	stats_online_tourney_battles = 0
	stats_super_effective_hits = 0
	stats_coop_battles_won = 0
	stats_coop_clears = 0
	stats_hard_wins = 0
	stats_pvp_wins = 0
	stats_pvp_total = 0
	packs_since_last_legendary = 0
	selected_difficulty = DIFFICULTY_NORMAL
	active_run_difficulty = DIFFICULTY_NORMAL
	adventure_episode_best_difficulty.clear()
	player_diamonds = 0
	player_rare_candies = 0
	player_mints = 0
	player_shiny_tokens = 0
	player_line_upgrades.clear()
	set_active_campaign_gold(0)
	
	reset_campaign(false)
	is_tutorial_mode = false
	tutorial_completed = false
	tutorial_reward_claimed = false
	just_completed_tutorial = false
	just_completed_tutorial_combat1 = false
	tutorial_step = 0
	tutorial_starter_id = -1
	tutorial_stage1_id = -1
	tutorial_rival_id = -1
	tutorial_rival_stage1_id = -1
	tutorial_combat_phase = 1
	seen_onboarding_tips.clear()
	adventure_current_episode = 1
	adventure_current_stage = 1
	set_active_campaign_gold(0)
	adventure_inventory = DEFAULT_INVENTORY.duplicate()
	adventure_player_team_state.clear()
	adventure_completed_episodes.clear()
	adventure_unlocked_episodes = [1]
	adventure_ep5_selected_route = "rocket_hideout"
	adventure_ep5_cleared_routes.clear()
	adventure_ep6_selected_route = "silph_co"
	adventure_ep6_cleared_routes.clear()
	adventure_ep7_selected_route = "pokemon_mansion"
	adventure_ep7_cleared_routes.clear()
	adventure_ep106_cleared_routes.clear()
	adventure_ep107_cleared_routes.clear()
	adventure_ep108_cleared_routes.clear()
	adventure_ep204_cleared_routes.clear()
	adventure_ep206_cleared_routes.clear()
	adventure_ep208_cleared_routes.clear()
	adventure_ep304_cleared_routes.clear()
	adventure_ep306_cleared_routes.clear()
	adventure_ep308_cleared_routes.clear()
	lake_of_rage_completed = false
	psychic_duel_completed = false
	psychic_duel_first_clear_claimed = false
	has_unlocked_twisted_spoon = false
	psychic_duel_current_round = 1
	psychic_duel_player_team_state.clear()
	psychic_duel_inventory = DEFAULT_INVENTORY.duplicate()
	celestial_flight_completed = false
	celestial_flight_first_clear_claimed = false
	has_unlocked_quick_claw = false
	celestial_flight_current_round = 1
	celestial_flight_player_team_state.clear()
	celestial_flight_inventory = DEFAULT_INVENTORY.duplicate()
	primal_call_completed = false
	primal_call_first_clear_claimed = false
	has_unlocked_wise_glasses = false
	primal_call_current_round = 1
	primal_call_player_team_state.clear()
	primal_call_inventory = DEFAULT_INVENTORY.duplicate()
	
	player_unlocked_ids.clear()
	player_friends.clear()
	for id in all_pokemon_ids:
		if pokemon_catalog[id].get("unlocked_start", false):
			player_unlocked_ids.append(id)
	player_unlocked_ids.sort()
	
	session_entered_lobby = false
	daily_login_last_date = ""
	daily_login_streak = 1
	daily_login_claimed_today = false
	daily_missions_date = ""
	daily_missions.clear()
	daily_bonus_chest_claimed = false
	settings_language = "en"
	settings_ui_frame = "firered"
	settings_pc_window_mode = "large"
	_last_windowed_pc_mode = "large"
	settings_text_scale = "xlarge"
	settings_notif_invites = true
	settings_notif_friends = true
	settings_notif_daily = true
	settings_notif_events = true
	settings_notif_sound = true
	settings_music_volume = 0.8
	settings_music_muted = false
	settings_sfx_volume = 0.9
	settings_sfx_muted = false
	initial_settings_shown = false
	battle_log_max_messages = 6
	battle_log_fade_strength = 4
	battle_log_font_size = "medium"
	apply_language_to_scene_tree()
	print("Profile erased. Starting fresh!")

func set_profile_avatar(new_avatar: String) -> void:
	profile_avatar = new_avatar
	save_profile(true, false)

func get_avatar_texture(avatar_id: String = "") -> Texture2D:
	var aid = avatar_id if avatar_id != "" else profile_avatar
	var path = "res://assets/ui/avatars/avatar_%s.png" % aid
	if ResourceLoader.exists(path):
		return load(path)
	return load("res://assets/ui/avatars/avatar_leaf.png")

func get_unclaimed_daily_missions_count() -> int:
	var cnt = 0
	for m in daily_missions:
		if m is Dictionary:
			var cur = int(m.get("current", 0))
			var tgt = int(m.get("target", 1))
			var claimed = bool(m.get("claimed", false))
			if cur >= tgt and not claimed:
				cnt += 1
	return cnt

func is_daily_bonus_chest_ready() -> bool:
	if daily_bonus_chest_claimed or daily_missions.is_empty():
		return false
	for m in daily_missions:
		if m is Dictionary:
			if int(m.get("current", 0)) < int(m.get("target", 1)):
				return false
	return true

func get_daily_pending_count() -> int:
	var total = 0
	if not daily_login_claimed_today:
		total += 1
	total += get_unclaimed_daily_missions_count()
	if is_daily_bonus_chest_ready():
		total += 1
	return total

# ==============================================================================
#  PROPORTIONAL SPEED MODIFIER SCALING
# ==============================================================================
func scale_speed_delta(base_speed: int, pct: float, min_abs: int = 4) -> int:
	var mag = maxi(min_abs, int(round(float(maxi(1, base_speed)) * absf(pct))))
	return mag if pct >= 0.0 else -mag

# ==============================================================================
#  LEADERBOARD METRICS & FRONTIER SCORE
# ==============================================================================
func compute_frontier_score(entry: Dictionary) -> int:
	var pokedex_cnt = int(entry.get("pokedex_count", 0))
	var leg_cnt = int(entry.get("legendary_count", 0))
	var maxed_lines = int(entry.get("maxed_lines", 0))
	var upgrade_lvls = int(entry.get("upgrade_levels", 0))
	var eps = int(entry.get("episodes_cleared", 0))
	var stadium = int(entry.get("stadium_wins", 0))
	var champs = int(entry.get("championships_won", 0))
	var tourneys = int(entry.get("tournaments_won", 0))
	var coop_cl = int(entry.get("coop_clears", 0))
	var coop_bw = int(entry.get("coop_battles_won", 0))
	var b_won = int(entry.get("battles_won", 0))
	var achs = int(entry.get("achievements_count", 0))
	var hard_w = int(entry.get("hard_wins", 0))
	var master_eps = int(entry.get("master_episodes", 0))
	var pvp_w = int(entry.get("pvp_wins", 0))
	return (
		pokedex_cnt * 4
		+ leg_cnt * 25
		+ maxed_lines * 40
		+ upgrade_lvls * 5
		+ eps * 35
		+ master_eps * 35
		+ stadium * 60
		+ champs * 80
		+ tourneys * 100
		+ coop_cl * 75
		+ coop_bw * 10
		+ b_won * 3
		+ achs * 30
		+ hard_w * 15
		+ pvp_w * 8
	)

func extract_leaderboard_entry_from_save_dict(save_dict: Dictionary, doc_id: String = "") -> Dictionary:
	var prof = save_dict.get("profile", {}) if save_dict.get("profile") is Dictionary else {}
	var st = save_dict.get("stats", {}) if save_dict.get("stats") is Dictionary else {}
	var col = save_dict.get("collection", {}) if save_dict.get("collection") is Dictionary else {}
	var adv = save_dict.get("adventure", {}) if save_dict.get("adventure") is Dictionary else {}
	var ach = save_dict.get("achievements", {}) if save_dict.get("achievements") is Dictionary else {}
	var champ = save_dict.get("championship", {}) if save_dict.get("championship") is Dictionary else {}
	var upg = save_dict.get("line_upgrades", {}) if save_dict.get("line_upgrades") is Dictionary else {}

	var alias = str(prof.get("trainer_alias", prof.get("name", "Trainer"))).strip_edges()
	if alias.is_empty():
		alias = "Trainer"
	var avatar = str(prof.get("avatar", "leaf")).strip_edges()
	if avatar.is_empty():
		avatar = "leaf"

	var unl = col.get("unlocked_ids", [])
	var pokedex_cnt = 0
	var leg_cnt = 0
	if unl is Array:
		var seen_ids := {}
		for raw_id in unl:
			var pid = int(raw_id)
			if seen_ids.has(pid):
				continue
			seen_ids[pid] = true
			if pokemon_catalog.has(pid):
				pokedex_cnt += 1
				var cat = pokemon_catalog[pid]
				var r_low = str(cat.get("rarity", "")).strip_edges().to_lower()
				var s_low = str(cat.get("stage", "")).strip_edges().to_lower()
				if r_low in ["legendary", "legendaria", "legendario"] or s_low in ["legendary", "legendaria"]:
					leg_cnt += 1
			else:
				pokedex_cnt += 1

	var maxed_lines = 0
	var upgrade_lvls = 0
	if upg is Dictionary:
		for k in upg.keys():
			var e = upg[k]
			if e is Dictionary:
				var line_max = get_card_max_level(int(k)) if str(k).is_valid_int() else MAX_CARD_LEVEL
				var lvl = clampi(int(e.get("level", 1)), 1, line_max)
				if lvl > 1:
					upgrade_lvls += (lvl - 1)
				if lvl >= line_max:
					maxed_lines += 1

	var comp_eps = adv.get("completed_episodes", [])
	var eps_cnt = 0
	if comp_eps is Array:
		var seen_eps := {}
		for ep in comp_eps:
			seen_eps[int(ep)] = true
		eps_cnt = seen_eps.size()

	var master_eps = 0
	var best_diff_map = adv.get("episode_best_difficulty", {})
	if best_diff_map is Dictionary:
		for bk in best_diff_map.keys():
			if normalize_difficulty(str(best_diff_map[bk])) == DIFFICULTY_HARD:
				master_eps += 1

	var unl_ach = ach.get("unlocked", [])
	var ach_cnt = unl_ach.size() if unl_ach is Array else 0

	var b_won = maxi(0, int(st.get("battles_won", 0)))
	var b_tot = maxi(b_won, int(st.get("battles_total", 0)))
	var wr_x10 = int(round((float(b_won) / float(b_tot)) * 1000.0)) if b_tot > 0 else 0
	var pvp_w = maxi(0, int(st.get("pvp_wins", 0)))
	var pvp_t = maxi(pvp_w, int(st.get("pvp_total", 0)))
	var pvp_wr_x10 = int(round((float(pvp_w) / float(pvp_t)) * 1000.0)) if pvp_t > 0 else 0
	var hof = champ.get("hall_of_fame", [])
	var hof_cnt = hof.size() if hof is Array else 0
	var champs_won = maxi(int(st.get("championships_won", 0)), hof_cnt)
	var stadium_w = maxi(0, int(st.get("stadium_tournaments_completed", st.get("tournaments_won", 0))))
	var tourneys_w = maxi(0, int(st.get("tournaments_won", 0)))
	var coop_cl = maxi(0, int(st.get("coop_clears", 0)))
	var coop_bw = maxi(0, int(st.get("coop_battles_won", 0)))
	var no_item_w = maxi(0, int(st.get("campaign_no_item_wins", 0)))

	var entry := {
		"doc_id": doc_id,
		"trainer_alias": alias,
		"profile_id": str(prof.get("id", "")).strip_edges(),
		"email": str(prof.get("email", "")).strip_edges().to_lower(),
		"avatar": avatar,
		"pokedex_count": pokedex_cnt,
		"legendary_count": leg_cnt,
		"maxed_lines": maxed_lines,
		"upgrade_levels": upgrade_lvls,
		"battles_won": b_won,
		"battles_total": b_tot,
		"win_rate_x10": wr_x10,
		"stadium_wins": stadium_w,
		"championships_won": champs_won,
		"episodes_cleared": eps_cnt,
		"master_episodes": master_eps,
		"tournaments_won": tourneys_w,
		"coop_clears": coop_cl,
		"coop_battles_won": coop_bw,
		"achievements_count": ach_cnt,
		"no_item_wins": no_item_w,
		"hard_wins": maxi(0, int(st.get("hard_wins", 0))),
		"pvp_wins": pvp_w,
		"pvp_total": pvp_t,
		"pvp_win_rate_x10": pvp_wr_x10,
		"last_active_unix": int(prof.get("last_active_unix", 0))
	}
	entry["frontier_score"] = compute_frontier_score(entry)
	return entry

func get_my_leaderboard_entry() -> Dictionary:
	var key = profile_cloud_key if not profile_cloud_key.is_empty() else (profile_email if not profile_email.is_empty() else profile_name)
	var e = extract_leaderboard_entry_from_save_dict(get_save_dict(), key)
	e["is_self"] = true
	return e
