extends Node

# --- VERSION DEL JUEGO & ACTUALIZACIONES ---
const GAME_VERSION: String = "v0.9.1"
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
		parts.append("-1 Foe Speed")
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
	var shield_breaker_bonus: int = 0
	var is_poisoned: bool = false
	var toxic_envenomed: bool = false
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
	var is_confused: bool = false
	var confused_turns: int = 0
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
		if burn_turns > 0:
			atk = max(1, int(round(atk * 0.5)))
		return atk

	func get_effective_defense() -> int:
		return max(1, defense + temp_defense_mod)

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
		"en": "Permanently increases Speed by +10 SPD.",
		"es": "Aumenta permanentemente la Velocidad en +10 VEL."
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
		"en": "+12 SPD during Weather/Terrain; +15% DMG on Grass moves.",
		"es": "+12 VEL durante Clima/Terreno; +15% DMG en ataques Planta."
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
		"en": "+10 SPD; status moves gain priority.",
		"es": "+10 VEL; movimientos de estado ganan prioridad."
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
		"en": "Cannot be trapped; +6 SPD and +1⚡ when switching in.",
		"es": "No puede ser atrapado; +6 VEL y +1⚡ al entrar al combate."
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
		"en": "-25% DMG & -10 SPD in rounds 1–2; +25% DMG from round 3 onward.",
		"es": "-25% DMG y -10 VEL en rondas 1–2; +25% DMG desde la ronda 3."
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
		"en": "Gains +5 SPD at the end of every round.",
		"es": "Gana +5 VEL al final de cada ronda."
	},
	"Static": {
		"en": "30% chance to Paralyze the attacker when hit.",
		"es": "30% de probabilidad de Paralizar al atacante al recibir un golpe."
	},
	"String Shot": {
		"en": "Passively reduces opposing active Pokémon's Speed by -8 SPD.",
		"es": "Reduce pasivamente la Velocidad del rival activo en -8 VEL."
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
		"en": "+12 SPD during Weather/Terrain; +15% DMG on Water moves.",
		"es": "+12 VEL durante Clima/Terreno; +15% DMG en ataques Agua."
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

func get_friends_count() -> int:
	return player_friends.size()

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

# Ajustes de configuración
const GameLocalizationScript = preload("res://scripts/localization.gd")
signal language_changed(new_lang: String)
signal ui_frame_changed(new_frame: String)
var settings_language: String = "en" # "en" (English) or "es" (Español)
var settings_ui_frame: String = "firered" # GBA 9-slice window frame chosen by player in Settings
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

func tr_type(t: String) -> String:
	if settings_language == "es":
		return GameLocalizationScript.translate_en_to_es(t.strip_edges().to_upper())
	return t.strip_edges().to_upper()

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

# Sesión activa (para mostrar el Login Screen en el primer acceso)
var session_entered_lobby: bool = false

# Selección para Combate Libre
var player_team_ids: Array[int] = [0, 1, 2]
var player_team_held_items: Array[String] = ["", "", ""]
var enemy_team_ids: Array[int] = [4, 6, 5]

# --- ESTADO DE CAMPAÑA (TORNEO Y AVENTURA) ---
const TOURNAMENT_TOTAL_MATCHES: int = 9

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

# Modo Torneo:
const ITEM_COST_POTION: int = 5
const ITEM_COST_SUPER_POTION: int = 9
const ITEM_COST_HYPER_POTION: int = 15
const ITEM_COST_POKE_FLUTE: int = 20
const ITEM_COST_REVIVE: int = 9
const ITEM_COST_REMEDY: int = 3
const ITEM_COST_ETHER: int = 5
const ITEM_COST_STONE: int = 10

const MAX_CONSUMABLE_ITEMS: int = 10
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

func is_consumable_inventory_full(inv: Dictionary = {}) -> bool:
	return get_consumable_items_count(inv) >= MAX_CONSUMABLE_ITEMS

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
const ACHIEVEMENTS_DEF: Array[Dictionary] = [
	{
		"id": "collect_50_cards",
		"category": "collection",
		"chain_id": "collect_distinct_cards",
		"tier": 1,
		"title": "Conseguir 50 cartas de PKMN distintas",
		"title_en": "Collect 50 Distinct Pokémon Cards",
		"desc": "Colecciona al menos 50 cartas de Pokémon diferentes en tu colección.",
		"desc_en": "Collect at least 50 different Pokémon cards in your collection.",
		"type": "distinct_cards",
		"target": 50,
		"reward_type": "item",
		"reward_id": "exp_share",
		"reward_amount": 1,
		"reward_name": "Repartir Experiencia (Exp Share)",
		"reward_name_en": "Exp Share",
		"reward_desc": "Objeto permanente no consumible. El Pokémon que lo lleva equipado mientras está en banca recibe el 30% de la EXP que recibe el Pokémon activo.",
		"reward_desc_en": "Permanent non-consumable item. The Pokémon holding it while on the bench receives 30% of the EXP gained by the active Pokémon."
	},

	# CADENA A: VETERANO DE CAMPAÑA (Participa en X combates de Campaña)
	# Recompensas: Alternando Oro reducido (20%) y Diamantes
	{
		"id": "camp_battles_1",
		"category": "campaign_battles",
		"chain_id": "campaign_battles",
		"tier": 1,
		"title": "Veterano de Campaña I",
		"title_en": "Campaign Veteran I",
		"desc": "Participa en 1 combate durante cualquier Campaña.",
		"desc_en": "Participate in 1 battle during any Campaign.",
		"type": "campaign_battles",
		"target": 1,
		"reward_type": "gold",
		"reward_id": "gold",
		"reward_amount": 20,
		"reward_name": "20 Monedas de Oro",
		"reward_name_en": "20 Gold Coins",
		"reward_desc": "Oro para compras en Campaña.",
		"reward_desc_en": "Gold for Campaign supplies."
	},
	{
		"id": "camp_battles_3",
		"category": "campaign_battles",
		"chain_id": "campaign_battles",
		"tier": 2,
		"title": "Veterano de Campaña II",
		"title_en": "Campaign Veteran II",
		"desc": "Participa en 3 combates durante cualquier Campaña.",
		"desc_en": "Participate in 3 battles during any Campaign.",
		"type": "campaign_battles",
		"target": 3,
		"reward_type": "diamonds",
		"reward_id": "diamonds",
		"reward_amount": 2,
		"reward_name": "2 Diamantes",
		"reward_name_en": "2 Diamonds",
		"reward_desc": "Gemas para la tienda de sobres.",
		"reward_desc_en": "Gems for the booster shop."
	},
	{
		"id": "camp_battles_5",
		"category": "campaign_battles",
		"chain_id": "campaign_battles",
		"tier": 3,
		"title": "Veterano de Campaña III",
		"title_en": "Campaign Veteran III",
		"desc": "Participa en 5 combates durante cualquier Campaña.",
		"desc_en": "Participate in 5 battles during any Campaign.",
		"type": "campaign_battles",
		"target": 5,
		"reward_type": "gold",
		"reward_id": "gold",
		"reward_amount": 50,
		"reward_name": "50 Monedas de Oro",
		"reward_name_en": "50 Gold Coins",
		"reward_desc": "Oro para compras en Campaña.",
		"reward_desc_en": "Gold for Campaign supplies."
	},
	{
		"id": "camp_battles_10",
		"category": "campaign_battles",
		"chain_id": "campaign_battles",
		"tier": 4,
		"title": "Veterano de Campaña IV",
		"title_en": "Campaign Veteran IV",
		"desc": "Participa en 10 combates durante cualquier Campaña.",
		"desc_en": "Participate in 10 battles during any Campaign.",
		"type": "campaign_battles",
		"target": 10,
		"reward_type": "diamonds",
		"reward_id": "diamonds",
		"reward_amount": 5,
		"reward_name": "5 Diamantes",
		"reward_name_en": "5 Diamonds",
		"reward_desc": "Gemas para la tienda de sobres.",
		"reward_desc_en": "Gems for the booster shop."
	},
	{
		"id": "camp_battles_30",
		"category": "campaign_battles",
		"chain_id": "campaign_battles",
		"tier": 5,
		"title": "Veterano de Campaña V",
		"title_en": "Campaign Veteran V",
		"desc": "Participa en 30 combates durante cualquier Campaña.",
		"desc_en": "Participate in 30 battles during any Campaign.",
		"type": "campaign_battles",
		"target": 30,
		"reward_type": "gold",
		"reward_id": "gold",
		"reward_amount": 150,
		"reward_name": "150 Monedas de Oro",
		"reward_name_en": "150 Gold Coins",
		"reward_desc": "Oro para compras en Campaña.",
		"reward_desc_en": "Gold for Campaign supplies."
	},
	{
		"id": "camp_battles_50",
		"category": "campaign_battles",
		"chain_id": "campaign_battles",
		"tier": 6,
		"title": "Veterano de Campaña VI",
		"title_en": "Campaign Veteran VI",
		"desc": "Participa en 50 combates durante cualquier Campaña.",
		"desc_en": "Participate in 50 battles during any Campaign.",
		"type": "campaign_battles",
		"target": 50,
		"reward_type": "diamonds",
		"reward_id": "diamonds",
		"reward_amount": 10,
		"reward_name": "10 Diamantes",
		"reward_name_en": "10 Diamonds",
		"reward_desc": "Gemas para la tienda de sobres.",
		"reward_desc_en": "Gems for the booster shop."
	},
	{
		"id": "camp_battles_100",
		"category": "campaign_battles",
		"chain_id": "campaign_battles",
		"tier": 7,
		"title": "Veterano de Campaña VII",
		"title_en": "Campaign Veteran VII",
		"desc": "Participa en 100 combates durante cualquier Campaña.",
		"desc_en": "Participate in 100 battles during any Campaign.",
		"type": "campaign_battles",
		"target": 100,
		"reward_type": "gold",
		"reward_id": "gold",
		"reward_amount": 400,
		"reward_name": "400 Monedas de Oro",
		"reward_name_en": "400 Gold Coins",
		"reward_desc": "Oro legendario para tus campañas.",
		"reward_desc_en": "Legendary gold for Campaign supplies."
	},

	# CADENA B: CAZA-RIVALES (Derrota a X PKMN rivales en Campaña)
	# Recompensas: Diamantes moderados
	{
		"id": "camp_faints_1",
		"category": "campaign_faints",
		"chain_id": "campaign_faints",
		"tier": 1,
		"title": "Caza-Rivales I",
		"title_en": "Rival Hunter I",
		"desc": "Derrota a 1 Pokémon rival durante cualquier Campaña.",
		"desc_en": "Defeat 1 opposing Pokémon during any Campaign.",
		"type": "campaign_faints",
		"target": 1,
		"reward_type": "diamonds",
		"reward_id": "diamonds",
		"reward_amount": 2,
		"reward_name": "2 Diamantes",
		"reward_name_en": "2 Diamonds",
		"reward_desc": "Gemas para la tienda de sobres.",
		"reward_desc_en": "Gems for the booster shop."
	},
	{
		"id": "camp_faints_3",
		"category": "campaign_faints",
		"chain_id": "campaign_faints",
		"tier": 2,
		"title": "Caza-Rivales II",
		"title_en": "Rival Hunter II",
		"desc": "Derrota a 3 Pokémon rivales durante cualquier Campaña.",
		"desc_en": "Defeat 3 opposing Pokémon during any Campaign.",
		"type": "campaign_faints",
		"target": 3,
		"reward_type": "diamonds",
		"reward_id": "diamonds",
		"reward_amount": 3,
		"reward_name": "3 Diamantes",
		"reward_name_en": "3 Diamonds",
		"reward_desc": "Gemas para la tienda de sobres.",
		"reward_desc_en": "Gems for the booster shop."
	},
	{
		"id": "camp_faints_5",
		"category": "campaign_faints",
		"chain_id": "campaign_faints",
		"tier": 3,
		"title": "Caza-Rivales III",
		"title_en": "Rival Hunter III",
		"desc": "Derrota a 5 Pokémon rivales durante cualquier Campaña.",
		"desc_en": "Defeat 5 opposing Pokémon during any Campaign.",
		"type": "campaign_faints",
		"target": 5,
		"reward_type": "diamonds",
		"reward_id": "diamonds",
		"reward_amount": 5,
		"reward_name": "5 Diamantes",
		"reward_name_en": "5 Diamonds",
		"reward_desc": "Gemas para la tienda de sobres.",
		"reward_desc_en": "Gems for the booster shop."
	},
	{
		"id": "camp_faints_10",
		"category": "campaign_faints",
		"chain_id": "campaign_faints",
		"tier": 4,
		"title": "Caza-Rivales IV",
		"title_en": "Rival Hunter IV",
		"desc": "Derrota a 10 Pokémon rivales durante cualquier Campaña.",
		"desc_en": "Defeat 10 opposing Pokémon during any Campaign.",
		"type": "campaign_faints",
		"target": 10,
		"reward_type": "diamonds",
		"reward_id": "diamonds",
		"reward_amount": 8,
		"reward_name": "8 Diamantes",
		"reward_name_en": "8 Diamonds",
		"reward_desc": "Gemas para la tienda de sobres.",
		"reward_desc_en": "Gems for the booster shop."
	},
	{
		"id": "camp_faints_30",
		"category": "campaign_faints",
		"chain_id": "campaign_faints",
		"tier": 5,
		"title": "Caza-Rivales V",
		"title_en": "Rival Hunter V",
		"desc": "Derrota a 30 Pokémon rivales durante cualquier Campaña.",
		"desc_en": "Defeat 30 opposing Pokémon during any Campaign.",
		"type": "campaign_faints",
		"target": 30,
		"reward_type": "diamonds",
		"reward_id": "diamonds",
		"reward_amount": 15,
		"reward_name": "15 Diamantes",
		"reward_name_en": "15 Diamonds",
		"reward_desc": "Gemas para la tienda de sobres.",
		"reward_desc_en": "Gems for the booster shop."
	},
	{
		"id": "camp_faints_50",
		"category": "campaign_faints",
		"chain_id": "campaign_faints",
		"tier": 6,
		"title": "Caza-Rivales VI",
		"title_en": "Rival Hunter VI",
		"desc": "Derrota a 50 Pokémon rivales durante cualquier Campaña.",
		"desc_en": "Defeat 50 opposing Pokémon during any Campaign.",
		"type": "campaign_faints",
		"target": 50,
		"reward_type": "diamonds",
		"reward_id": "diamonds",
		"reward_amount": 25,
		"reward_name": "25 Diamantes",
		"reward_name_en": "25 Diamonds",
		"reward_desc": "Gemas para la tienda de sobres.",
		"reward_desc_en": "Gems for the booster shop."
	},
	{
		"id": "camp_faints_100",
		"category": "campaign_faints",
		"chain_id": "campaign_faints",
		"tier": 7,
		"title": "Caza-Rivales VII",
		"title_en": "Rival Hunter VII",
		"desc": "Derrota a 100 Pokémon rivales durante cualquier Campaña.",
		"desc_en": "Defeat 100 opposing Pokémon during any Campaign.",
		"type": "campaign_faints",
		"target": 100,
		"reward_type": "diamonds",
		"reward_id": "diamonds",
		"reward_amount": 50,
		"reward_name": "50 Diamantes",
		"reward_name_en": "50 Diamonds",
		"reward_desc": "Cofre legendario de gemas para sobres.",
		"reward_desc_en": "Legendary chest of gems for booster packs."
	},

	# CADENA C: ESPECIALISTA TÁCTICO (Utiliza X objetos durante una Campaña)
	# Recompensas: Oro moderado (20% del valor inicial)
	{
		"id": "camp_items_1",
		"category": "campaign_items",
		"chain_id": "campaign_items",
		"tier": 1,
		"title": "Especialista Táctico I",
		"title_en": "Tactical Specialist I",
		"desc": "Utiliza 1 objeto durante una Campaña.",
		"desc_en": "Use 1 item during any Campaign.",
		"type": "campaign_items_used",
		"target": 1,
		"reward_type": "gold",
		"reward_id": "gold",
		"reward_amount": 30,
		"reward_name": "30 Monedas de Oro",
		"reward_name_en": "30 Gold Coins",
		"reward_desc": "Oro para reabastecer tu mochila.",
		"reward_desc_en": "Gold to restock your bag."
	},
	{
		"id": "camp_items_3",
		"category": "campaign_items",
		"chain_id": "campaign_items",
		"tier": 2,
		"title": "Especialista Táctico II",
		"title_en": "Tactical Specialist II",
		"desc": "Utiliza 3 objetos durante una Campaña.",
		"desc_en": "Use 3 items during any Campaign.",
		"type": "campaign_items_used",
		"target": 3,
		"reward_type": "gold",
		"reward_id": "gold",
		"reward_amount": 60,
		"reward_name": "60 Monedas de Oro",
		"reward_name_en": "60 Gold Coins",
		"reward_desc": "Oro para reabastecer tu mochila.",
		"reward_desc_en": "Gold to restock your bag."
	},
	{
		"id": "camp_items_5",
		"category": "campaign_items",
		"chain_id": "campaign_items",
		"tier": 3,
		"title": "Especialista Táctico III",
		"title_en": "Tactical Specialist III",
		"desc": "Utiliza 5 objetos durante una Campaña.",
		"desc_en": "Use 5 items during any Campaign.",
		"type": "campaign_items_used",
		"target": 5,
		"reward_type": "gold",
		"reward_id": "gold",
		"reward_amount": 100,
		"reward_name": "100 Monedas de Oro",
		"reward_name_en": "100 Gold Coins",
		"reward_desc": "Oro para reabastecer tu mochila.",
		"reward_desc_en": "Gold to restock your bag."
	},
	{
		"id": "camp_items_10",
		"category": "campaign_items",
		"chain_id": "campaign_items",
		"tier": 4,
		"title": "Especialista Táctico IV",
		"title_en": "Tactical Specialist IV",
		"desc": "Utiliza 10 objetos durante una Campaña.",
		"desc_en": "Use 10 items during any Campaign.",
		"type": "campaign_items_used",
		"target": 10,
		"reward_type": "gold",
		"reward_id": "gold",
		"reward_amount": 160,
		"reward_name": "160 Monedas de Oro",
		"reward_name_en": "160 Gold Coins",
		"reward_desc": "Oro para reabastecer tu mochila.",
		"reward_desc_en": "Gold to restock your bag."
	},
	{
		"id": "camp_items_30",
		"category": "campaign_items",
		"chain_id": "campaign_items",
		"tier": 5,
		"title": "Especialista Táctico V",
		"title_en": "Tactical Specialist V",
		"desc": "Utiliza 30 objetos durante una Campaña.",
		"desc_en": "Use 30 items during any Campaign.",
		"type": "campaign_items_used",
		"target": 30,
		"reward_type": "gold",
		"reward_id": "gold",
		"reward_amount": 300,
		"reward_name": "300 Monedas de Oro",
		"reward_name_en": "300 Gold Coins",
		"reward_desc": "Oro para reabastecer tu mochila.",
		"reward_desc_en": "Gold to restock your bag."
	},
	{
		"id": "camp_items_50",
		"category": "campaign_items",
		"chain_id": "campaign_items",
		"tier": 6,
		"title": "Especialista Táctico VI",
		"title_en": "Tactical Specialist VI",
		"desc": "Utiliza 50 objetos durante una Campaña.",
		"desc_en": "Use 50 items during any Campaign.",
		"type": "campaign_items_used",
		"target": 50,
		"reward_type": "gold",
		"reward_id": "gold",
		"reward_amount": 500,
		"reward_name": "500 Monedas de Oro",
		"reward_name_en": "500 Gold Coins",
		"reward_desc": "Oro para reabastecer tu mochila.",
		"reward_desc_en": "Gold to restock your bag."
	},
	{
		"id": "camp_items_100",
		"category": "campaign_items",
		"chain_id": "campaign_items",
		"tier": 7,
		"title": "Especialista Táctico VII",
		"title_en": "Tactical Specialist VII",
		"desc": "Utiliza 100 objetos durante una Campaña.",
		"desc_en": "Use 100 items during any Campaign.",
		"type": "campaign_items_used",
		"target": 100,
		"reward_type": "gold",
		"reward_id": "gold",
		"reward_amount": 1000,
		"reward_name": "1,000 Monedas de Oro",
		"reward_name_en": "1,000 Gold Coins",
		"reward_desc": "Bolsa legendaria de oro para suministros.",
		"reward_desc_en": "Legendary bag of gold for campaign items."
	},

	# CADENA D: CAMPEÓN DEL STADIUM (Completa X torneos de Pokemon Stadium)
	# Recompensas: Generosa cantidad de diamantes
	{
		"id": "stadium_tournaments_1",
		"category": "stadium_tournaments",
		"chain_id": "stadium_tournaments",
		"tier": 1,
		"title": "Campeón del Stadium I",
		"title_en": "Stadium Champion I",
		"desc": "Gana 1 Torneo completo de Pokémon Stadium (9 victorias).",
		"desc_en": "Win 1 full Pokémon Stadium Tournament (9 victories).",
		"type": "stadium_tournaments",
		"target": 1,
		"reward_type": "diamonds",
		"reward_id": "diamonds",
		"reward_amount": 15,
		"reward_name": "15 Diamantes",
		"reward_name_en": "15 Diamonds",
		"reward_desc": "Premio de Diamantes para sobres.",
		"reward_desc_en": "Diamond prize for booster packs."
	},
	{
		"id": "stadium_tournaments_3",
		"category": "stadium_tournaments",
		"chain_id": "stadium_tournaments",
		"tier": 2,
		"title": "Campeón del Stadium II",
		"title_en": "Stadium Champion II",
		"desc": "Gana 3 Torneos completos de Pokémon Stadium.",
		"desc_en": "Win 3 full Pokémon Stadium Tournaments.",
		"type": "stadium_tournaments",
		"target": 3,
		"reward_type": "diamonds",
		"reward_id": "diamonds",
		"reward_amount": 30,
		"reward_name": "30 Diamantes",
		"reward_name_en": "30 Diamonds",
		"reward_desc": "Premio de Diamantes para sobres.",
		"reward_desc_en": "Diamond prize for booster packs."
	},
	{
		"id": "stadium_tournaments_5",
		"category": "stadium_tournaments",
		"chain_id": "stadium_tournaments",
		"tier": 3,
		"title": "Campeón del Stadium III",
		"title_en": "Stadium Champion III",
		"desc": "Gana 5 Torneos completos de Pokémon Stadium.",
		"desc_en": "Win 5 full Pokémon Stadium Tournaments.",
		"type": "stadium_tournaments",
		"target": 5,
		"reward_type": "diamonds",
		"reward_id": "diamonds",
		"reward_amount": 50,
		"reward_name": "50 Diamantes",
		"reward_name_en": "50 Diamonds",
		"reward_desc": "Premio de Diamantes para sobres.",
		"reward_desc_en": "Diamond prize for booster packs."
	},
	{
		"id": "stadium_tournaments_10",
		"category": "stadium_tournaments",
		"chain_id": "stadium_tournaments",
		"tier": 4,
		"title": "Campeón del Stadium IV",
		"title_en": "Stadium Champion IV",
		"desc": "Gana 10 Torneos completos de Pokémon Stadium.",
		"desc_en": "Win 10 full Pokémon Stadium Tournaments.",
		"type": "stadium_tournaments",
		"target": 10,
		"reward_type": "diamonds",
		"reward_id": "diamonds",
		"reward_amount": 80,
		"reward_name": "80 Diamantes",
		"reward_name_en": "80 Diamonds",
		"reward_desc": "Premio de Diamantes para sobres.",
		"reward_desc_en": "Diamond prize for booster packs."
	},
	{
		"id": "stadium_tournaments_30",
		"category": "stadium_tournaments",
		"chain_id": "stadium_tournaments",
		"tier": 5,
		"title": "Campeón del Stadium V",
		"title_en": "Stadium Champion V",
		"desc": "Gana 30 Torneos completos de Pokémon Stadium.",
		"desc_en": "Win 30 full Pokémon Stadium Tournaments.",
		"type": "stadium_tournaments",
		"target": 30,
		"reward_type": "diamonds",
		"reward_id": "diamonds",
		"reward_amount": 150,
		"reward_name": "150 Diamantes",
		"reward_name_en": "150 Diamonds",
		"reward_desc": "Premio de Diamantes para sobres.",
		"reward_desc_en": "Diamond prize for booster packs."
	},
	{
		"id": "stadium_tournaments_50",
		"category": "stadium_tournaments",
		"chain_id": "stadium_tournaments",
		"tier": 6,
		"title": "Campeón del Stadium VI",
		"title_en": "Stadium Champion VI",
		"desc": "Gana 50 Torneos completos de Pokémon Stadium.",
		"desc_en": "Win 50 full Pokémon Stadium Tournaments.",
		"type": "stadium_tournaments",
		"target": 50,
		"reward_type": "diamonds",
		"reward_id": "diamonds",
		"reward_amount": 250,
		"reward_name": "250 Diamantes",
		"reward_name_en": "250 Diamonds",
		"reward_desc": "Premio de Diamantes para sobres.",
		"reward_desc_en": "Diamond prize for booster packs."
	},
	{
		"id": "stadium_tournaments_100",
		"category": "stadium_tournaments",
		"chain_id": "stadium_tournaments",
		"tier": 7,
		"title": "Campeón del Stadium VII",
		"title_en": "Stadium Champion VII",
		"desc": "Gana 100 Torneos completos de Pokémon Stadium.",
		"desc_en": "Win 100 full Pokémon Stadium Tournaments.",
		"type": "stadium_tournaments",
		"target": 100,
		"reward_type": "diamonds",
		"reward_id": "diamonds",
		"reward_amount": 500,
		"reward_name": "500 Diamantes",
		"reward_name_en": "500 Diamonds",
		"reward_desc": "El tesoro supremo del Campeón de la Frontera.",
		"reward_desc_en": "The supreme treasure of the Frontier Champion."
	},

	# CADENA E: ESTRATEGA PURO (Completa combates en Campaña sin usar objetos -> Oro)
	{
		"id": "camp_no_items_1", "category": "campaign_no_item_wins", "chain_id": "campaign_no_item_wins", "tier": 1,
		"title": "Estratega Puro I", "title_en": "Pure Tactician I",
		"desc": "Gana 1 combate en Campaña sin usar objetos durante la pelea.",
		"desc_en": "Win 1 Campaign battle without using any bag items during combat.",
		"type": "campaign_no_item_wins", "target": 1,
		"reward_type": "gold", "reward_id": "gold", "reward_amount": 30,
		"reward_name": "30 Monedas de Oro", "reward_name_en": "30 Gold Coins",
		"reward_desc": "Oro extra por vencer con pura estrategia.", "reward_desc_en": "Bonus gold for winning with pure strategy."
	},
	{
		"id": "camp_no_items_3", "category": "campaign_no_item_wins", "chain_id": "campaign_no_item_wins", "tier": 2,
		"title": "Estratega Puro II", "title_en": "Pure Tactician II",
		"desc": "Gana 3 combates en Campaña sin usar objetos durante la pelea.",
		"desc_en": "Win 3 Campaign battles without using any bag items during combat.",
		"type": "campaign_no_item_wins", "target": 3,
		"reward_type": "gold", "reward_id": "gold", "reward_amount": 60,
		"reward_name": "60 Monedas de Oro", "reward_name_en": "60 Gold Coins",
		"reward_desc": "Oro extra por vencer con pura estrategia.", "reward_desc_en": "Bonus gold for winning with pure strategy."
	},
	{
		"id": "camp_no_items_5", "category": "campaign_no_item_wins", "chain_id": "campaign_no_item_wins", "tier": 3,
		"title": "Estratega Puro III", "title_en": "Pure Tactician III",
		"desc": "Gana 5 combates en Campaña sin usar objetos durante la pelea.",
		"desc_en": "Win 5 Campaign battles without using any bag items during combat.",
		"type": "campaign_no_item_wins", "target": 5,
		"reward_type": "gold", "reward_id": "gold", "reward_amount": 100,
		"reward_name": "100 Monedas de Oro", "reward_name_en": "100 Gold Coins",
		"reward_desc": "Oro extra por vencer con pura estrategia.", "reward_desc_en": "Bonus gold for winning with pure strategy."
	},
	{
		"id": "camp_no_items_10", "category": "campaign_no_item_wins", "chain_id": "campaign_no_item_wins", "tier": 4,
		"title": "Estratega Puro IV", "title_en": "Pure Tactician IV",
		"desc": "Gana 10 combates en Campaña sin usar objetos durante la pelea.",
		"desc_en": "Win 10 Campaign battles without using any bag items during combat.",
		"type": "campaign_no_item_wins", "target": 10,
		"reward_type": "gold", "reward_id": "gold", "reward_amount": 180,
		"reward_name": "180 Monedas de Oro", "reward_name_en": "180 Gold Coins",
		"reward_desc": "Oro extra por vencer con pura estrategia.", "reward_desc_en": "Bonus gold for winning with pure strategy."
	},
	{
		"id": "camp_no_items_25", "category": "campaign_no_item_wins", "chain_id": "campaign_no_item_wins", "tier": 5,
		"title": "Estratega Puro V", "title_en": "Pure Tactician V",
		"desc": "Gana 25 combates en Campaña sin usar objetos durante la pelea.",
		"desc_en": "Win 25 Campaign battles without using any bag items during combat.",
		"type": "campaign_no_item_wins", "target": 25,
		"reward_type": "gold", "reward_id": "gold", "reward_amount": 320,
		"reward_name": "320 Monedas de Oro", "reward_name_en": "320 Gold Coins",
		"reward_desc": "Oro extra por vencer con pura estrategia.", "reward_desc_en": "Bonus gold for winning with pure strategy."
	},
	{
		"id": "camp_no_items_50", "category": "campaign_no_item_wins", "chain_id": "campaign_no_item_wins", "tier": 6,
		"title": "Estratega Puro VI", "title_en": "Pure Tactician VI",
		"desc": "Gana 50 combates en Campaña sin usar objetos durante la pelea.",
		"desc_en": "Win 50 Campaign battles without using any bag items during combat.",
		"type": "campaign_no_item_wins", "target": 50,
		"reward_type": "gold", "reward_id": "gold", "reward_amount": 550,
		"reward_name": "550 Monedas de Oro", "reward_name_en": "550 Gold Coins",
		"reward_desc": "Oro extra por vencer con pura estrategia.", "reward_desc_en": "Bonus gold for winning with pure strategy."
	},
	{
		"id": "camp_no_items_100", "category": "campaign_no_item_wins", "chain_id": "campaign_no_item_wins", "tier": 7,
		"title": "Estratega Puro VII", "title_en": "Pure Tactician VII",
		"desc": "Gana 100 combates en Campaña sin usar objetos durante la pelea.",
		"desc_en": "Win 100 Campaign battles without using any bag items during combat.",
		"type": "campaign_no_item_wins", "target": 100,
		"reward_type": "gold", "reward_id": "gold", "reward_amount": 1000,
		"reward_name": "1000 Monedas de Oro", "reward_name_en": "1000 Gold Coins",
		"reward_desc": "Botín legendario para un verdadero estratega.", "reward_desc_en": "Legendary gold haul for a true tactician."
	},

	# CADENA F: GLADIADOR DE TORNEO ONLINE (Participa en combates de Torneo Online -> Diamantes)
	{
		"id": "online_tourney_1", "category": "online_tourney_battles", "chain_id": "online_tourney_battles", "tier": 1,
		"title": "Gladiador de Torneo I", "title_en": "Tourney Gladiator I",
		"desc": "Participa en 1 combate de Torneo Online.",
		"desc_en": "Participate in 1 Online Tourney battle.",
		"type": "online_tourney_battles", "target": 1,
		"reward_type": "diamonds", "reward_id": "diamonds", "reward_amount": 5,
		"reward_name": "5 Diamantes", "reward_name_en": "5 Diamonds",
		"reward_desc": "Premio por competir en Torneo Online.", "reward_desc_en": "Reward for competing in Online Tourneys."
	},
	{
		"id": "online_tourney_3", "category": "online_tourney_battles", "chain_id": "online_tourney_battles", "tier": 2,
		"title": "Gladiador de Torneo II", "title_en": "Tourney Gladiator II",
		"desc": "Participa en 3 combates de Torneo Online.",
		"desc_en": "Participate in 3 Online Tourney battles.",
		"type": "online_tourney_battles", "target": 3,
		"reward_type": "diamonds", "reward_id": "diamonds", "reward_amount": 10,
		"reward_name": "10 Diamantes", "reward_name_en": "10 Diamonds",
		"reward_desc": "Premio por competir en Torneo Online.", "reward_desc_en": "Reward for competing in Online Tourneys."
	},
	{
		"id": "online_tourney_5", "category": "online_tourney_battles", "chain_id": "online_tourney_battles", "tier": 3,
		"title": "Gladiador de Torneo III", "title_en": "Tourney Gladiator III",
		"desc": "Participa en 5 combates de Torneo Online.",
		"desc_en": "Participate in 5 Online Tourney battles.",
		"type": "online_tourney_battles", "target": 5,
		"reward_type": "diamonds", "reward_id": "diamonds", "reward_amount": 15,
		"reward_name": "15 Diamantes", "reward_name_en": "15 Diamonds",
		"reward_desc": "Premio por competir en Torneo Online.", "reward_desc_en": "Reward for competing in Online Tourneys."
	},
	{
		"id": "online_tourney_10", "category": "online_tourney_battles", "chain_id": "online_tourney_battles", "tier": 4,
		"title": "Gladiador de Torneo IV", "title_en": "Tourney Gladiator IV",
		"desc": "Participa en 10 combates de Torneo Online.",
		"desc_en": "Participate in 10 Online Tourney battles.",
		"type": "online_tourney_battles", "target": 10,
		"reward_type": "diamonds", "reward_id": "diamonds", "reward_amount": 25,
		"reward_name": "25 Diamantes", "reward_name_en": "25 Diamonds",
		"reward_desc": "Premio por competir en Torneo Online.", "reward_desc_en": "Reward for competing in Online Tourneys."
	},
	{
		"id": "online_tourney_20", "category": "online_tourney_battles", "chain_id": "online_tourney_battles", "tier": 5,
		"title": "Gladiador de Torneo V", "title_en": "Tourney Gladiator V",
		"desc": "Participa en 20 combates de Torneo Online.",
		"desc_en": "Participate in 20 Online Tourney battles.",
		"type": "online_tourney_battles", "target": 20,
		"reward_type": "diamonds", "reward_id": "diamonds", "reward_amount": 45,
		"reward_name": "45 Diamantes", "reward_name_en": "45 Diamonds",
		"reward_desc": "Premio por competir en Torneo Online.", "reward_desc_en": "Reward for competing in Online Tourneys."
	},
	{
		"id": "online_tourney_40", "category": "online_tourney_battles", "chain_id": "online_tourney_battles", "tier": 6,
		"title": "Gladiador de Torneo VI", "title_en": "Tourney Gladiator VI",
		"desc": "Participa en 40 combates de Torneo Online.",
		"desc_en": "Participate in 40 Online Tourney battles.",
		"type": "online_tourney_battles", "target": 40,
		"reward_type": "diamonds", "reward_id": "diamonds", "reward_amount": 80,
		"reward_name": "80 Diamantes", "reward_name_en": "80 Diamonds",
		"reward_desc": "Premio por competir en Torneo Online.", "reward_desc_en": "Reward for competing in Online Tourneys."
	},
	{
		"id": "online_tourney_75", "category": "online_tourney_battles", "chain_id": "online_tourney_battles", "tier": 7,
		"title": "Gladiador de Torneo VII", "title_en": "Tourney Gladiator VII",
		"desc": "Participa en 75 combates de Torneo Online.",
		"desc_en": "Participate in 75 Online Tourney battles.",
		"type": "online_tourney_battles", "target": 75,
		"reward_type": "diamonds", "reward_id": "diamonds", "reward_amount": 150,
		"reward_name": "150 Diamantes", "reward_name_en": "150 Diamonds",
		"reward_desc": "Tesoro de leyenda en el circuito Online.", "reward_desc_en": "Legendary treasure of the Online Tourney circuit."
	},

	# CADENA G: ENTRENADOR INCANSABLE (Juega combates totales en cualquier modo -> Caramelos Raros)
	{
		"id": "total_battles_3", "category": "total_battles", "chain_id": "total_battles", "tier": 1,
		"title": "Entrenador Incansable I", "title_en": "Relentless Trainer I",
		"desc": "Completa 3 combates en cualquier modo de juego.",
		"desc_en": "Complete 3 battles in any game mode.",
		"type": "total_battles", "target": 3,
		"reward_type": "rare_candies", "reward_id": "rare_candies", "reward_amount": 10,
		"reward_name": "10 Caramelos Raros 🍬", "reward_name_en": "10 Rare Candies 🍬",
		"reward_desc": "Caramelos Raros para mejorar tus líneas Pokémon.", "reward_desc_en": "Rare Candies to upgrade your Pokémon lines."
	},
	{
		"id": "total_battles_10", "category": "total_battles", "chain_id": "total_battles", "tier": 2,
		"title": "Entrenador Incansable II", "title_en": "Relentless Trainer II",
		"desc": "Completa 10 combates en cualquier modo de juego.",
		"desc_en": "Complete 10 battles in any game mode.",
		"type": "total_battles", "target": 10,
		"reward_type": "rare_candies", "reward_id": "rare_candies", "reward_amount": 20,
		"reward_name": "20 Caramelos Raros 🍬", "reward_name_en": "20 Rare Candies 🍬",
		"reward_desc": "Caramelos Raros para mejorar tus líneas Pokémon.", "reward_desc_en": "Rare Candies to upgrade your Pokémon lines."
	},
	{
		"id": "total_battles_25", "category": "total_battles", "chain_id": "total_battles", "tier": 3,
		"title": "Entrenador Incansable III", "title_en": "Relentless Trainer III",
		"desc": "Completa 25 combates en cualquier modo de juego.",
		"desc_en": "Complete 25 battles in any game mode.",
		"type": "total_battles", "target": 25,
		"reward_type": "rare_candies", "reward_id": "rare_candies", "reward_amount": 35,
		"reward_name": "35 Caramelos Raros 🍬", "reward_name_en": "35 Rare Candies 🍬",
		"reward_desc": "Caramelos Raros para mejorar tus líneas Pokémon.", "reward_desc_en": "Rare Candies to upgrade your Pokémon lines."
	},
	{
		"id": "total_battles_50", "category": "total_battles", "chain_id": "total_battles", "tier": 4,
		"title": "Entrenador Incansable IV", "title_en": "Relentless Trainer IV",
		"desc": "Completa 50 combates en cualquier modo de juego.",
		"desc_en": "Complete 50 battles in any game mode.",
		"type": "total_battles", "target": 50,
		"reward_type": "rare_candies", "reward_id": "rare_candies", "reward_amount": 55,
		"reward_name": "55 Caramelos Raros 🍬", "reward_name_en": "55 Rare Candies 🍬",
		"reward_desc": "Caramelos Raros para mejorar tus líneas Pokémon.", "reward_desc_en": "Rare Candies to upgrade your Pokémon lines."
	},
	{
		"id": "total_battles_100", "category": "total_battles", "chain_id": "total_battles", "tier": 5,
		"title": "Entrenador Incansable V", "title_en": "Relentless Trainer V",
		"desc": "Completa 100 combates en cualquier modo de juego.",
		"desc_en": "Complete 100 battles in any game mode.",
		"type": "total_battles", "target": 100,
		"reward_type": "rare_candies", "reward_id": "rare_candies", "reward_amount": 85,
		"reward_name": "85 Caramelos Raros 🍬", "reward_name_en": "85 Rare Candies 🍬",
		"reward_desc": "Caramelos Raros para mejorar tus líneas Pokémon.", "reward_desc_en": "Rare Candies to upgrade your Pokémon lines."
	},
	{
		"id": "total_battles_200", "category": "total_battles", "chain_id": "total_battles", "tier": 6,
		"title": "Entrenador Incansable VI", "title_en": "Relentless Trainer VI",
		"desc": "Completa 200 combates en cualquier modo de juego.",
		"desc_en": "Complete 200 battles in any game mode.",
		"type": "total_battles", "target": 200,
		"reward_type": "rare_candies", "reward_id": "rare_candies", "reward_amount": 130,
		"reward_name": "130 Caramelos Raros 🍬", "reward_name_en": "130 Rare Candies 🍬",
		"reward_desc": "Caramelos Raros para mejorar tus líneas Pokémon.", "reward_desc_en": "Rare Candies to upgrade your Pokémon lines."
	},
	{
		"id": "total_battles_350", "category": "total_battles", "chain_id": "total_battles", "tier": 7,
		"title": "Entrenador Incansable VII", "title_en": "Relentless Trainer VII",
		"desc": "Completa 350 combates en cualquier modo de juego.",
		"desc_en": "Complete 350 battles in any game mode.",
		"type": "total_battles", "target": 350,
		"reward_type": "rare_candies", "reward_id": "rare_candies", "reward_amount": 200,
		"reward_name": "200 Caramelos Raros 🍬", "reward_name_en": "200 Rare Candies 🍬",
		"reward_desc": "Reserva maestra de Caramelos Raros.", "reward_desc_en": "Master stash of Rare Candies."
	},

	# CADENA H: RACHA VICTORIOSA (Gana combates totales -> Caramelos Raros)
	{
		"id": "battles_won_3", "category": "battles_won", "chain_id": "battles_won", "tier": 1,
		"title": "Racha Victoriosa I", "title_en": "Victory Streak I",
		"desc": "Gana 3 combates en cualquier modo de juego.",
		"desc_en": "Win 3 battles in any game mode.",
		"type": "battles_won", "target": 3,
		"reward_type": "rare_candies", "reward_id": "rare_candies", "reward_amount": 12,
		"reward_name": "12 Caramelos Raros 🍬", "reward_name_en": "12 Rare Candies 🍬",
		"reward_desc": "Caramelos Raros por tus victorias.", "reward_desc_en": "Rare Candies for your victories."
	},
	{
		"id": "battles_won_10", "category": "battles_won", "chain_id": "battles_won", "tier": 2,
		"title": "Racha Victoriosa II", "title_en": "Victory Streak II",
		"desc": "Gana 10 combates en cualquier modo de juego.",
		"desc_en": "Win 10 battles in any game mode.",
		"type": "battles_won", "target": 10,
		"reward_type": "rare_candies", "reward_id": "rare_candies", "reward_amount": 25,
		"reward_name": "25 Caramelos Raros 🍬", "reward_name_en": "25 Rare Candies 🍬",
		"reward_desc": "Caramelos Raros por tus victorias.", "reward_desc_en": "Rare Candies for your victories."
	},
	{
		"id": "battles_won_20", "category": "battles_won", "chain_id": "battles_won", "tier": 3,
		"title": "Racha Victoriosa III", "title_en": "Victory Streak III",
		"desc": "Gana 20 combates en cualquier modo de juego.",
		"desc_en": "Win 20 battles in any game mode.",
		"type": "battles_won", "target": 20,
		"reward_type": "rare_candies", "reward_id": "rare_candies", "reward_amount": 40,
		"reward_name": "40 Caramelos Raros 🍬", "reward_name_en": "40 Rare Candies 🍬",
		"reward_desc": "Caramelos Raros por tus victorias.", "reward_desc_en": "Rare Candies for your victories."
	},
	{
		"id": "battles_won_40", "category": "battles_won", "chain_id": "battles_won", "tier": 4,
		"title": "Racha Victoriosa IV", "title_en": "Victory Streak IV",
		"desc": "Gana 40 combates en cualquier modo de juego.",
		"desc_en": "Win 40 battles in any game mode.",
		"type": "battles_won", "target": 40,
		"reward_type": "rare_candies", "reward_id": "rare_candies", "reward_amount": 65,
		"reward_name": "65 Caramelos Raros 🍬", "reward_name_en": "65 Rare Candies 🍬",
		"reward_desc": "Caramelos Raros por tus victorias.", "reward_desc_en": "Rare Candies for your victories."
	},
	{
		"id": "battles_won_75", "category": "battles_won", "chain_id": "battles_won", "tier": 5,
		"title": "Racha Victoriosa V", "title_en": "Victory Streak V",
		"desc": "Gana 75 combates en cualquier modo de juego.",
		"desc_en": "Win 75 battles in any game mode.",
		"type": "battles_won", "target": 75,
		"reward_type": "rare_candies", "reward_id": "rare_candies", "reward_amount": 100,
		"reward_name": "100 Caramelos Raros 🍬", "reward_name_en": "100 Rare Candies 🍬",
		"reward_desc": "Caramelos Raros por tus victorias.", "reward_desc_en": "Rare Candies for your victories."
	},
	{
		"id": "battles_won_125", "category": "battles_won", "chain_id": "battles_won", "tier": 6,
		"title": "Racha Victoriosa VI", "title_en": "Victory Streak VI",
		"desc": "Gana 125 combates en cualquier modo de juego.",
		"desc_en": "Win 125 battles in any game mode.",
		"type": "battles_won", "target": 125,
		"reward_type": "rare_candies", "reward_id": "rare_candies", "reward_amount": 150,
		"reward_name": "150 Caramelos Raros 🍬", "reward_name_en": "150 Rare Candies 🍬",
		"reward_desc": "Caramelos Raros por tus victorias.", "reward_desc_en": "Rare Candies for your victories."
	},
	{
		"id": "battles_won_200", "category": "battles_won", "chain_id": "battles_won", "tier": 7,
		"title": "Racha Victoriosa VII", "title_en": "Victory Streak VII",
		"desc": "Gana 200 combates en cualquier modo de juego.",
		"desc_en": "Win 200 battles in any game mode.",
		"type": "battles_won", "target": 200,
		"reward_type": "rare_candies", "reward_id": "rare_candies", "reward_amount": 250,
		"reward_name": "250 Caramelos Raros 🍬", "reward_name_en": "250 Rare Candies 🍬",
		"reward_desc": "Tesoro de Caramelos Raros del Campeón.", "reward_desc_en": "Champion's Rare Candy hoard."
	},

	# CADENA I: MAESTRO ELEMENTAL (Acierta golpes Súper Eficaces x2 -> Caramelos Raros)
	{
		"id": "super_eff_5", "category": "super_effective_hits", "chain_id": "super_effective_hits", "tier": 1,
		"title": "Maestro Elemental I", "title_en": "Elemental Master I",
		"desc": "Acierta 5 ataques Súper Eficaces (x2) en combate.",
		"desc_en": "Land 5 Super Effective (x2) attacks in battle.",
		"type": "super_effective_hits", "target": 5,
		"reward_type": "rare_candies", "reward_id": "rare_candies", "reward_amount": 10,
		"reward_name": "10 Caramelos Raros 🍬", "reward_name_en": "10 Rare Candies 🍬",
		"reward_desc": "Caramelos Raros por dominar la tabla de tipos.", "reward_desc_en": "Rare Candies for mastering type matchups."
	},
	{
		"id": "super_eff_15", "category": "super_effective_hits", "chain_id": "super_effective_hits", "tier": 2,
		"title": "Maestro Elemental II", "title_en": "Elemental Master II",
		"desc": "Acierta 15 ataques Súper Eficaces (x2) en combate.",
		"desc_en": "Land 15 Super Effective (x2) attacks in battle.",
		"type": "super_effective_hits", "target": 15,
		"reward_type": "rare_candies", "reward_id": "rare_candies", "reward_amount": 20,
		"reward_name": "20 Caramelos Raros 🍬", "reward_name_en": "20 Rare Candies 🍬",
		"reward_desc": "Caramelos Raros por dominar la tabla de tipos.", "reward_desc_en": "Rare Candies for mastering type matchups."
	},
	{
		"id": "super_eff_35", "category": "super_effective_hits", "chain_id": "super_effective_hits", "tier": 3,
		"title": "Maestro Elemental III", "title_en": "Elemental Master III",
		"desc": "Acierta 35 ataques Súper Eficaces (x2) en combate.",
		"desc_en": "Land 35 Super Effective (x2) attacks in battle.",
		"type": "super_effective_hits", "target": 35,
		"reward_type": "rare_candies", "reward_id": "rare_candies", "reward_amount": 35,
		"reward_name": "35 Caramelos Raros 🍬", "reward_name_en": "35 Rare Candies 🍬",
		"reward_desc": "Caramelos Raros por dominar la tabla de tipos.", "reward_desc_en": "Rare Candies for mastering type matchups."
	},
	{
		"id": "super_eff_75", "category": "super_effective_hits", "chain_id": "super_effective_hits", "tier": 4,
		"title": "Maestro Elemental IV", "title_en": "Elemental Master IV",
		"desc": "Acierta 75 ataques Súper Eficaces (x2) en combate.",
		"desc_en": "Land 75 Super Effective (x2) attacks in battle.",
		"type": "super_effective_hits", "target": 75,
		"reward_type": "rare_candies", "reward_id": "rare_candies", "reward_amount": 60,
		"reward_name": "60 Caramelos Raros 🍬", "reward_name_en": "60 Rare Candies 🍬",
		"reward_desc": "Caramelos Raros por dominar la tabla de tipos.", "reward_desc_en": "Rare Candies for mastering type matchups."
	},
	{
		"id": "super_eff_150", "category": "super_effective_hits", "chain_id": "super_effective_hits", "tier": 5,
		"title": "Maestro Elemental V", "title_en": "Elemental Master V",
		"desc": "Acierta 150 ataques Súper Eficaces (x2) en combate.",
		"desc_en": "Land 150 Super Effective (x2) attacks in battle.",
		"type": "super_effective_hits", "target": 150,
		"reward_type": "rare_candies", "reward_id": "rare_candies", "reward_amount": 95,
		"reward_name": "95 Caramelos Raros 🍬", "reward_name_en": "95 Rare Candies 🍬",
		"reward_desc": "Caramelos Raros por dominar la tabla de tipos.", "reward_desc_en": "Rare Candies for mastering type matchups."
	},
	{
		"id": "super_eff_300", "category": "super_effective_hits", "chain_id": "super_effective_hits", "tier": 6,
		"title": "Maestro Elemental VI", "title_en": "Elemental Master VI",
		"desc": "Acierta 300 ataques Súper Eficaces (x2) en combate.",
		"desc_en": "Land 300 Super Effective (x2) attacks in battle.",
		"type": "super_effective_hits", "target": 300,
		"reward_type": "rare_candies", "reward_id": "rare_candies", "reward_amount": 145,
		"reward_name": "145 Caramelos Raros 🍬", "reward_name_en": "145 Rare Candies 🍬",
		"reward_desc": "Caramelos Raros por dominar la tabla de tipos.", "reward_desc_en": "Rare Candies for mastering type matchups."
	},
	{
		"id": "super_eff_500", "category": "super_effective_hits", "chain_id": "super_effective_hits", "tier": 7,
		"title": "Maestro Elemental VII", "title_en": "Elemental Master VII",
		"desc": "Acierta 500 ataques Súper Eficaces (x2) en combate.",
		"desc_en": "Land 500 Super Effective (x2) attacks in battle.",
		"type": "super_effective_hits", "target": 500,
		"reward_type": "rare_candies", "reward_id": "rare_candies", "reward_amount": 220,
		"reward_name": "220 Caramelos Raros 🍬", "reward_name_en": "220 Rare Candies 🍬",
		"reward_desc": "Dominio absoluto de los elementos.", "reward_desc_en": "Absolute mastery of the elements."
	}
]

var unlocked_achievements: Array[String] = []
var pending_achievement_notifications: Array[String] = []
var has_unlocked_exp_share: bool = false

var campaign_match_number: int = 1 # 1 to 9 (10 = Tournament Champion)
var campaign_gold: int = 0
var campaign_inventory: Dictionary = DEFAULT_INVENTORY.duplicate()
var campaign_player_team_state: Array = []
var current_tournament_rival_team: Array[int] = []
var current_tournament_rival_match: int = -1
var tournament_rewards_last_date: String = ""
var tournament_claimed_matches_today: Array[int] = []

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

const ELITE_FOUR_ROSTER: Dictionary = {
	"lorelei": {
		"region": "Kanto",
		"gen": 1,
		"trainer_title": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Lorelei",
		"intro": "¡Nadie puede superar mis Pokémon de hielo! ¡Congelaremos tu avance!",
		"intro_en": "No one can withstand my ice Pokémon! We will freeze your advance!",
		"team_pokemon_names": ["Dewgong", "Cloyster", "Lapras"]
	},
	"bruno_kanto": {
		"region": "Kanto",
		"gen": 1,
		"trainer_title": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Bruno",
		"intro": "¡A través del entrenamiento riguroso, mis Pokémon de lucha son invencibles!",
		"intro_en": "Through rigorous training, my fighting Pokémon have become invincible!",
		"team_pokemon_names": ["Hitmonlee", "Hitmonchan", "Machamp"]
	},
	"agatha": {
		"region": "Kanto",
		"gen": 1,
		"trainer_title": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Agatha",
		"intro": "¡Soy Agatha del Alto Mando! ¡Te mostraré cómo luchan los verdaderos maestros!",
		"intro_en": "I am Agatha of the Elite Four! I'll show you how true masters battle!",
		"team_pokemon_names": ["Golbat", "Arbok", "Gengar"]
	},
	"lance_kanto": {
		"region": "Kanto",
		"gen": 1,
		"trainer_title": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Lance",
		"intro": "¡Rugen los dragones! ¡Demuestra si tienes el temple para soportar su furia!",
		"intro_en": "The dragons roar! Let's see if you have the grit to withstand their fury!",
		"team_pokemon_names": ["Gyarados", "Aerodactyl", "Dragonite"]
	},
	"will": {
		"region": "Johto",
		"gen": 2,
		"trainer_title": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Mento",
		"trainer_name_en": "Will",
		"intro": "¡He entrenado por todo el mundo para dominar los poderes psíquicos!",
		"intro_en": "I have trained all over the world to master psychic powers!",
		"team_pokemon_names": ["Xatu", "Jynx", "Slowbro"]
	},
	"koga": {
		"region": "Johto",
		"gen": 2,
		"trainer_title": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Koga",
		"intro": "¡Jajaja! ¡Los secretos ninja y el veneno del Alto Mando te confundirán!",
		"intro_en": "Fwahahaha! Ninja secrets and lethal toxins will bewilder you!",
		"team_pokemon_names": ["Ariados", "Venomoth", "Crobat"]
	},
	"bruno_johto": {
		"region": "Johto",
		"gen": 2,
		"trainer_title": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Bruno",
		"intro": "¡El poder absoluto no conoce fronteras! ¡Siente la fuerza del combate!",
		"intro_en": "Absolute power knows no boundaries! Feel the martial might!",
		"team_pokemon_names": ["Hitmonchan", "Hitmontop", "Machamp"]
	},
	"karen": {
		"region": "Johto",
		"gen": 2,
		"trainer_title": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Karen",
		"intro": "Los Pokémon fuertes, los débiles... Esa es la visión egoísta de la gente. ¡Gana con tus favoritos!",
		"intro_en": "Strong Pokémon. Weak Pokémon. That is only the selfish perception of people. Win with your favorites!",
		"team_pokemon_names": ["Umbreon", "Gengar", "Houndoom"]
	},
	"sidney": {
		"region": "Hoenn",
		"gen": 3,
		"trainer_title": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Sixto",
		"trainer_name_en": "Sidney",
		"intro": "¡Bienvenido a la Liga! ¡Divirtámonos al máximo con un combate deslumbrante!",
		"intro_en": "Welcome to the League! Let's have a blast with an exhilarating clash!",
		"team_pokemon_names": ["Mightyena", "Shiftry", "Absol"]
	},
	"phoebe": {
		"region": "Hoenn",
		"gen": 3,
		"trainer_title": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Fátima",
		"trainer_name_en": "Phoebe",
		"intro": "Mi vínculo con los espíritus es inquebrantable. ¿Podrás asustar a mis fantasmas?",
		"intro_en": "My bond with the spirits is unbreakable. Can you frighten my ghosts!",
		"team_pokemon_names": ["Dusclops", "Banette", "Sableye"]
	},
	"glacia": {
		"region": "Hoenn",
		"gen": 3,
		"trainer_title": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Nívea",
		"trainer_name_en": "Glacia",
		"intro": "He venido de tierras lejanas para templar mi corazón en el frío del combate.",
		"intro_en": "I traveled from afar to temper my heart in the piercing frost of battle.",
		"team_pokemon_names": ["Glalie", "Sealeo", "Walrein"]
	},
	"drake": {
		"region": "Hoenn",
		"gen": 3,
		"trainer_title": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Dracón",
		"trainer_name_en": "Drake",
		"intro": "En combate, lo que cuenta es un corazón puro y valiente. ¡Desata tu fuerza ante mis dragones!",
		"intro_en": "In battle, a pure and courageous heart is everything. Face my dragons!",
		"team_pokemon_names": ["Altaria", "Flygon", "Salamence"]
	},
	"aaron": {
		"region": "Sinnoh",
		"gen": 4,
		"trainer_title": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Alecrán",
		"trainer_name_en": "Aaron",
		"intro": "¿Sabías que los Pokémon bicho son maravillosos y perfectos? ¡Te lo demostraré!",
		"intro_en": "Did you know bug Pokémon are wonderful and perfected? Let me prove it!",
		"team_pokemon_names": ["Vespiquen", "Heracross", "Drapion"]
	},
	"bertha": {
		"region": "Sinnoh",
		"gen": 4,
		"trainer_title": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Gaia",
		"trainer_name_en": "Bertha",
		"intro": "¡Jijiji! La tierra firme sobre la que pisas es sólida y paciente. ¡Muéstrame tu convicción!",
		"intro_en": "Hehehe! The firm earth beneath you is resilient and patient. Show me your conviction!",
		"team_pokemon_names": ["Sudowoodo", "Golem", "Hippowdon"]
	},
	"flint": {
		"region": "Sinnoh",
		"gen": 4,
		"trainer_title": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Fausto",
		"trainer_name_en": "Flint",
		"intro": "¡Quiero ver arder tu pasión! ¡Un combate que consuma todo con sus llamas!",
		"intro_en": "I want to see your passion ablaze! A battle that burns with supreme intensity!",
		"team_pokemon_names": ["Rapidash", "Magmortar", "Infernape"]
	},
	"lucian": {
		"region": "Sinnoh",
		"gen": 4,
		"trainer_title": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Del Risco",
		"trainer_name_en": "Lucian",
		"intro": "Leer libros expande la mente; combatir expande los horizontes del alma.",
		"intro_en": "Reading books broadens the mind; battling expands the soul's horizons.",
		"team_pokemon_names": ["Bronzong", "Alakazam", "Gallade"]
	}
}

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

const ADVENTURE_EPISODES: Dictionary = {
	1: {
		"id": 1,
		"title": "Episode I: Pewter City Gym",
		"subtitle": "Journey through Route 2 & Viridian Forest to challenge Brock!",
		"reward_diamonds_first_clear": 20,
		"stages": [
			{
				"stage_num": 1,
				"trainer_title": "Bug Catcher",
				"trainer_name": "Bug Catcher Sammy",
				"intro": "Go, my bug Pokémon! String Shot won't let you escape!",
				"outro": "My bug Pokémon couldn't hold on...",
				"team_pokemon_names": ["Caterpie", "Weedle"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Fisherman",
				"trainer_name": "Fisherman Barny",
				"intro": "Splash all you want, but my water Pokémon fight hard!",
				"outro": "Hook, line, and sinker... I lost!",
				"team_pokemon_names": ["Magikarp", "Magikarp", "Goldeen"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Beautiful Girl",
				"trainer_name": "Beauty Haley",
				"intro": "Aren't my baby Pokémon adorable? Don't underestimate their charm!",
				"outro": "Oh no! My precious sweeties!",
				"team_pokemon_names": ["Igglybuff", "Cleffa"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Camper",
				"trainer_title_es": "Campista",
				"trainer_name": "Camper Liam",
				"trainer_name_es": "Campista Liam",
				"intro": "You're light-years away from facing Brock! Pidgey and Rattata, hold the line!",
				"intro_es": "¡Estás a años luz de enfrentar a Brock! ¡Pidgey y Rattata, mantengan la línea!",
				"outro": "Wait... light-years measures distance, not time! Go challenge Brock!",
				"outro_es": "Espera... ¡los años luz miden distancia, no tiempo! ¡Ve a retar a Brock!",
				"team_pokemon_names": ["Pidgey", "Rattata"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Gym Leader Brock",
				"trainer_name": "Gym Leader Brock",
				"is_boss": true,
				"badge_name": "Boulder Badge",
				"intro": "I'm Brock, the Pewter Gym Leader! My rock-hard willpower will test your limits!",
				"outro": "Incredible willpower! You've truly earned the Boulder Badge!",
				"team_pokemon_names": ["Geodude", "Onix"]
			}
		]
	},
	2: {
		"id": 2,
		"title": "Episode II: Cerulean City Gym",
		"subtitle": "Traverse Mt. Moon and Route 4 to challenge Gym Leader Misty!",
		"reward_diamonds_first_clear": 25,
		"stages": [
			{
				"stage_num": 1,
				"trainer_title": "Bird Keeper",
				"trainer_name": "Bird Keeper Perry",
				"intro": "The sky belongs to my bird Pokémon! Spearow and Pidgey, dive in!",
				"outro": "Grounded already? What a fierce flight!",
				"team_pokemon_names": ["Spearow", "Pidgey"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Lass",
				"trainer_name": "Lass Iris",
				"intro": "Listen closely to my Jigglypuff's soothing melody... sleep tight!",
				"outro": "My lullaby wasn't enough to stop you!",
				"team_pokemon_names": ["Jigglypuff"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Team Rocket Grunt",
				"trainer_name": "Rocket Grunt",
				"intro": "Hand over your rare cards! Ekans and Zubat, strike from the shadows!",
				"outro": "Team Rocket is blasting off again?!",
				"team_pokemon_names": ["Ekans", "Zubat"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Hiker",
				"trainer_name": "Hiker Marcos",
				"intro": "Mt. Moon's boulders are tough, but my rock crew is tougher!",
				"outro": "Crumbled to dust! You've got sheer power!",
				"team_pokemon_names": ["Geodude", "Rhyhorn"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Gym Leader Misty",
				"trainer_name": "Gym Leader Misty",
				"is_boss": true,
				"badge_name": "Cascade Badge",
				"intro": "I'm Misty, the Tomboyish Mermaid! My Water Pokémon will wash you away!",
				"outro": "You're genuinely talented! You've earned the Cascade Badge!",
				"team_pokemon_names": ["Staryu", "Psyduck", "Starmie"]
			}
		]
	},
	3: {
		"id": 3,
		"title": "Episode III: Vermilion City Gym",
		"subtitle": "Board the S.S. Anne and battle through Vermilion to challenge Gym Leader Lt. Surge!",
		"reward_diamonds_first_clear": 30,
		"stages": [
			{
				"stage_num": 1,
				"trainer_title": "Camper",
				"trainer_name": "Camper Drew",
				"intro": "Watch your step! Sandshrew digs into battle with sandstorms and sharp claws!",
				"outro": "Buried in defeat... you saw right through my defense!",
				"team_pokemon_names": ["Sandshrew"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Picnicker",
				"trainer_name": "Picnicker Diana",
				"intro": "Aren't Clefairy and Pikachu the cutest? But don't underestimate their spark!",
				"outro": "Oh no, our spark fizzled out!",
				"team_pokemon_names": ["Clefairy", "Pikachu"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Sailor",
				"trainer_name": "Sailor Dwayne",
				"intro": "Ahoy! The S.S. Anne is full of tough sailors. Poliwhirl, deliver a tidal punch!",
				"outro": "Washed overboard! What a solid fighter you are!",
				"team_pokemon_names": ["Poliwhirl"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Black Belt",
				"trainer_name": "Black Belt Toru",
				"intro": "Martial arts focus! Mankey and Machop, show them our rigorous training!",
				"outro": "Hoo-hah! Your combat technique was superior!",
				"team_pokemon_names": ["Mankey", "Machop"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Rival",
				"trainer_name": "Rival Blue",
				"intro": "Hey! Still trailing behind me? Charmeleon and Ivysaur will show you true power!",
				"outro": "What?! How did you get this strong already? Smell ya later!",
				"team_pokemon_names": ["Charmeleon", "Ivysaur"]
			},
			{
				"stage_num": 6,
				"trainer_title": "Team Rocket Grunt",
				"trainer_name": "Rocket Grunt Jax",
				"intro": "Team Rocket's shadows lurk everywhere! Arbok and Persian, take their Pokémon!",
				"outro": "Blast! Boss Giovanni won't be happy with this failure!",
				"team_pokemon_names": ["Arbok", "Persian"]
			},
			{
				"stage_num": 7,
				"trainer_title": "Gym Leader Lt. Surge",
				"trainer_name": "Gym Leader Lt. Surge",
				"is_boss": true,
				"badge_name": "Thunder Badge",
				"intro": "Ten-hut! I'm Lt. Surge, the Lightning American! Electric Pokémon saved me in war... they'll shock you into submission!",
				"outro": "Whoa! You're the real deal, soldier! Take the Thunder Badge!",
				"team_pokemon_names": ["Voltorb", "Magneton", "Raichu"]
			}
		]
	},
	4: {
		"id": 4,
		"title": "Episode IV: Celadon City Gym",
		"subtitle": "Traverse Route 9, Rock Tunnel, and Route 7 to challenge Gym Leader Erika!",
		"reward_diamonds_first_clear": 35,
		"stages": [
			{
				"stage_num": 1,
				"trainer_title": "Youngster",
				"trainer_name": "Youngster Joey",
				"intro": "My Sandshrew and Rattata are full of energy! Think you can keep up?",
				"outro": "Whoa, you're pretty tough! Good match!",
				"team_pokemon_names": ["Sandshrew", "Rattata"]
			},
			{
				"stage_num": 2,
				"trainer_title": "PokéManiac",
				"trainer_name": "PokéManiac Miguel",
				"intro": "Electricity, magnets, and static spheres! My electric trio will shock you!",
				"outro": "My circuit breaker tripped! What overwhelming power!",
				"team_pokemon_names": ["Voltorb", "Magnemite", "Pikachu"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Hiker",
				"trainer_name": "Hiker Clark",
				"intro": "Rock-solid determination! Rhyhorn and Graveler, crush their spirit with sheer force!",
				"outro": "Even the toughest boulders crumble against your power!",
				"team_pokemon_names": ["Rhyhorn", "Graveler"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Bird Keeper",
				"trainer_name": "Bird Keeper Donald",
				"intro": "Look up to the sky! Pidgeotto and Fearow rule the winds with razor-sharp talons!",
				"outro": "Shot down from the sky! What remarkable speed you have!",
				"team_pokemon_names": ["Pidgeotto", "Fearow"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Rich Girl",
				"trainer_name": "Rich Girl Chloe",
				"intro": "Only the most elegant and pampered Pokémon belong on my team! Clefairy and Jigglypuff, show them true class!",
				"outro": "Unbelievable! My precious darlings were defeated?!",
				"team_pokemon_names": ["Clefairy", "Jigglypuff"]
			},
			{
				"stage_num": 6,
				"trainer_title": "Rival",
				"trainer_name": "Rival Blue",
				"intro": "You made it all the way to Celadon? Alakazam's intellect and Blastoise's hydro cannons will blast you back to Pallet Town!",
				"outro": "What?! No way! You got lucky again... but don't think you're ahead of me! Smell ya later!",
				"team_pokemon_names": ["Alakazam", "Blastoise"]
			},
			{
				"stage_num": 7,
				"trainer_title": "Tunnel Explorer",
				"trainer_name": "Spelunker Gordon",
				"intro": "Deep beneath the dark Rock Tunnel, the ground trembles! Digglet and Dugtrio, strike from underground!",
				"outro": "Dug right into defeat... You conquered the darkness of Rock Tunnel!",
				"team_pokemon_names": ["Digglet", "Dugtrio"]
			},
			{
				"stage_num": 8,
				"trainer_title": "Gym Leader Erika",
				"trainer_name": "Gym Leader Erika",
				"is_boss": true,
				"badge_name": "Rainbow Badge",
				"intro": "Hello... Welcome to Celadon Gym. I am Erika, a student of the delicate art of flower arranging. My nature Pokémon bloom with fierce grace. Shall we begin?",
				"outro": "Such magnificent elegance in battle... You have truly proven your bond. Please accept the Rainbow Badge!",
				"team_pokemon_names": ["Tangela", "Weepinbell", "Vileplume"]
			}
		]
	},
	5: {
		"id": 5,
		"title": "Episode V: Team Rocket, Pokémon Tower & Fuchsia Gym",
		"subtitle": "Infiltrate Team Rocket's Hideout, dispel spirits in Pokémon Tower, and challenge Gym Leader Koga!",
		"is_branching": true,
		"routes": {
			"rocket_hideout": {
				"id": "rocket_hideout",
				"name": "Team Rocket Hideout",
				"name_es": "Base Secreta del Team Rocket",
				"desc": "Infiltrate the underground Rocket Hideout beneath the Celadon Game Corner.",
				"reward_diamonds_first_clear": 20,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Rocket Grunt",
						"trainer_name": "Rocket Grunt",
						"intro": "Hey you! You're snooping around Team Rocket's secret hideout! Zubat, Rattata, Ekans, attack!",
						"outro": "Ugh... Don't think Boss Giovanni won't hear about this!",
						"team_pokemon_names": ["Zubat", "Rattata", "Ekans"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Rocket Scientist",
						"trainer_name": "Rocket Scientist",
						"intro": "Our scientific experiments on Pokémon are top secret! Elekid, Magnemite, Voltorb, overload!",
						"outro": "My scientific calculations failed... what tremendous energy!",
						"team_pokemon_names": ["Elekid", "Magnemite", "Voltorb"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Rocket Commander",
						"trainer_name": "Rocket Commander",
						"intro": "I am a Team Rocket Commander! Raticate's sharp fangs and Arbok's poison will finish you!",
						"outro": "Inconceivable! Beaten by an ordinary trainer?!",
						"team_pokemon_names": ["Raticate", "Arbok"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Rocket Commander",
						"trainer_name": "Rocket Commander",
						"intro": "You won't reach the Boss! Golbat, screech from the darkness! Electabuzz, shock them to pieces!",
						"outro": "No... Boss Giovanni, forgive my failure!",
						"team_pokemon_names": ["Golbat", "Electabuzz"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Líder Giovanni",
						"trainer_name": "Líder Giovanni",
						"is_boss": true,
						"has_super_potion": true,
						"intro": "So you've intruded into my private office. I am Giovanni, the leader of Team Rocket! Taste true overwhelming force!",
						"outro": "Ha! Remarkable strength! But mark my words, Team Rocket will conquer this world!",
						"team_pokemon_names": ["Rhyhorn", "Persian", "Kangaskhan"]
					}
				]
			},
			"pokemon_tower": {
				"id": "pokemon_tower",
				"name": "Pokémon Tower",
				"name_es": "Torre Pokémon",
				"desc": "Climb the haunted Pokémon Tower in Lavender Town and free the trapped souls.",
				"reward_diamonds_first_clear": 15,
				"reward_item": "poke_flute",
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Exorcista Novato",
						"trainer_name": "Exorcista Novato",
						"intro": "Be gone, intruder! The spirits of Pokémon Tower are restless! Ghastly, emerge!",
						"outro": "The spirits have been calmed...",
						"team_pokemon_names": ["Ghastly", "Ghastly"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Exorcista Aprendiz",
						"trainer_title_es": "Exorcista Aprendiz",
						"trainer_name": "Exorcista Aprendiz",
						"trainer_name_es": "Exorcista Aprendiz",
						"intro": "Cold chills echo through the tower stairs... Ghastly and Cubone, keep intruders away!",
						"intro_es": "Un escalofrío recorre las escaleras de la torre... ¡Ghastly y Cubone, ahuyenten al intruso!",
						"outro": "The weeping echoes fade into silence...",
						"outro_es": "Los ecos del llanto se apagan en silencio...",
						"team_pokemon_names": ["Ghastly", "Cubone"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Exorcista Veterano",
						"trainer_name": "Exorcista Veterano",
						"intro": "You cannot hide from the paranormal! Ghastly and Haunter, envelop them in spectral mist!",
						"outro": "Such fearless conviction!",
						"team_pokemon_names": ["Ghastly", "Haunter"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Exorcista Chamán",
						"trainer_name": "Exorcista Chamán",
						"intro": "Hehehe... Two shadows approach from the spirit realm! Haunter, curse them!",
						"outro": "The spectral veil has lifted!",
						"team_pokemon_names": ["Haunter", "Haunter"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Entrenador Poseído",
						"trainer_name": "Entrenador Poseído",
						"is_boss": true,
						"intro": "G-GIVE... US... PEACE... Sandshrew, Marowak and Gengar, claim this soul!",
						"outro": "Thank you... The fog in my mind has finally cleared! Take this sacred Poké Flute!",
						"team_pokemon_names": ["Sandshrew", "Marowak", "Gengar"]
					}
				]
			},
			"fuchsia_gym": {
				"id": "fuchsia_gym",
				"name": "Fuchsia City Gym",
				"name_es": "Gimnasio de Koga",
				"desc": "Navigate the invisible walls of Fuchsia Gym and challenge the Poisonous Ninja Master Koga!",
				"reward_diamonds_first_clear": 15,
				"badge_name": "Soul Badge",
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Domador",
						"trainer_name": "Domador",
						"intro": "My beasts strike with blinding poison speed! Ekans, Venonat, Zubat, attack!",
						"outro": "My poisonous beasts were outmatched!",
						"team_pokemon_names": ["Ekans", "Venonat", "Zubat"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Malabarista",
						"trainer_name": "Malabarista",
						"intro": "Step right up! Toxic gas and psychic tricks! Koffing, Drowzee, Hypno, confuse them!",
						"outro": "My juggling balls dropped! You saw right through our tricks!",
						"team_pokemon_names": ["Koffing", "Drowzee", "Hypno"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Líder Koga",
						"trainer_name": "Líder Koga",
						"is_boss": true,
						"badge_name": "Soul Badge",
						"intro": "Fwahahaha! A mere child challenges me, Koga the poisonous ninja master? My Muk, Weezing, and Venomoth will suffocate you in toxins!",
						"outro": "Incredible ninjutsu! You have pierced through my lethal toxins. You have earned the Soul Badge!",
						"team_pokemon_names": ["Muk", "Weezing", "Venomoth"]
					}
				]
			}
		}
	},
	6: {
		"id": 6,
		"title": "Episode VI: Silph Co. & Saffron City Gym",
		"subtitle": "Liberate Silph Co. headquarters from Team Rocket and challenge Gym Leader Sabrina!",
		"is_branching": true,
		"routes": {
			"silph_co": {
				"id": "silph_co",
				"name": "Torre Silph S. A.",
				"name_es": "Torre Silph S. A.",
				"desc": "Infiltrate the 11-floor Silph Co. corporate skyscraper taken hostage by Team Rocket and defeat Boss Giovanni!",
				"reward_diamonds_first_clear": 20,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Rocket Grunt",
						"trainer_name": "Rocket Grunt",
						"intro": "The entire Silph Co. building is under Team Rocket's command! Ekans and Zubat, take down this trespasser!",
						"outro": "How did you push through our perimeter?!",
						"team_pokemon_names": ["Ekans", "Zubat"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Rocket Grunt",
						"trainer_name": "Rocket Grunt",
						"intro": "You won't make it to the upper executive floors! Koffing, choke them with smoke! Arbok, strike!",
						"outro": "Our defensive barricade was shattered!",
						"team_pokemon_names": ["Koffing", "Arbok"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Rocket Grunt",
						"trainer_name": "Rocket Grunt",
						"intro": "Sludge and hardened shells! Grimer and Kakuna, block this staircase!",
						"outro": "Even Kakuna's Iron Defense couldn't stop you...",
						"team_pokemon_names": ["Grimer", "Kakuna"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Rocket Scientist",
						"trainer_name": "Rocket Scientist",
						"intro": "Silph Co.'s Master Ball technology belongs to us! Magmar's intense heat and Electivire's high voltage will fry you!",
						"outro": "My electrical calculations failed completely!",
						"team_pokemon_names": ["Magmar", "Electivire"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Rocket Commander",
						"trainer_name": "Rocket Commander",
						"intro": "You've caused enough trouble in this corporate tower! Raticate, Arbok, and Weezing, wipe out this meddler!",
						"outro": "Impossible! To think our elite squad was overcome!",
						"team_pokemon_names": ["Raticate", "Arbok", "Weezing"]
					},
					{
						"stage_num": 6,
						"trainer_title": "Líder Giovanni",
						"trainer_name": "Líder Giovanni",
						"is_boss": true,
						"super_potions": 2,
						"intro": "So you have cornered me here in the president's office... Impressive. But I, Giovanni, will not abandon our ambition! Rhydon, Persian, Kangaskhan, crush them without mercy!",
						"outro": "Blast it all! To be bested by a child twice... Team Rocket shall withdraw from Silph Co., but our shadows will never fade!",
						"team_pokemon_names": ["Rhydon", "Persian", "Kangaskhan"]
					}
				]
			},
			"saffron_gym": {
				"id": "saffron_gym",
				"name": "Gimnasio de Sabrina",
				"name_es": "Gimnasio de Sabrina",
				"desc": "Step into the teleporter maze of Saffron Gym and challenge the Psychic Master Sabrina!",
				"reward_diamonds_first_clear": 20,
				"badge_name": "Marsh Badge",
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Psíquico Novato",
						"trainer_name": "Psíquico Novato",
						"intro": "I sensed your thoughts as soon as you stepped through the warp panel! Abra, Slowpoke, Drowzee, confound them!",
						"outro": "My telepathic vision was blurred by your willpower!",
						"team_pokemon_names": ["Abra", "Slowpoke", "Drowzee"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Psíquico Veterano",
						"trainer_name": "Psíquico Veterano",
						"intro": "Mime Jr. and Smoochum will enchant your senses, while Kadabra bends reality! Can you comprehend our psychic waves?",
						"outro": "Such clarity and sharp focus!",
						"team_pokemon_names": ["Mime Jr.", "Smoochum", "Kadabra"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Psíquico Veterano",
						"trainer_name": "Psíquico Veterano",
						"intro": "Frosty psychic illusions and pendulum hypnoses! Jynx and Hypno, induce them into an endless trance!",
						"outro": "Your mental resolve snapped our hypnosis!",
						"team_pokemon_names": ["Jynx", "Hypno"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Líder Sabrina",
						"trainer_name": "Líder Sabrina",
						"is_boss": true,
						"badge_name": "Marsh Badge",
						"intro": "I had a vision of your arrival. I dislike meaningless fighting, but my telekinetic powers will test your soul. Venomoth, Mr. Mime, Alakazam... show them true psychic mastery!",
						"outro": "Your power exceeds what my telepathy foresaw... I was defeated. You have earned the Marsh Badge!",
						"team_pokemon_names": ["Venomoth", "Mr. Mime", "Alakazam"]
					}
				]
			},
			"fighting_dojo": {
				"id": "fighting_dojo",
				"name": "PokéDojo",
				"name_es": "PokéDojo",
				"desc": "Challenge the masters of martial arts at the Saffron Fighting Dojo to claim their legendary prizes!",
				"reward_diamonds_first_clear": 20,
				"reward_pokemon": ["Hitmonlee", "Hitmonchan"],
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Luchador",
						"trainer_name": "Luchador Ken",
						"intro": "Hiyah! We blend martial discipline with sheer power! Machop, Mankey, and Abra, engage!",
						"outro": "Your fighting spirit was truly remarkable!",
						"team_pokemon_names": ["Machop", "Mankey", "Abra"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Luchador",
						"trainer_title_es": "Luchador",
						"trainer_name": "Luchador Hiro",
						"trainer_name_es": "Luchador Hiro",
						"intro": "A true martial artist never skips the basics! Mankey and Machop, sharpen your stance!",
						"intro_es": "¡Un verdadero artista marcial nunca descuida las bases! ¡Mankey y Machop, en guardia!",
						"outro": "Solid footwork! You are ready for our senior disciples.",
						"outro_es": "¡Excelente postura! Estás listo para nuestros discípulos veteranos.",
						"team_pokemon_names": ["Mankey", "Machop"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Luchador",
						"trainer_name": "Luchador Ryu",
						"intro": "Fists of iron and relentless rage! Machoke and Primeape, show them real muscle!",
						"outro": "Down for the count! What explosive impact!",
						"team_pokemon_names": ["Machoke", "Primeape"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Luchador",
						"trainer_name": "Luchador Mike",
						"intro": "Legs as sharp as blades, punches as swift as lightning! Hitmonlee and Hitmonchan, strike with perfection!",
						"outro": "Our signature forms were countered with absolute precision!",
						"team_pokemon_names": ["Hitmonlee", "Hitmonchan"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Campeón del Dojo",
						"trainer_name": "Campeón Koichi",
						"is_boss": true,
						"intro": "I am Koichi, Karate Master of this PokéDojo! Pinsir's crushing grip and Machamp's four-fisted barrage shall test your ultimate mastery! En garde!",
						"outro": "Magnificent! You have bested our Dojo! As tradition dictates, accept our rarest martial champions!",
						"team_pokemon_names": ["Pinsir", "Machamp"]
					}
				]
			}
		}
	},
	7: {
		"id": 7,
		"title": "Episode VII: Pokémon Mansion & Cinnabar Gym",
		"subtitle": "Explore the scorched Pokémon Mansion and conquer Gym Leader Blaine's volcanic Gym in Cinnabar Island!",
		"is_branching": true,
		"routes": {
			"pokemon_mansion": {
				"id": "pokemon_mansion",
				"name": "Pokémon Mansion",
				"name_es": "Mansión Pokémon",
				"desc": "Explore the ruined mansion on Cinnabar Island and battle researchers, Team Rocket infiltrators, and your Rival!",
				"reward_diamonds_first_clear": 35,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Domador",
						"trainer_name": "Domador Cole",
						"intro": "Watch your step in this burnt mansion! Ekans and Vulpix, strike from the shadows!",
						"outro": "My flames and fangs couldn't stop your team!",
						"team_pokemon_names": ["Ekans", "Vulpix"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Pokénerd",
						"trainer_name": "Pokénerd Leo",
						"intro": "Electricity sparks in the rubble! Pikachu and Jolteon, discharge maximum voltage!",
						"outro": "Our circuits blew! Super high voltage!",
						"team_pokemon_names": ["Pikachu", "Jolteon"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Grunt del Equipo Rocket",
						"trainer_name": "Grunt del Equipo Rocket",
						"intro": "Team Rocket searches for the secret cloning diary! Growlithe, burn them! Muk, swallow them in sludge!",
						"outro": "Boss Giovanni won't like this...",
						"team_pokemon_names": ["Growlithe", "Muk"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Pokéfán",
						"trainer_name": "Pokéfán Nora",
						"intro": "Aren't fairy Pokémon so adorable yet fiercely strong? Wigglytuff and Clefable, show your charm!",
						"outro": "My darlings lost! You have immense fortitude!",
						"team_pokemon_names": ["Wigglytuff", "Clefable"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Montañista",
						"trainer_name": "Montañista Bronson",
						"intro": "Heavy rocks and tough muscle! Machop, Nidorino, and Golem, roll right over them!",
						"outro": "My rock-hard wall was shattered!",
						"team_pokemon_names": ["Machop", "Nidorino", "Golem"]
					},
					{
						"stage_num": 6,
						"trainer_title": "Rival",
						"trainer_name": "Rival Blue",
						"is_boss": true,
						"intro": "Hey, you made it all the way out to Cinnabar? I was checking the mansion secrets! Kadabra, Charizard, and Pidgeot, let's crush them! Smell ya later!",
						"outro": "No way! You survived Charizard's flames?! Fine... but Blaine is way tougher than me! Don't get cocky!",
						"team_pokemon_names": ["Kadabra", "Charizard", "Pidgeot"]
					}
				]
			},
			"blaine_gym": {
				"id": "blaine_gym",
				"name": "Cinnabar Island Gym",
				"name_es": "Gimnasio de Blaine",
				"desc": "Answer the quiz questions and battle fire-type specialists to claim the Volcano Badge!",
				"reward_diamonds_first_clear": 35,
				"badge_name": "Volcano Badge",
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Domador",
						"trainer_name": "Domador Vince",
						"intro": "Fiery sparks and feral fangs! Ponyta, Ekans, and Rattata, rush in!",
						"outro": "Burned out in seconds!",
						"team_pokemon_names": ["Ponyta", "Ekans", "Rattata"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Montañista",
						"trainer_name": "Montañista Dusty",
						"intro": "Volcanic magma creates the hardest minerals! Geodude, Nidorina, and Graveler, endure and strike!",
						"outro": "Cooled down and cracked open!",
						"team_pokemon_names": ["Geodude", "Nidorina", "Graveler"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Pokéexperto",
						"trainer_name": "Pokéexperto Derek",
						"intro": "A single titan with colossal endurance and crushing power! Snorlax, awaken and dominate!",
						"outro": "Snorlax was toppled! Extraordinary tactics!",
						"team_pokemon_names": ["Snorlax"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Luchador",
						"trainer_name": "Luchador Bruno",
						"intro": "Blazing fists and relentless aggression! Machoke and Primeape, unleash cross chops!",
						"outro": "Knocked out! Your strength is undisputed!",
						"team_pokemon_names": ["Machoke", "Primeape"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Líder Blaine",
						"trainer_name": "Líder Blaine",
						"is_boss": true,
						"badge_name": "Volcano Badge",
						"intro": "Hah! I am Blaine, the hot-headed quiz master! You better have Burn Heal ready! Growlithe, Rapidash, and the scorching fire of Arcanine will reduce your chances to ashes!",
						"outro": "I have burned down to a crisp! You have truly extinguished my blazing spirit! Take the Volcano Badge!",
						"team_pokemon_names": ["Growlithe", "Rapidash", "Arcanine"]
					}
				]
			}
		}
	},
	8: {
		"id": 8,
		"region": "Kanto",
		"title": "Episode VIII: Viridian City Gym",
		"title_es": "Episodio VIII: Gimnasio de Ciudad Verde",
		"subtitle": "Challenge the final Gym Leader of Kanto, Boss Giovanni, to conquer the Earth Badge!",
		"subtitle_es": "¡Desafía al último Líder de Gimnasio de Kanto, Giovanni, para conquistar la Medalla Tierra!",
		"reward_diamonds_first_clear": 80,
		"stages": [
			{
				"stage_num": 1,
				"trainer_title": "Ace Trainer",
				"trainer_title_es": "Entrenador Guay",
				"trainer_name": "Ace Trainer Warren",
				"trainer_name_es": "Entrenador Guay Warren",
				"intro": "Welcome to the Viridian Gym! Only the finest trainers make it past our ground defenses!",
				"intro_es": "¡Bienvenido al Gimnasio Verde! ¡Solo los mejores entrenadores superan nuestras defensas de tierra!",
				"outro": "You cut right through my defense like it was nothing...",
				"outro_es": "Atravesaste mi defensa como si nada...",
				"team_pokemon_names": ["Rhyhorn", "Sandshrew"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Tamer",
				"trainer_title_es": "Domador",
				"trainer_name": "Tamer Jason",
				"trainer_name_es": "Domador Jason",
				"intro": "The spinning floor panels won't save you! Digglet and Geodude, rattle the arena!",
				"intro_es": "¡Los paneles giratorios no te salvarán! ¡Digglet y Geodude, sacudan la arena!",
				"outro": "Even our toughest tremors couldn't slow you down!",
				"outro_es": "¡Ni nuestros temblores más fuertes pudieron frenarte!",
				"team_pokemon_names": ["Digglet", "Geodude"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Black Belt",
				"trainer_title_es": "Karateka",
				"trainer_name": "Black Belt Takashi",
				"trainer_name_es": "Karateka Takashi",
				"intro": "Feel the tremors underfoot! My Dugtrio and Machoke strike with seismic power!",
				"intro_es": "¡Siente los temblores bajo tus pies! ¡Mi Dugtrio y Machoke atacan con fuerza sísmica!",
				"outro": "Our seismic power was shattered!",
				"outro_es": "¡Nuestra fuerza sísmica fue destrozada!",
				"team_pokemon_names": ["Dugtrio", "Machoke"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Cooltrainer",
				"trainer_title_es": "Entrenador Guay",
				"trainer_name": "Cooltrainer Yuji",
				"trainer_name_es": "Entrenador Guay Yuji",
				"intro": "The Leader awaits. But you won't get past my hardened Sandslash and Nidoking!",
				"intro_es": "El Líder te espera. ¡Pero no pasarás sobre mi Sandslash y Nidoking endurecidos!",
				"outro": "Splendid technique! Proceed to the master of this gym!",
				"outro_es": "¡Espléndida técnica! ¡Avanza hacia el maestro de este gimnasio!",
				"team_pokemon_names": ["Sandslash", "Nidoking"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Gym Leader Giovanni",
				"trainer_title_es": "Líder Giovanni",
				"trainer_name": "Gym Leader Giovanni",
				"trainer_name_es": "Líder Giovanni",
				"is_boss": true,
				"badge_name": "Earth Badge",
				"badge_name_es": "Medalla Tierra",
				"intro": "Fwahaha! So you've made it here! Yes, I am Giovanni, the Viridian Gym Leader! All Pokémon bow before my overwhelming ground force! Nidoqueen, Nidoking, Rhydon... crush them to dust!",
				"intro_es": "¡Jajaja! ¡Conque has llegado hasta aquí! ¡Así es, soy Giovanni, el Líder de Ciudad Verde! ¡Todos los Pokémon se inclinan ante el poder de la tierra! ¡Nidoqueen, Nidoking, Rhydon... háganlo polvo!",
				"outro": "Ha... Truly astonishing! Such raw talent and tactical brilliance. I accept my defeat. Take the Earth Badge, the ultimate symbol of Kanto mastery!",
				"outro_es": "Ja... ¡Verdaderamente asombroso! Qué talento puro y brillo táctico. Acepto mi derrota. ¡Toma la Medalla Tierra, el símbolo definitivo de la maestría de Kanto!",
				"team_pokemon_names": ["Nidoqueen", "Nidoking", "Rhydon"]
			}
		]
	},
	101: {
		"id": 101,
		"region": "Johto",
		"title": "Episode I: Zephyr Badge (Violet City)",
		"title_es": "Episodio I: Medalla Céfiro (Malvalona)",
		"subtitle": "Journey through Bellsprout Tower & defeat Gym Leader Falkner!",
		"subtitle_es": "¡Asciende la Torre Bellsprout y desafía al Líder Pegaso!",
		"reward_diamonds_first_clear": 15,
		"stages": [
			{
				"stage_num": 1,
				"trainer_title": "Joven Chano",
				"trainer_name": "Joven Chano",
				"intro": "¡Mi Rattata es el mejor de todos! ¡Está en el 1% superior de los Rattata! ¡Observa!",
				"outro": "¿Qué?! ¡Pero si mi Rattata nunca había perdido!",
				"team_pokemon_names": ["Rattata", "Sentret"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Sabio de la Torre",
				"trainer_name": "Sabio Nico",
				"intro": "La torre se mece como un Bellsprout ante la tormenta... ¡Siente nuestra calma!",
				"outro": "Tu espíritu se mantiene firme como los cimientos de la torre.",
				"team_pokemon_names": ["Bellsprout", "Hoothoot"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Ornitólogo",
				"trainer_title_es": "Ornitólogo",
				"trainer_name": "Ornitólogo Abe",
				"trainer_name_es": "Ornitólogo Abe",
				"intro": "¡Antes de retar a Pegaso debes enfrentar a las aves del Gimnasio Malvalona! ¡Pidgey y Spearow, ataque ala!",
				"intro_es": "¡Antes de retar a Pegaso debes enfrentar a las aves del Gimnasio Malvalona! ¡Pidgey y Spearow, ataque ala!",
				"outro": "¡Qué vuelo tan feroz! Pegaso te espera más adelante.",
				"outro_es": "¡Qué vuelo tan feroz! Pegaso te espera más adelante.",
				"team_pokemon_names": ["Pidgey", "Spearow"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Líder de los Sabios",
				"trainer_name": "Líder Li",
				"intro": "Solo los dignos alcanzan la cima. ¡Demuestra tu comunión con los espíritus!",
				"outro": "Tienes la bendición de la torre. Ve y desafía los cielos.",
				"team_pokemon_names": ["Bellsprout", "Ghastly"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Líder Pegaso",
				"trainer_name": "Líder Pegaso",
				"is_boss": true,
				"badge_name": "Zephyr Badge",
				"badge_name_es": "Medalla Céfiro",
				"intro": "¡Soy Pegaso, Líder del Gimnasio Malvalona! ¡La gente dice que los Pokémon Volador caen ante el trueno, pero mis alas jamás se doblegan!",
				"outro": "¡Impresionante vuelo! Reconozco tu fuerza. ¡Toma la Medalla Céfiro!",
				"team_pokemon_names": ["Pidgey", "Pidgeotto"]
			}
		]
	},
	102: {
		"id": 102,
		"region": "Johto",
		"title": "Episode II: Hive Badge (Azalea Town)",
		"title_es": "Episodio II: Medalla Colmena (Azalea)",
		"subtitle": "Rescue Slowpoke Well from Team Rocket & conquer Bugsy's Gym!",
		"subtitle_es": "¡Salva el Pozo Slowpoke del Team Rocket y conquista el Gimnasio de Antón!",
		"reward_diamonds_first_clear": 20,
		"stages": [
			{
				"stage_num": 1,
				"trainer_title": "Cazabichos",
				"trainer_name": "Cazabichos Josh",
				"intro": "¡Los bichos de Azalea son los más rápidos del bosque! ¡Ledyba y Spinarak, piquen!",
				"outro": "¡Auch! ¡Nuestras redes no pudieron atraparte!",
				"team_pokemon_names": ["Ledyba", "Spinarak"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Recluta Rocket",
				"trainer_name": "Recluta Rocket",
				"intro": "¡Llegas tarde, mocoso! ¡Las colas de Slowpoke se venden por una fortuna en el mercado negro!",
				"outro": "¡Maldita sea! ¡El jefe Protón no estará contento!",
				"team_pokemon_names": ["Ekans", "Koffing"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Ejecutivo Rocket Protón",
				"trainer_name": "Ejecutivo Protón",
				"intro": "¡Soy Protón, el ejecutivo más despiadado del Team Rocket! ¿Te atreves a meterte en nuestros negocios?",
				"outro": "Grr... ¡No cantes victoria! ¡El Team Rocket renacerá de las sombras!",
				"team_pokemon_names": ["Zubat", "Koffing"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Gemelos del Bosque Ilex",
				"trainer_name": "Gemelos Amy & May",
				"intro": "¡Cuidamos el santuario del guardián del bosque! ¡Combate con nosotras!",
				"outro": "¡Vaya! ¡Eres muy fuerte!",
				"team_pokemon_names": ["Hoppip", "Paras"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Líder Antón",
				"trainer_name": "Líder Antón",
				"is_boss": true,
				"badge_name": "Hive Badge",
				"badge_name_es": "Medalla Colmena",
				"intro": "¡Soy Antón, la enciclopedia viviente de los Pokémon Bicho! ¡Mi Scyther cortará cualquier defensa con su Cortefuria!",
				"outro": "¡Increíble! Sabes tanto de combates como yo de bichos. ¡Te entrego la Medalla Colmena!",
				"team_pokemon_names": ["Metapod", "Kakuna", "Scyther"]
			}
		]
	},
	103: {
		"id": 103,
		"region": "Johto",
		"title": "Episode III: Plain Badge (Goldenrod City)",
		"title_es": "Episodio III: Medalla Planicie (Trigal)",
		"subtitle": "Clear the strange tree, contest the National Park, and topple Whitney's Miltank!",
		"subtitle_es": "¡Supera el árbol misterioso, visita el Parque Nacional y derriba a la Miltank de Blanca!",
		"reward_diamonds_first_clear": 20,
		"stages": [
			{
				"stage_num": 1,
				"trainer_title": "Árbol Misterioso",
				"trainer_name": "Sudowoodo Silvestre",
				"intro": "¡El árbol misterioso de la Ruta 36 cobra vida al regarlo! ¡Es un Sudowoodo enfurecido!",
				"outro": "¡Sudowoodo se calma y huye hacia el follaje!",
				"team_pokemon_names": ["Sudowoodo"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Entrenador del Parque",
				"trainer_name": "Entrenador Nick",
				"intro": "¡Bienvenido al Concurso de Captura de Bichos del Parque Nacional! ¡Yanma y Spinarak van por el primer puesto!",
				"outro": "¡Vaya puntuación de combate! Mereces el premio mayor.",
				"team_pokemon_names": ["Yanma", "Spinarak"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Chica Bonita",
				"trainer_name": "Chica Bonita Victoria",
				"intro": "¿Te gustan los trucos impredecibles? ¡El Metrónomo de mi Clefairy te dejará boquiabierto!",
				"outro": "¡Ay no! ¡Salió el movimiento equivocado!",
				"team_pokemon_names": ["Clefairy"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Animadora del Gimnasio",
				"trainer_name": "Animadora Bridget",
				"intro": "¡Ciudad Trigal tiene el gimnasio más dulce y tierno! ¡Snubbull y Jigglypuff, a la carga!",
				"outro": "¡Blanca te va a dar una lección que no olvidarás!",
				"team_pokemon_names": ["Snubbull", "Jigglypuff"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Líder Blanca",
				"trainer_name": "Líder Blanca",
				"is_boss": true,
				"badge_name": "Plain Badge",
				"badge_name_es": "Medalla Planicie",
				"intro": "¡Hola! ¡Soy Blanca! Todos creen que mis Pokémon son tiernos hasta que Miltank entra rodando... ¡Desenrollar continuo!",
				"outro": "¡Waaaah! ¡Miltank cayó! *Snif*... Eres malo... Bueno, toma la Medalla Planicie antes de que llore más.",
				"team_pokemon_names": ["Clefairy", "Miltank"]
			}
		]
	},
	104: {
		"id": 104,
		"region": "Johto",
		"title": "Episode IV: Fog Badge (Ecruteak City)",
		"title_es": "Episodio IV: Medalla Niebla (Iris)",
		"subtitle": "Explore the Burned Tower with Eusine and pierce Gym Leader Morty's spectral veil!",
		"subtitle_es": "¡Explora la Torre Quemada junto a Eusine y supera las ilusiones del Líder Morti!",
		"reward_diamonds_first_clear": 25,
		"stages": [
			{
				"stage_num": 1,
				"trainer_title": "Médium",
				"trainer_name": "Médium Martha",
				"intro": "Los espíritus susurran historias del fuego y la torre... ¡Escucha su mensaje espectral!",
				"outro": "Tu aura disipa las sombras de este santuario.",
				"team_pokemon_names": ["Drowzee", "Ghastly"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Investigador Eusine",
				"trainer_name": "Investigador Eusine",
				"intro": "¡He seguido el rastro de Suicune por todo Johto! ¿Eres tú quien despertó a las tres bestias legendarias?",
				"outro": "¡Un talento digno de un maestro! Seguiré buscando a Suicune en el norte.",
				"team_pokemon_names": ["Drowzee", "Electrode"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Sombra de la Torre",
				"trainer_name": "Espíritu Espectral",
				"intro": "¡Las cenizas de la torre aún arden con rencor! ¡Gastly y Misdreavus atacarán desde la oscuridad!",
				"outro": "Las llamas se apagan en paz...",
				"team_pokemon_names": ["Ghastly", "Misdreavus"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Chica Kimono Sayo",
				"trainer_name": "Chica Kimono Sayo",
				"intro": "Danzamos en el Teatro de Danza de Ciudad Iris. ¡Admira el equilibrio entre la luz de Espeon y la noche de Umbreon!",
				"outro": "Una danza de combate exquisita.",
				"team_pokemon_names": ["Espeon", "Umbreon"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Líder Morti",
				"trainer_name": "Líder Morti",
				"is_boss": true,
				"badge_name": "Fog Badge",
				"badge_name_es": "Medalla Niebla",
				"intro": "He dedicado mi vida a entrenar en el silencio de la niebla esperando al Pokémon del arcoíris. ¡Mis sombras no te permitirán avanzar!",
				"outro": "Veo algo brillante en tu interior... Más brillante que la niebla. Toma la Medalla Niebla.",
				"team_pokemon_names": ["Ghastly", "Haunter", "Gengar"]
			}
		]
	},
	105: {
		"id": 105,
		"region": "Johto",
		"title": "Episode V: Storm Badge (Cianwood City)",
		"title_es": "Episodio V: Medalla Tormenta (Orquídea)",
		"subtitle": "Climb the Glitter Lighthouse, cross the sea, and duel Chuck's martial masters!",
		"subtitle_es": "¡Sube al Faro Olivo, surca el mar de Johto y desafía a los karatekas de Aníbal!",
		"reward_diamonds_first_clear": 25,
		"stages": [
			{
				"stage_num": 1,
				"trainer_title": "Marinero del Faro",
				"trainer_name": "Marinero Ernest",
				"intro": "¡El faro está a oscuras y Amphy está débil! ¡Poliwag y Machop, mantengan despejadas las escaleras!",
				"outro": "¡Mis músculos no aguantaron el viaje!",
				"team_pokemon_names": ["Poliwag", "Machop"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Caballero del Faro",
				"trainer_name": "Caballero Alfred",
				"intro": "Subir hasta la cima requiere elegancia y compostura. ¡Growlithe y Ponyta, al rescate!",
				"outro": "Un combate sumamente caballeroso.",
				"team_pokemon_names": ["Growlithe", "Ponyta"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Pescador Tully",
				"trainer_name": "Pescador Tully",
				"intro": "¡Los remolinos submarinos ocultan criaturas formidables! ¡Tentacool y Corsola, salpiquen!",
				"outro": "¡Me diste vuelta el barco con esa potencia!",
				"team_pokemon_names": ["Tentacool", "Corsola"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Buceadora Katie",
				"trainer_name": "Buceadora Katie",
				"intro": "Las corrientes de Orquídea son veloces como el agua. ¡Mareep y Seadra, adelante!",
				"outro": "¡Qué brazada más fuerte tienes!",
				"team_pokemon_names": ["Mareep", "Seadra"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Karateka del Dojo",
				"trainer_name": "Karateka Yoshi",
				"intro": "¡En Ciudad Orquídea rompemos rocas con las manos vacías! ¡Hitmonlee y Machop, golpe certero!",
				"outro": "¡Osu! ¡Tu disciplina supera a la mía!",
				"team_pokemon_names": ["Machop", "Hitmonlee"]
			},
			{
				"stage_num": 6,
				"trainer_title": "Líder Aníbal",
				"trainer_name": "Líder Aníbal",
				"is_boss": true,
				"badge_name": "Storm Badge",
				"badge_name_es": "Medalla Tormenta",
				"intro": "¡WAHAHA! ¡Estaba meditando bajo esta catarata gigante! ¡Ven aquí y siente la furia de mi Puñodinámico!",
				"outro": "¡Uff... Uff... Me has derrotado limpiamente! ¡Toma la Medalla Tormenta con orgullo!",
				"team_pokemon_names": ["Primeape", "Poliwrath"]
			}
		]
	},
	106: {
		"id": 106,
		"region": "Johto",
		"is_branching": true,
		"title": "Episode VI: Mineral Badge (Olivine City)",
		"title_es": "Episodio VI: Medalla Mineral (Olivo)",
		"subtitle": "Infiltrate Goldenrod Underground, liberate the Radio Tower, and challenge Jasmine's Steelix!",
		"subtitle_es": "¡Infiltra el subterráneo de Trigal, libera la Torre Radio y desafía al Steelix de Yasmina!",
		"reward_diamonds_first_clear": 30,
		"routes": {
			"subway": {
				"id": "subway",
				"name": "Goldenrod Underground",
				"name_es": "Subterráneo de Trigal",
				"desc": "Infiltrate the underground tunnels to unmask the fake Director and obtain the Basement Key.",
				"desc_es": "Infiltra los túneles subterráneos para desenmascarar al falso Director y conseguir la llave.",
				"reward_diamonds_first_clear": 10,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Recluta Rocket",
						"trainer_title_es": "Recluta Rocket",
						"trainer_name": "Recluta Rocket",
						"trainer_name_es": "Recluta Rocket",
						"intro": "¡Alto ahí! ¡Los pasadizos bajo Ciudad Trigal pertenecen ahora al Team Rocket! ¡Rattata y Zubat, ataquen!",
						"intro_es": "¡Alto ahí! ¡Los pasadizos bajo Ciudad Trigal pertenecen ahora al Team Rocket! ¡Rattata y Zubat, ataquen!",
						"outro": "¡Maldición, logró pasar la primera compuerta!",
						"outro_es": "¡Maldición, logró pasar la primera compuerta!",
						"team_pokemon_names": ["Rattata", "Zubat"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Científico Rocket",
						"trainer_name": "Científico Mitch",
						"intro": "¡Nuestros experimentos sónicos enloquecerán a los Pokémon! ¡Magnemite y Grimer, ataquen!",
						"outro": "¡Nuestra tecnología de ondas falló!",
						"team_pokemon_names": ["Magnemite", "Grimer"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Ladrón del Túnel",
						"trainer_title_es": "Ladrón del Túnel",
						"trainer_name": "Ladrón Duncan",
						"trainer_name_es": "Ladrón Duncan",
						"intro": "¡Jejeje! ¡Los interruptores del almacén están cerrados bajo llave! ¡Koffing, Ekans y Zubat, a la carga!",
						"intro_es": "¡Jejeje! ¡Los interruptores del almacén están cerrados bajo llave! ¡Koffing, Ekans y Zubat, a la carga!",
						"outro": "¡Argh! ¡Toma el código de las puertas, pero no llegarás al Director!",
						"outro_es": "¡Argh! ¡Toma el código de las puertas, pero no llegarás al Director!",
						"team_pokemon_names": ["Koffing", "Ekans", "Zubat"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Recluta Élite Rocket",
						"trainer_title_es": "Recluta Élite Rocket",
						"trainer_name": "Recluta Élite Rocket",
						"trainer_name_es": "Recluta Élite Rocket",
						"intro": "¡Nadie se acerca a la oficina del falso Director! ¡Raticate y Golbat, acaben con este intruso!",
						"intro_es": "¡Nadie se acerca a la oficina del falso Director! ¡Raticate y Golbat, acaben con este intruso!",
						"outro": "¡Ejecutivo Petrel, el intruso está justo afuera!",
						"outro_es": "¡Ejecutivo Petrel, el intruso está justo afuera!",
						"team_pokemon_names": ["Raticate", "Golbat"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Falso Director",
						"trainer_name": "Ejecutivo Petrel (Disfraz)",
						"intro": "¡Jajaja! ¿Creíste que era el verdadero Director de la Torre? ¡Soy Petrel, el maestro del disfraz!",
						"outro": "¡Toma la Llave del Sótano si te atreves! ¡Mis camaradas te detendrán en la torre!",
						"team_pokemon_names": ["Koffing", "Weezing"]
					}
				]
			},
			"radio_tower": {
				"id": "radio_tower",
				"name": "Radio Tower Broadcast",
				"name_es": "Cima de la Torre Radio",
				"desc": "Ascend the Radio Tower floors and defeat Rocket Executives Petrel and Archer to liberate the broadcast.",
				"desc_es": "Sube a la cima de la Torre Radio y vence a los Ejecutivos Petrel y Archer para cortar la transmisión.",
				"reward_diamonds_first_clear": 10,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Recluta Rocket",
						"trainer_title_es": "Recluta Rocket",
						"trainer_name": "Recluta Rocket",
						"trainer_name_es": "Recluta Rocket",
						"intro": "¡La planta baja de la Torre Radio está bloqueada! ¡Rattata y Zubat, detengan al entrometido!",
						"intro_es": "¡La planta baja de la Torre Radio está bloqueada! ¡Rattata y Zubat, detengan al entrometido!",
						"outro": "¡Subió por las escaleras hacia el segundo piso!",
						"outro_es": "¡Subió por las escaleras hacia el segundo piso!",
						"team_pokemon_names": ["Rattata", "Zubat"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Guardia Rocket",
						"trainer_title_es": "Guardia Rocket",
						"trainer_name": "Guardia Rocket",
						"trainer_name_es": "Guardia Rocket",
						"intro": "¡Nadie interrumpe nuestra transmisión especial! ¡Ekans y Grimer, bloqueen el estudio!",
						"intro_es": "¡Nadie interrumpe nuestra transmisión especial! ¡Ekans y Grimer, bloqueen el estudio!",
						"outro": "¡El estudio de transmisión quedó despejado!",
						"outro_es": "¡El estudio de transmisión quedó despejado!",
						"team_pokemon_names": ["Ekans", "Grimer"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Científico Rocket",
						"trainer_title_es": "Científico Rocket",
						"trainer_name": "Científico Rich",
						"trainer_name_es": "Científico Rich",
						"intro": "¡Estamos amplificando la antena al máximo voltaje! ¡Magnemite y Voltorb, sobrecarga!",
						"intro_es": "¡Estamos amplificando la antena al máximo voltaje! ¡Magnemite y Voltorb, sobrecarga!",
						"outro": "¡Mis circuitos se fundieron! ¡Cuidado con los ejecutivos arriba!",
						"outro_es": "¡Mis circuitos se fundieron! ¡Cuidado con los ejecutivos arriba!",
						"team_pokemon_names": ["Magnemite", "Voltorb"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Ejecutivo Petrel",
						"trainer_name": "Ejecutivo Petrel",
						"intro": "¡No permitiremos que nadie interrumpa nuestra llamada a Giovanni! ¡Houndour y Koffing, elimínenlo!",
						"outro": "¡El jefe Archer en el mirador se encargará de ti!",
						"team_pokemon_names": ["Houndour", "Koffing"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Comandante Archer",
						"trainer_name": "Comandante Archer",
						"intro": "¡Hemos tomado la señal de toda Johto para llamar a nuestro líder Giovanni! ¡El Team Rocket jamás morirá!",
						"outro": "¡Giovanni... te hemos fallado de nuevo! ¡Retirada general!",
						"team_pokemon_names": ["Houndour", "Houndoom"]
					}
				]
			},
			"olivine_gym": {
				"id": "olivine_gym",
				"name": "Olivine City Gym",
				"name_es": "Gimnasio de Ciudad Olivo",
				"desc": "Now that Amphy is saved and the crisis is resolved, challenge Gym Leader Jasmine and her steel titan!",
				"desc_es": "Con Amphy curado y la crisis resuelta, desafía a la Líder Yasmina y a su titán de acero.",
				"reward_diamonds_first_clear": 10,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Aprendiz del Gimnasio",
						"trainer_name": "Marinero Owen",
						"intro": "¡Antes de enfrentar a la Líder Yasmina tendrás que superar nuestra guardia de acero y electricidad!",
						"outro": "¡Tu equipo está listo para enfrentar a Steelix!",
						"team_pokemon_names": ["Magnemite", "Voltorb"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Líder Yasmina",
						"trainer_name": "Líder Yasmina",
						"is_boss": true,
						"badge_name": "Mineral Badge",
						"badge_name_es": "Medalla Mineral",
						"intro": "Gracias por cuidar de Amphy en el faro... Pero en el combate soy la maestra del tipo Acero, duro y brillante. ¡Steelix, adelante!",
						"outro": "Verdaderamente posees un brillo incomparable. Te concedo la Medalla Mineral.",
						"team_pokemon_names": ["Magnemite", "Magnemite", "Steelix"]
					}
				]
			}
		}
	},
	107: {
		"id": 107,
		"region": "Johto",
		"is_branching": true,
		"title": "Episode VII: Glacier Badge (Mahogany Town)",
		"title_es": "Episodio VII: Medalla Glaciar (Caoba)",
		"subtitle": "Raid the secret Rocket Lab alongside Champion Lance and challenge Gym Leader Pryce!",
		"subtitle_es": "¡Asalta la base secreta de Caoba junto a Lance y desafía al Líder Fredo!",
		"reward_diamonds_first_clear": 25,
		"routes": {
			"rocket_hideout": {
				"id": "rocket_hideout",
				"name": "Mahogany Secret Lab (with Lance)",
				"name_es": "Guarida Secreta con Lance",
				"desc": "Infiltrate the subterranean Rocket headquarters with Lance to destroy the wave generator causing the Lake Gyarados rage.",
				"desc_es": "Infiltra la base de Caoba junto al Campeón Lance para destruir el generador que enfurece al Gyarados del Lago.",
				"reward_diamonds_first_clear": 10,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Guardia Rocket",
						"trainer_name": "Guardia Rocket",
						"intro": "¡La contraseña no te servirá de nada! ¡Zubat y Grimer, custodia de perímetro!",
						"outro": "¡Lance y este entrenador rompieron la puerta!",
						"team_pokemon_names": ["Zubat", "Grimer"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Recluta Rocket",
						"trainer_title_es": "Recluta Rocket",
						"trainer_name": "Recluta Rocket",
						"trainer_name_es": "Recluta Rocket",
						"intro": "¡Activaron las alarmas de las estatuas Persian! ¡Rattata y Koffing, cierren el pasillo!",
						"intro_es": "¡Activaron las alarmas de las estatuas Persian! ¡Rattata y Koffing, cierren el pasillo!",
						"outro": "¡No pude detener el avance hacia la sala de máquinas!",
						"outro_es": "¡No pude detener el avance hacia la sala de máquinas!",
						"team_pokemon_names": ["Rattata", "Koffing"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Científico Rocket",
						"trainer_title_es": "Científico Rocket",
						"trainer_name": "Científico Ross",
						"trainer_name_es": "Científico Ross",
						"intro": "¡Nuestras ondas de radio fuerzan la evolución de los Pokémon del Lago! ¡Magnemite, Voltorb y Grimer, defiendan la consola!",
						"intro_es": "¡Nuestras ondas de radio fuerzan la evolución de los Pokémon del Lago! ¡Magnemite, Voltorb y Grimer, defiendan la consola!",
						"outro": "¡El panel de control quedó dañado!",
						"outro_es": "¡El panel de control quedó dañado!",
						"team_pokemon_names": ["Magnemite", "Voltorb", "Grimer"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Comandante Rocket",
						"trainer_title_es": "Comandante Rocket",
						"trainer_name": "Comandante Rocket",
						"trainer_name_es": "Comandante Rocket",
						"intro": "¡No dejaré que tú ni Lance lleguen al generador principal! ¡Golbat y Raticate, ataque total!",
						"intro_es": "¡No dejaré que tú ni Lance lleguen al generador principal! ¡Golbat y Raticate, ataque total!",
						"outro": "¡Ejecutiva Ariana, necesitamos refuerzos inmediatos!",
						"outro_es": "¡Ejecutiva Ariana, necesitamos refuerzos inmediatos!",
						"team_pokemon_names": ["Golbat", "Raticate"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Ejecutiva Ariana",
						"trainer_name": "Ejecutiva Ariana",
						"intro": "¡Nadie apaga nuestro generador de evolución forzada! ¡Prepárense para ser aniquilados!",
						"outro": "¡Malditos sean! ¡El generador está destruido!",
						"team_pokemon_names": ["Ekans", "Weezing"]
					}
				]
			},
			"mahogany_gym": {
				"id": "mahogany_gym",
				"name": "Mahogany Gym (Pryce)",
				"name_es": "Gimnasio Caoba (Fredo)",
				"desc": "Slide through the frozen floor gym and face the veteran master of Ice Pokémon.",
				"desc_es": "Deslízate por el piso congelado y desafía al veterano maestro del Hielo.",
				"reward_diamonds_first_clear": 15,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Esquiadora",
						"trainer_name": "Esquiadora Roxanne",
						"intro": "¡El hielo de Caoba no perdona ningún resbalón! ¡Swinub y Delibird, ventisca!",
						"outro": "¡Qué cálido combate a pesar del frío!",
						"team_pokemon_names": ["Swinub", "Delibird"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Líder Fredo",
						"trainer_name": "Líder Fredo",
						"is_boss": true,
						"badge_name": "Glacier Badge",
						"badge_name_es": "Medalla Glaciar",
						"intro": "He visto pasar décadas entrenando con el frío invernal. Mis Pokémon de hielo son duros como glaciares eternos. ¡Demuestra tu calidez!",
						"outro": "Tu determinación derrite cualquier tempestad. Eres digno de la Medalla Glaciar.",
						"team_pokemon_names": ["Seel", "Dewgong", "Piloswine"]
					}
				]
			}
		}
	},
	108: {
		"id": 108,
		"region": "Johto",
		"is_branching": true,
		"title": "Episode VIII: Rising Badge (Blackthorn City)",
		"title_es": "Episodio VIII: Medalla Dragón (Endrino)",
		"subtitle": "Cross the Ice Path, battle Clair's dragons, and prove your spirit in the Dragon's Den!",
		"subtitle_es": "¡Cruza la Ruta Helada, enfrenta los dragones de Débora y supera la prueba del Santuario Ancestral!",
		"reward_diamonds_first_clear": 35,
		"routes": {
			"ice_path": {
				"id": "ice_path",
				"name": "Ice Path Cavern",
				"name_es": "Caverna de la Ruta Helada",
				"desc": "Solve tricky ice tile slides and face arctic wild Pokémon deep in the mountain pass.",
				"desc_es": "Supera los rompecabezas de hielo resbaladizo y desafía a los Pokémon árticos de la cueva.",
				"reward_diamonds_first_clear": 10,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Montañero",
						"trainer_name": "Montañero Devin",
						"intro": "¡Ten cuidado con los carámbanos! ¡Smoochum y Swinub, viento helado!",
						"outro": "¡Vaya paso firme tienes!",
						"team_pokemon_names": ["Smoochum", "Swinub"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Esquiadora",
						"trainer_title_es": "Esquiadora",
						"trainer_name": "Esquiadora Clara",
						"trainer_name_es": "Esquiadora Clara",
						"intro": "¡Si te deslizas sin rumbo quedarás atrapado en la escarcha! ¡Seel y Swinub, nieve polvo!",
						"intro_es": "¡Si te deslizas sin rumbo quedarás atrapado en la escarcha! ¡Seel y Swinub, nieve polvo!",
						"outro": "¡Qué equilibrio tan envidiable sobre el hielo!",
						"outro_es": "¡Qué equilibrio tan envidiable sobre el hielo!",
						"team_pokemon_names": ["Seel", "Swinub"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Montañero",
						"trainer_title_es": "Montañero",
						"trainer_name": "Montañero Hugo",
						"trainer_name_es": "Montañero Hugo",
						"intro": "¡Las rocas congeladas de este túnel esconden grandes desafíos! ¡Zubat y Delibird, adelante!",
						"intro_es": "¡Las rocas congeladas de este túnel esconden grandes desafíos! ¡Zubat y Delibird, adelante!",
						"outro": "¡Abriste el paso hacia los niveles inferiores!",
						"outro_es": "¡Abriste el paso hacia los niveles inferiores!",
						"team_pokemon_names": ["Zubat", "Delibird"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Explorador Ártico",
						"trainer_title_es": "Explorador Ártico",
						"trainer_name": "Explorador Erik",
						"trainer_name_es": "Explorador Erik",
						"intro": "¡El frío del fondo de la Ruta Helada congela hasta el acero! ¡Golbat y Delibird, ráfaga polar!",
						"intro_es": "¡El frío del fondo de la Ruta Helada congela hasta el acero! ¡Golbat y Delibird, ráfaga polar!",
						"outro": "¡Tu equipo resiste incluso la tormenta más helada!",
						"outro_es": "¡Tu equipo resiste incluso la tormenta más helada!",
						"team_pokemon_names": ["Golbat", "Delibird"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Explorador de Élite",
						"trainer_name": "Entrenador Paul",
						"intro": "Solo los mejores entrenadores llegan a Ciudad Endrino. ¡Sneasel y Seadra, ataque coordinado!",
						"outro": "¡Estás listo para el Gimnasio Dragón!",
						"team_pokemon_names": ["Sneasel", "Seadra"]
					}
				]
			},
			"blackthorn_gym": {
				"id": "blackthorn_gym",
				"name": "Blackthorn City Gym (Clair)",
				"name_es": "Gimnasio de Ciudad Endrino",
				"desc": "Challenge Gym Leader Clair and her fearsome Kingdra over pools of molten lava.",
				"desc_es": "Desafía a la Líder Débora y a su colosal Kingdra sobre ríos de lava ardiente.",
				"reward_diamonds_first_clear": 15,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Domador de Dragones",
						"trainer_name": "Domador Cody",
						"intro": "¡Descendemos del clan de dragones de Lance! ¡Dratini y Horsea, ráfaga de dragón!",
						"outro": "¡Débora no tendrá piedad contigo!",
						"team_pokemon_names": ["Dratini", "Horsea"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Líder Débora",
						"trainer_name": "Líder Débora",
						"is_boss": true,
						"intro": "¡Soy Débora, la mejor maestra de dragones del mundo! Ni siquiera Lance puede vencerme fácilmente. ¡Mi Kingdra te hará añicos!",
						"outro": "¿Perdí yo?! ¡Imposible! ¡No puedo aceptarlo! ¡No te daré ninguna medalla hasta que los Venerables de la Cueva del Dragón te juzguen!",
						"team_pokemon_names": ["Dragonair", "Dragonair", "Kingdra"]
					}
				]
			},
			"dragon_den": {
				"id": "dragon_den",
				"name": "Dragon's Den Shrine",
				"name_es": "Santuario del Dragón (Prueba Ancestral)",
				"desc": "Undergo the trial of the Dragon Clan Elders in the subterranean shrine to claim the Rising Badge.",
				"desc_es": "Ponte a prueba ante los Venerables del Clan Dragón en el santuario para reclamar la Medalla Dragón.",
				"reward_diamonds_first_clear": 10,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Aprendiz del Santuario",
						"trainer_name": "Aprendiz del Clan Dragón",
						"intro": "Solo quienes respetan a los dragones pueden acceder al altar. ¡Dratini y Horsea, pongan a prueba su espíritu!",
						"outro": "Tu vínculo es digno. Avanza por las aguas sagradas.",
						"team_pokemon_names": ["Dratini", "Horsea"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Discípulo del Santuario",
						"trainer_title_es": "Discípulo del Santuario",
						"trainer_name": "Discípulo Darío",
						"trainer_name_es": "Discípulo Darío",
						"intro": "¡Incluso el más humilde Magikarp sueña con remontar la cascada! ¡Magikarp y Dratini, adelante!",
						"intro_es": "¡Incluso el más humilde Magikarp sueña con remontar la cascada! ¡Magikarp y Dratini, adelante!",
						"outro": "Comprendes la paciencia que forja a un verdadero dragón.",
						"outro_es": "Comprendes la paciencia que forja a un verdadero dragón.",
						"team_pokemon_names": ["Magikarp", "Dratini"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Domadragones",
						"trainer_title_es": "Domadragones",
						"trainer_name": "Domadragones Kenji",
						"trainer_name_es": "Domadragones Kenji",
						"intro": "¡Dos crías de dragón unidas en perfecta armonía! ¡Dratini, muestren su fuerza ancestral!",
						"intro_es": "¡Dos crías de dragón unidas en perfecta armonía! ¡Dratini, muestren su fuerza ancestral!",
						"outro": "Tu temple refleja el respeto que exige el Clan Dragón.",
						"outro_es": "Tu temple refleja el respeto que exige el Clan Dragón.",
						"team_pokemon_names": ["Dratini", "Dratini"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Guardiana del Altar",
						"trainer_title_es": "Guardiana del Altar",
						"trainer_name": "Guardiana Elena",
						"trainer_name_es": "Guardiana Elena",
						"intro": "Las corrientes del santuario protegen la entrada al altar mayor. ¡Seadra y Dratini, furia del remolino!",
						"intro_es": "Las corrientes del santuario protegen la entrada al altar mayor. ¡Seadra y Dratini, furia del remolino!",
						"outro": "Las puertas del santuario se abren ante ti. El Venerable te aguarda.",
						"outro_es": "Las puertas del santuario se abren ante ti. El Venerable te aguarda.",
						"team_pokemon_names": ["Seadra", "Dratini"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Venerable del Santuario",
						"trainer_name": "Venerable del Clan Dragón",
						"is_boss": true,
						"badge_name": "Rising Badge",
						"badge_name_es": "Medalla Dragón",
						"intro": "Joven entrenador... Débora se rehúsa a ceder, pero los dragones reconocen la verdad en el corazón. ¡Ponte a prueba ante el Guardián Sagrado!",
						"outro": "¡Tu nobleza y rectitud son dignas de un verdadero Maestro! Débora, entrega la Medalla Dragón de inmediato.",
						"team_pokemon_names": ["Dragonair", "Kingdra"]
					}
				]
			}
		}
	},
	201: {
		"id": 201,
		"region": "Hoenn",
		"title": "Episode I: Stone Badge (Rustboro City)",
		"title_es": "Episodio I: Medalla Piedra (Ciudad Férrica)",
		"subtitle": "Journey through Route 104, Petalburg Woods & challenge Gym Leader Roxanne!",
		"subtitle_es": "¡Cruza la Ruta 104, el Bosque Petalia y desafía a la Líder Petra!",
		"reward_diamonds_first_clear": 15,
		"stages": [
			{
				"stage_num": 1,
				"trainer_title": "Hoenn Youngster",
				"trainer_title_es": "Joven de Hoenn",
				"trainer_name": "Youngster Calvin",
				"trainer_name_es": "Joven Calvin",
				"intro": "I just began my journey across Hoenn! Poochyena and Zigzagoon, Quick Attack!",
				"intro_es": "¡Acabo de empezar mi viaje en Hoenn! ¡Poochyena y Zigzagoon, ataque rápido!",
				"outro": "Incredible strength! Hoenn truly has remarkable trainers.",
				"outro_es": "¡Vaya fuerza! Hoenn tiene entrenadores increíbles.",
				"team_pokemon_names": ["Poochyena", "Zigzagoon"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Bug Catcher",
				"trainer_title_es": "Cazabichos",
				"trainer_name": "Bug Catcher Jose",
				"trainer_name_es": "Cazabichos Jose",
				"intro": "The bugs of Petalburg Woods are fascinating! Wurmple and Silcoon, String Shot!",
				"intro_es": "¡Los bichos del Bosque Petalia son fascinantes! ¡Wurmple y Silcoon, Disparo Demora!",
				"outro": "My silk cocoons couldn't hold you back...",
				"outro_es": "Mis capullos de seda no pudieron contenerte...",
				"team_pokemon_names": ["Wurmple", "Silcoon"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Lass",
				"trainer_title_es": "Chica",
				"trainer_name": "Lass Haley",
				"trainer_name_es": "Chica Haley",
				"intro": "We just graduated from Rustboro's Trainer's School! Taillow and Lotad, show them our strategy!",
				"intro_es": "¡Recién nos graduamos de la Escuela de Entrenadores de Férrica! ¡Taillow y Lotad, a combatir!",
				"outro": "What a textbook victory! You're ready for Rustboro City!",
				"outro_es": "¡Una victoria de manual! ¡Estás listo para Ciudad Férrica!",
				"team_pokemon_names": ["Taillow", "Lotad"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Team Aqua Grunt",
				"trainer_title_es": "Recluta Team Aqua",
				"trainer_name": "Aqua Grunt",
				"trainer_name_es": "Recluta Aqua",
				"intro": "Hand over the Devon Goods if you know what's good for you! Poochyena and Carvanha, bite!",
				"intro_es": "¡Entrégame las piezas Devon si no quieres problemas! ¡Poochyena y Carvanha, muerdan!",
				"outro": "Leader Archie won't be pleased with this failure!",
				"outro_es": "¡El Jefe Archie no estará contento con esto!",
				"team_pokemon_names": ["Poochyena", "Carvanha"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Gym Leader Roxanne",
				"trainer_title_es": "Líder Petra",
				"trainer_name": "Gym Leader Roxanne",
				"trainer_name_es": "Líder Petra",
				"is_boss": true,
				"badge_name": "Stone Badge",
				"badge_name_es": "Medalla Piedra",
				"intro": "I am Roxanne, the Rustboro Gym Leader! I became a Leader so I could apply what I learned at the Pokémon Trainer's School! Aron, Nosepass, rock solid defense!",
				"intro_es": "¡Soy Petra, la Líder de Gimnasio de Ciudad Férrica! ¡Aplico en combate todo lo que aprendí en la Escuela de Entrenadores! ¡Aron, Nosepass, defensa de roca sólida!",
				"outro": "It seems that an education is not enough to secure victory... You are worthy of the Stone Badge!",
				"outro_es": "Parece que la teoría no es suficiente para asegurar la victoria... ¡Eres digno de la Medalla Piedra!",
				"team_pokemon_names": ["Aron", "Nosepass"]
			}
		]
	},
	202: {
		"id": 202,
		"region": "Hoenn",
		"title": "Episode II: Knuckle Badge (Dewford Town)",
		"title_es": "Episodio II: Medalla Puño (Pueblo Azuliza)",
		"subtitle": "Cross the ocean with Mr. Briney, enter Granite Cave & face Gym Leader Brawly!",
		"subtitle_es": "¡Navega junto al Sr. Arenque, explora la Cueva Granito y enfrenta al Líder Marcial!",
		"reward_diamonds_first_clear": 15,
		"stages": [
			{
				"stage_num": 1,
				"trainer_title": "Fisherman",
				"trainer_title_es": "Pescador",
				"trainer_name": "Fisherman Ned",
				"trainer_name_es": "Pescador Ned",
				"intro": "Dewford's coast is brimming with hardy sea life! Corphish and Wingull, show your sea breeze!",
				"intro_es": "¡La costa de Azuliza está llena de vida marina! ¡Corphish y Wingull, muestren su brisa marina!",
				"outro": "Washed right off my boots!",
				"outro_es": "¡Me arrastró la corriente!",
				"team_pokemon_names": ["Corphish", "Wingull"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Sailor",
				"trainer_title_es": "Marinero",
				"trainer_name": "Sailor Huey",
				"trainer_name_es": "Marinero Huey",
				"intro": "I brave turbulent swells day in and out! Wingull and Makuhita, drop anchor!",
				"intro_es": "¡Navego entre olas gigantescas todos los días! ¡Wingull y Makuhita, suelten el ancla!",
				"outro": "Captains never back down... but you caught me in a whirlwind!",
				"outro_es": "Un marinero nunca retrocede... ¡pero me atrapaste en un remolino!",
				"team_pokemon_names": ["Wingull", "Makuhita"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Hiker",
				"trainer_title_es": "Montañero",
				"trainer_name": "Hiker Mike",
				"trainer_name_es": "Montañero Mike",
				"intro": "Granite Cave is pitch-dark, but my sturdy partners never lose their footing! Geodude and Aron, roll out!",
				"intro_es": "¡La Cueva Granito es oscura, pero mis compañeros nunca pierden el equilibrio! ¡Geodude y Aron, adelante!",
				"outro": "Cracked wide open! Good luck in Dewford Gym!",
				"outro_es": "¡Nos agrietaste por completo! ¡Suerte en el Gimnasio Azuliza!",
				"team_pokemon_names": ["Geodude", "Aron"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Black Belt",
				"trainer_title_es": "Karateka",
				"trainer_name": "Black Belt Nob",
				"trainer_name_es": "Karateka Nob",
				"intro": "Feel the crushing momentum of Dewford wave training! Meditite, Makuhita, strike!",
				"intro_es": "¡Siente la fuerza del entrenamiento en las olas de Azuliza! ¡Meditite, Makuhita, golpeen!",
				"outro": "Your stance has no blind spots!",
				"outro_es": "¡Tu guardia no tiene puntos débiles!",
				"team_pokemon_names": ["Meditite", "Makuhita"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Gym Leader Brawly",
				"trainer_title_es": "Líder Marcial",
				"trainer_name": "Gym Leader Brawly",
				"trainer_name_es": "Líder Marcial",
				"is_boss": true,
				"badge_name": "Knuckle Badge",
				"badge_name_es": "Medalla Puño",
				"intro": "I'm Brawly, Dewford's Gym Leader! The raging waves of the ocean tempered my body and soul! Meditite, Makuhita, Hariyama... ride this tidal wave!",
				"intro_es": "¡Soy Marcial, Líder de Azuliza! ¡Las olas embravecidas forjaron mi cuerpo y espíritu! ¡Meditite, Makuhita, Hariyama... monten esta marea!",
				"outro": "Whoa, awesome! You rode against my biggest wave and came out on top! Take the Knuckle Badge!",
				"outro_es": "¡Guau, increíble! ¡Surfeaste contra mi ola más colosal y saliste vencedor! ¡Toma la Medalla Puño!",
				"team_pokemon_names": ["Meditite", "Makuhita", "Hariyama"]
			}
		]
	},
	203: {
		"id": 203,
		"region": "Hoenn",
		"title": "Episode III: Dynamo Badge (Mauville City)",
		"title_es": "Episodio III: Medalla Dinamo (Ciudad Malvalona)",
		"subtitle": "Cycle along Seaside Cycling Road & challenge the electric traps of Gym Leader Wattson!",
		"subtitle_es": "¡Recorre la ciclovía marina y supera las trampas eléctricas del Líder Erico!",
		"reward_diamonds_first_clear": 20,
		"stages": [
			{
				"stage_num": 1,
				"trainer_title": "Guitarist",
				"trainer_title_es": "Guitarrista",
				"trainer_name": "Guitarist Kirk",
				"trainer_name_es": "Guitarrista Kirk",
				"intro": "My electric riffs reverberate through the whole city! Electrike and Plusle, amplify!",
				"intro_es": "¡Mis acordes eléctricos retumban en toda la ciudad! ¡Electrike y Plusle, amplifiquen!",
				"outro": "Unplugged in mid-solo!",
				"outro_es": "¡Me desconectaron en pleno solo!",
				"team_pokemon_names": ["Electrike", "Plusle"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Youngster",
				"trainer_title_es": "Joven",
				"trainer_name": "Youngster Ben",
				"trainer_name_es": "Joven Ben",
				"intro": "Watch out for the static on Route 110! Electrike and Voltorb, spark them up!",
				"intro_es": "¡Cuidado con la estática de la Ruta 110! ¡Electrike y Voltorb, suelten chispas!",
				"outro": "Whoa, totally drained our battery!",
				"outro_es": "¡Guau, nos descargaste por completo!",
				"team_pokemon_names": ["Electrike", "Voltorb"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Triathlete",
				"trainer_title_es": "Triatleta",
				"trainer_name": "Triathlete Dylan",
				"trainer_name_es": "Triatleta Dylan",
				"intro": "I pedal at lightning speeds across Route 110! Electrike and Minun, pedal to the metal!",
				"intro_es": "¡Pedaleo a velocidad relámpago por la Ruta 110! ¡Electrike y Minun, a fondo!",
				"outro": "Blown tire! Your velocity was superior!",
				"outro_es": "¡Pinché rueda! ¡Tu velocidad fue superior!",
				"team_pokemon_names": ["Electrike", "Minun"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Scientist",
				"trainer_title_es": "Científico",
				"trainer_name": "Scientist Ted",
				"trainer_name_es": "Científico Ted",
				"intro": "Wattson's electrical switches channel sheer energy! Plusle and Minun, positive and negative charge!",
				"intro_es": "¡Los interruptores de Erico canalizan pura energía! ¡Plusle y Minun, carga positiva y negativa!",
				"outro": "A short circuit in my calculation!",
				"outro_es": "¡Un cortocircuito en mis cálculos!",
				"team_pokemon_names": ["Plusle", "Minun", "Electrike"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Gym Leader Wattson",
				"trainer_title_es": "Líder Erico",
				"trainer_name": "Gym Leader Wattson",
				"trainer_name_es": "Líder Erico",
				"is_boss": true,
				"badge_name": "Dynamo Badge",
				"badge_name_es": "Medalla Dinamo",
				"intro": "Wahahaha! I'm Wattson, Leader of Mauville Gym! Electric traps, high-voltage laughs... Electrike, Plusle, Manectric! Let's see if you can handle this thunderstorm!",
				"intro_es": "¡Jajajaja! ¡Soy Erico, Líder de Malvalona! Trampas eléctricas y risas de alto voltaje... ¡Electrike, Plusle, Manectric! ¡Veamos si soportas esta tormenta de rayos!",
				"outro": "Wahahaha! Now that was electrifying! My power completely shorted out! Here, take the Dynamo Badge!",
				"outro_es": "¡Jajajaja! ¡Eso sí que fue electrizante! ¡Mi energía se fundió por completo! ¡Toma la Medalla Dinamo!",
				"team_pokemon_names": ["Electrike", "Plusle", "Manectric"]
			}
		]
	},
	204: {
		"id": 204,
		"region": "Hoenn",
		"is_branching": true,
		"title": "Episode IV: Heat Badge (Lavaridge Town)",
		"title_es": "Episodio IV: Medalla Calor (Pueblo Lavacalda)",
		"subtitle": "Ascend Mt. Chimney, thwart Team Magma & challenge Gym Leader Flannery!",
		"subtitle_es": "¡Asciende al Monte Cenizo, detiene al Team Magma y enfrenta a la Líder Candela!",
		"reward_diamonds_first_clear": 25,
		"routes": {
			"jagged_pass": {
				"id": "jagged_pass",
				"name": "Jagged Pass & Mt. Chimney",
				"name_es": "Desfiladero y Monte Cenizo",
				"desc": "Confront Team Magma operatives sabotaging the volcanic crater over boiling magma springs.",
				"desc_es": "Enfrenta a los reclutas del Team Magma que intentan despertar el volcán con el meteorito.",
				"reward_diamonds_first_clear": 10,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Team Magma Grunt",
						"trainer_title_es": "Recluta Team Magma",
						"trainer_name": "Magma Grunt 1",
						"trainer_name_es": "Recluta Magma 1",
						"intro": "We shall expand the landmass to create a better world! Numel and Poochyena, Mud-Slap!",
						"intro_es": "¡Expandiremos la tierra firme para crear un nuevo mundo! ¡Numel y Poochyena, bofetón lodo!",
						"outro": "Curse it, our volcanic heat wasn't enough!",
						"outro_es": "¡Maldición, el calor no fue suficiente!",
						"team_pokemon_names": ["Numel", "Poochyena"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Team Magma Grunt",
						"trainer_title_es": "Recluta Team Magma",
						"trainer_name": "Magma Grunt 2",
						"trainer_name_es": "Recluta Magma 2",
						"intro": "No intruder bypasses the Magma crater perimeter! Baltoy and Mightyena, lock them down!",
						"intro_es": "¡Ningún intruso pasa el perímetro del cráter! ¡Baltoy y Mightyena, aseguren la zona!",
						"outro": "My defense broke down!",
						"outro_es": "¡Mi defensa se desmoronó!",
						"team_pokemon_names": ["Baltoy", "Mightyena"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Magma Specialist",
						"trainer_title_es": "Especialista Magma",
						"trainer_name": "Magma Specialist Ethan",
						"trainer_name_es": "Especialista Magma Ethan",
						"intro": "The volcanic core pulses with magma! Camerupt, Eruption!",
						"intro_es": "¡El núcleo volcánico pulsa con magma ardiente! ¡Camerupt, Estallido!",
						"outro": "Cooled down in an instant!",
						"outro_es": "¡Nos enfriaste al instante!",
						"team_pokemon_names": ["Camerupt"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Magma Admin",
						"trainer_title_es": "Comandante Magma",
						"trainer_name": "Admin Tabitha",
						"trainer_name_es": "Comandante Tabitha",
						"intro": "Hahaha! Leader Maxie's ambition won't be foiled by a wandering trainer! Numel, Camerupt, Mightyena, incinerate their hopes!",
						"intro_es": "¡Jajaja! ¡La ambición del Líder Magno no será frustrada por un novato! ¡Numel, Camerupt, Mightyena, calcinen sus esperanzas!",
						"outro": "Impossible... Team Magma forced into retreat?!",
						"outro_es": "Imposible... ¡¿El Team Magma obligado a replegarse?!",
						"team_pokemon_names": ["Numel", "Camerupt", "Mightyena"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Team Magma Leader",
						"trainer_title_es": "Líder Team Magma",
						"trainer_name": "Leader Maxie",
						"trainer_name_es": "Líder Magno",
						"is_boss": true,
						"intro": "So you have climbed to the caldera. Humanity requires land to flourish! Camerupt, Mightyena, Torkoal, feel the supreme fire of earth!",
						"intro_es": "Conque has subido a la caldera. ¡La humanidad necesita tierra firme para prosperar! ¡Camerupt, Mightyena, Torkoal, sientan el fuego de la tierra!",
						"outro": "Fascinating... We shall withdraw for now, but our vision is far from over!",
						"outro_es": "Fascinante... Nos retiraremos por ahora, ¡pero nuestra visión jamás morirá!",
						"team_pokemon_names": ["Camerupt", "Mightyena", "Torkoal"]
					}
				]
			},
			"lavaridge_gym": {
				"id": "lavaridge_gym",
				"name": "Lavaridge Hot Springs Gym",
				"name_es": "Gimnasio Termal de Lavacalda",
				"desc": "Drop through hot spring steam traps and challenge the passionate Gym Leader Flannery.",
				"desc_es": "Desciende por las trampas de vapor termal y desafía a la apasionada Líder Candela.",
				"reward_diamonds_first_clear": 15,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Kindler",
						"trainer_title_es": "Fogonero",
						"trainer_name": "Kindler Sadie",
						"trainer_name_es": "Fogonera Sadie",
						"intro": "The steam in this gym is boiling hot! Numel and Slugma, turn up the temperature!",
						"intro_es": "¡El vapor de este gimnasio está hirviendo! ¡Numel y Slugma, aumenten la temperatura!",
						"outro": "Phew! Too hot even for me!",
						"outro_es": "¡Uf! ¡Demasiado caliente incluso para mí!",
						"team_pokemon_names": ["Numel", "Slugma"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Kindler",
						"trainer_title_es": "Fogonero",
						"trainer_name": "Kindler Bernie",
						"trainer_name_es": "Fogonero Bernie",
						"intro": "Watch your step in the hot sand! Numel and Camerupt, burn bright!",
						"intro_es": "¡Cuidado con la arena ardiente! ¡Numel y Camerupt, ardan con fuerza!",
						"outro": "Our flames flickered out!",
						"outro_es": "¡Nuestras llamas se extinguieron!",
						"team_pokemon_names": ["Numel", "Camerupt"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Beauty",
						"trainer_title_es": "Bella",
						"trainer_name": "Beauty Cole",
						"trainer_name_es": "Bella Cole",
						"intro": "The relaxing thermal baths only make my Pokémon fiercer! Torkoal and Numel, Flare Blitz!",
						"intro_es": "¡Los baños termales solo hacen a mis Pokémon más fieros! ¡Torkoal y Numel, Envite Ígneo!",
						"outro": "Oh dear, my composure melted away!",
						"outro_es": "¡Vaya, mi calma se evaporó!",
						"team_pokemon_names": ["Torkoal", "Numel"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Gym Leader Flannery",
						"trainer_title_es": "Líder Candela",
						"trainer_name": "Gym Leader Flannery",
						"trainer_name_es": "Líder Candela",
						"is_boss": true,
						"badge_name": "Heat Badge",
						"badge_name_es": "Medalla Calor",
						"intro": "Welcome... Uh, no, wait! Puny trainer, how dare you challenge me, Flannery! Numel, Camerupt, and my scorching Torkoal... Overheat!",
						"intro_es": "¡Bienvenido... eh, espera! ¡Insolente entrenador, cómo te atreves a retar a Candela! ¡Numel, Camerupt y mi ardiente Torkoal... Sofoco!",
						"outro": "Phew... I tried so hard to act intimidating, but you blew my fiery spirit away! You've earned the Heat Badge!",
						"outro_es": "Uf... Intenté actuar ruda, ¡pero apagaste mi fuego con maestría! ¡Te has ganado la Medalla Calor!",
						"team_pokemon_names": ["Numel", "Camerupt", "Torkoal"]
					}
				]
			}
		}
	},
	205: {
		"id": 205,
		"region": "Hoenn",
		"title": "Episode V: Balance Badge (Petalburg City)",
		"title_es": "Episodio V: Medalla Equilibrio (Ciudad Petalia)",
		"subtitle": "Return home to challenge your father, Gym Leader Norman, and his formidable Slaking!",
		"subtitle_es": "¡Regresa a casa para desafiar a tu padre, el Líder Norman, y a su colosal Slaking!",
		"reward_diamonds_first_clear": 25,
		"stages": [
			{
				"stage_num": 1,
				"trainer_title": "Cooltrainer",
				"trainer_title_es": "Entrenador Guay",
				"trainer_name": "Cooltrainer Randall",
				"trainer_name_es": "Entrenador Guay Randall",
				"intro": "This is the Speed Room! Spinda and Slakoth, strike with precision!",
				"intro_es": "¡Esta es la Sala de Velocidad! ¡Spinda y Slakoth, ataquen con precisión!",
				"outro": "Your reflexes were faster than ours!",
				"outro_es": "¡Tus reflejos fueron más rápidos!",
				"team_pokemon_names": ["Spinda", "Slakoth"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Cooltrainer",
				"trainer_title_es": "Entrenador Guay",
				"trainer_name": "Cooltrainer Parker",
				"trainer_name_es": "Entrenador Guay Parker",
				"intro": "Welcome to the Accuracy Room! Zigzagoon and Skitty, never miss a beat!",
				"intro_es": "¡Bienvenido a la Sala de Precisión! ¡Zigzagoon y Skitty, no fallen un solo golpe!",
				"outro": "Sharp focus! Step through to the next room!",
				"outro_es": "¡Qué concentración! ¡Avanza a la siguiente sala!",
				"team_pokemon_names": ["Zigzagoon", "Skitty"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Cooltrainer",
				"trainer_title_es": "Entrenadora Guay",
				"trainer_name": "Cooltrainer Mary",
				"trainer_name_es": "Entrenadora Guay Mary",
				"intro": "This is the Defense Room! Delcatty and Zangoose, protect and counter!",
				"intro_es": "¡Esta es la Sala de Defensa! ¡Delcatty y Zangoose, protejan y contraataquen!",
				"outro": "Our guard couldn't withstand your momentum!",
				"outro_es": "¡Nuestra guardia no resistió tu empuje!",
				"team_pokemon_names": ["Delcatty", "Zangoose"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Ace Trainer",
				"trainer_title_es": "Entrenador Guay",
				"trainer_name": "Ace Trainer Berke",
				"trainer_name_es": "Entrenador Guay Berke",
				"intro": "This is the One-Hit Room! Zangoose and Vigoroth, Slash with all your might!",
				"intro_es": "¡Esta es la Sala del Golpe Crítico! ¡Zangoose y Vigoroth, Cuchillada con todo su poder!",
				"outro": "Norman taught us well, but you are something else!",
				"outro_es": "¡Norman nos entrenó bien, pero tú estás a otro nivel!",
				"team_pokemon_names": ["Zangoose", "Vigoroth"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Gym Leader Norman",
				"trainer_title_es": "Líder Norman",
				"trainer_name": "Gym Leader Norman",
				"trainer_name_es": "Líder Norman",
				"is_boss": true,
				"badge_name": "Balance Badge",
				"badge_name_es": "Medalla Equilibrio",
				"intro": "You've grown so much since leaving Littleroot Town. But as a Gym Leader, I must test your true conviction! Spinda, Vigoroth, and the unstoppable colossus Slaking... Show me your bond!",
				"intro_es": "Has crecido tanto desde que saliste de Villa Raíz. ¡Pero como Líder de Gimnasio, debo medir tu verdadera convicción! Spinda, Vigoroth y el coloso imparable Slaking... ¡Demuéstrame tu lazo!",
				"outro": "Splendid! I have never felt prouder as both a father and a trainer. Take the Balance Badge!",
				"outro_es": "¡Espléndido! Jamás me sentí más orgulloso como padre y como entrenador. ¡Toma la Medalla Equilibrio!",
				"team_pokemon_names": ["Spinda", "Vigoroth", "Slaking"]
			}
		]
	},
	206: {
		"id": 206,
		"region": "Hoenn",
		"is_branching": true,
		"title": "Episode VI: Feather Badge (Fortree City)",
		"title_es": "Episodio VI: Medalla Pluma (Ciudad Arborada)",
		"subtitle": "Uncover hidden Kecleon with the Devon Scope & battle Gym Leader Winona in the treetops!",
		"subtitle_es": "¡Revela a los Kecleon con el Detector Devon y enfrenta a la Líder Alana en las copas de los árboles!",
		"reward_diamonds_first_clear": 30,
		"routes": {
			"weather_institute": {
				"id": "weather_institute",
				"name": "Route 119 & Weather Institute",
				"name_es": "Ruta 119 e Instituto Meteorológico",
				"desc": "Repel Team Aqua infiltrators besieging the meteorological institute amidst torrential squalls.",
				"desc_es": "Repele a los invasores del Team Aqua que asedian el centro de investigación climática.",
				"reward_diamonds_first_clear": 15,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Team Aqua Grunt",
						"trainer_title_es": "Recluta Team Aqua",
						"trainer_name": "Aqua Grunt 1",
						"trainer_name_es": "Recluta Aqua 1",
						"intro": "The weather data is ours! Poochyena and Carvanha, Bite down!",
						"intro_es": "¡Los datos climáticos nos pertenecen! ¡Poochyena y Carvanha, muerdan!",
						"outro": "Our rain front failed!",
						"outro_es": "¡Nuestro frente de lluvia colapsó!",
						"team_pokemon_names": ["Poochyena", "Carvanha"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Aqua Infiltrator",
						"trainer_title_es": "Infiltrado Aqua",
						"trainer_name": "Aqua Infiltrator Luke",
						"trainer_name_es": "Infiltrado Aqua Luke",
						"intro": "The ocean shall claim the lands! Corphish and Mightyena, sweep them away!",
						"intro_es": "¡El océano reclamará la tierra! ¡Corphish y Mightyena, barran con ellos!",
						"outro": "Pushed back against the river!",
						"outro_es": "¡Me empujaron de vuelta al río!",
						"team_pokemon_names": ["Corphish", "Mightyena"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Aqua Admin",
						"trainer_title_es": "Comandante Aqua",
						"trainer_name": "Admin Shelly",
						"trainer_name_es": "Comandante Silvina",
						"intro": "You're meddling where you don't belong! Sharpedo and Mightyena, tear through them with Crunch!",
						"intro_es": "¡Te estás metiendo donde nadie te llamó! ¡Sharpedo y Mightyena, destrócenlos con Triturar!",
						"outro": "Tch... What overwhelming skill! Retreat, fall back!",
						"outro_es": "¡Tch... Qué habilidad abrumadora! ¡Retirada, reagrúpense!",
						"team_pokemon_names": ["Sharpedo", "Mightyena"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Institute Researcher",
						"trainer_title_es": "Investigador del Instituto",
						"trainer_name": "Scientist Ray",
						"trainer_name_es": "Científico Ray",
						"intro": "Thank you for saving us! Let me test the weather adaptability of our Castform in battle!",
						"intro_es": "¡Gracias por rescatarnos! ¡Permíteme probar la adaptación climática de nuestro Castform en combate!",
						"outro": "Remarkable versatility!",
						"outro_es": "¡Una versatilidad admirable!",
						"team_pokemon_names": ["Castform"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Pokémon Ranger",
						"trainer_title_es": "Soldado Forestal",
						"trainer_name": "Ranger Catherine",
						"trainer_name_es": "Ranger Catherine",
						"is_boss": true,
						"intro": "Route 119's dense grass hides wonders! Devon Scope revealed us: Tropius and Kecleon, camouflage strike!",
						"intro_es": "¡La densa hierba de la Ruta 119 esconde maravillas! El Detector nos reveló: ¡Tropius y Kecleon, golpe camuflado!",
						"outro": "You perceive nature itself! Fortree Gym awaits you above the canopy!",
						"outro_es": "¡Percibes la naturaleza con claridad! ¡El Gimnasio Arborada te espera en las alturas!",
						"team_pokemon_names": ["Tropius", "Kecleon"]
					}
				]
			},
			"fortree_gym": {
				"id": "fortree_gym",
				"name": "Fortree Treehouse Gym",
				"name_es": "Gimnasio Arbóreo de Arborada",
				"desc": "Solve revolving turnstile gates suspended in treehouse heights to challenge Gym Leader Winona.",
				"desc_es": "Cruza las puertas giratorias colgantes en las copas arbóreas y desafía a la Líder Alana.",
				"reward_diamonds_first_clear": 15,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Bird Keeper",
						"trainer_title_es": "Ornitólogo",
						"trainer_name": "Bird Keeper Jared",
						"trainer_name_es": "Ornitólogo Jared",
						"intro": "The wind sings high up here! Wingull and Taillow, Wing Attack!",
						"intro_es": "¡El viento canta aquí arriba! ¡Wingull y Taillow, Ataque Ala!",
						"outro": "Our altitude dropped like a stone!",
						"outro_es": "¡Nuestra altura cayó en picada!",
						"team_pokemon_names": ["Wingull", "Taillow"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Picnicker",
						"trainer_title_es": "Dominguera",
						"trainer_name": "Picnicker Ashley",
						"trainer_name_es": "Dominguera Ashley",
						"intro": "Our fluffy cloud wings glide smoothly! Swablu and Pelipper, Water Gun!",
						"intro_es": "¡Nuestras alas de nube planean suaves! ¡Swablu y Pelipper, Pistola Agua!",
						"outro": "Down we go gently!",
						"outro_es": "¡Caímos suavemente!",
						"team_pokemon_names": ["Swablu", "Pelipper"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Camper",
						"trainer_title_es": "Campista",
						"trainer_name": "Camper Flint",
						"trainer_name_es": "Campista Flint",
						"intro": "You must maneuver through the spinning turnstiles! Swellow and Tropius, Gust!",
						"intro_es": "¡Debes superar los molinillos giratorios! ¡Swellow y Tropius, Tornado!",
						"outro": "Pushed right past my turnstile!",
						"outro_es": "¡Pasaste mi compuerta sin frenar!",
						"team_pokemon_names": ["Swellow", "Tropius"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Gym Leader Winona",
						"trainer_title_es": "Líder Alana",
						"trainer_name": "Gym Leader Winona",
						"trainer_name_es": "Líder Alana",
						"is_boss": true,
						"badge_name": "Feather Badge",
						"badge_name_es": "Medalla Pluma",
						"intro": "I am Winona, Leader of Fortree Gym! I have become one with bird Pokémon and have taken to the skies... Swellow, Pelipper, Tropius, Altaria... Behold our graceful aerial dance!",
						"intro_es": "¡Soy Alana, Líder de Arborada! Me he vuelto una con los Pokémon pájaro y he volado por los cielos... Swellow, Pelipper, Tropius, Altaria... ¡Observa nuestra elegante danza aérea!",
						"outro": "Never before have I witnessed a trainer command with such boundless wind. I bestow upon you the Feather Badge!",
						"outro_es": "Jamás vi un entrenador comandar con un viento tan libre. ¡Te otorgo con honor la Medalla Pluma!",
						"team_pokemon_names": ["Swellow", "Pelipper", "Tropius", "Altaria"]
					}
				]
			}
		}
	},
	207: {
		"id": 207,
		"region": "Hoenn",
		"title": "Episode VII: Mind Badge (Mossdeep City)",
		"title_es": "Episodio VII: Medalla Mente (Ciudad Algaria)",
		"subtitle": "Visit the Space Center, delve into Shoal Cave & challenge psychic twins Tate & Liza!",
		"subtitle_es": "¡Visita el Centro Espacial, cruza la Cueva Cardumen y desafía a los gemelos Vito y Leti!",
		"reward_diamonds_first_clear": 30,
		"stages": [
			{
				"stage_num": 1,
				"trainer_title": "Psychic",
				"trainer_title_es": "Médium",
				"trainer_name": "Psychic Preston",
				"trainer_name_es": "Médium Preston",
				"intro": "Telekinesis bends spoons and alters reality! Ralts and Spoink, Confusion!",
				"intro_es": "¡La telequinesis dobla cucharas y altera la realidad! ¡Ralts y Spoink, Confusión!",
				"outro": "My psychic waves were scattered!",
				"outro_es": "¡Mis ondas psíquicas se disiparon!",
				"team_pokemon_names": ["Ralts", "Spoink"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Hex Maniac",
				"trainer_title_es": "Bruja",
				"trainer_name": "Hex Maniac Patricia",
				"trainer_name_es": "Bruja Patricia",
				"intro": "Ghostly spirits whisper of cosmic orbits... Duskull and Shuppet, Night Shade!",
				"intro_es": "¡Espíritus fantasmales susurran órbitas cósmicas... Duskull y Shuppet, Tinieblas!",
				"outro": "The celestial alignment faded!",
				"outro_es": "¡La alineación cósmica se apagó!",
				"team_pokemon_names": ["Duskull", "Shuppet"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Psychic",
				"trainer_title_es": "Médium",
				"trainer_name": "Psychic Maura",
				"trainer_name_es": "Médium Maura",
				"intro": "The Space Center's orbit charts guide our telepathy! Spoink and Baltoy, synchronize!",
				"intro_es": "¡Las cartas orbitales del Centro Espacial guían nuestra telepatía! ¡Spoink y Baltoy, sincronicen!",
				"outro": "Our mental resonance broke apart!",
				"outro_es": "¡Nuestra resonancia mental se rompió!",
				"team_pokemon_names": ["Spoink", "Baltoy"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Psychic",
				"trainer_title_es": "Médium",
				"trainer_name": "Psychic Blake",
				"trainer_name_es": "Médium Blake",
				"intro": "Floating stones reveal ancient secrets! Baltoy and Claydol, Psybeam!",
				"intro_es": "¡Las piedras flotantes revelan secretos ancestrales! ¡Baltoy y Claydol, Psicorrayo!",
				"outro": "Our levitation lost equilibrium!",
				"outro_es": "¡Nuestra levitación perdió el equilibrio!",
				"team_pokemon_names": ["Baltoy", "Claydol"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Tate & Liza",
				"trainer_title_es": "Vito y Leti",
				"trainer_name": "Tate & Liza",
				"trainer_name_es": "Vito y Leti",
				"is_boss": true,
				"badge_name": "Mind Badge",
				"badge_name_es": "Medalla Mente",
				"intro": "Our minds communicate in telepathic harmony! Sun and Moon, light and gravity... Solrock, Lunatone, Claydol... Twin psychic pulse!",
				"intro_es": "¡Nuestras mentes están conectadas en una sola sincronía perfecta! Sol y Luna, luz y gravedad... ¡Solrock, Lunatone, Claydol... telequinesis combinada!",
				"outro": "Our telepathic link... It couldn't overcome the power of your teamwork! Take the Mind Badge!",
				"outro_es": "Nuestro enlace telepático... ¡No pudo superar el poder de tu equipo! ¡Tomen la Medalla Mente!",
				"team_pokemon_names": ["Lunatone", "Solrock", "Claydol"]
			}
		]
	},
	208: {
		"id": 208,
		"region": "Hoenn",
		"is_branching": true,
		"title": "Episode VIII: Rain Badge & Primal Awakening (Sootopolis City)",
		"title_es": "Episodio VIII: Medalla Lluvia y el Despertar Primigenio (Arrecípolis)",
		"subtitle": "Halt the cataclysm inside the Cave of Origin and conquer the final Gym of Hoenn!",
		"subtitle_es": "¡Detén el cataclismo ancestral en la Cueva del Origen y conquista el último Gimnasio de Hoenn!",
		"reward_diamonds_first_clear": 40,
		"routes": {
			"cave_of_origin": {
				"id": "cave_of_origin",
				"name": "Cave of Origin: Primal Crisis",
				"name_es": "Cueva del Origen: Crisis Primigenia",
				"desc": "Dive into the subterranean caldera where ancient weather legends clash in raging cataclysm.",
				"desc_es": "Desciende a la caldera donde los titanes del clima desatan un choque cataclísmico.",
				"reward_diamonds_first_clear": 20,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Magma Infiltrator",
						"trainer_title_es": "Infiltrado Magma",
						"trainer_name": "Magma Infiltrator Vance",
						"trainer_name_es": "Infiltrado Magma Vance",
						"intro": "The ground splits beneath our boots! Numel and Poochyena, hold off the intruder!",
						"intro_es": "¡La tierra se quiebra a nuestro paso! ¡Numel y Poochyena, detengan al intruso!",
						"outro": "The tremors overwhelmed us!",
						"outro_es": "¡Los temblores nos superaron!",
						"team_pokemon_names": ["Numel", "Poochyena"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Aqua Infiltrator",
						"trainer_title_es": "Infiltrado Aqua",
						"trainer_name": "Aqua Infiltrator Boris",
						"trainer_name_es": "Infiltrado Aqua Boris",
						"intro": "Torrential waters flood the cavern! Carvanha and Crawdaunt, Crabhammer!",
						"intro_es": "¡Las aguas torrenciales inundan la caverna! ¡Carvanha y Crawdaunt, Martillazo!",
						"outro": "Swept away by the counter-wave!",
						"outro_es": "¡Barridos por la contramarea!",
						"team_pokemon_names": ["Carvanha", "Crawdaunt"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Magma Leader Maxie",
						"trainer_title_es": "Líder Magno",
						"trainer_name": "Leader Maxie",
						"trainer_name_es": "Líder Magno",
						"intro": "The Blue Orb has awakened the Continent Titan! Camerupt and Mightyena, clear our path!",
						"intro_es": "¡La Esfera Azul despertó al Titán de los Continentes! ¡Camerupt y Mightyena, despejen el camino!",
						"outro": "The power of Groudon is beyond my control...",
						"outro_es": "El poder de Groudon está fuera de mi control...",
						"team_pokemon_names": ["Camerupt", "Mightyena"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Aqua Leader Archie",
						"trainer_title_es": "Líder Aquiles",
						"trainer_name": "Leader Archie",
						"trainer_name_es": "Líder Aquiles",
						"intro": "The Red Orb commands the oceans! Sharpedo and Walrein, drown all opposition in the abyss!",
						"intro_es": "¡La Esfera Roja comanda los océanos! ¡Sharpedo y Walrein, hundan toda oposición en el abismo!",
						"outro": "Kyogre's storm threatens everything... What have we done?!",
						"outro_es": "La tormenta de Kyogre lo destruirá todo... ¡¿Qué hemos hecho?!",
						"team_pokemon_names": ["Sharpedo", "Walrein"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Primal Titans",
						"trainer_title_es": "Titanes Primigenios",
						"trainer_name": "Primal Titans Clash",
						"trainer_name_es": "Choque Primigenio",
						"is_boss": true,
						"intro": "Drought and Deluge collide in catastrophic fury! Groudon and Kyogre, unleash the prehistoric cataclysm!",
						"intro_es": "¡Sequía y Diluvio colisionan en furia catastrófica! ¡Groudon y Kyogre, desaten el cataclismo prehistórico!",
						"outro": "A celestial roar from the ozone layer calms the sea and sun! The crisis is averted!",
						"outro_es": "¡Un rugido celestial desde la capa de ozono calma el mar y el sol! ¡La crisis fue contenida!",
						"team_pokemon_names": ["Groudon", "Kyogre"]
					}
				]
			},
			"sky_pillar": {
				"id": "sky_pillar",
				"name": "Sky Pillar: Dragon Ascent",
				"name_es": "Pilar Celeste: Ascenso del Dragón",
				"desc": "Climb through the crumbly, cracked floors of the ancient monolith to awaken the ozone dragon Rayquaza.",
				"desc_es": "Escala los pisos agrietados del antiguo monolito para despertar al dragón del ozono Rayquaza.",
				"reward_diamonds_first_clear": 20,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Dragon Tamer",
						"trainer_title_es": "Domadragones",
						"trainer_name": "Dragon Tamer Nicolas",
						"trainer_name_es": "Domadragones Nicolas",
						"intro": "Only worthy trainers can ascend the sacred pillar! Swablu and Bagon, Dragon Breath!",
						"intro_es": "¡Solo los elegidos pueden subir al pilar sagrado! ¡Swablu y Bagon, Dragoaliento!",
						"outro": "Your dragon spirit shines brighter than mine!",
						"outro_es": "¡Tu espíritu dragón brilla más que el mío!",
						"team_pokemon_names": ["Swablu", "Bagon"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Dragon Tamer",
						"trainer_title_es": "Domadragones",
						"trainer_name": "Dragon Tamer Aaron",
						"trainer_name_es": "Domadragones Aaron",
						"intro": "The wind grows harsher with each floor! Shelgon and Vibrava, Dragon Pulse!",
						"intro_es": "¡El viento ruge más fuerte en cada piso! ¡Shelgon y Vibrava, Pulso Dragón!",
						"outro": "Blown off course by your ferocity!",
						"outro_es": "¡Desviados por tu feroz ataque!",
						"team_pokemon_names": ["Shelgon", "Vibrava"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Dragon Master",
						"trainer_title_es": "Maestro Dragón",
						"trainer_name": "Veteran Grant",
						"trainer_name_es": "Veterano Grant",
						"intro": "We have guarded the Sky Pillar for generations! Flygon and Altaria, Dragon Dance!",
						"intro_es": "¡Custodiamos el Pilar Celeste desde hace generaciones! ¡Flygon y Altaria, Danza Dragón!",
						"outro": "Our aerial defense was breached!",
						"outro_es": "¡Nuestra defensa aérea fue quebrada!",
						"team_pokemon_names": ["Flygon", "Altaria"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Sky Pillar Guardian",
						"trainer_title_es": "Guardián del Pilar",
						"trainer_name": "Elder of Sky Pillar",
						"trainer_name_es": "Anciano del Pilar",
						"intro": "Above these clouds rests the protector of Hoenn! Altaria and Salamence, test this challenger!",
						"intro_es": "¡Sobre estas nubes reposa el protector de Hoenn! ¡Altaria y Salamence, prueben su temple!",
						"outro": "The skies part before you. Gaze upon the apex of the sky!",
						"outro_es": "Los cielos se abren ante ti. ¡Contempla la cúspide del firmamento!",
						"team_pokemon_names": ["Altaria", "Salamence"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Dragon Apex",
						"trainer_title_es": "Ápice del Cielo",
						"trainer_name": "Rayquaza",
						"trainer_name_es": "Rayquaza",
						"is_boss": true,
						"intro": "A draconic roar shakes the ozone layer! Rayquaza descends with blinding emerald velocity! Dragon Ascent!",
						"intro_es": "¡Un rugido dragón sacude la atmósfera! ¡Rayquaza desciende a velocidad esmeralda cegadora! ¡Ascenso Draco!",
						"outro": "The emerald dragon yields to your heroic bond and blesses your journey across Hoenn!",
						"outro_es": "¡El dragón esmeralda reconoce tu lazo heroico y bendice tu travesía por Hoenn!",
						"team_pokemon_names": ["Rayquaza"]
					}
				]
			},
			"sootopolis_gym": {
				"id": "sootopolis_gym",
				"name": "Sootopolis Water Gym",
				"name_es": "Gimnasio Acuático de Arrecípolis",
				"desc": "Cross the treacherous thin ice tiles to face the artistic aquatic master, Gym Leader Wallace.",
				"desc_es": "Atraviesa el suelo de hielo quebradizo y desafía al maestro acuático de la elegancia, el Líder Plubio.",
				"reward_diamonds_first_clear": 25,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Swimmer",
						"trainer_title_es": "Nadador",
						"trainer_name": "Swimmer Tony",
						"trainer_name_es": "Nadador Tony",
						"intro": "The pure waters of Sootopolis are pristine! Luvdisc and Corphish, Bubble Beam!",
						"intro_es": "¡Las aguas de Arrecípolis son las más cristalinas! ¡Luvdisc y Corphish, Rayo Burbuja!",
						"outro": "Washed right back to shore!",
						"outro_es": "¡Me devolvieron a la orilla!",
						"team_pokemon_names": ["Luvdisc", "Corphish"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Beauty",
						"trainer_title_es": "Bella",
						"trainer_name": "Beauty Connie",
						"trainer_name_es": "Bella Connie",
						"intro": "Graceful ice and shell defense! Clamperl and Sealeo, Aurora Beam!",
						"intro_es": "¡Elegancia en hielo y concha! ¡Clamperl y Sealeo, Rayo Aurora!",
						"outro": "Our slippery steps gave out!",
						"outro_es": "¡Nos resbalamos en el hielo!",
						"team_pokemon_names": ["Clamperl", "Sealeo"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Swimmer",
						"trainer_title_es": "Nadadora",
						"trainer_name": "Swimmer Grace",
						"trainer_name_es": "Nadadora Grace",
						"intro": "The deep crater pool holds giants! Wailmer and Whiscash, Water Pulse!",
						"intro_es": "¡El cráter acuático alberga gigantes! ¡Wailmer y Whiscash, Hidropulso!",
						"outro": "A spectacular counter-current!",
						"outro_es": "¡Una contracorriente espectacular!",
						"team_pokemon_names": ["Wailmer", "Whiscash"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Gym Leader Wallace",
						"trainer_title_es": "Líder Plubio",
						"trainer_name": "Gym Leader Wallace",
						"trainer_name_es": "Líder Plubio",
						"is_boss": true,
						"badge_name": "Rain Badge",
						"badge_name_es": "Medalla Lluvia",
						"intro": "Welcome to the most magnificent aquatic stage in Hoenn! The beauty, power, and grace of water will flow as one. Luvdisc, Whiscash, Sealeo, Milotic... Rain Dance!",
						"intro_es": "¡Bienvenido al escenario acuático más sublime de Hoenn! La elegancia y el poder del agua fluirán en perfecta armonía. Luvdisc, Whiscash, Sealeo, Milotic... ¡Danza Lluvia!",
						"outro": "Truly breathtaking! The elegance of your battle choreography has left me spellbound. Take the Rain Badge, the crown jewel of Hoenn!",
						"outro_es": "¡Verdaderamente deslumbrante! La elegancia de tu combate me ha cautivado. ¡Toma la Medalla Lluvia, la joya definitiva de Hoenn!",
						"team_pokemon_names": ["Luvdisc", "Whiscash", "Sealeo", "Milotic"]
					}
				]
			}
		}
	},
	301: {
		"id": 301,
		"region": "Sinnoh",
		"title": "Episode I: Coal Badge (Oreburgh City)",
		"title_es": "Episodio I: Medalla Lenteja (Ciudad Pirita)",
		"subtitle": "Pass through Oreburgh Gate, delve into the coal mine and face Gym Leader Roark!",
		"subtitle_es": "¡Cruza la Puerta Pirita, adéntrate en la mina de carbón y enfrenta al Líder Roco!",
		"reward_diamonds_first_clear": 15,
		"stages": [
			{
				"stage_num": 1,
				"trainer_title": "Youngster",
				"trainer_title_es": "Joven",
				"trainer_name": "Youngster Tristan",
				"trainer_name_es": "Joven Tristan",
				"intro": "Sinnoh's coal country is tough! Bidoof and Starly, Tackle!",
				"intro_es": "¡La región minera de Sinnoh es dura! ¡Bidoof y Starly, Placaje!",
				"outro": "You chipped away our defense!",
				"outro_es": "¡Derrumbaste nuestra defensa!",
				"team_pokemon_names": ["Bidoof", "Starly"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Camper",
				"trainer_title_es": "Campista",
				"trainer_name": "Camper Curtis",
				"trainer_name_es": "Campista Curtis",
				"intro": "Oreburgh Gate is our favorite training tunnel! Shinx and Geodude, move out!",
				"intro_es": "¡La Puerta Pirita es nuestro túnel favorito de entrenamiento! ¡Shinx y Geodude, adelante!",
				"outro": "You breezed right through the tunnel!",
				"outro_es": "¡Atravesaste el túnel sin despeinarte!",
				"team_pokemon_names": ["Shinx", "Geodude"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Worker",
				"trainer_title_es": "Operario",
				"trainer_name": "Worker Colin",
				"trainer_name_es": "Operario Colin",
				"intro": "My shovel excavates ancient relics! Bonsly and Bronzor, Rock Throw!",
				"intro_es": "¡Mi pala excava fósiles antiguos! ¡Bonsly y Bronzor, Lanzarrocas!",
				"outro": "Our bedrock crumbled!",
				"outro_es": "¡Nuestra roca madre se fracturó!",
				"team_pokemon_names": ["Bonsly", "Bronzor"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Hiker",
				"trainer_title_es": "Montañero",
				"trainer_name": "Hiker Kevin",
				"trainer_name_es": "Montañero Kevin",
				"intro": "The Oreburgh Gym tests true grit! Shieldon and Bonsly, Iron Defense!",
				"intro_es": "¡El Gimnasio Pirita pone a prueba tu temple! ¡Shieldon y Bonsly, Defensa Férrea!",
				"outro": "Punctured right through our shield!",
				"outro_es": "¡Atravesaste nuestro escudo!",
				"team_pokemon_names": ["Shieldon", "Bonsly"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Gym Leader Roark",
				"trainer_title_es": "Líder Roco",
				"trainer_name": "Gym Leader Roark",
				"trainer_name_es": "Líder Roco",
				"is_boss": true,
				"badge_name": "Coal Badge",
				"badge_name_es": "Medalla Lenteja",
				"intro": "I am Roark, the Oreburgh Gym Leader and supervisor of the coal mine! Feel the crushing impact of prehistoric stone! Bonsly, Shieldon, Cranidos... Headbutt!",
				"intro_es": "¡Soy Roco, el Líder de Ciudad Pirita y supervisor de la mina! ¡Siente el impacto demoledor de la piedra prehistórica! Bonsly, Shieldon, Cranidos... ¡Cabezazo!",
				"outro": "W-what power! My fossil team couldn't break your line... You've truly earned the Coal Badge!",
				"outro_es": "¡Q-qué poder! Mi equipo fósil no pudo romper tu formación... ¡Te has ganado con creces la Medalla Lenteja!",
				"team_pokemon_names": ["Bonsly", "Shieldon", "Cranidos"]
			}
		]
	},
	302: {
		"id": 302,
		"region": "Sinnoh",
		"title": "Episode II: Forest Badge (Eterna City)",
		"title_es": "Episodio II: Medalla Bosque (Ciudad Vetusta)",
		"subtitle": "Navigate Eterna Forest and solve the clockwork maze to challenge Gym Leader Gardenia!",
		"subtitle_es": "¡Atraviesa el Bosque Vetusto y el laberinto floral para desafiar a la Líder Gardenia!",
		"reward_diamonds_first_clear": 15,
		"stages": [
			{
				"stage_num": 1,
				"trainer_title": "Lass",
				"trainer_title_es": "Chica",
				"trainer_name": "Lass Caroline",
				"trainer_name_es": "Chica Caroline",
				"intro": "The flowers in Eterna bloom with fragrant power! Cherubi and Budew, Mega Drain!",
				"intro_es": "¡Las flores de Vetusta florecen con vigor! ¡Cherubi y Budew, Megaagotar!",
				"outro": "Our petals wilted!",
				"outro_es": "¡Nuestros pétalos se marchitaron!",
				"team_pokemon_names": ["Cherubi", "Budew"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Bug Catcher",
				"trainer_title_es": "Cazabichos",
				"trainer_name": "Bug Catcher Jack",
				"trainer_name_es": "Cazabichos Jack",
				"intro": "Eterna Forest hides nimble woodland bugs! Wurmple and Burmy, ambush from the leaves!",
				"intro_es": "¡El Bosque Vetusto oculta bichos muy ágiles! ¡Wurmple y Burmy, emboscada entre las hojas!",
				"outro": "Our forest camouflage didn't fool you!",
				"outro_es": "¡Nuestro camuflaje del bosque no te engañó!",
				"team_pokemon_names": ["Wurmple", "Burmy"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Aroma Lady",
				"trainer_title_es": "Señorita Aroma",
				"trainer_name": "Aroma Lady Angela",
				"trainer_name_es": "Señorita Aroma Angela",
				"intro": "Bask in the natural photosynthesis of Sinnoh! Turtwig and Cherubi, Razor Leaf!",
				"intro_es": "¡Siente la fotosíntesis pura de Sinnoh! ¡Turtwig y Cherubi, Hoja Afilada!",
				"outro": "Your tactics blossomed brighter than ours!",
				"outro_es": "¡Tus tácticas florecieron con más fuerza!",
				"team_pokemon_names": ["Turtwig", "Cherubi"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Beauty",
				"trainer_title_es": "Bella",
				"trainer_name": "Beauty Lindsay",
				"trainer_name_es": "Bella Lindsay",
				"intro": "Follow the clock hand maze between the flowerbeds! Combee and Cherrim, Sweet Scent!",
				"intro_es": "¡Sigue las manecillas del reloj entre los canteros! ¡Combee y Cherrim, Dulce Aroma!",
				"outro": "You navigated straight to the center!",
				"outro_es": "¡Llegaste directo al corazón del jardín!",
				"team_pokemon_names": ["Combee", "Cherrim"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Gym Leader Gardenia",
				"trainer_title_es": "Líder Gardenia",
				"trainer_name": "Gym Leader Gardenia",
				"trainer_name_es": "Líder Gardenia",
				"is_boss": true,
				"badge_name": "Forest Badge",
				"badge_name_es": "Medalla Bosque",
				"intro": "I am Gardenia, Master of Grass-type Pokémon! You won't leave me waiting, will you? Cherubi, Turtwig, Roserade... Whip up a storm with Grass Knot!",
				"intro_es": "¡Soy Gardenia, la maestra de los Pokémon tipo Planta! No me harás esperar, ¿verdad? Cherubi, Turtwig, Roserade... ¡Desaten una tormenta con Hierba Lazo!",
				"outro": "Amazing... Your battling style is in full, radiant bloom! Take the Forest Badge!",
				"outro_es": "Increíble... ¡Tu estilo de combate está en pleno florecimiento! ¡Toma la Medalla Bosque!",
				"team_pokemon_names": ["Cherubi", "Turtwig", "Roserade"]
			}
		]
	},
	303: {
		"id": 303,
		"region": "Sinnoh",
		"title": "Episode III: Cobble Badge (Veilstone City)",
		"title_es": "Episodio III: Medalla Adoquín (Ciudad Rocavelo)",
		"subtitle": "Pass Route 214 and challenge the barefoot martial artist, Gym Leader Maylene!",
		"subtitle_es": "¡Avanza por la Ruta 214 y desafía a la artista marcial descalza, la Líder Brega!",
		"reward_diamonds_first_clear": 20,
		"stages": [
			{
				"stage_num": 1,
				"trainer_title": "Black Belt",
				"trainer_title_es": "Karateka",
				"trainer_name": "Black Belt Rafael",
				"trainer_name_es": "Karateka Rafael",
				"intro": "We condition our fists against Veilstone's meteorites! Croagunk and Starly, Low Kick!",
				"intro_es": "¡Endurecemos los puños contra los meteoritos de Rocavelo! ¡Croagunk y Starly, Patada Baja!",
				"outro": "You broke through my low guard!",
				"outro_es": "¡Superaste mi guardia baja!",
				"team_pokemon_names": ["Croagunk", "Starly"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Black Belt",
				"trainer_title_es": "Karateka",
				"trainer_name": "Black Belt Jeffery",
				"trainer_name_es": "Karateka Jeffery",
				"intro": "Route 214 is our daily sparring ground! Machop and Meditite, Karate Chop!",
				"intro_es": "¡La Ruta 214 es nuestro campo diario de entrenamiento! ¡Machop y Meditite, Golpe Kárate!",
				"outro": "What a crisp counterattack!",
				"outro_es": "¡Qué contraataque tan limpio!",
				"team_pokemon_names": ["Machop", "Meditite"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Black Belt",
				"trainer_title_es": "Karateka",
				"trainer_name": "Black Belt Colby",
				"trainer_name_es": "Karateka Colby",
				"intro": "Push through the sliding punching bags! Riolu and Monferno, Mach Punch!",
				"intro_es": "¡Abre paso entre los sacos de boxeo colgantes! ¡Riolu y Monferno, Ultrapuño!",
				"outro": "Knocked off balance completely!",
				"outro_es": "¡Perdí el equilibrio por completo!",
				"team_pokemon_names": ["Riolu", "Monferno"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Black Belt",
				"trainer_title_es": "Karateka",
				"trainer_name": "Black Belt Darren",
				"trainer_name_es": "Karateka Darren",
				"intro": "Maylene's discipline inspires us all! Croagunk and Riolu, Force Palm!",
				"intro_es": "¡La disciplina de Brega nos inspira a todos! ¡Croagunk y Riolu, Palmeo!",
				"outro": "Your spirit is pure steel!",
				"outro_es": "¡Tu espíritu es puro acero!",
				"team_pokemon_names": ["Croagunk", "Riolu"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Gym Leader Maylene",
				"trainer_title_es": "Líder Brega",
				"trainer_name": "Gym Leader Maylene",
				"trainer_name_es": "Líder Brega",
				"is_boss": true,
				"badge_name": "Cobble Badge",
				"badge_name_es": "Medalla Adoquín",
				"intro": "I'm Maylene! I don't know what it means to be truly strong yet, but I battle with everything I have! Monferno, Croagunk, Lucario... Aura Sphere!",
				"intro_es": "¡Soy Brega! Aún no sé con certeza qué significa ser fuerte, ¡pero combato con todo mi ser! Monferno, Croagunk, Lucario... ¡Esfera Aural!",
				"outro": "I understand now... True strength comes from heart and harmony. You have earned the Cobble Badge!",
				"outro_es": "Ahora lo entiendo... La verdadera fuerza viene del corazón y la armonía. ¡Te has ganado la Medalla Adoquín!",
				"team_pokemon_names": ["Monferno", "Croagunk", "Lucario"]
			}
		]
	},
	304: {
		"id": 304,
		"region": "Sinnoh",
		"is_branching": true,
		"title": "Episode IV: Fen Badge & the Great Marsh (Pastoria City)",
		"title_es": "Episodio IV: Medalla Ciénaga y el Gran Pantanal (Ciudad Pradera)",
		"subtitle": "Search the Great Marsh wetland safari or dive straight into Gym Leader Crasher Wake's deluge!",
		"subtitle_es": "¡Explora el safari del Gran Pantanal o sumérgete en el diluvio del Líder Mananti!",
		"reward_diamonds_first_clear": 25,
		"routes": {
			"great_marsh": {
				"id": "great_marsh",
				"name": "The Great Marsh Safari",
				"name_es": "Safari del Gran Pantanal",
				"desc": "Track wild marsh dwellers through mud puddles and thwart a Team Galactic operative hiding in the wetlands.",
				"desc_es": "Rastrea fauna pantanosa entre el lodo y captura a un fugitivo del Team Galactic.",
				"reward_diamonds_first_clear": 10,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Pokémon Ranger",
						"trainer_title_es": "Soldado Forestal",
						"trainer_name": "Ranger Taylor",
						"trainer_name_es": "Ranger Taylor",
						"intro": "Step carefully, the mud will pull your boots right down! Carnivine and Budew, Vine Whip!",
						"intro_es": "¡Cuidado al pisar, el lodo te atrapará las botas! ¡Carnivine y Budew, Látigo Cepa!",
						"outro": "You navigated the swamp like a native!",
						"outro_es": "¡Cruzaste el pantano como un experto!",
						"team_pokemon_names": ["Carnivine", "Budew"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Poké Fan",
						"trainer_title_es": "Poké Fan",
						"trainer_name": "Poké Fan Beverly",
						"trainer_name_es": "Poké Fan Beverly",
						"intro": "Aren't marsh Pokémon cute when they splash? Shellos and Buizel, Water Gun!",
						"intro_es": "¡Los Pokémon de ciénaga son adorables cuando chapotean! ¡Shellos y Buizel, Pistola Agua!",
						"outro": "Oh! Splashed right out!",
						"outro_es": "¡Nos salpicaron con fuerza!",
						"team_pokemon_names": ["Shellos", "Buizel"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Safari Patrol",
						"trainer_title_es": "Patrulla Safari",
						"trainer_name": "Patrol Officer Dan",
						"trainer_name_es": "Oficial de Patrulla Dan",
						"intro": "The dam builders keep the water levels steady! Bidoof and Bibarel, Hyper Fang!",
						"intro_es": "¡Nuestros constructores de presas vigilan el caudal! ¡Bidoof y Bibarel, Hipercolmillo!",
						"outro": "Our beaver barrier was bypassed!",
						"outro_es": "¡Superaste nuestra barrera de presas!",
						"team_pokemon_names": ["Bidoof", "Bibarel"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Galactic Grunt",
						"trainer_title_es": "Recluta Galaxia",
						"trainer_name": "Galactic Grunt",
						"trainer_name_es": "Recluta Galaxia",
						"intro": "Hehehe! Why are you chasing me into the marsh?! Croagunk and Stunky, Sludge Bomb!",
						"intro_es": "¡Jajaja! ¡¿Por qué me persigues hasta el pantano?! ¡Croagunk y Stunky, Bomba Lodo!",
						"outro": "Curse it! Galactic bombs don't detonate in wet mud!",
						"outro_es": "¡Maldición! ¡La bomba no explotó en el lodo!",
						"team_pokemon_names": ["Croagunk", "Stunky"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Galactic Executive",
						"trainer_title_es": "Ejecutivo Galaxia",
						"trainer_name": "Galactic Operative",
						"trainer_name_es": "Agente Galaxia",
						"is_boss": true,
						"intro": "You caught up to us... but Commander Saturn's orders are absolute! Carnivine, Skuntank, Toxicroak, exterminate!",
						"intro_es": "Nos alcanzaste... ¡pero las órdenes del Comandante Saturno son absolutas! ¡Carnivine, Skuntank, Toxicroak, exterminio!",
						"outro": "The bomb detonator was lost in the swamp... We must retreat to Veilstone HQ!",
						"outro_es": "¡El detonador se perdió en el fango... Debemos volver al Cuartel de Rocavelo!",
						"team_pokemon_names": ["Carnivine", "Skuntank", "Toxicroak"]
					}
				]
			},
			"pastoria_gym": {
				"id": "pastoria_gym",
				"name": "Pastoria Water Gym",
				"name_es": "Gimnasio Acuático de Pradera",
				"desc": "Raise and lower aquatic drain switches to reach the tidal masked wrestler, Gym Leader Crasher Wake.",
				"desc_es": "Ajusta las compuertas para regular el agua y retar al luchador acuático, el Líder Mananti.",
				"reward_diamonds_first_clear": 15,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Sailor",
						"trainer_title_es": "Marinero",
						"trainer_name": "Sailor Damian",
						"trainer_name_es": "Marinero Damian",
						"intro": "Watch the water level rise! Buizel and Shellos, Aqua Jet!",
						"intro_es": "¡Mira cómo sube el agua con los botones! ¡Buizel y Shellos, Acua Jet!",
						"outro": "I was washed away!",
						"outro_es": "¡Fui arrastrado por la corriente!",
						"team_pokemon_names": ["Buizel", "Shellos"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Tuber",
						"trainer_title_es": "Playero",
						"trainer_name": "Tuber Jacky",
						"trainer_name_es": "Playero Jacky",
						"intro": "Floating inner tubes keep me safe! Shellos and Gastrodon, Mud Bomb!",
						"intro_es": "¡Mi flotador me mantiene a salvo! ¡Shellos y Gastrodon, Bomba Fango!",
						"outro": "My inner tube popped!",
						"outro_es": "¡Se me pinchó el flotador!",
						"team_pokemon_names": ["Shellos", "Gastrodon"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Fisherman",
						"trainer_title_es": "Pescador",
						"trainer_name": "Fisherman Walter",
						"trainer_name_es": "Pescador Walter",
						"intro": "The deepest basin hides rapid swimmers! Finneon and Buizel, Water Pulse!",
						"intro_es": "¡El estanque más profundo oculta nadadores rápidos! ¡Finneon y Buizel, Hidropulso!",
						"outro": "Reeled in completely!",
						"outro_es": "¡Me pescaron a mí!",
						"team_pokemon_names": ["Finneon", "Buizel"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Gym Leader Crasher Wake",
						"trainer_title_es": "Líder Mananti",
						"trainer_name": "Gym Leader Crasher Wake",
						"trainer_name_es": "Líder Mananti",
						"is_boss": true,
						"badge_name": "Fen Badge",
						"badge_name_es": "Medalla Ciénaga",
						"intro": "Bwahahaha! I am Crasher Wake, the torrential torrent! The raging waves will crush you! Shellos, Gastrodon, Bibarel, Floatzel... Waterfall!",
						"intro_es": "¡Jajajaja! ¡Soy Mananti, la marea torrencial! ¡Las olas rugientes te aplastarán! Shellos, Gastrodon, Bibarel, Floatzel... ¡Cascada!",
						"outro": "Bwahahaha! Now that is a tidal wave! You wrestled through my greatest torrent! Take the Fen Badge!",
						"outro_es": "¡Jajajaja! ¡Eso sí que es un tsunami! ¡Luchaste contra mi torrente más salvaje y ganaste! ¡Toma la Medalla Ciénaga!",
						"team_pokemon_names": ["Shellos", "Gastrodon", "Bibarel", "Floatzel"]
					}
				]
			}
		}
	},
	305: {
		"id": 305,
		"region": "Sinnoh",
		"title": "Episode V: Relic Badge (Hearthome City)",
		"title_es": "Episodio V: Medalla Reliquia (Ciudad Corazón)",
		"subtitle": "Solve the pitch-black flashlight quiz and confront the mesmerizing dancer, Gym Leader Fantina!",
		"subtitle_es": "¡Resuelve el laberinto de linterna y sombras y enfrenta a la deslumbrante bailarina, la Líder Fantina!",
		"reward_diamonds_first_clear": 25,
		"stages": [
			{
				"stage_num": 1,
				"trainer_title": "Young Couple",
				"trainer_title_es": "Pareja Joven",
				"trainer_name": "Young Couple Ty & Sue",
				"trainer_name_es": "Pareja Ty y Sue",
				"intro": "Our matching flashlights illuminate the dark! Drifloon and Buneary, Ominous Wind!",
				"intro_es": "¡Nuestras linternas iluminan la penumbra! ¡Drifloon y Buneary, Viento Aciago!",
				"outro": "Our beam flickered out!",
				"outro_es": "¡Nuestra luz titiló y se apagó!",
				"team_pokemon_names": ["Drifloon", "Buneary"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Medium",
				"trainer_title_es": "Médium",
				"trainer_name": "Medium Katelyn",
				"trainer_name_es": "Médium Katelyn",
				"intro": "The blue flames point toward the correct doorway... Chingling and Drifloon, Astonish!",
				"intro_es": "¡Las llamas azules señalan la puerta correcta... Chingling y Drifloon, Impresionar!",
				"outro": "A supernatural counter-curse!",
				"outro_es": "¡Una maldición contrarrestada!",
				"team_pokemon_names": ["Chingling", "Drifloon"]
			},
			{
				"stage_num": 3,
				"trainer_title": "School Kid",
				"trainer_title_es": "Escolar",
				"trainer_name": "School Kid Chance",
				"trainer_name_es": "Escolar Chance",
				"intro": "Don't let the shadows startle you! Ghastly and Duskull, emerge from the dark!",
				"intro_es": "¡No dejes que las sombras te asusten! ¡Ghastly y Duskull, salgan de la penumbra!",
				"outro": "Whoa, you didn't even flinch!",
				"outro_es": "¡Guau, ni siquiera pestañeaste!",
				"team_pokemon_names": ["Ghastly", "Duskull"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Ace Trainer",
				"trainer_title_es": "Entrenador Guay",
				"trainer_name": "Ace Trainer Allen",
				"trainer_name_es": "Entrenador Guay Allen",
				"intro": "Fantina's spectral choreography is unmatched! Dusknoir and Drifblim, Shadow Ball!",
				"intro_es": "¡La coreografía espectral de Fantina no tiene igual! ¡Dusknoir y Drifblim, Bola Sombra!",
				"outro": "Our spectral stage shattered!",
				"outro_es": "¡Nuestro escenario espectral se quebró!",
				"team_pokemon_names": ["Dusknoir", "Drifblim"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Gym Leader Fantina",
				"trainer_title_es": "Líder Fantina",
				"trainer_name": "Gym Leader Fantina",
				"trainer_name_es": "Líder Fantina",
				"is_boss": true,
				"badge_name": "Relic Badge",
				"badge_name_es": "Medalla Reliquia",
				"intro": "Ah! You have arrived, cheri! I am Fantina, the dancing maestro of spirits! Drifblim, Spiritomb, Mismagius... Dazzle this arena with Shadow Sneak!",
				"intro_es": "¡Ah! ¡Has llegado, mon chéri! ¡Soy Fantina, la gran bailarina de los espíritus! Drifblim, Spiritomb, Mismagius... ¡Deslumbremos la pista con Sombra Vil!",
				"outro": "Magnifique! Your soul dances with passion and brilliance! I gladly award you the Relic Badge!",
				"outro_es": "¡Magnifique! ¡Tu alma baila con pasión y brillantez absoluta! ¡Te entrego con gran orgullo la Medalla Reliquia!",
				"team_pokemon_names": ["Drifblim", "Spiritomb", "Mismagius"]
			}
		]
	},
	306: {
		"id": 306,
		"region": "Sinnoh",
		"is_branching": true,
		"title": "Episode VI: Mine Badge & Iron Island (Canalave City)",
		"title_es": "Episodio VI: Medalla Mina e Isla Hierro (Ciudad Canal)",
		"subtitle": "Train with Aura Guardian Riley on Iron Island or pierce Gym Leader Byron's steel fortress!",
		"subtitle_es": "¡Entrena con Quinoa en Isla Hierro o penetra la fortaleza de acero del Líder Acerón!",
		"reward_diamonds_first_clear": 30,
		"routes": {
			"iron_island": {
				"id": "iron_island",
				"name": "Iron Island Mining Caverns",
				"name_es": "Minas de Isla Hierro",
				"desc": "Team up with Aura Guardian Riley to expel Team Galactic commanders stealing rare minerals.",
				"desc_es": "Únete al guardián Quinoa para expulsar a los comandantes del Team Galaxia de las minas.",
				"reward_diamonds_first_clear": 15,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Worker",
						"trainer_title_es": "Operario",
						"trainer_name": "Worker Jackson",
						"trainer_name_es": "Operario Jackson",
						"intro": "The mining carts lead deep into the ore veins! Bronzor and Hippopotas, Sand Tomb!",
						"intro_es": "¡Las vagonetas bajan directo a las vetas de mineral! ¡Bronzor y Hippopotas, Bucle Arena!",
						"outro": "Our rails broke down!",
						"outro_es": "¡Se descarriló nuestra vagoneta!",
						"team_pokemon_names": ["Bronzor", "Hippopotas"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Miner",
						"trainer_title_es": "Minero",
						"trainer_name": "Worker Gary",
						"trainer_name_es": "Minero Gary",
						"intro": "We found strange Galactic machinery humming in cavern B2! Shieldon and Riolu, Metal Sound!",
						"intro_es": "¡Hay maquinaria extraña del Team Galaxia en el nivel B2! ¡Shieldon y Riolu, Eco Metálico!",
						"outro": "The machinery went haywire!",
						"outro_es": "¡La máquina se sobrecargó!",
						"team_pokemon_names": ["Shieldon", "Riolu"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Galactic Grunts",
						"trainer_title_es": "Reclutas Galaxia",
						"trainer_name": "Galactic Saboteurs",
						"trainer_name_es": "Saboteadores Galaxia",
						"intro": "We're siphoning all the electromagnetic ore for Cyrus! Stunky, Croagunk, Glameow, Acid Spray!",
						"intro_es": "¡Estamos extrayendo el mineral electromagnético para Helio! ¡Stunky, Croagunk, Glameow, Bomba Ácida!",
						"outro": "The ore extraction was halted!",
						"outro_es": "¡Detuvieron la extracción de mineral!",
						"team_pokemon_names": ["Stunky", "Croagunk", "Glameow"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Galactic Commander Mars",
						"trainer_title_es": "Comandante Venus",
						"trainer_name": "Commander Mars",
						"trainer_name_es": "Comandante Venus",
						"intro": "You meddlesome brat! We won't let you disrupt our supreme machine! Purugly and Skuntank, Slash and Poison Jab!",
						"intro_es": "¡Mocoso entrometido! ¡No dejaremos que arruines nuestra gran máquina! ¡Purugly y Skuntank, Cuchillada y Puya Nociva!",
						"outro": "Ugh... Again?! Retreat to Mt. Coronet!",
						"outro_es": "¡Ugh... ¿Otra vez tú?! ¡Retirada hacia el Monte Corona!",
						"team_pokemon_names": ["Purugly", "Skuntank"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Aura Guardian Riley",
						"trainer_title_es": "Guardián Quinoa",
						"trainer_name": "Aura Guardian Riley",
						"trainer_name_es": "Guardián Quinoa",
						"is_boss": true,
						"intro": "The Aura pulses strongly within you. Allow me to test the full harmony of our connection! Riolu, Lucario... Aura Sphere!",
						"intro_es": "El Aura resuena con vigor en tu corazón. ¡Permíteme medir la sincronía de tu espíritu! Riolu, Lucario... ¡Esfera Aural!",
						"outro": "Unbelievable resonance! The future of Sinnoh is bright in your hands. Thank you, friend!",
						"outro_es": "¡Una resonancia sublime! El futuro de Sinnoh está a salvo en tus manos. ¡Gracias, amigo!",
						"team_pokemon_names": ["Riolu", "Lucario"]
					}
				]
			},
			"canalave_gym": {
				"id": "canalave_gym",
				"name": "Canalave Steel Fortress Gym",
				"name_es": "Gimnasio Fortaleza de Acero de Canal",
				"desc": "Ride hydraulic steel elevator platforms and test your strength against Gym Leader Byron.",
				"desc_es": "Sube en los elevadores hidráulicos de acero y desafía al veterano Líder Acerón.",
				"reward_diamonds_first_clear": 15,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Black Belt",
						"trainer_title_es": "Karateka",
						"trainer_name": "Black Belt Ricky",
						"trainer_name_es": "Karateka Ricky",
						"intro": "Steel bends only under intense heat and martial pressure! Bronzor and Hippopotas, Iron Head!",
						"intro_es": "¡El acero solo cede ante el calor y la presión marcial! ¡Bronzor y Hippopotas, Cabeza de Hierro!",
						"outro": "Your pressure was insurmountable!",
						"outro_es": "¡Tu presión quebró nuestro acero!",
						"team_pokemon_names": ["Bronzor", "Hippopotas"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Ace Trainer",
						"trainer_title_es": "Entrenador Guay",
						"trainer_name": "Ace Trainer Cesar",
						"trainer_name_es": "Entrenador Guay Cesar",
						"intro": "Hydraulic lifts raise us higher into the forge! Bronzor and Bronzong, Flash Cannon!",
						"intro_es": "¡Las plataformas hidráulicas nos elevan en la forja! ¡Bronzor y Bronzong, Foco Resplandor!",
						"outro": "Lift mechanism breached!",
						"outro_es": "¡El elevador cedió!",
						"team_pokemon_names": ["Bronzor", "Bronzong"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Worker",
						"trainer_title_es": "Operario",
						"trainer_name": "Worker Gerardo",
						"trainer_name_es": "Operario Gerardo",
						"intro": "Byron's fortress is impenetrable! Shieldon and Bastiodon, Iron Defense!",
						"intro_es": "¡La fortaleza de Acerón es infranqueable! ¡Shieldon y Bastiodon, Defensa Férrea!",
						"outro": "Impenetrable wall broken down!",
						"outro_es": "¡Nuestro muro de escudos cayó!",
						"team_pokemon_names": ["Shieldon", "Bastiodon"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Gym Leader Byron",
						"trainer_title_es": "Líder Acerón",
						"trainer_name": "Gym Leader Byron",
						"trainer_name_es": "Líder Acerón",
						"is_boss": true,
						"badge_name": "Mine Badge",
						"badge_name_es": "Medalla Mina",
						"intro": "Gahahahaha! I am Byron, father of Roark! My love for steel and fossils is unmatched in all of Sinnoh! Bronzor, Bronzong, Bastiodon, Rhyperior... Impenetrable shield wall!",
						"intro_es": "¡Jajajajaja! ¡Soy Acerón, padre de Roco! ¡Mi pasión por el acero y los fósiles no tiene igual en todo Sinnoh! Bronzor, Bronzong, Bastiodon, Rhyperior... ¡Muro impenetrable!",
						"outro": "Gahahaha! You smashed straight through my heavy steel defense! Roark was right about you! Take the Mine Badge!",
						"outro_es": "¡Jajajaja! ¡Atravesaste directo mi blindaje más pesado! ¡Roco tenía toda la razón sobre ti! ¡Toma la Medalla Mina!",
						"team_pokemon_names": ["Bronzor", "Bronzong", "Bastiodon", "Rhyperior"]
					}
				]
			}
		}
	},
	307: {
		"id": 307,
		"region": "Sinnoh",
		"title": "Episode VII: Icicle Badge (Snowpoint City)",
		"title_es": "Episodio VII: Medalla Carámbano (Ciudad Puntaneva)",
		"subtitle": "Brave the howling blizzards of Route 217 and glide through the ice slides of Gym Leader Candice!",
		"subtitle_es": "¡Resiste la ventisca polar de la Ruta 217 y deslízate por el hielo de la Líder Inverna!",
		"reward_diamonds_first_clear": 30,
		"stages": [
			{
				"stage_num": 1,
				"trainer_title": "Ace Trainer",
				"trainer_title_es": "Entrenador Guay",
				"trainer_name": "Ace Trainer Anton",
				"trainer_name_es": "Entrenador Guay Anton",
				"intro": "Route 217 blizzards freeze everything in their path! Snover and Buneary, Powder Snow!",
				"intro_es": "¡La ventisca de la Ruta 217 congela todo a su paso! ¡Snover y Buneary, Nieve Polvo!",
				"outro": "You thawed our blizzard!",
				"outro_es": "¡Descongelaste nuestra ventisca!",
				"team_pokemon_names": ["Snover", "Buneary"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Skier",
				"trainer_title_es": "Esquiador",
				"trainer_name": "Skier Shawn",
				"trainer_name_es": "Esquiador Shawn",
				"intro": "The snowdrifts outside Snowpoint are waist-deep! Swinub and Snorunt, carve through the frost!",
				"intro_es": "¡La nieve frente a Puntaneva nos llega hasta la cintura! ¡Swinub y Snorunt, abran paso en la escarcha!",
				"outro": "Wiped out in the fresh powder!",
				"outro_es": "¡Me caí de lleno en la nieve!",
				"team_pokemon_names": ["Swinub", "Snorunt"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Ace Trainer",
				"trainer_title_es": "Entrenadora Guay",
				"trainer_name": "Ace Trainer Savanah",
				"trainer_name_es": "Entrenadora Guay Savanah",
				"intro": "Glide across the slippery ice ramps! Snover and Sneasel, Icy Wind!",
				"intro_es": "¡Deslízate por las rampas de hielo quebradizo! ¡Snover y Sneasel, Viento Hielo!",
				"outro": "Lost traction on the ice!",
				"outro_es": "¡Perdí agarre en la curva!",
				"team_pokemon_names": ["Snover", "Glaceon"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Skier",
				"trainer_title_es": "Esquiador",
				"trainer_name": "Skier Edward",
				"trainer_name_es": "Esquiador Edward",
				"intro": "Smash the snowballs to open the path to Candice! Snover and Froslass, Blizzard!",
				"intro_es": "¡Destruye las bolas de nieve gigantes para abrir paso! ¡Snover y Froslass, Ventisca!",
				"outro": "Our slalom run ended!",
				"outro_es": "¡Terminó nuestra carrera de nieve!",
				"team_pokemon_names": ["Snover", "Froslass"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Gym Leader Candice",
				"trainer_title_es": "Líder Inverna",
				"trainer_name": "Gym Leader Candice",
				"trainer_name_es": "Líder Inverna",
				"is_boss": true,
				"badge_name": "Icicle Badge",
				"badge_name_es": "Medalla Carámbano",
				"intro": "Hi there! I'm Candice, the Ice-type Gym Leader! You want focus? You want romance? I'll show you pure glacial passion! Snover, Froslass, Glaceon, Abomasnow... Ice Beam!",
				"intro_es": "¡Hola! ¡Soy Inverna, la Líder de Gimnasio tipo Hielo! ¿Quieres concentración? ¿Quieres pasión? ¡Te mostraré fuego en el hielo! Snover, Froslass, Glaceon, Abomasnow... ¡Rayo Hielo!",
				"outro": "Warm... Your heart melted through my absolute zero! I proudly bestow upon you the Icicle Badge!",
				"outro_es": "Cálido... ¡El calor de tu corazón derritió mi cero absoluto! ¡Te entrego con gran orgullo la Medalla Carámbano!",
				"team_pokemon_names": ["Snover", "Froslass", "Glaceon", "Abomasnow"]
			}
		]
	},
	308: {
		"id": 308,
		"region": "Sinnoh",
		"is_branching": true,
		"title": "Episode VIII: Beacon Badge & Spear Pillar (Sunyshore City & Mt. Coronet)",
		"title_es": "Episodio VIII: Medalla Faro y Columna Lanza (Ciudad Marina y Monte Corona)",
		"subtitle": "Ascend the Spear Pillar to thwart Cyrus & Dialga, then face Gym Leader Volkner's electric storm!",
		"subtitle_es": "¡Asciende a la Columna Lanza para detener a Helio y Dialga, y enfrenta la tormenta del Líder Lectro!",
		"reward_diamonds_first_clear": 40,
		"routes": {
			"spear_pillar": {
				"id": "spear_pillar",
				"name": "Spear Pillar: Temporal Climax",
				"name_es": "Columna Lanza: Clímax Temporal",
				"desc": "Scale Mount Coronet's summit to thwart Cyrus from bending the fabric of space-time with Dialga.",
				"desc_es": "Escala la cima del Monte Corona para impedir que Helio someta el tiempo con Dialga.",
				"reward_diamonds_first_clear": 20,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Galactic Grunts",
						"trainer_title_es": "Reclutas Galaxia",
						"trainer_name": "Galactic Vanguard",
						"trainer_name_es": "Vanguardia Galaxia",
						"intro": "The Red Chain is complete! Stunky, Glameow, Croagunk, stop the trespassers!",
						"intro_es": "¡La Cadena Roja está completa! ¡Stunky, Glameow, Croagunk, detengan a los intrusos!",
						"outro": "The summit path was breached!",
						"outro_es": "¡El paso a la cima fue quebrado!",
						"team_pokemon_names": ["Stunky", "Glameow", "Croagunk"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Galactic Admin",
						"trainer_title_es": "Comandante Galaxia",
						"trainer_name": "Galactic Admin Saturn",
						"trainer_name_es": "Comandante Saturno",
						"intro": "The new universe needs no spirit or emotions! Bronzor and Toxicroak, poison their resolve!",
						"intro_es": "¡El nuevo universo no necesita emociones ni espíritu! ¡Bronzor y Toxicroak, envenenen su voluntad!",
						"outro": "Commander Cyrus... I have failed you!",
						"outro_es": "¡Líder Helio... le he fallado!",
						"team_pokemon_names": ["Bronzor", "Toxicroak"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Galactic Duo",
						"trainer_title_es": "Dúo Galaxia",
						"trainer_name": "Mars & Jupiter",
						"trainer_name_es": "Venus y Ceres",
						"intro": "Together we are unstoppable! Purugly and Skuntank, twin devastation!",
						"intro_es": "¡Juntas somos imparables! ¡Purugly y Skuntank, devastación combinada!",
						"outro": "Both of us defeated simultaneously?!",
						"outro_es": "¡¿Ambas derrotadas a la vez?!",
						"team_pokemon_names": ["Purugly", "Skuntank"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Galactic Boss",
						"trainer_title_es": "Líder Galaxia",
						"trainer_name": "Galactic Boss Cyrus",
						"trainer_name_es": "Líder Galaxia Helio",
						"intro": "This world is incomplete and broken. I shall forge a universe free of human strife! Honchkrow, Weavile, Drapion... Night Slash!",
						"intro_es": "Este mundo está incompleto y corrupto. ¡Forjaré un universo libre del imperfecto corazón humano! Honchkrow, Weavile, Drapion... ¡Tajo Umbrío!",
						"outro": "My universe... vanished into the rift? Inconceivable!",
						"outro_es": "Mi universo... ¿se desvaneció en la grieta? ¡Inconcebible!",
						"team_pokemon_names": ["Honchkrow", "Weavile", "Drapion"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Temporal Rift",
						"trainer_title_es": "Falla Temporal",
						"trainer_name": "Temporal Distortion",
						"trainer_name_es": "Distorsión Temporal",
						"intro": "Space-time warps into chaos! Shadow anomalies manifest! Bronzong, Spiritomb, Garchomp, strike across dimensions!",
						"intro_es": "¡El espacio-tiempo colapsa en caos! ¡Anomalías dimensionales emergen! ¡Bronzong, Spiritomb, Garchomp, ataquen a través de las eras!",
						"outro": "The rift stabilizes briefly!",
						"outro_es": "¡La grieta se estabiliza por un instante!",
						"team_pokemon_names": ["Bronzong", "Spiritomb", "Garchomp"]
					},
					{
						"stage_num": 6,
						"trainer_title": "Temporal Deity",
						"trainer_title_es": "Deidad del Tiempo",
						"trainer_name": "Dialga",
						"trainer_name_es": "Dialga",
						"is_boss": true,
						"intro": "The master of time descends upon the Spear Pillar! Dialga roars with eternal majesty! Roar of Time!",
						"intro_es": "¡El amo del tiempo desciende sobre la Columna Lanza! ¡Dialga ruge con majestad eterna! ¡Distorsión!",
						"outro": "Time returns to its rightful flow. The cosmos acknowledges your indomitable willpower!",
						"outro_es": "El flujo temporal regresa a su curso natural. ¡El cosmos reconoce tu voluntad inquebrantable!",
						"team_pokemon_names": ["Dialga"]
					}
				]
			},
			"sunyshore_gym": {
				"id": "sunyshore_gym",
				"name": "Sunyshore Gear Gym",
				"name_es": "Gimnasio Engranaje de Marina",
				"desc": "Rotate high-voltage electrical gears and battle the lightning prodigy, Gym Leader Volkner.",
				"desc_es": "Gira los engranajes eléctricos de alta tensión y desafía al prodigio del trueno, el Líder Lectro.",
				"reward_diamonds_first_clear": 25,
				"stages": [
					{
						"stage_num": 1,
						"trainer_title": "Guitarist",
						"trainer_title_es": "Guitarrista",
						"trainer_name": "Guitarist Jerry",
						"trainer_name_es": "Guitarrista Jerry",
						"intro": "Sunyshore's solar bridges power up our gear! Shinx and Elekid, Spark!",
						"intro_es": "¡Los puentes solares de Marina cargan nuestra energía! ¡Shinx y Elekid, Chispa!",
						"outro": "Lost my rhythm on the gears!",
						"outro_es": "¡Perdí el compás en los engranajes!",
						"team_pokemon_names": ["Shinx", "Elekid"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Ace Trainer",
						"trainer_title_es": "Entrenadora Guay",
						"trainer_name": "Ace Trainer Destiny",
						"trainer_name_es": "Entrenadora Guay Destiny",
						"intro": "Step onto the giant gear platforms! Pachirisu and Luxio, Discharge!",
						"intro_es": "¡Sube a las plataformas de engranajes gigantes! ¡Pachirisu y Luxio, Chispazo!",
						"outro": "Gears turned against us!",
						"outro_es": "¡Los engranajes giraron en nuestra contra!",
						"team_pokemon_names": ["Pachirisu", "Luxio"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Scientist",
						"trainer_title_es": "Científico",
						"trainer_name": "Scientist Alberto",
						"trainer_name_es": "Científico Alberto",
						"intro": "Volkner's electrical mechanisms are a masterpiece! Rotom and Luxray, Thunderbolt!",
						"intro_es": "¡La ingeniería eléctrica de Lectro es una obra de arte! ¡Rotom y Luxray, Rayo!",
						"outro": "A sudden power surge overwhelmed us!",
						"outro_es": "¡Una sobrecarga repentina nos dejó a oscuras!",
						"team_pokemon_names": ["Rotom", "Luxray"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Gym Leader Volkner",
						"trainer_title_es": "Líder Lectro",
						"trainer_name": "Gym Leader Volkner",
						"trainer_name_es": "Líder Lectro",
						"is_boss": true,
						"badge_name": "Beacon Badge",
						"badge_name_es": "Medalla Faro",
						"intro": "I had grown bored of unchallenged battles... but your eyes burn with intensity. Show me everything you've got! Pachirisu, Luxio, Luxray, Electivire... Thunder!",
						"intro_es": "Me había aburrido de batallas sin emoción... pero tus ojos arden con intensidad. ¡Muéstrame todo lo que tienes! Pachirisu, Luxio, Luxray, Electivire... ¡Trueno!",
						"outro": "Brilliant! You've rekindled the electric spark in my soul! Take the Beacon Badge, the final badge of Sinnoh!",
						"outro_es": "¡Brillante! ¡Has vuelto a encender la chispa eléctrica en mi alma! ¡Toma la Medalla Faro, la última medalla de Sinnoh!",
						"team_pokemon_names": ["Pachirisu", "Luxio", "Luxray", "Electivire"]
					}
				]
			}
		}
	}
}

# --- TABLA GLOBAL DE TIPOS ELEMENTALES (DEBILIDADES Y RESISTENCIAS) ---
var global_type_chart: Dictionary = {
	"DARK": { "weakness": "VARIABLE", "resistance": "PSYCHIC" },
	"ELECTRIC": { "weakness": "GROUND", "resistance": "WATER" },
	"THUNDER": { "weakness": "GROUND", "resistance": "WATER" },
	"FIGHTING": { "weakness": "PSYCHIC", "resistance": "DARK" },
	"FIRE": { "weakness": "WATER", "resistance": "GRASS" },
	"GRASS": { "weakness": "FIRE", "resistance": "GROUND" },
	"GROUND": { "weakness": "GRASS", "resistance": "ELECTRIC" },
	"NORMAL": { "weakness": "FIGHTING", "resistance": "NONE" },
	"PSYCHIC": { "weakness": "DARK", "resistance": "FIGHTING" },
	"WATER": { "weakness": "ELECTRIC", "resistance": "FIRE" }
}

func normalize_type_key(t: String) -> String:
	var up = t.strip_edges().to_upper()
	if up == "THUNDER":
		return "ELECTRIC"
	return up

func types_match(type1: String, type2: String) -> bool:
	if type1 == "" or type2 == "" or type1 == "NONE" or type2 == "NONE":
		return false
	return normalize_type_key(type1) == normalize_type_key(type2)

func get_effective_resistances(pkmn_type: String, pkmn_resistant: String) -> Array[String]:
	var norm_type = normalize_type_key(pkmn_type)
	var list: Array[String] = []
	if pkmn_resistant != "" and pkmn_resistant != "NONE" and pkmn_resistant != "VARIABLE":
		var norm_r = normalize_type_key(pkmn_resistant)
		# NORMAL nunca resiste NORMAL ni defensiva ni ofensivamente
		if norm_r != "" and norm_r != "NONE" and not (norm_type == "NORMAL" and norm_r == "NORMAL") and not list.has(norm_r):
			list.append(norm_r)
	# Resistencia por naturaleza: mismo tipo excepto NORMAL
	if norm_type != "" and norm_type != "NONE" and norm_type != "NORMAL" and not list.has(norm_type):
		list.append(norm_type)
	return list

func is_attack_resisted(def_type: String, def_resistant: String, atk_type: String) -> bool:
	var norm_atk = normalize_type_key(atk_type)
	if norm_atk == "" or norm_atk == "NONE":
		return false
	var norm_def = normalize_type_key(def_type)
	# Tipo NORMAL es completamente neutral consigo mismo (nunca resiste ataques NORMAL)
	if norm_def == "NORMAL" and norm_atk == "NORMAL":
		return false
	var resists = get_effective_resistances(def_type, def_resistant)
	return resists.has(norm_atk)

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
		"res://data/poke_types.csv",
		"D:/Games/Pokemon Battle Frontier/PKMN/poke_types.csv"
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
		"res://data/poke_moves.csv",
		"D:/Games/Pokemon Battle Frontier/PKMN/poke_moves.csv"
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
		"res://data/poke_stats.csv",
		"D:/Games/Pokemon Battle Frontier/PKMN/poke_stats.csv"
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
	var completed = is_achievement_unlocked(ach_id) or (current >= target)
	var pct = clampf(float(current) / float(max(1, target)), 0.0, 1.0)
	return {
		"current": current,
		"target": target,
		"is_completed": completed,
		"percent": pct
	}

func unlock_achievement(ach_id: String) -> bool:
	if ach_id in unlocked_achievements:
		return false
	var ach = get_achievement_def(ach_id)
	if ach.is_empty():
		return false
	unlocked_achievements.append(ach_id)
	if not (ach_id in pending_achievement_notifications):
		pending_achievement_notifications.append(ach_id)
	
	var rew_type = ach.get("reward_type", "")
	var rew_id = ach.get("reward_id", "")
	var rew_amount = int(ach.get("reward_amount", 1))
	
	if rew_type == "item" and rew_id == "exp_share":
		has_unlocked_exp_share = true
		campaign_inventory["exp_share"] = 1
		adventure_inventory["exp_share"] = 1
		chaos_inventory["exp_share"] = 1
	elif rew_type == "gold":
		add_active_campaign_gold(rew_amount)
	elif rew_type == "diamonds":
		player_diamonds += rew_amount
		diamonds_changed.emit(player_diamonds)
	elif rew_type == "rare_candies":
		player_rare_candies += rew_amount
		rare_candies_changed.emit(player_rare_candies)
		
	save_profile()
	return true

func check_all_achievements() -> Array[String]:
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
			
		if is_met:
			if unlock_achievement(ach_id):
				newly_unlocked.append(ach_id)
	return newly_unlocked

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

func dismiss_achievement_notification(ach_id: String) -> void:
	var idx = pending_achievement_notifications.find(ach_id)
	if idx != -1:
		pending_achievement_notifications.remove_at(idx)
		save_profile()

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
		"res://assets/items/achievement_tier_%d.png" % tier_num,
		ProjectSettings.globalize_path("res://assets/items/Achievements %s.png" % roman),
		"D:/Games/Pokemon Battle Frontier/ITEMS/Achievements %s.png" % roman,
		"D:/Games/Pokemon Battle Frontier/ITEMS/achievement_tier_%d.png" % tier_num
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
const MINT_COST_GOLD: int = 500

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

func get_card_level_up_cost(current_level: int) -> int:
	if current_level < 1 or current_level >= MAX_CARD_LEVEL:
		return 0
	if current_level < LEVEL_UP_GOLD_COSTS.size():
		return LEVEL_UP_GOLD_COSTS[current_level]
	return 2600

func get_pokemon_line_level(pkmn_id: int) -> int:
	var root_id = get_root_pokemon_id(pkmn_id)
	var entry = player_line_upgrades.get(str(root_id), {})
	if typeof(entry) == TYPE_DICTIONARY:
		return clampi(int(entry.get("level", 1)), 1, MAX_CARD_LEVEL)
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
		"nature": nature_key,
		"nature_data": n_data,
		"base_hp": base_hp,
		"base_atk": base_atk,
		"base_def": base_def,
		"base_spd": base_spd
	}

func upgrade_pokemon_line_level(pkmn_id: int) -> Dictionary:
	var root_id = get_root_pokemon_id(pkmn_id)
	var cur_lvl = get_pokemon_line_level(root_id)
	if cur_lvl >= MAX_CARD_LEVEL:
		return {"success": false, "error": "MAX_LEVEL", "level": cur_lvl}
	var cost = get_card_level_up_cost(cur_lvl)
	var cur_gold = get_active_campaign_gold()
	if cur_gold < cost:
		return {"success": false, "error": "NOT_ENOUGH_GOLD", "cost": cost, "current_gold": cur_gold}
	
	add_active_campaign_gold(-cost)
	var entry = player_line_upgrades.get(str(root_id), {"level": 1, "nature": "neutral"}).duplicate()
	entry["level"] = cur_lvl + 1
	player_line_upgrades[str(root_id)] = entry
	line_upgrades_changed.emit()
	save_profile()
	return {"success": true, "new_level": cur_lvl + 1, "cost": cost, "root_id": root_id}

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
		var role = get_pokemon_tourney_slot_category(cid)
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
		var cid = int(raw_id)
		var inst = create_pokemon_instance(cid)
		if inst:
			online_tourney_team_state.append({
				"id": cid,
				"name": inst.name,
				"stage": inst.stage,
				"type": inst.type,
				"speed": inst.speed,
				"texture_path": inst.texture_path,
				"max_hp": inst.max_hp,
				"current_hp": inst.max_hp,
				"current_exp": 0,
				"max_exp": inst.get_required_exp(),
				"burn_turns": 0,
				"is_poisoned": false,
				"is_flinched": false,
				"held_item": ""
			})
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
		var cid = int(p.get("id", -1))
		var req = get_pokemon_required_exp(cid)
		if req > 0:
			var cur = int(p.get("current_exp", 0))
			var gain = req if won else int(ceil(float(req) * 0.75))
			p["current_exp"] = min(req, cur + gain)
			p["max_exp"] = req

func evolve_online_tourney_member(team_idx: int, target_evo_id: int) -> bool:
	if team_idx < 0 or team_idx >= online_tourney_team_state.size():
		return false
	var target_inst = create_pokemon_instance(target_evo_id)
	if not target_inst:
		return false
	online_tourney_team_state[team_idx] = {
		"id": target_evo_id,
		"name": target_inst.name,
		"stage": target_inst.stage,
		"type": target_inst.type,
		"speed": target_inst.speed,
		"texture_path": target_inst.texture_path,
		"max_hp": target_inst.max_hp,
		"current_hp": target_inst.max_hp,
		"current_exp": 0,
		"max_exp": target_inst.get_required_exp(),
		"burn_turns": 0,
		"is_poisoned": false,
		"is_flinched": false,
		"held_item": ""
	}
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

func buy_card_from_hidden_shop(pkmn_id: int) -> Dictionary:
	if not pokemon_catalog.has(pkmn_id):
		return { "success": false, "message": "Card not found in catalog." }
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

func get_tier_display_text(tier_str: String) -> String:
	var t = tier_str.strip_edges().to_upper()
	if t == "":
		return "Tier C"
	return "Tier " + t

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

func check_and_update_daily_system() -> void:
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
const SFX_FOLDER_PATH: String = "D:/Games/Pokemon Battle Frontier/PKMN/MOVES_SFX/"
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
			"res://assets/sfx/moves/" + c_fn,
			SFX_FOLDER_PATH + c_fn,
			"D:/Games/Pokemon Battle Frontier/SFX/" + c_fn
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
	
	var picked_ids: Array[int] = []
	for step in range(min(BOOSTER_PACK_CARD_COUNT, candidate_ids.size())):
		var total_weight = 0
		var weights: Array[int] = []
		for id in candidate_ids:
			var d = pokemon_catalog.get(id, {})
			var r = str(d.get("rarity", "Common"))
			var w = get_card_rarity_weight(r)
			total_weight += w
			weights.append(total_weight)
			
		var roll = randi_range(1, max(1, total_weight))
		var chosen_idx = 0
		for i in range(weights.size()):
			if roll <= weights[i]:
				chosen_idx = i
				break
				
		var chosen_id = candidate_ids[chosen_idx]
		picked_ids.append(chosen_id)
		candidate_ids.remove_at(chosen_idx)
		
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
	
	# Cartas 1 a 4: selección aleatoria ponderada de cualquier región
	var available_pool = pool_all.duplicate()
	for step in range(SPECIAL_BOOSTER_PACK_CARD_COUNT - 1): # 4 cartas
		if available_pool.is_empty():
			break
		var total_weight = 0
		var weights: Array[int] = []
		for id in available_pool:
			var d = pokemon_catalog.get(id, {})
			var r = str(d.get("rarity", "Common"))
			var w = get_card_rarity_weight(r)
			total_weight += w
			weights.append(total_weight)
			
		var roll = randi_range(1, max(1, total_weight))
		var chosen_idx = 0
		for i in range(weights.size()):
			if roll <= weights[i]:
				chosen_idx = i
				break
				
		var chosen_id = available_pool[chosen_idx]
		picked_ids.append(chosen_id)
		available_pool.remove_at(chosen_idx)
		
	# Carta 5 (última): GARANTIZADA Épica o Legendaria de cualquier región!
	var available_high_tier: Array[int] = []
	for id in pool_epic_legendary:
		if not (id in picked_ids):
			available_high_tier.append(id)
			
	if available_high_tier.is_empty():
		available_high_tier = pool_epic_legendary.duplicate()
		
	if not available_high_tier.is_empty():
		var total_high_weight = 0
		var high_weights: Array[int] = []
		for id in available_high_tier:
			var d = pokemon_catalog.get(id, {})
			var r = str(d.get("rarity", "Epic"))
			var w = get_card_rarity_weight(r)
			total_high_weight += w
			high_weights.append(total_high_weight)
			
		var roll = randi_range(1, max(1, total_high_weight))
		var chosen_high_idx = 0
		for i in range(high_weights.size()):
			if roll <= high_weights[i]:
				chosen_high_idx = i
				break
		picked_ids.append(available_high_tier[chosen_high_idx])
	elif not available_pool.is_empty():
		picked_ids.append(available_pool[0])
		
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
	p.temp_speed_mod = 0
	p.is_poisoned = false
	p.toxic_envenomed = false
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
	p.is_confused = false
	p.is_seeded_turns = 0
	p.is_constricted_dmg = 0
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
	p.amnesia_active = false
	p.payday_used = false
	p.ground_boost_turns = 0
	
	# Habilidad Pasiva
	p.passive_name = d["passive_name"]
	p.passive_desc = get_localized_passive_desc(p.passive_name, d["passive_desc"])
	p.has_passive = (p.passive_name.strip_edges() != "")
	if p.has_passive and p.passive_name.strip_edges().to_lower() == "agility":
		p.speed += 10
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
	gold_changed.emit(campaign_gold)

func add_active_campaign_gold(val: int) -> void:
	campaign_gold = max(0, campaign_gold + val)
	adventure_gold = campaign_gold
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
	if not p.has("current_exp"):
		p["current_exp"] = 0
	if not p.has("max_exp"):
		p["max_exp"] = get_pokemon_required_exp(cid)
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

func unequip_campaign_held_item(item_id: String) -> bool:
	var holder = get_campaign_team_held_item_holder(item_id)
	if holder >= 0:
		return remove_campaign_team_held_item(holder)
	return false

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
	if auto_save:
		save_profile()

func init_campaign_team(chosen_ids: Array, held_items: Array = []) -> void:
	campaign_player_team_state.clear()
	for cid in chosen_ids:
		var pid = int(cid)
		if not pokemon_catalog.has(pid) or not is_pokemon_unlocked(pid):
			continue
		if pid in ALL_BOSS_IDS:
			continue
		var d = pokemon_catalog[pid]
		var r = str(d.get("rarity", "Common")).strip_edges().to_lower()
		var st = str(d.get("stage", "Basic")).strip_edges().to_lower()
		var ev_from = str(d.get("evolves_from", "")).strip_edges()
		var is_legendary = ((r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]) or (st == "legendary")) and ev_from == ""
		if st == "basic" and not is_legendary:
			var inst = create_pokemon_instance(pid)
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
				campaign_player_team_state.append({
					"id": pid,
					"name": inst.name,
					"stage": inst.stage,
					"type": inst.type,
					"current_hp": inst.max_hp,
					"max_hp": inst.max_hp,
					"speed": inst.speed,
					"texture_path": inst.texture_path,
					"current_exp": 0,
					"max_exp": inst.get_required_exp(),
					"burn_turns": 0,
					"is_poisoned": false,
					"is_flinched": false,
					"held_item": h_item
				})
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
	save_profile()

func change_campaign_team(chosen_ids: Array, held_items: Array = []) -> void:
	var old_hp = {}
	var old_exp = {}
	var old_burn = {}
	var old_poison = {}
	var old_flinch = {}
	var old_held = {}
	for p in campaign_player_team_state:
		var old_id = int(p["id"])
		old_hp[old_id] = p["current_hp"]
		old_exp[old_id] = p.get("current_exp", 0)
		old_burn[old_id] = p.get("burn_turns", 0)
		old_poison[old_id] = p.get("is_poisoned", false)
		old_flinch[old_id] = p.get("is_flinched", false)
		old_held[old_id] = str(p.get("held_item", ""))
	campaign_player_team_state.clear()
	for cid in chosen_ids:
		var pid = int(cid)
		if not pokemon_catalog.has(pid) or not is_pokemon_unlocked(pid):
			continue
		if pid in ALL_BOSS_IDS:
			continue
		var d = pokemon_catalog[pid]
		var r = str(d.get("rarity", "Common")).strip_edges().to_lower()
		var st = str(d.get("stage", "Basic")).strip_edges().to_lower()
		var ev_from = str(d.get("evolves_from", "")).strip_edges()
		var is_legendary = ((r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]) or (st == "legendary")) and ev_from == ""
		if st == "basic" and not is_legendary:
			var inst = create_pokemon_instance(pid)
			if inst:
				var hp = old_hp.get(pid, inst.max_hp)
				var exp_val = old_exp.get(pid, 0)
				var burn_val = old_burn.get(pid, 0)
				var poison_val = old_poison.get(pid, false)
				var flinch_val = old_flinch.get(pid, false)
				var h_item = ""
				var s_idx = campaign_player_team_state.size()
				if not held_items.is_empty():
					if s_idx < held_items.size():
						h_item = str(held_items[s_idx])
				else:
					h_item = old_held.get(pid, "")
				for ex in campaign_player_team_state:
					if ex.get("held_item", "") == h_item and h_item != "":
						h_item = ""
						break
				campaign_player_team_state.append({
					"id": pid,
					"name": inst.name,
					"stage": inst.stage,
					"type": inst.type,
					"current_hp": hp,
					"max_hp": inst.max_hp,
					"speed": inst.speed,
					"texture_path": inst.texture_path,
					"current_exp": exp_val,
					"max_exp": inst.get_required_exp(),
					"burn_turns": burn_val,
					"is_poisoned": poison_val,
					"is_flinched": flinch_val,
					"held_item": h_item
				})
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
		var pid = int(cid)
		if not pokemon_catalog.has(pid) or not is_pokemon_unlocked(pid):
			continue
		if pid in ALL_BOSS_IDS:
			continue
		var d = pokemon_catalog[pid]
		var r = str(d.get("rarity", "Common")).strip_edges().to_lower()
		var st = str(d.get("stage", "Basic")).strip_edges().to_lower()
		var ev_from = str(d.get("evolves_from", "")).strip_edges()
		var is_legendary = ((r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]) or (st == "legendary")) and ev_from == ""
		if st == "basic" and not is_legendary:
			var inst = create_pokemon_instance(pid)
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
				adventure_player_team_state.append({
					"id": pid,
					"name": inst.name,
					"stage": inst.stage,
					"type": inst.type,
					"current_hp": inst.max_hp,
					"max_hp": inst.max_hp,
					"speed": inst.speed,
					"texture_path": inst.texture_path,
					"current_exp": 0,
					"max_exp": inst.get_required_exp(),
					"burn_turns": 0,
					"is_poisoned": false,
					"is_flinched": false,
					"held_item": h_item
				})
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
	var old_hp = {}
	var old_exp = {}
	var old_burn = {}
	var old_poison = {}
	var old_flinch = {}
	var old_held = {}
	for p in adventure_player_team_state:
		var old_id = int(p["id"])
		old_hp[old_id] = p["current_hp"]
		old_exp[old_id] = p.get("current_exp", 0)
		old_burn[old_id] = p.get("burn_turns", 0)
		old_poison[old_id] = p.get("is_poisoned", false)
		old_flinch[old_id] = p.get("is_flinched", false)
		old_held[old_id] = str(p.get("held_item", ""))
	adventure_player_team_state.clear()
	for cid in chosen_ids:
		var pid = int(cid)
		if not pokemon_catalog.has(pid) or not is_pokemon_unlocked(pid):
			continue
		if pid in ALL_BOSS_IDS:
			continue
		var d = pokemon_catalog[pid]
		var r = str(d.get("rarity", "Common")).strip_edges().to_lower()
		var st = str(d.get("stage", "Basic")).strip_edges().to_lower()
		var ev_from = str(d.get("evolves_from", "")).strip_edges()
		var is_legendary = ((r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]) or (st == "legendary")) and ev_from == ""
		if st == "basic" and not is_legendary:
			var inst = create_pokemon_instance(pid)
			if inst:
				var hp = old_hp.get(pid, inst.max_hp)
				var exp_val = old_exp.get(pid, 0)
				var burn_val = old_burn.get(pid, 0)
				var poison_val = old_poison.get(pid, false)
				var flinch_val = old_flinch.get(pid, false)
				var h_item = ""
				var s_idx = adventure_player_team_state.size()
				if not held_items.is_empty():
					if s_idx < held_items.size():
						h_item = str(held_items[s_idx])
				else:
					h_item = old_held.get(pid, "")
				for ex in adventure_player_team_state:
					if ex.get("held_item", "") == h_item and h_item != "":
						h_item = ""
						break
				adventure_player_team_state.append({
					"id": pid,
					"name": inst.name,
					"stage": inst.stage,
					"type": inst.type,
					"current_hp": hp,
					"max_hp": inst.max_hp,
					"speed": inst.speed,
					"texture_path": inst.texture_path,
					"current_exp": exp_val,
					"max_exp": inst.get_required_exp(),
					"burn_turns": burn_val,
					"is_poisoned": poison_val,
					"is_flinched": flinch_val,
					"held_item": h_item
				})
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

func calculate_adventure_standard_diamonds(num_stages: int, difficulty_tier: int, is_boss_route: bool = false) -> int:
	"""Standardized league Diamond reward scale by stage count and difficulty tier (1=Early, 2=Mid, 3=Late)."""
	var rate = 4.0
	if difficulty_tier == 2:
		rate = 4.5
	elif difficulty_tier >= 3:
		rate = 5.25
	var raw = float(num_stages) * rate + (2.5 if (is_boss_route and num_stages >= 2 and difficulty_tier >= 3) else 0.0)
	var rounded = int(round(raw / 5.0) * 5.0)
	return maxi(10, rounded)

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

func has_all_gym_badges() -> bool:
	return get_earned_gym_badges_count() >= 8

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

func has_all_sinnoh_gym_badges() -> bool:
	return get_sinnoh_gym_badges_count() >= 8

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

func check_and_apply_campaign_evolutions() -> Array[Dictionary]:
	var evolutions_occurred: Array[Dictionary] = []
	var team_state = get_active_campaign_team_state()
	for i in range(team_state.size()):
		var p = team_state[i]
		var cur_hp = int(p.get("current_hp", 0))
		# Si está KO (current_hp <= 0), no evoluciona hasta que se le use un Revive!
		if cur_hp <= 0:
			continue
			
		var current_id = int(p["id"])
		var req_exp = get_pokemon_required_exp(current_id)
		var cur_exp = int(p.get("current_exp", 0))
		
		if req_exp > 0 and cur_exp >= req_exp:
			var target_id = get_evolution_target_id(current_id)
			if target_id != -1 and is_pokemon_unlocked(target_id):
				var target_inst = create_pokemon_instance(target_id)
				if target_inst:
					var from_name = p["name"]
					var to_name = target_inst.name
					var old_max = int(p["max_hp"])
					var new_max = target_inst.max_hp
					var hp_gain = new_max - old_max
					
					p["id"] = target_id
					p["name"] = target_inst.name
					p["stage"] = target_inst.stage
					p["type"] = target_inst.type
					p["speed"] = target_inst.speed
					p["texture_path"] = target_inst.texture_path
					p["max_hp"] = new_max
					p["current_hp"] = new_max # Evolucionar en el campamento cura por completo al Pokémon
					p["current_exp"] = 0 # El siguiente stage llega con 0 EXP
					p["max_exp"] = target_inst.get_required_exp()
					p["burn_turns"] = 0
					p["is_poisoned"] = false
					p["is_flinched"] = false
					
					evolutions_occurred.append({
						"index": i,
						"from_name": from_name,
						"to_name": to_name,
						"from_id": current_id,
						"to_id": target_id,
						"from_texture": p.get("texture_path", ""),
						"to_texture": target_inst.texture_path,
						"old_hp": cur_hp,
						"new_max_hp": new_max,
						"hp_healed": max(1, new_max - cur_hp),
						"new_stage": target_inst.stage
					})
			else:
				# No evoluciona porque falta tener la carta conseguida
				p["current_exp"] = min(cur_exp, req_exp)
	if not evolutions_occurred.is_empty():
		save_profile()
	return evolutions_occurred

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
		var req_exp = get_pokemon_required_exp(current_id)
		var cur_exp = int(p.get("current_exp", 0))
		if req_exp > 0 and cur_exp >= req_exp:
			var target_id = get_evolution_target_id(current_id)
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
	p["max_exp"] = target_inst.get_required_exp()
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
	var inv = get_active_campaign_inventory()
	if is_consumable_inventory_full(inv):
		return false
	var cur_gold = get_active_campaign_gold()
	if cur_gold >= ITEM_COST_POTION:
		set_active_campaign_gold(cur_gold - ITEM_COST_POTION)
		inv["potion"] = inv.get("potion", 0) + 1
		save_profile()
		return true
	return false

func buy_campaign_revive() -> bool:
	var inv = get_active_campaign_inventory()
	if is_consumable_inventory_full(inv):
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
	var inv = get_active_campaign_inventory()
	if is_consumable_inventory_full(inv):
		return false
	var cur_gold = get_active_campaign_gold()
	if cur_gold >= ITEM_COST_REMEDY:
		set_active_campaign_gold(cur_gold - ITEM_COST_REMEDY)
		inv["remedy"] = inv.get("remedy", 0) + 1
		save_profile()
		return true
	return false

func buy_campaign_ether() -> bool:
	var inv = get_active_campaign_inventory()
	if is_consumable_inventory_full(inv):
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
	var inv = get_active_campaign_inventory()
	if is_consumable_inventory_full(inv):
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
	var inv = get_active_campaign_inventory()
	if is_consumable_inventory_full(inv):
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
	var req_exp = get_pokemon_required_exp(cid)
	var cur_exp = int(p.get("current_exp", 0))
	if req_exp <= 0:
		return {"can_evolve": false, "reason": "This Pokémon is at its final stage."}
	if cur_exp < req_exp:
		return {"can_evolve": false, "reason": "Needs %d/%d EXP to evolve." % [cur_exp, req_exp]}
	var opts = get_evolution_options(cid, true)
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

func evolve_campaign_pokemon_with_option(team_idx: int, to_id: int) -> Dictionary:
	var evo_info = prepare_campaign_pokemon_evolution_with_option(team_idx, to_id)
	if not bool(evo_info.get("success", false)):
		return evo_info
	apply_single_campaign_evolution(evo_info)
	return evo_info

# --- TOURNAMENT STRUCTURE & RIVAL GENERATION ---
func get_tournament_match_info(match_num: int) -> Dictionary:
	match match_num:
		1:
			return {
				"phase_num": 1,
				"phase_name": "Classification",
				"match_in_phase": 1,
				"reward_gold": 10,
				"reward_diamonds": 1,
				"desc": "Battle 1/3 (Warmup): 1 Basic Pokémon (Quick test battle)"
			}
		2:
			return {
				"phase_num": 1,
				"phase_name": "Classification",
				"match_in_phase": 2,
				"reward_gold": 15,
				"reward_diamonds": 2,
				"desc": "Battle 2/3 (Duo): 2 Basic Pokémon (Fast-paced clash)"
			}
		3:
			return {
				"phase_num": 1,
				"phase_name": "Classification",
				"match_in_phase": 3,
				"reward_gold": 25,
				"reward_diamonds": 5,
				"desc": "Battle 3/3 (Phase 1 Finale): 3 Basic / Stage 1 Pokémon (+5 💎 Phase Bonus!)"
			}
		4:
			return {
				"phase_num": 2,
				"phase_name": "Elimination",
				"match_in_phase": 1,
				"reward_gold": 20,
				"reward_diamonds": 2,
				"desc": "Battle 1/3 (Duel): 1 Stage 1 Pokémon (Speed & tactics test)"
			}
		5:
			return {
				"phase_num": 2,
				"phase_name": "Elimination",
				"match_in_phase": 2,
				"reward_gold": 25,
				"reward_diamonds": 3,
				"desc": "Battle 2/3 (Tag Team): 2 Evolved / Strong Pokémon (Tier B/A)"
			}
		6:
			return {
				"phase_num": 2,
				"phase_name": "Elimination",
				"match_in_phase": 3,
				"reward_gold": 40,
				"reward_diamonds": 10,
				"desc": "Battle 3/3 (Phase 2 Finale): 3 Evolved Pokémon (Tier B/A) (+10 💎 Phase Bonus!)"
			}
		7:
			return {
				"phase_num": 3,
				"phase_name": "Grand Finale",
				"match_in_phase": 1,
				"reward_gold": 30,
				"reward_diamonds": 4,
				"desc": "Battle 1/3 (Quarterfinals): 1 Stage 2 / Tier S Colossus"
			}
		8:
			return {
				"phase_num": 3,
				"phase_name": "Grand Finale",
				"match_in_phase": 2,
				"reward_gold": 40,
				"reward_diamonds": 5,
				"desc": "Battle 2/3 (Semifinals): 2 Elite Tier A / Tier S Pokémon"
			}
		9:
			return {
				"phase_num": 3,
				"phase_name": "Grand Finale",
				"match_in_phase": 3,
				"reward_gold": 75,
				"reward_diamonds": 25,
				"desc": "Battle 3/3 (Championship): 3 Elite Tier A / Tier S Pokémon! (+25 💎 Trophy Bonus!)"
			}
		_:
			return {
				"phase_num": 3,
				"phase_name": "Grand Finale",
				"match_in_phase": 3,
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
	match match_num:
		1:
			# Match 1 (Phase 1 Warmup): 1 Basic Pokémon (Strictly Tier D) - gentle opening duel
			var pool = get_tournament_candidates("basic", "any", ["D"])
			return pick_random_unique(pool, 1)
		2:
			# Match 2 (Phase 1 Skirmish): 2 Basic Pokémon (Tier D/C)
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
			# Match 4 (Phase 2 Duel): 1 Stage 1 Pokémon (Tier B/A) - snappy evolved clash
			var pool = get_tournament_candidates("stage 1", "any", ["B", "A"])
			return pick_random_unique(pool, 1)
		5:
			# Match 5 (Phase 2 Tag Team): 2 Pokémon (1 Stage 1 + 1 Basic Tier B/A)
			var s1 = pick_random_unique(get_tournament_candidates("stage 1", "any", ["B", "A"]), 1)
			var b = pick_random_unique(get_tournament_candidates("basic", "any", ["B", "A"]), 1, s1)
			var team = s1 + b
			while team.size() < 2:
				var fill = pick_random_unique(get_tournament_candidates("any", "any", ["B", "A"]), 1, team)
				if fill.is_empty(): break
				team.append_array(fill)
			return team
		6:
			# Match 6 (Phase 2 Finale): 3 Pokémon (2 Stage 1 + 1 Basic/Stage 1 Tier B/A)
			var s1_pool = get_tournament_candidates("stage 1", "any", ["B", "A"])
			var s1 = pick_random_unique(s1_pool, 2)
			var other = pick_random_unique(get_tournament_candidates("any", "any", ["B", "A"]), 1, s1)
			var team = s1 + other
			while team.size() < 3:
				var fill = pick_random_unique(get_tournament_candidates("any", "any", ["B", "A"]), 1, team)
				if fill.is_empty(): break
				team.append_array(fill)
			return team
		7:
			# Match 7 (Phase 3 Quarterfinals): 1 Stage 2 or Tier S powerhouse (NO Legendaries)
			var pool = get_tournament_candidates("stage 2", "any", ["A", "S", "S+"], true)
			if pool.is_empty():
				pool = get_tournament_candidates("any", "any", ["A", "S", "S+"], true)
			return pick_random_unique(pool, 1)
		8:
			# Match 8 (Phase 3 Semifinals): 2 Pokémon (1 Stage 2 Tier A/S + 1 Elite Tier A/S)
			var s2 = pick_random_unique(get_tournament_candidates("stage 2", "any", ["A", "S", "S+"], true), 1)
			var elite = pick_random_unique(get_tournament_candidates("any", "any", ["A", "S", "S+"], true), 1, s2)
			var team = s2 + elite
			while team.size() < 2:
				var fill = pick_random_unique(get_tournament_candidates("any", "any", ["A", "S", "S+"], true), 1, team)
				if fill.is_empty(): break
				team.append_array(fill)
			return team
		9:
			# Match 9 (Phase 3 Grand Championship): 3 Elite Tier A / Tier S Pokémon (NO Legendaries)
			var s2_pool = get_tournament_candidates("stage 2", "any", ["A", "S", "S+"], true)
			var other_pool = get_tournament_candidates("any", "any", ["A", "S", "S+"], true)
			var team: Array[int] = []
			var leader = pick_random_unique(s2_pool, 1)
			if not leader.is_empty():
				team.append_array(leader)
			var rest = pick_random_unique(other_pool, 3 - team.size(), team)
			team.append_array(rest)
			while team.size() < 3:
				var fill = pick_random_unique(get_tournament_candidates("any", "any", ["A", "S", "S+"], true), 1, team)
				if fill.is_empty(): break
				team.append_array(fill)
			return team
		_:
			return pick_random_unique(get_tournament_candidates("basic", "any", ["D"]), 1)

func get_campaign_rival_team(match_num: int) -> Array[int]:
	var allow_s = (match_num >= 7)
	var expected_size = ((match_num - 1) % 3) + 1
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

func get_chaos_player_draft_candidates() -> Array[int]:
	var candidates: Array[int] = []
	for id in all_pokemon_ids:
		if is_valid_chaos_pokemon(id):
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
		"Vibrava", "Flygon", "Swablu", "Altaria", "Bagon", "Shelgon", "Salamence", "Rayquaza",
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
		ProjectSettings.globalize_path(res_path),
		"D:/Games/Pokemon Battle Frontier/ITEMS/" + file_name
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
				ProjectSettings.globalize_path(res_path),
				"D:/Games/Pokemon Battle Frontier/ITEMS/medals/" + folder + "/" + file_name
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
	var weighted = {}
	var total_w = 0.0
	var target_ids: Array[int] = []
	var reg_lower = region.strip_edges().to_lower()
	if reg_lower != "" and not (reg_lower in ["all", "overall", "todas"]):
		for id in all_pokemon_ids:
			var d = pokemon_catalog.get(id, {})
			if str(d.get("region", "")).to_lower() == reg_lower:
				target_ids.append(id)
	if target_ids.is_empty():
		target_ids = all_pokemon_ids
		
	for id in target_ids:
		var d = pokemon_catalog.get(id, {})
		var r_info = get_rarity_display_info(str(d.get("rarity", "Common")))
		var r_name = r_info["name"]
		if r_name == "Starter":
			r_name = "Common"
		var w = get_card_rarity_weight(str(d.get("rarity", "Common")))
		counts[r_name] = counts.get(r_name, 0) + 1
		weighted[r_name] = weighted.get(r_name, 0) + w
		total_w += w
		
	var rates: Array[Dictionary] = []
	var rarities_order = ["Common", "Uncommon", "Rare", "Epic", "Legendary"]
	for r_name in rarities_order:
		var w = weighted.get(r_name, 0)
		var pct = (float(w) / max(1.0, total_w)) * 100.0
		var r_info = get_rarity_display_info(r_name)
		rates.append({
			"name": r_name,
			"stars": r_info.get("stars", "⭐"),
			"color": r_info.get("color", Color.WHITE),
			"border": r_info.get("border", Color.WHITE),
			"percent": pct,
			"count": counts.get(r_name, 0)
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
			ProjectSettings.globalize_path("res://assets/cards/" + file_name),
			"D:/Games/Pokemon Battle Frontier/PKMN/" + file_name,
			"D:/Games/Pokemon Battle Frontier/PKMN/cards/" + file_name
		]
		if match_res:
			var inner_num = match_res.get_string(1)
			paths_on_disk.append("D:/Games/Pokemon Battle Frontier/PKMN/" + inner_num + ".png")
			paths_on_disk.append("D:/Games/Pokemon Battle Frontier/PKMN/%s.png" % inner_num.pad_zeros(3))
			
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
	"BUG": Color("#8BC34A"), # Verde lima bicho
	"ROCK": Color("#D7CCC8"), # Gris piedra ocre
	"GHOST": Color("#9575CD"), # Púrpura espectral
	"DRAGON": Color("#7986CB"), # Azul índigo dragón
	"STEEL": Color("#CFD8DC"), # Acero metálico claro
	"DARK": Color("#A55EEA"), # Amatista oscuro / siniestro legible
	"FAIRY": Color("#F48FB1"), # Rosa pastel hada
}

func get_type_primary_color(type_name: String) -> Color:
	var key = type_name.strip_edges().to_upper()
	if TYPE_PRIMARY_COLORS.has(key):
		return TYPE_PRIMARY_COLORS[key]
	return TYPE_PRIMARY_COLORS["NORMAL"]

func get_type_color(type_name: String) -> Color:
	return get_type_primary_color(type_name)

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
		ProjectSettings.globalize_path(res_path),
		"D:/Games/Pokemon Battle Frontier/Icons/" + file_name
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

func get_sfx_db() -> float:
	if settings_sfx_muted or settings_sfx_volume <= 0.01:
		return -80.0
	return linear_to_db(clamp(settings_sfx_volume, 0.01, 1.0))

const WELCOME_GIFT_DIAMONDS: int = 25
const WELCOME_GIFT_RARE_CANDIES: int = 50

func can_claim_welcome_gift() -> bool:
	if profile_welcome_claimed:
		return false
	if stats_packs_opened > 0 or stats_battles_total > 0 or stats_tournaments_won > 0:
		return false
	if player_unlocked_ids.size() > 4:
		return false
	if campaign_gold > 0 or adventure_current_episode > 1 or adventure_current_stage > 1:
		return false
	return true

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
	player_diamonds = 25
	player_rare_candies = 0
	set_active_campaign_gold(0)
	profile_welcome_claimed = true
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
				
	save_profile(auto_sync_cloud)
	diamonds_changed.emit(player_diamonds)
	rare_candies_changed.emit(player_rare_candies)
	print("Profile created for Trainer '%s' (Email: '%s'). Welcome gift pending claim!" % [profile_name, profile_email])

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
			"super_effective_hits": stats_super_effective_hits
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
			"tournament_rewards_last_date": tournament_rewards_last_date,
			"tournament_claimed_matches_today": tournament_claimed_matches_today.duplicate()
		},
		"adventure": {
			"current_episode": adventure_current_episode,
			"current_stage": adventure_current_stage,
			"gold": adventure_gold,
			"inventory": adventure_inventory.duplicate(true),
			"team_state": adventure_player_team_state.duplicate(true),
			"completed_episodes": adventure_completed_episodes.duplicate(),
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

func apply_save_dict(data: Dictionary) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		return false
		
	# Cargar perfil
	var prof = data.get("profile", {})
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
				player_line_upgrades[str(k)] = {
					"level": clampi(int(entry.get("level", 1)), 1, MAX_CARD_LEVEL),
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
	tournament_rewards_last_date = str(camp.get("tournament_rewards_last_date", ""))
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
	
	check_and_update_daily_system()
	
	# Cargar achievements / logros
	var ach_save = data.get("achievements", {})
	unlocked_achievements.clear()
	var raw_unlocked = ach_save.get("unlocked", [])
	if raw_unlocked is Array:
		for ach_id in raw_unlocked:
			unlocked_achievements.append(str(ach_id))
			
	pending_achievement_notifications.clear()
	var raw_pending = ach_save.get("pending_notifications", [])
	if raw_pending is Array:
		for p_ach in raw_pending:
			pending_achievement_notifications.append(str(p_ach))
			
	has_unlocked_exp_share = bool(ach_save.get("has_exp_share", false))
	if "collect_50_cards" in unlocked_achievements:
		has_unlocked_exp_share = true
	
	if has_unlocked_exp_share:
		campaign_inventory["exp_share"] = 1
	if has_unlocked_leftovers:
		campaign_inventory["leftovers"] = 1
	if has_unlocked_dragon_fang:
		campaign_inventory["dragon_fang"] = 1
	if has_unlocked_twisted_spoon:
		campaign_inventory["twisted_spoon"] = 1
		adventure_inventory["exp_share"] = 1
		chaos_inventory["exp_share"] = 1
		
	check_all_achievements()
	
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
