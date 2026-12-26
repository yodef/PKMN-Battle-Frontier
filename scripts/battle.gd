extends Control

const Localization = preload("res://scripts/localization.gd")
const _CoopData = preload("res://scripts/coop_campaign_data.gd")
const _UIStyle = preload("res://scripts/ui_style.gd")

# --- CONFIGURACIÓN DE REGLAS ---
const WEAKNESS_MULTIPLIER: float = 2.0     # Multiplicador de daño al atacar a la debilidad del rival (x2)
const RESISTANCE_MULTIPLIER: float = 0.5   # Multiplicador de daño al ser resistido por el rival (x0.5)
const MIN_DAMAGE_AFTER_RESIST: int = 1     # Daño mínimo si la resistencia reduce
const WEAKNESS_BONUS: int = 2              # Compatibilidad retroactiva
const RESISTANCE_REDUCTION: int = 2        # Compatibilidad retroactiva

# --- MODELOS DE DATOS ---
var player_team: Array = []
var enemy_team: Array = []
var active_player_idx: int = 0
var active_enemy_idx: int = 0

var is_player_turn: bool = true
var is_busy: bool = false
var can_player_act: bool = false
var is_enemy_fainting: bool = false
var is_player_fainting: bool = false

# --- SISTEMA DE RONDAS E INICIATIVA (SPEED) ---
var round_number: int = 0
var round_order: Array[String] = [] # ["PLAYER", "ENEMY"] o ["ENEMY", "PLAYER"]
var round_step: int = 0             # 0 = 1er turno de la ronda, 1 = 2do turno de la ronda
var combat_history: Array[String] = []
var enemy_combat_history: Array[String] = []
var player_combat_history: Array[String] = []
var global_combat_history: Array[String] = []
var is_battle_over: bool = false
var is_victory: bool = false
var sandstorm_turns: int = 0
var hail_turns: int = 0
var grassy_terrain_turns: int = 0
var trick_room_turns: int = 0
var pending_opponent_actions: Array[Dictionary] = []
var is_waiting_for_online_opponent: bool = false
var is_processing_opponent_action: bool = false

# --- RECOMPENSAS DINÁMICAS Y SEGUIMIENTO DE RIVALES DERROTADOS ---
var defeated_enemy_indices: Array[int] = []
var combat_earned_gold: int = 0
var combat_earned_diamonds: int = 0
var defeated_rewards_summary: Array[Dictionary] = []
var enemy_super_potions: int = 0
var boss_damage_taken_total: int = 0
var _used_item_in_this_battle: bool = false
var _online_tourney_ach_recorded: bool = false
var last_enemy_switch_round: int = -1
var _vfx_rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _pending_online_state_sync: Dictionary = {}
var _online_ended_by_forfeit: bool = false

func get_boss_diamond_rewards_for_damage(damage: int) -> int:
	if damage <= 0:
		return 0
	# Base de 20 diamantes por llegar al boss y empezar a minar,
	# escalando progresivamente hasta un máximo de 50 diamantes (a los 750+ de daño)
	var bonus = int(float(damage) / 25.0)
	var base_d = clampi(20 + bonus, 20, 50)
	return GameData.scale_reward_by_difficulty(base_d, GameData.get_effective_battle_difficulty(), false)

func register_boss_damage(dmg: int) -> void:
	if dmg <= 0:
		return
	var prev_total = boss_damage_taken_total
	boss_damage_taken_total += dmg
	var prev_d = get_boss_diamond_rewards_for_damage(prev_total)
	var new_d = get_boss_diamond_rewards_for_damage(boss_damage_taken_total)
	var diff = new_d - prev_d
	if diff > 0:
		GameData.player_diamonds += diff
		GameData.save_profile()
		log_action(GameData.tr_text(
			"💎 [color=yellow]+%d Diamonds[/color] (%d DMG | %d/50)",
			"💎 [color=yellow]+%d Diamantes[/color] (%d DMG | %d/50)"
		) % [diff, boss_damage_taken_total, new_d], "PLAYER")

func is_crystal_onix_boss_battle() -> bool:
	var act_e = get_active_enemy()
	if act_e and (act_e.name == "Crystal Onix" or act_e.id == GameData.CRYSTAL_ONIX_ID):
		return true
	if not enemy_team.is_empty() and (enemy_team[0].name == "Crystal Onix" or enemy_team[0].id == GameData.CRYSTAL_ONIX_ID):
		return true
	if GameData.is_campaign_mode and GameData.campaign_submode == "CHAOS":
		var m_info = GameData.get_chaos_match_info(GameData.chaos_match_number)
		if m_info.get("is_boss", false):
			return true
	return false

# --- REFERENCIAS A NODOS ---
@onready var btn_back_menu: Button = find_child("BtnBackMenu", true, false)
@onready var btn_speed: Button = find_child("BtnSpeed", true, false)
@onready var battle_title_lbl: Label = find_child("BattleTitle", true, false)
@onready var floating_numbers_layer: Control = $FloatingNumbersLayer
var bgm_player: AudioStreamPlayer = null
var player_status_overlay: StatusFXOverlay = null
var enemy_status_overlay: StatusFXOverlay = null
var move_vfx_overlay: MoveVFXOverlay = null

const SPEED_LEVELS: Array[float] = [1.0, 1.5, 2.0, 3.0]
const SPEED_LABELS: Array[String] = ["⏩ 1x", "⏩ 1.5x", "⏩ 2x", "⏩ 3x"]

@onready var enemy_card_img: Control = $MainContainer/EnemySection/HBox/EnemyCard
@onready var enemy_type_icon: TextureRect = $MainContainer/EnemySection/HBox/Info/EnemyNameRow/EnemyTypeIcon
@onready var enemy_name_lbl: Label = $MainContainer/EnemySection/HBox/Info/EnemyNameRow/EnemyName
@onready var enemy_type_lbl: Label = $MainContainer/EnemySection/HBox/Info/EnemyType

@onready var enemy_bench_lbl: Label = $MainContainer/EnemySection/HBox/Info/EnemyBenchRow/EnemyBenchLbl
@onready var enemy_bench_cards: HBoxContainer = $MainContainer/EnemySection/HBox/Info/EnemyBenchRow/EnemyBenchCards
@onready var enemy_bench_1: PanelContainer = $MainContainer/EnemySection/HBox/Info/EnemyBenchRow/EnemyBenchCards/EnemyBench1
@onready var enemy_bench_2: PanelContainer = $MainContainer/EnemySection/HBox/Info/EnemyBenchRow/EnemyBenchCards/EnemyBench2
var enemy_bench_3: PanelContainer = null

@onready var enemy_hp_bar: ProgressBar = $MainContainer/EnemySection/HBox/Info/HPBox/HPBarRow/EnemyHPBar
@onready var enemy_hp_lbl: Label = $MainContainer/EnemySection/HBox/Info/HPBox/HPBarRow/EnemyHPLbl
@onready var enemy_energy_lbl: Label = $MainContainer/EnemySection/HBox/Info/EnemyEnergyLbl
@onready var enemy_status_lbl: Label = $MainContainer/EnemySection/HBox/Info/HPBox/HPTopRow/EnemyStatusLbl

@onready var enemy_log_panel: PanelContainer = find_child("EnemyLogPanel", true, false)
@onready var enemy_header_lbl: Label = find_child("EnemyHeaderLbl", true, false)
@onready var enemy_log_label: RichTextLabel = find_child("EnemyLogLabel", true, false)

@onready var neutral_log_panel: PanelContainer = find_child("NeutralLogPanel", true, false)
@onready var turn_badge: Label = find_child("TurnBadge", true, false)
@onready var global_log_label: RichTextLabel = find_child("GlobalLogLabel", true, false)

@onready var player_log_panel: PanelContainer = find_child("PlayerLogPanel", true, false)
@onready var player_header_lbl: Label = find_child("PlayerHeaderLbl", true, false)
@onready var player_log_label: RichTextLabel = find_child("PlayerLogLabel", true, false)
@onready var log_label: RichTextLabel = player_log_label

@onready var player_card_img: Control = $MainContainer/PlayerSection/HBox/PlayerCard
@onready var player_type_icon: TextureRect = $MainContainer/PlayerSection/HBox/Info/PlayerNameRow/PlayerTypeIcon
@onready var player_name_lbl: Label = $MainContainer/PlayerSection/HBox/Info/PlayerNameRow/PlayerName
@onready var player_type_lbl: Label = $MainContainer/PlayerSection/HBox/Info/PlayerType

@onready var player_bench_lbl: Label = $MainContainer/PlayerSection/HBox/Info/BenchRow/PlayerBenchLbl
@onready var btn_switch_1: Button = $MainContainer/PlayerSection/HBox/Info/BenchRow/SwitchButtons/BtnSwitch1
@onready var btn_switch_2: Button = $MainContainer/PlayerSection/HBox/Info/BenchRow/SwitchButtons/BtnSwitch2
var btn_switch_3: Button = null

# --- ESTADO MULTIJUGADOR CO-OP 2v2 ---
var pending_coop_actions: Array[Dictionary] = []
var is_waiting_for_coop_action: bool = false
var is_processing_coop_action: bool = false
var _coop_action_counter: int = 0
var _coop_partner_disconnected: bool = false

@onready var player_hp_bar: ProgressBar = $MainContainer/PlayerSection/HBox/Info/HPBox/HPBarRow/PlayerHPBar
@onready var player_hp_lbl: Label = $MainContainer/PlayerSection/HBox/Info/HPBox/HPBarRow/PlayerHPLbl
@onready var player_energy_lbl: Label = find_child("PlayerEnergyLbl", true, false)
@onready var player_exp_box: VBoxContainer = $MainContainer/PlayerSection/HBox/Info/PlayerExpBox
@onready var player_exp_bar: ProgressBar = $MainContainer/PlayerSection/HBox/Info/PlayerExpBox/PlayerExpBar
@onready var player_exp_lbl: Label = $MainContainer/PlayerSection/HBox/Info/PlayerExpBox/PlayerExpLbl
@onready var player_status_lbl: Label = $MainContainer/PlayerSection/HBox/Info/HPBox/HPTopRow/PlayerStatusLbl

@onready var move1_slots: BoxContainer = find_child("Move1Slots", true, false)
@onready var btn_move1: Button = find_child("BtnMove1", true, false)
@onready var move2_slots: BoxContainer = find_child("Move2Slots", true, false)
@onready var btn_move2: Button = find_child("BtnMove2", true, false)

var selected_energy_move1: int = -1
var selected_energy_move2: int = -1
@onready var chk_boost: CheckBox = find_child("ChkBoost", true, false)
@onready var btn_passive: Button = find_child("BtnPassive", true, false)
@onready var btn_recover: Button = find_child("BtnRecover", true, false)

@onready var game_over_panel: Control = $GameOverOverlay
@onready var game_over_card: PanelContainer = $GameOverOverlay/CenterBox/CardPanel
@onready var game_over_title: Label = $GameOverOverlay/CenterBox/CardPanel/Margin/VBox/Title
@onready var game_over_subtitle: Label = $GameOverOverlay/CenterBox/CardPanel/Margin/VBox/Subtitle
@onready var btn_restart: Button = $GameOverOverlay/CenterBox/CardPanel/Margin/VBox/ButtonsRow/BtnRestart
@onready var btn_game_over_menu: Button = $GameOverOverlay/CenterBox/CardPanel/Margin/VBox/ButtonsRow/BtnGameOverMenu

@onready var energy_modal: Control = $EnergyModal
@onready var energy_modal_panel: PanelContainer = $EnergyModal/CenterBox/Panel
@onready var energy_modal_icon: TextureRect = $EnergyModal/CenterBox/Panel/Margin/VBox/TitleRow/MoveIcon
@onready var energy_modal_title: Label = $EnergyModal/CenterBox/Panel/Margin/VBox/TitleRow/MoveTitle
@onready var energy_modal_target: Label = $EnergyModal/CenterBox/Panel/Margin/VBox/TargetLbl
@onready var energy_modal_prompt: Label = $EnergyModal/CenterBox/Panel/Margin/VBox/PromptLbl
@onready var energy_modal_options: VBoxContainer = $EnergyModal/CenterBox/Panel/Margin/VBox/OptionsList
@onready var btn_cancel_energy: Button = $EnergyModal/CenterBox/Panel/Margin/VBox/BtnCancelEnergy

@onready var btn_bag: Button = find_child("BtnBag", true, false)
@onready var bag_modal: Control = $BagModal
@onready var bag_panel: PanelContainer = $BagModal/CenterBox/Panel
@onready var bag_items_list: VBoxContainer = $BagModal/CenterBox/Panel/Margin/VBox/ItemsList
@onready var bag_targets_section: VBoxContainer = $BagModal/CenterBox/Panel/Margin/VBox/TargetsSection
@onready var bag_target_prompt: Label = $BagModal/CenterBox/Panel/Margin/VBox/TargetsSection/TargetPromptLbl
@onready var bag_targets_container: VBoxContainer = $BagModal/CenterBox/Panel/Margin/VBox/TargetsSection/TargetsContainer
@onready var btn_cancel_bag: Button = $BagModal/CenterBox/Panel/Margin/VBox/BtnCancelBag
var selected_bag_item: String = ""
var battle_bag_active_tab: String = "consumables" # "consumables" or "key_items"
var battle_bag_tab_bar: HBoxContainer = null
var btn_battle_tab_consumables: Button = null
var btn_battle_tab_key_items: Button = null
var battle_bag_capacity_lbl: Label = null
var btn_poke_flute: Button = null

func get_poke_flute_holder():
	for p in player_team:
		if p and p.held_item == "poke_flute":
			return p
	return null

func player_team_has_poke_flute() -> bool:
	return get_poke_flute_holder() != null

# --- TABLA DE EFECTIVIDADES POR TIPO ---
@onready var btn_type_chart: Button = find_child("BtnTypeChart", true, false)
@onready var type_chart_modal: Control = $TypeChartModal
@onready var type_chart_panel: PanelContainer = $TypeChartModal/CenterBox/Panel
@onready var btn_close_type_chart_x: Button = $TypeChartModal/CenterBox/Panel/Margin/VBox/TitleRow/BtnCloseTypeChartX
@onready var btn_close_type_chart_bottom: Button = $TypeChartModal/CenterBox/Panel/Margin/VBox/BtnCloseTypeChartBottom
@onready var type_chart_matchup_body: RichTextLabel = $TypeChartModal/CenterBox/Panel/Margin/VBox/MatchupPanel/MatchupMargin/MatchupVBox/MatchupBody
@onready var type_chart_matrix_grid: GridContainer = $TypeChartModal/CenterBox/Panel/Margin/VBox/GridPanel/GridMargin/MatrixScroll/MatrixGrid
@onready var type_chart_detail_lbl: RichTextLabel = $TypeChartModal/CenterBox/Panel/Margin/VBox/DetailPanel/DetailMargin/DetailLbl
@onready var type_chart_matchup_panel: PanelContainer = $TypeChartModal/CenterBox/Panel/Margin/VBox/MatchupPanel
@onready var type_chart_grid_panel: PanelContainer = $TypeChartModal/CenterBox/Panel/Margin/VBox/GridPanel
@onready var type_chart_detail_panel: PanelContainer = $TypeChartModal/CenterBox/Panel/Margin/VBox/DetailPanel
@onready var type_chart_inc_panel: PanelContainer = $TypeChartModal/CenterBox/Panel/Margin/VBox/IncPanel

# --- ANIMACIÓN DE EVOLUCIÓN EN COMBATE ---
@onready var evolution_modal: Control = $EvolutionModal
@onready var evo_card_panel: PanelContainer = $EvolutionModal/CenterBox/CardPanel
@onready var evo_title: Label = $EvolutionModal/CenterBox/CardPanel/Margin/VBox/Title
@onready var evo_status_text: Label = $EvolutionModal/CenterBox/CardPanel/Margin/VBox/StatusText
@onready var evo_sprite: TextureRect = $EvolutionModal/CenterBox/CardPanel/Margin/VBox/SpriteBox/PkmnSprite
@onready var evo_heal_row: HBoxContainer = $EvolutionModal/CenterBox/CardPanel/Margin/VBox/HealBadgeRow
@onready var evo_heal_label: Label = $EvolutionModal/CenterBox/CardPanel/Margin/VBox/HealBadgeRow/HealLabel
@onready var evo_hp_bar: ProgressBar = $EvolutionModal/CenterBox/CardPanel/Margin/VBox/HpBar
@onready var evo_hp_text: Label = $EvolutionModal/CenterBox/CardPanel/Margin/VBox/HpText
@onready var evo_btn_continue: Button = $EvolutionModal/CenterBox/CardPanel/Margin/VBox/BtnContinueEvo

# --- MODAL DE AJUSTES EN COMBATE (SETTINGS & BATTLE LOG) ---
@onready var btn_settings: Button = find_child("BtnSettings", true, false)
@onready var battle_settings_modal: Control = $BattleSettingsModal
@onready var settings_panel: PanelContainer = $BattleSettingsModal/CenterBox/Panel
@onready var settings_title_lbl: Label = $BattleSettingsModal/CenterBox/Panel/Margin/VBox/TitleRow/TitleLbl
@onready var settings_main_view: VBoxContainer = $BattleSettingsModal/CenterBox/Panel/Margin/VBox/MainView
@onready var settings_battle_log_view: VBoxContainer = $BattleSettingsModal/CenterBox/Panel/Margin/VBox/BattleLogView
@onready var btn_close_settings_x: Button = $BattleSettingsModal/CenterBox/Panel/Margin/VBox/TitleRow/BtnCloseSettingsX
@onready var btn_close_settings_bottom: Button = $BattleSettingsModal/CenterBox/Panel/Margin/VBox/MainView/BtnCloseSettingsBottom
@onready var btn_toggle_lang: Button = $BattleSettingsModal/CenterBox/Panel/Margin/VBox/MainView/LangRow/BtnToggleLang
@onready var btn_mute_bgm: Button = $BattleSettingsModal/CenterBox/Panel/Margin/VBox/MainView/BgmRow/BtnMuteBgm
@onready var btn_mute_sfx: Button = $BattleSettingsModal/CenterBox/Panel/Margin/VBox/MainView/SfxRow/BtnMuteSfx
@onready var btn_open_battle_log_settings: Button = $BattleSettingsModal/CenterBox/Panel/Margin/VBox/MainView/BtnOpenBattleLogSettings
@onready var btn_back_from_log_settings: Button = $BattleSettingsModal/CenterBox/Panel/Margin/VBox/BattleLogView/BtnBackFromLogSettings
@onready var slider_max_msg: HSlider = $BattleSettingsModal/CenterBox/Panel/Margin/VBox/BattleLogView/MaxMsgRow/SliderMaxMsg
@onready var lbl_max_msg_val: Label = $BattleSettingsModal/CenterBox/Panel/Margin/VBox/BattleLogView/MaxMsgRow/LblMaxMsgVal
@onready var slider_fade: HSlider = $BattleSettingsModal/CenterBox/Panel/Margin/VBox/BattleLogView/FadeRow/SliderFade
@onready var lbl_fade_val: Label = $BattleSettingsModal/CenterBox/Panel/Margin/VBox/BattleLogView/FadeRow/LblFadeVal
@onready var lbl_fade_desc: Label = $BattleSettingsModal/CenterBox/Panel/Margin/VBox/BattleLogView/LblFadeDesc
@onready var lbl_dynamic_font_info: Label = $BattleSettingsModal/CenterBox/Panel/Margin/VBox/BattleLogView/LblDynamicFontInfo if has_node("BattleSettingsModal/CenterBox/Panel/Margin/VBox/BattleLogView/LblDynamicFontInfo") else null
var current_evo_tween: Tween = null
var current_evo_finish_cb: Callable = Callable()
var completed_evolutions_this_battle: Array[Dictionary] = []

var enemy_trainer_name: String = ""

func _is_coop_battle() -> bool:
	return GameData.is_online_coop_mode and GameData.campaign_submode == "COOP"

func _is_my_coop_turn() -> bool:
	if not _is_coop_battle():
		return true
	var ap = get_active_player()
	if not ap:
		return OnlineManager.coop_my_role == "HOST"
	return str(ap.get_meta("owner_role", "HOST")) == OnlineManager.coop_my_role

func _get_active_coop_owner_name() -> String:
	var ap = get_active_player()
	if ap and ap.has_meta("owner_name"):
		return str(ap.get_meta("owner_name"))
	return get_player_trainer_name()

func _sync_coop_my_team_from_battle() -> void:
	if not _is_coop_battle():
		return
	var my_role = OnlineManager.coop_my_role
	var updated: Array = []
	for pkmn in player_team:
		if not pkmn:
			continue
		if str(pkmn.get_meta("owner_role", "HOST")) != my_role:
			continue
		var slot_idx = int(pkmn.get_meta("owner_slot", updated.size()))
		var base_entry: Dictionary = {}
		if slot_idx >= 0 and slot_idx < GameData.coop_my_team_state.size():
			base_entry = GameData.coop_my_team_state[slot_idx].duplicate(true)
		base_entry["id"] = pkmn.id
		base_entry["name"] = pkmn.name
		base_entry["stage"] = pkmn.stage
		base_entry["type"] = pkmn.type
		base_entry["speed"] = pkmn.speed
		base_entry["texture_path"] = pkmn.texture_path
		base_entry["max_hp"] = pkmn.max_hp
		base_entry["current_hp"] = max(0, pkmn.current_hp)
		base_entry["current_exp"] = pkmn.current_exp
		base_entry["max_exp"] = pkmn.get_required_exp()
		base_entry["burn_turns"] = pkmn.burn_turns
		base_entry["is_poisoned"] = pkmn.is_poisoned
		base_entry["is_flinched"] = pkmn.is_flinched
		base_entry["held_item"] = pkmn.held_item
		updated.append(GameData.normalize_campaign_pokemon_state(base_entry))
	if not updated.is_empty():
		GameData.coop_my_team_state = updated

func get_player_trainer_name() -> String:
	if _is_coop_battle():
		return _get_active_coop_owner_name()
	var pname = GameData.profile_name.strip_edges()
	if pname.is_empty() or pname.to_lower() == "trainer":
		return "Entrenador" if GameData.is_spanish() else "Trainer"
	return pname

func get_enemy_trainer_name() -> String:
	var is_sp = GameData.is_spanish()
	if _is_coop_battle():
		var m_info = _CoopData.get_match_info(GameData.coop_adventure_id, GameData.coop_match_number, is_sp, GameData.coop_boss_legendary_id, GameData.coop_duo_champion_key, GameData)
		return str(m_info.get("title", "Rival Co-op"))
	if GameData.is_tutorial_mode and not GameData.is_campaign_mode:
		return "Prof. Oak"
	if GameData.is_online_pvp:
		if not GameData.online_rival_name.is_empty():
			return GameData.online_rival_name
		return "Rival Online" if is_sp else "Online Rival"
	if GameData.is_campaign_mode:
		if GameData.campaign_submode == "LAKE_OF_RAGE":
			return "Gyarados Rojo" if is_sp else "Red Gyarados"
		elif GameData.campaign_submode == "PSYCHIC_DUEL":
			match GameData.psychic_duel_current_round:
				1:
					return "Guardianes Clónicos" if is_sp else "Cloned Guardians"
				2:
					return "Mew Místico" if is_sp else "Mystic Mew"
				3:
					return "Mewtwo Enfurecido" if is_sp else "Enraged Mewtwo"
				_:
					return "Mewtwo Enfurecido" if is_sp else "Enraged Mewtwo"
		elif GameData.campaign_submode == "CELESTIAL_FLIGHT":
			match GameData.celestial_flight_current_round:
				1:
					return "Trío Alado" if is_sp else "Winged Trio"
				2:
					return "Aves Legendarias" if is_sp else "Legendary Birds"
				3:
					return "Señores Celestiales" if is_sp else "Celestial Lords"
				_:
					return "Señores Celestiales" if is_sp else "Celestial Lords"
		elif GameData.campaign_submode == "PRIMAL_CALL":
			match GameData.primal_call_current_round:
				1:
					return "Team Magma"
				2:
					return "Team Aqua"
				3:
					return "Titanes del Clima" if is_sp else "Weather Titans"
				4:
					return "Señores del Cosmos" if is_sp else "Cosmic Lords"
				_:
					return "Llamado Primigenio" if is_sp else "Primal Calling"
		elif GameData.campaign_submode == "CHAOS":
			var match_info = GameData.get_chaos_match_info(GameData.chaos_match_number)
			if match_info.get("is_boss", false):
				return "Onix Cristal" if is_sp else "Crystal Onix"
			return "Guardián del Caos" if is_sp else "Chaos Guardian"
		elif GameData.campaign_submode == "ADVENTURE":
			var stage_info = GameData.get_adventure_stage_info(GameData.adventure_current_episode, GameData.adventure_current_stage)
			var tname = str(stage_info.get("trainer_name_es" if is_sp else "trainer_name", stage_info.get("trainer_name", "")))
			if not tname.is_empty():
				return tname
			return "Entrenador Rival" if is_sp else "Rival Trainer"
		elif GameData.campaign_submode == "CHAMPIONSHIP":
			var m_info = GameData.get_championship_match_info(GameData.championship_match_number)
			var tname = str(m_info.get("trainer_name_es" if is_sp else "trainer_name", m_info.get("trainer_name", "")))
			var ttitle = str(m_info.get("trainer_title_es" if is_sp else "trainer_title", m_info.get("trainer_title", "")))
			if not tname.is_empty():
				return ("%s %s" % [ttitle, tname]).strip_edges() if not ttitle.is_empty() else tname
			return "Campeón Rival" if is_sp else "Rival Champion"
		else:
			match GameData.campaign_match_number:
				1: return "Joven Tristán" if is_sp else "Youngster Tristan"
				2: return "Cazabichos Sammy" if is_sp else "Bug Catcher Sammy"
				3: return "Campista Drew" if is_sp else "Camper Drew"
				4: return "Entrenador Guay Allen" if is_sp else "Cooltrainer Allen"
				5: return "Chica Lisa" if is_sp else "Lass Lisa"
				6: return "As del Duelo Roy" if is_sp else "Ace Trainer Roy"
				7: return "Veterano Marcus" if is_sp else "Veteran Marcus"
				8: return "Líder Retador Gary" if is_sp else "Rival Gary"
				9: return "Finalista Élite Bruno" if is_sp else "Elite Finalist Bruno"
				10:
					var champ = GameData.get_active_stadium_champion()
					return str(champ.get("name_es" if is_sp else "name_en", "Campeón de la Liga" if is_sp else "League Champion"))
				_: return "Entrenador del Torneo" if is_sp else "Tournament Trainer"
	if not enemy_trainer_name.is_empty():
		return enemy_trainer_name
	var e = get_active_enemy()
	if enemy_team.size() == 1 and e and not e.name.is_empty():
		return e.name
	return "Entrenador Rival" if is_sp else "Rival Trainer"

# --- TUTORIAL DE COMBATE ---
var tutorial_callout_modal: Control = null
var tutorial_callout_badge_lbl: Label = null
var tutorial_callout_title_lbl: Label = null
var tutorial_callout_text_lbl: RichTextLabel = null
var btn_tutorial_callout_next: Button = null
var tutorial_callout_callback: Callable = Callable()
var tutorial_steps_shown: Dictionary = {}

var type_chart_cell_buttons: Dictionary = {}

const TYPE_CHART_ORDER = [
	"NORMAL", "FIRE", "WATER", "GRASS", "ELECTRIC", "ICE",
	"FIGHTING", "POISON", "GROUND", "FLYING", "PSYCHIC", "BUG",
	"ROCK", "GHOST", "DRAGON", "DARK", "STEEL", "FAIRY"
]

const TYPE_NAMES_EN = {
	"NORMAL": "NORMAL",
	"FIRE": "FIRE",
	"WATER": "WATER",
	"GRASS": "GRASS",
	"ELECTRIC": "ELECTRIC",
	"THUNDER": "ELECTRIC",
	"ICE": "ICE",
	"FIGHTING": "FIGHTING",
	"POISON": "POISON",
	"GROUND": "GROUND",
	"FLYING": "FLYING",
	"PSYCHIC": "PSYCHIC",
	"BUG": "BUG",
	"ROCK": "ROCK",
	"GHOST": "GHOST",
	"DRAGON": "DRAGON",
	"DARK": "DARK",
	"STEEL": "STEEL",
	"FAIRY": "FAIRY"
}

func _ready() -> void:
	btn_back_menu.pressed.connect(_on_back_menu_pressed)
	btn_game_over_menu.pressed.connect(_on_return_to_menu)
	btn_move1.pressed.connect(_on_move1_pressed)
	btn_move2.pressed.connect(_on_move2_pressed)
	chk_boost.visible = false
	chk_boost.toggled.connect(_on_boost_toggled)
	btn_passive.pressed.connect(_on_passive_pressed)
	btn_recover.pressed.connect(_on_recover_pressed)
	btn_switch_1.pressed.connect(func(): _on_switch_pressed(0))
	btn_switch_2.pressed.connect(func(): _on_switch_pressed(1))
	if btn_switch_2 and btn_switch_2.get_parent():
		btn_switch_3 = btn_switch_2.duplicate() as Button
		btn_switch_3.name = "BtnSwitch3"
		btn_switch_3.visible = false
		btn_switch_2.get_parent().add_child(btn_switch_3)
		btn_switch_3.pressed.connect(func(): _on_switch_pressed(2))
	if enemy_bench_2 and enemy_bench_2.get_parent():
		enemy_bench_3 = enemy_bench_2.duplicate() as PanelContainer
		enemy_bench_3.name = "EnemyBench3"
		enemy_bench_3.visible = false
		enemy_bench_2.get_parent().add_child(enemy_bench_3)
	btn_restart.pressed.connect(start_new_game)
	btn_cancel_energy.pressed.connect(func(): energy_modal.visible = false)
	energy_modal.visible = false
	
	btn_bag.pressed.connect(_on_bag_pressed)
	btn_cancel_bag.pressed.connect(func(): bag_modal.visible = false)
	bag_modal.visible = false
	_setup_poke_flute_button()
	
	if btn_back_menu:
		btn_back_menu.text = "⬅ SALIR" if GameData.is_spanish() else "⬅ LEAVE"
	if btn_type_chart:
		btn_type_chart.text = "⚖️ Tipos" if GameData.is_spanish() else "⚖️ Types"
	if btn_bag:
		btn_bag.text = "🎒 Mochila" if GameData.is_spanish() else "🎒 Bag"
	
	if btn_type_chart:
		btn_type_chart.pressed.connect(_on_type_chart_pressed)
	if btn_close_type_chart_x:
		btn_close_type_chart_x.pressed.connect(func(): type_chart_modal.visible = false)
	if btn_close_type_chart_bottom:
		btn_close_type_chart_bottom.pressed.connect(func(): type_chart_modal.visible = false)
	if type_chart_modal:
		type_chart_modal.visible = false
	_build_type_chart_matrix()
	
	# Asegurar z_index elevado en todos los modales para que ningún gráfico de cartas (lupa 🔍, status FX o foils) se sobreponga
	if floating_numbers_layer: floating_numbers_layer.z_index = 10
	if energy_modal: energy_modal.z_index = 40
	if bag_modal: bag_modal.z_index = 40
	if type_chart_modal: type_chart_modal.z_index = 45
	if battle_settings_modal: battle_settings_modal.z_index = 50
	if evolution_modal: evolution_modal.z_index = 60
	if game_over_panel: game_over_panel.z_index = 75
	
	if btn_settings:
		btn_settings.pressed.connect(_on_settings_button_pressed)
	if btn_close_settings_x:
		btn_close_settings_x.pressed.connect(_close_battle_settings)
	if btn_close_settings_bottom:
		btn_close_settings_bottom.pressed.connect(_close_battle_settings)
	if btn_toggle_lang:
		btn_toggle_lang.pressed.connect(_on_battle_toggle_language)
	if btn_mute_bgm:
		btn_mute_bgm.pressed.connect(_on_battle_toggle_mute_bgm)
	if btn_mute_sfx:
		btn_mute_sfx.pressed.connect(_on_battle_toggle_mute_sfx)
	if btn_open_battle_log_settings:
		btn_open_battle_log_settings.pressed.connect(_on_open_battle_log_settings_pressed)
	if btn_back_from_log_settings:
		btn_back_from_log_settings.pressed.connect(_on_back_from_log_settings_pressed)
	if slider_max_msg:
		slider_max_msg.value_changed.connect(_on_slider_max_msg_changed)
	if slider_fade:
		slider_fade.value_changed.connect(_on_slider_fade_changed)
	if battle_settings_modal:
		battle_settings_modal.visible = false
	_setup_battle_settings_visual_polish()
	_update_combat_log_headers()
	
	if battle_title_lbl:
		battle_title_lbl.clip_text = true
		battle_title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if enemy_type_lbl:
		enemy_type_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if player_type_lbl:
		player_type_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not GameData.language_changed.is_connected(_on_battle_language_changed):
		GameData.language_changed.connect(_on_battle_language_changed)
	if not GameData.ui_frame_changed.is_connected(_on_battle_ui_frame_changed):
		GameData.ui_frame_changed.connect(_on_battle_ui_frame_changed)
	
	var em_sb = StyleBoxFlat.new()
	em_sb.bg_color = Color("#121722")
	em_sb.border_color = Color("#384860")
	em_sb.set_border_width_all(2)
	em_sb.set_corner_radius_all(10)
	energy_modal_panel.add_theme_stylebox_override("panel", em_sb)
	
	var bm_sb = StyleBoxFlat.new()
	bm_sb.bg_color = Color("#121722")
	bm_sb.border_color = Color("#4caf50")
	bm_sb.set_border_width_all(2)
	bm_sb.set_corner_radius_all(10)
	bag_panel.add_theme_stylebox_override("panel", bm_sb)
	if bag_panel:
		var bag_w: float = minf(460.0, get_viewport_rect().size.x - 20.0)
		bag_panel.custom_minimum_size = Vector2(bag_w, 0)
	if type_chart_panel:
		var tc_w: float = minf(460.0, get_viewport_rect().size.x - 20.0)
		type_chart_panel.custom_minimum_size = Vector2(tc_w, 0)
	
	# Estilo para EvolutionModal
	if evolution_modal:
		evolution_modal.visible = false
		var evo_sb = StyleBoxFlat.new()
		evo_sb.bg_color = Color("#101726")
		evo_sb.border_color = Color("#f59e0b")
		evo_sb.set_border_width_all(3)
		evo_sb.set_corner_radius_all(12)
		evo_sb.shadow_size = 18
		evo_sb.shadow_offset = Vector2(0, 6)
		evo_sb.shadow_color = Color(0, 0, 0, 0.85)
		if evo_card_panel:
			evo_card_panel.add_theme_stylebox_override("panel", evo_sb)
			
		var hp_bg = StyleBoxFlat.new()
		hp_bg.bg_color = Color("#1e293b")
		hp_bg.set_corner_radius_all(4)
		
		var hp_fill = StyleBoxFlat.new()
		hp_fill.bg_color = Color("#22c55e")
		hp_fill.set_corner_radius_all(4)
		
		if evo_hp_bar:
			evo_hp_bar.add_theme_stylebox_override("background", hp_bg)
			evo_hp_bar.add_theme_stylebox_override("fill", hp_fill)
			
		if evo_btn_continue:
			var btn_sb = StyleBoxFlat.new()
			btn_sb.bg_color = Color("#1e293b")
			btn_sb.border_color = Color("#60a5fa")
			btn_sb.set_border_width_all(2)
			btn_sb.set_corner_radius_all(8)
			btn_sb.content_margin_left = 14
			btn_sb.content_margin_right = 14
			btn_sb.content_margin_top = 6
			btn_sb.content_margin_bottom = 6
			evo_btn_continue.add_theme_stylebox_override("normal", btn_sb)
			evo_btn_continue.add_theme_stylebox_override("hover", btn_sb)
			evo_btn_continue.add_theme_stylebox_override("pressed", btn_sb)
			evo_btn_continue.pressed.connect(_on_evo_continue_pressed)
	
	_setup_battle_hud_theme()
	
	# BGM aleatorio de combate (se mantiene en loop hasta cambiar de escena)
	bgm_player = AudioStreamPlayer.new()
	bgm_player.name = "BattleBGMPlayer"
	add_child(bgm_player)
	GameData.play_random_bgm_on_player(bgm_player, "BATTLE")
		
	if btn_speed:
		btn_speed.pressed.connect(_on_speed_toggle_pressed)
		if GameData.is_online_pvp or _is_coop_battle():
			btn_speed.disabled = true
			btn_speed.text = "🔒 1x"
			btn_speed.tooltip_text = "Speed locked to 1x in online mode"
			Engine.time_scale = 1.0
		else:
			var s_idx = clampi(GameData.battle_speed_index, 0, SPEED_LEVELS.size() - 1)
			Engine.time_scale = SPEED_LEVELS[s_idx]
			btn_speed.text = SPEED_LABELS[s_idx]
			
	if GameData.is_online_pvp:
		OnlineManager.start_polling(1.0)
		if not OnlineManager.opponent_action_received.is_connected(_on_online_opponent_action):
			OnlineManager.opponent_action_received.connect(_on_online_opponent_action)
		if not OnlineManager.opponent_left_or_surrendered.is_connected(_on_online_opponent_surrender):
			OnlineManager.opponent_left_or_surrendered.connect(_on_online_opponent_surrender)
	if _is_coop_battle():
		pending_coop_actions.clear()
		is_waiting_for_coop_action = false
		is_processing_coop_action = false
		_coop_action_counter = 0
		_coop_partner_disconnected = false
		if not OnlineManager.coop_action_received.is_connected(_on_coop_action_received):
			OnlineManager.coop_action_received.connect(_on_coop_action_received)
		if not OnlineManager.coop_partner_left.is_connected(_on_coop_partner_left):
			OnlineManager.coop_partner_left.connect(_on_coop_partner_left)
	_vfx_rng.randomize()
	
	if enemy_card_img:
		enemy_card_img.custom_minimum_size = Vector2(130, 200)
		enemy_card_img.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if player_card_img:
		player_card_img.custom_minimum_size = Vector2(130, 200)
		player_card_img.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	
	_setup_status_overlays()
	_setup_details_inspector_modal()
	start_new_game()

func _setup_status_overlays() -> void:
	if player_card_img and not player_status_overlay:
		player_status_overlay = StatusFXOverlay.new()
		player_status_overlay.size = player_card_img.size
		player_status_overlay.z_as_relative = true
		player_status_overlay.z_index = 2
		player_card_img.add_child(player_status_overlay)
	if enemy_card_img and not enemy_status_overlay:
		enemy_status_overlay = StatusFXOverlay.new()
		enemy_status_overlay.size = enemy_card_img.size
		enemy_status_overlay.z_as_relative = true
		enemy_status_overlay.z_index = 2
		enemy_card_img.add_child(enemy_status_overlay)
	if not move_vfx_overlay:
		move_vfx_overlay = MoveVFXOverlay.new()
		move_vfx_overlay.name = "MoveVFXOverlay"
		move_vfx_overlay.z_index = 9
		add_child(move_vfx_overlay)
	_setup_battle_modals_readability()

func _setup_battle_modals_readability() -> void:
	if type_chart_matrix_grid:
		type_chart_matrix_grid.set_meta("skip_readability_scale", true)
	for child in get_children():
		if child is Control and _is_battle_modal_node(child):
			_UIStyle.attach_auto_readability(child, 13, 12)
	if not child_entered_tree.is_connected(_on_battle_child_entered_readability):
		child_entered_tree.connect(_on_battle_child_entered_readability)

func _is_battle_modal_node(node: Node) -> bool:
	if not (node is Control):
		return false
	var n: String = str(node.name).to_lower()
	return ("modal" in n) or ("popup" in n) or ("dialog" in n) or ("guide" in n) or ("callout" in n) or ("result" in n) or ("overlay_victory" in n)

func _on_battle_child_entered_readability(node: Node) -> void:
	if _is_battle_modal_node(node):
		_UIStyle.attach_auto_readability(node as Control, 13, 12)

# --- MODAL DE DETALLES DE POKÉMON Y MOVIMIENTOS EN COMBATE ---
var details_modal: Control
var details_tab_player_btn: Button
var details_tab_enemy_btn: Button
var details_scroll: ScrollContainer
var details_content_box: VBoxContainer
var details_is_enemy_selected: bool = false

func _setup_details_inspector_modal() -> void:
	if details_modal:
		return
		
	# 1. Botón Info en TopBar
	var top_bar = get_node_or_null("MainContainer/TopBar")
	if top_bar and not top_bar.get_node_or_null("BtnDetailsInfo"):
		var btn_info = Button.new()
		btn_info.name = "BtnDetailsInfo"
		btn_info.text = "📜 Info"
		btn_info.custom_minimum_size = Vector2(64, 30)
		btn_info.add_theme_font_size_override("font_size", 11)
		btn_info.pressed.connect(func():
			show_pokemon_details(get_active_player(), false)
		)
		top_bar.add_child(btn_info)
		top_bar.move_child(btn_info, 3)
		
	# 2. Hacer las cartas interactivas para abrir inspector al hacer clic o pulsar la lupa
	if player_card_img:
		player_card_img.mouse_filter = Control.MOUSE_FILTER_STOP
		player_card_img.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		if not player_card_img.gui_input.is_connected(_on_player_card_clicked):
			player_card_img.gui_input.connect(_on_player_card_clicked)
		if player_card_img.has_signal("inspect_requested"):
			if not player_card_img.inspect_requested.is_connected(_on_player_inspect_pressed):
				player_card_img.inspect_requested.connect(_on_player_inspect_pressed)
			
	if enemy_card_img:
		enemy_card_img.mouse_filter = Control.MOUSE_FILTER_STOP
		enemy_card_img.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		if not enemy_card_img.gui_input.is_connected(_on_enemy_card_clicked):
			enemy_card_img.gui_input.connect(_on_enemy_card_clicked)
		if enemy_card_img.has_signal("inspect_requested"):
			if not enemy_card_img.inspect_requested.is_connected(_on_enemy_inspect_pressed):
				enemy_card_img.inspect_requested.connect(_on_enemy_inspect_pressed)

	# 3. Construcción del modal
	details_modal = Control.new()
	details_modal.name = "CombatDetailsModal"
	details_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	details_modal.visible = false
	details_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	details_modal.z_index = 50
	add_child(details_modal)
	
	# Backdrop oscuro
	var backdrop = ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.02, 0.04, 0.08, 0.82)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	backdrop.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			details_modal.visible = false
	)
	details_modal.add_child(backdrop)
	
	# CenterContainer
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	details_modal.add_child(center)
	
	# PanelContainer
	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(430, 560)
	var p_sb = StyleBoxFlat.new()
	p_sb.bg_color = Color(0.08, 0.11, 0.17, 0.98)
	p_sb.border_color = Color(0.24, 0.44, 0.72, 0.9)
	p_sb.set_border_width_all(2)
	p_sb.set_corner_radius_all(10)
	p_sb.shadow_color = Color(0, 0, 0, 0.75)
	p_sb.shadow_size = 14
	panel.add_theme_stylebox_override("panel", p_sb)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	center.add_child(panel)
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	panel.add_child(margin)
	
	var main_vbox = VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 10)
	margin.add_child(main_vbox)
	
	# Header Row
	var header_row = HBoxContainer.new()
	main_vbox.add_child(header_row)
	
	var title_lbl = Label.new()
	title_lbl.text = "📜 POKÉMON & MOVES DETAILS"
	title_lbl.add_theme_font_size_override("font_size", 14)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(title_lbl)
	
	var close_btn = Button.new()
	close_btn.text = "✖"
	close_btn.custom_minimum_size = Vector2(30, 28)
	close_btn.pressed.connect(func(): details_modal.visible = false)
	header_row.add_child(close_btn)
	
	# Tabs Row (Tu Pokémon vs Rival)
	var tabs_row = HBoxContainer.new()
	tabs_row.add_theme_constant_override("separation", 8)
	main_vbox.add_child(tabs_row)
	
	details_tab_player_btn = Button.new()
	details_tab_player_btn.text = "🟢 Your Pokémon"
	details_tab_player_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details_tab_player_btn.custom_minimum_size = Vector2(0, 32)
	details_tab_player_btn.pressed.connect(func():
		show_pokemon_details(get_active_player(), false)
	)
	tabs_row.add_child(details_tab_player_btn)
	
	details_tab_enemy_btn = Button.new()
	details_tab_enemy_btn.text = "🔴 Rival's Pokémon"
	details_tab_enemy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details_tab_enemy_btn.custom_minimum_size = Vector2(0, 32)
	details_tab_enemy_btn.pressed.connect(func():
		show_pokemon_details(get_active_enemy(), true)
	)
	tabs_row.add_child(details_tab_enemy_btn)
	
	# ScrollContainer para contenido
	details_scroll = ScrollContainer.new()
	details_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	details_scroll.custom_minimum_size = Vector2(0, 420)
	details_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	main_vbox.add_child(details_scroll)
	
	details_content_box = VBoxContainer.new()
	details_content_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details_content_box.add_theme_constant_override("separation", 10)
	details_scroll.add_child(details_content_box)
	
	# Botón inferior para cerrar
	var bot_close = Button.new()
	bot_close.text = GameData.tr_text("Close", "Cerrar")
	bot_close.custom_minimum_size = Vector2(0, 32)
	bot_close.pressed.connect(func(): details_modal.visible = false)
	main_vbox.add_child(bot_close)

func _on_player_card_clicked(event: InputEvent) -> void:
	if (game_over_panel and game_over_panel.visible) or (evolution_modal and evolution_modal.visible):
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		show_pokemon_details(get_active_player(), false)

func _on_enemy_card_clicked(event: InputEvent) -> void:
	if (game_over_panel and game_over_panel.visible) or (evolution_modal and evolution_modal.visible):
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		show_pokemon_details(get_active_enemy(), true)

func _on_player_inspect_pressed() -> void:
	if (game_over_panel and game_over_panel.visible) or (evolution_modal and evolution_modal.visible):
		return
	show_pokemon_details(get_active_player(), false)

func _on_enemy_inspect_pressed() -> void:
	if (game_over_panel and game_over_panel.visible) or (evolution_modal and evolution_modal.visible):
		return
	show_pokemon_details(get_active_enemy(), true)

func show_pokemon_details(pkmn, is_enemy: bool = false) -> void:
	if (game_over_panel and game_over_panel.visible) or (evolution_modal and evolution_modal.visible):
		return
	if not details_modal:
		_setup_details_inspector_modal()
	if not pkmn:
		return
		
	details_is_enemy_selected = is_enemy
	details_tab_player_btn.modulate = Color(1.0, 1.0, 1.0, 1.0) if not is_enemy else Color(0.65, 0.65, 0.7, 0.7)
	details_tab_enemy_btn.modulate = Color(1.0, 1.0, 1.0, 1.0) if is_enemy else Color(0.65, 0.65, 0.7, 0.7)
	
	# Limpiar contenido anterior
	for c in details_content_box.get_children():
		c.queue_free()
		
	var active_p = get_active_player()
	var active_e = get_active_enemy()
	var opponent = active_p if is_enemy else active_e
	
	# 1. Header Card (Overview)
	var header_panel = PanelContainer.new()
	var hp_sb = StyleBoxFlat.new()
	hp_sb.bg_color = Color(0.12, 0.16, 0.24, 0.9)
	hp_sb.border_color = Color(0.25, 0.45, 0.7, 0.6)
	hp_sb.set_border_width_all(1)
	hp_sb.set_corner_radius_all(8)
	header_panel.add_theme_stylebox_override("panel", hp_sb)
	details_content_box.add_child(header_panel)
	
	var hp_margin = MarginContainer.new()
	hp_margin.add_theme_constant_override("margin_left", 8)
	hp_margin.add_theme_constant_override("margin_right", 8)
	hp_margin.add_theme_constant_override("margin_top", 8)
	hp_margin.add_theme_constant_override("margin_bottom", 8)
	header_panel.add_child(hp_margin)
	
	var hp_hbox = HBoxContainer.new()
	hp_hbox.add_theme_constant_override("separation", 10)
	hp_margin.add_child(hp_hbox)
	
	# Miniatura del Pokémon
	var card_rect = TextureRect.new()
	card_rect.custom_minimum_size = Vector2(72, 100)
	card_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex = GameData.get_pokemon_texture(pkmn.texture_path)
	if tex: card_rect.texture = tex
	hp_hbox.add_child(card_rect)
	
	# Datos del Pokémon
	var info_vbox = VBoxContainer.new()
	info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vbox.add_theme_constant_override("separation", 3)
	hp_hbox.add_child(info_vbox)
	
	# Fila Nombre + Tipo
	var name_row = HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 6)
	info_vbox.add_child(name_row)
	
	var type_ico = TextureRect.new()
	type_ico.custom_minimum_size = Vector2(18, 18)
	type_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	type_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	type_ico.texture = GameData.get_type_icon_texture(pkmn.type)
	name_row.add_child(type_ico)
	
	var name_lbl = Label.new()
	name_lbl.text = pkmn.name
	name_lbl.add_theme_font_size_override("font_size", 14)
	name_lbl.add_theme_color_override("font_color", Color.WHITE)
	name_row.add_child(name_lbl)
	
	var stage_lbl = Label.new()
	var lvl_num = int(pkmn.level) if ("level" in pkmn) else 1
	var upg_badge = GameData.format_pokemon_upgrade_badge(pkmn, false)
	stage_lbl.text = "• %s • %s" % [pkmn.stage, upg_badge]
	stage_lbl.add_theme_font_size_override("font_size", 11)
	stage_lbl.add_theme_color_override("font_color", Color("#ffd54f") if lvl_num > 1 else Color(0.75, 0.88, 0.98))
	name_row.add_child(stage_lbl)
	
	# HP & Energy & Attack & Defense & Speed
	var eff_atk = pkmn.get_effective_attack() if (pkmn is Object and pkmn.has_method("get_effective_attack")) else (pkmn.get("attack", 10) if (pkmn is Dictionary and "attack" in pkmn) else 10)
	var eff_def = pkmn.get_effective_defense() if (pkmn is Object and pkmn.has_method("get_effective_defense")) else (pkmn.get("defense", 10) if (pkmn is Dictionary and "defense" in pkmn) else 10)
	var stats_lbl = Label.new()
	var acc_mod = pkmn.temp_accuracy_mod if ("temp_accuracy_mod" in pkmn) else 0
	var eva_mod = pkmn.temp_evasion_mod if ("temp_evasion_mod" in pkmn) else 0
	var acc_txt = "   🎯 ACC: %+d%%" % acc_mod if acc_mod != 0 else ""
	var eva_txt = "   💨 EVA: %+d%%" % eva_mod if eva_mod != 0 else ""
	stats_lbl.text = "❤️ HP: %d / %d   ⚡ EN: %d / %d   👟 SPD: %d   ⚔️ ATK: %d   🛡️ DEF: %d%s%s" % [
		pkmn.current_hp, pkmn.max_hp, pkmn.current_energy, pkmn.max_energy,
		get_pokemon_effective_speed(pkmn, opponent), eff_atk, eff_def,
		acc_txt, eva_txt
	]
	stats_lbl.add_theme_font_size_override("font_size", 11)
	stats_lbl.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0))
	info_vbox.add_child(stats_lbl)
	
	# Weakness & Resistances
	var eff_resists = GameData.get_effective_resistances(pkmn.type, pkmn.resistant)
	var none_lbl = GameData.tr_text("None", "Ninguna")
	var weak_arr = GameData.parse_type_list(str(pkmn.weakness))
	var weak_disp = ", ".join(weak_arr) if not weak_arr.is_empty() else none_lbl
	var res_text = ", ".join(eff_resists) if not eff_resists.is_empty() else none_lbl
	var weak_lbl = RichTextLabel.new()
	weak_lbl.bbcode_enabled = true
	weak_lbl.fit_content = true
	weak_lbl.text = GameData.tr_text(
		"[color=#FF8A80]Weakness (x2):[/color] %s  |  [color=#81D4FA]Resist (x0.5):[/color] %s",
		"[color=#FF8A80]Debilidad (x2):[/color] %s  |  [color=#81D4FA]Resistencia (x0.5):[/color] %s"
	) % [weak_disp, res_text]
	weak_lbl.add_theme_font_size_override("normal_font_size", 10)
	info_vbox.add_child(weak_lbl)
	
	# Estados Negativos Activos
	var status_list = _format_status_list(pkmn)
	if not status_list.is_empty():
		var st_lbl = Label.new()
		st_lbl.text = GameData.tr_text("⚠️ Status: ", "⚠️ Estado: ") + " | ".join(status_list)
		st_lbl.add_theme_font_size_override("font_size", 10)
		st_lbl.add_theme_color_override("font_color", Color(1.0, 0.7, 0.2))
		info_vbox.add_child(st_lbl)

	# 2. MOVES SECTION
	var moves_title = Label.new()
	moves_title.text = GameData.tr_text("⚔️ POKÉMON MOVES", "⚔️ MOVIMIENTOS DEL POKÉMON")
	moves_title.add_theme_font_size_override("font_size", 12)
	moves_title.add_theme_color_override("font_color", Color(0.4, 0.85, 1.0))
	details_content_box.add_child(moves_title)
	
	for m_idx in range(min(2, pkmn.moves.size())):
		var m = pkmn.moves[m_idx]
		var move_card = PanelContainer.new()
		var m_sb = StyleBoxFlat.new()
		m_sb.bg_color = Color(0.10, 0.13, 0.19, 0.95)
		m_sb.border_color = Color(0.2, 0.35, 0.55, 0.5)
		m_sb.set_border_width_all(1)
		m_sb.set_corner_radius_all(6)
		move_card.add_theme_stylebox_override("panel", m_sb)
		details_content_box.add_child(move_card)
		
		var m_margin = MarginContainer.new()
		m_margin.add_theme_constant_override("margin_left", 10)
		m_margin.add_theme_constant_override("margin_right", 10)
		m_margin.add_theme_constant_override("margin_top", 8)
		m_margin.add_theme_constant_override("margin_bottom", 8)
		move_card.add_child(m_margin)
		
		var m_vbox = VBoxContainer.new()
		m_vbox.add_theme_constant_override("separation", 4)
		m_margin.add_child(m_vbox)
		
		# Move Header: Name + Type Badge
		var m_head = HBoxContainer.new()
		m_head.add_theme_constant_override("separation", 6)
		m_vbox.add_child(m_head)
		
		var m_ico = TextureRect.new()
		m_ico.custom_minimum_size = Vector2(16, 16)
		m_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		m_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		m_ico.texture = GameData.get_type_icon_texture(m.type)
		m_head.add_child(m_ico)
		
		var m_name_lbl = Label.new()
		m_name_lbl.text = GameData.tr_text("Move %d: %s [%s]", "Mov. %d: %s [%s]") % [m_idx + 1, m.name, m.type]
		m_name_lbl.add_theme_font_size_override("font_size", 12)
		m_name_lbl.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4))
		m_head.add_child(m_name_lbl)
		
		# Move Stats Line
		var m_stats = Label.new()
		var dmg_str = "%d PWR" % m.base_damage if m.effect_type != "MULTI_ATTACK" else GameData.tr_text("Multi-Hit", "Multi-Golpe")
		var acc_val = m.accuracy if ("accuracy" in m) else 100
		m_stats.text = GameData.tr_text(
			"💥 Power: %s  |  🎯 Acc: %d%%  |  ⚡ Cost: %d⚡  |  ⚡ Req: %d⚡",
			"💥 Poder: %s  |  🎯 Prec.: %d%%  |  ⚡ Coste: %d⚡  |  ⚡ Req.: %d⚡"
		) % [dmg_str, acc_val, m.cost, m.min_energy_req]
		m_stats.add_theme_font_size_override("font_size", 10)
		m_stats.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		m_vbox.add_child(m_stats)
		
		# Move Description
		var m_desc = RichTextLabel.new()
		m_desc.bbcode_enabled = true
		m_desc.fit_content = true
		m_desc.add_theme_font_size_override("normal_font_size", 11)
		var desc_text = GameData.get_move_description(m)
		if desc_text == "":
			desc_text = GameData.tr_text("Standard attack.", "Ataque estándar.")
		m_desc.text = "[color=#CFD8DC]%s[/color]" % desc_text
		m_vbox.add_child(m_desc)
		
		# Boost Info
		if m.can_boost:
			var boost_lbl = RichTextLabel.new()
			boost_lbl.bbcode_enabled = true
			boost_lbl.fit_content = true
			boost_lbl.add_theme_font_size_override("normal_font_size", 10)
			boost_lbl.text = GameData.tr_text(
				"[color=#FFB74D]🔥 Boost (+%d⚡):[/color] [color=#FFE0B2]%s[/color]",
				"[color=#FFB74D]🔥 Impulso (+%d⚡):[/color] [color=#FFE0B2]%s[/color]"
			) % [
				m.boost_cost,
				GameData.format_move_boost_summary(m.boost_cost, m.boost_damage, m.effect_type, m.description)
			]
			m_vbox.add_child(boost_lbl)

	# 3. PASSIVE ABILITY SECTION
	if pkmn.has_passive and pkmn.passive_name != "":
		var pas_title = Label.new()
		pas_title.text = GameData.tr_text("✨ PASSIVE ABILITY", "✨ HABILIDAD PASIVA")
		pas_title.add_theme_font_size_override("font_size", 12)
		pas_title.add_theme_color_override("font_color", Color(0.8, 0.6, 1.0))
		details_content_box.add_child(pas_title)
		
		var pas_card = PanelContainer.new()
		var pas_sb = StyleBoxFlat.new()
		pas_sb.bg_color = Color(0.13, 0.11, 0.20, 0.95)
		pas_sb.border_color = Color(0.45, 0.3, 0.65, 0.6)
		pas_sb.set_border_width_all(1)
		pas_sb.set_corner_radius_all(6)
		pas_card.add_theme_stylebox_override("panel", pas_sb)
		details_content_box.add_child(pas_card)
		
		var pas_margin = MarginContainer.new()
		pas_margin.add_theme_constant_override("margin_left", 10)
		pas_margin.add_theme_constant_override("margin_right", 10)
		pas_margin.add_theme_constant_override("margin_top", 8)
		pas_margin.add_theme_constant_override("margin_bottom", 8)
		pas_card.add_child(pas_margin)
		
		var pas_vbox = VBoxContainer.new()
		pas_vbox.add_theme_constant_override("separation", 3)
		pas_margin.add_child(pas_vbox)
		
		var p_name = Label.new()
		p_name.text = "✨ %s" % pkmn.passive_name
		p_name.add_theme_font_size_override("font_size", 12)
		p_name.add_theme_color_override("font_color", Color(0.9, 0.75, 1.0))
		pas_vbox.add_child(p_name)
		
		var p_desc = RichTextLabel.new()
		p_desc.bbcode_enabled = true
		p_desc.fit_content = true
		p_desc.add_theme_font_size_override("normal_font_size", 11)
		p_desc.text = "[color=#E1BEE7]%s[/color]" % GameData.get_localized_passive_desc(pkmn.passive_name, pkmn.passive_desc)
		pas_vbox.add_child(p_desc)

	# Evolution Chain Display (Cadena Evolutiva)
	var evo_view = GameData.build_evolution_chain_view(pkmn.id)
	if evo_view:
		details_content_box.add_child(evo_view)

	_UIStyle.enforce_modal_readability(details_modal, 13, 12)
	details_modal.visible = true

func _on_speed_toggle_pressed() -> void:
	if GameData.is_online_pvp:
		return
	GameData.battle_speed_index = (GameData.battle_speed_index + 1) % SPEED_LEVELS.size()
	var new_scale = SPEED_LEVELS[GameData.battle_speed_index]
	Engine.time_scale = new_scale
	if btn_speed:
		btn_speed.text = SPEED_LABELS[GameData.battle_speed_index]
		var tw = create_tween()
		tw.tween_property(btn_speed, "scale", Vector2(1.15, 1.15), 0.06)
		tw.tween_property(btn_speed, "scale", Vector2.ONE, 0.08)

var forfeit_modal: Control = null
var forfeit_title_lbl: Label = null
var forfeit_body_lbl: Label = null
var btn_confirm_forfeit: Button = null
var btn_cancel_forfeit: Button = null

func _setup_forfeit_confirmation_modal() -> void:
	if forfeit_modal:
		return
	
	forfeit_modal = Control.new()
	forfeit_modal.name = "ForfeitConfirmationModal"
	forfeit_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	forfeit_modal.visible = false
	forfeit_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	forfeit_modal.z_index = 65
	add_child(forfeit_modal)
	
	var backdrop = ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.02, 0.04, 0.08, 0.85)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	forfeit_modal.add_child(backdrop)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	forfeit_modal.add_child(center)
	
	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(360, 200)
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.12, 0.18, 0.98)
	sb.border_color = Color("#FF5252")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.shadow_color = Color(0, 0, 0, 0.7)
	sb.shadow_size = 14
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	margin.add_child(vbox)
	
	forfeit_title_lbl = Label.new()
	forfeit_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	forfeit_title_lbl.add_theme_font_size_override("font_size", 16)
	forfeit_title_lbl.add_theme_color_override("font_color", Color("#FF5252"))
	vbox.add_child(forfeit_title_lbl)
	
	forfeit_body_lbl = Label.new()
	forfeit_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	forfeit_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	forfeit_body_lbl.custom_minimum_size = Vector2(310, 0)
	forfeit_body_lbl.add_theme_font_size_override("font_size", 12)
	forfeit_body_lbl.add_theme_color_override("font_color", Color("#CFD8DC"))
	vbox.add_child(forfeit_body_lbl)
	
	var btn_row = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_row)
	
	btn_cancel_forfeit = Button.new()
	btn_cancel_forfeit.text = "⚔️ Keep Battling"
	btn_cancel_forfeit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_cancel_forfeit.custom_minimum_size = Vector2(0, 38)
	var sb_cancel = StyleBoxFlat.new()
	sb_cancel.bg_color = Color(0.12, 0.28, 0.18, 0.95)
	sb_cancel.border_color = Color("#4CAF50")
	sb_cancel.set_border_width_all(1)
	sb_cancel.set_corner_radius_all(6)
	btn_cancel_forfeit.add_theme_stylebox_override("normal", sb_cancel)
	btn_cancel_forfeit.add_theme_stylebox_override("hover", sb_cancel)
	btn_cancel_forfeit.add_theme_color_override("font_color", Color("#81C784"))
	btn_cancel_forfeit.pressed.connect(func():
		forfeit_modal.visible = false
	)
	btn_row.add_child(btn_cancel_forfeit)
	
	btn_confirm_forfeit = Button.new()
	btn_confirm_forfeit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_confirm_forfeit.custom_minimum_size = Vector2(0, 38)
	var sb_confirm = StyleBoxFlat.new()
	sb_confirm.bg_color = Color(0.35, 0.1, 0.1, 0.95)
	sb_confirm.border_color = Color("#FF5252")
	sb_confirm.set_border_width_all(1)
	sb_confirm.set_corner_radius_all(6)
	btn_confirm_forfeit.add_theme_stylebox_override("normal", sb_confirm)
	btn_confirm_forfeit.add_theme_stylebox_override("hover", sb_confirm)
	btn_confirm_forfeit.add_theme_color_override("font_color", Color("#FF8A80"))
	btn_confirm_forfeit.pressed.connect(_on_confirm_forfeit_pressed)
	btn_row.add_child(btn_confirm_forfeit)

func _setup_tutorial_callout_modal() -> void:
	if tutorial_callout_modal:
		return
		
	tutorial_callout_modal = Control.new()
	tutorial_callout_modal.name = "TutorialCalloutModal"
	tutorial_callout_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tutorial_callout_modal.visible = false
	tutorial_callout_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	tutorial_callout_modal.z_index = 70
	add_child(tutorial_callout_modal)
	
	var backdrop = ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.02, 0.04, 0.08, 0.85)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	tutorial_callout_modal.add_child(backdrop)
	
	var center = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tutorial_callout_modal.add_child(center)
	
	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(380, 0)
	GameData.apply_gba_frame(panel, "", 16, 14, 0.97)
	center.add_child(panel)
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)
	
	tutorial_callout_badge_lbl = Label.new()
	tutorial_callout_badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tutorial_callout_badge_lbl.add_theme_font_size_override("font_size", 11)
	tutorial_callout_badge_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
	vbox.add_child(tutorial_callout_badge_lbl)
	
	tutorial_callout_title_lbl = Label.new()
	tutorial_callout_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tutorial_callout_title_lbl.add_theme_font_size_override("font_size", 16)
	tutorial_callout_title_lbl.add_theme_color_override("font_color", Color("#FFFFFF"))
	vbox.add_child(tutorial_callout_title_lbl)
	
	tutorial_callout_text_lbl = RichTextLabel.new()
	tutorial_callout_text_lbl.bbcode_enabled = true
	tutorial_callout_text_lbl.fit_content = true
	tutorial_callout_text_lbl.scroll_active = false
	tutorial_callout_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tutorial_callout_text_lbl.custom_minimum_size = Vector2(340, 0)
	tutorial_callout_text_lbl.add_theme_font_size_override("normal_font_size", 12)
	tutorial_callout_text_lbl.add_theme_color_override("default_color", Color("#CFD8DC"))
	vbox.add_child(tutorial_callout_text_lbl)
	
	btn_tutorial_callout_next = Button.new()
	btn_tutorial_callout_next.text = "Understood! ➡️"
	btn_tutorial_callout_next.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_tutorial_callout_next.custom_minimum_size = Vector2(0, 38)
	var sb_btn = StyleBoxFlat.new()
	sb_btn.bg_color = Color(0.15, 0.45, 0.25, 0.95)
	sb_btn.border_color = Color("#4CAF50")
	sb_btn.set_border_width_all(2)
	sb_btn.set_corner_radius_all(6)
	btn_tutorial_callout_next.add_theme_stylebox_override("normal", sb_btn)
	btn_tutorial_callout_next.add_theme_stylebox_override("hover", sb_btn)
	btn_tutorial_callout_next.add_theme_color_override("font_color", Color("#E8F5E9"))
	btn_tutorial_callout_next.pressed.connect(_on_tutorial_callout_next_pressed)
	vbox.add_child(btn_tutorial_callout_next)

func _show_tutorial_callout(step_key: String, badge: String, title: String, text_bbcode: String, btn_text: String = "", callback: Callable = Callable()) -> void:
	_setup_tutorial_callout_modal()
	tutorial_callout_badge_lbl.text = badge.to_upper()
	tutorial_callout_title_lbl.text = title
	tutorial_callout_text_lbl.text = text_bbcode
	if btn_text.is_empty():
		btn_tutorial_callout_next.text = GameData.tr_text("Understood! ➡️", "¡Entendido! ➡️")
	else:
		btn_tutorial_callout_next.text = btn_text
	tutorial_callout_callback = callback
	tutorial_steps_shown[step_key] = true
	tutorial_callout_modal.visible = true

func _on_tutorial_callout_next_pressed() -> void:
	if tutorial_callout_modal:
		tutorial_callout_modal.visible = false
	var cb = tutorial_callout_callback
	tutorial_callout_callback = Callable()
	if cb.is_valid():
		cb.call()

func _on_back_menu_pressed() -> void:
	if is_battle_over:
		_on_return_to_menu()
	else:
		_show_forfeit_confirmation_modal()

func _show_forfeit_confirmation_modal() -> void:
	_setup_forfeit_confirmation_modal()
	if btn_cancel_forfeit:
		btn_cancel_forfeit.text = GameData.tr_text("⚔️ Keep Battling", "⚔️ Seguir Luchando")
	
	if GameData.is_tutorial_mode and not GameData.is_campaign_mode:
		forfeit_title_lbl.text = GameData.tr_text("🎓 EXIT TUTORIAL?", "🎓 ¿SALIR DEL TUTORIAL?")
		forfeit_body_lbl.text = GameData.tr_text(
			"Are you sure you want to exit the Tutorial?\nYou can restart it anytime to learn mechanics and claim your 💎 5 Diamonds.",
			"¿Estás seguro de que deseas salir del Tutorial?\nPuedes reiniciarlo en cualquier momento para aprender las mecánicas y reclamar tus 💎 5 Diamantes."
		)
		btn_confirm_forfeit.text = GameData.tr_text("🚪 Exit Tutorial", "🚪 Salir del Tutorial")
	elif GameData.is_online_pvp:
		var r_name = GameData.online_rival_name if not GameData.online_rival_name.is_empty() else "your opponent"
		forfeit_title_lbl.text = "🏳️ FORFEIT MATCH?"
		forfeit_body_lbl.text = "Are you sure you want to surrender?\nYou will forfeit the match to %s." % r_name
		btn_confirm_forfeit.text = "🏳️ Forfeit & Surrender"
	elif GameData.is_campaign_mode:
		GameData.is_tutorial_mode = false
		GameData.just_completed_tutorial = false
		GameData.just_completed_tutorial_combat1 = false
		if GameData.campaign_submode == "LAKE_OF_RAGE":
			forfeit_title_lbl.text = "🌊 ¿HUIR DEL LAGO DE LA FURIA?"
			forfeit_body_lbl.text = "¿Seguro que deseas retirarte del combate contra Gyarados Rojo?\nPodrás volver a desafiarlo cuando tu equipo esté listo."
			btn_confirm_forfeit.text = "🏳️ Huir del Lago"
		elif GameData.campaign_submode == "PSYCHIC_DUEL":
			forfeit_title_lbl.text = "🔮 ¿ABANDONAR EL DUELO PSÍQUICO?"
			forfeit_body_lbl.text = "¿Seguro que deseas retirarte del Duelo contra los Psíquicos?\nEl progreso de las rondas se reiniciará."
			btn_confirm_forfeit.text = "🏳️ Abandonar Duelo"
		elif GameData.campaign_submode == "CELESTIAL_FLIGHT":
			forfeit_title_lbl.text = "🪽 ¿ABANDONAR EL VUELO CELESTIAL?"
			forfeit_body_lbl.text = "¿Seguro que deseas retirarte de El Vuelo Celestial?\nEl progreso de las rondas se reiniciará."
			btn_confirm_forfeit.text = "🏳️ Abandonar Vuelo"
		elif GameData.campaign_submode == "PRIMAL_CALL":
			forfeit_title_lbl.text = "🌋 ¿ABANDONAR EL LLAMADO PRIMIGENIO?"
			forfeit_body_lbl.text = "¿Seguro que deseas retirarte de El Llamado Primigenio?\nEl progreso de las rondas se reiniciará."
			btn_confirm_forfeit.text = "🏳️ Abandonar Evento"
		elif GameData.campaign_submode == "ADVENTURE":
			forfeit_title_lbl.text = "⚠️ RETREAT FROM ADVENTURE?"
			forfeit_body_lbl.text = "Are you sure you want to retreat?\nCurrent episode progress will be reset.\n(Your earned Gold and Diamonds are safe)."
		elif GameData.campaign_submode == "CHAOS":
			forfeit_title_lbl.text = "⚠️ RETREAT FROM CHAOS ODYSSEY?"
			forfeit_body_lbl.text = "Are you sure you want to retreat?\nYour Chaos Odyssey run will be abandoned.\n(Your Gold and Diamonds are safe)."
		else:
			forfeit_title_lbl.text = "⚠️ FORFEIT TOURNAMENT?"
			forfeit_body_lbl.text = "Are you sure you want to retreat?\nYour current tournament run will be abandoned.\n(Your Gold and Diamonds are safe)."
		btn_confirm_forfeit.text = "🏳️ Retreat"
	else:
		forfeit_title_lbl.text = "🚪 EXIT BATTLE?"
		forfeit_body_lbl.text = "Are you sure you want to exit to the Main Menu?\nCurrent battle progress will be lost."
		btn_confirm_forfeit.text = "🚪 Exit Battle"
		
	forfeit_modal.visible = true

func _on_confirm_forfeit_pressed() -> void:
	if forfeit_modal:
		forfeit_modal.visible = false
	if GameData.is_online_pvp:
		_online_ended_by_forfeit = true
		GameData.online_return_to_rematch_lobby = false
		OnlineManager.send_battle_action({ "type": "SURRENDER" })
	if GameData.is_online_tourney_mode and not is_battle_over:
		is_battle_over = true
		_finalize_online_tourney_battle(false)
	_on_return_to_menu()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if forfeit_modal and forfeit_modal.visible:
			forfeit_modal.visible = false
			get_viewport().set_input_as_handled()
		elif details_modal and details_modal.visible:
			details_modal.visible = false
			get_viewport().set_input_as_handled()
		elif bag_modal and bag_modal.visible:
			bag_modal.visible = false
			get_viewport().set_input_as_handled()
		elif not is_battle_over:
			_show_forfeit_confirmation_modal()
			get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if forfeit_modal and forfeit_modal.visible:
			forfeit_modal.visible = false
		elif details_modal and details_modal.visible:
			details_modal.visible = false
		elif bag_modal and bag_modal.visible:
			bag_modal.visible = false
		elif not is_battle_over:
			_show_forfeit_confirmation_modal()
		else:
			_on_return_to_menu()

func _on_return_to_menu() -> void:
	Engine.time_scale = 1.0
	if GameData.is_tutorial_mode and not GameData.is_campaign_mode:
		GameData.is_tutorial_mode = false
	if GameData.is_online_tourney_mode and not is_battle_over:
		_finalize_online_tourney_battle(false)
	if GameData.is_online_pvp:
		if is_battle_over and GameData.online_return_to_rematch_lobby and not GameData.is_online_tourney_mode and not _online_ended_by_forfeit and not OnlineManager.room_code.is_empty():
			# Conservar la sala online activa para regresar juntos al lobby de edición de equipo / revancha
			OnlineManager.stop_polling()
		elif is_battle_over:
			GameData.online_return_to_rematch_lobby = false
			OnlineManager.reset_session()
		else:
			GameData.online_return_to_rematch_lobby = false
			OnlineManager.leave_or_delete_room()
		GameData.is_online_pvp = false
	if _is_coop_battle():
		if not is_battle_over:
			GameData.online_coop_return_to_camp = false
			OnlineManager.leave_coop_room()
		GameData.is_online_coop_mode = false
		GameData.is_campaign_mode = false
	elif not is_battle_over and GameData.is_campaign_mode:
		if GameData.campaign_submode == "LAKE_OF_RAGE":
			GameData.is_campaign_mode = false
			GameData.campaign_submode = "ADVENTURE"
			GameData.save_profile()
		elif GameData.campaign_submode == "PSYCHIC_DUEL":
			GameData.reset_psychic_duel_run()
			GameData.is_campaign_mode = false
			GameData.campaign_submode = "ADVENTURE"
			GameData.save_profile()
		elif GameData.campaign_submode == "CELESTIAL_FLIGHT":
			GameData.reset_celestial_flight_run()
			GameData.is_campaign_mode = false
			GameData.campaign_submode = "ADVENTURE"
			GameData.save_profile()
		elif GameData.campaign_submode == "PRIMAL_CALL":
			GameData.reset_primal_call_run()
			GameData.is_campaign_mode = false
			GameData.campaign_submode = "ADVENTURE"
			GameData.save_profile()
		elif GameData.campaign_submode == "CHAMPIONSHIP":
			GameData.reset_championship_league(false)
			GameData.is_campaign_mode = false
			GameData.save_profile()
		elif GameData.campaign_submode == "ADVENTURE":
			GameData.reset_adventure_episode(GameData.adventure_current_episode)
			GameData.is_campaign_mode = false
			GameData.save_profile()
		elif GameData.campaign_submode == "CHAOS":
			if GameData.chaos_match_number == GameData.CHAOS_TOTAL_MATCHES:
				GameData.chaos_last_played_date = Time.get_date_string_from_system()
			GameData.reset_chaos_odyssey()
			GameData.is_campaign_mode = false
			GameData.save_profile()
		elif GameData.campaign_submode == "TOURNAMENT":
			GameData.reset_campaign()
			GameData.is_campaign_mode = false
			GameData.save_profile()
	if bgm_player and bgm_player.playing:
		bgm_player.stop()
	get_tree().call_deferred("change_scene_to_file", "res://scenes/main_menu.tscn")

func _exit_tree() -> void:
	Engine.time_scale = 1.0
	var bm_exit = get_node_or_null("/root/BugMonitor")
	if bm_exit:
		bm_exit.disarm_turn_watchdog()
	if OnlineManager.opponent_action_received.is_connected(_on_online_opponent_action):
		OnlineManager.opponent_action_received.disconnect(_on_online_opponent_action)
	if OnlineManager.opponent_left_or_surrendered.is_connected(_on_online_opponent_surrender):
		OnlineManager.opponent_left_or_surrendered.disconnect(_on_online_opponent_surrender)
	if OnlineManager.coop_action_received.is_connected(_on_coop_action_received):
		OnlineManager.coop_action_received.disconnect(_on_coop_action_received)
	if OnlineManager.coop_partner_left.is_connected(_on_coop_partner_left):
		OnlineManager.coop_partner_left.disconnect(_on_coop_partner_left)
	if GameData.is_tutorial_mode and not GameData.is_campaign_mode:
		GameData.is_tutorial_mode = false
	if GameData.is_online_pvp:
		if is_battle_over and GameData.online_return_to_rematch_lobby and not GameData.is_online_tourney_mode and not _online_ended_by_forfeit and not OnlineManager.room_code.is_empty():
			# Conservar la sala online activa para regresar juntos al lobby de edición de equipo / revancha
			OnlineManager.stop_polling()
		elif is_battle_over:
			GameData.online_return_to_rematch_lobby = false
			OnlineManager.reset_session()
		else:
			GameData.online_return_to_rematch_lobby = false
			OnlineManager.leave_or_delete_room()
		GameData.is_online_pvp = false

func get_active_player():
	if player_team.is_empty():
		return null
	if active_player_idx < 0 or active_player_idx >= player_team.size():
		return player_team[0]
	return player_team[active_player_idx]

func get_active_enemy():
	if enemy_team.is_empty():
		return null
	if active_enemy_idx < 0 or active_enemy_idx >= enemy_team.size():
		return enemy_team[0]
	return enemy_team[active_enemy_idx]

func _is_air_lock_active() -> bool:
	var ap = get_active_player()
	var ae = get_active_enemy()
	if ap and ap.current_hp > 0 and ap.has_passive and ap.passive_name == "Air Lock":
		return true
	if ae and ae.current_hp > 0 and ae.has_passive and ae.passive_name == "Air Lock":
		return true
	return false

# Calcula la velocidad efectiva considerando pasivas de campo y velocidad (escalado proporcional %)
func get_pokemon_effective_speed(pkmn, opponent) -> int:
	if pkmn == null:
		return 1
	var base_s = max(1, int(pkmn.speed))
	var spd = pkmn.get_effective_speed()
	var is_clear_body = (pkmn.has_passive and pkmn.passive_name == "Clear Body")
	if is_clear_body and pkmn.temp_speed_mod < 0:
		spd -= pkmn.temp_speed_mod
	if opponent and opponent.has_passive and opponent.passive_name == "String Shot" and not is_clear_body:
		spd = max(1, spd - GameData.scale_speed_delta(base_s, 0.15, 4))
	if pkmn.has_passive:
		var pn = pkmn.passive_name
		var weather_active = (sandstorm_turns > 0 or hail_turns > 0 or grassy_terrain_turns > 0) and not _is_air_lock_active()
		if pn in ["Chlorophyll", "Swift Swim", "Weather Rush", "Sand Rush"] and weather_active:
			spd += GameData.scale_speed_delta(base_s, 0.25, 6)
		elif pn == "Speed Boost":
			var sb_stacks = mini(5, maxi(0, int(pkmn.get("speed_boost_stacks"))))
			if sb_stacks > 0:
				spd += GameData.scale_speed_delta(base_s, 0.10 * float(sb_stacks), sb_stacks * 3)
		elif pn == "Prankster":
			spd += GameData.scale_speed_delta(base_s, 0.20, 5)
		elif pn == "Run Away":
			spd += GameData.scale_speed_delta(base_s, 0.15, 4)
		elif pn == "Slow Start" and round_number <= 2:
			spd = max(1, spd - GameData.scale_speed_delta(base_s, 0.25, 6))
	if bool(pkmn.get("celestial_enraged")):
		spd += GameData.scale_speed_delta(base_s, 0.20, 6)
	return max(1, spd)

func _cleanse_pokemon_status(pkmn) -> void:
	if not pkmn:
		return
	pkmn.set("speed_boost_stacks", 0)
	pkmn.set("color_change_guard", false)
	pkmn.set("intimidate_pct_debuff", 0.0)
	var pk_side = "PLAYER" if (pkmn == get_active_player() or player_team.has(pkmn)) else "ENEMY"
	if pkmn.has_passive and pkmn.passive_name == "Natural Cure":
		var had_status = (pkmn.burn_turns > 0 or pkmn.is_poisoned or pkmn.is_paralyzed or pkmn.is_frozen or pkmn.is_asleep_turns > 0 or pkmn.is_confused or pkmn.is_seeded_turns > 0)
		pkmn.clear_all_statuses()
		pkmn.foe_damage_debuff = 0
		pkmn.foe_damage_debuff_turns = 0
		if had_status:
			log_action("✨ [b]%s[/b]: [color=green]Natural Cure[/color]" % pkmn.name, pk_side)
	if pkmn.has_passive and pkmn.passive_name == "Regenerator" and pkmn.current_hp > 0 and pkmn.current_hp < pkmn.max_hp:
		var reg_heal = max(6, int(round(float(pkmn.max_hp) * 0.25)))
		var act_reg = min(reg_heal, pkmn.max_hp - pkmn.current_hp)
		pkmn.current_hp += act_reg
		if act_reg > 0:
			log_action("💚 [b]%s[/b]: [color=green]Regenerator +%d HP[/color]" % [pkmn.name, act_reg], pk_side)

func _trigger_entry_passives(entrant, opponent, is_player: bool) -> void:
	if not entrant or not opponent:
		return
	var my_side = "PLAYER" if is_player else "ENEMY"
	var my_visual = player_card_img if is_player else enemy_card_img
	var opp_visual = enemy_card_img if is_player else player_card_img
	if not entrant.has_passive:
		return
	var pn = entrant.passive_name
	if pn == "Intimidate":
		if opponent.has_passive and opponent.passive_name in ["Clear Body", "Hyper Cutter", "Oblivious"]:
			log_action("🛡️ [b]%s[/b]: %s (%s)" % [opponent.name, GameData.tr_text("Immune", "Inmune"), opponent.passive_name], "ENEMY" if is_player else "PLAYER")
		else:
			opponent.set("intimidate_pct_debuff", 0.25)
			opponent.foe_damage_debuff_turns = max(opponent.foe_damage_debuff_turns, 2)
			log_action("✨ [b]%s[/b]: [color=orange]Intimidate[/color] (%s -25%% DMG)" % [entrant.name, opponent.name], my_side)
			if opp_visual:
				spawn_floating_combat_text(opp_visual, "-25% DMG", Color("#f97316"))
	elif pn == "Sand Stream":
		if not _is_air_lock_active():
			sandstorm_turns = 4
			log_action("🌪️ [b]%s[/b]: [color=yellow]Sand Stream (4 rd)[/color]" % entrant.name, "GLOBAL")
	elif pn == "Snow Warning":
		if not _is_air_lock_active():
			hail_turns = 4
			log_action("❄️ [b]%s[/b]: [color=cyan]Snow Warning (4 rd)[/color]" % entrant.name, "GLOBAL")
	elif pn == "Air Lock":
		sandstorm_turns = 0
		hail_turns = 0
		grassy_terrain_turns = 0
		log_action("🌬️ [b]%s[/b]: [color=cyan]Air Lock[/color]" % entrant.name, "GLOBAL")
	elif pn == "Run Away":
		if entrant.current_energy < entrant.max_energy:
			entrant.current_energy = min(entrant.max_energy, entrant.current_energy + 1)
			log_action("💨 [b]%s[/b]: [color=cyan]Run Away (+1⚡)[/color]" % entrant.name, my_side)
			if my_visual:
				spawn_floating_combat_number(my_visual, 1, false, false, true)

func get_benched_player_indices() -> Array[int]:
	var indices: Array[int] = []
	for i in range(player_team.size()):
		if i != active_player_idx:
			indices.append(i)
	return indices

func get_benched_enemy_indices() -> Array[int]:
	var indices: Array[int] = []
	for i in range(enemy_team.size()):
		if i != active_enemy_idx:
			indices.append(i)
	return indices

func start_new_game() -> void:
	game_over_panel.visible = false
	is_battle_over = false
	is_victory = false
	is_busy = false
	can_player_act = false
	is_player_turn = false
	is_enemy_fainting = false
	is_player_fainting = false
	active_player_idx = 0
	active_enemy_idx = 0
	combat_history.clear()
	enemy_combat_history.clear()
	player_combat_history.clear()
	global_combat_history.clear()
	_render_combat_log()
	reset_selected_energy()
	
	if enemy_card_img:
		enemy_card_img.modulate = Color.WHITE
		if enemy_card_img.get_parent() is Container:
			enemy_card_img.get_parent().queue_sort()
	if player_card_img:
		player_card_img.modulate = Color.WHITE
		if player_card_img.get_parent() is Container:
			player_card_img.get_parent().queue_sort()
	
	if player_status_overlay:
		player_status_overlay.clear_all()
	if enemy_status_overlay:
		enemy_status_overlay.clear_all()
	
	defeated_enemy_indices.clear()
	combat_earned_gold = 0
	combat_earned_diamonds = 0
	boss_damage_taken_total = 0
	_used_item_in_this_battle = false
	_online_tourney_ach_recorded = false
	last_enemy_switch_round = -1
	defeated_rewards_summary.clear()
	sandstorm_turns = 0
	hail_turns = 0
	grassy_terrain_turns = 0
	trick_room_turns = 0
	pending_opponent_actions.clear()
	is_waiting_for_online_opponent = false
	is_processing_opponent_action = false
	
	if GameData.is_tutorial_mode and not GameData.is_campaign_mode:
		tutorial_steps_shown.clear()
		if GameData.tutorial_combat_phase == 2:
			var p_s1_id = GameData.tutorial_stage1_id if GameData.tutorial_stage1_id >= 0 else 6
			var p_stage1 = GameData.create_pokemon_instance(p_s1_id)
			var p_bench = GameData.create_pokemon_instance(19) # Rattata
			player_team = [p_stage1, p_bench]
			
			var e_s1_id = GameData.tutorial_rival_stage1_id if GameData.tutorial_rival_stage1_id >= 0 else 4
			var e_stage1 = GameData.create_pokemon_instance(e_s1_id)
			var e_bench = GameData.create_pokemon_instance(16) # Pidgey (Tier D)
			enemy_team = [e_stage1, e_bench]
			battle_title_lbl.text = GameData.tr_text("🎓 Advanced Tutorial: %s vs %s", "🎓 Tutorial Avanzado: %s vs %s") % [p_stage1.name, e_stage1.name]
		else:
			var p_id = GameData.tutorial_starter_id if GameData.tutorial_starter_id >= 0 else 1
			var e_id = GameData.tutorial_rival_id if GameData.tutorial_rival_id >= 0 else 0
			var p_inst = GameData.create_pokemon_instance(p_id)
			var e_inst = GameData.create_pokemon_instance(e_id)
			player_team = [p_inst]
			enemy_team = [e_inst]
			battle_title_lbl.text = GameData.tr_text("🎓 Battle Tutorial: %s vs %s", "🎓 Tutorial de Combate: %s vs %s") % [p_inst.name, e_inst.name]
	elif GameData.is_campaign_mode:
		GameData.is_tutorial_mode = false
		GameData.just_completed_tutorial = false
		GameData.just_completed_tutorial_combat1 = false
		if GameData.campaign_submode == "COOP":
			var st_c = OnlineManager.coop_state
			var h_name = str(st_c.get("host_name", GameData.profile_name))
			var g_name = str(st_c.get("guest_name", GameData.coop_partner_name if GameData.coop_partner_name != "" else "Partner"))
			var h_team_raw: Array = st_c.get("host_team", [])
			var g_team_raw: Array = st_c.get("guest_team", [])
			if h_team_raw.is_empty() and OnlineManager.coop_my_role == "HOST":
				h_team_raw = GameData.coop_my_team_state
			if g_team_raw.is_empty() and OnlineManager.coop_my_role == "GUEST":
				g_team_raw = GameData.coop_my_team_state
			player_team = []
			for hi in range(h_team_raw.size()):
				var p_st = h_team_raw[hi]
				var inst = GameData.create_pokemon_instance(int(p_st.get("id", 0)), false)
				if inst:
					inst.current_hp = clampi(int(p_st.get("current_hp", inst.max_hp)), 0, inst.max_hp)
					var req_h = inst.get_required_exp()
					inst.current_exp = min(req_h, int(p_st.get("current_exp", 0))) if req_h > 0 else 0
					inst.max_exp = req_h
					inst.burn_turns = int(p_st.get("burn_turns", 0))
					inst.is_poisoned = bool(p_st.get("is_poisoned", false))
					inst.is_flinched = false
					inst.held_item = str(p_st.get("held_item", ""))
					inst.set_meta("owner_role", "HOST")
					inst.set_meta("owner_name", h_name)
					inst.set_meta("owner_slot", hi)
					player_team.append(inst)
			for gi in range(g_team_raw.size()):
				var p_st = g_team_raw[gi]
				var inst = GameData.create_pokemon_instance(int(p_st.get("id", 0)), false)
				if inst:
					inst.current_hp = clampi(int(p_st.get("current_hp", inst.max_hp)), 0, inst.max_hp)
					var req_g = inst.get_required_exp()
					inst.current_exp = min(req_g, int(p_st.get("current_exp", 0))) if req_g > 0 else 0
					inst.max_exp = req_g
					inst.burn_turns = int(p_st.get("burn_turns", 0))
					inst.is_poisoned = bool(p_st.get("is_poisoned", false))
					inst.is_flinched = false
					inst.held_item = str(p_st.get("held_item", ""))
					inst.set_meta("owner_role", "GUEST")
					inst.set_meta("owner_name", g_name)
					inst.set_meta("owner_slot", gi)
					player_team.append(inst)
			if player_team.is_empty():
				var fb = GameData.create_pokemon_instance(0, false)
				if fb:
					fb.set_meta("owner_role", OnlineManager.coop_my_role)
					fb.set_meta("owner_name", GameData.profile_name)
					fb.set_meta("owner_slot", 0)
					player_team.append(fb)
			var adv_id = GameData.coop_adventure_id
			var m_num = GameData.coop_match_number
			var total_m = _CoopData.get_total_matches(adv_id)
			var is_es_c = GameData.is_spanish()
			var m_info = _CoopData.get_match_info(adv_id, m_num, is_es_c, GameData.coop_boss_legendary_id, GameData.coop_duo_champion_key, GameData)
			var coop_enemy_ids = _CoopData.generate_enemy_team_ids(GameData, adv_id, m_num, GameData.coop_room_seed, GameData.coop_boss_legendary_id, GameData.coop_duo_champion_key)
			enemy_super_potions = 1 if (m_num >= total_m - 1) else 0
			enemy_team = []
			for eid in coop_enemy_ids:
				var e_inst = GameData.create_pokemon_instance(eid, false)
				if e_inst:
					enemy_team.append(e_inst)
			var ace_indices: Array = m_info.get("ace_indices", [])
			var ace_lvl = int(m_info.get("ace_level", 1))
			var ace_foil = str(m_info.get("ace_foil", ""))
			var boss_hp_mult = float(m_info.get("boss_hp_mult", 1.0))
			for a_idx_raw in ace_indices:
				var a_idx = int(a_idx_raw)
				if a_idx >= 0 and a_idx < enemy_team.size():
					var ace_inst = enemy_team[a_idx]
					if ace_lvl > 1:
						GameData.apply_upgrade_level_to_instance(ace_inst, ace_lvl, GameData.coop_ace_nature)
					if ace_foil != "":
						ace_inst.foil_type = ace_foil
						if ace_foil == "gym_leader_ace":
							ace_inst.is_gym_leader_ace = true
						elif ace_foil == "champion_ace" or ace_foil == "elite_four_ace":
							ace_inst.is_elite_four_ace = true
					if boss_hp_mult > 1.0:
						ace_inst.max_hp = int(round(float(ace_inst.max_hp) * boss_hp_mult))
						ace_inst.current_hp = ace_inst.max_hp
			var c_title = str(m_info.get("title", "Co-op 2v2"))
			var icon_c = "🚀" if adv_id == "team_rocket" else "🏆"
			battle_title_lbl.text = ("%s CO-OP (%d/%d): %s" % [icon_c, m_num, total_m, c_title])
		elif GameData.campaign_submode == "LAKE_OF_RAGE":
			player_team = []
			for pid in GameData.player_team_ids:
				var inst = GameData.create_pokemon_instance(pid)
				if inst:
					inst.current_hp = inst.max_hp
					inst.current_energy = 0
					player_team.append(inst)
			if player_team.is_empty():
				var fb = GameData.create_pokemon_instance(0)
				if fb: player_team.append(fb)
				
			var red_gya = GameData.create_pokemon_instance(GameData.RED_GYARADOS_BOSS_ID)
			enemy_team = [red_gya] if red_gya else []
			enemy_super_potions = 0
			battle_title_lbl.text = "🌊 EVENT BOSS: GYARADOS ROJO ENFURECIDO (260 HP)"
		else:
			var team_state = GameData.get_active_campaign_team_state()
			if GameData.campaign_submode in ["TOURNAMENT", "ADVENTURE"] and not team_state.is_empty():
				var has_illegal = false
				for p_chk in team_state:
					var chk_id = int(p_chk.get("id", -1))
					if not GameData.pokemon_catalog.has(chk_id) or chk_id in [GameData.CRYSTAL_ONIX_ID, GameData.RED_GYARADOS_BOSS_ID] or chk_id in GameData.ALL_BOSS_IDS:
						has_illegal = true
						break
					var cat_c = GameData.pokemon_catalog[chk_id]
					var r_c = str(cat_c.get("rarity", "Common")).strip_edges().to_lower()
					var st_c = str(cat_c.get("stage", "Basic")).strip_edges().to_lower()
					var ev_from_c = str(cat_c.get("evolves_from", "")).strip_edges()
					var is_leg_c = ((r_c in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]) or (st_c == "legendary")) and ev_from_c == ""
					if is_leg_c:
						has_illegal = true
						break
				if has_illegal:
					var fb_id = GameData.tutorial_starter_id if (GameData.tutorial_starter_id >= 0 and GameData.is_pokemon_unlocked(GameData.tutorial_starter_id)) else 0
					if GameData.campaign_submode == "ADVENTURE":
						GameData.init_adventure_team(GameData.adventure_current_episode, [fb_id])
					else:
						GameData.init_campaign_team([fb_id])
					team_state = GameData.get_active_campaign_team_state()
			if team_state.is_empty():
				if GameData.campaign_submode == "ADVENTURE":
					GameData.init_adventure_team(GameData.adventure_current_episode, [0, 1, 2])
				elif GameData.campaign_submode == "CHAOS":
					var fallback_chaos_id = -1
					for uid in GameData.player_unlocked_ids:
						if GameData.is_valid_chaos_pokemon(uid):
							fallback_chaos_id = uid
							break
					if fallback_chaos_id == -1:
						fallback_chaos_id = 0
					GameData.change_chaos_team([fallback_chaos_id])
				elif GameData.campaign_submode == "PSYCHIC_DUEL":
					GameData.init_psychic_duel_run([0, 1, 2])
				elif GameData.campaign_submode == "CELESTIAL_FLIGHT":
					GameData.init_celestial_flight_run([0, 1, 2])
				elif GameData.campaign_submode == "PRIMAL_CALL":
					GameData.init_primal_call_run([0, 1, 2])
				else:
					GameData.init_campaign_team([0, 1, 2])
				team_state = GameData.get_active_campaign_team_state()
				
			var any_alive = false
			for p_chk in team_state:
				if int(p_chk.get("current_hp", 0)) > 0:
					any_alive = true
					break
			if not any_alive and not team_state.is_empty():
				for p_chk in team_state:
					var inst_chk = GameData.create_pokemon_instance(int(p_chk["id"]))
					if inst_chk:
						p_chk["current_hp"] = inst_chk.max_hp
					p_chk["burn_turns"] = 0
					p_chk["is_poisoned"] = false
					p_chk["is_flinched"] = false
				GameData.save_profile()

			player_team = []
			for p_state in team_state:
				var inst = GameData.create_pokemon_instance(int(p_state["id"]))
				if inst:
					inst.current_hp = p_state["current_hp"]
					var req = inst.get_required_exp()
					var loaded_exp = int(p_state.get("current_exp", 0))
					inst.current_exp = min(req, loaded_exp) if req > 0 else 0
					inst.max_exp = req
					inst.burn_turns = int(p_state.get("burn_turns", 0))
					inst.is_poisoned = bool(p_state.get("is_poisoned", false))
					inst.is_flinched = bool(p_state.get("is_flinched", false))
					inst.held_item = str(p_state.get("held_item", ""))
					player_team.append(inst)
				
			var rival_ids: Array[int] = []
			if GameData.campaign_submode == "ADVENTURE":
				rival_ids = GameData.get_adventure_rival_team(GameData.adventure_current_episode, GameData.adventure_current_stage)
				var total_stages = GameData.get_adventure_total_stages(GameData.adventure_current_episode)
				var stage_info = GameData.get_adventure_stage_info(GameData.adventure_current_episode, GameData.adventure_current_stage)
				var trainer_name = GameData.get_localized_trainer_name(stage_info, GameData.tr_text("Trainer", "Entrenador"))
				if stage_info.has("super_potions"):
					enemy_super_potions = int(stage_info.get("super_potions", 0))
				elif bool(stage_info.get("has_super_potion", false)):
					enemy_super_potions = 1
				else:
					enemy_super_potions = 0
				var ep_info = GameData.get_adventure_episode_info(GameData.adventure_current_episode)
				if ep_info.get("is_branching", false):
					var cur_route = GameData.get_adventure_selected_route(GameData.adventure_current_episode)
					var r_info = GameData.get_adventure_route_info(GameData.adventure_current_episode, cur_route)
					var r_name = str(r_info.get("name_es" if GameData.is_spanish() else "name", r_info.get("name", "Route")))
					var ep_num = GameData.adventure_current_episode
					var ep_roman = "V" if ep_num == 5 else ("VI" if ep_num == 6 else ("VII" if ep_num == 7 else ("Johto VI" if ep_num == 106 else ("Johto VII" if ep_num == 107 else ("Johto VIII" if ep_num == 108 else ("Hoenn IV" if ep_num == 204 else ("Hoenn VI" if ep_num == 206 else ("Hoenn VIII" if ep_num == 208 else ("Sinnoh IV" if ep_num == 304 else ("Sinnoh VI" if ep_num == 306 else ("Sinnoh VIII" if ep_num == 308 else str(ep_num))))))))))))
					battle_title_lbl.text = "🗺️ Ep. %s (%s): %s (%d/%d)" % [ep_roman, r_name, trainer_name, GameData.adventure_current_stage, total_stages]
				else:
					battle_title_lbl.text = "🗺️ Ep. %d: %s (%d/%d)" % [GameData.adventure_current_episode, trainer_name, GameData.adventure_current_stage, total_stages]
			elif GameData.campaign_submode == "CHAOS":
				rival_ids = GameData.get_chaos_rival_team(GameData.chaos_match_number)
				var match_info = GameData.get_chaos_match_info(GameData.chaos_match_number)
				enemy_super_potions = int(match_info.get("super_potions", 0))
				if match_info.get("is_boss", false):
					battle_title_lbl.text = "💎 FINAL BOSS: CRYSTAL ONIX (900 HP)"
				else:
					battle_title_lbl.text = "🌌 Chaos Odyssey - Trial %d / %d" % [GameData.chaos_match_number, GameData.CHAOS_TOTAL_MATCHES]
			elif GameData.campaign_submode == "PSYCHIC_DUEL":
				rival_ids = GameData.get_psychic_duel_round_rival_team(GameData.psychic_duel_current_round)
				enemy_super_potions = 0
				match GameData.psychic_duel_current_round:
					1:
						battle_title_lbl.text = "🔮 DUELO PSÍQUICO: RONDA 1/3 (vs Iniciales Clonados)"
					2:
						battle_title_lbl.text = "🔮 DUELO PSÍQUICO: RONDA 2/3 (vs Mew Místico)"
					3:
						battle_title_lbl.text = "🔮 DUELO PSÍQUICO: BOSS FINAL (vs Mewtwo Enfurecido - 280 HP)"
					_:
						battle_title_lbl.text = "🔮 DUELO PSÍQUICO"
			elif GameData.campaign_submode == "CELESTIAL_FLIGHT":
				rival_ids = GameData.get_celestial_flight_round_rival_team(GameData.celestial_flight_current_round)
				enemy_super_potions = 0
				match GameData.celestial_flight_current_round:
					1:
						battle_title_lbl.text = "🪽 EL VUELO CELESTIAL: RONDA 1/3 (vs Trío Alado)"
					2:
						battle_title_lbl.text = "🪽 EL VUELO CELESTIAL: RONDA 2/3 (vs Aves Legendarias)"
					3:
						battle_title_lbl.text = "🪽 EL VUELO CELESTIAL: BOSS FINAL (vs Lugia & Ho-Oh)"
					_:
						battle_title_lbl.text = "🪽 EL VUELO CELESTIAL"
			elif GameData.campaign_submode == "PRIMAL_CALL":
				rival_ids = GameData.get_primal_call_round_rival_team(GameData.primal_call_current_round)
				enemy_super_potions = 0
				match GameData.primal_call_current_round:
					1:
						battle_title_lbl.text = "🌋 LLAMADO PRIMIGENIO: RONDA 1/4 (vs Team Magma)"
					2:
						battle_title_lbl.text = "🌊 LLAMADO PRIMIGENIO: RONDA 2/4 (vs Team Aqua)"
					3:
						battle_title_lbl.text = "⚡ LLAMADO PRIMIGENIO: RONDA 3/4 (vs Kyogre & Groudon)"
					4:
						battle_title_lbl.text = "🌌 LLAMADO PRIMIGENIO: BOSS FINAL (vs Rayquaza & Deoxys)"
					_:
						battle_title_lbl.text = "🌋 EL LLAMADO PRIMIGENIO"
			elif GameData.campaign_submode == "CHAMPIONSHIP":
				rival_ids = GameData.get_championship_rival_team(GameData.championship_match_number)
				var match_info = GameData.get_championship_match_info(GameData.championship_match_number)
				enemy_super_potions = 1 if match_info.get("is_champion", false) else 0
				var t_name = GameData.get_localized_trainer_name(match_info, GameData.tr_text("Elite Four", "Alto Mando"))
				if match_info.get("is_champion", false):
					battle_title_lbl.text = (
						"👑 LIGA DE CAMPEONATO - COMBATE FINAL vs %s" if GameData.is_spanish() else "👑 CHAMPIONSHIP LEAGUE - FINAL MATCH vs %s"
					) % t_name
				else:
					battle_title_lbl.text = (
						"🏆 LIGA DE CAMPEONATO - FASE %d / %d (%s)" if GameData.is_spanish() else "🏆 CHAMPIONSHIP LEAGUE - STAGE %d / %d (%s)"
					) % [GameData.championship_match_number, GameData.CHAMPIONSHIP_TOTAL_MATCHES, t_name]
			else:
				enemy_super_potions = 0
				rival_ids = GameData.get_campaign_rival_team(GameData.campaign_match_number)
				var match_info = GameData.get_tournament_match_info(GameData.campaign_match_number)
				var raw_p_name = str(match_info.get("phase_name", "Tournament"))
				var phase_lbl = raw_p_name
				if GameData.is_spanish():
					var p_map = {
						"Classification": "Clasificación",
						"Elimination": "Eliminatoria",
						"Grand Finale": "Gran Final",
						"Champion Match": "Combate de Campeón"
					}
					phase_lbl = p_map.get(raw_p_name, raw_p_name)
				if GameData.campaign_match_number == GameData.TOURNAMENT_TOTAL_MATCHES:
					var champ_n = str(match_info.get("champion_name", phase_lbl))
					battle_title_lbl.text = ("👑 %s - Combate %d / %d" if GameData.is_spanish() else "👑 %s - Battle %d / %d") % [champ_n, GameData.campaign_match_number, GameData.TOURNAMENT_TOTAL_MATCHES]
				else:
					battle_title_lbl.text = ("🏆 %s - Combate %d / %d" if GameData.is_spanish() else "🏆 %s - Battle %d / %d") % [phase_lbl, GameData.campaign_match_number, GameData.TOURNAMENT_TOTAL_MATCHES]
				GameData.enemy_team_ids = rival_ids.duplicate()
				
			enemy_team = []
			var is_stadium_run = (GameData.campaign_submode == "TOURNAMENT")
			for eid in rival_ids:
				var inst = GameData.create_pokemon_instance(eid, not is_stadium_run)
				if inst:
					enemy_team.append(inst)
		
		# Asignar Foil especial y Nivel Upgrade a los Pokémon As de Stadium, Líderes de Gimnasio o Alto Mando
		if not enemy_team.is_empty():
			var last_idx = enemy_team.size() - 1
			if GameData.campaign_submode == "TOURNAMENT":
				var ace_cfg = GameData.get_tournament_ace_config(GameData.campaign_match_number)
				if bool(ace_cfg.get("has_ace", false)):
					var ace_inst = enemy_team[last_idx]
					GameData.apply_upgrade_level_to_instance(ace_inst, int(ace_cfg.get("level", 5)), str(ace_cfg.get("nature", "")))
					var f_type = str(ace_cfg.get("foil_type", "gym_leader_ace"))
					ace_inst.foil_type = f_type
					if f_type == "gym_leader_ace":
						ace_inst.is_gym_leader_ace = true
					else:
						ace_inst.is_elite_four_ace = true
			elif GameData.campaign_submode == "ADVENTURE":
				var stage_info = GameData.get_adventure_stage_info(GameData.adventure_current_episode, GameData.adventure_current_stage)
				var is_boss_stage = bool(stage_info.get("is_boss", false)) or stage_info.get("badge_name", "") != ""
				var t_title = str(stage_info.get("trainer_title", stage_info.get("trainer_name", "")))
				var is_gym_leader = is_boss_stage and ("Líder" in t_title or "Gym Leader" in t_title or stage_info.get("badge_name", "") != "")
				var is_e4 = "Alto Mando" in t_title or "Elite Four" in t_title or "Campeón" in t_title or "Champion" in t_title
				if is_gym_leader:
					enemy_team[last_idx].foil_type = "gym_leader_ace"
					enemy_team[last_idx].is_gym_leader_ace = true
				elif is_e4:
					enemy_team[last_idx].foil_type = "elite_four_ace"
					enemy_team[last_idx].is_elite_four_ace = true
			elif GameData.campaign_submode == "PSYCHIC_DUEL":
				if GameData.psychic_duel_current_round == 3:
					enemy_team[last_idx].foil_type = "boss"
			elif GameData.campaign_submode == "CELESTIAL_FLIGHT":
				if GameData.celestial_flight_current_round == 3:
					for p_en in enemy_team:
						p_en.foil_type = "boss"
			elif GameData.campaign_submode == "PRIMAL_CALL":
				if GameData.primal_call_current_round in [3, 4]:
					for p_en in enemy_team:
						p_en.foil_type = "boss"
			elif GameData.campaign_submode == "CHAMPIONSHIP":
				enemy_team[last_idx].foil_type = "elite_four_ace"
				enemy_team[last_idx].is_elite_four_ace = true
	else:
		var p_ids = GameData.player_team_ids.duplicate()
		if p_ids.is_empty():
			if not GameData.player_unlocked_ids.is_empty():
				p_ids = [GameData.player_unlocked_ids[0]]
			elif GameData.tutorial_starter_id >= 0:
				p_ids = [GameData.tutorial_starter_id]
			else:
				p_ids = [0]
		var e_ids = GameData.enemy_team_ids.duplicate()
		if e_ids.is_empty():
			e_ids = [4]
			
		var use_online_std_stats = GameData.is_online_pvp or GameData.is_online_tourney_mode
		player_team = []
		for p_i in range(p_ids.size()):
			var pid = p_ids[p_i]
			var inst = GameData.create_pokemon_instance(pid, not use_online_std_stats)
			if inst:
				if not use_online_std_stats and p_i < GameData.player_team_held_items.size():
					inst.held_item = GameData.player_team_held_items[p_i]
				player_team.append(inst)
		if player_team.is_empty():
			var fallback_inst = GameData.create_pokemon_instance(0, not use_online_std_stats)
			if fallback_inst:
				player_team.append(fallback_inst)
				
		enemy_team = []
		for eid in e_ids:
			var inst = GameData.create_pokemon_instance(eid, not use_online_std_stats)
			if inst:
				enemy_team.append(inst)
		if enemy_team.is_empty():
			var fallback_e_inst = GameData.create_pokemon_instance(4, not use_online_std_stats)
			if fallback_e_inst:
				enemy_team.append(fallback_e_inst)
			
		if GameData.is_online_tourney_mode:
			var r_lbl = GameData.tr_text("Quarterfinals", "Cuartos") if GameData.online_tourney_match_index < 4 else (
				GameData.tr_text("Semifinals", "Semifinales") if GameData.online_tourney_match_index < 6 else GameData.tr_text("Grand Final", "Gran Final")
			)
			var opp_disp = GameData.online_tourney_opponent_name if not GameData.online_tourney_opponent_name.is_empty() else GameData.online_rival_name
			battle_title_lbl.text = "🏆 %s vs %s" % [r_lbl, opp_disp]
		elif GameData.is_online_pvp:
			battle_title_lbl.text = "🌐 Online vs %s (%d vs %d)" % [GameData.online_rival_name, player_team.size(), enemy_team.size()]
		else:
			battle_title_lbl.text = "Quick Battle (%d vs %d)" % [player_team.size(), enemy_team.size()]
		
	# Aplicar Dificultad de IA a todo el equipo rival (Naturalezas, Niveles de Upgrade, Objetos y Pociones)
	if not GameData.is_tutorial_mode and not GameData.is_pvp_mode and not GameData.is_online_pvp and not GameData.is_online_tourney_mode:
		var b_diff = GameData.get_effective_battle_difficulty()
		var has_boss_or_final := false
		for e_i in range(enemy_team.size()):
			var e_inst = enemy_team[e_i]
			if not e_inst:
				continue
			var is_ace_flag = bool(e_inst.is_gym_leader_ace) or bool(e_inst.is_elite_four_ace) or (e_inst.foil_type in ["gym_leader_ace", "elite_four_ace", "boss"])
			var is_final_flag = bool(e_inst.is_elite_four_ace) or (e_inst.foil_type == "boss") or (GameData.campaign_submode == "TOURNAMENT" and GameData.campaign_match_number == GameData.TOURNAMENT_TOTAL_MATCHES and e_i == enemy_team.size() - 1) or (GameData.campaign_submode == "CHAMPIONSHIP" and GameData.championship_match_number >= 5)
			if is_ace_flag or is_final_flag:
				has_boss_or_final = true
			GameData.apply_difficulty_to_enemy_instance(e_inst, b_diff, is_ace_flag, is_final_flag)
		if b_diff == GameData.DIFFICULTY_EASY:
			enemy_super_potions = 0
		elif b_diff == GameData.DIFFICULTY_HARD and has_boss_or_final:
			enemy_super_potions = maxi(enemy_super_potions, 2 if (GameData.campaign_submode in ["CHAMPIONSHIP", "PSYCHIC_DUEL", "CELESTIAL_FLIGHT", "PRIMAL_CALL"] or GameData.campaign_match_number == GameData.TOURNAMENT_TOTAL_MATCHES) else 1)
		if battle_title_lbl and b_diff != GameData.DIFFICULTY_NORMAL:
			var d_tag = "🟢 FÁCIL" if (b_diff == GameData.DIFFICULTY_EASY and GameData.is_spanish()) else ("🟢 EASY" if b_diff == GameData.DIFFICULTY_EASY else ("🔴 DIFÍCIL" if GameData.is_spanish() else "🔴 HARD"))
			battle_title_lbl.text = "%s · %s" % [battle_title_lbl.text, d_tag]

	# Seleccionar el primer Pokémon vivo del jugador
	active_player_idx = 0
	for i in range(player_team.size()):
		if player_team[i] and player_team[i].current_hp > 0:
			active_player_idx = i
			break
	active_enemy_idx = 0
	
	chk_boost.button_pressed = false
	can_player_act = false
	is_player_turn = false
	update_ui()
	set_controls_enabled(false)
	
	var active_p = get_active_player()
	var active_e = get_active_enemy()
	
	round_number = 0
	round_step = 0
	
	var mode_str = "QUICK BATTLE"
	if GameData.is_online_tourney_mode:
		mode_str = "ONLINE TOURNEY"
	elif GameData.is_tutorial_mode and not GameData.is_campaign_mode:
		mode_str = "COMBAT TUTORIAL"
	elif GameData.is_online_pvp:
		mode_str = "ONLINE BATTLE"
	elif GameData.is_campaign_mode:
		GameData.is_tutorial_mode = false
		GameData.just_completed_tutorial = false
		GameData.just_completed_tutorial_combat1 = false
		if GameData.campaign_submode == "COOP":
			var m_total_c = _CoopData.get_total_matches(GameData.coop_adventure_id)
			mode_str = "CO-OP 2v2 (%d/%d) - %s" % [GameData.coop_match_number, m_total_c, get_enemy_trainer_name()]
		elif GameData.campaign_submode == "LAKE_OF_RAGE":
			mode_str = "EL LAGO DE LA FURIA - GYARADOS ROJO (BOSS)"
		elif GameData.campaign_submode == "PSYCHIC_DUEL":
			mode_str = "DUELO CONTRA LOS PSÍQUICOS (RONDA %d/3)" % GameData.psychic_duel_current_round
		elif GameData.campaign_submode == "CELESTIAL_FLIGHT":
			mode_str = "EL VUELO CELESTIAL (RONDA %d/3)" % GameData.celestial_flight_current_round
		elif GameData.campaign_submode == "PRIMAL_CALL":
			mode_str = "EL LLAMADO PRIMIGENIO (RONDA %d/4)" % GameData.primal_call_current_round
		elif GameData.campaign_submode == "ADVENTURE":
			var total_stages = GameData.get_adventure_total_stages(GameData.adventure_current_episode)
			var stage_info = GameData.get_adventure_stage_info(GameData.adventure_current_episode, GameData.adventure_current_stage)
			var is_es = (GameData.settings_language == "es")
			var trainer_name = str(stage_info.get("trainer_name_es" if is_es else "trainer_name", stage_info.get("trainer_name", "Trainer")))
			var ep_info = GameData.get_adventure_episode_info(GameData.adventure_current_episode)
			if ep_info.get("is_branching", false):
				var cur_route = GameData.get_adventure_selected_route(GameData.adventure_current_episode)
				var r_info = GameData.get_adventure_route_info(GameData.adventure_current_episode, cur_route)
				var r_name = str(r_info.get("name_es" if is_es else "name", r_info.get("name", "Route")))
				var ep_num = GameData.adventure_current_episode
				var ep_roman = "V" if ep_num == 5 else ("VI" if ep_num == 6 else ("VII" if ep_num == 7 else ("Johto VI" if ep_num == 106 else ("Johto VII" if ep_num == 107 else ("Johto VIII" if ep_num == 108 else ("Hoenn IV" if ep_num == 204 else ("Hoenn VI" if ep_num == 206 else ("Hoenn VIII" if ep_num == 208 else ("Sinnoh IV" if ep_num == 304 else ("Sinnoh VI" if ep_num == 306 else ("Sinnoh VIII" if ep_num == 308 else str(ep_num))))))))))))
				mode_str = "ADVENTURE EP. %s - %s: %s (%d/%d)" % [ep_roman, r_name.to_upper(), trainer_name.to_upper(), GameData.adventure_current_stage, total_stages]
			else:
				mode_str = "ADVENTURE EP. %d: %s (%d/%d)" % [GameData.adventure_current_episode, trainer_name.to_upper(), GameData.adventure_current_stage, total_stages]
		else:
			var match_info_start = GameData.get_tournament_match_info(GameData.campaign_match_number)
			var raw_ps = str(match_info_start.get("phase_name", "Tournament"))
			var ps_disp = raw_ps.to_upper()
			if GameData.is_spanish():
				var ps_map = {"Classification": "CLASIFICACIÓN", "Elimination": "ELIMINATORIA", "Grand Finale": "GRAN FINAL", "Champion Match": "COMBATE DE CAMPEÓN"}
				ps_disp = ps_map.get(raw_ps, raw_ps.to_upper())
			mode_str = ("%s (Combate %d/%d)" if GameData.is_spanish() else "%s (Battle %d/%d)") % [ps_disp, GameData.campaign_match_number, GameData.TOURNAMENT_TOTAL_MATCHES]
	_update_combat_log_headers()
	var p_tname = get_player_trainer_name()
	var e_tname = get_enemy_trainer_name()
	if GameData.is_spanish():
		log_action("[b]%s[/b] • %s vs %s" % [mode_str, active_p.name, active_e.name], "GLOBAL")
	else:
		log_action("[b]%s[/b] • %s vs %s" % [mode_str, active_p.name, active_e.name], "GLOBAL")
	if GameData.is_campaign_mode and GameData.campaign_submode == "ADVENTURE":
		var stage_info = GameData.get_adventure_stage_info(GameData.adventure_current_episode, GameData.adventure_current_stage)
		var is_es = (GameData.settings_language == "es")
		var intro_dialogue = str(stage_info.get("intro_es" if is_es else "intro", stage_info.get("intro", "")))
		var trainer_name = str(stage_info.get("trainer_name_es" if is_es else "trainer_name", stage_info.get("trainer_name", "Opponent")))
		if intro_dialogue != "":
			log_action("💬 [b]%s[/b]: \"%s\"" % [trainer_name, intro_dialogue], "GLOBAL")
	elif GameData.is_campaign_mode and GameData.campaign_submode == "CHAMPIONSHIP":
		var match_info = GameData.get_championship_match_info(GameData.championship_match_number)
		var is_es = (GameData.settings_language == "es")
		var intro_dialogue = str(match_info.get("intro_es" if is_es else "intro", match_info.get("intro", "")))
		var trainer_name = str(match_info.get("trainer_name_es" if is_es else "trainer_name", match_info.get("trainer_name", "Alto Mando")))
		if intro_dialogue != "":
			log_action("💬 [b]%s[/b]: \"%s\"" % [trainer_name, intro_dialogue], "GLOBAL")
	if active_p.has_passive and active_p.passive_name == "String Shot":
		log_action("✨ [b]%s[/b]: [color=cyan]String Shot[/color] (-8 SPD)" % active_p.name, "PLAYER")
	if active_e.has_passive and active_e.passive_name == "String Shot":
		log_action("✨ [b]%s[/b]: [color=cyan]String Shot[/color] (-8 SPD)" % active_e.name, "ENEMY")
	if GameData.is_online_pvp and not OnlineManager.is_host:
		_trigger_entry_passives(active_e, active_p, false)
		_trigger_entry_passives(active_p, active_e, true)
	else:
		_trigger_entry_passives(active_p, active_e, true)
		_trigger_entry_passives(active_e, active_p, false)
	
	if GameData.is_campaign_mode and GameData.campaign_submode == "ADVENTURE":
		var cur_ep = GameData.adventure_current_episode
		if cur_ep == 305:
			log_action("🌫️ [color=purple]" + GameData.tr_text("Eerie Mist: Ghost & Dark +2 DMG", "Niebla Espectral: Fantasma y Siniestro +2 DMG") + "[/color]", "GLOBAL")
		elif cur_ep == 307:
			log_action("❄️ [color=cyan]" + GameData.tr_text("Hail Blizzard: Ice & Water +2 DMG", "Ventisca Polar: Hielo y Agua +2 DMG") + "[/color]", "GLOBAL")
		elif cur_ep == 308:
			var cur_r = GameData.get_adventure_selected_route(308)
			if cur_r == "spear_pillar":
				trick_room_turns = 99
				log_action("🌀 [color=purple]" + GameData.tr_text("Space-Time Distortion: Permanent Trick Room!", "¡Distorsión Espaciotemporal: Espacio Raro!") + "[/color]", "GLOBAL")
	
	if GameData.is_campaign_mode and not GameData.is_tutorial_mode:
		GameData.record_campaign_battle_participation()
	
	turn_badge.text = "STARTING BATTLE..."
	turn_badge.modulate = Color(1.0, 0.85, 0.2)
	
	var timer = get_tree().create_timer(2.2)
	timer.timeout.connect(start_new_round)

# --- REGLA DE DAÑO FRACCIONADO ---
func get_effective_move_cost(move, attacker = null, defender = null) -> int:
	if not move:
		return 1
	var cost = move.cost
	if move.name == "Quick Attack" and attacker and defender:
		if get_pokemon_effective_speed(attacker, defender) > get_pokemon_effective_speed(defender, attacker):
			cost = max(1, cost - 1)
	if move.effect_type == "MULTI_ATTACK" and attacker:
		cost = min(cost, max(1, attacker.max_energy))
	if defender and defender.current_hp > 0 and defender.has_passive and defender.passive_name == "Pressure" and cost > 0:
		if attacker:
			cost = min(attacker.max_energy, cost + 1)
		else:
			cost += 1
	return cost

func get_effective_min_energy_req(move, attacker = null, defender = null) -> int:
	if not move:
		return 1
	var eff_cost = get_effective_move_cost(move, attacker, defender)
	if move.min_energy_req >= move.cost:
		return eff_cost
	return min(move.min_energy_req, eff_cost)

func _scale_pct_bonus(base_val: int, pct: float) -> int:
	if base_val <= 0 or pct <= 0.0:
		return 0
	return max(1, int(round(float(base_val) * pct)))

func _get_boost_dmg_type_pct(move, defender) -> float:
	if not move or not defender or move.effect_type != "BOOST_DMG_TYPE":
		return 0.0
	var desc_u = move.description.to_upper()
	if "NON-NORMAL" in desc_u:
		return 0.25 if defender.type != "NORMAL" else 0.0
	if "FIGHTING" in desc_u and defender.type == "FIGHTING":
		return 0.45
	if "GRASS" in desc_u and defender.type == "GRASS":
		return 0.45
	if "NORMAL" in desc_u and defender.type == "NORMAL":
		return 0.45
	return 0.0

func _get_boost_dmg_type_bonus(move, defender, cur_dmg: int = -1) -> int:
	var pct = _get_boost_dmg_type_pct(move, defender)
	if pct <= 0.0:
		return 0
	var ref_dmg = cur_dmg if cur_dmg > 0 else (int(move.base_damage) if ("base_damage" in move) else 10)
	return _scale_pct_bonus(ref_dmg, pct)

func _get_snowball_pct(move) -> float:
	if not move:
		return 0.25
	if move.name == "Fire Spin":
		return 0.30
	return 0.25

func calculate_move_damage(move, energy_spent: int, eff_cost: int = -1, attacker = null, defender = null, is_charged_release: bool = false) -> int:
	if move.effect_type == "MULTI_ATTACK":
		return 0
	var base_dmg_val: int = move.base_damage if ("base_damage" in move) else int(move.get("power", move.get("dmg", 0)))
	if base_dmg_val <= 0:
		return 0
	var c = eff_cost if eff_cost >= 0 else (move.cost if ("cost" in move) else 0)
	var base_pow: float = float(base_dmg_val)
	if not is_charged_release and c > 1 and energy_spent < c:
		if move.effect_type == "MINIMIZE":
			var missing = c - energy_spent
			base_pow = maxf(1.0, base_pow - float(missing * 12))
		else:
			var fraction = float(energy_spent) / float(c)
			base_pow = base_pow * fraction
	
	if attacker != null and defender != null:
		var atk_val: float = float(attacker.get_effective_attack() if (attacker is Object and attacker.has_method("get_effective_attack")) else (attacker.get("attack", 10) if (attacker is Dictionary and "attack" in attacker) else 10))
		var def_val: float = float(defender.get_effective_defense() if (defender is Object and defender.has_method("get_effective_defense")) else (defender.get("defense", 10) if (defender is Dictionary and "defense" in defender) else 10))
		var ratio: float = atk_val / maxf(1.0, def_val)
		return max(1, int(round(base_pow * ratio)))
	return max(1, int(round(base_pow)))

# --- CICLO DE RONDAS Y TURNOS BASADO EN SPEED ---
func start_new_round() -> void:
	if is_battle_over or check_team_defeat():
		return
	if is_enemy_fainting or is_player_fainting:
		var t = get_tree().create_timer(0.4)
		t.timeout.connect(start_new_round)
		return
		
	is_busy = false
	can_player_act = false
	is_player_turn = false
	is_waiting_for_online_opponent = false
	is_processing_opponent_action = false
	set_controls_enabled(false)
		
	round_number += 1
	round_step = 0
	
	var p = get_active_player()
	var e = get_active_enemy()
	var p_spd = get_pokemon_effective_speed(p, e)
	var e_spd = get_pokemon_effective_speed(e, p)
	
	var p_quick_claw = (p != null and p.held_item == "quick_claw" and _online_deterministic_roll(_get_online_role_for_side(true) + "_QC") < 0.25)
	var e_quick_claw = (e != null and e.held_item == "quick_claw" and _online_deterministic_roll(_get_online_role_for_side(false) + "_QC") < 0.25)
	
	var initiative_msg = ""
	var is_sp = GameData.is_spanish()
	var spd_lbl = "VEL" if is_sp else "SPD"
	var p_is_faster = (p_spd < e_spd) if (trick_room_turns > 0) else (p_spd > e_spd)
	var e_is_faster = (e_spd < p_spd) if (trick_room_turns > 0) else (e_spd > p_spd)
	var tr_tag = (" [color=purple]🌀 TR(%d)[/color]" % trick_room_turns) if trick_room_turns > 0 else ""
	
	if p_quick_claw and not e_quick_claw:
		round_order = ["PLAYER", "ENEMY"]
		initiative_msg = ("⚡ [b]%s[/b] " + ("¡Garra Rápida! Ataca primero" if is_sp else "Quick Claw! Acts first") + "%s") % [p.name, tr_tag]
	elif e_quick_claw and not p_quick_claw:
		round_order = ["ENEMY", "PLAYER"]
		initiative_msg = ("⚡ Rival [b]%s[/b] " + ("¡Garra Rápida! Ataca primero" if is_sp else "Quick Claw! Acts first") + "%s") % [e.name, tr_tag]
	elif p_is_faster:
		round_order = ["PLAYER", "ENEMY"]
		initiative_msg = ("[b]%s[/b] (%s %d vs %d) " + ("va primero" if is_sp else "goes first") + "%s") % [p.name, spd_lbl, p_spd, e_spd, tr_tag]
	elif e_is_faster:
		round_order = ["ENEMY", "PLAYER"]
		initiative_msg = ("Rival [b]%s[/b] (%s %d vs %d) " + ("va primero" if is_sp else "goes first") + "%s") % [e.name, spd_lbl, e_spd, p_spd, tr_tag]
	else:
		var coin = randf() < 0.5
		if _is_coop_battle():
			coin = (round_number % 2 == 1)
		elif GameData.is_online_pvp:
			var host_wins = (round_number % 2 == 1)
			coin = host_wins if OnlineManager.is_host else (not host_wins)
		elif GameData.is_tutorial_mode:
			coin = true
		if coin:
			round_order = ["PLAYER", "ENEMY"]
			initiative_msg = ("🪙 " + ("Empate (%d): [b]%s[/b] va primero" if is_sp else "Tie (%d): [b]%s[/b] goes first") + "%s") % [p_spd, p.name, tr_tag]
		else:
			round_order = ["ENEMY", "PLAYER"]
			initiative_msg = ("🪙 " + ("Empate (%d): Rival [b]%s[/b] va primero" if is_sp else "Tie (%d): Rival [b]%s[/b] goes first") + "%s") % [p_spd, e.name, tr_tag]
			
	log_action(initiative_msg, "GLOBAL")
	update_ui()
	set_controls_enabled(false)
	
	var starter_name = p.name if round_order[0] == "PLAYER" else e.name
	turn_badge.text = "ROUND %d (%s starts)" % [round_number, starter_name]
	turn_badge.modulate = Color(1.0, 0.85, 0.2)
	
	if GameData.is_tutorial_mode and round_number == 1 and not tutorial_steps_shown.get("step1", false):
		if GameData.tutorial_combat_phase == 2:
			_show_tutorial_callout(
				"step1",
				GameData.tr_text("TUTORIAL • PHASE 2 (1/3)", "TUTORIAL • FASE 2 (1/3)"),
				GameData.tr_text("🎒 Using Items in Battle", "🎒 Usar Objetos en Batalla"),
				GameData.tr_text(
					"Tap [b]Bag 🎒[/b] during your turn to use items!\n\nA [b]Potion[/b] heals [b]+25 HP[/b] on your active or benched Pokémon without losing your attack.",
					"¡Toca [b]Mochila 🎒[/b] en tu turno para usar objetos!\n\nUna [b]Poción[/b] cura [b]+25 HP[/b] a tu Pokémon activo o en banca sin perder tu ataque."
				),
				GameData.tr_text("Next ➡️", "Siguiente ➡️"),
				func():
					_show_tutorial_callout(
						"step1b",
						GameData.tr_text("TUTORIAL • PHASE 2 (2/3)", "TUTORIAL • FASE 2 (2/3)"),
						GameData.tr_text("🏪 Campaign Bag & Shop", "🏪 Mochila y Tienda"),
						GameData.tr_text(
							"In Campaigns, each item has its own bag limit (e.g. 10 Potions, 5 Revives).\n\nThe [b]Item Shop[/b] opens at the [b]Start[/b], [b]Mid-Run[/b], and [b]Pre-Final[/b] camps.",
							"En Campañas cada objeto tiene su propio límite (ej. 10 Pociones, 5 Revivir).\n\nLa [b]Tienda[/b] abre al [b]Inicio[/b], [b]Mitad de Ruta[/b] y [b]Pre-Final[/b]."
						),
						GameData.tr_text("Next ➡️", "Siguiente ➡️"),
						func():
							_show_tutorial_callout(
								"step2",
								GameData.tr_text("TUTORIAL • PHASE 2 (3/3)", "TUTORIAL • FASE 2 (3/3)"),
								GameData.tr_text("🔄 Bench & Switching", "🔄 Banca y Relevo"),
								GameData.tr_text(
									"Check the [b]Bench Row[/b] below! Tap a benched ally anytime to swap them in.\n\nBenched Pokémon also recharge [b]Energy (⚡)[/b] while waiting!",
									"¡Mira tu [b]Banca[/b] abajo! Toca a un aliado en banca para hacer relevo cuando necesites.\n\n¡Además recargan [b]Energía (⚡)[/b] mientras esperan!"
								),
								GameData.tr_text("Let's Fight! ⚔️", "¡A Luchar! ⚔️"),
								func():
									var t_next = get_tree().create_timer(0.6)
									t_next.timeout.connect(execute_round_turn)
							)
					)
			)
			return
		else:
			_show_tutorial_callout(
				"step1",
				GameData.tr_text("TUTORIAL • STEP 1 OF 6", "TUTORIAL • PASO 1 DE 6"),
				GameData.tr_text("🎓 Welcome to Combat!", "🎓 ¡Bienvenido al Combate!"),
				GameData.tr_text(
					"Your [color=coral][b]%s[/b][/color] is at the bottom; rival [color=lightgreen][b]%s[/b][/color] is at the top.\n\nTap [b]🔍[/b] on any card to inspect its [b]Passive Ability[/b] and tap [b]⚖️ Types[/b] anytime to view weaknesses (x2) and resistances (x0.5)." % [p.name, e.name],
					"Tu [color=coral][b]%s[/b][/color] está abajo y el rival [color=lightgreen][b]%s[/b][/color] arriba.\n\nToca [b]🔍[/b] en cualquier carta para ver su [b]Habilidad Pasiva[/b] y [b]⚖️ Tipos[/b] para revisar debilidades (x2) y resistencias (x0.5)." % [p.name, e.name]
				),
				GameData.tr_text("Next ➡️", "Siguiente ➡️"),
				func():
					_show_tutorial_callout(
						"step2",
						GameData.tr_text("TUTORIAL • STEP 2 OF 6", "TUTORIAL • PASO 2 DE 6"),
						GameData.tr_text("⏩ Speed & Initiative", "⏩ Velocidad e Iniciativa"),
						GameData.tr_text(
							"Every round starts with a [b]Speed (SPD)[/b] check: the faster Pokémon acts first (🪙 Coin Toss on ties).\n\nYour [b]%s[/b] won initiative and attacks first!" % p.name,
							"Cada ronda empieza revisando la [b]Velocidad (SPD)[/b]: el más rápido actúa primero (🪙 Moneda en empate).\n\n¡Tu [b]%s[/b] ganó la iniciativa y ataca primero!" % p.name
						),
						GameData.tr_text("Got It! ➡️", "¡Entendido! ➡️"),
						func():
							var t_next = get_tree().create_timer(0.6)
							t_next.timeout.connect(execute_round_turn)
					)
			)
			return
	
	var timer = get_tree().create_timer(1.2)
	timer.timeout.connect(execute_round_turn)

func execute_round_turn() -> void:
	if is_battle_over or check_team_defeat():
		return
	if is_enemy_fainting or is_player_fainting:
		var t = get_tree().create_timer(0.4)
		t.timeout.connect(execute_round_turn)
		return
		
	if round_step < 0 or round_step >= round_order.size():
		_finish_round()
		return
		
	if round_order[round_step] == "PLAYER":
		start_player_turn()
	else:
		start_enemy_turn()

var _last_status_clears: Dictionary = {}

func _get_online_role_for_side(is_player: bool) -> String:
	if OnlineManager.is_host:
		return "HOST" if is_player else "GUEST"
	return "GUEST" if is_player else "HOST"

func _online_deterministic_roll(tag: String) -> float:
	if _is_coop_battle():
		var rng_c = RandomNumberGenerator.new()
		rng_c.seed = hash("%s|%d|%d|%s" % [OnlineManager.coop_code, GameData.coop_match_number, round_number, tag])
		return rng_c.randf()
	if not GameData.is_online_pvp:
		return randf()
	var rng = RandomNumberGenerator.new()
	rng.seed = hash("%s|%d|%s" % [OnlineManager.room_code, round_number, tag])
	return rng.randf()

func _apply_opponent_status_clears(actor, clears: Dictionary) -> void:
	if not actor or clears.is_empty():
		return
	if bool(clears.get("woke_up", false)):
		actor.is_asleep_turns = 0
		actor.immune_sleep_rounds = 1
		log_action("✨ [b]%s[/b] [color=green]%s[/color]" % [actor.name, GameData.tr_text("woke up!", "¡despertó!")], "ENEMY")
	if bool(clears.get("thawed", false)):
		actor.is_frozen = false
		actor.frozen_turns = 0
		actor.immune_freeze_rounds = 1
		log_action("🔥 [b]%s[/b] [color=orange]%s[/color]" % [actor.name, GameData.tr_text("thawed out!", "¡se descongeló!")], "ENEMY")
	if bool(clears.get("cured_paralysis", false)):
		actor.is_paralyzed = false
		actor.paralyze_turns = 0
		actor.immune_paralyze_rounds = 1
		log_action("✨ [b]%s[/b] [color=green]%s[/color]" % [actor.name, GameData.tr_text("recovered from paralysis!", "¡se recuperó de la parálisis!")], "ENEMY")
	if bool(clears.get("resisted_paralysis", false)):
		log_action("⚡ [b]%s[/b] [color=yellow]%s[/color]" % [actor.name, GameData.tr_text("resisted paralysis!", "¡resiste parálisis!")], "ENEMY")
	if bool(clears.get("snapped_confusion", false)):
		actor.is_confused = false
		actor.confused_turns = 0
		actor.immune_confusion_rounds = 1
		log_action("✨ [b]%s[/b] [color=green]%s[/color]" % [actor.name, GameData.tr_text("snapped out of confusion!", "¡salió de confusión!")], "ENEMY")
	if bool(clears.get("pushed_confusion", false)):
		log_action("🌀 [b]%s[/b] [color=magenta]%s[/color]" % [actor.name, GameData.tr_text("pushed through confusion!", "¡atacó pese a la confusión!")], "ENEMY")
	update_ui()

func _serialize_online_pokemon_state(p) -> Dictionary:
	if not p:
		return {}
	return {
		"hp": int(p.current_hp),
		"en": int(p.current_energy),
		"ta": int(p.temp_attack_mod),
		"td": int(p.temp_defense_mod),
		"ts": int(p.temp_speed_mod),
		"tac": int(p.temp_accuracy_mod),
		"tev": int(p.temp_evasion_mod),
		"smt": int(p.stat_mod_turns),
		"sme": int(p.speed_mod_expires_round),
		"type": str(p.type),
		"weak": str(p.weakness),
		"res": str(p.resistant),
		"bt": int(p.burn_turns),
		"bd": int(p.burn_dmg),
		"ibr": int(p.immune_burn_rounds),
		"psn": bool(p.is_poisoned),
		"psnt": int(p.poison_turns),
		"tox": bool(p.toxic_envenomed),
		"tc": int(p.toxic_counter),
		"ipnr": int(p.immune_poison_rounds),
		"fl": bool(p.is_flinched),
		"wfl": bool(p.was_flinched_last_round),
		"ftr": bool(p.flinched_this_round),
		"tdl": bool(p.took_damage_last_turn),
		"par": bool(p.is_paralyzed),
		"pt": int(p.paralyze_turns),
		"ipr": int(p.immune_paralyze_rounds),
		"slp": int(p.is_asleep_turns),
		"isr": int(p.immune_sleep_rounds),
		"frz": bool(p.is_frozen),
		"fzt": int(p.frozen_turns),
		"ifr": int(p.immune_freeze_rounds),
		"cnf": bool(p.is_confused),
		"cft": int(p.confused_turns),
		"icr": int(p.immune_confusion_rounds),
		"sd": int(p.is_seeded_turns),
		"cd": int(p.is_constricted_dmg),
		"ct": int(p.constricted_turns),
		"sr": int(p.shield_reduction),
		"st": int(p.shield_turns),
		"whp": int(p.wall_hp),
		"ev": bool(p.is_evasive),
		"erd": int(p.evasive_reflects_dmg),
		"dig": bool(p.is_digging),
		"rst": bool(p.rest_next_turn),
		"chg": str(p.charging_move),
		"lmu": str(p.last_move_used),
		"cmc": int(p.consecutive_move_count),
		"db": int(p.damage_buff),
		"dbt": int(p.damage_buff_turns),
		"fdb": int(p.foe_damage_debuff),
		"fdt": int(p.foe_damage_debuff_turns),
		"lfm": str(p.lock_foe_move),
		"lfmt": int(p.lock_foe_move_turns),
		"amn": bool(p.amnesia_active),
		"gbt": int(p.ground_boost_turns),
		"sbs": int(p.speed_boost_stacks),
		"ffb": bool(p.flash_fire_boosted),
		"ccg": bool(p.color_change_guard),
		"ipd": float(p.intimidate_pct_debuff),
		"sbb": int(p.shield_breaker_bonus)
	}

func _apply_online_pokemon_state(p, snap: Dictionary) -> bool:
	if not p or snap.is_empty():
		return false
	var changed = false
	if snap.has("hp"):
		var target_hp = clampi(int(snap["hp"]), 0, p.max_hp)
		if p.current_hp != target_hp:
			print("[OnlineSync] Reconciled HP for %s: %d -> %d" % [p.name, p.current_hp, target_hp])
			p.current_hp = target_hp
			changed = true
	if snap.has("en"):
		var target_en = clampi(int(snap["en"]), 0, p.max_energy)
		if p.current_energy != target_en:
			p.current_energy = target_en
			changed = true
	if snap.has("ta"): p.temp_attack_mod = int(snap["ta"])
	if snap.has("td"): p.temp_defense_mod = int(snap["td"])
	if snap.has("ts"): p.temp_speed_mod = int(snap["ts"])
	if snap.has("tac"): p.temp_accuracy_mod = int(snap["tac"])
	if snap.has("tev"): p.temp_evasion_mod = int(snap["tev"])
	if snap.has("smt"): p.stat_mod_turns = int(snap["smt"])
	if snap.has("sme"): p.speed_mod_expires_round = int(snap["sme"])
	if snap.has("type"): p.type = str(snap["type"])
	if snap.has("weak"): p.weakness = str(snap["weak"])
	if snap.has("res"): p.resistant = str(snap["res"])
	if snap.has("bt"): p.burn_turns = int(snap["bt"])
	if snap.has("bd"): p.burn_dmg = int(snap["bd"])
	if snap.has("ibr"): p.immune_burn_rounds = int(snap["ibr"])
	if snap.has("psn"): p.is_poisoned = bool(snap["psn"])
	if snap.has("psnt"): p.poison_turns = int(snap["psnt"])
	if snap.has("tox"): p.toxic_envenomed = bool(snap["tox"])
	if snap.has("tc"): p.toxic_counter = int(snap["tc"])
	if snap.has("ipnr"): p.immune_poison_rounds = int(snap["ipnr"])
	if snap.has("fl"): p.is_flinched = bool(snap["fl"])
	if snap.has("wfl"): p.was_flinched_last_round = bool(snap["wfl"])
	if snap.has("ftr"): p.flinched_this_round = bool(snap["ftr"])
	if snap.has("tdl"): p.took_damage_last_turn = bool(snap["tdl"])
	if snap.has("par"): p.is_paralyzed = bool(snap["par"])
	if snap.has("pt"): p.paralyze_turns = int(snap["pt"])
	if snap.has("ipr"): p.immune_paralyze_rounds = int(snap["ipr"])
	if snap.has("slp"): p.is_asleep_turns = int(snap["slp"])
	if snap.has("isr"): p.immune_sleep_rounds = int(snap["isr"])
	if snap.has("frz"): p.is_frozen = bool(snap["frz"])
	if snap.has("fzt"): p.frozen_turns = int(snap["fzt"])
	if snap.has("ifr"): p.immune_freeze_rounds = int(snap["ifr"])
	if snap.has("cnf"): p.is_confused = bool(snap["cnf"])
	if snap.has("cft"): p.confused_turns = int(snap["cft"])
	if snap.has("icr"): p.immune_confusion_rounds = int(snap["icr"])
	if snap.has("sd"): p.is_seeded_turns = int(snap["sd"])
	if snap.has("cd"): p.is_constricted_dmg = int(snap["cd"])
	if snap.has("ct"): p.constricted_turns = int(snap["ct"])
	if snap.has("sr"): p.shield_reduction = int(snap["sr"])
	if snap.has("st"): p.shield_turns = int(snap["st"])
	if snap.has("whp"): p.wall_hp = int(snap["whp"])
	if snap.has("ev"): p.is_evasive = bool(snap["ev"])
	if snap.has("erd"): p.evasive_reflects_dmg = int(snap["erd"])
	if snap.has("dig"): p.is_digging = bool(snap["dig"])
	if snap.has("rst"): p.rest_next_turn = bool(snap["rst"])
	if snap.has("chg"): p.charging_move = str(snap["chg"])
	if snap.has("lmu"): p.last_move_used = str(snap["lmu"])
	if snap.has("cmc"): p.consecutive_move_count = int(snap["cmc"])
	if snap.has("db"): p.damage_buff = int(snap["db"])
	if snap.has("dbt"): p.damage_buff_turns = int(snap["dbt"])
	if snap.has("fdb"): p.foe_damage_debuff = int(snap["fdb"])
	if snap.has("fdt"): p.foe_damage_debuff_turns = int(snap["fdt"])
	if snap.has("lfm"): p.lock_foe_move = str(snap["lfm"])
	if snap.has("lfmt"): p.lock_foe_move_turns = int(snap["lfmt"])
	if snap.has("amn"): p.amnesia_active = bool(snap["amn"])
	if snap.has("gbt"): p.ground_boost_turns = int(snap["gbt"])
	if snap.has("sbs"): p.speed_boost_stacks = int(snap["sbs"])
	if snap.has("ffb"): p.flash_fire_boosted = bool(snap["ffb"])
	if snap.has("ccg"): p.color_change_guard = bool(snap["ccg"])
	if snap.has("ipd"): p.intimidate_pct_debuff = float(snap["ipd"])
	if snap.has("sbb"): p.shield_breaker_bonus = int(snap["sbb"])
	return changed

func _build_online_state_sync() -> Dictionary:
	var a_team: Array = []
	for p in player_team:
		a_team.append(_serialize_online_pokemon_state(p))
	var d_team: Array = []
	for e in enemy_team:
		d_team.append(_serialize_online_pokemon_state(e))
	return {
		"a_idx": active_player_idx,
		"d_idx": active_enemy_idx,
		"a_team": a_team,
		"d_team": d_team,
		"sand": sandstorm_turns,
		"hail": hail_turns,
		"grass": grassy_terrain_turns,
		"trick": trick_room_turns
	}

func _apply_online_state_sync(sync: Dictionary, run_faint_check: bool = true) -> void:
	if sync.is_empty():
		return
	var a_team = sync.get("a_team", [])
	if typeof(a_team) == TYPE_ARRAY:
		for i in range(min(a_team.size(), enemy_team.size())):
			if typeof(a_team[i]) == TYPE_DICTIONARY:
				_apply_online_pokemon_state(enemy_team[i], a_team[i])
	var d_team = sync.get("d_team", [])
	if typeof(d_team) == TYPE_ARRAY:
		for i in range(min(d_team.size(), player_team.size())):
			if typeof(d_team[i]) == TYPE_DICTIONARY:
				_apply_online_pokemon_state(player_team[i], d_team[i])
	if sync.has("sand"): sandstorm_turns = int(sync["sand"])
	if sync.has("hail"): hail_turns = int(sync["hail"])
	if sync.has("grass"): grassy_terrain_turns = int(sync["grass"])
	if sync.has("trick"): trick_room_turns = int(sync["trick"])
	if sync.has("a_idx") and not is_enemy_fainting:
		var a_i = int(sync["a_idx"])
		if a_i >= 0 and a_i < enemy_team.size() and enemy_team[a_i].current_hp > 0:
			active_enemy_idx = a_i
	update_ui()
	if run_faint_check:
		check_active_faint()

func _is_turn_action_allowed() -> bool:
	if is_busy or is_battle_over or is_enemy_fainting or is_player_fainting or not can_player_act:
		return false
	if is_player_turn:
		if _is_coop_battle() and not _is_my_coop_turn():
			return false
		return true
	if not is_player_turn and GameData.is_pvp_mode:
		return true
	return false

func _process_turn_start_status(actor, opponent, actor_img: Node, opponent_img: Node, is_player: bool) -> bool:
	if not actor or not opponent:
		return false
	var st_side = "PLAYER" if is_player else "ENEMY"

	# Leftovers (Restos): Holder restores 1/8 max HP (minimum 1) at the start of the turn
	if actor.held_item == "leftovers" and actor.current_hp > 0 and actor.current_hp < actor.max_hp:
		var rec_hp = max(1, int(float(actor.max_hp) / 8.0))
		var actual_rec = min(rec_hp, actor.max_hp - actor.current_hp)
		actor.current_hp += actual_rec
		log_action("🍎 [color=green]%s +%d HP (%s)[/color]" % [actor.name, actual_rec, GameData.tr_text("Leftovers", "Restos")], st_side)
		spawn_floating_combat_number(actor_img, actual_rec, true)
		GameData.play_combat_sfx("potion.wav")
		update_ui()
		
	# 1. Leech Seed (Seeded): 8% max HP (min 4) drained per turn for 3 turns
	if actor.is_seeded_turns > 0:
		actor.is_seeded_turns -= 1
		var s_dmg = max(4, int(round(float(actor.max_hp) * 0.08)))
		actor.current_hp = max(0, actor.current_hp - s_dmg)
		if actor.name == "Crystal Onix":
			register_boss_damage(s_dmg)
			actor.current_hp = actor.max_hp
		opponent.current_hp = min(opponent.max_hp, opponent.current_hp + s_dmg)
		log_action("🌱 [color=green]%s -%d HP → %s +%d HP[/color]" % [actor.name, s_dmg, opponent.name, s_dmg], st_side)
		play_damage_hit(actor_img, "GRASS", s_dmg)
		spawn_floating_combat_number(actor_img, -s_dmg, false)
		spawn_floating_combat_number(opponent_img, s_dmg, true)
		if check_active_faint():
			update_ui()
			if check_team_defeat():
				return true
			var timer = get_tree().create_timer(2.0)
			timer.timeout.connect(func():
				if is_player: end_player_turn() else: end_enemy_turn()
			)
			return true
				
	# 2. Burn: 3 turns duration, deals burn_dmg each turn, grants 1 round immunity on expiry
	if actor.burn_turns > 0:
		var bdmg = actor.burn_dmg
		actor.burn_turns -= 1
		actor.current_hp = max(0, actor.current_hp - bdmg)
		if actor.name == "Crystal Onix":
			register_boss_damage(bdmg)
			actor.current_hp = actor.max_hp
		log_action("🔥 [color=orange]%s -%d HP (%s)[/color]" % [actor.name, bdmg, GameData.tr_text("Burn", "Quemadura")], st_side)
		var target_overlay = player_status_overlay if actor == get_active_player() else enemy_status_overlay
		if target_overlay:
			target_overlay.trigger_burn_effect()
		play_damage_hit(actor_img, "FIRE", bdmg)
		spawn_floating_combat_number(actor_img, -bdmg, false)
		if actor.burn_turns <= 0 and actor.current_hp > 0:
			actor.burn_turns = 0
			actor.immune_burn_rounds = 1
			log_action("✨ [b]%s[/b] [color=green]%s[/color]" % [actor.name, GameData.tr_text("burn wore off!", "¡se curó de la quemadura!")], st_side)
		if check_active_faint():
			update_ui()
			if check_team_defeat():
				return true
			var timer = get_tree().create_timer(2.0)
			timer.timeout.connect(func():
				if is_player: end_player_turn() else: end_enemy_turn()
			)
			return true
				
	# 3. Must Rest (Hyper Beam / Giga Impact / Mind Bending / Truant)
	if actor.rest_next_turn:
		actor.rest_next_turn = false
		var rest_gain = 2 if (actor.has_passive and actor.passive_name == "Truant") else 1
		var rec = min(rest_gain, actor.max_energy - actor.current_energy)
		actor.current_energy += rec
		var rest_msg = GameData.tr_text("rests (+%d⚡, %d/%d)", "descansa (+%d⚡, %d/%d)")
		log_action("😴 [b]%s[/b] [color=cyan]%s[/color]" % [actor.name, rest_msg % [rec, actor.current_energy, actor.max_energy]], st_side)
		if rec > 0:
			GameData.play_combat_sfx("power up.wav")
			var actor_vis = player_card_img if is_player else enemy_card_img
			spawn_floating_combat_number(actor_vis, rec, false, false, true)
		update_ui()
		var timer = get_tree().create_timer(2.0)
		timer.timeout.connect(func():
			if is_player: end_player_turn() else: end_enemy_turn()
		)
		return true

	# 4. Two-Turn Move Release (Solar Beam, Dig, Bounce)
	if actor.charging_move != "":
		# Check if actor is unable to act due to Sleep, Freeze, Paralysis, Confusion
		if not _check_action_impeding_status(actor, is_player, true):
			actor.charging_move = ""
			actor.is_digging = false
			actor.is_evasive = false
			return true
			
		var move_name = actor.charging_move
		actor.charging_move = ""
		actor.is_digging = false
		actor.is_evasive = false
		
		var move_to_fire = null
		for m in actor.moves:
			if m.name == move_name:
				move_to_fire = m
				break
		if move_to_fire == null:
			move_to_fire = GameData.get_move_instance(move_name)
			
		if move_to_fire != null:
			if GameData.is_online_pvp:
				var rel_role = _get_online_role_for_side(is_player)
				seed(hash("%s|%d|%s_CHARGE_FIRE" % [OnlineManager.room_code, round_number, rel_role]))
			perform_attack(actor, opponent, move_to_fire, false, 0, actor_img, opponent_img, true)
			
		update_ui()
		if is_battle_over or check_team_defeat():
			return true
			
		var timer = get_tree().create_timer(2.2)
		timer.timeout.connect(func():
			if is_player: end_player_turn() else: end_enemy_turn()
		)
		return true

	# 5. Flinch (Forced Recharge)
	if actor.is_flinched:
		actor.is_flinched = false
		var rec = min(actor.recover_amount, actor.max_energy - actor.current_energy)
		actor.current_energy += rec
		var flinch_msg = GameData.tr_text("flinched! (+%d⚡, %d/%d)", "¡retrocedió! (+%d⚡, %d/%d)")
		log_action("💫 [b]%s[/b] [color=yellow]%s[/color]" % [actor.name, flinch_msg % [rec, actor.current_energy, actor.max_energy]], st_side)
		if rec > 0:
			GameData.play_combat_sfx("power up.wav")
			var actor_vis = player_card_img if is_player else enemy_card_img
			spawn_floating_combat_number(actor_vis, rec, false, false, true)
		update_ui()
		var timer = get_tree().create_timer(2.0)
		timer.timeout.connect(func():
			if is_player: end_player_turn() else: end_enemy_turn()
		)
		return true
		
	return false

# Checks if an action (Move or Recharge) can proceed or fails due to status conditions (Sleep, Freeze, Paralysis, Confusion).
func _check_action_impeding_status(actor, is_player: bool, is_auto_turn_start: bool = false) -> bool:
	_last_status_clears = {}
	if not actor:
		return true
	var st_side = "PLAYER" if is_player else "ENEMY"
	var role_tag = _get_online_role_for_side(is_player) if GameData.is_online_pvp else ""
	var should_sync_skip = (GameData.is_online_pvp and is_player and not is_auto_turn_start)
	var should_coop_sync_skip = (_is_coop_battle() and not is_auto_turn_start and ((is_player and _is_my_coop_turn()) or (not is_player and OnlineManager.coop_my_role == "HOST")))

	# 1. Sleep: Decrement sleep turns upon attempting an action
	if actor.is_asleep_turns > 0:
		actor.is_asleep_turns -= 1
		if actor.is_asleep_turns > 0:
			var sleep_msg = GameData.tr_text("asleep (%d rd)", "dormido (%d rd)")
			log_action("💤 [b]%s[/b] [color=lightblue]%s[/color]" % [actor.name, sleep_msg % actor.is_asleep_turns], st_side)
			update_ui()
			if should_sync_skip:
				OnlineManager.send_battle_action({
					"type": "STATUS_SKIP",
					"reason": "ASLEEP",
					"sleep_turns": actor.is_asleep_turns,
					"status_clears": _last_status_clears.duplicate(),
					"state_sync": _build_online_state_sync()
				})
			elif should_coop_sync_skip:
				OnlineManager.send_coop_action({
					"type": "COOP_STATUS_SKIP" if is_player else "COOP_AI_STATUS_SKIP",
					"reason": "ASLEEP",
					"sleep_turns": actor.is_asleep_turns,
					"status_clears": _last_status_clears.duplicate(),
					"state_sync": _build_coop_state_sync()
				})
			_end_failed_action_turn(is_player)
			return false
		else:
			actor.immune_sleep_rounds = 1
			_last_status_clears["woke_up"] = true
			var wake_msg = GameData.tr_text("woke up!", "¡despertó!")
			log_action("✨ [b]%s[/b] [color=green]%s[/color]" % [actor.name, wake_msg], st_side)
			update_ui()

	# 2. Freeze: Thaw check (25% natural thaw, max 2 turns, or Fire hit) + 1 round immunity
	if actor.is_frozen:
		actor.frozen_turns += 1
		var thaw_roll = _online_deterministic_roll(role_tag + "_CHG_THAW") if is_auto_turn_start else randf()
		if actor.frozen_turns >= 2 or thaw_roll < 0.25:
			actor.is_frozen = false
			actor.frozen_turns = 0
			actor.immune_freeze_rounds = 1
			_last_status_clears["thawed"] = true
			var thaw_msg = GameData.tr_text("thawed out!", "¡se descongeló!")
			log_action("🔥 [b]%s[/b] [color=orange]%s[/color]" % [actor.name, thaw_msg], st_side)
			update_ui()
		else:
			var frozen_msg = GameData.tr_text("frozen solid! (%d/2)", "¡congelado! (%d/2)")
			log_action("❄️ [b]%s[/b] [color=cyan]%s[/color]" % [actor.name, frozen_msg % actor.frozen_turns], st_side)
			update_ui()
			if should_sync_skip:
				OnlineManager.send_battle_action({
					"type": "STATUS_SKIP",
					"reason": "FROZEN",
					"frozen_turns": actor.frozen_turns,
					"status_clears": _last_status_clears.duplicate(),
					"state_sync": _build_online_state_sync()
				})
			elif should_coop_sync_skip:
				OnlineManager.send_coop_action({
					"type": "COOP_STATUS_SKIP" if is_player else "COOP_AI_STATUS_SKIP",
					"reason": "FROZEN",
					"frozen_turns": actor.frozen_turns,
					"status_clears": _last_status_clears.duplicate(),
					"state_sync": _build_coop_state_sync()
				})
			_end_failed_action_turn(is_player)
			return false

	# 3. Paralysis: 3 turns duration, -50% Speed, 25% unable to act, 1 round immunity on expiry
	if actor.is_paralyzed:
		if actor.paralyze_turns <= 0:
			actor.paralyze_turns = 1
		actor.paralyze_turns -= 1
		var par_roll = _online_deterministic_roll(role_tag + "_CHG_PAR") if is_auto_turn_start else randf()
		var par_expired = (actor.paralyze_turns <= 0)
		if par_roll < 0.25:
			var par_msg = GameData.tr_text("paralyzed! Can't move.", "¡paralizado! No ataca.")
			log_action("⚡ [b]%s[/b] [color=yellow]%s[/color]" % [actor.name, par_msg], st_side)
			var target_overlay = player_status_overlay if (actor == get_active_player()) else enemy_status_overlay
			if target_overlay:
				target_overlay.trigger_paralyze_effect(1.4)
			if par_expired:
				actor.is_paralyzed = false
				actor.paralyze_turns = 0
				actor.immune_paralyze_rounds = 1
				_last_status_clears["cured_paralysis"] = true
				log_action("✨ [b]%s[/b] [color=green]%s[/color]" % [actor.name, GameData.tr_text("recovered from paralysis!", "¡se recuperó de la parálisis!")], st_side)
			update_ui()
			if should_sync_skip:
				OnlineManager.send_battle_action({
					"type": "STATUS_SKIP",
					"reason": "PARALYZED",
					"status_clears": _last_status_clears.duplicate(),
					"state_sync": _build_online_state_sync()
				})
			elif should_coop_sync_skip:
				OnlineManager.send_coop_action({
					"type": "COOP_STATUS_SKIP" if is_player else "COOP_AI_STATUS_SKIP",
					"reason": "PARALYZED",
					"status_clears": _last_status_clears.duplicate(),
					"state_sync": _build_coop_state_sync()
				})
			_end_failed_action_turn(is_player)
			return false
		else:
			if par_expired:
				actor.is_paralyzed = false
				actor.paralyze_turns = 0
				actor.immune_paralyze_rounds = 1
				_last_status_clears["cured_paralysis"] = true
				log_action("✨ [b]%s[/b] [color=green]%s[/color]" % [actor.name, GameData.tr_text("recovered from paralysis!", "¡se recuperó de la parálisis!")], st_side)
			else:
				_last_status_clears["resisted_paralysis"] = true
				var par_push_msg = GameData.tr_text("resisted paralysis!", "¡resiste parálisis!")
				log_action("⚡ [b]%s[/b] [color=yellow]%s[/color]" % [actor.name, par_push_msg], st_side)
			update_ui()

	# 4. Confusion: Max 3 turns (35% snap out/turn) + 1 round immunity; while confused: 35% self-hit (-8% HP), 65% attacks normally
	if actor.is_confused:
		actor.confused_turns += 1
		var conf_roll = _online_deterministic_roll(role_tag + "_CHG_CONF") if is_auto_turn_start else randf()
		if actor.confused_turns >= 3 or conf_roll < 0.35:
			actor.is_confused = false
			actor.confused_turns = 0
			actor.immune_confusion_rounds = 1
			_last_status_clears["snapped_confusion"] = true
			var snap_msg = GameData.tr_text("snapped out of confusion!", "¡salió de confusión!")
			log_action("✨ [b]%s[/b] [color=green]%s[/color]" % [actor.name, snap_msg], st_side)
			update_ui()
		else:
			var self_hit_roll = _online_deterministic_roll(role_tag + "_CHG_CONF_HIT") if is_auto_turn_start else randf()
			if self_hit_roll < 0.35:
				var self_dmg = max(2, int(round(float(actor.max_hp) * 0.08)))
				actor.current_hp = max(0, actor.current_hp - self_dmg)
				var conf_msg = GameData.tr_text("hurt itself in confusion! -%d HP (%d/3)", "¡se hirió por confusión! -%d HP (%d/3)")
				log_action("🌀 [b]%s[/b] [color=magenta]%s[/color]" % [actor.name, conf_msg % [self_dmg, actor.confused_turns]], st_side)
				var actor_img = player_card_img if (actor == get_active_player()) else enemy_card_img
				play_damage_hit(actor_img, "NORMAL", self_dmg)
				spawn_floating_combat_number(actor_img, -self_dmg, false)
				update_ui()
				if should_sync_skip:
					OnlineManager.send_battle_action({
						"type": "STATUS_SKIP",
						"reason": "CONFUSED",
						"confused_turns": actor.confused_turns,
						"self_dmg": self_dmg,
						"status_clears": _last_status_clears.duplicate(),
						"state_sync": _build_online_state_sync()
					})
				elif should_coop_sync_skip:
					OnlineManager.send_coop_action({
						"type": "COOP_STATUS_SKIP" if is_player else "COOP_AI_STATUS_SKIP",
						"reason": "CONFUSED",
						"confused_turns": actor.confused_turns,
						"self_dmg": self_dmg,
						"status_clears": _last_status_clears.duplicate(),
						"state_sync": _build_coop_state_sync()
					})
				if check_active_faint():
					if check_team_defeat():
						return false
				_end_failed_action_turn(is_player)
				return false
			else:
				_last_status_clears["pushed_confusion"] = true
				log_action("🌀 [b]%s[/b] [color=magenta]%s[/color]" % [actor.name, GameData.tr_text("pushed through confusion!", "¡atacó pese a la confusión!")], st_side)
				update_ui()

	return true

func _end_failed_action_turn(is_player: bool) -> void:
	can_player_act = false
	is_busy = true
	set_controls_enabled(false)
	var timer = get_tree().create_timer(1.8)
	timer.timeout.connect(func():
		if is_battle_over:
			return
		is_busy = false
		if is_player:
			end_player_turn()
		else:
			end_enemy_turn()
	)

func start_player_turn() -> void:
	var bm_pt = get_node_or_null("/root/BugMonitor")
	if bm_pt:
		bm_pt.disarm_turn_watchdog()
	if is_battle_over or check_team_defeat():
		return
	if is_enemy_fainting or is_player_fainting:
		var t = get_tree().create_timer(0.4)
		t.timeout.connect(start_player_turn)
		return
		
	is_busy = false
	is_player_turn = true
	can_player_act = false
	is_waiting_for_online_opponent = false
	is_processing_opponent_action = false
	set_controls_enabled(false)
	reset_selected_energy()
	var p = get_active_player()
	var e = get_active_enemy()
	
	if _is_coop_battle():
		var owner_n = _get_active_coop_owner_name()
		if _is_my_coop_turn():
			turn_badge.text = ("RONDA %d • 🟢 TU TURNO (%s)" if GameData.is_spanish() else "ROUND %d • 🟢 YOUR TURN (%s)") % [round_number, p.name]
			turn_badge.modulate = Color(0.2, 0.95, 0.35)
		else:
			turn_badge.text = ("RONDA %d • 🤝 TURNO DE %s (%s)..." if GameData.is_spanish() else "ROUND %d • 🤝 %s'S TURN (%s)...") % [round_number, owner_n.to_upper(), p.name]
			turn_badge.modulate = Color(0.35, 0.85, 1.0)
	elif GameData.is_online_pvp:
		turn_badge.text = "ROUND %d • 🟢 YOUR TURN (%s)" % [round_number, p.name]
		turn_badge.modulate = Color(0.2, 0.9, 0.3)
	elif GameData.is_pvp_mode:
		turn_badge.text = "ROUND %d • 🔴 PLAYER 1'S TURN (%s)" % [round_number, p.name]
		turn_badge.modulate = Color(0.2, 0.9, 0.3)
	else:
		if GameData.is_spanish():
			turn_badge.text = "RONDA %d • TURNO DE %s (%s)" % [round_number, get_player_trainer_name().to_upper(), p.name]
		else:
			turn_badge.text = "ROUND %d • %s'S TURN (%s)" % [round_number, get_player_trainer_name().to_upper(), p.name]
		turn_badge.modulate = Color(0.2, 0.9, 0.3)
	
	if _process_turn_start_status(p, e, player_card_img, enemy_card_img, true):
		return
			
	if GameData.is_tutorial_mode and round_number == 1 and not tutorial_steps_shown.get("step3", false):
		if GameData.tutorial_combat_phase == 2:
			_show_tutorial_callout(
				"step3",
				GameData.tr_text("TUTORIAL • PHASE 2", "TUTORIAL • FASE 2"),
				GameData.tr_text("⚡ Stage 1 Attack & Energy", "⚡ Ataques de Fase 1 y Energía"),
				GameData.tr_text(
					"Your Stage 1 Pokémon boasts higher HP, faster Speed, and stronger moves!\n\n• Some moves let you choose how much [b]Energy (⚡)[/b] to spend using the chips below them.\n• If low on Energy, tap [b]⚡ Recharge (+%d⚡)[/b] instead of attacking.\n• If an attack lands a [b]MISS![/b], you automatically recover half the Energy spent (rounded up, min. 1⚡)." % p.recover_amount,
					"¡Tu Pokémon de Fase 1 cuenta con mayor HP, mejor Velocidad y ataques más fuertes!\n\n• Algunos movimientos permiten elegir cuánta [b]Energía (⚡)[/b] gastar con los botones debajo de ellos.\n• Si te falta Energía, pulsa [b]⚡ Recargar (+%d⚡)[/b] en vez de atacar.\n• Si un ataque falla ([b]MISS![/b]), recuperas automáticamente la mitad de la energía gastada (redondeado hacia arriba, mín. 1⚡)." % p.recover_amount
				),
				GameData.tr_text("Attack! ⚔️", "¡Al Ataque! ⚔️"),
				func():
					can_player_act = true
					update_ui()
					set_controls_enabled(true)
			)
			return
		else:
			var move_lines: Array[String] = []
			for m in p.moves:
				var m_name = str(m.name)
				var m_dmg = int(m.base_damage)
				var m_cost = int(m.cost)
				if GameData.is_spanish():
					move_lines.append("• [b]%s[/b]: Inflige %d DMG. (Coste: %d ⚡)" % [m_name, m_dmg, m_cost])
				else:
					move_lines.append("• [b]%s[/b]: Deals %d DMG. (Cost: %d ⚡)" % [m_name, m_dmg, m_cost])
			var moves_desc = "\n".join(move_lines)
			var type_hint = GameData.tr_text(
				"⭐ [color=yellow][b]Weakness (x2 DMG):[/b][/color] %s is weak to %s attacks — use your effective move for [b]DOUBLE DAMAGE[/b]!" % [e.name, e.weakness],
				"⭐ [color=yellow][b]Debilidad (x2 DMG):[/b][/color] ¡%s es débil a tipo %s — usa tu ataque supereficaz para [b]DOBLE DAÑO[/b]!" % [e.name, e.weakness]
			)
			_show_tutorial_callout(
				"step3",
				GameData.tr_text("TUTORIAL • STEP 3 OF 6", "TUTORIAL • PASO 3 DE 6"),
				GameData.tr_text("🔥 Moves & Type Advantage", "🔥 Movimientos y Ventaja"),
				GameData.tr_text(
					"Your turn! Available moves:\n\n%s\n\n%s" % [moves_desc, type_hint],
					"¡Tu turno! Movimientos disponibles:\n\n%s\n\n%s" % [moves_desc, type_hint]
				),
				GameData.tr_text("Next ➡️", "Siguiente ➡️"),
				func():
					_show_tutorial_callout(
						"step3b",
						GameData.tr_text("TUTORIAL • STEP 4 OF 6", "TUTORIAL • PASO 4 DE 6"),
						GameData.tr_text("⚡ Energy & MISS! Refund", "⚡ Energía y Reembolso MISS!"),
						GameData.tr_text(
							"• Tap [b]⚡ Recharge (+%d⚡)[/b] if you run low on Energy.\n• If an attack misses ([b]MISS![/b]), half your spent Energy is refunded (min. [b]1⚡[/b]).\n\nTap an attack below to strike [b]%s[/b]!" % [p.recover_amount, e.name],
							"• Pulsa [b]⚡ Recargar (+%d⚡)[/b] si te falta Energía.\n• Si un ataque falla ([b]MISS![/b]), recuperas la mitad de la Energía gastada (mín. [b]1⚡[/b]).\n\n¡Toca un ataque abajo para golpear a [b]%s[/b]!" % [p.recover_amount, e.name]
						),
						GameData.tr_text("Let's Battle! ⚔️", "¡A Combatir! ⚔️"),
						func():
							can_player_act = true
							update_ui()
							set_controls_enabled(true)
					)
			)
			return
	elif GameData.is_tutorial_mode and GameData.tutorial_combat_phase == 1 and not tutorial_steps_shown.get("step5", false):
		if e and e.current_hp <= 6:
			_show_tutorial_callout(
				"step5",
				GameData.tr_text("TUTORIAL • STEP 6 OF 6", "TUTORIAL • PASO 6 DE 6"),
				GameData.tr_text("💥 Delivering the Knockout!", "💥 ¡El Golpe de Gracia!"),
				GameData.tr_text(
					"%s is critically weakened!\n\nDepleting its remaining HP to 0 will knock it out and secure victory.\n\nWin this battle to unlock your Stage 1 evolution!" % e.name,
					"¡%s está en estado crítico!\n\nReducir sus PS restantes a 0 lo dejará fuera de combate y te asegurará la victoria.\n\n¡Gana esta batalla para desbloquear la evolución de Fase 1!" % e.name
				),
				GameData.tr_text("Finish It! 🏆", "¡El Remate! 🏆"),
				func():
					can_player_act = true
					update_ui()
					set_controls_enabled(true)
			)
			return

	if _is_coop_battle() and not _is_my_coop_turn():
		can_player_act = false
		is_waiting_for_coop_action = true
		update_ui()
		set_controls_enabled(false)
		_try_process_next_coop_action()
		return

	can_player_act = true
	update_ui()
	set_controls_enabled(true)

func end_player_turn() -> void:
	if is_enemy_fainting or is_player_fainting:
		var t = get_tree().create_timer(0.4)
		t.timeout.connect(end_player_turn)
		return
		
	is_busy = false
	can_player_act = false
	is_player_turn = false
	is_waiting_for_online_opponent = false
	is_processing_opponent_action = false
	set_controls_enabled(false)
	var active_p = get_active_player()
	if active_p:
		active_p.took_damage_last_turn = false
		
	if is_battle_over or check_team_defeat():
		return
		
	if round_step == 0:
		round_step = 1
		var timer = get_tree().create_timer(1.2)
		timer.timeout.connect(execute_round_turn)
	else:
		_finish_round()

func start_enemy_turn() -> void:
	if is_battle_over or check_team_defeat():
		return
	if is_enemy_fainting or is_player_fainting:
		var t = get_tree().create_timer(0.4)
		t.timeout.connect(start_enemy_turn)
		return
		
	is_busy = false
	is_player_turn = false
	can_player_act = false
	is_waiting_for_online_opponent = false
	is_processing_opponent_action = false
	set_controls_enabled(false)
	var e = get_active_enemy()
	var p = get_active_player()
	
	if GameData.is_online_pvp:
		turn_badge.text = "ROUND %d • ⏳ WAITING FOR %s..." % [round_number, GameData.online_rival_name.to_upper()]
		turn_badge.modulate = Color(0.9, 0.7, 0.2)
	elif GameData.is_pvp_mode:
		turn_badge.text = "ROUND %d • 🔵 PLAYER 2'S TURN (%s)" % [round_number, e.name]
		turn_badge.modulate = Color(0.3, 0.8, 1.0)
	else:
		if GameData.is_spanish():
			turn_badge.text = "RONDA %d • TURNO DE %s (%s)" % [round_number, get_enemy_trainer_name().to_upper(), e.name]
		else:
			turn_badge.text = "ROUND %d • %s'S TURN (%s)" % [round_number, get_enemy_trainer_name().to_upper(), e.name]
		turn_badge.modulate = Color(0.95, 0.3, 0.2)
	
	if _process_turn_start_status(e, p, enemy_card_img, player_card_img, false):
		return
			
	if GameData.is_online_pvp:
		is_waiting_for_online_opponent = true
		can_player_act = false
		update_ui()
		set_controls_enabled(false)
		_try_process_next_opponent_action()
	elif _is_coop_battle() and OnlineManager.coop_my_role != "HOST":
		is_waiting_for_coop_action = true
		can_player_act = false
		update_ui()
		set_controls_enabled(false)
		_try_process_next_coop_action()
	elif GameData.is_pvp_mode:
		can_player_act = true
		reset_selected_energy()
		update_ui()
		set_controls_enabled(true)
	else:
		can_player_act = false
		update_ui()
		set_controls_enabled(false)
		if GameData.is_tutorial_mode and round_number == 1 and not tutorial_steps_shown.get("step4", false):
			_show_tutorial_callout(
				"step4",
				GameData.tr_text("TUTORIAL • STEP 5 OF 6", "TUTORIAL • PASO 5 DE 6"),
				GameData.tr_text("🛡️ Rival Turn & Combat Log", "🛡️ Turno Rival y Registro de Combate"),
				GameData.tr_text(
					"Now it's %s's turn to counterattack!\n\nKeep an eye on the [b]Combat Log[/b] in the center of the arena. It tracks every move, damage calculations, type effectiveness, and coin tosses in real time." % e.name,
					"¡Ahora es el turno de contraataque de %s!\n\nPresta atención al [b]Registro de Combate[/b] en el centro de la arena. Muestra cada movimiento, cálculos de daño, efectividad de tipos y lanzamientos de moneda en tiempo real." % e.name
				),
				GameData.tr_text("Watch Rival Turn ➡️", "Ver Turno Rival ➡️"),
				func():
					var t_ai = get_tree().create_timer(1.0)
					t_ai.timeout.connect(execute_enemy_ai)
			)
			return
		var timer = get_tree().create_timer(1.6)
		timer.timeout.connect(execute_enemy_ai)

func end_enemy_turn() -> void:
	var bm_et = get_node_or_null("/root/BugMonitor")
	if bm_et:
		bm_et.disarm_turn_watchdog()
	if is_enemy_fainting or is_player_fainting:
		var t = get_tree().create_timer(0.4)
		t.timeout.connect(end_enemy_turn)
		return
		
	is_busy = false
	can_player_act = false
	is_player_turn = false
	is_waiting_for_online_opponent = false
	is_processing_opponent_action = false
	set_controls_enabled(false)
	var active_e = get_active_enemy()
	if active_e:
		active_e.took_damage_last_turn = false
		
	if is_battle_over or check_team_defeat():
		return
		
	if round_step == 0:
		round_step = 1
		var timer = get_tree().create_timer(1.2)
		timer.timeout.connect(execute_round_turn)
	else:
		_finish_round()

func _finish_round() -> void:
	is_busy = false
	can_player_act = false
	is_player_turn = false
	is_waiting_for_online_opponent = false
	is_processing_opponent_action = false
	set_controls_enabled(false)
	if is_battle_over or check_team_defeat():
		return
		
	round_step = 0
	var active_p = get_active_player()
	var active_e = get_active_enemy()
	
	# Sandstorm check: 6% max HP (min 4) to non-GROUND / non-immune active Pokemon (skipped if Air Lock active)
	var air_lock_active = _is_air_lock_active()
	if sandstorm_turns > 0:
		sandstorm_turns -= 1
		if not air_lock_active:
			log_action("🌪️ [color=yellow]" + (GameData.tr_text("Sandstorm (%d rd)", "Tormenta Arena (%d rd)") % sandstorm_turns) + "[/color]", "GLOBAL")
			for pkmn in [active_p, active_e]:
				if pkmn and pkmn.type != "GROUND" and not (pkmn.has_passive and pkmn.passive_name in ["Levitate", "Overcoat", "Sand Stream"]):
					var ss_dmg = max(4, int(round(float(pkmn.max_hp) * 0.06)))
					pkmn.current_hp = max(0, pkmn.current_hp - ss_dmg)
					if pkmn.name == "Crystal Onix":
						register_boss_damage(ss_dmg)
						pkmn.current_hp = pkmn.max_hp
					var node_vis = player_card_img if pkmn == active_p else enemy_card_img
					spawn_floating_combat_number(node_vis, -ss_dmg, false)
					play_damage_hit(node_vis, "GROUND", ss_dmg)
			if check_active_faint() and check_team_defeat():
				return

	# Hail check (Snow Warning): 6% max HP (min 4) to non-WATER / non-Overcoat active Pokemon
	if hail_turns > 0:
		hail_turns -= 1
		if not air_lock_active:
			log_action("❄️ [color=cyan]" + (GameData.tr_text("Hail (%d rd)", "Granizo (%d rd)") % hail_turns) + "[/color]", "GLOBAL")
			for pkmn in [active_p, active_e]:
				if pkmn and pkmn.type != "WATER" and not (pkmn.has_passive and pkmn.passive_name in ["Overcoat", "Snow Warning"]):
					var h_dmg = max(4, int(round(float(pkmn.max_hp) * 0.06)))
					pkmn.current_hp = max(0, pkmn.current_hp - h_dmg)
					if pkmn.name == "Crystal Onix":
						register_boss_damage(h_dmg)
						pkmn.current_hp = pkmn.max_hp
					var node_vis = player_card_img if pkmn == active_p else enemy_card_img
					spawn_floating_combat_number(node_vis, -h_dmg, false)
					play_damage_hit(node_vis, "WATER", h_dmg)
			if check_active_faint() and check_team_defeat():
				return

	# Grassy Terrain countdown
	if grassy_terrain_turns > 0:
		grassy_terrain_turns -= 1
		if grassy_terrain_turns == 0:
			log_action("🌿 [color=green]" + GameData.tr_text("Grassy Terrain ended.", "Fin Terreno Hierba.") + "[/color]", "GLOBAL")

	# Trick Room countdown
	if trick_room_turns > 0 and trick_room_turns < 90:
		trick_room_turns -= 1
		if trick_room_turns == 0:
			log_action("🌀 [color=purple]" + GameData.tr_text("Trick Room ended.", "Fin Espacio Raro.") + "[/color]", "GLOBAL")

	# Constrict (Sand Tomb / Wrap)
	for pkmn in [active_p, active_e]:
		if pkmn and pkmn.is_constricted_dmg > 0:
			var c_dmg = pkmn.is_constricted_dmg
			pkmn.current_hp = max(0, pkmn.current_hp - c_dmg)
			if pkmn.name == "Crystal Onix":
				register_boss_damage(c_dmg)
				pkmn.current_hp = pkmn.max_hp
			var node_vis = player_card_img if pkmn == active_p else enemy_card_img
			var p_side = "PLAYER" if pkmn == active_p else "ENEMY"
			pkmn.constricted_turns -= 1
			log_action("🪢 [color=orange]%s -%d HP (%d rd)[/color]" % [pkmn.name, c_dmg, max(0, pkmn.constricted_turns)], p_side)
			spawn_floating_combat_number(node_vis, -c_dmg, false)
			play_damage_hit(node_vis, "NORMAL", c_dmg)
			if pkmn.constricted_turns <= 0:
				pkmn.is_constricted_dmg = 0
				pkmn.constricted_turns = 0
				log_action("✨ [b]%s[/b] [color=green]%s[/color]" % [pkmn.name, GameData.tr_text("freed!", "¡liberado!")], p_side)
	if check_active_faint() and check_team_defeat():
		return

	# Poison Heal (Gliscor), Poison (-8% max HP/rd) & Toxic escalating (6%->10%->14% max HP/rd), 4-round duration + 1 round immunity
	for pkmn in [active_p, active_e]:
		if pkmn and pkmn.is_poisoned:
			var p_side = "PLAYER" if pkmn == active_p else "ENEMY"
			var node_vis = player_card_img if pkmn == active_p else enemy_card_img
			if pkmn.has_passive and pkmn.passive_name == "Poison Heal":
				var ph_heal = max(4, int(round(float(pkmn.max_hp) * 0.12)))
				var actual_ph = min(ph_heal, pkmn.max_hp - pkmn.current_hp)
				if actual_ph > 0:
					pkmn.current_hp += actual_ph
					log_action("💚 [color=green]%s +%d HP (Poison Heal)[/color]" % [pkmn.name, actual_ph], p_side)
					spawn_floating_combat_number(node_vis, actual_ph, true)
					GameData.play_combat_sfx("heal")
			else:
				var p_pct: float = 0.08
				var p_tag: String = GameData.tr_text("Poison", "Veneno")
				if pkmn.toxic_envenomed:
					pkmn.toxic_counter = min(3, pkmn.toxic_counter + 1)
					p_pct = 0.06 if pkmn.toxic_counter == 1 else (0.10 if pkmn.toxic_counter == 2 else 0.14)
					p_tag = GameData.tr_text("Toxic", "Tóxico")
				var psn_dmg = max(3, int(round(float(pkmn.max_hp) * p_pct)))
				pkmn.current_hp = max(0, pkmn.current_hp - psn_dmg)
				if pkmn.name == "Crystal Onix":
					register_boss_damage(psn_dmg)
					pkmn.current_hp = pkmn.max_hp
				log_action("☠️ [color=purple]%s -%d HP (%s)[/color]" % [pkmn.name, psn_dmg, p_tag], p_side)
				var overlay = player_status_overlay if pkmn == active_p else enemy_status_overlay
				if overlay:
					overlay.trigger_poison_effect()
				spawn_floating_combat_number(node_vis, -psn_dmg, false)
				play_damage_hit(node_vis, "POISON", psn_dmg)
			if pkmn.poison_turns <= 0:
				pkmn.poison_turns = 1
			pkmn.poison_turns -= 1
			if pkmn.poison_turns <= 0 and pkmn.current_hp > 0:
				pkmn.is_poisoned = false
				pkmn.poison_turns = 0
				pkmn.toxic_envenomed = false
				pkmn.toxic_counter = 0
				pkmn.immune_poison_rounds = 1
				log_action("✨ [b]%s[/b] [color=green]%s[/color]" % [pkmn.name, GameData.tr_text("recovered from poison!", "¡se curó del veneno!")], p_side)
	if check_active_faint() and check_team_defeat():
		return

	# Bad Dreams (Darkrai), Speed Boost, Shed Skin, Hydration end-of-round passives
	for pair in [[active_p, active_e, "PLAYER", "ENEMY"], [active_e, active_p, "ENEMY", "PLAYER"]]:
		var pkmn = pair[0]
		var foe = pair[1]
		var my_side = pair[2]
		var foe_side = pair[3]
		if not pkmn or pkmn.current_hp <= 0:
			continue
		var my_vis = player_card_img if my_side == "PLAYER" else enemy_card_img
		var foe_vis = enemy_card_img if my_side == "PLAYER" else player_card_img
		if pkmn.has_passive and pkmn.passive_name == "Bad Dreams" and foe and foe.current_hp > 0 and foe.is_asleep_turns > 0:
			var bd_dmg = max(6, int(round(float(foe.max_hp) * 0.15)))
			foe.current_hp = max(0, foe.current_hp - bd_dmg)
			if foe.name == "Crystal Onix":
				register_boss_damage(bd_dmg)
				foe.current_hp = foe.max_hp
			log_action("🌑 [color=purple]%s -%d HP (Bad Dreams)[/color]" % [foe.name, bd_dmg], foe_side)
			spawn_floating_combat_number(foe_vis, -bd_dmg, false)
			play_damage_hit(foe_vis, "DARK", bd_dmg)
		if pkmn.has_passive and pkmn.passive_name == "Speed Boost":
			pkmn.speed_boost_stacks = int(pkmn.get("speed_boost_stacks")) + 1
			log_action("⚡ [color=cyan]%s +5 %s (Speed Boost)[/color]" % [pkmn.name, GameData.tr_text("SPD", "VEL")], my_side)
			spawn_floating_combat_text(my_vis, "+5 SPD!", Color("#38bdf8"))
		if pkmn.has_passive and pkmn.passive_name in ["Shed Skin", "Hydration"]:
			var has_any_st = (pkmn.burn_turns > 0 or pkmn.is_poisoned or pkmn.is_paralyzed or pkmn.is_frozen or pkmn.is_asleep_turns > 0 or pkmn.is_confused)
			var chance = 0.40 if pkmn.passive_name == "Hydration" else 0.35
			var end_cure_roll = _online_deterministic_roll(_get_online_role_for_side(my_side == "PLAYER") + "_END_CURE")
			if has_any_st and end_cure_roll < chance:
				pkmn.burn_turns = 0
				pkmn.is_poisoned = false
				pkmn.poison_turns = 0
				pkmn.toxic_envenomed = false
				pkmn.toxic_counter = 0
				pkmn.is_paralyzed = false
				pkmn.paralyze_turns = 0
				pkmn.is_asleep_turns = 0
				pkmn.is_frozen = false
				pkmn.frozen_turns = 0
				pkmn.is_confused = false
				pkmn.confused_turns = 0
				var heal_note = ""
				if pkmn.passive_name == "Hydration":
					var h_amt = max(4, int(round(float(pkmn.max_hp) * 0.10)))
					var act_h = min(h_amt, pkmn.max_hp - pkmn.current_hp)
					pkmn.current_hp += act_h
					if act_h > 0:
						spawn_floating_combat_number(my_vis, act_h, true)
						heal_note = " +%d HP" % act_h
				log_action("✨ [color=green]%s (%s): %s%s[/color]" % [pkmn.name, pkmn.passive_name, GameData.tr_text("cured!", "¡curado!"), heal_note], my_side)
	if check_active_faint() and check_team_defeat():
		return

	# Expirar modificadores temporales de velocidad y bufos
	for pkmn in [active_p, active_e]:
		if pkmn:
			var p_side = "PLAYER" if pkmn == active_p else "ENEMY"
			if pkmn.speed_mod_expires_round > 0 and round_number >= pkmn.speed_mod_expires_round:
				pkmn.temp_speed_mod = 0
				pkmn.speed_mod_expires_round = 0
			if pkmn.shield_turns > 0:
				pkmn.shield_turns -= 1
				if pkmn.shield_turns == 0:
					pkmn.shield_reduction = 0
			if pkmn.ground_boost_turns > 0:
				pkmn.ground_boost_turns -= 1
			if pkmn.foe_damage_debuff_turns > 0:
				pkmn.foe_damage_debuff_turns -= 1
				if pkmn.foe_damage_debuff_turns == 0:
					pkmn.foe_damage_debuff = 0
					pkmn.set("intimidate_pct_debuff", 0.0)
			if "stat_mod_turns" in pkmn and pkmn.stat_mod_turns > 0:
				pkmn.stat_mod_turns -= 1
				if pkmn.stat_mod_turns == 0:
					pkmn.reset_stat_modifiers()
					log_action("🔄 [b]%s[/b]: %s" % [pkmn.name, GameData.tr_text("stats reset", "stats normales")], p_side)
			if pkmn.immune_burn_rounds > 0 and pkmn.burn_turns <= 0:
				pkmn.immune_burn_rounds -= 1
			if pkmn.immune_poison_rounds > 0 and not pkmn.is_poisoned:
				pkmn.immune_poison_rounds -= 1
			if pkmn.immune_paralyze_rounds > 0 and not pkmn.is_paralyzed:
				pkmn.immune_paralyze_rounds -= 1
			if pkmn.immune_sleep_rounds > 0 and pkmn.is_asleep_turns <= 0:
				pkmn.immune_sleep_rounds -= 1
			if pkmn.immune_freeze_rounds > 0 and not pkmn.is_frozen:
				pkmn.immune_freeze_rounds -= 1
			if pkmn.immune_confusion_rounds > 0 and not pkmn.is_confused:
				pkmn.immune_confusion_rounds -= 1
			if pkmn.lock_foe_move_turns > 0:
				pkmn.lock_foe_move_turns -= 1
				if pkmn.lock_foe_move_turns <= 0:
					pkmn.lock_foe_move = ""
		
	# Actualizar historial de Flinch para la siguiente ronda
	for team in [player_team, enemy_team]:
		for pkmn in team:
			pkmn.is_flinched = false
			pkmn.was_flinched_last_round = pkmn.flinched_this_round
			pkmn.flinched_this_round = false
	var bm = get_node_or_null("/root/BugMonitor")
	if bm:
		bm.disarm_turn_watchdog()
		bm.check_combat_invariants(active_p, active_e, round_number, "finish_round")

	# Regeneración pasiva de banca (+1⚡ al final de cada ronda) — SEPARADO POR LADO
	active_p = get_active_player()
	active_e = get_active_enemy()
	var player_bench_recharged: Array[String] = []
	for pkmn in player_team:
		if pkmn != active_p and pkmn.current_hp > 0 and pkmn.current_energy < pkmn.max_energy:
			pkmn.current_energy = min(pkmn.max_energy, pkmn.current_energy + 1)
			player_bench_recharged.append("%s (%d/%d⚡)" % [pkmn.name, pkmn.current_energy, pkmn.max_energy])
	if not player_bench_recharged.is_empty():
		log_action("🔋 [color=#FFD54F]" + GameData.tr_text("Bench +1⚡:", "Banca +1⚡:") + "[/color] %s" % ", ".join(player_bench_recharged), "PLAYER")
		
	var enemy_bench_recharged: Array[String] = []
	for pkmn in enemy_team:
		if pkmn != active_e and pkmn.current_hp > 0 and pkmn.current_energy < pkmn.max_energy:
			pkmn.current_energy = min(pkmn.max_energy, pkmn.current_energy + 1)
			enemy_bench_recharged.append("%s (%d/%d⚡)" % [pkmn.name, pkmn.current_energy, pkmn.max_energy])
	if not enemy_bench_recharged.is_empty():
		log_action("🔋 [color=#FFD54F]" + GameData.tr_text("Bench +1⚡:", "Banca +1⚡:") + "[/color] %s" % ", ".join(enemy_bench_recharged), "ENEMY")

	update_ui()
	
	var timer = get_tree().create_timer(1.2)
	timer.timeout.connect(start_new_round)

func _is_status_move_redundant(move_data, target, attacker = null) -> bool:
	if not move_data or not target:
		return false
	var eff = move_data.effect_type
	# Nunca repetir exactamente el mismo movimiento de 0 DMG dos turnos seguidos (evita loops infinitos)
	if attacker and move_data.base_damage == 0 and attacker.last_move_used == move_data.name:
		return true
	if eff == "SLEEP":
		return (target.has_major_status() or target.immune_sleep_rounds > 0 or (target.has_passive and target.passive_name in ["Insomnia", "Vital Spirit"]))
	if eff == "PARALYZE":
		return (target.has_major_status() or target.immune_paralyze_rounds > 0 or target.is_type_immune_to_status("PARALYZE"))
	if eff == "BURN" or move_data.boost_applies_burn:
		return (target.has_major_status() or target.immune_burn_rounds > 0 or target.is_type_immune_to_status("BURN"))
	if eff == "POISON" or move_data.causes_poison:
		return (target.has_major_status() or target.immune_poison_rounds > 0 or target.is_type_immune_to_status("POISON"))
	if eff == "CONFUSION":
		return (target.is_confused or target.confused_turns > 0 or target.immune_confusion_rounds > 0 or (target.has_passive and target.passive_name in ["Own Tempo", "Oblivious"]))
	if eff == "FREEZE":
		return (target.has_major_status() or target.immune_freeze_rounds > 0 or target.is_type_immune_to_status("FREEZE"))
	if eff == "CONSTRICT":
		return (target.constricted_turns > 0)
	if eff == "SEEDED":
		return (target.is_seeded_turns > 0 or target.is_type_immune_to_status("SEEDED"))
	if eff == "ENVENOM":
		return (target.toxic_envenomed or target.is_type_immune_to_status("POISON") or (target.has_major_status() and not target.is_poisoned) or target.immune_poison_rounds > 0)
	if eff in ["RELAXED", "DMG_BOOST", "GROWING"]:
		return (attacker != null and attacker.damage_buff > 0 and attacker.damage_buff_turns > 0)
	if eff in ["SHIELD", "BLOCK", "VEIL", "COVER"]:
		return (attacker != null and (attacker.shield_reduction > 0 and attacker.shield_turns > 0))
	if eff == "RAISE_DEF":
		return (attacker != null and (attacker.temp_defense_mod >= 10 or (attacker.shield_reduction > 0 and attacker.shield_turns > 0)))
	if eff == "LOWER_DEF":
		return (target.temp_defense_mod <= -12)
	if eff == "WEAKEN":
		return (target.foe_damage_debuff > 0 and target.foe_damage_debuff_turns > 0)
	if eff == "EVASIVE":
		return (attacker != null and (attacker.is_evasive or attacker.temp_evasion_mod >= 20))
	if eff == "RUSH":
		if attacker == null:
			return false
		var cat_spd = int(GameData.pokemon_catalog.get(attacker.id, {}).get("speed", attacker.speed))
		return attacker.speed >= int(round(float(max(1, cat_spd)) * 1.45))
	if eff == "TRICK_ROOM":
		return (trick_room_turns > 0)
	if eff == "MEMORY_FADE":
		return (attacker != null and attacker.amnesia_active)
	if eff == "LOCK":
		return (target.lock_foe_move != "")
	if eff in ["HEAL", "REST_HEAL"]:
		return (attacker != null and attacker.current_hp >= int(round(float(attacker.max_hp) * 0.80)))
	if eff == "WEATHER":
		var m_low = move_data.name.to_lower()
		if "sand" in m_low and sandstorm_turns > 0:
			return true
		if "grass" in m_low and grassy_terrain_turns > 0:
			return true
		if "hail" in m_low and hail_turns > 0:
			return true
	if eff in ["CHEERS", "SUPPORT_BOOST", "REVENGE"] and move_data.base_damage == 0:
		if eff in ["CHEERS", "SUPPORT_BOOST"]:
			var has_bench_ally = false
			for b_i in get_benched_enemy_indices():
				if b_i < enemy_team.size() and enemy_team[b_i].current_hp > 0:
					has_bench_ally = true
					break
			if not has_bench_ally:
				return true
		return (attacker != null and attacker.damage_buff > 0 and attacker.damage_buff_turns > 0)
	return false

func is_pokemon_at_elemental_disadvantage(defender, attacker) -> bool:
	if not defender or not attacker:
		return false
	if defender.weakness != "" and defender.weakness != "NONE":
		# La ventaja elemental la determina el tipo del Move, NO el tipo del atacante
		for m in attacker.moves:
			if m and GameData.types_match(defender.weakness, m.type):
				return true
	return false

func is_pokemon_weak_to(defender, attacker) -> bool:
	if not defender or not attacker:
		return false
	if defender.weakness != "" and defender.weakness != "NONE":
		# La debilidad la activa el tipo del Move, NO el tipo del atacante
		for m in attacker.moves:
			if m and GameData.types_match(defender.weakness, m.type):
				return true
	return false

func enemy_do_switch(target_idx: int) -> void:
	if is_battle_over or target_idx < 0 or target_idx >= enemy_team.size():
		return
	var current = get_active_enemy()
	var target_pkmn = enemy_team[target_idx]
	if target_pkmn.current_hp <= 0:
		return
		
	# Limpiar estados volátiles en el Pokémon saliente (y reiniciar contador progresivo de Tóxico)
	if current:
		current.toxic_counter = 0
		current.is_confused = false
		current.confused_turns = 0
		current.is_seeded_turns = 0
		current.is_constricted_dmg = 0
		current.constricted_turns = 0
		current.shield_reduction = 0
		current.shield_turns = 0
		current.wall_hp = 0
		current.is_evasive = false
		current.evasive_reflects_dmg = 0
		current.is_digging = false
		current.charging_move = ""
		current.rest_next_turn = false
		current.damage_buff = 0
		current.damage_buff_turns = 0
		current.foe_damage_debuff = 0
		current.foe_damage_debuff_turns = 0
		current.temp_speed_mod = 0
		if current.has_method("reset_stat_modifiers"):
			current.reset_stat_modifiers()
		_cleanse_pokemon_status(current)
		
	active_enemy_idx = target_idx
	reset_selected_energy()
	last_enemy_switch_round = round_number
	_trigger_entry_passives(target_pkmn, get_active_player(), false)
	
	var rival_title = get_enemy_trainer_name()
	log_action("🔄 [b]%s[/b]: %s → [b]%s[/b]" % [rival_title, current.name, target_pkmn.name], "ENEMY")
	GameData.play_combat_sfx("switch")
	
	var orig_e_pos = enemy_card_img.position
	update_ui()
	set_controls_enabled(false)
	enemy_card_img.position = orig_e_pos + Vector2(0, -35.0)
	enemy_card_img.modulate = Color(1.0, 1.0, 1.0, 0.0)
	var sw_tween = create_tween()
	sw_tween.set_parallel(true)
	sw_tween.tween_property(enemy_card_img, "position:y", orig_e_pos.y, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	sw_tween.tween_property(enemy_card_img, "modulate:a", 1.0, 0.3)
	sw_tween.chain().finished.connect(func():
		if is_instance_valid(enemy_card_img):
			if enemy_card_img.get_parent() is Container:
				enemy_card_img.get_parent().queue_sort()
			else:
				enemy_card_img.position = orig_e_pos
			enemy_card_img.modulate = Color.WHITE
	)
	
	if _is_coop_battle() and OnlineManager.coop_my_role == "HOST":
		OnlineManager.send_coop_action({
			"type": "COOP_AI_SWITCH",
			"target_idx": target_idx,
			"target_name": target_pkmn.name,
			"state_sync": _build_coop_state_sync()
		})
	var timer = get_tree().create_timer(2.0)
	timer.timeout.connect(func():
		if is_battle_over:
			return
		end_enemy_turn()
	)

func execute_enemy_ai() -> void:
	if is_battle_over or check_team_defeat():
		var bm_done = get_node_or_null("/root/BugMonitor")
		if bm_done:
			bm_done.disarm_turn_watchdog()
		return
	var bm_ai = get_node_or_null("/root/BugMonitor")
	if bm_ai:
		bm_ai.arm_turn_watchdog("EnemyAI R%d" % round_number, 20.0)
		
	var e = get_active_enemy()
	var p = get_active_player()
	
	# Si tiene pasiva Turtle Shell y recibió daño, contraataca
	if e.has_passive and e.passive_name == "Turtle Shell" and e.took_damage_last_turn and e.current_energy >= 1:
		if not _check_action_impeding_status(e, false):
			return
		e.current_energy -= 1
		var ts_gain = GameData.scale_speed_delta(e.speed, 0.20, 5)
		e.temp_speed_mod = ts_gain
		e.speed_mod_expires_round = round_number + 1
		var dmg = 3
		if GameData.is_attack_resisted(p.type, p.resistant, "NORMAL"):
			dmg = max(1, int(round(float(dmg) * RESISTANCE_MULTIPLIER)))
		p.current_hp = max(0, p.current_hp - dmg)
		log_action("🛡️ [b]%s[/b]: [color=cyan]Turtle Shell[/color] ([b]%d DMG[/b], +20%% / +%d SPD)" % [e.name, dmg, ts_gain], "ENEMY")
		lunge_card(enemy_card_img, false)
		play_damage_hit(player_card_img, "NORMAL", dmg)
		spawn_floating_combat_number(player_card_img, -dmg, false)
		update_ui()
		check_active_faint()
		if _is_coop_battle() and OnlineManager.coop_my_role == "HOST":
			OnlineManager.send_coop_action({
				"type": "COOP_AI_TURTLE_SHELL",
				"dmg": dmg,
				"state_sync": _build_coop_state_sync()
			})
		var next_timer = get_tree().create_timer(2.4)
		next_timer.timeout.connect(func():
			if is_battle_over:
				return
			end_enemy_turn()
		)
		return
	
	var ai_diff = GameData.get_effective_battle_difficulty()
	var is_ai_easy = (ai_diff == GameData.DIFFICULTY_EASY)
	var is_ai_hard = (ai_diff == GameData.DIFFICULTY_HARD)

	# Super Potion de Líder Giovanni / Rival / Boss (desactivada en Fácil):
	if not is_ai_easy and enemy_super_potions > 0 and e.current_hp > 0 and (e.max_hp - e.current_hp) >= (25 if is_ai_hard else 30):
		enemy_super_potions -= 1
		var healed = min(60, e.max_hp - e.current_hp)
		e.current_hp += healed
		var user_title = get_enemy_trainer_name()
		log_action("🧪 [b]%s[/b]: [color=#29B6F6]Super Potion[/color] → %s ([color=green]+%d HP[/color])" % [user_title, e.name, healed], "ENEMY")
		GameData.play_combat_sfx("use")
		var tw = create_tween()
		tw.tween_property(enemy_card_img, "modulate", Color(0.4, 1.8, 0.6), 0.15)
		tw.tween_property(enemy_card_img, "modulate", Color.WHITE, 0.35)
		spawn_floating_combat_number(enemy_card_img, healed, true)
		update_ui()
		if _is_coop_battle() and OnlineManager.coop_my_role == "HOST":
			OnlineManager.send_coop_action({
				"type": "COOP_AI_SUPER_POTION",
				"healed": healed,
				"state_sync": _build_coop_state_sync()
			})
		var p_timer = get_tree().create_timer(2.0)
		p_timer.timeout.connect(func():
			if is_battle_over:
				return
			end_enemy_turn()
		)
		return

	# Evaluar daño potencial actual de 'e' contra 'p' (para decidir cambio táctico y mejor jugada)
	var active_max_potential_dmg: int = 0
	var active_can_ko_now: bool = false
	for m in e.moves:
		if not m or m.base_damage <= 0:
			continue
		var m_eff_cost = get_effective_move_cost(m, e, p)
		var m_eff_min = get_effective_min_energy_req(m, e, p)
		var m_pot_dmg = calculate_predicted_damage(e, p, m, m_eff_cost, false)
		if m_pot_dmg > active_max_potential_dmg:
			active_max_potential_dmg = m_pot_dmg
		if e.current_energy >= m_eff_min:
			var m_spend = min(e.current_energy, m_eff_cost)
			var m_now_dmg = calculate_predicted_damage(e, p, m, m_spend, false)
			if m_now_dmg >= p.current_hp:
				active_can_ko_now = true

	# Cambio táctico por desventaja elemental O cuando el activo no puede hacer daño significativo
	var switch_cd = 1 if is_ai_hard else 2
	var can_tactical_switch = (
		not GameData.is_pvp_mode
		and not GameData.is_online_pvp
		and e.is_constricted_dmg == 0
		and (last_enemy_switch_round < 0 or (round_number - last_enemy_switch_round) >= switch_cd)
		and not active_can_ko_now
	)
	if can_tactical_switch:
		var is_disadvantaged = (not is_ai_easy) and is_pokemon_at_elemental_disadvantage(e, p)
		var is_blocked_or_ineffective = (active_max_potential_dmg <= 0)
		var all_dmg_resisted = not is_ai_easy
		var has_any_dmg_move = false
		for m in e.moves:
			if m and m.base_damage > 0:
				has_any_dmg_move = true
				var res_m = GameData.is_attack_resisted(p.type, p.resistant, m.type) or (p.has_passive and p.passive_name == "Levitate" and m.type == "GROUND")
				if not res_m:
					all_dmg_resisted = false
					break
		if not has_any_dmg_move:
			all_dmg_resisted = false

		if is_disadvantaged or is_blocked_or_ineffective or all_dmg_resisted:
			var benched = get_benched_enemy_indices()
			var best_idx = -1
			var best_score = -999
			for b_idx in benched:
				if b_idx < enemy_team.size():
					var bp = enemy_team[b_idx]
					if bp.current_hp <= 0:
						continue
					var bp_weak = is_pokemon_weak_to(bp, p)
					if is_disadvantaged and bp_weak and not is_blocked_or_ineffective:
						continue
					var bp_best_dmg = 0
					for bm in bp.moves:
						if bm and bm.base_damage > 0:
							var bm_cost = get_effective_move_cost(bm, bp, p)
							var bm_dmg = calculate_predicted_damage(bp, p, bm, bm_cost, false)
							if bm_dmg > bp_best_dmg:
								bp_best_dmg = bm_dmg
					# Si solo estamos resistidos (no bloqueados ni en debilidad), cambiar solo si el de banca ofrece una mejora real de daño y seguridad
					if not is_disadvantaged and not is_blocked_or_ineffective:
						if bp_weak or bp_best_dmg < max(18, int(round(float(active_max_potential_dmg) * 1.5))):
							continue
					if is_blocked_or_ineffective and bp_best_dmg <= 0:
						continue
					var score = bp_best_dmg
					if not bp_weak:
						score += 20
					for bm in bp.moves:
						if bm and bm.base_damage > 0 and GameData.types_match(p.weakness, bm.type):
							score += 18
							break
					for pm in p.moves:
						if pm and pm.base_damage > 0 and GameData.is_attack_resisted(bp.type, bp.resistant, pm.type):
							score += 10
							break
					score += int(bp.current_hp / 8)
					if score > best_score:
						best_score = score
						best_idx = b_idx
			if best_idx != -1:
				enemy_do_switch(best_idx)
				return
	
	# Verificación de estados alterados (Sleep, Paralysis, Freeze, Confusion) al intentar actuar
	if not _check_action_impeding_status(e, false):
		return

	var energy_pct: float = float(e.current_energy) / float(max(1, e.max_energy))
	
	if e.current_energy <= 0:
		enemy_do_recover()
		return
		
	var move1 = e.moves[0]
	var move2 = e.moves[1]
	
	# Costos efectivos (considera Pressure) y daño predicho real con la energía disponible
	var eff_c1 = get_effective_move_cost(move1, e, p)
	var eff_c2 = get_effective_move_cost(move2, e, p)
	var eff_min1 = get_effective_min_energy_req(move1, e, p)
	var eff_min2 = get_effective_min_energy_req(move2, e, p)
	var spend1 = min(e.current_energy, eff_c1)
	var spend2 = min(e.current_energy, eff_c2)
	var can_m1 = (e.current_energy >= eff_min1)
	var can_m2 = (e.current_energy >= eff_min2)
	var full_m1 = (e.current_energy >= eff_c1)
	var full_m2 = (e.current_energy >= eff_c2)
	var pred1 = calculate_predicted_damage(e, p, move1, spend1, false) if (can_m1 and move1.base_damage > 0) else 0
	var pred2 = calculate_predicted_damage(e, p, move2, spend2, false) if (can_m2 and move2.base_damage > 0) else 0

	# Bloqueo por inmunidad/absorción (ej. Water Absorb, Volt Absorb, Flash Fire, Wonder Guard)
	var m1_blocked = (move1.base_damage > 0 and can_m1 and pred1 <= 0)
	var m2_blocked = (move2.base_damage > 0 and can_m2 and pred2 <= 0)

	# Redundancia de movimientos de 0 DMG (estados, buffs como Calm Mind, escudos, curación innecesaria o repetición)
	var m1_redundant = (move1.base_damage == 0 and _is_status_move_redundant(move1, p, e))
	var m2_redundant = (move2.base_damage == 0 and _is_status_move_redundant(move2, p, e))

	var m1_usable = can_m1 and not m1_redundant and not m1_blocked
	var m2_usable = can_m2 and not m2_redundant and not m2_blocked

	var chosen_move = null
	var chosen_spend: int = 0

	# En dificultad Fácil, la IA comete errores tácticos (~38% de las veces elige un movimiento usable al azar)
	if is_ai_easy and (m1_usable or m2_usable) and randf() < 0.38:
		var easy_opts: Array = []
		if m1_usable: easy_opts.append([move1, spend1])
		if m2_usable: easy_opts.append([move2, spend2])
		if not easy_opts.is_empty():
			var pick = easy_opts[randi() % easy_opts.size()]
			chosen_move = pick[0]
			chosen_spend = int(pick[1])

	# Prioridad 1: KO inmediato disponible
	if chosen_move != null:
		pass
	elif m2_usable and pred2 >= p.current_hp and pred2 > 0:
		chosen_move = move2
		chosen_spend = spend2
	elif m1_usable and pred1 >= p.current_hp and pred1 > 0:
		chosen_move = move1
		chosen_spend = spend1
	# Prioridad 2: Curación urgente (HP < 55%) si tiene un movimiento de curación usable
	elif m2_usable and full_m2 and move2.effect_type in ["HEAL", "REST_HEAL"] and e.current_hp < int(float(e.max_hp) * 0.55):
		chosen_move = move2
		chosen_spend = eff_c2
	elif m1_usable and full_m1 and move1.effect_type in ["HEAL", "REST_HEAL"] and e.current_hp < int(float(e.max_hp) * 0.55):
		chosen_move = move1
		chosen_spend = eff_c1
	# Prioridad 3: Movimientos tácticos de estado/buff (0 DMG) solo si NO son redundantes y realmente aportan valor
	elif m2_usable and full_m2 and move2.base_damage == 0 and (not m1_usable or (e.current_energy >= eff_c2 + move1.min_energy_req or randf() < 0.55)):
		chosen_move = move2
		chosen_spend = eff_c2
	elif m1_usable and full_m1 and move1.base_damage == 0 and (not m2_usable or (e.current_energy >= eff_c1 + move2.min_energy_req or randf() < 0.50)):
		chosen_move = move1
		chosen_spend = eff_c1
	# Prioridad 4: Comparar ambos ataques dañinos para elegir la jugada óptima (evita spamear moves resistidos o débiles)
	elif m1_usable and m2_usable and move1.base_damage > 0 and move2.base_damage > 0:
		var score1: float = float(pred1)
		var score2: float = float(pred2)
		if move1.effect_type == "FLINCH" and full_m1 and not p.was_flinched_last_round and not p.is_flinched:
			score1 += 12.0
		if move2.effect_type == "FLINCH" and full_m2 and not p.was_flinched_last_round and not p.is_flinched:
			score2 += 12.0
		if (move1.effect_type == "BURN" or move1.name == "Ember") and full_m1 and p.burn_turns == 0:
			score1 += 10.0
		if (move2.effect_type == "BURN" or move2.name == "Ember") and full_m2 and p.burn_turns == 0:
			score2 += 10.0
		if move2.causes_poison and full_m2 and not p.is_poisoned and get_pokemon_effective_speed(e, p) > get_pokemon_effective_speed(p, e):
			score2 += 10.0
		if not full_m2 and eff_c2 > 1:
			score2 *= 0.85
		if score2 >= score1:
			chosen_move = move2
			chosen_spend = spend2
		else:
			chosen_move = move1
			chosen_spend = spend1
	elif m2_usable and move2.base_damage > 0:
		if full_m2 or energy_pct > 0.30 or not can_m1:
			chosen_move = move2
			chosen_spend = spend2
	elif m1_usable and move1.base_damage > 0:
		chosen_move = move1
		chosen_spend = spend1
	elif energy_pct <= 0.30:
		enemy_do_recover()
		return
	elif m2_usable:
		chosen_move = move2
		chosen_spend = spend2
	elif m1_usable:
		chosen_move = move1
		chosen_spend = spend1
	else:
		# Si ningún movimiento es útil (ej. ambos bloqueados o redundantes), intentar recargar energía si no está al máximo
		if e.current_energy < e.max_energy:
			enemy_do_recover(true)
			return
		# Último recurso (energía llena y 1 solo Pokémon sin moves efectivos): usar el menos malo para no congelar el turno
		if can_m1 and not m1_blocked:
			chosen_move = move1
			chosen_spend = spend1
		elif can_m2 and not m2_blocked:
			chosen_move = move2
			chosen_spend = spend2
		elif can_m1:
			chosen_move = move1
			chosen_spend = spend1
		elif can_m2:
			chosen_move = move2
			chosen_spend = spend2
		else:
			enemy_do_recover(true)
			return

	if chosen_move == null:
		enemy_do_recover()
		return

	var ai_rng_seed: int = 0
	if _is_coop_battle() and OnlineManager.coop_my_role == "HOST":
		_coop_action_counter += 1
		ai_rng_seed = int(Time.get_ticks_usec() ^ (round_number * 2654435761) ^ (_coop_action_counter * 40503))
		seed(ai_rng_seed)

	perform_attack(e, p, chosen_move, false, chosen_spend, enemy_card_img, player_card_img)
	if _is_coop_battle() and OnlineManager.coop_my_role == "HOST":
		OnlineManager.send_coop_action({
			"type": "COOP_AI_MOVE",
			"move_name": chosen_move.name,
			"energy_spent": chosen_spend,
			"rng_seed": ai_rng_seed,
			"status_clears": _last_status_clears.duplicate(),
			"state_sync": _build_coop_state_sync()
		})
		
	var next_timer = get_tree().create_timer(2.4)
	next_timer.timeout.connect(func():
		if is_battle_over:
			return
		end_enemy_turn()
	)

func enemy_do_recover(force_recover: bool = false) -> void:
	var e = get_active_enemy()
	var energy_pct: float = float(e.current_energy) / float(max(1, e.max_energy))
	if not force_recover and energy_pct > 0.30:
		# Regla del usuario: No recargar energía cuando se tiene más del 30% si hay un ataque efectivo disponible
		var p = get_active_player()
		var move1 = e.moves[0]
		var move2 = e.moves[1]
		var eff_c1 = get_effective_move_cost(move1, e, p)
		var eff_c2 = get_effective_move_cost(move2, e, p)
		var eff_min1 = get_effective_min_energy_req(move1, e, p)
		var eff_min2 = get_effective_min_energy_req(move2, e, p)
		var pred1 = calculate_predicted_damage(e, p, move1, min(e.current_energy, eff_c1), false) if (e.current_energy >= eff_min1 and move1.base_damage > 0) else 0
		var pred2 = calculate_predicted_damage(e, p, move2, min(e.current_energy, eff_c2), false) if (e.current_energy >= eff_min2 and move2.base_damage > 0) else 0
		if pred2 >= pred1 and pred2 > 0:
			var rec_seed2: int = 0
			if _is_coop_battle() and OnlineManager.coop_my_role == "HOST":
				_coop_action_counter += 1
				rec_seed2 = int(Time.get_ticks_usec() ^ (round_number * 2654435761) ^ (_coop_action_counter * 40503))
				seed(rec_seed2)
			var sp2 = min(e.current_energy, eff_c2)
			perform_attack(e, p, move2, false, sp2, enemy_card_img, player_card_img)
			if _is_coop_battle() and OnlineManager.coop_my_role == "HOST":
				OnlineManager.send_coop_action({
					"type": "COOP_AI_MOVE",
					"move_name": move2.name,
					"energy_spent": sp2,
					"rng_seed": rec_seed2,
					"status_clears": _last_status_clears.duplicate(),
					"state_sync": _build_coop_state_sync()
				})
			var next_timer = get_tree().create_timer(2.4)
			next_timer.timeout.connect(func():
				if is_battle_over: return
				end_enemy_turn()
			)
			return
		elif pred1 > 0:
			var rec_seed1: int = 0
			if _is_coop_battle() and OnlineManager.coop_my_role == "HOST":
				_coop_action_counter += 1
				rec_seed1 = int(Time.get_ticks_usec() ^ (round_number * 2654435761) ^ (_coop_action_counter * 40503))
				seed(rec_seed1)
			var sp1 = min(e.current_energy, eff_c1)
			perform_attack(e, p, move1, false, sp1, enemy_card_img, player_card_img)
			if _is_coop_battle() and OnlineManager.coop_my_role == "HOST":
				OnlineManager.send_coop_action({
					"type": "COOP_AI_MOVE",
					"move_name": move1.name,
					"energy_spent": sp1,
					"rng_seed": rec_seed1,
					"status_clears": _last_status_clears.duplicate(),
					"state_sync": _build_coop_state_sync()
				})
			var next_timer = get_tree().create_timer(2.4)
			next_timer.timeout.connect(func():
				if is_battle_over: return
				end_enemy_turn()
			)
			return
			
	var rec = min(e.recover_amount, e.max_energy - e.current_energy)
	e.current_energy += rec
	var rec_msg = GameData.tr_text(
		"⚡ [b]%s[/b] +%d⚡ (%d/%d)",
		"⚡ [b]%s[/b] +%d⚡ (%d/%d)"
	)
	log_action(rec_msg % [e.name, rec, e.current_energy, e.max_energy], "ENEMY")
	GameData.play_combat_sfx("power up.wav")
	spawn_floating_combat_number(enemy_card_img, rec, false, false, true)
	update_ui()
	if _is_coop_battle() and OnlineManager.coop_my_role == "HOST":
		OnlineManager.send_coop_action({
			"type": "COOP_AI_RECHARGE",
			"rec": rec,
			"status_clears": _last_status_clears.duplicate(),
			"state_sync": _build_coop_state_sync()
		})
	
	var timer = get_tree().create_timer(2.0)
	timer.timeout.connect(func():
		end_enemy_turn()
	)

# --- EJECUCIÓN DE ATAQUES Y HABILIDADES ---
func _get_status_proc_chance(move, _boosted: bool = false, _requires_boost: bool = false) -> float:
	var desc_l = move.description.to_lower()
	var chance_pct = -1.0
	if "35% chance to " in desc_l or "has a 35%" in desc_l or "35%" in desc_l:
		chance_pct = 0.35
	elif "30% chance to " in desc_l or "has a 30%" in desc_l or (move.effect_type == "FLINCH" and "30%" in desc_l):
		chance_pct = 0.30
	elif "20% chance to " in desc_l or "has a 20%" in desc_l or (move.effect_type == "FLINCH" and "20%" in desc_l):
		chance_pct = 0.20
	elif "15% chance to " in desc_l or "has a 15%" in desc_l or (move.effect_type == "FLINCH" and "15%" in desc_l):
		chance_pct = 0.15
	if chance_pct > 0.0:
		return chance_pct
	return 1.0

func _roll_status_proc(move, attacker = null, _requires_boost: bool = false) -> bool:
	var rate = _get_status_proc_chance(move)
	if attacker and attacker.has_passive and attacker.passive_name == "Serene Grace" and rate < 1.0:
		rate = min(1.0, rate * 2.0)
	return rate >= 1.0 or (rate > 0.0 and randf() < rate)

func _apply_offensive_passives(base_dmg: int, attacker, defender, move, att_spd: int, def_spd: int) -> Dictionary:
	var dmg: int = base_dmg
	var note: String = ""
	if dmg <= 0 or not attacker or not attacker.has_passive:
		return {"dmg": dmg, "note": note}
	var pn = attacker.passive_name
	var weather_active = (sandstorm_turns > 0 or hail_turns > 0 or grassy_terrain_turns > 0) and not _is_air_lock_active()
	var pct: float = 0.0
	var tag: String = ""
	match pn:
		"Huge Power":
			pct = 0.35; tag = "Huge Power"
		"Hustle":
			pct = 0.30; tag = "Hustle"
		"Truant":
			pct = 0.40; tag = "Truant"
		"Technician":
			if move and move.base_damage > 0 and move.base_damage <= 20:
				pct = 0.35; tag = "Technician"
		"Guts":
			if attacker.burn_turns > 0 or attacker.is_poisoned or attacker.is_paralyzed or attacker.is_asleep_turns > 0 or attacker.is_frozen:
				pct = 0.30; tag = "Guts"
		"Focus Energy":
			if att_spd > def_spd:
				pct = 0.25; tag = "Focus Energy"
		"Swarm":
			if attacker.current_hp <= int(ceil(float(attacker.max_hp) * 0.50)):
				pct = 0.35; tag = "Swarm"
		"Solar Power":
			if weather_active:
				pct = 0.30; tag = "Solar Power"
		"Drought":
			if move and move.type in ["FIRE", "GROUND"]:
				pct = 0.25; tag = "Drought"
		"Drizzle":
			if move and move.type == "WATER":
				pct = 0.25; tag = "Drizzle"
		"Chlorophyll":
			if move and move.type == "GRASS":
				pct = 0.15; tag = "Chlorophyll"
		"Swift Swim":
			if move and move.type == "WATER":
				pct = 0.15; tag = "Swift Swim"
		"Snow Warning":
			if move and move.type == "WATER":
				pct = 0.15; tag = "Snow Warning"
		"Flash Fire":
			if move and move.type == "FIRE" and bool(attacker.get("flash_fire_boosted")):
				pct = 0.30; tag = "Flash Fire"
		"Download":
			if defender and defender.current_hp > int(float(defender.max_hp) * 0.50):
				pct = 0.20; tag = "Download"
		"Furia", "Rage":
			if attacker.current_hp <= int(ceil(float(attacker.max_hp) * 0.50)) or attacker.took_damage_last_turn:
				pct = 0.25; tag = "Furia"
		"Furia Desatada", "Unbridled Rage":
			pct = 0.25; tag = "Furia Desatada"
		"Ira Celestial", "Celestial Wrath", "Vínculo Celestial":
			if bool(attacker.get("celestial_enraged")):
				pct = 0.30; tag = "Ira Celestial"
		"Hyper Cutter":
			pct = 0.15; tag = "Hyper Cutter"
		"Air Lock":
			pct = 0.15; tag = "Air Lock"
		"Multitype":
			pct = 0.20; tag = "Multitype"
		"Forecast":
			pct = 0.25 if weather_active else 0.10
			tag = "Forecast"
		"Serene Grace":
			if move and move.effect_type in ["BURN", "POISON", "POISON_IF_FASTER", "FREEZE", "SLEEP", "PARALYZE", "CONFUSION", "FLINCH", "THUNDER", "BOUNCE"]:
				pct = 0.15; tag = "Serene Grace"
		"Slow Start":
			if round_number <= 2:
				pct = -0.25; tag = "Slow Start"
			else:
				pct = 0.25; tag = "Slow Start+"
		"Escalada Furiosa", "Enraged Escalation":
			var rage_bonus = max(0, round_number - 1) * 4
			if rage_bonus > 0:
				dmg += rage_bonus
				note = " [color=#CE93D8](+%d %s)[/color]" % [rage_bonus, "Escalada"]
	if pct != 0.0:
		var delta = int(round(float(dmg) * pct))
		if pct > 0.0:
			delta = max(1, delta)
		dmg = max(1, dmg + delta)
		var col = "crimson" if pct > 0.0 else "gray"
		note += " [color=%s](%s %+d%%)[/color]" % [col, tag, int(round(pct * 100.0))]
	return {"dmg": dmg, "note": note}

func _apply_defensive_passives(base_dmg: int, attacker, defender, move, attack_type: String, is_super_eff: bool) -> Dictionary:
	var dmg: int = base_dmg
	var note: String = ""
	if dmg <= 0 or not defender:
		return {"dmg": dmg, "note": note}
	var def_unaware = (defender.has_passive and defender.passive_name == "Unaware")
	# Intimidate & foe damage debuffs (skipped if attacker has Clear Body / Hyper Cutter / Oblivious or defender Unaware)
	var att_debuff_immune = (attacker and attacker.has_passive and attacker.passive_name in ["Clear Body", "Hyper Cutter", "Oblivious"])
	if attacker and not att_debuff_immune and not def_unaware:
		var int_pct = float(attacker.get("intimidate_pct_debuff"))
		if int_pct > 0.0 and attacker.foe_damage_debuff_turns > 0:
			dmg = max(1, int(round(float(dmg) * (1.0 - int_pct))))
			note += " [color=orange](Intimidate -25%%)[/color]"
		if attacker.foe_damage_debuff > 0:
			var debuff_pct = clampf(float(attacker.foe_damage_debuff) / 100.0, 0.05, 0.60)
			dmg = max(1, int(round(float(dmg) * (1.0 - debuff_pct))))
			note += " [color=gray](-%d%%)[/color]" % attacker.foe_damage_debuff
	if not defender.has_passive:
		return {"dmg": dmg, "note": note}
	var dpn = defender.passive_name
	match dpn:
		"Levitate":
			if attack_type == "GROUND":
				dmg = max(1, int(round(float(dmg) * 0.50)))
				note += " [color=cyan](Levitate -50%%)[/color]"
		"Charm":
			if move and move.type == "NORMAL":
				dmg = max(1, int(round(float(dmg) * 0.70)))
				note += " [color=pink](Charm -30%%)[/color]"
		"Thick Fat":
			if attack_type in ["FIRE", "ICE"] or (move and move.type in ["FIRE", "ICE"]):
				dmg = max(1, int(round(float(dmg) * 0.65)))
				note += " [color=cyan](Thick Fat -35%%)[/color]"
		"Multiscale":
			if defender.current_hp == defender.max_hp:
				dmg = max(1, int(round(float(dmg) * 0.65)))
				note += " [color=cyan](Multiscale -35%%)[/color]"
		"Overcoat":
			dmg = max(1, int(round(float(dmg) * 0.85)))
			note += " [color=cyan](Overcoat -15%%)[/color]"
		"Slimy":
			dmg = max(1, int(ceil(float(dmg) * 0.50)))
			note += " [color=pink](Slimy -50%%)[/color]"
		"Multitype":
			if is_super_eff:
				dmg = max(1, int(round(float(dmg) * 0.75)))
				note += " [color=gold](Multitype -25%%)[/color]"
		"Color Change":
			if bool(defender.get("color_change_guard")):
				dmg = max(1, int(round(float(dmg) * 0.85)))
				note += " [color=cyan](Color Change -15%%)[/color]"
	return {"dmg": dmg, "note": note}

func _refund_missed_energy(attacker, spent_energy: int, attacker_visual: Node) -> int:
	if spent_energy <= 0:
		return 0
	var refund: int = max(1, int(ceil(float(spent_energy) / 2.0)))
	var prev_e: int = attacker.current_energy
	attacker.current_energy = min(attacker.max_energy, attacker.current_energy + refund)
	var actual: int = attacker.current_energy - prev_e
	if actual > 0 and attacker_visual:
		spawn_floating_combat_text(attacker_visual, "+%d⚡" % actual, Color("#fde047"))
	return actual

func perform_attack(attacker, defender, move, boosted: bool, energy_to_spend: int, attacker_visual: Node, defender_visual: Node, is_charged_release: bool = false) -> void:
	if not is_charged_release:
		attacker.current_energy -= energy_to_spend
	if attacker == get_active_player() and GameData.is_campaign_mode:
		GameData.add_daily_mission_progress("play_moves", 1)
	
	var eff_cost: int = get_effective_move_cost(move, attacker, defender)
	var is_full_energy: bool = is_charged_release or (energy_to_spend >= eff_cost or eff_cost == 0)
	var raw_damage: int = 0
	var effective_damage: int = 0
	var note_text: String = ""
	var effect_annulled: bool = false
	var att_spd = get_pokemon_effective_speed(attacker, defender)
	var def_spd = get_pokemon_effective_speed(defender, attacker)
	var move_side = "PLAYER" if attacker == get_active_player() else "ENEMY"

	# Turn 1: Intercept charging/two-turn moves (Solar Beam, Dig, Bounce)
	if not is_charged_release and (move.effect_type in ["CHARGE", "DIG", "BOUNCE"] or move.name in ["Solar Beam", "Dig", "Bounce"]):
		attacker.charging_move = move.name
		attacker.last_move_used = move.name
		if move.effect_type == "DIG" or move.name == "Dig":
			attacker.is_digging = true
			log_action("⛏️ [b]%s[/b] %s" % [attacker.name, GameData.tr_text("dug underground!", "¡cavó bajo tierra!")], move_side)
			spawn_floating_combat_text(attacker_visual, "Underground! ⛏️", Color("#fb923c"))
		elif move.effect_type == "BOUNCE" or move.name == "Bounce":
			attacker.is_evasive = true
			log_action("💨 [b]%s[/b] %s" % [attacker.name, GameData.tr_text("sprang into the air!", "¡saltó al aire!")], move_side)
			spawn_floating_combat_text(attacker_visual, "Airborne! 💨", Color("#38bdf8"))
		else:
			log_action("☀️ [b]%s[/b] %s [color=lightgreen]%s[/color]!" % [attacker.name, GameData.tr_text("charges", "carga"), move.name], move_side)
			spawn_floating_combat_text(attacker_visual, "Charging! ☀️", Color("#facc15"))
		if move_vfx_overlay and is_instance_valid(move_vfx_overlay):
			move_vfx_overlay.play_move_vfx("Charge", move.type, "CHARGE", 0, attacker_visual, attacker_visual)
		GameData.play_move_sfx(move.name)
		update_ui()
		return

	if move.name == "Quick Attack" and eff_cost < move.cost and not is_charged_release:
		note_text += " [color=cyan](-1⚡)[/color]"

	# 1. Chequeo de Amnesia del rival
	if defender.amnesia_active:
		defender.amnesia_active = false
		effect_annulled = true
		note_text += " [color=pink](Amnesia)[/color]"

	# 2. Chansey Pasiva: Pacifist (no puede atacar)
	if attacker.has_passive and attacker.passive_name == "Pacifist":
		log_action("[b]%s[/b] ([color=pink]Pacifist[/color]) %s" % [attacker.name, GameData.tr_text("cannot attack!", "¡no puede atacar!")], move_side)
		update_ui()
		return

	# 3. Evasión / Mirage / Reflect
	if defender.is_evasive:
		var has_keen_eye = (attacker.has_passive and attacker.passive_name == "Keen Eye")
		if has_keen_eye or move.effect_type == "CANNOT_MISS" or move.name in ["Shock Wave", "Magnet Bomb", "Vital Throw"]:
			note_text += " [color=cyan](%s)[/color]" % ("Keen Eye" if has_keen_eye else GameData.tr_text("Sure Hit", "Infalible"))
		else:
			defender.is_evasive = false
			var ref = defender.evasive_reflects_dmg
			defender.evasive_reflects_dmg = 0
			if ref > 0:
				attacker.current_hp = max(0, attacker.current_hp - ref)
				note_text += " [color=cyan]Reflect (-%d)[/color]" % ref
				spawn_floating_combat_number(attacker_visual, -ref, false)
				play_damage_hit(attacker_visual, "NORMAL", ref)
			else:
				var ev_refund = _refund_missed_energy(attacker, eff_cost if is_charged_release else energy_to_spend, attacker_visual)
				var ev_ref_str = " [color=#fde047](+%d⚡)[/color]" % ev_refund if ev_refund > 0 else ""
				note_text += " [color=cyan]%s[/color]%s" % [GameData.tr_text("Evaded!", "¡Evadido!"), ev_ref_str]
				spawn_floating_combat_text(defender_visual, "MISS!", Color("#f87171"))
			log_action("[b]%s[/b] → [color=cyan]%s[/color]: %s" % [attacker.name, move.name, note_text.strip_edges()], move_side)
			shake_node(defender_visual)
			if not _pending_online_state_sync.is_empty():
				var sync_snap_ev = _pending_online_state_sync
				_pending_online_state_sync = {}
				_apply_online_state_sync(sync_snap_ev, false)
			update_ui()
			check_active_faint()
			return

	# Tipo dinámico (Weather Ball, Metronome) e Inmunidades Pasivas (Water Absorb, Volt Absorb, Flash Fire, Wonder Guard)
	var attack_type = move.type
	if (move.effect_type == "WEATHER_BALL" or move.name == "Weather Ball") and is_full_energy:
		if sandstorm_turns > 0: attack_type = "ROCK"
		elif grassy_terrain_turns > 0: attack_type = "GRASS"
	elif move.effect_type == "RANDOM_TYPE" or move.name == "Metronome":
		var met_types: Array[String] = [
			"FIRE", "WATER", "GRASS", "ELECTRIC", "ICE", "FIGHTING", "POISON", "GROUND",
			"FLYING", "PSYCHIC", "BUG", "ROCK", "GHOST", "DRAGON", "DARK", "STEEL", "FAIRY"
		]
		attack_type = met_types[randi() % met_types.size()]
		var type_es_map = {
			"FIRE": "FUEGO", "WATER": "AGUA", "GRASS": "PLANTA", "ELECTRIC": "ELÉCTRICO",
			"ICE": "HIELO", "FIGHTING": "LUCHA", "POISON": "VENENO", "GROUND": "TIERRA",
			"FLYING": "VOLADOR", "PSYCHIC": "PSÍQUICO", "BUG": "BICHO", "ROCK": "ROCA",
			"GHOST": "FANTASMA", "DRAGON": "DRAGÓN", "DARK": "SINIESTRO", "STEEL": "ACERO", "FAIRY": "HADA"
		}
		var type_disp = type_es_map.get(attack_type, attack_type) if GameData.is_spanish() else attack_type
		note_text += " [color=#38bdf8]🎲 %s[/color]" % type_disp
	if defender.has_passive and defender.passive_name == "Water Absorb" and attack_type == "WATER":
		var wa_heal = max(6, int(round(float(defender.max_hp) * 0.20)))
		var act_wa = min(wa_heal, defender.max_hp - defender.current_hp)
		defender.current_hp += act_wa
		log_action("[b]%s[/b] → [color=cyan]%s[/color]: [color=green]Water Absorb (+%d HP)[/color]" % [attacker.name, move.name, act_wa], move_side)
		spawn_floating_combat_number(defender_visual, act_wa, true)
		GameData.play_combat_sfx("heal")
		update_ui()
		return
	if defender.has_passive and defender.passive_name == "Volt Absorb" and attack_type == "ELECTRIC":
		var va_heal = max(6, int(round(float(defender.max_hp) * 0.20)))
		var act_va = min(va_heal, defender.max_hp - defender.current_hp)
		defender.current_hp += act_va
		log_action("[b]%s[/b] → [color=cyan]%s[/color]: [color=yellow]Volt Absorb (+%d HP)[/color]" % [attacker.name, move.name, act_va], move_side)
		spawn_floating_combat_number(defender_visual, act_va, true)
		GameData.play_combat_sfx("heal")
		update_ui()
		return
	if defender.has_passive and defender.passive_name == "Flash Fire" and attack_type == "FIRE":
		defender.set("flash_fire_boosted", true)
		log_action("[b]%s[/b] → [color=cyan]%s[/color]: [color=orange]Flash Fire (+30%% Fire!)[/color]" % [attacker.name, move.name], move_side)
		spawn_floating_combat_text(defender_visual, "Flash Fire!", Color("#fb923c"))
		shake_node(defender_visual)
		update_ui()
		return
	if defender.has_passive and defender.passive_name == "Wonder Guard" and move.base_damage > 0:
		if not GameData.types_match(defender.weakness, attack_type):
			log_action("[b]%s[/b] → [color=cyan]%s[/color]: [color=gold]%s[/color]" % [attacker.name, move.name, GameData.tr_text("Blocked (Wonder Guard)!", "¡Bloqueado (Superguarda)!")], move_side)
			spawn_floating_combat_text(defender_visual, "Wonder Guard!", Color("#facc15"))
			shake_node(defender_visual)
			update_ui()
			return

	# 4. Dig (subterráneo: inmune a ataques no tipo GROUND, pero Earthquake impacta por x2)
	if defender.is_digging:
		if move.name == "Earthquake":
			note_text += " [color=orange](Dig x2!)[/color]"
		elif move.type != "GROUND":
			var dig_refund = _refund_missed_energy(attacker, eff_cost if is_charged_release else energy_to_spend, attacker_visual)
			var dig_ref_str = " [color=#fde047](+%d⚡)[/color]" % dig_refund if dig_refund > 0 else ""
			log_action("[b]%s[/b] → [color=cyan]%s[/color]: [color=red]%s[/color]%s" % [attacker.name, move.name, GameData.tr_text("Missed (Dig)!", "¡Falló (Excavar)!"), dig_ref_str], move_side)
			spawn_floating_combat_text(defender_visual, "MISS!", Color("#f87171"))
			shake_node(defender_visual)
			update_ui()
			return

	# 5. Spite (bloqueo de movimiento)
	if defender.lock_foe_move != "" and move.name == defender.lock_foe_move:
		log_action("[color=purple]%s: %s (%s)[/color]" % [attacker.name, move.name, GameData.tr_text("blocked by Spite", "bloqueado (Rencor)")], move_side)
		update_ui()
		return

	# 6. Chequeo de Precisión y Evasión (Accuracy & Evasiveness)
	var attacker_keen_eye = (attacker.has_passive and attacker.passive_name == "Keen Eye")
	if attacker_keen_eye or move.effect_type == "CANNOT_MISS" or move.name in ["Swift", "Aerial Ace", "Shock Wave", "Magnet Bomb", "Faint Attack", "Vital Throw"]:
		# Movimiento infalible / Keen Eye: ignora modificadores de precisión y evasión
		pass
	else:
		var base_acc = int(move.accuracy) if ("accuracy" in move) else 100
		var att_acc_mod = attacker.temp_accuracy_mod if ("temp_accuracy_mod" in attacker) else 0
		if attacker.has_passive and attacker.passive_name == "Clear Body" and att_acc_mod < 0:
			att_acc_mod = 0
		if attacker.has_passive and attacker.passive_name == "Hustle":
			att_acc_mod -= 15
		var def_eva_mod = defender.temp_evasion_mod if ("temp_evasion_mod" in defender) else 0
		var eff_acc = clamp(base_acc + att_acc_mod - def_eva_mod, 25, 100)
		if eff_acc < 100:
			var roll = randi_range(1, 100)
			if roll > eff_acc:
				var miss_refund = _refund_missed_energy(attacker, eff_cost if is_charged_release else energy_to_spend, attacker_visual)
				var miss_ref_str = " [color=#fde047](+%d⚡)[/color]" % miss_refund if miss_refund > 0 else ""
				log_action("[b]%s[/b] → [color=cyan]%s[/color]: [color=red]%s[/color] (%d%%)%s" % [attacker.name, move.name, GameData.tr_text("Missed!", "¡Falló!"), eff_acc, miss_ref_str], move_side)
				spawn_floating_combat_text(defender_visual, "MISS!", Color("#f87171"))
				shake_node(defender_visual)
				update_ui()
				return

	# 7. Cálculo del daño base
	var multi_hit_events: Array[Dictionary] = []
	var single_hit_crit: bool = false
	var att_atk_val: float = float(attacker.get_effective_attack() if (attacker is Object and attacker.has_method("get_effective_attack")) else (attacker.get("attack", 10) if (attacker is Dictionary and "attack" in attacker) else 10))
	var def_def_val: float = float(defender.get_effective_defense() if (defender is Object and defender.has_method("get_effective_defense")) else (defender.get("defense", 10) if (defender is Dictionary and "defense" in defender) else 10))
	var ad_ratio: float = att_atk_val / maxf(1.0, def_def_val)
	if move.effect_type == "MULTI_ATTACK":
		var num_hits = max(1, energy_to_spend)
		var hit_dmgs: Array[String] = []
		var total_multi_dmg: int = 0
		var crits_landed = 0
		for i in range(num_hits):
			var base_roll: int = 0
			if move.name in ["Bone Rush", "Fury Swipes"]:
				base_roll = 9 if randf() < 0.5 else 8
			elif move.name == "Icicle Spear":
				base_roll = 10 if randf() < 0.5 else 9
			else: # Bullet Seed, Fury Attack, Comet Punch, Arm Thrust, Triple Kick, Rock Blast
				base_roll = 8 if randf() < 0.5 else 7
				
			var is_crit = (randf() < 0.25)
			if is_crit:
				var crit_bonus = max(1, int(round(float(base_roll) * 0.50)))
				base_roll += crit_bonus
				crits_landed += 1
			base_roll = max(1, int(round(float(base_roll) * ad_ratio)))
			if is_crit:
				hit_dmgs.append("%d!" % base_roll)
			else:
				hit_dmgs.append(str(base_roll))
			multi_hit_events.append({"dmg": base_roll, "is_crit": is_crit})
			total_multi_dmg += base_roll
			
		raw_damage = total_multi_dmg
		var rolls_text = "+".join(hit_dmgs)
		var crit_tag = " [color=orange](%d Critical Hit%s! +50%% DMG)[/color]" % [crits_landed, "s" if crits_landed > 1 else ""] if crits_landed > 0 else ""
		note_text += " [color=yellow](%d hits: %s = %d DMG)%s[/color]" % [num_hits, rolls_text, raw_damage, crit_tag]
	elif move.effect_type == "ANTI_TANK":
		var is_boss_target = (defender.id in GameData.ALL_BOSS_IDS or defender.id in [GameData.CRYSTAL_ONIX_ID, GameData.RED_GYARADOS_BOSS_ID] or defender.max_hp >= 100)
		var at_val = int(round(defender.current_hp * 0.5))
		raw_damage = max(1, min(25, at_val) if is_boss_target else at_val)
		note_text += " [color=yellow](Anti-Tank: 50%% foe's HP = %d DMG%s)[/color]" % [raw_damage, " (Boss Capped)" if is_boss_target and at_val > 25 else ""]
	else:
		var spent_for_calc = eff_cost if is_charged_release else energy_to_spend
		raw_damage = calculate_move_damage(move, spent_for_calc, eff_cost, attacker, defender, is_charged_release)
		if not is_full_energy and eff_cost > 1 and not is_charged_release:
			if move.effect_type == "MINIMIZE":
				var missing = eff_cost - energy_to_spend
				note_text += " [color=yellow](Close Combat: -%d base DMG for partial energy)[/color]" % (missing * 12)
			else:
				note_text += " [color=yellow](Partial Energy %d/%d⚡: scaled damage)[/color]" % [energy_to_spend, eff_cost]

	# 8. Modificadores de daño del atacante
	if attacker.held_item in ["wise_glasses", "lentes_especiales", "gafas_especiales"] and raw_damage > 0:
		raw_damage += 2
		note_text += " [color=#80DEEA](+2 Glasses)[/color]"

	if attacker.held_item in ["twisted_spoon", "cuchara_torcida"] and move.type == "PSYCHIC" and raw_damage > 0:
		raw_damage += 4
		note_text += " [color=#CE93D8](+4 Spoon)[/color]"

	# Sinnoh Environmental bonuses (Ep 305 Eerie Mist & Ep 307 Hail Blizzard)
	if GameData.is_campaign_mode and GameData.campaign_submode == "ADVENTURE":
		var cur_ep = GameData.adventure_current_episode
		if cur_ep == 305 and move.type in ["DARK", "PSYCHIC", "GHOST"]:
			raw_damage += 3
			note_text += " [color=purple](+3 Mist)[/color]"
		elif cur_ep == 307 and move.type in ["WATER", "ICE"]:
			raw_damage += 3
			note_text += " [color=cyan](+3 Blizzard)[/color]"

	# Pasivas ofensivas unificadas (Huge Power, Hustle, Technician, Guts, Focus Energy, Drought, Drizzle, etc.)
	var off_res = _apply_offensive_passives(raw_damage, attacker, defender, move, att_spd, def_spd)
	raw_damage = int(off_res["dmg"])
	note_text += str(off_res["note"])
		
	# Flash Cannon bono cargado (% del siguiente ataque)
	if attacker.shield_breaker_bonus > 0 and move.effect_type != "SHIELD_BREAKER" and raw_damage > 0:
		var fc_pct = float(attacker.shield_breaker_bonus) / 100.0
		var fc_add = _scale_pct_bonus(raw_damage, fc_pct)
		raw_damage += fc_add
		note_text += " [color=yellow](+%d%% / +%d)[/color]" % [attacker.shield_breaker_bonus, fc_add]
		attacker.shield_breaker_bonus = 0

	# Bufos de daño acumulados (% entero, ignorados si el defensor tiene Unaware)
	var def_is_unaware = (defender.has_passive and defender.passive_name == "Unaware")
	if attacker.damage_buff != 0 and raw_damage > 0 and not def_is_unaware:
		var buff_pct = float(attacker.damage_buff) / 100.0
		var buff_delta = int(round(float(raw_damage) * buff_pct))
		if buff_delta == 0:
			buff_delta = 1 if attacker.damage_buff > 0 else -1
		raw_damage = max(1, raw_damage + buff_delta)
		note_text += " [color=cyan](%+d%% Buff)[/color]" % attacker.damage_buff
		if move.effect_type not in ["DMG_BOOST", "RELAXED", "GROWING", "COVER", "METAMORPHOSIS"] and attacker.damage_buff_turns > 0 and attacker.damage_buff_turns < 50:
			attacker.damage_buff_turns -= 1
			if attacker.damage_buff_turns <= 0:
				attacker.damage_buff = 0

	# Terreno y efectos de campo (omitidos si Air Lock está activo)
	if grassy_terrain_turns > 0 and not _is_air_lock_active() and move.type == "GRASS" and raw_damage > 0:
		var gt_add = _scale_pct_bonus(raw_damage, 0.25)
		raw_damage += gt_add
		note_text += " [color=green](+25%% Grass)[/color]"
	if attacker.ground_boost_turns > 0 and move.type == "GROUND" and raw_damage > 0:
		var gb_add = _scale_pct_bonus(raw_damage, 0.30)
		raw_damage += gb_add
		note_text += " [color=orange](+30%% Ground)[/color]"

	# Snowball / Rolling (uso consecutivo del mismo movimiento)
	if attacker.last_move_used == move.name:
		if move.effect_type == "ROLLING":
			raw_damage *= 2
			note_text += " [color=cyan]Rolling Momentum (x2 DMG)![/color]"
		elif move.effect_type == "SNOWBALL" and raw_damage > 0:
			var allows_partial = ("even if not used at full energy" in move.description.to_lower())
			if is_full_energy or allows_partial:
				var sb_pct = _get_snowball_pct(move)
				var sb_bonus = _scale_pct_bonus(raw_damage, sb_pct)
				raw_damage += sb_bonus
				note_text += " [color=cyan]Snowball (+%d%% / +%d DMG)![/color]" % [int(round(sb_pct * 100.0)), sb_bonus]

	# Revenge y Rage (daño recibido el turno anterior o actuar después del rival con Payback)
	if move.effect_type == "REVENGE" and raw_damage > 0:
		var is_payback = (move.name == "Payback")
		var acted_second = (att_spd < def_spd)
		if attacker.took_damage_last_turn or (is_payback and acted_second):
			var rev_pct = 0.45 if is_payback else 0.35
			var rev_bonus = _scale_pct_bonus(raw_damage, rev_pct)
			raw_damage += rev_bonus
			note_text += " [color=orange]Revenge (+%d%% / +%d DMG)![/color]" % [int(round(rev_pct * 100.0)), rev_bonus]
	elif move.effect_type == "RAGE" and attacker.took_damage_last_turn and raw_damage > 0:
		var rage_bonus = _scale_pct_bonus(raw_damage, 0.20)
		raw_damage += rage_bonus
		var rage_spd = GameData.scale_speed_delta(attacker.speed, 0.15, 4)
		attacker.temp_speed_mod = mini(attacker.speed, attacker.temp_speed_mod + rage_spd)
		note_text += " [color=orange]Outrage (+20%% / +%d DMG & +15%% / +%d SPD)![/color]" % [rage_bonus, rage_spd]

	# Aerial Ace y similares (BOOST_IF_FASTER)
	if move.effect_type == "BOOST_IF_FASTER" and move.name != "Quick Attack" and is_full_energy and att_spd > def_spd and raw_damage > 0:
		var spd_pct = 0.30 if move.name in ["Extreme Speed", "Acrobatics", "Sky Uppercut"] else 0.25
		var bonus = _scale_pct_bonus(raw_damage, spd_pct)
		raw_damage += bonus
		note_text += " [color=cyan]" + (GameData.tr_text("Speed Advantage (+%d%% / +%d DMG)!", "¡Ventaja de Velocidad (+%d%% / +%d DMG)!") % [int(round(spd_pct * 100.0)), bonus]) + "[/color]"

	# Gyro Ball (BOOST_IF_SLOWER)
	if (move.effect_type == "BOOST_IF_SLOWER" or move.name == "Gyro Ball") and is_full_energy and att_spd < def_spd and raw_damage > 0:
		var gyro_b = _scale_pct_bonus(raw_damage, 0.45)
		raw_damage += gyro_b
		note_text += " [color=cyan]" + (GameData.tr_text("Gyro Ball Momentum (+45%% / +%d DMG)!", "¡Inercia Giro Bola (+45%% / +%d DMG)!") % gyro_b) + "[/color]"

	# Brine / Execution (EXECUTE)
	if (move.effect_type == "EXECUTE" or move.name == "Brine") and is_full_energy and raw_damage > 0:
		if float(defender.current_hp) < (float(defender.max_hp) * 0.50):
			var exec_b = _scale_pct_bonus(raw_damage, 0.50)
			raw_damage += exec_b
			note_text += " [color=cyan]" + (GameData.tr_text("Brine Execution (+50%% / +%d DMG vs HP < 50%%)!", "¡Ejecución Salmuera (+50%% / +%d DMG vs HP < 50%%)!") % exec_b) + "[/color]"

	# Eruption / Water Spout (FULL_HP_POWER — calibrado seguro junto a Drought/Drizzle)
	if (move.effect_type == "FULL_HP_POWER" or move.name in ["Eruption", "Water Spout"]) and is_full_energy and raw_damage > 0:
		var hp_ratio = float(attacker.current_hp) / float(attacker.max_hp)
		if hp_ratio >= 0.80:
			var surge_b = _scale_pct_bonus(raw_damage, 0.15)
			raw_damage += surge_b
			note_text += " [color=cyan]" + (GameData.tr_text("Full HP Surge (+15%% / +%d DMG)!", "¡Poder a Plena Salud (+15%% / +%d DMG)!") % surge_b) + "[/color]"
		elif hp_ratio < 0.50:
			var exh_loss = _scale_pct_bonus(raw_damage, 0.20)
			raw_damage = max(1, raw_damage - exh_loss)
			note_text += " [color=orange]" + (GameData.tr_text("Low HP Exhaustion (-20%% / -%d DMG)!", "¡Agotamiento por Bajo HP (-20%% / -%d DMG)!") % exh_loss) + "[/color]"

	# Flail / Last Resort (DESPERATION)
	if (move.effect_type == "DESPERATION" or move.name in ["Flail", "Last Resort"]) and raw_damage > 0:
		var is_last_resort = (move.name == "Last Resort")
		var hp_thresh = 0.35 if is_last_resort else 0.50
		if float(attacker.current_hp) < (float(attacker.max_hp) * hp_thresh):
			var desp_pct = 0.35 if is_last_resort else 0.50
			var bonus_dmg = _scale_pct_bonus(raw_damage, desp_pct)
			raw_damage += bonus_dmg
			note_text += " [color=orange]" + (GameData.tr_text("Desperation (+%d%% / +%d DMG)!", "¡Desesperación (+%d%% / +%d DMG)!") % [int(round(desp_pct * 100.0)), bonus_dmg]) + "[/color]"

	# Sinergias con estados negativos del rival
	if move.effect_type == "BLAZE" and defender.burn_turns > 0 and raw_damage > 0:
		var blaze_pct = 0.35 if move.name == "Heat Wave" else 0.45
		var blaze_bonus = _scale_pct_bonus(raw_damage, blaze_pct)
		raw_damage += blaze_bonus
		note_text += " [color=orange]" + (GameData.tr_text("Blaze vs Burn (+%d%% / +%d DMG)!", "¡Llamarada vs Quemadura (+%d%% / +%d DMG)!") % [int(round(blaze_pct * 100.0)), blaze_bonus]) + "[/color]"
	if move.effect_type == "BOOST_IF_PARALYZED" and defender.is_paralyzed and raw_damage > 0:
		var par_b = _scale_pct_bonus(raw_damage, 0.35)
		raw_damage += par_b
		note_text += " [color=yellow]" + (GameData.tr_text("Bonus vs Paralyzed (+35%% / +%d DMG)!", "¡Bono vs Paralizado (+35%% / +%d DMG)!") % par_b) + "[/color]"
	if move.effect_type == "OVERCHARGE" and defender.is_paralyzed and raw_damage > 0:
		var ov_b = _scale_pct_bonus(raw_damage, 0.40)
		raw_damage += ov_b
		note_text += " [color=yellow]" + (GameData.tr_text("Overcharge (+40%% / +%d DMG vs Paralyzed)!", "¡Sobrecarga (+40%% / +%d DMG vs Paralizado)!") % ov_b) + "[/color]"
	if move.effect_type == "DOUBLE_DMG" and "extra energy" in move.description.to_lower():
		if boosted:
			raw_damage *= 2
			note_text += " [color=orange]" + GameData.tr_text("Boosted Tantrum (x2 DMG)!", "¡Berrinche Potenciado (x2 DMG)!") + "[/color]"
	elif defender.is_poisoned:
		if move.effect_type in ["DOUBLE_DMG", "SHOCK"]:
			raw_damage *= 2
			note_text += " [color=purple]" + GameData.tr_text("Poison Synergy (x2 DMG)!", "¡Sinergia Veneno (x2 DMG)!") + "[/color]"
		elif move.effect_type == "DROWN" and raw_damage > 0:
			var dr_b = _scale_pct_bonus(raw_damage, 0.45)
			raw_damage += dr_b
			note_text += " [color=purple]" + (GameData.tr_text("Drown vs Poison (+45%% / +%d DMG)!", "¡Ahogo vs Veneno (+45%% / +%d DMG)!") % dr_b) + "[/color]"
	if move.effect_type == "BOOST_CONFUSED" and defender.is_confused and raw_damage > 0:
		var conf_pct = 0.35 if move.name == "High Confusion" else 0.45
		var conf_bonus = _scale_pct_bonus(raw_damage, conf_pct)
		raw_damage += conf_bonus
		note_text += " [color=magenta]Bonus vs Confused (+%d%% / +%d DMG)![/color]" % [int(round(conf_pct * 100.0)), conf_bonus]
	if defender.is_asleep_turns > 0 and move.name == "Dream Eater" and raw_damage > 0:
		var de_b = _scale_pct_bonus(raw_damage, 0.25)
		raw_damage += de_b
		note_text += " [color=purple]Dream Eater vs Asleep (+25%% / +%d DMG)![/color]" % de_b

	# Bono de daño por tipo objetivo (BOOST_DMG_TYPE)
	if move.effect_type == "BOOST_DMG_TYPE" and is_full_energy and raw_damage > 0:
		var type_pct = _get_boost_dmg_type_pct(move, defender)
		if type_pct > 0.0:
			var type_b = _scale_pct_bonus(raw_damage, type_pct)
			raw_damage += type_b
			note_text += " [color=orange]Type Bonus (+%d%% / +%d DMG)![/color]" % [int(round(type_pct * 100.0)), type_b]

	# Weather Ball (WEATHER_BALL)
	if (move.effect_type == "WEATHER_BALL" or move.name == "Weather Ball") and is_full_energy and raw_damage > 0:
		if sandstorm_turns > 0:
			var wb_b = _scale_pct_bonus(raw_damage, 0.45)
			raw_damage += wb_b
			attack_type = "ROCK"
			note_text += " [color=orange]Sandstorm Weather Ball (+45%% / +%d DMG & Rock)![/color]" % wb_b
		elif grassy_terrain_turns > 0:
			var wb_b = _scale_pct_bonus(raw_damage, 0.45)
			raw_damage += wb_b
			attack_type = "GRASS"
			note_text += " [color=green]Grassy Terrain Weather Ball (+45%% / +%d DMG & Grass)![/color]" % wb_b

	# Earthquake extra vs Dig
	if defender.is_digging and move.name == "Earthquake":
		raw_damage *= 2
		defender.is_digging = false
		defender.charging_move = ""

	# Golpe Crítico (CRITICAL + Super Luck + Sniper)
	var crit_chance: float = 0.0
	if move.effect_type == "CRITICAL":
		crit_chance = 0.35 if ("35%" in move.description or move.name in ["Crabhammer", "Psycho Cut", "Blaze Kick", "Spacial Rend", "Aeroblast", "Stone Edge", "Leaf Blade"]) else 0.25
	if attacker.has_passive and attacker.passive_name == "Super Luck":
		crit_chance += 0.25
	elif attacker.has_passive and attacker.passive_name == "Sniper":
		crit_chance += 0.10
	if crit_chance > 0.0 and raw_damage > 0 and randf() < min(0.85, crit_chance):
		var crit_mult = 1.00 if (attacker.has_passive and attacker.passive_name == "Sniper") else 0.50
		var crit_b = max(1, int(round(float(raw_damage) * crit_mult)))
		raw_damage += crit_b
		single_hit_crit = true
		note_text += " [color=yellow]" + ("CRIT x2!" if crit_mult >= 1.0 else "CRIT!") + "[/color]"

	# Tirada de dado de Pichu Shock (Thunder Shock)
	if ("is_pichu_shock" in move and move.is_pichu_shock):
		if is_full_energy:
			var dice_roll = randi_range(1, 6)
			note_text += " [color=yellow](🎲 Die: %d)[/color]" % dice_roll
			if dice_roll == 1:
				attacker.current_hp = max(0, attacker.current_hp - 1)
				attacker.current_energy = min(attacker.max_energy, attacker.current_energy + 1)
				raw_damage = 0
				note_text += " [color=red]Pichu recoils 1 HP, recharges 1⚡, and deals 0 DMG![/color]"
				play_damage_hit(attacker_visual, "ELECTRIC", 1)
				spawn_floating_combat_number(attacker_visual, -1, false)
		else:
			note_text += " [color=gray](Partial Energy: no recoil/recharge)[/color]"

	# Rompe-escudos antes del cálculo de mitigación (Earthquake / Shadow Ball / Shadow Punch)
	if move.effect_type == "SHIELD_BREAKER" and is_full_energy and not effect_annulled:
		if "shatter" in move.description.to_lower() or "shield" in move.description.to_lower():
			if defender.shield_reduction > 0 or defender.wall_hp > 0:
				defender.shield_reduction = 0
				defender.shield_turns = 0
				defender.wall_hp = 0
				note_text += " [color=orange]Shattered foe's Shield![/color]"

	# 9. Debilidades y Resistencias
	var final_damage: int = 0
	if raw_damage > 0:
		final_damage = raw_damage
		
		var is_super_eff_hit: bool = false
		# Dragon Fang (Colmillo Dragón): Si es un Dragón siempre hace DMG con ventaja de tipo
		var has_dragon_fang = (attacker.held_item == "dragon_fang" and GameData.is_pokemon_dragon(attacker))
		if has_dragon_fang:
			final_damage = int(round(float(final_damage) * WEAKNESS_MULTIPLIER))
			is_super_eff_hit = true
			note_text += " [color=yellow](x2 Dragon Fang)[/color]"
		# Daño Verdadero Fijo (Sonic Boom, Night Shade)
		elif move.effect_type == "FIXED_DMG" or move.name in ["Sonic Boom", "Night Shade"]:
			note_text += " [color=cyan](True DMG)[/color]"
		# Movimientos Adaptativos / Punto Débil (WEAK_SPOT / ADAPT)
		elif move.effect_type in ["WEAK_SPOT", "ADAPT"]:
			final_damage = int(round(float(final_damage) * WEAKNESS_MULTIPLIER))
			is_super_eff_hit = true
			note_text += " [color=yellow](x2!)[/color]"
		# Movimientos de doble o triple tipo
		elif move.effect_type in ["DOUBLE_TYPE", "TRIPLE_TYPE"]:
			var combo_types = ["WATER", "FIRE", "ELECTRIC"] if move.effect_type == "TRIPLE_TYPE" else (["FIGHTING", "PSYCHIC"] if move.name == "Aura Sphere" else ["FIGHTING", "WATER"])
			var hit_weak = false
			var all_res = true
			for ct in combo_types:
				if GameData.types_match(defender.weakness, ct):
					hit_weak = true
				if not GameData.is_attack_resisted(defender.type, defender.resistant, ct):
					all_res = false
			if hit_weak:
				final_damage = int(round(float(final_damage) * WEAKNESS_MULTIPLIER))
				is_super_eff_hit = true
				note_text += " [color=yellow](x2!)[/color]"
			elif all_res:
				final_damage = max(MIN_DAMAGE_AFTER_RESIST, int(round(float(final_damage) * RESISTANCE_MULTIPLIER)))
				note_text += " [color=gray](x0.5)[/color]"
		# Tipo estándar
		elif GameData.types_match(defender.weakness, attack_type):
			final_damage = int(round(float(final_damage) * WEAKNESS_MULTIPLIER))
			is_super_eff_hit = true
			note_text += " [color=yellow](x2!)[/color]"
			if defender.has_passive and defender.passive_name == "Protect":
				defender.weakness = "NONE"
				note_text += " [color=cyan](Protect!)[/color]"
		elif GameData.is_attack_resisted(defender.type, defender.resistant, attack_type):
			final_damage = max(MIN_DAMAGE_AFTER_RESIST, int(round(float(final_damage) * RESISTANCE_MULTIPLIER)))
			note_text += " [color=gray](x0.5)[/color]"

		# 10. Reducciones y Pasivas defensivas (omitidas si es daño verdadero fijo)
		if move.effect_type != "FIXED_DMG" and not (move.name in ["Sonic Boom", "Night Shade"]):
			var def_res = _apply_defensive_passives(final_damage, attacker, defender, move, attack_type, is_super_eff_hit)
			final_damage = int(def_res["dmg"])
			note_text += str(def_res["note"])
			if defender.has_passive and defender.passive_name == "Color Change":
				defender.set("color_change_guard", false)
				
			# Escudo / Velo / Bloqueo (% entero de mitigación)
			if defender.shield_reduction > 0:
				var sh_pct = clampf(float(defender.shield_reduction) / 100.0, 0.05, 0.60)
				var sh_blocked = max(1, int(round(float(final_damage) * sh_pct)))
				final_damage = max(0, final_damage - sh_blocked)
				note_text += " [color=blue](Shield -%d%% / -%d)[/color]" % [defender.shield_reduction, sh_blocked]
				if defender.shield_turns == -1:
					defender.shield_reduction = 0
					defender.shield_turns = 0
				
			# Light Screen (Wall)
			if defender.wall_hp > 0:
				if final_damage <= defender.wall_hp:
					defender.wall_hp -= final_damage
					note_text += " [color=cyan](Wall -%d)[/color]" % final_damage
					final_damage = 0
				else:
					final_damage -= defender.wall_hp
					defender.wall_hp = 0
					var wall_counter = max(10, int(round(float(defender.max_hp) * 0.15)))
					attacker.current_hp = max(0, attacker.current_hp - wall_counter)
					note_text += " [color=cyan](Wall Counter -%d!)[/color]" % wall_counter
					spawn_floating_combat_number(attacker_visual, -wall_counter, false)
					play_damage_hit(attacker_visual, "PSYCHIC", wall_counter)

	# 11. Aplicar daño y secuelas
	var defender_prev_hp: int = defender.current_hp
	if (move.effect_type == "FALSE_SWIPE" or move.name == "False Swipe") and final_damage >= defender_prev_hp:
		defender.current_hp = 1
		effective_damage = max(0, defender_prev_hp - 1)
		note_text += " [color=yellow]False Swipe spared foe with 1 HP![/color]"
		if GameData.is_campaign_mode and defender_prev_hp <= 5:
			GameData.add_active_campaign_gold(2)
			note_text += " [color=gold](+2 G restraint bonus!)[/color]"
	elif defender.has_passive and defender.passive_name == "Sturdy" and defender_prev_hp == defender.max_hp and final_damage >= defender_prev_hp:
		defender.current_hp = 1
		effective_damage = max(0, defender_prev_hp - 1)
		note_text += " [color=yellow]%s's Sturdy endured the lethal blow with 1 HP![/color]" % defender.name
		spawn_floating_combat_text(defender_visual, "Sturdy!", Color("#facc15"))
	else:
		defender.current_hp = max(0, defender.current_hp - final_damage)
		effective_damage = max(0, defender_prev_hp - defender.current_hp)
	defender.took_damage_last_turn = (final_damage > 0)
	if defender.name == "Crystal Onix" or defender.id == GameData.CRYSTAL_ONIX_ID:
		if final_damage > 0:
			register_boss_damage(final_damage)
		# Crystal Onix es invencible: su salud no se agota, solo se mina daño
		defender.current_hp = defender.max_hp

	if (move.name == "Crystal Blast" or move.effect_type == "BENCH_DAMAGE") and final_damage > 0:
		var target_bench = get_benched_player_indices() if attacker == get_active_enemy() else get_benched_enemy_indices()
		var target_team = player_team if attacker == get_active_enemy() else enemy_team
		var splash_dmg = max(6, int(round(float(final_damage) * 0.25)))
		var splash_names: Array[String] = []
		for b_idx in target_bench:
			if b_idx < target_team.size() and target_team[b_idx].current_hp > 0:
				target_team[b_idx].current_hp = max(0, target_team[b_idx].current_hp - splash_dmg)
				splash_names.append(target_team[b_idx].name)
		if not splash_names.is_empty():
			note_text += " [color=cyan]%s splashed the bench (-%d DMG to %s)![/color]" % [move.name, splash_dmg, ", ".join(splash_names)]
	
	# Descongelación por daño de Fuego (+1 ronda de inmunidad)
	if defender.is_frozen and (move.type == "FIRE" or move.effect_type == "BURN" or (boosted and ("boost_applies_burn" in move and move.boost_applies_burn))):
		defender.is_frozen = false
		defender.frozen_turns = 0
		defender.immune_freeze_rounds = 1
		note_text += " [color=orange]" + (GameData.tr_text("Fire thawed %s out of freeze!", "¡El fuego descongeló a %s!") % defender.name) + "[/color]"
	
	# Conversion (Porygon) & Color Change (Kecleon)
	if defender.has_passive and defender.passive_name in ["Conversion", "Color Change"] and final_damage > 0:
		defender.type = move.type
		defender.weakness = GameData.get_default_weakness_for_type(defender.type)
		defender.resistant = GameData.get_default_resistance_for_type(defender.type)
		if defender.passive_name == "Color Change":
			defender.set("color_change_guard", true)
		note_text += " [color=cyan](%s → %s)[/color]" % [defender.passive_name, defender.type]

	# Contact Passives (Flame Body, Poison Point, Static) — respect 1 Major Status, elemental immunity & post-expiry immunity
	if final_damage > 0 and defender.current_hp > 0 and defender.has_passive and attacker.current_hp > 0:
		var dpn_c = defender.passive_name
		if dpn_c == "Flame Body" and not attacker.has_major_status() and attacker.immune_burn_rounds <= 0 and not attacker.is_type_immune_to_status("BURN") and randf() < 0.30:
			attacker.burn_turns = 3
			attacker.burn_dmg = max(3, int(round(float(attacker.max_hp) * 0.06)))
			note_text += " [color=orange](Flame Body: +🔥)[/color]"
			var att_ov = player_status_overlay if attacker == get_active_player() else enemy_status_overlay
			if att_ov: att_ov.trigger_burn_effect()
		elif dpn_c == "Poison Point" and not attacker.has_major_status() and attacker.immune_poison_rounds <= 0 and not attacker.is_type_immune_to_status("POISON") and randf() < 0.30:
			attacker.is_poisoned = true
			attacker.poison_turns = 4
			attacker.toxic_counter = 0
			note_text += " [color=purple](Poison Point: +☠️)[/color]"
			var att_ov = player_status_overlay if attacker == get_active_player() else enemy_status_overlay
			if att_ov: att_ov.trigger_poison_effect()
		elif dpn_c == "Static" and not attacker.has_major_status() and attacker.immune_paralyze_rounds <= 0 and not attacker.is_type_immune_to_status("PARALYZE") and randf() < 0.30:
			attacker.is_paralyzed = true
			attacker.paralyze_turns = 3
			note_text += " [color=yellow](Static: +⚡)[/color]"
			var att_ov = player_status_overlay if attacker == get_active_player() else enemy_status_overlay
			if att_ov: att_ov.trigger_paralyze_effect(1.0)

	# Truant (Slaking): rests next turn after attacking
	if attacker.has_passive and attacker.passive_name == "Truant" and final_damage > 0:
		attacker.rest_next_turn = true

	# Drenaje de Vida (LIFE_DRAIN)
	if move.effect_type == "LIFE_DRAIN" and is_full_energy and final_damage > 0:
		var drain_ratio = 0.30
		# Se calcula sobre el daño base/normal recibido para evitar que la debilidad elemental (x2) infle la curación al doble
		var heal_base = min(raw_damage, final_damage)
		# Límite máximo de curación por golpe (cap al 20% del HP máximo del usuario, mín 6)
		var max_heal_cap = max(6, int(round(float(attacker.max_hp) * 0.20)))
		var heal_amount = clamp(int(round(float(heal_base) * drain_ratio)), 1, max_heal_cap)
		attacker.current_hp = min(attacker.max_hp, attacker.current_hp + heal_amount)
		note_text += " [color=green]" + (GameData.tr_text("Drained health and recovered +%d HP! (30%% heal)", "¡Drenó salud y recuperó +%d HP! (30%% curación)") % heal_amount) + "[/color]"
		spawn_floating_combat_number(attacker_visual, heal_amount, true)
		GameData.play_combat_sfx("heal")
		if attacker == get_active_player() and GameData.is_campaign_mode:
			GameData.add_daily_mission_progress("heal_hp", 1)

	# Recoil (Double-Edge, Take Down, Flare Blitz, Wood Hammer, Submission)
	if move.effect_type == "RECOIL" and final_damage > 0:
		var avoid_recoil = false
		var recoil_pct = 0.25
		if attacker.has_passive and attacker.passive_name == "Rock Head":
			avoid_recoil = true
			note_text += " [color=cyan]%s's Rock Head absorbed all recoil damage![/color]" % attacker.name
		elif move.name == "Flare Blitz":
			recoil_pct = 0.30
			avoid_recoil = (defender.burn_turns > 0)
		if not avoid_recoil:
			var rec_dmg = max(1, int(round(final_damage * recoil_pct)))
			attacker.current_hp = max(0, attacker.current_hp - rec_dmg)
			var rec_tag = GameData.tr_text("30% recoil", "30% retroceso") if recoil_pct == 0.30 else GameData.tr_text("25% recoil", "25% retroceso")
			note_text += " [color=red]" + (GameData.tr_text("Recoil: takes %d DMG! (%s)", "¡Retroceso: recibe %d DMG! (%s)") % [rec_dmg, rec_tag]) + "[/color]"
			spawn_floating_combat_number(attacker_visual, -rec_dmg, false)

	# Doble Golpe (DOUBLE_HIT / EXTRA_HIT)
	if move.effect_type in ["DOUBLE_HIT", "EXTRA_HIT"] and is_full_energy and not effect_annulled and final_damage > 0:
		var hit_chance = 0.35 if move.effect_type == "EXTRA_HIT" else 0.50
		if randf() < hit_chance:
			var second_hit_hp_before: int = defender.current_hp
			defender.current_hp = max(0, defender.current_hp - final_damage)
			effective_damage += max(0, second_hit_hp_before - defender.current_hp)
			note_text += " [color=yellow]Double Hit struck a 2nd time for %d DMG![/color]" % final_damage
			multi_hit_events = [
				{"dmg": final_damage, "is_crit": single_hit_crit},
				{"dmg": final_damage, "is_crit": false}
			]

	# Pay Day (EARNINGS)
	if move.effect_type == "EARNINGS" and GameData.is_campaign_mode and not attacker.payday_used:
		attacker.payday_used = true
		GameData.add_active_campaign_gold(3)
		note_text += " [color=gold]Pay Day earned +3 G![/color]"

	# Flash Cannon (SHIELD_BREAKER con carga +25% para siguiente movimiento)
	if move.effect_type == "SHIELD_BREAKER" and final_damage > 0 and is_full_energy and "next move" in move.description.to_lower():
		attacker.shield_breaker_bonus = 25
		note_text += " [color=yellow]Flash Cannon charged +25%% DMG for next attack![/color]"

	# Hurto de Energía (STEAL_ENERGY e.g. Covet / Thief)
	if (move.effect_type == "STEAL_ENERGY" or move.name in ["Covet", "Thief"]) and not effect_annulled and is_full_energy:
		var stolen = min(1, defender.current_energy)
		if stolen > 0:
			defender.current_energy = max(0, defender.current_energy - stolen)
			attacker.current_energy = min(attacker.max_energy, attacker.current_energy + stolen)
			note_text += " [color=cyan]Stole 1 Energy⚡ from %s![/color]" % defender.name
		else:
			note_text += " [color=gray](Foe had no energy to steal)[/color]"

	# Forzar Cambio a Banca (FORCE_SWITCH e.g. Dragon Tail)
	if (move.effect_type == "FORCE_SWITCH" or move.name == "Dragon Tail") and final_damage > 0 and not effect_annulled and is_full_energy:
		var is_foe_enemy = (defender == get_active_enemy())
		var benched_indices = get_benched_enemy_indices() if is_foe_enemy else get_benched_player_indices()
		var target_team = enemy_team if is_foe_enemy else player_team
		var valid_candidates: Array[int] = []
		for b_idx in benched_indices:
			if b_idx < target_team.size() and target_team[b_idx].current_hp > 0:
				valid_candidates.append(b_idx)
		if not valid_candidates.is_empty():
			var swap_idx = valid_candidates.pick_random()
			note_text += " [color=orange]Dragon Tail forced %s to switch to %s![/color]" % [defender.name, target_team[swap_idx].name]
			if is_foe_enemy:
				enemy_do_switch(swap_idx)
			else:
				var slot_idx = benched_indices.find(swap_idx)
				if slot_idx != -1:
					_on_switch_pressed(slot_idx)

	# 12. Aplicación de Estados y Efectos Secundarios (si no fue anulado por Amnesia y con energía completa)
	if not effect_annulled and is_full_energy:
		var desc_l = move.description.to_lower()
		var def_magic_bounce = (defender.has_passive and defender.passive_name == "Magic Bounce")
		# Quemadura (Estado Principal — 3 turnos, Fuego inmune, 1 ronda inmune al vencer)
		var should_burn = false
		if move.effect_type == "BURN" or move.name == "Inferno":
			should_burn = _roll_status_proc(move, attacker)
		if should_burn:
			if def_magic_bounce:
				if not attacker.has_major_status() and attacker.immune_burn_rounds <= 0 and not attacker.is_type_immune_to_status("BURN"):
					attacker.burn_turns = 3
					attacker.burn_dmg = max(3, int(round(float(attacker.max_hp) * 0.06)))
				note_text += " [color=magenta](Magic Bounce: 🔥!)[/color]"
			elif defender.is_type_immune_to_status("BURN"):
				note_text += " [color=gray](%s)[/color]" % GameData.tr_text("FIRE Immune", "FUEGO Inmune")
				spawn_floating_combat_text(defender_visual, GameData.tr_text("Immune!", "¡Inmune!"), Color("#94a3b8"))
			elif defender.immune_burn_rounds > 0:
				spawn_floating_combat_text(defender_visual, GameData.tr_text("Burn Immune!", "¡Inmune 🔥!"), Color("#94a3b8"))
			elif defender.burn_turns > 0:
				spawn_floating_combat_text(defender_visual, "Already Burned!", Color("#f97316"))
			elif defender.has_major_status():
				spawn_floating_combat_text(defender_visual, GameData.tr_text("Already Statused!", "¡Ya tiene estado!"), Color("#94a3b8"))
			else:
				defender.burn_turns = 3
				var is_heavy_burn = ("10%" in move.description or "3 DMG" in move.description or "2 DMG" in move.description or move.name in ["Inferno", "Burn Up", "Fire Fang", "Fire Blast", "Sacred Fire", "Flamethrower"])
				var burn_pct = 0.08 if is_heavy_burn else 0.06
				defender.burn_dmg = max(3, int(round(float(defender.max_hp) * burn_pct)))
				note_text += " [color=orange]+🔥" + GameData.tr_text("Burn", "Quemado") + " (-%d/rd)[/color]" % defender.burn_dmg
				var def_overlay = player_status_overlay if defender == get_active_player() else enemy_status_overlay
				if def_overlay:
					def_overlay.trigger_burn_effect()
				if defender.has_passive and defender.passive_name == "Synchronize" and not attacker.has_major_status() and attacker.immune_burn_rounds <= 0 and not attacker.is_type_immune_to_status("BURN"):
					attacker.burn_turns = 3
					attacker.burn_dmg = max(3, int(round(float(attacker.max_hp) * burn_pct)))
					note_text += " [color=magenta](Sync 🔥)[/color]"
					var att_overlay = player_status_overlay if attacker == get_active_player() else enemy_status_overlay
					if att_overlay:
						att_overlay.trigger_burn_effect()
			
		# Envenenamiento (Estado Principal — 4 rondas, Veneno/Acero inmunes, 1 ronda inmune al vencer)
		var wants_poison := false
		if move.effect_type == "POISON" and _roll_status_proc(move, attacker):
			wants_poison = true
		elif (("causes_poison" in move and move.causes_poison) or move.effect_type == "POISON_IF_FASTER") and att_spd > def_spd:
			wants_poison = true
		if wants_poison:
			if def_magic_bounce:
				if not attacker.has_major_status() and attacker.immune_poison_rounds <= 0 and not attacker.is_type_immune_to_status("POISON"):
					attacker.is_poisoned = true
					attacker.poison_turns = 4
					attacker.toxic_counter = 0
				note_text += " [color=magenta](Magic Bounce: ☠️!)[/color]"
			elif defender.is_type_immune_to_status("POISON"):
				note_text += " [color=gray](%s)[/color]" % GameData.tr_text("%s Immune" % defender.type, "%s Inmune" % defender.type)
				spawn_floating_combat_text(defender_visual, GameData.tr_text("Immune!", "¡Inmune!"), Color("#94a3b8"))
			elif defender.immune_poison_rounds > 0:
				spawn_floating_combat_text(defender_visual, GameData.tr_text("Poison Immune!", "¡Inmune ☠️!"), Color("#94a3b8"))
			elif defender.is_poisoned:
				spawn_floating_combat_text(defender_visual, "Already Poisoned!", Color("#a855f7"))
			elif defender.has_major_status():
				spawn_floating_combat_text(defender_visual, GameData.tr_text("Already Statused!", "¡Ya tiene estado!"), Color("#94a3b8"))
			else:
				defender.is_poisoned = true
				defender.poison_turns = 4
				defender.toxic_counter = 0
				note_text += " [color=purple]+☠️" + GameData.tr_text("Poison", "Veneno") + "[/color]"
				var def_overlay = player_status_overlay if defender == get_active_player() else enemy_status_overlay
				if def_overlay:
					def_overlay.trigger_poison_effect()
				if defender.has_passive and defender.passive_name == "Synchronize" and not attacker.has_major_status() and attacker.immune_poison_rounds <= 0 and not attacker.is_type_immune_to_status("POISON"):
					attacker.is_poisoned = true
					attacker.poison_turns = 4
					attacker.toxic_counter = 0
					note_text += " [color=magenta](Sync ☠️)[/color]"
					var att_overlay = player_status_overlay if attacker == get_active_player() else enemy_status_overlay
					if att_overlay:
						att_overlay.trigger_poison_effect()
				
		# Toxic (ENVENOM — envenena gravemente 6%->10%->14% HP/rd por 4 rondas; Veneno/Acero inmunes)
		if move.effect_type == "ENVENOM":
			if defender.is_type_immune_to_status("POISON"):
				note_text += " [color=gray](%s)[/color]" % GameData.tr_text("%s Immune" % defender.type, "%s Inmune" % defender.type)
				spawn_floating_combat_text(defender_visual, GameData.tr_text("Immune!", "¡Inmune!"), Color("#94a3b8"))
			elif defender.immune_poison_rounds > 0 and not defender.is_poisoned:
				spawn_floating_combat_text(defender_visual, GameData.tr_text("Poison Immune!", "¡Inmune ☠️!"), Color("#94a3b8"))
			elif defender.toxic_envenomed:
				spawn_floating_combat_text(defender_visual, "Already Envenomed!", Color("#9333ea"))
			elif defender.has_major_status() and not defender.is_poisoned:
				spawn_floating_combat_text(defender_visual, GameData.tr_text("Already Statused!", "¡Ya tiene estado!"), Color("#94a3b8"))
			else:
				defender.is_poisoned = true
				defender.toxic_envenomed = true
				defender.poison_turns = 4
				defender.toxic_counter = 0
				note_text += " [color=purple]+☠️" + GameData.tr_text("Toxic", "Tóxico") + "[/color]"
				
		# Congelación (Estado Principal — máx 2 turnos o 25%/turno o golpe Fuego; Hielo inmune; 1 ronda inmune al descongelar)
		if move.effect_type == "FREEZE" and _roll_status_proc(move, attacker):
			if defender.is_type_immune_to_status("FREEZE"):
				note_text += " [color=gray](%s)[/color]" % GameData.tr_text("ICE Immune", "HIELO Inmune")
				spawn_floating_combat_text(defender_visual, GameData.tr_text("Immune!", "¡Inmune!"), Color("#94a3b8"))
			elif defender.immune_freeze_rounds > 0:
				spawn_floating_combat_text(defender_visual, GameData.tr_text("Freeze Immune!", "¡Inmune ❄️!"), Color("#94a3b8"))
			elif defender.is_frozen or defender.frozen_turns > 0:
				spawn_floating_combat_text(defender_visual, "Already Frozen!", Color("#38bdf8"))
			elif defender.has_major_status():
				spawn_floating_combat_text(defender_visual, GameData.tr_text("Already Statused!", "¡Ya tiene estado!"), Color("#94a3b8"))
			else:
				defender.is_frozen = true
				defender.frozen_turns = 0
				note_text += " [color=cyan]+❄️" + GameData.tr_text("Frozen", "Congelado") + "[/color]"
			
		# Sueño (Estado Principal — 2 turnos, 1 con Early Bird; Insomnia/Vital Spirit inmunes; 1 ronda inmune al despertar)
		if move.effect_type == "SLEEP":
			if def_magic_bounce:
				if not attacker.has_major_status() and attacker.immune_sleep_rounds <= 0 and not (attacker.has_passive and attacker.passive_name in ["Insomnia", "Vital Spirit"]):
					attacker.is_asleep_turns = 1 if (attacker.has_passive and attacker.passive_name == "Early Bird") else 2
				note_text += " [color=magenta](Magic Bounce: 💤!)[/color]"
			elif defender.has_passive and defender.passive_name in ["Insomnia", "Vital Spirit"]:
				note_text += " [color=gray](%s)[/color]" % defender.passive_name
				spawn_floating_combat_text(defender_visual, defender.passive_name + "!", Color("#94a3b8"))
			elif defender.immune_sleep_rounds > 0:
				spawn_floating_combat_text(defender_visual, "Sleep Immune!", Color("#94a3b8"))
			elif defender.is_asleep_turns > 0:
				spawn_floating_combat_text(defender_visual, "Already Asleep!", Color("#818cf8"))
			elif defender.has_major_status():
				spawn_floating_combat_text(defender_visual, GameData.tr_text("Already Statused!", "¡Ya tiene estado!"), Color("#94a3b8"))
			else:
				defender.is_asleep_turns = 1 if (defender.has_passive and defender.passive_name == "Early Bird") else 2
				note_text += " [color=lightblue]+💤" + GameData.tr_text("Sleep", "Dormido") + "[/color]"
			
		# Parálisis (Estado Principal — 3 turnos, Eléctrico inmune, 1 ronda inmune al vencer)
		if (move.effect_type in ["PARALYZE", "THUNDER", "BOUNCE"] or move.name in ["Thunder", "Bounce"]) and _roll_status_proc(move, attacker):
			if def_magic_bounce:
				if not attacker.has_major_status() and attacker.immune_paralyze_rounds <= 0 and not attacker.is_type_immune_to_status("PARALYZE"):
					attacker.is_paralyzed = true
					attacker.paralyze_turns = 3
				note_text += " [color=magenta](Magic Bounce: ⚡!)[/color]"
			elif defender.is_type_immune_to_status("PARALYZE"):
				note_text += " [color=gray](%s)[/color]" % GameData.tr_text("ELECTRIC Immune", "ELÉCTRICO Inmune")
				spawn_floating_combat_text(defender_visual, GameData.tr_text("Immune!", "¡Inmune!"), Color("#94a3b8"))
			elif defender.immune_paralyze_rounds > 0:
				spawn_floating_combat_text(defender_visual, "Paralyze Immune!", Color("#94a3b8"))
			elif defender.is_paralyzed or defender.paralyze_turns > 0:
				spawn_floating_combat_text(defender_visual, "Already Paralyzed!", Color("#facc15"))
			elif defender.has_major_status():
				spawn_floating_combat_text(defender_visual, GameData.tr_text("Already Statused!", "¡Ya tiene estado!"), Color("#94a3b8"))
			else:
				defender.is_paralyzed = true
				defender.paralyze_turns = 3
				note_text += " [color=yellow]+⚡" + GameData.tr_text("Paralyzed", "Paralizado") + "[/color]"
				if defender.has_passive and defender.passive_name == "Synchronize" and not attacker.has_major_status() and attacker.immune_paralyze_rounds <= 0 and not attacker.is_type_immune_to_status("PARALYZE"):
					attacker.is_paralyzed = true
					attacker.paralyze_turns = 3
					note_text += " [color=magenta](Sync ⚡)[/color]"
			
		# Confusión (Estado Volátil — máx 3 turnos, 1 ronda inmune al salir; Own Tempo/Oblivious inmunes)
		if move.effect_type == "CONFUSION" and _roll_status_proc(move, attacker):
			if def_magic_bounce:
				if not attacker.is_confused and attacker.immune_confusion_rounds <= 0 and not (attacker.has_passive and attacker.passive_name in ["Own Tempo", "Oblivious"]):
					attacker.is_confused = true
					attacker.confused_turns = 0
				note_text += " [color=magenta](Magic Bounce: 🌀!)[/color]"
			elif defender.has_passive and defender.passive_name in ["Own Tempo", "Oblivious"]:
				note_text += " [color=gray](%s)[/color]" % defender.passive_name
				spawn_floating_combat_text(defender_visual, defender.passive_name + "!", Color("#94a3b8"))
			elif defender.immune_confusion_rounds > 0:
				spawn_floating_combat_text(defender_visual, GameData.tr_text("Confusion Immune!", "¡Inmune 🌀!"), Color("#94a3b8"))
			elif defender.is_confused or defender.confused_turns > 0:
				spawn_floating_combat_text(defender_visual, "Already Confused!", Color("#e879f9"))
			else:
				defender.is_confused = true
				defender.confused_turns = 0
				note_text += " [color=magenta]+🌀" + GameData.tr_text("Confused", "Confuso") + "[/color]"
				if defender.has_passive and defender.passive_name == "Synchronize" and not attacker.is_confused and attacker.immune_confusion_rounds <= 0 and not (attacker.has_passive and attacker.passive_name in ["Own Tempo", "Oblivious"]):
					attacker.is_confused = true
					attacker.confused_turns = 0
					note_text += " [color=magenta](Sync 🌀)[/color]"
			
		# Constricción (Estado Volátil — 8% HP en Sand Tomb / 7% en Wrap, mín 4 HP, por 2 rondas)
		if move.effect_type == "CONSTRICT":
			if defender.constricted_turns > 0:
				spawn_floating_combat_text(defender_visual, "Already Trapped!", Color("#fb923c"))
			else:
				var c_pct = 0.08 if move.name == "Sand Tomb" else 0.07
				defender.is_constricted_dmg = max(4, int(round(float(defender.max_hp) * c_pct)))
				defender.constricted_turns = 2
				note_text += " [color=orange]+🪢" + GameData.tr_text("Trapped", "Atrapado") + "[/color]"
			
		# Drenadoras (Estado Volátil — Planta inmune, 8% HP/turno por 3 turnos)
		if move.effect_type == "SEEDED":
			if defender.is_type_immune_to_status("SEEDED"):
				note_text += " [color=gray](%s)[/color]" % GameData.tr_text("GRASS Immune", "PLANTA Inmune")
				spawn_floating_combat_text(defender_visual, GameData.tr_text("Immune!", "¡Inmune!"), Color("#94a3b8"))
			elif defender.is_seeded_turns > 0:
				spawn_floating_combat_text(defender_visual, "Already Seeded!", Color("#4ade80"))
			else:
				defender.is_seeded_turns = 3
				note_text += " [color=green]+🌱Leech Seed[/color]"
			
		# Flinch (FLINCH)
		if move.effect_type == "FLINCH" and _roll_status_proc(move, attacker):
			if defender.has_passive and defender.passive_name in ["Inner Focus", "Oblivious"]:
				note_text += " [color=cyan](%s)[/color]" % defender.passive_name
				spawn_floating_combat_text(defender_visual, defender.passive_name + "!", Color("#38bdf8"))
			elif not defender.was_flinched_last_round:
				defender.is_flinched = true
				defender.flinched_this_round = true
				note_text += " [color=yellow]+💫" + GameData.tr_text("Flinch", "Retroceso") + "[/color]"

		# Reducción de Velocidad proporcional al rival (SLOW_FOE / BLIND)
		if move.reduces_foe_speed or move.effect_type in ["SLOW_FOE", "BLIND"]:
			if defender.has_passive and defender.passive_name == "Clear Body":
				note_text += " [color=cyan](Clear Body)[/color]"
			else:
				var d_txt = move.description
				var slow_pct = 0.35 if ("-35%" in d_txt or "-3" in d_txt) else (0.25 if ("-25%" in d_txt or "-2" in d_txt) else 0.15)
				var slow_min = 8 if slow_pct >= 0.34 else (6 if slow_pct >= 0.24 else 4)
				var spd_drop = GameData.scale_speed_delta(defender.speed, slow_pct, slow_min)
				defender.temp_speed_mod = -spd_drop
				defender.speed_mod_expires_round = round_number + 1
				note_text += " [color=lightblue](-%d%% / -%d VEL)[/color]" % [int(round(slow_pct * 100.0)), spd_drop]

		# Debilitamiento al rival (WEAKEN)
		if move.effect_type == "WEAKEN" and _roll_status_proc(move, attacker):
			defender.foe_damage_debuff = 25
			defender.foe_damage_debuff_turns = 2
			note_text += " [color=purple]Weakened foe: -25%% DMG on next 2 rounds![/color]"

		# Shell Smash (SHELL_SMASH)
		if move.effect_type == "SHELL_SMASH" or move.name == "Shell Smash":
			var recoil = max(4, int(round(float(attacker.max_hp) * 0.10)))
			attacker.current_hp = max(1, attacker.current_hp - recoil)
			play_damage_hit(attacker_visual, "NORMAL", recoil)
			spawn_floating_combat_number(attacker_visual, -recoil, false)
			attacker.damage_buff = min(70, attacker.damage_buff + 35)
			attacker.damage_buff_turns = 99
			var ss_spd = GameData.scale_speed_delta(attacker.speed, 0.35, 8)
			attacker.speed += ss_spd
			note_text += " [color=yellow]Shell Smash: took %d self-DMG, gained +35%% permanent DMG and +35%% (+%d) Speed![/color]" % [recoil, ss_spd]

		# Purga de Bufos y Escudos (BUFF_PURGE e.g. Knock Off)
		if (move.effect_type == "BUFF_PURGE" or move.name == "Knock Off") and final_damage > 0:
			var purged = false
			if defender.damage_buff > 0:
				defender.damage_buff = 0
				defender.damage_buff_turns = 0
				purged = true
			if defender.shield_reduction > 0 or defender.shield_turns > 0:
				defender.shield_reduction = 0
				defender.shield_turns = 0
				purged = true
			if defender.wall_hp > 0:
				defender.wall_hp = 0
				purged = true
			if purged:
				note_text += " [color=orange]Knock Off purged all foe's buffs and barriers![/color]"

		# Bono de Daño Probabilístico (DMG_BOOST_CHANCE e.g. Meteor Mash)
		if (move.effect_type == "DMG_BOOST_CHANCE" or move.name == "Meteor Mash"):
			if randf() < 0.35:
				attacker.damage_buff = max(attacker.damage_buff, 25)
				attacker.damage_buff_turns = 2
				note_text += " [color=yellow]Meteor Mash boosted user: +25%% DMG on next attacks (2 rounds)![/color]"

		# Descanso forzado tras hiperataque (REST e.g. Hyper Beam / Giga Impact / Mind Bending)
		if move.effect_type == "REST":
			attacker.rest_next_turn = true
			note_text += " [color=cyan]%s must rest next round to recharge![/color]" % attacker.name

		# Pantalla de Luz (WALL / Light Screen)
		if move.effect_type == "WALL":
			attacker.wall_hp = max(18, int(round(float(attacker.max_hp) * 0.30)))
			note_text += " [color=cyan]Light Screen Wall active (absorbs %d DMG & counters)![/color]" % attacker.wall_hp

		# Evasión / Reflejo (EVASIVE / MIRAGE / PROTECT e.g. Reflect / Teleport / Primal Coat / Protect)
		if move.effect_type in ["EVASIVE", "MIRAGE", "PROTECT"]:
			if attacker.last_move_used == move.name:
				note_text += " [color=red]%s failed! Cannot be used consecutively.[/color]" % move.name
				spawn_floating_combat_text(attacker_visual, "%s Failed!" % move.name, Color("#ef4444"))
			else:
				attacker.is_evasive = true
				attacker.evasive_reflects_dmg = 3 if move.effect_type == "EVASIVE" else 0
				note_text += " [color=cyan]Protected from incoming attacks this turn![/color]"
				spawn_floating_combat_text(attacker_visual, "Protected!", Color("#38bdf8"))

		# Reducción de defensa rival (LOWER_DEF e.g. Tail Whip / Leer)
		if move.effect_type == "LOWER_DEF":
			var def_loss = max(4, int(round(defender.defense * 0.25)))
			defender.temp_defense_mod -= def_loss
			defender.stat_mod_turns = 5
			note_text += " [color=orange]Lowers foe's Defense by 1 Stage (-%d DEF) for 5 rounds![/color]" % def_loss
			spawn_floating_combat_text(defender_visual, "-%d DEF" % def_loss, Color("#f97316"))

		# Reducción de ataque rival (LOWER_ATK e.g. Growl)
		if move.effect_type == "LOWER_ATK":
			var atk_loss = max(4, int(round(defender.attack * 0.25)))
			defender.temp_attack_mod -= atk_loss
			defender.stat_mod_turns = 5
			note_text += " [color=orange]Lowers foe's Attack by 1 Stage (-%d ATK) for 5 rounds![/color]" % atk_loss
			spawn_floating_combat_text(defender_visual, "-%d ATK" % atk_loss, Color("#f97316"))

		# Aumento de defensa propio (RAISE_DEF e.g. Harden / Withdraw / Defense Curl / Defend Order / Cosmic Power)
		if move.effect_type == "RAISE_DEF":
			var def_mult = 0.50 if move.name == "Defend Order" else 0.25
			var def_gain = max(4, int(round(attacker.defense * def_mult)))
			attacker.temp_defense_mod += def_gain
			attacker.stat_mod_turns = 5
			note_text += " [color=cyan]Raises user's Defense (+%d DEF) for 5 rounds![/color]" % def_gain
			spawn_floating_combat_text(attacker_visual, "+%d DEF" % def_gain, Color("#38bdf8"))

		# Aumento de musculatura propio (BULK_UP)
		if move.effect_type == "BULK_UP":
			var atk_gain = max(4, int(round(attacker.attack * 0.25)))
			var def_gain = max(4, int(round(attacker.defense * 0.25)))
			attacker.temp_attack_mod += atk_gain
			attacker.temp_defense_mod += def_gain
			attacker.stat_mod_turns = 5
			note_text += " [color=cyan]Bulked up! +%d ATK and +%d DEF for 5 rounds![/color]" % [atk_gain, def_gain]
			spawn_floating_combat_text(attacker_visual, "+ATK & +DEF", Color("#38bdf8"))

		# Reducción de precisión rival (ACCURACY_DOWN e.g. Sand Attack / Smokescreen)
		if move.effect_type == "ACCURACY_DOWN":
			var acc_loss = 25 if move.name == "Smokescreen" else 20
			defender.temp_accuracy_mod -= acc_loss
			defender.stat_mod_turns = 5
			note_text += " [color=orange]Obscured foe's vision! -%d%% Accuracy for 5 rounds![/color]" % acc_loss
			spawn_floating_combat_text(defender_visual, "-%d%% ACC" % acc_loss, Color("#f59e0b"))

		# Bofetón Lodo (MUD_SLAP)
		if move.effect_type == "MUD_SLAP":
			defender.temp_accuracy_mod -= 15
			defender.stat_mod_turns = max(defender.stat_mod_turns, 3)
			note_text += " [color=orange]Mud splashed in foe's eyes! -15% Accuracy for 3 rounds![/color]"
			spawn_floating_combat_text(defender_visual, "-15% ACC", Color("#f59e0b"))

		# Disparo de tinta (OCTAZOOKA)
		if move.effect_type == "OCTAZOOKA":
			if randf() < 0.50:
				defender.temp_accuracy_mod -= 30
				defender.stat_mod_turns = max(defender.stat_mod_turns, 3)
				note_text += " [color=orange]Ink blasted into foe's eyes! -30% Accuracy for 3 rounds![/color]"
				spawn_floating_combat_text(defender_visual, "-30% ACC", Color("#f59e0b"))

		# Aumento de evasión propio (EVASION_UP e.g. Double Team / Minimize)
		if move.effect_type == "EVASION_UP":
			attacker.temp_evasion_mod += 20
			attacker.stat_mod_turns = 5
			note_text += " [color=cyan]Created elusive illusions! +20% Evasion for 5 rounds![/color]"
			spawn_floating_combat_text(attacker_visual, "+20% EVA", Color("#a855f7"))

		# Triturar (CRUNCH)
		if move.effect_type == "CRUNCH":
			if randf() < 0.20:
				var def_loss = max(4, int(round(defender.defense * 0.25)))
				defender.temp_defense_mod -= def_loss
				defender.stat_mod_turns = max(defender.stat_mod_turns, 5)
				note_text += " [color=orange]Crunch crushed foe's defense (-%d DEF) for 5 rounds![/color]" % def_loss
				spawn_floating_combat_text(defender_visual, "-%d DEF" % def_loss, Color("#f97316"))

		# Escudo defensivo (SHIELD / BLOCK / VEIL — % de mitigación)
		if move.effect_type in ["SHIELD", "BLOCK", "VEIL"]:
			attacker.shield_reduction = 30 if move.effect_type == "VEIL" else 25
			if move.effect_type == "BLOCK":
				attacker.shield_turns = -1
				note_text += " [color=blue]Activated Block: -%d%% DMG on next attack![/color]" % attacker.shield_reduction
			else:
				attacker.shield_turns = 4 if "4 rounds" in move.description else (3 if "3 rounds" in move.description else 2)
				note_text += " [color=blue]Activated Shield: -%d%% DMG for %d rounds![/color]" % [attacker.shield_reduction, attacker.shield_turns]

		# Aumento de ataque propio (DMG_BOOST / RELAXED / GROWING — % entero de daño)
		if move.effect_type in ["DMG_BOOST", "RELAXED", "GROWING"]:
			var pct_buff = 25
			if move.name == "Belly Drum" or "+50%" in move.description:
				pct_buff = 50
			elif move.name == "Charge" or "+40%" in move.description:
				pct_buff = 40
			elif move.effect_type == "RELAXED" or move.name == "Calm Mind" or "+30%" in move.description:
				pct_buff = 30
			attacker.damage_buff = max(attacker.damage_buff, pct_buff)
			attacker.damage_buff_turns = 2 if ("2 Moves" in move.description or move.effect_type == "RELAXED") else 1
			note_text += " [color=yellow]Boosted attack power: +%d%% DMG! [/color]" % attacker.damage_buff

		# Aumento de velocidad proporcional propio (RUSH / SPEED_UP e.g. Agility / Bullet Punch)
		if move.effect_type == "RUSH":
			var rush_gain = GameData.scale_speed_delta(attacker.speed, 0.25, 6)
			attacker.speed += rush_gain
			note_text += " [color=cyan]+25%% (+%d) permanent Speed for the rest of combat![/color]" % rush_gain
		elif move.effect_type == "SPEED_UP":
			var up_pct = 0.15 if ("+15%" in move.description or "+1" in move.description) else 0.25
			var up_min = 4 if up_pct < 0.20 else 6
			var up_gain = GameData.scale_speed_delta(attacker.speed, up_pct, up_min)
			attacker.temp_speed_mod = max(attacker.temp_speed_mod, up_gain)
			attacker.speed_mod_expires_round = round_number + 1
			note_text += " [color=cyan]+%d%% (+%d) Speed next round![/color]" % [int(round(up_pct * 100.0)), up_gain]

		# Ralentización proporcional propia (SLOW_USER e.g. Hammer Arm)
		if move.effect_type == "SLOW_USER":
			var self_slow = GameData.scale_speed_delta(attacker.speed, 0.25, 6)
			attacker.temp_speed_mod = -self_slow
			attacker.speed_mod_expires_round = round_number + 1
			note_text += " [color=red]-25%% (-%d) Speed next round![/color]" % self_slow

		# Campo de Hierba (TERRAIN_SET)
		if move.effect_type == "TERRAIN_SET":
			grassy_terrain_turns = 2
			note_text += " [color=green]Grassy Terrain active (+25%% GRASS DMG x 2 rounds)![/color]"

		# Espacio Raro (TRICK_ROOM)
		if move.effect_type == "TRICK_ROOM" or move.name == "Trick Room":
			trick_room_turns = 2
			note_text += " [color=purple]Trick Room active: slower Pokémon act first for 2 rounds![/color]"

		# Tormenta de Arena (SANDSTORM)
		if move.effect_type == "SANDSTORM":
			sandstorm_turns = 3
			note_text += " [color=yellow]Sandstorm active (2 DMG/round to non-ground x 3 rounds)![/color]"

		# Pulimento de Roca (BOOST_GROUND_TYPE)
		if move.effect_type == "BOOST_GROUND_TYPE":
			attacker.ground_boost_turns = 2
			note_text += " [color=orange]+30%% DMG to GROUND moves for 2 rounds![/color]"

		# Rencor (LOCK e.g. Spite — 2 rondas)
		if move.effect_type == "LOCK":
			attacker.lock_foe_move = defender.last_move_used
			attacker.lock_foe_move_turns = 2
			note_text += " [color=purple]" + (GameData.tr_text("Spite locked foe from using %s for 2 rounds!", "¡Rencor bloqueó %s del rival por 2 rondas!") % attacker.lock_foe_move) + "[/color]"

		# Amnesia (MEMORY_FADE)
		if move.effect_type == "MEMORY_FADE":
			attacker.amnesia_active = true
			note_text += " [color=pink]Amnesia active: will annul next foe's move effect![/color]"

		# Curación de estados alterados (SUPPORT_BOOST / COVER e.g. Rapid Spin / Mist)
		if move.effect_type in ["SUPPORT_BOOST", "COVER"]:
			attacker.clear_all_statuses()
			attacker.foe_damage_debuff = 0
			attacker.foe_damage_debuff_turns = 0
			if move.effect_type == "COVER":
				attacker.damage_buff = max(attacker.damage_buff, 25)
				attacker.damage_buff_turns = 1
			note_text += " [color=green]Rapid Spin/Mist cleansed all negative status conditions![/color]"

		# Reciclaje (RECYCLE)
		if move.effect_type == "RECYCLE" and GameData.is_campaign_mode:
			GameData.add_campaign_item("potion", 1)
			note_text += " [color=green]Recycled and recovered 1 Potion in bag![/color]"

		# Curación Directa (HEAL e.g. Recover 35% / Milk Drink 40% / Soft-Boiled 45% HP máx.)
		if move.effect_type == "HEAL":
			var heal_pct = 0.35
			if move.name == "Soft-Boiled":
				heal_pct = 0.45
			elif move.name == "Milk Drink":
				heal_pct = 0.40
			var heal_amt = max(12, int(round(float(attacker.max_hp) * heal_pct)))
			
			var actual_heal = min(heal_amt, attacker.max_hp - attacker.current_hp)
			attacker.current_hp += actual_heal
			note_text += " [color=green]Restored +%d HP (%d%%)! (HP %d/%d)[/color]" % [actual_heal, int(round(heal_pct * 100.0)), attacker.current_hp, attacker.max_hp]
			if actual_heal > 0:
				spawn_floating_combat_number(attacker_visual, actual_heal, true)
				GameData.play_combat_sfx("heal")
				if attacker == get_active_player() and GameData.is_campaign_mode:
					GameData.add_daily_mission_progress("heal_hp", 1)

		# Transformación (METAMORPHOSIS e.g. Transform)
		if move.effect_type == "METAMORPHOSIS":
			attacker.type = defender.type
			attacker.weakness = defender.weakness
			attacker.resistant = defender.resistant
			attacker.moves = defender.moves.duplicate(true)
			var has_damaging_move = false
			for m in attacker.moves:
				if m.get("power", m.get("base_damage", 0)) > 0:
					has_damaging_move = true
					break
			if not has_damaging_move:
				var fallback_move = GameData.get_move_data("Tackle")
				if fallback_move != null and not fallback_move.is_empty():
					attacker.moves.append(fallback_move)
			attacker.damage_buff = -20
			attacker.damage_buff_turns = 99
			note_text += " [color=pink]Transformed into %s (-20%% DMG penalty)![/color]" % defender.name

	# Registrar último movimiento usado
	attacker.last_move_used = move.name
	
	# Otorgar EXP al Pokémon atacante del jugador conforme provoca daño efectivo infligido
	var exp_log_str = ""
	if (attacker in player_team) and effective_damage > 0:
		var req = attacker.get_required_exp()
		if GameData.is_campaign_mode:
			var p_idx_req = player_team.find(attacker)
			var active_team_req = GameData.get_active_campaign_team_state()
			if p_idx_req != -1 and p_idx_req < active_team_req.size():
				req = GameData.get_required_exp_for_team_member(active_team_req[p_idx_req])
		var exp_gained: int = 0
		if req > 0:
			if attacker.current_exp >= req:
				exp_log_str = " [color=#FFD700](EXP MAX)[/color]"
			else:
				var exp_mult = GameData.get_difficulty_exp_multiplier()
				var scaled_exp_raw = max(1, int(round(float(effective_damage) * exp_mult)))
				exp_gained = min(scaled_exp_raw, req - attacker.current_exp)
				attacker.current_exp += exp_gained
				var is_now_max = (attacker.current_exp >= req)
				exp_log_str = " [color=#64B5F6](+%d EXP%s)[/color]" % [
					exp_gained,
					" ⭐EVO!" if is_now_max else ""
				]
		else:
			exp_log_str = ""
			
		if GameData.is_campaign_mode:
			var p_idx = player_team.find(attacker)
			var active_team = GameData.get_active_campaign_team_state()
			if p_idx != -1 and p_idx < active_team.size():
				active_team[p_idx]["current_exp"] = attacker.current_exp

		# Exp Share (Held Item)
		for b_i in range(player_team.size()):
			if player_team[b_i] == attacker:
				continue
			var b_pkmn = player_team[b_i]
			if b_pkmn and b_pkmn.held_item == "exp_share":
				var b_req = b_pkmn.get_required_exp()
				if b_req > 0 and b_pkmn.current_exp < b_req:
					var shared_amount: int = max(1, int(round(float(effective_damage) * 0.30)))
					var b_actual_gain: int = min(shared_amount, b_req - b_pkmn.current_exp)
					if b_actual_gain > 0:
						b_pkmn.current_exp += b_actual_gain
						var b_is_max: bool = (b_pkmn.current_exp >= b_req)
						exp_log_str += " [color=#FFD54F][🎒%s +%d%s][/color]" % [
							b_pkmn.name,
							b_actual_gain,
							"⭐" if b_is_max else ""
						]
						if GameData.is_campaign_mode:
							var active_team = GameData.get_active_campaign_team_state()
							if b_i < active_team.size():
								active_team[b_i]["current_exp"] = b_pkmn.current_exp
	
	var boost_str = " ⚡+" if boosted else ""
	move_side = "PLAYER" if attacker == get_active_player() else "ENEMY"
	if is_charged_release:
		if move.name == "Solar Beam":
			log_action("🌿 [b]%s[/b] → [color=lightgreen]Solar Beam[/color]: [b]%d DMG[/b]%s%s" % [
				attacker.name, final_damage, note_text, exp_log_str
			], move_side)
		elif move.name == "Dig":
			log_action("⛏️ [b]%s[/b] → [color=orange]Dig[/color]: [b]%d DMG[/b]%s%s" % [
				attacker.name, final_damage, note_text, exp_log_str
			], move_side)
		elif move.name == "Bounce":
			log_action("💨 [b]%s[/b] → [color=cyan]Bounce[/color]: [b]%d DMG[/b]%s%s" % [
				attacker.name, final_damage, note_text, exp_log_str
			], move_side)
		else:
			log_action("💥 [b]%s[/b] → [color=cyan]%s[/color]: [b]%d DMG[/b]%s%s" % [
				attacker.name, move.name, final_damage, note_text, exp_log_str
			], move_side)
	else:
		if final_damage > 0:
			log_action("[b]%s[/b] → [color=cyan]%s[/color]%s: [b]%d DMG[/b]%s%s" % [
				attacker.name, move.name, boost_str, final_damage, note_text, exp_log_str
			], move_side)
		else:
			log_action("[b]%s[/b] → [color=cyan]%s[/color]%s%s" % [
				attacker.name, move.name, boost_str, note_text
			], move_side)
	
	lunge_card(attacker_visual, attacker == get_active_player())
	if move_vfx_overlay and is_instance_valid(move_vfx_overlay):
		move_vfx_overlay.play_move_vfx(move.name, move.type, move.effect_type, move.base_damage, attacker_visual, defender_visual)
	GameData.play_move_sfx(move.name)
	if final_damage > 0:
		var is_weakness = GameData.types_match(defender.weakness, move.type)
		var is_resist = GameData.is_attack_resisted(defender.type, defender.resistant, move.type)
		if multi_hit_events.size() > 0:
			if move.effect_type == "MULTI_ATTACK":
				var sum_hits = 0
				for ev in multi_hit_events:
					sum_hits += int(ev["dmg"])
				var step_idx = 0
				while sum_hits < final_damage and multi_hit_events.size() > 0:
					var idx = step_idx % multi_hit_events.size()
					multi_hit_events[idx]["dmg"] = int(multi_hit_events[idx]["dmg"]) + 1
					sum_hits += 1
					step_idx += 1
				step_idx = multi_hit_events.size() - 1
				var safety = 0
				while sum_hits > final_damage and multi_hit_events.size() > 0 and safety < 100:
					var idx = posmod(step_idx, multi_hit_events.size())
					var min_allowed = 1 if final_damage >= multi_hit_events.size() else 0
					if int(multi_hit_events[idx]["dmg"]) > min_allowed:
						multi_hit_events[idx]["dmg"] = int(multi_hit_events[idx]["dmg"]) - 1
						sum_hits -= 1
					step_idx -= 1
					safety += 1
			var hit_interval: float = 0.18 # ~11 frames a 60 FPS entre cada golpe
			for h_idx in range(multi_hit_events.size()):
				var ev = multi_hit_events[h_idx]
				var h_dmg: int = int(ev.get("dmg", 0))
				if h_dmg <= 0:
					continue
				var h_crit: bool = bool(ev.get("is_crit", false))
				var h_text: String = ("-%d!" % h_dmg) if h_crit else ("-%d" % h_dmg)
				var delay_t: float = float(h_idx) * hit_interval
				spawn_floating_combat_number(defender_visual, -h_dmg, false, h_crit or is_weakness, false, h_text, delay_t, h_idx)
				if delay_t <= 0.0:
					play_damage_hit(defender_visual, move.type, h_dmg)
				else:
					var hit_type = move.type
					get_tree().create_timer(delay_t).timeout.connect(func():
						if is_instance_valid(defender_visual):
							play_damage_hit(defender_visual, hit_type, h_dmg)
					)
		else:
			var single_text: String = ("-%d!" % final_damage) if single_hit_crit else ""
			play_damage_hit(defender_visual, move.type, final_damage)
			spawn_floating_combat_number(defender_visual, -final_damage, false, single_hit_crit or is_weakness, false, single_text)
		if is_weakness:
			GameData.play_combat_sfx("hit_super", 0.22)
			if attacker == get_active_player():
				GameData.record_super_effective_hit()
				if GameData.is_campaign_mode:
					GameData.add_daily_mission_progress("super_effective", 1)
		elif is_resist:
			GameData.play_combat_sfx("hit_weak", 0.22)
		else:
			GameData.play_combat_sfx("hit_normal", 0.22)
	else:
		shake_node(defender_visual)
	if not _pending_online_state_sync.is_empty():
		var sync_snap_end = _pending_online_state_sync
		_pending_online_state_sync = {}
		_apply_online_state_sync(sync_snap_end, false)
	update_ui()
	
	check_active_faint()

# Procesa recompensas dinámicas por Pokémon enemigos derrotados en campaña o torneo online
func process_defeated_enemies() -> void:
	if not GameData.is_campaign_mode and not GameData.is_online_tourney_mode:
		return
		
	for i in range(enemy_team.size()):
		var e = enemy_team[i]
		if e.current_hp <= 0 and not (i in defeated_enemy_indices):
			defeated_enemy_indices.append(i)
			GameData.add_daily_mission_progress("defeat_pokemon", 1)
			if not GameData.is_tutorial_mode:
				GameData.record_campaign_pkmn_defeated()
			var drop = GameData.calculate_pkmn_defeat_reward(e.rarity, e.stage)
			var b_diff_drop = GameData.get_effective_battle_difficulty()
			var g_drop = GameData.scale_reward_by_difficulty(int(drop.get("gold", 0)), b_diff_drop, false)
			var d_drop = GameData.scale_reward_by_difficulty(int(drop.get("diamonds", 0)), b_diff_drop, true)
			if g_drop > 0:
				GameData.add_daily_mission_progress("earn_gold", g_drop)
			combat_earned_gold += g_drop
			combat_earned_diamonds += d_drop
			defeated_rewards_summary.append({
				"name": e.name,
				"rarity": e.rarity,
				"stage": e.stage,
				"gold": g_drop,
				"diamonds": d_drop
			})
			
			var drop_str = "+%dG" % g_drop
			if d_drop > 0:
				drop_str += " 💎+%d" % d_drop
			# Pickup passive: +5G & 10% HP heal on enemy KO
			var active_p_ko = get_active_player()
			if active_p_ko and active_p_ko.current_hp > 0 and active_p_ko.has_passive and active_p_ko.passive_name == "Pickup":
				combat_earned_gold += 5
				drop_str += " (+5G Pickup)"
				var pu_heal = max(4, int(round(float(active_p_ko.max_hp) * 0.10)))
				var act_pu = min(pu_heal, active_p_ko.max_hp - active_p_ko.current_hp)
				if act_pu > 0:
					active_p_ko.current_hp += act_pu
					spawn_floating_combat_number(player_card_img, act_pu, true)
			log_action("💰 [color=#FFD54F]%s[/color] (%s KO)" % [drop_str, e.name], "PLAYER")

# --- REVISIÓN DE CAÍDAS Y DERROTAS ---
func _animate_faint_and_replacement(is_player: bool, fainted_pkmn, next_idx: int) -> void:
	var card_node = player_card_img if is_player else enemy_card_img
	if is_player:
		is_player_fainting = true
	else:
		is_enemy_fainting = true
	is_busy = true
	can_player_act = false
	set_controls_enabled(false)
	
	if fainted_pkmn:
		fainted_pkmn.charging_move = ""
		fainted_pkmn.is_digging = false
		fainted_pkmn.is_evasive = false
		fainted_pkmn.rest_next_turn = false
	
	if is_player and player_status_overlay:
		player_status_overlay.clear_all()
	elif not is_player and enemy_status_overlay:
		enemy_status_overlay.clear_all()
	
	GameData.play_combat_sfx("faint")
	if not is_player:
		process_defeated_enemies()
		
	# Ira Celestial: si un compañero cae, el superviviente con la habilidad se enfurece (+3 DMG y +3 SPD)
	var team_to_check = player_team if is_player else enemy_team
	for member in team_to_check:
		if member != fainted_pkmn and member.current_hp > 0:
			if member.has_passive and (member.passive_name in ["Ira Celestial", "Celestial Wrath", "Vínculo Celestial"]) and not bool(member.get("celestial_enraged")):
				member.set("celestial_enraged", true)
				var side = "PLAYER" if is_player else "ENEMY"
				log_action("⚡ [b]%s[/b]: [color=gold]%s[/color] (+30%% DMG, +10 VEL)" % [member.name, GameData.tr_text("Celestial Wrath!", "¡Ira Celestial!")], side)
				if not is_player and enemy_card_img:
					spawn_floating_combat_text(enemy_card_img, "⚡ +30% DMG, +10 SPD", Color("#FFD700"))
				elif is_player and player_card_img:
					spawn_floating_combat_text(player_card_img, "⚡ +30% DMG, +10 SPD", Color("#FFD700"))
		
	var orig_pos = card_node.position
		
	# 1. Animación clásica y dramática de caída / desmayo (faint):
	# Destello sutil rojizo de derrota, hundimiento hacia abajo (sliding down) y desvanecimiento a opacidad 0
	var faint_tween = create_tween()
	faint_tween.tween_property(card_node, "modulate", Color(1.0, 0.25, 0.25, 1.0), 0.1)
	faint_tween.set_parallel(true)
	faint_tween.tween_property(card_node, "position:y", orig_pos.y + 75.0, 0.52).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	faint_tween.tween_property(card_node, "modulate", Color(0.15, 0.05, 0.05, 0.0), 0.52).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	
	faint_tween.chain().finished.connect(func():
		if not is_instance_valid(card_node):
			if is_player: is_player_fainting = false else: is_enemy_fainting = false
			return
			
		if next_idx != -1:
			# Hay un sustituto en la banca
			if is_player:
				active_player_idx = next_idx
				reset_selected_energy()
				var new_p = get_active_player()
				log_action("➡️ [b]%s[/b] %s" % [new_p.name, GameData.tr_text("enters!", "¡al combate!")], "PLAYER")
				if new_p.has_passive and new_p.passive_name == "String Shot":
					log_action("✨ [b]%s[/b]: [color=cyan]String Shot[/color] (-8 SPD)" % new_p.name, "PLAYER")
				_trigger_entry_passives(new_p, get_active_enemy(), true)
			else:
				active_enemy_idx = next_idx
				var new_e = get_active_enemy()
				log_action("➡️ [b]%s[/b] %s" % [new_e.name, GameData.tr_text("enters!", "¡al combate!")], "ENEMY")
				if new_e.has_passive and new_e.passive_name == "String Shot":
					log_action("✨ [b]%s[/b]: [color=cyan]String Shot[/color] (-8 SPD)" % new_e.name, "ENEMY")
				_trigger_entry_passives(new_e, get_active_player(), false)
			
			# Actualiza la UI con los nuevos datos, textura y stats del Pokémon entrante
			update_ui()
			
			# Preparar animación de entrada (cae desde arriba con ligero rebote y fade in)
			card_node.position = orig_pos + Vector2(0, -40.0)
			card_node.modulate = Color(1.0, 1.0, 1.0, 0.0)
			GameData.play_combat_sfx("switch")
			
			var enter_tween = create_tween()
			enter_tween.set_parallel(true)
			enter_tween.tween_property(card_node, "position:y", orig_pos.y, 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			enter_tween.tween_property(card_node, "modulate:a", 1.0, 0.32)
			enter_tween.chain().finished.connect(func():
				if is_instance_valid(card_node):
					if card_node.get_parent() is Container:
						card_node.get_parent().queue_sort()
					else:
						card_node.position = orig_pos
					card_node.modulate = Color.WHITE
				if is_player:
					is_player_fainting = false
				else:
					is_enemy_fainting = false
				is_busy = false
			)
		else:
			# No quedan Pokémon en el equipo -> Derrota total del equipo
			card_node.modulate = Color(1.0, 1.0, 1.0, 0.0)
			if is_player:
				is_player_fainting = false
			else:
				is_enemy_fainting = false
			check_team_defeat()
	)

func check_active_faint() -> bool:
	var active_p = get_active_player()
	var active_e = get_active_enemy()
	var triggered = false
	
	if active_e and active_e.current_hp <= 0 and not is_enemy_fainting and not is_crystal_onix_boss_battle():
		var next_e_idx = find_next_alive_enemy()
		log_action("💀 [b]%s[/b] %s" % [active_e.name, GameData.tr_text("fainted!", "¡KO!")], "ENEMY")
		_animate_faint_and_replacement(false, active_e, next_e_idx)
		triggered = true
		if next_e_idx == -1:
			check_team_defeat()
			return true
			
	if active_p and active_p.current_hp <= 0 and not is_player_fainting:
		var next_p_idx = find_next_alive_player()
		log_action("💀 [b]%s[/b] %s" % [active_p.name, GameData.tr_text("fainted!", "¡KO!")], "PLAYER")
		_animate_faint_and_replacement(true, active_p, next_p_idx)
		triggered = true
		if next_p_idx == -1:
			check_team_defeat()
			return true
			
	if triggered:
		update_ui()
	return triggered or is_enemy_fainting or is_player_fainting

func find_next_alive_player() -> int:
	for i in range(player_team.size()):
		if i != active_player_idx and player_team[i].current_hp > 0:
			return i
	return -1

func find_next_alive_enemy() -> int:
	for i in range(enemy_team.size()):
		if i != active_enemy_idx and enemy_team[i].current_hp > 0:
			return i
	return -1

func check_team_defeat() -> bool:
	if is_battle_over:
		return true
		
	# Procesar caídas pendientes de rivales para asegurar drops
	process_defeated_enemies()
		
	var player_all_dead = true
	for p in player_team:
		if p.current_hp > 0:
			player_all_dead = false
			break
			
	var enemy_all_dead = true
	for p in enemy_team:
		if p.current_hp > 0:
			enemy_all_dead = false
			break
			
	# Regla de desempate en Campaña / Combate: Si todos los Pokémon del jugador están debilitados,
	# es Derrota para el jugador (Doble K.O. = Derrota, ya que un entrenador sin Pokémon conscientes no puede avanzar).
	if player_all_dead:
		is_battle_over = true
		if enemy_all_dead:
			log_action("[b][color=orange]⚔️ %s[/color][/b]" % GameData.tr_text("Double K.O.!", "¡Doble K.O.!"), "GLOBAL")
		if _is_coop_battle():
			_sync_coop_my_team_from_battle()
		elif GameData.is_campaign_mode:
			var active_team = GameData.get_active_campaign_team_state()
			for i in range(min(player_team.size(), active_team.size())):
				active_team[i]["current_hp"] = player_team[i].current_hp
				active_team[i]["current_exp"] = player_team[i].current_exp
				active_team[i]["burn_turns"] = 0
				active_team[i]["is_poisoned"] = false
				active_team[i]["is_flinched"] = false
				
		_resolve_battle_defeat(enemy_all_dead)
		return true
	elif enemy_all_dead:
		is_battle_over = true
		if _is_coop_battle():
			_sync_coop_my_team_from_battle()
		elif GameData.is_campaign_mode:
			var active_team = GameData.get_active_campaign_team_state()
			for i in range(min(player_team.size(), active_team.size())):
				active_team[i]["current_hp"] = player_team[i].current_hp
				active_team[i]["current_exp"] = player_team[i].current_exp
				active_team[i]["burn_turns"] = 0
				active_team[i]["is_poisoned"] = false
				active_team[i]["is_flinched"] = false
				
		_resolve_battle_victory()
		return true
	return false

func _resolve_battle_victory() -> void:
	is_battle_over = true
	is_victory = true
	var win_diff = GameData.get_effective_battle_difficulty()
	var is_ranked_win = (win_diff != GameData.DIFFICULTY_EASY)
	GameData.stats_battles_total += 1
	if GameData.is_online_pvp:
		GameData.stats_pvp_total += 1
	if is_ranked_win:
		GameData.stats_battles_won += 1
		if GameData.is_online_pvp:
			GameData.stats_pvp_wins += 1
		if win_diff == GameData.DIFFICULTY_HARD and not GameData.is_tutorial_mode and not GameData.is_pvp_mode and not GameData.is_online_pvp:
			GameData.stats_hard_wins += 1
	if not GameData.is_tutorial_mode:
		if GameData.is_campaign_mode and not _used_item_in_this_battle and is_ranked_win:
			GameData.record_campaign_no_item_win()
		GameData.check_all_achievements()
	if GameData.is_tutorial_mode and not GameData.is_campaign_mode:
		if GameData.tutorial_completed:
			GameData.is_tutorial_mode = false
			show_game_over(
				GameData.tr_text("🎉 PRACTICE VICTORY!", "🎉 ¡VICTORIA DE PRÁCTICA!"),
				GameData.tr_text("Excellent practice battle! You defeated the tutorial opponent.", "¡Excelente combate de práctica! Derrotaste al oponente de tutorial.")
			)
			return
		if GameData.tutorial_combat_phase == 1:
			var s1_name = "Stage 1"
			if GameData.pokemon_catalog.has(GameData.tutorial_stage1_id):
				s1_name = str(GameData.pokemon_catalog[GameData.tutorial_stage1_id].get("name", "Stage 1"))
			GameData.unlock_pokemon(GameData.tutorial_stage1_id)
			
			GameData.campaign_submode = "ADVENTURE"
			GameData.adventure_current_episode = 1
			GameData.set_active_campaign_gold(max(10, GameData.get_active_campaign_gold()))
			var st_id = GameData.tutorial_starter_id if GameData.tutorial_starter_id >= 0 else 1
			var st_inst = GameData.create_pokemon_instance(st_id)
			var req = st_inst.get_required_exp()
			GameData.adventure_player_team_state = [{
				"id": st_id,
				"name": st_inst.name,
				"stage": st_inst.stage,
				"type": st_inst.type,
				"speed": st_inst.speed,
				"texture_path": st_inst.texture_path,
				"max_hp": st_inst.max_hp,
				"current_hp": st_inst.max_hp,
				"current_exp": req,
				"max_exp": req,
				"burn_turns": 0,
				"is_poisoned": false,
				"is_flinched": false
			}]
			GameData.adventure_inventory["potion"] = max(2, int(GameData.adventure_inventory.get("potion", 0)))
			GameData.tutorial_step = 4
			GameData.is_tutorial_mode = false
			GameData.just_completed_tutorial_combat1 = true
			GameData.save_profile()
			
			show_game_over(
				GameData.tr_text("🎓 COMBAT 1 COMPLETE!", "🎓 ¡COMBATE 1 COMPLETADO!"),
				GameData.tr_text(
					"Outstanding battle! Defeating rivals in Adventure Mode earns you Diamonds 💎 and Gold to buy booster packs and items.\n\n🎁 Milestone Reward: You unlocked your Stage 1 evolution: %s!\n\nNext: Learn how evolutions work in Camp!" % s1_name,
					"¡Batalla sobresaliente! Derrotar rivales en el Modo Aventura te otorga Diamantes 💎 y Oro para comprar sobres de cartas y objetos.\n\n🎁 Recompensa: ¡Has desbloqueado la evolución Fase 1: %s!\n\nSiguiente paso: ¡Aprende cómo funcionan las evoluciones en el Campamento!" % s1_name
				)
			)
			return
		else:
			# Combat 2 complete (Victory)
			if GameData.tutorial_stage1_id >= 0:
				GameData.unlock_pokemon(GameData.tutorial_stage1_id)
			GameData.player_diamonds += 5
			GameData.tutorial_completed = true
			GameData.tutorial_reward_claimed = true
			GameData.tutorial_step = 6
			GameData.is_tutorial_mode = false
			GameData.just_completed_tutorial = true
			GameData.save_profile()
			var tut_win_msg = "¡Felicitaciones! Has completado el Entrenamiento de Combate.\n\n🎁 Recompensa Final: 💎 5 Diamantes y tu evolución Fase 1 asegurada en tu Colección.\n🔓 ¡El Modo Aventura, Torneo y el Lobby completo ya están desbloqueados!" if GameData.is_spanish() else "Congratulations! You completed the full Battle Training!\n\n🎁 Final Reward: 💎 5 Diamonds & your Stage 1 evolution in your Collection!\n🔓 Adventure Mode, Pokémon Stadium, and the Full Lobby are now completely unlocked!"
			show_game_over(
				GameData.tr_text("🎓 TUTORIAL COMPLETE!", "🎓 ¡TUTORIAL COMPLETADO!"),
				tut_win_msg
			)
			return
	if GameData.is_campaign_mode:
		GameData.add_daily_mission_progress("win_battles", 1)
		GameData.add_daily_mission_progress("defeat_gym", 1)
		if _is_coop_battle():
			_sync_coop_my_team_from_battle()
			# Garantizar +1 EXP de participación a cada Pokémon vivo del jugador local en Co-op
			for p_st in GameData.coop_my_team_state:
				var req_e = int(p_st.get("max_exp", 0))
				if req_e > 0 and int(p_st.get("current_hp", 0)) > 0:
					p_st["current_exp"] = min(req_e, int(p_st.get("current_exp", 0)) + 1)
			var adv_id = GameData.coop_adventure_id
			var m_num = GameData.coop_match_number
			var total_m = _CoopData.get_total_matches(adv_id)
			var is_es_c = GameData.is_spanish()
			var m_info = _CoopData.get_match_info(adv_id, m_num, is_es_c, GameData.coop_boss_legendary_id, GameData.coop_duo_champion_key, GameData)
			var stage_gold = GameData.scale_reward_by_difficulty(int(m_info.get("reward_gold", 20)), win_diff, false)
			var stage_diamonds = GameData.scale_reward_by_difficulty(int(m_info.get("reward_diamonds", 2)), win_diff, false)
			var total_g = combat_earned_gold + stage_gold
			var total_d = combat_earned_diamonds + stage_diamonds
			GameData.coop_gold += total_g
			if total_d > 0:
				GameData.player_diamonds += total_d
			var is_final = (m_num >= total_m)
			if is_final:
				GameData.coop_run_completed = true
			OnlineManager.finish_coop_battle_to_camp(true, GameData.coop_my_team_state, total_m)
			GameData.online_coop_return_to_camp = true
			GameData.save_profile()
			var c_title = str(m_info.get("title", "Co-op 2v2"))
			var win_hdr = ("👑 ¡AVENTURA CO-OP COMPLETADA!" if is_es_c else "👑 CO-OP ADVENTURE CONQUERED!") if is_final else (("🤝 ¡COMBATE CO-OP %d/%d SUPERADO!" if is_es_c else "🤝 CO-OP BATTLE %d/%d CLEARED!") % [m_num, total_m])
			var win_body = (
				"Derrotaron juntos a %s!\n💰 Recompensa individual: +%dG (Campamento: %dG)\n💎 Diamantes ganados: +%d💎 (Total: %d💎)\n\n%s" if is_es_c else
				"You and your partner defeated %s!\n💰 Individual Reward: +%dG (Camp Gold: %dG)\n💎 Diamonds Earned: +%d💎 (Total: %d💎)\n\n%s"
			) % [
				c_title, total_g, GameData.coop_gold, total_d, GameData.player_diamonds,
				("¡Gloria eterna al Dúo! Regresa al Campamento para cerrar o empezar otra aventura." if is_es_c else "Eternal glory to your Duo! Return to Camp to celebrate or start a new run.") if is_final else ("Regresen al Campamento Compartido para curar, evolucionar y marcar Listo." if is_es_c else "Return to the Shared Camp to heal, evolve, and Ready Up for the next battle.")
			]
			show_game_over(win_hdr, win_body)
			return
		# Guardar la salud y experiencia restantes de los Pokémon en la campaña activa (los estados temporales se limpian al terminar el combate)
		var active_team = GameData.get_active_campaign_team_state()
		for i in range(min(player_team.size(), active_team.size())):
			active_team[i]["current_hp"] = player_team[i].current_hp
			active_team[i]["current_exp"] = player_team[i].current_exp
			active_team[i]["burn_turns"] = 0
			active_team[i]["is_poisoned"] = false
			active_team[i]["is_flinched"] = false
			active_team[i]["held_item"] = player_team[i].held_item
			
		# Las evoluciones ocurren ahora en el Campamento!
		var is_es_global = GameData.is_spanish()
		var pending_evos = GameData.get_pending_campaign_evolutions()
		var evo_msg = ""
		if not pending_evos.is_empty():
			evo_msg = "\n\n⛺ ¡EVOLUCIÓN LISTA EN CAMPAMENTO!\n" if is_es_global else "\n\n⛺ CAMP EVOLUTION READY!\n"
			for pe in pending_evos:
				evo_msg += ("• ¡%s está listo para evolucionar a %s en el Campamento! 🎉\n" if is_es_global else "• %s is ready to evolve into %s in Camp! 🎉\n") % [pe["from_name"], pe["to_name"]]
		else:
			for p in active_team:
				var req_exp = GameData.get_required_exp_for_team_member(p)
				var cur_exp = int(p.get("current_exp", 0))
				var cur_hp = int(p.get("current_hp", 0))
				if req_exp > 0 and cur_exp >= req_exp and cur_hp <= 0:
					evo_msg = ("\n\n💀 ¡%s está KO! Usa un Revivir en el Campamento para evolucionarlo.\n" if is_es_global else "\n\n💀 %s is KO! Use a Revive in Camp to allow evolution.\n") % p["name"]
					break
			
		if GameData.campaign_submode == "ADVENTURE":
			GameData.add_daily_mission_progress("clear_stage", 1)
			var ep_id = GameData.adventure_current_episode
			var cur_stage = GameData.adventure_current_stage
			var total_stages = GameData.get_adventure_total_stages(ep_id)
			var stage_info = GameData.get_adventure_stage_info(ep_id, cur_stage)
			var is_es = GameData.is_spanish()
			var trainer_name = str(stage_info.get("trainer_name_es" if is_es else "trainer_name", stage_info.get("trainer_name", "Trainer")))
			var outro_text = str(stage_info.get("outro_es" if is_es else "outro", stage_info.get("outro", "")))
			
			var total_gold_won = combat_earned_gold
			var total_diamonds_won = combat_earned_diamonds
			GameData.add_active_campaign_gold(total_gold_won)
			if total_diamonds_won > 0:
				GameData.player_diamonds += total_diamonds_won
				
			var loot_details = ("\n💰 Botín de combate: +%d G" if is_es else "\n💰 Combat Loot: +%d G") % combat_earned_gold
			if combat_earned_diamonds > 0:
				loot_details += (" & 💎 +%d Diamantes" if is_es else " & 💎 +%d Diamonds") % combat_earned_diamonds
				
			var outro_msg = "\n💬 %s: \"%s\"" % [trainer_name, outro_text] if outro_text != "" else ""
			
			if cur_stage >= total_stages:
				# Final boss cleared! (Brock in Ep I, Misty in Ep II, etc.)
				var raw_bonus_d = GameData.complete_adventure_episode(ep_id)
				var bonus_diamonds = raw_bonus_d
				if raw_bonus_d > 0:
					var scaled_bonus = GameData.scale_reward_by_difficulty(raw_bonus_d, win_diff, false)
					var diff_delta = scaled_bonus - raw_bonus_d
					if diff_delta != 0:
						GameData.player_diamonds = maxi(0, GameData.player_diamonds + diff_delta)
						GameData.diamonds_changed.emit(GameData.player_diamonds)
					bonus_diamonds = scaled_bonus
				var mastery_bonus_d = GameData.record_episode_difficulty_clear(ep_id, win_diff)
				if mastery_bonus_d > 0:
					loot_details += ("\n👑 ¡BONO DE MAESTRÍA (%s): +💎 %d Diamantes!" if is_es else "\n👑 MASTERY CLEAR BONUS (%s): +💎 %d Diamonds!") % [GameData.get_difficulty_display_name(win_diff), mastery_bonus_d]
				elif win_diff != GameData.DIFFICULTY_NORMAL:
					loot_details += "\n🎚️ " + GameData.get_difficulty_badge_short(win_diff)
				var badge_str = stage_info.get("badge_name_es" if is_es else "badge_name", stage_info.get("badge_name", "Medalla" if is_es else "Badge"))
				var ep_info = GameData.get_adventure_episode_info(ep_id)
				var next_ep_id = ep_id + 1
				var first_clear_text = ""
				var victory_title = ("🎉 ¡EPISODIO CONQUISTADO! ¡%s OBTENIDA!" if is_es else "🎉 EPISODE CONQUERED! %s WON!") % badge_str.to_upper()
				var ep_title_display = str(ep_info.get("title_es" if is_es else "title", ep_info.get("title", ("Episodio %d" if is_es else "Episode %d") % ep_id)))
				
				if ep_id == 5:
					var cur_route = GameData.adventure_ep5_selected_route
					var r_info = GameData.get_adventure_route_info(5, cur_route)
					ep_title_display = ("Episodio V - %s" if is_es else "Episode V - %s") % str(r_info.get("name_es" if is_es else "name", r_info.get("name", "Route")))
					if bonus_diamonds > 0:
						if cur_route == "rocket_hideout":
							victory_title = "🎉 ¡GUARIDA DEL TEAM ROCKET INFILTRADA!" if is_es else "🎉 TEAM ROCKET HIDEOUT INFILTRATED!"
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes!\n🔓 ¡Torre Pokémon y Gimnasio Fucsia desbloqueados!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds!\n🔓 Pokémon Tower & Fuchsia Gym Unlocked!") % bonus_diamonds
						elif cur_route == "pokemon_tower":
							victory_title = "🎉 ¡TORRE POKÉMON PURIFICADA!" if is_es else "🎉 POKÉMON TOWER PURIFIED!"
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes y 🎶 Poké Flauta (Objeto Permanente)!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds & 🎶 Poké Flute (Permanent Reusable Item)!") % bonus_diamonds
						elif cur_route == "fuchsia_gym":
							victory_title = "🎉 ¡EPISODIO CONQUISTADO! ¡MEDALLA ALMA OBTENIDA!" if is_es else "🎉 EPISODE CONQUERED! SOUL BADGE WON!"
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes y 🏅 Medalla Alma!\n🔓 ¡Episodio VI desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds & 🏅 Soul Badge!\n🔓 Episode VI Unlocked!") % bonus_diamonds
					else:
						first_clear_text = "\n(Ruta ya superada - ¡Rejugado completado!)" if is_es else "\n(Route already cleared - replay completed!)"
				elif ep_id == 6:
					var cur_route = GameData.adventure_ep6_selected_route
					var r_info = GameData.get_adventure_route_info(6, cur_route)
					ep_title_display = ("Episodio VI - %s" if is_es else "Episode VI - %s") % str(r_info.get("name_es" if is_es else "name", r_info.get("name", "Route")))
					if bonus_diamonds > 0:
						if cur_route == "silph_co":
							victory_title = "🎉 ¡SILPH S.A. LIBERADA!" if is_es else "🎉 SILPH CO. LIBERATED!"
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes!\n🔓 ¡Gimnasio de Sabrina y PokéDojo desbloqueados!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds!\n🔓 Sabrina's Gym & PokéDojo Unlocked!") % bonus_diamonds
						elif cur_route == "fighting_dojo":
							victory_title = "🎉 ¡POKÉDOJO CONQUISTADO!" if is_es else "🎉 POKÉDOJO CONQUERED!"
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes!\n🥋 RECOMPENSA ÚNICA: ¡Cartas de Hitmonlee y Hitmonchan obtenidas para tu colección!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds!\n🥋 UNIQUE REWARD: Hitmonlee & Hitmonchan cards added to your collection!") % bonus_diamonds
						elif cur_route == "saffron_gym":
							victory_title = ("🎉 ¡EPISODIO CONQUISTADO! ¡%s OBTENIDA!" if is_es else "🎉 EPISODE CONQUERED! %s WON!") % badge_str.to_upper()
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes y 🏅 %s!\n🔓 ¡Episodio VII desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds & 🏅 %s!\n🔓 Episode VII Unlocked!") % [bonus_diamonds, badge_str]
					else:
						first_clear_text = "\n(Ruta ya superada - ¡Rejugado completado!)" if is_es else "\n(Route already cleared - replay completed!)"
				elif ep_id == 7:
					var cur_route = GameData.adventure_ep7_selected_route
					var r_info = GameData.get_adventure_route_info(7, cur_route)
					ep_title_display = ("Episodio VII - %s" if is_es else "Episode VII - %s") % str(r_info.get("name_es" if is_es else "name", r_info.get("name", "Route")))
					if bonus_diamonds > 0:
						if cur_route == "pokemon_mansion":
							victory_title = "🎉 ¡MANSIÓN POKÉMON EXPLORADA!" if is_es else "🎉 POKÉMON MANSION EXPLORED!"
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes!\n🔓 ¡Gimnasio de Blaine desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds!\n🔓 Blaine's Gym Unlocked!") % bonus_diamonds
						elif cur_route == "blaine_gym":
							var b_name = stage_info.get("badge_name_es" if is_es else "badge_name", badge_str)
							victory_title = ("🎉 ¡EPISODIO CONQUISTADO! ¡%s OBTENIDA!" if is_es else "🎉 EPISODE CONQUERED! %s WON!") % b_name.to_upper()
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes y 🏅 %s!\n🔓 ¡Episodio VIII (Gimnasio Verde) Desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds & 🏅 %s!\n🔓 Episode VIII (Viridian Gym) Unlocked!") % [bonus_diamonds, b_name]
					else:
						first_clear_text = "\n(Ruta ya superada - ¡Rejugado completado!)" if is_es else "\n(Route already cleared - replay completed!)"
				elif ep_id == 8:
					var b_name = stage_info.get("badge_name_es" if is_es else "badge_name", badge_str)
					if bonus_diamonds > 0:
						victory_title = ("🏆 ¡CAMPAÑA KANTO CONQUISTADA! ¡%s OBTENIDA!" if is_es else "🏆 CAMPAIGN KANTO CONQUERED! %s WON!") % b_name.to_upper()
						first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes y 🏅 %s!\n👑 ¡HAS CONQUISTADO TODAS LAS MEDALLAS DE KANTO!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds & 🏅 %s!\n👑 YOU HAVE CONQUERED ALL KANTO BADGES!") % [bonus_diamonds, b_name]
					else:
						first_clear_text = "\n(¡Rejugado completado!)" if is_es else "\n(Replay completed!)"
				elif ep_id == 106:
					var cur_route = GameData.adventure_ep106_selected_route
					var r_info = GameData.get_adventure_route_info(106, cur_route)
					ep_title_display = "Johto Ep. VI - %s" % str(r_info.get("name_es" if is_es else "name", r_info.get("name", "Route")))
					if bonus_diamonds > 0:
						if cur_route == "subway":
							victory_title = "🎉 ¡SUBTERRÁNEO DE TRIGAL INVESTIGADO!" if is_es else "🎉 GOLDENROD TUNNEL CLEARED!"
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes!\n🔓 ¡Torre de Radio de Trigal desbloqueada!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds!\n🔓 Goldenrod Radio Tower Unlocked!") % bonus_diamonds
						elif cur_route == "radio_tower":
							victory_title = "🎉 ¡TORRE DE RADIO LIBERADA!" if is_es else "🎉 RADIO TOWER LIBERATED!"
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes!\n🔓 ¡Gimnasio Olivo desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds!\n🔓 Olivine Gym Unlocked!") % bonus_diamonds
						elif cur_route == "olivine_gym":
							victory_title = ("🎉 ¡EPISODIO CONQUISTADO! ¡%s OBTENIDA!" if is_es else "🎉 EPISODE CONQUERED! %s WON!") % badge_str.to_upper()
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes y 🏅 %s!\n🔓 ¡Episodio VII (Fredo) desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds & 🏅 %s!\n🔓 Episode VII (Pryce) Unlocked!") % [bonus_diamonds, badge_str]
					else:
						first_clear_text = "\n(Ruta ya superada - ¡Rejugado completado!)" if is_es else "\n(Route already cleared - replay completed!)"
				elif ep_id == 107:
					var cur_route = GameData.adventure_ep107_selected_route
					var r_info = GameData.get_adventure_route_info(107, cur_route)
					ep_title_display = "Johto Ep. VII - %s" % str(r_info.get("name_es" if is_es else "name", r_info.get("name", "Route")))
					if bonus_diamonds > 0:
						if cur_route == "rocket_hideout":
							victory_title = "🎉 ¡GUARIDA TEAM ROCKET INFILTRADA JUNTO A LANCE!" if is_es else "🎉 TEAM ROCKET HQ INFILTRATED WITH LANCE!"
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes!\n🔓 ¡Gimnasio Caoba desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds!\n🔓 Mahogany Gym Unlocked!") % bonus_diamonds
						elif cur_route == "mahogany_gym":
							victory_title = ("🎉 ¡EPISODIO CONQUISTADO! ¡%s OBTENIDA!" if is_es else "🎉 EPISODE CONQUERED! %s WON!") % badge_str.to_upper()
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes y 🏅 %s!\n🔓 ¡Episodio VIII (Ciudad Endrino) desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds & 🏅 %s!\n🔓 Episode VIII (Blackthorn City) Unlocked!") % [bonus_diamonds, badge_str]
					else:
						first_clear_text = "\n(Ruta ya superada - ¡Rejugado completado!)" if is_es else "\n(Route already cleared - replay completed!)"
				elif ep_id == 108:
					var cur_route = GameData.adventure_ep108_selected_route
					var r_info = GameData.get_adventure_route_info(108, cur_route)
					ep_title_display = "Johto Ep. VIII - %s" % str(r_info.get("name_es" if is_es else "name", r_info.get("name", "Route")))
					if bonus_diamonds > 0:
						if cur_route == "ice_path":
							victory_title = "🎉 ¡RUTA HELADA ATRAVESADA!" if is_es else "🎉 ICE PATH CONQUERED!"
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes!\n🔓 ¡Gimnasio Endrino desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds!\n🔓 Blackthorn Gym Unlocked!") % bonus_diamonds
						elif cur_route == "blackthorn_gym":
							victory_title = "🎉 ¡GIMNASIO ENDRINO SUPERADO!" if is_es else "🎉 BLACKTHORN GYM CONQUERED!"
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes!\n🔓 ¡Santuario de la Guarida Dragón desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds!\n🔓 Dragon's Den Shrine Unlocked!") % bonus_diamonds
						elif cur_route == "dragon_den":
							victory_title = "🏆 ¡CAMPAÑA JOHTO CONQUISTADA! ¡MEDALLA DRAGÓN OBTENIDA!" if is_es else "🏆 CAMPAIGN JOHTO CONQUERED! RISING BADGE WON!"
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes y 🏅 %s!\n👑 ¡HAS CONQUISTADO TODAS LAS MEDALLAS DE JOHTO!\n🌊 ¡El evento especial 'El Lago de la Furia' ahora está disponible!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds & 🏅 %s!\n👑 YOU HAVE CONQUERED ALL JOHTO BADGES!\n🌊 Special event 'Lake of Rage' is now available!") % [bonus_diamonds, badge_str]
					else:
						first_clear_text = "\n(Ruta ya superada - ¡Rejugado completado!)" if is_es else "\n(Route already cleared - replay completed!)"
				elif ep_id == 204:
					var cur_route = GameData.adventure_ep204_selected_route
					var r_info = GameData.get_adventure_route_info(204, cur_route)
					ep_title_display = "Hoenn Ep. IV - %s" % str(r_info.get("name_es" if is_es else "name", r_info.get("name", "Route")))
					if bonus_diamonds > 0:
						if cur_route == "jagged_pass":
							victory_title = "🎉 DESFILADERO DEL MONTE CENIZO PACIFICADO!" if is_es else "🎉 JAGGED PASS & MT. CHIMNEY PACIFIED!"
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes!\n🔓 Gimnasio Lavacalda Desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds!\n🔓 Lavaridge Gym Unlocked!") % bonus_diamonds
						elif cur_route == "lavaridge_gym":
							var b_name = stage_info.get("badge_name_es" if is_es else "badge_name", badge_str)
							victory_title = ("🎉 ¡EPISODIO CONQUISTADO! ¡%s OBTENIDA!" if is_es else "🎉 EPISODE CONQUERED! %s WON!") % b_name.to_upper()
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes & 🏅 %s!\n🔓 Episodio V (Norman) Desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds & 🏅 %s!\n🔓 Episode V (Norman) Unlocked!") % [bonus_diamonds, b_name]
					else:
						first_clear_text = "\n(Ruta ya superada - ¡Rejugado completado!)" if is_es else "\n(Route already cleared - replay completed!)"
				elif ep_id == 206:
					var cur_route = GameData.adventure_ep206_selected_route
					var r_info = GameData.get_adventure_route_info(206, cur_route)
					ep_title_display = "Hoenn Ep. VI - %s" % str(r_info.get("name_es" if is_es else "name", r_info.get("name", "Route")))
					if bonus_diamonds > 0:
						if cur_route == "weather_institute":
							victory_title = "🎉 INSTITUTO METEOROLÓGICO RESCATADO!" if is_es else "🎉 WEATHER INSTITUTE RESCUED!"
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes!\n🔓 Gimnasio Arborada Desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds!\n🔓 Fortree Gym Unlocked!") % bonus_diamonds
						elif cur_route == "fortree_gym":
							var b_name = stage_info.get("badge_name_es" if is_es else "badge_name", badge_str)
							victory_title = ("🎉 ¡EPISODIO CONQUISTADO! ¡%s OBTENIDA!" if is_es else "🎉 EPISODE CONQUERED! %s WON!") % b_name.to_upper()
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes & 🏅 %s!\n🔓 Episodio VII (Vito y Leti) Desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds & 🏅 %s!\n🔓 Episode VII (Tate & Liza) Unlocked!") % [bonus_diamonds, b_name]
					else:
						first_clear_text = "\n(Ruta ya superada - ¡Rejugado completado!)" if is_es else "\n(Route already cleared - replay completed!)"
				elif ep_id == 208:
					var cur_route = GameData.adventure_ep208_selected_route
					var r_info = GameData.get_adventure_route_info(208, cur_route)
					ep_title_display = "Hoenn Ep. VIII - %s" % str(r_info.get("name_es" if is_es else "name", r_info.get("name", "Route")))
					if bonus_diamonds > 0:
						if cur_route == "cave_of_origin":
							victory_title = "🎉 TITANES PRIMIGENIOS APACIGUADOS!" if is_es else "🎉 PRIMAL TITANS PACIFIED!"
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes!\n🔓 Pilar Celeste Desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds!\n🔓 Sky Pillar Unlocked!") % bonus_diamonds
						elif cur_route == "sky_pillar":
							victory_title = "🎉 PILAR CELESTE CONQUISTADO!" if is_es else "🎉 SKY PILLAR CONQUERED!"
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes!\n🔓 Gimnasio Arrecípolis Desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds!\n🔓 Sootopolis Gym Unlocked!") % bonus_diamonds
						elif cur_route == "sootopolis_gym":
							var b_name = stage_info.get("badge_name_es" if is_es else "badge_name", badge_str)
							victory_title = ("🏆 ¡CAMPAÑA HOENN CONQUISTADA! ¡%s OBTENIDA!" if is_es else "🏆 CAMPAIGN HOENN CONQUERED! %s WON!") % b_name.to_upper()
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes & 🏅 %s!\n👑 ¡HAS CONQUISTADO TODAS LAS MEDALLAS DE HOENN!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds & 🏅 %s!\n👑 YOU HAVE CONQUERED ALL HOENN BADGES!") % [bonus_diamonds, b_name]
					else:
						first_clear_text = "\n(Ruta ya superada - ¡Rejugado completado!)" if is_es else "\n(Route already cleared - replay completed!)"
				elif ep_id == 304:
					var cur_route = GameData.adventure_ep304_selected_route
					var r_info = GameData.get_adventure_route_info(304, cur_route)
					ep_title_display = "Sinnoh Ep. IV - %s" % str(r_info.get("name_es" if is_es else "name", r_info.get("name", "Route")))
					if bonus_diamonds > 0:
						if cur_route == "great_marsh":
							victory_title = "🎉 ¡GRAN PANTANAL EXPLORADO!" if is_es else "🎉 GREAT MARSH SAFARI CONQUERED!"
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes!\n🔓 Gimnasio Pradera Desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds!\n🔓 Pastoria Gym Unlocked!") % bonus_diamonds
						elif cur_route == "pastoria_gym":
							var b_name = stage_info.get("badge_name_es" if is_es else "badge_name", badge_str)
							victory_title = ("🎉 ¡EPISODIO CONQUISTADO! ¡%s OBTENIDA!" if is_es else "🎉 EPISODE CONQUERED! %s WON!") % b_name.to_upper()
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes & 🏅 %s!\n🔓 Episodio V (Fantina) Desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds & 🏅 %s!\n🔓 Episode V (Fantina) Unlocked!") % [bonus_diamonds, b_name]
					else:
						first_clear_text = "\n(Ruta ya superada - ¡Rejugado completado!)" if is_es else "\n(Route already cleared - replay completed!)"
				elif ep_id == 306:
					var cur_route = GameData.adventure_ep306_selected_route
					var r_info = GameData.get_adventure_route_info(306, cur_route)
					ep_title_display = "Sinnoh Ep. VI - %s" % str(r_info.get("name_es" if is_es else "name", r_info.get("name", "Route")))
					if bonus_diamonds > 0:
						if cur_route == "iron_island":
							victory_title = "🎉 ¡EXPEDICIÓN DE ISLA HIERRO COMPLETADA!" if is_es else "🎉 IRON ISLAND EXPEDITION COMPLETED!"
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes!\n🔓 Gimnasio Canal Desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds!\n🔓 Canalave Gym Unlocked!") % bonus_diamonds
						elif cur_route == "canalave_gym":
							var b_name = stage_info.get("badge_name_es" if is_es else "badge_name", badge_str)
							victory_title = ("🎉 ¡EPISODIO CONQUISTADO! ¡%s OBTENIDA!" if is_es else "🎉 EPISODE CONQUERED! %s WON!") % b_name.to_upper()
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes & 🏅 %s!\n🔓 Episodio VII (Inverna) Desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds & 🏅 %s!\n🔓 Episode VII (Candice) Unlocked!") % [bonus_diamonds, b_name]
					else:
						first_clear_text = "\n(Ruta ya superada - ¡Rejugado completado!)" if is_es else "\n(Route already cleared - replay completed!)"
				elif ep_id == 308:
					var cur_route = GameData.adventure_ep308_selected_route
					var r_info = GameData.get_adventure_route_info(308, cur_route)
					ep_title_display = "Sinnoh Ep. VIII - %s" % str(r_info.get("name_es" if is_es else "name", r_info.get("name", "Route")))
					if bonus_diamonds > 0:
						if cur_route == "spear_pillar":
							victory_title = "🎉 ¡COLUMNA LANZA Y DIALGA APACIGUADOS!" if is_es else "🎉 SPEAR PILLAR & DIALGA PACIFIED!"
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes!\n🔓 Gimnasio Marina Desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds!\n🔓 Sunyshore Gym Unlocked!") % bonus_diamonds
						elif cur_route == "sunyshore_gym":
							var b_name = stage_info.get("badge_name_es" if is_es else "badge_name", badge_str)
							victory_title = ("🏆 ¡CAMPAÑA SINNOH CONQUISTADA! ¡%s OBTENIDA!" if is_es else "🏆 CAMPAIGN SINNOH CONQUERED! %s WON!") % b_name.to_upper()
							first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes & 🏅 %s!\n👑 ¡HAS CONQUISTADO TODAS LAS MEDALLAS DE SINNOH!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds & 🏅 %s!\n👑 YOU HAVE CONQUERED ALL SINNOH BADGES!") % [bonus_diamonds, b_name]
					else:
						first_clear_text = "\n(Ruta ya superada - ¡Rejugado completado!)" if is_es else "\n(Route already cleared - replay completed!)"
				else:
					if bonus_diamonds > 0:
						first_clear_text = ("\n🎁 RECOMPENSA PRIMERA VICTORIA: +💎 %d Diamantes!\n🔓 ¡Episodio %d Desbloqueado!" if is_es else "\n🎁 FIRST CLEAR BONUS: +💎 %d Diamonds!\n🔓 Episode %d Unlocked!") % [bonus_diamonds, next_ep_id]
					else:
						first_clear_text = "\n(Episodio ya superado - ¡Rejugado completado!)" if is_es else "\n(Episode already cleared - replay completed!)"
					
				# Reiniciar progreso del run del episodio al terminar para evitar farmear al jefe
				GameData.reset_adventure_episode(ep_id)
				GameData.last_adventure_episode_conquered = true
				GameData.save_profile()
				show_game_over(
					victory_title,
					("¡Derrotaste a %s y conquistaste %s!%s%s%s\nOro final: %d G | Diamantes totales: 💎 %d%s\n¡Felicidades por tu gran victoria!" if is_es else "You defeated %s and conquered %s!%s%s%s\nFinal Gold: %d G | Total Diamonds: 💎 %d%s\nCongratulations on your grand victory!") % [
						trainer_name,
						ep_title_display,
						outro_msg,
						first_clear_text,
						loot_details,
						GameData.get_active_campaign_gold(),
						GameData.player_diamonds,
						evo_msg
					]
				)
			else:
				# Stages 1, 2, 3
				GameData.adventure_current_stage += 1
				GameData.save_profile()
				show_game_over(
					("⚔️ ¡VICTORIA SOBRE %s!" if is_es else "⚔️ VICTORY OVER %s!") % trainer_name.to_upper(),
					("¡Victoria en la Etapa %d / %d!%s%s\nOro actual: %d G | Diamantes totales: 💎 %d\n⚠️ Tus Pokémon NO se curan automáticamente.%s\nVisita la tienda del campamento para prepararte para el siguiente combate." if is_es else "Victory in Stage %d / %d!%s%s\nCurrent Gold: %d G | Total Diamonds: 💎 %d\n⚠️ Your Pokémon do NOT heal automatically.%s\nVisit the camp shop to prepare for the next battle.") % [
						cur_stage,
						total_stages,
						outro_msg,
						loot_details,
						GameData.get_active_campaign_gold(),
						GameData.player_diamonds,
						evo_msg
					]
				)
		elif GameData.campaign_submode == "CHAOS":
			var is_es = GameData.is_spanish()
			var cur_match = GameData.chaos_match_number
			var match_info = GameData.get_chaos_match_info(cur_match)
			var base_gold = int(match_info.get("reward_gold", 0))
			var total_gold_won = combat_earned_gold + base_gold
			var total_diamonds_won = combat_earned_diamonds
			GameData.add_active_campaign_gold(total_gold_won)
			if total_diamonds_won > 0:
				GameData.player_diamonds += total_diamonds_won
			
			var loot_details = ("\n💰 Botín de combate: +%d G" if is_es else "\n💰 Combat Loot: +%d G") % total_gold_won
			if total_diamonds_won > 0:
				loot_details += (" & 💎 +%d Diamantes" if is_es else " & 💎 +%d Diamonds") % total_diamonds_won
			
			if match_info.get("is_boss", false):
				# Final Boss battle (Crystal Onix)
				if boss_damage_taken_total > GameData.chaos_boss_damage_record:
					GameData.chaos_boss_damage_record = boss_damage_taken_total
				GameData.chaos_last_played_date = Time.get_date_string_from_system()
				var mined_diamonds = get_boss_diamond_rewards_for_damage(boss_damage_taken_total)
				GameData.reset_chaos_odyssey()
				GameData.save_profile()
				show_game_over(
					"💎 ¡PRUEBA DE CRYSTAL ONIX COMPLETADA!" if is_es else "💎 CRYSTAL ONIX TRIAL COMPLETED!",
					("¡Enfrentaste al invencible Boss Crystal Onix!\n\n💥 Daño infligido: %d DMG\n💎 Diamantes minados: +%d Diamantes (Rango 20-50)\n🏆 Récord máximo: %d DMG\n\nLímite diario alcanzado. ¡Vuelve mañana para otro intento!" if is_es else "You faced the invincible Boss Crystal Onix!\n\n💥 Damage Mined: %d DMG\n💎 Diamonds Mined: +%d Diamonds! (20-50 Range)\n🏆 Highest Boss Record: %d DMG\n\nDaily limit reached. Come back tomorrow for another run!") % [
						boss_damage_taken_total,
						mined_diamonds,
						GameData.chaos_boss_damage_record
					]
				)
			else:
				# Trials 1 - 6
				GameData.chaos_match_number += 1
				GameData.current_chaos_rival_team.clear()
				GameData.current_chaos_rival_match = -1
				GameData.save_profile()
				show_game_over(
					("⚔️ ¡PRUEBA DEL CAOS %d SUPERADA!" if is_es else "⚔️ CHAOS TRIAL %d CONQUERED!") % cur_match,
					("¡Victoria contra los contendientes legendarios!%s\nOro actual: %d G | Diamantes totales: 💎 %d\n⚠️ Tus Pokémon NO se curan automáticamente.%s\n¡Visita la tienda del campamento para prepararte para la Prueba %d!" if is_es else "Victory against the legendary contenders!%s\nCurrent Gold: %d G | Total Diamonds: 💎 %d\n⚠️ Your Pokémon do NOT heal automatically.%s\nVisit the camp shop to prepare for Trial %d!") % [
						loot_details,
						GameData.get_active_campaign_gold(),
						GameData.player_diamonds,
						evo_msg,
						GameData.chaos_match_number
					]
				)
		elif GameData.campaign_submode == "LAKE_OF_RAGE":
			if combat_earned_gold > 0:
				GameData.add_active_campaign_gold(combat_earned_gold)
			if combat_earned_diamonds > 0:
				GameData.player_diamonds += combat_earned_diamonds
			GameData.complete_lake_of_rage()
			var lake_diamonds = GameData.scale_reward_by_difficulty(GameData.LAKE_OF_RAGE_REWARD_DIAMONDS, win_diff, false)
			GameData.player_diamonds += lake_diamonds
			GameData.save_profile()
			show_game_over(
				"🌊 ¡EL LAGO DE LA FURIA HA SIDO PACIFICADO!",
				"¡Has derrotado al colosal Gyarados Rojo Enfurecido en una batalla legendaria!\n\n👑 RECOMPENSA EXCLUSIVA: ¡Carta de Gyarados Rojo (Legendary ⭐) añadida a tu colección!\n💎 +%d Diamantes de bonificación.\n\nEl evento ha quedado completado permanentemente." % lake_diamonds
			)
		elif GameData.campaign_submode == "PSYCHIC_DUEL":
			if combat_earned_gold > 0:
				GameData.add_active_campaign_gold(combat_earned_gold)
			if combat_earned_diamonds > 0:
				GameData.player_diamonds += combat_earned_diamonds
			var cur_round = GameData.psychic_duel_current_round
			if cur_round >= 3:
				var was_first_clear = not GameData.psychic_duel_first_clear_claimed
				GameData.complete_psychic_duel()
				if was_first_clear:
					var scaled_pd_d = GameData.scale_reward_by_difficulty(GameData.PSYCHIC_DUEL_REWARD_DIAMONDS, win_diff, false)
					var pd_delta = scaled_pd_d - GameData.PSYCHIC_DUEL_REWARD_DIAMONDS
					if pd_delta != 0:
						GameData.player_diamonds = maxi(0, GameData.player_diamonds + pd_delta)
						GameData.save_profile()
					show_game_over(
						"🔮 ¡DUELO CONTRA LOS PSÍQUICOS SUPERADO!",
						"¡Has derrotado a Mewtwo Enfurecido y conquistado las 3 rondas del evento!\n\n👑 ¡RECOMPENSAS DE PRIMERA VICTORIA!\n💎 +%d Diamantes (Total: %d)\n🥄 Cuchara Torcida (Twisted Spoon): El PKMN que lleva este objeto provoca +2 DMG con cualquier Move Psíquico.\n\n¡Ambos premios han sido añadidos a tu colección e inventario!" % [
							scaled_pd_d,
							GameData.player_diamonds
						]
					)
				else:
					show_game_over(
						"🔮 ¡DUELO CONTRA LOS PSÍQUICOS SUPERADO!",
						"¡Has vuelto a derrotar al colosal Mewtwo Enfurecido y superado el desafío psíquico!\n\n¡Victoria legendaria!"
					)
			else:
				GameData.psychic_duel_player_team_state.clear()
				for p in player_team:
					GameData.psychic_duel_player_team_state.append(GameData.normalize_campaign_pokemon_state({
						"id": p.id,
						"name": p.name,
						"stage": p.stage,
						"type": p.type,
						"speed": p.speed,
						"texture_path": p.texture_path,
						"current_hp": max(0, p.current_hp),
						"max_hp": p.max_hp,
						"current_exp": int(p.current_exp),
						"max_exp": GameData.get_pokemon_required_exp(p.id),
						"burn_turns": 0,
						"is_poisoned": false,
						"is_flinched": false,
						"held_item": p.held_item
					}))
				GameData.psychic_duel_current_round += 1
				GameData.save_profile()
				var next_enemy_desc = "Mew Místico" if cur_round == 1 else "Mewtwo Enfurecido (Boss 280 HP)"
				var pd_loot = ("\n💰 Botín de combate: +%d G" % combat_earned_gold) if combat_earned_gold > 0 else ""
				if combat_earned_diamonds > 0:
					pd_loot += " & 💎 +%d" % combat_earned_diamonds
				show_game_over(
					"🔮 ¡RONDA %d SUPERADA!" % cur_round,
					"¡Has vencido en la Ronda %d del Duelo Psíquico!%s\n\nTu equipo mantiene su vitalidad para el siguiente combate.\nPuedes usar objetos curativos en el campamento o continuar al combate contra: %s." % [
						cur_round,
						pd_loot,
						next_enemy_desc
					]
				)
		elif GameData.campaign_submode == "CELESTIAL_FLIGHT":
			if combat_earned_gold > 0:
				GameData.add_active_campaign_gold(combat_earned_gold)
			if combat_earned_diamonds > 0:
				GameData.player_diamonds += combat_earned_diamonds
			var cur_round = GameData.celestial_flight_current_round
			if cur_round >= 3:
				var was_first_clear = not GameData.celestial_flight_first_clear_claimed
				GameData.complete_celestial_flight()
				if was_first_clear:
					var scaled_cf_d = GameData.scale_reward_by_difficulty(GameData.CELESTIAL_FLIGHT_REWARD_DIAMONDS, win_diff, false)
					var cf_delta = scaled_cf_d - GameData.CELESTIAL_FLIGHT_REWARD_DIAMONDS
					if cf_delta != 0:
						GameData.player_diamonds = maxi(0, GameData.player_diamonds + cf_delta)
						GameData.save_profile()
					show_game_over(
						"🪽 ¡EL VUELO CELESTIAL SUPERADO!",
						"¡Has derrotado a los Señores Celestiales Lugia y Ho-Oh y conquistado las 3 rondas del evento!\n\n👑 ¡RECOMPENSAS DE PRIMERA VICTORIA!\n💎 +%d Diamantes (Total: %d)\n⚡ Garra Rápida (Quick Claw): El PKMN que lleva este objeto tiene 25%% de probabilidad de actuar primero sin importar su Velocidad.\n\n¡Ambos premios han sido añadidos a tu colección e inventario!" % [
							scaled_cf_d,
							GameData.player_diamonds
						]
					)
				else:
					show_game_over(
						"🪽 ¡EL VUELO CELESTIAL SUPERADO!",
						"¡Has vuelto a derrotar a Lugia y Ho-Oh superando el majestuoso Vuelo Celestial!\n\n¡Victoria legendaria!"
					)
			else:
				GameData.celestial_flight_player_team_state.clear()
				for p in player_team:
					GameData.celestial_flight_player_team_state.append(GameData.normalize_campaign_pokemon_state({
						"id": p.id,
						"name": p.name,
						"stage": p.stage,
						"type": p.type,
						"speed": p.speed,
						"texture_path": p.texture_path,
						"current_hp": max(0, p.current_hp),
						"max_hp": p.max_hp,
						"current_exp": int(p.current_exp),
						"max_exp": GameData.get_pokemon_required_exp(p.id),
						"burn_turns": 0,
						"is_poisoned": false,
						"is_flinched": false,
						"held_item": p.held_item
					}))
				GameData.celestial_flight_current_round += 1
				GameData.save_profile()
				var next_enemy_desc = "Trío de Aves Legendarias (Articuno, Zapdos y Moltres)" if cur_round == 1 else "Señores Celestiales: Lugia & Ho-Oh (Bosses)"
				var cf_loot = ("\n💰 Botín de combate: +%d G" % combat_earned_gold) if combat_earned_gold > 0 else ""
				if combat_earned_diamonds > 0:
					cf_loot += " & 💎 +%d" % combat_earned_diamonds
				show_game_over(
					"🪽 ¡RONDA %d SUPERADA!" % cur_round,
					"¡Has vencido en la Ronda %d de El Vuelo Celestial!%s\n\nTu equipo mantiene su vitalidad para el siguiente combate.\nPuedes usar objetos curativos en el campamento o continuar al combate contra: %s." % [
						cur_round,
						cf_loot,
						next_enemy_desc
					]
				)
		elif GameData.campaign_submode == "PRIMAL_CALL":
			if combat_earned_gold > 0:
				GameData.add_active_campaign_gold(combat_earned_gold)
			if combat_earned_diamonds > 0:
				GameData.player_diamonds += combat_earned_diamonds
			var cur_round = GameData.primal_call_current_round
			if cur_round >= 4:
				var was_first_clear = not GameData.primal_call_first_clear_claimed
				GameData.complete_primal_call()
				if was_first_clear:
					var scaled_pc_d = GameData.scale_reward_by_difficulty(GameData.PRIMAL_CALL_REWARD_DIAMONDS, win_diff, false)
					var pc_delta = scaled_pc_d - GameData.PRIMAL_CALL_REWARD_DIAMONDS
					if pc_delta != 0:
						GameData.player_diamonds = maxi(0, GameData.player_diamonds + pc_delta)
						GameData.save_profile()
					show_game_over(
						"🌋 ¡LLAMADO PRIMIGENIO SUPERADO!",
						"¡Has derrotado a Rayquaza y Deoxys y conquistado las 4 rondas del evento!\n\n👑 ¡RECOMPENSAS DE PRIMERA VICTORIA!\n💎 +%d Diamantes (Total: %d)\n👓 Lentes Especiales (Wise Glasses): El PKMN que lleva este objeto aumenta +1 DMG en cualquier Move que utilice.\n\n¡Ambos premios han sido añadidos a tu colección e inventario!" % [
							scaled_pc_d,
							GameData.player_diamonds
						]
					)
				else:
					show_game_over(
						"🌋 ¡LLAMADO PRIMIGENIO SUPERADO!",
						"¡Has vuelto a triunfar sobre las fuerzas primigenias de Hoenn!\n\n¡Victoria legendaria!"
					)
			else:
				GameData.primal_call_player_team_state.clear()
				for p in player_team:
					GameData.primal_call_player_team_state.append(GameData.normalize_campaign_pokemon_state({
						"id": p.id,
						"name": p.name,
						"stage": p.stage,
						"type": p.type,
						"speed": p.speed,
						"texture_path": p.texture_path,
						"current_hp": max(0, p.current_hp),
						"max_hp": p.max_hp,
						"current_exp": int(p.current_exp),
						"max_exp": GameData.get_pokemon_required_exp(p.id),
						"burn_turns": 0,
						"is_poisoned": false,
						"is_flinched": false,
						"held_item": p.held_item
					}))
				GameData.primal_call_current_round += 1
				GameData.save_profile()
				var next_enemy_desc = "Team Aqua" if cur_round == 1 else ("Dúo Primigenio: Kyogre & Groudon" if cur_round == 2 else "Señores del Cosmos: Rayquaza & Deoxys (Boss Final)")
				var pc_loot = ("\n💰 Botín de combate: +%d G" % combat_earned_gold) if combat_earned_gold > 0 else ""
				if combat_earned_diamonds > 0:
					pc_loot += " & 💎 +%d" % combat_earned_diamonds
				show_game_over(
					"🌋 ¡RONDA %d SUPERADA!" % cur_round,
					"¡Has vencido en la Ronda %d de El Llamado Primigenio!%s\n\nTu equipo mantiene su vitalidad para el siguiente combate.\nPuedes usar objetos curativos en el campamento o continuar al combate contra: %s." % [
						cur_round,
						pc_loot,
						next_enemy_desc
					]
				)
		elif GameData.campaign_submode == "CHAMPIONSHIP":
			var cur_match = GameData.championship_match_number
			var phase_diamonds = GameData.scale_reward_by_difficulty(GameData.CHAMPIONSHIP_DIAMOND_REWARDS[cur_match - 1], win_diff, false)
			GameData.player_diamonds += phase_diamonds
			combat_earned_gold = 0
			
			if cur_match >= 5:
				var was_first_clear = not GameData.championship_first_clear_claimed
				if is_ranked_win:
					GameData.record_championship_victory(player_team)
				else:
					GameData.championship_first_clear_claimed = true
				GameData.reset_championship_league(false)
				GameData.championship_player_team_state.clear()
				GameData.save_profile()
				
				if was_first_clear:
					show_game_over(
						"👑 ¡CAMPEÓN DE LA LIGA POKÉMON!",
						"¡Increíble hazaña! Has derrotado a los 4 miembros del Alto Mando y al Campeón Rival.\n\n🏆 Tu equipo ha sido inmortalizado en el Historial de Campeones.\n💎 +%d Diamantes (Total: %d)\n\n🎁 ¡RECOMPENSAS DE PRIMERA VICTORIA!\n• 🍎 Leftovers (Restos): El portador recupera 1/8 de HP al inicio de cada turno.\n• 🐉 Dragon Fang (Colmillo Dragón): Si el portador es Dragón, siempre ataca con ventaja de tipo.\n\n¡Completado por hoy! Vuelve mañana para un nuevo desafío." % [
							phase_diamonds,
							GameData.player_diamonds
						]
					)
				else:
					show_game_over(
						"👑 ¡CAMPEÓN DE LA LIGA POKÉMON!",
						"¡Felicidades, Campeón! Has conquistado la Liga de Campeonato del día de hoy.\n\n🏆 Tu equipo ha sido registrado en el Historial de Campeones.\n💎 +%d Diamantes (Total: %d)\n\n(Límite diario alcanzado: ¡Vuelve mañana para enfrentar a otros miembros del Alto Mando y Campeón!)" % [
							phase_diamonds,
							GameData.player_diamonds
						]
					)
			else:
				GameData.championship_match_number += 1
				GameData.save_profile()
				var next_info = GameData.get_championship_match_info(GameData.championship_match_number)
				var next_name = next_info.get("trainer_name", "Rival")
				var is_champ_next = next_info.get("is_champion", false)
				var next_str = "👑 Combate Final contra el Campeón" if is_champ_next else "Alto Mando %s" % next_name
				show_game_over(
					"🏆 FASE %d SUPERADA!" % cur_match,
					"¡Has vencido a tu oponente!\n\n💎 Recompensa: +%d Diamantes (Total: %d)\n💰 Recompensa de Oro: 0 G (Modo sin oro)\n\n¡Prepárate en el campamento para la siguiente fase: %s!" % [
						phase_diamonds,
						GameData.player_diamonds,
						next_str
					]
				)
		else:
			# Modo Torneo (Pokémon Stadium)
			var is_es = GameData.is_spanish()
			var current_match = GameData.campaign_match_number
			var match_info = GameData.get_tournament_match_info(current_match)
			var already_claimed = GameData.is_tournament_match_reward_claimed_today(current_match)
			var base_gold = 0
			var milestone_diamonds = 0
			if not already_claimed:
				base_gold = GameData.scale_reward_by_difficulty(int(match_info.get("reward_gold", 0)), win_diff, false)
				milestone_diamonds = GameData.scale_reward_by_difficulty(int(match_info.get("reward_diamonds", 0)), win_diff, false)
				GameData.claim_tournament_match_reward_today(current_match)
				
			var total_gold_won = combat_earned_gold + base_gold
			var total_diamonds_won = combat_earned_diamonds + milestone_diamonds
				
			GameData.add_active_campaign_gold(total_gold_won)
			if total_diamonds_won > 0:
				GameData.player_diamonds += total_diamonds_won
				
			var loot_details = ("\n💰 Botín de combate: +%d G" if is_es else "\n💰 Combat Loot: +%d G") % combat_earned_gold
			if combat_earned_diamonds > 0:
				loot_details += (" & 💎 +%d Diamantes" if is_es else " & 💎 +%d Diamonds") % combat_earned_diamonds
			if base_gold > 0:
				loot_details += (" (+%d G por superar combate)" if is_es else " (+%d G Stage Clear)") % base_gold
			if milestone_diamonds > 0:
				loot_details += (" (+💎 %d Bono de fase!)" if is_es else " (+💎 %d Phase Bonus!)") % milestone_diamonds
			if already_claimed:
				loot_details += "\n(Recompensa diaria ya reclamada hoy - solo botín por KO)" if is_es else "\n(Daily stage reward already claimed today - Pokémon KO loot only)"
				
			var raw_phase = str(match_info.get("phase_name", "Tournament"))
			var phase_es_map = {
				"Classification": "CLASIFICACIÓN",
				"Elimination": "ELIMINATORIA",
				"Grand Finale": "GRAN FINAL",
				"Champion Match": "COMBATE DE CAMPEÓN"
			}
			var phase_display = phase_es_map.get(raw_phase, raw_phase.to_upper()) if is_es else raw_phase.to_upper()
			GameData.campaign_match_number += 1
			
			if GameData.campaign_match_number > GameData.TOURNAMENT_TOTAL_MATCHES:
				var champ_won = GameData.get_active_stadium_champion()
				var champ_disp = str(champ_won.get("name_es" if is_es else "name_en", "Campeón de la Liga" if is_es else "League Champion"))
				if is_ranked_win:
					GameData.stats_tournaments_won += 1
					GameData.record_stadium_tournament_completed()
				GameData.save_profile()
				show_game_over(
					"👑 ¡CAMPEÓN DEL POKÉMON STADIUM!" if is_es else "👑 POKÉMON STADIUM CHAMPION!",
					("¡Conquistaste los %d combates y derrotaste a %s en el Combate de Campeón!%s\nOro final: %d G | Diamantes totales: 💎 %d%s\n¡Honor y gloria para tu equipo campeón!" if is_es else "You conquered all %d battles and defeated %s in the Champion Match!%s\nFinal Gold: %d G | Total Diamonds: 💎 %d%s\nHonor and glory to your champion team!") % [
						GameData.TOURNAMENT_TOTAL_MATCHES,
						champ_disp,
						loot_details,
						GameData.campaign_gold,
						GameData.player_diamonds,
						evo_msg
					]
				)
			elif current_match == 9:
				var next_champ = GameData.get_active_stadium_champion()
				var nc_name = str(next_champ.get("name_es" if is_es else "name_en", "League Champion"))
				var nc_ace = str(next_champ.get("ace_name", "Ace"))
				GameData.save_profile()
				show_game_over(
					"🌟 ¡GRAN FINAL SUPERADA!" if is_es else "🌟 GRAND FINALE COMPLETE!",
					("¡Victoria en el Combate %d / %d!%s\nOro actual: %d G | Diamantes totales: 💎 %d\n⚠️ Tus Pokémon NO se curan automáticamente.%s\n👑 ¡Prepárate en el Campamento para el Combate Final contra %s (Insignia %s Lv.10 Foil)!" if is_es else "Victory in Battle %d / %d!%s\nCurrent Gold: %d G | Total Diamonds: 💎 %d\n⚠️ Your Pokémon do NOT heal automatically.%s\n👑 Prepare at Camp for the Final Champion Match vs %s (%s Lv.10 Foil Ace)!") % [
						current_match,
						GameData.TOURNAMENT_TOTAL_MATCHES,
						loot_details,
						GameData.campaign_gold,
						GameData.player_diamonds,
						evo_msg,
						nc_name,
						nc_ace
					]
				)
			elif int(match_info.get("match_in_phase", 0)) == 3:
				GameData.save_profile()
				show_game_over(
					("🌟 ¡FASE %s COMPLETADA!" if is_es else "🌟 %s PHASE COMPLETE!") % phase_display,
					("¡Victoria en el Combate %d / %d!%s\nOro actual: %d G | Diamantes totales: 💎 %d\n⚠️ Tus Pokémon NO se curan automáticamente.%s\n¡Prepárate en el Campamento para la Fase %d!" if is_es else "Victory in Battle %d / %d!%s\nCurrent Gold: %d G | Total Diamonds: 💎 %d\n⚠️ Your Pokémon do NOT heal automatically.%s\nPrepare for Phase %d at the Camp!") % [
						current_match,
						GameData.TOURNAMENT_TOTAL_MATCHES,
						loot_details,
						GameData.campaign_gold,
						GameData.player_diamonds,
						evo_msg,
						int(match_info.get("phase_num", 1)) + 1
					]
				)
			else:
				GameData.save_profile()
				show_game_over(
					("⚔️ ¡VICTORIA EN EL COMBATE %d / %d!" if is_es else "⚔️ VICTORY IN BATTLE %d / %d!") % [current_match, GameData.TOURNAMENT_TOTAL_MATCHES],
					("¡Victoria!%s\nOro actual: %d G | Diamantes totales: 💎 %d\n⚠️ Tus Pokémon NO se curan automáticamente.%s\nVisita la tienda y prepárate en el Campamento." if is_es else "Victory!%s\nCurrent Gold: %d G | Total Diamonds: 💎 %d\n⚠️ Your Pokémon do NOT heal automatically.%s\nVisit the shop and prepare at the camp.") % [
						loot_details,
						GameData.campaign_gold,
						GameData.player_diamonds,
						evo_msg
					]
				)
	else:
		if GameData.is_online_tourney_mode:
			var loot_txt = _finalize_online_tourney_battle(true)
			var opp_n = GameData.online_tourney_opponent_name if not GameData.online_tourney_opponent_name.is_empty() else GameData.online_rival_name
			show_game_over(
				GameData.tr_text("🏆 TOURNEY MATCH VICTORY!", "🏆 ¡VICTORIA EN TORNEO ONLINE!"),
				GameData.tr_text("You defeated %s!%s\n💚 Your team is healed and ready to evolve in Camp.", "¡Derrotaste a %s!%s\n💚 Tu equipo se curó por completo y está listo para evolucionar en el Campamento.") % [opp_n, loot_txt]
			)
		elif GameData.is_online_pvp:
			OnlineManager.stop_polling()
			GameData.online_return_to_rematch_lobby = (not _online_ended_by_forfeit and not OnlineManager.room_code.is_empty())
			GameData.save_profile()
			show_game_over(
				GameData.tr_text("🏆 ONLINE VICTORY!", "🏆 ¡VICTORIA ONLINE!"),
				GameData.tr_text("You defeated %s's entire team!", "¡Derrotaste a todo el equipo de %s!") % GameData.online_rival_name
			)
		elif GameData.is_pvp_mode:
			GameData.save_profile()
			show_game_over(
				GameData.tr_text("🏆 PLAYER 1 WINS!", "🏆 ¡JUGADOR 1 GANA!"),
				GameData.tr_text("Player 1 has defeated all of Player 2's Pokémon!", "¡El Jugador 1 ha derrotado a todos los Pokémon del Jugador 2!")
			)
		else:
			GameData.save_profile()
			show_game_over(
				GameData.tr_text("VICTORY!", "¡VICTORIA!"),
				GameData.tr_text("You defeated the rival team!", "¡Derrotaste al equipo rival!")
			)
func _resolve_battle_defeat(is_double_ko: bool = false) -> void:
	is_battle_over = true
	is_victory = false
	GameData.stats_battles_total += 1
	if GameData.is_online_pvp:
		GameData.stats_pvp_total += 1
	if not GameData.is_tutorial_mode:
		GameData.check_all_achievements()
		GameData.save_profile()
	if GameData.is_tutorial_mode and not GameData.is_campaign_mode:
		if GameData.tutorial_completed:
			GameData.is_tutorial_mode = false
			show_game_over(
				GameData.tr_text("💀 PRACTICE BATTLE OVER", "💀 FIN DEL COMBATE DE PRÁCTICA"),
				GameData.tr_text("Your Pokémon fainted during practice. You can try again anytime!", "¡Tu Pokémon se debilitó durante la práctica! Puedes intentarlo de nuevo cuando desees.")
			)
			return
		if GameData.tutorial_combat_phase == 1:
			show_game_over(
				GameData.tr_text("💀 COMBAT 1 DEFEATED", "💀 DERROTA EN COMBATE 1"),
				GameData.tr_text("Your Pokémon fainted! Tap Restart to try again and claim your Stage 1 evolution.", "¡Tu Pokémon se debilitó! Toca Reiniciar para intentarlo de nuevo y reclamar tu evolución Fase 1.")
			)
			return
		else:
			# Combat 2 complete (Defeat) -> Still completes tutorial and grants 5 diamonds per user spec!
			GameData.player_diamonds += 5
			GameData.tutorial_completed = true
			GameData.tutorial_reward_claimed = true
			GameData.tutorial_step = 6
			GameData.is_tutorial_mode = false
			GameData.just_completed_tutorial = true
			GameData.save_profile()
			show_game_over(
				GameData.tr_text("🎓 TUTORIAL COMPLETE!", "🎓 ¡TUTORIAL COMPLETADO!"),
				GameData.tr_text(
					"Great effort in advanced combat! You have finished your training.\n\n🎁 Final Reward: 💎 5 Diamonds!\n🔓 Adventure Mode, Pokémon Stadium, and the Full Lobby are now completely unlocked!",
					"¡Gran esfuerzo en el combate avanzado! Has finalizado tu entrenamiento.\n\n🎁 Recompensa Final: 💎 5 Diamantes.\n🔓 ¡El Modo Aventura, Pokémon Stadium y el Lobby completo ya están desbloqueados!"
				)
			)
			return
	if GameData.is_campaign_mode:
		# Conservar Oro y Diamantes obtenidos de los rivales derrotados en este combate
		if combat_earned_diamonds > 0:
			GameData.player_diamonds += combat_earned_diamonds
		if combat_earned_gold > 0:
			GameData.add_active_campaign_gold(combat_earned_gold)
		var kept_diamonds = GameData.player_diamonds
		var kept_gold = GameData.get_active_campaign_gold()
		var foes_ko_count = defeated_enemy_indices.size()
		
		var is_es_def = GameData.is_spanish()
		var preserved_msg = ""
		if combat_earned_diamonds > 0 or combat_earned_gold > 0:
			if is_es_def:
				var plural_es = "es" if foes_ko_count != 1 else ""
				var plural_der = "s" if foes_ko_count != 1 else ""
				preserved_msg = "\n💰 BOTÍN CONSERVADO: +%d G | 💎 +%d Diamantes (de %d rival%s derrotado%s)\nOro total: %d G | Diamantes totales: 💎 %d" % [
					combat_earned_gold,
					combat_earned_diamonds,
					foes_ko_count,
					plural_es,
					plural_der,
					kept_gold,
					kept_diamonds
				]
			else:
				preserved_msg = "\n💰 PRESERVED LOOT: +%d G | 💎 +%d Diamonds (from %d defeated foe%s)!\nTotal Gold: %d G | Total Diamonds: 💎 %d" % [
					combat_earned_gold,
					combat_earned_diamonds,
					foes_ko_count,
					"s" if foes_ko_count > 1 else "",
					kept_gold,
					kept_diamonds
				]
		else:
			preserved_msg = ("\n(Oro total: %d G | Diamantes totales: 💎 %d)" if is_es_def else "\n(Total Gold: %d G | Total Diamonds: 💎 %d)") % [kept_gold, kept_diamonds]
		if _is_coop_battle():
			_sync_coop_my_team_from_battle()
			var total_m_d = _CoopData.get_total_matches(GameData.coop_adventure_id)
			OnlineManager.finish_coop_battle_to_camp(false, GameData.coop_my_team_state, total_m_d)
			GameData.online_coop_return_to_camp = true
			GameData.save_profile()
			show_game_over(
				GameData.tr_text("💀 CO-OP TEAM DEFEATED", "💀 EQUIPO CO-OP DERROTADO"),
				(
					"¡Todo el equipo aliado cayó en el Combate %d/%d!%s\n\nRegresen al Campamento Compartido para usar Revive/Pociones y volver a intentarlo." if is_es_def else
					"Your combined allied team fell in Battle %d/%d!%s\n\nReturn to the Shared Camp to Revive/Heal and retry together."
				) % [GameData.coop_match_number, total_m_d, preserved_msg]
			)
			return
			
		if GameData.campaign_submode == "ADVENTURE":
			var ep_id = GameData.adventure_current_episode
			GameData.reset_adventure_episode(ep_id)
			GameData.save_profile()
			var defeat_title = ("⚔️ ¡DOBLE K.O. • DERROTA!" if is_double_ko else "💀 ¡DERROTA EN AVENTURA!") if is_es_def else ("⚔️ DOUBLE K.O. • DEFEAT!" if is_double_ko else "💀 DEFEATED IN ADVENTURE!")
			var defeat_body = ""
			if is_double_ko:
				defeat_body = ("¡Ambos bandos cayeron al mismo tiempo! Un entrenador no puede avanzar sin Pokémon conscientes.\nEl progreso del episodio se reinició, ¡pero tu Oro (G) y Diamantes están a salvo!%s\nPuedes volver a intentarlo desde el Hub de Campaña." if is_es_def else "Both sides fainted simultaneously in battle! A trainer cannot advance without conscious Pokémon.\nEpisode progress was reset, but your Gold (G) and Diamonds are safe!%s\nYou can embark again from the Campaign Hub!") % preserved_msg
			else:
				defeat_body = ("Todos tus Pokémon han sido debilitados en combate.\nEl progreso del episodio se reinició, ¡pero tu Oro (G) y Diamantes están a salvo!%s\nPuedes volver a intentarlo desde el Hub de Campaña." if is_es_def else "All your Pokémon have fainted in battle.\nEpisode progress was reset, but your Gold (G) and Diamonds are safe!%s\nYou can embark again from the Campaign Hub!") % preserved_msg
			show_game_over(
				defeat_title,
				defeat_body
			)
		elif GameData.campaign_submode == "CHAOS":
			var cur_match = GameData.chaos_match_number
			var match_info = GameData.get_chaos_match_info(cur_match)
			if match_info.get("is_boss", false):
				if boss_damage_taken_total > GameData.chaos_boss_damage_record:
					GameData.chaos_boss_damage_record = boss_damage_taken_total
				GameData.chaos_last_played_date = Time.get_date_string_from_system()
				var mined_diamonds = get_boss_diamond_rewards_for_damage(boss_damage_taken_total)
				GameData.reset_chaos_odyssey()
				GameData.save_profile()
				show_game_over(
					"💎 ODISEA DEL CAOS - RESULTADO DEL BOSS" if is_es_def else "💎 CHAOS ODYSSEY - BOSS RESULT",
					("¡Tu equipo enfrentó al invencible Crystal Onix!\n\n💥 Daño infligido: %d DMG\n💎 Diamantes minados: +%d Diamantes (Rango 20-50)\n🏆 Récord máximo: %d DMG\n\nLímite diario alcanzado. ¡Vuelve mañana para otro intento!" if is_es_def else "Your team faced the invincible Crystal Onix!\n\n💥 Damage Mined: %d DMG\n💎 Diamonds Mined: +%d Diamonds! (20-50 Range)\n🏆 Highest Boss Record: %d DMG\n\nDaily limit reached. Come back tomorrow for another run!") % [
						boss_damage_taken_total,
						mined_diamonds,
						GameData.chaos_boss_damage_record
					]
				)
			else:
				GameData.reset_chaos_odyssey()
				GameData.save_profile()
				show_game_over(
					"💀 ¡ELIMINADO DE LA ODISEA DEL CAOS!" if is_es_def else "💀 ELIMINATED FROM CHAOS ODYSSEY!",
					("Todos tus Pokémon han sido debilitados en combate.\nLa Odisea del Caos se ha reiniciado, ¡pero tu Oro y Diamantes están a salvo!%s\nPuedes volver a entrar a la Odisea del Caos para intentarlo de nuevo." if is_es_def else "All your Pokémon have fainted in battle.\nThe Chaos run was reset, but your Gold and Diamonds are safe!%s\nYou can re-enter Chaos Odyssey to try again.") % preserved_msg
				)
		elif GameData.campaign_submode == "LAKE_OF_RAGE":
			GameData.save_profile()
			show_game_over(
				"💀 DERROTA EN EL LAGO DE LA FURIA",
				"El Gyarados Rojo Enfurecido desató todo su poder y arrasó a tu equipo.\n\n¡Reorganiza tu escuadrón legendario e inténtalo de nuevo cuando estés listo!"
			)
		elif GameData.campaign_submode == "PSYCHIC_DUEL":
			GameData.reset_psychic_duel_run()
			GameData.save_profile()
			show_game_over(
				"💀 DERROTA EN EL DUELO PSÍQUICO",
				"Tu equipo ha sido superado por los poderes psíquicos.\nEl desafío se ha reiniciado a la Ronda 1.\n¡Reorganiza tu equipo e inténtalo de nuevo!"
			)
		elif GameData.campaign_submode == "CELESTIAL_FLIGHT":
			GameData.reset_celestial_flight_run()
			GameData.save_profile()
			show_game_over(
				"💀 DERROTA EN EL VUELO CELESTIAL",
				"Tu equipo no pudo resistir el poder del cielo.\nEl desafío se ha reiniciado a la Ronda 1.\n¡Reorganiza tu equipo e inténtalo de nuevo!"
			)
		elif GameData.campaign_submode == "PRIMAL_CALL":
			GameData.reset_primal_call_run()
			GameData.save_profile()
			show_game_over(
				"💀 DERROTA EN EL LLAMADO PRIMIGENIO",
				"Tu equipo no pudo contener el poder colosal de Hoenn.\nEl desafío se ha reiniciado a la Ronda 1.\n¡Reorganiza tu equipo e inténtalo de nuevo!"
			)
		elif GameData.campaign_submode == "CHAMPIONSHIP":
			GameData.reset_championship_league(false)
			GameData.save_profile()
			show_game_over(
				"💀 DERROTA EN LA LIGA DE CAMPEONATO",
				"Todos tus Pokémon han caído debilitados.\nEl progreso de la liga se ha reiniciado.\n¡Puedes volver a desafiar la Liga de Campeonato cuando estés listo!"
			)
		else:
			# Pokémon Stadium (Tournament) - Conservar estado de campaña para permitir revancha inmediata
			GameData.save_profile()
			var defeat_title = "💀 DERROTA EN EL STADIUM!" if GameData.is_spanish() else "💀 DEFEATED IN THE STADIUM!"
			var defeat_desc = (
				"Todos tus Pokémon han caído debilitados en el Combate %d / %d.%s\n\n¿Deseas una revancha inmediata o volver al Campamento / Hub?" % [
					GameData.campaign_match_number,
					GameData.TOURNAMENT_TOTAL_MATCHES,
					preserved_msg
				]
			) if GameData.is_spanish() else (
				"All your Pokémon have fainted in Battle %d / %d.%s\n\nTap Rematch to try again or return to the Campaign Hub." % [
					GameData.campaign_match_number,
					GameData.TOURNAMENT_TOTAL_MATCHES,
					preserved_msg
				]
			)
			show_game_over(defeat_title, defeat_desc)
	else:
		if GameData.is_online_tourney_mode:
			var loot_txt = _finalize_online_tourney_battle(false)
			var opp_n = GameData.online_tourney_opponent_name if not GameData.online_tourney_opponent_name.is_empty() else GameData.online_rival_name
			show_game_over(
				GameData.tr_text("💀 TOURNEY MATCH DEFEAT", "💀 DERROTA EN TORNEO ONLINE"),
				GameData.tr_text("%s defeated your team.%s\nReturn to Tourney Camp to view the bracket.", "%s derrotó a tu equipo.%s\nVuelve al Campamento del Torneo para ver los resultados.") % [opp_n, loot_txt]
			)
		elif GameData.is_online_pvp:
			OnlineManager.stop_polling()
			GameData.online_return_to_rematch_lobby = (not _online_ended_by_forfeit and not OnlineManager.room_code.is_empty())
			GameData.save_profile()
			show_game_over(
				GameData.tr_text("💀 ONLINE DEFEAT", "💀 DERROTA ONLINE"),
				GameData.tr_text("%s defeated all your Pokémon.", "%s derrotó a todos tus Pokémon.") % GameData.online_rival_name
			)
		elif GameData.is_pvp_mode:
			GameData.save_profile()
			show_game_over(
				GameData.tr_text("🏆 PLAYER 2 WINS!", "🏆 ¡JUGADOR 2 GANA!"),
				GameData.tr_text("Player 2 has defeated all of Player 1's Pokémon!", "¡El Jugador 2 ha derrotado a todos los Pokémon del Jugador 1!")
			)
		else:
			GameData.save_profile()
			show_game_over(
				GameData.tr_text("DEFEAT!", "¡DERROTA!"),
				GameData.tr_text("Your Pokémon have been defeated!", "¡Tus Pokémon han sido derrotados!")
			)

# --- GESTIÓN DE EVOLUCIONES CON ANIMACIÓN Y CURACIÓN ---
func _get_pending_player_evolutions() -> Array[Dictionary]:
	var pending: Array[Dictionary] = []
	for i in range(player_team.size()):
		var p = player_team[i]
		if not p:
			continue
		var req_exp = p.get_required_exp()
		var cur_exp = p.current_exp
		var target_id = GameData.get_evolution_target_id(p.id)
		if GameData.is_campaign_mode:
			var active_team = GameData.get_active_campaign_team_state()
			if i < active_team.size():
				cur_exp = max(cur_exp, int(active_team[i].get("current_exp", 0)))
				req_exp = GameData.get_required_exp_for_team_member(active_team[i])
				var locked_opts = GameData.get_evolution_options_for_team_member(active_team[i])
				target_id = int(locked_opts[0].get("to_id", -1)) if not locked_opts.is_empty() else -1
				
		if req_exp > 0 and cur_exp >= req_exp:
			if target_id != -1 and GameData.is_pokemon_unlocked(target_id):
				var target_inst = GameData.create_pokemon_instance(target_id)
				if target_inst:
					var old_hp = p.current_hp
					var new_max_hp = target_inst.max_hp
					var hp_healed = new_max_hp - max(0, old_hp)
					pending.append({
						"team_index": i,
						"pokemon": p,
						"from_name": p.name,
						"to_name": target_inst.name,
						"from_id": p.id,
						"to_id": target_id,
						"from_texture": p.texture_path,
						"to_texture": target_inst.texture_path,
						"old_hp": old_hp,
						"old_max_hp": p.max_hp,
						"new_max_hp": new_max_hp,
						"hp_healed": max(1, hp_healed),
						"target_inst": target_inst,
						"new_stage": target_inst.stage
					})
	return pending

func _run_evolution_queue(queue: Array, on_complete: Callable) -> void:
	if queue.is_empty():
		if evolution_modal:
			evolution_modal.visible = false
		if on_complete:
			on_complete.call()
		return
		
	var evo = queue.pop_front()
	_play_evolution_sequence(evo, func():
		_apply_pokemon_evolution(evo)
		_run_evolution_queue(queue, on_complete)
	)

func _play_evolution_sequence(evo: Dictionary, on_finished: Callable) -> void:
	if not evolution_modal:
		_apply_pokemon_evolution(evo)
		if on_finished:
			on_finished.call()
		return
		
	evolution_modal.visible = true
	if evo_btn_continue:
		evo_btn_continue.visible = false
		
	var from_name = str(evo.get("from_name", ""))
	var to_name = str(evo.get("to_name", ""))
	var from_tex_path = str(evo.get("from_texture", ""))
	var to_tex_path = str(evo.get("to_texture", ""))
	var old_hp = int(evo.get("old_hp", 0))
	var new_max_hp = int(evo.get("new_max_hp", 20))
	var hp_healed = int(evo.get("hp_healed", 10))
	
	if evo_title:
		evo_title.text = "🌟 EVOLUTION! 🌟"
	if evo_status_text:
		evo_status_text.text = "What? %s is evolving!" % from_name
	if evo_sprite:
		var from_tex = load(from_tex_path)
		if from_tex:
			evo_sprite.texture = from_tex
		evo_sprite.modulate = Color.WHITE
		evo_sprite.scale = Vector2.ONE
		
	if evo_heal_row:
		evo_heal_row.visible = false
	if evo_hp_bar:
		evo_hp_bar.visible = false
	if evo_hp_text:
		evo_hp_text.visible = false
		
	GameData.play_move_sfx("Transform")
	
	current_evo_finish_cb = on_finished
	if current_evo_tween and is_instance_valid(current_evo_tween) and current_evo_tween.is_valid():
		current_evo_tween.kill()
		
	var tw = create_tween()
	current_evo_tween = tw
	
	# Fase 1: Palpitar y preparar silueta blanca radiante (0.5s)
	tw.tween_property(evo_sprite, "scale", Vector2(1.15, 1.15), 0.22).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(evo_sprite, "modulate", Color(1.8, 1.8, 2.2), 0.22)
	tw.tween_property(evo_sprite, "scale", Vector2(0.92, 0.92), 0.18)
	
	tw.tween_property(evo_sprite, "scale", Vector2(1.25, 1.25), 0.28).set_trans(Tween.TRANS_BACK)
	tw.parallel().tween_property(evo_sprite, "modulate", Color(4.0, 4.0, 4.0, 1.0), 0.28)
	
	# Fase 2: Metamorfosis y cambio al sprite evolucionado (0.4s)
	tw.tween_callback(func():
		var to_tex = load(to_tex_path)
		if to_tex and evo_sprite:
			evo_sprite.texture = to_tex
		if evo_status_text:
			evo_status_text.text = "🎉 %s evolved into %s!" % [from_name, to_name]
		GameData.play_combat_sfx("hit_super")
	)
	
	tw.tween_property(evo_sprite, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BOUNCE)
	tw.parallel().tween_property(evo_sprite, "modulate", Color.WHITE, 0.35)
	
	tw.tween_interval(0.3)
	
	# Fase 3: Animación de Curación y barra de vida (0.8s)
	tw.tween_callback(func():
		GameData.play_combat_sfx("heal")
		if evo_heal_row:
			evo_heal_row.visible = true
		if evo_heal_label:
			evo_heal_label.text = "💖 Restored +%d HP! (Fully Healed)" % hp_healed
		if evo_hp_bar:
			evo_hp_bar.visible = true
			evo_hp_bar.max_value = float(new_max_hp)
			evo_hp_bar.value = float(max(0, old_hp))
		if evo_hp_text:
			evo_hp_text.visible = true
			evo_hp_text.text = "HP: %d / %d" % [max(0, old_hp), new_max_hp]
		if evo_btn_continue:
			evo_btn_continue.visible = true
			
		# Destello verde de curación en el sprite
		if evo_sprite:
			var heal_tw = create_tween()
			heal_tw.tween_property(evo_sprite, "modulate", Color(0.5, 2.2, 0.7), 0.18)
			heal_tw.tween_property(evo_sprite, "modulate", Color.WHITE, 0.32)
			spawn_floating_combat_number(evo_sprite, hp_healed, true)
	)
	
	if evo_hp_bar:
		tw.tween_property(evo_hp_bar, "value", float(new_max_hp), 0.6).set_trans(Tween.TRANS_CUBIC)
	if evo_hp_text:
		tw.parallel().tween_method(func(val: float):
			if evo_hp_text:
				evo_hp_text.text = "HP: %d / %d" % [int(val), new_max_hp]
		, float(max(0, old_hp)), float(new_max_hp), 0.6)
		
	# Fase 4: Pausa de celebración y desenlace
	tw.tween_interval(1.2)
	tw.tween_callback(func():
		if current_evo_finish_cb and current_evo_finish_cb.is_valid():
			var cb = current_evo_finish_cb
			current_evo_finish_cb = Callable()
			cb.call()
	)

func _apply_pokemon_evolution(evo: Dictionary) -> void:
	var idx = int(evo.get("team_index", 0))
	var p = evo.get("pokemon")
	var target_inst = evo.get("target_inst")
	var target_id = int(evo.get("to_id", -1))
	if not p or not target_inst:
		return
		
	var new_max = target_inst.max_hp
	p.id = target_id
	p.name = target_inst.name
	p.stage = target_inst.stage
	p.type = target_inst.type
	p.speed = target_inst.speed
	p.moves = target_inst.moves
	p.texture_path = target_inst.texture_path
	p.max_hp = new_max
	p.current_hp = new_max # Curado completamente por evolucionar
	p.current_exp = 0
	p.max_exp = target_inst.get_required_exp()
	p.recover_amount = target_inst.recover_amount
	p.evolves_to = target_inst.evolves_to
	p.burn_turns = 0
	p.is_poisoned = false
	p.toxic_envenomed = false
	p.is_paralyzed = false
	p.paralyze_turns = 0
	p.is_asleep_turns = 0
	p.is_frozen = false
	p.is_confused = false
	
	completed_evolutions_this_battle.append({
		"from_name": evo.get("from_name", ""),
		"to_name": target_inst.name,
		"new_stage": target_inst.stage
	})
	GameData.unlock_pokemon(target_id)
	GameData.player_card_stocks[target_id] = max(1, int(GameData.player_card_stocks.get(target_id, 0)))
	
	if GameData.is_campaign_mode:
		var active_team = GameData.get_active_campaign_team_state()
		if idx < active_team.size():
			active_team[idx]["id"] = target_id
			active_team[idx]["name"] = target_inst.name
			active_team[idx]["stage"] = target_inst.stage
			active_team[idx]["type"] = target_inst.type
			active_team[idx]["speed"] = target_inst.speed
			active_team[idx]["texture_path"] = target_inst.texture_path
			active_team[idx]["max_hp"] = new_max
			active_team[idx]["current_hp"] = new_max
			active_team[idx]["current_exp"] = 0
			active_team[idx]["max_exp"] = target_inst.get_required_exp()
			active_team[idx]["burn_turns"] = 0
			active_team[idx]["is_poisoned"] = false
			active_team[idx]["is_flinched"] = false
			
	update_ui()

func _on_evo_continue_pressed() -> void:
	if current_evo_tween and is_instance_valid(current_evo_tween) and current_evo_tween.is_valid():
		current_evo_tween.kill()
		current_evo_tween = null
	if current_evo_finish_cb and current_evo_finish_cb.is_valid():
		var cb = current_evo_finish_cb
		current_evo_finish_cb = Callable()
		cb.call()

# --- ACCIONES DEL JUGADOR ---
func execute_player_move(move, boosted: bool, energy_to_spend: int) -> void:
	if not _is_turn_action_allowed():
		return
	var is_p2 = (not is_player_turn and GameData.is_pvp_mode)
	var is_p = not is_p2
	var actor = get_active_enemy() if is_p2 else get_active_player()
	var defender = get_active_player() if is_p2 else get_active_enemy()
	var actor_img = enemy_card_img if is_p2 else player_card_img
	var defender_img = player_card_img if is_p2 else enemy_card_img

	if not _check_action_impeding_status(actor, is_p):
		chk_boost.button_pressed = false
		return

	can_player_act = false
	is_busy = true
	set_controls_enabled(false)
	
	var rng_seed: int = 0
	if GameData.is_online_pvp:
		rng_seed = int(Time.get_ticks_usec() ^ (round_number * 2654435761) ^ ((OnlineManager.last_processed_seq + 1) * 40503))
		seed(rng_seed)
	elif _is_coop_battle():
		_coop_action_counter += 1
		rng_seed = int(Time.get_ticks_usec() ^ (round_number * 2654435761) ^ (_coop_action_counter * 40503))
		seed(rng_seed)
	
	perform_attack(actor, defender, move, boosted, energy_to_spend, actor_img, defender_img)
	chk_boost.button_pressed = false
	
	if GameData.is_online_pvp:
		var action_payload = {
			"type": "MOVE",
			"move_name": move.name,
			"energy_spent": energy_to_spend,
			"boosted": boosted,
			"rng_seed": rng_seed,
			"status_clears": _last_status_clears.duplicate(),
			"state_sync": _build_online_state_sync()
		}
		OnlineManager.send_battle_action(action_payload)
	elif _is_coop_battle():
		OnlineManager.send_coop_action({
			"type": "COOP_MOVE",
			"move_name": move.name,
			"energy_spent": energy_to_spend,
			"boosted": boosted,
			"rng_seed": rng_seed,
			"status_clears": _last_status_clears.duplicate(),
			"state_sync": _build_coop_state_sync()
		})
	
	var timer = get_tree().create_timer(2.4)
	timer.timeout.connect(func():
		if is_battle_over:
			return
		if is_enemy_fainting or is_player_fainting:
			var wait_t = get_tree().create_timer(0.4)
			wait_t.timeout.connect(func():
				is_busy = false
				if is_p2: end_enemy_turn() else: end_player_turn()
			)
			return
		is_busy = false
		if is_p2:
			end_enemy_turn()
		else:
			end_player_turn()
	)

func calculate_predicted_damage(attacker, defender, move, energy_spent: int, boosted: bool) -> int:
	if not attacker or not defender or not move:
		return 0
	if attacker.has_passive and attacker.passive_name == "Pacifist":
		return 0
	var eff_cost: int = get_effective_move_cost(move, attacker, defender)
	var is_full_energy: bool = (energy_spent >= eff_cost or eff_cost == 0)
	var dmg: int = 0
	var att_spd = get_pokemon_effective_speed(attacker, defender)
	var def_spd = get_pokemon_effective_speed(defender, attacker)

	if move.effect_type == "ANTI_TANK":
		var is_boss_target = (defender.id in GameData.ALL_BOSS_IDS or defender.id in [GameData.CRYSTAL_ONIX_ID, GameData.RED_GYARADOS_BOSS_ID] or defender.max_hp >= 100)
		var at_val = int(round(defender.current_hp * 0.5))
		dmg = max(1, min(25, at_val) if is_boss_target else at_val)
	elif move.effect_type == "MULTI_ATTACK":
		var avg_hit: float = 10.5 if move.name == "Icicle Spear" else (9.5 if move.name in ["Bone Rush", "Fury Swipes"] else 8.5)
		var atk_val: float = float(attacker.get_effective_attack() if (attacker is Object and attacker.has_method("get_effective_attack")) else (attacker.get("attack", 10) if (attacker is Dictionary and "attack" in attacker) else 10))
		var def_val: float = float(defender.get_effective_defense() if (defender is Object and defender.has_method("get_effective_defense")) else (defender.get("defense", 10) if (defender is Dictionary and "defense" in defender) else 10))
		var ratio: float = atk_val / maxf(1.0, def_val)
		dmg = max(1, int(round(float(energy_spent) * avg_hit * ratio)))
	else:
		dmg = calculate_move_damage(move, energy_spent, eff_cost, attacker, defender)

	# Bonos del atacante (pasivas unificadas)
	var pred_off = _apply_offensive_passives(dmg, attacker, defender, move, att_spd, def_spd)
	dmg = int(pred_off["dmg"])
	if attacker.shield_breaker_bonus > 0 and move.effect_type != "SHIELD_BREAKER" and dmg > 0:
		dmg += _scale_pct_bonus(dmg, float(attacker.shield_breaker_bonus) / 100.0)
	var def_unaware_p = (defender.has_passive and defender.passive_name == "Unaware")
	if attacker.damage_buff != 0 and dmg > 0 and not def_unaware_p:
		var pb_delta = int(round(float(dmg) * (float(attacker.damage_buff) / 100.0)))
		if pb_delta == 0:
			pb_delta = 1 if attacker.damage_buff > 0 else -1
		dmg = max(1, dmg + pb_delta)
	if grassy_terrain_turns > 0 and not _is_air_lock_active() and move.type == "GRASS" and dmg > 0:
		dmg += _scale_pct_bonus(dmg, 0.25)
	if attacker.ground_boost_turns > 0 and move.type == "GROUND" and dmg > 0:
		dmg += _scale_pct_bonus(dmg, 0.30)

	# Momentum / Consecutivos
	if attacker.last_move_used == move.name:
		if move.effect_type == "ROLLING":
			dmg *= 2
		elif move.effect_type == "SNOWBALL" and dmg > 0:
			var allows_partial = ("even if not used at full energy" in move.description.to_lower())
			if is_full_energy or allows_partial:
				dmg += _scale_pct_bonus(dmg, _get_snowball_pct(move))

	# Venganza / Furia (o actuar segundo con Payback)
	if move.effect_type == "REVENGE" and dmg > 0:
		var is_payback = (move.name == "Payback")
		var acted_second = (att_spd < def_spd)
		if attacker.took_damage_last_turn or (is_payback and acted_second):
			dmg += _scale_pct_bonus(dmg, 0.45 if is_payback else 0.35)
	elif move.effect_type == "RAGE" and attacker.took_damage_last_turn and dmg > 0:
		dmg += _scale_pct_bonus(dmg, 0.20)

	# Velocidad superior
	if move.effect_type == "BOOST_IF_FASTER" and move.name != "Quick Attack" and is_full_energy and att_spd > def_spd and dmg > 0:
		var spd_pct = 0.30 if move.name in ["Extreme Speed", "Acrobatics", "Sky Uppercut"] else 0.25
		dmg += _scale_pct_bonus(dmg, spd_pct)

	# Gyro Ball (slower than foe)
	if (move.effect_type == "BOOST_IF_SLOWER" or move.name == "Gyro Ball") and is_full_energy and att_spd < def_spd and dmg > 0:
		dmg += _scale_pct_bonus(dmg, 0.45)

	# Brine / Execution (HP < 50%)
	if (move.effect_type == "EXECUTE" or move.name == "Brine") and is_full_energy and dmg > 0:
		if float(defender.current_hp) < (float(defender.max_hp) * 0.50):
			dmg += _scale_pct_bonus(dmg, 0.50)

	# Eruption / Water Spout (FULL_HP_POWER)
	if (move.effect_type == "FULL_HP_POWER" or move.name in ["Eruption", "Water Spout"]) and is_full_energy and dmg > 0:
		var hp_ratio = float(attacker.current_hp) / float(attacker.max_hp)
		if hp_ratio >= 0.80:
			dmg += _scale_pct_bonus(dmg, 0.15)
		elif hp_ratio < 0.50:
			dmg = max(1, dmg - _scale_pct_bonus(dmg, 0.20))

	# Flail / Last Resort (DESPERATION)
	if (move.effect_type == "DESPERATION" or move.name in ["Flail", "Last Resort"]) and dmg > 0:
		var is_lr = (move.name == "Last Resort")
		var hp_thr = 0.35 if is_lr else 0.50
		if float(attacker.current_hp) < (float(attacker.max_hp) * hp_thr):
			dmg += _scale_pct_bonus(dmg, 0.35 if is_lr else 0.50)

	# Sinergias de estado
	if move.effect_type == "BLAZE" and defender.burn_turns > 0 and dmg > 0:
		dmg += _scale_pct_bonus(dmg, 0.35 if move.name == "Heat Wave" else 0.45)
	if move.effect_type == "BOOST_IF_PARALYZED" and defender.is_paralyzed and dmg > 0:
		dmg += _scale_pct_bonus(dmg, 0.35)
	if move.effect_type == "OVERCHARGE" and defender.is_paralyzed and dmg > 0:
		dmg += _scale_pct_bonus(dmg, 0.40)
	if move.effect_type == "DOUBLE_DMG" and "extra energy" in move.description.to_lower():
		if boosted:
			dmg *= 2
	elif defender.is_poisoned:
		if move.effect_type in ["DOUBLE_DMG", "SHOCK"]:
			dmg *= 2
		elif move.effect_type == "DROWN" and dmg > 0:
			dmg += _scale_pct_bonus(dmg, 0.45)
	if move.effect_type == "BOOST_CONFUSED" and defender.is_confused and dmg > 0:
		dmg += _scale_pct_bonus(dmg, 0.35 if move.name == "High Confusion" else 0.45)
	if defender.is_asleep_turns > 0 and move.name == "Dream Eater" and dmg > 0:
		dmg += _scale_pct_bonus(dmg, 0.25)

	# Weather Ball
	var attack_type = move.type
	if (move.effect_type == "WEATHER_BALL" or move.name == "Weather Ball") and is_full_energy and dmg > 0:
		if sandstorm_turns > 0:
			dmg += _scale_pct_bonus(dmg, 0.45)
			attack_type = "GROUND"
		elif grassy_terrain_turns > 0:
			dmg += _scale_pct_bonus(dmg, 0.45)
			attack_type = "GRASS"

	# Inmunidades defensivas por Pasiva (Levitate ahora reduce -50% DMG en _apply_defensive_passives)
	if defender.has_passive:
		var d_pn = defender.passive_name
		if d_pn == "Water Absorb" and attack_type == "WATER":
			return 0
		if d_pn == "Volt Absorb" and attack_type == "ELECTRIC":
			return 0
		if d_pn == "Flash Fire" and attack_type == "FIRE":
			return 0
		if d_pn == "Wonder Guard" and move.base_damage > 0 and not GameData.types_match(defender.weakness, attack_type):
			return 0

	# Earthquake vs Dig
	if defender.is_digging and move.name == "Earthquake":
		dmg *= 2

	# Bono de daño por tipo objetivo
	if move.effect_type == "BOOST_DMG_TYPE" and is_full_energy and dmg > 0:
		dmg += _get_boost_dmg_type_bonus(move, defender, dmg)

	# Wise Glasses & Twisted Spoon
	if attacker.held_item in ["wise_glasses", "lentes_especiales", "gafas_especiales"] and dmg > 0:
		dmg += 2
	if attacker.held_item in ["twisted_spoon", "cuchara_torcida"] and move.type == "PSYCHIC" and dmg > 0:
		dmg += 4

	# Sinnoh Environmental bonuses
	if GameData.is_campaign_mode and GameData.campaign_submode == "ADVENTURE":
		var cur_ep = GameData.adventure_current_episode
		if cur_ep == 305 and move.type in ["DARK", "PSYCHIC", "GHOST"]:
			dmg += 3
		elif cur_ep == 307 and move.type in ["WATER", "ICE"]:
			dmg += 3

	# Debilidad / Resistencia
	if dmg > 0:
		var pred_super = false
		if attacker.held_item == "dragon_fang" and GameData.is_pokemon_dragon(attacker):
			dmg = int(round(float(dmg) * WEAKNESS_MULTIPLIER))
			pred_super = true
		elif move.effect_type == "FIXED_DMG" or move.name in ["Sonic Boom", "Night Shade"]:
			return dmg
		elif move.effect_type in ["WEAK_SPOT", "ADAPT"]:
			dmg = int(round(float(dmg) * WEAKNESS_MULTIPLIER))
			pred_super = true
		elif move.effect_type == "RANDOM_TYPE":
			pass # Tipo aleatorio: predecir daño neutro (x1) sin multiplicar por x2 ni resistencia Normal
		elif move.effect_type in ["DOUBLE_TYPE", "TRIPLE_TYPE"]:
			var combo_types = ["WATER", "FIRE", "ELECTRIC"] if move.effect_type == "TRIPLE_TYPE" else (["FIGHTING", "PSYCHIC"] if move.name == "Aura Sphere" else ["FIGHTING", "WATER"])
			var hit_weak = false
			var all_res = true
			for ct in combo_types:
				if GameData.types_match(defender.weakness, ct):
					hit_weak = true
				if not GameData.is_attack_resisted(defender.type, defender.resistant, ct):
					all_res = false
			if hit_weak:
				dmg = int(round(float(dmg) * WEAKNESS_MULTIPLIER))
				pred_super = true
			elif all_res:
				dmg = max(MIN_DAMAGE_AFTER_RESIST, int(round(float(dmg) * RESISTANCE_MULTIPLIER)))
		elif GameData.types_match(defender.weakness, attack_type):
			dmg = int(round(float(dmg) * WEAKNESS_MULTIPLIER))
			pred_super = true
		elif GameData.is_attack_resisted(defender.type, defender.resistant, attack_type):
			dmg = max(MIN_DAMAGE_AFTER_RESIST, int(round(float(dmg) * RESISTANCE_MULTIPLIER)))

		# Reducciones defensivas unificadas
		var pred_def = _apply_defensive_passives(dmg, attacker, defender, move, attack_type, pred_super)
		dmg = int(pred_def["dmg"])
		var ignore_shield = (move.effect_type == "SHIELD_BREAKER" and is_full_energy and ("shatter" in move.description.to_lower() or "shield" in move.description.to_lower()))
		if defender.shield_reduction > 0 and not ignore_shield:
			var p_sh_pct = clampf(float(defender.shield_reduction) / 100.0, 0.05, 0.60)
			dmg = max(0, dmg - max(1, int(round(float(dmg) * p_sh_pct))))

	return max(0, dmg)

func _on_move_button_pressed(move_idx: int) -> void:
	if not _is_turn_action_allowed():
		return
	var is_p2 = (not is_player_turn and GameData.is_pvp_mode)
	var actor = get_active_enemy() if is_p2 else get_active_player()
	var defender = get_active_player() if is_p2 else get_active_enemy()
	if not actor or move_idx >= actor.moves.size():
		return
	var move = actor.moves[move_idx]
	var eff_cost = get_effective_move_cost(move, actor, defender)
	var eff_min = get_effective_min_energy_req(move, actor, defender)
	
	var act_side = "ENEMY" if is_p2 else "PLAYER"
	if actor.current_energy < eff_min:
		log_action("[color=red]%s (%d/%d⚡)[/color]" % [GameData.tr_text("Need %d⚡ for %s" % [eff_min, move.name], "Requiere %d⚡ (%s)" % [eff_min, move.name]), actor.current_energy, actor.max_energy], act_side)
		return
		
	var selected_spend = selected_energy_move1 if move_idx == 0 else selected_energy_move2
	var max_cost = eff_cost
	
	if eff_cost == 0:
		selected_spend = 0
	else:
		if selected_spend < eff_min or selected_spend > max_cost:
			selected_spend = clamp(actor.current_energy, eff_min, eff_cost)
		elif selected_spend > actor.current_energy:
			log_action("[color=red]%s (%d/%d⚡)[/color]" % [GameData.tr_text("Not enough energy", "Energía insuficiente"), actor.current_energy, actor.max_energy], act_side)
			return
			
	execute_player_move(move, false, selected_spend)

func _on_move1_pressed() -> void:
	_on_move_button_pressed(0)

func _on_move2_pressed() -> void:
	_on_move_button_pressed(1)

func _on_passive_pressed() -> void:
	if not _is_turn_action_allowed():
		return
	var is_p2 = (not is_player_turn and GameData.is_pvp_mode)
	var actor = get_active_enemy() if is_p2 else get_active_player()
	var defender = get_active_player() if is_p2 else get_active_enemy()
	var actor_img = enemy_card_img if is_p2 else player_card_img
	var defender_img = player_card_img if is_p2 else enemy_card_img
	
	var p_side = "ENEMY" if is_p2 else "PLAYER"
	if actor.has_passive and actor.passive_name == "Turtle Shell":
		if not actor.took_damage_last_turn:
			log_action("[color=yellow]%s[/color]" % GameData.tr_text("Turtle Shell needs prior hit!", "¡Turtle Shell requiere daño previo!"), p_side)
			return
		if actor.current_energy < 1:
			log_action("[color=red]%s[/color]" % GameData.tr_text("Need 1⚡ for Turtle Shell!", "¡Requiere 1⚡!"), p_side)
			return
			
		can_player_act = false
		is_busy = true
		set_controls_enabled(false)
		actor.current_energy -= 1
		var ts_gain = GameData.scale_speed_delta(actor.speed, 0.20, 5)
		actor.temp_speed_mod = ts_gain
		actor.speed_mod_expires_round = round_number + 1
		
		var dmg = 3
		if GameData.is_attack_resisted(defender.type, defender.resistant, "NORMAL"):
			dmg = max(1, int(round(float(dmg) * RESISTANCE_MULTIPLIER)))
		defender.current_hp = max(0, defender.current_hp - dmg)
		
		log_action("🛡️ [b]%s[/b]: [color=cyan]Turtle Shell[/color] ([b]%d DMG[/b], +20%% / +%d SPD)" % [actor.name, dmg, ts_gain], p_side)
		lunge_card(actor_img, not is_p2)
		play_damage_hit(defender_img, "NORMAL", dmg)
		spawn_floating_combat_number(defender_img, -dmg, false)
		update_ui()
		check_active_faint()
		if GameData.is_online_pvp and not is_p2:
			OnlineManager.send_battle_action({
				"type": "TURTLE_SHELL",
				"state_sync": _build_online_state_sync()
			})
		
		var timer = get_tree().create_timer(2.2)
		timer.timeout.connect(func():
			if is_enemy_fainting or is_player_fainting:
				var wait_t = get_tree().create_timer(0.4)
				wait_t.timeout.connect(func():
					if is_p2: end_enemy_turn() else: end_player_turn()
				)
				return
			is_busy = false
			if is_p2:
				end_enemy_turn()
			else:
				end_player_turn()
		)

func _on_recover_pressed() -> void:
	if not _is_turn_action_allowed():
		return
	var is_p2 = (not is_player_turn and GameData.is_pvp_mode)
	var is_p = not is_p2
	var actor = get_active_enemy() if is_p2 else get_active_player()
	var rec_side = "ENEMY" if is_p2 else "PLAYER"
	if actor.current_energy >= actor.max_energy:
		log_action("[color=yellow]%s: %s (%d/%d⚡)[/color]" % [actor.name, GameData.tr_text("Energy full!", "¡Energía llena!"), actor.current_energy, actor.max_energy], rec_side)
		return

	if not _check_action_impeding_status(actor, is_p):
		return
		
	can_player_act = false
	is_busy = true
	set_controls_enabled(false)
	var rec = min(actor.recover_amount, actor.max_energy - actor.current_energy)
	actor.current_energy += rec
	if not is_p2 and GameData.is_campaign_mode:
		GameData.add_daily_mission_progress("recharge_energy", 1)
	log_action("⚡ [b]%s[/b] +%d⚡ (%d/%d)" % [actor.name, rec, actor.current_energy, actor.max_energy], rec_side)
	GameData.play_combat_sfx("power up.wav")
	var actor_visual = enemy_card_img if is_p2 else player_card_img
	spawn_floating_combat_number(actor_visual, rec, false, false, true)
	update_ui()
	set_controls_enabled(false)
	
	if GameData.is_online_pvp:
		OnlineManager.send_battle_action({
			"type": "RECHARGE",
			"status_clears": _last_status_clears.duplicate(),
			"state_sync": _build_online_state_sync()
		})
	elif _is_coop_battle():
		OnlineManager.send_coop_action({
			"type": "COOP_RECHARGE",
			"rec": rec,
			"status_clears": _last_status_clears.duplicate(),
			"state_sync": _build_coop_state_sync()
		})
	
	var timer = get_tree().create_timer(1.4)
	timer.timeout.connect(func():
		if is_battle_over:
			return
		is_busy = false
		if is_p2:
			end_enemy_turn()
		else:
			end_player_turn()
	)

func _on_switch_pressed(benched_slot_idx: int) -> void:
	if not _is_turn_action_allowed():
		return
	var is_p2 = (not is_player_turn and GameData.is_pvp_mode)
	var sw_side = "ENEMY" if is_p2 else "PLAYER"
	var current = get_active_enemy() if is_p2 else get_active_player()
	var foe_active = get_active_player() if is_p2 else get_active_enemy()
	var can_run_away = (current and current.has_passive and current.passive_name == "Run Away")
	if current and not can_run_away:
		if current.is_constricted_dmg > 0:
			log_action("[color=red]%s: %s[/color]" % [current.name, GameData.tr_text("Trapped!", "¡Atrapado!")], sw_side)
			return
		if foe_active and foe_active.current_hp > 0 and foe_active.has_passive and foe_active.passive_name == "Shadow Tag":
			log_action("[color=purple]%s: %s (Shadow Tag)[/color]" % [current.name, GameData.tr_text("Cannot switch!", "¡No puede cambiar!")], sw_side)
			return

	var benched_indices = get_benched_enemy_indices() if is_p2 else get_benched_player_indices()
	if benched_slot_idx >= benched_indices.size():
		return
	var target_idx = benched_indices[benched_slot_idx]
	var current_team = enemy_team if is_p2 else player_team
	var target_pkmn = current_team[target_idx]
	
	if target_pkmn.current_hp <= 0:
		log_action("[color=red]%s: KO[/color]" % target_pkmn.name, sw_side)
		return
		
	can_player_act = false
	is_busy = true
	set_controls_enabled(false)
	GameData.play_combat_sfx("switch")
	if not is_p2 and GameData.is_campaign_mode:
		GameData.add_daily_mission_progress("switch_pkmn", 1)

	# Clear volatile battle states on outgoing Pokemon (major statuses persist; Toxic counter resets)
	if current:
		current.toxic_counter = 0
		current.is_confused = false
		current.confused_turns = 0
		current.is_seeded_turns = 0
		current.is_constricted_dmg = 0
		current.constricted_turns = 0
		current.shield_reduction = 0
		current.shield_turns = 0
		current.wall_hp = 0
		current.is_evasive = false
		current.evasive_reflects_dmg = 0
		current.is_digging = false
		current.charging_move = ""
		current.rest_next_turn = false
		current.damage_buff = 0
		current.damage_buff_turns = 0
		current.foe_damage_debuff = 0
		current.foe_damage_debuff_turns = 0
		current.temp_speed_mod = 0
		if current.has_method("reset_stat_modifiers"):
			current.reset_stat_modifiers()
		_cleanse_pokemon_status(current)
	if is_p2:
		current = get_active_enemy()
		active_enemy_idx = target_idx
		reset_selected_energy()
		_trigger_entry_passives(target_pkmn, get_active_player(), false)
		log_action("🔄 %s → [b]%s[/b]" % [current.name, target_pkmn.name], "ENEMY")
		
		var orig_e_pos = enemy_card_img.position
		update_ui()
		set_controls_enabled(false)
		enemy_card_img.position = orig_e_pos + Vector2(0, -35.0)
		enemy_card_img.modulate = Color(1.0, 1.0, 1.0, 0.0)
		var sw_tween = create_tween()
		sw_tween.set_parallel(true)
		sw_tween.tween_property(enemy_card_img, "position:y", orig_e_pos.y, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		sw_tween.tween_property(enemy_card_img, "modulate:a", 1.0, 0.3)
		sw_tween.chain().finished.connect(func():
			if is_instance_valid(enemy_card_img):
				if enemy_card_img.get_parent() is Container:
					enemy_card_img.get_parent().queue_sort()
				else:
					enemy_card_img.position = orig_e_pos
				enemy_card_img.modulate = Color.WHITE
		)
		
		var timer = get_tree().create_timer(2.0)
		timer.timeout.connect(func():
			if is_battle_over:
				return
			is_busy = false
			end_enemy_turn()
		)
	else:
		current = get_active_player()
		active_player_idx = target_idx
		reset_selected_energy()
		_trigger_entry_passives(target_pkmn, get_active_enemy(), true)
		log_action("🔄 %s → [b]%s[/b]" % [current.name, target_pkmn.name], "PLAYER")
		
		var orig_p_pos = player_card_img.position
		update_ui()
		set_controls_enabled(false)
		player_card_img.position = orig_p_pos + Vector2(0, -35.0)
		player_card_img.modulate = Color(1.0, 1.0, 1.0, 0.0)
		var sw_p_tween = create_tween()
		sw_p_tween.set_parallel(true)
		sw_p_tween.tween_property(player_card_img, "position:y", orig_p_pos.y, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		sw_p_tween.tween_property(player_card_img, "modulate:a", 1.0, 0.3)
		sw_p_tween.chain().finished.connect(func():
			if is_instance_valid(player_card_img):
				if player_card_img.get_parent() is Container:
					player_card_img.get_parent().queue_sort()
				else:
					player_card_img.position = orig_p_pos
				player_card_img.modulate = Color.WHITE
		)
		
		if GameData.is_online_pvp:
			OnlineManager.send_battle_action({
				"type": "SWAP",
				"benched_slot_idx": benched_slot_idx,
				"target_name": target_pkmn.name,
				"state_sync": _build_online_state_sync()
			})
		elif _is_coop_battle():
			OnlineManager.send_coop_action({
				"type": "COOP_SWAP",
				"target_idx": target_idx,
				"target_name": target_pkmn.name,
				"state_sync": _build_coop_state_sync()
			})
		
		var timer = get_tree().create_timer(1.6)
		timer.timeout.connect(func():
			if is_battle_over:
				return
			is_busy = false
			end_player_turn()
		)

func _on_boost_toggled(_pressed: bool) -> void:
	update_move_button_labels()
	if GameData.is_spanish():
		GameData.apply_language_to_scene_tree()

# --- EVENTOS MULTIJUGADOR CO-OP 2v2 ---
func _build_coop_state_sync() -> Dictionary:
	var p_arr: Array = []
	for p in player_team:
		p_arr.append(_serialize_online_pokemon_state(p))
	var e_arr: Array = []
	for e in enemy_team:
		e_arr.append(_serialize_online_pokemon_state(e))
	return {
		"p_idx": active_player_idx,
		"e_idx": active_enemy_idx,
		"p_team": p_arr,
		"e_team": e_arr,
		"sand": sandstorm_turns,
		"hail": hail_turns,
		"grass": grassy_terrain_turns,
		"trick": trick_room_turns
	}

func _apply_coop_state_sync(sync: Dictionary, run_faint_check: bool = true) -> void:
	if sync.is_empty():
		return
	var p_arr = sync.get("p_team", [])
	if typeof(p_arr) == TYPE_ARRAY:
		for i in range(min(p_arr.size(), player_team.size())):
			if typeof(p_arr[i]) == TYPE_DICTIONARY:
				_apply_online_pokemon_state(player_team[i], p_arr[i])
	var e_arr = sync.get("e_team", [])
	if typeof(e_arr) == TYPE_ARRAY:
		for i in range(min(e_arr.size(), enemy_team.size())):
			if typeof(e_arr[i]) == TYPE_DICTIONARY:
				_apply_online_pokemon_state(enemy_team[i], e_arr[i])
	if sync.has("sand"): sandstorm_turns = int(sync["sand"])
	if sync.has("hail"): hail_turns = int(sync["hail"])
	if sync.has("grass"): grassy_terrain_turns = int(sync["grass"])
	if sync.has("trick"): trick_room_turns = int(sync["trick"])
	if sync.has("p_idx") and not is_player_fainting:
		var pi = int(sync["p_idx"])
		if pi >= 0 and pi < player_team.size() and player_team[pi].current_hp > 0:
			active_player_idx = pi
	if sync.has("e_idx") and not is_enemy_fainting:
		var ei = int(sync["e_idx"])
		if ei >= 0 and ei < enemy_team.size() and enemy_team[ei].current_hp > 0:
			active_enemy_idx = ei
	update_ui()
	if run_faint_check:
		check_active_faint()

func _on_coop_action_received(action: Dictionary) -> void:
	if is_battle_over or not _is_coop_battle():
		return
	pending_coop_actions.append(action)
	_try_process_next_coop_action()

func _try_process_next_coop_action() -> void:
	if not _is_coop_battle() or is_battle_over:
		return
	if pending_coop_actions.is_empty():
		return
	if is_processing_coop_action or not is_waiting_for_coop_action:
		return
	if is_enemy_fainting or is_player_fainting:
		var t = get_tree().create_timer(0.35)
		t.timeout.connect(_try_process_next_coop_action)
		return
	var next_act: Dictionary = pending_coop_actions.pop_front()
	var a_type = str(next_act.get("type", ""))
	if a_type.begins_with("COOP_AI_"):
		if is_player_turn:
			# Todavía no es el turno enemigo: reencolar al frente y esperar
			pending_coop_actions.push_front(next_act)
			return
		_execute_coop_ai_action(next_act)
	else:
		if not is_player_turn:
			pending_coop_actions.push_front(next_act)
			return
		_execute_coop_partner_action(next_act)

func _execute_coop_partner_action(action: Dictionary) -> void:
	is_processing_coop_action = true
	is_waiting_for_coop_action = false
	is_busy = true
	can_player_act = false
	set_controls_enabled(false)

	var a_type = str(action.get("type", ""))
	var p = get_active_player()
	var e = get_active_enemy()
	var sync_data: Dictionary = action.get("state_sync", {}) if typeof(action.get("state_sync", {})) == TYPE_DICTIONARY else {}
	var clears: Dictionary = action.get("status_clears", {}) if typeof(action.get("status_clears", {})) == TYPE_DICTIONARY else {}
	if not clears.is_empty() and p:
		if bool(clears.get("woke_up", false)):
			p.is_asleep_turns = 0
			p.immune_sleep_rounds = 1
		if bool(clears.get("thawed", false)):
			p.is_frozen = false
			p.frozen_turns = 0
		if bool(clears.get("snapped_confusion", false)):
			p.is_confused = false
			p.confused_turns = 0

	var delay_sec: float = 1.6
	if a_type == "COOP_MOVE":
		var move_name = str(action.get("move_name", ""))
		var spend = int(action.get("energy_spent", 0))
		var boosted = bool(action.get("boosted", false))
		var rng_s = int(action.get("rng_seed", 0))
		if rng_s != 0:
			seed(rng_s)
		var found_move = null
		if p:
			for m in p.moves:
				if m and m.name == move_name:
					found_move = m
					break
			if found_move == null and not p.moves.is_empty():
				found_move = p.moves[0]
		if p and e and found_move:
			perform_attack(p, e, found_move, boosted, spend, player_card_img, enemy_card_img)
		_apply_coop_state_sync(sync_data, true)
		delay_sec = 2.2
	elif a_type == "COOP_RECHARGE":
		var rec = int(action.get("rec", 0))
		if p:
			p.current_energy = min(p.max_energy, p.current_energy + rec)
			log_action("⚡ [b]%s[/b] +%d⚡ (%d/%d)" % [p.name, rec, p.current_energy, p.max_energy], "PLAYER")
			GameData.play_combat_sfx("power up.wav")
			spawn_floating_combat_number(player_card_img, rec, false, false, true)
		_apply_coop_state_sync(sync_data, false)
		delay_sec = 1.4
	elif a_type == "COOP_SWAP":
		var t_idx = int(action.get("target_idx", active_player_idx))
		if t_idx >= 0 and t_idx < player_team.size() and player_team[t_idx].current_hp > 0:
			var old_n = p.name if p else "PKMN"
			active_player_idx = t_idx
			var new_p = player_team[t_idx]
			_trigger_entry_passives(new_p, e, true)
			log_action("🔄 %s → [b]%s[/b]" % [old_n, new_p.name], "PLAYER")
			GameData.play_combat_sfx("switch")
		_apply_coop_state_sync(sync_data, false)
		delay_sec = 1.5
	elif a_type == "COOP_ITEM":
		var item_id = str(action.get("item_id", "potion"))
		var t_idx = int(action.get("target_idx", active_player_idx))
		var healed = int(action.get("healed", 0))
		var en_rec = int(action.get("energy_recovered", 0))
		var actor_n = str(action.get("actor_name", GameData.coop_partner_name))
		var t_name = player_team[t_idx].name if (t_idx >= 0 and t_idx < player_team.size()) else "PKMN"
		log_action("🎒 [b]%s[/b]: %s → [b]%s[/b]" % [actor_n, GameData.get_item_display_name(item_id), t_name], "PLAYER")
		GameData.play_combat_sfx("use")
		_apply_coop_state_sync(sync_data, false)
		play_heal_flash(t_idx)
		if healed > 0:
			spawn_floating_combat_number(player_card_img, healed, true)
		elif en_rec > 0:
			spawn_floating_combat_number(player_card_img, en_rec, false, false, true)
		delay_sec = 1.6
	elif a_type == "COOP_STATUS_SKIP":
		var reason = str(action.get("reason", ""))
		if p:
			log_action("💫 [b]%s[/b] (%s)" % [p.name, reason], "PLAYER")
		_apply_coop_state_sync(sync_data, true)
		delay_sec = 1.5
	else:
		_apply_coop_state_sync(sync_data, true)

	var timer = get_tree().create_timer(delay_sec)
	timer.timeout.connect(func():
		is_processing_coop_action = false
		if is_battle_over:
			return
		is_busy = false
		end_player_turn()
	)

func _execute_coop_ai_action(action: Dictionary) -> void:
	is_processing_coop_action = true
	is_waiting_for_coop_action = false
	is_busy = true
	can_player_act = false
	set_controls_enabled(false)

	var a_type = str(action.get("type", ""))
	var e = get_active_enemy()
	var p = get_active_player()
	var sync_data: Dictionary = action.get("state_sync", {}) if typeof(action.get("state_sync", {})) == TYPE_DICTIONARY else {}
	var delay_sec: float = 1.8

	if a_type == "COOP_AI_MOVE":
		var move_name = str(action.get("move_name", ""))
		var spend = int(action.get("energy_spent", 0))
		var rng_s = int(action.get("rng_seed", 0))
		if rng_s != 0:
			seed(rng_s)
		var found_move = null
		if e:
			for m in e.moves:
				if m and m.name == move_name:
					found_move = m
					break
			if found_move == null and not e.moves.is_empty():
				found_move = e.moves[0]
		if e and p and found_move:
			perform_attack(e, p, found_move, false, spend, enemy_card_img, player_card_img)
		_apply_coop_state_sync(sync_data, true)
		delay_sec = 2.2
	elif a_type == "COOP_AI_RECHARGE":
		var rec = int(action.get("rec", 0))
		if e:
			e.current_energy = min(e.max_energy, e.current_energy + rec)
			log_action("⚡ [b]%s[/b] +%d⚡ (%d/%d)" % [e.name, rec, e.current_energy, e.max_energy], "ENEMY")
			GameData.play_combat_sfx("power up.wav")
			spawn_floating_combat_number(enemy_card_img, rec, false, false, true)
		_apply_coop_state_sync(sync_data, false)
		delay_sec = 1.6
	elif a_type == "COOP_AI_SWITCH":
		var t_idx = int(action.get("target_idx", active_enemy_idx))
		if t_idx >= 0 and t_idx < enemy_team.size():
			var old_n = e.name if e else "Rival"
			active_enemy_idx = t_idx
			var new_e = enemy_team[t_idx]
			_trigger_entry_passives(new_e, p, false)
			log_action("🔄 [b]%s[/b]: %s → [b]%s[/b]" % [get_enemy_trainer_name(), old_n, new_e.name], "ENEMY")
			GameData.play_combat_sfx("switch")
		_apply_coop_state_sync(sync_data, false)
		delay_sec = 1.6
	elif a_type == "COOP_AI_SUPER_POTION":
		var healed = int(action.get("healed", 60))
		enemy_super_potions = max(0, enemy_super_potions - 1)
		if e:
			log_action("🧪 [b]%s[/b]: [color=#29B6F6]Super Potion[/color] → %s ([color=green]+%d HP[/color])" % [get_enemy_trainer_name(), e.name, healed], "ENEMY")
			GameData.play_combat_sfx("use")
			spawn_floating_combat_number(enemy_card_img, healed, true)
		_apply_coop_state_sync(sync_data, false)
		delay_sec = 1.6
	elif a_type == "COOP_AI_TURTLE_SHELL":
		var dmg = int(action.get("dmg", 3))
		if e:
			log_action("🛡️ [b]%s[/b]: [color=cyan]Turtle Shell[/color] ([b]%d DMG[/b], +2 SPD)" % [e.name, dmg], "ENEMY")
			lunge_card(enemy_card_img, false)
			play_damage_hit(player_card_img, "NORMAL", dmg)
			spawn_floating_combat_number(player_card_img, -dmg, false)
		_apply_coop_state_sync(sync_data, true)
		delay_sec = 2.0
	elif a_type == "COOP_AI_STATUS_SKIP":
		var reason = str(action.get("reason", ""))
		if e:
			log_action("💫 [b]%s[/b] (%s)" % [e.name, reason], "ENEMY")
		_apply_coop_state_sync(sync_data, true)
		delay_sec = 1.5
	else:
		_apply_coop_state_sync(sync_data, true)

	var timer = get_tree().create_timer(delay_sec)
	timer.timeout.connect(func():
		is_processing_coop_action = false
		if is_battle_over:
			return
		is_busy = false
		end_enemy_turn()
	)

func _on_coop_partner_left() -> void:
	if is_battle_over or not _is_coop_battle():
		return
	_coop_partner_disconnected = true
	is_battle_over = true
	is_victory = false
	GameData.online_coop_return_to_camp = false
	show_game_over(
		GameData.tr_text("🤝 PARTNER DISCONNECTED", "🤝 COMPAÑERO DESCONECTADO"),
		GameData.tr_text("Your Co-op partner left the room. Returning to the Online Hub.", "Tu compañero Co-op salió de la sala. Volviendo al Menú Online.")
	)

# --- EVENTOS MULTIJUGADOR EN LÍNEA ---
func _on_online_opponent_action(action: Dictionary) -> void:
	if is_battle_over:
		return
	print("[OnlineBattle] 📥 Enqueueing opponent action (type=%s, seq=%s)" % [str(action.get("type", "")), str(action.get("seq", ""))])
	pending_opponent_actions.append(action)
	_try_process_next_opponent_action()

func _try_process_next_opponent_action() -> void:
	if not GameData.is_online_pvp:
		return
	if is_battle_over:
		return
	if pending_opponent_actions.is_empty():
		return
	if is_processing_opponent_action:
		print("[OnlineBattle] ⏳ Already processing an opponent action, waiting...")
		var t_proc = get_tree().create_timer(0.2)
		t_proc.timeout.connect(_try_process_next_opponent_action)
		return
	if is_enemy_fainting or is_player_fainting:
		print("[OnlineBattle] ⏳ Waiting for faint animation to complete...")
		var t = get_tree().create_timer(0.3)
		t.timeout.connect(_try_process_next_opponent_action)
		return
		
	# SURRENDER can be executed immediately regardless of whose turn it is
	if pending_opponent_actions[0].get("type", "") == "SURRENDER":
		var surr_action = pending_opponent_actions.pop_front()
		_execute_opponent_action(surr_action)
		return
		
	# Game actions must strictly wait until start_enemy_turn() is active
	if not is_waiting_for_online_opponent:
		print("[OnlineBattle] ⏳ Action waiting in queue (current state: round %d, step %d, player_turn=%s)" % [round_number, round_step, str(is_player_turn)])
		var t_wait = get_tree().create_timer(0.25)
		t_wait.timeout.connect(_try_process_next_opponent_action)
		return
		
	var next_action = pending_opponent_actions.pop_front()
	_execute_opponent_action(next_action)

func _execute_opponent_action(action: Dictionary) -> void:
	if is_battle_over:
		return
	is_processing_opponent_action = true
	is_busy = true
	can_player_act = false
	set_controls_enabled(false)
	
	var action_type = str(action.get("type", ""))
	if action_type == "MOVE":
		var move_name = str(action.get("move_name", ""))
		var energy_spent = int(action.get("energy_spent", 0))
		var boosted = bool(action.get("boosted", false))
		
		var actor = get_active_enemy()
		var defender = get_active_player()
		
		if not actor or not defender:
			print("[OnlineBattle] ⚠️ Missing actor or defender for opponent action!")
			is_processing_opponent_action = false
			is_busy = false
			end_enemy_turn()
			return
		
		if action.has("status_clears") and typeof(action["status_clears"]) == TYPE_DICTIONARY:
			_apply_opponent_status_clears(actor, action["status_clears"])
		
		var move = null
		if actor.moves:
			for m in actor.moves:
				if m and m.name == move_name:
					move = m
					break
			if not move and actor.moves.size() > 0:
				move = actor.moves[0]
				
		if not move:
			print("[OnlineBattle] ⚠️ Opponent move '%s' not found on active enemy!" % move_name)
			is_processing_opponent_action = false
			is_busy = false
			end_enemy_turn()
			return
		
		if action.has("rng_seed") and int(action["rng_seed"]) != 0:
			seed(int(action["rng_seed"]))
		
		if action.has("state_sync") and typeof(action["state_sync"]) == TYPE_DICTIONARY:
			_pending_online_state_sync = action["state_sync"]
		else:
			_pending_online_state_sync = {}
			
		perform_attack(actor, defender, move, boosted, energy_spent, enemy_card_img, player_card_img)
		
		# Safety net if perform_attack hit an early return (e.g., immunity/miss/absorb)
		if not _pending_online_state_sync.is_empty():
			var rem_sync = _pending_online_state_sync
			_pending_online_state_sync = {}
			_apply_online_state_sync(rem_sync, true)
		
		var timer = get_tree().create_timer(2.4)
		timer.timeout.connect(func():
			if is_battle_over:
				is_processing_opponent_action = false
				is_busy = false
				return
			if is_enemy_fainting or is_player_fainting:
				var wait_t = get_tree().create_timer(0.4)
				wait_t.timeout.connect(func():
					if is_battle_over:
						is_processing_opponent_action = false
						is_busy = false
						return
					end_enemy_turn()
				)
				return
			end_enemy_turn()
		)
	elif action_type == "STATUS_SKIP":
		var actor = get_active_enemy()
		if actor:
			if action.has("status_clears") and typeof(action["status_clears"]) == TYPE_DICTIONARY:
				_apply_opponent_status_clears(actor, action["status_clears"])
			var reason = str(action.get("reason", "PARALYZED"))
			if reason == "ASLEEP":
				actor.is_asleep_turns = max(0, int(action.get("sleep_turns", max(0, actor.is_asleep_turns - 1))))
				var sleep_msg = GameData.tr_text("asleep (%d rd)", "dormido (%d rd)")
				log_action("💤 [b]%s[/b] [color=lightblue]%s[/color]" % [actor.name, sleep_msg % actor.is_asleep_turns], "ENEMY")
			elif reason == "FROZEN":
				actor.frozen_turns = int(action.get("frozen_turns", actor.frozen_turns + 1))
				var frozen_msg = GameData.tr_text("frozen solid!", "¡congelado!")
				log_action("❄️ [b]%s[/b] [color=cyan]%s[/color]" % [actor.name, frozen_msg], "ENEMY")
			elif reason == "PARALYZED":
				var par_msg = GameData.tr_text("paralyzed! Can't move.", "¡paralizado! No ataca.")
				log_action("⚡ [b]%s[/b] [color=yellow]%s[/color]" % [actor.name, par_msg], "ENEMY")
				if enemy_status_overlay:
					enemy_status_overlay.trigger_paralyze_effect(1.4)
			elif reason == "CONFUSED":
				actor.confused_turns = int(action.get("confused_turns", actor.confused_turns + 1))
				var self_dmg = int(action.get("self_dmg", max(2, int(round(float(actor.max_hp) * 0.08)))))
				actor.current_hp = max(0, actor.current_hp - self_dmg)
				var conf_msg = GameData.tr_text("confused! -%d HP (%d/3)", "¡confuso! -%d HP (%d/3)")
				log_action("🌀 [b]%s[/b] [color=magenta]%s[/color]" % [actor.name, conf_msg % [self_dmg, actor.confused_turns]], "ENEMY")
				play_damage_hit(enemy_card_img, "NORMAL", self_dmg)
				spawn_floating_combat_number(enemy_card_img, -self_dmg, false)
			if action.has("state_sync") and typeof(action["state_sync"]) == TYPE_DICTIONARY:
				_apply_online_state_sync(action["state_sync"], false)
			update_ui()
			if check_active_faint() and check_team_defeat():
				is_processing_opponent_action = false
				is_busy = false
				return
		var timer = get_tree().create_timer(1.6)
		timer.timeout.connect(func():
			if is_battle_over:
				is_processing_opponent_action = false
				is_busy = false
				return
			if is_enemy_fainting or is_player_fainting:
				var wait_t = get_tree().create_timer(0.4)
				wait_t.timeout.connect(func():
					if is_battle_over:
						is_processing_opponent_action = false
						is_busy = false
						return
					end_enemy_turn()
				)
				return
			end_enemy_turn()
		)
	elif action_type == "TURTLE_SHELL":
		var actor = get_active_enemy()
		var defender = get_active_player()
		if actor and defender:
			actor.current_energy = max(0, actor.current_energy - 1)
			var ts_gain = GameData.scale_speed_delta(actor.speed, 0.20, 5)
			actor.temp_speed_mod = ts_gain
			actor.speed_mod_expires_round = round_number + 1
			var dmg = 3
			if GameData.is_attack_resisted(defender.type, defender.resistant, "NORMAL"):
				dmg = max(1, int(round(float(dmg) * RESISTANCE_MULTIPLIER)))
			defender.current_hp = max(0, defender.current_hp - dmg)
			log_action("🛡️ [b]%s[/b]: [color=cyan]Turtle Shell[/color] ([b]%d DMG[/b], +20%% / +%d SPD)" % [actor.name, dmg, ts_gain], "ENEMY")
			lunge_card(enemy_card_img, false)
			play_damage_hit(player_card_img, "NORMAL", dmg)
			spawn_floating_combat_number(player_card_img, -dmg, false)
			if action.has("state_sync") and typeof(action["state_sync"]) == TYPE_DICTIONARY:
				_apply_online_state_sync(action["state_sync"], false)
			update_ui()
			check_active_faint()
		var timer = get_tree().create_timer(2.0)
		timer.timeout.connect(func():
			if is_battle_over:
				is_processing_opponent_action = false
				is_busy = false
				return
			if is_enemy_fainting or is_player_fainting:
				var wait_t = get_tree().create_timer(0.4)
				wait_t.timeout.connect(func():
					if not is_battle_over:
						end_enemy_turn()
				)
				return
			end_enemy_turn()
		)
	elif action_type == "SWAP":
		var target_name = str(action.get("target_name", ""))
		var target_idx = -1
		if not target_name.is_empty():
			for i in range(enemy_team.size()):
				if i != active_enemy_idx and enemy_team[i].name == target_name and enemy_team[i].current_hp > 0:
					target_idx = i
					break
		if target_idx == -1:
			var benched_slot_idx = int(action.get("benched_slot_idx", 0))
			var benched_indices = get_benched_enemy_indices()
			if benched_slot_idx < benched_indices.size():
				target_idx = benched_indices[benched_slot_idx]
				
		if target_idx != -1 and target_idx < enemy_team.size():
			var current = get_active_enemy()
			if current:
				current.toxic_counter = 0
				current.is_confused = false
				current.confused_turns = 0
				current.is_seeded_turns = 0
				current.is_constricted_dmg = 0
				current.constricted_turns = 0
				current.shield_reduction = 0
				current.shield_turns = 0
				current.wall_hp = 0
				current.is_evasive = false
				current.evasive_reflects_dmg = 0
				current.is_digging = false
				current.charging_move = ""
				current.rest_next_turn = false
				current.damage_buff = 0
				current.damage_buff_turns = 0
				current.foe_damage_debuff = 0
				current.foe_damage_debuff_turns = 0
				current.temp_speed_mod = 0
				if current.has_method("reset_stat_modifiers"):
					current.reset_stat_modifiers()
				_cleanse_pokemon_status(current)
			active_enemy_idx = target_idx
			var target_pkmn = enemy_team[target_idx]
			_trigger_entry_passives(target_pkmn, get_active_player(), false)
			if action.has("state_sync") and typeof(action["state_sync"]) == TYPE_DICTIONARY:
				_apply_online_state_sync(action["state_sync"], false)
			log_action("🔄 %s → [b]%s[/b]" % [current.name, target_pkmn.name], "ENEMY")
			
			var orig_e_pos = enemy_card_img.position
			update_ui()
			set_controls_enabled(false)
			enemy_card_img.position = orig_e_pos + Vector2(0, -35.0)
			enemy_card_img.modulate = Color(1.0, 1.0, 1.0, 0.0)
			GameData.play_combat_sfx("switch")
			var sw_tween = create_tween()
			sw_tween.set_parallel(true)
			sw_tween.tween_property(enemy_card_img, "position:y", orig_e_pos.y, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			sw_tween.tween_property(enemy_card_img, "modulate:a", 1.0, 0.3)
			sw_tween.chain().finished.connect(func():
				if is_instance_valid(enemy_card_img):
					if enemy_card_img.get_parent() is Container:
						enemy_card_img.get_parent().queue_sort()
					else:
						enemy_card_img.position = orig_e_pos
					enemy_card_img.modulate = Color.WHITE
			)
			
		var timer = get_tree().create_timer(1.8)
		timer.timeout.connect(func():
			if is_battle_over:
				is_processing_opponent_action = false
				is_busy = false
				return
			end_enemy_turn()
		)
	elif action_type == "RECHARGE":
		var actor = get_active_enemy()
		if actor and action.has("status_clears") and typeof(action["status_clears"]) == TYPE_DICTIONARY:
			_apply_opponent_status_clears(actor, action["status_clears"])
		var rec = min(actor.recover_amount, actor.max_energy - actor.current_energy)
		actor.current_energy += rec
		log_action("⚡ [b]%s[/b] +%d⚡ (%d/%d)" % [actor.name, rec, actor.current_energy, actor.max_energy], "ENEMY")
		GameData.play_combat_sfx("power up.wav")
		spawn_floating_combat_number(enemy_card_img, rec, false, false, true)
		if action.has("state_sync") and typeof(action["state_sync"]) == TYPE_DICTIONARY:
			_apply_online_state_sync(action["state_sync"], false)
		update_ui()
		set_controls_enabled(false)
		var timer = get_tree().create_timer(1.6)
		timer.timeout.connect(func():
			if is_battle_over:
				is_processing_opponent_action = false
				is_busy = false
				return
			end_enemy_turn()
		)
	elif action_type == "SURRENDER":
		is_processing_opponent_action = false
		is_busy = false
		_on_online_opponent_surrender()

func _finalize_online_tourney_battle(won: bool) -> String:
	if GameData.is_online_pvp:
		OnlineManager.stop_polling()
	if not _online_tourney_ach_recorded:
		_online_tourney_ach_recorded = true
		GameData.record_online_tourney_battle()
	process_defeated_enemies()
	var g_gain = combat_earned_gold
	var d_gain = combat_earned_diamonds
	if g_gain > 0:
		GameData.campaign_gold += g_gain
		GameData.online_tourney_earned_gold += g_gain
	if d_gain > 0:
		GameData.player_diamonds += d_gain
		GameData.online_tourney_earned_diamonds += d_gain
	GameData.award_online_tourney_post_match_exp(won)
	GameData.heal_online_tourney_team_full()
	GameData.online_tourney_last_match_won = won
	GameData.online_tourney_last_match_finished = true
	GameData.online_tourney_return_to_camp = true

	var my_uid = OnlineManager.tourney_my_uid if not OnlineManager.tourney_my_uid.is_empty() else GameData.get_online_tourney_player_uid()
	var opp_uid = GameData.online_tourney_opponent_uid
	var w_uid = my_uid if won else opp_uid
	var l_uid = opp_uid if won else my_uid
	OnlineManager.report_tourney_match_result(GameData.online_tourney_match_index, w_uid, l_uid, GameData.get_online_tourney_team_ids())
	GameData.save_profile()

	var loot_line = ""
	if g_gain > 0 or d_gain > 0:
		loot_line = "\n💰 +%d G  |  💎 +%d %s" % [g_gain, d_gain, GameData.tr_text("Diamonds", "Diamantes")]
	return loot_line

func _on_online_opponent_surrender() -> void:
	if is_battle_over:
		return
	is_battle_over = true
	is_victory = true
	_online_ended_by_forfeit = true
	GameData.online_return_to_rematch_lobby = false
	OnlineManager.stop_polling()
	GameData.stats_battles_total += 1
	if GameData.is_online_pvp:
		GameData.stats_pvp_total += 1
		GameData.stats_pvp_wins += 1
	GameData.stats_battles_won += 1
	GameData.check_all_achievements()
	GameData.save_profile()
	if GameData.is_online_tourney_mode:
		var loot_txt = _finalize_online_tourney_battle(true)
		show_game_over(
			GameData.tr_text("🏆 VICTORY BY FORFEIT!", "🏆 ¡VICTORIA POR RETIRO!"),
			GameData.tr_text("Opponent %s left the match.%s\nReturn to Tourney Camp to advance.", "El rival %s abandonó el combate.%s\nVuelve al Campamento del Torneo para avanzar.") % [GameData.online_rival_name, loot_txt]
		)
	else:
		show_game_over(
			GameData.tr_text("🏆 VICTORY BY FORFEIT!", "🏆 ¡VICTORIA POR RETIRO!"),
			GameData.tr_text("Opponent %s has forfeited or left the battle.", "El rival %s se retiró o abandonó el combate.") % GameData.online_rival_name
		)

func _setup_battle_hud_theme() -> void:
	if has_node("MainContainer/EnemySection"):
		GameData.apply_gba_frame($MainContainer/EnemySection, "", 12, 10, 0.93)
		$MainContainer/EnemySection.custom_minimum_size = Vector2(0, 230)
	if has_node("MainContainer/PlayerSection"):
		GameData.apply_gba_frame($MainContainer/PlayerSection, "", 12, 10, 0.93)
		$MainContainer/PlayerSection.custom_minimum_size = Vector2(0, 230)
	if has_node("MainContainer/CenterLog"):
		GameData.apply_gba_frame($MainContainer/CenterLog, "", 10, 6, 0.92)
	if game_over_card:
		GameData.apply_gba_frame(game_over_card, "", 16, 14, 0.97)
		
	# Marcos independientes con estilo retro para los 3 Battle Logs
	var enemy_log_box = StyleBoxFlat.new()
	enemy_log_box.bg_color = Color(0.12, 0.05, 0.06, 0.92) # Tinte vino/rojo oscuro
	enemy_log_box.border_color = Color(0.85, 0.32, 0.35, 0.95) # Borde rojo carmesí nítido
	enemy_log_box.set_border_width_all(1)
	enemy_log_box.border_width_left = 3 # Acento lateral rojo
	enemy_log_box.set_corner_radius_all(6)
	enemy_log_box.content_margin_left = 8
	enemy_log_box.content_margin_right = 8
	enemy_log_box.content_margin_top = 4
	enemy_log_box.content_margin_bottom = 4
	if enemy_log_panel:
		enemy_log_panel.add_theme_stylebox_override("panel", enemy_log_box)

	var neutral_log_box = StyleBoxFlat.new()
	neutral_log_box.bg_color = Color(0.08, 0.11, 0.17, 0.94) # Azul medianoche titanio
	neutral_log_box.border_color = Color(0.85, 0.70, 0.28, 0.95) # Borde dorado/ámbar suave
	neutral_log_box.set_border_width_all(1)
	neutral_log_box.border_width_left = 3 # Acento lateral dorado
	neutral_log_box.set_corner_radius_all(6)
	neutral_log_box.content_margin_left = 8
	neutral_log_box.content_margin_right = 8
	neutral_log_box.content_margin_top = 4
	neutral_log_box.content_margin_bottom = 4
	if neutral_log_panel:
		neutral_log_panel.add_theme_stylebox_override("panel", neutral_log_box)

	var player_log_box = StyleBoxFlat.new()
	player_log_box.bg_color = Color(0.05, 0.12, 0.07, 0.92) # Tinte verde bosque oscuro
	player_log_box.border_color = Color(0.32, 0.82, 0.45, 0.95) # Borde verde esmeralda nítido
	player_log_box.set_border_width_all(1)
	player_log_box.border_width_left = 3 # Acento lateral verde
	player_log_box.set_corner_radius_all(6)
	player_log_box.content_margin_left = 8
	player_log_box.content_margin_right = 8
	player_log_box.content_margin_top = 4
	player_log_box.content_margin_bottom = 4
	if player_log_panel:
		player_log_panel.add_theme_stylebox_override("panel", player_log_box)
		
	var enemy_card_style = StyleBoxFlat.new()
	enemy_card_style.bg_color = Color("#101822")
	enemy_card_style.border_color = Color("#2a6888")
	enemy_card_style.set_border_width_all(2)
	enemy_card_style.set_corner_radius_all(4)
	enemy_card_style.content_margin_left = 6
	enemy_card_style.content_margin_top = 4
	enemy_card_style.content_margin_right = 6
	enemy_card_style.content_margin_bottom = 4
	
	if enemy_bench_1:
		enemy_bench_1.add_theme_stylebox_override("panel", enemy_card_style)
	if enemy_bench_2:
		enemy_bench_2.add_theme_stylebox_override("panel", enemy_card_style)
	if enemy_bench_3:
		enemy_bench_3.add_theme_stylebox_override("panel", enemy_card_style)
		
	# Estilo GBA táctil biselado para botones de combate y barra superior
	if btn_move1:
		GameData.apply_gba_button_style(btn_move1, Color("#245E8A"), Color("#60B8F8"))
	if btn_move2:
		GameData.apply_gba_button_style(btn_move2, Color("#983228"), Color("#FF8874"))
	if btn_recover:
		GameData.apply_gba_button_style(btn_recover, Color("#24884E"), Color("#78F0A8"))
	var btn_bag_node = find_child("BtnBag", true, false)
	if btn_bag_node is Button:
		GameData.apply_gba_button_style(btn_bag_node, Color("#604C9E"), Color("#B4A0F8"))
	if btn_back_menu:
		GameData.apply_gba_button_style(btn_back_menu, Color("#882828"), Color("#F47878"))
	if btn_type_chart:
		GameData.apply_gba_button_style(btn_type_chart, Color("#286490"), Color("#70C8FA"))
	if btn_speed:
		GameData.apply_gba_button_style(btn_speed, Color("#26607E"), Color("#68CCF8"))
	if btn_settings:
		GameData.apply_gba_button_style(btn_settings, Color("#5E4B9E"), Color("#B4A0F8"))
	var btn_info_node = $MainContainer/TopBar.get_node_or_null("BtnDetailsInfo") if has_node("MainContainer/TopBar") else null
	if btn_info_node is Button:
		GameData.apply_gba_button_style(btn_info_node, Color("#287050"), Color("#78E8B0"))
	if btn_game_over_menu:
		GameData.apply_gba_button_style(btn_game_over_menu, Color("#24884E"), Color("#78F0A8"))
	if btn_restart:
		GameData.apply_gba_button_style(btn_restart, Color("#C48418"), Color("#FFE066"))

	# Marcos GBA 9-slice elegidos por el jugador en todos los modales de combate
	if type_chart_panel:
		GameData.apply_gba_frame(type_chart_panel, "", 12, 10, 0.97)
	if settings_panel:
		GameData.apply_gba_frame(settings_panel, "", 12, 10, 0.97)
	var bag_card_node = find_child("BagCard", true, false)
	if bag_card_node is PanelContainer:
		GameData.apply_gba_frame(bag_card_node, "", 12, 10, 0.97)
	var forfeit_card_node = find_child("ForfeitCard", true, false)
	if forfeit_card_node is PanelContainer:
		GameData.apply_gba_frame(forfeit_card_node, "", 12, 10, 0.97)
		
	var tc_sub_sb = StyleBoxFlat.new()
	tc_sub_sb.bg_color = Color(0.08, 0.12, 0.18, 0.95)
	tc_sub_sb.border_color = Color(0.25, 0.45, 0.65, 0.8)
	tc_sub_sb.set_border_width_all(1)
	tc_sub_sb.set_corner_radius_all(4)
	if type_chart_matchup_panel:
		type_chart_matchup_panel.add_theme_stylebox_override("panel", tc_sub_sb)

	var tc_grid_sb = StyleBoxFlat.new()
	tc_grid_sb.bg_color = Color(0.06, 0.08, 0.12, 0.95)
	tc_grid_sb.border_color = Color(0.2, 0.3, 0.4, 0.8)
	tc_grid_sb.set_border_width_all(1)
	tc_grid_sb.set_corner_radius_all(4)
	if type_chart_grid_panel:
		type_chart_grid_panel.add_theme_stylebox_override("panel", tc_grid_sb)

	var tc_detail_sb = StyleBoxFlat.new()
	tc_detail_sb.bg_color = Color(0.07, 0.10, 0.15, 0.9)
	tc_detail_sb.border_color = Color(0.2, 0.35, 0.5, 0.6)
	tc_detail_sb.set_border_width_all(1)
	tc_detail_sb.set_corner_radius_all(4)
	if type_chart_detail_panel:
		type_chart_detail_panel.add_theme_stylebox_override("panel", tc_detail_sb)

	var tc_inc_sb = StyleBoxFlat.new()
	tc_inc_sb.bg_color = Color(0.06, 0.08, 0.12, 0.8)
	tc_inc_sb.border_color = Color(0.2, 0.28, 0.38, 0.5)
	tc_inc_sb.set_border_width_all(1)
	tc_inc_sb.set_corner_radius_all(4)
	if type_chart_inc_panel:
		type_chart_inc_panel.add_theme_stylebox_override("panel", tc_inc_sb)
		
	# Estilo GBA para botones de opciones (Recharge, Bag)
	var opt_btn_style = StyleBoxFlat.new()
	opt_btn_style.bg_color = Color("#121b26")
	opt_btn_style.border_color = Color("#2a6080")
	opt_btn_style.set_border_width_all(2)
	opt_btn_style.set_corner_radius_all(6)
	opt_btn_style.content_margin_left = 10
	opt_btn_style.content_margin_right = 10
	opt_btn_style.content_margin_top = 4
	opt_btn_style.content_margin_bottom = 4
	
	var opt_hover = opt_btn_style.duplicate()
	opt_hover.border_color = Color("#ff9800")
	opt_hover.bg_color = Color("#18283a")
	
	if btn_recover:
		btn_recover.add_theme_stylebox_override("normal", opt_btn_style)
		btn_recover.add_theme_stylebox_override("hover", opt_hover)
	if btn_bag:
		btn_bag.add_theme_stylebox_override("normal", opt_btn_style)
		btn_bag.add_theme_stylebox_override("hover", opt_hover)
		
	# Estilo de píldora para TurnBadge
	var tb_style = StyleBoxFlat.new()
	tb_style.bg_color = Color("#0e1622")
	tb_style.border_color = Color("#285878")
	tb_style.set_border_width_all(1)
	tb_style.set_corner_radius_all(4)
	tb_style.content_margin_left = 10
	tb_style.content_margin_right = 10
	tb_style.content_margin_top = 3
	tb_style.content_margin_bottom = 3
	if turn_badge:
		turn_badge.add_theme_stylebox_override("normal", tb_style)

func _apply_hp_bar_styles(bar: ProgressBar, cur_hp: int, max_hp: int) -> void:
	if not bar:
		return
	bar.max_value = max(1, max_hp)
	bar.value = max(0, cur_hp)
	
	# Background style: Dark empty slot (canal de drenaje visible)
	var bg = StyleBoxFlat.new()
	bg.bg_color = Color("#181c22")
	bg.border_color = Color("#3e4656")
	bg.set_border_width_all(1)
	bg.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", bg)
	
	# Fill style: Verde (> 50%) / Amarillo (<= 50%) / Rojo (<= 20%)
	var ratio = float(cur_hp) / float(max(1, max_hp))
	var fill_color = Color("#58d858")
	var highlight = Color("#88f888")
	if ratio <= 0.2:
		fill_color = Color("#e83030") # Rojo crítico
		highlight = Color("#f87070")
	elif ratio <= 0.5:
		fill_color = Color("#f8b030") # Amarillo precaución
		highlight = Color("#f8e070")
		
	var fill = StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.border_color = highlight
	fill.border_width_top = 1
	fill.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("fill", fill)

func _update_bench_button(btn: Button, team: Array, benched_indices: Array, slot_idx: int) -> void:
	if not btn:
		return
	if slot_idx >= benched_indices.size():
		btn.visible = false
		return
		
	btn.visible = true
	var pkmn = team[benched_indices[slot_idx]]
	var is_alive = (pkmn.current_hp > 0)
	var allowed = _is_turn_action_allowed() and is_alive
	btn.disabled = not allowed
	btn.text = ""
	
	var pb = btn.get_node_or_null("CardContent/Pokeball")
	if pb:
		pb.texture = load("res://assets/ui/pokeball_faint.png") if not is_alive else (load("res://assets/ui/pokeball_active.png") if allowed else load("res://assets/ui/pokeball_normal.png"))
		
	var ico = btn.get_node_or_null("CardContent/Details/Header/TypeIcon")
	if ico:
		ico.texture = GameData.get_type_icon_texture(pkmn.type)
		
	var n_lbl = btn.get_node_or_null("CardContent/Details/Header/Name")
	if n_lbl:
		var owner_tag = ""
		if _is_coop_battle() and team == player_team:
			var is_mine = (str(pkmn.get_meta("owner_role", "HOST")) == OnlineManager.coop_my_role)
			owner_tag = (" [Tú]" if GameData.is_spanish() else " [You]") if is_mine else (" [🤝]" )
		n_lbl.text = ("%s%s 🎒" % [pkmn.name, owner_tag]) if (pkmn.held_item != "") else ("%s%s" % [pkmn.name, owner_tag])
		n_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		n_lbl.clip_text = true
		n_lbl.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0) if is_alive else Color(0.6, 0.6, 0.6))
		
	var active_opp = get_active_enemy() if team == player_team else get_active_player()
	var spd_val = get_pokemon_effective_speed(pkmn, active_opp)
	var spd_lbl = btn.get_node_or_null("CardContent/Details/Header/SpdText")
	if not spd_lbl:
		var header = btn.get_node_or_null("CardContent/Details/Header")
		if header:
			spd_lbl = Label.new()
			spd_lbl.name = "SpdText"
			spd_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			spd_lbl.add_theme_font_size_override("font_size", 10)
			spd_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			header.add_child(spd_lbl)
	if spd_lbl:
		spd_lbl.text = "SPD: %d" % spd_val
		spd_lbl.add_theme_color_override("font_color", Color(0.45, 0.85, 1.0) if is_alive else Color(0.5, 0.5, 0.5))
		
	var hp_bar = btn.get_node_or_null("CardContent/Details/HPSection/MiniHPBar")
	if hp_bar:
		_apply_hp_bar_styles(hp_bar, pkmn.current_hp, pkmn.max_hp)
		
	var hp_lbl = btn.get_node_or_null("CardContent/Details/HPSection/HPText")
	if hp_lbl:
		if not is_alive:
			hp_lbl.text = "💀 KO"
			hp_lbl.add_theme_color_override("font_color", Color("#e84040"))
		else:
			hp_lbl.text = "%d/%d" % [pkmn.current_hp, pkmn.max_hp]
			hp_lbl.add_theme_color_override("font_color", Color(0.8, 0.9, 1.0))

	var en_lbl = btn.get_node_or_null("CardContent/Details/HPSection/EnergyText")
	if not en_lbl:
		var hp_sec = btn.get_node_or_null("CardContent/Details/HPSection")
		if hp_sec:
			en_lbl = Label.new()
			en_lbl.name = "EnergyText"
			en_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			en_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			en_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			en_lbl.add_theme_font_size_override("font_size", 9)
			hp_sec.add_child(en_lbl)
	if en_lbl:
		en_lbl.text = "⚡%d/%d" % [pkmn.current_energy, pkmn.max_energy] if is_alive else ""
		en_lbl.add_theme_color_override("font_color", Color("#FFD54F"))

	_update_bench_card_style(btn, allowed, is_alive)

func _update_enemy_bench_card(card: PanelContainer, team: Array, benched_indices: Array, slot_idx: int) -> void:
	if not card:
		return
	if slot_idx >= benched_indices.size():
		card.visible = false
		return
		
	card.visible = true
	var pkmn = team[benched_indices[slot_idx]]
	var is_alive = (pkmn.current_hp > 0)
	
	var pb = card.get_node_or_null("CardContent/Pokeball")
	if pb:
		pb.texture = load("res://assets/ui/pokeball_faint.png") if not is_alive else load("res://assets/ui/pokeball_normal.png")
		
	var ico = card.get_node_or_null("CardContent/Details/Header/TypeIcon")
	if ico:
		ico.texture = GameData.get_type_icon_texture(pkmn.type)
		
	var n_lbl = card.get_node_or_null("CardContent/Details/Header/Name")
	if n_lbl:
		var bench_lvl_tag = " Lv.%d" % pkmn.level if ("level" in pkmn and int(pkmn.level) > 1) else ""
		n_lbl.text = "%s%s" % [pkmn.name, bench_lvl_tag]
		n_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		n_lbl.clip_text = true
		n_lbl.add_theme_color_override("font_color", Color(0.85, 0.9, 0.95) if is_alive else Color(0.55, 0.55, 0.55))
		
	var active_opp = get_active_player()
	var spd_val = get_pokemon_effective_speed(pkmn, active_opp)
	var spd_lbl = card.get_node_or_null("CardContent/Details/Header/SpdText")
	if not spd_lbl:
		var header = card.get_node_or_null("CardContent/Details/Header")
		if header:
			spd_lbl = Label.new()
			spd_lbl.name = "SpdText"
			spd_lbl.add_theme_font_size_override("font_size", 10)
			spd_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			header.add_child(spd_lbl)
	if spd_lbl:
		spd_lbl.text = "SPD: %d" % spd_val
		spd_lbl.add_theme_color_override("font_color", Color(0.45, 0.85, 1.0) if is_alive else Color(0.5, 0.5, 0.5))
		
	var hp_bar = card.get_node_or_null("CardContent/Details/HPSection/MiniHPBar")
	if hp_bar:
		_apply_hp_bar_styles(hp_bar, pkmn.current_hp, pkmn.max_hp)
		
	var hp_lbl = card.get_node_or_null("CardContent/Details/HPSection/HPText")
	if hp_lbl:
		if not is_alive:
			hp_lbl.text = "💀 KO"
			hp_lbl.add_theme_color_override("font_color", Color("#e84040"))
		else:
			hp_lbl.text = "%d/%d" % [pkmn.current_hp, pkmn.max_hp]
			hp_lbl.add_theme_color_override("font_color", Color(0.75, 0.85, 0.95))

	var en_lbl = card.get_node_or_null("CardContent/Details/HPSection/EnergyText")
	if not en_lbl:
		var hp_sec = card.get_node_or_null("CardContent/Details/HPSection")
		if hp_sec:
			en_lbl = Label.new()
			en_lbl.name = "EnergyText"
			en_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			en_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			en_lbl.add_theme_font_size_override("font_size", 9)
			hp_sec.add_child(en_lbl)
	if en_lbl:
		en_lbl.text = "⚡%d/%d" % [pkmn.current_energy, pkmn.max_energy] if is_alive else ""
		en_lbl.add_theme_color_override("font_color", Color("#FFD54F"))

func _update_bench_card_style(btn: Button, allowed: bool, is_alive: bool) -> void:
	var sb_norm = StyleBoxFlat.new()
	sb_norm.bg_color = Color("#121e2a") if is_alive else Color("#0e1318")
	sb_norm.border_color = Color("#ff9800") if allowed else (Color("#2a6888") if is_alive else Color("#262c36"))
	sb_norm.set_border_width_all(2)
	sb_norm.set_corner_radius_all(4)
	sb_norm.content_margin_left = 6
	sb_norm.content_margin_top = 4
	sb_norm.content_margin_right = 6
	sb_norm.content_margin_bottom = 4
	btn.add_theme_stylebox_override("normal", sb_norm)
	
	var sb_hover = sb_norm.duplicate()
	sb_hover.border_color = Color("#ff9800")
	sb_hover.bg_color = Color("#1c2e40")
	btn.add_theme_stylebox_override("hover", sb_hover)
	
	var sb_pressed = sb_norm.duplicate()
	sb_pressed.border_color = Color("#00e5ff")
	sb_pressed.bg_color = Color("#0c1620")
	btn.add_theme_stylebox_override("pressed", sb_pressed)
	
	var sb_dis = sb_norm.duplicate()
	sb_dis.bg_color = Color("#0e1216")
	sb_dis.border_color = Color("#222830")
	btn.add_theme_stylebox_override("disabled", sb_dis)

func _format_status_list(pkmn) -> Array:
	var list = []
	if not pkmn:
		return list
	# Negative statuses: clean icons only (detailed rules live in Trainer's Guide -> Statuses)
	if pkmn.burn_turns > 0:
		list.append("🔥")
	if pkmn.is_poisoned:
		list.append("☠️" if pkmn.toxic_envenomed else "🟣")
	if pkmn.is_flinched:
		list.append("💫")
	if pkmn.is_frozen:
		list.append("❄️")
	if pkmn.is_asleep_turns > 0:
		list.append("💤")
	if pkmn.is_paralyzed:
		list.append("⚡")
	if pkmn.is_confused:
		list.append("🌀")
	if pkmn.is_constricted_dmg > 0:
		list.append("🪢")
	if pkmn.is_seeded_turns > 0:
		list.append("🌱")
	if pkmn.shield_reduction > 0:
		list.append("🛡️ -%d" % pkmn.shield_reduction)
	if pkmn.wall_hp > 0:
		list.append("🧱 %d" % pkmn.wall_hp)
	if pkmn.is_evasive:
		list.append("💨")
	if pkmn.is_digging:
		list.append("⛏️")
	if "charging_move" in pkmn and pkmn.charging_move != "":
		if pkmn.charging_move == "Solar Beam":
			list.append("☀️")
		elif pkmn.charging_move == "Bounce":
			list.append("💨")
		else:
			list.append("⚡ %s" % pkmn.charging_move)
	if "rest_next_turn" in pkmn and pkmn.rest_next_turn:
		list.append("😴")
	if pkmn.damage_buff > 0:
		list.append("⚔️ +%d" % pkmn.damage_buff)
	if "temp_attack_mod" in pkmn and pkmn.temp_attack_mod != 0:
		list.append("⚔️ %+d" % pkmn.temp_attack_mod)
	if "temp_defense_mod" in pkmn and pkmn.temp_defense_mod != 0:
		list.append("🛡️ %+d" % pkmn.temp_defense_mod)
	if "temp_accuracy_mod" in pkmn and pkmn.temp_accuracy_mod != 0:
		list.append("🎯 %+d%%" % pkmn.temp_accuracy_mod)
	if "temp_evasion_mod" in pkmn and pkmn.temp_evasion_mod != 0:
		list.append("💨 %+d%%" % pkmn.temp_evasion_mod)
	return list

# --- ACTUALIZACIÓN DE INTERFAZ ---
func _format_passive_display(pkmn, opponent) -> String:
	if pkmn == null or not ("has_passive" in pkmn) or not pkmn.has_passive or pkmn.passive_name.is_empty():
		return ""
	var p_name = pkmn.passive_name
	var weather_act = (sandstorm_turns > 0 or hail_turns > 0 or grassy_terrain_turns > 0) and not _is_air_lock_active()
	match p_name:
		"Focus Energy":
			var my_spd = get_pokemon_effective_speed(pkmn, opponent)
			var foe_spd = get_pokemon_effective_speed(opponent, pkmn)
			return " | ✨ " + (GameData.tr_text("Focus Energy [+25%]", "Foco Energía [+25%]") if my_spd > foe_spd else "Focus Energy")
		"Guts":
			var has_st = (pkmn.burn_turns > 0 or pkmn.is_poisoned or pkmn.is_paralyzed or pkmn.is_frozen or pkmn.is_asleep_turns > 0)
			return " | 💪 " + ("Guts [+30%]" if has_st else "Guts")
		"Furia", "Rage":
			var is_act = (pkmn.current_hp <= int(ceil(float(pkmn.max_hp) * 0.5)) or pkmn.took_damage_last_turn)
			return " | 🔥 " + ("Furia [+25%]" if is_act else "Furia")
		"Furia Desatada", "Unbridled Rage":
			return " | 🔥 Furia Desatada [+25%]"
		"Escalada Furiosa", "Enraged Escalation":
			var bonus = max(0, round_number - 1) * 4
			return " | ⚡ Escalada [+%d DMG]" % bonus
		"Ira Celestial", "Celestial Wrath", "Vínculo Celestial":
			return " | ⚡ Ira Celestial [+30%/+10]" if bool(pkmn.get("celestial_enraged")) else " | 🕊️ Vínculo Celestial"
		"Sturdy":
			return " | 🛡️ " + ("Sturdy [1 HP]" if pkmn.current_hp == pkmn.max_hp else "Sturdy [-]")
		"Multiscale":
			return " | 🛡️ " + ("Multiscale [-35%]" if pkmn.current_hp == pkmn.max_hp else "Multiscale [-]")
		"Chlorophyll", "Swift Swim", "Weather Rush", "Sand Rush":
			return " | ⚡ %s%s" % [p_name, " [+25% VEL]" if weather_act else ""]
		"Huge Power":
			return " | 💪 Huge Power [+35%]"
		"Hustle":
			return " | ⚔️ Hustle [+30%/-15%]"
		"Truant":
			return " | 😴 Truant [+40%]"
		"Technician":
			return " | ⚙️ Technician [+35%]"
		"Swarm":
			var low_hp = pkmn.current_hp <= int(ceil(float(pkmn.max_hp) * 0.50))
			return " | 🐛 Swarm" + (" [+35%]" if low_hp else "")
		"Flash Fire":
			return " | 🔥 Flash Fire" + (" [+30%]" if bool(pkmn.get("flash_fire_boosted")) else "")
		"Speed Boost":
			var stks_pct = mini(5, maxi(0, int(pkmn.get("speed_boost_stacks")))) * 10
			return " | ⚡ Speed Boost" + ((" [+%d%% VEL]" % stks_pct) if stks_pct > 0 else "")
		"Slow Start":
			return " | ⏳ Slow Start" + (" [-25%]" if round_number <= 2 else " [+25%]")
		"Rock Head":
			return " | 🪨 Rock Head"
		"Levitate":
			return " | 🌪️ Levitate"
		"Wonder Guard":
			return " | 🛡️ Wonder Guard"
		"Slimy":
			return " | 🛡️ Slimy [-50%]"
	return " | ✨ %s" % p_name

func update_ui() -> void:
	if player_team.is_empty() or enemy_team.is_empty():
		return
	
	_update_combat_log_headers()
		
	var active_e = get_active_enemy()
	var enemy_benched_idx = get_benched_enemy_indices()
	
	if enemy_card_img and enemy_card_img.has_method("setup"):
		enemy_card_img.setup(active_e, true)
	else:
		var e_tex = GameData.get_pokemon_texture(active_e.texture_path)
		if e_tex and enemy_card_img.texture != e_tex:
			enemy_card_img.texture = e_tex
			
	var active_p_peek = get_active_player()
	var e_pas = _format_passive_display(active_e, active_p_peek)
	var e_held = " | 🎒 %s" % GameData.get_item_display_name(active_e.held_item) if ("held_item" in active_e and active_e.held_item != "") else ""
	var e_nat_txt = GameData.format_pokemon_upgrade_badge(active_e, false)
	enemy_type_icon.texture = GameData.get_type_icon_texture(active_e.type)
	var e_lvl_tag = " Lv.%d" % maxi(1, int(active_e.level)) if ("level" in active_e) else ""
	enemy_name_lbl.text = "%s%s (SPD: %d)" % [active_e.name, e_lvl_tag, get_pokemon_effective_speed(active_e, active_p_peek)]
	enemy_type_lbl.text = "%s · %s%s%s" % [active_e.type, e_nat_txt, e_pas, e_held]
	enemy_type_lbl.add_theme_color_override("font_color", GameData.get_type_primary_color(active_e.type))
	
	enemy_bench_lbl.text = ("👥 " + GameData.tr_text("RIVAL'S BENCH:", "BANCA RIVAL:")) if not enemy_benched_idx.is_empty() else ("👥 " + GameData.tr_text("RIVAL'S BENCH: (Empty)", "BANCA RIVAL: (Vacía)"))
	_update_enemy_bench_card(enemy_bench_1, enemy_team, enemy_benched_idx, 0)
	_update_enemy_bench_card(enemy_bench_2, enemy_team, enemy_benched_idx, 1)
	if enemy_bench_3:
		_update_enemy_bench_card(enemy_bench_3, enemy_team, enemy_benched_idx, 2)
	
	if is_crystal_onix_boss_battle():
		enemy_hp_bar.max_value = 750
		enemy_hp_bar.value = min(boss_damage_taken_total, 750)
		_apply_hp_bar_styles(enemy_hp_bar, min(boss_damage_taken_total, 750), 750)
		enemy_hp_lbl.text = "💎 %d DMG (💎 %d/50)" % [boss_damage_taken_total, get_boss_diamond_rewards_for_damage(boss_damage_taken_total)]
	else:
		enemy_hp_bar.max_value = active_e.max_hp
		enemy_hp_bar.value = active_e.current_hp
		_apply_hp_bar_styles(enemy_hp_bar, active_e.current_hp, active_e.max_hp)
		enemy_hp_lbl.text = "%d / %d" % [active_e.current_hp, active_e.max_hp]
	enemy_energy_lbl.text = GameData.tr_text("Energy: ", "Energía: ") + get_energy_icons(active_e.current_energy, active_e.max_energy)
	enemy_status_lbl.text = "  ".join(_format_status_list(active_e))
	
	# Jugador
	var active_p = get_active_player()
	var player_benched_idx = get_benched_player_indices()
	
	if player_card_img and player_card_img.has_method("setup"):
		player_card_img.setup(active_p, false)
	else:
		var p_tex = GameData.get_pokemon_texture(active_p.texture_path)
		if p_tex and player_card_img.texture != p_tex:
			player_card_img.texture = p_tex
			
	var p_pas = _format_passive_display(active_p, active_e)
	var p_held = " | 🎒 %s" % GameData.get_item_display_name(active_p.held_item) if ("held_item" in active_p and active_p.held_item != "") else ""
	var p_nat_txt = GameData.format_pokemon_upgrade_badge(active_p, false)
	var p_lvl_tag = " Lv.%d" % maxi(1, int(active_p.level)) if ("level" in active_p) else ""
	player_type_icon.texture = GameData.get_type_icon_texture(active_p.type)
	var coop_owner_lbl = ""
	if _is_coop_battle():
		var is_mine_a = (str(active_p.get_meta("owner_role", "HOST")) == OnlineManager.coop_my_role)
		coop_owner_lbl = (" [%s]" % (GameData.tr_text("You", "Tú") if is_mine_a else _get_active_coop_owner_name()))
	player_name_lbl.text = "%s%s%s (SPD: %d)" % [active_p.name, p_lvl_tag, coop_owner_lbl, get_pokemon_effective_speed(active_p, active_e)]
	player_type_lbl.text = "%s · %s%s%s" % [active_p.type, p_nat_txt, p_pas, p_held]
	player_type_lbl.add_theme_color_override("font_color", GameData.get_type_primary_color(active_p.type))
	
	var is_p2 = (not is_player_turn and GameData.is_pvp_mode)
	var active_benched_idx = enemy_benched_idx if is_p2 else player_benched_idx
	var active_bench_team = enemy_team if is_p2 else player_team
	
	player_bench_lbl.text = ("👥 " + GameData.tr_text("YOUR BENCH:", "TU BANCA:")) if not active_benched_idx.is_empty() else ("👥 " + GameData.tr_text("YOUR BENCH: (Empty)", "TU BANCA: (Vacía)"))
	
	_update_bench_button(btn_switch_1, active_bench_team, active_benched_idx, 0)
	_update_bench_button(btn_switch_2, active_bench_team, active_benched_idx, 1)
	if btn_switch_3:
		_update_bench_button(btn_switch_3, active_bench_team, active_benched_idx, 2)
		
	player_hp_bar.max_value = active_p.max_hp
	player_hp_bar.value = active_p.current_hp
	_apply_hp_bar_styles(player_hp_bar, active_p.current_hp, active_p.max_hp)
	player_hp_lbl.text = "%d / %d" % [active_p.current_hp, active_p.max_hp]
	if active_p.max_energy > 6:
		player_energy_lbl.text = get_energy_icons(active_p.current_energy, active_p.max_energy)
	else:
		player_energy_lbl.text = GameData.tr_text("Energy: ", "Energía: ") + get_energy_icons(active_p.current_energy, active_p.max_energy)
	
	# Barra de EXP en Campaña (oculta en Juego Libre)
	if GameData.is_campaign_mode and player_exp_box:
		player_exp_box.visible = true
		var req_exp = active_p.get_required_exp()
		if req_exp <= 0:
			player_exp_bar.max_value = 1
			player_exp_bar.value = 1
			player_exp_lbl.text = "⭐ EXP: MAX (Final Stage)"
			player_exp_lbl.add_theme_color_override("font_color", Color("#81D4FA"))
		else:
			player_exp_bar.max_value = req_exp
			player_exp_bar.value = min(req_exp, active_p.current_exp)
			var target_id = GameData.get_evolution_target_id(active_p.id)
			if active_p.current_exp >= req_exp:
				if target_id != -1 and GameData.is_pokemon_unlocked(target_id):
					var target_name = GameData.pokemon_catalog.get(target_id, {}).get("name", "evolution")
					player_exp_lbl.text = "⭐ EXP: %d / %d (Ready for %s!)" % [active_p.current_exp, req_exp, target_name]
					player_exp_lbl.add_theme_color_override("font_color", Color("#FFD700"))
				elif target_id != -1:
					var target_name = GameData.pokemon_catalog.get(target_id, {}).get("name", "evolution")
					player_exp_lbl.text = "🔒 EXP: %d / %d (Missing %s card)" % [active_p.current_exp, req_exp, target_name]
					player_exp_lbl.add_theme_color_override("font_color", Color("#FF8A80"))
				else:
					player_exp_lbl.text = "⭐ EXP: %d / %d (Ready)" % [active_p.current_exp, req_exp]
					player_exp_lbl.add_theme_color_override("font_color", Color("#FFD700"))
			else:
				player_exp_lbl.text = "⭐ EXP: %d / %d" % [active_p.current_exp, req_exp]
				player_exp_lbl.add_theme_color_override("font_color", Color("#64B5F6"))
	elif player_exp_box:
		player_exp_box.visible = false
	player_status_lbl.text = "  ".join(_format_status_list(active_p))
	
	if player_status_overlay and active_p:
		player_status_overlay.update_statuses(active_p)
	if enemy_status_overlay and active_e:
		enemy_status_overlay.update_statuses(active_e)
	
	update_move_button_labels()
	if GameData.is_spanish():
		GameData.apply_language_to_scene_tree()

func reset_selected_energy() -> void:
	selected_energy_move1 = -1
	selected_energy_move2 = -1

func _on_battle_language_changed(_new_lang: String) -> void:
	_update_combat_log_headers()
	update_ui()
	_render_combat_log()
	GameData.apply_language_to_scene_tree()

func _create_slot_button(slot_val: int, current_selected: int, move_idx: int, is_affordable: bool, is_boost_slot: bool, label_text: String) -> Button:
	var btn = Button.new()
	btn.custom_minimum_size = Vector2(28, 28)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.add_theme_font_size_override("font_size", 10)
	btn.text = label_text
	btn.focus_mode = Control.FOCUS_NONE
	
	var is_selected = (slot_val == current_selected)
	
	var sb = StyleBoxFlat.new()
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 0
	sb.content_margin_right = 0
	sb.content_margin_top = 0
	sb.content_margin_bottom = 0
	
	if not is_affordable:
		sb.bg_color = Color("#0f172a")
		if is_selected:
			sb.border_color = Color("#b45309")
			sb.set_border_width_all(1.5)
			btn.add_theme_color_override("font_color", Color("#d97706"))
			btn.add_theme_color_override("font_disabled_color", Color("#d97706"))
		else:
			sb.border_color = Color("#1e293b")
			sb.set_border_width_all(1)
			btn.add_theme_color_override("font_color", Color("#475569"))
			btn.add_theme_color_override("font_disabled_color", Color("#475569"))
	elif is_selected:
		if is_boost_slot:
			sb.bg_color = Color("#ea580c")
			sb.border_color = Color("#fde047")
			sb.set_border_width_all(2)
			btn.add_theme_color_override("font_color", Color("#ffffff"))
			btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
			btn.add_theme_color_override("font_pressed_color", Color("#ffffff"))
		else:
			sb.bg_color = Color("#f59e0b")
			sb.border_color = Color("#ffffff")
			sb.set_border_width_all(2)
			btn.add_theme_color_override("font_color", Color("#0f172a"))
			btn.add_theme_color_override("font_hover_color", Color("#000000"))
			btn.add_theme_color_override("font_pressed_color", Color("#000000"))
	else:
		sb.bg_color = Color("#1e293b")
		sb.border_color = Color("#ea580c" if is_boost_slot else "#475569")
		sb.set_border_width_all(1)
		btn.add_theme_color_override("font_color", Color("#fb923c" if is_boost_slot else "#cbd5e1"))
		btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
		
	var sb_hover = sb.duplicate()
	if is_selected:
		sb_hover.bg_color = sb.bg_color.lightened(0.12)
	elif is_affordable:
		sb_hover.bg_color = Color("#431407" if is_boost_slot else "#334155")
		sb_hover.border_color = Color("#f97316" if is_boost_slot else "#94a3b8")
		
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb_hover)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.add_theme_stylebox_override("disabled", sb)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	
	btn.disabled = not _is_turn_action_allowed() or not is_affordable
	
	btn.pressed.connect(func():
		if move_idx == 0:
			selected_energy_move1 = slot_val
		else:
			selected_energy_move2 = slot_val
		update_move_button_labels()
	)
	return btn

func update_single_move_ui(move_idx: int, move, slots_container: BoxContainer, btn: Button, p, active_e, _is_boosted_unused: bool = false) -> void:
	if not move or not btn:
		return
		
	btn.icon = GameData.get_type_icon_texture(move.type)
	btn.expand_icon = false
	
	var base_cost = get_effective_move_cost(move, p, active_e)
	var min_cost = get_effective_min_energy_req(move, p, active_e)
	var max_cost = base_cost
	var can_fraction = (base_cost > 0 and min_cost < base_cost)
	
	var current_selected = selected_energy_move1 if move_idx == 0 else selected_energy_move2
	
	if base_cost == 0:
		current_selected = 0
		if move_idx == 0: selected_energy_move1 = 0
		else: selected_energy_move2 = 0
	elif not can_fraction:
		current_selected = base_cost
		if move_idx == 0: selected_energy_move1 = base_cost
		else: selected_energy_move2 = base_cost
	else:
		if current_selected < min_cost or current_selected > max_cost:
			if p.current_energy >= base_cost:
				current_selected = base_cost
			elif p.current_energy >= min_cost:
				current_selected = min(p.current_energy, base_cost)
			else:
				current_selected = min_cost
		elif current_selected > p.current_energy and p.current_energy >= min_cost:
			current_selected = min(p.current_energy, base_cost)
			
		if move_idx == 0:
			selected_energy_move1 = current_selected
		else:
			selected_energy_move2 = current_selected

	if slots_container:
		for child in slots_container.get_children():
			slots_container.remove_child(child)
			child.queue_free()
			
		var req_cost_val = base_cost if base_cost > 0 else min_cost
		var cost_lbl = Label.new()
		cost_lbl.text = "Req: %d⚡" % req_cost_val
		cost_lbl.add_theme_font_size_override("font_size", 9)
		cost_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var is_enough = (p.current_energy >= min_cost)
		cost_lbl.add_theme_color_override("font_color", Color("#cbd5e1") if is_enough else Color("#f87171"))
		cost_lbl.visible = false
		slots_container.add_child(cost_lbl)
		
		if base_cost == 0:
			var is_affordable = (p.current_energy >= min_cost)
			var slot_btn = _create_slot_button(0, current_selected, move_idx, is_affordable, false, "0⚡")
			slots_container.add_child(slot_btn)
		elif can_fraction:
			for slot_val in range(min_cost, max_cost + 1):
				var is_affordable = (p.current_energy >= slot_val)
				var label_text = "%d⚡" % slot_val
				var slot_btn = _create_slot_button(slot_val, current_selected, move_idx, is_affordable, false, label_text)
				slots_container.add_child(slot_btn)
		else:
			var is_affordable = (p.current_energy >= base_cost)
			var slot_btn = _create_slot_button(base_cost, current_selected, move_idx, is_affordable, false, "%d⚡" % base_cost)
			slots_container.add_child(slot_btn)

	if p.current_energy < min_cost:
		btn.disabled = true
		btn.text = "%s\n%d DMG" % [move.name, move.base_damage]
		return
		
	btn.disabled = not _is_turn_action_allowed()
	
	var is_boosted = false
	
	if move.effect_type == "MULTI_ATTACK":
		var hits = max(1, current_selected)
		var per_hit_min = 9 if move.name == "Icicle Spear" else (8 if move.name in ["Bone Rush", "Fury Swipes"] else 7)
		var per_hit_max = 15 if move.name == "Icicle Spear" else (14 if move.name in ["Bone Rush", "Fury Swipes"] else 12)
		var est_min = hits * per_hit_min
		var est_max = hits * per_hit_max
		var ko_tag = " • ✨ KO" if (active_e and est_min >= active_e.current_hp and active_e.current_hp > 0) else ""
		btn.text = "%s (%dx)\n%d-%d DMG%s" % [
			move.name, hits, est_min, est_max, ko_tag
		]
	else:
		var spend_val = 0 if base_cost == 0 else current_selected
		var dmg = calculate_predicted_damage(p, active_e, move, spend_val, is_boosted)
		var ko_tag = " • ✨ KO" if (active_e and dmg >= active_e.current_hp and active_e.current_hp > 0) else ""
		var type_tag = ""
		if active_e and dmg > 0:
			if p.held_item == "dragon_fang" and GameData.is_pokemon_dragon(p):
				type_tag = " (x2)"
			elif GameData.types_match(active_e.weakness, move.type):
				type_tag = " (x2)"
			elif GameData.is_attack_resisted(active_e.type, active_e.resistant, move.type):
				type_tag = " (x0.5)"
		var is_partial = (spend_val < base_cost and base_cost > 1)
		var partial_tag = " [Parcial]" if GameData.is_spanish() else " [Partial]"
		var title_line = (move.name + partial_tag) if is_partial else move.name
		btn.text = "%s\n%d DMG%s%s" % [title_line, dmg, type_tag, ko_tag]

func update_move_button_labels() -> void:
	var is_p2 = (not is_player_turn and GameData.is_pvp_mode)
	var actor = get_active_enemy() if is_p2 else get_active_player()
	var defender = get_active_player() if is_p2 else get_active_enemy()
	if actor == null or actor.moves.is_empty():
		return
	var m1 = actor.moves[0]
	var m2 = actor.moves[1]
	
	update_single_move_ui(0, m1, move1_slots, btn_move1, actor, defender)
	update_single_move_ui(1, m2, move2_slots, btn_move2, actor, defender)
	
	move1_slots.visible = true
	move2_slots.visible = true
	
	# Botón Pasiva (Solo visible para habilidades reactivas/accionables por turno)
	if actor.has_passive and actor.passive_name == "Turtle Shell":
		btn_passive.visible = true
		if actor.took_damage_last_turn:
			btn_passive.text = "🛡️ Shell (1⚡)"
			btn_passive.disabled = (actor.current_energy < 1) or not _is_turn_action_allowed()
		else:
			btn_passive.text = "🛡️ Shell"
			btn_passive.disabled = true
	else:
		btn_passive.visible = false
	
	chk_boost.visible = false
	btn_recover.text = "🔋 +%d⚡" % actor.recover_amount
	btn_recover.disabled = not _is_turn_action_allowed() or (actor.current_energy >= actor.max_energy)
	
	if btn_bag:
		if is_crystal_onix_boss_battle():
			btn_bag.visible = true
			btn_bag.disabled = true
			btn_bag.text = "🎒 No Items" if not GameData.is_spanish() else "🎒 Sin Items"
			btn_bag.modulate = Color(0.65, 0.65, 0.65, 0.7)
			btn_bag.tooltip_text = GameData.tr_text("Items cannot be used against Boss Crystal Onix!", "¡No se permiten objetos contra el Boss Crystal Onix!")
		else:
			btn_bag.visible = GameData.is_campaign_mode or (GameData.is_tutorial_mode and GameData.tutorial_combat_phase == 2)
			btn_bag.disabled = not _is_turn_action_allowed()
			if team_has_negative_status():
				btn_bag.text = "🎒 Bag ⚠️"
				btn_bag.modulate = Color(1.2, 0.95, 0.3)
			else:
				btn_bag.text = "🎒 Bag"
				btn_bag.modulate = Color.WHITE
				
	if btn_poke_flute:
		var active_p = get_active_player()
		var p_is_asleep = (active_p != null and active_p.is_asleep_turns > 0 and active_p.current_hp > 0)
		var has_flute = player_team_has_poke_flute()
		if p_is_asleep and has_flute:
			btn_poke_flute.visible = true
			btn_poke_flute.disabled = not _is_turn_action_allowed()
			btn_poke_flute.text = "🎶 " + GameData.tr_text("Flute", "Flauta")
			btn_poke_flute.tooltip_text = GameData.tr_text(
				"Consume your turn to awaken your active Pokémon with the Poké Flute.",
				"Consume tu turno para despertar a tu Pokémon activo con la Poké Flauta."
			)
		else:
			btn_poke_flute.visible = false
	if GameData.is_spanish():
		GameData.apply_language_to_scene_tree()

func get_energy_icons(current: int, maximum: int) -> String:
	var s = ""
	for i in range(current):
		s += "⚡"
	for i in range(maximum - current):
		s += "⚪"
	return "%s (%d/%d)" % [s, current, maximum]

func set_controls_enabled(enabled: bool) -> void:
	var allow = enabled and _is_turn_action_allowed()
	btn_move1.disabled = not allow
	btn_move2.disabled = not allow
	chk_boost.disabled = not allow
	btn_recover.disabled = not allow
	btn_switch_1.disabled = not allow
	btn_switch_2.disabled = not allow
	if btn_switch_3:
		btn_switch_3.disabled = not allow
	if btn_bag:
		btn_bag.disabled = (not allow) or is_crystal_onix_boss_battle()
	if btn_poke_flute:
		btn_poke_flute.disabled = not allow
	if btn_passive:
		btn_passive.disabled = not allow
	if not allow and energy_modal:
		energy_modal.visible = false
	if not allow and bag_modal:
		bag_modal.visible = false
	if move1_slots:
		for child in move1_slots.get_children():
			if child is Button:
				child.disabled = not allow
	if move2_slots:
		for child in move2_slots.get_children():
			if child is Button:
				child.disabled = not allow
	if allow:
		update_move_button_labels()
	if GameData.is_spanish():
		GameData.apply_language_to_scene_tree()

const MAX_COMBAT_HISTORY: int = 50

var _combat_log_tag_regex: RegEx = null

func _get_combat_log_regex() -> RegEx:
	if _combat_log_tag_regex == null:
		_combat_log_tag_regex = RegEx.new()
		_combat_log_tag_regex.compile("\\[/?(?:color(=[^\\]]+)?|b)\\]")
	return _combat_log_tag_regex

func _detect_action_side(text: String) -> String:
	var t_lower = text.to_lower()
	
	# 1. Eventos globales / neutrales (clima, terreno, espacio raro, inicio de ronda, diálogos neutrales, etc.)
	if t_lower.contains("sandstorm") or t_lower.contains("tormenta de arena") \
	or t_lower.contains("grassy terrain") or t_lower.contains("terreno de hierba") \
	or t_lower.contains("trick room") or t_lower.contains("espacio raro") \
	or t_lower.contains("eerie mist") or t_lower.contains("niebla espectral") \
	or t_lower.contains("hail blizzard") or t_lower.contains("polar blizzard") \
	or t_lower.contains("space-time distortion") \
	or t_lower.contains("coin toss") or t_lower.contains("desempate") \
	or t_lower.contains("double k.o.") or t_lower.contains("double ko") \
	or t_lower.contains("both teams have fainted") \
	or t_lower.contains("battle ready") or t_lower.contains("batalla lista") \
	or t_lower.begins_with("💬") \
	or (t_lower.contains("enters the field") and (t_lower.contains("sends out") or t_lower.contains("envía a"))) \
	or (t_lower.contains("al combate") and t_lower.contains("envía a")):
		return "GLOBAL"
	
	# 2. Eventos del rival
	var e_tname = get_enemy_trainer_name().to_lower()
	if not e_tname.is_empty() and t_lower.contains(e_tname):
		return "ENEMY"
	if t_lower.contains("rival") or t_lower.contains("foe dropped") \
	or t_lower.contains("player 2") or t_lower.contains("banca rival"):
		return "ENEMY"
	
	# 3. Eventos del jugador
	var p_tname = get_player_trainer_name().to_lower()
	if not p_tname.is_empty() and t_lower.contains(p_tname):
		return "PLAYER"
	if t_lower.contains("trainer") or t_lower.contains("entrenador") \
	or t_lower.contains("your ") or t_lower.contains("tu ") \
	or t_lower.contains("not enough energy") or t_lower.contains("no tienes suficiente") \
	or t_lower.contains("diamonds") or t_lower.contains("diamantes") \
	or t_lower.contains("exp") or t_lower.contains("tactical switch") \
	or t_lower.contains("poké flute") or t_lower.contains("poke flute") \
	or t_lower.contains("your bench") or t_lower.contains("tu banca"):
		return "PLAYER"
	
	# 4. Comprobación por nombre de TODOS los Pokémon de ambos equipos (activos y banca)
	var cur_e = get_active_enemy()
	var cur_p = get_active_player()
	var e_name = cur_e.name if cur_e else ""
	var p_name = cur_p.name if cur_p else ""
	
	if not e_name.is_empty() and text.contains(e_name):
		if not p_name.is_empty() and text.contains(p_name):
			var idx_p = text.find(p_name)
			var idx_e = text.find(e_name)
			return "ENEMY" if idx_e < idx_p else "PLAYER"
		return "ENEMY"
	
	if not p_name.is_empty() and text.contains(p_name):
		return "PLAYER"
		
	for p_mem in player_team:
		if p_mem and not p_mem.name.is_empty() and text.contains(p_mem.name):
			return "PLAYER"
	for e_mem in enemy_team:
		if e_mem and not e_mem.name.is_empty() and text.contains(e_mem.name):
			return "ENEMY"
		
	if is_player_turn:
		return "PLAYER"
	return "ENEMY"

func log_action(text: String, side: String = "AUTO") -> void:
	if text.contains("\n"):
		var raw_lines = text.split("\n", false)
		for raw in raw_lines:
			var s = raw.strip_edges()
			if not s.is_empty():
				_append_routed_combat_log(s, side)
	else:
		var s = text.strip_edges()
		if not s.is_empty():
			_append_routed_combat_log(s, side)
	_render_combat_log()

func _append_routed_combat_log(entry: String, side: String) -> void:
	combat_history.append(entry)
	if combat_history.size() > MAX_COMBAT_HISTORY:
		combat_history.pop_front()
	
	var actual_side = side
	if actual_side == "AUTO" or actual_side.is_empty():
		actual_side = _detect_action_side(entry)
	
	if actual_side == "ENEMY":
		enemy_combat_history.append(entry)
		if enemy_combat_history.size() > MAX_COMBAT_HISTORY:
			enemy_combat_history.pop_front()
	elif actual_side == "PLAYER":
		player_combat_history.append(entry)
		if player_combat_history.size() > MAX_COMBAT_HISTORY:
			player_combat_history.pop_front()
	else:
		global_combat_history.append(entry)
		if global_combat_history.size() > MAX_COMBAT_HISTORY:
			global_combat_history.pop_front()

func _render_combat_log() -> void:
	_render_enemy_combat_log()
	_render_global_combat_log()
	_render_player_combat_log()

func _get_combat_log_font_sizes() -> Dictionary:
	var max_m = clampi(GameData.battle_log_max_messages, 3, 12)
	if max_m <= 4:
		return {"old": 11, "current": 12, "global": 11, "line_sep": 1, "tier": "large"}
	elif max_m <= 6:
		return {"old": 10, "current": 11, "global": 11, "line_sep": 1, "tier": "medium"}
	elif max_m <= 9:
		return {"old": 9, "current": 10, "global": 10, "line_sep": 0, "tier": "compact"}
	else:
		return {"old": 8, "current": 9, "global": 9, "line_sep": 0, "tier": "mini"}

func _render_enemy_combat_log() -> void:
	if not enemy_log_label:
		return
	var is_sp = GameData.is_spanish()
	var f_sizes = _get_combat_log_font_sizes()
	enemy_log_label.add_theme_constant_override("line_separation", f_sizes.line_sep)
	if enemy_combat_history.is_empty():
		var empty_text = ("• %s en espera de acción •" if is_sp else "• %s awaiting action •") % get_enemy_trainer_name()
		enemy_log_label.text = "\n[center][color=#6a4848][font_size=%d]%s[/font_size][/color][/center]" % [f_sizes.old, empty_text]
		return
	
	var max_msgs = clampi(GameData.battle_log_max_messages, 3, 12)
	var slice = enemy_combat_history.slice(max(0, enemy_combat_history.size() - max_msgs), enemy_combat_history.size())
	var lines: Array[String] = []
	var regex = _get_combat_log_regex()
	var total = slice.size()
	var fade_strength = clampi(GameData.battle_log_fade_strength, 0, 5)
	var max_dilution_ratio = (float(fade_strength) / 5.0) * 0.80 # 0.0 to 0.80
	
	for i in range(total):
		var raw = slice[i]
		var line_txt = Localization.translate_en_to_es(raw) if is_sp else raw
		if i == total - 1:
			lines.append("[center][font_size=%d][color=#ff8585]🔴[/color] [b][color=#ffffff]%s[/color][/b][/font_size][/center]" % [f_sizes.current, line_txt])
		else:
			var clean = regex.sub(line_txt, "", true)
			var age_ratio = float(total - 1 - i) / float(max(1, total - 1))
			var dilution = age_ratio * max_dilution_ratio
			var base_col = Color("#ff9999")
			var bg_col = Color("#2a1818")
			var blended_hex = base_col.lerp(bg_col, dilution).to_html(false)
			lines.append("[center][font_size=%d][color=#%s]%s[/color][/font_size][/center]" % [f_sizes.old, blended_hex, clean])
		
	enemy_log_label.text = "\n".join(lines)
	if enemy_log_label.scroll_following:
		var v = enemy_log_label.get_v_scroll_bar()
		if v: v.value = v.max_value

func _render_player_combat_log() -> void:
	if not player_log_label:
		return
	var is_sp = GameData.is_spanish()
	var f_sizes = _get_combat_log_font_sizes()
	player_log_label.add_theme_constant_override("line_separation", f_sizes.line_sep)
	if player_combat_history.is_empty():
		var empty_text = ("• Turno de %s: selecciona un movimiento •" if is_sp else "• %s: select your move •") % get_player_trainer_name()
		player_log_label.text = "\n[center][color=#405c48][font_size=%d]%s[/font_size][/color][/center]" % [f_sizes.old, empty_text]
		return
	
	var max_msgs = clampi(GameData.battle_log_max_messages, 3, 12)
	var slice = player_combat_history.slice(max(0, player_combat_history.size() - max_msgs), player_combat_history.size())
	var lines: Array[String] = []
	var regex = _get_combat_log_regex()
	var total = slice.size()
	var fade_strength = clampi(GameData.battle_log_fade_strength, 0, 5)
	var max_dilution_ratio = (float(fade_strength) / 5.0) * 0.80 # 0.0 to 0.80
	
	for i in range(total):
		var raw = slice[i]
		var line_txt = Localization.translate_en_to_es(raw) if is_sp else raw
		if i == total - 1:
			lines.append("[center][font_size=%d][color=#51cf66]🟢[/color] [b][color=#ffffff]%s[/color][/b][/font_size][/center]" % [f_sizes.current, line_txt])
		else:
			var clean = regex.sub(line_txt, "", true)
			var age_ratio = float(total - 1 - i) / float(max(1, total - 1))
			var dilution = age_ratio * max_dilution_ratio
			var base_col = Color("#85e09b")
			var bg_col = Color("#18281e")
			var blended_hex = base_col.lerp(bg_col, dilution).to_html(false)
			lines.append("[center][font_size=%d][color=#%s]%s[/color][/font_size][/center]" % [f_sizes.old, blended_hex, clean])
		
	player_log_label.text = "\n".join(lines)
	if player_log_label.scroll_following:
		var v = player_log_label.get_v_scroll_bar()
		if v: v.value = v.max_value
		if v: v.value = v.max_value

func _render_global_combat_log() -> void:
	if not global_log_label:
		return
	var is_sp = GameData.is_spanish()
	var f_sizes = _get_combat_log_font_sizes()
	if global_combat_history.is_empty():
		var ready_msg = Localization.translate_en_to_es("Battle Ready!") if is_sp else "Battle Ready!"
		global_log_label.text = "[center][color=#88a0b0][font_size=%d]%s[/font_size][/color][/center]" % [f_sizes.global, ready_msg]
		return
	
	var latest = global_combat_history[-1]
	if is_sp:
		latest = Localization.translate_en_to_es(latest)
	global_log_label.text = "[center][font_size=%d][b][color=#ffd54f]%s[/color][/b][/font_size][/center]" % [f_sizes.global, latest]

# --- AJUSTES EN COMBATE (SETTINGS & BATTLE LOG) ---
func _on_settings_button_pressed() -> void:
	if battle_settings_modal:
		if settings_main_view: settings_main_view.visible = true
		if settings_battle_log_view: settings_battle_log_view.visible = false
		_update_battle_settings_ui()
		battle_settings_modal.visible = true
		GameData.play_combat_sfx("hit_normal")

func _close_battle_settings() -> void:
	if battle_settings_modal:
		battle_settings_modal.visible = false
		GameData.play_combat_sfx("hit_normal")

func _on_open_battle_log_settings_pressed() -> void:
	if settings_main_view and settings_battle_log_view:
		settings_main_view.visible = false
		settings_battle_log_view.visible = true
		_update_battle_settings_ui()
		GameData.play_combat_sfx("hit_normal")

func _on_back_from_log_settings_pressed() -> void:
	if settings_main_view and settings_battle_log_view:
		settings_battle_log_view.visible = false
		settings_main_view.visible = true
		_update_battle_settings_ui()
		GameData.play_combat_sfx("hit_normal")

func _on_battle_toggle_language() -> void:
	var next_lang = "en" if GameData.is_spanish() else "es"
	GameData.set_language(next_lang)
	GameData.save_profile()
	_update_battle_settings_ui()
	_render_combat_log()
	update_move_button_labels()
	GameData.play_combat_sfx("hit_normal")

func _on_battle_toggle_mute_bgm() -> void:
	GameData.settings_music_muted = not GameData.settings_music_muted
	if bgm_player:
		bgm_player.volume_db = GameData.get_music_db()
	GameData.save_profile()
	_update_battle_settings_ui()
	GameData.play_combat_sfx("hit_normal")

func _on_battle_toggle_mute_sfx() -> void:
	GameData.settings_sfx_muted = not GameData.settings_sfx_muted
	GameData.save_profile()
	_update_battle_settings_ui()
	if not GameData.settings_sfx_muted:
		GameData.play_combat_sfx("hit_normal")

func _on_slider_max_msg_changed(val: float) -> void:
	var ival = clampi(int(val), 3, 12)
	GameData.battle_log_max_messages = ival
	if lbl_max_msg_val:
		lbl_max_msg_val.text = ("%d mensajes" if GameData.is_spanish() else "%d msgs") % ival
	_update_dynamic_font_label()
	GameData.save_profile()
	_render_combat_log()

func _on_slider_fade_changed(val: float) -> void:
	var ival = clampi(int(val), 0, 5)
	GameData.battle_log_fade_strength = ival
	_update_fade_labels()
	GameData.save_profile()
	_render_combat_log()

func _update_fade_labels() -> void:
	var ival = clampi(GameData.battle_log_fade_strength, 0, 5)
	var pct = int((float(ival) / 5.0) * 80.0)
	var is_sp = GameData.is_spanish()
	if lbl_fade_val:
		lbl_fade_val.text = "%d (%d%%)" % [ival, pct]
	if lbl_fade_desc:
		if ival == 0:
			lbl_fade_desc.text = "Nivel 0: Sin dilución (100% visible)" if is_sp else "Level 0: No fading (100% visible)"
		elif ival == 5:
			lbl_fade_desc.text = "Nivel 5: Dilución máxima (80% desvanecimiento)" if is_sp else "Level 5: Maximum fading (80% fade)"
		else:
			lbl_fade_desc.text = ("Nivel %d: Dilución media (%d%% desvanecimiento)" if is_sp else "Level %d: Moderate fading (%d%% fade)") % [ival, pct]

func _update_dynamic_font_label() -> void:
	if not lbl_dynamic_font_info:
		return
	var is_sp = GameData.is_spanish()
	var f_sizes = _get_combat_log_font_sizes()
	match f_sizes.tier:
		"large":
			lbl_dynamic_font_info.text = "💡 Fuente automática: Amplia (%dpx)" % f_sizes.current if is_sp else "💡 Dynamic font: Large (%dpx)" % f_sizes.current
		"medium":
			lbl_dynamic_font_info.text = "💡 Fuente automática: Estándar (%dpx)" % f_sizes.current if is_sp else "💡 Dynamic font: Standard (%dpx)" % f_sizes.current
		"compact":
			lbl_dynamic_font_info.text = "💡 Fuente automática: Compacta (%dpx)" % f_sizes.current if is_sp else "💡 Dynamic font: Compact (%dpx)" % f_sizes.current
		"mini":
			lbl_dynamic_font_info.text = "💡 Fuente automática: Mini (%dpx, anti-scroll)" % f_sizes.current if is_sp else "💡 Dynamic font: Mini (%dpx, anti-scroll)" % f_sizes.current

func _update_combat_log_headers() -> void:
	if enemy_header_lbl:
		enemy_header_lbl.text = "🔴 " + get_enemy_trainer_name().to_upper()
	if player_header_lbl:
		player_header_lbl.text = "🟢 " + get_player_trainer_name().to_upper()

var _battle_gba_picker_refresh: Callable = Callable()
var _battle_display_panel_refresh: Callable = Callable()
var _battle_settings_polished: bool = false
var _battle_settings_sub_lbl: Label = null

func _setup_battle_settings_visual_polish() -> void:
	if _battle_settings_polished or not battle_settings_modal or not settings_panel or not settings_main_view:
		return
	_battle_settings_polished = true

	var backdrop = battle_settings_modal.get_node_or_null("Backdrop")
	if backdrop is ColorRect:
		backdrop.color = Color(0.02, 0.04, 0.08, 0.85)

	var vp_w = get_viewport_rect().size.x
	var panel_w = clampf(vp_w - 28.0, 300.0, 440.0) if vp_w > 0 else 420.0
	settings_panel.custom_minimum_size = Vector2(panel_w, 0)
	GameData.apply_gba_frame(settings_panel, "", 14, 12, 0.98)

	# Header visual polish
	if settings_title_lbl:
		settings_title_lbl.clip_text = true
		settings_title_lbl.add_theme_font_size_override("font_size", 16)
		settings_title_lbl.add_theme_color_override("font_color", Color("#FFE066"))
	if btn_close_settings_x:
		btn_close_settings_x.text = "✕"
		btn_close_settings_x.custom_minimum_size = Vector2(34, 30)
		btn_close_settings_x.focus_mode = Control.FOCUS_NONE
		GameData.apply_gba_button_style(btn_close_settings_x, Color("#882828"), Color("#F47878"))

	var vbox_root = settings_main_view.get_parent()
	if vbox_root and vbox_root.get_node_or_null("BattleSettingsSubLbl") == null:
		_battle_settings_sub_lbl = Label.new()
		_battle_settings_sub_lbl.name = "BattleSettingsSubLbl"
		_battle_settings_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_battle_settings_sub_lbl.add_theme_font_size_override("font_size", 10)
		_battle_settings_sub_lbl.add_theme_color_override("font_color", Color("#94A3B8"))
		vbox_root.add_child(_battle_settings_sub_lbl)
		vbox_root.move_child(_battle_settings_sub_lbl, 1)

	# Wrap MainView items cleanly inside styled cards + ScrollContainer so mobile screens never clip
	var scroll := ScrollContainer.new()
	scroll.name = "BattleSettingsScroll"
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 360)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	var inner_vb := VBoxContainer.new()
	inner_vb.name = "BattleSettingsInnerVBox"
	inner_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner_vb.add_theme_constant_override("separation", 10)
	scroll.add_child(inner_vb)

	# Card 1: General (Language & Audio)
	var gen_card := PanelContainer.new()
	gen_card.name = "GeneralCard"
	gen_card.add_theme_stylebox_override("panel", UIStyle.flat(Color(0.05, 0.08, 0.14, 0.94), Color("#334155"), 8, 1, 10, 10))
	var gen_vb := VBoxContainer.new()
	gen_vb.add_theme_constant_override("separation", 8)
	gen_card.add_child(gen_vb)

	var gen_hdr := Label.new()
	gen_hdr.name = "GeneralHeaderLbl"
	gen_hdr.add_theme_font_size_override("font_size", 11)
	gen_hdr.add_theme_color_override("font_color", Color("#38BDF8"))
	gen_vb.add_child(gen_hdr)

	var lang_row = settings_main_view.get_node_or_null("LangRow")
	var bgm_row = settings_main_view.get_node_or_null("BgmRow")
	var sfx_row = settings_main_view.get_node_or_null("SfxRow")
	var sep1 = settings_main_view.get_node_or_null("Sep1")
	if sep1:
		sep1.visible = false
	for r in [lang_row, bgm_row, sfx_row]:
		if r:
			r.reparent(gen_vb, false)
	inner_vb.add_child(gen_card)

	# Card 1.5: Display & Readability (Text Size + PC Resolution / Fullscreen)
	var disp_res: Dictionary = UIStyle.build_display_settings_panel(true, func():
		_refresh_battle_display_panel()
	)
	_battle_display_panel_refresh = disp_res["refresh"]
	inner_vb.add_child(disp_res["root"])
	if not GameData.display_settings_changed.is_connected(_refresh_battle_display_panel):
		GameData.display_settings_changed.connect(_refresh_battle_display_panel)

	# Card 2: Battle Log button
	if btn_open_battle_log_settings:
		btn_open_battle_log_settings.reparent(inner_vb, false)
		btn_open_battle_log_settings.custom_minimum_size = Vector2(0, 38)
		btn_open_battle_log_settings.focus_mode = Control.FOCUS_NONE
		GameData.apply_gba_button_style(btn_open_battle_log_settings, Color("#4D3E8E"), Color("#A78BFA"))

	# Card 3 (Placed lower with strong visual priority): GBA Customizable Frames (Title BELOW each frame)
	var picker_res: Dictionary = UIStyle.build_gba_frame_picker(true, func(_k: String):
		_on_battle_ui_frame_changed(_k)
	)
	_battle_gba_picker_refresh = picker_res["refresh"]
	inner_vb.add_child(picker_res["root"])

	settings_main_view.add_child(scroll)
	settings_main_view.move_child(scroll, 0)

	if btn_close_settings_bottom:
		btn_close_settings_bottom.custom_minimum_size = Vector2(0, 40)
		btn_close_settings_bottom.focus_mode = Control.FOCUS_NONE
		GameData.apply_gba_button_style(btn_close_settings_bottom, Color("#24884E"), Color("#78F0A8"))

	# Polish BattleLogView subview cards & sliders
	if settings_battle_log_view:
		var log_card := PanelContainer.new()
		log_card.name = "BattleLogCard"
		log_card.add_theme_stylebox_override("panel", UIStyle.flat(Color(0.05, 0.08, 0.14, 0.94), Color("#334155"), 8, 1, 12, 10))
		var log_vb := VBoxContainer.new()
		log_vb.add_theme_constant_override("separation", 8)
		log_card.add_child(log_vb)
		var to_move: Array[Node] = []
		for ch in settings_battle_log_view.get_children():
			if ch != btn_back_from_log_settings:
				to_move.append(ch)
		settings_battle_log_view.add_child(log_card)
		settings_battle_log_view.move_child(log_card, 0)
		for ch in to_move:
			ch.reparent(log_vb, false)
		if btn_back_from_log_settings:
			btn_back_from_log_settings.custom_minimum_size = Vector2(0, 38)
			btn_back_from_log_settings.focus_mode = Control.FOCUS_NONE
			GameData.apply_gba_button_style(btn_back_from_log_settings, Color("#245E8A"), Color("#60B8F8"))

func _on_battle_ui_frame_changed(_new_frame: String) -> void:
	_refresh_battle_gba_frames()

func _refresh_battle_gba_frames() -> void:
	var frame_info: Dictionary = GameData.get_gba_frame_info()
	var accent: Color = frame_info.get("accent", Color("#38BDF8"))
	if has_node("MainContainer/EnemySection"):
		GameData.apply_gba_frame($MainContainer/EnemySection, "", 12, 10, 0.93)
	if has_node("MainContainer/PlayerSection"):
		GameData.apply_gba_frame($MainContainer/PlayerSection, "", 12, 10, 0.93)
	if has_node("MainContainer/CenterLog"):
		GameData.apply_gba_frame($MainContainer/CenterLog, "", 10, 6, 0.92)
	if game_over_card:
		GameData.apply_gba_frame(game_over_card, "", 16, 14, 0.97)
	if type_chart_panel:
		GameData.apply_gba_frame(type_chart_panel, "", 12, 10, 0.97)
	if settings_panel:
		GameData.apply_gba_frame(settings_panel, "", 14, 12, 0.98)
	var bag_card_node = find_child("BagCard", true, false)
	if bag_card_node is PanelContainer:
		GameData.apply_gba_frame(bag_card_node, "", 12, 10, 0.97)
	var forfeit_card_node = find_child("ForfeitCard", true, false)
	if forfeit_card_node is PanelContainer:
		GameData.apply_gba_frame(forfeit_card_node, "", 12, 10, 0.97)
	if slider_max_msg:
		UIStyle.style_slider(slider_max_msg, accent)
	if slider_fade:
		UIStyle.style_slider(slider_fade, accent)
	if _battle_gba_picker_refresh.is_valid():
		_battle_gba_picker_refresh.call()
	_refresh_battle_display_panel()

func _refresh_battle_display_panel() -> void:
	if _battle_display_panel_refresh.is_valid():
		_battle_display_panel_refresh.call()

func _update_battle_settings_ui() -> void:
	_refresh_battle_display_panel()
	var is_sp = GameData.is_spanish()
	var frame_info: Dictionary = GameData.get_gba_frame_info()
	var accent: Color = frame_info.get("accent", Color("#38BDF8"))
	_update_combat_log_headers()
	if settings_title_lbl:
		settings_title_lbl.text = "⚙️ AJUSTES DE BATALLA" if is_sp else "⚙️ BATTLE SETTINGS"
	if _battle_settings_sub_lbl and is_instance_valid(_battle_settings_sub_lbl):
		_battle_settings_sub_lbl.text = (
			"Audio, idioma, registro y bordes GBA en vivo"
			if is_sp else
			"Live audio, language, battle log & GBA frames"
		)
	var gen_hdr = battle_settings_modal.find_child("GeneralHeaderLbl", true, false) if battle_settings_modal else null
	if gen_hdr is Label:
		gen_hdr.text = "🎛️ AUDIO E IDIOMA" if is_sp else "🎛️ AUDIO & LANGUAGE"
	var lang_lbl = battle_settings_modal.find_child("LangLbl", true, false) if battle_settings_modal else null
	if lang_lbl is Label:
		lang_lbl.text = "🌐 Idioma:" if is_sp else "🌐 Language:"
	var bgm_lbl = battle_settings_modal.find_child("BgmLbl", true, false) if battle_settings_modal else null
	if bgm_lbl is Label:
		bgm_lbl.text = "🎵 Música:" if is_sp else "🎵 Music:"
	var sfx_lbl = battle_settings_modal.find_child("SfxLbl", true, false) if battle_settings_modal else null
	if sfx_lbl is Label:
		sfx_lbl.text = "🔊 Efectos SFX:" if is_sp else "🔊 SFX Effects:"
	if btn_toggle_lang:
		btn_toggle_lang.text = "🇪🇸 Español" if is_sp else "🇺🇸 English"
		btn_toggle_lang.custom_minimum_size = Vector2(114, 32)
		btn_toggle_lang.focus_mode = Control.FOCUS_NONE
		GameData.apply_gba_button_style(btn_toggle_lang, Color("#245E8A"), Color("#60B8F8"))
	if btn_mute_bgm:
		btn_mute_bgm.text = (("🔇 Silenciado" if GameData.settings_music_muted else "🔊 Activo") if is_sp else ("🔇 Muted" if GameData.settings_music_muted else "🔊 Active"))
		btn_mute_bgm.custom_minimum_size = Vector2(114, 32)
		btn_mute_bgm.focus_mode = Control.FOCUS_NONE
		if GameData.settings_music_muted:
			GameData.apply_gba_button_style(btn_mute_bgm, Color("#7F2632"), Color("#F87171"))
		else:
			GameData.apply_gba_button_style(btn_mute_bgm, Color("#1E8855"), Color("#5EF2A5"))
	if btn_mute_sfx:
		btn_mute_sfx.text = (("🔇 Silenciado" if GameData.settings_sfx_muted else "🔊 Activo") if is_sp else ("🔇 Muted" if GameData.settings_sfx_muted else "🔊 Active"))
		btn_mute_sfx.custom_minimum_size = Vector2(114, 32)
		btn_mute_sfx.focus_mode = Control.FOCUS_NONE
		if GameData.settings_sfx_muted:
			GameData.apply_gba_button_style(btn_mute_sfx, Color("#7F2632"), Color("#F87171"))
		else:
			GameData.apply_gba_button_style(btn_mute_sfx, Color("#1E8855"), Color("#5EF2A5"))
	if btn_open_battle_log_settings:
		btn_open_battle_log_settings.text = "📜 Configurar Registro de Combate" if is_sp else "📜 Configure Battle Log"
	if btn_close_settings_bottom:
		btn_close_settings_bottom.text = "✅ Volver al Combate" if is_sp else "✅ Back to Battle"
	if btn_back_from_log_settings:
		btn_back_from_log_settings.text = "⬅ Volver a Ajustes" if is_sp else "⬅ Back to Settings"
		
	var max_lbl = battle_settings_modal.find_child("MaxMsgTitle", true, false) if battle_settings_modal else null
	if max_lbl is Label:
		max_lbl.text = "Máximo de mensajes (3 - 12):" if is_sp else "Max messages (3 - 12):"
	if slider_max_msg:
		slider_max_msg.set_value_no_signal(GameData.battle_log_max_messages)
		UIStyle.style_slider(slider_max_msg, accent)
	if lbl_max_msg_val:
		lbl_max_msg_val.text = ("%d mensajes" if is_sp else "%d msgs") % GameData.battle_log_max_messages
		
	var fade_lbl = battle_settings_modal.find_child("FadeTitle", true, false) if battle_settings_modal else null
	if fade_lbl is Label:
		fade_lbl.text = "Fuerza de dilución (0 a 5):" if is_sp else "Fading strength (0 to 5):"
	if slider_fade:
		slider_fade.set_value_no_signal(GameData.battle_log_fade_strength)
		UIStyle.style_slider(slider_fade, accent)
	if _battle_gba_picker_refresh.is_valid():
		_battle_gba_picker_refresh.call()
	_update_fade_labels()
	_update_dynamic_font_label()

func show_game_over(title: String, subtitle: String) -> void:
	var bm_go = get_node_or_null("/root/BugMonitor")
	if bm_go:
		bm_go.disarm_turn_watchdog()
	if is_enemy_fainting or is_player_fainting:
		var t = get_tree().create_timer(0.65)
		t.timeout.connect(func():
			if is_instance_valid(self):
				_show_game_over_internal(title, subtitle)
		)
		return
	_show_game_over_internal(title, subtitle)

func _is_positive_banner_style(title: String) -> bool:
	if is_victory:
		return true
	var title_upper = title.to_upper()
	return (
		"PLAYER 2 WINS" in title_upper or
		"JUGADOR 2 GANA" in title_upper or
		"BOSS RESULT" in title_upper or
		"RESULTADO DEL BOSS" in title_upper or
		"TUTORIAL COMPLETE" in title_upper or
		"TUTORIAL COMPLETADO" in title_upper
	)

func _show_game_over_internal(title: String, subtitle: String) -> void:
	set_controls_enabled(false)
	if details_modal and is_instance_valid(details_modal):
		details_modal.visible = false
	if energy_modal and is_instance_valid(energy_modal):
		energy_modal.visible = false
	if bag_modal and is_instance_valid(bag_modal):
		bag_modal.visible = false
	if type_chart_modal and is_instance_valid(type_chart_modal):
		type_chart_modal.visible = false
	if forfeit_modal and is_instance_valid(forfeit_modal):
		forfeit_modal.visible = false
	if tutorial_callout_modal and is_instance_valid(tutorial_callout_modal):
		tutorial_callout_modal.visible = false
	if game_over_panel:
		game_over_panel.z_index = 75
	game_over_title.text = title
	game_over_subtitle.text = subtitle
	game_over_panel.visible = true
	
	var title_upper = title.to_upper()
	# Nunca sobreescribir `is_victory` usando subcadenas del título (p.ej. "ELIMINATION PHASE COMPLETE!"
	# contenía "ELIMINAT" y convertía una victoria en derrota). `is_victory` ya fue fijado de forma
	# autoritativa por `_resolve_battle_victory()`, `_resolve_battle_defeat()` o `_on_online_opponent_surrender()`.
	_apply_game_over_banner_styling(title)
	
	if GameData.is_tutorial_mode or GameData.just_completed_tutorial_combat1 or GameData.just_completed_tutorial:
		btn_restart.visible = (is_battle_over and not is_victory and (not GameData.tutorial_completed or GameData.tutorial_combat_phase == 1))
		if not GameData.tutorial_completed and (GameData.just_completed_tutorial_combat1 or GameData.tutorial_step == 4):
			btn_game_over_menu.text = GameData.tr_text("⛺ Go to Camp / Evolution", "⛺ Ir al Campamento / Evolución")
		elif GameData.just_completed_tutorial or GameData.tutorial_step >= 6 or GameData.tutorial_completed:
			btn_game_over_menu.text = GameData.tr_text("🏛️ Enter Main Lobby", "🏛️ Entrar al Lobby Principal")
		else:
			btn_game_over_menu.text = GameData.tr_text("🏛️ Return to Main Menu", "🏛️ Volver al Menú Principal")
	elif GameData.is_online_tourney_mode:
		btn_restart.visible = false
		btn_game_over_menu.text = GameData.tr_text("🏆 Tourney Camp & Bracket", "🏆 Campamento y Bracket")
	elif _is_coop_battle():
		btn_restart.visible = false
		if _coop_partner_disconnected:
			btn_game_over_menu.text = GameData.tr_text("⬅ Online Hub", "⬅ Menú Online")
		else:
			btn_game_over_menu.text = GameData.tr_text("⛺ Return to Co-op Camp", "⛺ Volver al Campamento Co-op")
	elif GameData.is_online_pvp:
		btn_restart.visible = false
		if GameData.online_return_to_rematch_lobby and not _online_ended_by_forfeit and not OnlineManager.room_code.is_empty():
			btn_game_over_menu.text = GameData.tr_text("🔄 Return to Room (Edit Team / Rematch)", "🔄 Volver a la Sala (Equipo / Revancha)")
		else:
			btn_game_over_menu.text = GameData.tr_text("⬅ Main Menu", "⬅ Menú Principal")
	elif GameData.last_adventure_episode_conquered:
		btn_restart.visible = false
		btn_game_over_menu.text = "🏆 Volver al Hub de Campaña" if GameData.is_spanish() else "🏆 Return to Campaign Hub"
	elif GameData.is_campaign_mode:
		GameData.is_tutorial_mode = false
		GameData.just_completed_tutorial = false
		GameData.just_completed_tutorial_combat1 = false
		btn_restart.visible = false
		if GameData.campaign_submode == "LAKE_OF_RAGE":
			btn_game_over_menu.text = "🗺️ Volver a Johto" if GameData.is_spanish() else "🗺️ Return to Johto"
		elif GameData.campaign_submode == "PSYCHIC_DUEL":
			if GameData.psychic_duel_current_round > 3 or (is_battle_over and not is_victory):
				btn_game_over_menu.text = "🗺️ Volver a Kanto" if GameData.is_spanish() else "🗺️ Return to Kanto"
			else:
				btn_game_over_menu.text = ("⛺ Campamento (Ronda %d/3)" % GameData.psychic_duel_current_round) if GameData.is_spanish() else ("⛺ Camp (Round %d/3)" % GameData.psychic_duel_current_round)
		elif GameData.campaign_submode == "CELESTIAL_FLIGHT":
			if GameData.celestial_flight_current_round > 3 or (is_battle_over and not is_victory):
				btn_game_over_menu.text = "🗺️ Volver a Johto" if GameData.is_spanish() else "🗺️ Return to Johto"
			else:
				btn_game_over_menu.text = ("⛺ Campamento (Ronda %d/3)" % GameData.celestial_flight_current_round) if GameData.is_spanish() else ("⛺ Camp (Round %d/3)" % GameData.celestial_flight_current_round)
		elif GameData.campaign_submode == "PRIMAL_CALL":
			if GameData.primal_call_current_round > 4 or (is_battle_over and not is_victory):
				btn_game_over_menu.text = "🗺️ Volver a Hoenn" if GameData.is_spanish() else "🗺️ Return to Hoenn"
			else:
				btn_game_over_menu.text = ("⛺ Campamento (Ronda %d/4)" % GameData.primal_call_current_round) if GameData.is_spanish() else ("⛺ Camp (Round %d/4)" % GameData.primal_call_current_round)
		elif GameData.campaign_submode == "CHAMPIONSHIP":
			if GameData.championship_match_number > GameData.CHAMPIONSHIP_TOTAL_MATCHES or (is_victory and GameData.championship_player_team_state.is_empty()):
				btn_game_over_menu.text = "🏆 Salón de la Fama" if GameData.is_spanish() else "🏆 Hall of Fame"
			elif is_battle_over and not is_victory:
				btn_game_over_menu.text = "🗺️ Volver a la Liga" if GameData.is_spanish() else "🗺️ Return to League"
			else:
				var next_m = GameData.championship_match_number
				var phase_label = "vs Campeón" if next_m == 5 else ("Fase %d/5" % next_m)
				btn_game_over_menu.text = ("⛺ Campamento (%s)" % phase_label) if GameData.is_spanish() else ("⛺ Camp (%s)" % phase_label)
		elif GameData.campaign_submode == "ADVENTURE":
			var total_st = GameData.get_adventure_total_stages(GameData.adventure_current_episode)
			if GameData.adventure_current_stage > total_st or GameData.last_adventure_episode_conquered:
				btn_game_over_menu.text = "🏆 Episodio Conquistado" if GameData.is_spanish() else "🏆 Episode Conquered"
			elif is_battle_over and not is_victory:
				btn_game_over_menu.text = "🗺️ Volver a Episodios" if GameData.is_spanish() else "🗺️ Return to Episodes"
			else:
				btn_game_over_menu.text = ("⛺ Campamento (Etapa %d/%d)" % [GameData.adventure_current_stage, total_st]) if GameData.is_spanish() else ("⛺ Camp (Stage %d/%d)" % [GameData.adventure_current_stage, total_st])
		elif GameData.campaign_submode == "CHAOS":
			if GameData.chaos_match_number > GameData.CHAOS_TOTAL_MATCHES or "BOSS" in title_upper or "CRYSTAL ONIX" in title_upper or (is_battle_over and not is_victory):
				btn_game_over_menu.text = "🏛️ Volver al Hub" if GameData.is_spanish() else "🏛️ Campaign Hub"
			else:
				btn_game_over_menu.text = ("⛺ Campamento (Prueba %d/%d)" % [GameData.chaos_match_number, GameData.CHAOS_TOTAL_MATCHES]) if GameData.is_spanish() else ("⛺ Camp (Trial %d/%d)" % [GameData.chaos_match_number, GameData.CHAOS_TOTAL_MATCHES])
		else:
			if GameData.campaign_match_number > GameData.TOURNAMENT_TOTAL_MATCHES:
				btn_game_over_menu.text = "🏆 Completar Torneo" if GameData.is_spanish() else "🏆 Complete Tournament"
			elif is_battle_over and not is_victory:
				btn_restart.visible = true
				btn_restart.text = "🔄 Revancha" if GameData.is_spanish() else "🔄 Rematch"
				btn_game_over_menu.text = "🏛️ Volver al Hub" if GameData.is_spanish() else "🏛️ Campaign Hub"
			else:
				var next_m = GameData.campaign_match_number
				btn_game_over_menu.text = ("⛺ Campamento (Ronda %d/%d)" % [next_m, GameData.TOURNAMENT_TOTAL_MATCHES]) if GameData.is_spanish() else ("⛺ Camp / Shop (Round %d/%d)" % [next_m, GameData.TOURNAMENT_TOTAL_MATCHES])
	elif GameData.campaign_submode in ["ADVENTURE", "CHAOS"]:
		btn_restart.visible = false
		btn_game_over_menu.text = "⬅ Volver al Hub de Campaña" if GameData.is_spanish() else "⬅ Return to Campaign Hub"
	else:
		btn_restart.visible = true
		btn_restart.text = "🔄 Revancha" if GameData.is_spanish() else "🔄 Rematch"
		btn_game_over_menu.text = "⬅ Menú Principal" if GameData.is_spanish() else "⬅ Main Menu"

func _apply_game_over_banner_styling(title: String) -> void:
	var positive_banner = _is_positive_banner_style(title)

	var card_sb = StyleBoxFlat.new()
	card_sb.set_corner_radius_all(12)
	card_sb.shadow_size = 16
	card_sb.shadow_offset = Vector2(0, 6)
	card_sb.shadow_color = Color(0, 0, 0, 0.75)

	if not positive_banner:
		card_sb.bg_color = Color("#171118")
		card_sb.border_color = Color("#ef4444")
		card_sb.set_border_width_all(3)
		game_over_title.add_theme_color_override("font_color", Color("#fca5a5"))
		game_over_title.add_theme_color_override("font_shadow_color", Color(0.3, 0.05, 0.05, 0.9))
	else:
		card_sb.bg_color = Color("#101726")
		card_sb.border_color = Color("#f59e0b")
		card_sb.set_border_width_all(3)
		game_over_title.add_theme_color_override("font_color", Color("#fbbf24"))
		game_over_title.add_theme_color_override("font_shadow_color", Color(0.2, 0.15, 0.02, 0.9))

	game_over_title.add_theme_constant_override("shadow_offset_y", 2)
	game_over_title.add_theme_constant_override("shadow_offset_x", 0)

	game_over_subtitle.add_theme_color_override("font_color", Color("#f1f5f9"))
	game_over_subtitle.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	game_over_subtitle.add_theme_constant_override("shadow_offset_y", 1)
	game_over_subtitle.add_theme_constant_override("line_spacing", 4)

	if game_over_card:
		game_over_card.add_theme_stylebox_override("panel", card_sb)

	_style_game_over_buttons(positive_banner)

func _style_game_over_buttons(is_victory: bool) -> void:
	if btn_restart:
		var r_normal = StyleBoxFlat.new()
		r_normal.bg_color = Color("#0d9488")
		r_normal.border_color = Color("#2dd4bf")
		r_normal.set_border_width_all(2)
		r_normal.set_corner_radius_all(8)
		r_normal.content_margin_left = 12
		r_normal.content_margin_right = 12
		r_normal.content_margin_top = 8
		r_normal.content_margin_bottom = 8
		
		var r_hover = StyleBoxFlat.new()
		r_hover.bg_color = Color("#14b8a6")
		r_hover.border_color = Color("#99f6e4")
		r_hover.set_border_width_all(2)
		r_hover.set_corner_radius_all(8)
		r_hover.content_margin_left = 12
		r_hover.content_margin_right = 12
		r_hover.content_margin_top = 8
		r_hover.content_margin_bottom = 8

		var r_pressed = StyleBoxFlat.new()
		r_pressed.bg_color = Color("#0f766e")
		r_pressed.border_color = Color("#2dd4bf")
		r_pressed.set_border_width_all(2)
		r_pressed.set_corner_radius_all(8)
		r_pressed.content_margin_left = 12
		r_pressed.content_margin_right = 12
		r_pressed.content_margin_top = 8
		r_pressed.content_margin_bottom = 8

		btn_restart.add_theme_stylebox_override("normal", r_normal)
		btn_restart.add_theme_stylebox_override("hover", r_hover)
		btn_restart.add_theme_stylebox_override("pressed", r_pressed)
		btn_restart.add_theme_color_override("font_color", Color.WHITE)
		btn_restart.add_theme_color_override("font_hover_color", Color.WHITE)

	if btn_game_over_menu:
		var m_normal = StyleBoxFlat.new()
		m_normal.bg_color = Color("#1e293b")
		m_normal.border_color = Color("#60a5fa") if is_victory else Color("#94a3b8")
		m_normal.set_border_width_all(2)
		m_normal.set_corner_radius_all(8)
		m_normal.content_margin_left = 12
		m_normal.content_margin_right = 12
		m_normal.content_margin_top = 8
		m_normal.content_margin_bottom = 8

		var m_hover = StyleBoxFlat.new()
		m_hover.bg_color = Color("#334155")
		m_hover.border_color = Color("#93c5fd") if is_victory else Color("#cbd5e1")
		m_hover.set_border_width_all(2)
		m_hover.set_corner_radius_all(8)
		m_hover.content_margin_left = 12
		m_hover.content_margin_right = 12
		m_hover.content_margin_top = 8
		m_hover.content_margin_bottom = 8

		var m_pressed = StyleBoxFlat.new()
		m_pressed.bg_color = Color("#0f172a")
		m_pressed.border_color = Color("#3b82f6") if is_victory else Color("#64748b")
		m_pressed.set_border_width_all(2)
		m_pressed.set_corner_radius_all(8)
		m_pressed.content_margin_left = 12
		m_pressed.content_margin_right = 12
		m_pressed.content_margin_top = 8
		m_pressed.content_margin_bottom = 8

		btn_game_over_menu.add_theme_stylebox_override("normal", m_normal)
		btn_game_over_menu.add_theme_stylebox_override("hover", m_hover)
		btn_game_over_menu.add_theme_stylebox_override("pressed", m_pressed)
		btn_game_over_menu.add_theme_color_override("font_color", Color.WHITE)
		btn_game_over_menu.add_theme_color_override("font_hover_color", Color.WHITE)

# --- ANIMACIONES VISUALES ---
func play_damage_hit(node: Control, attack_type: String, damage: int = 2) -> void:
	if not node:
		return
		
	# Detener animación previa si aún estaba activa en este nodo
	if node.has_meta("active_hit_tween"):
		var old_tw = node.get_meta("active_hit_tween")
		if is_instance_valid(old_tw) and old_tw.is_valid():
			old_tw.kill()
		node.modulate = Color.WHITE
		
	if node.has_meta("active_color_tween"):
		var old_col_tw = node.get_meta("active_color_tween")
		if is_instance_valid(old_col_tw) and old_col_tw.is_valid():
			old_col_tw.kill()
		node.modulate = Color.WHITE

	var original_pos = node.position
	if node.has_meta("active_shake_base_pos"):
		original_pos = node.get_meta("active_shake_base_pos")
		node.position = original_pos
	else:
		node.set_meta("active_shake_base_pos", original_pos)

	var orig_scale = Vector2.ONE
	if node.has_meta("original_scale"):
		orig_scale = node.get_meta("original_scale")
	else:
		orig_scale = node.scale
		node.set_meta("original_scale", orig_scale)
	node.pivot_offset = node.size * 0.5

	var effective_dmg = max(1, damage)
	var hit_color = GameData.get_type_hit_color(attack_type)

	# 1. Escala dinámica del impacto físico (Shake + Squash/Stretch según el daño)
	# Daño bajo (1-3): 7-11px, oscilaciones suaves
	# Daño medio (4-7): 13-18px, sacudida firme
	# Daño alto (8-14): 20-29px, vibración intensa
	# Daño masivo (15+): 30-36px, impacto devastador con deformación squash/stretch
	var shake_px: float = clampf(6.5 + float(effective_dmg) * 1.65, 7.0, 36.0)

	var shake_tween = create_tween()
	node.set_meta("active_hit_tween", shake_tween)

	if effective_dmg >= 8:
		# Squash and stretch punch on heavy impacts
		var squash_x = clampf(1.0 + float(effective_dmg) * 0.007, 1.05, 1.15)
		var squash_y = clampf(1.0 - float(effective_dmg) * 0.006, 0.88, 0.95)
		shake_tween.tween_property(node, "scale", orig_scale * Vector2(squash_x, squash_y), 0.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		shake_tween.tween_property(node, "scale", orig_scale * Vector2(0.97, 1.03), 0.06)
		shake_tween.tween_property(node, "scale", orig_scale, 0.08)

	shake_tween.set_parallel(false)
	shake_tween.tween_property(node, "position", original_pos + Vector2(shake_px, 0), 0.038)
	shake_tween.tween_property(node, "position", original_pos - Vector2(shake_px * 0.85, 0), 0.038)
	shake_tween.tween_property(node, "position", original_pos + Vector2(shake_px * 0.65, 0), 0.035)
	shake_tween.tween_property(node, "position", original_pos - Vector2(shake_px * 0.45, 0), 0.035)
	shake_tween.tween_property(node, "position", original_pos + Vector2(shake_px * 0.25, 0), 0.032)
	shake_tween.tween_property(node, "position", original_pos - Vector2(shake_px * 0.12, 0), 0.03)
	shake_tween.tween_property(node, "position", original_pos, 0.03)
	shake_tween.finished.connect(func():
		if is_instance_valid(node):
			node.remove_meta("active_shake_base_pos")
			if node.get_parent() is Container:
				node.get_parent().queue_sort()
			else:
				node.position = original_pos
			node.scale = orig_scale
	)

	# 2. Intensidad y frecuencia del destello de color elemental según el daño
	var color_tween = create_tween()
	node.set_meta("active_color_tween", color_tween)

	if effective_dmg <= 3:
		# Daño leve: destello suave lerpeado con blanco
		var soft_color = hit_color.lerp(Color.WHITE, 0.45)
		color_tween.tween_property(node, "modulate", soft_color, 0.05)
		color_tween.tween_property(node, "modulate", Color.WHITE, 0.08)
		color_tween.tween_property(node, "modulate", soft_color, 0.05)
		color_tween.tween_property(node, "modulate", Color.WHITE, 0.12).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	elif effective_dmg < 8:
		# Daño moderado: destello elemental clásico
		color_tween.tween_property(node, "modulate", hit_color, 0.04)
		color_tween.tween_property(node, "modulate", hit_color.lerp(Color.WHITE, 0.35), 0.04)
		color_tween.tween_property(node, "modulate", hit_color, 0.04)
		color_tween.tween_property(node, "modulate", Color.WHITE, 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		# Daño alto / crítico: flash blanco cegador inicial y saturación elemental vibrante
		var intense_color = Color(minf(1.0, hit_color.r * 1.5 + 0.15), minf(1.0, hit_color.g * 1.5 + 0.15), minf(1.0, hit_color.b * 1.5 + 0.15), 1.0)
		color_tween.tween_property(node, "modulate", Color(1.8, 1.8, 1.8, 1.0), 0.03)
		color_tween.tween_property(node, "modulate", intense_color, 0.04)
		color_tween.tween_property(node, "modulate", Color.WHITE, 0.03)
		color_tween.tween_property(node, "modulate", intense_color, 0.04)
		color_tween.tween_property(node, "modulate", hit_color, 0.05)
		color_tween.tween_property(node, "modulate", Color.WHITE, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	color_tween.finished.connect(func():
		if is_instance_valid(node):
			node.modulate = Color.WHITE
	)

func shake_node(node: Control, attack_type: String = "", damage: int = 0) -> void:
	if not node:
		return
	if attack_type != "":
		play_damage_hit(node, attack_type, damage)
		return
		
	var original_pos = node.position
	if node.has_meta("active_shake_base_pos"):
		original_pos = node.get_meta("active_shake_base_pos")
		node.position = original_pos
	else:
		node.set_meta("active_shake_base_pos", original_pos)
		
	var shake_px = clampf(6.0 + float(damage) * 1.5, 6.0, 24.0) if damage > 0 else 7.0
	var tween = create_tween()
	tween.tween_property(node, "position", original_pos + Vector2(shake_px, 0), 0.04)
	tween.tween_property(node, "position", original_pos - Vector2(shake_px * 0.8, 0), 0.04)
	tween.tween_property(node, "position", original_pos + Vector2(shake_px * 0.5, 0), 0.035)
	tween.tween_property(node, "position", original_pos - Vector2(shake_px * 0.25, 0), 0.03)
	tween.tween_property(node, "position", original_pos, 0.03)
	tween.finished.connect(func():
		if is_instance_valid(node):
			node.remove_meta("active_shake_base_pos")
			if node.get_parent() is Container:
				node.get_parent().queue_sort()
			else:
				node.position = original_pos
	)

func lunge_card(node: Control, is_upward: bool) -> void:
	if not node:
		return
	var original_pos = node.position
	var offset = Vector2(0, -25 if is_upward else 25)
	var tween = create_tween()
	tween.tween_property(node, "position", original_pos + offset, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "position", original_pos, 0.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.finished.connect(func():
		if is_instance_valid(node):
			if node.get_parent() is Container:
				node.get_parent().queue_sort()
			else:
				node.position = original_pos
	)

# Genera números saltarines flotantes de daño (rojo/dorado), curación (verde) o energía (ámbar)
func spawn_floating_combat_number(target_node: Control, amount: int, is_heal: bool, is_crit_or_weakness: bool = false, is_energy: bool = false, custom_text: String = "", delay_sec: float = 0.0, hit_index: int = 0) -> void:
	if amount == 0:
		return
	if delay_sec > 0.0:
		get_tree().create_timer(delay_sec).timeout.connect(func():
			spawn_floating_combat_number(target_node, amount, is_heal, is_crit_or_weakness, is_energy, custom_text, 0.0, hit_index)
		)
		return
	if not target_node or not is_instance_valid(target_node):
		return
	var container: Control = floating_numbers_layer if (floating_numbers_layer and is_instance_valid(floating_numbers_layer)) else self
	
	var label = Label.new()
	var val_abs = abs(amount)
	
	if is_energy:
		label.text = custom_text if custom_text != "" else ("+%d ⚡" % val_abs)
		label.add_theme_color_override("font_color", Color("#FFD54F")) # Ámbar eléctrico energía
		label.add_theme_font_size_override("font_size", 26)
	elif is_heal:
		label.text = custom_text if custom_text != "" else ("+%d" % val_abs)
		label.add_theme_color_override("font_color", Color("#00E676")) # Verde esmeralda curación
		label.add_theme_font_size_override("font_size", 26)
	elif is_crit_or_weakness:
		label.text = custom_text if custom_text != "" else ("-%d 💥" % val_abs)
		label.add_theme_color_override("font_color", Color("#FFD700")) # Dorado brillante debilidad / crítico
		label.add_theme_font_size_override("font_size", 28)
	else:
		label.text = custom_text if custom_text != "" else ("-%d" % val_abs)
		label.add_theme_color_override("font_color", Color("#FF3B30")) # Rojo vivo daño recibido
		label.add_theme_font_size_override("font_size", 24)
		
	# Borde grueso oscuro para máxima legibilidad sobre cualquier fondo
	label.add_theme_color_override("font_outline_color", Color(0.04, 0.04, 0.08, 0.95))
	label.add_theme_constant_override("outline_size", 8)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	# Coordenadas globales sobre el sprite objetivo (con desfase escalonado en ataques multi-hit)
	var rect = target_node.get_global_rect()
	var center = rect.get_center()
	var step_x = ((hit_index % 3) - 1) * 18.0 if hit_index > 0 else 0.0
	var step_y = -float(hit_index % 4) * 8.0 if hit_index > 0 else 0.0
	var jitter_x = _vfx_rng.randf_range(-12.0, 12.0) + step_x
	var jitter_y = _vfx_rng.randf_range(-8.0, 6.0) + step_y
	var start_pos = center + Vector2(-24.0 + jitter_x, -36.0 + jitter_y)
	
	label.global_position = start_pos
	label.pivot_offset = Vector2(24, 14)
	label.scale = Vector2(0.4, 0.4)
	label.modulate.a = 0.0
	
	container.add_child(label)
	
	var tw = create_tween()
	tw.set_parallel(true)
	# Entrada rápida, permanencia y desvanecimiento suave
	tw.tween_property(label, "modulate:a", 1.0, 0.08)
	tw.tween_property(label, "modulate:a", 0.0, 0.35).set_delay(0.45)
	
	# Impacto de escala elástica
	var pop_scale = Vector2(1.45, 1.45) if custom_text.ends_with("!") else Vector2(1.35, 1.35)
	tw.tween_property(label, "scale", pop_scale, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(label, "scale", Vector2(1.0, 1.0), 0.15).set_delay(0.12)
	
	# Salto ascendente parabólico con leve deriva lateral
	var drift_x = _vfx_rng.randf_range(-20.0, 20.0)
	var end_y = start_pos.y - 48.0
	tw.tween_property(label, "global_position:y", end_y, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(label, "global_position:x", start_pos.x + drift_x, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	
	tw.chain().tween_callback(label.queue_free)

# Genera texto flotante con efectos visuales para avisos de combate (ej. "Already Asleep!", "No Effect!")
func spawn_floating_combat_text(target_node: Control, msg: String, color: Color = Color("#cbd5e1")) -> void:
	if msg.is_empty():
		return
	if not target_node or not is_instance_valid(target_node):
		return
	var container: Control = floating_numbers_layer if (floating_numbers_layer and is_instance_valid(floating_numbers_layer)) else self
	
	var label = Label.new()
	label.text = msg
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_outline_color", Color(0.04, 0.04, 0.08, 0.95))
	label.add_theme_constant_override("outline_size", 6)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	var rect = target_node.get_global_rect()
	var center = rect.get_center()
	var start_pos = center + Vector2(-36.0, -32.0)
	
	label.global_position = start_pos
	label.pivot_offset = Vector2(36, 12)
	label.scale = Vector2(0.5, 0.5)
	label.modulate.a = 0.0
	
	container.add_child(label)
	
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(label, "modulate:a", 1.0, 0.1)
	tw.tween_property(label, "modulate:a", 0.0, 0.4).set_delay(0.65)
	tw.tween_property(label, "scale", Vector2(1.15, 1.15), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(label, "scale", Vector2(1.0, 1.0), 0.15).set_delay(0.14)
	tw.tween_property(label, "global_position:y", start_pos.y - 42.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(label.queue_free)

# --- SISTEMA DE MOCHILA / ITEMS EN COMBATE ---
func _setup_poke_flute_button() -> void:
	if btn_poke_flute != null:
		return
	var options_node = find_child("PlayerEnergyRow", true, false)
	if not options_node:
		options_node = find_child("Options", true, false)
	if not options_node:
		return
	btn_poke_flute = Button.new()
	btn_poke_flute.name = "BtnPokeFlute"
	btn_poke_flute.custom_minimum_size = Vector2(56, 28)
	btn_poke_flute.add_theme_font_size_override("font_size", 10)
	
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.12, 0.22, 0.14, 0.95)
	sb.border_color = Color(0.95, 0.75, 0.20, 0.95)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 4
	sb.content_margin_right = 4
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	btn_poke_flute.add_theme_stylebox_override("normal", sb)
	
	var sb_hover = sb.duplicate()
	sb_hover.border_color = Color(1.0, 0.9, 0.4)
	sb_hover.bg_color = Color(0.18, 0.32, 0.20, 0.95)
	btn_poke_flute.add_theme_stylebox_override("hover", sb_hover)
	
	btn_poke_flute.visible = false
	btn_poke_flute.pressed.connect(_on_poke_flute_action_pressed)
	options_node.add_child(btn_poke_flute)

func _on_poke_flute_action_pressed() -> void:
	if not is_player_turn or is_busy or not can_player_act:
		return
	var active_p = get_active_player()
	if not active_p or active_p.is_asleep_turns <= 0:
		return
	var holder = get_poke_flute_holder()
	if not holder:
		return
		
	# Consume player turn to awaken active Pokémon
	can_player_act = false
	is_busy = true
	set_controls_enabled(false)
	
	active_p.is_asleep_turns = 0
	active_p.immune_sleep_rounds = 1
	
	log_action("🎶 [color=gold]Poké Flute[/color]: [b]%s[/b] %s" % [active_p.name, GameData.tr_text("woke up!", "¡despertó!")], "PLAYER")
	GameData.play_combat_sfx("use")
	
	if GameData.is_campaign_mode:
		var active_team = GameData.get_active_campaign_team_state()
		if active_player_idx < active_team.size():
			active_team[active_player_idx]["is_asleep_turns"] = 0
			
	play_heal_flash(active_player_idx)
	update_ui()
	
	var timer = get_tree().create_timer(1.6)
	timer.timeout.connect(func():
		if is_battle_over:
			return
		is_busy = false
		end_player_turn()
	)

func team_has_negative_status() -> bool:
	for p in player_team:
		if p.current_hp > 0 and (p.burn_turns > 0 or p.is_poisoned or p.is_flinched):
			return true
	return false

func _on_bag_pressed() -> void:
	if not _is_turn_action_allowed():
		return
	if is_crystal_onix_boss_battle():
		var msg = GameData.tr_text("⚠️ No items vs Crystal Onix!", "⚠️ ¡Sin objetos vs Crystal Onix!")
		log_action("[color=red]%s[/color]" % msg, "PLAYER")
		return
	selected_bag_item = ""
	bag_targets_section.visible = false
	bag_items_list.visible = true
	if bag_panel:
		var bag_w: float = minf(460.0, get_viewport_rect().size.x - 20.0)
		bag_panel.custom_minimum_size = Vector2(bag_w, 0)
	if battle_bag_tab_bar: battle_bag_tab_bar.visible = true
	if battle_bag_capacity_lbl: battle_bag_capacity_lbl.visible = true
	refresh_bag_items_ui()
	bag_modal.visible = true

func _style_battle_tab_btn(btn: Button, active: bool, active_color: Color) -> void:
	if not btn:
		return
	var sb = StyleBoxFlat.new()
	sb.set_corner_radius_all(6)
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	if active:
		sb.bg_color = active_color.darkened(0.5)
		sb.border_color = active_color
		sb.set_border_width_all(2)
		btn.add_theme_color_override("font_color", Color.WHITE)
	else:
		sb.bg_color = Color(0.10, 0.14, 0.20, 0.85)
		sb.border_color = Color(0.25, 0.35, 0.45, 0.6)
		sb.set_border_width_all(1)
		btn.add_theme_color_override("font_color", Color(0.65, 0.75, 0.85))
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb)
	btn.add_theme_stylebox_override("pressed", sb)

func refresh_bag_items_ui() -> void:
	for child in bag_items_list.get_children():
		child.queue_free()

	if is_crystal_onix_boss_battle():
		if battle_bag_tab_bar: battle_bag_tab_bar.visible = false
		if battle_bag_capacity_lbl: battle_bag_capacity_lbl.visible = false
		var no_items_lbl = Label.new()
		no_items_lbl.text = GameData.tr_text("🚫 Items are forbidden in the Crystal Onix Boss Trial!", "🚫 ¡Los objetos están prohibidos en el combate contra Crystal Onix!")
		no_items_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		no_items_lbl.add_theme_color_override("font_color", Color(1, 0.4, 0.4))
		bag_items_list.add_child(no_items_lbl)
		return

	var bag_vbox = $BagModal/CenterBox/Panel/Margin/VBox
	if battle_bag_tab_bar == null and bag_vbox:
		battle_bag_tab_bar = HBoxContainer.new()
		battle_bag_tab_bar.name = "BattleBagTabBar"
		battle_bag_tab_bar.alignment = BoxContainer.ALIGNMENT_CENTER
		battle_bag_tab_bar.add_theme_constant_override("separation", 10)

		btn_battle_tab_consumables = Button.new()
		btn_battle_tab_consumables.text = "🧪 Bolso de Objetos"
		btn_battle_tab_consumables.custom_minimum_size = Vector2(175, 32)
		btn_battle_tab_consumables.add_theme_font_size_override("font_size", 12)
		btn_battle_tab_consumables.pressed.connect(func():
			battle_bag_active_tab = "consumables"
			refresh_bag_items_ui()
		)
		battle_bag_tab_bar.add_child(btn_battle_tab_consumables)

		btn_battle_tab_key_items = Button.new()
		btn_battle_tab_key_items.text = GameData.tr_text("🎒 Held Items", "🎒 Objetos")
		btn_battle_tab_key_items.custom_minimum_size = Vector2(150, 32)
		btn_battle_tab_key_items.add_theme_font_size_override("font_size", 12)
		btn_battle_tab_key_items.pressed.connect(func():
			battle_bag_active_tab = "key_items"
			refresh_bag_items_ui()
		)
		battle_bag_tab_bar.add_child(btn_battle_tab_key_items)

		battle_bag_capacity_lbl = Label.new()
		battle_bag_capacity_lbl.name = "BattleBagCapacityLbl"
		battle_bag_capacity_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		battle_bag_capacity_lbl.add_theme_font_size_override("font_size", 11)
		battle_bag_capacity_lbl.add_theme_color_override("font_color", Color("#80DEEA"))

		var items_idx = bag_items_list.get_index()
		bag_vbox.add_child(battle_bag_tab_bar)
		bag_vbox.move_child(battle_bag_tab_bar, items_idx)
		bag_vbox.add_child(battle_bag_capacity_lbl)
		bag_vbox.move_child(battle_bag_capacity_lbl, items_idx + 1)

	if battle_bag_tab_bar:
		battle_bag_tab_bar.visible = true
	if battle_bag_capacity_lbl:
		battle_bag_capacity_lbl.visible = true

	var cur_inv = GameData.get_active_campaign_inventory()
	var consumable_count = GameData.get_consumable_items_count(cur_inv)
	var max_cons = GameData.get_active_max_consumables()

	if btn_battle_tab_consumables and btn_battle_tab_key_items:
		btn_battle_tab_consumables.text = "🧪 %s (%d/%d)" % [GameData.tr_text("Bag", "Bolso"), consumable_count, max_cons]
		btn_battle_tab_key_items.text = GameData.tr_text("🎒 Held Items", "🎒 Objetos")
		if battle_bag_active_tab == "consumables":
			_style_battle_tab_btn(btn_battle_tab_consumables, true, Color(0.25, 0.70, 0.95))
			_style_battle_tab_btn(btn_battle_tab_key_items, false, Color(0.85, 0.65, 0.25))
			battle_bag_capacity_lbl.text = GameData.tr_text("📦 Capacity: %d / %d Consumables (Not carried over between campaigns)", "📦 Capacidad: %d / %d Consumibles (No acumulables entre campañas)") % [consumable_count, max_cons]
		else:
			_style_battle_tab_btn(btn_battle_tab_consumables, false, Color(0.25, 0.70, 0.95))
			_style_battle_tab_btn(btn_battle_tab_key_items, true, Color(0.85, 0.65, 0.25))
			battle_bag_capacity_lbl.text = GameData.tr_text("🎒 Held Items (Permanent equippable Key Items)", "🎒 Objetos Equipables (Objetos Clave permanentes)")

	var item_defs = []
	if battle_bag_active_tab == "consumables":
		item_defs = [
			{
				"id": "potion",
				"name": "Potion",
				"desc": GameData.tr_text("Restores +25 HP (Active or Bench).", "Cura +25 PS (Activo o Banca)."),
				"icon": "potion"
			},
			{
				"id": "super_potion",
				"name": "Super Potion",
				"desc": GameData.tr_text("Restores +60 HP (Active or Bench).", "Cura +60 PS (Activo o Banca)."),
				"icon": "super_potion"
			},
			{
				"id": "hyper_potion",
				"name": "Hyper Potion",
				"desc": GameData.tr_text("Restores 100% max HP.", "Restaura el 100% de PS."),
				"icon": "hyper_potion"
			},
			{
				"id": "ether",
				"name": "Ether",
				"desc": GameData.tr_text("Restores 100% Energy (⚡).", "Restaura el 100% de Energía (⚡)."),
				"icon": "ether"
			},
			{
				"id": "remedy",
				"name": "Remedy",
				"desc": GameData.tr_text("Cures Burn, Poison & Statuses.", "Cura Quemadura, Veneno y Estados."),
				"icon": "remedy"
			},
			{
				"id": "revive",
				"name": "Revive",
				"desc": GameData.tr_text("Revives a defeated PKMN at 50% HP.", "Revive a un PKMN con 50% de PS."),
				"icon": "revive"
			}
		]
	else:
		var all_key_defs = GameData.get_key_items_definitions(cur_inv)
		for kd in all_key_defs:
			if int(kd.get("stock", 0)) > 0:
				item_defs.append(kd)

	if battle_bag_active_tab == "key_items" and item_defs.is_empty():
		var empty_lbl = Label.new()
		empty_lbl.text = "🎒 " + GameData.tr_text("You have no Held Items in your bag.", "No tienes ningún Held Item en tu mochila.")
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_lbl.add_theme_font_size_override("font_size", 12)
		empty_lbl.add_theme_color_override("font_color", Color("#B0BEC5"))
		bag_items_list.add_child(empty_lbl)
	
	for item in item_defs:
		var item_id = item["id"]
		var stock = GameData.get_active_campaign_inventory().get(item_id, 0)
		
		var row = PanelContainer.new()
		var row_sb = StyleBoxFlat.new()
		row_sb.bg_color = Color("#182030")
		row_sb.border_color = Color("#2a3b50")
		row_sb.set_border_width_all(1)
		row_sb.set_corner_radius_all(6)
		row.add_theme_stylebox_override("panel", row_sb)
		
		var margin = MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 8)
		margin.add_theme_constant_override("margin_top", 6)
		margin.add_theme_constant_override("margin_right", 8)
		margin.add_theme_constant_override("margin_bottom", 6)
		row.add_child(margin)
		
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		margin.add_child(hbox)
		
		var icon_rect = TextureRect.new()
		icon_rect.custom_minimum_size = Vector2(40, 40)
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.texture = GameData.get_item_texture(item["icon"])
		hbox.add_child(icon_rect)
		
		var info_vbox = VBoxContainer.new()
		info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(info_vbox)
		
		var name_lbl = Label.new()
		if item_id in GameData.KEY_ITEM_IDS:
			var holder = ""
			for p_m in player_team:
				if p_m and p_m.held_item == item_id:
					holder = p_m.name
					break
			var disp_name = GameData.get_item_display_name(item_id)
			if holder != "":
				name_lbl.text = "%s  %s" % [disp_name, GameData.tr_text("[Equipped on %s]", "[Equipado en %s]") % holder]
			else:
				name_lbl.text = "%s  %s" % [disp_name, GameData.tr_text("[Not Equipped]", "[No equipado]")]
		else:
			name_lbl.text = "%s  (x%d)" % [GameData.get_item_display_name(item_id), stock]
		name_lbl.add_theme_font_size_override("font_size", 14)
		if stock > 0:
			if item_id == "remedy":
				name_lbl.add_theme_color_override("font_color", Color("#81C784"))
			elif item_id == "potion":
				name_lbl.add_theme_color_override("font_color", Color("#4DD0E1"))
			elif item_id == "ether":
				name_lbl.add_theme_color_override("font_color", Color("#CE93D8"))
			elif item_id == "revive":
				name_lbl.add_theme_color_override("font_color", Color("#FFE082"))
			elif item_id in ["exp_share", "poke_flute", "wise_glasses", "quick_claw", "leftovers", "dragon_fang", "twisted_spoon"]:
				name_lbl.add_theme_color_override("font_color", Color("#FFD54F"))
			else:
				name_lbl.add_theme_color_override("font_color", Color("#FFFFFF"))
		else:
			name_lbl.add_theme_color_override("font_color", Color("#8899AA"))
		info_vbox.add_child(name_lbl)
		
		var desc_lbl = Label.new()
		desc_lbl.text = item["desc"]
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_font_size_override("font_size", 11)
		desc_lbl.add_theme_color_override("font_color", Color("#B0BEC5"))
		info_vbox.add_child(desc_lbl)
		
		var use_btn = Button.new()
		use_btn.custom_minimum_size = Vector2(85, 36)
		use_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if item_id in ["exp_share", "wise_glasses", "quick_claw", "leftovers", "dragon_fang", "twisted_spoon"]:
			use_btn.text = "Passive"
			use_btn.disabled = true
		elif item_id == "poke_flute":
			var has_flute_held = player_team_has_poke_flute()
			if not has_flute_held:
				use_btn.text = "Not Held"
				use_btn.disabled = true
			else:
				var active_p = get_active_player()
				var p_asleep = (active_p != null and active_p.is_asleep_turns > 0 and active_p.current_hp > 0)
				use_btn.text = "Use" if p_asleep else "Not Asleep"
				use_btn.disabled = not p_asleep
				if p_asleep:
					use_btn.pressed.connect(func(): show_bag_targets(item_id))
		else:
			use_btn.text = "Use" if stock > 0 else "Empty"
			use_btn.disabled = (stock <= 0)
			use_btn.pressed.connect(func(): show_bag_targets(item_id))
		hbox.add_child(use_btn)
		
		bag_items_list.add_child(row)

func show_bag_targets(item_id: String) -> void:
	selected_bag_item = item_id
	bag_items_list.visible = false
	if battle_bag_tab_bar: battle_bag_tab_bar.visible = false
	if battle_bag_capacity_lbl: battle_bag_capacity_lbl.visible = false
	bag_targets_section.visible = true
	
	for child in bag_targets_container.get_children():
		child.queue_free()
		
	var item_display_name = item_id.capitalize()
	bag_target_prompt.text = "Select a Pokémon to use %s on:" % item_display_name
	
	for i in range(player_team.size()):
		var pkmn = player_team[i]
		var is_active = (i == active_player_idx)
		var role_tag = " [ACTIVE]" if is_active else " [BENCH]"
		
		var target_btn = Button.new()
		target_btn.custom_minimum_size = Vector2(0, 44)
		target_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		
		# Determinar status y aplicabilidad
		var status_str = ""
		var status_list = []
		if pkmn.burn_turns > 0:
			status_list.append("🔥 Burned")
		if pkmn.is_poisoned:
			status_list.append("🟣 Poisoned")
		if pkmn.is_paralyzed:
			status_list.append("⚡ Paralyzed")
		if pkmn.is_asleep_turns > 0:
			status_list.append("💤 Asleep")
		if pkmn.is_frozen:
			status_list.append("❄️ Frozen")
		if pkmn.is_confused:
			status_list.append("🌀 Confused")
		if pkmn.is_constricted_dmg > 0:
			status_list.append("🪢 Trapped")
		if pkmn.is_seeded_turns > 0:
			status_list.append("🌱 Seeded")
		if pkmn.is_flinched:
			status_list.append("💫 Flinched")
		if status_list.size() > 0:
			status_str = " | " + ", ".join(status_list)
			
		var can_apply = false
		var reason = ""
		
		if item_id == "remedy":
			if pkmn.current_hp <= 0:
				reason = " (Fainted)"
			elif status_list.is_empty():
				reason = " (No status)"
			else:
				can_apply = true
		elif item_id == "potion":
			if pkmn.current_hp <= 0:
				reason = " (Fainted)"
			elif pkmn.current_hp >= pkmn.max_hp:
				reason = " (Full HP)"
			else:
				can_apply = true
		elif item_id == "super_potion":
			if pkmn.current_hp <= 0:
				reason = " (Fainted)"
			elif pkmn.current_hp >= pkmn.max_hp:
				reason = " (Full HP)"
			else:
				can_apply = true
		elif item_id == "hyper_potion":
			if pkmn.current_hp <= 0:
				reason = " (Fainted)"
			elif pkmn.current_hp >= pkmn.max_hp:
				reason = " (Full HP)"
			else:
				can_apply = true
		elif item_id == "poke_flute":
			if not player_team_has_poke_flute():
				reason = " (Not Held by Team)"
			elif pkmn.current_hp <= 0:
				reason = " (Fainted)"
			elif not is_active:
				reason = " (Only Active PKMN)"
			elif pkmn.is_asleep_turns <= 0:
				reason = " (Not Asleep)"
			else:
				can_apply = true
		elif item_id == "ether":
			if pkmn.current_hp <= 0:
				reason = " (Fainted)"
			elif pkmn.current_energy >= pkmn.max_energy:
				reason = " (Full Energy)"
			else:
				can_apply = true
		elif item_id == "revive":
			if pkmn.current_hp > 0:
				reason = " (Not fainted)"
			else:
				can_apply = true
				
		target_btn.text = " %s%s - HP: %d/%d | ⚡ %d/%d%s%s" % [pkmn.name, role_tag, pkmn.current_hp, pkmn.max_hp, pkmn.current_energy, pkmn.max_energy, status_str, reason]
		target_btn.disabled = not can_apply
		if can_apply:
			target_btn.add_theme_color_override("font_color", Color("#A5D6A7"))
			target_btn.pressed.connect(func(): apply_item_in_battle(item_id, i))
		else:
			target_btn.add_theme_color_override("font_color", Color("#78909C"))
			
		bag_targets_container.add_child(target_btn)
		
	# Botón para regresar a la lista de items
	var back_btn = Button.new()
	back_btn.custom_minimum_size = Vector2(0, 34)
	back_btn.text = "⬅ Back to Items"
	back_btn.pressed.connect(func():
		bag_targets_section.visible = false
		bag_items_list.visible = true
		if battle_bag_tab_bar: battle_bag_tab_bar.visible = true
		if battle_bag_capacity_lbl: battle_bag_capacity_lbl.visible = true
		refresh_bag_items_ui()
	)
	bag_targets_container.add_child(back_btn)

func apply_item_in_battle(item_id: String, target_idx: int) -> void:
	if not is_player_turn or is_busy:
		return
	if is_crystal_onix_boss_battle():
		var msg = GameData.tr_text("⚠️ No items vs Crystal Onix!", "⚠️ ¡Sin objetos vs Crystal Onix!")
		log_action("[color=red]%s[/color]" % msg, "PLAYER")
		bag_modal.visible = false
		return
	if target_idx < 0 or target_idx >= player_team.size():
		return
		
	var inv = GameData.get_active_campaign_inventory()
	var stock = inv.get(item_id, 0)
	if stock <= 0:
		return
		
	if item_id != "poke_flute":
		inv[item_id] -= 1
	var target_pkmn = player_team[target_idx]
	bag_modal.visible = false
	
	var healed: int = 0
	var energy_recovered: int = 0
	if item_id == "remedy":
		target_pkmn.clear_all_statuses()
		target_pkmn.foe_damage_debuff = 0
		target_pkmn.foe_damage_debuff_turns = 0
		log_action("🌿 [color=lightgreen]%s[/color] → [b]%s[/b] (%s)" % [GameData.tr_text("Remedy", "Remedio"), target_pkmn.name, GameData.tr_text("cured", "curado")], "PLAYER")
	elif item_id == "potion":
		healed = min(25, target_pkmn.max_hp - target_pkmn.current_hp)
		target_pkmn.current_hp += healed
		log_action("🧪 [color=cyan]%s[/color] → [b]%s[/b] ([color=green]+%d HP[/color])" % [GameData.tr_text("Potion", "Poción"), target_pkmn.name, healed], "PLAYER")
	elif item_id == "super_potion":
		healed = min(60, target_pkmn.max_hp - target_pkmn.current_hp)
		target_pkmn.current_hp += healed
		log_action("🧪 [color=#29B6F6]%s[/color] → [b]%s[/b] ([color=green]+%d HP[/color])" % [GameData.tr_text("Super Potion", "Superpoción"), target_pkmn.name, healed], "PLAYER")
	elif item_id == "hyper_potion":
		healed = target_pkmn.max_hp - target_pkmn.current_hp
		target_pkmn.current_hp = target_pkmn.max_hp
		log_action("🧪 [color=#EC407A]%s[/color] → [b]%s[/b] ([color=green]+%d HP[/color])" % [GameData.tr_text("Hyper Potion", "Hiperpoción"), target_pkmn.name, healed], "PLAYER")
	elif item_id == "poke_flute":
		target_pkmn.is_asleep_turns = 0
		target_pkmn.immune_sleep_rounds = 1
		log_action("🎶 [color=gold]Poké Flute[/color] → [b]%s[/b] (%s)" % [target_pkmn.name, GameData.tr_text("woke up", "despertó")], "PLAYER")
	elif item_id == "ether":
		energy_recovered = target_pkmn.max_energy - target_pkmn.current_energy
		target_pkmn.current_energy = target_pkmn.max_energy
		log_action("⚡ [color=#B388FF]%s[/color] → [b]%s[/b] ([color=yellow]+%d⚡[/color])" % [GameData.tr_text("Ether", "Éter"), target_pkmn.name, energy_recovered], "PLAYER")
	elif item_id == "revive":
		target_pkmn.current_hp = max(1, int(target_pkmn.max_hp * 0.5))
		healed = target_pkmn.current_hp
		log_action("💖 [color=yellow]%s[/color] → [b]%s[/b] ([color=green]%d HP[/color])" % [GameData.tr_text("Revive", "Revivir"), target_pkmn.name, target_pkmn.current_hp], "PLAYER")
		
	# Sincronizar estado en campaña activa
	if _is_coop_battle():
		_sync_coop_my_team_from_battle()
	else:
		var active_team = GameData.get_active_campaign_team_state()
		if target_idx < active_team.size():
			active_team[target_idx]["current_hp"] = target_pkmn.current_hp
			active_team[target_idx]["burn_turns"] = target_pkmn.burn_turns
			active_team[target_idx]["is_poisoned"] = target_pkmn.is_poisoned
			active_team[target_idx]["is_flinched"] = target_pkmn.is_flinched
			active_team[target_idx]["is_asleep_turns"] = target_pkmn.is_asleep_turns
		
	play_heal_flash(target_idx)
	GameData.play_combat_sfx("use")
	if GameData.is_campaign_mode:
		_used_item_in_this_battle = true
		GameData.add_daily_mission_progress("use_camp_items", 1)
		if not GameData.is_tutorial_mode:
			GameData.record_campaign_item_used()
	var heal_node: Control = player_card_img if target_idx == active_player_idx else (btn_switch_1 if target_idx == 1 else (btn_switch_2 if target_idx == 2 else (btn_switch_3 if btn_switch_3 else btn_switch_2)))
	if healed > 0:
		spawn_floating_combat_number(heal_node, healed, true)
		if GameData.is_campaign_mode:
			GameData.add_daily_mission_progress("heal_hp", 1)
	elif energy_recovered > 0:
		spawn_floating_combat_number(heal_node, energy_recovered, false, false, true)
	update_ui()
	if _is_coop_battle():
		OnlineManager.send_coop_action({
			"type": "COOP_ITEM",
			"item_id": item_id,
			"target_idx": target_idx,
			"healed": healed,
			"energy_recovered": energy_recovered,
			"actor_name": GameData.profile_name,
			"state_sync": _build_coop_state_sync()
		})
	
	# Ceder el turno al usar el objeto
	can_player_act = false
	is_busy = true
	set_controls_enabled(false)
	var timer = get_tree().create_timer(1.8)
	timer.timeout.connect(func():
		if is_battle_over:
			return
		is_busy = false
		end_player_turn()
	)

func play_heal_flash(target_idx: int) -> void:
	var target_node: Control = null
	if target_idx == active_player_idx:
		target_node = player_card_img
	elif target_idx == 1:
		target_node = btn_switch_1
	elif target_idx == 2:
		target_node = btn_switch_2
	elif target_idx == 3 and btn_switch_3:
		target_node = btn_switch_3
	if not target_node:
		target_node = player_card_img
	if target_node:
		var tw = create_tween()
		tw.tween_property(target_node, "modulate", Color(0.4, 1.8, 0.6), 0.15)
		tw.tween_property(target_node, "modulate", Color.WHITE, 0.35)

# --- LÓGICA DE TABLA DE EFECTIVIDADES POR TIPO ---

func _on_type_chart_pressed() -> void:
	if type_chart_panel:
		var tc_w: float = minf(492.0, get_viewport_rect().size.x - 16.0)
		type_chart_panel.custom_minimum_size = Vector2(tc_w, 0)
	_build_type_chart_matrix()
	_localize_type_chart_static_labels()
	_update_type_chart_matchup()
	type_chart_modal.visible = true

func _localize_type_chart_static_labels() -> void:
	var leg_plus = get_node_or_null("TypeChartModal/CenterBox/Panel/Margin/VBox/LegendRow/LegPlus")
	var leg_minus = get_node_or_null("TypeChartModal/CenterBox/Panel/Margin/VBox/LegendRow/LegMinus")
	var leg_neut = get_node_or_null("TypeChartModal/CenterBox/Panel/Margin/VBox/LegendRow/LegNeutral")
	var inc_lbl = get_node_or_null("TypeChartModal/CenterBox/Panel/Margin/VBox/IncPanel/IncMargin/IncLbl")
	if leg_plus:
		leg_plus.text = GameData.tr_text("🟩 x2 Super Effective", "🟩 x2 Súper Efectivo")
	if leg_minus:
		leg_minus.text = GameData.tr_text("🟥 x0.5 Resisted", "🟥 x0.5 Resistido")
	if leg_neut:
		leg_neut.text = GameData.tr_text("⬛ · Neutral", "⬛ · Neutral")
	if inc_lbl:
		inc_lbl.text = GameData.tr_text(
			"[color=#ffd54f][b]⚖️ 18-Type Rules:[/b][/color] Max weakness is [color=#69f0ae][b]x2[/b][/color] and max resistance is [color=#ff8a80][b]x0.5[/b][/color] (no stacking, no x0 immunities).\n[color=#90caf9][b]Self-Weak Types (x2 vs same type):[/b][/color] [color=#ffab91]FIGHTING[/color], [color=#ce93d8]GHOST[/color], [color=#81d4fa]DRAGON[/color] • Tap any icon or cell for details.",
			"[color=#ffd54f][b]⚖️ Reglas de 18 Tipos:[/b][/color] La debilidad máxima es [color=#69f0ae][b]x2[/b][/color] y la resistencia máxima es [color=#ff8a80][b]x0.5[/b][/color] (sin acumulación ni inmunidades x0).\n[color=#90caf9][b]Débiles a sí mismos (x2):[/b][/color] [color=#ffab91]FIGHTING[/color], [color=#ce93d8]GHOST[/color], [color=#81d4fa]DRAGON[/color] • Toca cualquier ícono o celda para ver detalle."
		)

func _build_type_chart_matrix() -> void:
	if not type_chart_matrix_grid:
		return
	for c in type_chart_matrix_grid.get_children():
		c.queue_free()
	type_chart_cell_buttons.clear()
	type_chart_matrix_grid.columns = TYPE_CHART_ORDER.size() + 1
	type_chart_matrix_grid.add_theme_constant_override("h_separation", 1)
	type_chart_matrix_grid.add_theme_constant_override("v_separation", 1)
	
	# Ajuste dinámico para que toda la matriz 18x18 quepa sin barras deslizables molestas
	var vp_w: float = get_viewport_rect().size.x if get_viewport() else 450.0
	var tc_w: float = minf(492.0, vp_w - 16.0)
	var avail_w: float = maxf(340.0, tc_w - 36.0)
	var cols: int = TYPE_CHART_ORDER.size() + 1
	var cell_w: int = clampi(int(floor((avail_w - float(cols - 1)) / float(cols))), 18, 23)
	var cell_h: int = clampi(cell_w - 2, 16, 19)
	
	var scroll_node = type_chart_matrix_grid.get_parent()
	if scroll_node is ScrollContainer:
		var total_w: int = cols * cell_w + (cols - 1)
		var total_h: int = cols * cell_h + (cols - 1)
		scroll_node.custom_minimum_size = Vector2(0, total_h + 4)
		scroll_node.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER if total_w <= int(avail_w) + 4 else ScrollContainer.SCROLL_MODE_AUTO
		scroll_node.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER

	var hdr_sb = StyleBoxEmpty.new()
	
	# Celda (0, 0): Esquina con etiqueta ejes
	var corner_btn = Button.new()
	corner_btn.custom_minimum_size = Vector2(cell_w, cell_h)
	corner_btn.text = "⚔"
	corner_btn.add_theme_font_size_override("font_size", 9)
	corner_btn.add_theme_stylebox_override("normal", hdr_sb)
	corner_btn.add_theme_stylebox_override("hover", hdr_sb)
	corner_btn.add_theme_stylebox_override("pressed", hdr_sb)
	corner_btn.focus_mode = Control.FOCUS_NONE
	corner_btn.mouse_filter = Control.MOUSE_FILTER_PASS
	corner_btn.pressed.connect(func():
		type_chart_detail_lbl.text = GameData.tr_text(
			"⚔️ [b]Rows:[/b] Attack Type | 🛡️ [b]Columns:[/b] Defender Type",
			"⚔️ [b]Filas:[/b] Tipo de Ataque | 🛡️ [b]Columnas:[/b] Tipo Defensor"
		)
	)
	type_chart_matrix_grid.add_child(corner_btn)
	
	# Fila 0, Columnas 1..18: Encabezados de tipos defensores
	for def_type in TYPE_CHART_ORDER:
		var hdr_btn = Button.new()
		hdr_btn.custom_minimum_size = Vector2(cell_w, cell_h)
		hdr_btn.add_theme_stylebox_override("normal", hdr_sb)
		hdr_btn.add_theme_stylebox_override("hover", hdr_sb)
		hdr_btn.add_theme_stylebox_override("pressed", hdr_sb)
		hdr_btn.focus_mode = Control.FOCUS_NONE
		hdr_btn.mouse_filter = Control.MOUSE_FILTER_PASS
		var icon_tex = GameData.get_type_icon_texture(def_type)
		if icon_tex:
			hdr_btn.icon = icon_tex
			hdr_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			hdr_btn.expand_icon = true
		else:
			hdr_btn.text = def_type.substr(0, 3)
			hdr_btn.add_theme_font_size_override("font_size", 7)
			
		var dt = def_type
		hdr_btn.pressed.connect(func():
			var w = GameData.get_default_weakness_for_type(dt)
			var r_arr = GameData.get_effective_resistances(dt, GameData.get_default_resistance_for_type(dt))
			var w_str = GameData.format_type_list_full(w)
			var r_str = ", ".join(r_arr) if not r_arr.is_empty() else "NONE"
			type_chart_detail_lbl.text = "🛡️ [b]%s (%s):[/b] %s [color=#69f0ae]%s (x2)[/color] | %s [color=#ff8a80]%s (x0.5)[/color]" % [
				TYPE_NAMES_EN.get(dt, dt),
				GameData.tr_text("Defender", "Defensor"),
				GameData.tr_text("Weak to", "Débil a"),
				w_str,
				GameData.tr_text("Resists", "Resiste"),
				r_str
			]
		)
		type_chart_matrix_grid.add_child(hdr_btn)
		
	# Filas 1..18: Tipos atacantes y celdas de intersección
	for atk_type in TYPE_CHART_ORDER:
		# Columna 0: Encabezado atacante
		var atk_btn = Button.new()
		atk_btn.custom_minimum_size = Vector2(cell_w, cell_h)
		atk_btn.add_theme_stylebox_override("normal", hdr_sb)
		atk_btn.add_theme_stylebox_override("hover", hdr_sb)
		atk_btn.add_theme_stylebox_override("pressed", hdr_sb)
		atk_btn.focus_mode = Control.FOCUS_NONE
		atk_btn.mouse_filter = Control.MOUSE_FILTER_PASS
		var atk_icon = GameData.get_type_icon_texture(atk_type)
		if atk_icon:
			atk_btn.icon = atk_icon
			atk_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			atk_btn.expand_icon = true
		else:
			atk_btn.text = atk_type.substr(0, 3)
			atk_btn.add_theme_font_size_override("font_size", 7)
			
		var at = atk_type
		atk_btn.pressed.connect(func():
			var se_list: Array[String] = []
			var res_list: Array[String] = []
			for d_t in TYPE_CHART_ORDER:
				if GameData.types_match(GameData.get_default_weakness_for_type(d_t), at):
					se_list.append(d_t)
				elif GameData.is_attack_resisted(d_t, GameData.get_default_resistance_for_type(d_t), at):
					res_list.append(d_t)
			var se_s = ", ".join(se_list) if not se_list.is_empty() else "NONE"
			var rs_s = ", ".join(res_list) if not res_list.is_empty() else "NONE"
			type_chart_detail_lbl.text = "⚔️ [b]%s (%s):[/b] [color=#69f0ae]x2 vs %s[/color] | [color=#ff8a80]x0.5 vs %s[/color]" % [
				TYPE_NAMES_EN.get(at, at),
				GameData.tr_text("Attack", "Ataque"),
				se_s, rs_s
			]
		)
		type_chart_matrix_grid.add_child(atk_btn)
		
		# Columnas 1..18: Celdas de intersección
		for def_type in TYPE_CHART_ORDER:
			var cell_btn = Button.new()
			cell_btn.custom_minimum_size = Vector2(cell_w, cell_h)
			cell_btn.focus_mode = Control.FOCUS_NONE
			cell_btn.mouse_filter = Control.MOUSE_FILTER_PASS
			
			var def_weakness = GameData.get_default_weakness_for_type(def_type)
			var def_resistance = GameData.get_default_resistance_for_type(def_type)
			
			var is_weak = GameData.types_match(def_weakness, atk_type)
			var is_resist = (not is_weak) and GameData.is_attack_resisted(def_type, def_resistance, atk_type)
			
			var cell_sb = StyleBoxFlat.new()
			cell_sb.set_corner_radius_all(2)
			cell_sb.content_margin_left = 0
			cell_sb.content_margin_right = 0
			cell_sb.content_margin_top = 0
			cell_sb.content_margin_bottom = 0
			
			var dt = def_type
			var at_copy = atk_type
			
			if is_weak:
				cell_btn.text = "2"
				cell_btn.add_theme_color_override("font_color", Color("#a7f3d0"))
				cell_btn.add_theme_font_size_override("font_size", 9)
				cell_sb.bg_color = Color(0.08, 0.35, 0.18, 0.95)
				cell_sb.border_color = Color(0.2, 0.7, 0.4, 0.9)
				cell_sb.set_border_width_all(1)
				cell_btn.pressed.connect(func():
					type_chart_detail_lbl.text = "⚔️ [color=#ffab91]%s[/color] vs 🛡️ [color=#80deea]%s[/color]: [color=#69f0ae][b]%s (x2 DMG)[/b][/color]" % [TYPE_NAMES_EN.get(at_copy, at_copy), TYPE_NAMES_EN.get(dt, dt), GameData.tr_text("SUPER EFFECTIVE!", "¡SÚPER EFECTIVO!")]
				)
			elif is_resist:
				cell_btn.text = "½"
				cell_btn.add_theme_color_override("font_color", Color("#fca5a5"))
				cell_btn.add_theme_font_size_override("font_size", 9)
				cell_sb.bg_color = Color(0.38, 0.12, 0.12, 0.95)
				cell_sb.border_color = Color(0.75, 0.25, 0.25, 0.9)
				cell_sb.set_border_width_all(1)
				cell_btn.pressed.connect(func():
					type_chart_detail_lbl.text = "⚔️ [color=#ffab91]%s[/color] vs 🛡️ [color=#80deea]%s[/color]: [color=#ff8a80][b]%s (x0.5 DMG)[/b][/color]" % [TYPE_NAMES_EN.get(at_copy, at_copy), TYPE_NAMES_EN.get(dt, dt), GameData.tr_text("RESISTED!", "¡RESISTIDO!")]
				)
			else:
				cell_btn.text = "·"
				cell_btn.add_theme_color_override("font_color", Color(0.4, 0.48, 0.58, 0.8))
				cell_btn.add_theme_font_size_override("font_size", 9)
				cell_sb.bg_color = Color(0.10, 0.13, 0.18, 0.7)
				cell_sb.border_color = Color(0.16, 0.22, 0.28, 0.4)
				cell_sb.set_border_width_all(1)
				cell_btn.pressed.connect(func():
					type_chart_detail_lbl.text = "⚔️ [color=#ffab91]%s[/color] vs 🛡️ [color=#80deea]%s[/color]: %s" % [TYPE_NAMES_EN.get(at_copy, at_copy), TYPE_NAMES_EN.get(dt, dt), GameData.tr_text("Standard neutral damage (x1.0).", "Daño neutral estándar (x1.0).")]
				)
				
			cell_btn.add_theme_stylebox_override("normal", cell_sb)
			cell_btn.add_theme_stylebox_override("hover", cell_sb)
			cell_btn.add_theme_stylebox_override("pressed", cell_sb)
			
			var cell_key = "%s_%s" % [GameData.normalize_type_key(atk_type), GameData.normalize_type_key(def_type)]
			type_chart_cell_buttons[cell_key] = {
				"btn": cell_btn,
				"base_sb": cell_sb,
				"is_weak": is_weak,
				"is_resist": is_resist,
				"atk": atk_type,
				"def": def_type
			}
			type_chart_matrix_grid.add_child(cell_btn)

func _update_type_chart_matchup() -> void:
	if not type_chart_matchup_body:
		return
	var active_p = get_active_player()
	var active_e = get_active_enemy()
	if not active_p or not active_e:
		type_chart_matchup_body.text = GameData.tr_text("Start the battle to view active matchup.", "Inicia la batalla para ver el enfrentamiento activo.")
		return
		
	var p_type = GameData.normalize_type_key(str(active_p.type))
	var e_type = GameData.normalize_type_key(str(active_e.type))
	
	var p_weak_str = GameData.format_type_list_full(str(active_p.weakness))
	var e_weak_str = GameData.format_type_list_full(str(active_e.weakness))
	
	var p_res_arr = GameData.get_effective_resistances(p_type, str(active_p.resistant))
	var p_res_str = ", ".join(p_res_arr) if not p_res_arr.is_empty() else "NONE"

	var e_res_arr = GameData.get_effective_resistances(e_type, str(active_e.resistant))
	var e_res_str = ", ".join(e_res_arr) if not e_res_arr.is_empty() else "NONE"
	
	type_chart_matchup_body.text = "[b]%s:[/b] [color=#66bb6a]%s (%s)[/color] ➔ %s: [color=#ff7043]%s (x2)[/color] | Res: [color=#d7ccc8]%s (x0.5)[/color]\n[b]Rival:[/b] [color=#ff7043]%s (%s)[/color] ➔ %s: [color=#4fc3f7]%s (x2)[/color] | Res: [color=#66bb6a]%s (x0.5)[/color]" % [
		GameData.tr_text("Your Pokémon", "Tu Pokémon"),
		active_p.name, TYPE_NAMES_EN.get(p_type, p_type), GameData.tr_text("Weak", "Débil"), p_weak_str, p_res_str,
		active_e.name, TYPE_NAMES_EN.get(e_type, e_type), GameData.tr_text("Weak", "Débil"), e_weak_str, e_res_str
	]
	
	# Restaurar estilos base de todas las celdas
	for key in type_chart_cell_buttons:
		var c_data = type_chart_cell_buttons[key]
		var btn: Button = c_data["btn"]
		var base_sb: StyleBoxFlat = c_data["base_sb"]
		btn.add_theme_stylebox_override("normal", base_sb)
		
	# Resaltar en la tabla los movimientos del jugador según el tipo del Move (Move Type -> Defender Type)
	var move_hints: Array[String] = []
	for m in active_p.moves:
		if not m:
			continue
		var m_type = GameData.normalize_type_key(str(m.type))
		var key = "%s_%s" % [m_type, e_type]
		if type_chart_cell_buttons.has(key):
			var c_data = type_chart_cell_buttons[key]
			var btn: Button = c_data["btn"]
			var sb: StyleBoxFlat = c_data["base_sb"].duplicate()
			sb.border_color = Color("#ffd700") # Bright gold
			sb.set_border_width_all(2)
			btn.add_theme_stylebox_override("normal", sb)
		var is_weak = GameData.types_match(active_e.weakness, m.type)
		var is_res = GameData.is_attack_resisted(active_e.type, active_e.resistant, m.type)
		var eff_tag = "[color=#69f0ae]%s (x2 DMG)[/color]" % GameData.tr_text("SUPER EFFECTIVE!", "¡SÚPER EFECTIVO!") if is_weak else ("[color=#ff8a80]%s (x0.5 DMG)[/color]" % GameData.tr_text("RESISTED", "RESISTIDO") if is_res else "[color=#ffffff]%s (x1.0 DMG)[/color]" % GameData.tr_text("Neutral", "Neutral"))
		move_hints.append("• [b]%s[/b] (%s): %s" % [m.name, TYPE_NAMES_EN.get(m_type, m_type), eff_tag])
	
	if not move_hints.is_empty():
		type_chart_detail_lbl.text = "🎯 [b]%s vs %s (%s):[/b]\n%s" % [
			GameData.tr_text("%s's Moves" % active_p.name, "Ataques de %s" % active_p.name),
			active_e.name, TYPE_NAMES_EN.get(e_type, e_type), "\n".join(move_hints)
		]
