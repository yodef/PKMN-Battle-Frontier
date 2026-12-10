extends Control

const AssembledCardScript = preload("res://scripts/assembled_card.gd")

# --- REFERENCIAS DE BOTONES DEL MENÚ ---
@onready var trainer_status_badge: Label = find_child("TrainerStatusBadge", true, false)
@onready var btn_campaign: Button = find_child("BtnCampaign", true, false)
@onready var btn_quick_battle: Button = find_child("BtnQuickBattle", true, false)
@onready var btn_online_multiplayer: Button = find_child("BtnOnlineMultiplayer", true, false)
@onready var btn_collection: Button = find_child("BtnCollection", true, false)
@onready var btn_shop: Button = find_child("BtnShop", true, false)
@onready var btn_profile: Button = find_child("BtnProfile", true, false)
@onready var btn_settings: Button = find_child("BtnSettings", true, false)
@onready var btn_exit: Button = find_child("BtnExit", true, false)

# --- REFERENCIAS DE AVATARES ---
@onready var btn_current_avatar: Button = find_child("BtnCurrentAvatar", true, false)
@onready var btn_change_avatar: Button = find_child("BtnChangeAvatar", true, false)
@onready var profile_avatar_preview: TextureRect = find_child("ProfileAvatarPreview", true, false)
@onready var profile_avatar_name: Label = find_child("ProfileAvatarName", true, false)
@onready var btn_profile_change_avatar: Button = find_child("BtnProfileChangeAvatar", true, false)
@onready var avatar_modal: Control = find_child("AvatarModal", true, false)
@onready var avatar_grid: GridContainer = find_child("AvatarGrid", true, false)
@onready var btn_close_avatar_modal: Button = find_child("BtnCloseAvatarModal", true, false)

# --- MODAL SELECCIÓN DE EQUIPO (COMBATE LIBRE Y CAMPAÑA) ---
@onready var team_select_modal: Control = $TeamSelectModal
@onready var team_select_title: Label = $TeamSelectModal/Box/Title
@onready var team_select_subtitle: Label = $TeamSelectModal/Box/Subtitle
@onready var team_select_tabs: HBoxContainer = $TeamSelectModal/Box/TabsContainer
@onready var btn_tab_player: Button = $TeamSelectModal/Box/TabsContainer/BtnTabPlayer
@onready var btn_tab_enemy: Button = $TeamSelectModal/Box/TabsContainer/BtnTabEnemy
@onready var btn_random_enemy: Button = $TeamSelectModal/Box/TabsContainer/BtnRandomEnemy
@onready var slot1_lbl: Label = $TeamSelectModal/Box/SlotsContainer/Slot1/Label
@onready var slot2_lbl: Label = $TeamSelectModal/Box/SlotsContainer/Slot2/Label
@onready var slot3_lbl: Label = $TeamSelectModal/Box/SlotsContainer/Slot3/Label
@onready var btn_team_sort_id: Button = $TeamSelectModal/Box/SortBar/BtnSortId
@onready var btn_team_sort_dex: Button = $TeamSelectModal/Box/SortBar/BtnSortDex
@onready var btn_team_sort_alpha: Button = $TeamSelectModal/Box/SortBar/BtnSortAlpha
@onready var btn_team_sort_rarity: Button = $TeamSelectModal/Box/SortBar/BtnSortRarity
@onready var btn_team_sort_evo: Button = $TeamSelectModal/Box/SortBar/BtnSortEvo
@onready var team_grid_cards: Container = $TeamSelectModal/Box/ScrollContainer/GridMargin/GridCards
@onready var btn_start_battle: Button = $TeamSelectModal/Box/Actions/BtnStartBattle
@onready var btn_clear_team: Button = $TeamSelectModal/Box/Actions/TeamActionsRow/BtnClearTeam
@onready var btn_close_team_select: Button = $TeamSelectModal/Box/Actions/TeamActionsRow/BtnCloseTeamSelect

# --- MODAL CAMPAIGN HUB (TUTORIAL, AVENTURA & POKÉMON STADIUM) ---
@onready var campaign_hub_modal: Control = $CampaignHubModal
@onready var tutorial_status_lbl: Label = $CampaignHubModal/Box/ModesScroll/ModesVBox/CardTutorial/Margin/TutorialVBox/TutorialStatus
@onready var btn_hub_tutorial: Button = $CampaignHubModal/Box/ModesScroll/ModesVBox/CardTutorial/Margin/TutorialVBox/BtnHubTutorial
@onready var adv_status_lbl: Label = $CampaignHubModal/Box/ModesScroll/ModesVBox/CardAdventure/Margin/AdvVBox/AdvStatus
@onready var btn_hub_adventure: Button = $CampaignHubModal/Box/ModesScroll/ModesVBox/CardAdventure/Margin/AdvVBox/BtnHubAdventure
@onready var tourn_status_lbl: Label = $CampaignHubModal/Box/ModesScroll/ModesVBox/CardTournament/Margin/TournVBox/TournStatus
@onready var btn_hub_tournament: Button = $CampaignHubModal/Box/ModesScroll/ModesVBox/CardTournament/Margin/TournVBox/BtnHubTournament
@onready var btn_stadium_guide: Button = $CampaignHubModal/Box/ModesScroll/ModesVBox/CardTournament/Margin/TournVBox/BtnStadiumGuide
@onready var chaos_status_lbl: Label = $CampaignHubModal/Box/ModesScroll/ModesVBox/CardChaosOdyssey/Margin/ChaosVBox/ChaosStatus
@onready var btn_hub_chaos: Button = $CampaignHubModal/Box/ModesScroll/ModesVBox/CardChaosOdyssey/Margin/ChaosVBox/BtnHubChaos
@onready var btn_chaos_guide: Button = $CampaignHubModal/Box/ModesScroll/ModesVBox/CardChaosOdyssey/Margin/ChaosVBox/BtnChaosGuide
@onready var championship_status_lbl: Label = null
@onready var btn_hub_championship: Button = null
@onready var btn_close_campaign_hub: Button = $CampaignHubModal/Box/BtnCloseCampaignHub

# --- MODAL ADVENTURE REGIONS ---
@onready var adventure_regions_modal: Control = $AdventureRegionsModal
@onready var regions_wallet_badge: Label = $AdventureRegionsModal/Box/RegionsWalletBadge
@onready var kanto_status_lbl: Label = $AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionKanto/Margin/KantoVBox/KantoStatus
@onready var btn_enter_kanto: Button = $AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionKanto/Margin/KantoVBox/BtnEnterKanto
@onready var johto_status_lbl: Label = $AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionJohto/Margin/JohtoVBox/JohtoStatus
@onready var btn_enter_johto: Button = $AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionJohto/Margin/JohtoVBox/BtnEnterJohto
@onready var btn_enter_hoenn: Button = $AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionHoenn/Margin/HoennVBox/BtnEnterHoenn
@onready var btn_enter_sinnoh: Button = $AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionSinnoh/Margin/SinnohVBox/BtnEnterSinnoh
@onready var league_status_lbl: Label = $AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionLeague/Margin/LeagueVBox/LeagueStatus
@onready var btn_enter_league: Button = $AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionLeague/Margin/LeagueVBox/LeagueActionsRow/BtnEnterLeague if has_node("AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionLeague/Margin/LeagueVBox/LeagueActionsRow/BtnEnterLeague") else ($AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionLeague/Margin/LeagueVBox/BtnEnterLeague if has_node("AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionLeague/Margin/LeagueVBox/BtnEnterLeague") else null)
@onready var btn_league_history: Button = $AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionLeague/Margin/LeagueVBox/LeagueActionsRow/BtnLeagueHistory if has_node("AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionLeague/Margin/LeagueVBox/LeagueActionsRow/BtnLeagueHistory") else null
@onready var btn_close_adventure_regions: Button = $AdventureRegionsModal/Box/BtnCloseAdventureRegions

# --- MODAL ADVENTURE EPISODES ---
@onready var adventure_episodes_modal: Control = $AdventureEpisodesModal
@onready var ep1_status_lbl: Label = $AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp1/Margin/Ep1VBox/Ep1Status
@onready var btn_hub_adventure_ep1: Button = $AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp1/Margin/Ep1VBox/BtnHubAdventureEp1
@onready var ep2_status_lbl: Label = $AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp2/Margin/Ep2VBox/Ep2Status
@onready var btn_hub_adventure_ep2: Button = $AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp2/Margin/Ep2VBox/BtnHubAdventureEp2
@onready var ep3_status_lbl: Label = $AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp3/Margin/Ep3VBox/Ep3Status
@onready var btn_hub_adventure_ep3: Button = $AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp3/Margin/Ep3VBox/BtnHubAdventureEp3
@onready var ep4_status_lbl: Label = $AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp4/Margin/Ep4VBox/Ep4Status
@onready var btn_hub_adventure_ep4: Button = $AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp4/Margin/Ep4VBox/BtnHubAdventureEp4
@onready var ep5_status_lbl: Label = $AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp5/Margin/Ep5VBox/Ep5Status
@onready var btn_hub_adventure_ep5: Button = $AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp5/Margin/Ep5VBox/BtnHubAdventureEp5
@onready var ep6_status_lbl: Label = $AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp6/Margin/Ep6VBox/Ep6Status
@onready var btn_hub_adventure_ep6: Button = $AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp6/Margin/Ep6VBox/BtnHubAdventureEp6
@onready var ep7_status_lbl: Label = $AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp7/Margin/Ep7VBox/Ep7Status
@onready var btn_hub_adventure_ep7: Button = $AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp7/Margin/Ep7VBox/BtnHubAdventureEp7
@onready var ep8_status_lbl: Label = $AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp8/Margin/Ep8VBox/Ep8Status
@onready var btn_hub_adventure_ep8: Button = $AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp8/Margin/Ep8VBox/BtnHubAdventureEp8
@onready var btn_close_adventure_episodes: Button = $AdventureEpisodesModal/Box/BtnCloseAdventureEpisodes

var adventure_ep5_routes_modal: Control = null
var ep5_route_cards: Dictionary = {}

var adventure_ep6_routes_modal: Control = null
var ep6_route_cards: Dictionary = {}

var adventure_ep7_routes_modal: Control = null
var ep7_route_cards: Dictionary = {}

var johto_episodes_modal: Control = null
var johto_routes_modal: Control = null
var johto_episode_cards: Dictionary = {}
var johto_lake_of_rage_card: Dictionary = {}
var johto_celestial_flight_card: Dictionary = {}
var johto_routes_cards: Dictionary = {}
var johto_current_routes_ep: int = 106
var johto_routes_title_lbl: Label = null
var johto_routes_subtitle_lbl: Label = null
var johto_routes_scroll_vbox: VBoxContainer = null

# --- MODAL HOENN CAMPAIGN & ROUTES ---
var hoenn_episodes_modal: Control = null
var hoenn_routes_modal: Control = null
var hoenn_episode_cards: Dictionary = {}
var hoenn_primal_call_card: Dictionary = {}
var hoenn_routes_cards: Dictionary = {}
var hoenn_current_routes_ep: int = 204
var hoenn_routes_title_lbl: Label = null
var hoenn_routes_subtitle_lbl: Label = null
var hoenn_routes_scroll_vbox: VBoxContainer = null
var hoenn_episodes_title_lbl: Label = null
var hoenn_episodes_subtitle_lbl: Label = null
var hoenn_episodes_btn_close: Button = null
var hoenn_routes_btn_close: Button = null

# --- MODAL SINNOH CAMPAIGN & ROUTES ---
var sinnoh_episodes_modal: Control = null
var sinnoh_routes_modal: Control = null
var sinnoh_episode_cards: Dictionary = {}
var sinnoh_routes_cards: Dictionary = {}
var sinnoh_current_routes_ep: int = 304
var sinnoh_routes_title_lbl: Label = null
var sinnoh_routes_subtitle_lbl: Label = null
var sinnoh_routes_scroll_vbox: VBoxContainer = null
var sinnoh_episodes_title_lbl: Label = null
var sinnoh_episodes_subtitle_lbl: Label = null
var sinnoh_episodes_btn_close: Button = null
var sinnoh_routes_btn_close: Button = null

# --- MODALES DE ACHIEVEMENTS / LOGROS ---
var achievements_modal: Control = null
var achievements_panel: PanelContainer = null
var achievements_list_vbox: VBoxContainer = null
var achievements_summary_lbl: Label = null
var btn_close_achievements: Button = null

var achievement_notif_modal: Control = null
var achievement_notif_title_lbl: Label = null
var achievement_notif_desc_lbl: Label = null
var achievement_notif_reward_name_lbl: Label = null
var achievement_notif_reward_desc_lbl: Label = null
var achievement_notif_icon_rect: TextureRect = null
var btn_claim_achievement_notif: Button = null
var _current_notif_ach_id: String = ""

var tutorial_confirm_modal: Control = null
var tutorial_confirm_title_lbl: Label = null
var tutorial_confirm_msg_lbl: Control = null
var btn_confirm_tutorial: Button = null
var btn_cancel_tutorial: Button = null

# --- MODAL CAMPAÑA (TORNEO POKÉMON & CAMPAMENTO) ---
const CampaignTrackDiagram = preload("res://scripts/campaign_track_diagram.gd")
var campaign_track_diagram: CampaignTrackDiagram = null

@onready var campaign_modal: Control = $CampaignModal
@onready var campaign_match_lbl: Label = $CampaignModal/Box/StatusCard/StatusRow/MatchLbl
@onready var campaign_gold_lbl: Label = $CampaignModal/Box/StatusCard/StatusRow/GoldLbl
@onready var campaign_team_list: VBoxContainer = $CampaignModal/Box/TeamScroll/TeamList
@onready var campaign_item_icon: TextureRect = $CampaignModal/Box/ShopSection/ShopVBox/PotionRow/ItemIcon
@onready var campaign_item_count_lbl: Label = $CampaignModal/Box/ShopSection/ShopVBox/PotionRow/ShopInfo/ItemCountLbl
@onready var btn_buy_potion: Button = $CampaignModal/Box/ShopSection/ShopVBox/PotionRow/BtnBuyPotion

@onready var campaign_super_potion_icon: TextureRect = $CampaignModal/Box/ShopSection/ShopVBox/SuperPotionRow/SuperPotionIcon
@onready var campaign_super_potion_count_lbl: Label = $CampaignModal/Box/ShopSection/ShopVBox/SuperPotionRow/SuperPotionInfo/SuperPotionCountLbl
@onready var btn_buy_super_potion: Button = $CampaignModal/Box/ShopSection/ShopVBox/SuperPotionRow/BtnBuySuperPotion

@onready var campaign_hyper_potion_icon: TextureRect = $CampaignModal/Box/ShopSection/ShopVBox/HyperPotionRow/HyperPotionIcon
@onready var campaign_hyper_potion_count_lbl: Label = $CampaignModal/Box/ShopSection/ShopVBox/HyperPotionRow/HyperPotionInfo/HyperPotionCountLbl
@onready var btn_buy_hyper_potion: Button = $CampaignModal/Box/ShopSection/ShopVBox/HyperPotionRow/BtnBuyHyperPotion

@onready var campaign_remedy_icon: TextureRect = $CampaignModal/Box/ShopSection/ShopVBox/RemedyRow/RemedyIcon
@onready var campaign_remedy_count_lbl: Label = $CampaignModal/Box/ShopSection/ShopVBox/RemedyRow/RemedyInfo/RemedyCountLbl
@onready var btn_buy_remedy: Button = $CampaignModal/Box/ShopSection/ShopVBox/RemedyRow/BtnBuyRemedy

@onready var campaign_poke_flute_icon: TextureRect = $CampaignModal/Box/ShopSection/ShopVBox.get_node_or_null("PokeFluteRow/PokeFluteIcon") as TextureRect
@onready var campaign_poke_flute_count_lbl: Label = $CampaignModal/Box/ShopSection/ShopVBox.get_node_or_null("PokeFluteRow/PokeFluteInfo/PokeFluteCountLbl") as Label
@onready var btn_buy_poke_flute: Button = $CampaignModal/Box/ShopSection/ShopVBox.get_node_or_null("PokeFluteRow/BtnBuyPokeFlute") as Button

@onready var campaign_ether_icon: TextureRect = $CampaignModal/Box/ShopSection/ShopVBox/EtherRow/EtherIcon
@onready var campaign_ether_count_lbl: Label = $CampaignModal/Box/ShopSection/ShopVBox/EtherRow/EtherInfo/EtherCountLbl
@onready var btn_buy_ether: Button = $CampaignModal/Box/ShopSection/ShopVBox/EtherRow/BtnBuyEther

@onready var campaign_revive_icon: TextureRect = $CampaignModal/Box/ShopSection/ShopVBox/ReviveRow/ReviveIcon
@onready var campaign_revive_count_lbl: Label = $CampaignModal/Box/ShopSection/ShopVBox/ReviveRow/ReviveInfo/ReviveCountLbl
@onready var btn_buy_revive: Button = $CampaignModal/Box/ShopSection/ShopVBox/ReviveRow/BtnBuyRevive
@onready var btn_start_campaign_battle: Button = $CampaignModal/Box/ActionsBox/BtnStartCampaignBattle
@onready var btn_change_campaign_team: Button = $CampaignModal/Box/ActionsBox/NavRow/BtnChangeCampaignTeam
@onready var btn_reset_campaign: Button = $CampaignModal/Box/ActionsBox/BtnResetCampaign
@onready var btn_close_campaign: Button = $CampaignModal/Box/ActionsBox/NavRow/BtnCloseCampaign
@onready var btn_camp_stadium_guide: Button = $CampaignModal/Box/ActionsBox/BtnCampStadiumGuide
@onready var btn_championship_history: Button = $CampaignModal/Box/ActionsBox/NavRow/BtnChampionshipHistory

# --- MODAL CHAMPIONSHIP HISTORY (HALL OF FAME) ---
@onready var championship_history_modal: Control = $ChampionshipHistoryModal
@onready var championship_history_list: VBoxContainer = $ChampionshipHistoryModal/HistoryCard/Margin/HistoryVBox/HistoryScroll/HistoryList
@onready var btn_close_championship_history: Button = $ChampionshipHistoryModal/HistoryCard/Margin/HistoryVBox/BtnCloseChampionshipHistory

# --- MODAL STADIUM GUIDE ---
@onready var stadium_guide_modal: Control = $StadiumGuideModal
@onready var btn_close_stadium_guide: Button = $StadiumGuideModal/Box/BtnCloseStadiumGuide
var _stadium_guide_return_modal: Control = null

# --- CAMP TOOLBAR & MODALS (SHOP, MOCHILA, INSPECTOR) ---
var camp_toolbar: HBoxContainer = null
var btn_camp_shop: Button = null
var btn_camp_bag: Button = null
var camp_shop_modal: Control = null
var camp_shop_gold_lbl: Label = null
var camp_shop_stones_list: VBoxContainer = null
var camp_bag_modal: Control = null
var camp_bag_items_view: VBoxContainer = null
var camp_bag_targets_view: VBoxContainer = null
var camp_bag_targets_container: VBoxContainer = null
var camp_bag_prompt_lbl: Label = null
var camp_bag_selected_item: String = ""
var camp_bag_active_tab: String = "consumables" # "consumables" or "key_items"
var camp_bag_tab_bar: HBoxContainer = null
var btn_camp_tab_consumables: Button = null
var btn_camp_tab_key_items: Button = null
var camp_bag_capacity_lbl: Label = null
var btn_close_camp_bag: Button = null
var camp_pokemon_inspector_modal: Control = null
var camp_evo_selector_modal: Control = null
var camp_evo_modal: Control = null
var camp_evo_title_lbl: Label = null
var camp_evo_sub_lbl: Label = null
var camp_evo_sprite: TextureRect = null
var camp_evo_stats_lbl: Label = null
var btn_camp_evo_continue: Button = null
var current_camp_evo_tween: Tween = null
var _camp_evo_queue: Array[Dictionary] = []
var _is_camp_evo_active: bool = false

# --- MODAL COLECCIÓN (CUADRÍCULA Y DETALLE) ---
@onready var collection_modal: Control = $CollectionModal
@onready var collection_grid_view: VBoxContainer = $CollectionModal/GridView
@onready var collection_detail_view: VBoxContainer = $CollectionModal/DetailView
@onready var collection_stats_lbl: Label = $CollectionModal/GridView/StatsLbl
@onready var btn_col_sort_id: Button = $CollectionModal/GridView/SortBar/BtnSortId
@onready var btn_col_sort_dex: Button = $CollectionModal/GridView/SortBar/BtnSortDex
@onready var btn_col_sort_alpha: Button = $CollectionModal/GridView/SortBar/BtnSortAlpha
@onready var btn_col_sort_rarity: Button = $CollectionModal/GridView/SortBar/BtnSortRarity
@onready var btn_col_sort_owned: Button = $CollectionModal/GridView/SortBar/BtnSortOwned
@onready var grid_cards: GridContainer = $CollectionModal/GridView/GridScroll/GridMargin/GridCards
@onready var col_grid_scroll: ScrollContainer = $CollectionModal/GridView/GridScroll
@onready var btn_close_collection: Button = $CollectionModal/GridView/BtnCloseCollection
@onready var btn_back_to_grid: Button = $CollectionModal/DetailView/TopNav/BtnBackToGrid

@onready var assembled_card: Control = $CollectionModal/DetailView/CardCenter/AssembledCard
@onready var details_box: VBoxContainer = $CollectionModal/DetailView/DetailsScroll/DetailsBox
@onready var locked_notice_panel: PanelContainer = $CollectionModal/DetailView/DetailsScroll/DetailsBox/LockedNoticePanel
@onready var detail_type_icon: TextureRect = $CollectionModal/DetailView/DetailsScroll/DetailsBox/HeaderPanel/HeaderMargin/HeaderVBox/NameRow/DetailTypeIcon
@onready var detail_name: Label = $CollectionModal/DetailView/DetailsScroll/DetailsBox/HeaderPanel/HeaderMargin/HeaderVBox/NameRow/DetailName
@onready var detail_sub: Label = $CollectionModal/DetailView/DetailsScroll/DetailsBox/HeaderPanel/HeaderMargin/HeaderVBox/DetailSub

@onready var stats_panel: PanelContainer = $CollectionModal/DetailView/DetailsScroll/DetailsBox/StatsPanel
@onready var stats_hp: Label = $CollectionModal/DetailView/DetailsScroll/DetailsBox/StatsPanel/StatsMargin/StatsVBox/StatsHp
@onready var stats_spd: Label = $CollectionModal/DetailView/DetailsScroll/DetailsBox/StatsPanel/StatsMargin/StatsVBox/StatsSpd
@onready var stats_energy: Label = $CollectionModal/DetailView/DetailsScroll/DetailsBox/StatsPanel/StatsMargin/StatsVBox/StatsEnergy
@onready var deb_row: HBoxContainer = $CollectionModal/DetailView/DetailsScroll/DetailsBox/StatsPanel/StatsMargin/StatsVBox/DebRow
@onready var deb_icon: TextureRect = $CollectionModal/DetailView/DetailsScroll/DetailsBox/StatsPanel/StatsMargin/StatsVBox/DebRow/DebIcon
@onready var deb_val: Label = $CollectionModal/DetailView/DetailsScroll/DetailsBox/StatsPanel/StatsMargin/StatsVBox/DebRow/DebVal
@onready var res_row: HBoxContainer = $CollectionModal/DetailView/DetailsScroll/DetailsBox/StatsPanel/StatsMargin/StatsVBox/ResRow
@onready var res_icon: TextureRect = $CollectionModal/DetailView/DetailsScroll/DetailsBox/StatsPanel/StatsMargin/StatsVBox/ResRow/ResIcon
@onready var res_val: Label = $CollectionModal/DetailView/DetailsScroll/DetailsBox/StatsPanel/StatsMargin/StatsVBox/ResRow/ResVal

@onready var passive_panel: PanelContainer = $CollectionModal/DetailView/DetailsScroll/DetailsBox/PassivePanel
@onready var passive_title: Label = $CollectionModal/DetailView/DetailsScroll/DetailsBox/PassivePanel/PassiveMargin/PassiveVBox/PassiveTitle
@onready var passive_desc: Label = $CollectionModal/DetailView/DetailsScroll/DetailsBox/PassivePanel/PassiveMargin/PassiveVBox/PassiveDesc

@onready var move1_panel: PanelContainer = $CollectionModal/DetailView/DetailsScroll/DetailsBox/Move1Panel
@onready var m1_type_icon: TextureRect = $CollectionModal/DetailView/DetailsScroll/DetailsBox/Move1Panel/M1Margin/M1VBox/M1TitleRow/M1TypeIcon
@onready var m1_title: Label = $CollectionModal/DetailView/DetailsScroll/DetailsBox/Move1Panel/M1Margin/M1VBox/M1TitleRow/M1Title
@onready var m1_sub: Label = $CollectionModal/DetailView/DetailsScroll/DetailsBox/Move1Panel/M1Margin/M1VBox/M1Sub
@onready var m1_desc: Label = $CollectionModal/DetailView/DetailsScroll/DetailsBox/Move1Panel/M1Margin/M1VBox/M1Desc

@onready var move2_panel: PanelContainer = $CollectionModal/DetailView/DetailsScroll/DetailsBox/Move2Panel
@onready var m2_type_icon: TextureRect = $CollectionModal/DetailView/DetailsScroll/DetailsBox/Move2Panel/M2Margin/M2VBox/M2TitleRow/M2TypeIcon
@onready var m2_title: Label = $CollectionModal/DetailView/DetailsScroll/DetailsBox/Move2Panel/M2Margin/M2VBox/M2TitleRow/M2Title
@onready var m2_sub: Label = $CollectionModal/DetailView/DetailsScroll/DetailsBox/Move2Panel/M2Margin/M2VBox/M2Sub
@onready var m2_boost: Label = $CollectionModal/DetailView/DetailsScroll/DetailsBox/Move2Panel/M2Margin/M2VBox/M2Boost
@onready var m2_desc: Label = $CollectionModal/DetailView/DetailsScroll/DetailsBox/Move2Panel/M2Margin/M2VBox/M2Desc

@onready var btn_prev_card: Button = $CollectionModal/DetailView/CardNav/BtnPrev
@onready var btn_next_card: Button = $CollectionModal/DetailView/CardNav/BtnNext
@onready var collection_page_lbl: Label = $CollectionModal/DetailView/CardNav/PageLbl

# --- MODAL TIENDA ---
@onready var shop_modal: Control = $ShopModal
@onready var shop_box: VBoxContainer = $ShopModal/Box
@onready var shop_diamonds_lbl: Label = $ShopModal/Box/ShopDiamondsLbl
@onready var btn_open_pack: Button = $ShopModal/Box/BtnOpenPack
@onready var shop_feedback_lbl: Label = $ShopModal/Box/ShopFeedbackLbl
@onready var btn_close_shop: Button = $ShopModal/Box/BtnCloseShop
@onready var pack_art_texture: TextureRect = $ShopModal/Box/PackPanel/VBox/PackHeaderRow/PackArtTexture
@onready var rates_grid: GridContainer = $ShopModal/Box/PackPanel/VBox/RatesPanel/RatesVBox/RatesGrid
@onready var showcase_row: HBoxContainer = $ShopModal/Box/PackPanel/VBox/ShowcaseVBox/ShowcaseRow
@onready var showcase_header: Label = $ShopModal/Box/PackPanel/VBox/ShowcaseVBox/ShowcaseHeader

var pack_reveal_box: VBoxContainer = null
var reveal_cards_row: Container = null
var btn_reveal_another: Button = null
const BOOSTER_PACK_COST: int = 10
const SHOWCASE_POKEMON_NAMES: Array[String] = ["Zapdos", "Articuno", "Moltres"]

# --- SHOWOFF DE CARTAS OBTENIDAS EN SOBRES ---
var pack_showoff_box: Control = null
var showoff_card_container: PanelContainer = null
var showoff_count_lbl: Label = null
var showoff_banner_lbl: Label = null
var showoff_status_badge: Label = null
var showoff_thumb: TextureRect = null
var showoff_name_lbl: Label = null
var showoff_type_lbl: Label = null
var showoff_stats_lbl: Label = null
var btn_showoff_skip: Button = null
var btn_showoff_next: Button = null
var showoff_auto_timer: SceneTreeTimer = null
var showoff_timer_token: int = 0
var current_showoff_cards: Array = []
var current_showoff_index: int = 0
var showoff_active_tween: Tween = null
var showoff_hype_pill: PanelContainer = null
var showoff_hype_lbl: Label = null
var showoff_flash_rect: ColorRect = null
var showoff_hype_tween: Tween = null
var _pack_has_epic: bool = false
var _pack_has_legendary: bool = false

# --- SHOP SHOWCASE ROTATION (EPIC & LEGENDARY FOILS ONLY) ---
const SHOWCASE_ROTATION_INTERVAL: float = 6.0
var showcase_timer: Timer = null
var showcase_legendary_queue: Array[int] = []
var showcase_epic_queue: Array[int] = []
var showcase_cycle_count: int = 0
var showcase_is_animating: bool = false

# --- SHOP EXPANSION: TABS, RECYCLE, HIDDEN SHOP ---
const GameLocalizationScript = preload("res://scripts/localization.gd")
var shop_active_tab: String = "PACKS" # "PACKS", "RECYCLE", "HIDDEN"
var hidden_shop_filter: String = "ALL"
var hidden_shop_region: String = "KANTO" # "KANTO", "JOHTO", "HOENN", "SINNOH", "ALL"
var hidden_shop_page: int = 0
const HIDDEN_SHOP_PER_PAGE: int = 50
var hidden_shop_scroll: ScrollContainer = null
var hidden_shop_pagination_bar: PanelContainer = null
var shop_tabs_row: HBoxContainer = null
var btn_shop_tab_packs: Button = null
var btn_shop_tab_recycle: Button = null
var btn_shop_tab_hidden: Button = null
var packs_container: VBoxContainer = null
var packs_catalog_view: VBoxContainer = null
var selected_booster_pack_id: String = "kanto"
var btn_small_cost_pack: Button = null
var pack_detail_art_container: MarginContainer = null
var pack_detail_region_lbl: Label = null
var btn_back_from_detail: Button = null
var recycle_container: VBoxContainer = null
var hidden_shop_container: VBoxContainer = null
var btn_bulk_recycle: Button = null
var recycle_scroll_list: VBoxContainer = null
var recycle_empty_lbl: Label = null
var hidden_shop_grid: GridContainer = null
var hidden_filter_buttons: Dictionary = {}
var hidden_region_buttons: Dictionary = {}
var stat_candies_lbl: Label = null

# --- ONBOARDING TUTORIAL & STARTER SELECTION ---
var starter_select_modal: Control = null
var starter_region_active: String = "Kanto"
var starter_cards_row: VBoxContainer = null
var starter_tab_buttons: Dictionary = {}
var tutorial_prompt_callback: Callable = Callable()
var _pending_tutorial_after_settings: bool = false

# --- MODAL LOGIN (PANTALLA DE ACCESO PREVIA AL LOBBY) ---
@onready var login_modal: Control = find_child("LoginModal", true, false)
@onready var profile_detected_lbl: Label = find_child("ProfileDetectedLbl", true, false)
@onready var btn_login_play: Button = find_child("BtnLoginPlay", true, false)
@onready var btn_login_cloud: Button = find_child("BtnLoginCloud", true, false)
@onready var btn_sign_up_google: Button = find_child("BtnSignUpGoogle", true, false)
@onready var login_feedback_lbl: Label = find_child("LoginFeedbackLbl", true, false)

# --- MODAL PERFIL DEL ENTRENADOR ---
@onready var profile_modal: Control = $ProfileModal
@onready var profile_scroll: ScrollContainer = find_child("ProfileScroll", true, false)
@onready var profile_content: VBoxContainer = find_child("ProfileContent", true, false)
@onready var trainer_name_input: LineEdit = find_child("TrainerNameInput", true, false)
@onready var trainer_email_row: HBoxContainer = find_child("TrainerEmailRow", true, false)
@onready var trainer_email_prompt: Label = find_child("TrainerEmailPrompt", true, false)
@onready var trainer_email_value: Label = find_child("TrainerEmailValue", true, false)
@onready var account_status_lbl: Label = find_child("AccountStatusLbl", true, false)
@onready var btn_link_google: Button = find_child("BtnLinkGoogle", true, false)
@onready var stat_diamonds_lbl: Label = find_child("StatDiamondsLbl", true, false)
@onready var stat_tournaments_lbl: Label = find_child("StatTournamentsLbl", true, false)
@onready var stat_battles_lbl: Label = find_child("StatBattlesLbl", true, false)
@onready var stat_collection_lbl: Label = find_child("StatCollectionLbl", true, false)
@onready var stat_packs_lbl: Label = find_child("StatPacksLbl", true, false)
@onready var stat_gold_lbl: Label = find_child("StatGoldLbl", true, false)
@onready var stat_championships_lbl: Label = find_child("StatChampionshipsLbl", true, false)
@onready var profile_feedback_lbl: Label = find_child("ProfileFeedbackLbl", true, false)
@onready var btn_save_progress: Button = find_child("BtnSaveProgress", true, false)
@onready var btn_logout: Button = find_child("BtnLogout", true, false)
@onready var btn_erase_profile: Button = find_child("BtnEraseProfile", true, false)
@onready var btn_close_profile: Button = find_child("BtnCloseProfile", true, false)

# --- MODAL AJUSTES / CONFIGURACIÓN ---
@onready var settings_modal: Control = $SettingsModal
@onready var language_option: OptionButton = $SettingsModal/SettingsBox/LanguagePanel/LanguageVBox/LanguageRow/LanguageOption
@onready var music_vol_value_lbl: Label = $SettingsModal/SettingsBox/AudioPanel/AudioVBox/MusicVolHeaderRow/MusicVolValueLbl
@onready var music_slider: HSlider = $SettingsModal/SettingsBox/AudioPanel/AudioVBox/MusicSlider
@onready var mute_music_check: CheckBox = $SettingsModal/SettingsBox/AudioPanel/AudioVBox/MuteMusicCheck
@onready var sfx_vol_value_lbl: Label = $SettingsModal/SettingsBox/AudioPanel/AudioVBox/SfxVolHeaderRow/SfxVolValueLbl
@onready var sfx_slider: HSlider = $SettingsModal/SettingsBox/AudioPanel/AudioVBox/SfxSlider
@onready var mute_sfx_check: CheckBox = $SettingsModal/SettingsBox/AudioPanel/AudioVBox/MuteSfxCheck
@onready var info_version_lbl: Label = $SettingsModal/SettingsBox/InfoPanel/InfoVBox/InfoVersionLbl
@onready var btn_check_update: Button = $SettingsModal/SettingsBox/InfoPanel/InfoVBox/BtnCheckUpdate
@onready var update_status_lbl: Label = $SettingsModal/SettingsBox/InfoPanel/InfoVBox/UpdateStatusLbl
@onready var btn_close_settings: Button = $SettingsModal/SettingsBox/BtnCloseSettings

# --- MODAL ACTUALIZACIÓN (UPDATER LEVEL 1) ---
@onready var update_modal: Control = $UpdateModal
@onready var update_title: Label = $UpdateModal/UpdateCard/UpdateVBox/UpdateTitle
@onready var update_subtitle: Label = $UpdateModal/UpdateCard/UpdateVBox/UpdateSubtitle
@onready var update_notes: Label = $UpdateModal/UpdateCard/UpdateVBox/UpdateNotesScroll/UpdateNotes
@onready var btn_update_download: Button = $UpdateModal/UpdateCard/UpdateVBox/BtnUpdateDownload
@onready var btn_update_github: Button = $UpdateModal/UpdateCard/UpdateVBox/UpdateActionsRow/BtnUpdateGitHub
@onready var btn_update_close: Button = $UpdateModal/UpdateCard/UpdateVBox/UpdateActionsRow/BtnUpdateClose
var _latest_release_info: Dictionary = {}
var _target_download_url: String = ""

# --- MODAL CONFIRMACIÓN DE BORRADO DE PERFIL ---
@onready var erase_confirm_modal: Control = $EraseConfirmModal
@onready var btn_cancel_erase: Button = $EraseConfirmModal/EraseCard/EraseVBox/EraseActions/BtnCancelErase
@onready var btn_confirm_erase: Button = $EraseConfirmModal/EraseCard/EraseVBox/EraseActions/BtnConfirmErase

# --- MODAL AVISO AUTENTICACIÓN GOOGLE / NUBE ---
@onready var cloud_notice_modal: Control = $CloudNoticeModal
@onready var cloud_title: Label = $CloudNoticeModal/CloudCard/CloudVBox/CloudTitle
@onready var cloud_desc: Label = $CloudNoticeModal/CloudCard/CloudVBox/CloudDesc
@onready var cloud_email_row: HBoxContainer = $CloudNoticeModal/CloudCard/CloudVBox/CloudEmailRow
@onready var cloud_email_input: LineEdit = $CloudNoticeModal/CloudCard/CloudVBox/CloudEmailRow/CloudEmailInput
@onready var cloud_trainer_row: HBoxContainer = $CloudNoticeModal/CloudCard/CloudVBox/CloudTrainerRow
@onready var cloud_trainer_prompt: Label = $CloudNoticeModal/CloudCard/CloudVBox/CloudTrainerRow/CloudTrainerPrompt
@onready var cloud_trainer_input: LineEdit = $CloudNoticeModal/CloudCard/CloudVBox/CloudTrainerRow/CloudTrainerInput
@onready var cloud_password_row: HBoxContainer = $CloudNoticeModal/CloudCard/CloudVBox/CloudPasswordRow
@onready var cloud_password_prompt: Label = $CloudNoticeModal/CloudCard/CloudVBox/CloudPasswordRow/CloudPasswordPrompt
@onready var cloud_password_input: LineEdit = $CloudNoticeModal/CloudCard/CloudVBox/CloudPasswordRow/CloudPasswordInput
@onready var cloud_feedback_lbl: Label = $CloudNoticeModal/CloudCard/CloudVBox/CloudFeedbackLbl
@onready var btn_cloud_confirm: Button = $CloudNoticeModal/CloudCard/CloudVBox/BtnCloudConfirm
@onready var btn_resend_verification: Button = $CloudNoticeModal/CloudCard/CloudVBox/BtnResendVerification
@onready var btn_launch_browser_auth: Button = $CloudNoticeModal/CloudCard/CloudVBox/BtnLaunchBrowserAuth
@onready var btn_toggle_manual_auth: Button = $CloudNoticeModal/CloudCard/CloudVBox/BtnToggleManualAuth
@onready var btn_close_cloud_notice: Button = $CloudNoticeModal/CloudCard/CloudVBox/BtnCloseCloudNotice
var cloud_action_mode: String = "SIGNUP_GOOGLE"
var is_manual_cloud_mode: bool = false
var _pending_verify_id_token: String = ""
var _pending_verify_email: String = ""
var _pending_verify_alias: String = ""
var _pending_verify_password: String = ""

# --- MODAL BIENVENIDA (REGALO 15 GEMAS) ---
@onready var welcome_modal: Control = $WelcomeModal
@onready var welcome_card: PanelContainer = $WelcomeModal/WelcomeBox/WelcomeCard
@onready var welcome_gift_panel: PanelContainer = $WelcomeModal/WelcomeBox/WelcomeCard/WelcomeMargin/WelcomeVBox/WelcomeGiftPanel
@onready var welcome_title: Label = $WelcomeModal/WelcomeBox/WelcomeCard/WelcomeMargin/WelcomeVBox/WelcomeTitle
@onready var btn_welcome_go_shop: Button = $WelcomeModal/WelcomeBox/WelcomeCard/WelcomeMargin/WelcomeVBox/WelcomeActions/BtnWelcomeGoShop
@onready var btn_welcome_enter_lobby: Button = $WelcomeModal/WelcomeBox/WelcomeCard/WelcomeMargin/WelcomeVBox/WelcomeActions/BtnWelcomeEnterLobby

# --- MODAL SALA ONLINE (COMBATE MULTIJUGADOR EN LÍNEA) ---
@onready var online_lobby_modal: Control = $OnlineLobbyModal
@onready var online_card: PanelContainer = $OnlineLobbyModal/OnlineCenter/OnlineCard
@onready var btn_tab_create_room: Button = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/OnlineModeSelector/BtnTabCreateRoom
@onready var btn_tab_join_room: Button = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/OnlineModeSelector/BtnTabJoinRoom

# Host Panel
@onready var host_panel: VBoxContainer = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/HostPanel
@onready var room_code_box: PanelContainer = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/HostPanel/RoomCodeBox
@onready var room_code_lbl: Label = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/HostPanel/RoomCodeBox/RoomCodeLbl
@onready var host_team_container: HBoxContainer = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/HostPanel/HostTeamSection/HostTeamContainer
@onready var btn_host_change_team: Button = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/HostPanel/HostTeamSection/HostTeamHeader/BtnHostChangeTeam
@onready var host_rival_info_lbl: Label = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/HostPanel/HostRivalSection/HostRivalInfoLbl
@onready var host_rival_team_container: HBoxContainer = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/HostPanel/HostRivalSection/HostRivalTeamContainer
@onready var host_rival_ready_badge: Label = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/HostPanel/HostRivalSection/HostRivalReadyBadge
@onready var btn_host_start_battle: Button = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/HostPanel/BtnHostStartBattle
@onready var host_status_lbl: Label = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/HostPanel/HostStatusLbl

# Join Panel
@onready var join_panel: VBoxContainer = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/JoinPanel
@onready var join_input_section: VBoxContainer = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/JoinPanel/JoinInputSection
@onready var join_code_input: LineEdit = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/JoinPanel/JoinInputSection/JoinCodeInput
@onready var btn_confirm_join: Button = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/JoinPanel/JoinInputSection/BtnConfirmJoin
@onready var guest_lobby_section: VBoxContainer = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/JoinPanel/GuestLobbySection
@onready var guest_room_info_lbl: Label = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/JoinPanel/GuestLobbySection/GuestRoomInfoLbl
@onready var guest_rival_info_lbl: Label = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/JoinPanel/GuestLobbySection/GuestRivalSection/GuestRivalInfoLbl
@onready var guest_rival_team_container: HBoxContainer = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/JoinPanel/GuestLobbySection/GuestRivalSection/GuestRivalTeamContainer
@onready var btn_guest_change_team: Button = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/JoinPanel/GuestLobbySection/GuestTeamHeader/BtnGuestChangeTeam
@onready var guest_team_container: HBoxContainer = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/JoinPanel/GuestLobbySection/GuestTeamContainer
@onready var btn_guest_ready_toggle: Button = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/JoinPanel/GuestLobbySection/BtnGuestReadyToggle
@onready var join_status_lbl: Label = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/JoinPanel/JoinStatusLbl

@onready var btn_close_online_lobby: Button = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/BtnCloseOnlineLobby

# --- MODAL MISIONES Y RECOMPENSAS DIARIAS ---
@onready var btn_daily_missions: Button = find_child("BtnDailyMissions", true, false)
@onready var btn_achievements: Button = find_child("BtnAchievements", true, false)
@onready var daily_modal: Control = $DailyModal
@onready var daily_streak_badge: Label = $DailyModal/DailyBox/DailyHeaderRow/DailyStreakBadge
@onready var calendar_grid: HBoxContainer = $DailyModal/DailyBox/DailyCalendarPanel/DailyCalendarMargin/DailyCalendarVBox/CalendarGrid
@onready var btn_claim_login_reward: Button = $DailyModal/DailyBox/DailyCalendarPanel/DailyCalendarMargin/DailyCalendarVBox/BtnClaimLoginReward
@onready var calendar_status_lbl: Label = $DailyModal/DailyBox/DailyCalendarPanel/DailyCalendarMargin/DailyCalendarVBox/CalendarTitleRow/CalendarStatus
@onready var missions_list_vbox: VBoxContainer = $DailyModal/DailyBox/DailyMissionsPanel/DailyMissionsMargin/DailyMissionsVBox/MissionsListVBox
@onready var btn_claim_chest: Button = $DailyModal/DailyBox/ChestPanel/ChestMargin/ChestHBox/BtnClaimChest
@onready var chest_desc_lbl: Label = $DailyModal/DailyBox/ChestPanel/ChestMargin/ChestHBox/ChestTextVBox/ChestDesc
@onready var btn_close_daily: Button = $DailyModal/DailyBox/BtnCloseDaily

# --- BOTÓN Y MODAL DE AMIGOS (FRIENDS SYSTEM) ---
@onready var btn_friends: Button = find_child("BtnFriends", true, false)
@onready var btn_online_friends: Button = $OnlineLobbyModal/OnlineCenter/OnlineCard/OnlineMargin/OnlineVBox/BtnOnlineFriends
@onready var friends_modal: Control = $FriendsModal
@onready var friends_count_badge: Label = $FriendsModal/FriendsBox/FriendsHeaderRow/FriendsCountBadge
@onready var challenge_banner: PanelContainer = $FriendsModal/FriendsBox/ChallengeBanner
@onready var challenge_title: Label = $FriendsModal/FriendsBox/ChallengeBanner/ChallengeMargin/ChallengeHBox/ChallengeTextVBox/ChallengeTitle
@onready var challenge_desc: Label = $FriendsModal/FriendsBox/ChallengeBanner/ChallengeMargin/ChallengeHBox/ChallengeTextVBox/ChallengeDesc
@onready var btn_accept_challenge: Button = $FriendsModal/FriendsBox/ChallengeBanner/ChallengeMargin/ChallengeHBox/BtnAcceptChallenge
@onready var btn_decline_challenge: Button = $FriendsModal/FriendsBox/ChallengeBanner/ChallengeMargin/ChallengeHBox/BtnDeclineChallenge
@onready var friend_notice_banner: PanelContainer = $FriendsModal/FriendsBox/FriendNoticeBanner
@onready var friend_notice_title: Label = $FriendsModal/FriendsBox/FriendNoticeBanner/FriendNoticeMargin/FriendNoticeHBox/FriendNoticeTextVBox/FriendNoticeTitle
@onready var friend_notice_desc: Label = $FriendsModal/FriendsBox/FriendNoticeBanner/FriendNoticeMargin/FriendNoticeHBox/FriendNoticeTextVBox/FriendNoticeDesc
@onready var btn_add_back_notice: Button = $FriendsModal/FriendsBox/FriendNoticeBanner/FriendNoticeMargin/FriendNoticeHBox/BtnAddBackNotice
@onready var btn_dismiss_notice: Button = $FriendsModal/FriendsBox/FriendNoticeBanner/FriendNoticeMargin/FriendNoticeHBox/BtnDismissNotice
@onready var friend_search_input: LineEdit = $FriendsModal/FriendsBox/SearchCard/SearchMargin/SearchHBox/FriendSearchInput
@onready var btn_search_friend: Button = $FriendsModal/FriendsBox/SearchCard/SearchMargin/SearchHBox/BtnSearchFriend
@onready var btn_clear_search: Button = $FriendsModal/FriendsBox/SearchCard/SearchMargin/SearchHBox/BtnClearSearch
@onready var btn_tab_my_friends: Button = $FriendsModal/FriendsBox/FriendsTabsRow/BtnTabMyFriends
@onready var btn_tab_search_results: Button = $FriendsModal/FriendsBox/FriendsTabsRow/BtnTabSearchResults
@onready var btn_refresh_friends: Button = $FriendsModal/FriendsBox/FriendsTabsRow/BtnRefreshFriends
@onready var friends_content_scroll: ScrollContainer = $FriendsModal/FriendsBox/FriendsContentScroll
@onready var friends_list_vbox: VBoxContainer = $FriendsModal/FriendsBox/FriendsContentScroll/FriendsListVBox
@onready var search_results_scroll: ScrollContainer = $FriendsModal/FriendsBox/SearchResultsScroll
@onready var search_results_vbox: VBoxContainer = $FriendsModal/FriendsBox/SearchResultsScroll/SearchResultsVBox
@onready var friends_feedback_lbl: Label = $FriendsModal/FriendsBox/FriendsFeedbackLbl
@onready var btn_close_friends: Button = $FriendsModal/FriendsBox/BtnCloseFriends

var friends_active_tab: String = "MY_FRIENDS"
var last_search_results: Array = []
var active_direct_challenge: Dictionary = {}
var active_friend_rooms_map: Dictionary = {} # host_email -> room_info
var pending_incoming_friends: Array = []
var dismissed_friend_notices: Dictionary = {}

var qb_selected_mode: String = "AI" # "AI", "PVP"

# --- AUDIO DE FONDO (BGM) ---
@onready var bgm_player: AudioStreamPlayer = $BGMPlayer

# Datos de cartas (se cargan dinámicamente desde el CSV)
var cards_data: Array = [] # Cartas desbloqueadas del jugador
var all_catalog_cards: Array = [] # Todo el catálogo (para Mi Colección y Rival IA)
var current_collection_index: int = 0
var collection_sort_mode: String = "ID" # "ID", "DEX", "NAME"
var current_sorted_collection: Array = []

# Filtros de Colección (Region, Owned, Types, Stages, Rarity, Tier)
var col_filter_region: String = "KANTO" # "KANTO", "JOHTO", "HOENN", "SINNOH", "ALL"
var col_filter_owned: String = "ALL" # "ALL", "OWNED", "MISSING"
var col_filter_type: String = "ALL" # "ALL", "NORMAL", "GRASS", "FIRE", "WATER", "ELECTRIC", "DARK", "PSYCHIC", "FIGHTING", "GROUND"
var col_filter_stage: String = "ALL" # "ALL", "BASIC", "STAGE 1", "STAGE 2"
var col_filter_rarity: String = "ALL" # "ALL", "COMMON", "RARE", "EPIC", "LEGENDARY"
var col_filter_tier: String = "ALL" # "ALL", "S+", "S", "A", "B", "C", "D"
var col_current_page: int = 0
const COL_CARDS_PER_PAGE: int = 50
var col_pagination_bar: PanelContainer = null

var col_region_tabs_row: Container = null
var col_region_buttons: Dictionary = {}
var collection_filter_panel: PanelContainer = null
var opt_col_owned: OptionButton = null
var opt_col_type: OptionButton = null
var opt_col_stage: OptionButton = null
var opt_col_rarity: OptionButton = null
var opt_col_tier: OptionButton = null
var btn_col_reset_filters: Button = null
var btn_col_fav_toggle: Button = null

# Showcase de Favoritos, Medallas y Perfil de Amigos
var profile_showcase_card: PanelContainer = null
var profile_badges_card: PanelContainer = null
var showcase_picker_modal: Control = null
var temp_showcase_selection: Array[int] = []
var friend_profile_modal: Control = null

# Selección de equipos
var team_select_mode: String = "QUICK_BATTLE" # "QUICK_BATTLE" o "CAMPAIGN"
var current_team_tab: String = "PLAYER" # "PLAYER" o "ENEMY"
var team_sort_mode: String = "ID" # "ID", "DEX", "NAME"
var selected_player_ids: Array[int] = []
var selected_player_held_items: Array[String] = ["", "", ""]
var slot_item_btns: Array[Button] = []
var team_slot_views: Array = []

# Online Battle Hub & Online Tourney / Co-op 2v2 UI modals
const CoopCampUIScript = preload("res://scripts/coop_camp_ui.gd")
var online_mode_hub_modal: Control = null
var online_hub_shiny_lbl: Label = null
var online_tourney_modal: Control = null
var online_coop_modal: Control = null
var tourney_title_lbl: Label = null
var tourney_sub_lbl: Label = null
var tourney_body_scroll: ScrollContainer = null
var tourney_body_vbox: VBoxContainer = null
var tourney_status_lbl: Label = null
var tourney_view_mode: String = "ENTRY" # "ENTRY", "QUEUE", "CAMP", "BRACKET"
var tourney_join_code_input: LineEdit = null
var tourney_open_list_box: VBoxContainer = null
var tourney_evo_picker_modal: Control = null
var tourney_pvp_connecting_match_idx: int = -1
var equipping_held_item_slot: int = -1
var camp_equipping_team_idx: int = -1
var selected_enemy_ids: Array[int] = []
var qb_mode_row: HBoxContainer = null
var btn_qb_mode_ai: Button = null
var btn_qb_mode_pvp: Button = null
var current_sorted_team_pool: Array = []
var card_buttons_map: Dictionary = {} # id -> Button (compatibilidad)
var team_card_views_map: Dictionary = {} # id -> Dictionary de vistas del grid

# Pestañas por región + buscador (Selección de equipo y Colección)
const REGION_TAB_IDS: Array = ["KANTO", "JOHTO", "HOENN", "SINNOH", "ALL"]
const REGION_TAB_LABELS: Dictionary = {"KANTO": "Kanto", "JOHTO": "Johto", "HOENN": "Hoenn", "SINNOH": "Sinnoh", "ALL": "All"}
var team_filter_region: String = "ALL"
var team_filter_favorites_only: bool = false
var btn_team_fav_filter: Button = null
var team_search_query: String = ""
var team_filters_box: VBoxContainer = null
var team_region_buttons: Dictionary = {}
var team_search_edit: LineEdit = null
var team_region_pool_cache: Array = [] # pool antes de filtrar región/búsqueda (para contadores)
var col_search_query: String = ""
var col_search_edit: LineEdit = null

func _ready() -> void:
	refresh_cards_data_from_catalog()
	
	# Botones del menú principal
	btn_campaign.pressed.connect(_on_campaign_pressed)
	btn_quick_battle.pressed.connect(_on_quick_battle_pressed)
	if btn_online_multiplayer:
		btn_online_multiplayer.pressed.connect(_open_online_mode_hub)
	btn_collection.pressed.connect(_on_collection_pressed)
	btn_shop.pressed.connect(_on_shop_pressed)
	btn_exit.pressed.connect(_on_exit_pressed)
	
	# Selector de Avatar
	if btn_current_avatar:
		btn_current_avatar.pressed.connect(_open_avatar_modal)
	if btn_change_avatar:
		btn_change_avatar.pressed.connect(_open_avatar_modal)
	if btn_profile_change_avatar:
		btn_profile_change_avatar.pressed.connect(_open_avatar_modal)
	if btn_close_avatar_modal:
		btn_close_avatar_modal.pressed.connect(func(): if avatar_modal: avatar_modal.visible = false)
	_update_avatar_ui()
	
	# Versión dinámica en Lobby y Login
	var footer_lbl = find_child("FooterLabel", true, false) as Label
	var ver_str = GameData.tr_text("Non-profit fan project • %s" % GameData.GAME_VERSION, "Proyecto fan sin fines de lucro • %s" % GameData.GAME_VERSION)
	if footer_lbl:
		footer_lbl.text = ver_str
	if login_feedback_lbl:
		login_feedback_lbl.text = ver_str
		var lf_parent = login_feedback_lbl.get_parent()
		if lf_parent and not lf_parent.has_node("PkmnCopyrightLink"):
			var cp_link := LinkButton.new()
			cp_link.name = "PkmnCopyrightLink"
			cp_link.text = GameData.tr_text(
				"© The Pokémon Company — Legal & Copyright",
				"© The Pokémon Company — Aviso Legal y Copyright"
			)
			cp_link.uri = "https://www.pokemon.com/us/legal/copyright"
			cp_link.underline = LinkButton.UNDERLINE_MODE_ALWAYS
			cp_link.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			cp_link.add_theme_font_size_override("font_size", 11)
			cp_link.add_theme_color_override("font_color", Color("#60A5FA"))
			cp_link.add_theme_color_override("font_hover_color", Color("#93C5FD"))
			cp_link.add_theme_color_override("font_pressed_color", Color("#38BDF8"))
			lf_parent.add_child(cp_link)
			lf_parent.move_child(cp_link, login_feedback_lbl.get_index() + 1)
	
	# Modal Selección de Equipo
	btn_tab_player.pressed.connect(_on_tab_player_pressed)
	btn_tab_enemy.pressed.connect(_on_tab_enemy_pressed)
	btn_random_enemy.pressed.connect(_randomize_enemy_team)
	btn_start_battle.pressed.connect(_on_start_battle_pressed)
	if btn_clear_team:
		btn_clear_team.pressed.connect(_on_clear_team_pressed)
	btn_close_team_select.pressed.connect(_on_close_team_select_pressed)
	btn_team_sort_id.pressed.connect(func(): _on_team_sort_pressed("ID"))
	btn_team_sort_dex.pressed.connect(func(): _on_team_sort_pressed("DEX"))
	btn_team_sort_alpha.pressed.connect(func(): _on_team_sort_pressed("NAME"))
	btn_team_sort_rarity.pressed.connect(func(): _on_team_sort_pressed("RARITY"))
	btn_team_sort_evo.pressed.connect(func(): _on_team_sort_pressed("EVO"))
	update_team_sort_buttons_ui()
	_setup_team_select_filters()
	_setup_camp_pokemon_inspector_modal()
	
	# Modal Campaign Hub
	btn_hub_tutorial.pressed.connect(_on_hub_tutorial_pressed)
	btn_hub_adventure.pressed.connect(_on_hub_adventure_pressed)
	btn_hub_tournament.pressed.connect(_on_select_tournament_pressed)
	if btn_hub_chaos:
		btn_hub_chaos.pressed.connect(_on_select_chaos_pressed)
	if btn_hub_championship:
		btn_hub_championship.pressed.connect(_on_select_championship_pressed)
	if btn_championship_history:
		btn_championship_history.pressed.connect(_on_btn_championship_history_pressed)
	if btn_close_championship_history:
		btn_close_championship_history.pressed.connect(func():
			championship_history_modal.visible = false
		)
	btn_close_campaign_hub.pressed.connect(func():
		campaign_hub_modal.visible = false
		_update_lobby_header_badge()
	)
	
	# Modal Adventure Regions
	if btn_enter_kanto:
		btn_enter_kanto.pressed.connect(func():
			if GameData.is_drag_scrolling():
				return
			GameData.adventure_selected_region = "KANTO"
			adventure_regions_modal.visible = false
			update_adventure_episodes_ui()
			adventure_episodes_modal.visible = true
		)
	if btn_enter_johto:
		btn_enter_johto.pressed.connect(func():
			if GameData.is_drag_scrolling():
				return
			if not GameData.is_tutorial_completed():
				_show_tutorial_prompt_for_locked_episode()
				return
			GameData.adventure_selected_region = "JOHTO"
			adventure_regions_modal.visible = false
			_open_johto_episodes_modal()
		)
	if btn_enter_hoenn:
		btn_enter_hoenn.pressed.connect(func():
			if GameData.is_drag_scrolling():
				return
			if not GameData.is_tutorial_completed():
				_show_tutorial_prompt_for_locked_episode()
				return
			GameData.adventure_selected_region = "HOENN"
			adventure_regions_modal.visible = false
			_open_hoenn_episodes_modal()
		)
	if btn_enter_sinnoh:
		btn_enter_sinnoh.pressed.connect(func():
			if GameData.is_drag_scrolling():
				return
			if not GameData.is_tutorial_completed():
				_show_tutorial_prompt_for_locked_episode()
				return
			GameData.adventure_selected_region = "SINNOH"
			adventure_regions_modal.visible = false
			_open_sinnoh_episodes_modal()
		)
	if btn_enter_league:
		btn_enter_league.pressed.connect(_on_select_championship_pressed)
	if btn_league_history:
		btn_league_history.pressed.connect(_on_btn_championship_history_pressed)
	if btn_close_adventure_regions:
		btn_close_adventure_regions.pressed.connect(func():
			adventure_regions_modal.visible = false
			update_campaign_hub_ui()
			campaign_hub_modal.visible = true
		)

	# Modal Adventure Episodes
	btn_hub_adventure_ep1.pressed.connect(_on_select_adventure_ep1_pressed)
	btn_hub_adventure_ep2.pressed.connect(_on_select_adventure_ep2_pressed)
	btn_hub_adventure_ep3.pressed.connect(_on_select_adventure_ep3_pressed)
	btn_hub_adventure_ep4.pressed.connect(_on_select_adventure_ep4_pressed)
	btn_hub_adventure_ep5.pressed.connect(_on_select_adventure_ep5_pressed)
	btn_hub_adventure_ep6.pressed.connect(_on_select_adventure_ep6_pressed)
	btn_hub_adventure_ep7.pressed.connect(_on_select_adventure_ep7_pressed)
	if btn_hub_adventure_ep8:
		btn_hub_adventure_ep8.pressed.connect(_on_select_adventure_ep8_pressed)
	btn_close_adventure_episodes.pressed.connect(func():
		adventure_episodes_modal.visible = false
		update_adventure_regions_ui()
		adventure_regions_modal.visible = true
	)

	# Modal Stadium & Chaos Encounters Guide
	btn_stadium_guide.pressed.connect(func():
		_open_guide_modal("STADIUM", campaign_hub_modal)
	)
	if btn_chaos_guide:
		btn_chaos_guide.pressed.connect(func():
			_open_guide_modal("CHAOS", campaign_hub_modal)
		)
	btn_camp_stadium_guide.pressed.connect(func():
		var m = "CHAOS" if GameData.campaign_submode == "CHAOS" else "STADIUM"
		_open_guide_modal(m, campaign_modal)
	)
	btn_close_stadium_guide.pressed.connect(func():
		stadium_guide_modal.visible = false
		if _stadium_guide_return_modal:
			_stadium_guide_return_modal.visible = true
			_stadium_guide_return_modal = null
	)

	for card_path in [
		"CampaignHubModal/Box/ModesScroll/ModesVBox/CardTutorial",
		"CampaignHubModal/Box/ModesScroll/ModesVBox/CardAdventure",
		"CampaignHubModal/Box/ModesScroll/ModesVBox/CardTournament",
		"CampaignHubModal/Box/ModesScroll/ModesVBox/CardLootRates",
		"AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp1",
		"AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp2",
		"AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp3",
		"AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp4",
		"AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp5",
		"AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp6",
		"AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp7",
		"AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp8",
		"AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionKanto",
		"AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionJohto",
		"AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionHoenn",
		"AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionSinnoh",
		"AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionLeague",
		"StadiumGuideModal/Box/GuideScroll/GuideVBox/Phase1Card",
		"StadiumGuideModal/Box/GuideScroll/GuideVBox/Phase2Card",
		"StadiumGuideModal/Box/GuideScroll/GuideVBox/Phase3Card",
		"StadiumGuideModal/Box/GuideScroll/GuideVBox/RulesCard"
	]:
		var card_node = get_node_or_null(card_path)
		if card_node:
			var csb = StyleBoxFlat.new()
			csb.bg_color = Color(0.08, 0.12, 0.18, 0.95)
			csb.border_color = Color(0.24, 0.35, 0.48, 0.75)
			csb.set_border_width_all(1)
			csb.set_corner_radius_all(8)
			card_node.add_theme_stylebox_override("panel", csb)

	# Modal Campaña / Torneo
	btn_buy_potion.pressed.connect(_on_buy_potion_pressed)
	btn_buy_super_potion.pressed.connect(_on_buy_super_potion_pressed)
	btn_buy_hyper_potion.pressed.connect(_on_buy_hyper_potion_pressed)
	btn_buy_remedy.pressed.connect(_on_buy_remedy_pressed)
	if btn_buy_poke_flute:
		btn_buy_poke_flute.pressed.connect(_on_buy_poke_flute_pressed)
	btn_buy_ether.pressed.connect(_on_buy_ether_pressed)
	btn_buy_revive.pressed.connect(_on_buy_revive_pressed)
	btn_start_campaign_battle.pressed.connect(_on_start_campaign_battle_pressed)
	btn_change_campaign_team.pressed.connect(open_team_select_for_campaign)
	btn_reset_campaign.pressed.connect(_on_reset_campaign_pressed)
	btn_close_campaign.pressed.connect(func():
		if GameData.campaign_submode == "ADVENTURE":
			# Los episodios de campaña no se pueden abandonar manteniendo progreso:
			# Si sales, se reinicia el progreso del episodio conservando los recursos G y Diamonds
			GameData.reset_adventure_episode(GameData.adventure_current_episode)
			GameData.is_campaign_mode = false
			GameData.save_profile()
		campaign_modal.visible = false
		if camp_shop_modal: camp_shop_modal.visible = false
		if camp_bag_modal: camp_bag_modal.visible = false
		if camp_pokemon_inspector_modal: camp_pokemon_inspector_modal.visible = false
		if camp_evo_modal: camp_evo_modal.visible = false
		if GameData.campaign_submode == "LAKE_OF_RAGE":
			GameData.campaign_submode = "ADVENTURE"
			GameData.is_campaign_mode = false
			_open_johto_episodes_modal()
		elif GameData.campaign_submode == "PSYCHIC_DUEL":
			GameData.campaign_submode = "ADVENTURE"
			GameData.is_campaign_mode = false
			GameData.reset_psychic_duel_run()
			update_adventure_episodes_ui()
			adventure_episodes_modal.visible = true
		elif GameData.campaign_submode == "CELESTIAL_FLIGHT":
			GameData.campaign_submode = "ADVENTURE"
			GameData.is_campaign_mode = false
			GameData.reset_celestial_flight_run()
			_open_johto_episodes_modal()
		elif GameData.campaign_submode == "PRIMAL_CALL":
			GameData.campaign_submode = "ADVENTURE"
			GameData.is_campaign_mode = false
			GameData.reset_primal_call_run()
			_open_hoenn_episodes_modal()
		elif GameData.campaign_submode == "CHAMPIONSHIP":
			GameData.is_campaign_mode = false
			update_adventure_regions_ui()
			adventure_regions_modal.visible = true
		elif GameData.campaign_submode == "ADVENTURE":
			if GameData.adventure_selected_region == "JOHTO":
				_open_johto_episodes_modal()
			elif GameData.adventure_selected_region == "HOENN":
				_open_hoenn_episodes_modal()
			elif GameData.adventure_selected_region == "SINNOH":
				_open_sinnoh_episodes_modal()
			else:
				update_adventure_episodes_ui()
				adventure_episodes_modal.visible = true
		else:
			update_campaign_hub_ui()
			campaign_hub_modal.visible = true
		_update_lobby_header_badge()
	)
	
	campaign_item_icon.texture = GameData.get_item_texture("potion")
	campaign_super_potion_icon.texture = GameData.get_item_texture("super_potion")
	campaign_hyper_potion_icon.texture = GameData.get_item_texture("hyper_potion")
	campaign_remedy_icon.texture = GameData.get_item_texture("remedy")
	if campaign_poke_flute_icon:
		campaign_poke_flute_icon.texture = GameData.get_item_texture("poke_flute")
	campaign_ether_icon.texture = GameData.get_item_texture("ether")
	campaign_revive_icon.texture = GameData.get_item_texture("revive")
	
	# Modal Colección
	btn_close_collection.pressed.connect(func():
		collection_modal.visible = false
		_update_lobby_header_badge()
	)
	btn_back_to_grid.pressed.connect(_on_back_to_grid_pressed)
	btn_prev_card.pressed.connect(_on_prev_card_pressed)
	btn_next_card.pressed.connect(_on_next_card_pressed)
	btn_col_sort_id.pressed.connect(func(): _on_col_sort_pressed("ID"))
	btn_col_sort_dex.pressed.connect(func(): _on_col_sort_pressed("DEX"))
	btn_col_sort_alpha.pressed.connect(func(): _on_col_sort_pressed("NAME"))
	btn_col_sort_rarity.pressed.connect(func(): _on_col_sort_pressed("RARITY"))
	btn_col_sort_owned.pressed.connect(func(): _on_col_sort_pressed("OWNED"))
	update_collection_sort_buttons_ui()
	_setup_collection_filters()
	_update_collection_detail_view_layout()
	if not get_viewport().size_changed.is_connected(_update_collection_detail_view_layout):
		get_viewport().size_changed.connect(_update_collection_detail_view_layout)
	
	# Modal Tienda (Sobre de Prueba)
	_setup_showcase_timer()
	btn_close_shop.pressed.connect(func():
		if not GameData.tutorial_completed and (GameData.tutorial_step == 1 or GameData.tutorial_step == 2):
			if shop_feedback_lbl:
				shop_feedback_lbl.text = GameData.tr_text("⚠️ You must open your first pack to continue the tutorial!", "⚠️ ¡Debes abrir tu primer sobre para continuar el tutorial!")
				shop_feedback_lbl.visible = true
			return
		_stop_showcase_timer()
		shop_modal.visible = false
		_update_lobby_header_badge()
	)
	btn_open_pack.disabled = false
	btn_open_pack.pressed.connect(_on_open_pack_pressed)
	
	# Botones de Perfil y Ajustes en Lobby
	btn_profile.pressed.connect(_on_profile_pressed)
	btn_settings.pressed.connect(_on_settings_pressed)
	btn_daily_missions.pressed.connect(_on_daily_missions_pressed)
	if btn_achievements:
		btn_achievements.pressed.connect(_open_achievements_modal)
	
	# Modal Misiones Diarias
	btn_close_daily.pressed.connect(func(): daily_modal.visible = false)
	btn_claim_login_reward.pressed.connect(_on_claim_login_reward_pressed)
	btn_claim_chest.pressed.connect(_on_claim_chest_pressed)
	GameData.daily_rewards_changed.connect(_update_daily_ui)
	
	# Modal Perfil
	btn_save_progress.pressed.connect(_on_save_progress_pressed)
	btn_logout.pressed.connect(_on_logout_pressed)
	if btn_erase_profile:
		btn_erase_profile.pressed.connect(_on_erase_profile_prompt_pressed)
		_apply_retro_button_style(btn_erase_profile, Color(0.40, 0.12, 0.12), Color(0.85, 0.25, 0.25), false)
	btn_close_profile.pressed.connect(func(): profile_modal.visible = false)
	trainer_name_input.text_submitted.connect(func(_t): _on_save_progress_pressed())
	if btn_link_google:
		btn_link_google.pressed.connect(func():
			profile_modal.visible = false
			_on_sign_up_google_pressed()
		)
	
	# Modal Ajustes
	btn_close_settings.pressed.connect(_on_close_settings_pressed)
	if language_option:
		language_option.item_selected.connect(_on_language_option_selected)
	if not GameData.language_changed.is_connected(_on_language_changed):
		GameData.language_changed.connect(_on_language_changed)
	music_slider.value_changed.connect(_on_music_slider_changed)
	mute_music_check.toggled.connect(_on_mute_music_toggled)
	sfx_slider.value_changed.connect(_on_sfx_slider_changed)
	mute_sfx_check.toggled.connect(_on_mute_sfx_toggled)
	if btn_check_update:
		btn_check_update.pressed.connect(_on_check_update_pressed)
	if btn_update_download:
		btn_update_download.pressed.connect(_on_update_download_pressed)
	if btn_update_github:
		btn_update_github.pressed.connect(_on_update_github_pressed)
	if btn_update_close:
		btn_update_close.pressed.connect(_on_update_close_pressed)
	
	# Modal Confirmar Borrado de Perfil
	btn_cancel_erase.pressed.connect(func(): erase_confirm_modal.visible = false)
	btn_confirm_erase.pressed.connect(_on_confirm_erase_pressed)
	
	# Modal Login & Google Sign-Up
	btn_login_play.pressed.connect(_on_login_play_pressed)
	btn_login_cloud.pressed.connect(_on_login_cloud_pressed)
	btn_sign_up_google.pressed.connect(_on_sign_up_google_pressed)
	btn_cloud_confirm.pressed.connect(_on_cloud_confirm_pressed)
	if btn_resend_verification:
		btn_resend_verification.pressed.connect(_on_resend_verification_pressed)
	if btn_launch_browser_auth:
		btn_launch_browser_auth.pressed.connect(_launch_google_browser_oauth)
	if btn_toggle_manual_auth:
		btn_toggle_manual_auth.pressed.connect(_toggle_manual_cloud_mode)
	btn_close_cloud_notice.pressed.connect(func():
		CloudSync.stop_google_oauth_server()
		cloud_notice_modal.visible = false
	)
	cloud_trainer_input.text_submitted.connect(func(_t): _on_cloud_confirm_pressed())
	if cloud_password_input:
		cloud_password_input.text_submitted.connect(func(_t): _on_cloud_confirm_pressed())
	if cloud_email_input:
		cloud_email_input.text_submitted.connect(func(_t): _on_cloud_confirm_pressed())
		cloud_email_input.gui_input.connect(func(event: InputEvent):
			if (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed):
				if OS.has_feature("web") and ClassDB.class_exists("JavaScriptBridge"):
					var is_mobile_web = bool(JavaScriptBridge.eval("/Mobi|Android|iPhone|iPad/i.test(navigator.userAgent)"))
					if is_mobile_web:
						_prompt_web_input_if_needed(cloud_email_input, "Enter your Google email or alias:")
		)
	if cloud_trainer_input:
		cloud_trainer_input.gui_input.connect(func(event: InputEvent):
			if (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed):
				if OS.has_feature("web") and ClassDB.class_exists("JavaScriptBridge"):
					var is_mobile_web = bool(JavaScriptBridge.eval("/Mobi|Android|iPhone|iPad/i.test(navigator.userAgent)"))
					if is_mobile_web:
						_prompt_web_input_if_needed(cloud_trainer_input, "Enter your Trainer Alias:")
		)
	
	# Botón ✏️ de ayuda para escribir en móvil
	if cloud_email_row and not cloud_email_row.has_node("BtnPromptEmail"):
		var b_pe = Button.new()
		b_pe.name = "BtnPromptEmail"
		b_pe.text = "✏️"
		b_pe.tooltip_text = "Type email or alias"
		b_pe.custom_minimum_size = Vector2(34, 0)
		b_pe.pressed.connect(func():
			_prompt_web_input_if_needed(cloud_email_input, "Enter your Google email or alias:")
		)
		cloud_email_row.add_child(b_pe)
		
	if cloud_trainer_row and not cloud_trainer_row.has_node("BtnPromptTrainer"):
		var b_pt = Button.new()
		b_pt.name = "BtnPromptTrainer"
		b_pt.text = "✏️"
		b_pt.tooltip_text = "Type alias"
		b_pt.custom_minimum_size = Vector2(34, 0)
		b_pt.pressed.connect(func():
			_prompt_web_input_if_needed(cloud_trainer_input, "Enter your Trainer Alias:")
		)
		cloud_trainer_row.add_child(b_pt)

	if not CloudSync.google_oauth_completed.is_connected(_on_google_oauth_completed):
		CloudSync.google_oauth_completed.connect(_on_google_oauth_completed)
	
	# Modal Bienvenida (Regalo de Bienvenida)
	btn_welcome_go_shop.pressed.connect(_on_welcome_go_shop_pressed)
	btn_welcome_enter_lobby.pressed.connect(func():
		GameData.claim_welcome_gift()
		welcome_modal.visible = false
	)
	if welcome_card:
		var wc_sb = StyleBoxFlat.new()
		wc_sb.bg_color = Color("#111722")
		wc_sb.border_color = Color("#FFD700")
		wc_sb.set_border_width_all(2)
		wc_sb.set_corner_radius_all(12)
		welcome_card.add_theme_stylebox_override("panel", wc_sb)
	if welcome_gift_panel:
		var gp_sb = StyleBoxFlat.new()
		gp_sb.bg_color = Color("#182338")
		gp_sb.border_color = Color("#29B6F6")
		gp_sb.set_border_width_all(1)
		gp_sb.set_corner_radius_all(8)
		welcome_gift_panel.add_theme_stylebox_override("panel", gp_sb)
	welcome_modal.visible = false
	
	# Modal Sala Online
	btn_tab_create_room.pressed.connect(_show_online_host_tab)
	btn_tab_join_room.pressed.connect(_show_online_join_tab)
	btn_confirm_join.pressed.connect(_on_confirm_join_pressed)
	btn_close_online_lobby.pressed.connect(_on_close_online_lobby_pressed)
	if btn_host_change_team:
		btn_host_change_team.pressed.connect(_on_lobby_change_team_pressed)
	if btn_guest_change_team:
		btn_guest_change_team.pressed.connect(_on_lobby_change_team_pressed)
	if btn_guest_ready_toggle:
		btn_guest_ready_toggle.pressed.connect(_on_guest_ready_toggle_pressed)
	if btn_host_start_battle:
		btn_host_start_battle.pressed.connect(_on_host_start_battle_pressed)
		
	if not OnlineManager.guest_connected.is_connected(_on_online_guest_connected):
		OnlineManager.guest_connected.connect(_on_online_guest_connected)
	if not OnlineManager.guest_ready_changed.is_connected(_on_online_guest_ready_changed):
		OnlineManager.guest_ready_changed.connect(_on_online_guest_ready_changed)
	if not OnlineManager.opponent_team_updated.is_connected(_on_online_opponent_team_updated):
		OnlineManager.opponent_team_updated.connect(_on_online_opponent_team_updated)
	if not OnlineManager.match_ready_to_start.is_connected(_on_online_match_ready):
		OnlineManager.match_ready_to_start.connect(_on_online_match_ready)
	if not OnlineManager.opponent_left_or_surrendered.is_connected(_on_online_lobby_opponent_left):
		OnlineManager.opponent_left_or_surrendered.connect(_on_online_lobby_opponent_left)
	if not OnlineManager.guest_disconnected_from_lobby.is_connected(_on_online_lobby_guest_disconnected):
		OnlineManager.guest_disconnected_from_lobby.connect(_on_online_lobby_guest_disconnected)
	if not OnlineManager.rematch_room_ready.is_connected(_on_online_rematch_room_ready):
		OnlineManager.rematch_room_ready.connect(_on_online_rematch_room_ready)
	if not OnlineManager.tourney_state_updated.is_connected(_on_tourney_state_updated):
		OnlineManager.tourney_state_updated.connect(_on_tourney_state_updated)
	if not OnlineManager.tourney_error.is_connected(_on_tourney_error):
		OnlineManager.tourney_error.connect(_on_tourney_error)
	if not OnlineManager.tourney_match_launch_ready.is_connected(_on_tourney_match_launch_ready):
		OnlineManager.tourney_match_launch_ready.connect(_on_tourney_match_launch_ready)
	join_code_input.text_submitted.connect(func(_t): _on_confirm_join_pressed())
	join_code_input.gui_input.connect(func(event: InputEvent):
		if (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed):
			if OS.has_feature("web") and ClassDB.class_exists("JavaScriptBridge"):
				var is_mobile_web = bool(JavaScriptBridge.eval("/Mobi|Android|iPhone|iPad/i.test(navigator.userAgent)"))
				if is_mobile_web:
					_prompt_web_input_if_needed(join_code_input, "Enter the 4-character room code:")
	)
	var j_parent = join_code_input.get_parent()
	if j_parent and not j_parent.has_node("BtnPromptJoinCode"):
		var b_pjc = Button.new()
		b_pjc.name = "BtnPromptJoinCode"
		b_pjc.text = "✏️ Type Room Code"
		b_pjc.custom_minimum_size = Vector2(0, 32)
		b_pjc.add_theme_font_size_override("font_size", 11)
		_apply_retro_button_style(b_pjc, Color(0.2, 0.45, 0.65), Color(0.3, 0.6, 0.85), false)
		b_pjc.pressed.connect(func():
			_prompt_web_input_if_needed(join_code_input, "Enter the 4-character room code:")
		)
		j_parent.add_child(b_pjc)
		j_parent.move_child(b_pjc, join_code_input.get_index() + 1)
	if not OnlineManager.match_ready_to_start.is_connected(_on_online_match_ready):
		OnlineManager.match_ready_to_start.connect(_on_online_match_ready)
	if not OnlineManager.opponent_left_or_surrendered.is_connected(_on_online_lobby_opponent_left):
		OnlineManager.opponent_left_or_surrendered.connect(_on_online_lobby_opponent_left)
	if not OnlineManager.guest_disconnected_from_lobby.is_connected(_on_online_lobby_guest_disconnected):
		OnlineManager.guest_disconnected_from_lobby.connect(_on_online_lobby_guest_disconnected)
	if not OnlineManager.rematch_room_ready.is_connected(_on_online_rematch_room_ready):
		OnlineManager.rematch_room_ready.connect(_on_online_rematch_room_ready)
	if not OnlineManager.tourney_state_updated.is_connected(_on_tourney_state_updated):
		OnlineManager.tourney_state_updated.connect(_on_tourney_state_updated)
	if not OnlineManager.tourney_error.is_connected(_on_tourney_error):
		OnlineManager.tourney_error.connect(_on_tourney_error)
	if not OnlineManager.tourney_match_launch_ready.is_connected(_on_tourney_match_launch_ready):
		OnlineManager.tourney_match_launch_ready.connect(_on_tourney_match_launch_ready)
	if not GameData.ui_frame_changed.is_connected(_on_ui_frame_changed):
		GameData.ui_frame_changed.connect(_on_ui_frame_changed)
	_setup_settings_gba_frame_picker()
	_setup_notification_system()
	online_lobby_modal.visible = false
	
	# Modal Amigos (Friends System)
	btn_friends.pressed.connect(_open_friends_modal)
	if btn_online_friends:
		btn_online_friends.pressed.connect(_open_friends_modal)
	btn_close_friends.pressed.connect(func():
		friends_modal.visible = false
		_refresh_notifications_from_local_state(false)
	)
	btn_search_friend.pressed.connect(_on_search_friend_pressed)
	btn_clear_search.pressed.connect(_on_clear_search_pressed)
	friend_search_input.text_submitted.connect(func(_t): _on_search_friend_pressed())
	friend_search_input.gui_input.connect(func(event: InputEvent):
		if (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed):
			if OS.has_feature("web") and ClassDB.class_exists("JavaScriptBridge"):
				var is_mobile_web = bool(JavaScriptBridge.eval("/Mobi|Android|iPhone|iPad/i.test(navigator.userAgent)"))
				if is_mobile_web:
					_prompt_web_input_if_needed(friend_search_input, "Search trainer by Email or Alias:")
	)
	var s_parent = friend_search_input.get_parent()
	if s_parent and not s_parent.has_node("BtnPromptSearch"):
		var b_ps = Button.new()
		b_ps.name = "BtnPromptSearch"
		b_ps.text = "✏️"
		b_ps.tooltip_text = "Type search"
		b_ps.custom_minimum_size = Vector2(34, 0)
		b_ps.pressed.connect(func():
			_prompt_web_input_if_needed(friend_search_input, "Search trainer by Email or Alias:")
		)
		s_parent.add_child(b_ps)
		s_parent.move_child(b_ps, friend_search_input.get_index() + 1)
	btn_tab_my_friends.pressed.connect(_show_my_friends_tab)
	btn_tab_search_results.pressed.connect(_show_search_results_tab)
	btn_refresh_friends.pressed.connect(_refresh_friends_and_rooms)
	btn_accept_challenge.pressed.connect(_on_accept_direct_challenge_pressed)
	btn_decline_challenge.pressed.connect(_on_decline_direct_challenge_pressed)
	if btn_add_back_notice:
		btn_add_back_notice.pressed.connect(_on_add_back_notice_pressed)
		_apply_retro_button_style(btn_add_back_notice, Color(0.35, 0.3, 0.1), Color(1.0, 0.85, 0.25))
	if btn_dismiss_notice:
		btn_dismiss_notice.pressed.connect(_on_dismiss_friend_notice_pressed)
		_apply_retro_button_style(btn_dismiss_notice, Color(0.35, 0.2, 0.2), Color(0.7, 0.3, 0.3))
	if friend_notice_banner:
		var f_banner_sb = StyleBoxFlat.new()
		f_banner_sb.bg_color = Color(0.1, 0.13, 0.2, 0.95)
		f_banner_sb.set_border_width_all(1)
		f_banner_sb.border_color = Color(1.0, 0.8, 0.2, 0.85)
		f_banner_sb.set_corner_radius_all(8)
		friend_notice_banner.add_theme_stylebox_override("panel", f_banner_sb)
		friend_notice_banner.visible = false
	GameData.friends_updated.connect(_update_friends_ui)
	friends_modal.visible = false
	
	# En modo Web, deshabilitar opciones online para jugar exclusivamente local
	if OS.has_feature("web"):
		if btn_online_multiplayer:
			btn_online_multiplayer.visible = false
		if btn_friends:
			btn_friends.visible = false
	
	# Ocultar modales al inicio
	campaign_hub_modal.visible = false
	if adventure_regions_modal:
		adventure_regions_modal.visible = false
	adventure_episodes_modal.visible = false
	if stadium_guide_modal:
		stadium_guide_modal.visible = false
	team_select_modal.visible = false
	campaign_modal.visible = false
	collection_modal.visible = false
	shop_modal.visible = false
	profile_modal.visible = false
	settings_modal.visible = false
	erase_confirm_modal.visible = false
	cloud_notice_modal.visible = false
	if update_modal:
		update_modal.visible = false
	
	# Aplicar audio y encabezado del lobby
	_apply_audio_settings()
	_update_lobby_header_badge()
	
	# Aplicar tema visual retro Pokémon GBA
	_apply_pokemon_ui_theme()
	
	# Configurar secciones ampliadas de la Tienda (Sobres, Reciclaje, Hidden Shop)
	_setup_shop_sections()
	
	# Configurar Toolbar, Tienda y Mochila del Campamento
	_setup_camp_modals()
	_setup_slots_container_held_item_buttons()
	
	# Reactividad en tiempo real de Diamantes / Gemas y Caramelos Raros
	if not GameData.diamonds_changed.is_connected(_on_diamonds_changed):
		GameData.diamonds_changed.connect(_on_diamonds_changed)
	if not GameData.rare_candies_changed.is_connected(_on_rare_candies_changed):
		GameData.rare_candies_changed.connect(_on_rare_candies_changed)
	if not GameData.card_stocks_changed.is_connected(_on_card_stocks_changed):
		GameData.card_stocks_changed.connect(_on_card_stocks_changed)
	
	# Reproducir música de fondo en loop
	if bgm_player:
		if bgm_player.stream is AudioStreamMP3:
			bgm_player.stream.loop = true
		if not bgm_player.playing:
			bgm_player.play()
			
	# Mostrar pantalla de Login al primer acceso de la sesión
	if not GameData.session_entered_lobby:
		if OS.has_feature("web"):
			var is_brand_new = not GameData.has_saved_profile()
			if is_brand_new:
				GameData.create_new_profile("Trainer", "Guest")
			GameData.session_entered_lobby = true
			login_modal.visible = false
			_update_lobby_header_badge()
			if not GameData.tutorial_completed and GameData.tutorial_step == 1:
				_start_tutorial_flow_or_settings()
		else:
			_show_login_screen()
	else:
		login_modal.visible = false
		
	# Si regresamos de un combate Co-op 2v2, reabrir el Campamento Compartido Co-op
	if GameData.online_coop_return_to_camp:
		GameData.online_coop_return_to_camp = false
		GameData.is_online_coop_mode = false
		_open_online_coop_modal()
	# Si regresamos de un combate de Online Tourney, reabrir el Campamento del Torneo
	elif GameData.online_tourney_return_to_camp:
		GameData.online_tourney_return_to_camp = false
		GameData.is_online_tourney_mode = false
		_open_online_tourney_camp_after_battle()
	# Si regresamos de un combate Online Free Battle, abrir la Sala de Edición de Equipos / Revancha
	elif GameData.online_return_to_rematch_lobby:
		GameData.online_return_to_rematch_lobby = false
		_open_online_rematch_lobby()
	# Si regresamos de completar el tutorial, un combate de campaña o de conquistar un episodio
	elif GameData.just_completed_tutorial_combat1 or (not GameData.tutorial_completed and (GameData.tutorial_step == 4 or GameData.tutorial_step == 5)):
		GameData.just_completed_tutorial_combat1 = false
		GameData.campaign_submode = "ADVENTURE"
		update_campaign_ui()
		campaign_modal.visible = true
		if GameData.tutorial_step == 5:
			_show_camp_combat2_prompt()
		else:
			_show_camp_evolution_tutorial_guidance()
	elif GameData.just_completed_tutorial:
		GameData.just_completed_tutorial = false
		update_campaign_hub_ui()
		campaign_hub_modal.visible = true
	elif not GameData.tutorial_completed and GameData.tutorial_step == 1 and GameData.session_entered_lobby:
		_start_tutorial_flow_or_settings()
	elif GameData.last_adventure_episode_conquered:
		GameData.last_adventure_episode_conquered = false
		if GameData.adventure_selected_region == "JOHTO":
			_open_johto_episodes_modal()
		elif GameData.adventure_selected_region == "HOENN":
			_open_hoenn_episodes_modal()
		elif GameData.adventure_selected_region == "SINNOH":
			_open_sinnoh_episodes_modal()
		else:
			update_adventure_episodes_ui()
			adventure_episodes_modal.visible = true
	elif GameData.is_campaign_mode:
		if GameData.campaign_submode == "LAKE_OF_RAGE":
			GameData.is_campaign_mode = false
			GameData.campaign_submode = "ADVENTURE"
			_open_johto_episodes_modal()
		elif GameData.campaign_submode == "PSYCHIC_DUEL":
			var active_state = GameData.get_active_campaign_team_state()
			var any_alive = false
			for p in active_state:
				if p.get("current_hp", 0) > 0:
					any_alive = true
					break
			if GameData.psychic_duel_current_round > 3 or not any_alive or active_state.is_empty():
				GameData.is_campaign_mode = false
				GameData.campaign_submode = "ADVENTURE"
				update_adventure_episodes_ui()
				adventure_episodes_modal.visible = true
			else:
				update_campaign_ui()
				campaign_modal.visible = true
		elif GameData.campaign_submode == "CELESTIAL_FLIGHT":
			var active_state = GameData.get_active_campaign_team_state()
			var any_alive = false
			for p in active_state:
				if p.get("current_hp", 0) > 0:
					any_alive = true
					break
			if GameData.celestial_flight_current_round > 3 or not any_alive or active_state.is_empty():
				GameData.is_campaign_mode = false
				GameData.campaign_submode = "ADVENTURE"
				_open_johto_episodes_modal()
			else:
				update_campaign_ui()
				campaign_modal.visible = true
		elif GameData.campaign_submode == "PRIMAL_CALL":
			var active_state = GameData.get_active_campaign_team_state()
			var any_alive = false
			for p in active_state:
				if p.get("current_hp", 0) > 0:
					any_alive = true
					break
			if GameData.primal_call_current_round > 4 or not any_alive or active_state.is_empty():
				GameData.is_campaign_mode = false
				GameData.campaign_submode = "ADVENTURE"
				_open_hoenn_episodes_modal()
			else:
				update_campaign_ui()
				campaign_modal.visible = true
		elif GameData.campaign_submode == "CHAMPIONSHIP":
			var active_state = GameData.get_active_campaign_team_state()
			var any_alive = false
			for p in active_state:
				if p.get("current_hp", 0) > 0:
					any_alive = true
					break
			if GameData.championship_match_number > GameData.CHAMPIONSHIP_TOTAL_MATCHES or not any_alive or active_state.is_empty():
				GameData.is_campaign_mode = false
				update_adventure_regions_ui()
				adventure_regions_modal.visible = true
			else:
				update_campaign_ui()
				campaign_modal.visible = true
				_check_and_run_camp_evolutions()
		elif GameData.campaign_submode == "CHAOS":
			var active_state = GameData.get_active_campaign_team_state()
			var any_alive = false
			for p in active_state:
				if p.get("current_hp", 0) > 0:
					any_alive = true
					break
			if GameData.chaos_match_number > GameData.CHAOS_TOTAL_MATCHES or not any_alive or active_state.is_empty():
				GameData.is_campaign_mode = false
				update_campaign_hub_ui()
				campaign_hub_modal.visible = true
			else:
				update_campaign_ui()
				campaign_modal.visible = true
				_check_and_run_camp_evolutions()
		elif GameData.campaign_submode == "TOURNAMENT":
			var active_state = GameData.get_active_campaign_team_state()
			var any_alive = false
			for p in active_state:
				if p.get("current_hp", 0) > 0:
					any_alive = true
					break
			if GameData.campaign_match_number > GameData.TOURNAMENT_TOTAL_MATCHES or not any_alive or active_state.is_empty():
				GameData.reset_campaign()
				GameData.is_campaign_mode = false
				update_campaign_hub_ui()
				campaign_hub_modal.visible = true
			else:
				update_campaign_ui()
				campaign_modal.visible = true
				_check_and_run_camp_evolutions()
		elif GameData.campaign_submode == "ADVENTURE":
			var active_state = GameData.get_active_campaign_team_state()
			var any_alive = false
			for p in active_state:
				if p.get("current_hp", 0) > 0:
					any_alive = true
					break
			var total_stages = GameData.get_adventure_total_stages(GameData.adventure_current_episode)
			if GameData.adventure_current_stage > total_stages or not any_alive or active_state.is_empty():
				GameData.is_campaign_mode = false
				if GameData.adventure_selected_region == "JOHTO":
					_open_johto_episodes_modal()
				elif GameData.adventure_selected_region == "HOENN":
					_open_hoenn_episodes_modal()
				elif GameData.adventure_selected_region == "SINNOH":
					_open_sinnoh_episodes_modal()
				else:
					update_adventure_episodes_ui()
					adventure_episodes_modal.visible = true
			else:
				update_campaign_ui()
				campaign_modal.visible = true
				_check_and_run_camp_evolutions()
		else:
			var active_state = GameData.get_active_campaign_team_state()
			if active_state.size() > 0:
				update_campaign_ui()
				campaign_modal.visible = true
				_check_and_run_camp_evolutions()

func refresh_cards_data_from_catalog() -> void:
	cards_data.clear()
	all_catalog_cards.clear()
	for id in GameData.all_pokemon_ids:
		if not GameData.pokemon_catalog.has(id):
			continue
		var d = GameData.pokemon_catalog[id]
		var entry = d.duplicate()
		entry["id"] = d["id"]
		entry["pokedex_num"] = str(d.get("pokedex_num", "1"))
		entry["name"] = "%s (No. %s)" % [d["name"], entry["pokedex_num"]]
		entry["short_name"] = d["name"]
		entry["stage"] = d.get("stage", "Basic")
		entry["rarity"] = d.get("rarity", "Common")
		entry["region"] = str(d.get("region", "Kanto"))
		entry["type"] = d["type"]
		entry["hp"] = d["hp"]
		entry["spd"] = d["speed"]
		entry["speed"] = d["speed"]
		entry["texture"] = d["texture_path"]
		
		var passive_str = ""
		if str(d.get("passive_name", "")).strip_edges() != "":
			passive_str = "✨ Passive: %s\n" % d["passive_name"]
			
		var r_info = GameData.get_rarity_display_info(entry["rarity"])
		var eff_resists = GameData.get_effective_resistances(d["type"], d["resistant"])
		var weak_str = GameData.format_type_list_full(str(d["weakness"]))
		var res_str = ", ".join(eff_resists) if not eff_resists.is_empty() else "NONE"
		entry["info"] = "HP: %d | SPD: %d | Type: %s | %s\nStage: %s | Weak: %s | Res: %s\n%s• %s (%d DMG) [%s]\n• %s (%d DMG) [%s]" % [
			d["hp"], d["speed"], d["type"], r_info.get("name", "Common"),
			d.get("stage", "Basic"), weak_str, res_str,
			passive_str,
			d["m1_name"], d["m1_dmg"], d["m1_type"],
			d["m2_name"], d["m2_dmg"], d["m2_type"]
		]
		all_catalog_cards.append(entry)
		if GameData.is_pokemon_unlocked(id):
			cards_data.append(entry)
	current_sorted_collection = get_sorted_cards(all_catalog_cards, collection_sort_mode)

# --- SISTEMA DE ORDENAMIENTO (ID, DEX, ALFABÉTICO) ---
func get_sorted_cards(cards: Array, mode: String) -> Array:
	var result = cards.duplicate()
	match mode:
		"DEX":
			result.sort_custom(func(a, b):
				var num_a = int(a.get("pokedex_num", 0))
				var num_b = int(b.get("pokedex_num", 0))
				if num_a != num_b:
					return num_a < num_b
				return int(a.get("id", 0)) < int(b.get("id", 0))
			)
		"NAME":
			result.sort_custom(func(a, b):
				var name_a = str(a.get("short_name", a.get("name", ""))).to_lower()
				var name_b = str(b.get("short_name", b.get("name", ""))).to_lower()
				if name_a != name_b:
					return name_a < name_b
				return int(a.get("id", 0)) < int(b.get("id", 0))
			)
		"EVO":
			result.sort_custom(func(a, b):
				var status_a = GameData.get_pokemon_evolution_chain_status(int(a.get("id", 0)))
				var status_b = GameData.get_pokemon_evolution_chain_status(int(b.get("id", 0)))
				var rank_a = int(status_a.get("sort_rank", 4))
				var rank_b = int(status_b.get("sort_rank", 4))
				if rank_a != rank_b:
					return rank_a < rank_b
				var num_a = int(a.get("pokedex_num", 0))
				var num_b = int(b.get("pokedex_num", 0))
				if num_a != num_b:
					return num_a < num_b
				return int(a.get("id", 0)) < int(b.get("id", 0))
			)
		"OWNED":
			result.sort_custom(func(a, b):
				var owned_a = GameData.is_pokemon_unlocked(int(a.get("id", 0)))
				var owned_b = GameData.is_pokemon_unlocked(int(b.get("id", 0)))
				if owned_a != owned_b:
					return owned_a and not owned_b
				var num_a = int(a.get("pokedex_num", 0))
				var num_b = int(b.get("pokedex_num", 0))
				if num_a != num_b:
					return num_a < num_b
				return int(a.get("id", 0)) < int(b.get("id", 0))
			)
		"RARITY":
			result.sort_custom(func(a, b):
				var rarity_a = str(a.get("rarity", ""))
				if rarity_a == "":
					var cat_a = GameData.pokemon_catalog.get(int(a.get("id", 0)), {})
					rarity_a = str(cat_a.get("rarity", "Common"))
				var rarity_b = str(b.get("rarity", ""))
				if rarity_b == "":
					var cat_b = GameData.pokemon_catalog.get(int(b.get("id", 0)), {})
					rarity_b = str(cat_b.get("rarity", "Common"))
				var r_a = GameData.get_rarity_sort_rank(rarity_a)
				var r_b = GameData.get_rarity_sort_rank(rarity_b)
				if r_a != r_b:
					return r_a < r_b
				var num_a = int(a.get("pokedex_num", 0))
				var num_b = int(b.get("pokedex_num", 0))
				if num_a != num_b:
					return num_a < num_b
				return int(a.get("id", 0)) < int(b.get("id", 0))
			)
		"TIER":
			result.sort_custom(func(a, b):
				var tier_rank_map = {"S+": 0, "S": 1, "A": 2, "B": 3, "C": 4, "D": 5}
				var t_a = tier_rank_map.get(str(a.get("tier", "C")).strip_edges().to_upper(), 4)
				var t_b = tier_rank_map.get(str(b.get("tier", "C")).strip_edges().to_upper(), 4)
				if t_a != t_b:
					return t_a < t_b
				var num_a = int(a.get("pokedex_num", 0))
				var num_b = int(b.get("pokedex_num", 0))
				if num_a != num_b:
					return num_a < num_b
				return int(a.get("id", 0)) < int(b.get("id", 0))
			)
		"ID", _:
			result.sort_custom(func(a, b):
				return int(a.get("id", 0)) < int(b.get("id", 0))
			)
	return result

func update_collection_sort_buttons_ui() -> void:
	if not btn_col_sort_id or not btn_col_sort_dex or not btn_col_sort_alpha:
		return
	btn_col_sort_id.button_pressed = (collection_sort_mode == "ID")
	btn_col_sort_dex.button_pressed = (collection_sort_mode == "DEX")
	btn_col_sort_alpha.button_pressed = (collection_sort_mode == "NAME")
	if btn_col_sort_rarity:
		btn_col_sort_rarity.button_pressed = (collection_sort_mode == "RARITY")
		btn_col_sort_rarity.modulate = Color(1.2, 1.2, 0.4) if collection_sort_mode == "RARITY" else Color(0.8, 0.8, 0.8)
	if btn_col_sort_owned:
		btn_col_sort_owned.button_pressed = (collection_sort_mode == "OWNED")
		btn_col_sort_owned.modulate = Color(1.2, 1.2, 0.4) if collection_sort_mode == "OWNED" else Color(0.8, 0.8, 0.8)
	btn_col_sort_id.modulate = Color(1.2, 1.2, 0.4) if collection_sort_mode == "ID" else Color(0.8, 0.8, 0.8)
	btn_col_sort_dex.modulate = Color(1.2, 1.2, 0.4) if collection_sort_mode == "DEX" else Color(0.8, 0.8, 0.8)
	btn_col_sort_alpha.modulate = Color(1.2, 1.2, 0.4) if collection_sort_mode == "NAME" else Color(0.8, 0.8, 0.8)

func _on_col_sort_pressed(mode: String) -> void:
	collection_sort_mode = mode
	update_collection_sort_buttons_ui()
	populate_collection_grid()

func update_team_sort_buttons_ui() -> void:
	if not btn_team_sort_id or not btn_team_sort_dex or not btn_team_sort_alpha:
		return
	btn_team_sort_id.button_pressed = (team_sort_mode == "ID")
	btn_team_sort_dex.button_pressed = (team_sort_mode == "DEX")
	btn_team_sort_alpha.button_pressed = (team_sort_mode == "NAME")
	if btn_team_sort_rarity:
		btn_team_sort_rarity.button_pressed = (team_sort_mode == "RARITY")
		btn_team_sort_rarity.modulate = Color(1.2, 1.2, 0.4) if team_sort_mode == "RARITY" else Color(0.8, 0.8, 0.8)
	btn_team_sort_id.modulate = Color(1.2, 1.2, 0.4) if team_sort_mode == "ID" else Color(0.8, 0.8, 0.8)
	btn_team_sort_dex.modulate = Color(1.2, 1.2, 0.4) if team_sort_mode == "DEX" else Color(0.8, 0.8, 0.8)
	btn_team_sort_alpha.modulate = Color(1.2, 1.2, 0.4) if team_sort_mode == "NAME" else Color(0.8, 0.8, 0.8)
	
	if btn_team_sort_evo:
		btn_team_sort_evo.visible = (team_select_mode == "CAMPAIGN")
		btn_team_sort_evo.button_pressed = (team_sort_mode == "EVO")
		btn_team_sort_evo.modulate = Color(1.2, 1.2, 0.4) if team_sort_mode == "EVO" else Color(0.8, 0.8, 0.8)

func _on_team_sort_pressed(mode: String) -> void:
	team_sort_mode = mode
	update_team_sort_buttons_ui()
	build_team_select_cards_grid()
	update_team_select_ui()

# --- NAVEGACIÓN ---
func _on_campaign_pressed() -> void:
	if not GameData.tutorial_completed and GameData.tutorial_step == 1:
		_start_tutorial_flow_or_settings()
		return
	refresh_cards_data_from_catalog()
	update_campaign_hub_ui()
	campaign_hub_modal.visible = true

func update_campaign_hub_ui() -> void:
	var is_sp = GameData.is_spanish()
	var hub_badge = campaign_hub_modal.get_node_or_null("Box/HubWalletBadge")
	if hub_badge:
		hub_badge.text = "💰 %d G   |   💎 %d" % [GameData.campaign_gold, GameData.player_diamonds]
	var hub_desc = campaign_hub_modal.get_node_or_null("Box/Desc")
	if hub_desc:
		hub_desc.visible = false

	# Previews visuales y estilo de tarjetas del Hub de Campaña
	var card_tut = campaign_hub_modal.get_node_or_null("Box/ModesScroll/ModesVBox/CardTutorial")
	var card_adv = campaign_hub_modal.get_node_or_null("Box/ModesScroll/ModesVBox/CardAdventure")
	var card_tourn = campaign_hub_modal.get_node_or_null("Box/ModesScroll/ModesVBox/CardTournament")
	var card_chaos = campaign_hub_modal.get_node_or_null("Box/ModesScroll/ModesVBox/CardChaosOdyssey")
	var card_loot = campaign_hub_modal.get_node_or_null("Box/ModesScroll/ModesVBox/CardLootRates")
	_ensure_campaign_preview_banner(card_tut, _get_campaign_preview_texture("res://assets/ui/campaign/preview_tutorial.jpg"), Color(1.0, 0.85, 0.35), 74.0)
	_ensure_campaign_preview_banner(card_adv, _get_campaign_preview_texture("res://assets/ui/campaign/preview_adventure.jpg"), Color(0.30, 0.90, 0.60), 78.0)
	_ensure_campaign_preview_banner(card_tourn, _get_campaign_preview_texture("res://assets/ui/campaign/preview_stadium.jpg"), Color(0.35, 0.80, 1.0), 78.0)
	_ensure_campaign_preview_banner(card_chaos, _get_campaign_preview_texture("res://assets/ui/campaign/preview_chaos.jpg"), Color(0.80, 0.40, 1.0), 78.0)
	if card_loot:
		_style_campaign_card_panel(card_loot, Color(1.0, 0.82, 0.25))
		var ld = card_loot.get_node_or_null("Margin/LootVBox/LootDesc")
		if ld: ld.visible = false
		var lt = card_loot.get_node_or_null("Margin/LootVBox/LootTip")
		if lt: lt.visible = false

	# Subtítulos cortos (1 línea máx)
	var tut_desc = campaign_hub_modal.get_node_or_null("Box/ModesScroll/ModesVBox/CardTutorial/Margin/TutorialVBox/TutorialDesc") as Label
	if tut_desc: tut_desc.visible = false
	var adv_desc = campaign_hub_modal.get_node_or_null("Box/ModesScroll/ModesVBox/CardAdventure/Margin/AdvVBox/AdvDesc") as Label
	if adv_desc: adv_desc.visible = false
	var tourn_desc = campaign_hub_modal.get_node_or_null("Box/ModesScroll/ModesVBox/CardTournament/Margin/TournVBox/TournDesc") as Label
	if tourn_desc: tourn_desc.visible = false
	var chaos_desc = campaign_hub_modal.get_node_or_null("Box/ModesScroll/ModesVBox/CardChaosOdyssey/Margin/ChaosVBox/ChaosDesc") as Label
	if chaos_desc: chaos_desc.visible = false

	# 1. Estado del Tutorial
	if GameData.is_tutorial_completed():
		tutorial_status_lbl.text = "✅ Completado • 1v1 Práctica" if is_sp else "✅ Completed • 1v1 Practice"
		tutorial_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		btn_hub_tutorial.text = "🔄 Repetir Tutorial" if is_sp else "🔄 Replay Tutorial"
	else:
		tutorial_status_lbl.text = "⏳ 1v1 Guiado • 💎 +5 Diamantes" if is_sp else "⏳ Guided 1v1 • 💎 +5 Diamonds"
		tutorial_status_lbl.add_theme_color_override("font_color", Color(0.4, 0.9, 1.0))
		btn_hub_tutorial.text = "🎓 Iniciar Tutorial" if is_sp else "🎓 Start Tutorial"

	# 2. Estado de Adventure Mode
	if not GameData.is_tutorial_completed():
		adv_status_lbl.text = "🔒 Completa el Tutorial" if is_sp else "🔒 Complete Tutorial"
		adv_status_lbl.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
		btn_hub_adventure.text = "🔒 Bloqueado" if is_sp else "🔒 Locked"
	else:
		var total_badges = GameData.get_earned_gym_badges_count() + GameData.get_johto_gym_badges_count() + GameData.get_hoenn_gym_badges_count() + GameData.get_sinnoh_gym_badges_count()
		if not GameData.adventure_player_team_state.is_empty():
			adv_status_lbl.text = ("⚔️ En curso (%d/%d) • 🏅 %d/32" if is_sp else "⚔️ In Progress (%d/%d) • 🏅 %d/32") % [
				GameData.adventure_current_stage,
				GameData.get_adventure_total_stages(GameData.adventure_current_episode),
				total_badges
			]
			adv_status_lbl.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			btn_hub_adventure.text = "🗺️ Continuar Aventura ➜" if is_sp else "🗺️ Continue Adventure ➜"
		else:
			adv_status_lbl.text = ("4 Regiones • 🏅 %d/32 Medallas" if is_sp else "4 Regions • 🏅 %d/32 Badges") % total_badges
			adv_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3) if total_badges > 0 else Color(0.4, 0.95, 0.65))
			btn_hub_adventure.text = "🗺️ Entrar a Regiones ➜" if is_sp else "🗺️ Enter Regions ➜"

	# 3. Estado de Pokémon Stadium (Arcade Tournament)
	if btn_stadium_guide:
		btn_stadium_guide.text = "📖 Guía (10 Rondas)" if is_sp else "📖 Guide (10 Rounds)"
	if GameData.campaign_player_team_state.is_empty():
		tourn_status_lbl.text = "10 Rondas • 4 Fases" if is_sp else "10 Rounds • 4 Phases"
		tourn_status_lbl.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		btn_hub_tournament.text = "⚔️ Entrar al Stadium" if is_sp else "⚔️ Enter Stadium"
	else:
		if GameData.campaign_match_number > GameData.TOURNAMENT_TOTAL_MATCHES:
			tourn_status_lbl.text = "🏆 ¡Campeón del Stadium!" if is_sp else "🏆 Stadium Champion!"
			tourn_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			btn_hub_tournament.text = "🏆 Nuevo Torneo" if is_sp else "🏆 New Stadium Run"
		else:
			tourn_status_lbl.text = ("⚔️ Ronda %d/%d" if is_sp else "⚔️ Battle %d/%d") % [
				GameData.campaign_match_number,
				GameData.TOURNAMENT_TOTAL_MATCHES
			]
			tourn_status_lbl.add_theme_color_override("font_color", Color(0.4, 0.9, 1.0))
			btn_hub_tournament.text = "⛺ Continuar Stadium" if is_sp else "⛺ Continue Stadium"

	# 4. Estado de Chaos Odyssey
	if btn_chaos_guide:
		btn_chaos_guide.text = "📖 Guía del Caos" if is_sp else "📖 Chaos Guide"
	var can_play_chaos = GameData.can_play_chaos_odyssey_today()
	var boss_rec = GameData.chaos_boss_damage_record
	var rec_str = ("Récord: %d DMG" if is_sp else "Record: %d DMG") % boss_rec
	if not GameData.is_tutorial_completed():
		if chaos_status_lbl:
			chaos_status_lbl.text = "🔒 Completa el Tutorial" if is_sp else "🔒 Complete Tutorial"
			chaos_status_lbl.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
		if btn_hub_chaos:
			btn_hub_chaos.text = "🔒 Bloqueado" if is_sp else "🔒 Locked"
			btn_hub_chaos.disabled = false
	elif not can_play_chaos and GameData.chaos_player_team_state.is_empty():
		if chaos_status_lbl:
			chaos_status_lbl.text = ("⏳ Límite diario • %s" if is_sp else "⏳ Daily Limit • %s") % rec_str
			chaos_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.7, 0.3))
		if btn_hub_chaos:
			btn_hub_chaos.text = "⏳ Vuelve mañana" if is_sp else "⏳ Come back tomorrow"
			btn_hub_chaos.disabled = true
	elif not GameData.chaos_player_team_state.is_empty():
		if chaos_status_lbl:
			var match_desc = "Boss Crystal Onix" if GameData.chaos_match_number == GameData.CHAOS_TOTAL_MATCHES else ("Prueba %d/%d" if is_sp else "Trial %d/%d") % [GameData.chaos_match_number, GameData.CHAOS_TOTAL_MATCHES]
			chaos_status_lbl.text = "⚔️ %s • %s" % [match_desc, rec_str]
			chaos_status_lbl.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		if btn_hub_chaos:
			btn_hub_chaos.text = "🌌 Continuar Caos ➜" if is_sp else "🌌 Continue Chaos ➜"
			btn_hub_chaos.disabled = false
	else:
		if chaos_status_lbl:
			chaos_status_lbl.text = ("🔓 Legendarios • 1/día • %s" if is_sp else "🔓 Legendaries • 1/day • %s") % rec_str
			chaos_status_lbl.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		if btn_hub_chaos:
			btn_hub_chaos.text = "🌌 Entrar al Caos ➜" if is_sp else "🌌 Enter Chaos ➜"
			btn_hub_chaos.disabled = false

func update_adventure_episodes_ui() -> void:
	var is_sp = GameData.is_spanish()
	var ep_desc_top = adventure_episodes_modal.get_node_or_null("Box/Desc")
	if ep_desc_top:
		ep_desc_top.visible = false
	for i in range(1, 9):
		var card = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp%d" % i)
		_ensure_episode_card_badge_icon(card, i)
		var rew_lbl = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp%d/Margin/Ep%dVBox/Ep%dRewards" % [i, i, i]) as Label
		if rew_lbl:
			var tot_st = GameData.get_adventure_episode_total_stages_all_routes(i)
			var tot_dia = GameData.get_adventure_episode_total_diamonds(i)
			rew_lbl.text = ("⚔️ %d Combates  •  💎 %d" if is_sp else "⚔️ %d Battles  •  💎 %d") % [tot_st, tot_dia]

	var ep_badge = adventure_episodes_modal.get_node_or_null("Box/EpisodesWalletBadge")
	if ep_badge:
		ep_badge.text = "💰 %d G   |   💎 %d" % [GameData.campaign_gold, GameData.player_diamonds]
		
	# Estado del Episodio I
	var ep1_completed = GameData.is_adventure_episode_completed(1)
	if not GameData.is_tutorial_completed():
		ep1_status_lbl.text = "Status: 🔒 Locked (Complete Tutorial First!)"
		ep1_status_lbl.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
		btn_hub_adventure_ep1.text = "🔒 Locked (Complete Tutorial)"
		btn_hub_adventure_ep1.disabled = false
	elif GameData.adventure_current_episode == 1 and not GameData.adventure_player_team_state.is_empty():
		var total_stages1 = GameData.get_adventure_total_stages(1)
		ep1_status_lbl.text = "Status: In Progress (Stage %d/%d)" % [
			GameData.adventure_current_stage,
			total_stages1
		]
		ep1_status_lbl.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		btn_hub_adventure_ep1.text = "⛺ Continue Episode I (Camp)"
		btn_hub_adventure_ep1.disabled = false
	elif ep1_completed:
		ep1_status_lbl.text = "Status: 🏅 COMPLETED (Boulder Badge Won!) • Replayable"
		ep1_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		btn_hub_adventure_ep1.text = "🗺️ Replay Episode I"
		btn_hub_adventure_ep1.disabled = false
	else:
		ep1_status_lbl.text = "Status: Ready to embark"
		ep1_status_lbl.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		btn_hub_adventure_ep1.text = "🗺️ Embark on Episode I"
		btn_hub_adventure_ep1.disabled = false
		
	# Estado del Episodio II
	var ep2_unlocked = GameData.is_adventure_episode_unlocked(2)
	var ep2_completed = GameData.is_adventure_episode_completed(2)
	if not ep2_unlocked:
		ep2_status_lbl.text = "Status: 🔒 Locked (Complete Episode I first)"
		ep2_status_lbl.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
		btn_hub_adventure_ep2.text = "🔒 Locked (Clear Episode I)"
		btn_hub_adventure_ep2.disabled = true
	elif GameData.adventure_current_episode == 2 and not GameData.adventure_player_team_state.is_empty():
		var total_stages2 = GameData.get_adventure_total_stages(2)
		ep2_status_lbl.text = "Status: In Progress (Stage %d/%d)" % [
			GameData.adventure_current_stage,
			total_stages2
		]
		ep2_status_lbl.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		btn_hub_adventure_ep2.text = "⛺ Continue Episode II (Camp)"
		btn_hub_adventure_ep2.disabled = false
	elif ep2_completed:
		ep2_status_lbl.text = "Status: 🏅 COMPLETED (Cascade Badge Won!) • Replayable"
		ep2_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		btn_hub_adventure_ep2.text = "🗺️ Replay Episode II"
		btn_hub_adventure_ep2.disabled = false
	else:
		ep2_status_lbl.text = "Status: Ready to embark"
		ep2_status_lbl.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		btn_hub_adventure_ep2.text = "🗺️ Embark on Episode II"
		btn_hub_adventure_ep2.disabled = false

	# Estado del Episodio III
	var ep3_unlocked = GameData.is_adventure_episode_unlocked(3)
	var ep3_completed = GameData.is_adventure_episode_completed(3)
	if not ep3_unlocked:
		ep3_status_lbl.text = "Status: 🔒 Locked (Complete Episode II first)"
		ep3_status_lbl.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
		btn_hub_adventure_ep3.text = "🔒 Locked (Clear Episode II)"
		btn_hub_adventure_ep3.disabled = true
	elif GameData.adventure_current_episode == 3 and not GameData.adventure_player_team_state.is_empty():
		var total_stages3 = GameData.get_adventure_total_stages(3)
		ep3_status_lbl.text = "Status: In Progress (Stage %d/%d)" % [
			GameData.adventure_current_stage,
			total_stages3
		]
		ep3_status_lbl.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		btn_hub_adventure_ep3.text = "⛺ Continue Episode III (Camp)"
		btn_hub_adventure_ep3.disabled = false
	elif ep3_completed:
		ep3_status_lbl.text = "Status: 🏅 COMPLETED (Thunder Badge Won!) • Replayable"
		ep3_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		btn_hub_adventure_ep3.text = "🗺️ Replay Episode III"
		btn_hub_adventure_ep3.disabled = false
	else:
		ep3_status_lbl.text = "Status: Ready to embark"
		ep3_status_lbl.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		btn_hub_adventure_ep3.text = "🗺️ Embark on Episode III"
		btn_hub_adventure_ep3.disabled = false

	# Estado del Episodio IV
	var ep4_unlocked = GameData.is_adventure_episode_unlocked(4)
	var ep4_completed = GameData.is_adventure_episode_completed(4)
	var card_ep4 = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp4")
	if card_ep4:
		card_ep4.modulate = Color(1, 1, 1, 1) if ep4_unlocked else Color(0.7, 0.7, 0.75, 0.8)
	var ep4_title_lbl = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp4/Margin/Ep4VBox/Ep4Title") as Label
	if ep4_title_lbl:
		ep4_title_lbl.text = "Episode IV: Celadon City Gym" if ep4_unlocked else "🔒 Episode IV: Celadon City Gym"
		ep4_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3) if ep4_completed else (Color(1, 1, 1) if ep4_unlocked else Color(0.5, 0.6, 0.7)))
	var ep4_rewards_lbl = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp4/Margin/Ep4VBox/Ep4Rewards") as Label
	if ep4_rewards_lbl:
		ep4_rewards_lbl.text = "Battles: 8  |  First Clear: 💎 35 Diamonds & Rainbow Badge"
		ep4_rewards_lbl.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65) if ep4_unlocked else Color(0.5, 0.6, 0.7))

	if not ep4_unlocked:
		ep4_status_lbl.text = "Status: 🔒 Locked (Complete Episode III first)"
		ep4_status_lbl.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
		btn_hub_adventure_ep4.text = "🔒 Locked (Clear Episode III)"
		btn_hub_adventure_ep4.disabled = true
		_apply_retro_button_style(btn_hub_adventure_ep4, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
	elif GameData.adventure_current_episode == 4 and not GameData.adventure_player_team_state.is_empty():
		var total_stages4 = GameData.get_adventure_total_stages(4)
		ep4_status_lbl.text = "Status: In Progress (Stage %d/%d)" % [
			GameData.adventure_current_stage,
			total_stages4
		]
		ep4_status_lbl.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		btn_hub_adventure_ep4.text = "⛺ Continue Episode IV (Camp)"
		btn_hub_adventure_ep4.disabled = false
		_apply_retro_button_style(btn_hub_adventure_ep4, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
	elif ep4_completed:
		ep4_status_lbl.text = "Status: 🏅 COMPLETED (Rainbow Badge Won!) • Replayable"
		ep4_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		btn_hub_adventure_ep4.text = "🗺️ Replay Episode IV"
		btn_hub_adventure_ep4.disabled = false
		_apply_retro_button_style(btn_hub_adventure_ep4, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
	else:
		ep4_status_lbl.text = "Status: Ready to embark"
		ep4_status_lbl.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		btn_hub_adventure_ep4.text = "🗺️ Embark on Episode IV"
		btn_hub_adventure_ep4.disabled = false
		_apply_retro_button_style(btn_hub_adventure_ep4, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)

	# Estado del Episodio V
	var ep5_unlocked = GameData.is_adventure_episode_unlocked(5)
	var ep5_completed = GameData.is_adventure_episode_completed(5)
	var card_ep5 = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp5")
	if card_ep5:
		card_ep5.modulate = Color(1, 1, 1, 1) if ep5_unlocked else Color(0.7, 0.7, 0.75, 0.8)
	var ep5_title_lbl = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp5/Margin/Ep5VBox/Ep5Title") as Label
	if ep5_title_lbl:
		ep5_title_lbl.text = "Episode V: Team Rocket, Pokémon Tower & Fuchsia Gym" if ep5_unlocked else "🔒 Episode V: Team Rocket, Pokémon Tower & Fuchsia Gym"
		ep5_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3) if ep5_completed else (Color(1, 1, 1) if ep5_unlocked else Color(0.5, 0.6, 0.7)))
	var ep5_rewards_lbl = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp5/Margin/Ep5VBox/Ep5Rewards") as Label
	if ep5_rewards_lbl:
		ep5_rewards_lbl.text = "3 Infiltration Routes  |  Rewards: 💎 50 Diamonds, 🎶 Poké Flute & Soul Badge"
		ep5_rewards_lbl.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65) if ep5_unlocked else Color(0.5, 0.6, 0.7))

	if not ep5_unlocked:
		ep5_status_lbl.text = "Status: 🔒 Locked (Complete Episode IV first)"
		ep5_status_lbl.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
		btn_hub_adventure_ep5.text = "🔒 Locked (Clear Episode IV)"
		btn_hub_adventure_ep5.disabled = true
		_apply_retro_button_style(btn_hub_adventure_ep5, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
	elif GameData.adventure_current_episode == 5 and not GameData.adventure_player_team_state.is_empty():
		var cur_r = GameData.adventure_ep5_selected_route
		var r_info = GameData.get_adventure_route_info(5, cur_r)
		var total_stages5 = GameData.get_adventure_total_stages(5)
		ep5_status_lbl.text = "Status: In Progress (%s • Stage %d/%d)" % [
			str(r_info.get("name_es", "Route")),
			GameData.adventure_current_stage,
			total_stages5
		]
		ep5_status_lbl.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		btn_hub_adventure_ep5.text = "⛺ Continue Episode V (Camp)"
		btn_hub_adventure_ep5.disabled = false
		_apply_retro_button_style(btn_hub_adventure_ep5, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
	elif ep5_completed:
		ep5_status_lbl.text = "Status: 🏅 COMPLETED (Soul Badge Won!) • 3 Routes Available"
		ep5_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		btn_hub_adventure_ep5.text = "🗺️ Enter Episode V Routes"
		btn_hub_adventure_ep5.disabled = false
		_apply_retro_button_style(btn_hub_adventure_ep5, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
	else:
		var cleared_cnt = GameData.adventure_ep5_cleared_routes.size()
		ep5_status_lbl.text = "Status: Ready to embark (%d/3 Routes Cleared)" % cleared_cnt
		ep5_status_lbl.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		btn_hub_adventure_ep5.text = "🗺️ Embark on Episode V"
		btn_hub_adventure_ep5.disabled = false
		_apply_retro_button_style(btn_hub_adventure_ep5, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)

	# Estado del Episodio VI
	var ep6_unlocked = GameData.is_adventure_episode_unlocked(6)
	var ep6_completed = GameData.is_adventure_episode_completed(6)
	var card_ep6 = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp6")
	if card_ep6:
		card_ep6.modulate = Color(1, 1, 1, 1) if ep6_unlocked else Color(0.7, 0.7, 0.75, 0.8)
	var ep6_title_lbl = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp6/Margin/Ep6VBox/Ep6Title") as Label
	if ep6_title_lbl:
		ep6_title_lbl.text = "Episode VI: Silph Co. & Saffron City Gym" if ep6_unlocked else "🔒 Episode VI: Silph Co. & Saffron City Gym"
		ep6_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3) if ep6_completed else (Color(1, 1, 1) if ep6_unlocked else Color(0.5, 0.6, 0.7)))
	var ep6_rewards_lbl = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp6/Margin/Ep6VBox/Ep6Rewards") as Label
	if ep6_rewards_lbl:
		ep6_rewards_lbl.text = "3 Operations  |  Rewards: 💎 60 Diamonds, Hitmonlee, Hitmonchan & Marsh Badge"
		ep6_rewards_lbl.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65) if ep6_unlocked else Color(0.5, 0.6, 0.7))

	if not ep6_unlocked:
		ep6_status_lbl.text = "Status: 🔒 Locked (Complete Episode V first)"
		ep6_status_lbl.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
		btn_hub_adventure_ep6.text = "🔒 Locked (Clear Episode V)"
		btn_hub_adventure_ep6.disabled = true
		_apply_retro_button_style(btn_hub_adventure_ep6, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
	elif GameData.adventure_current_episode == 6 and not GameData.adventure_player_team_state.is_empty():
		var cur_r = GameData.adventure_ep6_selected_route
		var r_info = GameData.get_adventure_route_info(6, cur_r)
		var total_stages6 = GameData.get_adventure_total_stages(6)
		ep6_status_lbl.text = "Status: In Progress (%s • Stage %d/%d)" % [
			str(r_info.get("name_es", "Route")),
			GameData.adventure_current_stage,
			total_stages6
		]
		ep6_status_lbl.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		btn_hub_adventure_ep6.text = "⛺ Continue Episode VI (Camp)"
		btn_hub_adventure_ep6.disabled = false
		_apply_retro_button_style(btn_hub_adventure_ep6, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
	elif ep6_completed:
		ep6_status_lbl.text = "Status: 🏅 COMPLETED (Marsh Badge Won!) • 3 Routes Available"
		ep6_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		btn_hub_adventure_ep6.text = "🗺️ Enter Episode VI Routes"
		btn_hub_adventure_ep6.disabled = false
		_apply_retro_button_style(btn_hub_adventure_ep6, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
	else:
		var cleared_cnt = GameData.adventure_ep6_cleared_routes.size()
		ep6_status_lbl.text = "Status: Ready to embark (%d/3 Routes Cleared)" % cleared_cnt
		ep6_status_lbl.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		btn_hub_adventure_ep6.text = "🗺️ Embark on Episode VI"
		btn_hub_adventure_ep6.disabled = false
		_apply_retro_button_style(btn_hub_adventure_ep6, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)

	var ep7_unlocked = GameData.is_adventure_episode_unlocked(7)
	var ep7_completed = GameData.is_adventure_episode_completed(7)
	var card_ep7 = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp7")
	if card_ep7:
		card_ep7.modulate = Color(1, 1, 1, 1) if ep7_unlocked else Color(0.7, 0.7, 0.75, 0.8)
	var ep7_title_lbl = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp7/Margin/Ep7VBox/Ep7Title") as Label
	if ep7_title_lbl:
		ep7_title_lbl.text = "Episode VII: Pokémon Mansion & Cinnabar Gym" if ep7_unlocked else "🔒 Episode VII: Pokémon Mansion & Cinnabar Gym"
		ep7_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3) if ep7_completed else (Color(1, 1, 1) if ep7_unlocked else Color(0.5, 0.6, 0.7)))
	var ep7_rewards_lbl = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp7/Margin/Ep7VBox/Ep7Rewards") as Label
	if ep7_rewards_lbl:
		ep7_rewards_lbl.text = "2 Operations  |  Rewards: 💎 70 Diamonds & Volcano Badge"
		ep7_rewards_lbl.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65) if ep7_unlocked else Color(0.5, 0.6, 0.7))

	if not ep7_unlocked:
		ep7_status_lbl.text = "Status: 🔒 Locked (Complete Episode VI first)"
		ep7_status_lbl.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
		btn_hub_adventure_ep7.text = "🔒 Locked (Clear Episode VI)"
		btn_hub_adventure_ep7.disabled = true
		_apply_retro_button_style(btn_hub_adventure_ep7, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
	elif GameData.adventure_current_episode == 7 and not GameData.adventure_player_team_state.is_empty():
		var cur_r = GameData.adventure_ep7_selected_route
		var r_info = GameData.get_adventure_route_info(7, cur_r)
		var total_stages7 = GameData.get_adventure_total_stages(7)
		ep7_status_lbl.text = "Status: In Progress (%s • Stage %d/%d)" % [
			str(r_info.get("name_es", "Route")),
			GameData.adventure_current_stage,
			total_stages7
		]
		ep7_status_lbl.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		btn_hub_adventure_ep7.text = "⛺ Continue Episode VII (Camp)"
		btn_hub_adventure_ep7.disabled = false
		_apply_retro_button_style(btn_hub_adventure_ep7, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
	elif ep7_completed:
		ep7_status_lbl.text = "Status: 🏅 COMPLETED (Volcano Badge Won!) • 2 Routes Available"
		ep7_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		btn_hub_adventure_ep7.text = "🗺️ Enter Episode VII Routes"
		btn_hub_adventure_ep7.disabled = false
		_apply_retro_button_style(btn_hub_adventure_ep7, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
	else:
		var cleared_cnt = GameData.adventure_ep7_cleared_routes.size()
		ep7_status_lbl.text = "Status: Ready to embark (%d/2 Routes Cleared)" % cleared_cnt
		ep7_status_lbl.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		btn_hub_adventure_ep7.text = "🗺️ Embark on Episode VII"
		btn_hub_adventure_ep7.disabled = false
		_apply_retro_button_style(btn_hub_adventure_ep7, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)

	# Estado del Episodio VIII (Viridian City Gym)
	var ep8_unlocked = GameData.is_adventure_episode_unlocked(8)
	var ep8_completed = GameData.is_adventure_episode_completed(8)
	var card_ep8 = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp8")
	if card_ep8:
		card_ep8.modulate = Color(1, 1, 1, 1) if ep8_unlocked else Color(0.7, 0.7, 0.75, 0.8)
	var ep8_title_lbl = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp8/Margin/Ep8VBox/Ep8Title") as Label
	if ep8_title_lbl:
		ep8_title_lbl.text = "Episode VIII: Viridian City Gym" if ep8_unlocked else "🔒 Episode VIII: Viridian City Gym"
		ep8_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3) if ep8_completed else (Color(1, 1, 1) if ep8_unlocked else Color(0.5, 0.6, 0.7)))
	var ep8_rewards_lbl = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp8/Margin/Ep8VBox/Ep8Rewards") as Label
	if ep8_rewards_lbl:
		ep8_rewards_lbl.text = "Battles: %d  |  Rewards: 💎 80 Diamonds & Earth Badge" % GameData.get_adventure_episode_total_stages_all_routes(8)
		ep8_rewards_lbl.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65) if ep8_unlocked else Color(0.5, 0.6, 0.7))

	if not ep8_unlocked:
		ep8_status_lbl.text = "Status: 🔒 Locked (Complete Episode VII first)"
		ep8_status_lbl.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
		btn_hub_adventure_ep8.text = "🔒 Locked (Clear Episode VII)"
		btn_hub_adventure_ep8.disabled = true
		_apply_retro_button_style(btn_hub_adventure_ep8, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
	elif GameData.adventure_current_episode == 8 and not GameData.adventure_player_team_state.is_empty():
		var total_stages8 = GameData.get_adventure_total_stages(8)
		ep8_status_lbl.text = "Status: In Progress (Stage %d/%d)" % [
			GameData.adventure_current_stage,
			total_stages8
		]
		ep8_status_lbl.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		btn_hub_adventure_ep8.text = "⛺ Continue Episode VIII (Camp)"
		btn_hub_adventure_ep8.disabled = false
		_apply_retro_button_style(btn_hub_adventure_ep8, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
	elif ep8_completed:
		ep8_status_lbl.text = "Status: 🏅 COMPLETED (Earth Badge Won!) • Replayable"
		ep8_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		btn_hub_adventure_ep8.text = "🗺️ Replay Episode VIII"
		btn_hub_adventure_ep8.disabled = false
		_apply_retro_button_style(btn_hub_adventure_ep8, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
	else:
		ep8_status_lbl.text = "Status: Ready to embark"
		ep8_status_lbl.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		btn_hub_adventure_ep8.text = "🗺️ Embark on Episode VIII"
		btn_hub_adventure_ep8.disabled = false
		_apply_retro_button_style(btn_hub_adventure_ep8, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)

	# Compactación unificada de estado/botones en los 8 episodios de Kanto
	var kanto_ep_refs = [
		{"id": 1, "status": ep1_status_lbl, "btn": btn_hub_adventure_ep1, "branch": false},
		{"id": 2, "status": ep2_status_lbl, "btn": btn_hub_adventure_ep2, "branch": false},
		{"id": 3, "status": ep3_status_lbl, "btn": btn_hub_adventure_ep3, "branch": false},
		{"id": 4, "status": ep4_status_lbl, "btn": btn_hub_adventure_ep4, "branch": false},
		{"id": 5, "status": ep5_status_lbl, "btn": btn_hub_adventure_ep5, "branch": true},
		{"id": 6, "status": ep6_status_lbl, "btn": btn_hub_adventure_ep6, "branch": true},
		{"id": 7, "status": ep7_status_lbl, "btn": btn_hub_adventure_ep7, "branch": true},
		{"id": 8, "status": ep8_status_lbl, "btn": btn_hub_adventure_ep8, "branch": false},
	]
	for kref in kanto_ep_refs:
		var kid: int = kref["id"]
		var k_st: Label = kref["status"]
		var k_btn: Button = kref["btn"]
		var k_br: bool = kref["branch"]
		var k_rew = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp%d/Margin/Ep%dVBox/Ep%dRewards" % [kid, kid, kid]) as Label
		if k_rew:
			var tot_s = GameData.get_adventure_episode_total_stages_all_routes(kid)
			var tot_d = GameData.get_adventure_episode_total_diamonds(kid)
			k_rew.text = ("⚔️ %d Combates  •  💎 %d" if is_sp else "⚔️ %d Battles  •  💎 %d") % [tot_s, tot_d]
		var k_unl = GameData.is_tutorial_completed() if kid == 1 else GameData.is_adventure_episode_unlocked(kid)
		var k_comp = GameData.is_adventure_episode_completed(kid)
		var k_prog = (GameData.adventure_current_episode == kid and not GameData.adventure_player_team_state.is_empty())
		if not k_unl:
			if k_st: k_st.text = "🔒 Bloqueado" if is_sp else "🔒 Locked"
			if k_btn: k_btn.text = "🔒 Bloqueado" if is_sp else "🔒 Locked"
		elif k_prog:
			var tot_k = GameData.get_adventure_total_stages(kid)
			if k_st: k_st.text = ("⚔️ En curso (%d/%d)" if is_sp else "⚔️ In Progress (%d/%d)") % [GameData.adventure_current_stage, tot_k]
			if k_btn: k_btn.text = ("🗺️ Rutas" if k_br else "⛺ Continuar") if is_sp else ("🗺️ Routes" if k_br else "⛺ Continue")
		elif k_comp:
			if k_st: k_st.text = "🏅 Completado" if is_sp else "🏅 Completed"
			if k_btn: k_btn.text = ("🗺️ Rutas" if k_br else "🔄 Rejugar") if is_sp else ("🗺️ Routes" if k_br else "🔄 Replay")
		else:
			if k_st: k_st.text = "🔓 Listo" if is_sp else "🔓 Ready"
			if k_btn: k_btn.text = ("🗺️ Rutas ➜" if k_br else "⚔️ Jugar ➜") if is_sp else ("🗺️ Routes ➜" if k_br else "⚔️ Play ➜")

	# Estado del Evento Especial: Duelo contra los Psíquicos
	_update_psychic_duel_card_ui()

func _setup_psychic_duel_card() -> void:
	var ep_vbox = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox")
	if not ep_vbox:
		return
	if ep_vbox.has_node("CardPsychicDuel"):
		return
	
	var duel_panel = PanelContainer.new()
	duel_panel.name = "CardPsychicDuel"
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.14, 0.08, 0.22, 0.95)
	sb.border_color = Color(0.75, 0.35, 0.95, 0.9)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	duel_panel.add_theme_stylebox_override("panel", sb)
	ep_vbox.add_child(duel_panel)
	
	var vbox = VBoxContainer.new()
	vbox.name = "DuelVBox"
	vbox.add_theme_constant_override("separation", 3)
	duel_panel.add_child(vbox)
	
	var title = Label.new()
	title.name = "DuelTitle"
	title.text = "🔮 DUELO PSÍQUICO (3 Rondas)"
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", Color(0.85, 0.55, 1.0))
	vbox.add_child(title)
	
	var rew = Label.new()
	rew.name = "DuelRewards"
	rew.text = "💎 %d  •  🥄 Cuchara Torcida (+4 Psíquico)" % GameData.PSYCHIC_DUEL_REWARD_DIAMONDS
	rew.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rew.add_theme_font_size_override("font_size", 11)
	rew.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	vbox.add_child(rew)
	
	var status = Label.new()
	status.name = "DuelStatus"
	status.text = "🔒 Bloqueado"
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_font_size_override("font_size", 11)
	status.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
	vbox.add_child(status)
	
	var btn = Button.new()
	btn.name = "BtnPsychicDuel"
	btn.custom_minimum_size = Vector2(0, 36)
	btn.add_theme_font_size_override("font_size", 12)
	btn.text = "🔒 Completa Kanto"
	btn.disabled = true
	_apply_retro_button_style(btn, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
	btn.pressed.connect(func():
		if GameData.is_drag_scrolling():
			return
		_start_psychic_duel_event()
	)
	vbox.add_child(btn)
	_ensure_special_event_preview(duel_panel, GameData.ENRAGED_MEWTWO_BOSS_ID, Color(0.75, 0.35, 0.95))

func _update_psychic_duel_card_ui() -> void:
	_setup_psychic_duel_card()
	var duel_card = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardPsychicDuel")
	if not duel_card:
		return
	var d_status = duel_card.get_node_or_null("DuelVBox/DuelStatus") as Label
	var d_btn = duel_card.get_node_or_null("DuelVBox/BtnPsychicDuel") as Button
	var has_8_kanto = GameData.has_all_kanto_gym_badges()
	var is_duel_done = GameData.is_psychic_duel_completed()
	
	if not has_8_kanto:
		duel_card.modulate = Color(0.7, 0.7, 0.75, 0.8)
		if d_status:
			d_status.text = "🔒 Requiere Kanto (%d/8)" % GameData.get_kanto_gym_badges_count()
			d_status.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
		if d_btn:
			d_btn.disabled = true
			d_btn.text = "🔒 Bloqueado"
			_apply_retro_button_style(d_btn, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
	elif GameData.campaign_submode == "PSYCHIC_DUEL" and not GameData.psychic_duel_player_team_state.is_empty():
		duel_card.modulate = Color(1.0, 1.0, 1.0, 1.0)
		if d_status:
			d_status.text = "⚔️ Ronda %d/3" % GameData.psychic_duel_current_round
			d_status.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		if d_btn:
			d_btn.disabled = false
			d_btn.text = "⛺ Continuar (%d/3)" % GameData.psychic_duel_current_round
			_apply_retro_button_style(d_btn, Color(0.55, 0.20, 0.75), Color(0.75, 0.35, 0.95), true)
	elif is_duel_done:
		duel_card.modulate = Color(1.0, 1.0, 1.0, 1.0)
		if d_status:
			d_status.text = "🏆 Completado • 3 Rondas"
			d_status.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		if d_btn:
			d_btn.disabled = false
			d_btn.text = "🔮 Rejugar"
			_apply_retro_button_style(d_btn, Color(0.55, 0.20, 0.75), Color(0.75, 0.35, 0.95), true)
	else:
		duel_card.modulate = Color(1.0, 1.0, 1.0, 1.0)
		if d_status:
			d_status.text = "🔓 Disponible • 3 Rondas"
			d_status.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		if d_btn:
			d_btn.disabled = false
			d_btn.text = "🔮 Iniciar Duelo ➜"
			_apply_retro_button_style(d_btn, Color(0.55, 0.20, 0.75), Color(0.75, 0.35, 0.95), true)

func _start_psychic_duel_event() -> void:
	if not GameData.is_psychic_duel_unlocked():
		return
	if adventure_episodes_modal:
		adventure_episodes_modal.visible = false
	GameData.campaign_submode = "PSYCHIC_DUEL"
	if not GameData.psychic_duel_player_team_state.is_empty():
		update_campaign_ui()
		campaign_modal.visible = true
	else:
		open_team_select_for_campaign()

func update_adventure_regions_ui() -> void:
	if not is_inside_tree():
		return
	var is_sp = GameData.is_spanish()
	if regions_wallet_badge:
		regions_wallet_badge.text = "💰 %d G   |   💎 %d" % [GameData.campaign_gold, GameData.player_diamonds]
	var reg_desc = adventure_regions_modal.get_node_or_null("Box/Desc")
	if reg_desc:
		reg_desc.visible = false

	var card_kanto = get_node_or_null("AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionKanto")
	var card_johto = get_node_or_null("AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionJohto")
	var card_hoenn = get_node_or_null("AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionHoenn")
	var card_sinnoh = get_node_or_null("AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionSinnoh")
	var card_league = get_node_or_null("AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionLeague")

	_ensure_campaign_preview_banner(card_kanto, _get_campaign_preview_texture("res://assets/Kanto Booster Pack.PNG"), Color(0.30, 0.90, 0.55), 74.0)
	_ensure_campaign_preview_banner(card_johto, _get_campaign_preview_texture("res://assets/Johto Booster Pack.jpg"), Color(0.95, 0.72, 0.30), 74.0)
	_ensure_campaign_preview_banner(card_hoenn, _get_campaign_preview_texture("res://assets/Hoenn Booster Pack.jpg"), Color(0.30, 0.75, 1.0), 74.0)
	_ensure_campaign_preview_banner(card_sinnoh, _get_campaign_preview_texture("res://assets/Sinnoh Booster Pack.jpg"), Color(0.60, 0.82, 1.0), 74.0)
	_ensure_campaign_preview_banner(card_league, _get_campaign_preview_texture("res://assets/ui/campaign/preview_league.jpg"), Color(1.0, 0.82, 0.25), 78.0)

	# Ocultar descripciones largas y redundantes de cada región
	for p_path in [
		"AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionKanto/Margin/KantoVBox/KantoDesc",
		"AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionKanto/Margin/KantoVBox/KantoBadges",
		"AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionJohto/Margin/JohtoVBox/JohtoDesc",
		"AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionHoenn/Margin/HoennVBox/HoennDesc",
		"AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionSinnoh/Margin/SinnohVBox/SinnohDesc",
		"AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionLeague/Margin/LeagueVBox/LeagueDesc"
	]:
		var n = get_node_or_null(p_path)
		if n: n.visible = false

	var badges_count = GameData.get_earned_gym_badges_count()
	if kanto_status_lbl:
		kanto_status_lbl.text = ("🏅 %d/8 Medallas • 8 Episodios" if is_sp else "🏅 %d/8 Badges • 8 Episodes") % badges_count
		kanto_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3) if badges_count >= 8 else Color(0.4, 0.95, 0.65))
	if btn_enter_kanto:
		btn_enter_kanto.text = "🌲 Explorar Kanto ➜" if is_sp else "🌲 Explore Kanto ➜"

	if card_johto:
		card_johto.modulate = Color(1, 1, 1, 1)
	var johto_badges = GameData.get_johto_gym_badges_count()
	if johto_status_lbl:
		johto_status_lbl.text = ("🏅 %d/8 Medallas • 8 Episodios" if is_sp else "🏅 %d/8 Badges • 8 Episodes") % johto_badges
		johto_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3) if johto_badges >= 8 else Color(0.4, 0.95, 0.65))
	if btn_enter_johto:
		btn_enter_johto.disabled = false
		btn_enter_johto.text = "🍂 Explorar Johto ➜" if is_sp else "🍂 Explore Johto ➜"
		_apply_retro_button_style(btn_enter_johto, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)

	if card_hoenn:
		card_hoenn.modulate = Color(1, 1, 1, 1)
	var hoenn_status_lbl = get_node_or_null("AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionHoenn/Margin/HoennVBox/HoennStatus") as Label
	var hoenn_badges = GameData.get_hoenn_gym_badges_count()
	if hoenn_status_lbl:
		hoenn_status_lbl.text = ("🏅 %d/8 Medallas • 8 Episodios" if is_sp else "🏅 %d/8 Badges • 8 Episodes") % hoenn_badges
		hoenn_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3) if hoenn_badges >= 8 else Color(0.4, 0.95, 0.65))
	if btn_enter_hoenn:
		btn_enter_hoenn.disabled = false
		btn_enter_hoenn.text = "🌊 Explorar Hoenn ➜" if is_sp else "🌊 Explore Hoenn ➜"
		_apply_retro_button_style(btn_enter_hoenn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)

	if card_sinnoh:
		card_sinnoh.modulate = Color(1, 1, 1, 1)
	var sinnoh_status_lbl = get_node_or_null("AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionSinnoh/Margin/SinnohVBox/SinnohStatus") as Label
	var sinnoh_badges = GameData.get_sinnoh_gym_badges_count()
	if sinnoh_status_lbl:
		sinnoh_status_lbl.text = ("🏅 %d/8 Medallas • 8 Episodios" if is_sp else "🏅 %d/8 Badges • 8 Episodes") % sinnoh_badges
		sinnoh_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3) if sinnoh_badges >= 8 else Color(0.4, 0.95, 0.65))
	if btn_enter_sinnoh:
		btn_enter_sinnoh.disabled = false
		btn_enter_sinnoh.text = "❄️ Explorar Sinnoh ➜" if is_sp else "❄️ Explore Sinnoh ➜"
		_apply_retro_button_style(btn_enter_sinnoh, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		
	if btn_league_history:
		_apply_retro_button_style(btn_league_history, Color(0.25, 0.52, 0.60), Color(0.40, 0.85, 0.95), true)
	if league_status_lbl:
		var kanto_badges = GameData.get_earned_gym_badges_count()
		var league_title_lbl = get_node_or_null("AdventureRegionsModal/Box/RegionsScroll/RegionsVBox/CardRegionLeague/Margin/LeagueVBox/LeagueTitle") as Label
		if league_title_lbl:
			league_title_lbl.text = "🏆 " + ("Liga de Campeonato" if is_sp else "Championship League")
		var hof_count = GameData.championship_hall_of_fame.size()
		if GameData.has_all_regions_gym_badges():
			if card_league:
				card_league.modulate = Color(1, 1, 1, 1)
			var can_play_champ = GameData.can_play_championship_today()
			var has_in_progress = not GameData.championship_player_team_state.is_empty()
			if has_in_progress:
				var phase_str = ("vs Campeón" if is_sp else "vs Champion") if GameData.championship_match_number == GameData.CHAMPIONSHIP_TOTAL_MATCHES else ("Fase %d/%d" if is_sp else "Round %d/%d") % [GameData.championship_match_number, GameData.CHAMPIONSHIP_TOTAL_MATCHES]
				league_status_lbl.text = "⚔️ %s • 🏆 %d" % [phase_str, hof_count]
				league_status_lbl.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
				if btn_enter_league:
					btn_enter_league.disabled = false
					btn_enter_league.text = "🏆 " + ("Continuar Liga ➜" if is_sp else "Continue League ➜")
					_apply_retro_button_style(btn_enter_league, Color(0.85, 0.65, 0.15), Color(1.0, 0.85, 0.3), true)
			elif not can_play_champ:
				league_status_lbl.text = ("⏳ Completado hoy • 🏆 %d" if is_sp else "⏳ Done today • 🏆 %d") % hof_count
				league_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.7, 0.3))
				if btn_enter_league:
					btn_enter_league.disabled = false
					btn_enter_league.text = "🏆 " + ("Historial (Hecho hoy)" if is_sp else "History (Done today)")
					_apply_retro_button_style(btn_enter_league, Color(0.35, 0.65, 0.45), Color(0.5, 0.85, 0.6), true)
			else:
				league_status_lbl.text = ("🔓 5 Combates • 1/día • 🏆 %d" if is_sp else "🔓 5 Battles • 1/day • 🏆 %d") % hof_count
				league_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
				if btn_enter_league:
					btn_enter_league.disabled = false
					btn_enter_league.text = "🏆 " + ("Entrar a la Liga ➜" if is_sp else "Enter League ➜")
					_apply_retro_button_style(btn_enter_league, Color(0.85, 0.65, 0.15), Color(1.0, 0.85, 0.3), true)
		else:
			if card_league:
				card_league.modulate = Color(0.85, 0.85, 0.9, 0.8)
			league_status_lbl.text = "🔒 K %d/8 • J %d/8 • H %d/8 • S %d/8" % [kanto_badges, johto_badges, hoenn_badges, sinnoh_badges]
			league_status_lbl.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
			if btn_enter_league:
				btn_enter_league.disabled = true
				btn_enter_league.text = "🔒 " + ("Requiere 32 Medallas" if is_sp else "Requires 32 Badges")
				_apply_retro_button_style(btn_enter_league, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)

func _on_hub_adventure_pressed() -> void:
	if GameData.is_drag_scrolling():
		return
	if not GameData.is_tutorial_completed():
		_show_tutorial_prompt_for_locked_episode()
		return
	campaign_hub_modal.visible = false
	update_adventure_regions_ui()
	adventure_regions_modal.visible = true

func _on_select_tournament_pressed() -> void:
	if GameData.is_drag_scrolling():
		return
	campaign_hub_modal.visible = false
	GameData.campaign_submode = "TOURNAMENT"
	if GameData.campaign_player_team_state.is_empty():
		open_team_select_for_campaign()
	else:
		update_campaign_ui()
		campaign_modal.visible = true
		_check_and_run_camp_evolutions()

func _on_select_chaos_pressed() -> void:
	if GameData.is_drag_scrolling():
		return
	if not GameData.is_tutorial_completed():
		_show_tutorial_prompt_for_locked_episode()
		return
	if not GameData.can_play_chaos_odyssey_today() and GameData.chaos_player_team_state.is_empty():
		return
	campaign_hub_modal.visible = false
	GameData.campaign_submode = "CHAOS"
	if GameData.chaos_player_team_state.is_empty():
		open_team_select_for_campaign()
	else:
		update_campaign_ui()
		campaign_modal.visible = true
		_check_and_run_camp_evolutions()

func _on_select_championship_pressed() -> void:
	if GameData.is_drag_scrolling():
		return
	if not GameData.is_tutorial_completed():
		_show_tutorial_prompt_for_locked_episode()
		return
	if not GameData.has_all_regions_gym_badges():
		return
	if not GameData.can_play_championship_today() and GameData.championship_player_team_state.is_empty():
		return
	if adventure_regions_modal:
		adventure_regions_modal.visible = false
	campaign_hub_modal.visible = false
	GameData.is_campaign_mode = true
	GameData.campaign_submode = "CHAMPIONSHIP"
	if GameData.championship_player_team_state.is_empty():
		GameData.init_championship_league()
		open_team_select_for_campaign()
	else:
		update_campaign_ui()
		campaign_modal.visible = true

func _on_select_adventure_episode_pressed(episode_id: int) -> void:
	if GameData.is_drag_scrolling():
		return
	if not GameData.is_tutorial_completed():
		_show_tutorial_prompt_for_locked_episode()
		return
	if not GameData.is_adventure_episode_unlocked(episode_id):
		return
	adventure_episodes_modal.visible = false
	GameData.campaign_submode = "ADVENTURE"
	if GameData.adventure_current_episode != episode_id:
		GameData.reset_adventure_episode(episode_id)
	GameData.adventure_current_episode = episode_id
	if GameData.adventure_player_team_state.is_empty():
		open_team_select_for_campaign()
	else:
		update_campaign_ui()
		campaign_modal.visible = true
		_check_and_run_camp_evolutions()

func _on_select_adventure_ep1_pressed() -> void:
	if GameData.is_drag_scrolling():
		return
	_on_select_adventure_episode_pressed(1)

func _on_select_adventure_ep2_pressed() -> void:
	if GameData.is_drag_scrolling():
		return
	_on_select_adventure_episode_pressed(2)

func _on_select_adventure_ep3_pressed() -> void:
	if GameData.is_drag_scrolling():
		return
	_on_select_adventure_episode_pressed(3)

func _on_select_adventure_ep4_pressed() -> void:
	if GameData.is_drag_scrolling():
		return
	_on_select_adventure_episode_pressed(4)

func _on_select_adventure_ep5_pressed() -> void:
	if GameData.is_drag_scrolling():
		return
	if not GameData.is_tutorial_completed():
		_show_tutorial_prompt_for_locked_episode()
		return
	if not GameData.is_adventure_episode_unlocked(5):
		return
	adventure_episodes_modal.visible = false
	_open_adventure_ep5_routes_modal()

func _open_adventure_ep5_routes_modal() -> void:
	_setup_adventure_ep5_routes_modal()
	_refresh_adventure_ep5_routes_ui()
	adventure_ep5_routes_modal.visible = true

func _setup_adventure_ep5_routes_modal() -> void:
	if adventure_ep5_routes_modal != null:
		return
	adventure_ep5_routes_modal = Control.new()
	adventure_ep5_routes_modal.name = "AdventureEp5RoutesModal"
	adventure_ep5_routes_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	adventure_ep5_routes_modal.visible = false
	adventure_ep5_routes_modal.z_index = 45
	add_child(adventure_ep5_routes_modal)
	
	# Fondo sólido a pantalla completa (estilo nativo)
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.06, 0.08, 0.12, 1.0)
	adventure_ep5_routes_modal.add_child(bg)
	
	var vbox = VBoxContainer.new()
	vbox.name = "Ep5RoutesBox"
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 20.0
	vbox.offset_top = 28.0
	vbox.offset_right = -20.0
	vbox.offset_bottom = -20.0
	vbox.grow_horizontal = Control.GROW_DIRECTION_BOTH
	vbox.grow_vertical = Control.GROW_DIRECTION_BOTH
	vbox.add_theme_constant_override("separation", 10)
	adventure_ep5_routes_modal.add_child(vbox)
	
	var title_lbl = Label.new()
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.text = "🗺️ EPISODE V: REGIONAL OBJECTIVES"
	title_lbl.add_theme_font_size_override("font_size", 17)
	title_lbl.add_theme_color_override("font_color", Color("#FFD700"))
	vbox.add_child(title_lbl)
	
	var subtitle_lbl = Label.new()
	subtitle_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_lbl.text = "Select your target operation across Kanto:"
	subtitle_lbl.add_theme_font_size_override("font_size", 12)
	subtitle_lbl.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
	vbox.add_child(subtitle_lbl)
	
	var scroll = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	
	var routes_vbox = VBoxContainer.new()
	routes_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	routes_vbox.add_theme_constant_override("separation", 10)
	scroll.add_child(routes_vbox)
	
	var routes_def = [
		{
			"id": "rocket_hideout",
			"name": "Base Secreta del Team Rocket",
			"desc": "Infiltrate Team Rocket's underground base in Celadon and defeat Boss Giovanni!",
			"rewards": "%d Combates  |  Reward: 💎 20 Diamonds • Unlocks Tower & Gym" % GameData.get_adventure_route_stage_count(5, "rocket_hideout")
		},
		{
			"id": "pokemon_tower",
			"name": "Torre Pokémon (Lavender Town)",
			"desc": "Climb the haunted tower, calm the restless ghosts and free the possessed trainer!",
			"rewards": "%d Combates  |  Reward: 💎 15 Diamonds & 🎶 Poké Flute (Permanent Item)" % GameData.get_adventure_route_stage_count(5, "pokemon_tower")
		},
		{
			"id": "fuchsia_gym",
			"name": "Gimnasio de Koga (Fuchsia City)",
			"desc": "Challenge Ninja Master Koga and his toxic masters to win the Soul Badge!",
			"rewards": "%d Combates  |  Reward: 💎 15 Diamonds & 🏅 Soul Badge • Unlocks Ep. VI" % GameData.get_adventure_route_stage_count(5, "fuchsia_gym")
		}
	]
	
	for r in routes_def:
		var r_id = r["id"]
		var c_panel = PanelContainer.new()
		c_panel.name = "RouteCard_" + r_id
		var c_sb = StyleBoxFlat.new()
		c_sb.bg_color = Color(0.12, 0.17, 0.24, 0.95)
		c_sb.border_color = Color(0.25, 0.45, 0.60, 0.8)
		c_sb.set_border_width_all(1)
		c_sb.set_corner_radius_all(6)
		c_sb.content_margin_left = 12
		c_sb.content_margin_right = 12
		c_sb.content_margin_top = 10
		c_sb.content_margin_bottom = 10
		c_panel.add_theme_stylebox_override("panel", c_sb)
		routes_vbox.add_child(c_panel)
		
		var cvbox = VBoxContainer.new()
		cvbox.add_theme_constant_override("separation", 4)
		c_panel.add_child(cvbox)
		
		var r_title = Label.new()
		r_title.name = "Title"
		r_title.text = r["name"]
		r_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_title.add_theme_font_size_override("font_size", 14)
		r_title.add_theme_color_override("font_color", Color(1, 1, 1))
		cvbox.add_child(r_title)
		
		var r_desc = Label.new()
		r_desc.name = "Desc"
		r_desc.text = r["desc"]
		r_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_desc.add_theme_font_size_override("font_size", 11)
		r_desc.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
		cvbox.add_child(r_desc)
		
		var r_rew = Label.new()
		r_rew.name = "Rewards"
		r_rew.text = r["rewards"]
		r_rew.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_rew.add_theme_font_size_override("font_size", 11)
		r_rew.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		cvbox.add_child(r_rew)
		
		var r_status = Label.new()
		r_status.name = "Status"
		r_status.text = "Status: Ready"
		r_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_status.add_theme_font_size_override("font_size", 11)
		r_status.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		cvbox.add_child(r_status)
		
		var r_btn = Button.new()
		r_btn.name = "Btn"
		r_btn.custom_minimum_size = Vector2(0, 36)
		r_btn.add_theme_font_size_override("font_size", 12)
		r_btn.text = "Select Route"
		_apply_retro_button_style(r_btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		r_btn.pressed.connect(func():
			if GameData.is_drag_scrolling():
				return
			_on_select_adventure_ep5_route_pressed(r_id)
		)
		cvbox.add_child(r_btn)
		
		ep5_route_cards[r_id] = {
			"panel": c_panel,
			"title": r_title,
			"status": r_status,
			"rewards": r_rew,
			"btn": r_btn
		}
		
	var btn_close_routes = Button.new()
	btn_close_routes.name = "BtnCloseEp5Routes"
	btn_close_routes.custom_minimum_size = Vector2(0, 38)
	btn_close_routes.add_theme_font_size_override("font_size", 13)
	btn_close_routes.text = "⬅ Back to Episode Select"
	_apply_retro_button_style(btn_close_routes, Color(0.25, 0.52, 0.60), Color(0.40, 0.85, 0.95), false)
	btn_close_routes.pressed.connect(func():
		if GameData.is_drag_scrolling():
			return
		adventure_ep5_routes_modal.visible = false
		update_adventure_episodes_ui()
		adventure_episodes_modal.visible = true
	)
	vbox.add_child(btn_close_routes)

func _refresh_adventure_ep5_routes_ui() -> void:
	for r_id in ep5_route_cards.keys():
		var card = ep5_route_cards[r_id]
		var c_panel: PanelContainer = card["panel"]
		var lbl_title: Label = card["title"]
		var lbl_status: Label = card["status"]
		var btn: Button = card["btn"]
		var is_unlocked = GameData.is_adventure_ep5_route_unlocked(r_id)
		var is_cleared = GameData.is_adventure_ep5_route_completed(r_id)
		var is_in_progress = (GameData.adventure_current_episode == 5 and GameData.adventure_ep5_selected_route == r_id and not GameData.adventure_player_team_state.is_empty())
		
		c_panel.modulate = Color(1, 1, 1, 1) if is_unlocked else Color(0.7, 0.7, 0.75, 0.8)
		
		if not is_unlocked:
			lbl_title.text = "🔒 " + card["title"].text.replace("🔒 ", "")
			lbl_title.add_theme_color_override("font_color", Color(0.5, 0.6, 0.7))
			lbl_status.text = "Status: 🔒 Locked (Defeat Giovanni at Rocket Hideout first)"
			lbl_status.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
			btn.text = "🔒 Locked"
			btn.disabled = true
			_apply_retro_button_style(btn, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
		elif is_in_progress:
			var total_st = GameData.get_adventure_total_stages(5)
			lbl_title.text = card["title"].text.replace("🔒 ", "")
			lbl_title.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			lbl_status.text = "Status: In Progress (Stage %d/%d)" % [GameData.adventure_current_stage, total_st]
			lbl_status.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			btn.text = "⛺ Continue Operation (Camp)"
			btn.disabled = false
			_apply_retro_button_style(btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		elif is_cleared:
			lbl_title.text = card["title"].text.replace("🔒 ", "")
			lbl_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			lbl_status.text = "Status: 🏅 COMPLETED • Replayable"
			lbl_status.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			btn.text = "🗺️ Replay Operation"
			btn.disabled = false
			_apply_retro_button_style(btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		else:
			lbl_title.text = card["title"].text.replace("🔒 ", "")
			lbl_title.add_theme_color_override("font_color", Color(1, 1, 1))
			lbl_status.text = "Status: Ready to deploy"
			lbl_status.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
			btn.text = "🗺️ Embark on Route"
			btn.disabled = false
			_apply_retro_button_style(btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)

func _on_select_adventure_ep5_route_pressed(route_id: String) -> void:
	if not GameData.is_adventure_ep5_route_unlocked(route_id):
		return
	if adventure_ep5_routes_modal:
		adventure_ep5_routes_modal.visible = false
	adventure_episodes_modal.visible = false
	GameData.campaign_submode = "ADVENTURE"
	
	if GameData.adventure_current_episode == 5 and GameData.adventure_ep5_selected_route == route_id and not GameData.adventure_player_team_state.is_empty():
		update_campaign_ui()
		campaign_modal.visible = true
		_check_and_run_camp_evolutions()
	else:
		GameData.adventure_ep5_selected_route = route_id
		GameData.reset_adventure_episode(5)
		GameData.adventure_current_episode = 5
		open_team_select_for_campaign()

func _on_select_adventure_ep6_pressed() -> void:
	if GameData.is_drag_scrolling():
		return
	if not GameData.is_tutorial_completed():
		_show_tutorial_prompt_for_locked_episode()
		return
	if not GameData.is_adventure_episode_unlocked(6):
		return
	adventure_episodes_modal.visible = false
	_open_adventure_ep6_routes_modal()

func _open_adventure_ep6_routes_modal() -> void:
	_setup_adventure_ep6_routes_modal()
	_refresh_adventure_ep6_routes_ui()
	adventure_ep6_routes_modal.visible = true

func _setup_adventure_ep6_routes_modal() -> void:
	if adventure_ep6_routes_modal != null:
		return
	adventure_ep6_routes_modal = Control.new()
	adventure_ep6_routes_modal.name = "AdventureEp6RoutesModal"
	adventure_ep6_routes_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	adventure_ep6_routes_modal.visible = false
	adventure_ep6_routes_modal.z_index = 45
	add_child(adventure_ep6_routes_modal)
	
	# Fondo sólido a pantalla completa (estilo nativo)
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.06, 0.08, 0.12, 1.0)
	adventure_ep6_routes_modal.add_child(bg)
	
	var vbox = VBoxContainer.new()
	vbox.name = "Ep6RoutesBox"
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 20.0
	vbox.offset_top = 28.0
	vbox.offset_right = -20.0
	vbox.offset_bottom = -20.0
	vbox.grow_horizontal = Control.GROW_DIRECTION_BOTH
	vbox.grow_vertical = Control.GROW_DIRECTION_BOTH
	vbox.add_theme_constant_override("separation", 10)
	adventure_ep6_routes_modal.add_child(vbox)
	
	var title_lbl = Label.new()
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.text = "🗺️ EPISODE VI: REGIONAL OPERATIONS"
	title_lbl.add_theme_font_size_override("font_size", 17)
	title_lbl.add_theme_color_override("font_color", Color("#FFD700"))
	vbox.add_child(title_lbl)
	
	var subtitle_lbl = Label.new()
	subtitle_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_lbl.text = "Liberate Silph Co. skyscraper and confront Gym Leader Sabrina:"
	subtitle_lbl.add_theme_font_size_override("font_size", 12)
	subtitle_lbl.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
	vbox.add_child(subtitle_lbl)
	
	var scroll = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	
	var routes_vbox = VBoxContainer.new()
	routes_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	routes_vbox.add_theme_constant_override("separation", 10)
	scroll.add_child(routes_vbox)
	
	var c_silph = GameData.get_adventure_route_stage_count(6, "silph_co")
	var c_dojo = GameData.get_adventure_route_stage_count(6, "fighting_dojo")
	var c_saffron = GameData.get_adventure_route_stage_count(6, "saffron_gym")
	var routes_def = [
		{
			"id": "silph_co",
			"name": "Torre Silph S. A. (%d Combates)" % c_silph,
			"desc": "Infiltrate the 11-floor Silph Co. corporate skyscraper taken hostage by Team Rocket and defeat Boss Giovanni!",
			"rewards": "%d Combates  |  Reward: 💎 20 Diamonds • Unlocks Saffron Gym & PokéDojo" % c_silph
		},
		{
			"id": "fighting_dojo",
			"name": "PokéDojo de Ciudad Azafrán (%d Combates)" % c_dojo,
			"desc": "Challenge the black-belt masters of the Fighting Dojo and defeat Champion Koichi!",
			"rewards": "%d Combates  |  Reward: 💎 20 Diamonds & 🥋 Cartas Hitmonlee + Hitmonchan" % c_dojo
		},
		{
			"id": "saffron_gym",
			"name": "Gimnasio de Sabrina (%d Combates)" % c_saffron,
			"desc": "Step into the teleporter maze of Saffron Gym and challenge Psychic Master Sabrina!",
			"rewards": "%d Combates  |  Reward: 💎 20 Diamonds & 🏅 Marsh Badge • Unlocks Ep. VII" % c_saffron
		}
	]
	
	for r in routes_def:
		var r_id = r["id"]
		var c_panel = PanelContainer.new()
		c_panel.name = "RouteCard_" + r_id
		var c_sb = StyleBoxFlat.new()
		c_sb.bg_color = Color(0.12, 0.17, 0.24, 0.95)
		c_sb.border_color = Color(0.25, 0.45, 0.60, 0.8)
		c_sb.set_border_width_all(1)
		c_sb.set_corner_radius_all(6)
		c_sb.content_margin_left = 12
		c_sb.content_margin_right = 12
		c_sb.content_margin_top = 10
		c_sb.content_margin_bottom = 10
		c_panel.add_theme_stylebox_override("panel", c_sb)
		routes_vbox.add_child(c_panel)
		
		var cvbox = VBoxContainer.new()
		cvbox.add_theme_constant_override("separation", 4)
		c_panel.add_child(cvbox)
		
		var r_title = Label.new()
		r_title.name = "Title"
		r_title.text = r["name"]
		r_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_title.add_theme_font_size_override("font_size", 14)
		r_title.add_theme_color_override("font_color", Color(1, 1, 1))
		cvbox.add_child(r_title)
		
		var r_desc = Label.new()
		r_desc.name = "Desc"
		r_desc.text = r["desc"]
		r_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_desc.add_theme_font_size_override("font_size", 11)
		r_desc.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
		cvbox.add_child(r_desc)
		
		var r_rew = Label.new()
		r_rew.name = "Rewards"
		r_rew.text = r["rewards"]
		r_rew.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_rew.add_theme_font_size_override("font_size", 11)
		r_rew.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		cvbox.add_child(r_rew)
		
		var r_status = Label.new()
		r_status.name = "Status"
		r_status.text = "Status: Ready"
		r_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_status.add_theme_font_size_override("font_size", 11)
		r_status.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		cvbox.add_child(r_status)
		
		var r_btn = Button.new()
		r_btn.name = "Btn"
		r_btn.custom_minimum_size = Vector2(0, 36)
		r_btn.add_theme_font_size_override("font_size", 12)
		r_btn.text = "Select Route"
		_apply_retro_button_style(r_btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		r_btn.pressed.connect(func():
			if GameData.is_drag_scrolling():
				return
			_on_select_adventure_ep6_route_pressed(r_id)
		)
		cvbox.add_child(r_btn)
		
		ep6_route_cards[r_id] = {
			"panel": c_panel,
			"title": r_title,
			"status": r_status,
			"rewards": r_rew,
			"btn": r_btn
		}
		
	var btn_close_routes = Button.new()
	btn_close_routes.name = "BtnCloseEp6Routes"
	btn_close_routes.custom_minimum_size = Vector2(0, 38)
	btn_close_routes.add_theme_font_size_override("font_size", 13)
	btn_close_routes.text = "⬅ Back to Episode Select"
	_apply_retro_button_style(btn_close_routes, Color(0.25, 0.52, 0.60), Color(0.40, 0.85, 0.95), false)
	btn_close_routes.pressed.connect(func():
		if GameData.is_drag_scrolling():
			return
		adventure_ep6_routes_modal.visible = false
		update_adventure_episodes_ui()
		adventure_episodes_modal.visible = true
	)
	vbox.add_child(btn_close_routes)

func _refresh_adventure_ep6_routes_ui() -> void:
	for r_id in ep6_route_cards.keys():
		var card = ep6_route_cards[r_id]
		var c_panel: PanelContainer = card["panel"]
		var lbl_title: Label = card["title"]
		var lbl_status: Label = card["status"]
		var btn: Button = card["btn"]
		var is_unlocked = GameData.is_adventure_ep6_route_unlocked(r_id)
		var is_cleared = GameData.is_adventure_ep6_route_completed(r_id)
		var is_in_progress = (GameData.adventure_current_episode == 6 and GameData.adventure_ep6_selected_route == r_id and not GameData.adventure_player_team_state.is_empty())
		
		c_panel.modulate = Color(1, 1, 1, 1) if is_unlocked else Color(0.7, 0.7, 0.75, 0.8)
		
		if not is_unlocked:
			lbl_title.text = "🔒 " + card["title"].text.replace("🔒 ", "")
			lbl_title.add_theme_color_override("font_color", Color(0.5, 0.6, 0.7))
			lbl_status.text = "Status: 🔒 Locked (Defeat Giovanni at Silph Co. first)"
			lbl_status.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
			btn.text = "🔒 Locked"
			btn.disabled = true
			_apply_retro_button_style(btn, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
		elif is_in_progress:
			var total_st = GameData.get_adventure_total_stages(6)
			lbl_title.text = card["title"].text.replace("🔒 ", "")
			lbl_title.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			lbl_status.text = "Status: In Progress (Stage %d/%d)" % [GameData.adventure_current_stage, total_st]
			lbl_status.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			btn.text = "⛺ Continue Operation (Camp)"
			btn.disabled = false
			_apply_retro_button_style(btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		elif is_cleared:
			lbl_title.text = card["title"].text.replace("🔒 ", "")
			lbl_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			lbl_status.text = "Status: 🏅 COMPLETED • Replayable"
			lbl_status.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			btn.text = "🗺️ Replay Operation"
			btn.disabled = false
			_apply_retro_button_style(btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		else:
			lbl_title.text = card["title"].text.replace("🔒 ", "")
			lbl_title.add_theme_color_override("font_color", Color(1, 1, 1))
			lbl_status.text = "Status: Ready to deploy"
			lbl_status.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
			btn.text = "🗺️ Embark on Route"
			btn.disabled = false
			_apply_retro_button_style(btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)

func _on_select_adventure_ep6_route_pressed(route_id: String) -> void:
	if not GameData.is_adventure_ep6_route_unlocked(route_id):
		return
	if adventure_ep6_routes_modal:
		adventure_ep6_routes_modal.visible = false
	adventure_episodes_modal.visible = false
	GameData.campaign_submode = "ADVENTURE"
	
	if GameData.adventure_current_episode == 6 and GameData.adventure_ep6_selected_route == route_id and not GameData.adventure_player_team_state.is_empty():
		update_campaign_ui()
		campaign_modal.visible = true
		_check_and_run_camp_evolutions()
	else:
		GameData.adventure_ep6_selected_route = route_id
		GameData.reset_adventure_episode(6)
		GameData.adventure_current_episode = 6
		open_team_select_for_campaign()

func _on_select_adventure_ep7_pressed() -> void:
	if GameData.is_drag_scrolling():
		return
	if not GameData.is_tutorial_completed():
		_show_tutorial_prompt_for_locked_episode()
		return
	if not GameData.is_adventure_episode_unlocked(7):
		return
	adventure_episodes_modal.visible = false
	_open_adventure_ep7_routes_modal()

func _open_adventure_ep7_routes_modal() -> void:
	_setup_adventure_ep7_routes_modal()
	_refresh_adventure_ep7_routes_ui()
	adventure_ep7_routes_modal.visible = true

func _setup_adventure_ep7_routes_modal() -> void:
	if adventure_ep7_routes_modal != null:
		return
	adventure_ep7_routes_modal = Control.new()
	adventure_ep7_routes_modal.name = "AdventureEp7RoutesModal"
	adventure_ep7_routes_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	adventure_ep7_routes_modal.visible = false
	adventure_ep7_routes_modal.z_index = 45
	add_child(adventure_ep7_routes_modal)
	
	# Fondo sólido a pantalla completa (estilo nativo)
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.06, 0.08, 0.12, 1.0)
	adventure_ep7_routes_modal.add_child(bg)
	
	var vbox = VBoxContainer.new()
	vbox.name = "Ep7RoutesBox"
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 20.0
	vbox.offset_top = 28.0
	vbox.offset_right = -20.0
	vbox.offset_bottom = -20.0
	vbox.grow_horizontal = Control.GROW_DIRECTION_BOTH
	vbox.grow_vertical = Control.GROW_DIRECTION_BOTH
	vbox.add_theme_constant_override("separation", 10)
	adventure_ep7_routes_modal.add_child(vbox)
	
	var title_lbl = Label.new()
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.text = "🌋 EPISODE VII: CINNABAR OPERATIONS"
	title_lbl.add_theme_font_size_override("font_size", 17)
	title_lbl.add_theme_color_override("font_color", Color("#FFD700"))
	vbox.add_child(title_lbl)
	
	var subtitle_lbl = Label.new()
	subtitle_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_lbl.text = "Explore Pokémon Mansion and challenge Gym Leader Blaine in Cinnabar Gym:"
	subtitle_lbl.add_theme_font_size_override("font_size", 12)
	subtitle_lbl.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
	vbox.add_child(subtitle_lbl)
	
	var scroll = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	
	var routes_vbox = VBoxContainer.new()
	routes_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	routes_vbox.add_theme_constant_override("separation", 10)
	scroll.add_child(routes_vbox)
	
	var routes_def = [
		{
			"id": "pokemon_mansion",
			"name": "Mansión Pokémon (6 Combates)",
			"desc": "Explore the scorched ruined mansion on Cinnabar Island and battle researchers, Team Rocket and your Rival!",
			"rewards": "6 Combates  |  Reward: 💎 35 Diamonds • Unlocks Cinnabar Gym"
		},
		{
			"id": "blaine_gym",
			"name": "Gimnasio de Blaine (5 Combates)",
			"desc": "Answer the quiz questions and battle fiery champions to conquer the Volcano Badge!",
			"rewards": "5 Combates  |  Reward: 💎 35 Diamonds & 🏅 Volcano Badge (Final Clear!)"
		}
	]
	
	for r in routes_def:
		var r_id = r["id"]
		var c_panel = PanelContainer.new()
		c_panel.name = "RouteCard_" + r_id
		var c_sb = StyleBoxFlat.new()
		c_sb.bg_color = Color(0.12, 0.17, 0.24, 0.95)
		c_sb.border_color = Color(0.35, 0.40, 0.55, 0.8)
		c_sb.set_border_width_all(1)
		c_sb.set_corner_radius_all(6)
		c_sb.content_margin_left = 12
		c_sb.content_margin_right = 12
		c_sb.content_margin_top = 10
		c_sb.content_margin_bottom = 10
		c_panel.add_theme_stylebox_override("panel", c_sb)
		routes_vbox.add_child(c_panel)
		
		var cvbox = VBoxContainer.new()
		cvbox.add_theme_constant_override("separation", 4)
		c_panel.add_child(cvbox)
		
		var r_title = Label.new()
		r_title.name = "Title"
		r_title.text = r["name"]
		r_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_title.add_theme_font_size_override("font_size", 14)
		r_title.add_theme_color_override("font_color", Color(1, 1, 1))
		cvbox.add_child(r_title)
		
		var r_desc = Label.new()
		r_desc.name = "Desc"
		r_desc.text = r["desc"]
		r_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_desc.add_theme_font_size_override("font_size", 11)
		r_desc.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
		cvbox.add_child(r_desc)
		
		var r_rew = Label.new()
		r_rew.name = "Rewards"
		r_rew.text = r["rewards"]
		r_rew.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_rew.add_theme_font_size_override("font_size", 11)
		r_rew.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		cvbox.add_child(r_rew)
		
		var r_status = Label.new()
		r_status.name = "Status"
		r_status.text = "Status: Ready"
		r_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_status.add_theme_font_size_override("font_size", 11)
		r_status.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		cvbox.add_child(r_status)
		
		var r_btn = Button.new()
		r_btn.name = "Btn"
		r_btn.custom_minimum_size = Vector2(0, 36)
		r_btn.add_theme_font_size_override("font_size", 12)
		r_btn.text = "Select Route"
		_apply_retro_button_style(r_btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		r_btn.pressed.connect(func():
			if GameData.is_drag_scrolling():
				return
			_on_select_adventure_ep7_route_pressed(r_id)
		)
		cvbox.add_child(r_btn)
		
		ep7_route_cards[r_id] = {
			"panel": c_panel,
			"title": r_title,
			"status": r_status,
			"rewards": r_rew,
			"btn": r_btn
		}
		
	var btn_close_routes = Button.new()
	btn_close_routes.name = "BtnCloseEp7Routes"
	btn_close_routes.custom_minimum_size = Vector2(0, 36)
	btn_close_routes.text = "⬅ Return to Episodes"
	btn_close_routes.add_theme_font_size_override("font_size", 12)
	_apply_retro_button_style(btn_close_routes, Color(0.25, 0.52, 0.60), Color(0.40, 0.85, 0.95), false)
	btn_close_routes.pressed.connect(func():
		if GameData.is_drag_scrolling():
			return
		adventure_ep7_routes_modal.visible = false
		adventure_episodes_modal.visible = true
	)
	vbox.add_child(btn_close_routes)

func _refresh_adventure_ep7_routes_ui() -> void:
	for r_id in ep7_route_cards.keys():
		var card = ep7_route_cards[r_id]
		var lbl_title = card["title"] as Label
		var lbl_status = card["status"] as Label
		var btn = card["btn"] as Button
		
		var is_unlocked = GameData.is_adventure_ep7_route_unlocked(r_id)
		var is_cleared = GameData.is_adventure_ep7_route_completed(r_id)
		var is_in_progress = (GameData.adventure_current_episode == 7 and GameData.adventure_ep7_selected_route == r_id and not GameData.adventure_player_team_state.is_empty())
		
		if not is_unlocked:
			lbl_title.text = "🔒 " + card["title"].text.replace("🔒 ", "")
			lbl_title.add_theme_color_override("font_color", Color(0.55, 0.60, 0.70))
			lbl_status.text = "Status: 🔒 Locked (Explore Pokémon Mansion first)"
			lbl_status.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
			btn.text = "🔒 Locked"
			btn.disabled = true
			_apply_retro_button_style(btn, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
		elif is_in_progress:
			lbl_title.text = card["title"].text.replace("🔒 ", "")
			lbl_title.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			var total_st = GameData.get_adventure_total_stages(7)
			lbl_status.text = "Status: In Progress • Stage %d/%d" % [GameData.adventure_current_stage, total_st]
			lbl_status.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			btn.text = "⛺ Continue Camp"
			btn.disabled = false
			_apply_retro_button_style(btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		elif is_cleared:
			lbl_title.text = card["title"].text.replace("🔒 ", "")
			lbl_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			lbl_status.text = "Status: 🏅 Completed!"
			lbl_status.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			btn.text = "🔄 Replay Route"
			btn.disabled = false
			_apply_retro_button_style(btn, Color(0.25, 0.50, 0.75), Color(0.35, 0.75, 1.00), true)
		else:
			lbl_title.text = card["title"].text.replace("🔒 ", "")
			lbl_title.add_theme_color_override("font_color", Color(1, 1, 1))
			lbl_status.text = "Status: Ready to deploy"
			lbl_status.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
			btn.text = "🗺️ Embark on Route"
			btn.disabled = false
			_apply_retro_button_style(btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)

func _on_select_adventure_ep7_route_pressed(route_id: String) -> void:
	if not GameData.is_adventure_ep7_route_unlocked(route_id):
		return
	if adventure_ep7_routes_modal:
		adventure_ep7_routes_modal.visible = false
	adventure_episodes_modal.visible = false
	GameData.campaign_submode = "ADVENTURE"
	
	if GameData.adventure_current_episode == 7 and GameData.adventure_ep7_selected_route == route_id and not GameData.adventure_player_team_state.is_empty():
		update_campaign_ui()
		campaign_modal.visible = true
		_check_and_run_camp_evolutions()
	else:
		GameData.adventure_ep7_selected_route = route_id
		GameData.reset_adventure_episode(7)
		GameData.adventure_current_episode = 7
		open_team_select_for_campaign()

func _on_select_adventure_ep8_pressed() -> void:
	if GameData.is_drag_scrolling():
		return
	_on_select_adventure_episode_pressed(8)

# --- JOHTO CAMPAIGN MODAL & BRANCHING ROUTES ---

func _open_johto_episodes_modal() -> void:
	_setup_johto_episodes_modal()
	_refresh_johto_episodes_ui()
	johto_episodes_modal.visible = true

func _setup_johto_episodes_modal() -> void:
	if johto_episodes_modal != null:
		return
	johto_episodes_modal = Control.new()
	johto_episodes_modal.name = "JohtoEpisodesModal"
	johto_episodes_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	johto_episodes_modal.visible = false
	johto_episodes_modal.z_index = 45
	add_child(johto_episodes_modal)
	
	# Fondo sólido a pantalla completa (estilo nativo AdventureEpisodesModal)
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.06, 0.08, 0.12, 1.0)
	johto_episodes_modal.add_child(bg)
	
	var vbox = VBoxContainer.new()
	vbox.name = "JohtoEpisodesBox"
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 20.0
	vbox.offset_top = 28.0
	vbox.offset_right = -20.0
	vbox.offset_bottom = -20.0
	vbox.grow_horizontal = Control.GROW_DIRECTION_BOTH
	vbox.grow_vertical = Control.GROW_DIRECTION_BOTH
	vbox.add_theme_constant_override("separation", 8)
	johto_episodes_modal.add_child(vbox)
	
	var title_lbl = Label.new()
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.text = "🍂 JOHTO CAMPAIGN: EPISODES & GYMS"
	title_lbl.add_theme_font_size_override("font_size", 16)
	title_lbl.add_theme_color_override("font_color", Color(0.95, 0.75, 0.35))
	vbox.add_child(title_lbl)
	
	var subtitle_lbl = Label.new()
	subtitle_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_lbl.text = "Embark on the 8 Gym Challenges of Johto & defeat the Lake of Rage Boss!"
	subtitle_lbl.add_theme_font_size_override("font_size", 11)
	subtitle_lbl.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
	vbox.add_child(subtitle_lbl)
	
	if subtitle_lbl:
		subtitle_lbl.visible = false
	var wallet_lbl = Label.new()
	wallet_lbl.name = "JohtoWalletBadge"
	wallet_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wallet_lbl.text = "💰 %d G   |   💎 %d" % [GameData.campaign_gold, GameData.player_diamonds]
	wallet_lbl.add_theme_font_size_override("font_size", 12)
	wallet_lbl.add_theme_color_override("font_color", Color("#FFD700"))
	vbox.add_child(wallet_lbl)
	
	var scroll = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	
	var ep_vbox = VBoxContainer.new()
	ep_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ep_vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(ep_vbox)
	
	var johto_ep_list = [
		{
			"id": 101,
			"title": "Episodio I: Falkner y la Medalla Céfiro",
			"desc": "Visita Ciudad Malvalona y asciende la Torre Bellsprout antes de retar al Líder Falkner y sus aves en el Gimnasio Malvalona.",
			"rewards": "%d Combates  |  Recompensas: 💎 %d Diamantes & 🏅 Medalla Céfiro" % [GameData.get_adventure_episode_total_stages_all_routes(101), GameData.get_adventure_episode_total_diamonds(101)],
			"is_branching": false
		},
		{
			"id": 102,
			"title": "Episodio II: Bugsy y la Medalla Colmena",
			"desc": "Salva a los Slowpoke en el Pozo Slowpoke del Pueblo Azalea y enfrenta a los expertos en tipo Bicho de Bugsy.",
			"rewards": "%d Combates  |  Recompensas: 💎 %d Diamantes & 🏅 Medalla Colmena" % [GameData.get_adventure_episode_total_stages_all_routes(102), GameData.get_adventure_episode_total_diamonds(102)],
			"is_branching": false
		},
		{
			"id": 103,
			"title": "Episodio III: Whitney y la Medalla Planicie",
			"desc": "Llega a la bulliciosa Ciudad Trigal y enfréntate a la temible Whitney y su imparable Miltank desenrollado.",
			"rewards": "%d Combates  |  Recompensas: 💎 %d Diamantes & 🏅 Medalla Planicie" % [GameData.get_adventure_episode_total_stages_all_routes(103), GameData.get_adventure_episode_total_diamonds(103)],
			"is_branching": false
		},
		{
			"id": 104,
			"title": "Episodio IV: Morty y la Medalla Niebla",
			"desc": "Explora Ciudad Iris, sus torres milenarias y supera el misterioso Gimnasio Fantasma del Líder Morty.",
			"rewards": "%d Combates  |  Recompensas: 💎 %d Diamantes & 🏅 Medalla Niebla" % [GameData.get_adventure_episode_total_stages_all_routes(104), GameData.get_adventure_episode_total_diamonds(104)],
			"is_branching": false
		},
		{
			"id": 105,
			"title": "Episodio V: Chuck y la Medalla Tormenta",
			"desc": "Navega hacia las costas de Ciudad Orquídea y reta al maestro de las artes marciales Chuck bajo su cascada.",
			"rewards": "%d Combates  |  Recompensas: 💎 %d Diamantes & 🏅 Medalla Tormenta" % [GameData.get_adventure_episode_total_stages_all_routes(105), GameData.get_adventure_episode_total_diamonds(105)],
			"is_branching": false
		},
		{
			"id": 106,
			"title": "Episodio VI: Jasmine y la Medalla Mineral",
			"desc": "Rutas de Operación: Investiga el Subterráneo de Trigal, libera la Torre de Radio y desafía a Jasmine y su colosal Steelix.",
			"rewards": "3 Rutas (%d Combates)  |  Recompensas: 💎 %d Diamantes & 🏅 Medalla Mineral" % [GameData.get_adventure_episode_total_stages_all_routes(106), GameData.get_adventure_episode_total_diamonds(106)],
			"is_branching": true
		},
		{
			"id": 107,
			"title": "Episodio VII: Pryce y la Medalla Glaciar",
			"desc": "Rutas de Operación: Desmantela la base secreta de Team Rocket junto al Campeón Lance y conquista el Gimnasio de Pueblo Caoba.",
			"rewards": "2 Rutas (%d Combates)  |  Recompensas: 💎 %d Diamantes & 🏅 Medalla Glaciar" % [GameData.get_adventure_episode_total_stages_all_routes(107), GameData.get_adventure_episode_total_diamonds(107)],
			"is_branching": true
		},
		{
			"id": 108,
			"title": "Episodio VIII: Clair y la Medalla Creciente",
			"desc": "Rutas de Operación: Atraviesa la Ruta Helada, derrota a la maestra de dragones Clair y supera la prueba final en la Guarida Dragón.",
			"rewards": "3 Rutas (%d Combates)  |  Recompensas: 💎 %d Diamantes & 🏅 Medalla Creciente (Rising Badge)" % [GameData.get_adventure_episode_total_stages_all_routes(108), GameData.get_adventure_episode_total_diamonds(108)],
			"is_branching": true
		}
	]
	
	for ep in johto_ep_list:
		var ep_id: int = int(ep["id"])
		var c_panel = PanelContainer.new()
		c_panel.name = "CardJohtoEp%d" % ep_id
		var c_sb = StyleBoxFlat.new()
		c_sb.bg_color = Color(0.12, 0.17, 0.24, 0.95)
		c_sb.border_color = Color(0.35, 0.40, 0.55, 0.8)
		c_sb.set_border_width_all(1)
		c_sb.set_corner_radius_all(6)
		c_sb.content_margin_left = 12
		c_sb.content_margin_right = 12
		c_sb.content_margin_top = 8
		c_sb.content_margin_bottom = 8
		c_panel.add_theme_stylebox_override("panel", c_sb)
		ep_vbox.add_child(c_panel)
		
		var cvbox = VBoxContainer.new()
		cvbox.add_theme_constant_override("separation", 3)
		c_panel.add_child(cvbox)
		
		var ep_title = Label.new()
		ep_title.text = ep["title"]
		ep_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ep_title.add_theme_font_size_override("font_size", 13)
		ep_title.add_theme_color_override("font_color", Color(1, 1, 1))
		cvbox.add_child(ep_title)
		
		var ep_desc = Label.new()
		ep_desc.text = ep["desc"]
		ep_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ep_desc.add_theme_font_size_override("font_size", 11)
		ep_desc.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
		cvbox.add_child(ep_desc)
		
		var ep_rew = Label.new()
		ep_rew.text = ep["rewards"]
		ep_rew.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ep_rew.add_theme_font_size_override("font_size", 11)
		ep_rew.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		cvbox.add_child(ep_rew)
		
		var ep_status = Label.new()
		ep_status.text = "Status: Ready"
		ep_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ep_status.add_theme_font_size_override("font_size", 11)
		ep_status.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		cvbox.add_child(ep_status)
		
		var ep_btn = Button.new()
		ep_btn.custom_minimum_size = Vector2(0, 34)
		ep_btn.add_theme_font_size_override("font_size", 12)
		ep_btn.text = "Embark"
		_apply_retro_button_style(ep_btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		if ep["is_branching"]:
			ep_btn.pressed.connect(func():
				if GameData.is_drag_scrolling():
					return
				_open_johto_branching_routes_modal(ep_id)
			)
		else:
			ep_btn.pressed.connect(func():
				if GameData.is_drag_scrolling():
					return
				_on_select_johto_episode_pressed(ep_id)
			)
		cvbox.add_child(ep_btn)
		
		johto_episode_cards[ep_id] = {
			"panel": c_panel,
			"title": ep_title,
			"desc": ep_desc,
			"rewards": ep_rew,
			"status": ep_status,
			"btn": ep_btn,
			"is_branching": ep["is_branching"]
		}
		
	# --- Special Event Card: El Lago de la Furia ---
	var lake_panel = PanelContainer.new()
	lake_panel.name = "CardLakeOfRage"
	var lake_sb = StyleBoxFlat.new()
	lake_sb.bg_color = Color(0.18, 0.08, 0.10, 0.95)
	lake_sb.border_color = Color(0.95, 0.25, 0.25, 0.9)
	lake_sb.set_border_width_all(2)
	lake_sb.set_corner_radius_all(6)
	lake_sb.content_margin_left = 12
	lake_sb.content_margin_right = 12
	lake_sb.content_margin_top = 8
	lake_sb.content_margin_bottom = 8
	lake_panel.add_theme_stylebox_override("panel", lake_sb)
	ep_vbox.add_child(lake_panel)
	
	var lake_vbox = VBoxContainer.new()
	lake_vbox.add_theme_constant_override("separation", 3)
	lake_panel.add_child(lake_vbox)
	
	var lake_title = Label.new()
	lake_title.text = "🌊 EVENTO ESPECIAL: EL LAGO DE LA FURIA"
	lake_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lake_title.add_theme_font_size_override("font_size", 13)
	lake_title.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35))
	lake_vbox.add_child(lake_title)
	
	var lake_desc = Label.new()
	lake_desc.text = "¡Un Gyarados Rojo colosal ha despertado enfurecido! Desafía al poderoso jefe (260 HP) con tus mejores Pokémon (¡incluyendo Legendarios y Evoluciones!)."
	lake_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lake_desc.add_theme_font_size_override("font_size", 11)
	lake_desc.add_theme_color_override("font_color", Color(0.85, 0.8, 0.85))
	lake_vbox.add_child(lake_desc)
	
	var lake_rew = Label.new()
	lake_rew.text = "👑 Recompensa Exclusiva: Carta de Gyarados Rojo (ID 494) + 💎 %d Diamantes" % GameData.LAKE_OF_RAGE_REWARD_DIAMONDS
	lake_rew.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lake_rew.add_theme_font_size_override("font_size", 11)
	lake_rew.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	lake_vbox.add_child(lake_rew)
	
	var lake_status = Label.new()
	lake_status.text = "Status: Locked"
	lake_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lake_status.add_theme_font_size_override("font_size", 11)
	lake_status.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
	lake_vbox.add_child(lake_status)
	
	var lake_btn = Button.new()
	lake_btn.custom_minimum_size = Vector2(0, 36)
	lake_btn.add_theme_font_size_override("font_size", 12)
	lake_btn.text = "🔒 Bloqueado (Completa Johto)"
	lake_btn.disabled = true
	_apply_retro_button_style(lake_btn, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
	lake_btn.pressed.connect(func():
		if GameData.is_drag_scrolling():
			return
		_start_lake_of_rage_event()
	)
	lake_vbox.add_child(lake_btn)
	
	johto_lake_of_rage_card = {
		"panel": lake_panel,
		"title": lake_title,
		"desc": lake_desc,
		"rewards": lake_rew,
		"status": lake_status,
		"btn": lake_btn
	}
	
	# --- Special Event Card: El Vuelo Celestial ---
	var celestial_panel = PanelContainer.new()
	celestial_panel.name = "CardCelestialFlight"
	var celestial_sb = StyleBoxFlat.new()
	celestial_sb.bg_color = Color(0.10, 0.12, 0.22, 0.95)
	celestial_sb.border_color = Color(0.35, 0.70, 0.95, 0.9)
	celestial_sb.set_border_width_all(2)
	celestial_sb.set_corner_radius_all(6)
	celestial_sb.content_margin_left = 12
	celestial_sb.content_margin_right = 12
	celestial_sb.content_margin_top = 8
	celestial_sb.content_margin_bottom = 8
	celestial_panel.add_theme_stylebox_override("panel", celestial_sb)
	ep_vbox.add_child(celestial_panel)
	
	var celestial_vbox = VBoxContainer.new()
	celestial_vbox.add_theme_constant_override("separation", 3)
	celestial_panel.add_child(celestial_vbox)
	
	var celestial_title = Label.new()
	celestial_title.text = "🪽 EVENTO ESPECIAL: EL VUELO CELESTIAL"
	celestial_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	celestial_title.add_theme_font_size_override("font_size", 13)
	celestial_title.add_theme_color_override("font_color", Color(0.45, 0.85, 1.0))
	celestial_vbox.add_child(celestial_title)
	
	var celestial_desc = Label.new()
	celestial_desc.text = "¡Un combate en 3 rondas en las alturas celestiales! Desafía al Trío Alado, a las Aves Legendarias y a los Señores Celestiales Lugia & Ho-Oh (con su Boss Skill: Ira Celestial). Se permiten Legendarios y Evoluciones."
	celestial_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	celestial_desc.add_theme_font_size_override("font_size", 11)
	celestial_desc.add_theme_color_override("font_color", Color(0.85, 0.90, 0.95))
	celestial_vbox.add_child(celestial_desc)
	
	var celestial_rew = Label.new()
	celestial_rew.text = "👑 Recompensa 1ª Victoria: 💎 %d Diamantes + ⚡ Garra Rápida (25%% prob. de atacar primero)" % GameData.CELESTIAL_FLIGHT_REWARD_DIAMONDS
	celestial_rew.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	celestial_rew.add_theme_font_size_override("font_size", 11)
	celestial_rew.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	celestial_vbox.add_child(celestial_rew)
	
	var celestial_status = Label.new()
	celestial_status.text = "Status: Locked"
	celestial_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	celestial_status.add_theme_font_size_override("font_size", 11)
	celestial_status.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
	celestial_vbox.add_child(celestial_status)
	
	var celestial_btn = Button.new()
	celestial_btn.custom_minimum_size = Vector2(0, 36)
	celestial_btn.add_theme_font_size_override("font_size", 12)
	celestial_btn.text = "🔒 Bloqueado (Completa Johto)"
	celestial_btn.disabled = true
	_apply_retro_button_style(celestial_btn, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
	celestial_btn.pressed.connect(func():
		if GameData.is_drag_scrolling():
			return
		_start_celestial_flight_event()
	)
	celestial_vbox.add_child(celestial_btn)
	
	johto_celestial_flight_card = {
		"panel": celestial_panel,
		"title": celestial_title,
		"desc": celestial_desc,
		"rewards": celestial_rew,
		"status": celestial_status,
		"btn": celestial_btn
	}
	
	var btn_close = Button.new()
	btn_close.name = "BtnCloseJohtoEpisodes"
	btn_close.custom_minimum_size = Vector2(0, 36)
	btn_close.text = "⬅ Return to Regions"
	btn_close.add_theme_font_size_override("font_size", 12)
	_apply_retro_button_style(btn_close, Color(0.25, 0.52, 0.60), Color(0.40, 0.85, 0.95), false)
	btn_close.pressed.connect(func():
		if GameData.is_drag_scrolling():
			return
		johto_episodes_modal.visible = false
		update_adventure_regions_ui()
		adventure_regions_modal.visible = true
	)
	vbox.add_child(btn_close)

func _refresh_johto_episodes_ui() -> void:
	if johto_episodes_modal == null:
		return
	var is_sp = GameData.is_spanish()
	var wallet_lbl = johto_episodes_modal.find_child("JohtoWalletBadge", true, false) as Label
	if wallet_lbl:
		wallet_lbl.text = "💰 %d G   |   💎 %d" % [GameData.campaign_gold, GameData.player_diamonds]
		
	for ep_id in johto_episode_cards.keys():
		var card = johto_episode_cards[ep_id]
		var is_unlocked = GameData.is_adventure_episode_unlocked(ep_id)
		var is_completed = GameData.is_adventure_episode_completed(ep_id)
		var is_branching = bool(card.get("is_branching", false))
		var is_in_progress = (GameData.adventure_current_episode == ep_id and not GameData.adventure_player_team_state.is_empty())
		
		var lbl_title = card["title"] as Label
		var lbl_status = card["status"] as Label
		var btn = card["btn"] as Button
		var panel = card["panel"] as PanelContainer
		_ensure_episode_card_badge_icon(panel, ep_id)
		var card_desc = card.get("desc", null) as Label
		if card_desc: card_desc.visible = false
		var card_rew = card.get("rewards", null) as Label
		if card_rew:
			var tot_st = GameData.get_adventure_episode_total_stages_all_routes(ep_id)
			var tot_dia = GameData.get_adventure_episode_total_diamonds(ep_id)
			card_rew.text = ("⚔️ %d Combates  •  💎 %d" if is_sp else "⚔️ %d Battles  •  💎 %d") % [tot_st, tot_dia]
		
		if not is_unlocked:
			panel.modulate = Color(0.7, 0.7, 0.75, 0.8)
			lbl_title.add_theme_color_override("font_color", Color(0.5, 0.6, 0.7))
			lbl_status.text = "🔒 Bloqueado" if is_sp else "🔒 Locked"
			lbl_status.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
			btn.text = "🔒 Bloqueado" if is_sp else "🔒 Locked"
			btn.disabled = true
			_apply_retro_button_style(btn, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
		elif is_in_progress:
			panel.modulate = Color(1, 1, 1, 1)
			lbl_title.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			var total = GameData.get_adventure_total_stages(ep_id)
			lbl_status.text = ("⚔️ En curso (%d/%d)" if is_sp else "⚔️ In Progress (%d/%d)") % [GameData.adventure_current_stage, total]
			lbl_status.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			btn.text = "⛺ Continuar" if is_sp else "⛺ Continue"
			btn.disabled = false
			_apply_retro_button_style(btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		elif is_completed:
			panel.modulate = Color(1, 1, 1, 1)
			lbl_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			lbl_status.text = "🏅 Completado" if is_sp else "🏅 Completed"
			btn.text = ("🗺️ Rutas" if is_branching else "🔄 Rejugar") if is_sp else ("🗺️ Routes" if is_branching else "🔄 Replay")
			lbl_status.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			btn.disabled = false
			_apply_retro_button_style(btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		else:
			panel.modulate = Color(1, 1, 1, 1)
			lbl_title.add_theme_color_override("font_color", Color(1, 1, 1))
			lbl_status.text = "🔓 Listo" if is_sp else "🔓 Ready"
			btn.text = ("🗺️ Ver Rutas" if is_branching else "⚔️ Jugar") if is_sp else ("🗺️ Routes" if is_branching else "⚔️ Play")
			lbl_status.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
			btn.disabled = false
			_apply_retro_button_style(btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
			
	# Update Lake of Rage Card
	if not johto_lake_of_rage_card.is_empty():
		var l_status = johto_lake_of_rage_card["status"] as Label
		var l_btn = johto_lake_of_rage_card["btn"] as Button
		var l_panel = johto_lake_of_rage_card["panel"] as PanelContainer
		_ensure_special_event_preview(l_panel, GameData.RED_GYARADOS_BOSS_ID, Color(0.90, 0.25, 0.25))
		for c in l_panel.find_children("*", "Label", true, false):
			if c != l_status and c.text.length() > 75:
				c.visible = false
		var has_8_badges = GameData.has_all_johto_gym_badges()
		var is_lake_done = GameData.is_lake_of_rage_completed()
		if not has_8_badges:
			l_panel.modulate = Color(0.7, 0.7, 0.75, 0.8)
			l_status.text = ("🔒 Requiere Johto (%d/8)" if is_sp else "🔒 Requires Johto (%d/8)") % GameData.get_johto_gym_badges_count()
			l_status.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
			l_btn.text = "🔒 Bloqueado" if is_sp else "🔒 Locked"
			l_btn.disabled = true
			_apply_retro_button_style(l_btn, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
		elif is_lake_done:
			l_panel.modulate = Color(0.85, 0.85, 0.9, 0.9)
			l_status.text = "🏅 Completado • Gyarados Rojo" if is_sp else "🏅 Completed • Red Gyarados"
			l_status.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			l_btn.text = "🏅 Completado" if is_sp else "🏅 Cleared"
			l_btn.disabled = true
			_apply_retro_button_style(l_btn, Color(0.25, 0.35, 0.30), Color(0.35, 0.45, 0.40), false)
		else:
			l_panel.modulate = Color(1, 1, 1, 1)
			l_status.text = "⚡ Boss 260 HP • 💎 50 + Carta"
			l_status.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			l_btn.text = "🌊 Desafiar Boss ➜" if is_sp else "🌊 Challenge Boss ➜"
			l_btn.disabled = false
			_apply_retro_button_style(l_btn, Color(0.75, 0.20, 0.20), Color(0.95, 0.4, 0.35), true)

	# Update Celestial Flight Card
	if not johto_celestial_flight_card.is_empty():
		var c_status = johto_celestial_flight_card["status"] as Label
		var c_btn = johto_celestial_flight_card["btn"] as Button
		var c_panel = johto_celestial_flight_card["panel"] as PanelContainer
		_ensure_special_event_preview(c_panel, GameData.CELESTIAL_LUGIA_BOSS_ID, Color(0.30, 0.72, 0.95))
		for c in c_panel.find_children("*", "Label", true, false):
			if c != c_status and c.text.length() > 75:
				c.visible = false
		var has_8_badges = GameData.has_all_johto_gym_badges()
		var is_celestial_done = GameData.is_celestial_flight_completed()
		if not has_8_badges:
			c_panel.modulate = Color(0.7, 0.7, 0.75, 0.8)
			c_status.text = ("🔒 Requiere Johto (%d/8)" if is_sp else "🔒 Requires Johto (%d/8)") % GameData.get_johto_gym_badges_count()
			c_status.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
			c_btn.text = "🔒 Bloqueado" if is_sp else "🔒 Locked"
			c_btn.disabled = true
			_apply_retro_button_style(c_btn, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
		elif GameData.campaign_submode == "CELESTIAL_FLIGHT" and not GameData.celestial_flight_player_team_state.is_empty():
			c_panel.modulate = Color(1.0, 1.0, 1.0, 1.0)
			c_status.text = ("⚔️ Ronda %d/3" if is_sp else "⚔️ Round %d/3") % GameData.celestial_flight_current_round
			c_status.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			c_btn.text = ("⛺ Continuar (%d/3)" if is_sp else "⛺ Continue (%d/3)") % GameData.celestial_flight_current_round
			c_btn.disabled = false
			_apply_retro_button_style(c_btn, Color(0.20, 0.55, 0.75), Color(0.35, 0.75, 0.95), true)
		elif is_celestial_done:
			c_panel.modulate = Color(1.0, 1.0, 1.0, 1.0)
			c_status.text = "🏆 Completado • 3 Rondas" if is_sp else "🏆 Completed • 3 Rounds"
			c_status.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			c_btn.text = "🪽 Rejugar" if is_sp else "🪽 Replay"
			c_btn.disabled = false
			_apply_retro_button_style(c_btn, Color(0.20, 0.55, 0.75), Color(0.35, 0.75, 0.95), true)
		else:
			c_panel.modulate = Color(1.0, 1.0, 1.0, 1.0)
			c_status.text = "🔓 3 Rondas • 💎 50 + Garra Rápida"
			c_status.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			c_btn.text = "🪽 Iniciar Vuelo ➜" if is_sp else "🪽 Start Flight ➜"
			c_btn.disabled = false
			_apply_retro_button_style(c_btn, Color(0.20, 0.55, 0.75), Color(0.35, 0.75, 0.95), true)

func _start_celestial_flight_event() -> void:
	if not GameData.is_celestial_flight_unlocked():
		return
	if johto_episodes_modal:
		johto_episodes_modal.visible = false
	GameData.campaign_submode = "CELESTIAL_FLIGHT"
	if not GameData.celestial_flight_player_team_state.is_empty():
		update_campaign_ui()
		campaign_modal.visible = true
	else:
		open_team_select_for_campaign()

func _on_select_johto_episode_pressed(episode_id: int) -> void:
	if GameData.is_drag_scrolling():
		return
	if not GameData.is_tutorial_completed():
		_show_tutorial_prompt_for_locked_episode()
		return
	if not GameData.is_adventure_episode_unlocked(episode_id):
		return
	if johto_episodes_modal:
		johto_episodes_modal.visible = false
	GameData.campaign_submode = "ADVENTURE"
	GameData.adventure_selected_region = "JOHTO"
	if GameData.adventure_current_episode != episode_id:
		GameData.reset_adventure_episode(episode_id)
	GameData.adventure_current_episode = episode_id
	if GameData.adventure_player_team_state.is_empty():
		open_team_select_for_campaign()
	else:
		update_campaign_ui()
		campaign_modal.visible = true
		_check_and_run_camp_evolutions()

func _start_lake_of_rage_event() -> void:
	if not GameData.is_lake_of_rage_unlocked():
		return
	if johto_episodes_modal:
		johto_episodes_modal.visible = false
	GameData.campaign_submode = "LAKE_OF_RAGE"
	open_team_select_for_campaign()

func _open_johto_branching_routes_modal(ep_id: int) -> void:
	johto_current_routes_ep = ep_id
	_setup_johto_routes_modal()
	_refresh_johto_routes_ui(ep_id)
	if johto_episodes_modal:
		johto_episodes_modal.visible = false
	johto_routes_modal.visible = true

func _setup_johto_routes_modal() -> void:
	if johto_routes_modal != null:
		return
	johto_routes_modal = Control.new()
	johto_routes_modal.name = "JohtoRoutesModal"
	johto_routes_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	johto_routes_modal.visible = false
	johto_routes_modal.z_index = 50
	add_child(johto_routes_modal)
	
	# Fondo sólido a pantalla completa (estilo nativo)
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.06, 0.08, 0.12, 1.0)
	johto_routes_modal.add_child(bg)
	
	var vbox = VBoxContainer.new()
	vbox.name = "JohtoRoutesBox"
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 20.0
	vbox.offset_top = 28.0
	vbox.offset_right = -20.0
	vbox.offset_bottom = -20.0
	vbox.grow_horizontal = Control.GROW_DIRECTION_BOTH
	vbox.grow_vertical = Control.GROW_DIRECTION_BOTH
	vbox.add_theme_constant_override("separation", 8)
	johto_routes_modal.add_child(vbox)
	
	johto_routes_title_lbl = Label.new()
	johto_routes_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	johto_routes_title_lbl.text = "🗺️ JOHTO ROUTES"
	johto_routes_title_lbl.add_theme_font_size_override("font_size", 16)
	johto_routes_title_lbl.add_theme_color_override("font_color", Color(0.95, 0.75, 0.35))
	vbox.add_child(johto_routes_title_lbl)
	
	johto_routes_subtitle_lbl = Label.new()
	johto_routes_subtitle_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	johto_routes_subtitle_lbl.text = "Select an operational sector to deploy your team:"
	johto_routes_subtitle_lbl.add_theme_font_size_override("font_size", 11)
	johto_routes_subtitle_lbl.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
	vbox.add_child(johto_routes_subtitle_lbl)
	
	var scroll = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	
	johto_routes_scroll_vbox = VBoxContainer.new()
	johto_routes_scroll_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	johto_routes_scroll_vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(johto_routes_scroll_vbox)
	
	var btn_close = Button.new()
	btn_close.name = "BtnCloseJohtoRoutes"
	btn_close.custom_minimum_size = Vector2(0, 40)
	btn_close.text = "⬅ Return to Johto Episodes"
	btn_close.add_theme_font_size_override("font_size", 12)
	_apply_retro_button_style(btn_close, Color(0.25, 0.52, 0.60), Color(0.40, 0.85, 0.95), false)
	btn_close.pressed.connect(func():
		if GameData.is_drag_scrolling():
			return
		johto_routes_modal.visible = false
		_open_johto_episodes_modal()
	)
	vbox.add_child(btn_close)

func _refresh_johto_routes_ui(ep_id: int) -> void:
	if johto_routes_scroll_vbox == null:
		return
	for child in johto_routes_scroll_vbox.get_children():
		johto_routes_scroll_vbox.remove_child(child)
		child.queue_free()
	johto_routes_cards.clear()
	
	var _fmt_combates := func(n: int) -> String:
		return "1 Combate" if n == 1 else "%d Combates" % n
	var routes_def = []
	if ep_id == 106:
		johto_routes_title_lbl.text = "🔩 EPISODIO VI: OPERACIONES DE OLIVO Y TRIGAL"
		johto_routes_subtitle_lbl.text = "Investiga los sabotajes del Team Rocket y conquista el Gimnasio Olivo:"
		var c_sub = GameData.get_adventure_route_stage_count(106, "subway")
		var c_rad = GameData.get_adventure_route_stage_count(106, "radio_tower")
		var c_oli = GameData.get_adventure_route_stage_count(106, "olivine_gym")
		routes_def = [
			{
				"id": "subway",
				"name": "Subterráneo de Trigal (%s)" % _fmt_combates.call(c_sub),
				"desc": "Investiga los pasadizos subterráneos de Ciudad Trigal repletos de ladrones y reclutas del Team Rocket.",
				"rewards": "%s  |  Recompensa: 💎 %d Diamantes • Desbloquea la Torre de Radio" % [_fmt_combates.call(c_sub), GameData.get_adventure_route_diamonds(106, "subway")]
			},
			{
				"id": "radio_tower",
				"name": "Torre de Radio de Trigal (%s)" % _fmt_combates.call(c_rad),
				"desc": "Infiltra la Torre de Radio para interrumpir la señal que altera y enfurece a los Pokémon de Johto.",
				"rewards": "%s  |  Recompensa: 💎 %d Diamantes • Desbloquea el Gimnasio Olivo" % [_fmt_combates.call(c_rad), GameData.get_adventure_route_diamonds(106, "radio_tower")]
			},
			{
				"id": "olivine_gym",
				"name": "Gimnasio Olivo de Jasmine (%s)" % _fmt_combates.call(c_oli),
				"desc": "Asciende por el Gimnasio Olivo y enfrenta a la Líder Jasmine y su impenetrable Steelix de acero.",
				"rewards": "%s  |  Recompensa: 💎 %d Diamantes & 🏅 Medalla Mineral (Final Clear!)" % [_fmt_combates.call(c_oli), GameData.get_adventure_route_diamonds(106, "olivine_gym")]
			}
		]
	elif ep_id == 107:
		johto_routes_title_lbl.text = "❄️ EPISODIO VII: OPERACIONES DE CAOBA"
		johto_routes_subtitle_lbl.text = "Infiltra la base del Team Rocket con Lance y desafía al veterano Líder Pryce:"
		var c_roc = GameData.get_adventure_route_stage_count(107, "rocket_hideout")
		var c_mah = GameData.get_adventure_route_stage_count(107, "mahogany_gym")
		routes_def = [
			{
				"id": "rocket_hideout",
				"name": "Laboratorio Secreto del Team Rocket con Lance (%s)" % _fmt_combates.call(c_roc),
				"desc": "Asalta la base subterránea secreta en Caoba codo a codo con el Campeón Lance y su Dragonite.",
				"rewards": "%s  |  Recompensa: 💎 %d Diamantes • Desbloquea el Gimnasio Caoba" % [_fmt_combates.call(c_roc), GameData.get_adventure_route_diamonds(107, "rocket_hideout")]
			},
			{
				"id": "mahogany_gym",
				"name": "Gimnasio Caoba de Pryce (%s)" % _fmt_combates.call(c_mah),
				"desc": "Deslízate por el laberinto de hielo y derrota al curtido Líder Pryce y su robusto Piloswine.",
				"rewards": "%s  |  Recompensa: 💎 %d Diamantes & 🏅 Medalla Glaciar (Final Clear!)" % [_fmt_combates.call(c_mah), GameData.get_adventure_route_diamonds(107, "mahogany_gym")]
			}
		]
	elif ep_id == 108:
		johto_routes_title_lbl.text = "🐉 EPISODIO VIII: OPERACIONES DE CIUDAD ENDRINO"
		johto_routes_subtitle_lbl.text = "Atraviesa la Ruta Helada, reta a Clair y supera la prueba de la Guarida Dragón:"
		var c_ice = GameData.get_adventure_route_stage_count(108, "ice_path")
		var c_bla = GameData.get_adventure_route_stage_count(108, "blackthorn_gym")
		var c_den = GameData.get_adventure_route_stage_count(108, "dragon_den")
		routes_def = [
			{
				"id": "ice_path",
				"name": "Ruta Helada (Ice Path) (%s)" % _fmt_combates.call(c_ice),
				"desc": "Cruza las heladas cavernas de montaña hacia Endrino enfrentando montañeros y orfebres.",
				"rewards": "%s  |  Recompensa: 💎 %d Diamantes • Desbloquea el Gimnasio Endrino" % [_fmt_combates.call(c_ice), GameData.get_adventure_route_diamonds(108, "ice_path")]
			},
			{
				"id": "blackthorn_gym",
				"name": "Gimnasio Endrino de Clair (%s)" % _fmt_combates.call(c_bla),
				"desc": "Camina sobre pasarelas ardientes y desafía a la Líder Clair y su devastador Kingdra.",
				"rewards": "%s  |  Recompensa: 💎 %d Diamantes • Desbloquea la Guarida Dragón" % [_fmt_combates.call(c_bla), GameData.get_adventure_route_diamonds(108, "blackthorn_gym")]
			},
			{
				"id": "dragon_den",
				"name": "Santuario de la Guarida Dragón (%s)" % _fmt_combates.call(c_den),
				"desc": "Desciende al lago subterráneo y supera el juicio sagrado de los Sabios del Clan Dragón.",
				"rewards": "%s  |  Recompensa: 💎 %d Diamantes & 🏅 Medalla Creciente (Rising Badge)" % [_fmt_combates.call(c_den), GameData.get_adventure_route_diamonds(108, "dragon_den")]
			}
		]
		
	for r in routes_def:
		var r_id: String = str(r["id"])
		var c_panel = PanelContainer.new()
		c_panel.name = "JohtoRouteCard_" + r_id
		var c_sb = StyleBoxFlat.new()
		c_sb.bg_color = Color(0.12, 0.17, 0.24, 0.95)
		c_sb.border_color = Color(0.35, 0.40, 0.55, 0.8)
		c_sb.set_border_width_all(1)
		c_sb.set_corner_radius_all(6)
		c_sb.content_margin_left = 12
		c_sb.content_margin_right = 12
		c_sb.content_margin_top = 8
		c_sb.content_margin_bottom = 8
		c_panel.add_theme_stylebox_override("panel", c_sb)
		johto_routes_scroll_vbox.add_child(c_panel)
		
		var cvbox = VBoxContainer.new()
		cvbox.add_theme_constant_override("separation", 3)
		c_panel.add_child(cvbox)
		
		var r_title = Label.new()
		r_title.text = r["name"]
		r_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_title.add_theme_font_size_override("font_size", 13)
		r_title.add_theme_color_override("font_color", Color(1, 1, 1))
		cvbox.add_child(r_title)
		
		var r_desc = Label.new()
		r_desc.text = r["desc"]
		r_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_desc.add_theme_font_size_override("font_size", 11)
		r_desc.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
		cvbox.add_child(r_desc)
		
		var r_rew = Label.new()
		r_rew.text = r["rewards"]
		r_rew.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_rew.add_theme_font_size_override("font_size", 11)
		r_rew.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		cvbox.add_child(r_rew)
		
		var r_status = Label.new()
		r_status.text = "Status: Ready"
		r_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_status.add_theme_font_size_override("font_size", 11)
		r_status.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		cvbox.add_child(r_status)
		
		var r_btn = Button.new()
		r_btn.custom_minimum_size = Vector2(0, 34)
		r_btn.add_theme_font_size_override("font_size", 12)
		r_btn.text = "Select Route"
		_apply_retro_button_style(r_btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		r_btn.pressed.connect(func():
			if GameData.is_drag_scrolling():
				return
			_on_select_johto_route_pressed(ep_id, r_id)
		)
		cvbox.add_child(r_btn)
		
		var is_unlocked = GameData.is_adventure_route_unlocked(ep_id, r_id)
		var is_cleared = GameData.is_adventure_route_completed(ep_id, r_id)
		var is_in_progress = (GameData.adventure_current_episode == ep_id and GameData.get_adventure_selected_route(ep_id) == r_id and not GameData.adventure_player_team_state.is_empty())
		
		if not is_unlocked:
			c_panel.modulate = Color(0.7, 0.7, 0.75, 0.8)
			r_title.add_theme_color_override("font_color", Color(0.5, 0.6, 0.7))
			r_status.text = "Status: 🔒 Locked (Complete previous operation)"
			r_status.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
			r_btn.text = "🔒 Locked"
			r_btn.disabled = true
			_apply_retro_button_style(r_btn, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
		elif is_in_progress:
			c_panel.modulate = Color(1, 1, 1, 1)
			r_title.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			var total = GameData.get_adventure_total_stages(ep_id)
			r_status.text = "Status: En Progreso (Combate %d/%d)" % [GameData.adventure_current_stage, total]
			r_status.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			r_btn.text = "⛺ Continuar Ruta (Campamento)"
			r_btn.disabled = false
			_apply_retro_button_style(r_btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		elif is_cleared:
			c_panel.modulate = Color(1, 1, 1, 1)
			r_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			r_status.text = "Status: 🏅 Ruta Despejada • Rejugable"
			r_status.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			r_btn.text = "🗺️ Rejugar Ruta"
			r_btn.disabled = false
			_apply_retro_button_style(r_btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		else:
			c_panel.modulate = Color(1, 1, 1, 1)
			r_title.add_theme_color_override("font_color", Color(1, 1, 1))
			r_status.text = "Status: Listo para desplegar"
			r_status.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
			r_btn.text = "🗺️ Emprender Ruta"
			r_btn.disabled = false
			_apply_retro_button_style(r_btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)

func _on_select_johto_route_pressed(ep_id: int, route_id: String) -> void:
	if not GameData.is_adventure_route_unlocked(ep_id, route_id):
		return
	if johto_routes_modal:
		johto_routes_modal.visible = false
	if johto_episodes_modal:
		johto_episodes_modal.visible = false
	GameData.campaign_submode = "ADVENTURE"
	GameData.adventure_selected_region = "JOHTO"
	
	var is_same_route = (GameData.adventure_current_episode == ep_id and GameData.get_adventure_selected_route(ep_id) == route_id)
	if is_same_route and not GameData.adventure_player_team_state.is_empty():
		update_campaign_ui()
		campaign_modal.visible = true
		_check_and_run_camp_evolutions()
	else:
		GameData.set_adventure_selected_route(ep_id, route_id)
		GameData.reset_adventure_episode(ep_id)
		GameData.adventure_current_episode = ep_id
		open_team_select_for_campaign()

# --- HOENN CAMPAIGN MODAL & BRANCHING ROUTES ---

func _open_hoenn_episodes_modal() -> void:
	_setup_hoenn_episodes_modal()
	_refresh_hoenn_episodes_ui()
	hoenn_episodes_modal.visible = true

func _setup_hoenn_episodes_modal() -> void:
	if hoenn_episodes_modal != null:
		return
	hoenn_episodes_modal = Control.new()
	hoenn_episodes_modal.name = "HoennEpisodesModal"
	hoenn_episodes_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	hoenn_episodes_modal.visible = false
	hoenn_episodes_modal.z_index = 45
	add_child(hoenn_episodes_modal)
	
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.06, 0.08, 0.12, 1.0)
	hoenn_episodes_modal.add_child(bg)
	
	var vbox = VBoxContainer.new()
	vbox.name = "HoennEpisodesBox"
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 20.0
	vbox.offset_top = 28.0
	vbox.offset_right = -20.0
	vbox.offset_bottom = -20.0
	vbox.grow_horizontal = Control.GROW_DIRECTION_BOTH
	vbox.grow_vertical = Control.GROW_DIRECTION_BOTH
	vbox.add_theme_constant_override("separation", 8)
	hoenn_episodes_modal.add_child(vbox)
	
	hoenn_episodes_title_lbl = Label.new()
	hoenn_episodes_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hoenn_episodes_title_lbl.text = "🌊 HOENN CAMPAIGN: EPISODES & GYMS"
	hoenn_episodes_title_lbl.add_theme_font_size_override("font_size", 16)
	hoenn_episodes_title_lbl.add_theme_color_override("font_color", Color(0.35, 0.75, 1.0))
	vbox.add_child(hoenn_episodes_title_lbl)
	
	hoenn_episodes_subtitle_lbl = Label.new()
	hoenn_episodes_subtitle_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hoenn_episodes_subtitle_lbl.text = "Embark on the 8 Gym Challenges of Hoenn & thwart the villainous plans of Team Aqua & Magma!"
	hoenn_episodes_subtitle_lbl.add_theme_font_size_override("font_size", 11)
	hoenn_episodes_subtitle_lbl.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
	vbox.add_child(hoenn_episodes_subtitle_lbl)
	
	var wallet_lbl = Label.new()
	wallet_lbl.name = "HoennWalletBadge"
	wallet_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wallet_lbl.text = "💰 Campaign Gold: %d G  |  💎 %d Diamonds" % [GameData.campaign_gold, GameData.player_diamonds]
	wallet_lbl.add_theme_font_size_override("font_size", 12)
	wallet_lbl.add_theme_color_override("font_color", Color("#FFD700"))
	vbox.add_child(wallet_lbl)
	
	var scroll = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	
	var ep_vbox = VBoxContainer.new()
	ep_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ep_vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(ep_vbox)
	
	var ep_ids = [201, 202, 203, 204, 205, 206, 207, 208]
	for ep_id in ep_ids:
		var is_branching = (ep_id in [204, 206, 208])
		var c_panel = PanelContainer.new()
		c_panel.name = "CardHoennEp%d" % ep_id
		var c_sb = StyleBoxFlat.new()
		c_sb.bg_color = Color(0.10, 0.16, 0.22, 0.95)
		c_sb.border_color = Color(0.25, 0.45, 0.65, 0.8)
		c_sb.set_border_width_all(1)
		c_sb.set_corner_radius_all(6)
		c_sb.content_margin_left = 12
		c_sb.content_margin_right = 12
		c_sb.content_margin_top = 8
		c_sb.content_margin_bottom = 8
		c_panel.add_theme_stylebox_override("panel", c_sb)
		ep_vbox.add_child(c_panel)
		
		var cvbox = VBoxContainer.new()
		cvbox.add_theme_constant_override("separation", 3)
		c_panel.add_child(cvbox)
		
		var ep_title = Label.new()
		ep_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ep_title.add_theme_font_size_override("font_size", 13)
		ep_title.add_theme_color_override("font_color", Color(1, 1, 1))
		cvbox.add_child(ep_title)
		
		var ep_desc = Label.new()
		ep_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ep_desc.add_theme_font_size_override("font_size", 11)
		ep_desc.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
		cvbox.add_child(ep_desc)
		
		var ep_rew = Label.new()
		ep_rew.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ep_rew.add_theme_font_size_override("font_size", 11)
		ep_rew.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		cvbox.add_child(ep_rew)
		
		var ep_status = Label.new()
		ep_status.text = "Status: Ready"
		ep_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ep_status.add_theme_font_size_override("font_size", 11)
		ep_status.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		cvbox.add_child(ep_status)
		
		var ep_btn = Button.new()
		ep_btn.custom_minimum_size = Vector2(0, 34)
		ep_btn.add_theme_font_size_override("font_size", 12)
		ep_btn.text = "Embark"
		_apply_retro_button_style(ep_btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		if is_branching:
			ep_btn.pressed.connect(func():
				if GameData.is_drag_scrolling():
					return
				_open_hoenn_branching_routes_modal(ep_id)
			)
		else:
			ep_btn.pressed.connect(func():
				if GameData.is_drag_scrolling():
					return
				_on_select_hoenn_episode_pressed(ep_id)
			)
		cvbox.add_child(ep_btn)
		
		hoenn_episode_cards[ep_id] = {
			"panel": c_panel,
			"title": ep_title,
			"desc": ep_desc,
			"rewards": ep_rew,
			"status": ep_status,
			"btn": ep_btn,
			"is_branching": is_branching
		}
	
	# Special Event: Llamado Primigenio (Hoenn Boss Event)
	var primal_panel = PanelContainer.new()
	primal_panel.name = "CardPrimalCall"
	var primal_sb = StyleBoxFlat.new()
	primal_sb.bg_color = Color(0.18, 0.10, 0.08, 0.95)
	primal_sb.border_color = Color(0.85, 0.40, 0.20, 0.9)
	primal_sb.set_border_width_all(2)
	primal_sb.set_corner_radius_all(6)
	primal_sb.content_margin_left = 12
	primal_sb.content_margin_right = 12
	primal_sb.content_margin_top = 8
	primal_sb.content_margin_bottom = 8
	primal_panel.add_theme_stylebox_override("panel", primal_sb)
	ep_vbox.add_child(primal_panel)
	
	var primal_vbox = VBoxContainer.new()
	primal_vbox.add_theme_constant_override("separation", 3)
	primal_panel.add_child(primal_vbox)
	
	var primal_title = Label.new()
	primal_title.text = "🌋 EVENTO ESPECIAL: EL LLAMADO PRIMIGENIO"
	primal_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	primal_title.add_theme_font_size_override("font_size", 13)
	primal_title.add_theme_color_override("font_color", Color(1.0, 0.65, 0.3))
	primal_vbox.add_child(primal_title)
	
	var primal_desc = Label.new()
	primal_desc.text = "¡Un combate colosal en 4 rondas! Desafía al Team Magma, al Team Aqua, a los titanes Primigenios Kyogre & Groudon, y en la cima a Rayquaza & Deoxys. Se permiten Legendarios y Evoluciones."
	primal_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	primal_desc.add_theme_font_size_override("font_size", 11)
	primal_desc.add_theme_color_override("font_color", Color(0.95, 0.90, 0.85))
	primal_vbox.add_child(primal_desc)
	
	var primal_rew = Label.new()
	primal_rew.text = "👑 Recompensa 1ª Victoria: 💎 %d Diamantes + 👓 Lentes Especiales (+1 DMG en cualquier Move)" % GameData.PRIMAL_CALL_REWARD_DIAMONDS
	primal_rew.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	primal_rew.add_theme_font_size_override("font_size", 11)
	primal_rew.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	primal_vbox.add_child(primal_rew)
	
	var primal_status = Label.new()
	primal_status.text = "Status: Locked"
	primal_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	primal_status.add_theme_font_size_override("font_size", 11)
	primal_status.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
	primal_vbox.add_child(primal_status)
	
	var primal_btn = Button.new()
	primal_btn.custom_minimum_size = Vector2(0, 36)
	primal_btn.add_theme_font_size_override("font_size", 12)
	primal_btn.text = "🔒 Bloqueado (Completa Hoenn)"
	primal_btn.disabled = true
	_apply_retro_button_style(primal_btn, Color(0.35, 0.25, 0.20), Color(0.45, 0.35, 0.30), false)
	primal_btn.pressed.connect(func():
		if GameData.is_drag_scrolling():
			return
		_start_primal_call_event()
	)
	primal_vbox.add_child(primal_btn)
	
	hoenn_primal_call_card = {
		"panel": primal_panel,
		"title": primal_title,
		"desc": primal_desc,
		"rewards": primal_rew,
		"status": primal_status,
		"btn": primal_btn
	}
	
	hoenn_episodes_btn_close = Button.new()
	hoenn_episodes_btn_close.name = "BtnCloseHoennEpisodes"
	hoenn_episodes_btn_close.custom_minimum_size = Vector2(0, 36)
	hoenn_episodes_btn_close.text = "⬅ Return to Regions"
	hoenn_episodes_btn_close.add_theme_font_size_override("font_size", 12)
	_apply_retro_button_style(hoenn_episodes_btn_close, Color(0.25, 0.52, 0.60), Color(0.40, 0.85, 0.95), false)
	hoenn_episodes_btn_close.pressed.connect(func():
		if GameData.is_drag_scrolling():
			return
		hoenn_episodes_modal.visible = false
		update_adventure_regions_ui()
		adventure_regions_modal.visible = true
	)
	vbox.add_child(hoenn_episodes_btn_close)

func _refresh_hoenn_episodes_ui() -> void:
	if hoenn_episodes_modal == null:
		return
	var is_es = GameData.is_spanish()
	
	if hoenn_episodes_title_lbl:
		hoenn_episodes_title_lbl.text = "🌊 HOENN • EPISODIOS" if is_es else "🌊 HOENN • EPISODES"
	if hoenn_episodes_subtitle_lbl:
		hoenn_episodes_subtitle_lbl.visible = false
	if hoenn_episodes_btn_close:
		hoenn_episodes_btn_close.text = "⬅ Regiones" if is_es else "⬅ Regions"
	
	var wallet_lbl = hoenn_episodes_modal.find_child("HoennWalletBadge", true, false) as Label
	if wallet_lbl:
		wallet_lbl.text = "💰 %d G   |   💎 %d" % [GameData.campaign_gold, GameData.player_diamonds]
		
	var episode_meta = {
		201: {
			"title_en": "Episode I: Roxanne & the Stone Badge",
			"title_es": "Episodio I: Petra y la Medalla Piedra",
			"desc_en": "Cross Route 104 and Petalburg Woods before challenging Gym Leader Roxanne and her rock-solid defense in Rustboro City.",
			"desc_es": "Cruza la Ruta 104 y el Bosque Petalia antes de desafiar a la Líder Petra y a sus rocas defensivas en Ciudad Férrica.",
			"badge_en": "Stone Badge",
			"badge_es": "Medalla Piedra",
			"prev_en": "the Tutorial",
			"prev_es": "el Tutorial"
		},
		202: {
			"title_en": "Episode II: Brawly & the Knuckle Badge",
			"title_es": "Episodio II: Marcial y la Medalla Puño",
			"desc_en": "Sail to Dewford Town with Mr. Briney, explore Granite Cave and ride the fighting waves of Gym Leader Brawly.",
			"desc_es": "Navega hacia Pueblo Azuliza junto al Sr. Arenque, explora la Cueva Granito y enfrenta las olas de combate del Líder Marcial.",
			"badge_en": "Knuckle Badge",
			"badge_es": "Medalla Puño",
			"prev_en": "Episode I",
			"prev_es": "el Episodio I"
		},
		203: {
			"title_en": "Episode III: Wattson & the Dynamo Badge",
			"title_es": "Episodio III: Erico y la Medalla Dinamo",
			"desc_en": "Ride the Seaside Cycling Road to Mauville City and overcome the high-voltage traps of Gym Leader Wattson.",
			"desc_es": "Recorre la ciclovía costera hasta Ciudad Malvalona y desafía las trampas electromagnéticas del Líder Erico.",
			"badge_en": "Dynamo Badge",
			"badge_es": "Medalla Dinamo",
			"prev_en": "Episode II",
			"prev_es": "el Episodio II"
		},
		204: {
			"title_en": "Episode IV: Flannery & the Heat Badge",
			"title_es": "Episodio IV: Candela y la Medalla Calor",
			"desc_en": "Operation Routes: Ascend Mt. Chimney through Jagged Pass to thwart Team Magma and conquer the hot springs of Lavaridge Gym.",
			"desc_es": "Rutas de Operación: Sube al Monte Cenizo en el Desfiladero para detener al Team Magma y conquista las aguas termales de Lavacalda.",
			"badge_en": "Heat Badge",
			"badge_es": "Medalla Calor",
			"prev_en": "Episode III",
			"prev_es": "el Episodio III"
		},
		205: {
			"title_en": "Episode V: Norman & the Balance Badge",
			"title_es": "Episodio V: Norman y la Medalla Equilibrio",
			"desc_en": "Return home to Petalburg City for the fateful duel against your father, Gym Leader Norman, and the colossal might of Slaking.",
			"desc_es": "Regresa a Ciudad Petalia para el combate definitivo contra tu padre, el Líder Norman, y la inmensa fuerza de Slaking.",
			"badge_en": "Balance Badge",
			"badge_es": "Medalla Equilibrio",
			"prev_en": "Episode IV",
			"prev_es": "el Episodio IV"
		},
		206: {
			"title_en": "Episode VI: Winona & the Feather Badge",
			"title_es": "Episodio VI: Alana y la Medalla Pluma",
			"desc_en": "Operation Routes: Rescue Weather Institute scientists on Route 119 and duel Winona's aerial squadron in the Fortree treetops.",
			"desc_es": "Rutas de Operación: Rescata a los científicos del Instituto Meteorológico en la Ruta 119 y enfrenta a Alana en las copas de Arborada.",
			"badge_en": "Feather Badge",
			"badge_es": "Medalla Pluma",
			"prev_en": "Episode V",
			"prev_es": "el Episodio V"
		},
		207: {
			"title_en": "Episode VII: Tate & Liza & the Mind Badge",
			"title_es": "Episodio VII: Vito y Leti y la Medalla Mente",
			"desc_en": "Reach Mossdeep City, investigate Shoal Cave and triumph over the twin telepathic synergy of Solrock and Lunatone.",
			"desc_es": "Llega a Ciudad Algaria, investiga la Caverna Cardumen y supera el combate sincronizado de Solrock y Lunatone.",
			"badge_en": "Mind Badge",
			"badge_es": "Medalla Mente",
			"prev_en": "Episode VI",
			"prev_es": "el Episodio VI"
		},
		208: {
			"title_en": "Episode VIII: Wallace & the Primal Awakening",
			"title_es": "Episodio VIII: Plubio y el Despertar Primigenio",
			"desc_en": "Operation Routes: Avert the clash of titans in the Cave of Origin, scale Sky Pillar and master the Sootopolis Gym.",
			"desc_es": "Rutas de Operación: Apacigua el choque titánico en la Cueva del Origen, escala el Pilar Celeste y conquista el Gimnasio Arrecípolis.",
			"badge_en": "Rain Badge",
			"badge_es": "Medalla Lluvia",
			"prev_en": "Episode VII",
			"prev_es": "el Episodio VII"
		}
	}
	
	for ep_id in hoenn_episode_cards.keys():
		var card = hoenn_episode_cards[ep_id]
		var is_unlocked = GameData.is_adventure_episode_unlocked(ep_id)
		var is_completed = GameData.is_adventure_episode_completed(ep_id)
		var is_branching = bool(card.get("is_branching", false))
		var is_in_progress = (GameData.adventure_current_episode == ep_id and not GameData.adventure_player_team_state.is_empty())
		
		var lbl_title = card["title"] as Label
		var lbl_desc = card["desc"] as Label
		var lbl_rewards = card["rewards"] as Label
		var lbl_status = card["status"] as Label
		var btn = card["btn"] as Button
		var panel = card["panel"] as PanelContainer
		_ensure_episode_card_badge_icon(panel, ep_id)
		var meta = episode_meta.get(ep_id, {})
		
		lbl_title.text = meta.get("title_es" if is_es else "title_en", "Episode %d" % ep_id)
		lbl_desc.visible = false
		var total_st = GameData.get_adventure_episode_total_stages_all_routes(ep_id)
		var total_dia = GameData.get_adventure_episode_total_diamonds(ep_id)
		lbl_rewards.text = ("⚔️ %d Combates  •  💎 %d" if is_es else "⚔️ %d Battles  •  💎 %d") % [total_st, total_dia]
		
		if not is_unlocked:
			panel.modulate = Color(0.7, 0.7, 0.75, 0.8)
			lbl_title.add_theme_color_override("font_color", Color(0.5, 0.6, 0.7))
			lbl_status.text = "🔒 Bloqueado" if is_es else "🔒 Locked"
			lbl_status.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
			btn.text = "🔒 Bloqueado" if is_es else "🔒 Locked"
			btn.disabled = true
			_apply_retro_button_style(btn, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
		elif is_in_progress:
			panel.modulate = Color(1, 1, 1, 1)
			lbl_title.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			var total = GameData.get_adventure_total_stages(ep_id)
			lbl_status.text = ("⚔️ En curso (%d/%d)" if is_es else "⚔️ In Progress (%d/%d)") % [GameData.adventure_current_stage, total]
			lbl_status.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			btn.text = ("🗺️ Rutas" if is_branching else "⛺ Continuar") if is_es else ("🗺️ Routes" if is_branching else "⛺ Continue")
			btn.disabled = false
			_apply_retro_button_style(btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		elif is_completed:
			panel.modulate = Color(1, 1, 1, 1)
			lbl_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			lbl_status.text = "🏅 Completado" if is_es else "🏅 Completed"
			lbl_status.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			btn.text = ("🗺️ Rutas" if is_branching else "🔄 Rejugar") if is_es else ("🗺️ Routes" if is_branching else "🔄 Replay")
			btn.disabled = false
			_apply_retro_button_style(btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		else:
			panel.modulate = Color(1, 1, 1, 1)
			lbl_title.add_theme_color_override("font_color", Color(1, 1, 1))
			lbl_status.text = "🔓 Listo" if is_es else "🔓 Ready"
			lbl_status.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			btn.text = ("🗺️ Rutas ➜" if is_branching else "⚔️ Jugar ➜") if is_es else ("🗺️ Routes ➜" if is_branching else "⚔️ Play ➜")
			btn.disabled = false
			_apply_retro_button_style(btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)

	# Update Primal Call Card
	if not hoenn_primal_call_card.is_empty():
		var p_status = hoenn_primal_call_card["status"] as Label
		var p_btn = hoenn_primal_call_card["btn"] as Button
		var p_panel = hoenn_primal_call_card["panel"] as PanelContainer
		_ensure_special_event_preview(p_panel, GameData.PRIMAL_RAYQUAZA_BOSS_ID, Color(0.95, 0.45, 0.20))
		for c in p_panel.find_children("*", "Label", true, false):
			if c != p_status and c.text.length() > 75:
				c.visible = false
		var has_8_badges = GameData.has_all_hoenn_gym_badges()
		var is_primal_done = GameData.is_primal_call_completed()
		if not has_8_badges:
			p_panel.modulate = Color(0.7, 0.7, 0.75, 0.8)
			p_status.text = ("🔒 Requiere Hoenn (%d/8)" if is_es else "🔒 Requires Hoenn (%d/8)") % GameData.get_hoenn_gym_badges_count()
			p_status.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
			p_btn.text = "🔒 Bloqueado" if is_es else "🔒 Locked"
			p_btn.disabled = true
			_apply_retro_button_style(p_btn, Color(0.35, 0.25, 0.20), Color(0.45, 0.35, 0.30), false)
		elif GameData.campaign_submode == "PRIMAL_CALL" and not GameData.primal_call_player_team_state.is_empty():
			p_panel.modulate = Color(1.0, 1.0, 1.0, 1.0)
			p_status.text = ("⚔️ Ronda %d/4" if is_es else "⚔️ Round %d/4") % GameData.primal_call_current_round
			p_status.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			p_btn.text = ("⛺ Continuar (%d/4)" if is_es else "⛺ Continue (%d/4)") % GameData.primal_call_current_round
			p_btn.disabled = false
			_apply_retro_button_style(p_btn, Color(0.75, 0.35, 0.15), Color(0.95, 0.50, 0.25), true)
		elif is_primal_done:
			p_panel.modulate = Color(1.0, 1.0, 1.0, 1.0)
			p_status.text = "🏆 Completado • 4 Rondas" if is_es else "🏆 Completed • 4 Rounds"
			p_status.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			p_btn.text = "🌋 Rejugar" if is_es else "🌋 Replay"
			p_btn.disabled = false
			_apply_retro_button_style(p_btn, Color(0.75, 0.35, 0.15), Color(0.95, 0.50, 0.25), true)
		else:
			p_panel.modulate = Color(1.0, 1.0, 1.0, 1.0)
			p_status.text = "🔓 4 Rondas • 💎 60 + Lentes"
			p_status.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			p_btn.text = "🌋 Iniciar Evento ➜" if is_es else "🌋 Start Event ➜"
			p_btn.disabled = false
			_apply_retro_button_style(p_btn, Color(0.75, 0.35, 0.15), Color(0.95, 0.50, 0.25), true)

func _start_primal_call_event() -> void:
	if not GameData.is_primal_call_unlocked():
		return
	if hoenn_episodes_modal:
		hoenn_episodes_modal.visible = false
	GameData.campaign_submode = "PRIMAL_CALL"
	if not GameData.primal_call_player_team_state.is_empty():
		update_campaign_ui()
		campaign_modal.visible = true
	else:
		open_team_select_for_campaign()

func _on_select_hoenn_episode_pressed(episode_id: int) -> void:
	if GameData.is_drag_scrolling():
		return
	if not GameData.is_tutorial_completed():
		_show_tutorial_prompt_for_locked_episode()
		return
	if not GameData.is_adventure_episode_unlocked(episode_id):
		return
	if hoenn_episodes_modal:
		hoenn_episodes_modal.visible = false
	GameData.campaign_submode = "ADVENTURE"
	GameData.adventure_selected_region = "HOENN"
	if GameData.adventure_current_episode != episode_id:
		GameData.reset_adventure_episode(episode_id)
	GameData.adventure_current_episode = episode_id
	if GameData.adventure_player_team_state.is_empty():
		open_team_select_for_campaign()
	else:
		update_campaign_ui()
		campaign_modal.visible = true
		_check_and_run_camp_evolutions()

func _open_hoenn_branching_routes_modal(ep_id: int) -> void:
	hoenn_current_routes_ep = ep_id
	_setup_hoenn_routes_modal()
	_refresh_hoenn_routes_ui(ep_id)
	if hoenn_episodes_modal:
		hoenn_episodes_modal.visible = false
	hoenn_routes_modal.visible = true

func _setup_hoenn_routes_modal() -> void:
	if hoenn_routes_modal != null:
		return
	hoenn_routes_modal = Control.new()
	hoenn_routes_modal.name = "HoennRoutesModal"
	hoenn_routes_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	hoenn_routes_modal.visible = false
	hoenn_routes_modal.z_index = 50
	add_child(hoenn_routes_modal)
	
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.06, 0.08, 0.12, 1.0)
	hoenn_routes_modal.add_child(bg)
	
	var vbox = VBoxContainer.new()
	vbox.name = "HoennRoutesBox"
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 20.0
	vbox.offset_top = 28.0
	vbox.offset_right = -20.0
	vbox.offset_bottom = -20.0
	vbox.grow_horizontal = Control.GROW_DIRECTION_BOTH
	vbox.grow_vertical = Control.GROW_DIRECTION_BOTH
	vbox.add_theme_constant_override("separation", 8)
	hoenn_routes_modal.add_child(vbox)
	
	hoenn_routes_title_lbl = Label.new()
	hoenn_routes_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hoenn_routes_title_lbl.text = "🗺️ HOENN ROUTES"
	hoenn_routes_title_lbl.add_theme_font_size_override("font_size", 16)
	hoenn_routes_title_lbl.add_theme_color_override("font_color", Color(0.35, 0.75, 1.0))
	vbox.add_child(hoenn_routes_title_lbl)
	
	hoenn_routes_subtitle_lbl = Label.new()
	hoenn_routes_subtitle_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hoenn_routes_subtitle_lbl.text = "Select an operational sector to deploy your team:"
	hoenn_routes_subtitle_lbl.add_theme_font_size_override("font_size", 11)
	hoenn_routes_subtitle_lbl.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
	vbox.add_child(hoenn_routes_subtitle_lbl)
	
	var scroll = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	
	hoenn_routes_scroll_vbox = VBoxContainer.new()
	hoenn_routes_scroll_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hoenn_routes_scroll_vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(hoenn_routes_scroll_vbox)
	
	hoenn_routes_btn_close = Button.new()
	hoenn_routes_btn_close.name = "BtnCloseHoennRoutes"
	hoenn_routes_btn_close.custom_minimum_size = Vector2(0, 40)
	hoenn_routes_btn_close.text = "⬅ Return to Hoenn Episodes"
	hoenn_routes_btn_close.add_theme_font_size_override("font_size", 12)
	_apply_retro_button_style(hoenn_routes_btn_close, Color(0.25, 0.52, 0.60), Color(0.40, 0.85, 0.95), false)
	hoenn_routes_btn_close.pressed.connect(func():
		if GameData.is_drag_scrolling():
			return
		hoenn_routes_modal.visible = false
		_open_hoenn_episodes_modal()
	)
	vbox.add_child(hoenn_routes_btn_close)

func _refresh_hoenn_routes_ui(ep_id: int) -> void:
	if hoenn_routes_scroll_vbox == null:
		return
	for child in hoenn_routes_scroll_vbox.get_children():
		hoenn_routes_scroll_vbox.remove_child(child)
		child.queue_free()
	hoenn_routes_cards.clear()
	
	var is_es = GameData.is_spanish()
	var _fmt_combates := func(n: int) -> String:
		if is_es:
			return "1 Combate" if n == 1 else "%d Combates" % n
		return "1 Battle" if n == 1 else "%d Battles" % n
	
	if hoenn_routes_btn_close:
		hoenn_routes_btn_close.text = "⬅ Volver a Episodios de Hoenn" if is_es else "⬅ Return to Hoenn Episodes"
	
	var routes_def = []
	if ep_id == 204:
		hoenn_routes_title_lbl.text = "🌋 EPISODIO IV: OPERACIONES DEL MONTE CENIZO" if is_es else "🌋 EPISODE IV: MT. CHIMNEY OPERATIONS"
		hoenn_routes_subtitle_lbl.text = "Detén la ofensiva volcánica del Team Magma y conquista el Gimnasio Lavacalda:" if is_es else "Halt Team Magma's volcanic assault and conquer Lavaridge Gym:"
		var c_jag = GameData.get_adventure_route_stage_count(204, "jagged_pass")
		var c_lav = GameData.get_adventure_route_stage_count(204, "lavaridge_gym")
		routes_def = [
			{
				"id": "jagged_pass",
				"name": ("Desfiladero y Monte Cenizo (%s)" if is_es else "Jagged Pass & Mt. Chimney (%s)") % _fmt_combates.call(c_jag),
				"desc": "Enfrenta a los reclutas y al Comandante Tabitha del Team Magma para impedir que desestabilicen el cráter volcánico." if is_es else "Confront Team Magma operatives sabotaging the volcanic crater over boiling magma springs.",
				"rewards": ("%s  |  Recompensa: 💎 %d Diamantes • Desbloquea el Gimnasio Lavacalda" if is_es else "%s  |  Reward: 💎 %d Diamonds • Unlocks Lavaridge Gym") % [_fmt_combates.call(c_jag), GameData.get_adventure_route_diamonds(204, "jagged_pass")]
			},
			{
				"id": "lavaridge_gym",
				"name": ("Gimnasio Lavacalda de Candela (%s)" if is_es else "Lavaridge Hot Springs Gym (%s)") % _fmt_combates.call(c_lav),
				"desc": "Atraviesa las chimeneas de vapor caliente y desafía la ardiente pasión de la Líder Candela y su Torkoal." if is_es else "Navigate steam geysers and defeat Gym Leader Flannery to earn the Heat Badge.",
				"rewards": ("%s  |  Recompensa: 💎 %d Diamantes & 🏅 Medalla Calor (¡Victoria Final!)" if is_es else "%s  |  Reward: 💎 %d Diamonds & 🏅 Heat Badge (Final Clear!)") % [_fmt_combates.call(c_lav), GameData.get_adventure_route_diamonds(204, "lavaridge_gym")]
			}
		]
	elif ep_id == 206:
		hoenn_routes_title_lbl.text = "🌿 EPISODIO VI: OPERACIONES DE ARBORADA" if is_es else "🌿 EPISODE VI: FORTREE OPERATIONS"
		hoenn_routes_subtitle_lbl.text = "Rescata el Instituto Meteorológico y vuela alto en el Gimnasio Arborada:" if is_es else "Rescue the Weather Institute and soar high in Fortree Gym:"
		var c_wea = GameData.get_adventure_route_stage_count(206, "weather_institute")
		var c_for = GameData.get_adventure_route_stage_count(206, "fortree_gym")
		routes_def = [
			{
				"id": "weather_institute",
				"name": ("Instituto Meteorológico y Ruta 119 (%s)" if is_es else "Weather Institute & Route 119 (%s)") % _fmt_combates.call(c_wea),
				"desc": "Rescata a los investigadores del clima y revela los camuflajes con el Detector Devon en los puentes colgantes." if is_es else "Rescue researchers studying extreme weather anomalies from villainous infiltrators.",
				"rewards": ("%s  |  Recompensa: 💎 %d Diamantes • Desbloquea el Gimnasio Arborada" if is_es else "%s  |  Reward: 💎 %d Diamonds • Unlocks Fortree Gym") % [_fmt_combates.call(c_wea), GameData.get_adventure_route_diamonds(206, "weather_institute")]
			},
			{
				"id": "fortree_gym",
				"name": ("Gimnasio Arborada de Alana (%s)" if is_es else "Fortree Treetop Gym (%s)") % _fmt_combates.call(c_for),
				"desc": "Asciende a las copas de los árboles y combate contra el escuadrón aéreo de la Líder Alana y su majestuoso Altaria." if is_es else "Ascend the rope bridges to challenge Gym Leader Winona and her aerial squadron.",
				"rewards": ("%s  |  Recompensa: 💎 %d Diamantes & 🏅 Medalla Pluma (¡Victoria Final!)" if is_es else "%s  |  Reward: 💎 %d Diamonds & 🏅 Feather Badge (Final Clear!)") % [_fmt_combates.call(c_for), GameData.get_adventure_route_diamonds(206, "fortree_gym")]
			}
		]
	elif ep_id == 208:
		hoenn_routes_title_lbl.text = "🌧️ EPISODIO VIII: CRISIS PRIMIGENIA Y ARRECÍPOLIS" if is_es else "🌧️ EPISODE VIII: PRIMAL CRISIS & SOOTOPOLIS"
		hoenn_routes_subtitle_lbl.text = "Detén el cataclismo de tierra y mar y conquista la última medalla de Hoenn:" if is_es else "Avert the cataclysm of land and sea and conquer Hoenn's final Gym:"
		var c_cav = GameData.get_adventure_route_stage_count(208, "cave_of_origin")
		var c_sky = GameData.get_adventure_route_stage_count(208, "sky_pillar")
		var c_soo = GameData.get_adventure_route_stage_count(208, "sootopolis_gym")
		routes_def = [
			{
				"id": "cave_of_origin",
				"name": ("Cueva del Origen (Choque de Titanes) (%s)" if is_es else "Cave of Origin (Primal Crisis) (%s)") % _fmt_combates.call(c_cav),
				"desc": "Penetra en la cámara subterránea más profunda para apaciguar las apariciones de Groudon y Kyogre." if is_es else "Confront the titans of land and sea whose primordial clash threatens to engulf Hoenn.",
				"rewards": ("%s  |  Recompensa: 💎 %d Diamantes • Desbloquea el Pilar Celeste" if is_es else "%s  |  Reward: 💎 %d Diamonds • Unlocks Sky Pillar") % [_fmt_combates.call(c_cav), GameData.get_adventure_route_diamonds(208, "cave_of_origin")]
			},
			{
				"id": "sky_pillar",
				"name": ("Cima del Pilar Celeste (%s)" if is_es else "Sky Pillar Apex (%s)") % _fmt_combates.call(c_sky),
				"desc": "Escala la milenaria torre sobre las nubes para invocar la mediación del legendario Rayquaza." if is_es else "Ascend the crumbling ancient tower above the clouds to witness the dragon mediator.",
				"rewards": ("%s  |  Recompensa: 💎 %d Diamantes • Desbloquea el Gimnasio Arrecípolis" if is_es else "%s  |  Reward: 💎 %d Diamonds • Unlocks Sootopolis Gym") % [_fmt_combates.call(c_sky), GameData.get_adventure_route_diamonds(208, "sky_pillar")]
			},
			{
				"id": "sootopolis_gym",
				"name": ("Gimnasio Arrecípolis de Plubio (%s)" if is_es else "Sootopolis Water Gym (%s)") % _fmt_combates.call(c_soo),
				"desc": "Supera las baldosas de hielo resbaladizo y desafía la elegancia acuática de Milotic y el Líder Plubio." if is_es else "Walk across delicate ice tiles and conquer Gym Leader Wallace to claim the Rain Badge!",
				"rewards": ("%s  |  Recompensa: 💎 %d Diamantes & 🏅 Medalla Lluvia (¡Campaña Conquistada!)" if is_es else "%s  |  Reward: 💎 %d Diamonds & 🏅 Rain Badge (Campaign Conquered!)") % [_fmt_combates.call(c_soo), GameData.get_adventure_route_diamonds(208, "sootopolis_gym")]
			}
		]
		
	for r in routes_def:
		var r_id: String = str(r["id"])
		var c_panel = PanelContainer.new()
		c_panel.name = "CardHoennRoute_%s" % r_id
		var c_sb = StyleBoxFlat.new()
		c_sb.bg_color = Color(0.10, 0.16, 0.22, 0.95)
		c_sb.border_color = Color(0.25, 0.45, 0.65, 0.8)
		c_sb.set_border_width_all(1)
		c_sb.set_corner_radius_all(6)
		c_sb.content_margin_left = 12
		c_sb.content_margin_right = 12
		c_sb.content_margin_top = 8
		c_sb.content_margin_bottom = 8
		c_panel.add_theme_stylebox_override("panel", c_sb)
		hoenn_routes_scroll_vbox.add_child(c_panel)
		
		var cvbox = VBoxContainer.new()
		cvbox.add_theme_constant_override("separation", 3)
		c_panel.add_child(cvbox)
		
		var r_title = Label.new()
		r_title.text = r["name"]
		r_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_title.add_theme_font_size_override("font_size", 13)
		r_title.add_theme_color_override("font_color", Color(1, 1, 1))
		cvbox.add_child(r_title)
		
		var r_desc = Label.new()
		r_desc.text = r["desc"]
		r_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_desc.add_theme_font_size_override("font_size", 11)
		r_desc.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
		cvbox.add_child(r_desc)
		
		var r_rew = Label.new()
		r_rew.text = r["rewards"]
		r_rew.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_rew.add_theme_font_size_override("font_size", 11)
		r_rew.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		cvbox.add_child(r_rew)
		
		var r_status = Label.new()
		r_status.text = "Status: Ready"
		r_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_status.add_theme_font_size_override("font_size", 11)
		r_status.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		cvbox.add_child(r_status)
		
		var r_btn = Button.new()
		r_btn.custom_minimum_size = Vector2(0, 34)
		r_btn.add_theme_font_size_override("font_size", 12)
		r_btn.text = "Select Route"
		_apply_retro_button_style(r_btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		r_btn.pressed.connect(func():
			if GameData.is_drag_scrolling():
				return
			_on_select_hoenn_route_pressed(ep_id, r_id)
		)
		cvbox.add_child(r_btn)
		
		var is_unlocked = GameData.is_adventure_route_unlocked(ep_id, r_id)
		var is_cleared = GameData.is_adventure_route_completed(ep_id, r_id)
		var is_in_progress = (GameData.adventure_current_episode == ep_id and GameData.get_adventure_selected_route(ep_id) == r_id and not GameData.adventure_player_team_state.is_empty())
		
		if not is_unlocked:
			c_panel.modulate = Color(0.7, 0.7, 0.75, 0.8)
			r_title.add_theme_color_override("font_color", Color(0.5, 0.6, 0.7))
			r_status.text = "Status: 🔒 Bloqueado (Completa la operación previa)" if is_es else "Status: 🔒 Locked (Clear previous sector first)"
			r_status.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
			r_btn.text = "🔒 Bloqueado" if is_es else "🔒 Locked"
			r_btn.disabled = true
			_apply_retro_button_style(r_btn, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
		elif is_in_progress:
			c_panel.modulate = Color(1, 1, 1, 1)
			r_title.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			var total = GameData.get_adventure_total_stages(ep_id)
			r_status.text = ("Status: En Progreso (Combate %d/%d)" if is_es else "Status: In Progress (Battle %d/%d)") % [GameData.adventure_current_stage, total]
			r_status.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			r_btn.text = "⛺ Continuar Ruta (Campamento)" if is_es else "⛺ Continue Route (Camp)"
			r_btn.disabled = false
			_apply_retro_button_style(r_btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		elif is_cleared:
			c_panel.modulate = Color(1, 1, 1, 1)
			r_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			r_status.text = "Status: 🏅 Ruta Despejada • Rejugable" if is_es else "Status: 🏅 Route Cleared • Replayable"
			r_status.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			r_btn.text = "🗺️ Rejugar Ruta" if is_es else "🗺️ Replay Route"
			r_btn.disabled = false
			_apply_retro_button_style(r_btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		else:
			c_panel.modulate = Color(1, 1, 1, 1)
			r_title.add_theme_color_override("font_color", Color(1, 1, 1))
			r_status.text = "Status: ⚡ Disponible • ¡Lista para desplegar!" if is_es else "Status: ⚡ Available • Ready to deploy!"
			r_status.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			r_btn.text = "⚔️ Iniciar Operación ➜" if is_es else "⚔️ Launch Operation ➜"
			r_btn.disabled = false
			_apply_retro_button_style(r_btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)

func _on_select_hoenn_route_pressed(ep_id: int, route_id: String) -> void:
	if not GameData.is_adventure_route_unlocked(ep_id, route_id):
		return
	if hoenn_routes_modal:
		hoenn_routes_modal.visible = false
	if hoenn_episodes_modal:
		hoenn_episodes_modal.visible = false
	GameData.campaign_submode = "ADVENTURE"
	GameData.adventure_selected_region = "HOENN"
	
	var is_same_route = (GameData.adventure_current_episode == ep_id and GameData.get_adventure_selected_route(ep_id) == route_id)
	if is_same_route and not GameData.adventure_player_team_state.is_empty():
		update_campaign_ui()
		campaign_modal.visible = true
		_check_and_run_camp_evolutions()
	else:
		GameData.set_adventure_selected_route(ep_id, route_id)
		GameData.reset_adventure_episode(ep_id)
		GameData.adventure_current_episode = ep_id
		open_team_select_for_campaign()

# ==============================================================================
# --- MODALES Y CONTROLADOR DE CAMPAÑA SINNOH ---
# ==============================================================================

func _open_sinnoh_episodes_modal() -> void:
	_setup_sinnoh_episodes_modal()
	_refresh_sinnoh_episodes_ui()
	sinnoh_episodes_modal.visible = true

func _setup_sinnoh_episodes_modal() -> void:
	if sinnoh_episodes_modal != null:
		return
	sinnoh_episodes_modal = Control.new()
	sinnoh_episodes_modal.name = "SinnohEpisodesModal"
	sinnoh_episodes_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	sinnoh_episodes_modal.visible = false
	sinnoh_episodes_modal.z_index = 45
	add_child(sinnoh_episodes_modal)
	
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.06, 0.08, 0.12, 1.0)
	sinnoh_episodes_modal.add_child(bg)
	
	var vbox = VBoxContainer.new()
	vbox.name = "SinnohEpisodesBox"
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 20.0
	vbox.offset_top = 28.0
	vbox.offset_right = -20.0
	vbox.offset_bottom = -20.0
	vbox.grow_horizontal = Control.GROW_DIRECTION_BOTH
	vbox.grow_vertical = Control.GROW_DIRECTION_BOTH
	vbox.add_theme_constant_override("separation", 8)
	sinnoh_episodes_modal.add_child(vbox)
	
	sinnoh_episodes_title_lbl = Label.new()
	sinnoh_episodes_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sinnoh_episodes_title_lbl.text = "❄️ SINNOH CAMPAIGN: EPISODES & GYMS"
	sinnoh_episodes_title_lbl.add_theme_font_size_override("font_size", 16)
	sinnoh_episodes_title_lbl.add_theme_color_override("font_color", Color(0.55, 0.80, 1.0))
	vbox.add_child(sinnoh_episodes_title_lbl)
	
	sinnoh_episodes_subtitle_lbl = Label.new()
	sinnoh_episodes_subtitle_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sinnoh_episodes_subtitle_lbl.text = "Conquer the 8 Sinnoh Gyms, thwart Team Galactic & uncover space-time legends!"
	sinnoh_episodes_subtitle_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sinnoh_episodes_subtitle_lbl.add_theme_font_size_override("font_size", 11)
	sinnoh_episodes_subtitle_lbl.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
	vbox.add_child(sinnoh_episodes_subtitle_lbl)
	
	var wallet_lbl = Label.new()
	wallet_lbl.name = "SinnohWalletBadge"
	wallet_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wallet_lbl.text = "💰 Campaign Gold: %d G  |  💎 %d Diamonds" % [GameData.campaign_gold, GameData.player_diamonds]
	wallet_lbl.add_theme_font_size_override("font_size", 12)
	wallet_lbl.add_theme_color_override("font_color", Color("#FFD700"))
	vbox.add_child(wallet_lbl)
	
	var scroll = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	
	var ep_vbox = VBoxContainer.new()
	ep_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ep_vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(ep_vbox)
	
	var ep_ids = [301, 302, 303, 304, 305, 306, 307, 308]
	for ep_id in ep_ids:
		var is_branching = (ep_id in [304, 306, 308])
		var c_panel = PanelContainer.new()
		c_panel.name = "CardSinnohEp%d" % ep_id
		var c_sb = StyleBoxFlat.new()
		c_sb.bg_color = Color(0.10, 0.16, 0.22, 0.95)
		c_sb.border_color = Color(0.25, 0.45, 0.65, 0.8)
		c_sb.set_border_width_all(1)
		c_sb.set_corner_radius_all(6)
		c_sb.content_margin_left = 12
		c_sb.content_margin_right = 12
		c_sb.content_margin_top = 8
		c_sb.content_margin_bottom = 8
		c_panel.add_theme_stylebox_override("panel", c_sb)
		ep_vbox.add_child(c_panel)
		
		var cvbox = VBoxContainer.new()
		cvbox.add_theme_constant_override("separation", 3)
		c_panel.add_child(cvbox)
		
		var ep_title = Label.new()
		ep_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ep_title.add_theme_font_size_override("font_size", 13)
		ep_title.add_theme_color_override("font_color", Color(1, 1, 1))
		cvbox.add_child(ep_title)
		
		var ep_desc = Label.new()
		ep_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ep_desc.add_theme_font_size_override("font_size", 11)
		ep_desc.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
		cvbox.add_child(ep_desc)
		
		var ep_rew = Label.new()
		ep_rew.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ep_rew.add_theme_font_size_override("font_size", 11)
		ep_rew.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		cvbox.add_child(ep_rew)
		
		var ep_status = Label.new()
		ep_status.text = "Status: Ready"
		ep_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ep_status.add_theme_font_size_override("font_size", 11)
		ep_status.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		cvbox.add_child(ep_status)
		
		var ep_btn = Button.new()
		ep_btn.custom_minimum_size = Vector2(0, 34)
		ep_btn.add_theme_font_size_override("font_size", 12)
		ep_btn.text = "Embark"
		_apply_retro_button_style(ep_btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		if is_branching:
			ep_btn.pressed.connect(func():
				if GameData.is_drag_scrolling():
					return
				_open_sinnoh_branching_routes_modal(ep_id)
			)
		else:
			ep_btn.pressed.connect(func():
				if GameData.is_drag_scrolling():
					return
				_on_select_sinnoh_episode_pressed(ep_id)
			)
		cvbox.add_child(ep_btn)
		
		sinnoh_episode_cards[ep_id] = {
			"panel": c_panel,
			"title": ep_title,
			"desc": ep_desc,
			"rewards": ep_rew,
			"status": ep_status,
			"btn": ep_btn,
			"is_branching": is_branching
		}
	
	sinnoh_episodes_btn_close = Button.new()
	sinnoh_episodes_btn_close.name = "BtnCloseSinnohEpisodes"
	sinnoh_episodes_btn_close.custom_minimum_size = Vector2(0, 36)
	sinnoh_episodes_btn_close.text = "⬅ Return to Regions"
	sinnoh_episodes_btn_close.add_theme_font_size_override("font_size", 12)
	_apply_retro_button_style(sinnoh_episodes_btn_close, Color(0.25, 0.52, 0.60), Color(0.40, 0.85, 0.95), false)
	sinnoh_episodes_btn_close.pressed.connect(func():
		if GameData.is_drag_scrolling():
			return
		sinnoh_episodes_modal.visible = false
		update_adventure_regions_ui()
		adventure_regions_modal.visible = true
	)
	vbox.add_child(sinnoh_episodes_btn_close)

func _refresh_sinnoh_episodes_ui() -> void:
	if sinnoh_episodes_modal == null:
		return
	var is_es = GameData.is_spanish()
	
	if sinnoh_episodes_title_lbl:
		sinnoh_episodes_title_lbl.text = "❄️ SINNOH • EPISODIOS" if is_es else "❄️ SINNOH • EPISODES"
	if sinnoh_episodes_subtitle_lbl:
		sinnoh_episodes_subtitle_lbl.visible = false
	if sinnoh_episodes_btn_close:
		sinnoh_episodes_btn_close.text = "⬅ Regiones" if is_es else "⬅ Regions"
	
	var wallet_lbl = sinnoh_episodes_modal.find_child("SinnohWalletBadge", true, false) as Label
	if wallet_lbl:
		wallet_lbl.text = "💰 %d G   |   💎 %d" % [GameData.campaign_gold, GameData.player_diamonds]
		
	var episode_meta = {
		301: {
			"title_en": "Episode I: Roark & the Coal Badge",
			"title_es": "Episodio I: Roco y la Medalla Lenteja",
			"desc_en": "Pass through Oreburgh Gate and descend into the coal mine before facing Gym Leader Roark's prehistoric rock team.",
			"desc_es": "Cruza la Puerta Pirita y desciende a la mina de carbón antes de enfrentar a los Pokémon roca prehistóricos del Líder Roco.",
			"badge_en": "Coal Badge",
			"badge_es": "Medalla Lenteja",
			"prev_en": "the Tutorial",
			"prev_es": "el Tutorial"
		},
		302: {
			"title_en": "Episode II: Gardenia & the Forest Badge",
			"title_es": "Episodio II: Gardenia y la Medalla Bosque",
			"desc_en": "Venture through Eterna Forest and solve the clockwork maze to challenge Gym Leader Gardenia's vibrant flora.",
			"desc_es": "Adéntrate en el Bosque Vetusto y resuelve el laberinto vegetal para retar a las plantas de la Líder Gardenia.",
			"badge_en": "Forest Badge",
			"badge_es": "Medalla Bosque",
			"prev_en": "Episode I",
			"prev_es": "el Episodio I"
		},
		303: {
			"title_en": "Episode III: Maylene & the Cobble Badge",
			"title_es": "Episodio III: Brega y la Medalla Adoquín",
			"desc_en": "Travel down Route 214 to Veilstone City and test your fighting spirit against Gym Leader Maylene and Lucario.",
			"desc_es": "Viaja por la Ruta 214 a Ciudad Rocavelo y pon a prueba tu espíritu de combate contra la Líder Brega y Lucario.",
			"badge_en": "Cobble Badge",
			"badge_es": "Medalla Adoquín",
			"prev_en": "Episode II",
			"prev_es": "el Episodio II"
		},
		304: {
			"title_en": "Episode IV: Crasher Wake & the Fen Badge (Branching)",
			"title_es": "Episodio IV: Mananti y la Medalla Ciénaga (Ruta Ramificada)",
			"desc_en": "Explore the Great Marsh wetland safari or plunge into the tidal whirlpool arena of Gym Leader Crasher Wake.",
			"desc_es": "Explora el safari del Gran Pantanal o sumérgete en la arena de torbellinos del Líder Mananti.",
			"badge_en": "Fen Badge",
			"badge_es": "Medalla Ciénaga",
			"prev_en": "Episode III",
			"prev_es": "el Episodio III"
		},
		305: {
			"title_en": "Episode V: Fantina & the Relic Badge",
			"title_es": "Episodio V: Fantina y la Medalla Reliquia",
			"desc_en": "Solve the shadowed flashlight riddles and dance with the spectral mastery of Gym Leader Fantina.",
			"desc_es": "Resuelve los acertijos de linterna y sombras y baila ante la maestría espectral de la Líder Fantina.",
			"badge_en": "Relic Badge",
			"badge_es": "Medalla Reliquia",
			"prev_en": "Episode IV",
			"prev_es": "el Episodio IV"
		},
		306: {
			"title_en": "Episode VI: Byron & the Mine Badge (Branching)",
			"title_es": "Episodio VI: Acerón y la Medalla Mina (Ruta Ramificada)",
			"desc_en": "Train with Aura Guardian Riley inside Iron Island or breach Gym Leader Byron's steel bastion in Canalave City.",
			"desc_es": "Entrena junto a Quinoa en la Isla Hierro o penetra el bastión de acero del Líder Acerón en Ciudad Canal.",
			"badge_en": "Mine Badge",
			"badge_es": "Medalla Mina",
			"prev_en": "Episode V",
			"prev_es": "el Episodio V"
		},
		307: {
			"title_en": "Episode VII: Candice & the Icicle Badge",
			"title_es": "Episodio VII: Inverna y la Medalla Carámbano",
			"desc_en": "Brave the freezing whiteout blizzard of Route 217 and glide through Gym Leader Candice's glacial slopes.",
			"desc_es": "Resiste la ventisca polar de la Ruta 217 y deslízate por las pendientes heladas de la Líder Inverna.",
			"badge_en": "Icicle Badge",
			"badge_es": "Medalla Carámbano",
			"prev_en": "Episode VI",
			"prev_es": "el Episodio VI"
		},
		308: {
			"title_en": "Episode VIII: Volkner & the Beacon Badge (Branching)",
			"title_es": "Episodio VIII: Lectro y la Medalla Faro (Ruta Ramificada)",
			"desc_en": "Halt Cyrus & Dialga atop the Spear Pillar, then conquer Sinnoh's electric lighthouse Gym Leader, Volkner!",
			"desc_es": "Detén a Helio y a Dialga en la Columna Lanza y conquista el Gimnasio eléctrico del Líder Lectro en Ciudad Marina.",
			"badge_en": "Beacon Badge",
			"badge_es": "Medalla Faro",
			"prev_en": "Episode VII",
			"prev_es": "el Episodio VII"
		}
	}
	
	var _fmt_combates := func(n: int) -> String:
		if is_es:
			return "1 Combate" if n == 1 else "%d Combates" % n
		return "1 Battle" if n == 1 else "%d Battles" % n
	
	for ep_id in sinnoh_episode_cards:
		var card = sinnoh_episode_cards[ep_id]
		var meta = episode_meta.get(ep_id, {})
		var panel: PanelContainer = card["panel"]
		_ensure_episode_card_badge_icon(panel, ep_id)
		var lbl_title: Label = card["title"]
		var lbl_desc: Label = card["desc"]
		var lbl_rewards: Label = card["rewards"]
		var lbl_status: Label = card["status"]
		var btn: Button = card["btn"]
		var is_branching: bool = card["is_branching"]
		
		lbl_title.text = meta.get("title_es" if is_es else "title_en", "Episode %d" % ep_id)
		lbl_desc.visible = false
		
		var tot_combates = GameData.get_adventure_episode_total_stages_all_routes(ep_id)
		var tot_dia = GameData.get_adventure_episode_total_diamonds(ep_id)
		lbl_rewards.text = ("⚔️ %d Combates  •  💎 %d" if is_es else "⚔️ %d Battles  •  💎 %d") % [tot_combates, tot_dia]
		
		var is_unlocked = GameData.is_adventure_episode_unlocked(ep_id)
		var is_completed = GameData.is_adventure_episode_completed(ep_id)
		var is_in_progress = (GameData.adventure_current_episode == ep_id and not GameData.adventure_player_team_state.is_empty())
		
		if not is_unlocked:
			panel.modulate = Color(0.7, 0.7, 0.75, 0.8)
			lbl_title.add_theme_color_override("font_color", Color(0.5, 0.6, 0.7))
			lbl_status.text = "🔒 Bloqueado" if is_es else "🔒 Locked"
			lbl_status.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
			btn.text = "🔒 Bloqueado" if is_es else "🔒 Locked"
			btn.disabled = true
			_apply_retro_button_style(btn, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
		elif is_in_progress:
			panel.modulate = Color(1, 1, 1, 1)
			lbl_title.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			var total = GameData.get_adventure_total_stages(ep_id)
			lbl_status.text = ("⚔️ En curso (%d/%d)" if is_es else "⚔️ In Progress (%d/%d)") % [GameData.adventure_current_stage, total]
			lbl_status.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			btn.text = ("🗺️ Rutas" if is_branching else "⛺ Continuar") if is_es else ("🗺️ Routes" if is_branching else "⛺ Continue")
			btn.disabled = false
			_apply_retro_button_style(btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		elif is_completed:
			panel.modulate = Color(1, 1, 1, 1)
			lbl_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			lbl_status.text = "🏅 Completado" if is_es else "🏅 Completed"
			lbl_status.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			btn.text = ("🗺️ Rutas" if is_branching else "🔄 Rejugar") if is_es else ("🗺️ Routes" if is_branching else "🔄 Replay")
			btn.disabled = false
			_apply_retro_button_style(btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		else:
			panel.modulate = Color(1, 1, 1, 1)
			lbl_title.add_theme_color_override("font_color", Color(1, 1, 1))
			lbl_status.text = "🔓 Listo" if is_es else "🔓 Ready"
			lbl_status.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			btn.text = ("🗺️ Rutas ➜" if is_branching else "⚔️ Jugar ➜") if is_es else ("🗺️ Routes ➜" if is_branching else "⚔️ Play ➜")
			btn.disabled = false
			_apply_retro_button_style(btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)

func _on_select_sinnoh_episode_pressed(episode_id: int) -> void:
	if GameData.is_drag_scrolling():
		return
	if not GameData.is_tutorial_completed():
		_show_tutorial_prompt_for_locked_episode()
		return
	if not GameData.is_adventure_episode_unlocked(episode_id):
		return
	if sinnoh_episodes_modal:
		sinnoh_episodes_modal.visible = false
	GameData.campaign_submode = "ADVENTURE"
	GameData.adventure_selected_region = "SINNOH"
	if GameData.adventure_current_episode != episode_id:
		GameData.reset_adventure_episode(episode_id)
	GameData.adventure_current_episode = episode_id
	if GameData.adventure_player_team_state.is_empty():
		open_team_select_for_campaign()
	else:
		update_campaign_ui()
		campaign_modal.visible = true
		_check_and_run_camp_evolutions()

func _open_sinnoh_branching_routes_modal(ep_id: int) -> void:
	sinnoh_current_routes_ep = ep_id
	_setup_sinnoh_routes_modal()
	_refresh_sinnoh_routes_ui(ep_id)
	if sinnoh_episodes_modal:
		sinnoh_episodes_modal.visible = false
	sinnoh_routes_modal.visible = true

func _setup_sinnoh_routes_modal() -> void:
	if sinnoh_routes_modal != null:
		return
	sinnoh_routes_modal = Control.new()
	sinnoh_routes_modal.name = "SinnohRoutesModal"
	sinnoh_routes_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	sinnoh_routes_modal.visible = false
	sinnoh_routes_modal.z_index = 50
	add_child(sinnoh_routes_modal)
	
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.06, 0.08, 0.12, 1.0)
	sinnoh_routes_modal.add_child(bg)
	
	var vbox = VBoxContainer.new()
	vbox.name = "SinnohRoutesBox"
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 20.0
	vbox.offset_top = 28.0
	vbox.offset_right = -20.0
	vbox.offset_bottom = -20.0
	vbox.grow_horizontal = Control.GROW_DIRECTION_BOTH
	vbox.grow_vertical = Control.GROW_DIRECTION_BOTH
	vbox.add_theme_constant_override("separation", 8)
	sinnoh_routes_modal.add_child(vbox)
	
	sinnoh_routes_title_lbl = Label.new()
	sinnoh_routes_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sinnoh_routes_title_lbl.text = "🗺️ SINNOH: BRANCHING ROUTES"
	sinnoh_routes_title_lbl.add_theme_font_size_override("font_size", 15)
	sinnoh_routes_title_lbl.add_theme_color_override("font_color", Color(0.55, 0.80, 1.0))
	vbox.add_child(sinnoh_routes_title_lbl)
	
	sinnoh_routes_subtitle_lbl = Label.new()
	sinnoh_routes_subtitle_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sinnoh_routes_subtitle_lbl.text = "Select an operation sector to proceed with your expedition:"
	sinnoh_routes_subtitle_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sinnoh_routes_subtitle_lbl.add_theme_font_size_override("font_size", 11)
	sinnoh_routes_subtitle_lbl.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
	vbox.add_child(sinnoh_routes_subtitle_lbl)
	
	var scroll = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	
	sinnoh_routes_scroll_vbox = VBoxContainer.new()
	sinnoh_routes_scroll_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sinnoh_routes_scroll_vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(sinnoh_routes_scroll_vbox)
	
	sinnoh_routes_btn_close = Button.new()
	sinnoh_routes_btn_close.name = "BtnCloseSinnohRoutes"
	sinnoh_routes_btn_close.custom_minimum_size = Vector2(0, 36)
	sinnoh_routes_btn_close.text = "⬅ Return to Sinnoh Episodes"
	sinnoh_routes_btn_close.add_theme_font_size_override("font_size", 12)
	_apply_retro_button_style(sinnoh_routes_btn_close, Color(0.25, 0.52, 0.60), Color(0.40, 0.85, 0.95), false)
	sinnoh_routes_btn_close.pressed.connect(func():
		if GameData.is_drag_scrolling():
			return
		sinnoh_routes_modal.visible = false
		_open_sinnoh_episodes_modal()
	)
	vbox.add_child(sinnoh_routes_btn_close)

func _refresh_sinnoh_routes_ui(ep_id: int) -> void:
	if sinnoh_routes_scroll_vbox == null:
		return
	for child in sinnoh_routes_scroll_vbox.get_children():
		sinnoh_routes_scroll_vbox.remove_child(child)
		child.queue_free()
	sinnoh_routes_cards.clear()
	
	var is_es = GameData.is_spanish()
	var _fmt_combates := func(n: int) -> String:
		if is_es:
			return "1 Combate" if n == 1 else "%d Combates" % n
		return "1 Battle" if n == 1 else "%d Battles" % n
	
	if sinnoh_routes_btn_close:
		sinnoh_routes_btn_close.text = "⬅ Volver a Episodios de Sinnoh" if is_es else "⬅ Return to Sinnoh Episodes"
	
	var routes_def = []
	if ep_id == 304:
		sinnoh_routes_title_lbl.text = "🌊 EPISODIO IV: OPERACIONES DE CIUDAD PRADERA" if is_es else "🌊 EPISODE IV: PASTORIA OPERATIONS"
		sinnoh_routes_subtitle_lbl.text = "Explora el Gran Pantanal y sumérgete en el Gimnasio Pradera:" if is_es else "Explore the Great Marsh and dive into Pastoria Gym:"
		var c_mar = GameData.get_adventure_route_stage_count(304, "great_marsh")
		var c_gym = GameData.get_adventure_route_stage_count(304, "pastoria_gym")
		routes_def = [
			{
				"id": "great_marsh",
				"name": ("Gran Pantanal (Safari de Humedales) (%s)" if is_es else "Great Marsh Wetlands Safari (%s)") % _fmt_combates.call(c_mar),
				"desc": "Camina por el lodoso Gran Pantanal y combate depredadores de ciénaga y reclutas del Equipo Galaxia." if is_es else "Trek through the muddy waters of the Great Marsh and clash with elusive swamp predators and Galactic grunts.",
				"rewards": ("%s  |  Recompensa: 💎 %d Diamantes • Desbloquea el Gimnasio Pradera" if is_es else "%s  |  Reward: 💎 %d Diamonds • Unlocks Pastoria Gym") % [_fmt_combates.call(c_mar), GameData.get_adventure_route_diamonds(304, "great_marsh")]
			},
			{
				"id": "pastoria_gym",
				"name": ("Gimnasio Pradera de Mananti (%s)" if is_es else "Pastoria Tidal Gym (%s)") % _fmt_combates.call(c_gym),
				"desc": "Activa los interruptores de nivel de agua y sube al ring contra el luchador de las mareas, ¡Mananti!" if is_es else "Operate the water pump switches and plunge into the ring with the tidal wrestler, Crasher Wake!",
				"rewards": ("%s  |  Recompensa: 💎 %d Diamantes & 🏅 Medalla Ciénaga (¡Victoria Final!)" if is_es else "%s  |  Reward: 💎 %d Diamonds & 🏅 Fen Badge (Final Clear!)") % [_fmt_combates.call(c_gym), GameData.get_adventure_route_diamonds(304, "pastoria_gym")]
			}
		]
	elif ep_id == 306:
		sinnoh_routes_title_lbl.text = "⚙️ EPISODIO VI: OPERACIONES DE CIUDAD CANAL" if is_es else "⚙️ EPISODE VI: CANALAVE OPERATIONS"
		sinnoh_routes_subtitle_lbl.text = "Explora la Isla Hierro con Quinoa y conquista la fortaleza de acero de Acerón:" if is_es else "Explore Iron Island with Riley and breach Byron's steel fortress:"
		var c_isl = GameData.get_adventure_route_stage_count(306, "iron_island")
		var c_gym = GameData.get_adventure_route_stage_count(306, "canalave_gym")
		routes_def = [
			{
				"id": "iron_island",
				"name": ("Isla Hierro (Expedición del Aura) (%s)" if is_es else "Iron Island Aura Expedition (%s)") % _fmt_combates.call(c_isl),
				"desc": "Desciende a las galerías subterráneas junto a Quinoa, frustra la excavación del Equipo Galaxia y despierta el aura." if is_es else "Delve into the subterranean mine shafts with Riley, foil Team Galactic's excavation and awaken your aura bond.",
				"rewards": ("%s  |  Recompensa: 💎 %d Diamantes • Desbloquea el Gimnasio Canal" if is_es else "%s  |  Reward: 💎 %d Diamonds • Unlocks Canalave Gym") % [_fmt_combates.call(c_isl), GameData.get_adventure_route_diamonds(306, "iron_island")]
			},
			{
				"id": "canalave_gym",
				"name": ("Gimnasio Canal de Acerón (%s)" if is_es else "Canalave Steel Gym (%s)") % _fmt_combates.call(c_gym),
				"desc": "Sube por las plataformas móviles de vigas y desafía el bastión de acero inquebrantable del Líder Acerón." if is_es else "Ride the moving girder platforms and shatter the unyielding steel bastion of Gym Leader Byron.",
				"rewards": ("%s  |  Recompensa: 💎 %d Diamantes & 🏅 Medalla Mina (¡Victoria Final!)" if is_es else "%s  |  Reward: 💎 %d Diamonds & 🏅 Mine Badge (Final Clear!)") % [_fmt_combates.call(c_gym), GameData.get_adventure_route_diamonds(306, "canalave_gym")]
			}
		]
	elif ep_id == 308:
		sinnoh_routes_title_lbl.text = "🌌 EPISODIO VIII: COLUMNA LANZA Y CIUDAD MARINA" if is_es else "🌌 EPISODE VIII: SPEAR PILLAR & SUNYSHORE"
		sinnoh_routes_subtitle_lbl.text = "Detén a Helio y a Dialga en el Monte Corona y conquista la última medalla de Sinnoh:" if is_es else "Halt Cyrus & Dialga atop Mt. Coronet and conquer Sinnoh's final Gym:"
		var c_spe = GameData.get_adventure_route_stage_count(308, "spear_pillar")
		var c_gym = GameData.get_adventure_route_stage_count(308, "sunyshore_gym")
		routes_def = [
			{
				"id": "spear_pillar",
				"name": ("Columna Lanza (Cataclismo del Tiempo) (%s)" if is_es else "Spear Pillar (Cataclysm of Time) (%s)") % _fmt_combates.call(c_spe),
				"desc": "Sube al Monte Corona hasta la Columna Lanza. ¡Rompe la Cadena Roja de Helio y apacigua al señor del tiempo, Dialga!" if is_es else "Climb Mt. Coronet to the ancient Spear Pillar. Halt Cyrus's Red Chain and calm the legendary master of time, Dialga!",
				"rewards": ("%s  |  Recompensa: 💎 %d Diamantes • Desbloquea el Gimnasio Marina" if is_es else "%s  |  Reward: 💎 %d Diamonds • Unlocks Sunyshore Gym") % [_fmt_combates.call(c_spe), GameData.get_adventure_route_diamonds(308, "spear_pillar")]
			},
			{
				"id": "sunyshore_gym",
				"name": ("Gimnasio Marina de Lectro (%s)" if is_es else "Sunyshore Electric Gym (%s)") % _fmt_combates.call(c_gym),
				"desc": "Cruza los engranajes solares gigantescos y despierta la pasión dormida del Líder más fuerte de Sinnoh, ¡Lectro!" if is_es else "Traverse the giant solar power gears and awaken the lost passion of Sinnoh's strongest Gym Leader, Volkner.",
				"rewards": ("%s  |  Recompensa: 💎 %d Diamantes & 🏅 Medalla Faro (¡Campaña Conquistada!)" if is_es else "%s  |  Reward: 💎 %d Diamonds & 🏅 Beacon Badge (Campaign Conquered!)") % [_fmt_combates.call(c_gym), GameData.get_adventure_route_diamonds(308, "sunyshore_gym")]
			}
		]
		
	for r in routes_def:
		var r_id: String = str(r["id"])
		var c_panel = PanelContainer.new()
		c_panel.name = "CardSinnohRoute_%s" % r_id
		var c_sb = StyleBoxFlat.new()
		c_sb.bg_color = Color(0.10, 0.16, 0.22, 0.95)
		c_sb.border_color = Color(0.25, 0.45, 0.65, 0.8)
		c_sb.set_border_width_all(1)
		c_sb.set_corner_radius_all(6)
		c_sb.content_margin_left = 12
		c_sb.content_margin_right = 12
		c_sb.content_margin_top = 8
		c_sb.content_margin_bottom = 8
		c_panel.add_theme_stylebox_override("panel", c_sb)
		sinnoh_routes_scroll_vbox.add_child(c_panel)
		
		var cvbox = VBoxContainer.new()
		cvbox.add_theme_constant_override("separation", 3)
		c_panel.add_child(cvbox)
		
		var r_title = Label.new()
		r_title.text = r["name"]
		r_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_title.add_theme_font_size_override("font_size", 13)
		r_title.add_theme_color_override("font_color", Color(1, 1, 1))
		cvbox.add_child(r_title)
		
		var r_desc = Label.new()
		r_desc.text = r["desc"]
		r_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_desc.add_theme_font_size_override("font_size", 11)
		r_desc.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
		cvbox.add_child(r_desc)
		
		var r_rew = Label.new()
		r_rew.text = r["rewards"]
		r_rew.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_rew.add_theme_font_size_override("font_size", 11)
		r_rew.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		cvbox.add_child(r_rew)
		
		var r_status = Label.new()
		r_status.text = "Status: Ready"
		r_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_status.add_theme_font_size_override("font_size", 11)
		r_status.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		cvbox.add_child(r_status)
		
		var r_btn = Button.new()
		r_btn.custom_minimum_size = Vector2(0, 34)
		r_btn.add_theme_font_size_override("font_size", 12)
		r_btn.text = "Select Route"
		_apply_retro_button_style(r_btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		r_btn.pressed.connect(func():
			if GameData.is_drag_scrolling():
				return
			_on_select_sinnoh_route_pressed(ep_id, r_id)
		)
		cvbox.add_child(r_btn)
		
		var is_unlocked = GameData.is_adventure_route_unlocked(ep_id, r_id)
		var is_cleared = GameData.is_adventure_route_completed(ep_id, r_id)
		var is_in_progress = (GameData.adventure_current_episode == ep_id and GameData.get_adventure_selected_route(ep_id) == r_id and not GameData.adventure_player_team_state.is_empty())
		
		if not is_unlocked:
			c_panel.modulate = Color(0.7, 0.7, 0.75, 0.8)
			r_title.add_theme_color_override("font_color", Color(0.5, 0.6, 0.7))
			r_status.text = "Status: 🔒 Bloqueado (Completa la operación previa)" if is_es else "Status: 🔒 Locked (Clear previous sector first)"
			r_status.add_theme_color_override("font_color", Color(0.9, 0.5, 0.4))
			r_btn.text = "🔒 Bloqueado" if is_es else "🔒 Locked"
			r_btn.disabled = true
			_apply_retro_button_style(r_btn, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
		elif is_in_progress:
			c_panel.modulate = Color(1, 1, 1, 1)
			r_title.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			r_status.text = ("Status: ⚔️ En Curso (Combate %d/%d)" if is_es else "Status: ⚔️ Active (%d/%d)") % [
				GameData.adventure_current_stage,
				GameData.get_adventure_total_stages(ep_id)
			]
			r_status.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			r_btn.text = "⚔️ Continuar Operación ➜" if is_es else "⚔️ Resume Operation ➜"
			r_btn.disabled = false
			_apply_retro_button_style(r_btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		elif is_cleared:
			c_panel.modulate = Color(1, 1, 1, 1)
			r_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			r_status.text = "Status: 🏅 ¡Sector Conquistado! • Recompensa reclamada" if is_es else "Status: 🏅 Sector Conquered! • Reward claimed"
			r_status.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			r_btn.text = "🗺️ Rejugar Ruta" if is_es else "🗺️ Replay Route"
			r_btn.disabled = false
			_apply_retro_button_style(r_btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
		else:
			c_panel.modulate = Color(1, 1, 1, 1)
			r_title.add_theme_color_override("font_color", Color(1, 1, 1))
			r_status.text = "Status: ⚡ Disponible • ¡Lista para desplegar!" if is_es else "Status: ⚡ Available • Ready to deploy!"
			r_status.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
			r_btn.text = "⚔️ Iniciar Operación ➜" if is_es else "⚔️ Launch Operation ➜"
			r_btn.disabled = false
			_apply_retro_button_style(r_btn, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)

func _on_select_sinnoh_route_pressed(ep_id: int, route_id: String) -> void:
	if not GameData.is_adventure_route_unlocked(ep_id, route_id):
		return
	if sinnoh_routes_modal:
		sinnoh_routes_modal.visible = false
	if sinnoh_episodes_modal:
		sinnoh_episodes_modal.visible = false
	GameData.campaign_submode = "ADVENTURE"
	GameData.adventure_selected_region = "SINNOH"
	
	var is_same_route = (GameData.adventure_current_episode == ep_id and GameData.get_adventure_selected_route(ep_id) == route_id)
	if is_same_route and not GameData.adventure_player_team_state.is_empty():
		update_campaign_ui()
		campaign_modal.visible = true
		_check_and_run_camp_evolutions()
	else:
		GameData.set_adventure_selected_route(ep_id, route_id)
		GameData.reset_adventure_episode(ep_id)
		GameData.adventure_current_episode = ep_id
		open_team_select_for_campaign()


func _on_hub_tutorial_pressed() -> void:
	if GameData.is_drag_scrolling():
		return
	_show_tutorial_confirmation_modal()

func _setup_tutorial_confirmation_modal() -> void:
	if tutorial_confirm_modal != null:
		return
	tutorial_confirm_modal = Control.new()
	tutorial_confirm_modal.name = "TutorialConfirmModal"
	tutorial_confirm_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	tutorial_confirm_modal.visible = false
	tutorial_confirm_modal.z_index = 85
	add_child(tutorial_confirm_modal)
	
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.04, 0.08, 0.88)
	tutorial_confirm_modal.add_child(bg)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	tutorial_confirm_modal.add_child(center)
	
	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(420, 0)
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.12, 0.18, 0.98)
	sb.border_color = Color(0.3, 0.75, 0.85, 0.9)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 16
	sb.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)
	
	tutorial_confirm_title_lbl = Label.new()
	tutorial_confirm_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tutorial_confirm_title_lbl.text = "🎓 Start Combat Tutorial?"
	tutorial_confirm_title_lbl.add_theme_font_size_override("font_size", 17)
	tutorial_confirm_title_lbl.add_theme_color_override("font_color", Color("#FFD700"))
	vbox.add_child(tutorial_confirm_title_lbl)
	
	var rich_lbl = RichTextLabel.new()
	rich_lbl.bbcode_enabled = true
	rich_lbl.fit_content = true
	rich_lbl.scroll_active = false
	rich_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rich_lbl.custom_minimum_size = Vector2(380, 0)
	rich_lbl.add_theme_font_size_override("normal_font_size", 12)
	rich_lbl.add_theme_color_override("default_color", Color("#CFD8DC"))
	vbox.add_child(rich_lbl)
	tutorial_confirm_msg_lbl = rich_lbl
	
	var btn_row = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	vbox.add_child(btn_row)
	
	btn_cancel_tutorial = Button.new()
	btn_cancel_tutorial.text = "Cancel"
	btn_cancel_tutorial.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_cancel_tutorial.custom_minimum_size = Vector2(0, 36)
	_apply_retro_button_style(btn_cancel_tutorial, Color(0.35, 0.35, 0.40), Color(0.50, 0.50, 0.55), false)
	btn_cancel_tutorial.pressed.connect(func(): tutorial_confirm_modal.visible = false)
	btn_row.add_child(btn_cancel_tutorial)
	
	btn_confirm_tutorial = Button.new()
	btn_confirm_tutorial.text = "⚔️ Start Tutorial"
	btn_confirm_tutorial.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_confirm_tutorial.custom_minimum_size = Vector2(0, 36)
	_apply_retro_button_style(btn_confirm_tutorial, Color(0.20, 0.65, 0.35), Color(0.35, 0.85, 0.50), false)
	btn_confirm_tutorial.pressed.connect(_on_confirm_start_tutorial_pressed)
	btn_row.add_child(btn_confirm_tutorial)

func _show_tutorial_prompt_modal(title: String, msg_bbcode: String, btn_text: String, callback: Callable = Callable()) -> void:
	_setup_tutorial_confirmation_modal()
	tutorial_confirm_title_lbl.text = title
	if tutorial_confirm_msg_lbl is RichTextLabel:
		tutorial_confirm_msg_lbl.text = msg_bbcode
	else:
		tutorial_confirm_msg_lbl.text = msg_bbcode.replace("[b]", "").replace("[/b]", "")
	btn_confirm_tutorial.text = btn_text
	btn_cancel_tutorial.visible = false
	tutorial_prompt_callback = callback
	tutorial_confirm_modal.visible = true

func _show_tutorial_confirmation_modal() -> void:
	_setup_tutorial_confirmation_modal()
	if GameData.tutorial_completed:
		tutorial_confirm_title_lbl.text = GameData.tr_text("🎓 Replay Combat Tutorial?", "🎓 ¿Repetir Tutorial de Combate?")
		tutorial_confirm_msg_lbl.text = GameData.tr_text(
			"You will enter a practice battle to review the fundamentals of Pokémon combat.\n\nDo you want to start now?",
			"Entrarás en una batalla de práctica para repasar los fundamentos del combate Pokémon.\n\n¿Deseas comenzar ahora?"
		)
		btn_confirm_tutorial.text = GameData.tr_text("⚔️ Start Practice", "⚔️ Iniciar Práctica")
	else:
		tutorial_confirm_title_lbl.text = GameData.tr_text("🎓 Start Combat Tutorial?", "🎓 ¿Iniciar Tutorial de Combate?")
		tutorial_confirm_msg_lbl.text = GameData.tr_text(
			"You will enter a guided battle to learn the fundamentals of Pokémon combat.\n\nFirst completion reward: 💎 5 Diamonds & unlocks Episode I!\n\nDo you want to start now?",
			"Entrarás en una batalla guiada para aprender los fundamentos del combate Pokémon.\n\nRecompensa de primera vez: 💎 5 Diamantes ¡y desbloquea el Episodio I!\n\n¿Deseas comenzar ahora?"
		)
		btn_confirm_tutorial.text = GameData.tr_text("⚔️ Start Tutorial", "⚔️ Iniciar Tutorial")
	btn_cancel_tutorial.text = GameData.tr_text("Cancel", "Cancelar")
	btn_cancel_tutorial.visible = true
	tutorial_prompt_callback = Callable()
	tutorial_confirm_modal.visible = true

func _show_tutorial_prompt_for_locked_episode() -> void:
	_setup_tutorial_confirmation_modal()
	tutorial_confirm_title_lbl.text = GameData.tr_text("🔒 Adventure Mode is Locked!", "🔒 ¡Modo Aventura Bloqueado!")
	tutorial_confirm_msg_lbl.text = GameData.tr_text(
		"You must complete the Battle Tutorial first before entering Adventure Mode!\n\nWould you like to start the Tutorial now?",
		"¡Debes completar el Tutorial de Combate primero antes de entrar al Modo Aventura!\n\n¿Deseas iniciar el Tutorial ahora?"
	)
	btn_confirm_tutorial.text = GameData.tr_text("🎓 Start Tutorial", "🎓 Iniciar Tutorial")
	btn_cancel_tutorial.text = GameData.tr_text("Cancel", "Cancelar")
	btn_cancel_tutorial.visible = true
	tutorial_prompt_callback = Callable()
	tutorial_confirm_modal.visible = true

func _on_confirm_start_tutorial_pressed() -> void:
	if tutorial_confirm_modal:
		tutorial_confirm_modal.visible = false
	if tutorial_prompt_callback.is_valid():
		var cb = tutorial_prompt_callback
		tutorial_prompt_callback = Callable()
		cb.call()
		return
	campaign_hub_modal.visible = false
	adventure_episodes_modal.visible = false
	GameData.is_tutorial_mode = true
	GameData.is_campaign_mode = false
	GameData.is_pvp_mode = false
	GameData.is_online_pvp = false
	if GameData.tutorial_completed:
		GameData.tutorial_combat_phase = 1
	if GameData.tutorial_starter_id < 0:
		GameData.set_tutorial_starter(1)
	if bgm_player:
		bgm_player.stop()
	get_tree().call_deferred("change_scene_to_file", "res://scenes/battle.tscn")

func _start_tutorial_flow_or_settings() -> void:
	if not GameData.initial_settings_shown and not GameData.tutorial_completed and GameData.tutorial_step == 1:
		_show_initial_settings_popup()
	else:
		_show_tutorial_step1_intro_guidance()

func _show_initial_settings_popup() -> void:
	_pending_tutorial_after_settings = true
	_on_settings_pressed()
	if btn_close_settings:
		btn_close_settings.text = "🌟 Continuar al Tutorial ➡️" if GameData.is_spanish() else "🌟 Continue to Tutorial ➡️"

func _on_close_settings_pressed() -> void:
	settings_modal.visible = false
	if btn_close_settings:
		btn_close_settings.text = "⬅ Back to Lobby"
	if _pending_tutorial_after_settings:
		_pending_tutorial_after_settings = false
		GameData.initial_settings_shown = true
		GameData.save_profile()
		_show_tutorial_step1_intro_guidance()

func _show_tutorial_step1_intro_guidance() -> void:
	if GameData.player_diamonds < 25:
		GameData.player_diamonds = 25
		GameData.diamonds_changed.emit(GameData.player_diamonds)
		GameData.save_profile()
	_show_tutorial_prompt_modal(
		GameData.tr_text("🎓 Welcome to Pokémon Battle Frontier!", "🎓 ¡Bienvenido a Pokémon Battle Frontier!"),
		GameData.tr_text(
			"Hello, Trainer! To start battling you will need Pokémon cards. Cards are obtained in the Shop by opening Booster Packs with Diamonds 💎.\n\n🎁 You have received [color=gold][b]💎 25 Welcome Diamonds[/b][/color] to buy your first pack!\n\nTap the button below to visit the Shop and open your pack.",
			"¡Hola, Entrenador! Para comenzar tus batallas necesitarás cartas de Pokémon. Las cartas se consiguen en la Tienda abriendo Sobres de Expansión con Diamantes 💎.\n\n🎁 ¡Has recibido [color=gold][b]💎 25 Diamantes[/b][/color] de bienvenida para comprar tu primer sobre!\n\nToca el botón a continuación para ir a la Tienda a abrir tu sobre."
		),
		GameData.tr_text("🛒 Go to Shop ➡️", "🛒 Ir a la Tienda ➡️"),
		func():
			_on_shop_pressed()
	)

func _show_card_anatomy_and_starter_modal() -> void:
	_show_tutorial_prompt_modal(
		GameData.tr_text("🃏 Pokémon Card Anatomy", "🃏 Anatomía de una Carta Pokémon"),
		GameData.tr_text(
			"Congratulations on opening your first Booster Pack!\n\n" +
			"Every Pokémon card has key stats for battle:\n" +
			"• [b]❤️ HP (Hit Points):[/b] The Pokémon's life. If it reaches 0, it is knocked out (KO).\n" +
			"• [b]⚔️ ATK & 🛡️ DEF:[/b] Offensive power and resistance to incoming damage.\n" +
			"• [b]⏩ SPD (Speed):[/b] Determines initiative turn order in each round.\n" +
			"• [b]🌿🔥💧 Types & Weaknesses:[/b] Striking with type advantage grants bonus critical damage (+2 DMG).\n" +
			"• [b]⚡ Energy & Moves:[/b] Moves cost Energy. If you need more, you can use 'Recharge Energy' (+2⚡).\n\n" +
			"Now choose your [color=gold][b]Starter Pokémon[/b][/color] from across the 4 regions to lead your adventure!",
			"¡Felicidades por abrir tu primer Sobre de Expansión!\n\n" +
			"Cada carta de Pokémon cuenta con estadísticas clave para el combate:\n" +
			"• [b]❤️ HP (Puntos de Salud):[/b] La vida del Pokémon. Si llega a 0, queda fuera de combate (KO).\n" +
			"• [b]⚔️ ATK & 🛡️ DEF:[/b] Poder ofensivo y resistencia al daño recibido.\n" +
			"• [b]⏩ SPD (Velocidad):[/b] Define el orden de iniciativa en cada ronda.\n" +
			"• [b]🌿🔥💧 Tipos y Debilidades:[/b] Golpear con ventaja elemental otorga daño crítico adicional (+2 DMG).\n" +
			"• [b]⚡ Energía y Movimientos:[/b] Los movimientos consumen Energía. Si necesitas más, puedes usar 'Recargar Energía' (+2⚡).\n\n" +
			"¡Ahora selecciona a tu [color=gold][b]Pokémon Inicial[/b][/color] de entre las 4 regiones para liderar tu aventura!"
		),
		GameData.tr_text("🌟 Choose Starter Pokémon ➡️", "🌟 Elegir Pokémon Inicial ➡️"),
		func():
			_open_starter_selection_modal()
	)

func _open_starter_selection_modal() -> void:
	if tutorial_confirm_modal:
		tutorial_confirm_modal.visible = false
	if shop_modal:
		shop_modal.visible = false
	if pack_reveal_box:
		pack_reveal_box.visible = false
	if pack_showoff_box:
		pack_showoff_box.visible = false
		showoff_timer_token += 1
	_setup_starter_selection_modal()
	starter_select_modal.z_index = 100
	starter_region_active = "Kanto"
	_update_starter_region_tabs()
	_refresh_starter_cards_display()
	starter_select_modal.visible = true

func _setup_starter_selection_modal() -> void:
	if starter_select_modal != null:
		return
	starter_select_modal = Control.new()
	starter_select_modal.name = "StarterSelectModal"
	starter_select_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	starter_select_modal.visible = false
	starter_select_modal.z_index = 100
	add_child(starter_select_modal)
	
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.04, 0.08, 0.94)
	starter_select_modal.add_child(bg)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	starter_select_modal.add_child(center)
	
	var panel = PanelContainer.new()
	var starter_w: float = minf(460.0, get_viewport_rect().size.x - 24.0)
	var starter_h: float = minf(580.0, get_viewport_rect().size.y - 40.0)
	panel.custom_minimum_size = Vector2(starter_w, starter_h)
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.10, 0.16, 0.98)
	sb.border_color = Color(0.3, 0.75, 0.85, 0.95)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)
	
	var title = Label.new()
	title.text = GameData.tr_text("🌟 CHOOSE YOUR STARTER POKÉMON", "🌟 ELIGE TU POKÉMON INICIAL")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color("#FFD700"))
	vbox.add_child(title)
	
	var subtitle = Label.new()
	subtitle.text = GameData.tr_text("Select a region and choose the companion who will join you on your adventure:", "Selecciona una región y elige al compañero que te acompañará en tu aventura:")
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_font_size_override("font_size", 11)
	subtitle.add_theme_color_override("font_color", Color("#B0BEC5"))
	vbox.add_child(subtitle)
	
	# Tabs Row
	var tabs_row = HBoxContainer.new()
	tabs_row.add_theme_constant_override("separation", 6)
	tabs_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(tabs_row)
	
	var regions = ["Kanto", "Johto", "Hoenn", "Sinnoh"]
	var reg_icons = { "Kanto": "🔴", "Johto": "🟡", "Hoenn": "🟢", "Sinnoh": "🔵" }
	for reg in regions:
		var tab_btn = Button.new()
		tab_btn.text = "%s %s" % [reg_icons.get(reg, ""), reg]
		tab_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab_btn.custom_minimum_size = Vector2(0, 32)
		tab_btn.add_theme_font_size_override("font_size", 11)
		var target_reg = reg
		tab_btn.pressed.connect(func():
			starter_region_active = target_reg
			_update_starter_region_tabs()
			_refresh_starter_cards_display()
		)
		tabs_row.add_child(tab_btn)
		starter_tab_buttons[reg] = tab_btn
		
	# Cards Scroll / Container
	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 360)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	
	var cards_vbox = VBoxContainer.new()
	cards_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(cards_vbox)
	starter_cards_row = cards_vbox

func _update_starter_region_tabs() -> void:
	for reg in starter_tab_buttons.keys():
		var btn = starter_tab_buttons[reg] as Button
		if not btn: continue
		var is_act = (reg == starter_region_active)
		if is_act:
			_apply_retro_button_style(btn, Color(0.20, 0.55, 0.75), Color(0.35, 0.85, 1.0), true)
			btn.add_theme_color_override("font_color", Color("#FFF59D"))
		else:
			_apply_retro_button_style(btn, Color(0.12, 0.16, 0.22), Color(0.25, 0.35, 0.45), false)
			btn.add_theme_color_override("font_color", Color("#90A4AE"))

func _refresh_starter_cards_display() -> void:
	if not starter_cards_row:
		return
	for c in starter_cards_row.get_children():
		starter_cards_row.remove_child(c)
		c.queue_free()
		
	if starter_cards_row.get_parent() is ScrollContainer:
		(starter_cards_row.get_parent() as ScrollContainer).scroll_vertical = 0
		
	var starters_by_reg = {
		"Kanto": [0, 1, 2],
		"Johto": [167, 170, 173],
		"Hoenn": [257, 260, 263],
		"Sinnoh": [392, 395, 398]
	}
	var ids: Array = starters_by_reg.get(starter_region_active, [0, 1, 2])
	
	for pid in ids:
		var d = GameData.pokemon_catalog.get(pid, {})
		if d.is_empty(): continue
		
		var card_panel = PanelContainer.new()
		card_panel.custom_minimum_size = Vector2(0, 80)
		card_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var card_sb = StyleBoxFlat.new()
		var type_color = GameData.get_type_primary_color(str(d.get("type", "NORMAL")))
		card_sb.bg_color = Color(0.09, 0.13, 0.20, 0.96)
		card_sb.border_color = type_color
		card_sb.set_border_width_all(2)
		card_sb.set_corner_radius_all(8)
		card_sb.content_margin_left = 10
		card_sb.content_margin_right = 10
		card_sb.content_margin_top = 8
		card_sb.content_margin_bottom = 8
		card_panel.add_theme_stylebox_override("panel", card_sb)
		
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		card_panel.add_child(hbox)
		
		var tex_rect = TextureRect.new()
		tex_rect.custom_minimum_size = Vector2(56, 56)
		tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var p_tex = GameData.get_pokemon_texture(str(d.get("texture_path", "")))
		if p_tex: tex_rect.texture = p_tex
		hbox.add_child(tex_rect)
		
		var info_vbox = VBoxContainer.new()
		info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vbox.add_theme_constant_override("separation", 2)
		hbox.add_child(info_vbox)
		
		var name_row = HBoxContainer.new()
		name_row.add_theme_constant_override("separation", 6)
		info_vbox.add_child(name_row)
		
		var type_ico = TextureRect.new()
		type_ico.custom_minimum_size = Vector2(16, 16)
		type_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		type_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		type_ico.texture = GameData.get_type_icon_texture(str(d.get("type", "NORMAL")))
		name_row.add_child(type_ico)
		
		var name_lbl = Label.new()
		name_lbl.text = "%s (No. %s)" % [d.get("name", ""), d.get("pokedex_num", "")]
		name_lbl.add_theme_font_size_override("font_size", 13)
		name_lbl.add_theme_color_override("font_color", Color.WHITE)
		name_row.add_child(name_lbl)
		
		var stats_lbl = Label.new()
		var type_title = GameData.tr_text("Type", "Tipo")
		stats_lbl.text = "❤️ HP: %d  |  ⏩ SPD: %d  |  %s: %s" % [int(d.get("hp", 10)), int(d.get("speed", 1)), type_title, str(d.get("type", ""))]
		stats_lbl.add_theme_font_size_override("font_size", 10)
		stats_lbl.add_theme_color_override("font_color", Color("#B0BEC5"))
		info_vbox.add_child(stats_lbl)
		
		var m1 = str(d.get("move1_name", "Tackle"))
		var m2 = str(d.get("move2_name", "Attack"))
		var moves_lbl = Label.new()
		moves_lbl.text = "%s: %s, %s" % [GameData.tr_text("⚔️ Moves", "⚔️ Movimientos"), m1, m2]
		moves_lbl.add_theme_font_size_override("font_size", 10)
		moves_lbl.add_theme_color_override("font_color", Color("#81D4FA"))
		info_vbox.add_child(moves_lbl)
		
		var select_btn = Button.new()
		select_btn.custom_minimum_size = Vector2(110, 36)
		select_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		select_btn.text = GameData.tr_text("⭐ Choose ⭐", "⭐ Elegir ⭐")
		select_btn.add_theme_font_size_override("font_size", 11)
		_apply_retro_button_style(select_btn, type_color.darkened(0.4), type_color, false)
		var chosen_id = pid
		select_btn.pressed.connect(func(): _on_starter_selected(chosen_id))
		hbox.add_child(select_btn)
		
		starter_cards_row.add_child(card_panel)

func _on_starter_selected(starter_id: int) -> void:
	GameData.play_combat_sfx("click")
	GameData.set_tutorial_starter(starter_id)
	GameData.tutorial_step = 3
	GameData.tutorial_combat_phase = 1
	GameData.is_tutorial_mode = true
	GameData.save_profile()
	
	if starter_select_modal:
		starter_select_modal.visible = false
	if shop_modal:
		shop_modal.visible = false
	if pack_reveal_box:
		pack_reveal_box.visible = false
	if pack_showoff_box:
		pack_showoff_box.visible = false
		showoff_timer_token += 1
		
	if bgm_player and bgm_player.playing:
		bgm_player.stop()
	get_tree().change_scene_to_file("res://scenes/battle.tscn")

func _show_camp_evolution_tutorial_guidance() -> void:
	var st_id = GameData.tutorial_starter_id if GameData.tutorial_starter_id >= 0 else 1
	var st_info = GameData.get_tutorial_starter_info(st_id)
	var st_name = str(st_info.get("name", "Starter"))
	var stone_type = str(st_info.get("stone_type", "Fire"))
	var stone_name = GameData.get_stone_display_name(stone_type)
	var owned_stones = GameData.get_campaign_stone_count(stone_type)
	
	var team = GameData.get_active_campaign_team_state()
	var cur_id = int(team[0]["id"]) if not team.is_empty() else st_id
	var already_evolved = (cur_id == int(st_info.get("stage1_id", -1)))
	
	if already_evolved:
		GameData.tutorial_step = 5
		GameData.save_profile()
		_show_camp_combat2_prompt()
		return
		
	if owned_stones <= 0:
		_show_tutorial_prompt_modal(
			GameData.tr_text("⛺ Camp & Evolution", "⛺ Campamento y Evolución"),
			GameData.tr_text(
				"Welcome to the Adventure Camp!\n\nHere your Pokémon gain experience and evolve. Your [b]%s[/b] has maxed out its experience (EXP: MAX), but needs an Evolution Stone to evolve.\n\n✨ Open your Pokémon's Evolution and tap the button with the [b]%s[/b] to purchase it for %d G." % [st_name, stone_name, GameData.ITEM_COST_STONE],
				"¡Bienvenido al Campamento de Aventura!\n\nAquí tus Pokémon ganan experiencia y evolucionan. Tu [b]%s[/b] ya tiene su experiencia al máximo (EXP: MAX), pero necesita una Piedra Evolutiva para evolucionar.\n\n✨ Abre la Evolución de tu Pokémon y pulsa el botón con la [b]%s[/b] para comprarla por %d G." % [st_name, stone_name, GameData.ITEM_COST_STONE]
			),
			GameData.tr_text("✨ Open Evolution ➡️", "✨ Abrir Evolución ➡️"),
			func(): _open_camp_evolution_selector(0)
		)
	else:
		_show_tutorial_prompt_modal(
			GameData.tr_text("✨ Ready to Evolve!", "✨ ¡Listo para Evolucionar!"),
			GameData.tr_text(
				"You now have the [b]%s[/b] in your bag!\n\nNow tap the [b]'✨ Evolve!'[/b] button on your [b]%s[/b]'s card in Camp to begin its evolution." % [stone_name, st_name],
				"¡Ya tienes la [b]%s[/b] en tu mochila!\n\nAhora pulsa el botón [b]'✨ Evolve!'[/b] en la tarjeta de tu [b]%s[/b] en el Campamento para iniciar su evolución." % [stone_name, st_name]
			),
			GameData.tr_text("Understood ➡️", "Entendido ➡️"),
			func(): pass
		)

func _show_camp_combat2_prompt() -> void:
	var st_id = GameData.tutorial_starter_id if GameData.tutorial_starter_id >= 0 else 1
	var st_info = GameData.get_tutorial_starter_info(st_id)
	var s1_id = int(st_info.get("stage1_id", 6))
	var s1_name = "Stage 1"
	if GameData.pokemon_catalog.has(s1_id):
		s1_name = str(GameData.pokemon_catalog[s1_id].get("name", "Stage 1"))
		
	_show_tutorial_prompt_modal(
		GameData.tr_text("🌟 Evolution Complete!", "🌟 ¡Evolución Completada!"),
		GameData.tr_text(
			"Your starter has successfully evolved into [b]%s[/b]!\n\nIt has significantly higher Hit Points, faster Speed, and learned more powerful attacks.\n\n⚔️ Time to test its might in Advanced Combat against another Stage 1 Pokémon and their benched ally!" % s1_name,
			"¡Tu inicial ha evolucionado exitosamente a [b]%s[/b]!\n\nHa aumentado notablemente sus Puntos de Salud, su Velocidad y ha aprendido ataques más poderosos.\n\n⚔️ ¡Es momento de poner a prueba su poder en el Combate Avanzado contra otro Pokémon de Fase 1 y su banca rival!" % s1_name
		),
		GameData.tr_text("⚔️ Start Advanced Battle ➡️", "⚔️ Iniciar Combate Avanzado ➡️"),
		func():
			GameData.tutorial_combat_phase = 2
			GameData.is_tutorial_mode = true
			GameData.save_profile()
			if bgm_player and bgm_player.playing:
				bgm_player.stop()
			get_tree().change_scene_to_file("res://scenes/battle.tscn")
	)

func open_team_select_for_campaign() -> void:
	GameData.is_tutorial_mode = false
	GameData.just_completed_tutorial = false
	GameData.just_completed_tutorial_combat1 = false
	refresh_cards_data_from_catalog()
	team_select_mode = "CAMPAIGN"
	GameData.is_pvp_mode = false
	if qb_mode_row:
		qb_mode_row.visible = false
	current_team_tab = "PLAYER"
	team_sort_mode = "EVO"
	
	if GameData.campaign_submode == "ADVENTURE":
		team_select_title.text = "🗺️ ADVENTURE TEAM"
		var ep_roman = {
			1: "I", 2: "II", 3: "III", 4: "IV", 5: "V", 6: "VI", 7: "VII",
			101: "Johto I", 102: "Johto II", 103: "Johto III", 104: "Johto IV",
			105: "Johto V", 106: "Johto VI", 107: "Johto VII", 108: "Johto VIII",
			201: "Hoenn I", 202: "Hoenn II", 203: "Hoenn III", 204: "Hoenn IV",
			205: "Hoenn V", 206: "Hoenn VI", 207: "Hoenn VII", 208: "Hoenn VIII",
			301: "Sinnoh I", 302: "Sinnoh II", 303: "Sinnoh III", 304: "Sinnoh IV",
			305: "Sinnoh V", 306: "Sinnoh VI", 307: "Sinnoh VII", 308: "Sinnoh VIII"
		}.get(GameData.adventure_current_episode, str(GameData.adventure_current_episode))
		team_select_subtitle.text = GameData.tr_text("Choose 1 to 3 Basic Pokémon for Ep. %s (⏫ = Evolution ready).", "Elige 1 a 3 Básicos para el Ep. %s (⏫ = Evolución lista).") % ep_roman
	elif GameData.campaign_submode == "LAKE_OF_RAGE":
		team_select_title.text = "🌊 EL LAGO DE LA FURIA"
		team_select_subtitle.text = GameData.tr_text("Choose 1 to 3 Pokémon for the Boss Event (All allowed).", "Elige 1 a 3 Pokémon para el Jefe (Todos permitidos).")
	elif GameData.campaign_submode == "PSYCHIC_DUEL":
		team_select_title.text = "🔮 DUELO CONTRA LOS PSÍQUICOS"
		team_select_subtitle.text = GameData.tr_text("Choose 1 to 3 Pokémon for the Psychic Duel (Legendaries allowed).", "Elige 1 a 3 Pokémon para el Duelo Psíquico (Legendarios permitidos).")
	elif GameData.campaign_submode == "CELESTIAL_FLIGHT":
		team_select_title.text = "🪽 EL VUELO CELESTIAL"
		team_select_subtitle.text = GameData.tr_text("Choose 1 to 3 Pokémon for Celestial Flight (Legendaries allowed).", "Elige 1 a 3 Pokémon para El Vuelo Celestial (Legendarios permitidos).")
	elif GameData.campaign_submode == "PRIMAL_CALL":
		team_select_title.text = "🌋 EL LLAMADO PRIMIGENIO"
		team_select_subtitle.text = GameData.tr_text("Choose 1 to 3 Pokémon for Primal Call (Legendaries allowed).", "Elige 1 a 3 Pokémon para El Llamado Primigenio (Legendarios permitidos).")
	elif GameData.campaign_submode == "CHAOS":
		team_select_title.text = "🌌 CHAOS ODYSSEY TEAM"
		team_select_subtitle.text = GameData.tr_text("Choose 1 to 3 Legendary or Stage 2 Dragon Pokémon (Preevolutions required).", "Elige 1 a 3 Pokémon Legendarios o Dragones Fase 2 (requiere anteevoluciones).")
	elif GameData.campaign_submode == "CHAMPIONSHIP":
		team_select_title.text = "🏆 " + GameData.tr_text("CHAMPIONSHIP LEAGUE TEAM", "EQUIPO LIGA DE CAMPEONATO")
		team_select_subtitle.text = GameData.tr_text("Choose 1 to 3 fully evolved Pokémon (Legendaries banned).", "Elige 1 a 3 Pokémon en su fase final (sin Legendarios).")
	else:
		team_select_title.text = "🏟️ POKÉMON STADIUM TEAM"
		team_select_subtitle.text = GameData.tr_text("Choose 1 to 3 Basic Pokémon (⏫ = Evolution ready).", "Elige 1 a 3 Pokémon Básicos (⏫ = Evolución lista).")
	team_select_tabs.visible = false
	
	# Cargar selección del equipo de la campaña activa
	selected_player_ids.clear()
	selected_player_held_items = ["", "", ""]
	if GameData.campaign_submode != "LAKE_OF_RAGE":
		var active_team = GameData.get_active_campaign_team_state()
		if active_team.size() > 0:
			for p in active_team:
				var pid = int(p["id"])
				if not GameData.is_pokemon_unlocked(pid):
					continue
				if pid in [GameData.CRYSTAL_ONIX_ID, GameData.RED_GYARADOS_BOSS_ID, GameData.RED_GYARADOS_CARD_ID]:
					continue
				var cat_entry = GameData.pokemon_catalog.get(pid)
				if not cat_entry:
					continue
				var r = str(cat_entry.get("rarity", "Common")).strip_edges().to_lower()
				var st = str(cat_entry.get("stage", "Basic")).strip_edges().to_lower()
				var ev_from = str(cat_entry.get("evolves_from", "")).strip_edges()
				var is_legendary = ((r in ["legendary", "legendaria", "legendario", "ur", "ultra rare", "boss", "special"]) or (st in ["legendary", "boss", "special"])) and ev_from == ""
				if GameData.campaign_submode == "CHAOS":
					if GameData.is_valid_chaos_pokemon(pid):
						selected_player_ids.append(pid)
						if selected_player_ids.size() - 1 < 3:
							selected_player_held_items[selected_player_ids.size() - 1] = str(p.get("held_item", ""))
				elif GameData.campaign_submode == "CHAMPIONSHIP":
					var ev_to = str(cat_entry.get("evolves_to", "")).strip_edges()
					if not is_legendary and ev_to == "":
						selected_player_ids.append(pid)
						if selected_player_ids.size() - 1 < 3:
							selected_player_held_items[selected_player_ids.size() - 1] = str(p.get("held_item", ""))
				elif GameData.campaign_submode in ["PSYCHIC_DUEL", "CELESTIAL_FLIGHT", "PRIMAL_CALL"]:
					if pid not in GameData.ALL_BOSS_IDS:
						selected_player_ids.append(pid)
						if selected_player_ids.size() - 1 < 3:
							selected_player_held_items[selected_player_ids.size() - 1] = str(p.get("held_item", ""))
				else:
					if not is_legendary:
						selected_player_ids.append(pid)
						if selected_player_ids.size() - 1 < 3:
							selected_player_held_items[selected_player_ids.size() - 1] = str(p.get("held_item", ""))
	# If starting a fresh run, selected_player_ids is cleanly empty so the player can choose freely
			
	update_team_sort_buttons_ui()
	build_team_select_cards_grid()
	update_team_select_ui()
	campaign_modal.visible = false
	campaign_hub_modal.visible = false
	team_select_modal.visible = true

func update_campaign_ui() -> void:
	var cur_gold = GameData.get_active_campaign_gold()
	var cur_inv = GameData.get_active_campaign_inventory()
	var cur_team = GameData.get_active_campaign_team_state()
	
	campaign_gold_lbl.text = "💰 %d G  |  💎 %d" % [cur_gold, GameData.player_diamonds]
	if camp_shop_gold_lbl:
		camp_shop_gold_lbl.text = "💰 %d G  |  💎 %d" % [cur_gold, GameData.player_diamonds]
	var potions = cur_inv.get("potion", 0)
	var super_potions = cur_inv.get("super_potion", 0)
	var hyper_potions = cur_inv.get("hyper_potion", 0)
	var revives = cur_inv.get("revive", 0)
	var remedies = cur_inv.get("remedy", 0)
	var ethers = cur_inv.get("ether", 0)
	var poke_flutes = cur_inv.get("poke_flute", 0)
	var exp_shares = cur_inv.get("exp_share", 0)
	var consumable_count = GameData.get_consumable_items_count(cur_inv)
	var is_consumable_full = (consumable_count >= GameData.MAX_CONSUMABLE_ITEMS)
	
	if btn_camp_bag:
		btn_camp_bag.text = "🎒 %s (%d/10)" % [GameData.tr_text("Bag", "Bolso"), consumable_count]
	if camp_shop_stones_list and camp_shop_modal and camp_shop_modal.visible:
		_refresh_camp_shop_stones_ui()
	campaign_item_count_lbl.text = GameData.tr_text("Bag: %d/10 Consumables | %d Potions", "Bolso: %d/10 Consumibles | %d Pociones") % [consumable_count, potions]
	if campaign_super_potion_count_lbl:
		campaign_super_potion_count_lbl.text = "Inventory: %d Super Potions" % super_potions
	if campaign_hyper_potion_count_lbl:
		campaign_hyper_potion_count_lbl.text = "Inventory: %d Hyper Potions" % hyper_potions
	campaign_remedy_count_lbl.text = "Inventory: %d Remedies" % remedies
	if campaign_poke_flute_count_lbl:
		campaign_poke_flute_count_lbl.text = "Owned: 1 Poké Flute" if poke_flutes > 0 else "Not Owned (Permanent item)"
	campaign_ether_count_lbl.text = "Inventory: %d Ethers" % ethers
	campaign_revive_count_lbl.text = "Inventory: %d Revives" % revives
	
	# Ocultar objetos clave de la tienda (los objetos clave no se venden en la tienda)
	if btn_buy_poke_flute:
		var poke_flute_row = btn_buy_poke_flute.get_parent()
		if poke_flute_row:
			poke_flute_row.visible = false
	# Hiper Poción retirada de la tienda del campamento (solo se obtiene por recompensas)
	if btn_buy_hyper_potion:
		var hyper_potion_row = btn_buy_hyper_potion.get_parent()
		if hyper_potion_row:
			hyper_potion_row.visible = false
	
	# Botones de compra respetan el límite de 10 consumibles
	if is_consumable_full:
		btn_buy_potion.disabled = true
		btn_buy_potion.text = "Lleno (10/10)"
	else:
		btn_buy_potion.disabled = (cur_gold < GameData.ITEM_COST_POTION)
		btn_buy_potion.text = "Buy (%d G)" % GameData.ITEM_COST_POTION

	if btn_buy_super_potion:
		if is_consumable_full:
			btn_buy_super_potion.disabled = true
			btn_buy_super_potion.text = "Lleno (10/10)"
		else:
			btn_buy_super_potion.disabled = (cur_gold < GameData.ITEM_COST_SUPER_POTION)
			btn_buy_super_potion.text = "Buy (%d G)" % GameData.ITEM_COST_SUPER_POTION

	if btn_buy_hyper_potion:
		if is_consumable_full:
			btn_buy_hyper_potion.disabled = true
			btn_buy_hyper_potion.text = "Lleno (10/10)"
		else:
			btn_buy_hyper_potion.disabled = (cur_gold < GameData.ITEM_COST_HYPER_POTION)
			btn_buy_hyper_potion.text = "Buy (%d G)" % GameData.ITEM_COST_HYPER_POTION

	if is_consumable_full:
		btn_buy_remedy.disabled = true
		btn_buy_remedy.text = "Lleno (10/10)"
	else:
		btn_buy_remedy.disabled = (cur_gold < GameData.ITEM_COST_REMEDY)
		btn_buy_remedy.text = "Buy (%d G)" % GameData.ITEM_COST_REMEDY

	if btn_buy_poke_flute:
		btn_buy_poke_flute.disabled = true
		btn_buy_poke_flute.text = "Not for sale"

	if is_consumable_full:
		btn_buy_ether.disabled = true
		btn_buy_ether.text = "Lleno (10/10)"
	else:
		btn_buy_ether.disabled = (cur_gold < GameData.ITEM_COST_ETHER)
		btn_buy_ether.text = "Buy (%d G)" % GameData.ITEM_COST_ETHER

	if is_consumable_full:
		btn_buy_revive.disabled = true
		btn_buy_revive.text = "Lleno (10/10)"
	else:
		btn_buy_revive.disabled = (cur_gold < GameData.ITEM_COST_REVIVE)
		btn_buy_revive.text = "Buy (%d G)" % GameData.ITEM_COST_REVIVE
		
	if camp_shop_modal:
		var btn_buy_mint = camp_shop_modal.find_child("BtnBuyMint", true, false) as Button
		if btn_buy_mint:
			btn_buy_mint.disabled = (cur_gold < GameData.MINT_COST_GOLD)
			btn_buy_mint.text = "Buy (%d G)" % GameData.MINT_COST_GOLD
			_apply_retro_button_style(btn_buy_mint, Color(0.2, 0.6, 0.4), Color(0.3, 0.8, 0.5), false)
		var mint_count_lbl = camp_shop_modal.find_child("MintCountLbl", true, false) as Label
		if mint_count_lbl:
			mint_count_lbl.text = GameData.tr_text("Inventory: %d Mints", "Inventario: %d Mentas") % GameData.player_mints
	
	var camp_title = campaign_modal.get_node_or_null("Box/Title")
	var camp_desc = campaign_modal.get_node_or_null("Box/Desc")
	var camp_team_header = campaign_modal.get_node_or_null("Box/TeamHeader")
	if btn_camp_stadium_guide:
		btn_camp_stadium_guide.visible = (GameData.campaign_submode in ["TOURNAMENT", "CHAOS"])
		if GameData.campaign_submode == "CHAOS":
			btn_camp_stadium_guide.text = "📖 Guía de la Odisea del Caos" if GameData.is_spanish() else "📖 View Chaos Odyssey Guide"
		else:
			btn_camp_stadium_guide.text = "📖 Guía de Encuentros (10 Rondas)" if GameData.is_spanish() else "📖 View Encounters Guide (All 10 Rounds)"
	if btn_championship_history:
		btn_championship_history.visible = (GameData.campaign_submode == "CHAMPIONSHIP")
	if GameData.campaign_submode == "ADVENTURE":
		btn_close_campaign.text = "⬅ Abandon Episode (Resets Run)"
		var ep_id = GameData.adventure_current_episode
		var ep_info = GameData.get_adventure_episode_info(ep_id)
		var total_stages = GameData.get_adventure_total_stages(ep_id)
		var cur_stage = GameData.adventure_current_stage
		btn_change_campaign_team.visible = (cur_stage == 1)
		btn_reset_campaign.text = "🔄 Restart Episode (Resets Stage Progress)"
		
		if ep_id == 5:
			var r_info = GameData.get_adventure_route_info(5, GameData.adventure_ep5_selected_route)
			if camp_title:
				camp_title.text = "🗺️ EPISODE V: %s" % str(r_info.get("name_es", r_info.get("name", "ROUTE"))).to_upper()
			if camp_desc:
				camp_desc.text = str(r_info.get("desc", ep_info.get("subtitle", "Story adventure")))
		elif ep_id == 6:
			var r_info = GameData.get_adventure_route_info(6, GameData.adventure_ep6_selected_route)
			if camp_title:
				camp_title.text = "🗺️ EPISODE VI: %s" % str(r_info.get("name_es", r_info.get("name", "ROUTE"))).to_upper()
			if camp_desc:
				camp_desc.text = str(r_info.get("desc", ep_info.get("subtitle", "Story adventure")))
		elif ep_id == 7:
			var r_info = GameData.get_adventure_route_info(7, GameData.adventure_ep7_selected_route)
			if camp_title:
				camp_title.text = "🗺️ EPISODE VII: %s" % str(r_info.get("name_es", r_info.get("name", "ROUTE"))).to_upper()
			if camp_desc:
				camp_desc.text = str(r_info.get("desc", ep_info.get("subtitle", "Story adventure")))
		else:
			if camp_title:
				camp_title.text = "🗺️ " + ep_info.get("title", "ADVENTURE: EPISODE I").to_upper()
			if camp_desc:
				camp_desc.text = ep_info.get("subtitle", "Story adventure")
		if camp_team_header:
			camp_team_header.text = GameData.tr_text("👥 YOUR TEAM:", "👥 TU EQUIPO:")
			
		if cur_stage > total_stages:
			var badge_name = "Badge"
			if ep_info.get("is_branching", false):
				var cur_route = GameData.get_adventure_selected_route(ep_id)
				var r_info = GameData.get_adventure_route_info(ep_id, cur_route)
				badge_name = str(r_info.get("badge_name", "Operation Complete!"))
			else:
				var stages = ep_info.get("stages", [])
				if stages.size() > 0:
					badge_name = stages[stages.size() - 1].get("badge_name", "Badge")
			campaign_match_lbl.text = "🎉 EPISODE CONQUERED! %s Won!" % badge_name
			btn_start_campaign_battle.text = "🏆 Replay Episode"
			btn_start_campaign_battle.disabled = false
			if campaign_track_diagram:
				campaign_track_diagram.set_campaign_progress(total_stages, total_stages, true, true)
		else:
			var stage_info = GameData.get_adventure_stage_info(ep_id, cur_stage)
			var trainer_name = GameData.get_localized_trainer_name(stage_info, GameData.tr_text("Trainer", "Entrenador"))
			var trainer_title = GameData.get_localized_trainer_title(stage_info, GameData.tr_text("Stage %d", "Fase %d") % cur_stage)
			campaign_match_lbl.text = "🗺️ %s • %s" % [trainer_title, trainer_name]
			btn_start_campaign_battle.text = (
				"⚔️ COMBATE: %s (%d/%d)" if GameData.is_spanish() else "⚔️ BATTLE %s (%d/%d)"
			) % [
				trainer_title.to_upper(),
				cur_stage,
				total_stages
			]
			var any_alive = false
			for p in cur_team:
				if p["current_hp"] > 0:
					any_alive = true
					break
			btn_start_campaign_battle.disabled = not any_alive
			if campaign_track_diagram:
				campaign_track_diagram.set_campaign_progress(total_stages, cur_stage, false, true)
	elif GameData.campaign_submode == "CHAOS":
		btn_close_campaign.text = "⬅ Exit Chaos Camp"
		btn_change_campaign_team.visible = (GameData.chaos_match_number == 1)
		btn_reset_campaign.text = "🔄 Restart Chaos Odyssey"
		
		if camp_title:
			camp_title.text = "🌌 CHAOS ODYSSEY"
		if camp_desc:
			camp_desc.text = GameData.tr_text("6 brutal trials leading to Boss Crystal Onix (900 HP)!", "6 pruebas extremas hasta el Boss Crystal Onix (900 HP).")
		if camp_team_header:
			camp_team_header.text = GameData.tr_text("👥 YOUR TEAM:", "👥 TU EQUIPO:")
		
		var cur_match = GameData.chaos_match_number
		var total_matches = GameData.CHAOS_TOTAL_MATCHES
		var match_info = GameData.get_chaos_match_info(cur_match)
		var is_boss = match_info.get("is_boss", false)
		
		if is_boss:
			campaign_match_lbl.text = "💎 FINAL BOSS: CRYSTAL ONIX (900 HP)"
			btn_start_campaign_battle.text = "💎 CHALLENGE CRYSTAL ONIX!"
		else:
			campaign_match_lbl.text = "🌌 %s • Trial %d / %d" % [match_info.get("phase_name", "Trial"), cur_match, total_matches]
			btn_start_campaign_battle.text = "⚔️ START TRIAL %d (%d/%d)" % [cur_match, cur_match, total_matches]
			
		var any_alive = false
		for p in cur_team:
			if p["current_hp"] > 0:
				any_alive = true
				break
		btn_start_campaign_battle.disabled = not any_alive
		if campaign_track_diagram:
			campaign_track_diagram.set_campaign_progress(total_matches, cur_match, false, true)
	elif GameData.campaign_submode == "CHAMPIONSHIP":
		btn_close_campaign.text = "⬅ Salir de la Liga"
		btn_change_campaign_team.visible = (GameData.championship_match_number == 1)
		btn_reset_campaign.text = "🔄 Reiniciar Liga de Campeonato"
		
		if camp_title:
			camp_title.text = "🏆 LIGA DE CAMPEONATO"
		if camp_desc:
			camp_desc.text = GameData.tr_text("Face 4 Elite Four members and the Champion Rival.", "Vence a 4 miembros del Alto Mando y al Campeón Rival.")
		if camp_team_header:
			camp_team_header.text = GameData.tr_text("👥 YOUR TEAM:", "👥 TU EQUIPO:")
			
		var cur_match = GameData.championship_match_number
		var total_matches = GameData.CHAMPIONSHIP_TOTAL_MATCHES
		var can_play_today = GameData.can_play_championship_today()
		
		if not can_play_today and cur_match == 1:
			campaign_match_lbl.text = "⏳ Completado hoy • Vuelve mañana para un nuevo desafío"
			btn_start_campaign_battle.text = "🔒 Bloqueado por hoy"
			btn_start_campaign_battle.disabled = true
		elif cur_match > total_matches:
			campaign_match_lbl.text = "👑 ¡LIGA CONQUISTADA POR HOY!"
			btn_start_campaign_battle.text = "🏆 Completado hoy"
			btn_start_campaign_battle.disabled = true
		else:
			var match_info = GameData.get_championship_match_info(cur_match)
			var rew_d = GameData.CHAMPIONSHIP_DIAMOND_REWARDS[cur_match - 1]
			var is_champ = match_info.get("is_champion", false)
			var t_name = GameData.get_localized_trainer_name(match_info, GameData.tr_text("Elite Four", "Alto Mando"))
			if is_champ:
				campaign_match_lbl.text = (
					"👑 FASE FINAL: Campeón Rival %s (+💎%d)" if GameData.is_spanish() else "👑 FINAL STAGE: Champion Rival %s (+💎%d)"
				) % [t_name, rew_d]
				btn_start_campaign_battle.text = GameData.tr_text("⚔️ CHALLENGE THE CHAMPION (5/5)", "⚔️ DESAFIAR AL CAMPEÓN (5/5)")
			else:
				campaign_match_lbl.text = (
					"🏆 Fase %d: Alto Mando %s (+💎%d)" if GameData.is_spanish() else "🏆 Stage %d: Elite Four %s (+💎%d)"
				) % [cur_match, t_name, rew_d]
				btn_start_campaign_battle.text = (
					"⚔️ COMBATIR FASE %d (vs %s)" if GameData.is_spanish() else "⚔️ BATTLE STAGE %d (vs %s)"
				) % [cur_match, t_name]
				
			var any_alive = false
			for p in cur_team:
				if p["current_hp"] > 0:
					any_alive = true
					break
			btn_start_campaign_battle.disabled = not any_alive
			
		if campaign_track_diagram:
			campaign_track_diagram.set_campaign_progress(total_matches, cur_match, false, true)
	elif GameData.campaign_submode == "PSYCHIC_DUEL":
		btn_close_campaign.text = "⬅ Abandonar Duelo"
		btn_change_campaign_team.visible = (GameData.psychic_duel_current_round == 1)
		btn_reset_campaign.text = "🔄 Reiniciar Duelo Psíquico"
		if camp_title:
			camp_title.text = "🔮 DUELO CONTRA LOS PSÍQUICOS"
		if camp_desc:
			camp_desc.text = GameData.tr_text("Boss Fight in 3 rounds: Cloned Starters, Mew, and Enraged Mewtwo!", "Boss Fight en 3 rondas: Trío de Iniciales Clonados, Mew y Mewtwo Enfurecido.")
		if camp_team_header:
			camp_team_header.text = GameData.tr_text("👥 YOUR TEAM:", "👥 TU EQUIPO:")
		
		var cur_rnd = GameData.psychic_duel_current_round
		var round_names = {
			1: "Ronda 1/3: Iniciales Clonados (Charizard, Blastoise, Venusaur)",
			2: "Ronda 2/3: Mew Místico (Mew)",
			3: "Ronda 3/3: Mewtwo Enfurecido (280 HP - Escalada Furiosa)"
		}
		campaign_match_lbl.text = "🔮 " + round_names.get(cur_rnd, "Ronda %d/3" % cur_rnd)
		match cur_rnd:
			1:
				btn_start_campaign_battle.text = "⚔️ INICIAR RONDA 1 (vs Iniciales)"
			2:
				btn_start_campaign_battle.text = "⚔️ INICIAR RONDA 2 (vs Mew)"
			3:
				btn_start_campaign_battle.text = "⚔️ INICIAR RONDA FINAL (vs Mewtwo Enfurecido)"
			_:
				btn_start_campaign_battle.text = "⚔️ INICIAR COMBATE"
		
		var any_alive = false
		for p in cur_team:
			if p["current_hp"] > 0:
				any_alive = true
				break
		btn_start_campaign_battle.disabled = not any_alive
		if campaign_track_diagram:
			campaign_track_diagram.set_campaign_progress(3, cur_rnd, false, true)
	elif GameData.campaign_submode == "CELESTIAL_FLIGHT":
		btn_close_campaign.text = "⬅ Abandonar Vuelo"
		btn_change_campaign_team.visible = (GameData.celestial_flight_current_round == 1)
		btn_reset_campaign.text = "🔄 Reiniciar El Vuelo Celestial"
		if camp_title:
			camp_title.text = "🪽 EL VUELO CELESTIAL"
		if camp_desc:
			camp_desc.text = GameData.tr_text("Boss Fight in 3 rounds: Winged Trio, Legendary Birds, and Celestial Lords Lugia & Ho-Oh!", "Boss Fight en 3 rondas: Trío Alado, Aves Legendarias y Señores Celestiales Lugia & Ho-Oh.")
		if camp_team_header:
			camp_team_header.text = GameData.tr_text("👥 YOUR TEAM:", "👥 TU EQUIPO:")
		
		var cur_rnd = GameData.celestial_flight_current_round
		var round_names = {
			1: "Ronda 1/3: Trío Alado (Noctowl, Fearow, Pidgeot)",
			2: "Ronda 2/3: Aves Legendarias (Articuno, Zapdos, Moltres)",
			3: "Ronda 3/3: Señores Celestiales (Lugia & Ho-Oh - Ira Celestial)"
		}
		campaign_match_lbl.text = "🪽 " + round_names.get(cur_rnd, "Ronda %d/3" % cur_rnd)
		match cur_rnd:
			1:
				btn_start_campaign_battle.text = "⚔️ INICIAR RONDA 1 (vs Trío Alado)"
			2:
				btn_start_campaign_battle.text = "⚔️ INICIAR RONDA 2 (vs Aves Legendarias)"
			3:
				btn_start_campaign_battle.text = "⚔️ INICIAR RONDA FINAL (vs Lugia & Ho-Oh)"
			_:
				btn_start_campaign_battle.text = "⚔️ INICIAR COMBATE"
		
		var any_alive = false
		for p in cur_team:
			if p["current_hp"] > 0:
				any_alive = true
				break
		btn_start_campaign_battle.disabled = not any_alive
		if campaign_track_diagram:
			campaign_track_diagram.set_campaign_progress(3, cur_rnd, false, true)
	elif GameData.campaign_submode == "PRIMAL_CALL":
		btn_close_campaign.text = "⬅ Abandonar Llamado"
		btn_change_campaign_team.visible = (GameData.primal_call_current_round == 1)
		btn_reset_campaign.text = "🔄 Reiniciar El Llamado Primigenio"
		if camp_title:
			camp_title.text = "🌋 EL LLAMADO PRIMIGENIO"
		if camp_desc:
			camp_desc.text = GameData.tr_text("Boss Fight in 4 rounds: Team Magma, Team Aqua, Primal Titans and Apex Legendaries!", "Boss Fight en 4 rondas: Team Magma, Team Aqua, Titanes Primigenios y Señores del Cosmos.")
		if camp_team_header:
			camp_team_header.text = GameData.tr_text("👥 YOUR TEAM:", "👥 TU EQUIPO:")
		
		var cur_rnd = GameData.primal_call_current_round
		var round_names = {
			1: "Ronda 1/4: Team Magma (Mightyena, Crobat, Camerupt)",
			2: "Ronda 2/4: Team Aqua (Mightyena, Crobat, Sharpedo)",
			3: "Ronda 3/4: Titanes del Clima (Kyogre & Groudon Primigenios)",
			4: "Ronda 4/4: Señores del Cosmos (Apex Rayquaza & Cosmic Deoxys)"
		}
		campaign_match_lbl.text = "🌋 " + round_names.get(cur_rnd, "Ronda %d/4" % cur_rnd)
		match cur_rnd:
			1:
				btn_start_campaign_battle.text = "⚔️ INICIAR RONDA 1 (vs Team Magma)"
			2:
				btn_start_campaign_battle.text = "⚔️ INICIAR RONDA 2 (vs Team Aqua)"
			3:
				btn_start_campaign_battle.text = "⚔️ INICIAR RONDA 3 (vs Kyogre & Groudon)"
			4:
				btn_start_campaign_battle.text = "⚔️ INICIAR RONDA FINAL (vs Rayquaza & Deoxys)"
			_:
				btn_start_campaign_battle.text = "⚔️ INICIAR COMBATE"
		
		var any_alive = false
		for p in cur_team:
			if p["current_hp"] > 0:
				any_alive = true
				break
		btn_start_campaign_battle.disabled = not any_alive
		if campaign_track_diagram:
			campaign_track_diagram.set_campaign_progress(4, cur_rnd, false, true)
	else:
		# Modo Pokémon Stadium
		btn_close_campaign.text = "⬅ Exit Stadium Camp"
		btn_change_campaign_team.visible = (GameData.campaign_match_number == 1)
		btn_reset_campaign.text = "🔄 Restart Stadium Run (Resets Match Progress)"
		
		if camp_title:
			camp_title.text = "🏟️ POKÉMON STADIUM"
		if camp_desc:
			camp_desc.text = GameData.tr_text("Compete across 4 phases (10 battles) ending in a League Champion Match! HP does not restore automatically.", "Compite en 4 fases (10 combates) cerrando contra un Campeón de la Liga. El HP no se cura entre rondas.")
		if camp_team_header:
			camp_team_header.text = GameData.tr_text("👥 YOUR TEAM:", "👥 TU EQUIPO:")
			
		if GameData.campaign_match_number > GameData.TOURNAMENT_TOTAL_MATCHES:
			campaign_match_lbl.text = "👑 STADIUM CHAMPION!"
			btn_start_campaign_battle.text = "🏆 Start New Stadium Run!"
			btn_start_campaign_battle.disabled = false
			if campaign_track_diagram:
				campaign_track_diagram.set_campaign_progress(GameData.TOURNAMENT_TOTAL_MATCHES, GameData.TOURNAMENT_TOTAL_MATCHES, true, false)
		else:
			var match_info = GameData.get_tournament_match_info(GameData.campaign_match_number)
			var already_claimed = GameData.is_tournament_match_reward_claimed_today(GameData.campaign_match_number)
			var milestone_d = int(match_info.get("reward_diamonds", 0))
			var bonus_str = ""
			if not already_claimed and milestone_d > 0:
				bonus_str = " (+💎%d)" % milestone_d
			elif already_claimed:
				bonus_str = " (%s)" % GameData.tr_text("Reward Claimed Today", "Recompensa reclamada hoy")
			if GameData.campaign_match_number == GameData.TOURNAMENT_TOTAL_MATCHES:
				var c_name = str(match_info.get("champion_name", "League Champion"))
				var c_ace = str(match_info.get("ace_name", "Ace"))
				campaign_match_lbl.text = "👑 %s • %s Lv.10 Foil%s" % [c_name, c_ace, bonus_str]
			else:
				var p_raw = str(match_info.get("phase_name", "Tournament"))
				var p_es_map = {"Classification": "Clasificación", "Elimination": "Eliminatoria", "Grand Finale": "Gran Final"}
				var p_disp = p_es_map.get(p_raw, p_raw) if GameData.is_spanish() else p_raw
				var ace_hint = " • Lv.5 Foil Ace" if GameData.campaign_match_number >= 7 else ""
				campaign_match_lbl.text = "🏆 %s%s%s" % [p_disp, ace_hint, bonus_str]
			btn_start_campaign_battle.text = ("⚔️ INICIAR COMBATE (%d/%d)" if GameData.is_spanish() else "⚔️ START BATTLE (%d/%d)") % [
				GameData.campaign_match_number,
				GameData.TOURNAMENT_TOTAL_MATCHES
			]
			var any_alive = false
			for p in cur_team:
				if p["current_hp"] > 0:
					any_alive = true
					break
			btn_start_campaign_battle.disabled = not any_alive
			if campaign_track_diagram:
				campaign_track_diagram.set_campaign_progress(GameData.TOURNAMENT_TOTAL_MATCHES, GameData.campaign_match_number, false, false)

	# Reconstruir lista de equipo del campamento
	for child in campaign_team_list.get_children():
		child.queue_free()
		
	for i in range(cur_team.size()):
		var p = cur_team[i]
		var is_leader = (i == 0)
		var item_panel = PanelContainer.new()
		var card_sb = StyleBoxFlat.new()
		if is_leader:
			card_sb.bg_color = Color(0.09, 0.13, 0.20, 0.98)
			card_sb.border_color = Color(1.0, 0.82, 0.28, 0.95)
			card_sb.set_border_width_all(2)
		else:
			card_sb.bg_color = Color(0.07, 0.11, 0.17, 0.95)
			card_sb.border_color = Color(0.25, 0.52, 0.60, 0.85)
			card_sb.set_border_width_all(1)
		card_sb.set_corner_radius_all(6)
		card_sb.content_margin_left = 8
		card_sb.content_margin_top = 6
		card_sb.content_margin_right = 8
		card_sb.content_margin_bottom = 6
		item_panel.add_theme_stylebox_override("panel", card_sb)
		
		var card_hbox = HBoxContainer.new()
		card_hbox.add_theme_constant_override("separation", 8)
		item_panel.add_child(card_hbox)
		
		var p_cat_entry = GameData.pokemon_catalog.get(int(p.get("id", -1)), {})
		var p_name = str(p.get("name", p_cat_entry.get("name", "Unknown")))
		var p_type = str(p.get("type", p_cat_entry.get("type", "NORMAL")))
		var p_stage = str(p.get("stage", p_cat_entry.get("stage", "Basic")))
		var p_cur_hp = int(p.get("current_hp", 0))
		var p_max_hp = max(1, int(p.get("max_hp", p_cat_entry.get("hp", 20))))

		# 1. Sprite thumbnail
		var thumb_rect = TextureRect.new()
		thumb_rect.custom_minimum_size = Vector2(52, 52)
		thumb_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		thumb_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var p_tex = GameData.get_pokemon_texture(str(p.get("texture_path", p_cat_entry.get("texture_path", ""))))
		if p_tex: thumb_rect.texture = p_tex
		if p_cur_hp <= 0:
			thumb_rect.modulate = Color(0.45, 0.45, 0.45, 0.70)
		card_hbox.add_child(thumb_rect)
		
		# 2. Pokémon Info
		var vbox = VBoxContainer.new()
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.add_theme_constant_override("separation", 3)
		card_hbox.add_child(vbox)
		
		# Top row: Role, Tier Badge, Type, Name, Stage
		var top_row = HBoxContainer.new()
		top_row.add_theme_constant_override("separation", 5)
		vbox.add_child(top_row)
		
		var role_badge = Label.new()
		role_badge.add_theme_font_size_override("font_size", 10)
		if is_leader:
			role_badge.text = "👑 LEADER"
			role_badge.add_theme_color_override("font_color", Color("#FFD700"))
		else:
			role_badge.text = "🔄 BENCH %d" % i
			role_badge.add_theme_color_override("font_color", Color("#80DEEA"))
		top_row.add_child(role_badge)
		
		var p_tier = str(p.get("tier", p_cat_entry.get("tier", "C"))).strip_edges().to_upper()
		if p_tier == "": p_tier = "C"
		var tier_badge = Label.new()
		tier_badge.text = "[%s]" % p_tier
		tier_badge.add_theme_font_size_override("font_size", 10)
		tier_badge.add_theme_color_override("font_color", GameData.get_tier_color(p_tier))
		top_row.add_child(tier_badge)
		
		var type_ico = TextureRect.new()
		type_ico.custom_minimum_size = Vector2(16, 16)
		type_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		type_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		type_ico.texture = GameData.get_type_icon_texture(p_type)
		top_row.add_child(type_ico)
		
		var top_lbl = Label.new()
		top_lbl.text = p_name
		top_lbl.add_theme_font_size_override("font_size", 12)
		top_lbl.add_theme_color_override("font_color", Color("#E2E8F0"))
		top_row.add_child(top_lbl)
		
		var stage_lbl = Label.new()
		stage_lbl.text = "• %s" % p_stage
		stage_lbl.add_theme_font_size_override("font_size", 10)
		stage_lbl.add_theme_color_override("font_color", Color("#90A4AE"))
		top_row.add_child(stage_lbl)
		
		var h_item_id = str(p.get("held_item", ""))
		if h_item_id != "":
			var held_badge = Button.new()
			held_badge.text = "🎒 %s" % GameData.get_item_display_name(h_item_id)
			held_badge.add_theme_font_size_override("font_size", 10)
			_apply_compact_order_button_style(held_badge, Color(0.70, 0.50, 0.15), Color(0.95, 0.75, 0.25), false)
			held_badge.add_theme_color_override("font_color", Color("#FFD54F"))
			var held_badge_idx = i
			held_badge.pressed.connect(func(): _open_camp_held_item_picker_for_pkmn(held_badge_idx))
			top_row.add_child(held_badge)
		
		# Mid row: HP Bar & Text
		var hp_row = HBoxContainer.new()
		hp_row.add_theme_constant_override("separation", 6)
		
		var hp_bar = ProgressBar.new()
		hp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hp_bar.custom_minimum_size = Vector2(0, 8)
		hp_bar.max_value = p_max_hp
		hp_bar.value = p_cur_hp
		hp_bar.show_percentage = false
		
		var hp_bg = StyleBoxFlat.new()
		hp_bg.bg_color = Color("#181c22")
		hp_bg.border_color = Color("#3e4656")
		hp_bg.set_border_width_all(1)
		hp_bg.set_corner_radius_all(3)
		hp_bar.add_theme_stylebox_override("background", hp_bg)
		
		var ratio = float(p_cur_hp) / float(p_max_hp)
		var fill_color = Color("#58d858")
		var highlight = Color("#88f888")
		if ratio <= 0.2:
			fill_color = Color("#e83030")
			highlight = Color("#f87070")
		elif ratio <= 0.5:
			fill_color = Color("#f8b030")
			highlight = Color("#f8e070")
		var hp_fill = StyleBoxFlat.new()
		hp_fill.bg_color = fill_color
		hp_fill.border_color = highlight
		hp_fill.set_border_width_all(1)
		hp_fill.set_corner_radius_all(3)
		hp_bar.add_theme_stylebox_override("fill", hp_fill)
		hp_row.add_child(hp_bar)
		
		var hp_lbl = Label.new()
		hp_lbl.text = "%d / %d HP" % [p_cur_hp, p_max_hp]
		hp_lbl.add_theme_font_size_override("font_size", 10)
		hp_lbl.add_theme_color_override("font_color", Color("#E2E8F0"))
		hp_row.add_child(hp_lbl)
		vbox.add_child(hp_row)
		
		# EXP Row
		var exp_row = HBoxContainer.new()
		exp_row.add_theme_constant_override("separation", 6)
		var exp_bar = ProgressBar.new()
		exp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		exp_bar.custom_minimum_size = Vector2(0, 6)
		exp_bar.show_percentage = false
		
		var cur_exp = int(p.get("current_exp", 0))
		var req_exp = GameData.get_pokemon_required_exp(int(p.get("id", -1)))
		
		var exp_lbl = Label.new()
		exp_lbl.add_theme_font_size_override("font_size", 10)
		
		var exp_bg = StyleBoxFlat.new()
		exp_bg.bg_color = Color("#181c22")
		exp_bg.border_color = Color("#3e4656")
		exp_bg.set_border_width_all(1)
		exp_bg.set_corner_radius_all(3)
		exp_bar.add_theme_stylebox_override("background", exp_bg)
		
		var exp_fill = StyleBoxFlat.new()
		exp_fill.bg_color = Color("#42a5f5") if cur_exp < req_exp else Color("#ffd700")
		exp_fill.border_color = Color("#90caf9") if cur_exp < req_exp else Color("#fff59d")
		exp_fill.set_border_width_all(1)
		exp_fill.set_corner_radius_all(3)
		exp_bar.add_theme_stylebox_override("fill", exp_fill)
		
		var evo_opts = GameData.get_evolution_options(int(p["id"]), true)
		var stone_req_tag = ""
		if evo_opts.size() == 1:
			stone_req_tag = "%dx %s" % [int(evo_opts[0].get("stone_count", 1)), str(evo_opts[0].get("stone_name", "Stone"))]
		elif evo_opts.size() > 1:
			stone_req_tag = "%dx Stone (%d Branches)" % [int(evo_opts[0].get("stone_count", 1)), evo_opts.size()]

		if req_exp <= 0 or evo_opts.is_empty():
			exp_bar.max_value = 1
			exp_bar.value = 1
			exp_lbl.text = "EXP: MAX"
			exp_lbl.add_theme_color_override("font_color", Color("#81D4FA"))
		else:
			exp_bar.max_value = req_exp
			exp_bar.value = min(req_exp, cur_exp)
			var any_unlocked = false
			for opt in evo_opts:
				if bool(opt.get("is_unlocked", false)):
					any_unlocked = true
					break
			if cur_exp >= req_exp:
				if int(p.get("current_hp", 0)) <= 0:
					exp_lbl.text = "EXP: %d/%d (💀 KO - Revive to Evolve!)" % [cur_exp, req_exp]
					exp_lbl.add_theme_color_override("font_color", Color("#FF8A80"))
				elif any_unlocked:
					exp_lbl.text = "EXP: %d/%d • Ready! (%s)" % [cur_exp, req_exp, stone_req_tag]
					exp_lbl.add_theme_color_override("font_color", Color("#FFD700"))
				else:
					var first_target_name = str(evo_opts[0].get("to_name", "evolution"))
					exp_lbl.text = "EXP: %d/%d 🔒 (Need %s)" % [cur_exp, req_exp, first_target_name]
					exp_lbl.add_theme_color_override("font_color", Color("#FF8A80"))
			else:
				exp_lbl.text = "EXP: %d/%d (%s)" % [cur_exp, req_exp, stone_req_tag]
				exp_lbl.add_theme_color_override("font_color", Color("#64B5F6"))
				
		exp_row.add_child(exp_bar)
		exp_row.add_child(exp_lbl)
		vbox.add_child(exp_row)
		
		# Status Row
		var status_row = HBoxContainer.new()
		status_row.add_theme_constant_override("separation", 6)
		var stat_lbl = Label.new()
		stat_lbl.add_theme_font_size_override("font_size", 10)
		if p_cur_hp <= 0:
			top_lbl.modulate = Color(0.6, 0.6, 0.6)
			stat_lbl.text = "💀 Fainted (Needs Revive)"
			stat_lbl.add_theme_color_override("font_color", Color("#EF5350"))
		elif int(p.get("burn_turns", 0)) > 0 or bool(p.get("is_poisoned", false)):
			var s_list = []
			if int(p.get("burn_turns", 0)) > 0: s_list.append("🔥 Burned (%d)" % int(p.get("burn_turns", 0)))
			if bool(p.get("is_poisoned", false)): s_list.append("🟣 Poisoned")
			stat_lbl.text = ", ".join(s_list)
			stat_lbl.add_theme_color_override("font_color", Color("#FFA726"))
		else:
			stat_lbl.text = "💚 Healthy"
			stat_lbl.add_theme_color_override("font_color", Color("#81C784"))
		status_row.add_child(stat_lbl)
		vbox.add_child(status_row)
		
		# 3. Actions (Evolve, Inspect & Order)
		var card_btns_vbox = VBoxContainer.new()
		card_btns_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		card_btns_vbox.add_theme_constant_override("separation", 4)
		card_btns_vbox.custom_minimum_size = Vector2(104, 0)
		card_hbox.add_child(card_btns_vbox)
		
		# 3.0 Evolve Button (Interactive Camp Evolution with Stones)
		if GameData.campaign_submode != "CHAOS" and req_exp > 0 and not evo_opts.is_empty() and cur_exp >= req_exp and int(p.get("current_hp", 0)) > 0:
			var btn_evo = Button.new()
			btn_evo.custom_minimum_size = Vector2(104, 24)
			btn_evo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn_evo.add_theme_font_size_override("font_size", 10)
			var evo_check = GameData.can_evolve_campaign_pokemon_with_option(i)
			var ready_now = bool(evo_check.get("can_evolve", false))
			btn_evo.text = "✨ Evolve!" if ready_now else "✨ Evolve"
			if ready_now:
				_apply_compact_order_button_style(btn_evo, Color(0.20, 0.72, 0.38), Color(0.35, 0.95, 0.55), false)
				btn_evo.add_theme_color_override("font_color", Color("#FFF59D"))
			else:
				_apply_compact_order_button_style(btn_evo, Color(0.65, 0.48, 0.14), Color(0.95, 0.75, 0.25), false)
				btn_evo.add_theme_color_override("font_color", Color("#FFE082"))
			var evo_team_idx = i
			btn_evo.pressed.connect(func(): _open_camp_evolution_selector(evo_team_idx))
			card_btns_vbox.add_child(btn_evo)
		
		# 3.1 Inspect Button
		var btn_status = Button.new()
		btn_status.custom_minimum_size = Vector2(104, 24)
		btn_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_status.add_theme_font_size_override("font_size", 10)
		btn_status.text = "🔍 Inspect"
		_apply_compact_order_button_style(btn_status, Color(0.20, 0.50, 0.70), Color(0.35, 0.75, 0.95), false)
		var target_p = p
		btn_status.pressed.connect(func(): _open_camp_pokemon_inspector(target_p))
		card_btns_vbox.add_child(btn_status)
		
		# 3.1.5 Quick Heal / Revive Button if damaged
		var c_inv = GameData.get_active_campaign_inventory()
		var has_heals = (c_inv.get("potion", 0) > 0 or c_inv.get("super_potion", 0) > 0 or c_inv.get("hyper_potion", 0) > 0 or c_inv.get("revive", 0) > 0)
		if p_cur_hp < p_max_hp and has_heals:
			var btn_quick_heal = Button.new()
			btn_quick_heal.custom_minimum_size = Vector2(104, 24)
			btn_quick_heal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn_quick_heal.add_theme_font_size_override("font_size", 10)
			var is_p_ko = (p_cur_hp <= 0)
			if is_p_ko:
				btn_quick_heal.text = "❤️ Revive"
				_apply_compact_order_button_style(btn_quick_heal, Color(0.70, 0.25, 0.25), Color(0.95, 0.40, 0.40), false)
			else:
				btn_quick_heal.text = "🧪 Curar" if GameData.is_spanish() else "🧪 Heal"
				_apply_compact_order_button_style(btn_quick_heal, Color(0.18, 0.55, 0.35), Color(0.30, 0.85, 0.55), false)
			btn_quick_heal.pressed.connect(func():
				_on_camp_bag_pressed()
				var target_it = "revive" if is_p_ko else ("potion" if c_inv.get("potion", 0) > 0 else ("super_potion" if c_inv.get("super_potion", 0) > 0 else "hyper_potion"))
				_show_camp_bag_targets(target_it)
			)
			card_btns_vbox.add_child(btn_quick_heal)
		
		# 3.2 Held Item Button
		var btn_held = Button.new()
		btn_held.custom_minimum_size = Vector2(104, 24)
		btn_held.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_held.add_theme_font_size_override("font_size", 10)
		if h_item_id != "":
			btn_held.text = "🎒 %s" % GameData.get_item_display_name(h_item_id)
			_apply_compact_order_button_style(btn_held, Color(0.70, 0.50, 0.15), Color(0.95, 0.75, 0.25), false)
			btn_held.add_theme_color_override("font_color", Color("#FFF59D"))
		else:
			btn_held.text = "🎒 + Item"
			_apply_compact_order_button_style(btn_held, Color(0.22, 0.30, 0.40), Color(0.35, 0.48, 0.65), false)
			btn_held.add_theme_color_override("font_color", Color("#B0BEC5"))
		var held_team_idx = i
		btn_held.pressed.connect(func(): _open_camp_held_item_picker_for_pkmn(held_team_idx))
		card_btns_vbox.add_child(btn_held)
		
		# 3.2 Order Controls (Leader / Bench)
		if cur_team.size() > 1:
			var order_hbox = HBoxContainer.new()
			order_hbox.add_theme_constant_override("separation", 4)
			order_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var cur_idx = i
			var is_fainted = (p_cur_hp <= 0)
			
			if is_leader:
				var btn_demote = Button.new()
				btn_demote.text = "▼ To Bench"
				btn_demote.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				btn_demote.custom_minimum_size = Vector2(104, 22)
				btn_demote.add_theme_font_size_override("font_size", 10)
				_apply_compact_order_button_style(btn_demote, Color(0.28, 0.35, 0.45), Color(0.45, 0.55, 0.70), false)
				btn_demote.pressed.connect(func():
					if GameData.swap_campaign_team_members(0, 1):
						GameData.play_combat_sfx("click")
						update_campaign_ui()
				)
				order_hbox.add_child(btn_demote)
			else:
				var has_down = (cur_idx < cur_team.size() - 1)
				var btn_lead = Button.new()
				btn_lead.text = "👑 Leader"
				btn_lead.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				btn_lead.custom_minimum_size = Vector2(48 if has_down else 74, 22)
				btn_lead.add_theme_font_size_override("font_size", 10)
				if is_fainted:
					btn_lead.disabled = true
					_apply_compact_order_button_style(btn_lead, Color(0.20, 0.20, 0.20), Color(0.35, 0.35, 0.35), true)
				else:
					_apply_compact_order_button_style(btn_lead, Color(0.60, 0.45, 0.10), Color(0.95, 0.75, 0.20), false)
					btn_lead.pressed.connect(func():
						if GameData.set_campaign_team_leader(cur_idx):
							GameData.play_combat_sfx("click")
							update_campaign_ui()
					)
				order_hbox.add_child(btn_lead)
				
				var btn_up = Button.new()
				btn_up.text = "▲"
				btn_up.custom_minimum_size = Vector2(25, 22)
				btn_up.add_theme_font_size_override("font_size", 10)
				if cur_idx == 1 and is_fainted:
					btn_up.disabled = true
					_apply_compact_order_button_style(btn_up, Color(0.20, 0.20, 0.20), Color(0.35, 0.35, 0.35), true)
				else:
					_apply_compact_order_button_style(btn_up, Color(0.22, 0.38, 0.50), Color(0.35, 0.60, 0.80), false)
					btn_up.pressed.connect(func():
						if GameData.swap_campaign_team_members(cur_idx, cur_idx - 1):
							GameData.play_combat_sfx("click")
							update_campaign_ui()
					)
				order_hbox.add_child(btn_up)
				
				if has_down:
					var btn_down = Button.new()
					btn_down.text = "▼"
					btn_down.custom_minimum_size = Vector2(25, 22)
					btn_down.add_theme_font_size_override("font_size", 10)
					_apply_compact_order_button_style(btn_down, Color(0.22, 0.38, 0.50), Color(0.35, 0.60, 0.80), false)
					btn_down.pressed.connect(func():
						if GameData.swap_campaign_team_members(cur_idx, cur_idx + 1):
							GameData.play_combat_sfx("click")
							update_campaign_ui()
					)
					order_hbox.add_child(btn_down)
					
			card_btns_vbox.add_child(order_hbox)
		
		campaign_team_list.add_child(item_panel)

func _apply_compact_order_button_style(btn: Button, border_col: Color, hover_col: Color, is_disabled: bool = false) -> void:
	if not btn:
		return
	var normal_sb = StyleBoxFlat.new()
	normal_sb.bg_color = Color(0.06, 0.08, 0.12, 0.85) if is_disabled else Color(0.09, 0.14, 0.20, 0.95)
	normal_sb.border_color = Color(0.18, 0.24, 0.30, 0.5) if is_disabled else border_col
	normal_sb.set_border_width_all(1)
	normal_sb.set_corner_radius_all(4)
	normal_sb.content_margin_left = 4
	normal_sb.content_margin_right = 4
	normal_sb.content_margin_top = 2
	normal_sb.content_margin_bottom = 2
	
	var hover_sb = normal_sb.duplicate()
	hover_sb.bg_color = Color(0.13, 0.22, 0.32, 1.0)
	hover_sb.border_color = hover_col
	
	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", hover_sb)
	btn.add_theme_stylebox_override("disabled", normal_sb)
	btn.add_theme_color_override("font_disabled_color", Color(0.4, 0.45, 0.5))

func _on_buy_potion_pressed() -> void:
	if GameData.buy_campaign_potion():
		GameData.add_daily_mission_progress("buy_camp_shop", 1)
		GameData.play_combat_sfx("purchase")
		update_campaign_ui()

func _on_buy_super_potion_pressed() -> void:
	if GameData.buy_campaign_super_potion():
		GameData.add_daily_mission_progress("buy_camp_shop", 1)
		GameData.play_combat_sfx("purchase")
		update_campaign_ui()

func _on_buy_hyper_potion_pressed() -> void:
	if GameData.buy_campaign_hyper_potion():
		GameData.add_daily_mission_progress("buy_camp_shop", 1)
		GameData.play_combat_sfx("purchase")
		update_campaign_ui()

func _on_buy_poke_flute_pressed() -> void:
	if GameData.buy_campaign_poke_flute():
		GameData.add_daily_mission_progress("buy_camp_shop", 1)
		GameData.play_combat_sfx("purchase")
		update_campaign_ui()

func _on_buy_revive_pressed() -> void:
	if GameData.buy_campaign_revive():
		GameData.add_daily_mission_progress("buy_camp_shop", 1)
		GameData.play_combat_sfx("purchase")
		update_campaign_ui()

func _on_buy_remedy_pressed() -> void:
	if GameData.buy_campaign_remedy():
		GameData.add_daily_mission_progress("buy_camp_shop", 1)
		GameData.play_combat_sfx("purchase")
		update_campaign_ui()

func _on_buy_ether_pressed() -> void:
	if GameData.buy_campaign_ether():
		GameData.add_daily_mission_progress("buy_camp_shop", 1)
		GameData.play_combat_sfx("purchase")
		update_campaign_ui()

func _on_buy_mint_pressed() -> void:
	var res = GameData.buy_mint_at_camp()
	if res.get("success", false):
		GameData.add_daily_mission_progress("buy_camp_shop", 1)
		GameData.play_combat_sfx("purchase")
		update_campaign_ui()

func _on_camp_shop_pressed() -> void:
	if camp_shop_modal:
		camp_shop_modal.visible = true
		update_campaign_ui()

func _on_camp_bag_pressed() -> void:
	if not camp_bag_modal:
		_setup_camp_modals()
	camp_equipping_team_idx = -1
	equipping_held_item_slot = -1
	if camp_bag_modal:
		camp_bag_modal.visible = true
		camp_bag_targets_view.visible = false
		camp_bag_items_view.visible = true
		if camp_bag_tab_bar: camp_bag_tab_bar.visible = true
		if camp_bag_capacity_lbl: camp_bag_capacity_lbl.visible = true
		_refresh_camp_bag_items_ui()

func _setup_camp_modals() -> void:
	if camp_toolbar != null:
		return
		
	var camp_box = campaign_modal.get_node_or_null("Box")
	if not camp_box:
		return
		
	var status_card = camp_box.get_node_or_null("StatusCard")
	var shop_section = camp_box.get_node_or_null("ShopSection")
	
	# 0. Setup Campaign Track Diagram inside StatusCard
	if status_card and campaign_track_diagram == null:
		var status_row = status_card.get_node_or_null("StatusRow")
		var status_vbox = status_card.get_node_or_null("StatusVBox")
		if not status_vbox:
			status_vbox = VBoxContainer.new()
			status_vbox.name = "StatusVBox"
			status_vbox.add_theme_constant_override("separation", 2)
			if status_row:
				status_card.remove_child(status_row)
				status_vbox.add_child(status_row)
			status_card.add_child(status_vbox)
		
		campaign_track_diagram = CampaignTrackDiagram.new()
		campaign_track_diagram.name = "CampaignTrackDiagram"
		status_vbox.add_child(campaign_track_diagram)
	
	# 1. Crear Camp Toolbar entre StatusCard y TeamHeader
	camp_toolbar = HBoxContainer.new()
	camp_toolbar.name = "CampToolbar"
	camp_toolbar.custom_minimum_size = Vector2(0, 42)
	camp_toolbar.add_theme_constant_override("separation", 10)
	
	btn_camp_shop = Button.new()
	btn_camp_shop.text = "🏪 Camp Shop"
	btn_camp_shop.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_camp_shop.custom_minimum_size = Vector2(0, 40)
	btn_camp_shop.add_theme_font_size_override("font_size", 12)
	_apply_retro_button_style(btn_camp_shop, Color(0.18, 0.55, 0.65), Color(0.35, 0.80, 0.95), true)
	btn_camp_shop.pressed.connect(_on_camp_shop_pressed)
	camp_toolbar.add_child(btn_camp_shop)
	
	btn_camp_bag = Button.new()
	btn_camp_bag.text = "🎒 Bag"
	btn_camp_bag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_camp_bag.custom_minimum_size = Vector2(0, 40)
	btn_camp_bag.add_theme_font_size_override("font_size", 12)
	_apply_retro_button_style(btn_camp_bag, Color(0.65, 0.45, 0.18), Color(0.95, 0.75, 0.35), true)
	btn_camp_bag.pressed.connect(_on_camp_bag_pressed)
	camp_toolbar.add_child(btn_camp_bag)
	
	camp_box.add_child(camp_toolbar)
	if status_card:
		var sc_idx = status_card.get_index()
		camp_box.move_child(camp_toolbar, sc_idx + 1)
		
	# Disable horizontal scrollbar; enable vertical scrolling with hidden scrollbars on TeamScroll
	var team_scroll = camp_box.get_node_or_null("TeamScroll")
	if team_scroll is ScrollContainer:
		team_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		team_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		var hbar = team_scroll.get_h_scroll_bar()
		if hbar:
			hbar.visible = false
			hbar.custom_minimum_size = Vector2.ZERO
		var vbar = team_scroll.get_v_scroll_bar()
		if vbar:
			vbar.visible = false
			vbar.custom_minimum_size = Vector2.ZERO
		
	# 2. Configurar CampShopModal
	camp_shop_modal = Control.new()
	camp_shop_modal.name = "CampShopModal"
	camp_shop_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	camp_shop_modal.visible = false
	camp_shop_modal.z_index = 30
	add_child(camp_shop_modal)
	
	var shop_bg = ColorRect.new()
	shop_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	shop_bg.color = Color(0, 0, 0, 0.75)
	camp_shop_modal.add_child(shop_bg)
	
	var shop_center = CenterContainer.new()
	shop_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	camp_shop_modal.add_child(shop_center)
	
	var shop_panel = PanelContainer.new()
	var shop_w: float = minf(490.0, get_viewport_rect().size.x - 24.0)
	shop_panel.custom_minimum_size = Vector2(shop_w, 0)
	var shop_sb = StyleBoxFlat.new()
	shop_sb.bg_color = Color(0.08, 0.12, 0.18, 0.98)
	shop_sb.border_color = Color(0.25, 0.60, 0.70, 0.90)
	shop_sb.set_border_width_all(2)
	shop_sb.set_corner_radius_all(8)
	shop_sb.content_margin_left = 16
	shop_sb.content_margin_right = 16
	shop_sb.content_margin_top = 14
	shop_sb.content_margin_bottom = 14
	shop_panel.add_theme_stylebox_override("panel", shop_sb)
	shop_center.add_child(shop_panel)
	
	var shop_vbox = VBoxContainer.new()
	shop_vbox.add_theme_constant_override("separation", 10)
	shop_panel.add_child(shop_vbox)
	
	# Header Tienda
	var shop_head_row = HBoxContainer.new()
	var shop_title_lbl = Label.new()
	shop_title_lbl.text = "🏪 CAMP SUPPLY SHOP"
	shop_title_lbl.add_theme_font_size_override("font_size", 16)
	shop_title_lbl.add_theme_color_override("font_color", Color("#FFD700"))
	shop_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_head_row.add_child(shop_title_lbl)
	
	var btn_close_shop_x = Button.new()
	btn_close_shop_x.text = "✕"
	btn_close_shop_x.custom_minimum_size = Vector2(30, 30)
	btn_close_shop_x.pressed.connect(func(): camp_shop_modal.visible = false)
	shop_head_row.add_child(btn_close_shop_x)
	shop_vbox.add_child(shop_head_row)
	
	camp_shop_gold_lbl = Label.new()
	camp_shop_gold_lbl.text = "💰 Gold: 0 G  |  💎 0 Diamonds"
	camp_shop_gold_lbl.add_theme_font_size_override("font_size", 12)
	camp_shop_gold_lbl.add_theme_color_override("font_color", Color("#4DD0E1"))
	shop_vbox.add_child(camp_shop_gold_lbl)
	
	var shop_notice_lbl = Label.new()
	shop_notice_lbl.text = "⚠️ " + GameData.tr_text("Note: Consumable items are not cumulative between campaigns; Key Items are kept permanently.", "Nota: Los objetos consumibles no son acumulables entre campañas; los Objetos Clave se conservan.")
	shop_notice_lbl.add_theme_font_size_override("font_size", 10)
	shop_notice_lbl.add_theme_color_override("font_color", Color(1.0, 0.8, 0.4, 0.95))
	shop_notice_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	shop_vbox.add_child(shop_notice_lbl)
	
	var shop_sep = HSeparator.new()
	shop_vbox.add_child(shop_sep)
	
	# Re-parentar ShopSection dentro de CampShopModal
	if shop_section:
		shop_section.reparent(shop_vbox)
		var old_header = shop_section.get_node_or_null("ShopVBox/ShopHeader")
		if old_header: old_header.visible = false
		var old_hsep = shop_section.get_node_or_null("ShopVBox/ShopHSep")
		if old_hsep: old_hsep.visible = false
		var empty_sb = StyleBoxEmpty.new()
		shop_section.add_theme_stylebox_override("panel", empty_sb)
		
		var p_title = shop_section.get_node_or_null("ShopVBox/PotionRow/ShopInfo/ItemTitle") as Label
		if p_title: p_title.text = GameData.tr_text("Potion (+25 HP to an active PKMN)", "Poción (+25 HP a un PKMN activo)")
		var sp_title = shop_section.get_node_or_null("ShopVBox/SuperPotionRow/SuperPotionInfo/SuperPotionTitle") as Label
		if sp_title: sp_title.text = GameData.tr_text("Super Potion (+60 HP to a PKMN)", "Súper Poción (+60 HP a un PKMN)")
		var hp_title = shop_section.get_node_or_null("ShopVBox/HyperPotionRow/HyperPotionInfo/HyperPotionTitle") as Label
		if hp_title: hp_title.text = GameData.tr_text("Hyper Potion (Full 100% HP Recovery)", "Híper Poción (Recupera el 100% de HP)")
		
		# Fila de la Menta de Naturaleza (500 G)
		var shop_vbox_node = shop_section.get_node_or_null("ShopVBox")
		if shop_vbox_node and not shop_vbox_node.get_node_or_null("MintRow"):
			var mint_row = HBoxContainer.new()
			mint_row.name = "MintRow"
			mint_row.add_theme_constant_override("separation", 10)
			
			var mint_icon = TextureRect.new()
			mint_icon.name = "MintIcon"
			mint_icon.custom_minimum_size = Vector2(36, 36)
			mint_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			mint_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			mint_icon.texture = GameData.get_item_texture("mint")
			mint_row.add_child(mint_icon)
			
			var mint_info = VBoxContainer.new()
			mint_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			mint_info.alignment = BoxContainer.ALIGNMENT_CENTER
			
			var mint_title = Label.new()
			mint_title.name = "MintTitle"
			mint_title.text = GameData.tr_text("Nature Mint (Modifies Pokémon Nature)", "Menta de Naturaleza (Modifica la Naturaleza)")
			mint_title.add_theme_font_size_override("font_size", 12)
			mint_info.add_child(mint_title)
			
			var mint_count_lbl = Label.new()
			mint_count_lbl.name = "MintCountLbl"
			mint_count_lbl.text = GameData.tr_text("Inventory: %d Mints", "Inventario: %d Mentas") % GameData.player_mints
			mint_count_lbl.add_theme_font_size_override("font_size", 11)
			mint_count_lbl.add_theme_color_override("font_color", Color(0.4, 0.9, 0.6))
			mint_info.add_child(mint_count_lbl)
			mint_row.add_child(mint_info)
			
			var btn_buy_mint = Button.new()
			btn_buy_mint.name = "BtnBuyMint"
			btn_buy_mint.text = "Buy (500 G)"
			btn_buy_mint.custom_minimum_size = Vector2(100, 34)
			btn_buy_mint.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			btn_buy_mint.add_theme_font_size_override("font_size", 12)
			_apply_retro_button_style(btn_buy_mint, Color(0.2, 0.6, 0.4), Color(0.3, 0.8, 0.5), false)
			btn_buy_mint.pressed.connect(func():
				_on_buy_mint_pressed()
			)
			mint_row.add_child(btn_buy_mint)
			shop_vbox_node.add_child(mint_row)
		
	# Las Piedras Evolutivas ya NO se venden en la Tienda del Campamento:
	# solo se compran desde el selector de Evolución de cada Pokémon (botón con la textura de la piedra).
	camp_shop_stones_list = null
		
	var shop_bot_sep = HSeparator.new()
	shop_vbox.add_child(shop_bot_sep)
	
	var btn_close_camp_shop = Button.new()
	btn_close_camp_shop.text = "⬅ Back to Camp"
	btn_close_camp_shop.custom_minimum_size = Vector2(0, 36)
	btn_close_camp_shop.add_theme_font_size_override("font_size", 12)
	_apply_retro_button_style(btn_close_camp_shop, Color(0.25, 0.45, 0.55), Color(0.35, 0.65, 0.80), false)
	btn_close_camp_shop.pressed.connect(func():
		camp_shop_modal.visible = false
		update_campaign_ui()
	)
	shop_vbox.add_child(btn_close_camp_shop)
	
	# 3. Configurar CampBagModal (Mochila / Inventario)
	camp_bag_modal = Control.new()
	camp_bag_modal.name = "CampBagModal"
	camp_bag_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	camp_bag_modal.visible = false
	camp_bag_modal.z_index = 30
	add_child(camp_bag_modal)
	
	var bag_bg = ColorRect.new()
	bag_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bag_bg.color = Color(0, 0, 0, 0.75)
	camp_bag_modal.add_child(bag_bg)
	
	var bag_center = CenterContainer.new()
	bag_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	camp_bag_modal.add_child(bag_center)
	
	var bag_panel = PanelContainer.new()
	var bag_w: float = minf(460.0, get_viewport_rect().size.x - 24.0)
	bag_panel.custom_minimum_size = Vector2(bag_w, 0)
	var bag_sb = StyleBoxFlat.new()
	bag_sb.bg_color = Color(0.10, 0.12, 0.16, 0.98)
	bag_sb.border_color = Color(0.75, 0.55, 0.20, 0.90)
	bag_sb.set_border_width_all(2)
	bag_sb.set_corner_radius_all(8)
	bag_sb.content_margin_left = 16
	bag_sb.content_margin_right = 16
	bag_sb.content_margin_top = 14
	bag_sb.content_margin_bottom = 14
	bag_panel.add_theme_stylebox_override("panel", bag_sb)
	bag_center.add_child(bag_panel)
	
	var bag_vbox = VBoxContainer.new()
	bag_vbox.add_theme_constant_override("separation", 10)
	bag_panel.add_child(bag_vbox)
	
	# Header Mochila
	var bag_head_row = HBoxContainer.new()
	var bag_title_lbl = Label.new()
	bag_title_lbl.text = "🎒 INVENTORY & BAG"
	bag_title_lbl.add_theme_font_size_override("font_size", 16)
	bag_title_lbl.add_theme_color_override("font_color", Color("#FFD700"))
	bag_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bag_head_row.add_child(bag_title_lbl)
	
	var btn_close_bag_x = Button.new()
	btn_close_bag_x.text = "✕"
	btn_close_bag_x.custom_minimum_size = Vector2(30, 30)
	btn_close_bag_x.pressed.connect(_close_camp_bag)
	bag_head_row.add_child(btn_close_bag_x)
	bag_vbox.add_child(bag_head_row)
	
	var bag_sub_lbl = Label.new()
	bag_sub_lbl.text = "Manage and use your campaign items on your Pokémon team.\n💡 " + GameData.tr_text("Note: Consumable items are not cumulative between campaigns; Key Items are kept permanently.", "Nota: Los objetos consumibles no son acumulables entre campañas; los Objetos Clave se conservan permanentemente.")
	bag_sub_lbl.add_theme_font_size_override("font_size", 10)
	bag_sub_lbl.add_theme_color_override("font_color", Color("#B0BEC5"))
	bag_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bag_vbox.add_child(bag_sub_lbl)
	
	var bag_sep = HSeparator.new()
	bag_vbox.add_child(bag_sep)

	# Barra de Pestañas de la Mochila (Consumibles vs Objetos Clave)
	camp_bag_tab_bar = HBoxContainer.new()
	camp_bag_tab_bar.name = "CampBagTabBar"
	camp_bag_tab_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	camp_bag_tab_bar.add_theme_constant_override("separation", 10)
	bag_vbox.add_child(camp_bag_tab_bar)

	btn_camp_tab_consumables = Button.new()
	btn_camp_tab_consumables.text = GameData.tr_text("🧪 Item Bag", "🧪 Bolso de Objetos")
	btn_camp_tab_consumables.custom_minimum_size = Vector2(175, 32)
	btn_camp_tab_consumables.add_theme_font_size_override("font_size", 12)
	btn_camp_tab_consumables.pressed.connect(func():
		camp_bag_active_tab = "consumables"
		_refresh_camp_bag_items_ui()
	)
	camp_bag_tab_bar.add_child(btn_camp_tab_consumables)

	btn_camp_tab_key_items = Button.new()
	btn_camp_tab_key_items.text = GameData.tr_text("🎒 Held Items", "🎒 Objetos Equipables")
	btn_camp_tab_key_items.custom_minimum_size = Vector2(150, 32)
	btn_camp_tab_key_items.add_theme_font_size_override("font_size", 12)
	btn_camp_tab_key_items.pressed.connect(func():
		camp_bag_active_tab = "key_items"
		_refresh_camp_bag_items_ui()
	)
	camp_bag_tab_bar.add_child(btn_camp_tab_key_items)

	camp_bag_capacity_lbl = Label.new()
	camp_bag_capacity_lbl.name = "CampBagCapacityLbl"
	camp_bag_capacity_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	camp_bag_capacity_lbl.add_theme_font_size_override("font_size", 11)
	camp_bag_capacity_lbl.add_theme_color_override("font_color", Color("#80DEEA"))
	bag_vbox.add_child(camp_bag_capacity_lbl)
	
	# Contenedor de Items (Vista 1)
	camp_bag_items_view = VBoxContainer.new()
	camp_bag_items_view.add_theme_constant_override("separation", 8)
	bag_vbox.add_child(camp_bag_items_view)
	
	# Contenedor de Selección de Pokémon Objetivo (Vista 2)
	camp_bag_targets_view = VBoxContainer.new()
	camp_bag_targets_view.add_theme_constant_override("separation", 8)
	camp_bag_targets_view.visible = false
	bag_vbox.add_child(camp_bag_targets_view)
	
	camp_bag_prompt_lbl = Label.new()
	camp_bag_prompt_lbl.text = "Select a Pokémon to use item on:"
	camp_bag_prompt_lbl.add_theme_font_size_override("font_size", 13)
	camp_bag_prompt_lbl.add_theme_color_override("font_color", Color("#80DEEA"))
	camp_bag_targets_view.add_child(camp_bag_prompt_lbl)
	
	camp_bag_targets_container = VBoxContainer.new()
	camp_bag_targets_container.add_theme_constant_override("separation", 6)
	camp_bag_targets_view.add_child(camp_bag_targets_container)
	
	var btn_back_to_items = Button.new()
	btn_back_to_items.text = "⬅ Back to Items"
	btn_back_to_items.custom_minimum_size = Vector2(0, 32)
	btn_back_to_items.add_theme_font_size_override("font_size", 11)
	_apply_retro_button_style(btn_back_to_items, Color(0.3, 0.4, 0.5), Color(0.4, 0.6, 0.7), false)
	btn_back_to_items.pressed.connect(func():
		camp_bag_targets_view.visible = false
		camp_bag_items_view.visible = true
		if camp_bag_tab_bar: camp_bag_tab_bar.visible = true
		if camp_bag_capacity_lbl: camp_bag_capacity_lbl.visible = true
		_refresh_camp_bag_items_ui()
	)
	camp_bag_targets_view.add_child(btn_back_to_items)
	
	var bag_bot_sep = HSeparator.new()
	bag_vbox.add_child(bag_bot_sep)
	
	btn_close_camp_bag = Button.new()
	btn_close_camp_bag.text = "⬅ Back to Camp"
	btn_close_camp_bag.custom_minimum_size = Vector2(0, 36)
	btn_close_camp_bag.add_theme_font_size_override("font_size", 12)
	_apply_retro_button_style(btn_close_camp_bag, Color(0.45, 0.35, 0.20), Color(0.70, 0.55, 0.30), false)
	btn_close_camp_bag.pressed.connect(_close_camp_bag)
	bag_vbox.add_child(btn_close_camp_bag)
	
	# 4. Configurar CampPokemonInspectorModal
	_setup_camp_pokemon_inspector_modal()
	
	# 5. Configurar CampEvolutionModal & CampEvolutionSelectorModal
	_setup_camp_evolution_modal()
	_setup_camp_evolution_selector_modal()

func _refresh_camp_shop_stones_ui() -> void:
	if not camp_shop_stones_list:
		return
	for child in camp_shop_stones_list.get_children():
		child.queue_free()
		
	var cur_gold = GameData.get_active_campaign_gold()
	var needed_stones = GameData.get_team_needed_stones()
	var ordered_stones: Array[String] = []
	for st in needed_stones:
		if st in GameData.EVOLUTION_STONE_TYPES and not (st in ordered_stones):
			ordered_stones.append(st)
	for st in GameData.EVOLUTION_STONE_TYPES:
		if not (st in ordered_stones):
			ordered_stones.append(st)
			
	for st_type in ordered_stones:
		var is_needed = (st_type in needed_stones)
		var owned = GameData.get_campaign_stone_count(st_type)
		
		var row = PanelContainer.new()
		var r_sb = StyleBoxFlat.new()
		r_sb.bg_color = Color(0.09, 0.14, 0.22, 0.94) if is_needed else Color(0.06, 0.09, 0.14, 0.90)
		r_sb.border_color = Color(1.0, 0.82, 0.25, 0.88) if is_needed else Color(0.20, 0.35, 0.45, 0.75)
		r_sb.set_border_width_all(1)
		r_sb.set_corner_radius_all(6)
		r_sb.content_margin_left = 8
		r_sb.content_margin_right = 8
		r_sb.content_margin_top = 4
		r_sb.content_margin_bottom = 4
		row.add_theme_stylebox_override("panel", r_sb)
		
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 8)
		row.add_child(hbox)
		
		var ico = TextureRect.new()
		ico.custom_minimum_size = Vector2(28, 28)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.texture = GameData.get_item_texture(st_type)
		hbox.add_child(ico)
		
		var info_v = VBoxContainer.new()
		info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_v.add_theme_constant_override("separation", 1)
		hbox.add_child(info_v)
		
		var top_r = HBoxContainer.new()
		top_r.add_theme_constant_override("separation", 6)
		info_v.add_child(top_r)
		
		var n_lbl = Label.new()
		n_lbl.text = GameData.get_stone_display_name(st_type)
		n_lbl.add_theme_font_size_override("font_size", 11)
		n_lbl.add_theme_color_override("font_color", Color("#FFF59D") if is_needed else Color.WHITE)
		top_r.add_child(n_lbl)
		
		if is_needed:
			var badge_lbl = Label.new()
			badge_lbl.text = "★ Team"
			badge_lbl.add_theme_font_size_override("font_size", 10)
			badge_lbl.add_theme_color_override("font_color", Color("#69F0AE"))
			top_r.add_child(badge_lbl)
			
		var own_lbl = Label.new()
		own_lbl.text = "[Owned: %d]" % owned
		own_lbl.add_theme_font_size_override("font_size", 10)
		own_lbl.add_theme_color_override("font_color", Color("#FFD54F") if owned > 0 else Color("#78909C"))
		top_r.add_child(own_lbl)
		
		var buy_btn = Button.new()
		buy_btn.custom_minimum_size = Vector2(88, 28)
		buy_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		buy_btn.add_theme_font_size_override("font_size", 10)
		buy_btn.text = "Buy (%d G)" % GameData.ITEM_COST_STONE
		
		var is_tutorial_stage4 = (not GameData.tutorial_completed and GameData.tutorial_step == 4)
		var st_req_type = ""
		if is_tutorial_stage4:
			var starter_inf = GameData.get_tutorial_starter_info(GameData.tutorial_starter_id)
			st_req_type = str(starter_inf.get("stone_type", "Fire"))
			
		if is_tutorial_stage4:
			if st_type == st_req_type:
				buy_btn.disabled = (cur_gold < GameData.ITEM_COST_STONE)
				buy_btn.text = "Buy (10 G) 👈"
			else:
				buy_btn.disabled = true
		else:
			buy_btn.disabled = (cur_gold < GameData.ITEM_COST_STONE)
			
		if not buy_btn.disabled:
			_apply_retro_button_style(buy_btn, Color(0.20, 0.58, 0.38), Color(0.35, 0.85, 0.58), false)
		else:
			_apply_retro_button_style(buy_btn, Color(0.25, 0.30, 0.35), Color(0.35, 0.40, 0.45), false)
		var target_stone = st_type
		buy_btn.pressed.connect(func():
			if GameData.is_drag_scrolling():
				return
			if GameData.buy_campaign_stone(target_stone):
				GameData.add_daily_mission_progress("buy_camp_shop", 1)
				GameData.play_combat_sfx("purchase")
				update_campaign_ui()
				if is_tutorial_stage4 and target_stone == st_req_type:
					var st_name = str(GameData.get_tutorial_starter_info(GameData.tutorial_starter_id).get("name", "Starter"))
					_show_tutorial_prompt_modal(
						GameData.tr_text("💎 Stone Purchased!", "💎 ¡Piedra Comprada!"),
						GameData.tr_text(
							"You have acquired the required Evolution Stone!\n\nNow close the Supply Shop and tap [b]'✨ Evolve!'[/b] on your [b]%s[/b] to perform the evolution." % st_name,
							"¡Has adquirido la Piedra requerida!\n\nAhora cierra la Tienda de Suministros y pulsa [b]'✨ Evolve!'[/b] en tu [b]%s[/b] para realizar la evolución." % st_name
						),
						GameData.tr_text("Evolve Now! ✨", "¡A Evolucionar! ✨"),
						func():
							camp_shop_modal.visible = false
					)
		)
		hbox.add_child(buy_btn)
		camp_shop_stones_list.add_child(row)

func _close_camp_bag() -> void:
	if camp_bag_modal:
		camp_bag_modal.visible = false
	if equipping_held_item_slot >= 0:
		equipping_held_item_slot = -1
		update_team_select_ui()
	elif camp_equipping_team_idx >= 0:
		camp_equipping_team_idx = -1
		update_campaign_ui()
	elif campaign_modal and campaign_modal.visible:
		update_campaign_ui()

func _open_camp_held_item_picker_for_pkmn(pkmn_idx: int) -> void:
	if not camp_bag_modal:
		_setup_camp_modals()
	equipping_held_item_slot = -1
	camp_equipping_team_idx = pkmn_idx
	camp_bag_active_tab = "key_items"
	if camp_bag_modal:
		camp_bag_modal.visible = true
		if camp_bag_targets_view:
			camp_bag_targets_view.visible = false
		if camp_bag_items_view:
			camp_bag_items_view.visible = true
		_refresh_camp_bag_items_ui()

func _open_camp_bag_for_held_item(slot_idx: int) -> void:
	if not camp_bag_modal:
		_setup_camp_modals()
	camp_equipping_team_idx = -1
	equipping_held_item_slot = slot_idx
	camp_bag_active_tab = "key_items"
	if camp_bag_modal:
		camp_bag_modal.visible = true
		if camp_bag_targets_view:
			camp_bag_targets_view.visible = false
		if camp_bag_items_view:
			camp_bag_items_view.visible = true
		_refresh_camp_bag_items_ui()

func _remove_pokemon_at_team_slot(slot_idx: int) -> void:
	var is_player = (team_select_mode == "CAMPAIGN" or current_team_tab == "PLAYER")
	var team = selected_player_ids if is_player else selected_enemy_ids
	if slot_idx < 0 or slot_idx >= team.size():
		return
	team.remove_at(slot_idx)
	if is_player and slot_idx < selected_player_held_items.size():
		selected_player_held_items.remove_at(slot_idx)
		selected_player_held_items.append("")
	update_team_select_ui()

func _setup_slots_container_held_item_buttons() -> void:
	if not slot_item_btns.is_empty():
		return
	var slots = [
		team_select_modal.get_node_or_null("Box/SlotsContainer/Slot1"),
		team_select_modal.get_node_or_null("Box/SlotsContainer/Slot2"),
		team_select_modal.get_node_or_null("Box/SlotsContainer/Slot3")
	]
	var labels = [slot1_lbl, slot2_lbl, slot3_lbl]
	var pokeball_empty_tex = load("res://assets/ui/menu_pokeball.png") if ResourceLoader.exists("res://assets/ui/menu_pokeball.png") else null
	var pokeball_active_tex = load("res://assets/ui/menu_pokeball_active.png") if ResourceLoader.exists("res://assets/ui/menu_pokeball_active.png") else pokeball_empty_tex
	team_slot_views.clear()

	for i in range(3):
		var slot_panel: PanelContainer = slots[i]
		var lbl: Label = labels[i]
		if not slot_panel or not lbl:
			continue
		slot_panel.custom_minimum_size = Vector2(0, 128)
		slot_panel.remove_child(lbl)

		var vbox = VBoxContainer.new()
		vbox.name = "SlotVBox"
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		vbox.add_theme_constant_override("separation", 4)
		slot_panel.add_child(vbox)

		# 1. Role Header Pill (Leader / Bench 1 / Bench 2)
		var role_pill = PanelContainer.new()
		role_pill.name = "RolePill"
		role_pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var role_lbl = Label.new()
		role_lbl.name = "RoleLabel"
		role_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		role_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		role_lbl.add_theme_font_size_override("font_size", 10)
		role_pill.add_child(role_lbl)
		vbox.add_child(role_pill)

		# 2. Interactive Pokéball + Pokémon Sprite Area (Click to remove!)
		var sprite_center = CenterContainer.new()
		sprite_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.add_child(sprite_center)

		var sprite_btn = Button.new()
		sprite_btn.name = "BtnSlotSprite%d" % (i + 1)
		sprite_btn.custom_minimum_size = Vector2(64, 64)
		sprite_btn.focus_mode = Control.FOCUS_NONE
		sprite_btn.mouse_default_cursor_shape = Control.CURSOR_ARROW
		sprite_btn.clip_contents = false

		var sb_sprite_normal = StyleBoxFlat.new()
		sb_sprite_normal.bg_color = Color(0.05, 0.08, 0.13, 0.92)
		sb_sprite_normal.border_color = Color(0.28, 0.42, 0.58, 0.75)
		sb_sprite_normal.set_border_width_all(2)
		sb_sprite_normal.set_corner_radius_all(32)

		var sb_sprite_hover = sb_sprite_normal.duplicate()
		sb_sprite_hover.bg_color = Color(0.22, 0.08, 0.10, 0.95)
		sb_sprite_hover.border_color = Color(0.95, 0.35, 0.35, 0.95)

		var sb_sprite_disabled = sb_sprite_normal.duplicate()
		sb_sprite_disabled.bg_color = Color(0.04, 0.06, 0.10, 0.78)
		sb_sprite_disabled.border_color = Color(0.22, 0.30, 0.42, 0.55)

		sprite_btn.add_theme_stylebox_override("normal", sb_sprite_normal)
		sprite_btn.add_theme_stylebox_override("hover", sb_sprite_hover)
		sprite_btn.add_theme_stylebox_override("pressed", sb_sprite_hover)
		sprite_btn.add_theme_stylebox_override("disabled", sb_sprite_disabled)

		# Pokéball background watermark texture inside sprite slot
		var pb_margin = MarginContainer.new()
		pb_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
		pb_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pb_margin.add_theme_constant_override("margin_left", 9)
		pb_margin.add_theme_constant_override("margin_right", 9)
		pb_margin.add_theme_constant_override("margin_top", 9)
		pb_margin.add_theme_constant_override("margin_bottom", 9)
		sprite_btn.add_child(pb_margin)

		var pb_bg = TextureRect.new()
		pb_bg.name = "PokeballBg"
		pb_bg.texture = pokeball_empty_tex
		pb_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pb_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pb_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pb_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pb_bg.modulate = Color(0.82, 0.90, 1.0, 0.42)
		pb_margin.add_child(pb_bg)

		# Pokémon Sprite overlaid on Pokéball texture
		var pk_margin = MarginContainer.new()
		pk_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
		pk_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pk_margin.add_theme_constant_override("margin_left", 4)
		pk_margin.add_theme_constant_override("margin_right", 4)
		pk_margin.add_theme_constant_override("margin_top", 4)
		pk_margin.add_theme_constant_override("margin_bottom", 4)
		sprite_btn.add_child(pk_margin)

		var pk_sprite = TextureRect.new()
		pk_sprite.name = "PokemonSprite"
		pk_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pk_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pk_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pk_sprite.visible = false
		pk_margin.add_child(pk_sprite)

		# Small corner "✕" remove indicator badge (visible when occupied)
		var rm_badge = PanelContainer.new()
		rm_badge.name = "RemoveBadge"
		rm_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rm_badge.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		rm_badge.offset_left = -16
		rm_badge.offset_top = -2
		rm_badge.offset_right = 2
		rm_badge.offset_bottom = 16
		var rm_sb = StyleBoxFlat.new()
		rm_sb.bg_color = Color(0.82, 0.18, 0.22, 0.96)
		rm_sb.border_color = Color(1.0, 0.85, 0.85, 0.95)
		rm_sb.set_border_width_all(1)
		rm_sb.set_corner_radius_all(9)
		rm_badge.add_theme_stylebox_override("panel", rm_sb)
		var rm_lbl = Label.new()
		rm_lbl.text = "✕"
		rm_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rm_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		rm_lbl.add_theme_font_size_override("font_size", 9)
		rm_lbl.add_theme_color_override("font_color", Color.WHITE)
		rm_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rm_badge.add_child(rm_lbl)
		rm_badge.visible = false
		sprite_btn.add_child(rm_badge)

		var s_idx = i
		sprite_btn.pressed.connect(func(): _remove_pokemon_at_team_slot(s_idx))
		sprite_center.add_child(sprite_btn)

		# 3. Pokémon Name Label
		lbl.custom_minimum_size = Vector2(0, 18)
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		vbox.add_child(lbl)

		# 4. Held Item Button
		var btn = Button.new()
		btn.name = "BtnHeldItem%d" % (i + 1)
		btn.custom_minimum_size = Vector2(0, 24)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 10)
		btn.text = GameData.tr_text("🎒 + Item", "🎒 + Objeto")
		_apply_retro_button_style(btn, Color(0.20, 0.25, 0.32), Color(0.40, 0.50, 0.65), false)
		btn.pressed.connect(func(): _open_camp_bag_for_held_item(s_idx))
		vbox.add_child(btn)
		slot_item_btns.append(btn)

		team_slot_views.append({
			"panel": slot_panel,
			"role_pill": role_pill,
			"role_lbl": role_lbl,
			"sprite_btn": sprite_btn,
			"pb_bg": pb_bg,
			"pk_sprite": pk_sprite,
			"rm_badge": rm_badge,
			"name_lbl": lbl,
			"pb_empty_tex": pokeball_empty_tex,
			"pb_active_tex": pokeball_active_tex,
			"sb_sprite_normal": sb_sprite_normal,
			"sb_sprite_hover": sb_sprite_hover,
			"sb_sprite_disabled": sb_sprite_disabled
		})

func _refresh_camp_bag_items_ui() -> void:
	if not camp_bag_items_view:
		return
	for child in camp_bag_items_view.get_children():
		child.queue_free()
		
	var inv = GameData.get_active_campaign_inventory()
	var consumable_count = GameData.get_consumable_items_count(inv)
	
	if camp_bag_tab_bar:
		camp_bag_tab_bar.visible = true
	if camp_bag_capacity_lbl:
		camp_bag_capacity_lbl.visible = true
		
	if btn_close_camp_bag:
		if equipping_held_item_slot >= 0:
			btn_close_camp_bag.text = GameData.tr_text("⬅ Back to Team Selection", "⬅ Volver a Selección de Equipo")
		else:
			btn_close_camp_bag.text = GameData.tr_text("⬅ Back to Camp", "⬅ Volver al Campamento")

	if btn_camp_tab_consumables and btn_camp_tab_key_items:
		btn_camp_tab_consumables.text = "🧪 %s (%d/10)" % [GameData.tr_text("Bag", "Bolso"), consumable_count]
		btn_camp_tab_key_items.text = GameData.tr_text("🎒 Held Items", "🎒 Objetos")
		if camp_bag_active_tab == "consumables":
			_apply_retro_button_style(btn_camp_tab_consumables, Color(0.20, 0.45, 0.65), Color(0.35, 0.70, 0.95), false)
			_apply_retro_button_style(btn_camp_tab_key_items, Color(0.18, 0.22, 0.28), Color(0.30, 0.38, 0.48), false)
			camp_bag_capacity_lbl.text = GameData.tr_text("📦 Capacity: %d / %d Consumables (Not carried over between campaigns)", "📦 Capacidad: %d / %d Consumibles (No acumulables entre campañas)") % [consumable_count, GameData.MAX_CONSUMABLE_ITEMS]
		else:
			_apply_retro_button_style(btn_camp_tab_consumables, Color(0.18, 0.22, 0.28), Color(0.30, 0.38, 0.48), false)
			_apply_retro_button_style(btn_camp_tab_key_items, Color(0.65, 0.45, 0.15), Color(0.95, 0.70, 0.25), false)
			if equipping_held_item_slot >= 0:
				var p_name = ""
				if equipping_held_item_slot < selected_player_ids.size():
					p_name = " (%s)" % get_card_short_name(selected_player_ids[equipping_held_item_slot])
				camp_bag_capacity_lbl.text = GameData.tr_text("🎒 EQUIP HELD ITEM - Slot %d%s", "🎒 EQUIPAR OBJETO - Espacio %d%s") % [equipping_held_item_slot + 1, p_name]
			elif camp_equipping_team_idx >= 0:
				var c_team = GameData.get_active_campaign_team_state()
				var p_name = ""
				if camp_equipping_team_idx < c_team.size():
					p_name = " (%s)" % str(c_team[camp_equipping_team_idx].get("name", "Pokémon"))
				camp_bag_capacity_lbl.text = GameData.tr_text("🎒 EQUIP / CHANGE HELD ITEM%s", "🎒 EQUIPAR / CAMBIAR OBJETO%s") % p_name
			else:
				camp_bag_capacity_lbl.text = GameData.tr_text("🎒 Held Items (Permanent equippable Key Items for your team)", "🎒 Objetos Equipables (Objetos Clave permanentes para tu equipo)")

	var item_defs = []
	if camp_bag_active_tab == "consumables":
		item_defs = [
			{
				"id": "potion",
				"name": GameData.tr_text("Potion", "Poción"),
				"desc": GameData.tr_text("Restores up to 25 HP to a damaged Pokémon.", "Restaura hasta 25 PS a un Pokémon dañado."),
				"stock": inv.get("potion", 0)
			},
			{
				"id": "super_potion",
				"name": GameData.tr_text("Super Potion", "Súper Poción"),
				"desc": GameData.tr_text("Restores up to 60 HP to a damaged Pokémon.", "Restaura hasta 60 PS a un Pokémon dañado."),
				"stock": inv.get("super_potion", 0)
			},
			{
				"id": "hyper_potion",
				"name": GameData.tr_text("Hyper Potion", "Híper Poción"),
				"desc": GameData.tr_text("Restores 100% HP (Full Max HP) to a damaged Pokémon.", "Restaura el 100% de PS (Salud Máxima) a un Pokémon dañado."),
				"stock": inv.get("hyper_potion", 0)
			},
			{
				"id": "revive",
				"name": GameData.tr_text("Revive", "Revivir"),
				"desc": GameData.tr_text("Revives a fainted Pokémon with 50% max HP.", "Revive a un Pokémon debilitado con 50% de sus PS máximos."),
				"stock": inv.get("revive", 0)
			},
			{
				"id": "remedy",
				"name": GameData.tr_text("Remedy", "Remedio"),
				"desc": GameData.tr_text("Cures all negative status conditions (Burn, Poison, Flinch, etc).", "Cura todos los estados alterados (Quemadura, Veneno, Retroceso, etc.)."),
				"stock": inv.get("remedy", 0)
			},
			{
				"id": "ether",
				"name": GameData.tr_text("Ether", "Éter"),
				"desc": GameData.tr_text("Restores 100% Energy (⚡). Used during combat.", "Restaura 100% de Energía (⚡). Se usa en combate."),
				"stock": inv.get("ether", 0)
			}
		]
	else:
		var all_key_defs = GameData.get_key_items_definitions(inv)
		for kd in all_key_defs:
			if int(kd.get("stock", 0)) > 0:
				item_defs.append(kd)
	
	if camp_bag_active_tab == "key_items" and item_defs.is_empty():
		var empty_panel = PanelContainer.new()
		var ep_sb = StyleBoxFlat.new()
		ep_sb.bg_color = Color(0.06, 0.09, 0.14, 0.90)
		ep_sb.border_color = Color(0.35, 0.25, 0.15, 0.8)
		ep_sb.set_border_width_all(1)
		ep_sb.set_corner_radius_all(6)
		ep_sb.content_margin_left = 12
		ep_sb.content_margin_right = 12
		ep_sb.content_margin_top = 16
		ep_sb.content_margin_bottom = 16
		empty_panel.add_theme_stylebox_override("panel", ep_sb)
		
		var empty_lbl = Label.new()
		empty_lbl.text = "🎒 " + GameData.tr_text("You have no Held Items in your bag.\nObtain Key Items like the Poké Flute or Exp Share in Adventure or Tournament mode to equip them!", "No tienes ningún Held Item en tu mochila.\n¡Obtén Objetos Clave como la Poké Flauta o Repartir Exp en el modo Aventura o Torneo para equiparlos!")
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_lbl.add_theme_font_size_override("font_size", 12)
		empty_lbl.add_theme_color_override("font_color", Color("#B0BEC5"))
		empty_panel.add_child(empty_lbl)
		camp_bag_items_view.add_child(empty_panel)

	for it in item_defs:
		var item_id = it["id"]
		var stock = it["stock"]
		
		var row = PanelContainer.new()
		var row_sb = StyleBoxFlat.new()
		row_sb.bg_color = Color(0.06, 0.09, 0.14, 0.90)
		row_sb.border_color = Color(0.20, 0.35, 0.45, 0.8)
		row_sb.set_border_width_all(1)
		row_sb.set_corner_radius_all(6)
		row_sb.content_margin_left = 10
		row_sb.content_margin_right = 10
		row_sb.content_margin_top = 8
		row_sb.content_margin_bottom = 8
		row.add_theme_stylebox_override("panel", row_sb)
		
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		row.add_child(hbox)
		
		var icon_rect = TextureRect.new()
		icon_rect.custom_minimum_size = Vector2(40, 40)
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.texture = GameData.get_item_texture(item_id)
		hbox.add_child(icon_rect)
		
		var info_vbox = VBoxContainer.new()
		info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vbox.add_theme_constant_override("separation", 2)
		hbox.add_child(info_vbox)
		
		var title_row = HBoxContainer.new()
		title_row.add_theme_constant_override("separation", 8)
		info_vbox.add_child(title_row)
		
		var name_lbl = Label.new()
		name_lbl.text = it["name"]
		name_lbl.add_theme_font_size_override("font_size", 13)
		name_lbl.add_theme_color_override("font_color", Color.WHITE)
		title_row.add_child(name_lbl)
		
		var stock_lbl = Label.new()
		if item_id in GameData.KEY_ITEM_IDS:
			var c_team = GameData.get_active_campaign_team_state()
			var holder_idx = GameData.get_campaign_team_held_item_holder(item_id)
			if equipping_held_item_slot >= 0:
				if equipping_held_item_slot < selected_player_held_items.size() and selected_player_held_items[equipping_held_item_slot] == item_id:
					stock_lbl.text = GameData.tr_text("[Equipped on this Pokémon]", "[Equipado en este Pokémon]")
					stock_lbl.add_theme_color_override("font_color", Color("#FFD54F"))
				elif selected_player_held_items.has(item_id):
					var other_slot = selected_player_held_items.find(item_id)
					stock_lbl.text = GameData.tr_text("[Equipped on Slot %d]", "[Equipado en Espacio %d]") % (other_slot + 1)
					stock_lbl.add_theme_color_override("font_color", Color("#80DEEA"))
				else:
					stock_lbl.text = GameData.tr_text("[Available]", "[Disponible]")
					stock_lbl.add_theme_color_override("font_color", Color("#81C784"))
			elif camp_equipping_team_idx >= 0:
				if holder_idx == camp_equipping_team_idx:
					stock_lbl.text = GameData.tr_text("[Equipped on this Pokémon]", "[Equipado en este Pokémon]")
					stock_lbl.add_theme_color_override("font_color", Color("#FFD54F"))
				elif holder_idx >= 0:
					var h_name = c_team[holder_idx].get("name", "Slot %d" % (holder_idx + 1))
					stock_lbl.text = GameData.tr_text("[Equipped on %s]", "[Equipado en %s]") % h_name
					stock_lbl.add_theme_color_override("font_color", Color("#80DEEA"))
				else:
					stock_lbl.text = GameData.tr_text("[Available]", "[Disponible]")
					stock_lbl.add_theme_color_override("font_color", Color("#81C784"))
			else:
				if holder_idx >= 0:
					var h_name = c_team[holder_idx].get("name", "Slot %d" % (holder_idx + 1))
					stock_lbl.text = GameData.tr_text("[Equipped: %s]", "[Equipado: %s]") % h_name
					stock_lbl.add_theme_color_override("font_color", Color("#FFD54F"))
				else:
					stock_lbl.text = GameData.tr_text("[Available]", "[Disponible]")
					stock_lbl.add_theme_color_override("font_color", Color("#81C784"))
		else:
			stock_lbl.text = GameData.tr_text("[Owned: %d]", "[Cantidad: %d]") % stock
			stock_lbl.add_theme_color_override("font_color", Color("#FFD54F") if stock > 0 else Color("#78909C"))
		stock_lbl.add_theme_font_size_override("font_size", 11)
		title_row.add_child(stock_lbl)
		
		var desc_lbl = Label.new()
		desc_lbl.text = it["desc"]
		desc_lbl.add_theme_font_size_override("font_size", 11)
		desc_lbl.add_theme_color_override("font_color", Color("#B0BEC5"))
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_vbox.add_child(desc_lbl)
		
		var use_btn = Button.new()
		use_btn.custom_minimum_size = Vector2(90, 36)
		use_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		use_btn.add_theme_font_size_override("font_size", 11)
		
		if equipping_held_item_slot >= 0 and (item_id in GameData.KEY_ITEM_IDS):
			var cur_slot = equipping_held_item_slot
			var cur_it = item_id
			if cur_slot < selected_player_held_items.size() and selected_player_held_items[cur_slot] == cur_it:
				use_btn.text = GameData.tr_text("❌ Unequip", "❌ Quitar")
				_apply_retro_button_style(use_btn, Color(0.75, 0.25, 0.25), Color(0.95, 0.40, 0.40), false)
				use_btn.pressed.connect(func():
					selected_player_held_items[cur_slot] = ""
					GameData.play_combat_sfx("use")
					update_team_select_ui()
					_refresh_camp_bag_items_ui()
				)
			elif selected_player_held_items.has(cur_it):
				var other_slot = selected_player_held_items.find(cur_it)
				use_btn.text = GameData.tr_text("🔄 Move (Slot %d)", "🔄 Mover (Esp. %d)") % (other_slot + 1)
				_apply_retro_button_style(use_btn, Color(0.70, 0.50, 0.15), Color(0.95, 0.75, 0.25), false)
				use_btn.pressed.connect(func():
					selected_player_held_items[other_slot] = ""
					selected_player_held_items[cur_slot] = cur_it
					GameData.play_combat_sfx("use")
					update_team_select_ui()
					_refresh_camp_bag_items_ui()
				)
			else:
				use_btn.text = GameData.tr_text("✅ Equip", "✅ Equipar")
				_apply_retro_button_style(use_btn, Color(0.22, 0.63, 0.41), Color(0.40, 0.85, 0.60), false)
				use_btn.pressed.connect(func():
					selected_player_held_items[cur_slot] = cur_it
					GameData.play_combat_sfx("use")
					update_team_select_ui()
					_refresh_camp_bag_items_ui()
				)
		elif camp_equipping_team_idx >= 0 and (item_id in GameData.KEY_ITEM_IDS):
			var cur_team_idx = camp_equipping_team_idx
			var cur_it = item_id
			var holder_idx = GameData.get_campaign_team_held_item_holder(cur_it)
			var c_team = GameData.get_active_campaign_team_state()
			if holder_idx == cur_team_idx:
				use_btn.text = GameData.tr_text("❌ Unequip", "❌ Quitar")
				_apply_retro_button_style(use_btn, Color(0.75, 0.25, 0.25), Color(0.95, 0.40, 0.40), false)
				use_btn.pressed.connect(func():
					GameData.remove_campaign_team_held_item(cur_team_idx)
					GameData.play_combat_sfx("use")
					update_campaign_ui()
					_refresh_camp_bag_items_ui()
				)
			elif holder_idx >= 0:
				var other_p_name = c_team[holder_idx].get("name", "Slot %d" % (holder_idx + 1))
				use_btn.text = GameData.tr_text("🔄 Move here", "🔄 Mover aquí")
				_apply_retro_button_style(use_btn, Color(0.70, 0.50, 0.15), Color(0.95, 0.75, 0.25), false)
				use_btn.pressed.connect(func():
					GameData.set_campaign_team_held_item(cur_team_idx, cur_it)
					GameData.play_combat_sfx("use")
					update_campaign_ui()
					_refresh_camp_bag_items_ui()
				)
			else:
				use_btn.text = GameData.tr_text("✅ Equip", "✅ Equipar")
				_apply_retro_button_style(use_btn, Color(0.22, 0.63, 0.41), Color(0.40, 0.85, 0.60), false)
				use_btn.pressed.connect(func():
					GameData.set_campaign_team_held_item(cur_team_idx, cur_it)
					GameData.play_combat_sfx("use")
					update_campaign_ui()
					_refresh_camp_bag_items_ui()
				)
		elif item_id in GameData.KEY_ITEM_IDS:
			var cur_it = item_id
			var holder_idx = GameData.get_campaign_team_held_item_holder(cur_it)
			if holder_idx >= 0:
				use_btn.text = GameData.tr_text("❌ Unequip", "❌ Quitar")
				_apply_retro_button_style(use_btn, Color(0.75, 0.25, 0.25), Color(0.95, 0.40, 0.40), false)
				use_btn.pressed.connect(func():
					GameData.remove_campaign_team_held_item(holder_idx)
					GameData.play_combat_sfx("use")
					update_campaign_ui()
					_refresh_camp_bag_items_ui()
				)
				var btn_change_target = Button.new()
				btn_change_target.text = GameData.tr_text("🔄 Change", "🔄 Cambiar")
				btn_change_target.custom_minimum_size = Vector2(80, 36)
				btn_change_target.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				btn_change_target.add_theme_font_size_override("font_size", 11)
				_apply_retro_button_style(btn_change_target, Color(0.70, 0.50, 0.15), Color(0.95, 0.75, 0.25), false)
				btn_change_target.pressed.connect(func():
					_show_camp_bag_held_item_targets(cur_it)
				)
				hbox.add_child(btn_change_target)
			else:
				use_btn.text = GameData.tr_text("✅ Equip", "✅ Equipar")
				_apply_retro_button_style(use_btn, Color(0.22, 0.63, 0.41), Color(0.40, 0.85, 0.60), false)
				use_btn.pressed.connect(func():
					_show_camp_bag_held_item_targets(cur_it)
				)
		elif item_id in ["potion", "super_potion", "hyper_potion", "revive", "remedy", "poke_flute"]:
			use_btn.text = GameData.tr_text("Use", "Usar") if stock > 0 else GameData.tr_text("Empty", "Agotado")
			use_btn.disabled = (stock <= 0)
			if stock > 0:
				_apply_retro_button_style(use_btn, Color(0.22, 0.63, 0.41), Color(0.40, 0.85, 0.60), false)
			else:
				_apply_retro_button_style(use_btn, Color(0.25, 0.30, 0.35), Color(0.35, 0.40, 0.45), false)
			var cur_id = item_id
			use_btn.pressed.connect(func(): _show_camp_bag_targets(cur_id))
		elif item_id == "ether":
			use_btn.text = GameData.tr_text("In Combat", "En Combate")
			use_btn.disabled = true
			_apply_retro_button_style(use_btn, Color(0.25, 0.30, 0.35), Color(0.35, 0.40, 0.45), false)
		else:
			use_btn.text = GameData.tr_text("Use", "Usar") if stock > 0 else GameData.tr_text("Empty", "Agotado")
			use_btn.disabled = (stock <= 0)
			if stock > 0:
				_apply_retro_button_style(use_btn, Color(0.22, 0.63, 0.41), Color(0.40, 0.85, 0.60), false)
			else:
				_apply_retro_button_style(use_btn, Color(0.25, 0.30, 0.35), Color(0.35, 0.40, 0.45), false)
			var cur_id = item_id
			use_btn.pressed.connect(func(): _show_camp_bag_targets(cur_id))
			
		hbox.add_child(use_btn)
		camp_bag_items_view.add_child(row)
		
	# Mostrar Piedras Evolutivas en posesión dentro de la Mochila (Pestaña Consumibles)
	if camp_bag_active_tab == "consumables":
		for st_type in GameData.EVOLUTION_STONE_TYPES:
			var st_owned = GameData.get_campaign_stone_count(st_type)
			if st_owned <= 0:
				continue
			var s_row = PanelContainer.new()
			var s_sb = StyleBoxFlat.new()
			s_sb.bg_color = Color(0.08, 0.11, 0.18, 0.92)
			s_sb.border_color = Color(0.65, 0.52, 0.18, 0.85)
			s_sb.set_border_width_all(1)
			s_sb.set_corner_radius_all(6)
			s_sb.content_margin_left = 10
			s_sb.content_margin_right = 10
			s_sb.content_margin_top = 6
			s_sb.content_margin_bottom = 6
			s_row.add_theme_stylebox_override("panel", s_sb)
			
			var s_hbox = HBoxContainer.new()
			s_hbox.add_theme_constant_override("separation", 10)
			s_row.add_child(s_hbox)
			
			var s_ico = TextureRect.new()
			s_ico.custom_minimum_size = Vector2(36, 36)
			s_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			s_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			s_ico.texture = GameData.get_item_texture(st_type)
			s_hbox.add_child(s_ico)
			
			var s_info = VBoxContainer.new()
			s_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			s_info.add_theme_constant_override("separation", 2)
			s_hbox.add_child(s_info)
			
			var s_title = Label.new()
			s_title.text = "%s  [Owned: %d]" % [GameData.get_stone_display_name(st_type), st_owned]
			s_title.add_theme_font_size_override("font_size", 12)
			s_title.add_theme_color_override("font_color", Color("#FFF59D"))
			s_info.add_child(s_title)
			
			var s_desc = Label.new()
			s_desc.text = "Evolution Stone (1x for Stage 1 • 2x for Stage 2)."
			s_desc.add_theme_font_size_override("font_size", 10)
			s_desc.add_theme_color_override("font_color", Color("#B0BEC5"))
			s_info.add_child(s_desc)
			
			var s_btn = Button.new()
			s_btn.custom_minimum_size = Vector2(90, 32)
			s_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			s_btn.add_theme_font_size_override("font_size", 11)
			s_btn.text = "✨ Evolve"
			var match_team_idx = -1
			var team = GameData.get_active_campaign_team_state()
			for tidx in range(team.size()):
				var tp = team[tidx]
				var topts = GameData.get_evolution_options(int(tp.get("id", -1)), true)
				for topt in topts:
					if str(topt.get("stone_type", "")) == st_type:
						match_team_idx = tidx
						break
				if match_team_idx != -1:
					break
			s_btn.disabled = (match_team_idx == -1)
			if match_team_idx != -1:
				_apply_retro_button_style(s_btn, Color(0.22, 0.63, 0.41), Color(0.40, 0.85, 0.60), false)
				var target_tidx = match_team_idx
				s_btn.pressed.connect(func():
					camp_bag_modal.visible = false
					_open_camp_evolution_selector(target_tidx)
				)
			else:
				_apply_retro_button_style(s_btn, Color(0.25, 0.30, 0.35), Color(0.35, 0.40, 0.45), false)
			s_hbox.add_child(s_btn)
			camp_bag_items_view.add_child(s_row)

func _show_camp_bag_targets(item_id: String) -> void:
	camp_bag_selected_item = item_id
	camp_bag_items_view.visible = false
	if camp_bag_tab_bar: camp_bag_tab_bar.visible = false
	if camp_bag_capacity_lbl: camp_bag_capacity_lbl.visible = false
	camp_bag_targets_view.visible = true
	
	for child in camp_bag_targets_container.get_children():
		child.queue_free()
		
	var item_display_name = item_id.capitalize()
	camp_bag_prompt_lbl.text = "Select a Pokémon to use %s on:" % item_display_name
	
	var team = GameData.get_active_campaign_team_state()
	var inv = GameData.get_active_campaign_inventory()
	var stock = inv.get(item_id, 0)
	
	for i in range(team.size()):
		var p = team[i]
		var pkmn_idx = i
		
		var p_cat = GameData.pokemon_catalog.get(int(p.get("id", -1)), {})
		var p_name = str(p.get("name", p_cat.get("name", "Unknown")))
		var p_stage = str(p.get("stage", p_cat.get("stage", "Basic")))
		var p_type = str(p.get("type", p_cat.get("type", "NORMAL")))
		var p_cur_hp = int(p.get("current_hp", 0))
		var p_max_hp = max(1, int(p.get("max_hp", p_cat.get("hp", 20))))

		var panel = PanelContainer.new()
		var p_sb = StyleBoxFlat.new()
		p_sb.bg_color = Color(0.07, 0.10, 0.16, 0.95)
		p_sb.border_color = Color(0.25, 0.45, 0.55, 0.8)
		p_sb.set_border_width_all(1)
		p_sb.set_corner_radius_all(6)
		p_sb.content_margin_left = 10
		p_sb.content_margin_right = 10
		p_sb.content_margin_top = 6
		p_sb.content_margin_bottom = 6
		panel.add_theme_stylebox_override("panel", p_sb)
		
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		panel.add_child(hbox)
		
		# Miniatura del Pokémon
		var thumb = TextureRect.new()
		thumb.custom_minimum_size = Vector2(44, 44)
		thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var tex = GameData.get_pokemon_texture(str(p.get("texture_path", p_cat.get("texture_path", ""))))
		if tex: thumb.texture = tex
		if p_cur_hp <= 0:
			thumb.modulate = Color(0.5, 0.5, 0.5, 0.7)
		hbox.add_child(thumb)
		
		var info_vbox = VBoxContainer.new()
		info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vbox.add_theme_constant_override("separation", 3)
		hbox.add_child(info_vbox)
		
		# Fila nombre + fase
		var head_row = HBoxContainer.new()
		head_row.add_theme_constant_override("separation", 6)
		info_vbox.add_child(head_row)
		
		var type_ico = TextureRect.new()
		type_ico.custom_minimum_size = Vector2(16, 16)
		type_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		type_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		type_ico.texture = GameData.get_type_icon_texture(p_type)
		head_row.add_child(type_ico)
		
		var name_lbl = Label.new()
		name_lbl.text = "%dº %s [%s]" % [i + 1, p_name, p_stage]
		name_lbl.add_theme_font_size_override("font_size", 12)
		name_lbl.add_theme_color_override("font_color", Color.WHITE)
		head_row.add_child(name_lbl)
		
		# HP row
		var hp_row = HBoxContainer.new()
		hp_row.add_theme_constant_override("separation", 6)
		info_vbox.add_child(hp_row)
		
		var hp_bar = ProgressBar.new()
		hp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hp_bar.custom_minimum_size = Vector2(0, 10)
		hp_bar.max_value = p_max_hp
		hp_bar.value = p_cur_hp
		hp_bar.show_percentage = false
		hp_row.add_child(hp_bar)
		
		var hp_lbl = Label.new()
		hp_lbl.text = "%d / %d HP" % [p_cur_hp, p_max_hp]
		hp_lbl.add_theme_font_size_override("font_size", 11)
		hp_lbl.add_theme_color_override("font_color", Color("#E0E0E0"))
		hp_row.add_child(hp_lbl)
		
		# Status indicator
		var stat_lbl = Label.new()
		stat_lbl.add_theme_font_size_override("font_size", 10)
		if p_cur_hp <= 0:
			stat_lbl.text = "💀 Fainted"
			stat_lbl.add_theme_color_override("font_color", Color("#EF5350"))
		elif int(p.get("burn_turns", 0)) > 0 or bool(p.get("is_poisoned", false)) or bool(p.get("is_paralyzed", false)) or bool(p.get("is_frozen", false)) or int(p.get("is_asleep_turns", 0)) > 0 or bool(p.get("is_confused", false)):
			var s_arr = []
			if int(p.get("burn_turns", 0)) > 0: s_arr.append("🔥 Burned")
			if bool(p.get("is_poisoned", false)): s_arr.append("🟣 Poisoned")
			if bool(p.get("is_paralyzed", false)): s_arr.append("⚡ Paralyzed")
			if bool(p.get("is_frozen", false)): s_arr.append("❄️ Frozen")
			if int(p.get("is_asleep_turns", 0)) > 0: s_arr.append("💤 Asleep")
			if bool(p.get("is_confused", false)): s_arr.append("💫 Confused")
			stat_lbl.text = ", ".join(s_arr)
			stat_lbl.add_theme_color_override("font_color", Color("#FFA726"))
		else:
			stat_lbl.text = "💚 Healthy"
			stat_lbl.add_theme_color_override("font_color", Color("#81C784"))
		info_vbox.add_child(stat_lbl)
		
		# Botón Aplicar
		var apply_btn = Button.new()
		apply_btn.custom_minimum_size = Vector2(100, 34)
		apply_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		apply_btn.add_theme_font_size_override("font_size", 11)
		
		var can_apply = false
		var btn_text = "Apply"
		
		if stock <= 0:
			can_apply = false
			btn_text = "No Stock"
		elif item_id == "potion":
			if p_cur_hp <= 0:
				can_apply = false
				btn_text = "Fainted"
			elif p_cur_hp >= p_max_hp:
				can_apply = false
				btn_text = "Full HP"
			else:
				can_apply = true
				btn_text = "Use (+25 HP)"
		elif item_id == "super_potion":
			if p_cur_hp <= 0:
				can_apply = false
				btn_text = "Fainted"
			elif p_cur_hp >= p_max_hp:
				can_apply = false
				btn_text = "Full HP"
			else:
				can_apply = true
				btn_text = "Use (+60 HP)"
		elif item_id == "hyper_potion":
			if p_cur_hp <= 0:
				can_apply = false
				btn_text = "Fainted"
			elif p_cur_hp >= p_max_hp:
				can_apply = false
				btn_text = "Full HP"
			else:
				can_apply = true
				btn_text = "Use (Full HP)"
		elif item_id == "poke_flute":
			if p_cur_hp <= 0:
				can_apply = false
				btn_text = "Fainted"
			elif int(p.get("is_asleep_turns", 0)) <= 0:
				can_apply = false
				btn_text = "Not Asleep"
			else:
				can_apply = true
				btn_text = "Awaken 🎶"
		elif item_id == "revive":
			if p_cur_hp > 0:
				can_apply = false
				btn_text = "Not Fainted"
			else:
				can_apply = true
				btn_text = "Revive (50%)"
		elif item_id == "remedy":
			var has_stat = (int(p.get("burn_turns", 0)) > 0) or bool(p.get("is_poisoned", false)) or bool(p.get("is_flinched", false)) or bool(p.get("is_paralyzed", false)) or (int(p.get("paralyze_turns", 0)) > 0) or (int(p.get("is_asleep_turns", 0)) > 0) or bool(p.get("is_frozen", false)) or bool(p.get("is_confused", false)) or (int(p.get("is_constricted_dmg", 0)) > 0)
			if not has_stat:
				can_apply = false
				btn_text = "No Status"
			elif p_cur_hp <= 0:
				can_apply = false
				btn_text = "Fainted"
			else:
				can_apply = true
				btn_text = "Cure Status"
				
		apply_btn.text = btn_text
		apply_btn.disabled = not can_apply
		if can_apply:
			_apply_retro_button_style(apply_btn, Color(0.20, 0.60, 0.40), Color(0.35, 0.85, 0.60), false)
			var cur_it = item_id
			apply_btn.pressed.connect(func():
				var success = false
				if cur_it == "potion":
					success = GameData.use_potion_on_campaign_pkmn(pkmn_idx)
				elif cur_it == "super_potion":
					success = GameData.use_super_potion_on_campaign_pkmn(pkmn_idx)
				elif cur_it == "hyper_potion":
					success = GameData.use_hyper_potion_on_campaign_pkmn(pkmn_idx)
				elif cur_it == "poke_flute":
					success = GameData.use_poke_flute_on_campaign_pkmn(pkmn_idx)
				elif cur_it == "revive":
					success = GameData.use_revive_on_campaign_pkmn(pkmn_idx)
				elif cur_it == "remedy":
					success = GameData.use_remedy_on_campaign_pkmn(pkmn_idx)
				if success:
					GameData.play_combat_sfx("use")
					GameData.add_daily_mission_progress("use_camp_items", 1)
					GameData.record_campaign_item_used()
					if cur_it in ["potion", "super_potion", "hyper_potion"]:
						GameData.add_daily_mission_progress("heal_hp", 1)
					update_campaign_ui()
					if cur_it == "revive":
						var pending = GameData.get_pending_campaign_evolutions()
						if not pending.is_empty():
							camp_bag_modal.visible = false
							_check_and_run_camp_evolutions()
							return
					_show_camp_bag_targets(cur_it)
			)
		else:
			_apply_retro_button_style(apply_btn, Color(0.25, 0.30, 0.35), Color(0.35, 0.40, 0.45), false)
			
		hbox.add_child(apply_btn)
		camp_bag_targets_container.add_child(panel)

func _show_camp_bag_held_item_targets(item_id: String) -> void:
	if not camp_bag_targets_view or not camp_bag_targets_container:
		return
	camp_bag_items_view.visible = false
	if camp_bag_tab_bar: camp_bag_tab_bar.visible = false
	if camp_bag_capacity_lbl: camp_bag_capacity_lbl.visible = false
	camp_bag_targets_view.visible = true
	
	var item_name = GameData.get_item_display_name(item_id)
	camp_bag_prompt_lbl.text = GameData.tr_text("Choose a Pokémon to equip: %s", "Elige a qué Pokémon equipar: %s") % item_name
	
	for child in camp_bag_targets_container.get_children():
		child.queue_free()
		
	var team = GameData.get_active_campaign_team_state()
	for i in range(team.size()):
		var p = team[i]
		var cur_held = str(p.get("held_item", ""))
		var panel = PanelContainer.new()
		var p_sb = StyleBoxFlat.new()
		p_sb.bg_color = Color(0.08, 0.11, 0.17, 0.95)
		p_sb.border_color = Color(0.25, 0.40, 0.55, 0.80)
		p_sb.set_border_width_all(1)
		p_sb.set_corner_radius_all(6)
		p_sb.content_margin_left = 10
		p_sb.content_margin_right = 10
		p_sb.content_margin_top = 8
		p_sb.content_margin_bottom = 8
		panel.add_theme_stylebox_override("panel", p_sb)
		
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		panel.add_child(hbox)
		
		var p_cat = GameData.pokemon_catalog.get(int(p.get("id", -1)), {})
		var p_name = str(p.get("name", p_cat.get("name", "Unknown")))
		var spr = TextureRect.new()
		spr.custom_minimum_size = Vector2(40, 40)
		spr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		spr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var p_tex = GameData.get_pokemon_texture(str(p.get("texture_path", p_cat.get("texture_path", ""))))
		if p_tex: spr.texture = p_tex
		hbox.add_child(spr)
		
		var info_vbox = VBoxContainer.new()
		info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vbox.add_theme_constant_override("separation", 2)
		hbox.add_child(info_vbox)
		
		var name_lbl = Label.new()
		var role_tag = GameData.tr_text("👑 Leader", "👑 Líder") if i == 0 else (GameData.tr_text("🔄 Bench %d", "🔄 Banca %d") % i)
		name_lbl.text = "%s • %s" % [p_name, role_tag]
		name_lbl.add_theme_font_size_override("font_size", 13)
		name_lbl.add_theme_color_override("font_color", Color.WHITE)
		info_vbox.add_child(name_lbl)
		
		var held_desc_lbl = Label.new()
		if cur_held == item_id:
			held_desc_lbl.text = GameData.tr_text("🎒 Already holding this item", "🎒 Ya tiene equipado este objeto")
			held_desc_lbl.add_theme_color_override("font_color", Color("#FFD54F"))
		elif cur_held != "":
			held_desc_lbl.text = GameData.tr_text("🎒 Current item: %s", "🎒 Objeto actual: %s") % GameData.get_item_display_name(cur_held)
			held_desc_lbl.add_theme_color_override("font_color", Color("#80DEEA"))
		else:
			held_desc_lbl.text = GameData.tr_text("🎒 No held item", "🎒 Sin objeto equipado")
			held_desc_lbl.add_theme_color_override("font_color", Color("#81C784"))
		held_desc_lbl.add_theme_font_size_override("font_size", 11)
		info_vbox.add_child(held_desc_lbl)
		
		var action_btn = Button.new()
		action_btn.custom_minimum_size = Vector2(110, 36)
		action_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		action_btn.add_theme_font_size_override("font_size", 11)
		
		var target_idx = i
		if cur_held == item_id:
			action_btn.text = GameData.tr_text("❌ Unequip", "❌ Quitar")
			_apply_retro_button_style(action_btn, Color(0.75, 0.25, 0.25), Color(0.95, 0.40, 0.40), false)
			action_btn.pressed.connect(func():
				GameData.remove_campaign_team_held_item(target_idx)
				GameData.play_combat_sfx("use")
				update_campaign_ui()
				camp_bag_targets_view.visible = false
				camp_bag_items_view.visible = true
				if camp_bag_tab_bar: camp_bag_tab_bar.visible = true
				if camp_bag_capacity_lbl: camp_bag_capacity_lbl.visible = true
				_refresh_camp_bag_items_ui()
			)
		elif cur_held != "":
			action_btn.text = GameData.tr_text("🔄 Replace", "🔄 Reemplazar")
			_apply_retro_button_style(action_btn, Color(0.70, 0.50, 0.15), Color(0.95, 0.75, 0.25), false)
			action_btn.pressed.connect(func():
				GameData.set_campaign_team_held_item(target_idx, item_id)
				GameData.play_combat_sfx("use")
				update_campaign_ui()
				camp_bag_targets_view.visible = false
				camp_bag_items_view.visible = true
				if camp_bag_tab_bar: camp_bag_tab_bar.visible = true
				if camp_bag_capacity_lbl: camp_bag_capacity_lbl.visible = true
				_refresh_camp_bag_items_ui()
			)
		else:
			action_btn.text = GameData.tr_text("✅ Equip", "✅ Equipar")
			_apply_retro_button_style(action_btn, Color(0.22, 0.63, 0.41), Color(0.40, 0.85, 0.60), false)
			action_btn.pressed.connect(func():
				GameData.set_campaign_team_held_item(target_idx, item_id)
				GameData.play_combat_sfx("use")
				update_campaign_ui()
				camp_bag_targets_view.visible = false
				camp_bag_items_view.visible = true
				if camp_bag_tab_bar: camp_bag_tab_bar.visible = true
				if camp_bag_capacity_lbl: camp_bag_capacity_lbl.visible = true
				_refresh_camp_bag_items_ui()
			)
		hbox.add_child(action_btn)
		camp_bag_targets_container.add_child(panel)

func _setup_camp_pokemon_inspector_modal() -> void:
	if camp_pokemon_inspector_modal != null:
		return
	camp_pokemon_inspector_modal = Control.new()
	camp_pokemon_inspector_modal.name = "CampPokemonInspectorModal"
	camp_pokemon_inspector_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	camp_pokemon_inspector_modal.visible = false
	camp_pokemon_inspector_modal.z_index = 65
	add_child(camp_pokemon_inspector_modal)
	
	var insp_bg = ColorRect.new()
	insp_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	insp_bg.color = Color(0, 0, 0, 0.85)
	insp_bg.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			camp_pokemon_inspector_modal.visible = false
	)
	camp_pokemon_inspector_modal.add_child(insp_bg)
	
	var insp_center = CenterContainer.new()
	insp_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	camp_pokemon_inspector_modal.add_child(insp_center)
	
	var insp_panel = PanelContainer.new()
	var insp_w: float = minf(480.0, get_viewport_rect().size.x - 24.0)
	insp_panel.custom_minimum_size = Vector2(insp_w, 0)
	var insp_sb = StyleBoxFlat.new()
	insp_sb.bg_color = Color(0.08, 0.11, 0.17, 0.98)
	insp_sb.border_color = Color(0.25, 0.55, 0.65, 0.90)
	insp_sb.set_border_width_all(2)
	insp_sb.set_corner_radius_all(8)
	insp_sb.content_margin_left = 16
	insp_sb.content_margin_right = 16
	insp_sb.content_margin_top = 14
	insp_sb.content_margin_bottom = 14
	insp_panel.add_theme_stylebox_override("panel", insp_sb)
	insp_center.add_child(insp_panel)
	
	var insp_scroll = ScrollContainer.new()
	var v_height: float = get_viewport_rect().size.y
	insp_scroll.custom_minimum_size = Vector2(0, clampf(v_height - 90.0, 440.0, 560.0))
	insp_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	insp_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	insp_panel.add_child(insp_scroll)
	
	var insp_vbox = VBoxContainer.new()
	insp_vbox.name = "InspVBox"
	insp_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	insp_vbox.add_theme_constant_override("separation", 10)
	insp_scroll.add_child(insp_vbox)

func _create_stat_pill(parent: Control, label_text: String, val_text: String, text_col: Color, bg_tint: Color) -> void:
	var pill = PanelContainer.new()
	pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb = StyleBoxFlat.new()
	sb.bg_color = bg_tint.darkened(0.55)
	sb.border_color = text_col.darkened(0.35)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	pill.add_theme_stylebox_override("panel", sb)
	
	var lbl = Label.new()
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.text = "%s: %s" % [label_text, val_text]
	lbl.add_theme_font_size_override("font_size", 10)
	lbl.add_theme_color_override("font_color", text_col)
	pill.add_child(lbl)
	parent.add_child(pill)

func _open_camp_pokemon_inspector(p: Dictionary) -> void:
	open_pokemon_inspector(p, true)

func open_pokemon_inspector(p: Dictionary, from_camp: bool = false) -> void:
	if not from_camp:
		var target_cid = int(p.get("id", 1))
		open_card_detail_from_team_select(target_cid)
		return
	if not camp_pokemon_inspector_modal:
		_setup_camp_pokemon_inspector_modal()
	if not camp_pokemon_inspector_modal:
		return
	camp_pokemon_inspector_modal.visible = true
	var vbox = camp_pokemon_inspector_modal.find_child("InspVBox", true, false)
	if not vbox:
		return
		
	for child in vbox.get_children():
		child.queue_free()
		
	var cid = int(p.get("id", 1))
	var full_inst = GameData.create_pokemon_instance(cid)
	if not full_inst:
		return
		
	var p_name = str(p.get("name", full_inst.name))
	var p_stage = str(p.get("stage", full_inst.stage))
	var p_type = str(p.get("type", full_inst.type)).to_upper()
	var p_tier = str(p.get("tier", full_inst.tier if full_inst else "C")).strip_edges().to_upper()
	if p_tier == "": p_tier = "C"
	var p_num = str(p.get("pokedex_num", "1")).pad_zeros(3)
	
	var max_hp = int(p.get("max_hp", p.get("hp", full_inst.max_hp)))
	var cur_hp = int(p.get("current_hp", max_hp))
	var atk_val = int(p.get("attack", full_inst.attack))
	var def_val = int(p.get("defense", full_inst.defense))
	var spd_val = int(p.get("speed", full_inst.speed))
	var nrg_val = int(p.get("max_energy", full_inst.max_energy))
	
	# --- 1. CABECERA: TIPO + NOMBRE + Nº POKÉDEX + FASE + TIER + BOTÓN CERRAR ---
	var head_row = HBoxContainer.new()
	head_row.add_theme_constant_override("separation", 8)
	
	var type_ico = TextureRect.new()
	type_ico.custom_minimum_size = Vector2(24, 24)
	type_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	type_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	type_ico.texture = GameData.get_type_icon_texture(p_type)
	head_row.add_child(type_ico)
	
	var title_lbl = Label.new()
	title_lbl.text = "#%s %s" % [p_num, p_name]
	title_lbl.add_theme_font_size_override("font_size", 16)
	title_lbl.add_theme_color_override("font_color", Color("#FFF176"))
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head_row.add_child(title_lbl)
	
	var stage_badge = PanelContainer.new()
	var stage_sb = StyleBoxFlat.new()
	stage_sb.bg_color = Color(0.12, 0.18, 0.28, 0.9)
	stage_sb.border_color = Color(0.35, 0.55, 0.75, 0.8)
	stage_sb.set_border_width_all(1)
	stage_sb.set_corner_radius_all(4)
	stage_sb.content_margin_left = 6
	stage_sb.content_margin_right = 6
	stage_sb.content_margin_top = 2
	stage_sb.content_margin_bottom = 2
	stage_badge.add_theme_stylebox_override("panel", stage_sb)
	var stage_lbl = Label.new()
	stage_lbl.text = p_stage.to_upper()
	stage_lbl.add_theme_font_size_override("font_size", 10)
	stage_lbl.add_theme_color_override("font_color", Color("#81D4FA"))
	stage_badge.add_child(stage_lbl)
	head_row.add_child(stage_badge)
	
	var tier_badge = PanelContainer.new()
	var tier_color = AssembledCardScript.get_tier_color(p_tier)
	var tier_sb = StyleBoxFlat.new()
	tier_sb.bg_color = Color(0.06, 0.08, 0.12, 0.95)
	tier_sb.border_color = tier_color
	tier_sb.set_border_width_all(1)
	tier_sb.set_corner_radius_all(4)
	tier_sb.content_margin_left = 6
	tier_sb.content_margin_right = 6
	tier_sb.content_margin_top = 2
	tier_sb.content_margin_bottom = 2
	tier_badge.add_theme_stylebox_override("panel", tier_sb)
	var tier_lbl = Label.new()
	tier_lbl.text = "TIER %s" % p_tier
	tier_lbl.add_theme_font_size_override("font_size", 10)
	tier_lbl.add_theme_color_override("font_color", tier_color)
	tier_badge.add_child(tier_lbl)
	head_row.add_child(tier_badge)
	
	var btn_close = Button.new()
	btn_close.text = "✕"
	btn_close.custom_minimum_size = Vector2(30, 30)
	btn_close.focus_mode = Control.FOCUS_NONE
	btn_close.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_compact_order_button_style(btn_close, Color(0.35, 0.15, 0.18), Color(0.85, 0.35, 0.40), false)
	btn_close.pressed.connect(func(): camp_pokemon_inspector_modal.visible = false)
	head_row.add_child(btn_close)
	vbox.add_child(head_row)
	
	var sep1 = HSeparator.new()
	vbox.add_child(sep1)
	
	# --- 2. RESUMEN PRINCIPAL: SPRITE + MATRIZ DE ESTADÍSTICAS + DEFENSA ---
	var main_panel = PanelContainer.new()
	var mp_sb = StyleBoxFlat.new()
	mp_sb.bg_color = Color(0.06, 0.08, 0.13, 0.95)
	mp_sb.border_color = Color(0.20, 0.35, 0.50, 0.6)
	mp_sb.set_border_width_all(1)
	mp_sb.set_corner_radius_all(8)
	mp_sb.content_margin_left = 10
	mp_sb.content_margin_right = 10
	mp_sb.content_margin_top = 8
	mp_sb.content_margin_bottom = 8
	main_panel.add_theme_stylebox_override("panel", mp_sb)
	vbox.add_child(main_panel)
	
	var main_row = HBoxContainer.new()
	main_row.add_theme_constant_override("separation", 14)
	main_panel.add_child(main_row)
	
	var art_frame = PanelContainer.new()
	art_frame.custom_minimum_size = Vector2(88, 110)
	var af_sb = StyleBoxFlat.new()
	af_sb.bg_color = Color(0.03, 0.05, 0.08, 0.9)
	af_sb.border_color = Color(0.30, 0.45, 0.65, 0.7)
	af_sb.set_border_width_all(1)
	af_sb.set_corner_radius_all(6)
	art_frame.add_theme_stylebox_override("panel", af_sb)
	
	var art_rect = TextureRect.new()
	art_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	art_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex = GameData.get_pokemon_texture(str(p.get("texture_path", full_inst.texture_path)))
	if tex: art_rect.texture = tex
	if cur_hp <= 0:
		art_rect.modulate = Color(0.45, 0.45, 0.5, 0.7)
	art_frame.add_child(art_rect)
	main_row.add_child(art_frame)
	
	var stats_col = VBoxContainer.new()
	stats_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_col.add_theme_constant_override("separation", 6)
	main_row.add_child(stats_col)
	
	var grid_row1 = HBoxContainer.new()
	grid_row1.add_theme_constant_override("separation", 6)
	stats_col.add_child(grid_row1)
	
	var hp_text = "%d / %d" % [cur_hp, max_hp] if (from_camp and cur_hp != max_hp) else "%d" % max_hp
	_create_stat_pill(grid_row1, "❤️ HP", hp_text, Color("#81C784"), Color("#1B5E20"))
	_create_stat_pill(grid_row1, "⚔️ ATK", str(atk_val), Color("#FF8A65"), Color("#BF360C"))
	_create_stat_pill(grid_row1, "🛡️ DEF", str(def_val), Color("#4FC3F7"), Color("#01579B"))
	
	var grid_row2 = HBoxContainer.new()
	grid_row2.add_theme_constant_override("separation", 6)
	stats_col.add_child(grid_row2)
	
	_create_stat_pill(grid_row2, GameData.tr_text("👟 SPD", "👟 VEL"), str(spd_val), Color("#FFD54F"), Color("#FF6F00"))
	_create_stat_pill(grid_row2, "⚡ NRG", "%d⚡" % nrg_val, Color("#FFF59D"), Color("#F57F17"))
	var reg_str = str(p.get("region", full_inst.region if ("region" in full_inst) else "Kanto")).strip_edges().capitalize()
	_create_stat_pill(grid_row2, GameData.tr_text("📍 REGION", "📍 REGIÓN"), reg_str, Color("#B0BEC5"), Color("#263238"))
	
	var weak = full_inst.weakness if full_inst.weakness != "" else GameData.get_default_weakness_for_type(p_type)
	var res = GameData.get_effective_resistances(p_type, full_inst.resistant)
	var wr_box = HBoxContainer.new()
	wr_box.add_theme_constant_override("separation", 8)
	
	var wr_lbl = RichTextLabel.new()
	wr_lbl.bbcode_enabled = true
	wr_lbl.fit_content = true
	wr_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var none_lbl = GameData.tr_text("None", "Ninguna")
	var weak_arr = GameData.parse_type_list(weak)
	var weak_disp = ", ".join(weak_arr) if not weak_arr.is_empty() else none_lbl
	var res_str = ", ".join(res) if not res.is_empty() else none_lbl
	wr_lbl.text = GameData.tr_text(
		"[color=#FF8A80]Weakness (x2):[/color] %s   |   [color=#81D4FA]Resistance (x0.5):[/color] %s",
		"[color=#FF8A80]Debilidad (x2):[/color] %s   |   [color=#81D4FA]Resistencia (x0.5):[/color] %s"
	) % [weak_disp, res_str]
	wr_lbl.add_theme_font_size_override("normal_font_size", 10)
	wr_box.add_child(wr_lbl)
	stats_col.add_child(wr_box)
	
	if from_camp:
		var cur_exp = int(p.get("current_exp", 0))
		var req_exp = full_inst.get_required_exp()
		var exp_str = GameData.tr_text("MAX (Final)", "MÁX (Final)") if req_exp <= 0 else "%d / %d" % [cur_exp, req_exp]
		var exp_lbl = Label.new()
		exp_lbl.text = "🌟 EXP: %s" % exp_str
		exp_lbl.add_theme_font_size_override("font_size", 10)
		exp_lbl.add_theme_color_override("font_color", Color("#64B5F6"))
		stats_col.add_child(exp_lbl)
		
		var cond_lbl = Label.new()
		cond_lbl.add_theme_font_size_override("font_size", 10)
		if cur_hp <= 0:
			cond_lbl.text = GameData.tr_text("Condition: 💀 Fainted", "Condición: 💀 Debilitado")
			cond_lbl.add_theme_color_override("font_color", Color("#EF5350"))
		elif int(p.get("burn_turns", 0)) > 0 or bool(p.get("is_poisoned", false)):
			var s_list = []
			if int(p.get("burn_turns", 0)) > 0: s_list.append(GameData.tr_text("🔥 Burned (%d)", "🔥 Quemado (%d)") % int(p.get("burn_turns", 0)))
			if bool(p.get("is_poisoned", false)): s_list.append(GameData.tr_text("🟣 Poisoned", "🟣 Envenenado"))
			cond_lbl.text = GameData.tr_text("Condition: ", "Condición: ") + ", ".join(s_list)
			cond_lbl.add_theme_color_override("font_color", Color("#FFA726"))
		else:
			cond_lbl.text = GameData.tr_text("Condition: 💚 Healthy (100% Ready)", "Condición: 💚 Saludable (100% Listo)")
			cond_lbl.add_theme_color_override("font_color", Color("#81C784"))
		stats_col.add_child(cond_lbl)
		
		var cur_held = str(p.get("held_item", ""))
		var held_row = HBoxContainer.new()
		held_row.add_theme_constant_override("separation", 6)
		var held_lbl = Label.new()
		held_lbl.text = GameData.tr_text("🎒 Held Item: %s", "🎒 Objeto: %s") % (GameData.get_item_display_name(cur_held) if cur_held != "" else GameData.tr_text("None", "Ninguno"))
		held_lbl.add_theme_font_size_override("font_size", 10)
		held_lbl.add_theme_color_override("font_color", Color("#FFD54F") if cur_held != "" else Color("#B0BEC5"))
		held_row.add_child(held_lbl)
		
		var btn_insp_held = Button.new()
		btn_insp_held.text = GameData.tr_text("🔄 Change", "🔄 Cambiar") if cur_held != "" else GameData.tr_text("🎒 + Equip", "🎒 + Equipar")
		btn_insp_held.custom_minimum_size = Vector2(85, 20)
		btn_insp_held.add_theme_font_size_override("font_size", 9)
		_apply_compact_order_button_style(btn_insp_held, Color(0.65, 0.48, 0.15), Color(0.95, 0.75, 0.25), false)
		btn_insp_held.add_theme_color_override("font_color", Color("#FFF59D"))
		var insp_pkmn_id = int(p.get("id", -1))
		btn_insp_held.pressed.connect(func():
			var c_team = GameData.get_active_campaign_team_state()
			var found_idx = -1
			for idx in range(c_team.size()):
				if int(c_team[idx].get("id", -1)) == insp_pkmn_id:
					found_idx = idx
					break
			if found_idx >= 0:
				camp_pokemon_inspector_modal.visible = false
				_open_camp_held_item_picker_for_pkmn(found_idx)
		)
		held_row.add_child(btn_insp_held)
		stats_col.add_child(held_row)
	elif team_select_mode == "CAMPAIGN":
		var evo_info = GameData.get_pokemon_evolution_chain_status(cid)
		var evo_color = Color(evo_info.get("color_hex", "#78909C"))
		var evo_txt_lbl = Label.new()
		evo_txt_lbl.text = GameData.tr_text("Evolution: %s %s", "Evolución: %s %s") % [evo_info.get("icon", "—"), evo_info.get("text_badge", "")]
		evo_txt_lbl.add_theme_font_size_override("font_size", 10)
		evo_txt_lbl.add_theme_color_override("font_color", evo_color)
		stats_col.add_child(evo_txt_lbl)
	
	var sep2 = HSeparator.new()
	vbox.add_child(sep2)
	
	# --- 3. SECCIÓN DE MOVIMIENTOS Y PRECISIÓN ---
	var moves_hdr = Label.new()
	moves_hdr.text = GameData.tr_text("⚔️ POKÉMON MOVES & ACCURACY", "⚔️ MOVIMIENTOS Y PRECISIÓN")
	moves_hdr.add_theme_font_size_override("font_size", 12)
	moves_hdr.add_theme_color_override("font_color", Color("#80DEEA"))
	vbox.add_child(moves_hdr)
	
	for m_idx in range(full_inst.moves.size()):
		var m = full_inst.moves[m_idx]
		var m_panel = PanelContainer.new()
		var m_sb = StyleBoxFlat.new()
		m_sb.bg_color = Color(0.07, 0.10, 0.15, 0.95)
		m_sb.border_color = Color(0.25, 0.45, 0.60, 0.7)
		m_sb.set_border_width_all(1)
		m_sb.set_corner_radius_all(6)
		m_sb.content_margin_left = 10
		m_sb.content_margin_right = 10
		m_sb.content_margin_top = 8
		m_sb.content_margin_bottom = 8
		m_panel.add_theme_stylebox_override("panel", m_sb)
		
		var m_box = VBoxContainer.new()
		m_box.add_theme_constant_override("separation", 5)
		m_panel.add_child(m_box)
		
		var m_head = HBoxContainer.new()
		m_head.add_theme_constant_override("separation", 6)
		m_box.add_child(m_head)
		
		var m_ico = TextureRect.new()
		m_ico.custom_minimum_size = Vector2(20, 20)
		m_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		m_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		m_ico.texture = GameData.get_type_icon_texture(m.type)
		m_head.add_child(m_ico)
		
		var m_title = Label.new()
		m_title.text = GameData.tr_text("Move %d: %s [%s]", "Mov. %d: %s [%s]") % [m_idx + 1, m.name, m.type]
		m_title.add_theme_font_size_override("font_size", 12)
		m_title.add_theme_color_override("font_color", Color("#FFE082"))
		m_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		m_head.add_child(m_title)
		
		var cat_lbl = Label.new()
		cat_lbl.add_theme_font_size_override("font_size", 9)
		if m.base_damage <= 0:
			cat_lbl.text = GameData.tr_text("[STATUS / UTILITY]", "[ESTADO / UTILIDAD]")
			cat_lbl.add_theme_color_override("font_color", Color("#81D4FA"))
		elif m.effect_type == "MULTI_ATTACK":
			cat_lbl.text = GameData.tr_text("[MULTI-HIT]", "[MULTI-GOLPE]")
			cat_lbl.add_theme_color_override("font_color", Color("#CE93D8"))
		else:
			cat_lbl.text = GameData.tr_text("[DIRECT ATTACK]", "[ATAQUE DIRECTO]")
			cat_lbl.add_theme_color_override("font_color", Color("#FF8A80"))
		m_head.add_child(cat_lbl)
		
		var metrics_row = HBoxContainer.new()
		metrics_row.add_theme_constant_override("separation", 6)
		m_box.add_child(metrics_row)
		
		var pwr_str = "%d PWR" % m.base_damage if (m.base_damage > 0 and m.effect_type != "MULTI_ATTACK") else (GameData.tr_text("Multi-Hit", "Multi-Golpe") if m.effect_type == "MULTI_ATTACK" else "0 PWR")
		var acc_val = m.accuracy if ("accuracy" in m) else 100
		_create_stat_pill(metrics_row, GameData.tr_text("💥 Power", "💥 Poder"), pwr_str, Color("#FFCC80"), Color("#E65100"))
		_create_stat_pill(metrics_row, GameData.tr_text("🎯 Acc", "🎯 Prec."), "%d%%" % acc_val, Color("#80CBC4"), Color("#004D40"))
		_create_stat_pill(metrics_row, GameData.tr_text("⚡ Cost", "⚡ Coste"), "%d⚡" % m.cost, Color("#FFF59D"), Color("#F57F17"))
		_create_stat_pill(metrics_row, GameData.tr_text("⚡ Req", "⚡ Req."), "%d⚡" % m.min_energy_req, Color("#E1BEE7"), Color("#4A148C"))
		
		var m_desc = RichTextLabel.new()
		m_desc.bbcode_enabled = true
		m_desc.fit_content = true
		m_desc.add_theme_font_size_override("normal_font_size", 10)
		var desc_text = GameData.get_move_description(m)
		if desc_text == "":
			desc_text = GameData.tr_text("Standard attack with no secondary effects.", "Ataque estándar sin efectos secundarios.")
		m_desc.text = "[color=#CFD8DC]%s[/color]" % desc_text
		m_box.add_child(m_desc)
		
		if m.can_boost:
			var boost_panel = PanelContainer.new()
			var b_sb = StyleBoxFlat.new()
			b_sb.bg_color = Color(0.20, 0.10, 0.04, 0.9)
			b_sb.border_color = Color(0.85, 0.50, 0.15, 0.8)
			b_sb.set_border_width_all(1)
			b_sb.set_corner_radius_all(4)
			b_sb.content_margin_left = 6
			b_sb.content_margin_right = 6
			b_sb.content_margin_top = 4
			b_sb.content_margin_bottom = 4
			boost_panel.add_theme_stylebox_override("panel", b_sb)
			
			var b_lbl = RichTextLabel.new()
			b_lbl.bbcode_enabled = true
			b_lbl.fit_content = true
			b_lbl.add_theme_font_size_override("normal_font_size", 10)
			b_lbl.text = GameData.tr_text(
				"[color=#FFB74D]🔥 Boost (+%d⚡ Energy):[/color] [color=#FFE0B2]%s[/color]",
				"[color=#FFB74D]🔥 Impulso (+%d⚡ Energía):[/color] [color=#FFE0B2]%s[/color]"
			) % [
				m.boost_cost,
				GameData.format_move_boost_summary(m.boost_cost, m.boost_damage, m.effect_type, m.description)
			]
			boost_panel.add_child(b_lbl)
			m_box.add_child(boost_panel)
			
		vbox.add_child(m_panel)
		
	# --- 4. HABILIDAD PASIVA ---
	if full_inst.has_passive and full_inst.passive_name != "":
		var pas_panel = PanelContainer.new()
		var p_sb = StyleBoxFlat.new()
		p_sb.bg_color = Color(0.12, 0.08, 0.18, 0.95)
		p_sb.border_color = Color(0.60, 0.35, 0.85, 0.8)
		p_sb.set_border_width_all(1)
		p_sb.set_corner_radius_all(6)
		p_sb.content_margin_left = 10
		p_sb.content_margin_right = 10
		p_sb.content_margin_top = 6
		p_sb.content_margin_bottom = 6
		pas_panel.add_theme_stylebox_override("panel", p_sb)
		
		var p_box = VBoxContainer.new()
		p_box.add_theme_constant_override("separation", 2)
		pas_panel.add_child(p_box)
		
		var p_title = Label.new()
		p_title.text = GameData.tr_text("✨ Passive Ability: %s", "✨ Habilidad Pasiva: %s") % full_inst.passive_name
		p_title.add_theme_font_size_override("font_size", 11)
		p_title.add_theme_color_override("font_color", Color("#CE93D8"))
		p_box.add_child(p_title)
		
		var p_desc = Label.new()
		p_desc.text = GameData.get_localized_passive_desc(full_inst.passive_name, full_inst.passive_desc)
		p_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		p_desc.add_theme_font_size_override("font_size", 10)
		p_desc.add_theme_color_override("font_color", Color("#E1BEE7"))
		p_box.add_child(p_desc)
		vbox.add_child(pas_panel)
		
	var sep3 = HSeparator.new()
	vbox.add_child(sep3)
	
	var btn_done = Button.new()
	btn_done.text = GameData.tr_text("⬅ Back to Camp", "⬅ Volver al Campamento") if from_camp else GameData.tr_text("⬅ Close", "⬅ Cerrar")
	btn_done.custom_minimum_size = Vector2(0, 34)
	btn_done.add_theme_font_size_override("font_size", 11)
	btn_done.focus_mode = Control.FOCUS_NONE
	btn_done.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_retro_button_style(btn_done, Color(0.25, 0.45, 0.55), Color(0.35, 0.65, 0.80), false)
	btn_done.pressed.connect(func(): camp_pokemon_inspector_modal.visible = false)
	vbox.add_child(btn_done)

# --- CAMP EVOLUTION SYSTEM ---
func _setup_camp_evolution_modal() -> void:
	if camp_evo_modal != null:
		return
	camp_evo_modal = Control.new()
	camp_evo_modal.name = "CampEvolutionModal"
	camp_evo_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	camp_evo_modal.visible = false
	camp_evo_modal.z_index = 25
	add_child(camp_evo_modal)
	
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.04, 0.08, 0.88)
	camp_evo_modal.add_child(bg)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	camp_evo_modal.add_child(center)
	
	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(420, 460)
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.11, 0.17, 0.98)
	sb.border_color = Color(1.0, 0.84, 0.0, 0.95)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 20
	sb.content_margin_right = 20
	sb.content_margin_top = 18
	sb.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)
	
	camp_evo_title_lbl = Label.new()
	camp_evo_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	camp_evo_title_lbl.text = "🌟 POKÉMON EVOLUTION! 🌟"
	camp_evo_title_lbl.add_theme_font_size_override("font_size", 18)
	camp_evo_title_lbl.add_theme_color_override("font_color", Color("#FFD700"))
	vbox.add_child(camp_evo_title_lbl)
	
	camp_evo_sub_lbl = Label.new()
	camp_evo_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	camp_evo_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	camp_evo_sub_lbl.text = "Your Pokémon is evolving at Camp!"
	camp_evo_sub_lbl.add_theme_font_size_override("font_size", 13)
	camp_evo_sub_lbl.add_theme_color_override("font_color", Color("#B0BEC5"))
	vbox.add_child(camp_evo_sub_lbl)
	
	var sprite_box = CenterContainer.new()
	sprite_box.custom_minimum_size = Vector2(0, 180)
	vbox.add_child(sprite_box)
	
	camp_evo_sprite = TextureRect.new()
	camp_evo_sprite.custom_minimum_size = Vector2(160, 160)
	camp_evo_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	camp_evo_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sprite_box.add_child(camp_evo_sprite)
	
	var stats_panel = PanelContainer.new()
	var s_sb = StyleBoxFlat.new()
	s_sb.bg_color = Color(0.12, 0.16, 0.24, 0.9)
	s_sb.border_color = Color(0.3, 0.45, 0.6, 0.7)
	s_sb.set_border_width_all(1)
	s_sb.set_corner_radius_all(8)
	s_sb.content_margin_left = 12
	s_sb.content_margin_right = 12
	s_sb.content_margin_top = 8
	s_sb.content_margin_bottom = 8
	stats_panel.add_theme_stylebox_override("panel", s_sb)
	vbox.add_child(stats_panel)
	
	camp_evo_stats_lbl = Label.new()
	camp_evo_stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	camp_evo_stats_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	camp_evo_stats_lbl.add_theme_font_size_override("font_size", 12)
	camp_evo_stats_lbl.add_theme_color_override("font_color", Color("#ECEFF1"))
	stats_panel.add_child(camp_evo_stats_lbl)
	
	btn_camp_evo_continue = Button.new()
	btn_camp_evo_continue.text = "Continue ➔"
	btn_camp_evo_continue.custom_minimum_size = Vector2(0, 38)
	btn_camp_evo_continue.add_theme_font_size_override("font_size", 13)
	_apply_retro_button_style(btn_camp_evo_continue, Color(0.20, 0.65, 0.35), Color(0.35, 0.85, 0.50), false)
	btn_camp_evo_continue.pressed.connect(_on_camp_evo_continue_pressed)
	vbox.add_child(btn_camp_evo_continue)

func _setup_camp_evolution_selector_modal() -> void:
	if camp_evo_selector_modal != null:
		return
	camp_evo_selector_modal = Control.new()
	camp_evo_selector_modal.name = "CampEvolutionSelectorModal"
	camp_evo_selector_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	camp_evo_selector_modal.visible = false
	camp_evo_selector_modal.z_index = 45
	add_child(camp_evo_selector_modal)
	
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.04, 0.08, 0.84)
	camp_evo_selector_modal.add_child(bg)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	camp_evo_selector_modal.add_child(center)
	
	var panel = PanelContainer.new()
	var ep5_target_w: float = minf(460.0, get_viewport_rect().size.x - 24.0)
	panel.custom_minimum_size = Vector2(ep5_target_w, 0)
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.11, 0.17, 0.98)
	sb.border_color = Color(1.0, 0.82, 0.25, 0.92)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)
	
	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 460)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	
	var vbox = VBoxContainer.new()
	vbox.name = "EvoSelectVBox"
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 10)
	scroll.add_child(vbox)

func _open_camp_evolution_selector(team_idx: int) -> void:
	if not camp_evo_selector_modal:
		_setup_camp_evolution_selector_modal()
	var team = GameData.get_active_campaign_team_state()
	if team_idx < 0 or team_idx >= team.size():
		return
	var p = team[team_idx]
	var cid = int(p.get("id", -1))
	var opts = GameData.get_evolution_options(cid, true)
	if opts.is_empty():
		return
		
	camp_evo_selector_modal.visible = true
	var vbox = camp_evo_selector_modal.find_child("EvoSelectVBox", true, false)
	if not vbox:
		return
	for child in vbox.get_children():
		child.queue_free()
		
	var head_row = HBoxContainer.new()
	head_row.add_theme_constant_override("separation", 8)
	var title_lbl = Label.new()
	title_lbl.text = "✨ EVOLVE %s (%s)" % [str(p.get("name", "Pokémon")).to_upper(), str(p.get("stage", "Basic"))]
	title_lbl.add_theme_font_size_override("font_size", 16)
	title_lbl.add_theme_color_override("font_color", Color("#FFD700"))
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head_row.add_child(title_lbl)
	
	var btn_close_x = Button.new()
	btn_close_x.text = "✕"
	btn_close_x.custom_minimum_size = Vector2(30, 30)
	btn_close_x.pressed.connect(func(): camp_evo_selector_modal.visible = false)
	head_row.add_child(btn_close_x)
	vbox.add_child(head_row)
	
	var cur_gold = GameData.get_active_campaign_gold()
	var cur_exp = int(p.get("current_exp", 0))
	var req_exp = GameData.get_pokemon_required_exp(cid)
	var sub_lbl = Label.new()
	sub_lbl.text = "💰 Gold: %d G  |  🌟 EXP: %d / %d  |  Choose evolution branch & use required Stone(s):" % [cur_gold, cur_exp, req_exp]
	sub_lbl.add_theme_font_size_override("font_size", 11)
	sub_lbl.add_theme_color_override("font_color", Color("#80DEEA"))
	sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(sub_lbl)
	
	var sep1 = HSeparator.new()
	vbox.add_child(sep1)
	
	for opt in opts:
		var to_id = int(opt.get("to_id", -1))
		var to_name = str(opt.get("to_name", "Evolution"))
		var to_stage = str(opt.get("to_stage", "Stage 1"))
		var stone_type = str(opt.get("stone_type", "Heart"))
		var stone_name = str(opt.get("stone_name", "Heart Stone"))
		var stone_req = int(opt.get("stone_count", 1))
		var stone_owned = GameData.get_campaign_stone_count(stone_type)
		var is_unlocked = bool(opt.get("is_unlocked", false))
		var target_inst = GameData.create_pokemon_instance(to_id)
		if not target_inst:
			continue
			
		var can_evo = (int(p.get("current_hp", 0)) > 0 and cur_exp >= req_exp and is_unlocked and stone_owned >= stone_req)
		
		var b_panel = PanelContainer.new()
		var b_sb = StyleBoxFlat.new()
		b_sb.bg_color = Color(0.09, 0.14, 0.22, 0.96) if can_evo else Color(0.06, 0.09, 0.14, 0.92)
		b_sb.border_color = Color(0.35, 0.90, 0.55, 0.92) if can_evo else Color(0.28, 0.42, 0.55, 0.80)
		b_sb.set_border_width_all(2 if can_evo else 1)
		b_sb.set_corner_radius_all(8)
		b_sb.content_margin_left = 10
		b_sb.content_margin_right = 10
		b_sb.content_margin_top = 8
		b_sb.content_margin_bottom = 8
		b_panel.add_theme_stylebox_override("panel", b_sb)
		
		var b_vbox = VBoxContainer.new()
		b_vbox.add_theme_constant_override("separation", 6)
		b_panel.add_child(b_vbox)
		
		var main_r = HBoxContainer.new()
		main_r.add_theme_constant_override("separation", 10)
		b_vbox.add_child(main_r)
		
		var sp_rect = TextureRect.new()
		sp_rect.custom_minimum_size = Vector2(64, 80)
		sp_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sp_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sp_rect.texture = GameData.get_pokemon_texture(target_inst.texture_path)
		if not is_unlocked:
			sp_rect.modulate = Color(0.45, 0.45, 0.45, 0.8)
		main_r.add_child(sp_rect)
		
		var mid_v = VBoxContainer.new()
		mid_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mid_v.add_theme_constant_override("separation", 3)
		main_r.add_child(mid_v)
		
		var name_r = HBoxContainer.new()
		name_r.add_theme_constant_override("separation", 6)
		mid_v.add_child(name_r)
		
		var t_ico = TextureRect.new()
		t_ico.custom_minimum_size = Vector2(18, 18)
		t_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t_ico.texture = GameData.get_type_icon_texture(target_inst.type)
		name_r.add_child(t_ico)
		
		var n_lbl = Label.new()
		n_lbl.text = "%s • %s [Tier %s]" % [to_name, to_stage, target_inst.tier]
		n_lbl.add_theme_font_size_override("font_size", 13)
		n_lbl.add_theme_color_override("font_color", Color("#FFF59D") if can_evo else Color.WHITE)
		name_r.add_child(n_lbl)
		
		var st_lbl = Label.new()
		st_lbl.text = "❤️ %d HP  |  👟 %d SPD  |  ⚡ %d Max NRG" % [target_inst.max_hp, target_inst.speed, target_inst.max_energy]
		st_lbl.add_theme_font_size_override("font_size", 11)
		st_lbl.add_theme_color_override("font_color", Color("#81C784"))
		mid_v.add_child(st_lbl)
		
		if target_inst.moves.size() >= 2:
			var mv_lbl = Label.new()
			mv_lbl.text = "⚔️ Moves: %s & %s" % [target_inst.moves[0].name, target_inst.moves[1].name]
			mv_lbl.add_theme_font_size_override("font_size", 10)
			mv_lbl.add_theme_color_override("font_color", Color("#CFD8DC"))
			mid_v.add_child(mv_lbl)
			
		# Requirement Row (Icon + Text with autowrap)
		var req_r = HBoxContainer.new()
		req_r.add_theme_constant_override("separation", 6)
		req_r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b_vbox.add_child(req_r)
		
		var st_ico = TextureRect.new()
		st_ico.custom_minimum_size = Vector2(20, 20)
		st_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		st_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		st_ico.texture = GameData.get_item_texture(stone_type)
		req_r.add_child(st_ico)
		
		var req_lbl = Label.new()
		req_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		req_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		req_lbl.add_theme_font_size_override("font_size", 10)
		var unlock_txt = "✓ Card Unlocked" if is_unlocked else "🔒 Card Locked"
		req_lbl.text = "Requires: %dx %s (Owned: %d)  •  %s" % [stone_req, stone_name, stone_owned, unlock_txt]
		if is_unlocked and stone_owned >= stone_req:
			req_lbl.add_theme_color_override("font_color", Color("#69F0AE"))
		else:
			req_lbl.add_theme_color_override("font_color", Color("#FFB74D"))
		req_r.add_child(req_lbl)
		
		# Actions Footer Row (Right-aligned, never pushes horizontal width)
		var act_r = HBoxContainer.new()
		act_r.alignment = BoxContainer.ALIGNMENT_END
		act_r.add_theme_constant_override("separation", 8)
		act_r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b_vbox.add_child(act_r)
		
		if stone_owned < stone_req:
			var btn_buy_st = Button.new()
			btn_buy_st.name = "BtnBuyStone"
			btn_buy_st.custom_minimum_size = Vector2(56, 56)
			btn_buy_st.add_theme_font_size_override("font_size", 10)
			btn_buy_st.icon = GameData.get_item_texture(stone_type)
			btn_buy_st.expand_icon = true
			btn_buy_st.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			btn_buy_st.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			btn_buy_st.text = "%d G" % GameData.ITEM_COST_STONE
			btn_buy_st.tooltip_text = "Buy 1x %s (%d G)" % [stone_name, GameData.ITEM_COST_STONE]
			btn_buy_st.disabled = (cur_gold < GameData.ITEM_COST_STONE)
			if cur_gold >= GameData.ITEM_COST_STONE:
				_apply_retro_button_style(btn_buy_st, Color(0.18, 0.52, 0.65), Color(0.32, 0.78, 0.95), false)
			else:
				_apply_retro_button_style(btn_buy_st, Color(0.25, 0.30, 0.35), Color(0.35, 0.40, 0.45), false)
				btn_buy_st.modulate = Color(1, 1, 1, 0.6)
			var buy_st_type = stone_type
			var reopen_idx = team_idx
			btn_buy_st.pressed.connect(func():
				if GameData.is_drag_scrolling():
					return
				if GameData.buy_campaign_stone(buy_st_type):
					GameData.add_daily_mission_progress("buy_camp_shop", 1)
					GameData.play_combat_sfx("purchase")
					update_campaign_ui()
					_open_camp_evolution_selector(reopen_idx)
			)
			act_r.add_child(btn_buy_st)
		
		var btn_do_evo = Button.new()
		btn_do_evo.custom_minimum_size = Vector2(104, 28)
		btn_do_evo.add_theme_font_size_override("font_size", 11)
		btn_do_evo.text = "✨ Evolve!"
		btn_do_evo.disabled = not can_evo
		if can_evo:
			_apply_retro_button_style(btn_do_evo, Color(0.20, 0.68, 0.36), Color(0.35, 0.92, 0.55), false)
			var chosen_t_id = to_id
			var chosen_idx = team_idx
			btn_do_evo.pressed.connect(func():
				if GameData.is_drag_scrolling():
					return
				var evo_info = GameData.prepare_campaign_pokemon_evolution_with_option(chosen_idx, chosen_t_id)
				if bool(evo_info.get("success", false)):
					camp_evo_selector_modal.visible = false
					_play_camp_evolution_sequence(evo_info)
			)
		else:
			_apply_retro_button_style(btn_do_evo, Color(0.25, 0.30, 0.35), Color(0.35, 0.40, 0.45), false)
		req_r.add_child(btn_do_evo)
		
		vbox.add_child(b_panel)
		
	var sep_bot = HSeparator.new()
	vbox.add_child(sep_bot)
	
	var btn_back = Button.new()
	btn_back.text = "⬅ Back to Camp"
	btn_back.custom_minimum_size = Vector2(0, 34)
	btn_back.add_theme_font_size_override("font_size", 11)
	_apply_retro_button_style(btn_back, Color(0.30, 0.40, 0.50), Color(0.42, 0.58, 0.72), false)
	btn_back.pressed.connect(func():
		camp_evo_selector_modal.visible = false
		update_campaign_ui()
	)
	vbox.add_child(btn_back)

func _check_and_run_camp_evolutions() -> void:
	if GameData.campaign_submode == "CHAOS":
		_camp_evo_queue.clear()
		update_campaign_ui()
		return
	if _is_camp_evo_active:
		return
	if not _camp_evo_queue.is_empty():
		_run_camp_evolution_queue()
	else:
		update_campaign_ui()

func _run_camp_evolution_queue() -> void:
	if _camp_evo_queue.is_empty():
		_is_camp_evo_active = false
		if camp_evo_modal:
			camp_evo_modal.visible = false
		update_campaign_ui()
		return
		
	_is_camp_evo_active = true
	var evo = _camp_evo_queue.pop_front()
	_play_camp_evolution_sequence(evo)

func _play_camp_evolution_sequence(evo: Dictionary) -> void:
	if not camp_evo_modal:
		_setup_camp_evolution_modal()
	camp_evo_modal.visible = true
	
	btn_camp_evo_continue.disabled = true
	btn_camp_evo_continue.visible = false
	
	var from_name = str(evo.get("from_name", "Pokémon"))
	var to_name = str(evo.get("to_name", "Evolution"))
	var from_tex_path = str(evo.get("from_texture", ""))
	var to_tex_path = str(evo.get("to_texture", ""))
	var new_stage = str(evo.get("new_stage", "Stage 1"))
	var new_max_hp = int(evo.get("new_max_hp", 20))
	
	camp_evo_title_lbl.text = "🌟 POKÉMON EVOLUTION! 🌟"
	camp_evo_sub_lbl.text = "What? %s is evolving in the Camp!" % from_name
	camp_evo_sub_lbl.add_theme_color_override("font_color", Color("#B0BEC5"))
	camp_evo_sprite.texture = GameData.get_pokemon_texture(from_tex_path)
	camp_evo_sprite.scale = Vector2.ONE
	camp_evo_sprite.modulate = Color.WHITE
	camp_evo_stats_lbl.text = "Evolving into %s (%s)...\nRestoring full HP (%d HP) & cleansing conditions!" % [to_name, new_stage, new_max_hp]
	
	GameData.play_combat_sfx("use")
	
	if current_camp_evo_tween and current_camp_evo_tween.is_valid():
		current_camp_evo_tween.kill()
		
	var tw = create_tween()
	current_camp_evo_tween = tw
	
	tw.tween_property(camp_evo_sprite, "scale", Vector2(1.15, 1.15), 0.35)
	tw.tween_property(camp_evo_sprite, "scale", Vector2(0.9, 0.9), 0.3)
	tw.parallel().tween_property(camp_evo_sprite, "modulate", Color(2.0, 2.0, 2.0, 1.0), 0.3)
	
	tw.tween_callback(func():
		GameData.apply_single_campaign_evolution(evo)
		GameData.add_daily_mission_progress("camp_evolution", 1)
		camp_evo_sprite.texture = GameData.get_pokemon_texture(to_tex_path)
		GameData.play_combat_sfx("heal")
		camp_evo_sub_lbl.text = "🎉 Congratulations! Your %s evolved into %s!" % [from_name, to_name]
		camp_evo_sub_lbl.add_theme_color_override("font_color", Color("#81C784"))
		camp_evo_stats_lbl.text = "✨ Stage: %s\n💚 HP: %d/%d (Fully Restored!)\n⚡ Status conditions cleared!" % [new_stage, new_max_hp, new_max_hp]
	)
	
	tw.tween_property(camp_evo_sprite, "scale", Vector2(1.2, 1.2), 0.25)
	tw.parallel().tween_property(camp_evo_sprite, "modulate", Color.WHITE, 0.25)
	tw.tween_property(camp_evo_sprite, "scale", Vector2.ONE, 0.2)
	
	tw.tween_callback(func():
		btn_camp_evo_continue.visible = true
		btn_camp_evo_continue.disabled = false
		btn_camp_evo_continue.grab_focus()
	)

func _on_camp_evo_continue_pressed() -> void:
	if not _camp_evo_queue.is_empty():
		_run_camp_evolution_queue()
	else:
		_is_camp_evo_active = false
		if camp_evo_modal:
			camp_evo_modal.visible = false
		update_campaign_ui()
		if GameData.tutorial_step == 4:
			GameData.tutorial_step = 5
			GameData.save_profile()
			_show_camp_combat2_prompt()

func _on_reset_campaign_pressed() -> void:
	if GameData.campaign_submode == "ADVENTURE":
		GameData.reset_adventure_episode(GameData.adventure_current_episode)
	elif GameData.campaign_submode == "CHAOS":
		GameData.reset_chaos_odyssey()
	elif GameData.campaign_submode == "CHAMPIONSHIP":
		GameData.reset_championship_league(false)
	elif GameData.campaign_submode == "PSYCHIC_DUEL":
		GameData.reset_psychic_duel_run()
	elif GameData.campaign_submode == "CELESTIAL_FLIGHT":
		GameData.reset_celestial_flight_run()
	elif GameData.campaign_submode == "PRIMAL_CALL":
		GameData.reset_primal_call_run()
	else:
		GameData.reset_campaign()
	open_team_select_for_campaign()

func is_campaign_team_valid_for_battle(submode: String) -> bool:
	if submode == "ADVENTURE":
		var total_stages = GameData.get_adventure_total_stages(GameData.adventure_current_episode)
		if GameData.adventure_current_stage > total_stages or GameData.adventure_player_team_state.is_empty():
			return false
		for p in GameData.adventure_player_team_state:
			var pid = int(p.get("id", -1))
			if not GameData.pokemon_catalog.has(pid) or pid in [GameData.CRYSTAL_ONIX_ID, GameData.RED_GYARADOS_BOSS_ID] or pid in GameData.ALL_BOSS_IDS:
				return false
			var cat_entry = GameData.pokemon_catalog[pid]
			var r = str(cat_entry.get("rarity", "Common")).strip_edges().to_lower()
			var st = str(cat_entry.get("stage", "Basic")).strip_edges().to_lower()
			var ev_from = str(cat_entry.get("evolves_from", "")).strip_edges()
			var is_banned_leg = ((r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]) or (st == "legendary")) and ev_from == ""
			if is_banned_leg:
				return false
		return true
	elif submode == "CHAOS":
		if GameData.chaos_match_number > GameData.CHAOS_TOTAL_MATCHES or GameData.chaos_player_team_state.is_empty():
			return false
		for p in GameData.chaos_player_team_state:
			var pid = int(p.get("id", -1))
			if not GameData.is_valid_chaos_pokemon(pid):
				return false
		return true
	elif submode == "CHAMPIONSHIP":
		if not GameData.can_play_championship_today() and GameData.championship_match_number == 1 and GameData.championship_player_team_state.is_empty():
			return false
		if GameData.championship_match_number > GameData.CHAMPIONSHIP_TOTAL_MATCHES or GameData.championship_player_team_state.is_empty():
			return false
		for p in GameData.championship_player_team_state:
			var pid = int(p.get("id", -1))
			if not GameData.pokemon_catalog.has(pid) or pid in [GameData.CRYSTAL_ONIX_ID, GameData.RED_GYARADOS_BOSS_ID, GameData.RED_GYARADOS_CARD_ID]:
				return false
			var cat_entry = GameData.pokemon_catalog[pid]
			var r = str(cat_entry.get("rarity", "Common")).strip_edges().to_lower()
			var st = str(cat_entry.get("stage", "Basic")).strip_edges().to_lower()
			var is_leg = (r in ["legendary", "legendaria", "legendario", "ur", "ultra rare", "boss", "special"]) or (st in ["legendary", "boss", "special"])
			var ev_to = str(cat_entry.get("evolves_to", "")).strip_edges()
			if is_leg or ev_to != "":
				return false
		return true
	elif submode == "PSYCHIC_DUEL":
		if GameData.psychic_duel_current_round > 3 or GameData.psychic_duel_player_team_state.is_empty():
			return false
		for p in GameData.psychic_duel_player_team_state:
			var pid = int(p.get("id", -1))
			if not GameData.pokemon_catalog.has(pid) or pid in [GameData.CRYSTAL_ONIX_ID, GameData.RED_GYARADOS_BOSS_ID, GameData.ENRAGED_MEWTWO_BOSS_ID]:
				return false
		return true
	elif submode == "CELESTIAL_FLIGHT":
		if GameData.celestial_flight_current_round > 3 or GameData.celestial_flight_player_team_state.is_empty():
			return false
		for p in GameData.celestial_flight_player_team_state:
			var pid = int(p.get("id", -1))
			if not GameData.pokemon_catalog.has(pid) or pid in GameData.ALL_BOSS_IDS:
				return false
		return true
	elif submode == "PRIMAL_CALL":
		if GameData.primal_call_current_round > 4 or GameData.primal_call_player_team_state.is_empty():
			return false
		for p in GameData.primal_call_player_team_state:
			var pid = int(p.get("id", -1))
			if not GameData.pokemon_catalog.has(pid) or pid in GameData.ALL_BOSS_IDS:
				return false
		return true
	else:
		if GameData.campaign_match_number > GameData.TOURNAMENT_TOTAL_MATCHES or GameData.campaign_player_team_state.is_empty():
			return false
		for p in GameData.campaign_player_team_state:
			var pid = int(p.get("id", -1))
			if not GameData.pokemon_catalog.has(pid) or pid in [GameData.CRYSTAL_ONIX_ID, GameData.RED_GYARADOS_BOSS_ID] or pid in GameData.ALL_BOSS_IDS:
				return false
			var cat_entry = GameData.pokemon_catalog[pid]
			var r = str(cat_entry.get("rarity", "Common")).strip_edges().to_lower()
			var st = str(cat_entry.get("stage", "Basic")).strip_edges().to_lower()
			var ev_from = str(cat_entry.get("evolves_from", "")).strip_edges()
			var is_banned_leg = ((r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]) or (st == "legendary")) and ev_from == ""
			if is_banned_leg:
				return false
		return true

func _on_start_campaign_battle_pressed() -> void:
	if not is_campaign_team_valid_for_battle(GameData.campaign_submode):
		if GameData.campaign_submode == "ADVENTURE":
			GameData.reset_adventure_episode(GameData.adventure_current_episode)
		elif GameData.campaign_submode == "CHAOS":
			GameData.reset_chaos_odyssey()
		elif GameData.campaign_submode == "PSYCHIC_DUEL":
			GameData.reset_psychic_duel_run()
		elif GameData.campaign_submode == "CELESTIAL_FLIGHT":
			GameData.reset_celestial_flight_run()
		elif GameData.campaign_submode == "PRIMAL_CALL":
			GameData.reset_primal_call_run()
		elif GameData.campaign_submode == "CHAMPIONSHIP":
			pass
		else:
			GameData.reset_campaign()
		open_team_select_for_campaign()
		return

	GameData.is_campaign_mode = true
	GameData.player_team_ids.clear()
	GameData.player_team_held_items.clear()
	var team_state = GameData.get_active_campaign_team_state()
	for p in team_state:
		GameData.player_team_ids.append(int(p["id"]))
		GameData.player_team_held_items.append(str(p.get("held_item", "")))

	if GameData.campaign_submode == "ADVENTURE":
		GameData.enemy_team_ids = GameData.get_adventure_rival_team(GameData.adventure_current_episode, GameData.adventure_current_stage)
	elif GameData.campaign_submode == "CHAOS":
		GameData.enemy_team_ids = GameData.get_chaos_rival_team(GameData.chaos_match_number)
	elif GameData.campaign_submode == "CHAMPIONSHIP":
		GameData.enemy_team_ids = GameData.get_championship_rival_team(GameData.championship_match_number)
	elif GameData.campaign_submode == "PSYCHIC_DUEL":
		GameData.enemy_team_ids = GameData.get_psychic_duel_round_rival_team(GameData.psychic_duel_current_round)
	elif GameData.campaign_submode == "CELESTIAL_FLIGHT":
		GameData.enemy_team_ids = GameData.get_celestial_flight_round_rival_team(GameData.celestial_flight_current_round)
	elif GameData.campaign_submode == "PRIMAL_CALL":
		GameData.enemy_team_ids = GameData.get_primal_call_round_rival_team(GameData.primal_call_current_round)
	else:
		GameData.enemy_team_ids = GameData.get_campaign_rival_team(GameData.campaign_match_number)
		
	if bgm_player and bgm_player.playing:
		bgm_player.stop()
	get_tree().change_scene_to_file("res://scenes/battle.tscn")

# --- COMBATE LIBRE (1 A 3 POKÉMON) ---
func _setup_team_select_pvp_controls() -> void:
	if qb_mode_row != null:
		return
	var box = team_select_modal.get_node_or_null("Box")
	if not box:
		return
	qb_mode_row = HBoxContainer.new()
	qb_mode_row.name = "QuickBattleModeRow"
	qb_mode_row.custom_minimum_size = Vector2(0, 36)
	qb_mode_row.add_theme_constant_override("separation", 6)
	qb_mode_row.alignment = BoxContainer.ALIGNMENT_CENTER
	
	btn_qb_mode_ai = Button.new()
	btn_qb_mode_ai.text = "🤖 VS AI"
	btn_qb_mode_ai.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_qb_mode_ai.custom_minimum_size = Vector2(0, 34)
	btn_qb_mode_ai.toggle_mode = true
	btn_qb_mode_ai.pressed.connect(func(): _set_quick_battle_mode("AI"))
	
	btn_qb_mode_pvp = Button.new()
	btn_qb_mode_pvp.text = "👥 Pass & Play"
	btn_qb_mode_pvp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_qb_mode_pvp.custom_minimum_size = Vector2(0, 34)
	btn_qb_mode_pvp.toggle_mode = true
	btn_qb_mode_pvp.pressed.connect(func(): _set_quick_battle_mode("PVP"))
	
	qb_mode_row.add_child(btn_qb_mode_ai)
	qb_mode_row.add_child(btn_qb_mode_pvp)
	
	var tab_idx = team_select_tabs.get_index()
	box.add_child(qb_mode_row)
	box.move_child(qb_mode_row, tab_idx)
	_update_qb_mode_buttons_style()

func _set_quick_battle_mode(mode: String) -> void:
	if mode != "PVP":
		mode = "AI"
	qb_selected_mode = mode
	GameData.is_pvp_mode = (mode == "PVP")
	GameData.is_online_pvp = false
	_update_qb_mode_buttons_style()
	update_team_select_ui()

func _update_qb_mode_buttons_style() -> void:
	if not btn_qb_mode_ai or not btn_qb_mode_pvp:
		return
	btn_qb_mode_ai.button_pressed = (qb_selected_mode == "AI")
	btn_qb_mode_pvp.button_pressed = (qb_selected_mode == "PVP")
	
	_style_toggle_btn(btn_qb_mode_ai, qb_selected_mode == "AI", Color("#4CAF50"))
	_style_toggle_btn(btn_qb_mode_pvp, qb_selected_mode == "PVP", Color("#2196F3"))

func _style_toggle_btn(btn: Button, is_active: bool, accent_color: Color) -> void:
	var sb = StyleBoxFlat.new()
	sb.set_corner_radius_all(6)
	if is_active:
		sb.bg_color = accent_color.darkened(0.65)
		sb.border_color = accent_color
		sb.set_border_width_all(2)
		btn.add_theme_color_override("font_color", Color.WHITE)
	else:
		sb.bg_color = Color(0.08, 0.12, 0.18, 0.9)
		sb.border_color = Color(0.25, 0.35, 0.45, 0.7)
		sb.set_border_width_all(1)
		btn.add_theme_color_override("font_color", Color("#90A4AE"))
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb)
	btn.add_theme_stylebox_override("pressed", sb)

func _on_quick_battle_pressed() -> void:
	if not GameData.tutorial_completed and GameData.tutorial_step == 1:
		_start_tutorial_flow_or_settings()
		return
	refresh_cards_data_from_catalog()
	team_select_mode = "QUICK_BATTLE"
	GameData.is_online_pvp = false
	if qb_selected_mode != "PVP":
		qb_selected_mode = "AI"
	GameData.is_pvp_mode = (qb_selected_mode == "PVP")
	_setup_team_select_pvp_controls()
	if qb_mode_row:
		qb_mode_row.visible = true
		_update_qb_mode_buttons_style()
	
	team_select_title.text = "⚔️ TEAM SELECTION"
	team_select_tabs.visible = true
	
	# Preseleccionar para la IA si no hay selección o si contiene cartas no desbloqueadas
	var valid_enemy_ids: Array[int] = []
	for id in selected_enemy_ids:
		if GameData.is_pokemon_unlocked(id):
			valid_enemy_ids.append(id)
	selected_enemy_ids = valid_enemy_ids
	if selected_enemy_ids.is_empty():
		_randomize_enemy_team()
		
	selected_player_held_items = ["", "", ""]
	for i in range(min(3, GameData.player_team_held_items.size())):
		selected_player_held_items[i] = GameData.player_team_held_items[i]
		
	current_team_tab = "PLAYER"
	btn_tab_player.button_pressed = true
	btn_tab_enemy.button_pressed = false
	
	update_team_sort_buttons_ui()
	build_team_select_cards_grid()
	update_team_select_ui()
	team_select_modal.visible = true

func _on_close_team_select_pressed() -> void:
	team_select_modal.visible = false
	selected_player_ids.clear()
	selected_player_held_items = ["", "", ""]
	if team_select_mode == "ONLINE_LOBBY":
		online_lobby_modal.visible = true
	elif team_select_mode == "ONLINE_TOURNEY":
		if OnlineManager.is_in_tourney:
			_open_online_tourney_modal()
		else:
			_open_online_mode_hub()
	elif team_select_mode == "ONLINE_COOP":
		if OnlineManager.is_in_coop or not GameData.coop_my_team_state.is_empty():
			_open_online_coop_modal()
		else:
			_open_online_mode_hub()
	elif team_select_mode == "CAMPAIGN":
		if GameData.campaign_submode == "LAKE_OF_RAGE":
			GameData.campaign_submode = "ADVENTURE"
			GameData.is_campaign_mode = false
			_open_johto_episodes_modal()
		elif GameData.campaign_submode == "PSYCHIC_DUEL":
			GameData.campaign_submode = "ADVENTURE"
			GameData.is_campaign_mode = false
			GameData.reset_psychic_duel_run()
			update_adventure_episodes_ui()
			adventure_episodes_modal.visible = true
		elif GameData.campaign_submode == "CELESTIAL_FLIGHT":
			GameData.campaign_submode = "ADVENTURE"
			GameData.is_campaign_mode = false
			GameData.reset_celestial_flight_run()
			_open_johto_episodes_modal()
		elif GameData.campaign_submode == "PRIMAL_CALL":
			GameData.campaign_submode = "ADVENTURE"
			GameData.is_campaign_mode = false
			GameData.reset_primal_call_run()
			_open_hoenn_episodes_modal()
			return
		var state = GameData.get_active_campaign_team_state()
		if state.size() > 0:
			update_campaign_ui()
			campaign_modal.visible = true
		elif GameData.campaign_submode == "CHAMPIONSHIP":
			GameData.is_campaign_mode = false
			update_adventure_regions_ui()
			adventure_regions_modal.visible = true
		elif GameData.campaign_submode == "ADVENTURE":
			if GameData.adventure_selected_region == "JOHTO":
				_open_johto_episodes_modal()
			elif GameData.adventure_selected_region == "HOENN":
				_open_hoenn_episodes_modal()
			elif GameData.adventure_selected_region == "SINNOH":
				_open_sinnoh_episodes_modal()
			else:
				update_adventure_episodes_ui()
				adventure_episodes_modal.visible = true
		else:
			update_campaign_hub_ui()
			campaign_hub_modal.visible = true

func _on_clear_team_pressed() -> void:
	if current_team_tab == "ENEMY":
		selected_enemy_ids.clear()
	else:
		selected_player_ids.clear()
	build_team_select_cards_grid()
	update_team_select_ui()

func _on_tab_player_pressed() -> void:
	current_team_tab = "PLAYER"
	btn_tab_player.button_pressed = true
	btn_tab_enemy.button_pressed = false
	update_team_sort_buttons_ui()
	build_team_select_cards_grid()
	update_team_select_ui()

func _on_tab_enemy_pressed() -> void:
	current_team_tab = "ENEMY"
	btn_tab_player.button_pressed = false
	btn_tab_enemy.button_pressed = true
	update_team_sort_buttons_ui()
	build_team_select_cards_grid()
	update_team_select_ui()

func _randomize_enemy_team() -> void:
	selected_enemy_ids.clear()
	var pool: Array = []
	for c in cards_data:
		pool.append(c["id"])
	pool.shuffle()
	var max_pick = min(3, pool.size())
	if max_pick > 0:
		var target_count = randi_range(1, max_pick)
		for i in range(min(target_count, pool.size())):
			selected_enemy_ids.append(pool[i])
	update_team_select_ui()

func build_team_select_cards_grid() -> void:
	if not team_grid_cards:
		return
	for child in team_grid_cards.get_children():
		child.queue_free()
	card_buttons_map.clear()
	team_card_views_map.clear()
	
	var is_player = (team_select_mode in ["CAMPAIGN", "ONLINE_TOURNEY", "ONLINE_COOP"] or current_team_tab == "PLAYER")
	# Tanto jugador como rival/jugador 2 solo usan cartas desbloqueadas en el perfil
	var pool = cards_data
	if team_select_mode == "ONLINE_TOURNEY":
		var allowed_pool = []
		for c in cards_data:
			var cid = int(c.get("id", -1))
			if not GameData.is_pokemon_unlocked(cid):
				continue
			var cat_role = GameData.get_pokemon_tourney_slot_category(cid)
			if cat_role in ["HIGH_BASIC", "MID_EVO", "HIGH_ACE"]:
				allowed_pool.append(c)
		pool = allowed_pool
	elif team_select_mode == "ONLINE_COOP":
		var allowed_pool = []
		for c in cards_data:
			var cid = int(c.get("id", -1))
			if not GameData.is_pokemon_unlocked(cid):
				continue
			if cid in [GameData.CRYSTAL_ONIX_ID, GameData.RED_GYARADOS_CARD_ID, GameData.RED_GYARADOS_BOSS_ID]:
				continue
			if not GameData.is_valid_tournament_rival_id(cid, true):
				continue
			var st = str(c.get("stage", "Basic")).strip_edges().to_lower()
			if st == "basic":
				allowed_pool.append(c)
		pool = allowed_pool
	elif team_select_mode == "CAMPAIGN":
		var allowed_pool = []
		if GameData.campaign_submode == "CHAOS":
			for c in cards_data:
				var cid = int(c.get("id", -1))
				if GameData.is_valid_chaos_pokemon(cid):
					allowed_pool.append(c)
		elif GameData.campaign_submode == "CHAMPIONSHIP":
			for c in cards_data:
				var cid = int(c.get("id", -1))
				if cid in [GameData.CRYSTAL_ONIX_ID, GameData.RED_GYARADOS_BOSS_ID, GameData.RED_GYARADOS_CARD_ID]:
					continue
				if not GameData.is_pokemon_unlocked(cid):
					continue
				var st = str(c.get("stage", "Basic")).strip_edges().to_lower()
				var r = str(c.get("rarity", "Common")).strip_edges().to_lower()
				var is_legendary = (r in ["legendary", "legendaria", "legendario", "ur", "ultra rare", "boss", "special"]) or (st in ["legendary", "boss", "special"])
				var ev_to = str(c.get("evolves_to", "")).strip_edges()
				if not is_legendary and ev_to == "":
					allowed_pool.append(c)
		elif GameData.campaign_submode in ["LAKE_OF_RAGE", "PSYCHIC_DUEL", "CELESTIAL_FLIGHT", "PRIMAL_CALL"]:
			for c in cards_data:
				var cid = int(c.get("id", -1))
				if cid in GameData.ALL_BOSS_IDS or cid == GameData.CRYSTAL_ONIX_ID:
					continue
				if not GameData.is_pokemon_unlocked(cid):
					continue
				allowed_pool.append(c)
		else:
			for c in pool:
				var cid = int(c.get("id", -1))
				if cid in [GameData.CRYSTAL_ONIX_ID, GameData.RED_GYARADOS_CARD_ID, GameData.RED_GYARADOS_BOSS_ID]:
					continue
				var st = str(c.get("stage", "Basic")).strip_edges().to_lower()
				var r = str(c.get("rarity", "Common")).strip_edges().to_lower()
				var is_legendary = (r in ["legendary", "legendaria", "legendario", "ur", "ultra rare", "boss", "special"]) or (st in ["legendary", "boss", "special"])
				if st == "basic" and not is_legendary:
					allowed_pool.append(c)
		pool = allowed_pool
	# Pestañas por región + buscador por nombre / Nº Pokédex
	team_region_pool_cache = pool
	var filtered_pool: Array = []
	for c in pool:
		var cid = int(c.get("id", -1))
		if team_filter_favorites_only and not GameData.is_pokemon_favorite(cid):
			continue
		if team_filter_region != "ALL" and _get_card_region_key(c) != team_filter_region:
			continue
		if not _card_matches_search(c, team_search_query):
			continue
		filtered_pool.append(c)
	pool = filtered_pool
	_update_team_region_buttons_ui()
	current_sorted_team_pool = get_sorted_cards(pool, team_sort_mode)
	
	if current_sorted_team_pool.is_empty():
		var empty_lbl = Label.new()
		empty_lbl.name = "TeamEmptyFilterLbl"
		if team_filter_favorites_only:
			empty_lbl.text = "⭐ " + GameData.tr_text(
				"No Pokémon match your Favorites filter.\nTap the star (☆) on any Pokémon to add them to your favorites!",
				"No tienes Pokémon que coincidan con el filtro de Favoritos.\n¡Toca la estrella (☆) en cualquier Pokémon para añadirlo a tus favoritos!"
			)
		elif team_filter_region != "ALL" or team_search_query.strip_edges() != "":
			empty_lbl.text = "🔍 No Pokémon match this region / search."
		elif GameData.campaign_submode == "CHAOS":
			empty_lbl.text = "🔒 No tienes Pokémon Legendarios ni Dragones en tu colección.\n¡Consíguelos en sobres o evoluciona tus Pokémon para entrar en Chaos Odyssey!"
		elif GameData.campaign_submode == "CHAMPIONSHIP":
			empty_lbl.text = GameData.tr_text("🔒 No fully evolved Pokémon in your collection.\n(Only final evolution stages allowed, no Legendaries).", "🔒 No tienes Pokémon en su fase final en tu colección.\n(Solo Pokémon en etapa final, no legendarios).")
		elif GameData.campaign_submode in ["LAKE_OF_RAGE", "PSYCHIC_DUEL", "CELESTIAL_FLIGHT", "PRIMAL_CALL"]:
			empty_lbl.text = "🔒 No tienes Pokémon disponibles en tu colección."
		else:
			empty_lbl.text = "🔒 No tienes Pokémon Básicos disponibles en tu colección."
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_lbl.custom_minimum_size = Vector2(0, 120)
		empty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		empty_lbl.add_theme_font_size_override("font_size", 13)
		empty_lbl.add_theme_color_override("font_color", Color(0.65, 0.75, 0.85))
		team_grid_cards.add_child(empty_lbl)
	
	const CARDS_PER_ROW = 4
	var row_hbox: HBoxContainer = null
	
	for i in range(current_sorted_team_pool.size()):
		if i % CARDS_PER_ROW == 0:
			row_hbox = HBoxContainer.new()
			row_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
			row_hbox.add_theme_constant_override("separation", 10)
			row_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			team_grid_cards.add_child(row_hbox)
			
		var card = current_sorted_team_pool[i]
		var cid = int(card["id"])
		var p_num = str(card.get("pokedex_num", "1")).pad_zeros(3)
		var type_key = str(card.get("type", "NORMAL")).to_upper()
		var theme = AssembledCardScript.TYPE_THEMES.get(type_key, AssembledCardScript.TYPE_THEMES["NORMAL"])
		
		var cell_vbox = VBoxContainer.new()
		cell_vbox.custom_minimum_size = Vector2(106, 185)
		cell_vbox.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		cell_vbox.add_theme_constant_override("separation", 2)
		cell_vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
		
		# 1. Miniatura idéntica a Colección con marco temático y sprite
		var thumb_btn = Button.new()
		thumb_btn.custom_minimum_size = Vector2(106, 136)
		thumb_btn.focus_mode = Control.FOCUS_NONE
		thumb_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		
		var tex_file = str(card.get("texture_path", card.get("texture_file", "")))
		var pkmn_tex = GameData.get_pokemon_texture(tex_file)
		thumb_btn.icon = pkmn_tex
		thumb_btn.expand_icon = true
		thumb_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		thumb_btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
		
		# Badge flotante para indicar rol en el equipo (✓ 1º LÍDER, etc.)
		var badge_panel = PanelContainer.new()
		badge_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
		badge_panel.offset_left = 28.0
		badge_panel.offset_right = -28.0
		badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge_panel.visible = false
		
		var badge_lbl = Label.new()
		badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge_lbl.add_theme_font_size_override("font_size", 9)
		badge_panel.add_child(badge_lbl)
		thumb_btn.add_child(badge_panel)
		
		# Botón de Favorito flotante (⭐ / ☆) en la esquina superior izquierda
		var btn_fav = Button.new()
		btn_fav.name = "BtnFav_%d" % cid
		var is_fav = GameData.is_pokemon_favorite(cid)
		btn_fav.text = "⭐" if is_fav else "☆"
		btn_fav.tooltip_text = GameData.tr_text("Toggle Favorite", "Alternar Favorito")
		btn_fav.custom_minimum_size = Vector2(24, 24)
		btn_fav.size = Vector2(24, 24)
		btn_fav.position = Vector2(4, 4)
		btn_fav.focus_mode = Control.FOCUS_NONE
		btn_fav.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn_fav.add_theme_font_size_override("font_size", 11)
		
		var sb_fav_norm = StyleBoxFlat.new()
		sb_fav_norm.bg_color = Color(0.04, 0.07, 0.12, 0.85)
		sb_fav_norm.border_color = Color(0.95, 0.75, 0.2, 0.85) if is_fav else Color(0.4, 0.45, 0.55, 0.6)
		sb_fav_norm.set_border_width_all(1)
		sb_fav_norm.set_corner_radius_all(4)
		btn_fav.add_theme_stylebox_override("normal", sb_fav_norm)
		btn_fav.modulate = Color(1.2, 1.1, 0.3) if is_fav else Color(0.7, 0.7, 0.7)
		
		btn_fav.pressed.connect(func():
			if GameData.is_drag_scrolling():
				return
			var new_state = GameData.toggle_pokemon_favorite(cid)
			GameData.save_profile()
			btn_fav.text = "⭐" if new_state else "☆"
			btn_fav.modulate = Color(1.2, 1.1, 0.3) if new_state else Color(0.7, 0.7, 0.7)
			var sb = StyleBoxFlat.new()
			sb.bg_color = Color(0.04, 0.07, 0.12, 0.85)
			sb.border_color = Color(0.95, 0.75, 0.2, 0.85) if new_state else Color(0.4, 0.45, 0.55, 0.6)
			sb.set_border_width_all(1)
			sb.set_corner_radius_all(4)
			btn_fav.add_theme_stylebox_override("normal", sb)
			_update_team_fav_filter_ui()
			if team_filter_favorites_only:
				build_team_select_cards_grid()
				update_team_select_ui()
		)
		btn_fav.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed:
				get_viewport().set_input_as_handled()
		)
		thumb_btn.add_child(btn_fav)
		
		# Botón de Lupa flotante (🔍) sin texto sobre la carta para inspeccionar stats y moves
		var btn_inspect = Button.new()
		btn_inspect.name = "BtnInspect_%d" % cid
		btn_inspect.text = "🔍"
		btn_inspect.tooltip_text = GameData.tr_text("Inspect Pokémon Stats & Moves", "Inspeccionar Estadísticas y Movimientos")
		btn_inspect.custom_minimum_size = Vector2(24, 24)
		btn_inspect.size = Vector2(24, 24)
		btn_inspect.position = Vector2(78, 4)
		btn_inspect.focus_mode = Control.FOCUS_NONE
		btn_inspect.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn_inspect.add_theme_font_size_override("font_size", 11)
		
		var sb_insp_norm = StyleBoxFlat.new()
		sb_insp_norm.bg_color = Color(0.04, 0.07, 0.12, 0.85)
		sb_insp_norm.border_color = Color(0.35, 0.60, 0.85, 0.75)
		sb_insp_norm.set_border_width_all(1)
		sb_insp_norm.set_corner_radius_all(4)
		
		var sb_insp_hov = StyleBoxFlat.new()
		sb_insp_hov.bg_color = Color(0.12, 0.28, 0.50, 0.95)
		sb_insp_hov.border_color = Color(0.60, 0.88, 1.0, 1.0)
		sb_insp_hov.set_border_width_all(1)
		sb_insp_hov.set_corner_radius_all(4)
		
		btn_inspect.add_theme_stylebox_override("normal", sb_insp_norm)
		btn_inspect.add_theme_stylebox_override("hover", sb_insp_hov)
		btn_inspect.add_theme_stylebox_override("pressed", sb_insp_hov)
		
		btn_inspect.pressed.connect(func():
			if GameData.is_drag_scrolling():
				return
			open_card_detail_from_team_select(cid)
		)
		btn_inspect.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed:
				get_viewport().set_input_as_handled()
		)
		thumb_btn.add_child(btn_inspect)
		
		thumb_btn.pressed.connect(func():
			if GameData.is_drag_scrolling():
				return
			toggle_pokemon_selection(cid)
		)
		cell_vbox.add_child(thumb_btn)
		
		# 2. Nombre y Nº Pokédex
		var name_lbl = Label.new()
		name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_lbl.add_theme_font_size_override("font_size", 10)
		name_lbl.text = "#%s %s" % [p_num, card.get("short_name", "PKMN")]
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cell_vbox.add_child(name_lbl)
		
		# 3. Estadísticas base (HP / ATK / DEF / SPD)
		var stats_lbl = Label.new()
		stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stats_lbl.add_theme_font_size_override("font_size", 8)
		var t_val = str(card.get("tier", "C")).strip_edges().to_upper()
		if t_val == "": t_val = "C"
		stats_lbl.text = "❤️%d ⚔️%d 🛡️%d 👟%d" % [int(card.get("hp", 10)), int(card.get("attack", 10)), int(card.get("defense", 10)), int(card.get("speed", 1))]
		stats_lbl.add_theme_color_override("font_color", Color(0.75, 0.85, 0.95))
		cell_vbox.add_child(stats_lbl)
		
		# 4. Indicador de Evolución para Torneo según cartas disponibles en tu colección
		if team_select_mode == "CAMPAIGN":
			cell_vbox.custom_minimum_size = Vector2(106, 208)
			var evo_info = GameData.get_pokemon_evolution_chain_status(cid)
			var evo_color = Color(evo_info.get("color_hex", "#78909C"))
			
			# Mini-badge en la esquina inferior de la tarjeta
			var thumb_evo_badge = PanelContainer.new()
			thumb_evo_badge.mouse_filter = Control.MOUSE_FILTER_PASS
			thumb_evo_badge.tooltip_text = evo_info.get("tooltip", "")
			thumb_evo_badge.position = Vector2(76, 110)
			thumb_evo_badge.custom_minimum_size = Vector2(24, 20)
			
			var thumb_sb = StyleBoxFlat.new()
			thumb_sb.set_corner_radius_all(4)
			thumb_sb.bg_color = Color(0, 0, 0, 0.82)
			thumb_sb.border_color = evo_color
			thumb_sb.set_border_width_all(1)
			thumb_evo_badge.add_theme_stylebox_override("panel", thumb_sb)
			
			var thumb_icon_lbl = Label.new()
			thumb_icon_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			thumb_icon_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			thumb_icon_lbl.add_theme_font_size_override("font_size", 10)
			thumb_icon_lbl.add_theme_color_override("font_color", evo_color)
			thumb_icon_lbl.text = evo_info.get("icon", "—")
			thumb_evo_badge.add_child(thumb_icon_lbl)
			thumb_btn.add_child(thumb_evo_badge)
			
			# Panel de texto descriptivo bajo las estadísticas
			var evo_panel = PanelContainer.new()
			evo_panel.mouse_filter = Control.MOUSE_FILTER_PASS
			evo_panel.tooltip_text = evo_info.get("tooltip", "")
			
			var evo_sb = StyleBoxFlat.new()
			evo_sb.set_corner_radius_all(3)
			evo_sb.bg_color = evo_color.darkened(0.85)
			evo_sb.border_color = evo_color.darkened(0.4)
			evo_sb.set_border_width_all(1)
			evo_sb.content_margin_top = 1
			evo_sb.content_margin_bottom = 1
			evo_panel.add_theme_stylebox_override("panel", evo_sb)
			
			var evo_lbl = Label.new()
			evo_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			evo_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			evo_lbl.add_theme_font_size_override("font_size", 9)
			evo_lbl.add_theme_color_override("font_color", evo_color)
			evo_lbl.text = evo_info.get("text_badge", "")
			evo_panel.add_child(evo_lbl)
			
			cell_vbox.add_child(evo_panel)
		
		row_hbox.add_child(cell_vbox)
		
		card_buttons_map[cid] = thumb_btn
		team_card_views_map[cid] = {
			"card": card,
			"btn": thumb_btn,
			"theme": theme,
			"badge_panel": badge_panel,
			"badge_lbl": badge_lbl,
			"name_lbl": name_lbl,
			"stats_lbl": stats_lbl
		}

# --- PESTAÑAS POR REGIÓN + BUSCADOR (compartido por Selección de Equipo y PokéDex) ---
func _get_card_region_key(card: Dictionary) -> String:
	var r = str(card.get("region", "Kanto")).strip_edges().to_upper()
	return "KANTO" if r == "" else r

func _card_matches_search(card: Dictionary, query: String) -> bool:
	var q = query.strip_edges().to_lower().trim_prefix("#").strip_edges()
	if q == "":
		return true
	if q.is_valid_int():
		var dex = int(card.get("pokedex_num", -1))
		if dex == int(q):
			return true
		return str(dex).pad_zeros(3).begins_with(q)
	var n1 = str(card.get("name", "")).to_lower()
	var n2 = str(card.get("short_name", "")).to_lower()
	return n1.contains(q) or n2.contains(q)

func _make_search_line_edit(node_name: String, placeholder: String) -> LineEdit:
	var le = LineEdit.new()
	le.name = node_name
	le.placeholder_text = placeholder
	le.clear_button_enabled = true
	le.custom_minimum_size = Vector2(0, 32)
	le.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	le.add_theme_font_size_override("font_size", 13)
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.11, 0.16, 0.95)
	sb.border_color = Color(0.24, 0.36, 0.48, 0.85)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 10
	sb.content_margin_right = 6
	var sb_focus = sb.duplicate()
	sb_focus.border_color = Color(0.45, 0.75, 1.0, 1.0)
	le.add_theme_stylebox_override("normal", sb)
	le.add_theme_stylebox_override("focus", sb_focus)
	return le

func _setup_team_select_filters() -> void:
	if team_filters_box != null:
		return
	var box = team_select_modal.get_node_or_null("Box")
	var sort_bar = team_select_modal.get_node_or_null("Box/SortBar")
	if box == null or sort_bar == null:
		return
	team_filters_box = VBoxContainer.new()
	team_filters_box.name = "TeamFiltersBox"
	team_filters_box.add_theme_constant_override("separation", 4)
	team_filters_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var reg_row = HBoxContainer.new()
	reg_row.name = "TeamRegionTabsRow"
	reg_row.add_theme_constant_override("separation", 4)
	reg_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	team_region_buttons.clear()
	for rid in REGION_TAB_IDS:
		var b = Button.new()
		b.name = "BtnTeamRegion_" + rid
		b.text = REGION_TAB_LABELS[rid]
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 30)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 11)
		var r_id = rid
		b.pressed.connect(func(): _on_team_region_pressed(r_id))
		reg_row.add_child(b)
		team_region_buttons[rid] = b
	team_filters_box.add_child(reg_row)
	
	var search_fav_row = HBoxContainer.new()
	search_fav_row.name = "SearchFavRow"
	search_fav_row.add_theme_constant_override("separation", 6)
	search_fav_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	team_search_edit = _make_search_line_edit("TeamSearchEdit", "🔍 Search by name or Pokédex #")
	team_search_edit.text_changed.connect(_on_team_search_changed)
	team_search_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search_fav_row.add_child(team_search_edit)

	btn_team_fav_filter = Button.new()
	btn_team_fav_filter.name = "BtnTeamFavFilter"
	btn_team_fav_filter.text = "⭐ Favoritos" if GameData.is_spanish() else "⭐ Favorites"
	btn_team_fav_filter.focus_mode = Control.FOCUS_NONE
	btn_team_fav_filter.custom_minimum_size = Vector2(115, 34)
	btn_team_fav_filter.add_theme_font_size_override("font_size", 11)
	btn_team_fav_filter.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_retro_button_style(btn_team_fav_filter, Color(0.35, 0.35, 0.35), Color(0.60, 0.60, 0.60), false)
	btn_team_fav_filter.pressed.connect(func():
		team_filter_favorites_only = not team_filter_favorites_only
		_update_team_fav_filter_ui()
		build_team_select_cards_grid()
		update_team_select_ui()
	)
	search_fav_row.add_child(btn_team_fav_filter)
	team_filters_box.add_child(search_fav_row)
	
	box.add_child(team_filters_box)
	box.move_child(team_filters_box, sort_bar.get_index() + 1)
	_update_team_region_buttons_ui()

func _update_team_fav_filter_ui() -> void:
	if not btn_team_fav_filter:
		return
	var fav_count = 0
	for c in team_region_pool_cache:
		var cid = int(c.get("id", -1))
		if GameData.is_pokemon_favorite(cid):
			fav_count += 1
	var base_label = "Favoritos" if GameData.is_spanish() else "Favorites"
	btn_team_fav_filter.text = "⭐ %s (%d)" % [base_label, fav_count]
	if team_filter_favorites_only:
		_apply_retro_button_style(btn_team_fav_filter, Color(0.85, 0.65, 0.10), Color(1.0, 0.95, 0.45), true)
		btn_team_fav_filter.modulate = Color(1.3, 1.25, 0.5)
	else:
		_apply_retro_button_style(btn_team_fav_filter, Color(0.35, 0.35, 0.35), Color(0.60, 0.60, 0.60), false)
		btn_team_fav_filter.modulate = Color(0.85, 0.85, 0.85)

func _on_team_region_pressed(reg_id: String) -> void:
	team_filter_region = reg_id
	build_team_select_cards_grid()
	update_team_select_ui()

func _on_team_search_changed(new_text: String) -> void:
	team_search_query = new_text
	build_team_select_cards_grid()
	update_team_select_ui()

func _update_team_region_buttons_ui() -> void:
	_update_team_fav_filter_ui()
	if team_region_buttons.is_empty():
		return
	var counts = {"KANTO": 0, "JOHTO": 0, "HOENN": 0, "SINNOH": 0, "ALL": team_region_pool_cache.size()}
	for c in team_region_pool_cache:
		var rk = _get_card_region_key(c)
		if counts.has(rk):
			counts[rk] += 1
	for rk in team_region_buttons:
		var b: Button = team_region_buttons[rk]
		b.text = "%s (%d)" % [REGION_TAB_LABELS.get(rk, rk), counts.get(rk, 0)]
		b.disabled = (rk != "ALL" and counts.get(rk, 0) == 0 and rk != team_filter_region)
		b.modulate = Color(1.3, 1.25, 0.45) if rk == team_filter_region else Color(0.85, 0.85, 0.85)

# --- LÓGICA DE SELECCIÓN DE EQUIPO (MÍNIMO 1, MÁXIMO 3 POKÉMON) ---
func toggle_pokemon_selection(pkmn_id: int) -> void:
	if team_select_mode == "CAMPAIGN":
		var cat_entry = GameData.pokemon_catalog.get(pkmn_id)
		if cat_entry:
			if not GameData.is_pokemon_unlocked(pkmn_id):
				return
			if pkmn_id in [GameData.CRYSTAL_ONIX_ID, GameData.RED_GYARADOS_BOSS_ID]:
				return
			var st = str(cat_entry.get("stage", "Basic")).strip_edges().to_lower()
			var r = str(cat_entry.get("rarity", "Common")).strip_edges().to_lower()
			var is_legendary = (r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]) or (st == "legendary")
			var ev_from = str(cat_entry.get("evolves_from", "")).strip_edges()
			if GameData.campaign_submode == "CHAOS":
				if not GameData.is_valid_chaos_pokemon(pkmn_id):
					return
			elif GameData.campaign_submode == "CHAMPIONSHIP":
				var ev_to = str(cat_entry.get("evolves_to", "")).strip_edges()
				if is_legendary or ev_to != "":
					return
			elif GameData.campaign_submode in ["LAKE_OF_RAGE", "PSYCHIC_DUEL", "CELESTIAL_FLIGHT", "PRIMAL_CALL"]:
				# All Pokémon unlocked in collection are allowed, boss cards excluded
				pass
			else:
				if st != "basic" or is_legendary:
					return
	elif team_select_mode == "ONLINE_COOP":
		if not GameData.is_pokemon_unlocked(pkmn_id):
			return
		if pkmn_id in [GameData.CRYSTAL_ONIX_ID, GameData.RED_GYARADOS_CARD_ID, GameData.RED_GYARADOS_BOSS_ID]:
			return
		if not GameData.is_valid_tournament_rival_id(pkmn_id, true):
			return
		var cat_c = GameData.pokemon_catalog.get(pkmn_id, {})
		if str(cat_c.get("stage", "Basic")).strip_edges().to_lower() != "basic":
			return
	var is_player = (team_select_mode in ["CAMPAIGN", "ONLINE_TOURNEY", "ONLINE_COOP"] or current_team_tab == "PLAYER")
	var team = selected_player_ids if is_player else selected_enemy_ids
	var max_team_size = 3
	var idx = team.find(pkmn_id)
	if idx != -1:
		team.remove_at(idx)
		if is_player and idx < selected_player_held_items.size():
			selected_player_held_items.remove_at(idx)
			selected_player_held_items.append("")
	else:
		if team.size() < max_team_size:
			team.append(pkmn_id)
			
	update_team_select_ui()

func get_card_short_name(id: int) -> String:
	if GameData.pokemon_catalog.has(id):
		return GameData.pokemon_catalog[id].get("name", "PKMN")
	return "PKMN"

func update_team_select_ui() -> void:
	if team_select_mode == "CAMPAIGN":
		var clean_ids: Array[int] = []
		for pid in selected_player_ids:
			var cid = int(pid)
			if not GameData.is_pokemon_unlocked(cid) or cid in GameData.ALL_BOSS_IDS or cid == GameData.CRYSTAL_ONIX_ID:
				continue
			var cat = GameData.pokemon_catalog.get(cid)
			if not cat:
				continue
			var r = str(cat.get("rarity", "Common")).strip_edges().to_lower()
			var st = str(cat.get("stage", "Basic")).strip_edges().to_lower()
			var ev_from = str(cat.get("evolves_from", "")).strip_edges()
			var is_leg = (r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]) or (st == "legendary")
			if GameData.campaign_submode == "CHAOS":
				if (is_leg and ev_from == "") or GameData.is_line_legendary(cid):
					clean_ids.append(cid)
			elif GameData.campaign_submode in ["LAKE_OF_RAGE", "PSYCHIC_DUEL", "CELESTIAL_FLIGHT", "PRIMAL_CALL"]:
				clean_ids.append(cid)
			else:
				if st == "basic" and not is_leg:
					clean_ids.append(cid)
		if clean_ids.size() != selected_player_ids.size():
			selected_player_ids = clean_ids

	var is_player = (team_select_mode in ["CAMPAIGN", "ONLINE_TOURNEY", "ONLINE_COOP"] or current_team_tab == "PLAYER")
	var active_team = selected_player_ids if is_player else selected_enemy_ids
	
	if team_select_mode == "ONLINE_COOP":
		if qb_mode_row:
			qb_mode_row.visible = false
		team_select_title.text = GameData.tr_text("🤝 CO-OP 2v2 TEAM (3 PKMN)", "🤝 EQUIPO CO-OP 2v2 (3 PKMN)")
		team_select_subtitle.text = GameData.tr_text(
			"Choose 3 BASIC Pokémon (Legendaries banned). You & your partner each command 1 active Pokémon on field (4 active total)! Max 3 bag items.",
			"Elige 3 Pokémon BÁSICOS (sin Legendarios). Tú y tu compañero usan 1 Pokémon activo cada uno en campo (¡4 activos a la vez!). Mochila máx. 3."
		)
		btn_tab_player.text = GameData.tr_text("🤝 Your Team (%d/3)", "🤝 Tu Equipo (%d/3)") % selected_player_ids.size()
		btn_tab_enemy.visible = false
		btn_random_enemy.visible = false
	elif team_select_mode == "ONLINE_TOURNEY":
		if qb_mode_row:
			qb_mode_row.visible = false
		var val_res = GameData.validate_online_tourney_team(selected_player_ids)
		var c1 = "✅" if bool(val_res["has_high_basic"]) else "❌"
		var c2 = "✅" if bool(val_res["has_mid_evo"]) else "❌"
		var c3 = "✅" if bool(val_res["has_high_ace"]) else "❌"
		team_select_title.text = GameData.tr_text("🏆 ONLINE TOURNEY TEAM", "🏆 EQUIPO TORNEO ONLINE")
		team_select_subtitle.text = GameData.tr_text(
			"%s 1. High-Stat Basic (Tier A)  |  %s 2. Mid-Tier 2–3 Phase Basic\n%s 3. Legendary or High-Tier (S/S+) 3-Phase Basic (Unevolved!)",
			"%s 1. Básico Stats Altos (Tier A)  |  %s 2. Básico 2–3 Fases Tier Medio\n%s 3. Legendario o Básico 3 Fases Tier Alto (S/S+, ¡sin evolucionar!)"
		) % [c1, c2, c3]
		btn_tab_player.text = GameData.tr_text("🏆 Tourney Team (%d/3)", "🏆 Equipo Torneo (%d/3)") % selected_player_ids.size()
		btn_tab_enemy.visible = false
		btn_random_enemy.visible = false
	elif team_select_mode == "ONLINE_LOBBY":
		if qb_mode_row:
			qb_mode_row.visible = false
		team_select_title.text = "🌐 ONLINE TEAM SELECTION"
		team_select_subtitle.text = "Select 1 to 3 Pokémon from your collection for Online Battle"
		btn_tab_player.text = "🌐 Your Team (%d/3)" % selected_player_ids.size()
		btn_tab_enemy.visible = false
		btn_random_enemy.visible = false
	elif team_select_mode == "CAMPAIGN":
		if qb_mode_row:
			qb_mode_row.visible = false
		if GameData.campaign_submode == "ADVENTURE":
			team_select_title.text = "🗺️ ADVENTURE TEAM"
			var ep_roman = {
				1: "I", 2: "II", 3: "III", 4: "IV", 5: "V", 6: "VI", 7: "VII",
				101: "Johto I", 102: "Johto II", 103: "Johto III", 104: "Johto IV",
				105: "Johto V", 106: "Johto VI", 107: "Johto VII", 108: "Johto VIII",
				201: "Hoenn I", 202: "Hoenn II", 203: "Hoenn III", 204: "Hoenn IV",
				205: "Hoenn V", 206: "Hoenn VI", 207: "Hoenn VII", 208: "Hoenn VIII",
			301: "Sinnoh I", 302: "Sinnoh II", 303: "Sinnoh III", 304: "Sinnoh IV",
			305: "Sinnoh V", 306: "Sinnoh VI", 307: "Sinnoh VII", 308: "Sinnoh VIII"
			}.get(GameData.adventure_current_episode, str(GameData.adventure_current_episode))
			team_select_subtitle.text = "Choose 1 to 3 BASIC Pokémon for Episode %s (Legendaries banned).\n⏫ icons show evolutions ready in your collection!" % ep_roman
		elif GameData.campaign_submode == "CHAOS":
			team_select_title.text = "🌌 CHAOS ODYSSEY TEAM"
			team_select_subtitle.text = GameData.tr_text("Choose 1 to 3 Legendary or Stage 2 Dragon Pokémon for the Chaos Gauntlet!\n(Requires owning all preevolutions for dragons).", "¡Elige 1 a 3 Pokémon Legendarios o Dragones Fase 2 para el Desafío Caos!\n(Requiere tener todas las anteevoluciones de los dragones).")
		else:
			team_select_title.text = "🏟️ POKÉMON STADIUM TEAM"
			team_select_subtitle.text = "Choose 1 to 3 BASIC Pokémon for Pokémon Stadium (Legendaries banned).\n⏫ icons show evolutions ready in your collection!"
		btn_tab_player.text = "👤 Your Team (%d/3)" % selected_player_ids.size()
		btn_tab_enemy.text = "🤖 Rival AI (%d/3)" % selected_enemy_ids.size()
	else:
		if qb_mode_row:
			qb_mode_row.visible = true
			_update_qb_mode_buttons_style()
		team_select_title.text = "⚔️ TEAM SELECTION"
		if GameData.is_pvp_mode:
			btn_tab_enemy.visible = true
			btn_random_enemy.visible = true
			team_select_subtitle.text = "👥 Pass & Play: Choose from your unlocked Pokémon for Player 1 and Player 2"
			btn_tab_player.text = "🔴 Player 1 (%d/3)" % selected_player_ids.size()
			btn_tab_enemy.text = "🔵 Player 2 (%d/3)" % selected_enemy_ids.size()
			btn_start_battle.text = "⚔️ START BATTLE"
		else:
			btn_tab_enemy.visible = true
			btn_random_enemy.visible = true
			team_select_subtitle.text = "Configure your team and Rival AI from your unlocked Pokémon (1 to 3 each)"
			btn_tab_player.text = "👤 Your Team (%d/3)" % selected_player_ids.size()
			btn_tab_enemy.text = "🤖 Rival AI (%d/3)" % selected_enemy_ids.size()
			btn_start_battle.text = "⚔️ START BATTLE"
	
	btn_tab_player.modulate = Color(0.4, 1.0, 0.5) if selected_player_ids.size() >= 1 else Color(1.0, 1.0, 1.0)
	btn_tab_enemy.modulate = Color(0.3, 0.8, 1.0) if (GameData.is_pvp_mode and selected_enemy_ids.size() >= 1) else (Color(1.0, 0.65, 0.3) if selected_enemy_ids.size() >= 1 else Color(1.0, 1.0, 1.0))
	
	# Slots (Alta visibilidad + Textura de Pokébola + Tocar sprite para remover)
	var is_es = GameData.is_spanish()
	var slot_color = Color("#4ADE80") if is_player else (Color("#38BDF8") if GameData.is_pvp_mode else Color("#FB923C"))
	var leader_accent = Color("#FFD54F") if is_player else (Color("#38BDF8") if GameData.is_pvp_mode else Color("#FFA726"))
	var bench_accent = Color("#38BDF8") if is_player else (Color("#818CF8") if GameData.is_pvp_mode else Color("#F97316"))
	var s_titles = [
		"👑 1° LÍDER" if is_es else "👑 1st LEADER",
		"🔄 2° BANCA" if is_es else "🔄 2nd BENCH",
		"🔄 3° BANCA" if is_es else "🔄 3rd BENCH"
	]
	if team_select_mode != "CAMPAIGN" and team_select_mode != "ONLINE_LOBBY" and team_select_mode != "ONLINE_TOURNEY" and team_select_mode != "ONLINE_COOP":
		var tag = ("P1" if is_player else "P2") if GameData.is_pvp_mode else (("TÚ" if is_es else "YOU") if is_player else ("IA" if is_es else "AI"))
		s_titles = [
			("👑 LÍDER (%s)" if is_es else "👑 LEADER (%s)") % tag,
			("🔄 BANCA 1 (%s)" if is_es else "🔄 BENCH 1 (%s)") % tag,
			("🔄 BANCA 2 (%s)" if is_es else "🔄 BENCH 2 (%s)") % tag
		]

	if team_slot_views.size() == 3:
		for i in range(3):
			var sv: Dictionary = team_slot_views[i]
			var spanel: PanelContainer = sv["panel"]
			spanel.visible = true
			var rpill: PanelContainer = sv["role_pill"]
			var rlbl: Label = sv["role_lbl"]
			var sbtn: Button = sv["sprite_btn"]
			var pb_bg: TextureRect = sv["pb_bg"]
			var pk_spr: TextureRect = sv["pk_sprite"]
			var rm_badge: PanelContainer = sv["rm_badge"]
			var nlbl: Label = sv["name_lbl"]
			var is_leader_slot = (i == 0)
			var accent = leader_accent if is_leader_slot else bench_accent
			var has_pkmn = (active_team.size() > i)

			rlbl.text = s_titles[i]
			var pill_sb = StyleBoxFlat.new()
			pill_sb.set_corner_radius_all(5)
			pill_sb.content_margin_left = 4
			pill_sb.content_margin_right = 4
			pill_sb.content_margin_top = 2
			pill_sb.content_margin_bottom = 2
			if has_pkmn:
				pill_sb.bg_color = Color(accent.r * 0.28, accent.g * 0.28, accent.b * 0.28, 0.96)
				pill_sb.border_color = accent
				pill_sb.set_border_width_all(1)
				rlbl.add_theme_color_override("font_color", Color.WHITE)
			else:
				pill_sb.bg_color = Color(accent.r * 0.14, accent.g * 0.14, accent.b * 0.14, 0.85)
				pill_sb.border_color = Color(accent.r, accent.g, accent.b, 0.55)
				pill_sb.set_border_width_all(1)
				rlbl.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0, 0.95))
			rpill.add_theme_stylebox_override("panel", pill_sb)

			var card_sb = StyleBoxFlat.new()
			card_sb.set_corner_radius_all(8)
			card_sb.content_margin_left = 6
			card_sb.content_margin_right = 6
			card_sb.content_margin_top = 6
			card_sb.content_margin_bottom = 6
			if has_pkmn:
				card_sb.bg_color = Color(0.09, 0.14, 0.22, 0.98) if not is_leader_slot else Color(0.14, 0.15, 0.11, 0.98)
				card_sb.border_color = accent
				card_sb.set_border_width_all(3 if is_leader_slot else 2)
			else:
				card_sb.bg_color = Color(0.07, 0.10, 0.16, 0.94)
				card_sb.border_color = Color(accent.r, accent.g, accent.b, 0.55 if is_leader_slot else 0.42)
				card_sb.set_border_width_all(2)
			spanel.add_theme_stylebox_override("panel", card_sb)

			if has_pkmn:
				var pid = int(active_team[i])
				var cat = GameData.pokemon_catalog.get(pid, {})
				var tex_path = str(cat.get("texture_path", cat.get("texture_file", "")))
				var p_tex = GameData.get_pokemon_texture(tex_path)
				pk_spr.texture = p_tex
				pk_spr.visible = (p_tex != null)
				pb_bg.texture = sv["pb_active_tex"]
				pb_bg.modulate = Color(1.0, 1.0, 1.0, 0.48)
				rm_badge.visible = true
				sbtn.disabled = false
				sbtn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				sbtn.tooltip_text = GameData.tr_text("Tap to remove from team", "Toca para quitar del equipo")
				var sb_occ: StyleBoxFlat = sv["sb_sprite_normal"].duplicate()
				sb_occ.border_color = accent
				sb_occ.bg_color = Color(0.08, 0.12, 0.20, 0.96)
				sbtn.add_theme_stylebox_override("normal", sb_occ)
				nlbl.text = get_card_short_name(pid)
				nlbl.modulate = slot_color
			else:
				pk_spr.texture = null
				pk_spr.visible = false
				pb_bg.texture = sv["pb_empty_tex"]
				pb_bg.modulate = Color(0.80, 0.88, 1.0, 0.45)
				rm_badge.visible = false
				sbtn.disabled = true
				sbtn.mouse_default_cursor_shape = Control.CURSOR_ARROW
				sbtn.tooltip_text = ""
				nlbl.text = "[Vacío]" if is_es else "[Empty]"
				nlbl.modulate = Color(0.68, 0.76, 0.86)
	else:
		var fallback_lbls = [slot1_lbl, slot2_lbl, slot3_lbl]
		for i in range(3):
			if active_team.size() > i:
				fallback_lbls[i].text = "%s:\n%s" % [s_titles[i], get_card_short_name(active_team[i])]
				fallback_lbls[i].modulate = slot_color
			else:
				fallback_lbls[i].text = "%s:\n%s" % [s_titles[i], "[Vacío]" if is_es else "[Empty]"]
				fallback_lbls[i].modulate = Color(0.7, 0.7, 0.7)
		
	# Actualizar botones de Held Items en Slots
	while selected_player_held_items.size() < 3:
		selected_player_held_items.append("")
	for i in range(slot_item_btns.size()):
		var s_btn = slot_item_btns[i]
		if is_player and active_team.size() > i and team_select_mode != "ONLINE_TOURNEY" and team_select_mode != "ONLINE_COOP":
			s_btn.visible = true
			var cur_held = selected_player_held_items[i] if i < selected_player_held_items.size() else ""
			if cur_held != "":
				s_btn.text = "🎒 %s" % GameData.get_item_display_name(cur_held)
				_apply_retro_button_style(s_btn, Color(0.70, 0.50, 0.15), Color(1.0, 0.85, 0.30), false)
			else:
				s_btn.text = GameData.tr_text("🎒 + Item", "🎒 + Objeto")
				_apply_retro_button_style(s_btn, Color(0.20, 0.25, 0.32), Color(0.40, 0.50, 0.65), false)
		else:
			s_btn.visible = false
		
	# Actualizar tarjetas de la cuadrícula
	for cid in team_card_views_map.keys():
		var view = team_card_views_map[cid]
		var btn: Button = view["btn"]
		var theme = view["theme"]
		var badge_panel: PanelContainer = view["badge_panel"]
		var badge_lbl: Label = view["badge_lbl"]
		var name_lbl: Label = view["name_lbl"]
		
		var idx = active_team.find(cid)
		if idx != -1:
			var role_name = "1st LEADER" if idx == 0 else ("%d%s BENCH" % [idx + 1, "nd" if idx == 1 else "rd"])
			badge_panel.visible = true
			badge_lbl.text = "✓ %s" % role_name
			
			var badge_sb = StyleBoxFlat.new()
			badge_sb.set_corner_radius_all(4)
			if is_player:
				badge_sb.bg_color = Color(0.12, 0.65, 0.32, 0.95)
			elif GameData.is_pvp_mode:
				badge_sb.bg_color = Color(0.12, 0.45, 0.85, 0.95)
			else:
				badge_sb.bg_color = Color(0.85, 0.45, 0.1, 0.95)
			badge_panel.add_theme_stylebox_override("panel", badge_sb)
			
			# Resaltado del botón con borde brillante
			var sb_selected = StyleBoxFlat.new()
			sb_selected.bg_color = theme["bg"]
			var border_c = Color(0.2, 1.0, 0.4) if is_player else (Color(0.3, 0.8, 1.0) if GameData.is_pvp_mode else Color(1.0, 0.7, 0.2))
			sb_selected.border_color = border_c
			sb_selected.set_border_width_all(4)
			sb_selected.set_corner_radius_all(6)
			btn.add_theme_stylebox_override("normal", sb_selected)
			btn.add_theme_stylebox_override("hover", sb_selected)
			btn.add_theme_stylebox_override("pressed", sb_selected)
			
			name_lbl.add_theme_color_override("font_color", border_c)
		else:
			badge_panel.visible = false
			
			var sb_normal = StyleBoxFlat.new()
			sb_normal.bg_color = theme["bg"]
			sb_normal.border_color = theme["border"]
			sb_normal.set_border_width_all(2)
			sb_normal.set_corner_radius_all(6)
			
			var sb_hover = StyleBoxFlat.new()
			sb_hover.bg_color = theme["bg"].lightened(0.18)
			sb_hover.border_color = theme["border"].lightened(0.25)
			sb_hover.set_border_width_all(3)
			sb_hover.set_corner_radius_all(6)
			
			btn.add_theme_stylebox_override("normal", sb_normal)
			btn.add_theme_stylebox_override("hover", sb_hover)
			btn.add_theme_stylebox_override("pressed", sb_hover)
			
			name_lbl.add_theme_color_override("font_color", Color("#e2e8f0"))
			
	if team_select_mode == "ONLINE_COOP":
		var val_c = GameData.validate_coop_team(selected_player_ids)
		var is_ok_c = bool(val_c["ok"])
		btn_start_battle.disabled = not is_ok_c
		if is_ok_c:
			btn_start_battle.text = GameData.tr_text("🤝 CONFIRM CO-OP TEAM (3/3)!", "🤝 ¡CONFIRMAR EQUIPO CO-OP (3/3)!")
		else:
			btn_start_battle.text = "❌ " + str(val_c.get("reason", ""))
	elif team_select_mode == "ONLINE_TOURNEY":
		var val_t = GameData.validate_online_tourney_team(selected_player_ids)
		var is_ok = bool(val_t["valid"])
		btn_start_battle.disabled = not is_ok
		if is_ok:
			btn_start_battle.text = GameData.tr_text("🏆 REGISTER VALID TEAM FOR TOURNEY!", "🏆 ¡REGISTRAR EQUIPO AL TORNEO!")
		else:
			var errs: Array = val_t["errors"]
			btn_start_battle.text = "❌ " + (str(errs[0]) if not errs.is_empty() else GameData.tr_text("Invalid Tourney Team", "Equipo no permitido"))
	elif team_select_mode == "ONLINE_LOBBY":
		var p_count = selected_player_ids.size()
		var ready = (p_count >= 1 and p_count <= 3)
		btn_start_battle.disabled = not ready
		if ready:
			btn_start_battle.text = "✅ CONFIRM TEAM IN LOBBY (%d PKMN)" % p_count
		else:
			btn_start_battle.text = "Choose 1 to 3 Basic Pokémon"
	elif team_select_mode == "CAMPAIGN":
		var p_count = selected_player_ids.size()
		btn_start_battle.disabled = (p_count < 1)
		var mode_label = "LAKE OF RAGE" if GameData.campaign_submode == "LAKE_OF_RAGE" else ("ADVENTURE" if GameData.campaign_submode == "ADVENTURE" else ("CHAOS" if GameData.campaign_submode == "CHAOS" else "TOURNAMENT"))
		if p_count >= 1:
			if GameData.campaign_submode == "LAKE_OF_RAGE":
				btn_start_battle.text = "🌊 BATTLE RED GYARADOS (%d PKMN)!" % p_count
			elif GameData.campaign_submode == "PSYCHIC_DUEL":
				btn_start_battle.text = "🔮 INICIAR DUELO PSÍQUICO (%d PKMN)" % p_count
			elif GameData.campaign_submode == "CELESTIAL_FLIGHT":
				btn_start_battle.text = "🪽 INICIAR VUELO CELESTIAL (%d PKMN)" % p_count
			elif GameData.campaign_submode == "PRIMAL_CALL":
				btn_start_battle.text = "🌋 INICIAR LLAMADO PRIMIGENIO (%d PKMN)" % p_count
			else:
				btn_start_battle.text = "✅ CONFIRM %s TEAM (%d PKMN)" % [mode_label, p_count]
		else:
			if GameData.campaign_submode == "LAKE_OF_RAGE":
				btn_start_battle.text = "Choose 1 to 3 Pokémon for Boss Fight"
			elif GameData.campaign_submode == "PSYCHIC_DUEL":
				btn_start_battle.text = "Elige de 1 a 3 Pokémon para el Duelo"
			elif GameData.campaign_submode == "CELESTIAL_FLIGHT":
				btn_start_battle.text = "Elige de 1 a 3 Pokémon para el Vuelo Celestial"
			elif GameData.campaign_submode == "PRIMAL_CALL":
				btn_start_battle.text = "Elige de 1 a 3 Pokémon para el Llamado Primigenio"
			elif GameData.campaign_submode == "CHAOS":
				btn_start_battle.text = "Choose 1 to 3 Legendary / Dragon Pokémon"
			else:
				btn_start_battle.text = "Choose 1 to 3 BASIC Pokémon for %s" % mode_label.capitalize()
	else:
		var p_count = selected_player_ids.size()
		var e_count = selected_enemy_ids.size()
		var ready = (p_count >= 1 and p_count <= 3 and e_count >= 1 and e_count <= 3)
		btn_start_battle.disabled = not ready
		if ready:
			if GameData.is_pvp_mode:
				btn_start_battle.text = "⚔️ START 2-PLAYER BATTLE (%d vs %d)!" % [p_count, e_count]
			else:
				btn_start_battle.text = "⚔️ START BATTLE vs AI (%d vs %d)!" % [p_count, e_count]
		elif p_count < 1:
			btn_start_battle.text = "Choose at least 1 for %s" % ("Player 1" if GameData.is_pvp_mode else "Your Team")
		else:
			btn_start_battle.text = "Choose at least 1 for %s" % ("Player 2" if GameData.is_pvp_mode else "Rival AI")

func _on_start_battle_pressed() -> void:
	if team_select_mode == "ONLINE_COOP":
		var val_c = GameData.validate_coop_team(selected_player_ids)
		if not bool(val_c["ok"]):
			return
		GameData.init_coop_my_team(selected_player_ids)
		team_select_modal.visible = false
		if OnlineManager.is_in_coop:
			OnlineManager.sync_coop_my_camp(GameData.coop_my_team_state, false)
		_open_online_coop_modal()
		return
	elif team_select_mode == "ONLINE_TOURNEY":
		var val_t = GameData.validate_online_tourney_team(selected_player_ids)
		if not bool(val_t["valid"]):
			return
		GameData.init_online_tourney_team_state(selected_player_ids)
		team_select_modal.visible = false
		if OnlineManager.is_in_tourney and str(OnlineManager.tourney_state.get("status", "")) == "TOURNEY_LOBBY":
			OnlineManager.set_tourney_lobby_ready(true, selected_player_ids)
			tourney_view_mode = "QUEUE"
		else:
			tourney_view_mode = "ENTRY"
		_open_online_tourney_modal()
		return
	elif team_select_mode == "ONLINE_LOBBY":
		if selected_player_ids.size() < 1:
			return
		team_select_modal.visible = false
		online_lobby_modal.visible = true
		_update_lobby_teams_ui()
		OnlineManager.update_my_team(selected_player_ids)
		if not OnlineManager.is_host:
			if OnlineManager.is_guest_ready:
				OnlineManager.set_guest_ready(false)
			if btn_guest_ready_toggle and not OnlineManager.is_waiting_rematch_reset and not OnlineManager.room_code.is_empty():
				btn_guest_ready_toggle.disabled = false
				btn_guest_ready_toggle.text = GameData.tr_text("✅ READY FOR BATTLE", "✅ LISTO PARA COMBATIR")
				_apply_retro_button_style(btn_guest_ready_toggle, Color(0.2, 0.7, 0.3), Color(0.3, 0.9, 0.4))
		return
		
	if team_select_mode == "CAMPAIGN":
		if selected_player_ids.is_empty():
			return
		if GameData.campaign_submode == "LAKE_OF_RAGE":
			for pid in selected_player_ids:
				if not GameData.is_pokemon_unlocked(pid) or pid in [GameData.CRYSTAL_ONIX_ID, GameData.RED_GYARADOS_BOSS_ID]:
					return
			GameData.is_campaign_mode = true
			GameData.player_team_ids = selected_player_ids.duplicate()
			GameData.enemy_team_ids = [GameData.RED_GYARADOS_BOSS_ID]
			team_select_modal.visible = false
			if bgm_player and bgm_player.playing:
				bgm_player.stop()
			get_tree().change_scene_to_file("res://scenes/battle.tscn")
			return
		elif GameData.campaign_submode == "PSYCHIC_DUEL":
			for pid in selected_player_ids:
				var cid = int(pid)
				if not GameData.is_pokemon_unlocked(cid) or cid in GameData.ALL_BOSS_IDS or cid == GameData.CRYSTAL_ONIX_ID:
					return
			GameData.is_campaign_mode = true
			GameData.player_team_ids = selected_player_ids.duplicate()
			GameData.player_team_held_items = selected_player_held_items.duplicate()
			GameData.init_psychic_duel_run(selected_player_ids, selected_player_held_items)
			team_select_modal.visible = false
			update_campaign_ui()
			campaign_modal.visible = true
			return
		elif GameData.campaign_submode == "CELESTIAL_FLIGHT":
			for pid in selected_player_ids:
				var cid = int(pid)
				if not GameData.is_pokemon_unlocked(cid) or cid in GameData.ALL_BOSS_IDS or cid == GameData.CRYSTAL_ONIX_ID:
					return
			GameData.is_campaign_mode = true
			GameData.player_team_ids = selected_player_ids.duplicate()
			GameData.player_team_held_items = selected_player_held_items.duplicate()
			GameData.init_celestial_flight_run(selected_player_ids, selected_player_held_items)
			team_select_modal.visible = false
			update_campaign_ui()
			campaign_modal.visible = true
			return
		elif GameData.campaign_submode == "PRIMAL_CALL":
			for pid in selected_player_ids:
				var cid = int(pid)
				if not GameData.is_pokemon_unlocked(cid) or cid in GameData.ALL_BOSS_IDS or cid == GameData.CRYSTAL_ONIX_ID:
					return
			GameData.is_campaign_mode = true
			GameData.player_team_ids = selected_player_ids.duplicate()
			GameData.player_team_held_items = selected_player_held_items.duplicate()
			GameData.init_primal_call_run(selected_player_ids, selected_player_held_items)
			team_select_modal.visible = false
			update_campaign_ui()
			campaign_modal.visible = true
			return
		elif GameData.campaign_submode == "ADVENTURE":
			for pid in selected_player_ids:
				var cid = int(pid)
				if not GameData.is_pokemon_unlocked(cid) or cid in [GameData.CRYSTAL_ONIX_ID, GameData.RED_GYARADOS_BOSS_ID]:
					return
				var cat = GameData.pokemon_catalog.get(cid)
				if not cat:
					return
				var r = str(cat.get("rarity", "Common")).strip_edges().to_lower()
				var st = str(cat.get("stage", "Basic")).strip_edges().to_lower()
				var ev_from = str(cat.get("evolves_from", "")).strip_edges()
				var is_leg = ((r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]) or (st == "legendary")) and ev_from == ""
				var in_current_team = false
				for cur_p in GameData.adventure_player_team_state:
					if int(cur_p.get("id", -1)) == cid:
						in_current_team = true
						break
				if (st != "basic" and not in_current_team) or is_leg:
					return
			GameData.player_team_held_items = selected_player_held_items.duplicate()
			GameData.change_adventure_team(selected_player_ids, selected_player_held_items)
		elif GameData.campaign_submode == "CHAOS":
			for pid in selected_player_ids:
				var cid = int(pid)
				if not GameData.is_valid_chaos_pokemon(cid):
					return
			GameData.player_team_held_items = selected_player_held_items.duplicate()
			GameData.change_chaos_team(selected_player_ids, selected_player_held_items)
		elif GameData.campaign_submode == "CHAMPIONSHIP":
			for pid in selected_player_ids:
				var cid = int(pid)
				if not GameData.is_pokemon_unlocked(cid) or cid in [GameData.CRYSTAL_ONIX_ID, GameData.RED_GYARADOS_BOSS_ID, GameData.RED_GYARADOS_CARD_ID]:
					return
				var cat = GameData.pokemon_catalog.get(cid)
				if not cat:
					return
				var r = str(cat.get("rarity", "Common")).strip_edges().to_lower()
				var st = str(cat.get("stage", "Basic")).strip_edges().to_lower()
				var is_leg = (r in ["legendary", "legendaria", "legendario", "ur", "ultra rare", "boss", "special"]) or (st in ["legendary", "boss", "special"]) or GameData.is_line_legendary(cid)
				var ev_to = str(cat.get("evolves_to", "")).strip_edges()
				if is_leg or ev_to != "":
					return
			GameData.player_team_held_items = selected_player_held_items.duplicate()
			GameData.change_championship_team(selected_player_ids, selected_player_held_items)
		else:
			for pid in selected_player_ids:
				var cid = int(pid)
				if not GameData.is_pokemon_unlocked(cid) or cid in [GameData.CRYSTAL_ONIX_ID, GameData.RED_GYARADOS_BOSS_ID]:
					return
				var cat = GameData.pokemon_catalog.get(cid)
				if not cat:
					return
				var r = str(cat.get("rarity", "Common")).strip_edges().to_lower()
				var st = str(cat.get("stage", "Basic")).strip_edges().to_lower()
				var ev_from = str(cat.get("evolves_from", "")).strip_edges()
				var is_leg = ((r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]) or (st == "legendary")) and ev_from == ""
				var in_current_team = false
				for cur_p in GameData.campaign_player_team_state:
					if int(cur_p.get("id", -1)) == cid:
						in_current_team = true
						break
				if (st != "basic" and not in_current_team) or is_leg:
					return
			GameData.player_team_held_items = selected_player_held_items.duplicate()
			GameData.change_campaign_team(selected_player_ids, selected_player_held_items)
		team_select_modal.visible = false
		update_campaign_ui()
		campaign_modal.visible = true
		return
		
	if selected_player_ids.size() < 1:
		return
		
	if selected_enemy_ids.size() < 1:
		return
		
	GameData.is_campaign_mode = false
	GameData.player_team_ids = selected_player_ids.duplicate()
	GameData.player_team_held_items = selected_player_held_items.duplicate()
	GameData.enemy_team_ids = selected_enemy_ids.duplicate()
	if bgm_player and bgm_player.playing:
		bgm_player.stop()
	get_tree().change_scene_to_file("res://scenes/battle.tscn")

# --- SALA DE COMBATE EN LÍNEA (ONLINE LOBBY) ---
var _is_online_match_launching: bool = false

func _open_online_lobby() -> void:
	if not GameData.tutorial_completed and GameData.tutorial_step == 1:
		_start_tutorial_flow_or_settings()
		return
	_is_online_match_launching = false
	_ensure_default_online_team()
	online_lobby_modal.visible = true
	_show_online_host_tab()

func _open_online_rematch_lobby() -> void:
	_is_online_match_launching = false
	if OnlineManager.room_code.is_empty():
		OnlineManager.reset_session()
		return
	if not GameData.player_team_ids.is_empty():
		selected_player_ids = []
		for pid in GameData.player_team_ids:
			selected_player_ids.append(int(pid))
	_ensure_default_online_team()
	online_lobby_modal.visible = true
	if OnlineManager.is_host:
		btn_tab_create_room.button_pressed = true
		btn_tab_join_room.button_pressed = false
		_style_toggle_btn(btn_tab_create_room, true, Color("#4CAF50"))
		_style_toggle_btn(btn_tab_join_room, false, Color("#2196F3"))
		host_panel.visible = true
		join_panel.visible = false
		room_code_lbl.text = OnlineManager.room_code
		var rival_n = OnlineManager.opponent_name
		if host_rival_info_lbl:
			if not rival_n.is_empty():
				host_rival_info_lbl.text = GameData.tr_text("👤 Connected Rival: %s", "👤 Rival Conectado: %s") % rival_n
			else:
				host_rival_info_lbl.text = GameData.tr_text("👤 Rival: Waiting for opponent...", "👤 Rival: Esperando oponente...")
		if host_rival_ready_badge:
			host_rival_ready_badge.text = GameData.tr_text("🟡 Rival: Preparing for rematch...", "🟡 Rival: Preparando revancha...")
			host_rival_ready_badge.add_theme_color_override("font_color", Color("#FFD54F"))
		if btn_host_start_battle:
			btn_host_start_battle.disabled = true
			btn_host_start_battle.text = GameData.tr_text("⚔️ Waiting for rival to be READY...", "⚔️ Esperando a que el rival esté LISTO...")
			_apply_retro_button_style(btn_host_start_battle, Color(0.3, 0.4, 0.5), Color(0.3, 0.4, 0.5))
		host_status_lbl.text = GameData.tr_text("🔄 Preparing room for rematch...", "🔄 Preparando sala para revancha...")
		host_status_lbl.add_theme_color_override("font_color", Color("#81D4FA"))
		_update_lobby_teams_ui()
		OnlineManager.reset_room_for_rematch(GameData.profile_name, selected_player_ids, func(ok: bool):
			if not is_inside_tree() or not online_lobby_modal.visible:
				return
			if ok:
				if not OnlineManager.opponent_name.is_empty():
					host_status_lbl.text = GameData.tr_text(
						"🔄 Match finished! Edit your team for a rematch or close to leave Online mode.",
						"🔄 ¡Combate terminado! Edita tu equipo para revancha o cierra para salir del modo online."
					)
					host_status_lbl.add_theme_color_override("font_color", Color("#69F0AE"))
			else:
				host_status_lbl.text = GameData.tr_text("❌ Could not reset room. Close to leave.", "❌ No se pudo reiniciar la sala. Cierra para salir.")
				host_status_lbl.add_theme_color_override("font_color", Color("#FF5252"))
		)
	else:
		btn_tab_create_room.button_pressed = false
		btn_tab_join_room.button_pressed = true
		_style_toggle_btn(btn_tab_create_room, false, Color("#4CAF50"))
		_style_toggle_btn(btn_tab_join_room, true, Color("#2196F3"))
		host_panel.visible = false
		join_panel.visible = true
		if join_input_section:
			join_input_section.visible = false
		if guest_lobby_section:
			guest_lobby_section.visible = true
		if guest_room_info_lbl:
			guest_room_info_lbl.text = "🏠 " + (GameData.tr_text("Room %s (Rematch Lobby)", "Sala %s (Sala de Revancha)") % OnlineManager.room_code)
		if guest_rival_info_lbl:
			var h_name = OnlineManager.opponent_name if not OnlineManager.opponent_name.is_empty() else "Host"
			guest_rival_info_lbl.text = "👤 Host: %s" % h_name
		if btn_guest_ready_toggle:
			btn_guest_ready_toggle.disabled = true
			btn_guest_ready_toggle.text = GameData.tr_text("⏳ Waiting for Host to return...", "⏳ Esperando a que vuelva el Host...")
			_apply_retro_button_style(btn_guest_ready_toggle, Color(0.3, 0.4, 0.5), Color(0.3, 0.4, 0.5))
		join_status_lbl.text = GameData.tr_text(
			"🔄 Match finished! Edit your team while waiting for Host, or close to leave.",
			"🔄 ¡Combate terminado! Edita tu equipo mientras vuelve el Host, o cierra para salir."
		)
		join_status_lbl.add_theme_color_override("font_color", Color("#81D4FA"))
		_update_lobby_teams_ui()
		OnlineManager.prepare_guest_for_rematch()

func _on_online_rematch_room_ready() -> void:
	if not is_inside_tree() or OnlineManager.is_host:
		return
	if btn_guest_ready_toggle:
		btn_guest_ready_toggle.disabled = false
		btn_guest_ready_toggle.text = GameData.tr_text("✅ READY FOR BATTLE", "✅ LISTO PARA COMBATIR")
		_apply_retro_button_style(btn_guest_ready_toggle, Color(0.2, 0.7, 0.3), Color(0.3, 0.9, 0.4))
	join_status_lbl.text = GameData.tr_text(
		"🟢 Room ready for rematch! Edit your team or press READY FOR BATTLE.",
		"🟢 ¡Sala lista para revancha! Edita tu equipo o presiona LISTO PARA COMBATIR."
	)
	join_status_lbl.add_theme_color_override("font_color", Color("#69F0AE"))
	_update_lobby_teams_ui()

func _on_online_lobby_guest_disconnected() -> void:
	if not is_inside_tree() or not OnlineManager.is_host:
		return
	if host_rival_info_lbl:
		host_rival_info_lbl.text = GameData.tr_text("👤 Rival: Waiting for opponent...", "👤 Rival: Esperando oponente...")
	if host_rival_team_container:
		_render_pokemon_team_badges(host_rival_team_container, [])
	if host_rival_ready_badge:
		host_rival_ready_badge.text = GameData.tr_text("🔴 Rival left the room", "🔴 El rival salió de la sala")
		host_rival_ready_badge.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45))
	if btn_host_start_battle:
		btn_host_start_battle.disabled = true
		btn_host_start_battle.text = GameData.tr_text("⚔️ Waiting for rival to be READY...", "⚔️ Esperando a que el rival esté LISTO...")
		_apply_retro_button_style(btn_host_start_battle, Color(0.3, 0.4, 0.5), Color(0.3, 0.4, 0.5))
	host_status_lbl.text = GameData.tr_text(
		"👋 Rival left the room. Share code %s for a new rival or close to exit.",
		"👋 El rival salió de la sala. Comparte el código %s para otro rival o cierra para salir."
	) % OnlineManager.room_code
	host_status_lbl.add_theme_color_override("font_color", Color("#FFD54F"))

func _on_online_lobby_opponent_left() -> void:
	if not is_inside_tree():
		return
	if not OnlineManager.is_host and (online_lobby_modal.visible or team_select_mode == "ONLINE_LOBBY"):
		if btn_guest_ready_toggle:
			btn_guest_ready_toggle.disabled = true
			btn_guest_ready_toggle.text = GameData.tr_text("🚪 Room Closed", "🚪 Sala Cerrada")
			_apply_retro_button_style(btn_guest_ready_toggle, Color(0.45, 0.25, 0.25), Color(0.55, 0.3, 0.3))
		join_status_lbl.text = GameData.tr_text(
			"👋 Host closed the room. Close this window to return to the menu.",
			"👋 El anfitrión cerró la sala. Cierra esta ventana para volver al menú."
		)
		join_status_lbl.add_theme_color_override("font_color", Color("#FF8A80"))
		OnlineManager.reset_session()

func _ensure_default_online_team() -> void:
	if selected_player_ids.is_empty():
		for id in GameData.player_unlocked_ids:
			if selected_player_ids.size() < 3:
				selected_player_ids.append(id)
	if selected_player_ids.is_empty():
		selected_player_ids = [0]

func _render_pokemon_team_badges(container: HBoxContainer, team_ids: Array) -> void:
	if not container:
		return
	for c in container.get_children():
		c.queue_free()
		
	if team_ids.is_empty():
		var empty_lbl = Label.new()
		empty_lbl.text = "⏳ (Waiting for selection...)"
		empty_lbl.add_theme_font_size_override("font_size", 11)
		empty_lbl.add_theme_color_override("font_color", Color(0.6, 0.7, 0.8))
		container.add_child(empty_lbl)
		return
		
	for pid in team_ids:
		var cat_entry = GameData.pokemon_catalog.get(int(pid), {})
		var pkmn_name = str(cat_entry.get("name", "PKMN"))
		var type_key = str(cat_entry.get("type", "NORMAL")).to_upper()
		var theme = AssembledCardScript.TYPE_THEMES.get(type_key, AssembledCardScript.TYPE_THEMES["NORMAL"])
		var border_col = theme.get("border", Color("#81D4FA"))
		
		var badge_panel = PanelContainer.new()
		var sb = StyleBoxFlat.new()
		sb.bg_color = Color(0.08, 0.12, 0.18, 0.95)
		sb.border_color = border_col
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(6)
		badge_panel.add_theme_stylebox_override("panel", sb)
		
		var margin = MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 6)
		margin.add_theme_constant_override("margin_right", 8)
		margin.add_theme_constant_override("margin_top", 4)
		margin.add_theme_constant_override("margin_bottom", 4)
		badge_panel.add_child(margin)
		
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 6)
		margin.add_child(hbox)
		
		var tex_file = str(cat_entry.get("texture_path", cat_entry.get("texture_file", "")))
		var pkmn_tex = GameData.get_pokemon_texture(tex_file)
		if pkmn_tex:
			var trect = TextureRect.new()
			trect.texture = pkmn_tex
			trect.custom_minimum_size = Vector2(26, 26)
			trect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			trect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			hbox.add_child(trect)
			
		var n_lbl = Label.new()
		n_lbl.text = pkmn_name
		n_lbl.add_theme_font_size_override("font_size", 11)
		n_lbl.add_theme_color_override("font_color", Color(1, 1, 1))
		hbox.add_child(n_lbl)
		
		container.add_child(badge_panel)

func _update_lobby_teams_ui() -> void:
	if host_team_container:
		_render_pokemon_team_badges(host_team_container, selected_player_ids)
	if guest_team_container:
		_render_pokemon_team_badges(guest_team_container, selected_player_ids)
	if host_rival_team_container:
		_render_pokemon_team_badges(host_rival_team_container, OnlineManager.opponent_team_ids)
	if guest_rival_team_container:
		_render_pokemon_team_badges(guest_rival_team_container, OnlineManager.opponent_team_ids)

func _show_online_host_tab() -> void:
	_ensure_default_online_team()
	_is_online_match_launching = false
	btn_tab_create_room.button_pressed = true
	btn_tab_join_room.button_pressed = false
	_style_toggle_btn(btn_tab_create_room, true, Color("#4CAF50"))
	_style_toggle_btn(btn_tab_join_room, false, Color("#2196F3"))
	host_panel.visible = true
	join_panel.visible = false
	
	if host_rival_info_lbl:
		host_rival_info_lbl.text = "👤 Rival: Waiting for opponent..."
	if host_rival_ready_badge:
		host_rival_ready_badge.text = "🔴 Rival: Not connected"
		host_rival_ready_badge.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45))
	if btn_host_start_battle:
		btn_host_start_battle.disabled = true
		btn_host_start_battle.text = "⚔️ Waiting for rival to be READY..."
		_apply_retro_button_style(btn_host_start_battle, Color(0.3, 0.4, 0.5), Color(0.3, 0.4, 0.5))
		
	_update_lobby_teams_ui()
	
	# If already hosting with valid room code, reuse it
	if OnlineManager.is_host and not OnlineManager.room_code.is_empty():
		room_code_lbl.text = OnlineManager.room_code
		host_status_lbl.text = "⏳ Share room code %s with your rival to battle." % OnlineManager.room_code
		return
		
	room_code_lbl.text = "----"
	host_status_lbl.text = "⏳ Creating room in Google Cloud..."
	
	OnlineManager.create_room(GameData.profile_name, selected_player_ids, func(success: bool, code: String):
		if success:
			room_code_lbl.text = code
			host_status_lbl.text = "⏳ Share room code %s with your rival to battle." % code
		else:
			room_code_lbl.text = "ERR"
			host_status_lbl.text = "❌ Error creating room. Please try again."
	)

func _show_online_join_tab() -> void:
	_ensure_default_online_team()
	_is_online_match_launching = false
	btn_tab_create_room.button_pressed = false
	btn_tab_join_room.button_pressed = true
	_style_toggle_btn(btn_tab_create_room, false, Color("#4CAF50"))
	_style_toggle_btn(btn_tab_join_room, true, Color("#2196F3"))
	host_panel.visible = false
	join_panel.visible = true
	
	if join_input_section:
		join_input_section.visible = true
	if guest_lobby_section:
		guest_lobby_section.visible = false
		
	join_code_input.text = ""
	join_status_lbl.text = ""
	OnlineManager.leave_or_delete_room()

func _on_confirm_join_pressed() -> void:
	_ensure_default_online_team()
	_is_online_match_launching = false
	var raw_code = join_code_input.text.strip_edges().to_upper()
	var regex = RegEx.new()
	if regex.compile("[^A-Z0-9]") == OK:
		raw_code = regex.sub(raw_code, "", true)
	if raw_code.length() != 4:
		join_status_lbl.text = "⚠️ Please enter the 4-character room code."
		join_status_lbl.add_theme_color_override("font_color", Color("#FF5252"))
		return
	join_status_lbl.text = "🔄 Connecting to room %s..." % raw_code
	join_status_lbl.add_theme_color_override("font_color", Color("#81D4FA"))
	btn_confirm_join.disabled = true
	
	OnlineManager.join_room(raw_code, GameData.profile_name, selected_player_ids, func(success: bool, msg: String):
		btn_confirm_join.disabled = false
		if success:
			if join_input_section:
				join_input_section.visible = false
			if guest_lobby_section:
				guest_lobby_section.visible = true
			if guest_room_info_lbl:
				guest_room_info_lbl.text = "🏠 Connected to room %s" % raw_code
			if guest_rival_info_lbl:
				var h_name = OnlineManager.opponent_name if not OnlineManager.opponent_name.is_empty() else "Host"
				guest_rival_info_lbl.text = "👤 Host Rival: %s" % h_name
			if guest_rival_team_container:
				_render_pokemon_team_badges(guest_rival_team_container, OnlineManager.opponent_team_ids)
			if btn_guest_ready_toggle:
				btn_guest_ready_toggle.text = "✅ READY FOR BATTLE"
				_apply_retro_button_style(btn_guest_ready_toggle, Color(0.2, 0.7, 0.3), Color(0.3, 0.9, 0.4))
			join_status_lbl.text = "💡 Edit your team if desired, then click READY FOR BATTLE."
			join_status_lbl.add_theme_color_override("font_color", Color("#69F0AE"))
			_update_lobby_teams_ui()
		else:
			join_status_lbl.text = "❌ %s" % msg
			join_status_lbl.add_theme_color_override("font_color", Color("#FF5252"))
	)

func _on_guest_ready_toggle_pressed() -> void:
	if OnlineManager.is_waiting_rematch_reset or OnlineManager.room_code.is_empty():
		return
	var new_ready = not OnlineManager.is_guest_ready
	btn_guest_ready_toggle.disabled = true
	OnlineManager.set_guest_ready(new_ready, func(_success: bool):
		btn_guest_ready_toggle.disabled = false
		if new_ready:
			btn_guest_ready_toggle.text = "↩️ Cancel Ready (Edit Team)"
			_apply_retro_button_style(btn_guest_ready_toggle, Color(0.85, 0.5, 0.15), Color(1.0, 0.65, 0.2))
			join_status_lbl.text = "🟢 You are Ready! Waiting for host to start battle..."
			join_status_lbl.add_theme_color_override("font_color", Color("#69F0AE"))
		else:
			btn_guest_ready_toggle.text = "✅ READY FOR BATTLE"
			_apply_retro_button_style(btn_guest_ready_toggle, Color(0.2, 0.7, 0.3), Color(0.3, 0.9, 0.4))
			join_status_lbl.text = "🟡 Not ready. Edit your team or click READY FOR BATTLE."
			join_status_lbl.add_theme_color_override("font_color", Color("#FFD54F"))
	)

func _on_lobby_change_team_pressed() -> void:
	team_select_mode = "ONLINE_LOBBY"
	_open_team_select_for_online()

func _open_team_select_for_online() -> void:
	qb_selected_mode = "ONLINE"
	team_select_title.text = "🌐 MODIFY BATTLE TEAM"
	team_select_subtitle.text = "Select 1 to 3 Basic Pokémon for multiplayer battles"
	btn_tab_player.text = "🌐 Your Team (%d/3)" % selected_player_ids.size()
	btn_tab_enemy.visible = false
	btn_random_enemy.visible = false
	if qb_mode_row:
		qb_mode_row.visible = false
	current_team_tab = "PLAYER"
	build_team_select_cards_grid()
	update_team_select_ui()
	online_lobby_modal.visible = false
	team_select_modal.visible = true

func _on_online_guest_connected(guest_name: String, guest_team: Array) -> void:
	if host_rival_info_lbl:
		host_rival_info_lbl.text = "👤 Connected Rival: %s" % guest_name
	if host_rival_team_container:
		_render_pokemon_team_badges(host_rival_team_container, guest_team)
	host_status_lbl.text = "👥 %s has connected. Waiting for rival to be ready..." % guest_name
	host_status_lbl.add_theme_color_override("font_color", Color("#81D4FA"))

func _on_online_guest_ready_changed(is_ready: bool) -> void:
	if GameData.is_online_tourney_mode and OnlineManager.is_host and is_ready:
		OnlineManager.start_online_match()
		return
	if is_ready:
		if host_rival_ready_badge:
			host_rival_ready_badge.text = "🟢 Rival: READY FOR BATTLE!"
			host_rival_ready_badge.add_theme_color_override("font_color", Color(0.3, 1.0, 0.45))
		if btn_host_start_battle:
			btn_host_start_battle.disabled = false
			var rival_str = OnlineManager.opponent_name if not OnlineManager.opponent_name.is_empty() else "Rival"
			btn_host_start_battle.text = "⚔️ START BATTLE VS %s!" % rival_str.to_upper()
			_apply_retro_button_style(btn_host_start_battle, Color(0.15, 0.75, 0.3), Color(0.25, 0.95, 0.4))
		host_status_lbl.text = "✨ Both trainers are ready! Click Start Battle."
		host_status_lbl.add_theme_color_override("font_color", Color("#69F0AE"))
	else:
		if host_rival_ready_badge:
			host_rival_ready_badge.text = "🔴 Rival: Preparing team (NOT READY)"
			host_rival_ready_badge.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45))
		if btn_host_start_battle:
			btn_host_start_battle.disabled = true
			btn_host_start_battle.text = "⚔️ Waiting for rival to be READY..."
			_apply_retro_button_style(btn_host_start_battle, Color(0.3, 0.4, 0.5), Color(0.3, 0.4, 0.5))
		host_status_lbl.text = "⏳ Rival is modifying or preparing their team..."
		host_status_lbl.add_theme_color_override("font_color", Color("#FFD54F"))

func _on_online_opponent_team_updated(new_team: Array) -> void:
	if host_rival_team_container:
		_render_pokemon_team_badges(host_rival_team_container, new_team)
	if guest_rival_team_container:
		_render_pokemon_team_badges(guest_rival_team_container, new_team)
	if guest_rival_info_lbl and not OnlineManager.opponent_name.is_empty():
		guest_rival_info_lbl.text = "👤 Host Rival: %s" % OnlineManager.opponent_name

func _on_host_start_battle_pressed() -> void:
	btn_host_start_battle.disabled = true
	btn_host_start_battle.text = "🚀 Loading Stadium..."
	OnlineManager.start_online_match()

func _on_close_online_lobby_pressed() -> void:
	OnlineManager.leave_or_delete_room()
	online_lobby_modal.visible = false

func _on_online_match_ready() -> void:
	print("[Main] 🚀 _on_online_match_ready invoked! Role=%s, is_host=%s, _is_online_match_launching=%s" % [OnlineManager.my_role, str(OnlineManager.is_host), str(_is_online_match_launching)])
	if _is_online_match_launching:
		return
	_is_online_match_launching = true
	OnlineManager.stop_polling()
	
	var r_name = OnlineManager.opponent_name if not OnlineManager.opponent_name.is_empty() else "Rival"
	host_status_lbl.text = "🚀 Starting battle! Trainer: %s" % r_name
	join_status_lbl.text = "🚀 Starting battle! Trainer: %s" % r_name
	
	GameData.is_campaign_mode = false
	GameData.is_pvp_mode = false
	GameData.is_online_pvp = true
	GameData.online_rival_name = r_name
	
	_ensure_default_online_team()
	var safe_enemy_ids: Array[int] = []
	for eid in OnlineManager.opponent_team_ids:
		safe_enemy_ids.append(int(eid))
	if safe_enemy_ids.is_empty():
		safe_enemy_ids.append(4)
	GameData.enemy_team_ids = safe_enemy_ids

	var safe_player_ids: Array[int] = []
	if GameData.is_online_tourney_mode and not GameData.online_tourney_team_state.is_empty():
		safe_player_ids = GameData.get_online_tourney_team_ids()
	else:
		for pid in selected_player_ids:
			safe_player_ids.append(int(pid))
	if safe_player_ids.is_empty():
		safe_player_ids.append(0)
	GameData.player_team_ids = safe_player_ids
	
	online_lobby_modal.visible = false
	if online_tourney_modal:
		online_tourney_modal.visible = false
	if online_mode_hub_modal:
		online_mode_hub_modal.visible = false
	team_select_modal.visible = false
	if bgm_player and bgm_player.playing:
		bgm_player.stop()
		
	var err = get_tree().change_scene_to_file("res://scenes/battle.tscn")
	if err != OK:
		print("[Main] Error cambiando escena a battle.tscn: ", err)
		_is_online_match_launching = false

func _on_collection_pressed() -> void:
	if not GameData.tutorial_completed and GameData.tutorial_step == 1:
		_start_tutorial_flow_or_settings()
		return
	refresh_cards_data_from_catalog()
	update_collection_sort_buttons_ui()
	populate_collection_grid()
	collection_grid_view.visible = true
	collection_detail_view.visible = false
	collection_modal.visible = true

# --- RETRO POKÉMON GBA THEME SYSTEM ---
func _configure_dock_medallion_button(btn: Button, icon_tex: Texture2D, pill_name: String, label_text: String, inner_pad: int) -> void:
	btn.text = ""
	btn.tooltip_text = label_text
	btn.icon = icon_tex
	btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn.expand_icon = true
	btn.flat = false
	btn.clip_contents = false
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.custom_minimum_size = Vector2(74, 74)

	var pill = btn.get_node_or_null(pill_name) as PanelContainer
	if not pill:
		pill = PanelContainer.new()
		pill.name = pill_name
		pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill.z_index = 60
		pill.visible = false
		var pill_sb = StyleBoxFlat.new()
		pill_sb.bg_color = Color(0.06, 0.11, 0.18, 0.96)
		pill_sb.border_color = Color(0.40, 0.85, 0.95)
		pill_sb.set_border_width_all(2)
		pill_sb.set_corner_radius_all(6)
		pill_sb.content_margin_left = 10
		pill_sb.content_margin_right = 10
		pill_sb.content_margin_top = 3
		pill_sb.content_margin_bottom = 3
		pill.add_theme_stylebox_override("panel", pill_sb)
		var pill_lbl = Label.new()
		pill_lbl.name = "Label"
		pill_lbl.text = label_text
		pill_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pill_lbl.add_theme_font_size_override("font_size", 13)
		pill_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.45))
		pill.add_child(pill_lbl)
		btn.add_child(pill)

	var radius: int = int(btn.custom_minimum_size.x / 2.0) if btn.custom_minimum_size.x > 0 else 28
	var make_round_sb = func(bg: Color, border: Color, bw: int, pad: int, shadow: int) -> StyleBoxFlat:
		var sb = StyleBoxFlat.new()
		sb.bg_color = bg
		sb.border_color = border
		sb.set_border_width_all(bw)
		sb.set_corner_radius_all(radius)
		sb.content_margin_left = pad
		sb.content_margin_right = pad
		sb.content_margin_top = pad
		sb.content_margin_bottom = pad
		sb.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
		sb.shadow_size = shadow
		sb.shadow_offset = Vector2(0, 2)
		return sb

	btn.add_theme_stylebox_override("normal", make_round_sb.call(Color(0.09, 0.14, 0.20, 0.95), Color(0.28, 0.58, 0.72), 2, inner_pad, 4))
	btn.add_theme_stylebox_override("hover", make_round_sb.call(Color(0.14, 0.24, 0.35, 1.0), Color(0.45, 0.88, 1.0), 3, max(2, inner_pad - 1), 6))
	btn.add_theme_stylebox_override("pressed", make_round_sb.call(Color(0.06, 0.10, 0.15, 1.0), Color(0.95, 0.85, 0.35), 2, inner_pad + 2, 1))
	btn.add_theme_stylebox_override("focus", make_round_sb.call(Color(0.09, 0.14, 0.20, 0.95), Color(0.45, 0.88, 1.0), 2, inner_pad, 4))

	btn.mouse_entered.connect(func():
		if btn:
			var half_w = btn.size.x / 2.0 if btn.size.x > 0 else (btn.custom_minimum_size.x / 2.0 if btn.custom_minimum_size.x > 0 else 28.0)
			var half_h = btn.size.y / 2.0 if btn.size.y > 0 else (btn.custom_minimum_size.y / 2.0 if btn.custom_minimum_size.y > 0 else 28.0)
			btn.pivot_offset = Vector2(half_w, half_h)
			var tw = btn.create_tween()
			tw.tween_property(btn, "scale", Vector2(1.10, 1.10), 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			if pill:
				pill.visible = true
				pill.reset_size()
				var bw = btn.size.x if btn.size.x > 0 else (btn.custom_minimum_size.x if btn.custom_minimum_size.x > 0 else 56.0)
				var pw = pill.size.x if pill.size.x > 0 else 80.0
				var ph = pill.size.y if pill.size.y > 0 else 26.0
				pill.position = Vector2((bw - pw) * 0.5, -ph + 2.0)
				pill.pivot_offset = Vector2(pw * 0.5, ph)
				pill.scale = Vector2(0.8, 0.8)
				pill.modulate.a = 0.0
				var ptw = pill.create_tween().set_parallel(true)
				ptw.tween_property(pill, "position:y", -ph - 6.0, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				ptw.tween_property(pill, "scale", Vector2(1.0, 1.0), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				ptw.tween_property(pill, "modulate:a", 1.0, 0.10)
	)
	btn.mouse_exited.connect(func():
		if btn:
			var half_w = btn.size.x / 2.0 if btn.size.x > 0 else (btn.custom_minimum_size.x / 2.0 if btn.custom_minimum_size.x > 0 else 28.0)
			var half_h = btn.size.y / 2.0 if btn.size.y > 0 else (btn.custom_minimum_size.y / 2.0 if btn.custom_minimum_size.y > 0 else 28.0)
			btn.pivot_offset = Vector2(half_w, half_h)
			var tw = btn.create_tween()
			tw.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			if pill:
				pill.visible = false
				pill.modulate.a = 0.0
	)

func _apply_pokemon_ui_theme() -> void:
	var tex_pokeball = preload("res://assets/ui/menu_pokeball.png")
	var tex_pokeball_active = preload("res://assets/ui/menu_pokeball_active.png")
	var tex_pokedex = preload("res://assets/ui/pokedex.png")
	var tex_pokemart = preload("res://assets/ui/pokemart.png")

	if btn_collection:
		_configure_dock_medallion_button(btn_collection, tex_pokedex, "PokedexHoverPill", "PokéDex", 9)
	if btn_shop:
		_configure_dock_medallion_button(btn_shop, tex_pokemart, "ShopHoverPill", "PokéMart", 7)
	
	# MainCombatStage GBA 9-slice frame with subtle translucency so lobby_art_bg01.jpg breathes cleanly behind
	var stage_panel = find_child("MainCombatStage", true, false)
	if stage_panel:
		GameData.apply_gba_frame(stage_panel, "", 8, 8, 0.78)

	# TeamSelectModal & CollectionModal (Pokédex) authentic FireRed/Emerald Party Menu teal striped backdrop
	for bg_path in ["TeamSelectModal/SelectBg", "CollectionModal/CollectionBg"]:
		var bg_node = get_node_or_null(bg_path)
		if bg_node and not bg_node.get_node_or_null("GbaTealBackdrop"):
			var teal_tex_rect = TextureRect.new()
			teal_tex_rect.name = "GbaTealBackdrop"
			teal_tex_rect.texture = preload("res://assets/ui/menu_panel_teal.png")
			teal_tex_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			teal_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			teal_tex_rect.stretch_mode = TextureRect.STRETCH_SCALE
			teal_tex_rect.anchors_preset = Control.PRESET_FULL_RECT
			teal_tex_rect.anchor_right = 1.0
			teal_tex_rect.anchor_bottom = 1.0
			teal_tex_rect.modulate = Color(0.56, 0.68, 0.70, 0.94)
			teal_tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bg_node.add_child(teal_tex_rect)

	# Pokédex header: replace book icon with authentic pixel-art Pokéball + style Pokédex buttons/panels
	var col_grid_v = get_node_or_null("CollectionModal/GridView")
	var col_title = get_node_or_null("CollectionModal/GridView/Title")
	if col_grid_v and col_title and not col_grid_v.get_node_or_null("PokedexTitleRow"):
		var title_idx = col_title.get_index()
		var title_row = HBoxContainer.new()
		title_row.name = "PokedexTitleRow"
		title_row.alignment = BoxContainer.ALIGNMENT_CENTER
		title_row.add_theme_constant_override("separation", 8)
		var ball_icon = TextureRect.new()
		ball_icon.name = "PokedexBallIcon"
		ball_icon.texture = tex_pokeball
		ball_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ball_icon.custom_minimum_size = Vector2(24, 24)
		ball_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ball_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ball_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		col_grid_v.add_child(title_row)
		col_grid_v.move_child(title_row, title_idx)
		col_title.reparent(title_row, false)
		title_row.add_child(ball_icon)
		title_row.move_child(ball_icon, 0)
		col_title.text = "POKÉDEX"
	if btn_close_collection:
		GameData.apply_gba_button_style(btn_close_collection, Color("#7A2828"), Color("#E86058"))
	if btn_back_to_grid:
		GameData.apply_gba_button_style(btn_back_to_grid, Color("#1E5A8A"), Color("#58B4F8"))
	if btn_prev_card:
		GameData.apply_gba_button_style(btn_prev_card, Color("#24527A"), Color("#60B4F0"))
	if btn_next_card:
		GameData.apply_gba_button_style(btn_next_card, Color("#24527A"), Color("#60B4F0"))
	for col_detail_p in [
		"CollectionModal/DetailView/DetailsScroll/DetailsBox/HeaderPanel",
		"CollectionModal/DetailView/DetailsScroll/DetailsBox/LockedNoticePanel",
		"CollectionModal/DetailView/DetailsScroll/DetailsBox/StatsPanel",
		"CollectionModal/DetailView/DetailsScroll/DetailsBox/PassivePanel",
		"CollectionModal/DetailView/DetailsScroll/DetailsBox/Move1Panel",
		"CollectionModal/DetailView/DetailsScroll/DetailsBox/Move2Panel"
	]:
		var dp = get_node_or_null(col_detail_p)
		if dp is PanelContainer:
			GameData.apply_gba_frame(dp, "", 8, 6, 0.96)

	# Apply pokeball bullet icons and tactile GBA beveled styling to Lobby & Login buttons
	var lobby_btns = [
		btn_campaign,
		btn_quick_battle,
		btn_online_multiplayer,
		btn_daily_missions,
		btn_achievements,
		btn_profile,
		btn_friends,
		btn_settings,
		btn_exit,
		btn_login_play,
		btn_login_cloud,
		btn_sign_up_google
	]
	for btn in lobby_btns:
		if not btn:
			continue
		if btn != btn_settings and btn != btn_profile and btn != btn_friends and btn != btn_exit:
			btn.icon = tex_pokeball
			btn.expand_icon = false
		if not btn.has_meta("_gba_hover_wired"):
			btn.set_meta("_gba_hover_wired", true)
			btn.mouse_entered.connect(func():
				if btn and btn.icon:
					btn.icon = tex_pokeball_active
				if btn:
					btn.pivot_offset = Vector2(24, btn.size.y / 2.0 if btn.size.y > 0 else 24.0)
					var tw = btn.create_tween()
					tw.tween_property(btn, "scale", Vector2(1.025, 1.025), 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			)
			btn.mouse_exited.connect(func():
				if btn and btn.icon:
					btn.icon = tex_pokeball
				if btn:
					btn.pivot_offset = Vector2(24, btn.size.y / 2.0 if btn.size.y > 0 else 24.0)
					var tw = btn.create_tween()
					tw.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			)
		GameData.apply_gba_button_style(btn, Color(0.20, 0.44, 0.58), Color(0.45, 0.85, 0.98))

	# Dedicated tactile GBA FireRed / Emerald / WaterBlue / Gold beveled buttons
	if btn_quick_battle:
		GameData.apply_gba_button_style(btn_quick_battle, Color("#C83428"), Color("#FF8878"))
	if btn_online_multiplayer:
		GameData.apply_gba_button_style(btn_online_multiplayer, Color("#1E70C4"), Color("#78CEFF"))
	if btn_campaign:
		GameData.apply_gba_button_style(btn_campaign, Color("#249450"), Color("#86F2AE"))
	if btn_daily_missions:
		GameData.apply_gba_button_style(btn_daily_missions, Color("#2C6E8A"), Color("#74D4F4"))
	if btn_achievements:
		GameData.apply_gba_button_style(btn_achievements, Color("#B47A14"), Color("#FFE066"))
	if btn_profile:
		GameData.apply_gba_button_style(btn_profile, Color("#2A6088"), Color("#74C4F8"))
	if btn_friends:
		GameData.apply_gba_button_style(btn_friends, Color("#2A7A58"), Color("#78E8B4"))
	if btn_settings:
		GameData.apply_gba_button_style(btn_settings, Color("#5E4B9E"), Color("#B4A0F8"))
	if btn_login_play:
		GameData.apply_gba_button_style(btn_login_play, Color("#249450"), Color("#86F2AE"))
	if btn_login_cloud:
		GameData.apply_gba_button_style(btn_login_cloud, Color("#1E70C4"), Color("#78CEFF"))
	if btn_sign_up_google:
		GameData.apply_gba_button_style(btn_sign_up_google, Color("#C88814"), Color("#FFE066"))
	if btn_exit:
		GameData.apply_gba_button_style(btn_exit, Color("#982624"), Color("#F47874"))

	# AvatarModal card frame
	var avatar_card = find_child("AvatarCard", true, false)
	if avatar_card:
		GameData.apply_gba_frame(avatar_card, "", 14, 12, 0.97)

	# Trainer Status Badge with GBA border
	var badge_sb = StyleBoxFlat.new()
	badge_sb.bg_color = Color(0.07, 0.12, 0.18, 0.92)
	badge_sb.border_color = Color(0.28, 0.60, 0.70, 0.85)
	badge_sb.set_border_width_all(1)
	badge_sb.set_corner_radius_all(6)
	badge_sb.content_margin_left = 12
	badge_sb.content_margin_right = 12
	badge_sb.content_margin_top = 4
	badge_sb.content_margin_bottom = 4
	if trainer_status_badge:
		trainer_status_badge.add_theme_stylebox_override("normal", badge_sb)
	if profile_detected_lbl:
		profile_detected_lbl.add_theme_stylebox_override("normal", badge_sb.duplicate())

	# Subtle scanline tile on main background and login background
	var scan_tex = preload("res://assets/ui/scanline_tile.png")
	var bg_node = get_node_or_null("Background")
	if bg_node and not bg_node.get_node_or_null("Scanlines"):
		var scan_rect = TextureRect.new()
		scan_rect.name = "Scanlines"
		scan_rect.texture = scan_tex
		scan_rect.stretch_mode = TextureRect.STRETCH_TILE
		scan_rect.anchors_preset = Control.PRESET_FULL_RECT
		scan_rect.anchor_right = 1.0
		scan_rect.anchor_bottom = 1.0
		scan_rect.modulate = Color(1, 1, 1, 0.12)
		scan_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bg_node.add_child(scan_rect)
		
	var login_bg_node = get_node_or_null("LoginModal/LoginBg")
	if login_bg_node and not login_bg_node.get_node_or_null("Scanlines"):
		var scan_rect_login = TextureRect.new()
		scan_rect_login.name = "Scanlines"
		scan_rect_login.texture = scan_tex
		scan_rect_login.stretch_mode = TextureRect.STRETCH_TILE
		scan_rect_login.anchors_preset = Control.PRESET_FULL_RECT
		scan_rect_login.anchor_right = 1.0
		scan_rect_login.anchor_bottom = 1.0
		scan_rect_login.modulate = Color(1, 1, 1, 0.12)
		scan_rect_login.mouse_filter = Control.MOUSE_FILTER_IGNORE
		login_bg_node.add_child(scan_rect_login)
		
	# Apply teal 9-slice panel stylebox to modal cards
	var teal_sb = _create_pokemon_panel_stylebox()
	
	# Profile modal cards
	var profile_info_card = find_child("TrainerInfoCard", true, false)
	if profile_info_card is PanelContainer:
		profile_info_card.add_theme_stylebox_override("panel", teal_sb.duplicate())
	var profile_stats_card = find_child("StatsCard", true, false)
	if profile_stats_card is PanelContainer:
		profile_stats_card.add_theme_stylebox_override("panel", teal_sb.duplicate())
		
	# Settings modal cards
	var lang_panel = get_node_or_null("SettingsModal/SettingsBox/LanguagePanel")
	if lang_panel is PanelContainer:
		GameData.apply_gba_frame(lang_panel, "", 12, 10, 0.97)
	var gba_frame_panel = get_node_or_null("SettingsModal/SettingsBox/GbaFramePanel")
	if gba_frame_panel is PanelContainer:
		GameData.apply_gba_frame(gba_frame_panel, "", 12, 10, 0.97)
	var audio_panel = get_node_or_null("SettingsModal/SettingsBox/AudioPanel")
	if audio_panel is PanelContainer:
		GameData.apply_gba_frame(audio_panel, "", 12, 10, 0.97)
	var info_panel = get_node_or_null("SettingsModal/SettingsBox/InfoPanel")
	if info_panel is PanelContainer:
		GameData.apply_gba_frame(info_panel, "", 12, 10, 0.97)
		
	# Other modal cards
	if welcome_card:
		welcome_card.add_theme_stylebox_override("panel", teal_sb.duplicate())
	var cloud_card = get_node_or_null("CloudNoticeModal/CloudCard")
	if cloud_card is PanelContainer:
		cloud_card.add_theme_stylebox_override("panel", teal_sb.duplicate())
	var erase_card = get_node_or_null("EraseConfirmModal/EraseCard")
	if erase_card is PanelContainer:
		erase_card.add_theme_stylebox_override("panel", teal_sb.duplicate())
	var update_card = get_node_or_null("UpdateModal/UpdateCard")
	if update_card is PanelContainer:
		update_card.add_theme_stylebox_override("panel", teal_sb.duplicate())
		
	# Shop PackPanel
	var pack_panel = get_node_or_null("ShopModal/Box/PackPanel")
	if pack_panel is PanelContainer:
		pack_panel.add_theme_stylebox_override("panel", teal_sb.duplicate())

	# Online Lobby Card
	if online_card is PanelContainer:
		online_card.add_theme_stylebox_override("panel", teal_sb.duplicate())
	if room_code_box is PanelContainer:
		var r_sb = StyleBoxFlat.new()
		r_sb.bg_color = Color(0.04, 0.08, 0.12, 0.95)
		r_sb.border_color = Color(1.0, 0.85, 0.2, 0.85)
		r_sb.set_border_width_all(2)
		r_sb.set_corner_radius_all(8)
		room_code_box.add_theme_stylebox_override("panel", r_sb)
		
	# Daily Modal Panels
	var daily_cal_panel = get_node_or_null("DailyModal/DailyBox/DailyCalendarPanel")
	if daily_cal_panel is PanelContainer:
		daily_cal_panel.add_theme_stylebox_override("panel", teal_sb.duplicate())
	var daily_mis_panel = get_node_or_null("DailyModal/DailyBox/DailyMissionsPanel")
	if daily_mis_panel is PanelContainer:
		daily_mis_panel.add_theme_stylebox_override("panel", teal_sb.duplicate())
	var daily_chest_panel = get_node_or_null("DailyModal/DailyBox/ChestPanel")
	if daily_chest_panel is PanelContainer:
		daily_chest_panel.add_theme_stylebox_override("panel", teal_sb.duplicate())
		
	var online_bg_node = get_node_or_null("OnlineLobbyModal/OnlineBg")
	if online_bg_node and not online_bg_node.get_node_or_null("Scanlines"):
		var scan_rect_online = TextureRect.new()
		scan_rect_online.name = "Scanlines"
		scan_rect_online.texture = scan_tex
		scan_rect_online.stretch_mode = TextureRect.STRETCH_TILE
		scan_rect_online.anchors_preset = Control.PRESET_FULL_RECT
		scan_rect_online.anchor_right = 1.0
		scan_rect_online.anchor_bottom = 1.0
		scan_rect_online.modulate = Color(1, 1, 1, 0.12)
		scan_rect_online.mouse_filter = Control.MOUSE_FILTER_IGNORE
		online_bg_node.add_child(scan_rect_online)

	# Subtle scanline tile on Campaign Hub & Campaign Camp backgrounds
	var hub_bg_node = get_node_or_null("CampaignHubModal/CampaignHubBg")
	if hub_bg_node and not hub_bg_node.get_node_or_null("Scanlines"):
		var scan_rect_hub = TextureRect.new()
		scan_rect_hub.name = "Scanlines"
		scan_rect_hub.texture = scan_tex
		scan_rect_hub.stretch_mode = TextureRect.STRETCH_TILE
		scan_rect_hub.anchors_preset = Control.PRESET_FULL_RECT
		scan_rect_hub.anchor_right = 1.0
		scan_rect_hub.anchor_bottom = 1.0
		scan_rect_hub.modulate = Color(1, 1, 1, 0.12)
		scan_rect_hub.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hub_bg_node.add_child(scan_rect_hub)

	var camp_bg_node = get_node_or_null("CampaignModal/CampaignBg")
	if camp_bg_node and not camp_bg_node.get_node_or_null("Scanlines"):
		var scan_rect_camp = TextureRect.new()
		scan_rect_camp.name = "Scanlines"
		scan_rect_camp.texture = scan_tex
		scan_rect_camp.stretch_mode = TextureRect.STRETCH_TILE
		scan_rect_camp.anchors_preset = Control.PRESET_FULL_RECT
		scan_rect_camp.anchor_right = 1.0
		scan_rect_camp.anchor_bottom = 1.0
		scan_rect_camp.modulate = Color(1, 1, 1, 0.12)
		scan_rect_camp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		camp_bg_node.add_child(scan_rect_camp)

	var adv_ep_bg_node = get_node_or_null("AdventureEpisodesModal/AdventureEpisodesBg")
	if adv_ep_bg_node and not adv_ep_bg_node.get_node_or_null("Scanlines"):
		var scan_rect_adv_ep = TextureRect.new()
		scan_rect_adv_ep.name = "Scanlines"
		scan_rect_adv_ep.texture = scan_tex
		scan_rect_adv_ep.stretch_mode = TextureRect.STRETCH_TILE
		scan_rect_adv_ep.anchors_preset = Control.PRESET_FULL_RECT
		scan_rect_adv_ep.anchor_right = 1.0
		scan_rect_adv_ep.anchor_bottom = 1.0
		scan_rect_adv_ep.modulate = Color(1, 1, 1, 0.12)
		scan_rect_adv_ep.mouse_filter = Control.MOUSE_FILTER_IGNORE
		adv_ep_bg_node.add_child(scan_rect_adv_ep)

	var stadium_guide_bg_node = get_node_or_null("StadiumGuideModal/StadiumGuideBg")
	if stadium_guide_bg_node and not stadium_guide_bg_node.get_node_or_null("Scanlines"):
		var scan_rect_stadium = TextureRect.new()
		scan_rect_stadium.name = "Scanlines"
		scan_rect_stadium.texture = scan_tex
		scan_rect_stadium.stretch_mode = TextureRect.STRETCH_TILE
		scan_rect_stadium.anchors_preset = Control.PRESET_FULL_RECT
		scan_rect_stadium.anchor_right = 1.0
		scan_rect_stadium.anchor_bottom = 1.0
		scan_rect_stadium.modulate = Color(1, 1, 1, 0.12)
		scan_rect_stadium.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stadium_guide_bg_node.add_child(scan_rect_stadium)

	var adv_reg_bg_node = get_node_or_null("AdventureRegionsModal/AdventureRegionsBg")
	if adv_reg_bg_node and not adv_reg_bg_node.get_node_or_null("Scanlines"):
		var scan_rect_adv_reg = TextureRect.new()
		scan_rect_adv_reg.name = "Scanlines"
		scan_rect_adv_reg.texture = scan_tex
		scan_rect_adv_reg.stretch_mode = TextureRect.STRETCH_TILE
		scan_rect_adv_reg.anchors_preset = Control.PRESET_FULL_RECT
		scan_rect_adv_reg.anchor_right = 1.0
		scan_rect_adv_reg.anchor_bottom = 1.0
		scan_rect_adv_reg.modulate = Color(1, 1, 1, 0.12)
		scan_rect_adv_reg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		adv_reg_bg_node.add_child(scan_rect_adv_reg)

	# Badges for Campaign
	var hub_badge_node = get_node_or_null("CampaignHubModal/Box/HubWalletBadge")
	if hub_badge_node is Label:
		hub_badge_node.add_theme_stylebox_override("normal", badge_sb.duplicate())

	var reg_badge_node = get_node_or_null("AdventureRegionsModal/Box/RegionsWalletBadge")
	if reg_badge_node is Label:
		reg_badge_node.add_theme_stylebox_override("normal", badge_sb.duplicate())

	var ep_badge_node = get_node_or_null("AdventureEpisodesModal/Box/EpisodesWalletBadge")
	if ep_badge_node is Label:
		ep_badge_node.add_theme_stylebox_override("normal", badge_sb.duplicate())

	var camp_status_card = get_node_or_null("CampaignModal/Box/StatusCard")
	if camp_status_card is PanelContainer:
		camp_status_card.add_theme_stylebox_override("panel", badge_sb.duplicate())

	# Mode Cards in Campaign Hub & Adventure Episodes
	var card_adv = get_node_or_null("CampaignHubModal/Box/ModesScroll/ModesVBox/CardAdventure")
	if card_adv is PanelContainer:
		card_adv.add_theme_stylebox_override("panel", teal_sb.duplicate())
	var card_tourn = get_node_or_null("CampaignHubModal/Box/ModesScroll/ModesVBox/CardTournament")
	if card_tourn is PanelContainer:
		card_tourn.add_theme_stylebox_override("panel", teal_sb.duplicate())
	var card_ep1 = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp1")
	if card_ep1 is PanelContainer:
		card_ep1.add_theme_stylebox_override("panel", teal_sb.duplicate())
	var card_ep2 = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp2")
	if card_ep2 is PanelContainer:
		card_ep2.add_theme_stylebox_override("panel", teal_sb.duplicate())
	var card_ep3 = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp3")
	if card_ep3 is PanelContainer:
		card_ep3.add_theme_stylebox_override("panel", teal_sb.duplicate())
	var card_ep4 = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp4")
	if card_ep4 is PanelContainer:
		card_ep4.add_theme_stylebox_override("panel", teal_sb.duplicate())
	var card_ep5 = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp5")
	if card_ep5 is PanelContainer:
		card_ep5.add_theme_stylebox_override("panel", teal_sb.duplicate())
	var card_ep6 = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp6")
	if card_ep6 is PanelContainer:
		card_ep6.add_theme_stylebox_override("panel", teal_sb.duplicate())
	var card_ep7 = get_node_or_null("AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp7")
	if card_ep7 is PanelContainer:
		card_ep7.add_theme_stylebox_override("panel", teal_sb.duplicate())
	var card_loot = get_node_or_null("CampaignHubModal/Box/ModesScroll/ModesVBox/CardLootRates")
	if card_loot is PanelContainer:
		card_loot.add_theme_stylebox_override("panel", teal_sb.duplicate())

	# Camp Supply Shop Panel
	var camp_shop_panel = find_child("ShopSection", true, false)
	if camp_shop_panel is PanelContainer:
		camp_shop_panel.add_theme_stylebox_override("panel", teal_sb.duplicate())

	# Retro stylebox overrides for Campaign Hub & Camp buttons
	_apply_retro_button_style(btn_hub_tutorial, Color(0.20, 0.65, 0.35), Color(0.35, 0.85, 0.50), true)
	_apply_retro_button_style(btn_hub_adventure, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
	_apply_retro_button_style(btn_hub_tournament, Color(0.22, 0.63, 0.41), Color(0.40, 0.85, 0.60), true)
	_apply_retro_button_style(btn_stadium_guide, Color(0.25, 0.60, 0.85), Color(0.40, 0.85, 1.00), true)
	if btn_hub_chaos:
		_apply_retro_button_style(btn_hub_chaos, Color(0.55, 0.25, 0.75), Color(0.80, 0.45, 1.00), true)
	if btn_chaos_guide:
		_apply_retro_button_style(btn_chaos_guide, Color(0.55, 0.25, 0.75), Color(0.80, 0.45, 1.00), true)
	_apply_retro_button_style(btn_close_campaign_hub, Color(0.25, 0.52, 0.60), Color(0.40, 0.85, 0.95), false)

	# Adventure Regions Buttons
	if btn_enter_kanto:
		_apply_retro_button_style(btn_enter_kanto, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
	if btn_enter_johto:
		_apply_retro_button_style(btn_enter_johto, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
	if btn_enter_hoenn:
		_apply_retro_button_style(btn_enter_hoenn, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
	if btn_enter_sinnoh:
		_apply_retro_button_style(btn_enter_sinnoh, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
	if btn_enter_league:
		_apply_retro_button_style(btn_enter_league, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
	if btn_close_adventure_regions:
		_apply_retro_button_style(btn_close_adventure_regions, Color(0.25, 0.52, 0.60), Color(0.40, 0.85, 0.95), false)

	_apply_retro_button_style(btn_hub_adventure_ep1, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
	_apply_retro_button_style(btn_hub_adventure_ep2, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
	_apply_retro_button_style(btn_hub_adventure_ep3, Color(0.19, 0.59, 0.58), Color(0.30, 0.85, 0.80), true)
	_apply_retro_button_style(btn_hub_adventure_ep4, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
	_apply_retro_button_style(btn_hub_adventure_ep5, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
	_apply_retro_button_style(btn_hub_adventure_ep6, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
	_apply_retro_button_style(btn_hub_adventure_ep7, Color(0.25, 0.35, 0.45), Color(0.35, 0.45, 0.55), false)
	_apply_retro_button_style(btn_close_adventure_episodes, Color(0.25, 0.52, 0.60), Color(0.40, 0.85, 0.95), false)

	_apply_retro_button_style(btn_buy_potion, Color(0.20, 0.50, 0.80), Color(0.35, 0.75, 1.00), false)
	_apply_retro_button_style(btn_buy_super_potion, Color(0.18, 0.55, 0.85), Color(0.30, 0.80, 1.00), false)
	_apply_retro_button_style(btn_buy_hyper_potion, Color(0.75, 0.25, 0.55), Color(0.95, 0.40, 0.75), false)
	_apply_retro_button_style(btn_buy_remedy, Color(0.22, 0.63, 0.41), Color(0.40, 0.85, 0.60), false)
	if btn_buy_poke_flute:
		_apply_retro_button_style(btn_buy_poke_flute, Color(0.75, 0.60, 0.15), Color(1.00, 0.85, 0.30), false)
	_apply_retro_button_style(btn_buy_ether, Color(0.50, 0.35, 0.85), Color(0.70, 0.55, 1.00), false)
	_apply_retro_button_style(btn_buy_revive, Color(0.84, 0.62, 0.18), Color(1.00, 0.85, 0.35), false)

	_apply_retro_button_style(btn_camp_stadium_guide, Color(0.25, 0.60, 0.85), Color(0.40, 0.85, 1.00), true)
	_apply_retro_button_style(btn_close_stadium_guide, Color(0.25, 0.52, 0.60), Color(0.40, 0.85, 0.95), false)
	if btn_championship_history:
		_apply_retro_button_style(btn_championship_history, Color(0.85, 0.65, 0.20), Color(1.00, 0.85, 0.35), true)
	if btn_close_championship_history:
		_apply_retro_button_style(btn_close_championship_history, Color(0.25, 0.52, 0.60), Color(0.40, 0.85, 0.95), false)

	_apply_retro_button_style(btn_start_campaign_battle, Color(0.28, 0.73, 0.47), Color(0.45, 0.95, 0.65), true)
	_apply_retro_button_style(btn_change_campaign_team, Color(0.22, 0.70, 0.67), Color(0.35, 0.90, 0.85), true)
	_apply_retro_button_style(btn_reset_campaign, Color(0.85, 0.28, 0.28), Color(1.00, 0.50, 0.50), false)
	_apply_retro_button_style(btn_close_campaign, Color(0.25, 0.52, 0.60), Color(0.40, 0.85, 0.95), false)
	_refresh_all_gba_frames()

func _apply_retro_button_style(btn: Button, border_col: Color = Color(0.25, 0.52, 0.60), hover_col: Color = Color(0.40, 0.85, 0.95), with_icon: bool = false) -> void:
	if not btn:
		return
	GameData.apply_gba_button_style(btn, border_col, hover_col)
	
	if with_icon:
		var tex_pokeball = preload("res://assets/ui/menu_pokeball.png")
		var tex_pokeball_active = preload("res://assets/ui/menu_pokeball_active.png")
		btn.icon = tex_pokeball
		btn.expand_icon = false
		if not btn.has_meta("_retro_hover_wired"):
			btn.set_meta("_retro_hover_wired", true)
			btn.mouse_entered.connect(func():
				if is_instance_valid(btn) and not btn.disabled:
					btn.icon = tex_pokeball_active
					btn.pivot_offset = Vector2(24, btn.size.y / 2.0 if btn.size.y > 0 else 20.0)
					var tw = btn.create_tween()
					tw.tween_property(btn, "scale", Vector2(1.02, 1.02), 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			)
			btn.mouse_exited.connect(func():
				if is_instance_valid(btn):
					btn.icon = tex_pokeball
					btn.pivot_offset = Vector2(24, btn.size.y / 2.0 if btn.size.y > 0 else 20.0)
					var tw = btn.create_tween()
					tw.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			)
	else:
		if not btn.has_meta("_retro_hover_wired"):
			btn.set_meta("_retro_hover_wired", true)
			btn.mouse_entered.connect(func():
				if is_instance_valid(btn) and not btn.disabled:
					btn.pivot_offset = Vector2(btn.size.x / 2.0, btn.size.y / 2.0)
					var tw = btn.create_tween()
					tw.tween_property(btn, "scale", Vector2(1.02, 1.02), 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			)
			btn.mouse_exited.connect(func():
				if is_instance_valid(btn):
					btn.pivot_offset = Vector2(btn.size.x / 2.0, btn.size.y / 2.0)
					var tw = btn.create_tween()
					tw.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			)

func _open_guide_modal(mode: String = "STADIUM", return_modal: Control = null) -> void:
	_stadium_guide_return_modal = return_modal
	if return_modal:
		return_modal.visible = false
		
	var title_lbl = stadium_guide_modal.get_node_or_null("Box/Title") as Label
	var desc_lbl = stadium_guide_modal.get_node_or_null("Box/Desc") as Label
	var p1_header = stadium_guide_modal.get_node_or_null("Box/GuideScroll/GuideVBox/Phase1Card/Margin/P1VBox/P1Header") as Label
	var p1_info = stadium_guide_modal.get_node_or_null("Box/GuideScroll/GuideVBox/Phase1Card/Margin/P1VBox/P1Info") as Label
	var p2_header = stadium_guide_modal.get_node_or_null("Box/GuideScroll/GuideVBox/Phase2Card/Margin/P2VBox/P2Header") as Label
	var p2_info = stadium_guide_modal.get_node_or_null("Box/GuideScroll/GuideVBox/Phase2Card/Margin/P2VBox/P2Info") as Label
	var p3_header = stadium_guide_modal.get_node_or_null("Box/GuideScroll/GuideVBox/Phase3Card/Margin/P3VBox/P3Header") as Label
	var p3_info = stadium_guide_modal.get_node_or_null("Box/GuideScroll/GuideVBox/Phase3Card/Margin/P3VBox/P3Info") as Label
	var rules_header = stadium_guide_modal.get_node_or_null("Box/GuideScroll/GuideVBox/RulesCard/Margin/RulesVBox/RulesHeader") as Label
	var rules_body = stadium_guide_modal.get_node_or_null("Box/GuideScroll/GuideVBox/RulesCard/Margin/RulesVBox/RulesBody") as Label
	
	if mode == "CHAOS":
		if title_lbl:
			title_lbl.text = "🌌 CHAOS ODYSSEY: GAUNTLET GUIDE"
			title_lbl.add_theme_color_override("font_color", Color(0.85, 0.45, 1.0))
		if desc_lbl:
			desc_lbl.text = "Roadmap of the 6 extreme trials leading up to Boss Crystal Onix (900 HP) and reward details:"
		if p1_header:
			p1_header.text = "🌌 TRIALS 1 - 3: ADVANCED OPPONENTS"
			p1_header.add_theme_color_override("font_color", Color(0.85, 0.5, 1.0))
		if p1_info:
			p1_info.text = "• Trial 1: 2 Basic PKMN de Tier Alto (Tier S / A).\n  Reward: 💰 15 G.\n\n• Trial 2: 2 Stage 1 + 1 Basic de Tier Alto.\n  Reward: 💰 20 G.\n\n• Trial 3: 2 Stage 2 powerhouses.\n  Reward: 💰 25 G.\n  ⚠️ A partir del siguiente combate, las IA rivales llevan 1 Súper Poción en su inventario!"
		if p2_header:
			p2_header.text = "⚡ TRIALS 4 - 6: LEGENDARY THREATS"
			p2_header.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		if p2_info:
			p2_info.text = "• Trial 4: 1 Basic de Tier Alto + 1 Legendario.\n  Rival Bag: 1 Súper Poción.  |  Reward: 💰 30 G.\n\n• Trial 5: 1 Stage 1 + 1 Stage 2 + 1 Legendario.\n  Rival Bag: 1 Súper Poción.  |  Reward: 💰 40 G.\n\n• Trial 6: 2 Legendarios supremos.\n  Rival Bag: 1 Súper Poción.  |  Reward: 💰 50 G."
		if p3_header:
			p3_header.text = "💎 FINAL BOSS: CRYSTAL ONIX (900 HP)"
			p3_header.add_theme_color_override("font_color", Color(0.4, 0.9, 1.0))
		if p3_info:
			p3_info.text = "• Boss Stats: 900 HP | 8 Energía | 4 Recarga | 3 Velocidad | Debilidad: None.\n• Movimientos: Rock Slide y Crystal Blast (10 DMG, costo 2, efecto: provoca 3 DMG a todos los Pokémon en banca rival).\n• Bolsa de Objetos: Prohibida (Ni el Rival ni el Jugador pueden usar pociones en el Boss).\n• Pasiva Especial de Minado de Diamantes:\n  - Cada 10 HP que pierde: +1 Diamante 💎\n  - Cada 100 HP que pierde: +10 Diamantes 💎 adicionales\n  - Al perder 500 HP: +50 Diamantes 💎 adicionales\n• Record Damage: Esta pelea no otorga Oro porque no se puede vencer de forma convencional; está diseñada para llevar a tu equipo legendario al límite y medir tu daño máximo. Se puede jugar una vez al día."
		if rules_header:
			rules_header.text = "⚖️ CHAOS ODYSSEY RULES"
			rules_header.add_theme_color_override("font_color", Color(0.95, 0.75, 0.4))
		if rules_body:
			rules_body.text = "• Selección Legendaria: Solo se permite llevar Pokémon Legendarios (o sus pre-evoluciones básicas como Dratini/Dragonair).\n• Campamento Activo: Tienda e inventario disponibles para curar a tu equipo entre combates.\n• Sin Objetos en el Boss: En el Trial 7 (Crystal Onix), está prohibido usar Items y Pociones en combate.\n• Límite Diario: Solo se permite un intento por día para desafiar al Boss y farmear diamantes.\n• Registro de Daño: Tu daño máximo infligido a Crystal Onix se conserva como récord."
	else:
		if title_lbl:
			title_lbl.text = "🏟️ POKÉMON STADIUM: ENCOUNTERS (10 ROUNDS)"
			title_lbl.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
		if desc_lbl:
			desc_lbl.text = GameData.tr_text(
				"Roadmap of all 10 rounds across 4 phases — no 3v1 battles, Lv.5 Foil Aces in the Finale, and a League Champion (Lv.10 Foil Ace) in Round 10:",
				"Hoja de ruta de los 10 combates en 4 fases — sin 3v1, Insignias Foil Lv.5 en la Gran Final y Campeón de la Liga (Insignia Foil Lv.10) en la Ronda 10:"
			)
		if p1_header:
			p1_header.text = GameData.tr_text("🥊 PHASE 1: CLASSIFICATION (Rounds 1 - 3)", "🥊 FASE 1: CLASIFICACIÓN (Rondas 1 - 3)")
			p1_header.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
		if p1_info:
			p1_info.text = GameData.tr_text(
				"• Round 1 (Warmup Duo): 2 Basic PKMN (Tier D).\n  Reward: 💰 12 G  |  💎 1 Diamond\n\n• Round 2 (Duo Clash): 2 Basic PKMN (Tier D / C).\n  Reward: 💰 16 G  |  💎 2 Diamonds\n\n• Round 3 (Phase Finale): 3 PKMN (2 Basic + 1 Stage 1 Tier D / C).\n  Reward: 💰 25 G  |  💎 5 Diamonds (+5 💎 Phase 1 Bonus!)",
				"• Ronda 1 (Dúo Inicial): 2 PKMN Básicos (Tier D).\n  Recompensa: 💰 12 G  |  💎 1 Diamante\n\n• Ronda 2 (Duelo Dúo): 2 PKMN Básicos (Tier D / C).\n  Recompensa: 💰 16 G  |  💎 2 Diamantes\n\n• Ronda 3 (Cierre Fase 1): 3 PKMN (2 Básicos + 1 Fase 1 Tier D / C).\n  Recompensa: 💰 25 G  |  💎 5 Diamantes (+5 💎 Bono Fase 1)"
			)
		if p2_header:
			p2_header.text = GameData.tr_text("⚡ PHASE 2: ELIMINATION (Rounds 4 - 6)", "⚡ FASE 2: ELIMINATORIA (Rondas 4 - 6)")
			p2_header.add_theme_color_override("font_color", Color(0.4, 0.85, 1))
		if p2_info:
			p2_info.text = GameData.tr_text(
				"• Round 4 (Evolved Duo): 2 Stage 1 PKMN (Tier C / B).\n  Reward: 💰 22 G  |  💎 2 Diamonds\n\n• Round 5 (Full Squad 3v3): 3 PKMN (Mixed Stage 1 / Basic Tier C / B / A).\n  Reward: 💰 30 G  |  💎 3 Diamonds\n\n• Round 6 (Phase Finale): 3 PKMN (2 Stage 1 Tier B/A + 1 Strong Tier A).\n  Reward: 💰 40 G  |  💎 8 Diamonds (+8 💎 Phase 2 Bonus!)",
				"• Ronda 4 (Dúo Evolucionado): 2 PKMN Fase 1 (Tier C / B).\n  Recompensa: 💰 22 G  |  💎 2 Diamantes\n\n• Ronda 5 (Escuadrón 3v3): 3 PKMN (Mezcla Fase 1 / Básico Tier C / B / A).\n  Recompensa: 💰 30 G  |  💎 3 Diamantes\n\n• Ronda 6 (Cierre Fase 2): 3 PKMN (2 Fase 1 Tier B/A + 1 Tier A).\n  Recompensa: 💰 40 G  |  💎 8 Diamantes (+8 💎 Bono Fase 2)"
			)
		if p3_header:
			p3_header.text = GameData.tr_text("🏆 PHASE 3 & 4: GRAND FINALE & CHAMPION (Rounds 7 - 10)", "🏆 FASES 3 Y 4: GRAN FINAL Y CAMPEÓN (Rondas 7 - 10)")
			p3_header.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
		if p3_info:
			p3_info.text = GameData.tr_text(
				"• Round 7 (Quarterfinals): 3 PKMN — 1 Tier B + 1 Tier A + 1 Lv.5 Gym-Foil Ace (Tier A/S).\n  Reward: 💰 35 G  |  💎 4 Diamonds\n\n• Round 8 (Semifinals): 3 PKMN — 1 Tier B/A + 1 Tier A/S + 1 Lv.5 Gym-Foil Ace (Tier S).\n  Reward: 💰 45 G  |  💎 5 Diamonds\n\n• Round 9 (Grand Finalist): 3 PKMN — 1 Tier B/A + 1 Tier S + 1 Lv.5 Gym-Foil Ace (Tier S).\n  Reward: 💰 60 G  |  💎 10 Diamonds (+10 💎 Phase 3 Bonus!)\n\n• Round 10 (👑 CHAMPION MATCH): Random League Champion (Blue, Lance, Steven, Cynthia, or Red) — 2 Escorts + 1 Signature Foil Ace at MAX Level 10 (Random Nature)!\n  Reward: 💰 100 G  |  💎 25 Diamonds (+25 💎 Trophy Bonus!)",
				"• Ronda 7 (Cuartos): 3 PKMN — 1 Tier B + 1 Tier A + 1 Insignia Foil Lv.5 (Tier A/S).\n  Recompensa: 💰 35 G  |  💎 4 Diamantes\n\n• Ronda 8 (Semifinal): 3 PKMN — 1 Tier B/A + 1 Tier A/S + 1 Insignia Foil Lv.5 (Tier S).\n  Recompensa: 💰 45 G  |  💎 5 Diamantes\n\n• Ronda 9 (Finalista): 3 PKMN — 1 Tier B/A + 1 Tier S + 1 Insignia Foil Lv.5 (Tier S).\n  Recompensa: 💰 60 G  |  💎 10 Diamantes (+10 💎 Bono Fase 3)\n\n• Ronda 10 (👑 COMBATE DE CAMPEÓN): Campeón al azar (Azul, Lance, Máximo, Cintia o Rojo) — 2 Escoltas + 1 Insignia Foil al Nivel 10 MÁXIMO (Naturaleza aleatoria).\n  Recompensa: 💰 100 G  |  💎 25 Diamantes (+25 💎 Trofeo Campeón)"
			)
		if rules_header:
			rules_header.text = GameData.tr_text("⚖️ STADIUM RULES & GENERATION CRITERIA", "⚖️ REGLAS DEL STADIUM")
			rules_header.add_theme_color_override("font_color", Color(0.95, 0.75, 0.4))
		if rules_body:
			rules_body.text = GameData.tr_text(
				"• No 3v1 Battles: Rounds 1, 2 & 4 are 2v3 warmups; Rounds 3 and 5–10 are full 3v3 battles.\n• Aces & Upgrades: Rounds 7–9 feature a Lv.5 Gym-Foil Ace; Round 10 pits you against a League Champion whose signature Ace is MAX Lv.10 Foil with a random Nature (only the Ace is Foil).\n• Legendaries Banned in Rounds 1–9: Only non-legendary Pokémon appear before the Champion Match.\n• Party Persistence & Evolutions: HP & Status carry over; heal/shop and evolve at Camp between matches.\n• Daily Rewards: Stage clear bonuses are granted once per day; extra runs still grant KO Gold & Diamonds.",
				"• Cero combates 3v1: Rondas 1, 2 y 4 son dúos; Rondas 3 y 5–10 son combates completos 3v3.\n• Insignias con Upgrade: Rondas 7–9 incluyen un Insignia Foil (estilo Líder) en Nivel 5; la Ronda 10 enfrenta a un Campeón de la Liga con su Insignia Foil en Nivel 10 MÁXIMO y naturaleza aleatoria (solo el Insignia es Foil).\n• Sin Legendarios en Rondas 1–9: Solo aparecen Pokémon estándar antes del Campeón.\n• Persistencia y Evoluciones: El HP y estado se mantienen; cura, compra y evoluciona en el Campamento.\n• Recompensas Diarias: Los bonos de fase se reclaman 1 vez al día; runs adicionales siguen dando botín por KO."
			)
			
	stadium_guide_modal.visible = true

func _on_btn_championship_history_pressed() -> void:
	if not championship_history_modal or not championship_history_list:
		return
	for c in championship_history_list.get_children():
		c.queue_free()
	
	if btn_close_championship_history:
		btn_close_championship_history.text = GameData.tr_text("✖ Close History", "✖ Cerrar Historial")
	
	var hist_title = championship_history_modal.get_node_or_null("HistoryCard/Margin/HistoryVBox/HistoryTitle")
	if hist_title:
		hist_title.text = "🏆 " + GameData.tr_text("HALL OF FAME", "HALL OF FAME")
	var hist_sub = championship_history_modal.get_node_or_null("HistoryCard/Margin/HistoryVBox/HistorySubtitle")
	if hist_sub:
		hist_sub.text = GameData.tr_text("History of teams consecrated as League Champions", "Historial de equipos consagrados Campeones de la Liga")
	
	var hof = GameData.championship_hall_of_fame
	if hof.is_empty():
		var empty_lbl = Label.new()
		empty_lbl.text = GameData.tr_text(
			"📜 No records in the Hall of Fame yet.\nConquer the Championship League to register your legendary team!",
			"📜 No hay registros en el Hall of Fame todavía.\n¡Conquista la Liga de Campeonato para registrar tu equipo legendario!"
		)
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty_lbl.custom_minimum_size = Vector2(0, 160)
		empty_lbl.add_theme_font_size_override("font_size", 13)
		empty_lbl.add_theme_color_override("font_color", Color(0.65, 0.75, 0.85))
		championship_history_list.add_child(empty_lbl)
	else:
		# hof[0] es la victoria más reciente. Mostramos las más recientes primero con su correlativo correcto.
		for i in range(hof.size()):
			var entry = hof[i]
			var run_number = hof.size() - i
			var card_panel = PanelContainer.new()
			var card_sb = StyleBoxFlat.new()
			card_sb.bg_color = Color(0.08, 0.12, 0.18, 0.95)
			card_sb.border_color = Color(0.85, 0.68, 0.22, 0.9)
			card_sb.set_border_width_all(2)
			card_sb.set_corner_radius_all(8)
			card_panel.add_theme_stylebox_override("panel", card_sb)
			
			var m = MarginContainer.new()
			m.add_theme_constant_override("margin_left", 12)
			m.add_theme_constant_override("margin_right", 12)
			m.add_theme_constant_override("margin_top", 10)
			m.add_theme_constant_override("margin_bottom", 10)
			card_panel.add_child(m)
			
			var vbox = VBoxContainer.new()
			vbox.add_theme_constant_override("separation", 8)
			m.add_child(vbox)
			
			var header_hbox = HBoxContainer.new()
			var win_lbl = Label.new()
			win_lbl.text = "👑 " + GameData.tr_text("LEAGUE CHAMPION #%d", "CAMPEÓN DE LA LIGA #%d") % run_number
			win_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			win_lbl.add_theme_font_size_override("font_size", 14)
			win_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			header_hbox.add_child(win_lbl)
			
			var date_lbl = Label.new()
			date_lbl.text = str(entry.get("date", "----/--/--"))
			date_lbl.add_theme_font_size_override("font_size", 12)
			date_lbl.add_theme_color_override("font_color", Color(0.6, 0.75, 0.9))
			header_hbox.add_child(date_lbl)
			vbox.add_child(header_hbox)
			
			var hsep = HSeparator.new()
			vbox.add_child(hsep)
			
			var team_hbox = HBoxContainer.new()
			team_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
			team_hbox.add_theme_constant_override("separation", 10)
			
			var team_arr = entry.get("team", [])
			for pkmn_info in team_arr:
				var pid = int(pkmn_info.get("id", -1))
				var cat = GameData.pokemon_catalog.get(pid, {})
				var p_name = str(cat.get("name", pkmn_info.get("name", "Pokémon")))
				var held_item = str(pkmn_info.get("held_item", ""))
				var type_key = str(cat.get("type", "NORMAL")).to_upper()
				var theme = AssembledCardScript.TYPE_THEMES.get(type_key, AssembledCardScript.TYPE_THEMES["NORMAL"])
				
				# Contenedor estilizado de mini carta Pokémon
				var pkmn_panel = PanelContainer.new()
				var pkmn_sb = StyleBoxFlat.new()
				pkmn_sb.bg_color = theme["bg"]
				pkmn_sb.border_color = theme["border"]
				pkmn_sb.set_border_width_all(2)
				pkmn_sb.set_corner_radius_all(8)
				pkmn_panel.add_theme_stylebox_override("panel", pkmn_sb)
				pkmn_panel.custom_minimum_size = Vector2(108, 146)
				
				var pkmn_m = MarginContainer.new()
				pkmn_m.add_theme_constant_override("margin_left", 6)
				pkmn_m.add_theme_constant_override("margin_right", 6)
				pkmn_m.add_theme_constant_override("margin_top", 6)
				pkmn_m.add_theme_constant_override("margin_bottom", 6)
				pkmn_panel.add_child(pkmn_m)
				
				var pkmn_vbox = VBoxContainer.new()
				pkmn_vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
				pkmn_vbox.add_theme_constant_override("separation", 3)
				pkmn_m.add_child(pkmn_vbox)
				
				# 1. Cabecera de la mini carta: Icono de Tipo + Nombre
				var top_row = HBoxContainer.new()
				top_row.add_theme_constant_override("separation", 3)
				top_row.alignment = BoxContainer.ALIGNMENT_CENTER
				
				var type_ico = TextureRect.new()
				type_ico.custom_minimum_size = Vector2(14, 14)
				type_ico.texture = GameData.get_type_icon_texture(type_key)
				type_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				type_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				top_row.add_child(type_ico)
				
				var name_lbl = Label.new()
				name_lbl.text = p_name
				name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				name_lbl.add_theme_font_size_override("font_size", 10)
				name_lbl.add_theme_color_override("font_color", Color.WHITE)
				name_lbl.clip_text = true
				top_row.add_child(name_lbl)
				pkmn_vbox.add_child(top_row)
				
				# 2. Marco del arte con el sprite del Pokémon
				var art_frame = PanelContainer.new()
				var art_sb = StyleBoxFlat.new()
				art_sb.bg_color = theme["art_bg"]
				art_sb.border_color = theme["border"].lerp(Color.WHITE, 0.25)
				art_sb.set_border_width_all(1)
				art_sb.set_corner_radius_all(6)
				art_frame.add_theme_stylebox_override("panel", art_sb)
				art_frame.custom_minimum_size = Vector2(94, 76)
				art_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
				
				var art_center = CenterContainer.new()
				art_frame.add_child(art_center)
				
				var tex_rect = TextureRect.new()
				tex_rect.custom_minimum_size = Vector2(68, 68)
				tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				
				# Búsqueda de textura (desde el catálogo o guardado previo)
				var tex_file = str(cat.get("texture_path", cat.get("texture_file", "")))
				if tex_file == "":
					tex_file = str(pkmn_info.get("texture_path", pkmn_info.get("texture_file", pkmn_info.get("texture", ""))))
				if tex_file == "":
					var p_num = int(cat.get("pokedex_num", pid))
					if p_num > 0:
						tex_file = "%s.png" % str(p_num).pad_zeros(3)
				
				var pkmn_tex = GameData.get_pokemon_texture(tex_file)
				if pkmn_tex:
					tex_rect.texture = pkmn_tex
				art_center.add_child(tex_rect)
				pkmn_vbox.add_child(art_frame)
				
				# 3. Pie de la mini carta: Objeto equipado o HP
				if held_item != "":
					var item_row = HBoxContainer.new()
					item_row.alignment = BoxContainer.ALIGNMENT_CENTER
					item_row.add_theme_constant_override("separation", 3)
					
					var item_tex = GameData.get_item_texture(held_item)
					if item_tex:
						var item_ico = TextureRect.new()
						item_ico.custom_minimum_size = Vector2(13, 13)
						item_ico.texture = item_tex
						item_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
						item_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
						item_row.add_child(item_ico)
					
					var item_lbl = Label.new()
					item_lbl.text = GameData.get_item_display_name(held_item)
					item_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
					item_lbl.add_theme_font_size_override("font_size", 9)
					item_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
					item_lbl.clip_text = true
					item_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					item_row.add_child(item_lbl)
					pkmn_vbox.add_child(item_row)
				else:
					var hp_lbl = Label.new()
					var max_hp = int(cat.get("hp", pkmn_info.get("hp", 20)))
					hp_lbl.text = "💚 %d HP" % max_hp
					hp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
					hp_lbl.add_theme_font_size_override("font_size", 9)
					hp_lbl.add_theme_color_override("font_color", Color(0.75, 0.9, 1.0))
					pkmn_vbox.add_child(hp_lbl)
				
				team_hbox.add_child(pkmn_panel)
				
			vbox.add_child(team_hbox)
			championship_history_list.add_child(card_panel)
			
	championship_history_modal.visible = true

func _create_pokemon_panel_stylebox() -> StyleBox:
	return GameData.create_gba_frame_stylebox("", 14, 12, 0.96)

# --- SHOP EXPANSION: TABS, RECYCLING & HIDDEN SHOP ---
func _setup_shop_sections() -> void:
	if not shop_box or shop_tabs_row != null:
		return
		
	# 1. Update Title and Diamonds/Candies Header
	var title_node = shop_box.get_node_or_null("Title")
	if title_node is Label:
		title_node.text = "🏪 POKÉMON SHOP & EXCHANGE"
		title_node.add_theme_color_override("font_color", Color("#FFD700"))
		
	_update_shop_currencies()
	
	# 2. Insert Shop Navigation Tabs Row directly under shop_diamonds_lbl
	shop_tabs_row = HBoxContainer.new()
	shop_tabs_row.custom_minimum_size = Vector2(0, 42)
	shop_tabs_row.add_theme_constant_override("separation", 8)
	shop_tabs_row.alignment = BoxContainer.ALIGNMENT_CENTER
	
	btn_shop_tab_packs = Button.new()
	btn_shop_tab_packs.text = "📦 Booster Packs"
	btn_shop_tab_packs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_shop_tab_packs.custom_minimum_size = Vector2(0, 38)
	btn_shop_tab_packs.add_theme_font_size_override("font_size", 13)
	btn_shop_tab_packs.pressed.connect(func(): _switch_shop_tab("PACKS"))
	shop_tabs_row.add_child(btn_shop_tab_packs)
	
	btn_shop_tab_recycle = Button.new()
	btn_shop_tab_recycle.text = "♻️ Recycle Duplicates"
	btn_shop_tab_recycle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_shop_tab_recycle.custom_minimum_size = Vector2(0, 38)
	btn_shop_tab_recycle.add_theme_font_size_override("font_size", 13)
	btn_shop_tab_recycle.pressed.connect(func(): _switch_shop_tab("RECYCLE"))
	shop_tabs_row.add_child(btn_shop_tab_recycle)
	
	btn_shop_tab_hidden = Button.new()
	btn_shop_tab_hidden.text = "🔮 Hidden Shop"
	btn_shop_tab_hidden.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_shop_tab_hidden.custom_minimum_size = Vector2(0, 38)
	btn_shop_tab_hidden.add_theme_font_size_override("font_size", 13)
	btn_shop_tab_hidden.pressed.connect(func(): _switch_shop_tab("HIDDEN"))
	shop_tabs_row.add_child(btn_shop_tab_hidden)
	
	shop_box.add_child(shop_tabs_row)
	var dia_idx = shop_diamonds_lbl.get_index()
	shop_box.move_child(shop_tabs_row, dia_idx + 1)
	
	# 3. Create Packs Container, Regional Catalog & Detail Views
	packs_container = VBoxContainer.new()
	packs_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	packs_container.add_theme_constant_override("separation", 10)
	
	var pack_panel = shop_box.get_node_or_null("PackPanel")
	if pack_panel:
		shop_box.remove_child(pack_panel)
	if btn_open_pack:
		shop_box.remove_child(btn_open_pack)
		btn_open_pack.visible = false
		
	shop_box.add_child(packs_container)
	var tabs_idx = shop_tabs_row.get_index()
	shop_box.move_child(packs_container, tabs_idx + 1)
	
	_setup_packs_catalog_view()
	if pack_panel:
		_setup_pack_detail_panel(pack_panel)
		packs_container.add_child(pack_panel)
		pack_panel.visible = false
	
	# 4. Create Recycle Container
	recycle_container = VBoxContainer.new()
	recycle_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	recycle_container.add_theme_constant_override("separation", 8)
	recycle_container.visible = false
	
	# Header Card for Recycle
	var rec_header_card = PanelContainer.new()
	rec_header_card.add_theme_stylebox_override("panel", _create_pokemon_panel_stylebox())
	var rh_vbox = VBoxContainer.new()
	rh_vbox.add_theme_constant_override("separation", 4)
	
	var rh_title = Label.new()
	rh_title.text = "♻️ DUPLICATE RECYCLE CENTER"
	rh_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rh_title.add_theme_font_size_override("font_size", 14)
	rh_title.add_theme_color_override("font_color", Color("#FFD700"))
	rh_vbox.add_child(rh_title)
	
	var rh_desc = Label.new()
	rh_desc.text = "Recycle extra copies (stock > 1) to earn 🍬 Rare Candies!\nUse Candies to purchase missing cards in the 🔮 Hidden Shop."
	rh_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rh_desc.add_theme_font_size_override("font_size", 11)
	rh_desc.add_theme_color_override("font_color", Color("#E2E8F0"))
	rh_vbox.add_child(rh_desc)
	
	var rh_rates = Label.new()
	rh_rates.text = "Yield: Common (+1 🍬) • Rare (+5 🍬) • Epic (+15 🍬) • Legendary (+40 🍬)"
	rh_rates.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rh_rates.add_theme_font_size_override("font_size", 10)
	rh_rates.add_theme_color_override("font_color", Color("#81D4FA"))
	rh_vbox.add_child(rh_rates)
	rec_header_card.add_child(rh_vbox)
	recycle_container.add_child(rec_header_card)
	
	# Action bar with bulk recycle button
	var rec_action_bar = HBoxContainer.new()
	rec_action_bar.add_theme_constant_override("separation", 8)
	rec_action_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	
	btn_bulk_recycle = Button.new()
	btn_bulk_recycle.custom_minimum_size = Vector2(0, 44)
	btn_bulk_recycle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_bulk_recycle.text = "♻️ RECYCLE ALL DUPLICATES (+0 🍬)"
	btn_bulk_recycle.add_theme_font_size_override("font_size", 13)
	btn_bulk_recycle.add_theme_color_override("font_color", Color("#33FF77"))
	
	var sb_bulk_n = StyleBoxFlat.new()
	sb_bulk_n.bg_color = Color(0.08, 0.20, 0.14, 0.95)
	sb_bulk_n.border_color = Color("#2ecc71")
	sb_bulk_n.set_border_width_all(2)
	sb_bulk_n.set_corner_radius_all(6)
	sb_bulk_n.set_content_margin_all(8)
	btn_bulk_recycle.add_theme_stylebox_override("normal", sb_bulk_n)
	
	var sb_bulk_h = StyleBoxFlat.new()
	sb_bulk_h.bg_color = Color(0.12, 0.28, 0.20, 0.95)
	sb_bulk_h.border_color = Color("#58e89d")
	sb_bulk_h.set_border_width_all(2)
	sb_bulk_h.set_corner_radius_all(6)
	sb_bulk_h.set_content_margin_all(8)
	btn_bulk_recycle.add_theme_stylebox_override("hover", sb_bulk_h)
	
	btn_bulk_recycle.pressed.connect(_on_bulk_recycle_pressed)
	rec_action_bar.add_child(btn_bulk_recycle)
	recycle_container.add_child(rec_action_bar)
	
	# Scroll area for duplicate cards
	var rec_scroll = ScrollContainer.new()
	rec_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rec_scroll.custom_minimum_size = Vector2(0, 320)
	rec_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	
	recycle_scroll_list = VBoxContainer.new()
	recycle_scroll_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	recycle_scroll_list.add_theme_constant_override("separation", 6)
	rec_scroll.add_child(recycle_scroll_list)
	recycle_container.add_child(rec_scroll)
	
	# Empty duplicates message
	recycle_empty_lbl = Label.new()
	recycle_empty_lbl.text = "📦 No duplicate cards in your collection!\n\nAll your Pokémon cards currently have 1 copy (Stock x1).\nOpen Booster Packs to get duplicates and convert them into Rare Candies!"
	recycle_empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	recycle_empty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	recycle_empty_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	recycle_empty_lbl.add_theme_font_size_override("font_size", 13)
	recycle_empty_lbl.add_theme_color_override("font_color", Color("#94A3B8"))
	recycle_container.add_child(recycle_empty_lbl)
	
	shop_box.add_child(recycle_container)
	shop_box.move_child(recycle_container, tabs_idx + 2)
	
	# 5. Create Hidden Shop Container
	hidden_shop_container = VBoxContainer.new()
	hidden_shop_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hidden_shop_container.add_theme_constant_override("separation", 8)
	hidden_shop_container.visible = false
	
	# Header Card for Hidden Shop
	var hid_header_card = PanelContainer.new()
	hid_header_card.add_theme_stylebox_override("panel", _create_pokemon_panel_stylebox())
	var hh_vbox = VBoxContainer.new()
	hh_vbox.add_theme_constant_override("separation", 4)
	
	var hh_title = Label.new()
	hh_title.text = "🔮 SECRET RARE CANDY EXCHANGE"
	hh_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hh_title.add_theme_font_size_override("font_size", 14)
	hh_title.add_theme_color_override("font_color", Color("#FFD700"))
	hh_vbox.add_child(hh_title)
	
	var hh_desc = Label.new()
	hh_desc.text = "Craft & unlock any Pokémon card using 🍬 Rare Candies!"
	hh_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hh_desc.add_theme_font_size_override("font_size", 11)
	hh_desc.add_theme_color_override("font_color", Color("#E2E8F0"))
	hh_vbox.add_child(hh_desc)
	
	var hh_rates = Label.new()
	hh_rates.text = "Prices: Common (10 🍬) • Rare (50 🍬) • Epic (150 🍬) • Legendary (400 🍬)"
	hh_rates.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hh_rates.add_theme_font_size_override("font_size", 10)
	hh_rates.add_theme_color_override("font_color", Color("#81D4FA"))
	hh_vbox.add_child(hh_rates)
	hid_header_card.add_child(hh_vbox)
	hidden_shop_container.add_child(hid_header_card)
	
	# Region buttons row for Hidden Shop
	var hid_region_row = HBoxContainer.new()
	hid_region_row.name = "HiddenRegionRow"
	hid_region_row.alignment = BoxContainer.ALIGNMENT_CENTER
	hid_region_row.add_theme_constant_override("separation", 6)
	var hid_regions = [
		{"id": "KANTO", "label": "Kanto"},
		{"id": "JOHTO", "label": "Johto"},
		{"id": "HOENN", "label": "Hoenn"},
		{"id": "SINNOH", "label": "Sinnoh"},
		{"id": "ALL", "label": "All"}
	]
	hidden_region_buttons.clear()
	for reg in hid_regions:
		var btn_r = Button.new()
		btn_r.text = reg["label"]
		btn_r.custom_minimum_size = Vector2(96, 32)
		btn_r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_r.add_theme_font_size_override("font_size", 11)
		var rid = reg["id"]
		btn_r.pressed.connect(func(): _on_hidden_region_pressed(rid))
		hid_region_row.add_child(btn_r)
		hidden_region_buttons[rid] = btn_r
	hidden_shop_container.add_child(hid_region_row)
	
	# Filter buttons row
	var filter_scroll = ScrollContainer.new()
	filter_scroll.custom_minimum_size = Vector2(0, 36)
	filter_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	
	var filter_row = HBoxContainer.new()
	filter_row.add_theme_constant_override("separation", 6)
	filter_scroll.add_child(filter_row)
	
	var filters = [
		{"id": "ALL", "label": "All"},
		{"id": "MISSING", "label": "🔒 Missing"},
		{"id": "COMMON", "label": "Common"},
		{"id": "UNCOMMON", "label": "Uncommon"},
		{"id": "RARE", "label": "Rare"},
		{"id": "EPIC", "label": "Epic"},
		{"id": "LEGENDARY", "label": "Legendary"}
	]
	hidden_filter_buttons.clear()
	for f in filters:
		var btn_f = Button.new()
		btn_f.text = f["label"]
		btn_f.custom_minimum_size = Vector2(68, 30)
		btn_f.add_theme_font_size_override("font_size", 11)
		var fid = f["id"]
		btn_f.pressed.connect(func(): _on_hidden_filter_pressed(fid))
		filter_row.add_child(btn_f)
		hidden_filter_buttons[fid] = btn_f
		
	hidden_shop_container.add_child(filter_scroll)
	
	# Pagination Bar for Hidden Shop
	hidden_shop_pagination_bar = PanelContainer.new()
	hidden_shop_pagination_bar.name = "HiddenShopPaginationBar"
	var sb_hp = StyleBoxFlat.new()
	sb_hp.bg_color = Color(0.06, 0.08, 0.12, 0.95)
	sb_hp.border_color = Color(0.20, 0.30, 0.42, 0.8)
	sb_hp.set_border_width_all(1)
	sb_hp.set_corner_radius_all(6)
	sb_hp.content_margin_left = 6
	sb_hp.content_margin_right = 6
	sb_hp.content_margin_top = 4
	sb_hp.content_margin_bottom = 4
	hidden_shop_pagination_bar.add_theme_stylebox_override("panel", sb_hp)
	hidden_shop_pagination_bar.visible = false
	hidden_shop_container.add_child(hidden_shop_pagination_bar)
	
	# Scroll Area for Hidden Shop Catalog Grid
	var hid_scroll = ScrollContainer.new()
	hid_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hid_scroll.custom_minimum_size = Vector2(0, 320)
	hid_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	hidden_shop_scroll = hid_scroll
	
	var grid_margin = MarginContainer.new()
	grid_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid_margin.add_theme_constant_override("margin_left", 12)
	grid_margin.add_theme_constant_override("margin_right", 12)
	grid_margin.add_theme_constant_override("margin_top", 10)
	grid_margin.add_theme_constant_override("margin_bottom", 16)
	
	hidden_shop_grid = GridContainer.new()
	hidden_shop_grid.columns = 3
	hidden_shop_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hidden_shop_grid.add_theme_constant_override("h_separation", 14)
	hidden_shop_grid.add_theme_constant_override("v_separation", 16)
	grid_margin.add_child(hidden_shop_grid)
	hid_scroll.add_child(grid_margin)
	hidden_shop_container.add_child(hid_scroll)
	
	shop_box.add_child(hidden_shop_container)
	shop_box.move_child(hidden_shop_container, tabs_idx + 3)
	
	# Ensure ShopFeedbackLbl and BtnCloseShop remain at the very bottom
	if shop_feedback_lbl:
		shop_box.move_child(shop_feedback_lbl, -1)
	if btn_close_shop:
		shop_box.move_child(btn_close_shop, -1)
		
	_switch_shop_tab("PACKS")

func _switch_shop_tab(tab_name: String) -> void:
	if not GameData.tutorial_completed and GameData.tutorial_step == 1 and tab_name != "PACKS":
		if shop_feedback_lbl:
			shop_feedback_lbl.text = "⚠️ ¡Debes comprar tu primer sobre en la sección de Sobres!"
			shop_feedback_lbl.visible = true
		return
	shop_active_tab = tab_name
	if packs_container:
		packs_container.visible = (tab_name == "PACKS")
	if recycle_container:
		recycle_container.visible = (tab_name == "RECYCLE")
	if hidden_shop_container:
		hidden_shop_container.visible = (tab_name == "HIDDEN")
		
	var active_color = Color(1.3, 1.2, 0.4)
	var inactive_color = Color(0.8, 0.85, 0.9)
	if btn_shop_tab_packs:
		btn_shop_tab_packs.modulate = active_color if tab_name == "PACKS" else inactive_color
	if btn_shop_tab_recycle:
		btn_shop_tab_recycle.modulate = active_color if tab_name == "RECYCLE" else inactive_color
	if btn_shop_tab_hidden:
		btn_shop_tab_hidden.modulate = active_color if tab_name == "HIDDEN" else inactive_color
		
	_update_shop_currencies()
	if tab_name == "PACKS":
		var pack_panel = packs_container.get_node_or_null("PackPanel") if packs_container else null
		if pack_panel and pack_panel.visible:
			_update_shop_showcase_and_rates()
		else:
			if packs_catalog_view:
				_refresh_packs_catalog()
				packs_catalog_view.visible = true
			if pack_panel:
				pack_panel.visible = false
			_stop_showcase_timer()
			if packs_catalog_view and is_inside_tree():
				GameLocalizationScript.translate_node_tree(packs_catalog_view, GameData.get_current_language())
	elif tab_name == "RECYCLE":
		_stop_showcase_timer()
		_populate_recycle_view()
	elif tab_name == "HIDDEN":
		_stop_showcase_timer()
		_populate_hidden_shop_view()

func _populate_recycle_view() -> void:
	if not recycle_scroll_list or not recycle_empty_lbl:
		return
		
	for child in recycle_scroll_list.get_children():
		child.queue_free()
		
	var dupes = GameData.get_duplicate_cards()
	if dupes.is_empty():
		recycle_empty_lbl.visible = true
		if btn_bulk_recycle:
			btn_bulk_recycle.disabled = true
			btn_bulk_recycle.text = "♻️ RECYCLE ALL (0 Duplicates)"
		return
		
	recycle_empty_lbl.visible = false
	var total_extra = 0
	var total_candies = 0
	for d in dupes:
		total_extra += int(d.get("dupes_count", 0))
		total_candies += int(d.get("dupes_count", 0)) * int(d.get("candy_value", 1))
		
	if btn_bulk_recycle:
		btn_bulk_recycle.disabled = false
		btn_bulk_recycle.text = "♻️ RECYCLE ALL DUPLICATES (%d extra cards ➔ +%d 🍬)" % [total_extra, total_candies]
	
	for d in dupes:
		var cid = int(d.get("id", 0))
		var c_name = str(d.get("name", "PKMN"))
		var p_num = str(d.get("pokedex_num", "1")).pad_zeros(3)
		var r_str = str(d.get("rarity", "Common"))
		var r_info = GameData.get_rarity_display_info(r_str)
		var stock = int(d.get("stock", 1))
		var extras = int(d.get("dupes_count", stock - 1))
		var candy_val = int(d.get("candy_value", GameData.get_recycle_candy_value(r_str)))
		var type_str = str(d.get("type", "NORMAL")).to_upper()
		
		var row_panel = PanelContainer.new()
		var sb = StyleBoxFlat.new()
		sb.bg_color = Color(0.08, 0.11, 0.16, 0.95)
		sb.border_color = r_info.get("border", Color("#81D4FA"))
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(6)
		sb.set_content_margin_all(6)
		row_panel.add_theme_stylebox_override("panel", sb)
		
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		row_panel.add_child(hbox)
		
		# Thumbnail
		var tex_rect = TextureRect.new()
		tex_rect.custom_minimum_size = Vector2(48, 48)
		tex_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex_rect.texture = GameData.get_pokemon_texture(str(d.get("texture_path", "")))
		hbox.add_child(tex_rect)
		
		# Info VBox
		var info_vbox = VBoxContainer.new()
		info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vbox.add_theme_constant_override("separation", 2)
		hbox.add_child(info_vbox)
		
		var name_lbl = Label.new()
		name_lbl.text = "#%s %s" % [p_num, c_name]
		name_lbl.add_theme_font_size_override("font_size", 12)
		name_lbl.add_theme_color_override("font_color", Color.WHITE)
		info_vbox.add_child(name_lbl)
		
		var sub_lbl = Label.new()
		sub_lbl.text = "%s • %s" % [type_str, r_info.get("name", "Common")]
		sub_lbl.add_theme_font_size_override("font_size", 10)
		sub_lbl.add_theme_color_override("font_color", r_info.get("color", Color("#81D4FA")))
		info_vbox.add_child(sub_lbl)
		
		var stock_lbl = Label.new()
		stock_lbl.text = "Stock: x%d (1 preserved, %d extra)" % [stock, extras]
		stock_lbl.add_theme_font_size_override("font_size", 10)
		stock_lbl.add_theme_color_override("font_color", Color("#FFD700"))
		info_vbox.add_child(stock_lbl)
		
		# Action VBox
		var act_vbox = VBoxContainer.new()
		act_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		act_vbox.add_theme_constant_override("separation", 3)
		hbox.add_child(act_vbox)
		
		var yield_lbl = Label.new()
		yield_lbl.text = "+%d 🍬 each" % candy_val
		yield_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		yield_lbl.add_theme_font_size_override("font_size", 10)
		yield_lbl.add_theme_color_override("font_color", Color("#33FF77"))
		act_vbox.add_child(yield_lbl)
		
		var btn_row = HBoxContainer.new()
		btn_row.add_theme_constant_override("separation", 4)
		btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
		act_vbox.add_child(btn_row)
		
		var btn_rec_one = Button.new()
		btn_rec_one.custom_minimum_size = Vector2(75, 28)
		btn_rec_one.text = "Recycle 1"
		btn_rec_one.tooltip_text = "Recycle 1 duplicate copy (+%d 🍬)" % candy_val
		btn_rec_one.add_theme_font_size_override("font_size", 11)
		btn_rec_one.pressed.connect(func():
			if GameData.is_drag_scrolling():
				return
			_on_recycle_one_pressed(cid, c_name))
		btn_row.add_child(btn_rec_one)
		
		var btn_rec_all = Button.new()
		btn_rec_all.custom_minimum_size = Vector2(95, 28)
		if extras > 1:
			btn_rec_all.text = "Recycle All (%d)" % extras
			btn_rec_all.tooltip_text = "Recycle all %d duplicate copies (+%d 🍬)" % [extras, extras * candy_val]
		else:
			btn_rec_all.text = "Recycle All"
			btn_rec_all.tooltip_text = "Recycle 1 duplicate copy (+%d 🍬)" % candy_val
		btn_rec_all.add_theme_font_size_override("font_size", 11)
		btn_rec_all.add_theme_color_override("font_color", Color("#48e88b"))
		btn_rec_all.pressed.connect(func():
			if GameData.is_drag_scrolling():
				return
			_on_recycle_all_card_pressed(cid, c_name))
		btn_row.add_child(btn_rec_all)
		
		recycle_scroll_list.add_child(row_panel)

func _on_bulk_recycle_pressed() -> void:
	var res = GameData.recycle_all_duplicates()
	var count = int(res.get("recycled_count", 0))
	var earned = int(res.get("candies_earned", 0))
	if count > 0:
		GameData.play_combat_sfx("purchase")
		if shop_feedback_lbl:
			shop_feedback_lbl.text = "♻️ Successfully recycled all %d duplicate cards! Earned +%d 🍬 Rare Candies!" % [count, earned]
			shop_feedback_lbl.modulate = Color(0.3, 1.0, 0.4)
			shop_feedback_lbl.visible = true
	else:
		if shop_feedback_lbl:
			shop_feedback_lbl.text = "No duplicate cards to recycle."
			shop_feedback_lbl.modulate = Color(0.8, 0.8, 0.8)
			shop_feedback_lbl.visible = true
			
	_populate_recycle_view()
	_update_shop_currencies()
	_update_lobby_header_badge()

func _on_recycle_one_pressed(cid: int, card_name: String) -> void:
	var earned = GameData.recycle_card_copy(cid)
	if earned > 0:
		GameData.play_combat_sfx("purchase")
		if shop_feedback_lbl:
			shop_feedback_lbl.text = "♻️ Recycled 1 duplicate copy of %s! Earned +%d 🍬 Rare Candies!" % [card_name, earned]
			shop_feedback_lbl.modulate = Color(0.3, 1.0, 0.4)
			shop_feedback_lbl.visible = true
	_populate_recycle_view()
	_update_shop_currencies()
	_update_lobby_header_badge()

func _on_recycle_all_card_pressed(cid: int, card_name: String) -> void:
	var res = GameData.recycle_all_copies_of_card(cid)
	var count = int(res.get("recycled_count", 0))
	var earned = int(res.get("candies_earned", 0))
	if count > 0:
		GameData.play_combat_sfx("purchase")
		if shop_feedback_lbl:
			shop_feedback_lbl.text = "♻️ Recycled all %d duplicate copies of %s! Earned +%d 🍬 Rare Candies!" % [count, card_name, earned]
			shop_feedback_lbl.modulate = Color(0.3, 1.0, 0.4)
			shop_feedback_lbl.visible = true
	_populate_recycle_view()
	_update_shop_currencies()
	_update_lobby_header_badge()

func _on_hidden_region_pressed(rid: String) -> void:
	hidden_shop_region = rid
	hidden_shop_page = 0
	_populate_hidden_shop_view()

func _on_hidden_filter_pressed(fid: String) -> void:
	hidden_shop_filter = fid
	hidden_shop_page = 0
	for k in hidden_filter_buttons:
		var btn = hidden_filter_buttons[k]
		if k == fid:
			btn.modulate = Color(1.3, 1.2, 0.4)
		else:
			btn.modulate = Color(0.85, 0.85, 0.85)
	_populate_hidden_shop_view()

func _populate_hidden_shop_view() -> void:
	if not hidden_shop_grid:
		return
		
	for child in hidden_shop_grid.get_children():
		hidden_shop_grid.remove_child(child)
		child.queue_free()
		
	# Count cards per region for button labels (Only 4 official regions + ALL)
	var reg_counts = {"KANTO": 0, "JOHTO": 0, "HOENN": 0, "SINNOH": 0, "ALL": all_catalog_cards.size()}
	for c in all_catalog_cards:
		var cr = str(c.get("region", "Kanto")).strip_edges().to_upper()
		if cr == "":
			cr = "KANTO"
		if reg_counts.has(cr):
			reg_counts[cr] += 1
	var reg_labels = {"KANTO": "Kanto", "JOHTO": "Johto", "HOENN": "Hoenn", "SINNOH": "Sinnoh", "ALL": "All"}
	for rk in hidden_region_buttons:
		var rbtn: Button = hidden_region_buttons[rk]
		rbtn.text = "%s (%d)" % [reg_labels.get(rk, rk), reg_counts.get(rk, 0)]
		rbtn.modulate = Color(1.3, 1.2, 0.4) if rk == hidden_shop_region else Color(0.85, 0.85, 0.85)

	for k in hidden_filter_buttons:
		var btn = hidden_filter_buttons[k]
		btn.modulate = Color(1.3, 1.2, 0.4) if k == hidden_shop_filter else Color(0.85, 0.85, 0.85)

	var sorted_list = get_sorted_cards(all_catalog_cards, "DEX")
	var matching_cards: Array = []
	for card in sorted_list:
		if hidden_shop_region != "ALL":
			var card_reg = str(card.get("region", "Kanto")).strip_edges().to_upper()
			if card_reg == "":
				card_reg = "KANTO"
			if card_reg != hidden_shop_region:
				continue
		var cid = int(card.get("id", 0))
		var is_owned = GameData.is_pokemon_unlocked(cid)
		var r_str = str(card.get("rarity", "Common"))
		var r_low = r_str.strip_edges().to_lower()
		
		match hidden_shop_filter:
			"MISSING":
				if is_owned:
					continue
			"COMMON":
				if r_low != "common":
					continue
			"UNCOMMON":
				if not (r_low in ["uncommon", "poco común", "poco comun"]):
					continue
			"RARE":
				if r_low != "rare":
					continue
			"EPIC":
				if r_low != "epic":
					continue
			"LEGENDARY":
				if not (r_low in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]):
					continue
			"ALL", _:
				pass
		matching_cards.append(card)

	var total_cards = matching_cards.size()
	var total_pages = int(ceil(float(total_cards) / float(HIDDEN_SHOP_PER_PAGE)))
	if total_pages < 1:
		total_pages = 1
	hidden_shop_page = clampi(hidden_shop_page, 0, total_pages - 1)

	var start_idx = hidden_shop_page * HIDDEN_SHOP_PER_PAGE
	var end_idx = min(start_idx + HIDDEN_SHOP_PER_PAGE, total_cards)
	var page_cards = matching_cards.slice(start_idx, end_idx)

	_render_hidden_shop_pagination(total_cards, start_idx, end_idx, total_pages)

	for card in page_cards:
		var cid = int(card.get("id", 0))
		var is_owned = GameData.is_pokemon_unlocked(cid)
		var r_str = str(card.get("rarity", "Common"))
		var cost = GameData.get_hidden_shop_candy_cost(r_str)
		var stock = GameData.get_card_stock(cid)
		var r_info = GameData.get_rarity_display_info(r_str)
		var p_num = str(card.get("pokedex_num", "1")).pad_zeros(3)
		var c_name = str(card.get("short_name", card.get("name", "PKMN")))
		var type_str = str(card.get("type", "NORMAL")).to_upper()
		
		var card_panel = PanelContainer.new()
		card_panel.custom_minimum_size = Vector2(144, 205)
		card_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card_panel.mouse_filter = Control.MOUSE_FILTER_PASS
		
		var sb = StyleBoxFlat.new()
		sb.bg_color = Color(0.07, 0.09, 0.14, 0.95)
		sb.border_color = r_info.get("border", Color("#81D4FA"))
		sb.set_border_width_all(2 if is_owned else 1)
		sb.set_corner_radius_all(6)
		sb.set_content_margin_all(5)
		card_panel.add_theme_stylebox_override("panel", sb)
		
		var vbox = VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 2)
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		vbox.mouse_filter = Control.MOUSE_FILTER_PASS
		card_panel.add_child(vbox)
		
		# Name and Dex #
		var name_lbl = Label.new()
		name_lbl.text = "#%s %s" % [p_num, c_name]
		name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_lbl.add_theme_font_size_override("font_size", 10)
		name_lbl.add_theme_color_override("font_color", Color.WHITE)
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(name_lbl)
		
		# Thumbnail
		var tex_rect = TextureRect.new()
		tex_rect.custom_minimum_size = Vector2(68, 68)
		tex_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex_rect.texture = GameData.get_pokemon_texture(str(card.get("texture_path", "")))
		tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if not is_owned:
			tex_rect.modulate = Color(0.85, 0.85, 0.85, 0.85)
		vbox.add_child(tex_rect)
		
		# Type and Rarity
		var type_lbl = Label.new()
		type_lbl.text = "%s • %s" % [type_str, r_info.get("name", "Common")]
		type_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		type_lbl.add_theme_font_size_override("font_size", 8)
		type_lbl.add_theme_color_override("font_color", r_info.get("color", Color.WHITE))
		type_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(type_lbl)
		
		# Stock indicator
		var stock_lbl = Label.new()
		stock_lbl.text = "Stock: x%d" % stock if is_owned else "Status: Locked 🔒"
		stock_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stock_lbl.add_theme_font_size_override("font_size", 9)
		stock_lbl.add_theme_color_override("font_color", Color("#81C784") if is_owned else Color("#FFB74D"))
		stock_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(stock_lbl)
		
		# Buy button
		var btn_buy = Button.new()
		btn_buy.custom_minimum_size = Vector2(0, 28)
		btn_buy.add_theme_font_size_override("font_size", 10)
		btn_buy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_buy.mouse_filter = Control.MOUSE_FILTER_STOP
		
		if GameData.player_rare_candies < cost:
			btn_buy.disabled = true
			btn_buy.text = "🍬 %d Candies" % cost
			btn_buy.modulate = Color(0.7, 0.7, 0.7)
		else:
			btn_buy.disabled = false
			if is_owned:
				btn_buy.text = "📦 Copy (🍬 %d)" % cost
				btn_buy.modulate = Color(0.4, 0.9, 1.0)
			else:
				btn_buy.text = "✨ Unlock (🍬 %d)" % cost
				btn_buy.modulate = Color(0.3, 1.0, 0.5)
			btn_buy.pressed.connect(func():
				if GameData.is_drag_scrolling():
					return
				_on_buy_hidden_card_pressed(cid, c_name, cost)
			)
		vbox.add_child(btn_buy)
		
		hidden_shop_grid.add_child(card_panel)

func _render_hidden_shop_pagination(total_cards: int, start_idx: int, end_idx: int, total_pages: int) -> void:
	if not hidden_shop_pagination_bar:
		return
		
	if total_pages <= 1:
		hidden_shop_pagination_bar.visible = false
		return
	hidden_shop_pagination_bar.visible = true
		
	for c in hidden_shop_pagination_bar.get_children():
		c.queue_free()
		
	var bar_vbox = VBoxContainer.new()
	bar_vbox.add_theme_constant_override("separation", 3)
	bar_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hidden_shop_pagination_bar.add_child(bar_vbox)
		
	var nav_hbox = HBoxContainer.new()
	nav_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	nav_hbox.add_theme_constant_override("separation", 6)
	nav_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar_vbox.add_child(nav_hbox)
		
	var btn_prev = Button.new()
	btn_prev.text = "◀ Ant"
	btn_prev.custom_minimum_size = Vector2(56, 26)
	btn_prev.add_theme_font_size_override("font_size", 10)
	btn_prev.disabled = (hidden_shop_page <= 0)
	_apply_retro_button_style(btn_prev, Color(0.18, 0.24, 0.34), Color(0.28, 0.38, 0.52), btn_prev.disabled)
	btn_prev.pressed.connect(func():
		if hidden_shop_page > 0:
			hidden_shop_page -= 1
			_populate_hidden_shop_view()
			if hidden_shop_scroll:
				hidden_shop_scroll.scroll_vertical = 0
	)
	nav_hbox.add_child(btn_prev)
		
	var scroll_tabs = ScrollContainer.new()
	scroll_tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_tabs.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll_tabs.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll_tabs.custom_minimum_size = Vector2(0, 30)
		
	var tabs_hbox = HBoxContainer.new()
	tabs_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs_hbox.add_theme_constant_override("separation", 4)
	tabs_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_tabs.add_child(tabs_hbox)
	nav_hbox.add_child(scroll_tabs)
		
	for p in range(total_pages):
		var btn_p = Button.new()
		btn_p.text = "Pág %d" % (p + 1)
		btn_p.custom_minimum_size = Vector2(48, 24)
		btn_p.add_theme_font_size_override("font_size", 10)
		var is_active = (p == hidden_shop_page)
		if is_active:
			_apply_retro_button_style(btn_p, Color(0.65, 0.48, 0.12), Color(0.95, 0.78, 0.22), false)
			btn_p.modulate = Color(1.3, 1.25, 0.45)
		else:
			_apply_retro_button_style(btn_p, Color(0.16, 0.22, 0.30), Color(0.28, 0.38, 0.50), false)
			btn_p.modulate = Color(0.85, 0.85, 0.85)
		var page_num = p
		btn_p.pressed.connect(func():
			hidden_shop_page = page_num
			_populate_hidden_shop_view()
			if hidden_shop_scroll:
				hidden_shop_scroll.scroll_vertical = 0
		)
		tabs_hbox.add_child(btn_p)
		
	var btn_next = Button.new()
	btn_next.text = "Sig ▶"
	btn_next.custom_minimum_size = Vector2(56, 26)
	btn_next.add_theme_font_size_override("font_size", 10)
	btn_next.disabled = (hidden_shop_page >= total_pages - 1)
	_apply_retro_button_style(btn_next, Color(0.18, 0.24, 0.34), Color(0.28, 0.38, 0.52), btn_next.disabled)
	btn_next.pressed.connect(func():
		if hidden_shop_page < total_pages - 1:
			hidden_shop_page += 1
			_populate_hidden_shop_view()
			if hidden_shop_scroll:
				hidden_shop_scroll.scroll_vertical = 0
	)
	nav_hbox.add_child(btn_next)
		
	var info_lbl = Label.new()
	info_lbl.text = "Página %d de %d  (Mostrando %d - %d de %d cartas)" % [hidden_shop_page + 1, total_pages, start_idx + 1, end_idx, total_cards]
	info_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info_lbl.add_theme_font_size_override("font_size", 9)
	info_lbl.add_theme_color_override("font_color", Color("#90A4AE"))
	bar_vbox.add_child(info_lbl)

func _on_buy_hidden_card_pressed(cid: int, card_name: String, cost: int) -> void:
	var res = GameData.buy_card_from_hidden_shop(cid)
	if res.get("success", false):
		GameData.play_combat_sfx("purchase")
		if shop_feedback_lbl:
			shop_feedback_lbl.text = "🎉 Successfully purchased %s for 🍬 %d Rare Candies! (Stock: x%d)" % [card_name, cost, res.get("stock", 1)]
			shop_feedback_lbl.modulate = Color(0.3, 1.0, 0.4)
			shop_feedback_lbl.visible = true
		refresh_cards_data_from_catalog()
		_populate_hidden_shop_view()
		_update_shop_currencies()
		_update_lobby_header_badge()
	else:
		if shop_feedback_lbl:
			shop_feedback_lbl.text = "❌ %s" % res.get("message", "Could not complete purchase.")
			shop_feedback_lbl.modulate = Color(1.0, 0.4, 0.4)
			shop_feedback_lbl.visible = true

func _setup_packs_catalog_view() -> void:
	if packs_catalog_view != null:
		return
	packs_catalog_view = VBoxContainer.new()
	packs_catalog_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	packs_catalog_view.add_theme_constant_override("separation", 10)
	
	var cat_header = PanelContainer.new()
	cat_header.add_theme_stylebox_override("panel", _create_pokemon_panel_stylebox())
	var ch_vbox = VBoxContainer.new()
	ch_vbox.add_theme_constant_override("separation", 3)
	
	var ch_title = Label.new()
	ch_title.text = "📦 REGIONAL BOOSTER PACKS"
	ch_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ch_title.add_theme_font_size_override("font_size", 14)
	ch_title.add_theme_color_override("font_color", Color("#FFD700"))
	ch_vbox.add_child(ch_title)
	
	var ch_desc = Label.new()
	ch_desc.text = "Choose a Booster Pack to view cards, drop rates & showcases!"
	ch_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ch_desc.add_theme_font_size_override("font_size", 11)
	ch_desc.add_theme_color_override("font_color", Color("#E2E8F0"))
	ch_vbox.add_child(ch_desc)
	cat_header.add_child(ch_vbox)
	packs_catalog_view.add_child(cat_header)
	
	var scroll = ScrollContainer.new()
	scroll.name = "ScrollContainer"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 360)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	
	var list_vbox = VBoxContainer.new()
	list_vbox.name = "PacksListVBox"
	list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_vbox.add_theme_constant_override("separation", 10)
	
	for pid in ["kanto", "johto", "hoenn", "sinnoh", "overall"]:
		if GameData.BOOSTER_PACKS.has(pid):
			var p_info = GameData.BOOSTER_PACKS[pid]
			var pack_entry = _create_catalog_pack_card(pid, p_info)
			list_vbox.add_child(pack_entry)
		
	scroll.add_child(list_vbox)
	packs_catalog_view.add_child(scroll)
	packs_container.add_child(packs_catalog_view)

func _refresh_packs_catalog() -> void:
	if not packs_catalog_view:
		return
	var scroll = packs_catalog_view.find_child("ScrollContainer", true, false) as ScrollContainer
	if not scroll:
		return
	var list_vbox = scroll.get_node_or_null("PacksListVBox") as VBoxContainer
	if not list_vbox:
		return
	for child in list_vbox.get_children():
		child.queue_free()
	for pid in ["kanto", "johto", "hoenn", "sinnoh", "overall"]:
		if GameData.BOOSTER_PACKS.has(pid):
			var p_info = GameData.BOOSTER_PACKS[pid]
			var pack_entry = _create_catalog_pack_card(pid, p_info)
			list_vbox.add_child(pack_entry)
	if is_inside_tree():
		GameLocalizationScript.translate_node_tree(packs_catalog_view, GameData.get_current_language())

func _setup_pack_detail_panel(pack_panel: Control) -> void:
	var p_vbox = pack_panel.get_node_or_null("VBox")
	if not p_vbox:
		return
		
	var top_bar = HBoxContainer.new()
	top_bar.custom_minimum_size = Vector2(0, 32)
	top_bar.alignment = BoxContainer.ALIGNMENT_BEGIN
	
	btn_back_from_detail = Button.new()
	btn_back_from_detail.text = "⬅ Back to Packs"
	btn_back_from_detail.custom_minimum_size = Vector2(135, 30)
	btn_back_from_detail.add_theme_font_size_override("font_size", 12)
	btn_back_from_detail.add_theme_color_override("font_color", Color("#81D4FA"))
	
	var sb_back = StyleBoxFlat.new()
	sb_back.bg_color = Color(0.08, 0.12, 0.20, 0.95)
	sb_back.border_color = Color("#29B6F6")
	sb_back.set_border_width_all(1)
	sb_back.set_corner_radius_all(6)
	sb_back.set_content_margin_all(5)
	btn_back_from_detail.add_theme_stylebox_override("normal", sb_back)
	
	var sb_back_h = StyleBoxFlat.new()
	sb_back_h.bg_color = Color(0.12, 0.18, 0.28, 0.98)
	sb_back_h.border_color = Color("#81D4FA")
	sb_back_h.set_border_width_all(2)
	sb_back_h.set_corner_radius_all(6)
	sb_back_h.set_content_margin_all(5)
	btn_back_from_detail.add_theme_stylebox_override("hover", sb_back_h)
	
	btn_back_from_detail.pressed.connect(_back_to_packs_catalog)
	top_bar.add_child(btn_back_from_detail)
	
	p_vbox.add_child(top_bar)
	p_vbox.move_child(top_bar, 0)
	
	var header_row = p_vbox.get_node_or_null("PackHeaderRow")
	if header_row:
		if pack_art_texture:
			pack_art_texture.visible = false
			
		pack_detail_art_container = MarginContainer.new()
		pack_detail_art_container.custom_minimum_size = Vector2(124, 174)
		header_row.add_child(pack_detail_art_container)
		header_row.move_child(pack_detail_art_container, 0)
		
		var header_info = header_row.get_node_or_null("PackHeaderInfo")
		if header_info:
			var pack_price = header_info.get_node_or_null("PackPrice")
			if pack_price:
				pack_price.visible = false
				
			pack_detail_region_lbl = Label.new()
			pack_detail_region_lbl.add_theme_font_size_override("font_size", 11)
			pack_detail_region_lbl.add_theme_color_override("font_color", Color("#81D4FA"))
			header_info.add_child(pack_detail_region_lbl)
			header_info.move_child(pack_detail_region_lbl, 1)
			
			btn_small_cost_pack = Button.new()
			btn_small_cost_pack.text = "Cost: 10 💎"
			btn_small_cost_pack.custom_minimum_size = Vector2(130, 36)
			btn_small_cost_pack.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			btn_small_cost_pack.add_theme_font_size_override("font_size", 13)
			btn_small_cost_pack.add_theme_color_override("font_color", Color("#33FF77"))
			
			var sb_c_n = StyleBoxFlat.new()
			sb_c_n.bg_color = Color(0.08, 0.22, 0.14, 0.95)
			sb_c_n.border_color = Color("#2ecc71")
			sb_c_n.set_border_width_all(2)
			sb_c_n.set_corner_radius_all(6)
			sb_c_n.set_content_margin_all(6)
			btn_small_cost_pack.add_theme_stylebox_override("normal", sb_c_n)
			
			var sb_c_h = StyleBoxFlat.new()
			sb_c_h.bg_color = Color(0.12, 0.30, 0.20, 0.98)
			sb_c_h.border_color = Color("#58e89d")
			sb_c_h.set_border_width_all(2)
			sb_c_h.set_corner_radius_all(6)
			sb_c_h.set_content_margin_all(6)
			btn_small_cost_pack.add_theme_stylebox_override("hover", sb_c_h)
			
			btn_small_cost_pack.pressed.connect(_on_open_selected_pack_pressed)
			header_info.add_child(btn_small_cost_pack)

func _create_crimp_band(region_name: String, accent: Color, _is_top: bool, width: float, height: float, is_large: bool) -> Control:
	var band = PanelContainer.new()
	band.custom_minimum_size = Vector2(width, height)
	band.clip_contents = true
	
	var sb = StyleBoxFlat.new()
	sb.bg_color = accent.lerp(Color.WHITE, 0.35)
	sb.border_color = Color("#111827")
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(2)
	sb.content_margin_left = 2
	sb.content_margin_right = 2
	sb.content_margin_top = 0
	sb.content_margin_bottom = 0
	band.add_theme_stylebox_override("panel", sb)
	
	# Background crimp texture (subtle serrated ribs)
	var border_tex = GameData.get_booster_pack_border_texture()
	if border_tex:
		var bg_tex = TextureRect.new()
		bg_tex.texture = border_tex
		bg_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg_tex.stretch_mode = TextureRect.STRETCH_TILE
		bg_tex.modulate = Color(1.0, 1.0, 1.0, 0.25)
		band.add_child(bg_tex)
		
	# Region text replacing "Ruby/Sapphire/Emerald"
	var lbl = Label.new()
	lbl.text = region_name.to_upper()
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	lbl.add_theme_font_size_override("font_size", 8 if not is_large else 10)
	lbl.add_theme_color_override("font_color", Color("#111827"))
	lbl.add_theme_constant_override("outline_size", 1)
	lbl.add_theme_color_override("font_outline_color", accent.lerp(Color.WHITE, 0.7))
	band.add_child(lbl)
	
	return band

func _create_booster_pack_visual_widget(pack_id: String, is_large: bool = false) -> Control:
	var pack_info = GameData.BOOSTER_PACKS.get(pack_id, {})
	var accent: Color = pack_info.get("accent_color", Color("#FFD700"))
	var reg_name = str(pack_info.get("region", "Kanto"))
	var pack_tex = GameData.get_booster_pack_texture(pack_id)
	
	var w = 96 if not is_large else 124
	var h = 138 if not is_large else 174
	var crimp_h = 14 if not is_large else 16
	
	var pack_card = PanelContainer.new()
	pack_card.custom_minimum_size = Vector2(w, h)
	pack_card.clip_contents = true
	
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.05, 0.08, 0.98)
	sb.border_color = accent
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 2
	sb.content_margin_right = 2
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	pack_card.add_theme_stylebox_override("panel", sb)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 1)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pack_card.add_child(vbox)
	
	# Top crimped seal with region name (replaces "Ruby/Sapphire/Emerald")
	var top_crimp = _create_crimp_band(reg_name, accent, true, w - 4, crimp_h, is_large)
	vbox.add_child(top_crimp)
	
	# Artwork with dedicated booster pack packaging foil sheen
	var art_container = PanelContainer.new()
	art_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	art_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	art_container.clip_contents = true
	
	var art_rect = TextureRect.new()
	art_rect.texture = pack_tex
	art_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	art_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	art_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art_container.add_child(art_rect)
	
	# Dedicated booster pack foil shader (distinct from card foil)
	GameData.apply_booster_pack_foil_overlay(art_container, accent)
	vbox.add_child(art_container)
	
	# Bottom crimped seal with region name (replaces "Ruby/Sapphire/Emerald")
	var bot_crimp = _create_crimp_band(reg_name, accent, false, w - 4, crimp_h, is_large)
	vbox.add_child(bot_crimp)
	
	return pack_card

func _create_catalog_pack_card(pid: String, p_info: Dictionary) -> Control:
	var accent: Color = p_info.get("accent_color", Color("#FFD700"))
	var reg_name = p_info.get("region", "")
	var count = _get_region_card_count(reg_name)
	
	var card_panel = PanelContainer.new()
	card_panel.custom_minimum_size = Vector2(0, 146)
	card_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card_panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.08, 0.13, 0.95)
	sb.border_color = accent.lerp(Color.WHITE, 0.25)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	card_panel.add_theme_stylebox_override("panel", sb)
	
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 14)
	hbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	card_panel.add_child(hbox)
	
	# LEFT: Booster pack visual
	var pack_visual = _create_booster_pack_visual_widget(pid, false)
	pack_visual.custom_minimum_size = Vector2(96, 138)
	hbox.add_child(pack_visual)
	
	# RIGHT: Pack Data & Actions
	var info_vbox = VBoxContainer.new()
	info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info_vbox.add_theme_constant_override("separation", 4)
	hbox.add_child(info_vbox)
	
	var title_lbl = Label.new()
	title_lbl.text = p_info.get("name", "")
	title_lbl.add_theme_font_size_override("font_size", 15)
	title_lbl.add_theme_color_override("font_color", accent)
	info_vbox.add_child(title_lbl)
	
	var owned_count = _get_region_owned_card_count(reg_name)
	var reg_lbl = Label.new()
	reg_lbl.text = "%s = %d owned of %d cards." % [reg_name, owned_count, count]
	reg_lbl.add_theme_font_size_override("font_size", 11)
	reg_lbl.add_theme_color_override("font_color", Color("#90A4AE"))
	info_vbox.add_child(reg_lbl)
	
	var desc_lbl = Label.new()
	desc_lbl.text = p_info.get("desc", "")
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.max_lines_visible = 3
	desc_lbl.add_theme_font_size_override("font_size", 10)
	desc_lbl.add_theme_color_override("font_color", Color("#CFD8DC"))
	info_vbox.add_child(desc_lbl)
	
	var act_row = HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 10)
	act_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	info_vbox.add_child(act_row)
	
	var cost_lbl = Label.new()
	cost_lbl.text = "Cost: %d 💎" % p_info.get("cost", 10)
	cost_lbl.add_theme_font_size_override("font_size", 11)
	cost_lbl.add_theme_color_override("font_color", Color("#33FF77"))
	act_row.add_child(cost_lbl)
	
	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	act_row.add_child(spacer)
	
	var btn_inspect = Button.new()
	btn_inspect.text = "Inspect Pack ➡"
	btn_inspect.custom_minimum_size = Vector2(115, 30)
	btn_inspect.add_theme_font_size_override("font_size", 11)
	btn_inspect.add_theme_color_override("font_color", accent)
	
	var sb_n = StyleBoxFlat.new()
	sb_n.bg_color = Color(0.08, 0.12, 0.18, 0.95)
	sb_n.border_color = accent
	sb_n.set_border_width_all(1)
	sb_n.set_corner_radius_all(6)
	btn_inspect.add_theme_stylebox_override("normal", sb_n)
	
	var sb_h = StyleBoxFlat.new()
	sb_h.bg_color = Color(0.12, 0.18, 0.28, 0.98)
	sb_h.border_color = accent.lerp(Color.WHITE, 0.3)
	sb_h.set_border_width_all(2)
	sb_h.set_corner_radius_all(6)
	btn_inspect.add_theme_stylebox_override("hover", sb_h)
	
	btn_inspect.pressed.connect(func():
		if GameData.is_drag_scrolling():
			return
		_open_booster_pack_detail(pid)
	)
	act_row.add_child(btn_inspect)
	
	card_panel.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if GameData.is_drag_scrolling():
				return
			_open_booster_pack_detail(pid)
	)
	
	return card_panel

func _open_booster_pack_detail(pid: String) -> void:
	selected_booster_pack_id = pid
	if packs_catalog_view:
		packs_catalog_view.visible = false
	var pack_panel = packs_container.get_node_or_null("PackPanel") if packs_container else null
	if pack_panel:
		pack_panel.visible = true
	if btn_open_pack:
		btn_open_pack.visible = false
		
	_update_selected_pack_detail_ui()
	_update_shop_showcase_and_rates()
	if is_inside_tree() and pack_panel:
		GameLocalizationScript.translate_node_tree(pack_panel, GameData.get_current_language())

func _back_to_packs_catalog() -> void:
	if not GameData.tutorial_completed and GameData.tutorial_step == 1:
		if shop_feedback_lbl:
			shop_feedback_lbl.text = GameData.tr_text("⚠️ You must open the Kanto pack to continue the tutorial!", "⚠️ ¡Debes abrir el sobre de Kanto para continuar con el tutorial!")
			shop_feedback_lbl.visible = true
		return
	var pack_panel = packs_container.get_node_or_null("PackPanel") if packs_container else null
	if pack_panel:
		pack_panel.visible = false
	if btn_open_pack:
		btn_open_pack.visible = false
	if packs_catalog_view:
		_refresh_packs_catalog()
		packs_catalog_view.visible = true
	_stop_showcase_timer()
	if is_inside_tree() and packs_catalog_view:
		GameLocalizationScript.translate_node_tree(packs_catalog_view, GameData.get_current_language())

func _update_selected_pack_detail_ui() -> void:
	var p_info = GameData.BOOSTER_PACKS.get(selected_booster_pack_id, {})
	var reg_name = str(p_info.get("region", "Kanto"))
	var accent: Color = p_info.get("accent_color", Color("#FFD700"))
	var count = _get_region_card_count(reg_name)
	var owned_count = _get_region_owned_card_count(reg_name)
	
	var pack_panel = packs_container.get_node_or_null("PackPanel") if packs_container else null
	if not pack_panel:
		return
		
	var pack_title = pack_panel.find_child("PackTitle", true, false) as Label
	if pack_title:
		pack_title.text = p_info.get("name", "Booster Pack")
		pack_title.add_theme_color_override("font_color", accent)
		
	if pack_detail_region_lbl:
		pack_detail_region_lbl.text = "%s = %d owned of %d cards." % [reg_name, owned_count, count]
		pack_detail_region_lbl.add_theme_color_override("font_color", accent.lerp(Color.WHITE, 0.4))
		
	var pack_desc = pack_panel.find_child("PackDesc", true, false) as Label
	if pack_desc:
		pack_desc.text = p_info.get("desc", "")
		
	if btn_small_cost_pack:
		var cost = int(p_info.get("cost", 10))
		btn_small_cost_pack.text = "Cost: %d 💎" % cost
		btn_small_cost_pack.disabled = (GameData.player_diamonds < cost)
		
	if pack_detail_art_container:
		for c in pack_detail_art_container.get_children():
			pack_detail_art_container.remove_child(c)
			c.queue_free()
		var visual = _create_booster_pack_visual_widget(selected_booster_pack_id, true)
		pack_detail_art_container.add_child(visual)

func _get_region_card_count(region_name: String) -> int:
	var reg_lower = region_name.strip_edges().to_lower()
	if reg_lower in ["overall", "all", "todas"]:
		return GameData.all_pokemon_ids.size()
	var count = 0
	for pid in GameData.all_pokemon_ids:
		var d = GameData.pokemon_catalog.get(pid, {})
		if str(d.get("region", "")).strip_edges().to_lower() == reg_lower:
			count += 1
	return count

func _get_region_owned_card_count(region_name: String) -> int:
	var reg_lower = region_name.strip_edges().to_lower()
	var owned = 0
	if reg_lower in ["overall", "all", "todas"]:
		for pid in GameData.all_pokemon_ids:
			if GameData.is_pokemon_unlocked(pid):
				owned += 1
		return owned
	for pid in GameData.all_pokemon_ids:
		var d = GameData.pokemon_catalog.get(pid, {})
		if str(d.get("region", "")).strip_edges().to_lower() == reg_lower:
			if GameData.is_pokemon_unlocked(pid):
				owned += 1
	return owned

func _on_open_selected_pack_pressed() -> void:
	var p_info = GameData.BOOSTER_PACKS.get(selected_booster_pack_id, {})
	var cost = int(p_info.get("cost", BOOSTER_PACK_COST))
	if GameData.player_diamonds < cost:
		if shop_feedback_lbl:
			shop_feedback_lbl.text = "❌ Not enough Diamonds! Requires 💎 %d Diamonds. Complete Tournament phases to earn Diamonds." % cost
			shop_feedback_lbl.visible = true
		return
		
	var opened = GameData.open_booster_pack(selected_booster_pack_id, cost)
	if opened.is_empty():
		return
	if not GameData.tutorial_completed and GameData.tutorial_step == 1:
		GameData.tutorial_step = 2
		GameData.save_profile()
	refresh_cards_data_from_catalog()
	_update_lobby_header_badge()
	_update_shop_currencies()
	_show_pack_reveal_ui(opened)

func _on_shop_pressed() -> void:
	if shop_feedback_lbl:
		shop_feedback_lbl.text = ""
	_update_shop_currencies()
	if btn_open_pack:
		btn_open_pack.text = "✨ OPEN BOOSTER PACK (💎 %d Diamonds)" % BOOSTER_PACK_COST
		btn_open_pack.disabled = (GameData.player_diamonds < BOOSTER_PACK_COST)
	
	if pack_reveal_box:
		pack_reveal_box.visible = false
	if pack_showoff_box:
		pack_showoff_box.visible = false
		showoff_timer_token += 1
	shop_box.visible = true
	shop_modal.visible = true
	if not GameData.tutorial_completed and GameData.tutorial_step == 1:
		_switch_shop_tab("PACKS")
		_open_booster_pack_detail("kanto")
		if shop_feedback_lbl:
			shop_feedback_lbl.text = "🎁 ¡Toca 'Cost: 10 💎' abajo para abrir tu primer sobre con tus 25 Diamantes!"
			shop_feedback_lbl.visible = true
	else:
		_switch_shop_tab(shop_active_tab)

func _update_shop_showcase_and_rates() -> void:
	var p_info = GameData.BOOSTER_PACKS.get(selected_booster_pack_id, {})
	var reg_name = str(p_info.get("region", "Kanto"))

	# 1. Booster Pack Visual
	if pack_detail_art_container and pack_detail_art_container.get_child_count() == 0:
		var visual = _create_booster_pack_visual_widget(selected_booster_pack_id, true)
		pack_detail_art_container.add_child(visual)

	# 2. Rarity Drop Rates Grid
	if rates_grid:
		for child in rates_grid.get_children():
			child.queue_free()
		var rates = GameData.get_booster_rarity_rates(reg_name)
		for r in rates:
			var item_box = HBoxContainer.new()
			item_box.add_theme_constant_override("separation", 6)
			
			var stars_lbl = Label.new()
			stars_lbl.text = str(r["stars"])
			stars_lbl.add_theme_font_size_override("font_size", 11)
			stars_lbl.add_theme_color_override("font_color", r["color"])
			item_box.add_child(stars_lbl)
			
			var rate_lbl = Label.new()
			rate_lbl.text = "%s: %.1f%%" % [r["name"], r["percent"]]
			rate_lbl.add_theme_font_size_override("font_size", 11)
			rate_lbl.add_theme_color_override("font_color", r["color"])
			item_box.add_child(rate_lbl)
			
			rates_grid.add_child(item_box)

	# 3. Featured Showcase Cards (Rotating Epic & Legendary Foils for this region)
	if showcase_header:
		showcase_header.text = "✨ FEATURED FOIL CARDS (EPIC & LEGENDARY - %s):" % reg_name.to_upper()
	showcase_legendary_queue.clear()
	showcase_epic_queue.clear()
	showcase_cycle_count = 0
	_rotate_showcase_cards(false)
	_start_showcase_timer()

func _setup_showcase_timer() -> void:
	if not showcase_timer:
		showcase_timer = Timer.new()
		showcase_timer.name = "ShowcaseRotationTimer"
		showcase_timer.wait_time = SHOWCASE_ROTATION_INTERVAL
		showcase_timer.one_shot = false
		showcase_timer.autostart = false
		showcase_timer.timeout.connect(_on_showcase_timer_timeout)
		add_child(showcase_timer)

func _start_showcase_timer() -> void:
	if showcase_timer and shop_modal and shop_modal.visible and shop_active_tab == "PACKS":
		if showcase_timer.is_stopped():
			showcase_timer.start(SHOWCASE_ROTATION_INTERVAL)

func _stop_showcase_timer() -> void:
	if showcase_timer and not showcase_timer.is_stopped():
		showcase_timer.stop()

func _on_showcase_timer_timeout() -> void:
	if not shop_modal or not shop_modal.visible or shop_active_tab != "PACKS" or (pack_reveal_box and pack_reveal_box.visible) or (pack_showoff_box and pack_showoff_box.visible):
		_stop_showcase_timer()
		return
	if showcase_is_animating:
		return
	_rotate_showcase_cards(true)

func _rotate_showcase_cards(animated: bool = true) -> void:
	if not showcase_row:
		return
	if animated and is_inside_tree() and showcase_row.is_visible_in_tree():
		showcase_is_animating = true
		var tween = create_tween()
		tween.tween_property(showcase_row, "modulate:a", 0.0, 0.25)
		tween.tween_callback(func():
			_populate_showcase_cards()
		)
		tween.tween_property(showcase_row, "modulate:a", 1.0, 0.25)
		tween.tween_callback(func():
			showcase_is_animating = false
		)
	else:
		showcase_row.modulate.a = 1.0
		_populate_showcase_cards()

func _populate_showcase_cards() -> void:
	if not showcase_row:
		return
	for child in showcase_row.get_children():
		showcase_row.remove_child(child)
		child.queue_free()
		
	var trio = _get_next_showcase_trio()
	for pid in trio:
		var d = GameData.pokemon_catalog.get(pid, {})
		if d.is_empty():
			continue
		var showcase_card = _create_showcase_card_node(d)
		showcase_row.add_child(showcase_card)

func _refill_showcase_queues_if_needed() -> void:
	var p_info = GameData.BOOSTER_PACKS.get(selected_booster_pack_id, {})
	var reg_name = str(p_info.get("region", "Kanto")).strip_edges().to_lower()
	
	if showcase_legendary_queue.size() < 3:
		var l_ids: Array[int] = []
		for pid in GameData.all_pokemon_ids:
			var d = GameData.pokemon_catalog.get(pid, {})
			if reg_name in ["all", "overall", "todas"] or str(d.get("region", "")).strip_edges().to_lower() == reg_name:
				var r = str(d.get("rarity", "")).strip_edges().to_lower()
				if r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]:
					l_ids.append(pid)
		if l_ids.is_empty():
			for pid in GameData.all_pokemon_ids:
				var d = GameData.pokemon_catalog.get(pid, {})
				var r = str(d.get("rarity", "")).strip_edges().to_lower()
				if r in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]:
					l_ids.append(pid)
		l_ids.shuffle()
		showcase_legendary_queue.append_array(l_ids)
		
	if showcase_epic_queue.size() < 3:
		var e_ids: Array[int] = []
		for pid in GameData.all_pokemon_ids:
			var d = GameData.pokemon_catalog.get(pid, {})
			if reg_name in ["all", "overall", "todas"] or str(d.get("region", "")).strip_edges().to_lower() == reg_name:
				var r = str(d.get("rarity", "")).strip_edges().to_lower()
				if r in ["epic", "epica", "epico", "sr", "super rare"]:
					e_ids.append(pid)
		if e_ids.is_empty():
			for pid in GameData.all_pokemon_ids:
				var d = GameData.pokemon_catalog.get(pid, {})
				var r = str(d.get("rarity", "")).strip_edges().to_lower()
				if r in ["epic", "epica", "epico", "sr", "super rare"]:
					e_ids.append(pid)
		e_ids.shuffle()
		showcase_epic_queue.append_array(e_ids)

func _get_next_showcase_trio() -> Array[int]:
	_refill_showcase_queues_if_needed()
	showcase_cycle_count += 1
	var trio: Array[int] = []
	
	# Rotación garantizada de solo épicas y legendarias:
	# - Ciclo 1 y cada 5: Trío Legendario (3 Legendarios)
	# - Cada 5 con offset 3: Trío Épico (3 Épicos)
	# - Resto de ciclos: 1 Legendario + 2 Épicos
	if showcase_cycle_count % 5 == 1 and showcase_legendary_queue.size() >= 3:
		for i in range(3):
			if not showcase_legendary_queue.is_empty():
				trio.append(showcase_legendary_queue.pop_front())
	elif showcase_cycle_count % 5 == 3 and showcase_epic_queue.size() >= 3:
		for i in range(3):
			if not showcase_epic_queue.is_empty():
				trio.append(showcase_epic_queue.pop_front())
	else:
		if not showcase_legendary_queue.is_empty():
			trio.append(showcase_legendary_queue.pop_front())
		while trio.size() < 3 and not showcase_epic_queue.is_empty():
			trio.append(showcase_epic_queue.pop_front())
			
	trio.shuffle()
	return trio

func _create_showcase_card_node(d: Dictionary) -> Control:
	var cid = int(d.get("id", 0))
	var p_num = str(d.get("pokedex_num", "1")).pad_zeros(3)
	var r_info = GameData.get_rarity_display_info(str(d.get("rarity", "Legendary")))
	var type_key = str(d.get("type", "NORMAL")).to_upper()
	
	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(104, 142)
	panel.clip_contents = true
	
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.08, 0.13, 0.95)
	sb.border_color = r_info.get("border", Color("#FFE066"))
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 4
	sb.content_margin_right = 4
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	panel.add_theme_stylebox_override("panel", sb)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)
	
	# Stars
	var stars_lbl = Label.new()
	stars_lbl.text = str(r_info.get("stars", "⭐⭐⭐⭐"))
	stars_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stars_lbl.add_theme_font_size_override("font_size", 9)
	stars_lbl.add_theme_color_override("font_color", r_info.get("color", Color("#FFD700")))
	vbox.add_child(stars_lbl)
	
	# Artwork
	var tex_rect = TextureRect.new()
	tex_rect.custom_minimum_size = Vector2(80, 80)
	tex_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex = GameData.get_pokemon_texture(str(d.get("texture_path", "")))
	tex_rect.texture = tex
	vbox.add_child(tex_rect)
	
	# Name & Dex #
	var name_lbl = Label.new()
	name_lbl.text = "#%s %s" % [p_num, d.get("name", "")]
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.add_theme_font_size_override("font_size", 10)
	name_lbl.add_theme_color_override("font_color", Color.WHITE)
	vbox.add_child(name_lbl)
	
	# Type & Rarity
	var sub_lbl = Label.new()
	sub_lbl.text = "%s • %s" % [type_key, r_info.get("name", "Legendary")]
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.add_theme_font_size_override("font_size", 8)
	sub_lbl.add_theme_color_override("font_color", r_info.get("color", Color("#FFD700")))
	vbox.add_child(sub_lbl)
	
	# Efecto Foil Holográfico según rareza (Epic o Legendary)
	GameData.apply_foil_overlay(panel, str(d.get("rarity", "Legendary")))
	
	return panel

func _on_open_pack_pressed() -> void:
	_on_open_selected_pack_pressed()

func _get_pack_card_rarity_rank(card: Dictionary) -> int:
	var r_str = str(card.get("rarity", "Common"))
	var r_info = GameData.get_rarity_display_info(r_str)
	var r_name = str(r_info.get("name", r_str)).strip_edges().to_lower()
	if r_name in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]:
		return 2
	if r_name in ["epic", "epica", "épica", "epico", "sr", "super rare"]:
		return 1
	return 0

func _order_pack_cards_for_reveal(cards: Array) -> Array:
	var normal_cards: Array = []
	var epic_cards: Array = []
	var legendary_cards: Array = []
	for c in cards:
		var rank = _get_pack_card_rarity_rank(c) if c is Dictionary else 0
		if rank == 2:
			legendary_cards.append(c)
		elif rank == 1:
			epic_cards.append(c)
		else:
			normal_cards.append(c)
	var ordered: Array = []
	ordered.append_array(normal_cards)
	ordered.append_array(epic_cards)
	ordered.append_array(legendary_cards)
	return ordered

func _show_pack_reveal_ui(cards: Array) -> void:
	_stop_showcase_timer()
	var ordered_cards = _order_pack_cards_for_reveal(cards)
	current_showoff_cards = ordered_cards
	_start_pack_showoff(ordered_cards)

func _start_pack_showoff(cards: Array) -> void:
	if not pack_showoff_box:
		_create_pack_showoff_container()
		
	_pack_has_epic = false
	_pack_has_legendary = false
	for c in cards:
		var rk = _get_pack_card_rarity_rank(c) if c is Dictionary else 0
		if rk == 2:
			_pack_has_legendary = true
		elif rk == 1:
			_pack_has_epic = true
		
	if shop_modal:
		shop_modal.visible = true
	if pack_reveal_box:
		pack_reveal_box.visible = false
	shop_box.visible = false
	pack_showoff_box.visible = true
	
	# Highlight inicial de suspenso si el sobre trae Épica o Legendaria (reservadas al final)
	if _pack_has_legendary:
		GameData.play_combat_sfx("power_up")
	elif _pack_has_epic:
		GameData.play_combat_sfx("pick")
	
	_display_showoff_card(0)

func _create_pack_showoff_container() -> void:
	pack_showoff_box = Control.new()
	pack_showoff_box.name = "PackShowoffBox"
	pack_showoff_box.layout_mode = 1
	pack_showoff_box.anchors_preset = Control.PRESET_FULL_RECT
	pack_showoff_box.offset_left = 12
	pack_showoff_box.offset_top = 20
	pack_showoff_box.offset_right = -12
	pack_showoff_box.offset_bottom = -16
	shop_modal.add_child(pack_showoff_box)
	
	# Background transparent clickable area to advance
	var bg_tap_btn = Button.new()
	bg_tap_btn.layout_mode = 1
	bg_tap_btn.anchors_preset = Control.PRESET_FULL_RECT
	bg_tap_btn.flat = true
	var sb_empty = StyleBoxEmpty.new()
	bg_tap_btn.add_theme_stylebox_override("normal", sb_empty)
	bg_tap_btn.add_theme_stylebox_override("pressed", sb_empty)
	bg_tap_btn.add_theme_stylebox_override("hover", sb_empty)
	bg_tap_btn.add_theme_stylebox_override("focus", sb_empty)
	bg_tap_btn.pressed.connect(_on_showoff_next_pressed)
	pack_showoff_box.add_child(bg_tap_btn)
	
	var main_vbox = VBoxContainer.new()
	main_vbox.layout_mode = 1
	main_vbox.anchors_preset = Control.PRESET_FULL_RECT
	main_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	main_vbox.add_theme_constant_override("separation", 10)
	main_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	pack_showoff_box.add_child(main_vbox)
	
	# Top bar: Pack title / Card counter & SKIP button
	var top_bar = HBoxContainer.new()
	top_bar.custom_minimum_size = Vector2(0, 36)
	top_bar.mouse_filter = Control.MOUSE_FILTER_PASS
	top_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	main_vbox.add_child(top_bar)
	
	showoff_count_lbl = Label.new()
	showoff_count_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	showoff_count_lbl.text = "Card 1 of 6"
	showoff_count_lbl.add_theme_font_size_override("font_size", 14)
	showoff_count_lbl.add_theme_color_override("font_color", Color("#B0BEC5"))
	top_bar.add_child(showoff_count_lbl)
	
	btn_showoff_skip = Button.new()
	btn_showoff_skip.text = "⏭ SKIP"
	btn_showoff_skip.custom_minimum_size = Vector2(90, 32)
	btn_showoff_skip.add_theme_font_size_override("font_size", 12)
	_apply_retro_button_style(btn_showoff_skip, Color(0.20, 0.25, 0.35), Color(0.40, 0.50, 0.65), false)
	btn_showoff_skip.pressed.connect(_on_showoff_skip_pressed)
	top_bar.add_child(btn_showoff_skip)
	
	# Pill de alerta/highlight cuando el sobre contiene Épica o Legendaria (al final de la cola)
	showoff_hype_pill = PanelContainer.new()
	showoff_hype_pill.name = "ShowoffHypePill"
	showoff_hype_pill.visible = false
	showoff_hype_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	showoff_hype_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	showoff_hype_lbl = Label.new()
	showoff_hype_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	showoff_hype_lbl.add_theme_font_size_override("font_size", 12)
	showoff_hype_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	showoff_hype_pill.add_child(showoff_hype_lbl)
	main_vbox.add_child(showoff_hype_pill)
	
	# Banner superior dinámico según rareza
	showoff_banner_lbl = Label.new()
	showoff_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	showoff_banner_lbl.add_theme_font_size_override("font_size", 18)
	showoff_banner_lbl.add_theme_color_override("font_color", Color("#FFD700"))
	showoff_banner_lbl.custom_minimum_size = Vector2(0, 28)
	main_vbox.add_child(showoff_banner_lbl)
	
	# Contenedor central de la carta destacada
	var card_center_box = CenterContainer.new()
	card_center_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card_center_box.mouse_filter = Control.MOUSE_FILTER_PASS
	main_vbox.add_child(card_center_box)
	
	showoff_card_container = PanelContainer.new()
	showoff_card_container.custom_minimum_size = Vector2(230, 350)
	showoff_card_container.pivot_offset = Vector2(115, 175) # Centrado para tweens de escala
	card_center_box.add_child(showoff_card_container)
	
	# Contenido de la carta
	var card_vbox = VBoxContainer.new()
	card_vbox.add_theme_constant_override("separation", 5)
	card_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	showoff_card_container.add_child(card_vbox)
	
	showoff_status_badge = Label.new()
	showoff_status_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	showoff_status_badge.add_theme_font_size_override("font_size", 12)
	card_vbox.add_child(showoff_status_badge)
	
	showoff_thumb = TextureRect.new()
	showoff_thumb.custom_minimum_size = Vector2(190, 160)
	showoff_thumb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	showoff_thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	showoff_thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	card_vbox.add_child(showoff_thumb)
	
	showoff_name_lbl = Label.new()
	showoff_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	showoff_name_lbl.add_theme_font_size_override("font_size", 16)
	showoff_name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card_vbox.add_child(showoff_name_lbl)
	
	showoff_type_lbl = Label.new()
	showoff_type_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	showoff_type_lbl.add_theme_font_size_override("font_size", 12)
	card_vbox.add_child(showoff_type_lbl)
	
	showoff_stats_lbl = Label.new()
	showoff_stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	showoff_stats_lbl.add_theme_font_size_override("font_size", 11)
	showoff_stats_lbl.add_theme_color_override("font_color", Color("#B0BEC5"))
	card_vbox.add_child(showoff_stats_lbl)
	
	# Barra inferior: Botón "Next Card ➡️"
	btn_showoff_next = Button.new()
	btn_showoff_next.text = "Next Card ➡️"
	btn_showoff_next.custom_minimum_size = Vector2(0, 44)
	btn_showoff_next.add_theme_font_size_override("font_size", 14)
	_apply_retro_button_style(btn_showoff_next, Color(0.12, 0.40, 0.22), Color(0.20, 0.70, 0.35), false)
	btn_showoff_next.pressed.connect(_on_showoff_next_pressed)
	main_vbox.add_child(btn_showoff_next)
	
	# Flash overlay para highlight dramático al revelar Épica o Legendaria
	showoff_flash_rect = ColorRect.new()
	showoff_flash_rect.name = "ShowoffFlashRect"
	showoff_flash_rect.layout_mode = 1
	showoff_flash_rect.anchors_preset = Control.PRESET_FULL_RECT
	showoff_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	showoff_flash_rect.color = Color(1.0, 0.85, 0.2, 0.0)
	pack_showoff_box.add_child(showoff_flash_rect)

func _display_showoff_card(index: int) -> void:
	if index >= current_showoff_cards.size():
		_finish_pack_showoff()
		return
		
	current_showoff_index = index
	var card = current_showoff_cards[index]
	var r_str = str(card.get("rarity", "Common"))
	var r_info = GameData.get_rarity_display_info(r_str)
	var r_name = str(r_info.get("name", "Common")).to_lower()
	var is_new = card.get("is_new", false)
	var stock = card.get("stock", GameData.get_card_stock(int(card.get("id", 0))))
	
	var border_color = Color("#78909C")
	var border_width = 2
	var bg_color = Color("#0b0f17")
	var banner_text = "Common Card"
	var banner_color = Color("#90A4AE")
	var banner_font_size = 13
	var auto_delay = 2.0
	
	if r_name in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]:
		border_color = Color("#FFD700")
		border_width = 5
		bg_color = Color(0.14, 0.11, 0.04, 0.98)
		banner_text = "👑✨ LEGENDARY PULL! ✨👑"
		banner_color = Color("#FFD700")
		banner_font_size = 20
		auto_delay = 4.0
	elif r_name in ["epic", "epica", "epico", "sr", "super rare"]:
		border_color = Color("#E040FB")
		border_width = 4
		bg_color = Color(0.13, 0.05, 0.18, 0.98)
		banner_text = "🌟 EPIC DISCOVERY! 🌟"
		banner_color = Color("#E040FB")
		banner_font_size = 18
		auto_delay = 3.2
	elif r_name in ["rare", "rara", "raro", "r"]:
		border_color = Color("#00E5FF")
		border_width = 3
		bg_color = Color(0.05, 0.11, 0.18, 0.98)
		banner_text = "✨ RARE POKÉMON! ✨"
		banner_color = Color("#00E5FF")
		banner_font_size = 16
		auto_delay = 2.6
	elif r_name in ["uncommon", "poco comun", "poco común"]:
		border_color = Color("#81D4FA")
		border_width = 2
		bg_color = Color(0.08, 0.10, 0.15, 0.98)
		banner_text = "⭐ Uncommon Card"
		banner_color = Color("#81D4FA")
		banner_font_size = 14
		auto_delay = 2.2
		
	var sb = StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border_color
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(8)
	var card_rank = _get_pack_card_rarity_rank(card)
	if card_rank == 2:
		sb.shadow_color = Color(1.0, 0.82, 0.15, 0.72)
		sb.shadow_size = 26
	elif card_rank == 1:
		sb.shadow_color = Color(0.88, 0.25, 0.98, 0.65)
		sb.shadow_size = 20
	showoff_card_container.add_theme_stylebox_override("panel", sb)
	
	# Actualizar Pill de highlight de Épica / Legendaria en el sobre
	if showoff_hype_pill and showoff_hype_lbl:
		if showoff_hype_tween and showoff_hype_tween.is_valid():
			showoff_hype_tween.kill()
		if _pack_has_legendary or _pack_has_epic:
			showoff_hype_pill.visible = true
			var is_es_pack = GameData.is_spanish()
			var pill_bg: Color
			var pill_border: Color
			var pill_txt: String
			if card_rank == 2:
				pill_bg = Color(0.32, 0.23, 0.03, 0.98)
				pill_border = Color("#FFD700")
				pill_txt = "👑✨ ¡CARTA LEGENDARIA REVELADA! ✨👑" if is_es_pack else "👑✨ LEGENDARY CARD REVEALED! ✨👑"
			elif card_rank == 1:
				pill_bg = Color(0.28, 0.07, 0.36, 0.98)
				pill_border = Color("#E040FB")
				pill_txt = "🌟⚡ ¡CARTA ÉPICA REVELADA! ⚡🌟" if is_es_pack else "🌟⚡ EPIC CARD REVEALED! ⚡🌟"
			elif _pack_has_legendary:
				pill_bg = Color(0.24, 0.17, 0.04, 0.95)
				pill_border = Color("#FFD700")
				pill_txt = "👑 ¡LEGENDARIA DETECTADA! Guardada para el final..." if is_es_pack else "👑 LEGENDARY DETECTED! Saved for last..."
			else:
				pill_bg = Color(0.20, 0.06, 0.28, 0.95)
				pill_border = Color("#E040FB")
				pill_txt = "🌟 ¡ÉPICA DETECTADA! Guardada para el final..." if is_es_pack else "🌟 EPIC DETECTED! Saved for last..."
			var p_sb = StyleBoxFlat.new()
			p_sb.bg_color = pill_bg
			p_sb.border_color = pill_border
			p_sb.set_border_width_all(2)
			p_sb.set_corner_radius_all(12)
			p_sb.content_margin_left = 12
			p_sb.content_margin_right = 12
			p_sb.content_margin_top = 4
			p_sb.content_margin_bottom = 4
			showoff_hype_pill.add_theme_stylebox_override("panel", p_sb)
			showoff_hype_lbl.text = pill_txt
			showoff_hype_lbl.add_theme_color_override("font_color", pill_border.lerp(Color.WHITE, 0.35))
			showoff_hype_pill.modulate = Color.WHITE
			showoff_hype_tween = create_tween().set_loops()
			showoff_hype_tween.tween_property(showoff_hype_pill, "modulate", Color(1.22, 1.22, 1.22, 1.0), 0.45)
			showoff_hype_tween.tween_property(showoff_hype_pill, "modulate", Color(0.88, 0.88, 0.88, 1.0), 0.45)
		else:
			showoff_hype_pill.visible = false
	
	if is_new:
		showoff_status_badge.text = "⭐ NEW POKÉMON! (x%d)" % stock
		showoff_status_badge.add_theme_color_override("font_color", Color("#FFD700"))
	else:
		showoff_status_badge.text = "📦 Copy (x%d)" % stock
		showoff_status_badge.add_theme_color_override("font_color", Color("#90A4AE"))
		
	showoff_thumb.texture = GameData.get_pokemon_texture(str(card.get("texture_path", "")))
	var p_num = str(card.get("pokedex_num", "1")).pad_zeros(3)
	showoff_name_lbl.text = "#%s %s" % [p_num, card.get("name", "PKMN")]
	showoff_name_lbl.add_theme_color_override("font_color", border_color.lerp(Color.WHITE, 0.5))
	
	var type_str = str(card.get("type", "NORMAL"))
	showoff_type_lbl.text = "%s • %s • %s" % [type_str, card.get("stage", "Basic"), r_info.get("name", "Common")]
	showoff_type_lbl.add_theme_color_override("font_color", GameData.get_type_primary_color(type_str))
	
	var hp = int(card.get("hp", 10))
	var spd = int(card.get("speed", 3))
	var energy = int(card.get("energy", 3))
	showoff_stats_lbl.text = "HP: %d  •  SPD: %d  •  ⚡: %d" % [hp, spd, energy]
	
	showoff_count_lbl.text = "Card %d of %d" % [index + 1, current_showoff_cards.size()]
	if selected_booster_pack_id == "special" and index == current_showoff_cards.size() - 1:
		if r_name in ["legendary", "legendaria", "legendario", "ur", "ultra rare"]:
			banner_text = "👑✨ GUARANTEED LEGENDARY PULL! ✨👑"
		elif r_name in ["epic", "epica", "epico", "sr", "super rare"]:
			banner_text = "🌟✨ GUARANTEED EPIC PULL! ✨🌟"
	showoff_banner_lbl.text = banner_text
	showoff_banner_lbl.add_theme_color_override("font_color", banner_color)
	showoff_banner_lbl.add_theme_font_size_override("font_size", banner_font_size)
	
	if index == current_showoff_cards.size() - 1:
		btn_showoff_next.text = "View All Cards (%d) ➡️" % current_showoff_cards.size()
	else:
		btn_showoff_next.text = "Next Card ➡️"
		
	GameData.apply_foil_overlay(showoff_card_container, r_str)
	
	# Animación dinámica (impacto y destello highlight mayor en épicas y legendarias)
	if showoff_active_tween and showoff_active_tween.is_valid():
		showoff_active_tween.kill()
	showoff_active_tween = create_tween()
	showoff_card_container.scale = Vector2(0.18, 0.18) if card_rank >= 1 else Vector2(0.3, 0.3)
	showoff_card_container.modulate.a = 0.0
	showoff_active_tween.set_parallel(true)
	showoff_active_tween.tween_property(showoff_card_container, "scale", Vector2(1.0, 1.0), 0.38 if card_rank >= 1 else 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	showoff_active_tween.tween_property(showoff_card_container, "modulate:a", 1.0, 0.22)
	
	if card_rank >= 1:
		var flash_col = Color(1.0, 0.86, 0.20, 0.58) if card_rank == 2 else Color(0.88, 0.28, 1.0, 0.48)
		if showoff_flash_rect:
			showoff_flash_rect.color = flash_col
			showoff_active_tween.tween_property(showoff_flash_rect, "color:a", 0.0, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		GameData.play_combat_sfx("level_up" if card_rank == 2 else "power_up")
		showoff_active_tween.chain().tween_property(showoff_card_container, "scale", Vector2(1.12, 1.12), 0.14).set_trans(Tween.TRANS_SINE)
		showoff_active_tween.tween_property(showoff_card_container, "scale", Vector2(0.98, 0.98), 0.10)
		showoff_active_tween.tween_property(showoff_card_container, "scale", Vector2(1.04, 1.04), 0.10)
		showoff_active_tween.tween_property(showoff_card_container, "scale", Vector2(1.0, 1.0), 0.12)
	elif showoff_flash_rect:
		showoff_flash_rect.color.a = 0.0
		
	if is_inside_tree():
		GameLocalizationScript.translate_node_tree(pack_showoff_box, GameData.get_current_language())
		
	# Auto-avance programado
	showoff_timer_token += 1
	var token = showoff_timer_token
	showoff_auto_timer = get_tree().create_timer(auto_delay)
	showoff_auto_timer.timeout.connect(func():
		if showoff_timer_token == token and pack_showoff_box and pack_showoff_box.visible:
			_on_showoff_next_pressed()
	)

func _on_showoff_next_pressed() -> void:
	showoff_timer_token += 1
	if showoff_active_tween and showoff_active_tween.is_valid():
		showoff_active_tween.kill()
	_display_showoff_card(current_showoff_index + 1)

func _on_showoff_skip_pressed() -> void:
	showoff_timer_token += 1
	if showoff_active_tween and showoff_active_tween.is_valid():
		showoff_active_tween.kill()
	_finish_pack_showoff()

func _finish_pack_showoff() -> void:
	showoff_timer_token += 1
	if showoff_active_tween and showoff_active_tween.is_valid():
		showoff_active_tween.kill()
	if showoff_hype_tween and showoff_hype_tween.is_valid():
		showoff_hype_tween.kill()
	if showoff_flash_rect:
		showoff_flash_rect.color.a = 0.0
	if pack_showoff_box:
		pack_showoff_box.visible = false
	_show_pack_summary_ui(current_showoff_cards)

func _show_pack_summary_ui(cards: Array) -> void:
	_stop_showcase_timer()
	if not pack_reveal_box:
		_create_pack_reveal_container()
		
	shop_box.visible = false
	pack_reveal_box.visible = true
	
	var title_lbl = pack_reveal_box.find_child("PackRevealTitle", true, false) as Label
	if not title_lbl and pack_reveal_box.get_child_count() > 0:
		title_lbl = pack_reveal_box.get_child(0) as Label
	if title_lbl:
		if selected_booster_pack_id == "special":
			title_lbl.text = "🎉 SPECIAL BOOSTER PACK OPENED!"
		else:
			title_lbl.text = "🎉 BOOSTER PACK OPENED!"

	var rem_lbl = pack_reveal_box.find_child("RemainingDiamondsLbl", true, false) as Label
	if rem_lbl:
		rem_lbl.text = "💎 Remaining Diamonds: %d" % GameData.player_diamonds
	
	if btn_reveal_another:
		if selected_booster_pack_id == "special":
			btn_reveal_another.visible = false
		else:
			btn_reveal_another.visible = true
			var p_info = GameData.BOOSTER_PACKS.get(selected_booster_pack_id, {})
			var cost = int(p_info.get("cost", BOOSTER_PACK_COST))
			btn_reveal_another.text = "✨ OPEN ANOTHER PACK (💎 %d Diamonds)" % cost
			btn_reveal_another.disabled = (GameData.player_diamonds < cost)
			
	var btn_back_shop_node = pack_reveal_box.find_child("BtnBackShop", true, false) as Button
	if btn_back_shop_node:
		if selected_booster_pack_id == "special":
			btn_back_shop_node.text = "✖ Close"
		else:
			btn_back_shop_node.text = "🛒 Back to Shop"
	
	for child in reveal_cards_row.get_children():
		reveal_cards_row.remove_child(child)
		child.queue_free()
		
	for c in cards:
		var card_panel = _create_reveal_card_item(c)
		reveal_cards_row.add_child(card_panel)
		
	if is_inside_tree():
		GameLocalizationScript.translate_node_tree(pack_reveal_box, GameData.get_current_language())

	if not GameData.tutorial_completed and GameData.tutorial_step == 2:
		if btn_reveal_another:
			btn_reveal_another.visible = false
		var btn_col = pack_reveal_box.find_child("BtnCol", true, false) as Button
		if btn_col:
			btn_col.visible = false
		var btn_back_shop = pack_reveal_box.find_child("BtnBackShop", true, false) as Button
		if btn_back_shop:
			btn_back_shop.visible = false
			
		var actions_box = pack_reveal_box.get_child(pack_reveal_box.get_child_count() - 1)
		var btn_tutorial_starter = pack_reveal_box.find_child("BtnTutorialStarter", true, false) as Button
		if not btn_tutorial_starter:
			btn_tutorial_starter = Button.new()
			btn_tutorial_starter.name = "BtnTutorialStarter"
			btn_tutorial_starter.custom_minimum_size = Vector2(0, 48)
			btn_tutorial_starter.text = GameData.tr_text("🌟 Learn Card Anatomy & Pick Starter ➡️", "🌟 Aprender Estadísticas y Elegir Inicial ➡️")
			btn_tutorial_starter.add_theme_font_size_override("font_size", 14)
			_apply_retro_button_style(btn_tutorial_starter, Color(0.20, 0.65, 0.35), Color(0.35, 0.85, 0.50), false)
			btn_tutorial_starter.pressed.connect(_show_card_anatomy_and_starter_modal)
			if actions_box:
				actions_box.add_child(btn_tutorial_starter)
		btn_tutorial_starter.visible = true
		var t_modal = get_tree().create_timer(0.4)
		t_modal.timeout.connect(_show_card_anatomy_and_starter_modal)

func _create_pack_reveal_container() -> void:
	pack_reveal_box = VBoxContainer.new()
	pack_reveal_box.layout_mode = 1
	pack_reveal_box.anchors_preset = Control.PRESET_FULL_RECT
	pack_reveal_box.offset_left = 16
	pack_reveal_box.offset_top = 28
	pack_reveal_box.offset_right = -16
	pack_reveal_box.offset_bottom = -20
	pack_reveal_box.add_theme_constant_override("separation", 14)
	pack_reveal_box.alignment = BoxContainer.ALIGNMENT_CENTER
	shop_modal.add_child(pack_reveal_box)
	
	# Cabecera
	var title_lbl = Label.new()
	title_lbl.name = "PackRevealTitle"
	title_lbl.text = "🎉 BOOSTER PACK OPENED!"
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_size_override("font_size", 22)
	title_lbl.add_theme_color_override("font_color", Color("#FFD700"))
	pack_reveal_box.add_child(title_lbl)
	
	var remaining_dia_lbl = Label.new()
	remaining_dia_lbl.name = "RemainingDiamondsLbl"
	remaining_dia_lbl.text = "💎 Remaining Diamonds: %d" % GameData.player_diamonds
	remaining_dia_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	remaining_dia_lbl.add_theme_font_size_override("font_size", 14)
	remaining_dia_lbl.add_theme_color_override("font_color", Color("#40C4FF"))
	pack_reveal_box.add_child(remaining_dia_lbl)
	
	var sub_lbl = Label.new()
	sub_lbl.text = "You obtained 6 cards based on Rarity probability:"
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.add_theme_font_size_override("font_size", 12)
	sub_lbl.add_theme_color_override("font_color", Color("#B0BEC5"))
	pack_reveal_box.add_child(sub_lbl)
	
	# Cuadrícula / Scroll de 6 cartas
	var cards_scroll = ScrollContainer.new()
	cards_scroll.layout_mode = 2
	cards_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cards_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	pack_reveal_box.add_child(cards_scroll)
	
	reveal_cards_row = GridContainer.new()
	reveal_cards_row.columns = 3
	reveal_cards_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reveal_cards_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	reveal_cards_row.add_theme_constant_override("h_separation", 6)
	reveal_cards_row.add_theme_constant_override("v_separation", 8)
	cards_scroll.add_child(reveal_cards_row)
	
	# Acciones inferiores
	var actions_box = VBoxContainer.new()
	actions_box.add_theme_constant_override("separation", 8)
	pack_reveal_box.add_child(actions_box)
	
	btn_reveal_another = Button.new()
	btn_reveal_another.custom_minimum_size = Vector2(0, 48)
	btn_reveal_another.text = "✨ OPEN ANOTHER PACK (💎 %d Diamonds)" % BOOSTER_PACK_COST
	btn_reveal_another.add_theme_font_size_override("font_size", 14)
	btn_reveal_another.add_theme_color_override("font_color", Color("#33FF77"))
	btn_reveal_another.pressed.connect(_on_open_pack_pressed)
	actions_box.add_child(btn_reveal_another)
	
	var btn_col = Button.new()
	btn_col.name = "BtnCol"
	btn_col.custom_minimum_size = Vector2(0, 40)
	btn_col.text = "View in PokéDex"
	btn_col.icon = preload("res://assets/ui/menu_pokeball.png")
	btn_col.expand_icon = false
	btn_col.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn_col.add_theme_font_size_override("font_size", 13)
	GameData.apply_gba_button_style(btn_col, Color("#1E6FA8"), Color("#5AC8FA"))
	btn_col.pressed.connect(func():
		_stop_showcase_timer()
		pack_reveal_box.visible = false
		shop_modal.visible = false
		_update_lobby_header_badge()
		_on_collection_pressed()
	)
	actions_box.add_child(btn_col)
	
	var btn_back_shop = Button.new()
	btn_back_shop.name = "BtnBackShop"
	btn_back_shop.custom_minimum_size = Vector2(0, 36)
	btn_back_shop.text = "🛒 Back to Shop"
	btn_back_shop.add_theme_font_size_override("font_size", 13)
	btn_back_shop.pressed.connect(func():
		pack_reveal_box.visible = false
		if selected_booster_pack_id == "special":
			shop_modal.visible = false
			selected_booster_pack_id = "kanto"
		else:
			shop_box.visible = true
			if shop_active_tab == "PACKS":
				var pack_panel = packs_container.get_node_or_null("PackPanel") if packs_container else null
				if pack_panel and pack_panel.visible:
					_start_showcase_timer()
		_update_lobby_header_badge()
	)
	actions_box.add_child(btn_back_shop)

func _create_reveal_card_item(card_dict: Dictionary) -> PanelContainer:
	var is_new = card_dict.get("is_new", false)
	var r_info = GameData.get_rarity_display_info(str(card_dict.get("rarity", "Common")))
	
	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(150, 225)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color("#121722")
	if is_new:
		# Borde dorado brillante para carta recién conseguida
		sb.border_color = Color("#FFD700")
		sb.set_border_width_all(2)
	else:
		# Borde temático de la rareza sin resalte
		sb.border_color = r_info.get("border", Color("#81D4FA"))
		sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(6)
	panel.add_theme_stylebox_override("panel", sb)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 3)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)
	
	# Indicador superior: Estrella sobre la carta si la acabas de conseguir.
	# Si ya la tenías, queda totalmente limpio sin símbolos sobre la carta.
	var top_indicator = Label.new()
	top_indicator.custom_minimum_size = Vector2(0, 20)
	top_indicator.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top_indicator.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var stock = card_dict.get("stock", GameData.get_card_stock(int(card_dict.get("id", 0))))
	if is_new:
		top_indicator.text = "⭐ NEW! (x%d)" % stock
		top_indicator.add_theme_font_size_override("font_size", 11)
		top_indicator.add_theme_color_override("font_color", Color("#FFD700"))
	else:
		top_indicator.text = "📦 Copy (x%d)" % stock
		top_indicator.add_theme_font_size_override("font_size", 10)
		top_indicator.add_theme_color_override("font_color", Color("#81D4FA"))
	vbox.add_child(top_indicator)
	
	# Arte de la Carta con proporción adecuada
	var thumb = TextureRect.new()
	thumb.custom_minimum_size = Vector2(130, 115)
	thumb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	thumb.texture = GameData.get_pokemon_texture(str(card_dict.get("texture_path", "")))
	vbox.add_child(thumb)
	
	# Nombre y Número Pokédex
	var p_num = str(card_dict.get("pokedex_num", "1")).pad_zeros(3)
	var name_lbl = Label.new()
	name_lbl.text = "#%s %s" % [p_num, card_dict.get("name", "PKMN")]
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.add_theme_font_size_override("font_size", 11)
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(name_lbl)
	
	# Tipo y Fase
	var type_str = str(card_dict.get("type", "NORMAL"))
	var type_lbl = Label.new()
	type_lbl.text = "%s • %s" % [type_str, card_dict.get("stage", "Basic")]
	type_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	type_lbl.add_theme_font_size_override("font_size", 10)
	type_lbl.add_theme_color_override("font_color", GameData.get_type_primary_color(type_str))
	vbox.add_child(type_lbl)
	
	# Rareza (texto limpio, sin estrellas ni símbolos sobre la carta)
	var rarity_lbl = Label.new()
	rarity_lbl.text = str(r_info.get("name", "Common"))
	rarity_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rarity_lbl.add_theme_font_size_override("font_size", 10)
	rarity_lbl.add_theme_color_override("font_color", r_info.get("color", Color.WHITE))
	vbox.add_child(rarity_lbl)
	
	# Efecto Foil Holográfico en cartas reveladas según su rareza
	GameData.apply_foil_overlay(panel, str(card_dict.get("rarity", "Common")))
	
	return panel

func _on_exit_pressed() -> void:
	get_tree().quit()

# --- LÓGICA DE COLECCIÓN (CUADRÍCULA, DETALLE Y FILTROS) ---
func _setup_collection_filters() -> void:
	if collection_filter_panel != null:
		return
	if not collection_grid_view:
		return
		
	# 0. Barra de Pestañas por Región en cuadrícula 3 columnas x 2 filas
	var col_reg_grid = GridContainer.new()
	col_reg_grid.name = "ColRegionTabsRow"
	col_reg_grid.columns = 5
	col_reg_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col_reg_grid.add_theme_constant_override("h_separation", 4)
	col_reg_grid.add_theme_constant_override("v_separation", 4)
	col_region_tabs_row = col_reg_grid
	var col_regions = [
		{"id": "KANTO", "label": "Kanto"},
		{"id": "JOHTO", "label": "Johto"},
		{"id": "HOENN", "label": "Hoenn"},
		{"id": "SINNOH", "label": "Sinnoh"},
		{"id": "ALL", "label": "All"}
	]
	col_region_buttons.clear()
	for reg in col_regions:
		var btn_r = Button.new()
		btn_r.name = "BtnColRegion_" + reg["id"]
		btn_r.text = reg["label"]
		btn_r.custom_minimum_size = Vector2(0, 30)
		btn_r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_r.add_theme_font_size_override("font_size", 11)
		var rid = reg["id"]
		btn_r.pressed.connect(func(): _on_col_region_pressed(rid))
		col_region_tabs_row.add_child(btn_r)
		col_region_buttons[rid] = btn_r
	collection_grid_view.add_child(col_region_tabs_row)
	var stats_node = collection_grid_view.get_node_or_null("StatsLbl")
	if stats_node:
		collection_grid_view.move_child(col_region_tabs_row, stats_node.get_index() + 1)
	
	# Buscador por nombre o Nº Pokédex (debajo de las pestañas de región)
	col_search_edit = _make_search_line_edit("ColSearchEdit", "🔍 Search by name or Pokédex #")
	col_search_edit.text_changed.connect(func(t: String):
		col_search_query = t
		col_current_page = 0
		_update_filter_button_visuals()
		populate_collection_grid()
	)
	collection_grid_view.add_child(col_search_edit)
	collection_grid_view.move_child(col_search_edit, col_region_tabs_row.get_index() + 1)
		
	collection_filter_panel = PanelContainer.new()
	collection_filter_panel.name = "CollectionFilterPanel"
	var sb_panel = StyleBoxFlat.new()
	sb_panel.bg_color = Color(0.08, 0.11, 0.16, 0.95)
	sb_panel.border_color = Color(0.20, 0.32, 0.44, 0.85)
	sb_panel.set_border_width_all(1)
	sb_panel.set_corner_radius_all(6)
	sb_panel.content_margin_left = 6
	sb_panel.content_margin_right = 6
	sb_panel.content_margin_top = 6
	sb_panel.content_margin_bottom = 6
	collection_filter_panel.add_theme_stylebox_override("panel", sb_panel)
	
	var grid = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	collection_filter_panel.add_child(grid)
	
	# 1. Filtro Owned (Estado de posesión y Favoritos)
	opt_col_owned = OptionButton.new()
	opt_col_owned.name = "OptColOwned"
	opt_col_owned.add_item("📦 Status: All", 0)
	opt_col_owned.add_item("📦 Owned Only", 1)
	opt_col_owned.add_item("📦 Missing Only", 2)
	opt_col_owned.add_item("⭐ Favorites Only", 3)
	_style_filter_option(opt_col_owned)
	opt_col_owned.item_selected.connect(func(idx: int):
		match idx:
			1: col_filter_owned = "OWNED"
			2: col_filter_owned = "MISSING"
			3: col_filter_owned = "FAVORITES"
			_: col_filter_owned = "ALL"
		col_current_page = 0
		_update_filter_button_visuals()
		populate_collection_grid()
	)
	grid.add_child(opt_col_owned)
	
	# 2. Filtro Types (18 Tipos elementales)
	opt_col_type = OptionButton.new()
	opt_col_type.name = "OptColType"
	opt_col_type.add_item("⚡ Type: All", 0)
	opt_col_type.add_item("⚪ Normal", 1)
	opt_col_type.add_item("🔥 Fire", 2)
	opt_col_type.add_item("💧 Water", 3)
	opt_col_type.add_item("🌿 Grass", 4)
	opt_col_type.add_item("⚡ Electric", 5)
	opt_col_type.add_item("❄️ Ice", 6)
	opt_col_type.add_item("🥊 Fighting", 7)
	opt_col_type.add_item("☠️ Poison", 8)
	opt_col_type.add_item("🏜️ Ground", 9)
	opt_col_type.add_item("🕊️ Flying", 10)
	opt_col_type.add_item("🔮 Psychic", 11)
	opt_col_type.add_item("🐛 Bug", 12)
	opt_col_type.add_item("🪨 Rock", 13)
	opt_col_type.add_item("👻 Ghost", 14)
	opt_col_type.add_item("🐉 Dragon", 15)
	opt_col_type.add_item("🌑 Dark", 16)
	opt_col_type.add_item("⚙️ Steel", 17)
	opt_col_type.add_item("🧚 Fairy", 18)
	_style_filter_option(opt_col_type)
	var type_map = [
		"ALL", "NORMAL", "FIRE", "WATER", "GRASS", "ELECTRIC", "ICE",
		"FIGHTING", "POISON", "GROUND", "FLYING", "PSYCHIC", "BUG",
		"ROCK", "GHOST", "DRAGON", "DARK", "STEEL", "FAIRY"
	]
	opt_col_type.item_selected.connect(func(idx: int):
		if idx >= 0 and idx < type_map.size():
			col_filter_type = type_map[idx]
		else:
			col_filter_type = "ALL"
		col_current_page = 0
		_update_filter_button_visuals()
		populate_collection_grid()
	)
	grid.add_child(opt_col_type)
	
	# 3. Filtro Stages (Fase evolutiva)
	opt_col_stage = OptionButton.new()
	opt_col_stage.name = "OptColStage"
	opt_col_stage.add_item("🧬 Stage: All", 0)
	opt_col_stage.add_item("🌱 Basic", 1)
	opt_col_stage.add_item("⚔️ Stage 1", 2)
	opt_col_stage.add_item("👑 Stage 2", 3)
	opt_col_stage.add_item("⭐ Legendary", 4)
	_style_filter_option(opt_col_stage)
	var stage_map = ["ALL", "BASIC", "STAGE 1", "STAGE 2", "LEGENDARY"]
	opt_col_stage.item_selected.connect(func(idx: int):
		if idx >= 0 and idx < stage_map.size():
			col_filter_stage = stage_map[idx]
		else:
			col_filter_stage = "ALL"
		col_current_page = 0
		_update_filter_button_visuals()
		populate_collection_grid()
	)
	grid.add_child(opt_col_stage)
	
	# 4. Filtro Rarity (Rareza)
	opt_col_rarity = OptionButton.new()
	opt_col_rarity.name = "OptColRarity"
	opt_col_rarity.add_item("✨ Rarity: All", 0)
	opt_col_rarity.add_item("⚪ Common", 1)
	opt_col_rarity.add_item("🔷 Rare", 2)
	opt_col_rarity.add_item("💜 Epic", 3)
	opt_col_rarity.add_item("👑 Legendary", 4)
	_style_filter_option(opt_col_rarity)
	var rarity_map = ["ALL", "COMMON", "RARE", "EPIC", "LEGENDARY"]
	opt_col_rarity.item_selected.connect(func(idx: int):
		if idx >= 0 and idx < rarity_map.size():
			col_filter_rarity = rarity_map[idx]
		else:
			col_filter_rarity = "ALL"
		col_current_page = 0
		_update_filter_button_visuals()
		populate_collection_grid()
	)
	grid.add_child(opt_col_rarity)
	
	# 5. Filtro Tier (Tier List competitiva)
	opt_col_tier = OptionButton.new()
	opt_col_tier.name = "OptColTier"
	opt_col_tier.add_item("🏆 Tier: All", 0)
	opt_col_tier.add_item("🔴 Tier S+", 1)
	opt_col_tier.add_item("🟠 Tier S", 2)
	opt_col_tier.add_item("🟣 Tier A", 3)
	opt_col_tier.add_item("🔵 Tier B", 4)
	opt_col_tier.add_item("🟢 Tier C", 5)
	opt_col_tier.add_item("⚪ Tier D", 6)
	_style_filter_option(opt_col_tier)
	var tier_map = ["ALL", "S+", "S", "A", "B", "C", "D"]
	opt_col_tier.item_selected.connect(func(idx: int):
		if idx >= 0 and idx < tier_map.size():
			col_filter_tier = tier_map[idx]
		else:
			col_filter_tier = "ALL"
		col_current_page = 0
		_update_filter_button_visuals()
		populate_collection_grid()
	)
	grid.add_child(opt_col_tier)
	
	# 6. Botón Clear Filters
	btn_col_reset_filters = Button.new()
	btn_col_reset_filters.name = "BtnColResetFilters"
	btn_col_reset_filters.text = "✕ Clear Filters"
	btn_col_reset_filters.custom_minimum_size = Vector2(0, 28)
	btn_col_reset_filters.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_col_reset_filters.add_theme_font_size_override("font_size", 11)
	_apply_retro_button_style(btn_col_reset_filters, Color(0.38, 0.20, 0.25), Color(0.65, 0.30, 0.38), false)
	btn_col_reset_filters.pressed.connect(_on_reset_collection_filters_pressed)
	grid.add_child(btn_col_reset_filters)
	
	# Insertar panel de filtros justo debajo de SortBar
	collection_grid_view.add_child(collection_filter_panel)
	var sort_node = collection_grid_view.get_node_or_null("SortBar")
	if sort_node:
		collection_grid_view.move_child(collection_filter_panel, sort_node.get_index() + 1)

func _style_filter_option(opt: OptionButton) -> void:
	opt.custom_minimum_size = Vector2(0, 28)
	opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opt.add_theme_font_size_override("font_size", 11)
	opt.focus_mode = Control.FOCUS_NONE
	
	var sb_normal = StyleBoxFlat.new()
	sb_normal.bg_color = Color(0.10, 0.14, 0.20, 0.95)
	sb_normal.border_color = Color(0.24, 0.36, 0.48, 0.85)
	sb_normal.set_border_width_all(1)
	sb_normal.set_corner_radius_all(4)
	sb_normal.content_margin_left = 6
	sb_normal.content_margin_right = 6
	
	var sb_hover = StyleBoxFlat.new()
	sb_hover.bg_color = Color(0.15, 0.22, 0.32, 0.98)
	sb_hover.border_color = Color(0.40, 0.65, 0.88, 1.0)
	sb_hover.set_border_width_all(1)
	sb_hover.set_corner_radius_all(4)
	sb_hover.content_margin_left = 6
	sb_hover.content_margin_right = 6
	
	opt.add_theme_stylebox_override("normal", sb_normal)
	opt.add_theme_stylebox_override("hover", sb_hover)
	opt.add_theme_stylebox_override("pressed", sb_hover)
	opt.add_theme_stylebox_override("focus", sb_hover)

func _on_col_region_pressed(reg_id: String) -> void:
	col_filter_region = reg_id
	col_current_page = 0
	_update_col_region_buttons_ui()
	populate_collection_grid()

func _update_col_region_buttons_ui() -> void:
	if col_region_buttons.is_empty():
		return
	var totals = {"KANTO": 0, "JOHTO": 0, "HOENN": 0, "SINNOH": 0, "ALL": all_catalog_cards.size()}
	var owned = {"KANTO": 0, "JOHTO": 0, "HOENN": 0, "SINNOH": 0, "ALL": 0}
	for c in all_catalog_cards:
		var cid = int(c.get("id", 0))
		var is_unl = GameData.is_pokemon_unlocked(cid)
		if is_unl:
			owned["ALL"] += 1
		var cr = str(c.get("region", "Kanto")).strip_edges().to_upper()
		if cr == "":
			cr = "KANTO"
		if totals.has(cr):
			totals[cr] += 1
			if is_unl:
				owned[cr] += 1
	var reg_labels = {"KANTO": "Kanto", "JOHTO": "Johto", "HOENN": "Hoenn", "SINNOH": "Sinnoh", "ALL": "All"}
	for rk in col_region_buttons:
		var rbtn: Button = col_region_buttons[rk]
		rbtn.text = "%s (%d/%d)" % [reg_labels.get(rk, rk), owned.get(rk, 0), totals.get(rk, 0)]
		rbtn.modulate = Color(1.3, 1.25, 0.45) if rk == col_filter_region else Color(0.85, 0.85, 0.85)

func _update_filter_button_visuals() -> void:
	_update_col_region_buttons_ui()
	if opt_col_owned:
		opt_col_owned.modulate = Color(1.3, 1.25, 0.45) if col_filter_owned != "ALL" else Color.WHITE
	if opt_col_type:
		opt_col_type.modulate = Color(1.3, 1.25, 0.45) if col_filter_type != "ALL" else Color.WHITE
	if opt_col_stage:
		opt_col_stage.modulate = Color(1.3, 1.25, 0.45) if col_filter_stage != "ALL" else Color.WHITE
	if opt_col_rarity:
		opt_col_rarity.modulate = Color(1.3, 1.25, 0.45) if col_filter_rarity != "ALL" else Color.WHITE
	if opt_col_tier:
		opt_col_tier.modulate = Color(1.3, 1.25, 0.45) if col_filter_tier != "ALL" else Color.WHITE
	if btn_col_reset_filters:
		var any_active = (col_search_query.strip_edges() != "" or col_filter_owned != "ALL" or col_filter_type != "ALL" or col_filter_stage != "ALL" or col_filter_rarity != "ALL" or col_filter_tier != "ALL")
		btn_col_reset_filters.modulate = Color(1.3, 1.0, 1.0) if any_active else Color(0.75, 0.75, 0.75)

func _on_reset_collection_filters_pressed() -> void:
	col_current_page = 0
	col_filter_owned = "ALL"
	col_filter_type = "ALL"
	col_filter_stage = "ALL"
	col_filter_rarity = "ALL"
	col_filter_tier = "ALL"
	col_search_query = ""
	if col_search_edit: col_search_edit.text = ""
	if opt_col_owned: opt_col_owned.select(0)
	if opt_col_type: opt_col_type.select(0)
	if opt_col_stage: opt_col_stage.select(0)
	if opt_col_rarity: opt_col_rarity.select(0)
	if opt_col_tier: opt_col_tier.select(0)
	_update_filter_button_visuals()
	populate_collection_grid()

func get_filtered_collection_cards() -> Array:
	var filtered: Array = []
	for card in all_catalog_cards:
		var cid = int(card["id"])
		var is_unlocked = GameData.is_pokemon_unlocked(cid)
		
		# 0. Filtro Region (Región Pokémon: Kanto, Johto, Hoenn, Sinnoh)
		if col_filter_region != "ALL":
			var c_region = str(card.get("region", "Kanto")).strip_edges().to_upper()
			if c_region == "":
				c_region = "KANTO"
			if c_region != col_filter_region:
				continue
		if not _card_matches_search(card, col_search_query):
			continue
				
		# 1. Filtro Owned (Estado de posesión y Favoritos)
		if col_filter_owned == "OWNED" and not is_unlocked:
			continue
		elif col_filter_owned == "MISSING" and is_unlocked:
			continue
		elif col_filter_owned == "FAVORITES" and not GameData.is_pokemon_favorite(cid):
			continue
			
		# 2. Filtro Types (Tipo elemental)
		if col_filter_type != "ALL":
			var c_type = str(card.get("type", "")).strip_edges().to_upper()
			if c_type != col_filter_type:
				continue
				
		# 3. Filtro Stages (Fase evolutiva)
		if col_filter_stage != "ALL":
			var c_stage = str(card.get("stage", "")).strip_edges().to_lower()
			var c_rarity_chk = str(card.get("rarity", "")).strip_edges().to_lower()
			if col_filter_stage == "LEGENDARY":
				if not (c_stage in ["legendary", "legendaria"] or c_rarity_chk in ["legendary", "legendaria", "ur"]):
					continue
			elif c_stage != col_filter_stage.to_lower():
				continue
				
		# 4. Filtro Rarity (Rareza)
		if col_filter_rarity != "ALL":
			var c_rarity = str(card.get("rarity", "")).strip_edges().to_lower()
			match col_filter_rarity:
				"COMMON":
					if not (c_rarity in ["common", "comun", "común", "initial"]):
						continue
				"RARE":
					if not (c_rarity in ["rare", "rara", "raro", "uncommon"]):
						continue
				"EPIC":
					if not (c_rarity in ["epic", "epica", "epico"]):
						continue
				"LEGENDARY":
					if not (c_rarity in ["legendary", "legendaria", "legendario", "ur"]):
						continue
						
		# 5. Filtro Tier (Tier list competitiva)
		if col_filter_tier != "ALL":
			var c_tier = str(card.get("tier", "C")).strip_edges().to_upper()
			if c_tier == "":
				c_tier = "C"
			if c_tier != col_filter_tier:
				continue
				
		filtered.append(card)
	return filtered

func populate_collection_grid() -> void:
	if not grid_cards:
		return
	for c in grid_cards.get_children():
		c.queue_free()
		
	var unlocked_count = 0
	for card in all_catalog_cards:
		var cid = int(card["id"])
		if GameData.is_pokemon_unlocked(cid):
			unlocked_count += 1
			
	var filtered_cards = get_filtered_collection_cards()
	current_sorted_collection = get_sorted_cards(filtered_cards, collection_sort_mode)
	_update_col_region_buttons_ui()

	var is_filtered = (col_filter_region != "ALL" or col_search_query.strip_edges() != "" or col_filter_owned != "ALL" or col_filter_type != "ALL" or col_filter_stage != "ALL" or col_filter_rarity != "ALL" or col_filter_tier != "ALL")
	if collection_stats_lbl:
		if is_filtered:
			collection_stats_lbl.text = "Showing: %d / %d cards  |  Collected: %d / %d" % [
				current_sorted_collection.size(),
				all_catalog_cards.size(),
				unlocked_count,
				all_catalog_cards.size()
			]
		else:
			collection_stats_lbl.text = "Cards Collected: %d / %d" % [unlocked_count, all_catalog_cards.size()]

	var total_cards = current_sorted_collection.size()
	var total_pages = int(ceil(float(total_cards) / float(COL_CARDS_PER_PAGE)))
	if total_pages < 1:
		total_pages = 1
	col_current_page = clampi(col_current_page, 0, total_pages - 1)

	if current_sorted_collection.is_empty():
		_render_collection_pagination(0, 0, 0, 1)
		var empty_box = CenterContainer.new()
		empty_box.custom_minimum_size = Vector2(480, 220)
		empty_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var empty_lbl = Label.new()
		empty_lbl.text = "🔍 No Pokémon match the selected filters.\nTry resetting or changing your filter criteria."
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty_lbl.add_theme_font_size_override("font_size", 13)
		empty_lbl.add_theme_color_override("font_color", Color(0.65, 0.75, 0.85))
		empty_box.add_child(empty_lbl)
		grid_cards.add_child(empty_box)
		return

	var start_idx = col_current_page * COL_CARDS_PER_PAGE
	var end_idx = min(start_idx + COL_CARDS_PER_PAGE, total_cards)
	_render_collection_pagination(total_cards, start_idx, end_idx, total_pages)

	for i in range(start_idx, end_idx):
		var card = current_sorted_collection[i]
		var cid = int(card["id"])
		var is_unlocked = GameData.is_pokemon_unlocked(cid)
		var p_num = str(card.get("pokedex_num", "1")).pad_zeros(3)

		var cell_vbox = VBoxContainer.new()
		cell_vbox.custom_minimum_size = Vector2(110, 185)
		cell_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell_vbox.add_theme_constant_override("separation", 4)
		cell_vbox.alignment = BoxContainer.ALIGNMENT_BEGIN

		# 1. Miniatura de la carta
		var thumb_btn = Button.new()
		thumb_btn.custom_minimum_size = Vector2(110, 150)
		thumb_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		thumb_btn.focus_mode = Control.FOCUS_NONE
		thumb_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		if is_unlocked:
			# Si la tienes: fondo temático elemental con el sprite limpio del Pokémon
			var type_key = str(card.get("type", "NORMAL")).to_upper()
			var theme = AssembledCardScript.TYPE_THEMES.get(type_key, AssembledCardScript.TYPE_THEMES["NORMAL"])

			var sb_normal = StyleBoxFlat.new()
			sb_normal.bg_color = theme["bg"]
			sb_normal.border_color = theme["border"]
			sb_normal.set_border_width_all(2)
			sb_normal.set_corner_radius_all(6)

			var sb_hover = StyleBoxFlat.new()
			sb_hover.bg_color = theme["bg"].lightened(0.18)
			sb_hover.border_color = theme["border"].lightened(0.25)
			sb_hover.set_border_width_all(3)
			sb_hover.set_corner_radius_all(6)

			thumb_btn.add_theme_stylebox_override("normal", sb_normal)
			thumb_btn.add_theme_stylebox_override("hover", sb_hover)
			thumb_btn.add_theme_stylebox_override("pressed", sb_hover)
			thumb_btn.text = ""

			# Cargar el sprite limpio del Pokémon centrado en la miniatura
			var tex_file = str(card.get("texture_path", card.get("texture_file", "")))
			var pkmn_tex = GameData.get_pokemon_texture(tex_file)
			thumb_btn.icon = pkmn_tex
			thumb_btn.expand_icon = true
			thumb_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			thumb_btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER

			# Badge de Stock / Cantidad de copias (x1, x2, x3...)
			var stock = GameData.get_card_stock(cid)
			var stock_badge = PanelContainer.new()
			stock_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			stock_badge.position = Vector2(72, 5)
			stock_badge.custom_minimum_size = Vector2(32, 20)

			var sb_badge = StyleBoxFlat.new()
			sb_badge.set_corner_radius_all(4)
			sb_badge.bg_color = Color(0, 0, 0, 0.82)
			sb_badge.border_color = Color("#FFD700") if stock > 1 else Color(1, 1, 1, 0.45)
			sb_badge.set_border_width_all(1)
			stock_badge.add_theme_stylebox_override("panel", sb_badge)

			var stock_lbl = Label.new()
			stock_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			stock_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			stock_lbl.add_theme_font_size_override("font_size", 10)
			stock_lbl.add_theme_color_override("font_color", Color("#FFE066") if stock > 1 else Color("#E2E8F0"))
			stock_lbl.text = "x%d" % stock
			stock_badge.add_child(stock_lbl)
			thumb_btn.add_child(stock_badge)

			# Badge flotante de Tier en la esquina superior izquierda
			var tier_val = str(card.get("tier", "C")).strip_edges().to_upper()
			if tier_val == "":
				tier_val = "C"
			var t_color = GameData.get_tier_color(tier_val)
			var tier_thumb_badge = PanelContainer.new()
			tier_thumb_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tier_thumb_badge.position = Vector2(5, 5)
			tier_thumb_badge.custom_minimum_size = Vector2(26, 20)

			var sb_tb = StyleBoxFlat.new()
			sb_tb.set_corner_radius_all(4)
			sb_tb.bg_color = Color(0, 0, 0, 0.85)
			sb_tb.border_color = t_color
			sb_tb.set_border_width_all(1)
			tier_thumb_badge.add_theme_stylebox_override("panel", sb_tb)

			var tb_lbl = Label.new()
			tb_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			tb_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			tb_lbl.add_theme_font_size_override("font_size", 9)
			tb_lbl.add_theme_color_override("font_color", t_color)
			tb_lbl.text = tier_val
			tier_thumb_badge.add_child(tb_lbl)
			thumb_btn.add_child(tier_thumb_badge)

			# Marcador de Favoritos (⭐) interactivo en la miniatura
			var is_fav = GameData.is_pokemon_favorite(cid)
			var fav_btn = Button.new()
			fav_btn.custom_minimum_size = Vector2(24, 20)
			fav_btn.position = Vector2(36, 5)
			fav_btn.focus_mode = Control.FOCUS_NONE
			fav_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			fav_btn.text = "⭐" if is_fav else "☆"
			fav_btn.tooltip_text = "Favorite"
			fav_btn.add_theme_font_size_override("font_size", 10)

			var sb_fav = StyleBoxFlat.new()
			sb_fav.set_corner_radius_all(4)
			sb_fav.bg_color = Color(0, 0, 0, 0.85) if is_fav else Color(0, 0, 0, 0.45)
			sb_fav.border_color = Color("#FFD700") if is_fav else Color(1, 1, 1, 0.3)
			sb_fav.set_border_width_all(1)
			fav_btn.add_theme_stylebox_override("normal", sb_fav)
			fav_btn.add_theme_stylebox_override("hover", sb_fav)
			fav_btn.add_theme_stylebox_override("pressed", sb_fav)

			fav_btn.pressed.connect(func():
				if GameData.is_drag_scrolling():
					return
				var new_state = GameData.toggle_pokemon_favorite(cid)
				GameData.save_profile()
				fav_btn.text = "⭐" if new_state else "☆"
				sb_fav.bg_color = Color(0, 0, 0, 0.85) if new_state else Color(0, 0, 0, 0.45)
				sb_fav.border_color = Color("#FFD700") if new_state else Color(1, 1, 1, 0.3)
				if col_filter_owned == "FAVORITES":
					populate_collection_grid()
			)
			thumb_btn.add_child(fav_btn)

			# Efecto Foil Holográfico en la miniatura de cartas Raras/Épicas/Legendarias/Boss
			var thumb_rarity = str(card.get("rarity", "Common"))
			if int(card.get("id", -1)) == GameData.CRYSTAL_ONIX_ID or str(card.get("name", "")) == "Crystal Onix" or str(card.get("stage", "")).to_lower() == "boss":
				thumb_rarity = "Boss"
			GameData.apply_foil_overlay(thumb_btn, thumb_rarity)
		else:
			# Si no la tienes: miniatura oscura de misterio con '?'
			var sb_locked = StyleBoxFlat.new()
			sb_locked.bg_color = Color("#141820")
			sb_locked.border_color = Color("#2d3748")
			sb_locked.set_border_width_all(2)
			sb_locked.set_corner_radius_all(6)

			var sb_locked_hover = StyleBoxFlat.new()
			sb_locked_hover.bg_color = Color("#1c222e")
			sb_locked_hover.border_color = Color("#4a5568")
			sb_locked_hover.set_border_width_all(2)
			sb_locked_hover.set_corner_radius_all(6)

			thumb_btn.add_theme_stylebox_override("normal", sb_locked)
			thumb_btn.add_theme_stylebox_override("hover", sb_locked_hover)
			thumb_btn.add_theme_stylebox_override("pressed", sb_locked_hover)
			thumb_btn.text = "?"
			thumb_btn.add_theme_font_size_override("font_size", 22)
			thumb_btn.add_theme_color_override("font_color", Color("#4a5568"))

		var card_idx = i
		thumb_btn.pressed.connect(func():
			if GameData.is_drag_scrolling():
				return
			open_collection_detail(card_idx)
		)
		cell_vbox.add_child(thumb_btn)

		# 2. Etiqueta inferior con número Pokédex y nombre (o ??? si está bloqueada)
		var lbl = Label.new()
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 10)
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

		if is_unlocked:
			var s_name = str(card.get("short_name", card.get("name", "PKMN")))
			lbl.text = "#%s\n%s" % [p_num, s_name]
			lbl.add_theme_color_override("font_color", Color("#e2e8f0"))
		else:
			lbl.text = "#%s\n???" % p_num
			lbl.add_theme_color_override("font_color", Color("#718096"))

		cell_vbox.add_child(lbl)
		grid_cards.add_child(cell_vbox)

func _render_collection_pagination(total_cards: int, start_idx: int, end_idx: int, total_pages: int) -> void:
	if not col_pagination_bar:
		col_pagination_bar = PanelContainer.new()
		col_pagination_bar.name = "ColPaginationBar"
		var sb_p = StyleBoxFlat.new()
		sb_p.bg_color = Color(0.06, 0.09, 0.14, 0.95)
		sb_p.border_color = Color(0.20, 0.32, 0.44, 0.8)
		sb_p.set_border_width_all(1)
		sb_p.set_corner_radius_all(6)
		sb_p.content_margin_left = 6
		sb_p.content_margin_right = 6
		sb_p.content_margin_top = 4
		sb_p.content_margin_bottom = 4
		col_pagination_bar.add_theme_stylebox_override("panel", sb_p)
		collection_grid_view.add_child(col_pagination_bar)
		var scroll_node = collection_grid_view.get_node_or_null("GridScroll")
		if scroll_node:
			collection_grid_view.move_child(col_pagination_bar, scroll_node.get_index())
		
	if total_pages <= 1:
		col_pagination_bar.visible = false
		return
	col_pagination_bar.visible = true
		
	for c in col_pagination_bar.get_children():
		c.queue_free()
		
	var bar_vbox = VBoxContainer.new()
	bar_vbox.add_theme_constant_override("separation", 3)
	bar_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col_pagination_bar.add_child(bar_vbox)
		
	var nav_hbox = HBoxContainer.new()
	nav_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	nav_hbox.add_theme_constant_override("separation", 6)
	nav_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar_vbox.add_child(nav_hbox)
		
	var btn_prev = Button.new()
	btn_prev.text = "◀ Ant"
	btn_prev.custom_minimum_size = Vector2(56, 26)
	btn_prev.add_theme_font_size_override("font_size", 10)
	btn_prev.disabled = (col_current_page <= 0)
	_apply_retro_button_style(btn_prev, Color(0.18, 0.24, 0.34), Color(0.28, 0.38, 0.52), btn_prev.disabled)
	btn_prev.pressed.connect(func():
		if col_current_page > 0:
			col_current_page -= 1
			populate_collection_grid()
			if col_grid_scroll:
				col_grid_scroll.scroll_vertical = 0
	)
	nav_hbox.add_child(btn_prev)
		
	var scroll_tabs = ScrollContainer.new()
	scroll_tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_tabs.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll_tabs.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll_tabs.custom_minimum_size = Vector2(0, 30)
		
	var tabs_hbox = HBoxContainer.new()
	tabs_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs_hbox.add_theme_constant_override("separation", 4)
	tabs_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_tabs.add_child(tabs_hbox)
	nav_hbox.add_child(scroll_tabs)
		
	for p in range(total_pages):
		var btn_p = Button.new()
		btn_p.text = "Pág %d" % (p + 1)
		btn_p.custom_minimum_size = Vector2(48, 24)
		btn_p.add_theme_font_size_override("font_size", 10)
		var is_active = (p == col_current_page)
		if is_active:
			_apply_retro_button_style(btn_p, Color(0.65, 0.48, 0.12), Color(0.95, 0.78, 0.22), false)
			btn_p.modulate = Color(1.3, 1.25, 0.45)
		else:
			_apply_retro_button_style(btn_p, Color(0.16, 0.22, 0.30), Color(0.28, 0.38, 0.50), false)
			btn_p.modulate = Color(0.85, 0.85, 0.85)
		var page_num = p
		btn_p.pressed.connect(func():
			col_current_page = page_num
			populate_collection_grid()
			if col_grid_scroll:
				col_grid_scroll.scroll_vertical = 0
		)
		tabs_hbox.add_child(btn_p)
		
	var btn_next = Button.new()
	btn_next.text = "Sig ▶"
	btn_next.custom_minimum_size = Vector2(56, 26)
	btn_next.add_theme_font_size_override("font_size", 10)
	btn_next.disabled = (col_current_page >= total_pages - 1)
	_apply_retro_button_style(btn_next, Color(0.18, 0.24, 0.34), Color(0.28, 0.38, 0.52), btn_next.disabled)
	btn_next.pressed.connect(func():
		if col_current_page < total_pages - 1:
			col_current_page += 1
			populate_collection_grid()
			if col_grid_scroll:
				col_grid_scroll.scroll_vertical = 0
	)
	nav_hbox.add_child(btn_next)
		
	var info_lbl = Label.new()
	info_lbl.text = "Página %d de %d  (Mostrando %d-%d de %d cartas)" % [col_current_page + 1, total_pages, start_idx + 1, end_idx, total_cards]
	info_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info_lbl.add_theme_font_size_override("font_size", 9)
	info_lbl.add_theme_color_override("font_color", Color("#90A4AE"))
	bar_vbox.add_child(info_lbl)

func _update_collection_detail_view_layout() -> void:
	if not collection_detail_view:
		return
	var vp_w = get_viewport_rect().size.x
	var target_w = minf(430.0, vp_w - 24.0)
	var half_w = target_w * 0.5
	collection_detail_view.anchor_left = 0.5
	collection_detail_view.anchor_right = 0.5
	collection_detail_view.offset_left = -half_w
	collection_detail_view.offset_right = half_w
	collection_detail_view.grow_horizontal = Control.GROW_DIRECTION_BOTH

var _detail_return_to_team_select: bool = false

func open_card_detail_from_team_select(cid: int) -> void:
	_detail_return_to_team_select = true
	if all_catalog_cards.is_empty():
		refresh_cards_data_from_catalog()
	if current_sorted_collection.is_empty():
		current_sorted_collection = get_sorted_cards(all_catalog_cards, collection_sort_mode)
		
	var target_idx = -1
	for i in range(current_sorted_collection.size()):
		if int(current_sorted_collection[i].get("id", -1)) == cid:
			target_idx = i
			break
	if target_idx == -1:
		col_filter_owned = "ALL"
		current_sorted_collection = get_sorted_cards(all_catalog_cards, collection_sort_mode)
		for i in range(current_sorted_collection.size()):
			if int(current_sorted_collection[i].get("id", -1)) == cid:
				target_idx = i
				break
	if target_idx == -1:
		target_idx = 0
		
	current_collection_index = target_idx
	team_select_modal.visible = false
	collection_modal.visible = true
	collection_grid_view.visible = false
	collection_detail_view.visible = true
	_update_collection_detail_view_layout()
	
	var is_es = (GameData.settings_language == "es")
	if btn_back_to_grid:
		btn_back_to_grid.text = "⬅ " + ("Volver a Selección" if is_es else "Back to Team")
		
	show_collection_card(current_collection_index)

func open_collection_detail(index: int) -> void:
	_detail_return_to_team_select = false
	_update_collection_detail_view_layout()
	var is_es = (GameData.settings_language == "es")
	if btn_back_to_grid:
		btn_back_to_grid.text = "⬅ " + ("Volver a la Pokédex" if is_es else "Back to Grid")
	current_collection_index = index
	collection_grid_view.visible = false
	collection_detail_view.visible = true
	show_collection_card(current_collection_index)

func _on_back_to_grid_pressed() -> void:
	if _detail_return_to_team_select:
		_detail_return_to_team_select = false
		collection_detail_view.visible = false
		collection_modal.visible = false
		team_select_modal.visible = true
		build_team_select_cards_grid()
		update_team_select_ui()
		var is_es = (GameData.settings_language == "es")
		if btn_back_to_grid:
			btn_back_to_grid.text = "⬅ " + ("Volver a la Pokédex" if is_es else "Back to Grid")
		return
		
	collection_detail_view.visible = false
	collection_grid_view.visible = true
	var target_page = int(current_collection_index / COL_CARDS_PER_PAGE)
	if target_page != col_current_page:
		col_current_page = target_page
		populate_collection_grid()

func show_collection_card(index: int) -> void:
	if current_sorted_collection.is_empty():
		current_sorted_collection = get_sorted_cards(all_catalog_cards, collection_sort_mode)
	if current_sorted_collection.is_empty():
		return
	if index < 0 or index >= current_sorted_collection.size():
		return
	var card = current_sorted_collection[index]
	var cid = int(card["id"])
	var is_unlocked = GameData.is_pokemon_unlocked(cid)
	var p_num = str(card.get("pokedex_num", "1")).pad_zeros(3)
	
	# 1. Ensamble dinámico de la carta (desbloqueada o misterio)
	if assembled_card:
		assembled_card.setup(card, is_unlocked)
		
	# Botón interactivo de Favorito en TopNav
	if btn_col_fav_toggle == null:
		var top_nav = get_node_or_null("CollectionModal/DetailView/TopNav")
		if top_nav:
			btn_col_fav_toggle = Button.new()
			btn_col_fav_toggle.name = "BtnDetailFavToggle"
			btn_col_fav_toggle.custom_minimum_size = Vector2(115, 34)
			btn_col_fav_toggle.add_theme_font_size_override("font_size", 11)
			top_nav.add_child(btn_col_fav_toggle)
			top_nav.move_child(btn_col_fav_toggle, 1)
			
	if btn_col_fav_toggle:
		if is_unlocked:
			btn_col_fav_toggle.visible = true
			var is_fav = GameData.is_pokemon_favorite(cid)
			_update_detail_fav_button_visuals(is_fav)
			for conn in btn_col_fav_toggle.pressed.get_connections():
				btn_col_fav_toggle.pressed.disconnect(conn["callable"])
			btn_col_fav_toggle.pressed.connect(func():
				var new_state = GameData.toggle_pokemon_favorite(cid)
				GameData.save_profile()
				_update_detail_fav_button_visuals(new_state)
				if col_filter_owned == "FAVORITES":
					populate_collection_grid()
			)
		else:
			btn_col_fav_toggle.visible = false
		
	# 2. Panel lateral con desglose
	if is_unlocked:
		var type_key = str(card.get("type", "NORMAL")).to_upper()
		var theme = AssembledCardScript.TYPE_THEMES.get(type_key, AssembledCardScript.TYPE_THEMES["NORMAL"])
		var stage_raw = str(card.get("stage", "Basic"))
		
		if locked_notice_panel:
			locked_notice_panel.visible = false
			
		detail_type_icon.visible = true
		detail_type_icon.texture = GameData.get_type_icon_texture(type_key)
		detail_name.text = str(card.get("short_name", "PKMN"))
		var r_info = GameData.get_rarity_display_info(str(card.get("rarity", "Common")))
		var stock = GameData.get_card_stock(cid)
		var tier_str = str(card.get("tier", "C")).strip_edges().to_upper()
		if tier_str == "":
			tier_str = "C"
		var eff = GameData.get_pokemon_effective_stats(cid)
		var lvl = eff.get("level", 1)
		var nat_key = eff.get("nature", "neutral")
		var nat_name = GameData.get_nature_display_name(nat_key)
		var nat_sum = GameData.get_nature_summary(nat_key)
		detail_sub.text = GameData.tr_text(
			"No. %s • Lv. %d • %s Nature • Stage: %s • %s Type • %s %s • [Tier %s] • Copies: x%d",
			"N.º %s • Nv. %d • Naturaleza %s • Fase: %s • Tipo %s • %s %s • [Tier %s] • Copias: x%d"
		) % [p_num, lvl, nat_name, stage_raw, theme["name"], r_info.get("stars", "⭐"), r_info.get("name", "Common"), tier_str, stock]
		
		stats_panel.visible = true
		var evo_target = str(card.get("evolves_to", "")).strip_edges()
		var req_exp_val = GameData.get_pokemon_required_exp(int(card.get("id", -1)))
		var evo_suffix = (GameData.tr_text("  |  ⏫ Evolves to %s (%d EXP)", "  |  ⏫ Evoluciona a %s (%d EXP)") % [evo_target, req_exp_val]) if (evo_target != "" and req_exp_val > 0) else ""
		stats_hp.text = GameData.tr_text("❤️ Max HP: %d HP%s", "❤️ PS Máx.: %d HP%s") % [eff.hp, evo_suffix]
		stats_spd.text = GameData.tr_text("👟 SPD: %d | ⚔️ ATK: %d | 🛡️ DEF: %d", "👟 VEL: %d | ⚔️ ATQ: %d | 🛡️ DEF: %d") % [eff.speed, eff.attack, eff.defense]
		stats_energy.text = GameData.tr_text("🔋 Recovery: +%d EN / turn (Max: %d)  |  🏆 Rank: Tier %s", "🔋 Recarga: +%d EN / turno (Máx: %d)  |  🏆 Rango: Tier %s") % [int(card.get("recover", 1)), int(card.get("energy", 3)), tier_str]
		
		var weak_list = GameData.parse_type_list(str(card.get("weakness", "NONE")))
		if not weak_list.is_empty():
			deb_row.visible = true
			deb_icon.visible = GameData.TYPE_ICON_FILES.has(weak_list[0])
			if deb_icon.visible:
				deb_icon.texture = GameData.get_type_icon_texture(weak_list[0])
			deb_val.text = GameData.tr_text("%s (x2 damage taken)", "%s (x2 daño recibido)") % ", ".join(weak_list)
		else:
			deb_row.visible = true
			deb_icon.visible = false
			deb_val.text = GameData.tr_text("None", "Ninguna")
			
		var card_type = GameData.normalize_type_key(str(card.get("type", "NORMAL")))
		var eff_resists = GameData.get_effective_resistances(card_type, str(card.get("resistant", "")))
		if not eff_resists.is_empty():
			res_row.visible = true
			res_icon.visible = GameData.TYPE_ICON_FILES.has(eff_resists[0])
			if res_icon.visible:
				res_icon.texture = GameData.get_type_icon_texture(eff_resists[0])
			res_val.text = GameData.tr_text("%s (x0.5 damage taken)", "%s (x0.5 daño recibido)") % ", ".join(eff_resists)
		else:
			res_row.visible = true
			res_icon.visible = false
			res_val.text = GameData.tr_text("None", "Ninguna")
			
		# Panel de Mejora de Carta y Naturaleza
		_setup_detail_card_upgrade_panel(cid, card, is_unlocked, index)
			
		# Pasiva
		var pas_name = str(card.get("passive_name", "")).strip_edges()
		var pas_desc = GameData.get_localized_passive_desc(pas_name, str(card.get("passive_desc", "")).strip_edges())
		if pas_name != "":
			passive_panel.visible = true
			passive_title.text = GameData.tr_text("✨ Passive: %s", "✨ Pasiva: %s") % pas_name
			passive_desc.text = pas_desc
		else:
			passive_panel.visible = false
			
		# Movimiento 1 con Icono Oficial
		move1_panel.visible = true
		var m1_name_val = str(card.get("m1_name", "Attack 1"))
		var m1_data = GameData.get_move_data(m1_name_val)
		var m1_dmg_val = int(m1_data.get("dmg", card.get("m1_dmg", 0)))
		var m1_acc_val = int(m1_data.get("accuracy", card.get("m1_acc", 100)))
		var m1_type_val = str(m1_data.get("type", card.get("m1_type", "NORMAL"))).to_upper()
		var m1_cost_val = int(m1_data.get("cost", card.get("m1_cost", 1)))
		var m1_req_val = int(m1_data.get("req", card.get("m1_req", 0)))
		var m1_desc_val = GameData.get_move_description(m1_data)
		if m1_desc_val == "":
			m1_desc_val = str(card.get("m1_effect", "")).strip_edges()
		
		m1_type_icon.visible = true
		m1_type_icon.texture = GameData.get_type_icon_texture(m1_type_val)
		m1_title.text = GameData.tr_text("%s (PWR: %d | ACC: %d%%)", "%s (POD: %d | PREC: %d%%)") % [m1_name_val, m1_dmg_val, m1_acc_val]
		var req_text1 = (" | Req: %d EN" % m1_req_val) if m1_req_val > m1_cost_val else ""
		m1_sub.text = GameData.tr_text("Type: %s | Cost: ⚡ %d%s", "Tipo: %s | Coste: ⚡ %d%s") % [m1_type_val, m1_cost_val, req_text1]
		m1_desc.text = m1_desc_val if m1_desc_val != "" else GameData.tr_text("Basic attack with no secondary effect.", "Ataque básico sin efecto secundario.")
		
		# Movimiento 2 con Icono Oficial
		move2_panel.visible = true
		var m2_name_val = str(card.get("m2_name", "Attack 2"))
		var m2_data = GameData.get_move_data(m2_name_val)
		var m2_dmg_val = int(m2_data.get("dmg", card.get("m2_dmg", 0)))
		var m2_acc_val = int(m2_data.get("accuracy", card.get("m2_acc", 100)))
		var m2_type_val = str(m2_data.get("type", card.get("m2_type", "NORMAL"))).to_upper()
		var m2_cost_val = int(m2_data.get("cost", card.get("m2_cost", 1)))
		var m2_req_val = int(m2_data.get("req", card.get("m2_req", 0)))
		var m2_bcost = int(m2_data.get("boost_cost", card.get("m2_boost_cost", 0)))
		var m2_bdmg = int(m2_data.get("boost_dmg", card.get("m2_boost_dmg", 0)))
		var m2_desc_val = GameData.get_move_description(m2_data)
		if m2_desc_val == "":
			m2_desc_val = str(card.get("m2_effect", "")).strip_edges()
		
		m2_type_icon.visible = true
		m2_type_icon.texture = GameData.get_type_icon_texture(m2_type_val)
		m2_title.text = GameData.tr_text("%s (PWR: %d | ACC: %d%%)", "%s (POD: %d | PREC: %d%%)") % [m2_name_val, m2_dmg_val, m2_acc_val]
		var req_text2 = (" | Req: %d EN" % m2_req_val) if m2_req_val > m2_cost_val else ""
		m2_sub.text = GameData.tr_text("Type: %s | Cost: ⚡ %d%s", "Tipo: %s | Coste: ⚡ %d%s") % [m2_type_val, m2_cost_val, req_text2]
		if m2_bcost > 0:
			m2_boost.visible = true
			var boost_txt = GameData.format_move_boost_summary(m2_bcost, m2_bdmg, str(m2_data.get("effect_type", card.get("m2_effect_type", ""))), m2_desc_val)
			m2_boost.text = GameData.tr_text("🔥 Boost (+%d⚡): %s", "🔥 Impulso (+%d⚡): %s") % [m2_bcost, boost_txt]
		else:
			m2_boost.visible = false
		m2_desc.text = m2_desc_val if m2_desc_val != "" else GameData.tr_text("Secondary attack.", "Ataque secundario.")
	else:
		# Si NO la tienes: solo número en Pokédex y ??? en los datos
		_setup_detail_card_upgrade_panel(cid, card, false, index)
		if locked_notice_panel:
			locked_notice_panel.visible = true
			
		detail_type_icon.visible = false
		detail_type_icon.texture = null
		detail_name.text = "???"
		detail_sub.text = "No. %s • Stage: ??? • Type: ???" % p_num
		
		stats_panel.visible = true
		stats_hp.text = "❤️ Max HP: ??? HP"
		stats_spd.text = "👟 Speed: ??? SPD"
		stats_energy.text = "🔋 Recovery: ??? EN / turn"
		
		deb_row.visible = true
		deb_icon.visible = false
		deb_val.text = "???"
		
		res_row.visible = true
		res_icon.visible = false
		res_val.text = "???"
		
		passive_panel.visible = true
		passive_title.text = "✨ Passive Ability"
		passive_desc.text = "???"
		
		move1_panel.visible = true
		m1_type_icon.visible = false
		m1_type_icon.texture = null
		m1_title.text = "??? (?? DMG)"
		m1_sub.text = "Type: ??? | Cost: ⚡ ?"
		m1_desc.text = "Move data not discovered."
		
		move2_panel.visible = true
		m2_type_icon.visible = false
		m2_type_icon.texture = null
		m2_title.text = "??? (?? DMG)"
		m2_sub.text = "Type: ??? | Cost: ⚡ ?"
		m2_boost.visible = false
		m2_desc.text = "Move data not discovered."
		
	# 3. Cadena evolutiva estilo Pokédex
	if details_box:
		for child in details_box.get_children():
			if child.name.begins_with("EvoChainPanel") or child.has_meta("is_evo_chain_panel"):
				details_box.remove_child(child)
				child.queue_free()
		var evo_view = GameData.build_evolution_chain_view(cid, func(target_id: int):
			_on_evolution_chain_card_clicked(target_id)
		)
		if evo_view:
			evo_view.name = "EvoChainPanel"
			evo_view.set_meta("is_evo_chain_panel", true)
			details_box.add_child(evo_view)

	# 4. Actualizar página y botones
	collection_page_lbl.text = "%d / %d" % [index + 1, current_sorted_collection.size()]

func _on_evolution_chain_card_clicked(target_id: int) -> void:
	if target_id == -1:
		return
	for i in range(current_sorted_collection.size()):
		if int(current_sorted_collection[i].get("id", -1)) == target_id:
			current_collection_index = i
			show_collection_card(i)
			return
	for i in range(all_catalog_cards.size()):
		if int(all_catalog_cards[i].get("id", -1)) == target_id:
			col_filter_owned = "ALL"
			current_sorted_collection = get_sorted_cards(all_catalog_cards, collection_sort_mode)
			for j in range(current_sorted_collection.size()):
				if int(current_sorted_collection[j].get("id", -1)) == target_id:
					current_collection_index = j
					show_collection_card(j)
					return
			break

var nature_selection_modal: Control = null

func _setup_detail_card_upgrade_panel(cid: int, card: Dictionary, is_unlocked: bool, current_idx: int) -> void:
	if not details_box:
		return
	for child in details_box.get_children():
		if child.name.begins_with("CardUpgradePanel") or child.has_meta("is_card_upgrade_panel"):
			details_box.remove_child(child)
			child.queue_free()
		
	if not is_unlocked:
		return
		
	var eff = GameData.get_pokemon_effective_stats(cid)
	var lvl = eff.get("level", 1)
	var nat_key = eff.get("nature", "neutral")
	var nat_name = GameData.get_nature_display_name(nat_key)
	var nat_sum = GameData.get_nature_summary(nat_key)
	var cur_gold = GameData.get_active_campaign_gold()
	var is_es = (GameData.settings_language == "es")
	
	var panel = PanelContainer.new()
	panel.name = "CardUpgradePanel"
	panel.set_meta("is_card_upgrade_panel", true)
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.13, 0.20, 0.95)
	sb.border_color = Color(0.3, 0.55, 0.8, 0.7)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", sb)
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 10)
	panel.add_child(margin)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	margin.add_child(vbox)
	
	# Header
	var title = Label.new()
	title.text = "⏫ MEJORA DE CARTA & NATURALEZA (LV 1-10)" if is_es else "⏫ CARD UPGRADES & NATURE (LV 1-10)"
	title.add_theme_font_size_override("font_size", 12)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	vbox.add_child(title)
	
	# Evolutionary line notice
	var line_names = GameData.get_pokemon_line_member_names(cid)
	var line_lbl = Label.new()
	line_lbl.text = "🔗 " + ("Afecta a toda la línea: %s" if is_es else "Shared by evolution line: %s") % ", ".join(line_names)
	line_lbl.add_theme_font_size_override("font_size", 9)
	line_lbl.add_theme_color_override("font_color", Color(0.5, 0.85, 0.95))
	line_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(line_lbl)
	
	# Level Row
	var lvl_row = HBoxContainer.new()
	lvl_row.add_theme_constant_override("separation", 8)
	
	var star_str = ""
	for s in range(1, 11):
		star_str += "★" if s <= lvl else "☆"
		
	var lvl_lbl = Label.new()
	lvl_lbl.text = ("⭐ Nivel %d/10  [%s]" if is_es else "⭐ Level %d/10  [%s]") % [lvl, star_str]
	lvl_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lvl_lbl.add_theme_font_size_override("font_size", 11)
	lvl_lbl.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4))
	lvl_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lvl_row.add_child(lvl_lbl)
	
	if lvl < GameData.MAX_CARD_LEVEL:
		var next_cost = GameData.get_card_level_up_cost(lvl)
		var btn_lvl = Button.new()
		btn_lvl.text = ("⏫ Subir a Lv. %d (%d G)" if is_es else "⏫ Level Up to Lv. %d (%d G)") % [lvl + 1, next_cost]
		btn_lvl.custom_minimum_size = Vector2(140, 30)
		btn_lvl.add_theme_font_size_override("font_size", 10)
		var can_afford = (cur_gold >= next_cost)
		btn_lvl.disabled = not can_afford
		if can_afford:
			_apply_retro_button_style(btn_lvl, Color(0.2, 0.6, 0.35), Color(0.35, 0.85, 0.5), false)
		else:
			_apply_retro_button_style(btn_lvl, Color(0.3, 0.35, 0.4), Color(0.4, 0.45, 0.5), false)
		btn_lvl.pressed.connect(func():
			btn_lvl.disabled = true
			var u_res = GameData.upgrade_pokemon_line_level(cid)
			if u_res.get("success", false):
				GameData.play_combat_sfx("level_up")
				show_collection_card(current_idx)
			else:
				btn_lvl.disabled = false
		)
		lvl_row.add_child(btn_lvl)
	else:
		var max_lbl = Label.new()
		max_lbl.text = "👑 " + ("¡NIVEL MÁXIMO!" if is_es else "MAX LEVEL!")
		max_lbl.add_theme_font_size_override("font_size", 10)
		max_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
		lvl_row.add_child(max_lbl)
	vbox.add_child(lvl_row)
	
	# Nature Row
	var nat_row = HBoxContainer.new()
	nat_row.add_theme_constant_override("separation", 8)
	
	var nat_lbl = Label.new()
	nat_lbl.text = "🍃 %s: %s (%s)" % [
		"Naturaleza" if is_es else "Nature",
		nat_name,
		nat_sum
	]
	nat_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nat_lbl.add_theme_font_size_override("font_size", 11)
	nat_lbl.add_theme_color_override("font_color", Color(0.65, 0.95, 0.7))
	nat_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nat_row.add_child(nat_lbl)
	
	var btn_nat = Button.new()
	if GameData.player_mints > 0:
		btn_nat.text = ("🍃 Menta (%d)" if is_es else "🍃 Mint (%d)") % GameData.player_mints
	else:
		btn_nat.text = "🍃 " + ("Menta (500 G)" if is_es else "Mint (500 G)")
	btn_nat.custom_minimum_size = Vector2(130, 30)
	btn_nat.add_theme_font_size_override("font_size", 10)
	_apply_retro_button_style(btn_nat, Color(0.25, 0.55, 0.45), Color(0.4, 0.8, 0.65), false)
	btn_nat.pressed.connect(func():
		_open_nature_selection_modal(cid, current_idx)
	)
	nat_row.add_child(btn_nat)
	vbox.add_child(nat_row)
	
	# Insert into details_box right after stats_panel
	details_box.add_child(panel)
	if stats_panel:
		var sp_idx = stats_panel.get_index()
		details_box.move_child(panel, sp_idx + 1)

func _open_nature_selection_modal(cid: int, card_idx: int) -> void:
	if nature_selection_modal != null:
		nature_selection_modal.queue_free()
		
	var is_es = (GameData.settings_language == "es")
	var pkmn_name = GameData.get_pokemon_data(cid).get("name", "PKMN")
	var line_names = GameData.get_pokemon_line_member_names(cid)
	var cur_nature = GameData.get_pokemon_line_nature(cid)
	var cur_gold = GameData.get_active_campaign_gold()
	
	nature_selection_modal = Control.new()
	nature_selection_modal.name = "NatureSelectionModal"
	nature_selection_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	nature_selection_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	nature_selection_modal.z_index = 80
	add_child(nature_selection_modal)
	
	var backdrop = ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0, 0, 0, 0.75)
	nature_selection_modal.add_child(backdrop)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	nature_selection_modal.add_child(center)
	
	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(480, 520)
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.10, 0.13, 0.19, 0.98)
	sb.border_color = Color(0.35, 0.75, 0.55, 0.9)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	panel.add_child(margin)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	margin.add_child(vbox)
	
	# Title Row
	var head_row = HBoxContainer.new()
	var title = Label.new()
	title.text = "🍃 SELECCIONAR NATURALEZA" if is_es else "🍃 SELECT NATURE"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", Color(0.4, 0.95, 0.65))
	head_row.add_child(title)
	
	var btn_close = Button.new()
	btn_close.text = "✕"
	btn_close.custom_minimum_size = Vector2(30, 30)
	btn_close.pressed.connect(func(): nature_selection_modal.queue_free())
	head_row.add_child(btn_close)
	vbox.add_child(head_row)
	
	var sub = Label.new()
	sub.text = ("Modifica la naturaleza para %s y toda su línea evolutiva (%s)." if is_es else "Change nature for %s and its evolutionary line (%s).") % [pkmn_name, ", ".join(line_names)]
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 10)
	sub.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
	vbox.add_child(sub)
	
	var mint_info_lbl = Label.new()
	if GameData.player_mints > 0:
		mint_info_lbl.text = ("🎒 Mentas en posesión: %d (Se consumirá 1 Menta)" if is_es else "🎒 Mints owned: %d (1 Mint will be consumed)") % GameData.player_mints
		mint_info_lbl.add_theme_color_override("font_color", Color(0.4, 0.9, 0.5))
	else:
		mint_info_lbl.text = ("💰 Mentas en posesión: 0 (Costo: 500 G • Oro actual: %d G)" if is_es else "💰 Mints owned: 0 (Cost: 500 G • Current Gold: %d G)") % cur_gold
		mint_info_lbl.add_theme_color_override("font_color", Color(1.0, 0.8, 0.3) if cur_gold >= 500 else Color(0.9, 0.45, 0.45))
	mint_info_lbl.add_theme_font_size_override("font_size", 10)
	vbox.add_child(mint_info_lbl)
	
	var sep = HSeparator.new()
	vbox.add_child(sep)
	
	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)
	
	var list_vbox = VBoxContainer.new()
	list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_vbox.add_theme_constant_override("separation", 6)
	scroll.add_child(list_vbox)
	
	for nat_key in GameData.NATURES:
		var n_entry = GameData.NATURES[nat_key]
		var is_this_current = (nat_key == cur_nature)
		var n_name = str(n_entry.get("name_es" if is_es else "name_en", nat_key.capitalize()))
		var n_sum = GameData.get_nature_summary(nat_key)
		
		var row_btn = Button.new()
		row_btn.custom_minimum_size = Vector2(0, 42)
		row_btn.focus_mode = Control.FOCUS_NONE
		
		var r_sb = StyleBoxFlat.new()
		if is_this_current:
			r_sb.bg_color = Color(0.18, 0.28, 0.24, 0.95)
			r_sb.border_color = Color(0.4, 0.9, 0.6, 0.9)
			r_sb.set_border_width_all(2)
		else:
			r_sb.bg_color = Color(0.08, 0.11, 0.16, 0.9)
			r_sb.border_color = Color(0.25, 0.35, 0.45, 0.6)
			r_sb.set_border_width_all(1)
		r_sb.set_corner_radius_all(6)
		row_btn.add_theme_stylebox_override("normal", r_sb)
		
		var r_sb_hover = r_sb.duplicate()
		r_sb_hover.bg_color = r_sb_hover.bg_color.lightened(0.1)
		row_btn.add_theme_stylebox_override("hover", r_sb_hover)
		
		var r_margin = MarginContainer.new()
		r_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
		r_margin.add_theme_constant_override("margin_left", 8)
		r_margin.add_theme_constant_override("margin_right", 8)
		row_btn.add_child(r_margin)
		
		var r_hbox = HBoxContainer.new()
		r_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		r_margin.add_child(r_hbox)
		
		var n_title_lbl = Label.new()
		n_title_lbl.text = n_name + (" (Actual)" if is_this_current else "")
		n_title_lbl.custom_minimum_size = Vector2(120, 0)
		n_title_lbl.add_theme_font_size_override("font_size", 11)
		n_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4) if is_this_current else Color.WHITE)
		r_hbox.add_child(n_title_lbl)
		
		var n_sum_lbl = Label.new()
		n_sum_lbl.text = n_sum
		n_sum_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		n_sum_lbl.add_theme_font_size_override("font_size", 10)
		n_sum_lbl.add_theme_color_override("font_color", Color(0.4, 0.85, 1.0) if nat_key == "neutral" else Color(0.65, 0.95, 0.7))
		r_hbox.add_child(n_sum_lbl)
		
		var action_text = "✓" if is_this_current else ("Usar Menta" if GameData.player_mints > 0 else "500 G")
		var act_lbl = Label.new()
		act_lbl.text = action_text
		act_lbl.add_theme_font_size_override("font_size", 10)
		act_lbl.add_theme_color_override("font_color", Color(0.4, 0.9, 0.5) if (GameData.player_mints > 0 or cur_gold >= 500) else Color(0.8, 0.4, 0.4))
		r_hbox.add_child(act_lbl)
		
		if not is_this_current and (GameData.player_mints > 0 or cur_gold >= 500):
			row_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			var chosen_key = nat_key
			row_btn.pressed.connect(func():
				row_btn.disabled = true
				var use_mint_item = (GameData.player_mints > 0)
				if not use_mint_item:
					GameData.add_active_campaign_gold(-500)
				GameData.set_pokemon_line_nature(cid, chosen_key, use_mint_item)
				GameData.play_combat_sfx("purchase")
				nature_selection_modal.queue_free()
				if card_idx >= 0 and card_idx < current_sorted_collection.size():
					show_collection_card(card_idx)
			)
		elif not is_this_current:
			row_btn.disabled = true
			
		list_vbox.add_child(row_btn)

func _update_detail_fav_button_visuals(is_fav: bool) -> void:
	if not btn_col_fav_toggle:
		return
	var is_es = (GameData.settings_language == "es")
	if is_fav:
		btn_col_fav_toggle.text = "⭐ " + ("En Favoritos" if is_es else "Favorited")
		_apply_retro_button_style(btn_col_fav_toggle, Color(0.85, 0.70, 0.15), Color(1.0, 0.85, 0.25))
	else:
		btn_col_fav_toggle.text = "☆ " + ("Añadir Favorito" if is_es else "Add to Favorites")
		_apply_retro_button_style(btn_col_fav_toggle, Color(0.25, 0.40, 0.55), Color(0.35, 0.55, 0.75))

func _on_prev_card_pressed() -> void:
	if current_sorted_collection.is_empty():
		return
	current_collection_index = (current_collection_index - 1 + current_sorted_collection.size()) % current_sorted_collection.size()
	show_collection_card(current_collection_index)

func _on_next_card_pressed() -> void:
	if current_sorted_collection.is_empty():
		return
	current_collection_index = (current_collection_index + 1) % current_sorted_collection.size()
	show_collection_card(current_collection_index)

# --- AJUSTES Y AUDIO ---
var _last_sfx_preview_time: int = 0

func _apply_audio_settings() -> void:
	if language_option:
		var target_idx = 1 if GameData.settings_language == "es" else 0
		if language_option.selected != target_idx:
			language_option.select(target_idx)
	if bgm_player:
		bgm_player.volume_db = GameData.get_music_db()
	if music_slider:
		music_slider.set_value_no_signal(GameData.settings_music_volume)
	if music_vol_value_lbl:
		music_vol_value_lbl.text = "%d%%" % int(GameData.settings_music_volume * 100.0)
	if mute_music_check:
		mute_music_check.set_pressed_no_signal(GameData.settings_music_muted)
		
	if sfx_slider:
		sfx_slider.set_value_no_signal(GameData.settings_sfx_volume)
	if sfx_vol_value_lbl:
		sfx_vol_value_lbl.text = "%d%%" % int(GameData.settings_sfx_volume * 100.0)
	if mute_sfx_check:
		mute_sfx_check.set_pressed_no_signal(GameData.settings_sfx_muted)

func _on_language_option_selected(index: int) -> void:
	var new_lang = "es" if index == 1 else "en"
	GameData.set_language(new_lang)
	GameData.play_combat_sfx("hit_normal")

func _on_language_changed(_new_lang: String) -> void:
	if language_option:
		var target_idx = 1 if GameData.settings_language == "es" else 0
		if language_option.selected != target_idx:
			language_option.select(target_idx)
	if _pending_tutorial_after_settings and btn_close_settings:
		btn_close_settings.text = "🌟 Continuar al Tutorial ➡️" if GameData.is_spanish() else "🌟 Continue to Tutorial ➡️"
	_update_lobby_header_badge()
	_refresh_settings_gba_frame_buttons()
	_refresh_notif_settings_ui()
	_refresh_notifications_from_local_state(false)
	if info_version_lbl:
		info_version_lbl.text = "Version: %s • Pokémon Battle Frontier" % GameData.GAME_VERSION
	GameData.apply_language_to_scene_tree()

func _on_music_slider_changed(value: float) -> void:
	GameData.settings_music_volume = value
	if music_vol_value_lbl:
		music_vol_value_lbl.text = "%d%%" % int(value * 100.0)
	_apply_audio_settings()
	GameData.save_profile()

func _on_mute_music_toggled(pressed: bool) -> void:
	GameData.settings_music_muted = pressed
	_apply_audio_settings()
	GameData.save_profile()

func _on_sfx_slider_changed(value: float) -> void:
	GameData.settings_sfx_volume = value
	if sfx_vol_value_lbl:
		sfx_vol_value_lbl.text = "%d%%" % int(value * 100.0)
	_apply_audio_settings()
	GameData.save_profile()
	
	var now = Time.get_ticks_msec()
	if now - _last_sfx_preview_time > 180 and not GameData.settings_sfx_muted and value > 0.01:
		_last_sfx_preview_time = now
		GameData.play_combat_sfx("hit_normal")

func _on_mute_sfx_toggled(pressed: bool) -> void:
	GameData.settings_sfx_muted = pressed
	_apply_audio_settings()
	GameData.save_profile()
	if not pressed and GameData.settings_sfx_volume > 0.01:
		GameData.play_combat_sfx("hit_normal")

func _on_settings_pressed() -> void:
	_apply_audio_settings()
	_refresh_settings_gba_frame_buttons()
	_refresh_notif_settings_ui()
	_ensure_settings_qa_button()
	if info_version_lbl:
		info_version_lbl.text = "Version: %s • Pokémon Battle Frontier" % GameData.GAME_VERSION
	settings_modal.visible = true

func _ensure_settings_qa_button() -> void:
	var settings_box = get_node_or_null("SettingsModal/SettingsBox")
	if not settings_box:
		return
	var btn: Button = settings_box.get_node_or_null("BtnQADiagnostics")
	if not btn:
		btn = Button.new()
		btn.name = "BtnQADiagnostics"
		btn.custom_minimum_size = Vector2(0, 30)
		btn.add_theme_font_size_override("font_size", 11)
		btn.pressed.connect(func():
			if has_node("/root/BugMonitor"):
				get_node("/root/BugMonitor").open_diagnostics_overlay(self)
		)
		settings_box.add_child(btn)
		if btn_close_settings and btn_close_settings.get_parent() == settings_box:
			settings_box.move_child(btn, max(0, btn_close_settings.get_index()))
	var bm = get_node_or_null("/root/BugMonitor")
	var errs = bm.error_count if bm else 0
	var badge = " (⚠️ %d)" % errs if errs > 0 else " (OK)"
	btn.text = ("🛠️ QA / Diagnóstico" if GameData.is_spanish() else "🛠️ QA / Diagnostics") + badge

var _gba_frame_picker_btns: Dictionary = {}
var _gba_frame_header_lbl: Label = null

func _setup_settings_gba_frame_picker() -> void:
	var settings_box = get_node_or_null("SettingsModal/SettingsBox")
	if not settings_box or settings_box.get_node_or_null("GbaFramePanel") != null:
		return

	var panel = PanelContainer.new()
	panel.name = "GbaFramePanel"
	GameData.apply_gba_frame(panel, "", 12, 8, 0.97)

	var vb = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	panel.add_child(vb)

	_gba_frame_header_lbl = Label.new()
	_gba_frame_header_lbl.add_theme_font_size_override("font_size", 12)
	_gba_frame_header_lbl.add_theme_color_override("font_color", Color(1, 0.85, 0.3, 1))
	vb.add_child(_gba_frame_header_lbl)

	var grid = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	vb.add_child(grid)

	_gba_frame_picker_btns.clear()
	for entry in GameData.GBA_UI_FRAMES:
		var f_key = str(entry["key"])
		var btn = Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 30)
		btn.add_theme_font_size_override("font_size", 10)
		btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		btn.focus_mode = Control.FOCUS_NONE
		var sb = GameData.create_gba_frame_stylebox(f_key, 6, 4, 1.0)
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb)
		btn.add_theme_stylebox_override("pressed", sb)
		btn.pressed.connect(func():
			GameData.set_ui_frame(f_key, true)
			GameData.play_combat_sfx("hit_normal")
		)
		grid.add_child(btn)
		_gba_frame_picker_btns[f_key] = btn

	var lang_p = settings_box.get_node_or_null("LanguagePanel")
	settings_box.add_child(panel)
	if lang_p:
		settings_box.move_child(panel, lang_p.get_index() + 1)
	_refresh_settings_gba_frame_buttons()

func _refresh_settings_gba_frame_buttons() -> void:
	var is_es = GameData.is_spanish()
	if _gba_frame_header_lbl:
		_gba_frame_header_lbl.text = "🎨 ESTILO DE MARCO GBA (FireRed / Esmeralda)" if is_es else "🎨 GBA WINDOW FRAME (FireRed / Emerald)"
	for entry in GameData.GBA_UI_FRAMES:
		var f_key = str(entry["key"])
		var btn: Button = _gba_frame_picker_btns.get(f_key, null)
		if not btn or not is_instance_valid(btn):
			continue
		var lbl_name = str(entry["name_es" if is_es else "name_en"])
		var is_sel = (GameData.settings_ui_frame == f_key)
		btn.text = ("✓ " + lbl_name) if is_sel else lbl_name
		btn.add_theme_color_override("font_color", Color("#FFE066") if is_sel else Color(0.88, 0.92, 0.98))

func _on_ui_frame_changed(_new_frame: String) -> void:
	_refresh_settings_gba_frame_buttons()
	_refresh_all_gba_frames()

func _refresh_all_gba_frames() -> void:
	var stage_panel = find_child("MainCombatStage", true, false)
	if stage_panel:
		GameData.apply_gba_frame(stage_panel, "", 8, 8, 0.78)
	var panel_paths = [
		"SettingsModal/SettingsBox/LanguagePanel",
		"SettingsModal/SettingsBox/GbaFramePanel",
		"SettingsModal/SettingsBox/AudioPanel",
		"SettingsModal/SettingsBox/InfoPanel",
		"CloudNoticeModal/CloudCard",
		"EraseConfirmModal/EraseCard",
		"UpdateModal/UpdateCard",
		"ShopModal/Box/PackPanel",
		"DailyModal/DailyBox/DailyCalendarPanel",
		"DailyModal/DailyBox/DailyMissionsPanel",
		"DailyModal/DailyBox/ChestPanel",
		"CampaignHubModal/Box/ModesScroll/ModesVBox/CardAdventure",
		"CampaignHubModal/Box/ModesScroll/ModesVBox/CardTournament",
		"CampaignHubModal/Box/ModesScroll/ModesVBox/CardLootRates",
		"AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp1",
		"AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp2",
		"AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp3",
		"AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp4",
		"AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp5",
		"AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp6",
		"AdventureEpisodesModal/Box/EpisodesScroll/EpisodesVBox/CardAdventureEp7",
		"CampaignModal/Box/StatusCard",
		"CollectionModal/DetailView/DetailsScroll/DetailsBox/HeaderPanel",
		"CollectionModal/DetailView/DetailsScroll/DetailsBox/LockedNoticePanel",
		"CollectionModal/DetailView/DetailsScroll/DetailsBox/StatsPanel",
		"CollectionModal/DetailView/DetailsScroll/DetailsBox/PassivePanel",
		"CollectionModal/DetailView/DetailsScroll/DetailsBox/Move1Panel",
		"CollectionModal/DetailView/DetailsScroll/DetailsBox/Move2Panel"
	]
	for p_path in panel_paths:
		var node = get_node_or_null(p_path)
		if node is PanelContainer:
			GameData.apply_gba_frame(node, "", 12, 10, 0.96)
	var named_panels = [
		"LanguagePanel", "GbaFramePanel", "NotifSettingsPanel", "AudioPanel", "InfoPanel",
		"AvatarCard", "TrainerInfoCard", "StatsCard", "ShopSection",
		"OnlineHubCard", "OnlineTourneyCardFrame", "NotifCenterCard"
	]
	for n_name in named_panels:
		var node = find_child(n_name, true, false)
		if node is PanelContainer:
			GameData.apply_gba_frame(node, "", 12, 10, 0.96)
	if _notif_toast_panel and is_instance_valid(_notif_toast_panel):
		GameData.apply_gba_frame(_notif_toast_panel, _notif_toast_frame_key, 10, 8, 0.98)
	if welcome_card is PanelContainer:
		GameData.apply_gba_frame(welcome_card, "", 14, 12, 0.97)
	if online_card is PanelContainer:
		GameData.apply_gba_frame(online_card, "", 14, 12, 0.97)

# ==============================================================================
# --- SISTEMA DE ACTUALIZACIONES (UPDATER LEVEL 1 - GITHUB RELEASES) ---
# ==============================================================================

func _compare_versions(v1_str: String, v2_str: String) -> int:
	var v1_clean = v1_str.strip_edges().trim_prefix("v").trim_prefix("V")
	var v2_clean = v2_str.strip_edges().trim_prefix("v").trim_prefix("V")
	
	var v1_base = v1_clean.split("-")[0].split("+")[0]
	var v2_base = v2_clean.split("-")[0].split("+")[0]
	
	var parts1 = v1_base.split(".")
	var parts2 = v2_base.split(".")
	
	var max_len = max(parts1.size(), parts2.size())
	for i in range(max_len):
		var num1 = int(parts1[i]) if i < parts1.size() else 0
		var num2 = int(parts2[i]) if i < parts2.size() else 0
		if num1 > num2:
			return 1
		elif num1 < num2:
			return -1
	return 0

func _format_file_size(bytes: int) -> String:
	if bytes <= 0:
		return ""
	if bytes < 1024 * 1024:
		return "%.1f KB" % (float(bytes) / 1024.0)
	return "%.1f MB" % (float(bytes) / (1024.0 * 1024.0))

func _on_check_update_pressed() -> void:
	if btn_check_update:
		btn_check_update.disabled = true
	if update_status_lbl:
		update_status_lbl.visible = true
		update_status_lbl.text = "⏳ Checking GitHub for updates..."
		update_status_lbl.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9, 1))
	
	var http = HTTPRequest.new()
	http.name = "UpdateCheckerHTTP"
	add_child(http)
	http.request_completed.connect(_on_update_http_completed.bind(http))
	
	var url = "https://api.github.com/repos/yodef/PKMN-Battle-Frontier/releases/latest"
	var headers = [
		"User-Agent: PKMN-Battle-Frontier-App",
		"Accept: application/vnd.github.v3+json"
	]
	var err = http.request(url, headers)
	if err != OK:
		if btn_check_update:
			btn_check_update.disabled = false
		if update_status_lbl:
			update_status_lbl.text = "⚠️ Could not start update request (Error %d)." % err
			update_status_lbl.add_theme_color_override("font_color", Color(1, 0.45, 0.45, 1))
		http.queue_free()

func _on_update_http_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray, http_node: HTTPRequest) -> void:
	if is_instance_valid(http_node):
		http_node.queue_free()
	if btn_check_update:
		btn_check_update.disabled = false
		
	if result != HTTPRequest.RESULT_SUCCESS:
		if update_status_lbl:
			update_status_lbl.visible = true
			if GameData.update_direct_fallback_url != "":
				update_status_lbl.text = "⚠️ Network error. Fallback URL available."
			else:
				update_status_lbl.text = "⚠️ Network error while checking for updates."
			update_status_lbl.add_theme_color_override("font_color", Color(1, 0.45, 0.45, 1))
		return
		
	if response_code == 404:
		if update_status_lbl:
			update_status_lbl.visible = true
			update_status_lbl.text = "✅ Your game is up to date! (%s)\n(No newer releases found online)" % GameData.GAME_VERSION
			update_status_lbl.add_theme_color_override("font_color", Color(0.3, 1, 0.45, 1))
		return
		
	if response_code != 200:
		if update_status_lbl:
			update_status_lbl.visible = true
			update_status_lbl.text = "⚠️ Server responded with HTTP code %d." % response_code
			update_status_lbl.add_theme_color_override("font_color", Color(1, 0.7, 0.3, 1))
		return
		
	var body_text = body.get_string_from_utf8()
	var json = JSON.new()
	var parse_err = json.parse(body_text)
	if parse_err != OK or not (json.data is Dictionary):
		if update_status_lbl:
			update_status_lbl.visible = true
			update_status_lbl.text = "⚠️ Could not parse release information."
			update_status_lbl.add_theme_color_override("font_color", Color(1, 0.45, 0.45, 1))
		return
		
	var release_data: Dictionary = json.data
	var tag_name: String = str(release_data.get("tag_name", "")).strip_edges()
	
	if tag_name.is_empty():
		if update_status_lbl:
			update_status_lbl.visible = true
			update_status_lbl.text = "✅ Your game is up to date! (%s)" % GameData.GAME_VERSION
			update_status_lbl.add_theme_color_override("font_color", Color(0.3, 1, 0.45, 1))
		return
		
	var comp = _compare_versions(tag_name, GameData.GAME_VERSION)
	if comp > 0:
		_notif_update_release_data = release_data
		if update_status_lbl:
			update_status_lbl.visible = true
			update_status_lbl.text = "🎉 New update available: %s!" % tag_name
			update_status_lbl.add_theme_color_override("font_color", Color(0.35, 0.85, 1, 1))
		_refresh_notifications_from_local_state(false)
		_show_update_modal(release_data)
	else:
		if update_status_lbl:
			update_status_lbl.visible = true
			update_status_lbl.text = "✅ Your game is up to date! (%s)" % GameData.GAME_VERSION
			update_status_lbl.add_theme_color_override("font_color", Color(0.3, 1, 0.45, 1))

func _show_update_modal(release_data: Dictionary) -> void:
	_latest_release_info = release_data
	var tag_name: String = str(release_data.get("tag_name", ""))
	var rel_name: String = str(release_data.get("name", ""))
	var body_txt: String = str(release_data.get("body", ""))
	
	if update_title:
		update_title.text = "🚀 NEW UPDATE AVAILABLE!"
	if update_subtitle:
		var display_title = rel_name if not rel_name.is_empty() else tag_name
		update_subtitle.text = "%s (Installed: %s)" % [display_title, GameData.GAME_VERSION]
	if update_notes:
		update_notes.text = body_txt if not body_txt.strip_edges().is_empty() else "No detailed changelog provided."
		
	# Select best asset or fallback
	_target_download_url = ""
	var assets: Array = release_data.get("assets", [])
	var os_name: String = OS.get_name().to_lower()
	var selected_asset_name: String = ""
	var selected_asset_size: int = 0
	
	if os_name == "android":
		for a in assets:
			if a is Dictionary:
				var aname: String = str(a.get("name", "")).to_lower()
				if aname.ends_with(".apk"):
					_target_download_url = str(a.get("browser_download_url", ""))
					selected_asset_name = str(a.get("name", ""))
					selected_asset_size = int(a.get("size", 0))
					break
	elif os_name == "windows":
		for a in assets:
			if a is Dictionary:
				var aname: String = str(a.get("name", "")).to_lower()
				if aname.ends_with(".zip") or aname.ends_with(".exe") or "windows" in aname or "win" in aname:
					_target_download_url = str(a.get("browser_download_url", ""))
					selected_asset_name = str(a.get("name", ""))
					selected_asset_size = int(a.get("size", 0))
					break
					
	if _target_download_url.is_empty() and GameData.update_direct_fallback_url != "":
		_target_download_url = GameData.update_direct_fallback_url
		selected_asset_name = "Direct Link"
		
	if _target_download_url.is_empty():
		_target_download_url = str(release_data.get("html_url", "https://github.com/yodef/PKMN-Battle-Frontier/releases"))
		selected_asset_name = "GitHub Release"
		
	if btn_update_download:
		if os_name == "web":
			btn_update_download.text = "🔄 Reload Game to Update"
		elif not selected_asset_name.is_empty():
			var size_txt = (" (" + _format_file_size(selected_asset_size) + ")") if selected_asset_size > 0 else ""
			btn_update_download.text = "📥 Download %s%s" % [selected_asset_name, size_txt]
		else:
			btn_update_download.text = "📥 Download Update"
			
	if update_modal:
		update_modal.visible = true

func _on_update_download_pressed() -> void:
	if OS.has_feature("web") and ClassDB.class_exists("JavaScriptBridge"):
		JavaScriptBridge.eval("window.location.reload(true);")
		return
	if not _target_download_url.is_empty():
		OS.shell_open(_target_download_url)

func _on_update_github_pressed() -> void:
	var gh_url: String = str(_latest_release_info.get("html_url", "https://github.com/yodef/PKMN-Battle-Frontier/releases"))
	OS.shell_open(gh_url)

func _on_update_close_pressed() -> void:
	if update_modal:
		update_modal.visible = false

# --- PANTALLA DE ACCESO / LOGIN ---
func _show_login_screen() -> void:
	if OS.has_feature("web"):
		login_modal.visible = false
		GameData.session_entered_lobby = true
		return
	login_modal.visible = true
	var is_es: bool = (GameData.settings_language == "es")
	var cp_lnk = login_modal.find_child("PkmnCopyrightLink", true, false) as LinkButton
	if cp_lnk:
		cp_lnk.text = "© The Pokémon Company — Aviso Legal y Copyright" if is_es else "© The Pokémon Company — Legal & Copyright"
	var has_saved = GameData.has_saved_profile()
	if has_saved:
		if is_instance_valid(profile_detected_lbl):
			var email_tag = ("  |  📧 " + GameData.profile_email) if not GameData.profile_email.is_empty() else " (Guest)"
			profile_detected_lbl.text = "👤 %s%s  |  💎 %d  |  🍬 %d" % [
				GameData.profile_name,
				email_tag,
				GameData.player_diamonds,
				GameData.player_rare_candies
			]
		if is_es:
			btn_login_play.text = "▶  CONTINUAR COMO %s\n(Entrar a Battle Frontier)" % GameData.profile_name.to_upper()
		else:
			btn_login_play.text = "▶  CONTINUE AS %s\n(Enter Battle Frontier)" % GameData.profile_name.to_upper()
	else:
		# En Web: Si no hay perfil local en IndexedDB, verificar si localStorage recuerda la cuenta de Google
		if OS.has_feature("web") and ClassDB.class_exists("JavaScriptBridge"):
			var remembered_str = JavaScriptBridge.eval("window.getRememberedCloudUser ? window.getRememberedCloudUser() : ''")
			if remembered_str != null and typeof(remembered_str) == TYPE_STRING and not str(remembered_str).is_empty():
				var remembered_dict = JSON.parse_string(str(remembered_str))
				if typeof(remembered_dict) == TYPE_DICTIONARY:
					var rem_email = str(remembered_dict.get("email", "")).strip_edges()
					if not rem_email.is_empty():
						if is_instance_valid(profile_detected_lbl):
							profile_detected_lbl.text = "☁️ Google Account: %s\n⏳ Restoring game save from cloud..." % rem_email
						btn_login_play.disabled = true
						CloudSync.load_profile_from_cloud(rem_email, func(ok: bool, data: Dictionary, _msg: String):
							btn_login_play.disabled = false
							if ok:
								var prof = data.get("profile", {})
								var cloud_alias = str(prof.get("trainer_alias", prof.get("name", ""))).strip_edges()
								if (cloud_alias.is_empty() or cloud_alias == "Trainer") and not GameData.profile_name.is_empty() and GameData.profile_name != "Trainer":
									data["profile"]["trainer_alias"] = GameData.profile_name
									data["profile"]["name"] = GameData.profile_name
								GameData.apply_save_dict(data)
								GameData.profile_email = rem_email
								GameData.profile_cloud_key = rem_email
								GameData.profile_auth_provider = "Google Cloud"
								GameData.save_profile()
								GameData.session_entered_lobby = true
								login_modal.visible = false
								_update_lobby_header_badge()
								refresh_cards_data_from_catalog()
								print("[Main] Auto-restored cloud profile on Web for %s (%s)!" % [GameData.profile_name, rem_email])
							else:
								if is_instance_valid(profile_detected_lbl):
									profile_detected_lbl.text = "👤 Welcome to Pokémon Battle Frontier!"
								if is_es:
									btn_login_play.text = "▶  JUGAR COMO INVITADO\n(Entrar directo al Lobby)"
								else:
									btn_login_play.text = "▶  PLAY AS GUEST\n(Direct to Lobby)"
						)
						return
		if is_instance_valid(profile_detected_lbl):
			profile_detected_lbl.text = "👤 Welcome to Pokémon Battle Frontier!"
		if is_es:
			btn_login_play.text = "▶  JUGAR COMO INVITADO\n(Entrar directo al Lobby)"
		else:
			btn_login_play.text = "▶  PLAY AS GUEST\n(Direct to Lobby)"
	if is_es:
		btn_login_cloud.text = "🔑  INICIAR SESIÓN CON GOOGLE\n(Restaurar Progreso Cloud)"
		btn_sign_up_google.text = "🌐  REGISTRAR CUENTA GOOGLE\n(Sincronización y Respaldo Cloud)"
	else:
		btn_login_cloud.text = "🔑  LOG IN WITH GOOGLE\n(Restore Cloud Progress)"
		btn_sign_up_google.text = "🌐  REGISTER GOOGLE ACCOUNT\n(Cloud Sync & Backup)"

func _on_login_play_pressed() -> void:
	var is_brand_new = not GameData.has_saved_profile()
	if is_brand_new:
		GameData.create_new_profile("Trainer", "Guest")
	GameData.session_entered_lobby = true
	login_modal.visible = false
	_update_lobby_header_badge()
	GameData.save_profile()
	if not GameData.tutorial_completed and GameData.tutorial_step == 1:
		_start_tutorial_flow_or_settings()
	elif GameData.can_claim_welcome_gift():
		_show_welcome_notification()

func _launch_google_browser_oauth() -> void:
	if cloud_feedback_lbl:
		if OS.has_feature("web"):
			cloud_feedback_lbl.text = "⏳ Opening Google account selector..."
		else:
			cloud_feedback_lbl.text = "⏳ Opening Google browser login..."
		cloud_feedback_lbl.visible = true
	var ok = CloudSync.start_google_oauth_flow()
	if not ok:
		if cloud_feedback_lbl:
			cloud_feedback_lbl.text = "⚠️ Could not open Google browser login. Please enter manually."
			cloud_feedback_lbl.visible = true
		_set_manual_cloud_mode(true)

func _toggle_manual_cloud_mode() -> void:
	_set_manual_cloud_mode(not is_manual_cloud_mode)

func _set_manual_cloud_mode(manual: bool) -> void:
	is_manual_cloud_mode = manual
	if cloud_action_mode == "VERIFY_EMAIL":
		if cloud_email_row:
			cloud_email_row.visible = false
		if cloud_trainer_row:
			cloud_trainer_row.visible = false
		if cloud_password_row:
			cloud_password_row.visible = false
		if btn_launch_browser_auth:
			btn_launch_browser_auth.visible = false
		if btn_toggle_manual_auth:
			btn_toggle_manual_auth.visible = false
		if btn_resend_verification:
			btn_resend_verification.visible = true
		if btn_cloud_confirm:
			btn_cloud_confirm.visible = true
		return

	if cloud_email_row:
		cloud_email_row.visible = manual
	if cloud_password_row:
		cloud_password_row.visible = manual
	if cloud_trainer_row:
		cloud_trainer_row.visible = (manual and cloud_action_mode == "SIGNUP_GOOGLE")
	if btn_resend_verification:
		btn_resend_verification.visible = false
	if btn_cloud_confirm:
		btn_cloud_confirm.visible = manual
	if btn_launch_browser_auth:
		btn_launch_browser_auth.visible = not manual
		if OS.has_feature("web"):
			btn_launch_browser_auth.text = "🔑 Sign In with Google"
		else:
			btn_launch_browser_auth.text = "🌐 Open Google Browser Sign-In"
	if btn_toggle_manual_auth:
		btn_toggle_manual_auth.visible = true
		btn_toggle_manual_auth.text = "🌐 Switch to Google Browser Sign-In" if manual else "✏️ Or enter credentials manually..."
	if manual:
		if cloud_email_input and cloud_email_input.text.is_empty():
			cloud_email_input.grab_focus()
		elif cloud_trainer_input and cloud_action_mode == "SIGNUP_GOOGLE" and cloud_trainer_input.text.is_empty():
			cloud_trainer_input.grab_focus()
		elif cloud_password_input and cloud_password_input.text.is_empty():
			cloud_password_input.grab_focus()

func _on_google_oauth_completed(success: bool, email: String, display_name: String, error_msg: String) -> void:
	if not success:
		if cloud_feedback_lbl:
			cloud_feedback_lbl.text = "❌ %s" % error_msg
			cloud_feedback_lbl.visible = true
		return
		
	if cloud_feedback_lbl:
		cloud_feedback_lbl.text = "✅ Account selected: %s\nSyncing with Google Cloud..." % email
		cloud_feedback_lbl.visible = true
		
	CloudSync.check_account_exists(email, func(exists: bool, cloud_data: Dictionary, err: String):
		if not err.is_empty():
			if cloud_feedback_lbl:
				cloud_feedback_lbl.text = "❌ Error connecting to Google Cloud:\n%s" % err
				cloud_feedback_lbl.visible = true
			return
			
		if exists:
			# Existing account in Google Cloud -> Load and enter
			var prof = cloud_data.get("profile", {})
			var cloud_alias = str(prof.get("trainer_alias", prof.get("name", ""))).strip_edges()
			if (cloud_alias.is_empty() or cloud_alias == "Trainer") and not GameData.profile_name.is_empty() and GameData.profile_name != "Trainer":
				cloud_data["profile"]["trainer_alias"] = GameData.profile_name
				cloud_data["profile"]["name"] = GameData.profile_name
			elif (cloud_alias.is_empty() or cloud_alias == "Trainer") and not display_name.is_empty() and display_name != "Trainer":
				cloud_data["profile"]["trainer_alias"] = display_name
				cloud_data["profile"]["name"] = display_name
				
			GameData.apply_save_dict(cloud_data)
			GameData.profile_email = email
			GameData.profile_cloud_key = email
			GameData.profile_auth_provider = "Google Cloud"
			GameData.save_profile()
			if OS.has_feature("web") and ClassDB.class_exists("JavaScriptBridge"):
				JavaScriptBridge.eval("if (window.saveRememberedCloudUser) { window.saveRememberedCloudUser('%s', '%s'); }" % [email.c_escape(), GameData.profile_name.c_escape()])
			GameData.session_entered_lobby = true
			cloud_notice_modal.visible = false
			login_modal.visible = false
			_update_lobby_header_badge()
			refresh_cards_data_from_catalog()
			print("[Main] Google OAuth: Profile loaded from Cloud for %s (%s)!" % [GameData.profile_name, email])
			if GameData.can_claim_welcome_gift():
				_show_welcome_notification()
		else:
			# New account in Google Cloud
			var chosen_alias = display_name if not display_name.is_empty() else email.split("@")[0].capitalize()
			if not GameData.profile_name.is_empty() and GameData.profile_name != "Trainer":
				chosen_alias = GameData.profile_name
			if chosen_alias.is_empty() or chosen_alias == "Trainer":
				chosen_alias = email.split("@")[0].capitalize()
			if GameData.player_unlocked_ids.is_empty():
				GameData.create_new_profile(chosen_alias, "Google Cloud", email, false)
			else:
				GameData.create_or_update_profile(chosen_alias, "Google Cloud", email, false)
			GameData.profile_email = email
			GameData.profile_cloud_key = email
			GameData.profile_name = chosen_alias
			GameData.profile_auth_provider = "Google Cloud"
			GameData.save_profile(false)
			if OS.has_feature("web") and ClassDB.class_exists("JavaScriptBridge"):
				JavaScriptBridge.eval("if (window.saveRememberedCloudUser) { window.saveRememberedCloudUser('%s', '%s'); }" % [email.c_escape(), chosen_alias.c_escape()])
			
			CloudSync.save_profile_to_cloud(email, GameData.get_save_dict(), func(save_ok: bool, save_msg: String):
				if save_ok:
					GameData.session_entered_lobby = true
					cloud_notice_modal.visible = false
					login_modal.visible = false
					_update_lobby_header_badge()
					refresh_cards_data_from_catalog()
					if GameData.can_claim_welcome_gift():
						_show_welcome_notification()
					print("[Main] Google OAuth: Profile created and synced for %s (%s)!" % [chosen_alias, email])
				else:
					if cloud_feedback_lbl:
						cloud_feedback_lbl.text = "⚠️ Profile saved locally, but failed to sync to cloud:\n%s" % save_msg
						cloud_feedback_lbl.visible = true
			)
	)

func _on_login_cloud_pressed() -> void:
	cloud_action_mode = "LOGIN_CLOUD"
	cloud_title.text = "🔑 LOG IN WITH CLOUD ACCOUNT"
	cloud_desc.text = "Enter your registered email and password to restore your progress and collection:"
	_set_manual_cloud_mode(true)
	if cloud_email_input:
		var remembered_email = GameData.profile_email
		if remembered_email.is_empty() and GameData.profile_cloud_key.contains("@"):
			remembered_email = GameData.profile_cloud_key
		if remembered_email.is_empty() and OS.has_feature("web") and ClassDB.class_exists("JavaScriptBridge"):
			var rem_str = JavaScriptBridge.eval("window.getRememberedCloudUser ? window.getRememberedCloudUser() : ''")
			if rem_str != null and typeof(rem_str) == TYPE_STRING and not str(rem_str).is_empty():
				var rem_dict = JSON.parse_string(str(rem_str))
				if typeof(rem_dict) == TYPE_DICTIONARY:
					remembered_email = str(rem_dict.get("email", "")).strip_edges()
		cloud_email_input.text = remembered_email
		cloud_email_input.placeholder_text = "e.g. ash@gmail.com"
	if cloud_password_input:
		cloud_password_input.text = ""
		cloud_password_input.placeholder_text = "Your password"
	if cloud_feedback_lbl:
		cloud_feedback_lbl.visible = false
		cloud_feedback_lbl.text = ""
	if btn_resend_verification:
		btn_resend_verification.visible = false
	btn_cloud_confirm.text = "☁️ Log In & Restore Save"
	btn_cloud_confirm.disabled = false
	cloud_notice_modal.visible = true

func _on_sign_up_google_pressed() -> void:
	cloud_action_mode = "SIGNUP_GOOGLE"
	cloud_title.text = "🌐 REGISTER NEW PROFILE"
	cloud_desc.text = "Enter your email, alias and password. An email verification is required to activate your profile:"
	_set_manual_cloud_mode(true)
	if cloud_trainer_prompt:
		cloud_trainer_prompt.text = "Trainer Alias:"
	if cloud_email_input:
		cloud_email_input.text = GameData.profile_email
		cloud_email_input.placeholder_text = "e.g. ash@gmail.com"
	if cloud_trainer_input:
		var current_alias = GameData.profile_name
		if current_alias.is_empty() or current_alias == "Trainer":
			var sys_user = OS.get_environment("USERNAME")
			current_alias = sys_user.capitalize() if not sys_user.is_empty() else "Red"
		cloud_trainer_input.text = current_alias
		cloud_trainer_input.placeholder_text = "e.g. Ash, Red, Nestor..."
	if cloud_password_input:
		cloud_password_input.text = ""
		cloud_password_input.placeholder_text = "Min 6 characters"
	if cloud_feedback_lbl:
		cloud_feedback_lbl.visible = false
		cloud_feedback_lbl.text = ""
	if btn_resend_verification:
		btn_resend_verification.visible = false
	btn_cloud_confirm.text = "✉️ Send Verification & Register"
	btn_cloud_confirm.disabled = false
	cloud_notice_modal.visible = true

func _prompt_web_input_if_needed(target_input: LineEdit, title_prompt: String) -> void:
	if not target_input:
		return
	if OS.has_feature("web") and ClassDB.class_exists("JavaScriptBridge"):
		var cur_val = target_input.text.c_escape()
		var p_title = title_prompt.c_escape()
		var js = "window.prompt('%s', '%s')" % [p_title, cur_val]
		var res = JavaScriptBridge.eval(js)
		if res != null and typeof(res) == TYPE_STRING:
			target_input.text = str(res).strip_edges()
	else:
		DisplayServer.virtual_keyboard_show(target_input.text)

func _on_cloud_confirm_pressed() -> void:
	if cloud_action_mode == "VERIFY_EMAIL":
		_check_email_verification_status()
		return

	var entered_email = cloud_email_input.text.strip_edges() if cloud_email_input else ""
	var entered_alias = cloud_trainer_input.text.strip_edges() if cloud_trainer_input else ""
	var entered_pass = cloud_password_input.text.strip_edges() if cloud_password_input else ""
	
	if cloud_action_mode == "LOGIN_CLOUD":
		if entered_email.is_empty():
			if cloud_feedback_lbl:
				cloud_feedback_lbl.text = "⚠️ Please enter your registered email address."
				cloud_feedback_lbl.visible = true
			return
				
		btn_cloud_confirm.disabled = true
		if cloud_feedback_lbl:
			cloud_feedback_lbl.text = "⏳ Authenticating..."
			cloud_feedback_lbl.visible = true
			
		if not entered_pass.is_empty():
			CloudSync.firebase_auth_sign_in(entered_email, entered_pass, func(sign_ok: bool, id_token: String, sign_err: String):
				if not sign_ok:
					btn_cloud_confirm.disabled = false
					if cloud_feedback_lbl:
						cloud_feedback_lbl.text = "❌ %s" % sign_err
						cloud_feedback_lbl.visible = true
					return
					
				# Check if verified
				CloudSync.firebase_auth_check_verified(id_token, func(check_ok: bool, is_verified: bool, _chk_err: String):
					if check_ok and not is_verified:
						_pending_verify_id_token = id_token
						_pending_verify_email = entered_email
						_pending_verify_alias = entered_alias if not entered_alias.is_empty() else entered_email.split("@")[0].capitalize()
						_pending_verify_password = entered_pass
						btn_cloud_confirm.disabled = false
						_switch_to_verification_view(entered_email)
						return
						
					_load_cloud_profile_and_enter(entered_email, true, entered_alias)
				)
			)
		else:
			_load_cloud_profile_and_enter(entered_email, false, entered_alias)
		
	elif cloud_action_mode == "SIGNUP_GOOGLE":
		if entered_email.is_empty():
			if cloud_feedback_lbl:
				cloud_feedback_lbl.text = "⚠️ Please enter your email address."
				cloud_feedback_lbl.visible = true
			return
			
		var email_regex = RegEx.new()
		email_regex.compile("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$")
		if not email_regex.search(entered_email):
			if cloud_feedback_lbl:
				cloud_feedback_lbl.text = "⚠️ Please enter a valid email address (e.g. trainer@gmail.com)."
				cloud_feedback_lbl.visible = true
			return
			
		if entered_pass.length() < 6:
			if cloud_feedback_lbl:
				cloud_feedback_lbl.text = "⚠️ Password must be at least 6 characters long."
				cloud_feedback_lbl.visible = true
			return
			
		if entered_alias.is_empty():
			entered_alias = entered_email.split("@")[0].capitalize()
			if cloud_trainer_input:
				cloud_trainer_input.text = entered_alias
				
		btn_cloud_confirm.disabled = true
		if cloud_feedback_lbl:
			cloud_feedback_lbl.text = "⏳ Checking account availability..."
			cloud_feedback_lbl.visible = true
			
		CloudSync.check_account_exists(entered_email, func(exists: bool, _data: Dictionary, err: String):
			if not err.is_empty():
				btn_cloud_confirm.disabled = false
				if cloud_feedback_lbl:
					cloud_feedback_lbl.text = "❌ Cloud connection error:\n%s" % err
					cloud_feedback_lbl.visible = true
				return
				
			if exists:
				btn_cloud_confirm.disabled = false
				if cloud_feedback_lbl:
					cloud_feedback_lbl.text = "ℹ️ An account with '%s' already exists. Switching to Log In..." % entered_email
					cloud_feedback_lbl.visible = true
				_on_login_cloud_pressed()
				return
				
			if cloud_feedback_lbl:
				cloud_feedback_lbl.text = "⏳ Creating account in Firebase..."
				
			CloudSync.firebase_auth_sign_up(entered_email, entered_pass, func(sign_ok: bool, id_token: String, sign_err: String):
				if not sign_ok:
					btn_cloud_confirm.disabled = false
					if sign_err.to_lower().contains("already exists") or sign_err.contains("EMAIL_EXISTS"):
						if cloud_feedback_lbl:
							cloud_feedback_lbl.text = "ℹ️ Account already exists. Signing in..."
							cloud_feedback_lbl.visible = true
						CloudSync.firebase_auth_sign_in(entered_email, entered_pass, func(s_ok: bool, s_token: String, _s_err: String):
							if not s_ok:
								btn_cloud_confirm.disabled = false
								if cloud_feedback_lbl:
									cloud_feedback_lbl.text = "ℹ️ An account with this email already exists.\nPlease enter your registered password in Log In."
									cloud_feedback_lbl.visible = true
								_on_login_cloud_pressed()
								return
								
							CloudSync.firebase_auth_check_verified(s_token, func(chk_ok: bool, is_ver: bool, _chk_e: String):
								if chk_ok and not is_ver:
									_pending_verify_id_token = s_token
									_pending_verify_email = entered_email
									_pending_verify_alias = entered_alias
									_pending_verify_password = entered_pass
									btn_cloud_confirm.disabled = false
									_switch_to_verification_view(entered_email)
									return
									
								_load_cloud_profile_and_enter(entered_email, true, entered_alias)
							)
						)
						return
					else:
						if cloud_feedback_lbl:
							cloud_feedback_lbl.text = "❌ Registration failed: %s" % sign_err
							cloud_feedback_lbl.visible = true
					return
					
				if cloud_feedback_lbl:
					cloud_feedback_lbl.text = "⏳ Sending verification email to %s..." % entered_email
					
				CloudSync.firebase_auth_send_verification_email(id_token, func(ver_ok: bool, ver_err: String):
					btn_cloud_confirm.disabled = false
					if not ver_ok:
						if cloud_feedback_lbl:
							cloud_feedback_lbl.text = "❌ Failed to send verification email: %s" % ver_err
							cloud_feedback_lbl.visible = true
						return
						
					_pending_verify_id_token = id_token
					_pending_verify_email = entered_email
					_pending_verify_alias = entered_alias
					_pending_verify_password = entered_pass
					_switch_to_verification_view(entered_email)
				)
			)
		)

func _switch_to_verification_view(email: String) -> void:
	cloud_action_mode = "VERIFY_EMAIL"
	cloud_title.text = "✉️ VERIFY YOUR EMAIL"
	cloud_desc.text = "A verification email has been sent to:\n%s\n\n1. Check your inbox (and Spam folder).\n2. Click the verification link from Firebase.\n3. Click '✅ I Have Verified My Email' below." % email
	_set_manual_cloud_mode(true)
	if cloud_feedback_lbl:
		cloud_feedback_lbl.text = "✉️ Verification link sent! Please check your email inbox."
		cloud_feedback_lbl.visible = true
	btn_cloud_confirm.text = "✅ I Have Verified My Email"
	btn_cloud_confirm.disabled = false

func _check_email_verification_status() -> void:
	btn_cloud_confirm.disabled = true
	if cloud_feedback_lbl:
		cloud_feedback_lbl.text = "⏳ Checking email verification with Firebase..."
		cloud_feedback_lbl.visible = true
		
	# Reautenticar siempre si conocemos la contraseña para obtener un token fresco con el estado emailVerified actualizado
	if not _pending_verify_email.is_empty() and not _pending_verify_password.is_empty():
		CloudSync.firebase_auth_sign_in(_pending_verify_email, _pending_verify_password, func(s_ok: bool, new_token: String, _s_err: String):
			if s_ok:
				_pending_verify_id_token = new_token
				_finalize_verification_check(new_token)
			elif not _pending_verify_id_token.is_empty():
				_finalize_verification_check(_pending_verify_id_token)
			else:
				btn_cloud_confirm.disabled = false
				if cloud_feedback_lbl:
					cloud_feedback_lbl.text = "⚠️ Session expired. Please log in or register again."
					cloud_feedback_lbl.visible = true
				_on_login_cloud_pressed()
		)
	elif not _pending_verify_id_token.is_empty():
		_finalize_verification_check(_pending_verify_id_token)
	else:
		btn_cloud_confirm.disabled = false
		if cloud_feedback_lbl:
			cloud_feedback_lbl.text = "⚠️ Session token missing. Please register again."
			cloud_feedback_lbl.visible = true
		_on_login_cloud_pressed()

func _finalize_verification_check(token_to_check: String) -> void:
	CloudSync.firebase_auth_check_verified(token_to_check, func(success: bool, is_verified: bool, err_msg: String):
		btn_cloud_confirm.disabled = false
		if not success:
			if cloud_feedback_lbl:
				cloud_feedback_lbl.text = "❌ Verification check failed: %s" % err_msg
				cloud_feedback_lbl.visible = true
			return
			
		if not is_verified:
			if cloud_feedback_lbl:
				cloud_feedback_lbl.text = "⚠️ Email not verified yet!\nPlease click the verification link sent to %s, then try again." % _pending_verify_email
				cloud_feedback_lbl.visible = true
			return
			
		# Verification successful!
		if cloud_feedback_lbl:
			cloud_feedback_lbl.text = "🎉 Email verified! Creating your profile..."
			cloud_feedback_lbl.visible = true
			
		if GameData.player_unlocked_ids.is_empty():
			GameData.create_new_profile(_pending_verify_alias, "Google Cloud", _pending_verify_email, false)
		else:
			GameData.create_or_update_profile(_pending_verify_alias, "Google Cloud", _pending_verify_email, false)
		GameData.profile_email = _pending_verify_email
		GameData.profile_cloud_key = _pending_verify_email
		GameData.profile_name = _pending_verify_alias
		GameData.profile_auth_provider = "Google Cloud"
		GameData.save_profile(false)
		
		CloudSync.save_profile_to_cloud(_pending_verify_email, GameData.get_save_dict(), func(save_ok: bool, save_msg: String):
			btn_cloud_confirm.disabled = false
			if save_ok:
				GameData.session_entered_lobby = true
				cloud_notice_modal.visible = false
				login_modal.visible = false
				_update_lobby_header_badge()
				refresh_cards_data_from_catalog()
				if profile_modal and profile_modal.visible:
					_on_profile_pressed()
				if not GameData.tutorial_completed and GameData.tutorial_step == 1:
					_show_tutorial_step1_intro_guidance()
				elif GameData.can_claim_welcome_gift():
					_show_welcome_notification()
				print("[Main] New verified profile created and synced for %s (%s)!" % [_pending_verify_alias, _pending_verify_email])
			else:
				if cloud_feedback_lbl:
					cloud_feedback_lbl.text = "⚠️ Profile saved locally, but failed to sync to cloud:\n%s" % save_msg
					cloud_feedback_lbl.visible = true
		)
	)

func _on_resend_verification_pressed() -> void:
	if _pending_verify_id_token.is_empty():
		if not _pending_verify_email.is_empty() and not _pending_verify_password.is_empty():
			if btn_resend_verification:
				btn_resend_verification.disabled = true
			CloudSync.firebase_auth_sign_in(_pending_verify_email, _pending_verify_password, func(s_ok: bool, new_token: String, _s_err: String):
				if s_ok:
					_pending_verify_id_token = new_token
					_on_resend_verification_pressed()
				else:
					if btn_resend_verification:
						btn_resend_verification.disabled = false
					if cloud_feedback_lbl:
						cloud_feedback_lbl.text = "⚠️ Session expired. Please log in or register again."
						cloud_feedback_lbl.visible = true
			)
			return
		else:
			if cloud_feedback_lbl:
				cloud_feedback_lbl.text = "⚠️ Session token missing. Please register again."
				cloud_feedback_lbl.visible = true
			return
			
	if btn_resend_verification:
		btn_resend_verification.disabled = true
	if cloud_feedback_lbl:
		cloud_feedback_lbl.text = "⏳ Resending verification email..."
		cloud_feedback_lbl.visible = true
		
	CloudSync.firebase_auth_send_verification_email(_pending_verify_id_token, func(ok: bool, msg: String):
		if btn_resend_verification:
			btn_resend_verification.disabled = false
		if ok:
			if cloud_feedback_lbl:
				cloud_feedback_lbl.text = "✅ Verification email resent! Check your inbox (and Spam folder)."
				cloud_feedback_lbl.visible = true
		else:
			if cloud_feedback_lbl:
				cloud_feedback_lbl.text = "❌ Failed to resend email: %s" % msg
				cloud_feedback_lbl.visible = true
	)

func _load_cloud_profile_and_enter(email: String, is_authenticated: bool = false, preferred_alias: String = "") -> void:
	if cloud_feedback_lbl:
		cloud_feedback_lbl.text = "⏳ Loading profile from Cloud..."
		cloud_feedback_lbl.visible = true
		
	CloudSync.load_profile_from_cloud(email, func(success: bool, data: Dictionary, msg: String):
		btn_cloud_confirm.disabled = false
		if success:
			var prof = data.get("profile", {})
			var cloud_alias = str(prof.get("trainer_alias", prof.get("name", ""))).strip_edges()
			if (cloud_alias.is_empty() or cloud_alias == "Trainer") and not GameData.profile_name.is_empty() and GameData.profile_name != "Trainer":
				data["profile"]["trainer_alias"] = GameData.profile_name
				data["profile"]["name"] = GameData.profile_name
			elif (cloud_alias.is_empty() or cloud_alias == "Trainer") and not preferred_alias.is_empty() and preferred_alias != "Trainer":
				data["profile"]["trainer_alias"] = preferred_alias
				data["profile"]["name"] = preferred_alias
			GameData.apply_save_dict(data)
			GameData.profile_email = email
			GameData.profile_cloud_key = email
			GameData.profile_auth_provider = "Google Cloud"
			GameData.save_profile()
			if OS.has_feature("web") and ClassDB.class_exists("JavaScriptBridge"):
				JavaScriptBridge.eval("if (window.saveRememberedCloudUser) { window.saveRememberedCloudUser('%s', '%s'); }" % [email.c_escape(), GameData.profile_name.c_escape()])
			GameData.session_entered_lobby = true
			cloud_notice_modal.visible = false
			login_modal.visible = false
			_update_lobby_header_badge()
			refresh_cards_data_from_catalog()
			print("[Main] Profile loaded from Google Cloud for %s (%s)!" % [GameData.profile_name, email])
			if GameData.can_claim_welcome_gift():
				_show_welcome_notification()
		else:
			# Si el usuario ya fue autenticado (por contraseña o Firebase Auth) pero aún no tenía documento en Firestore
			# (por ejemplo, verificó su correo externamente en el navegador o móvil y acaba de iniciar sesión por primera vez):
			if is_authenticated:
				print("[Main] Authenticated user without Firestore doc. Provisioning new profile for: %s" % email)
				var chosen_alias = preferred_alias
				if chosen_alias.is_empty() and cloud_trainer_input and not cloud_trainer_input.text.strip_edges().is_empty():
					chosen_alias = cloud_trainer_input.text.strip_edges()
				if chosen_alias.is_empty() and not _pending_verify_alias.is_empty():
					chosen_alias = _pending_verify_alias
				if chosen_alias.is_empty() and not GameData.profile_name.is_empty() and GameData.profile_name != "Trainer":
					chosen_alias = GameData.profile_name
				if chosen_alias.is_empty() or chosen_alias == "Trainer":
					chosen_alias = email.split("@")[0].capitalize()
					
				if GameData.player_unlocked_ids.is_empty():
					GameData.create_new_profile(chosen_alias, "Google Cloud", email, false)
				else:
					GameData.create_or_update_profile(chosen_alias, "Google Cloud", email, false)
				GameData.profile_email = email
				GameData.profile_cloud_key = email
				GameData.profile_name = chosen_alias
				GameData.profile_auth_provider = "Google Cloud"
				GameData.save_profile(false)
				
				if cloud_feedback_lbl:
					cloud_feedback_lbl.text = "🎉 Welcome %s! Creating your cloud profile..." % chosen_alias
					cloud_feedback_lbl.visible = true
					
				CloudSync.save_profile_to_cloud(email, GameData.get_save_dict(), func(save_ok: bool, save_msg: String):
					btn_cloud_confirm.disabled = false
					GameData.session_entered_lobby = true
					cloud_notice_modal.visible = false
					login_modal.visible = false
					_update_lobby_header_badge()
					refresh_cards_data_from_catalog()
					if profile_modal and profile_modal.visible:
						_on_profile_pressed()
					if GameData.can_claim_welcome_gift():
						_show_welcome_notification()
					print("[Main] Initial cloud profile created and entered lobby for %s (%s)!" % [chosen_alias, email])
				)
				return
				
			if cloud_feedback_lbl:
				cloud_feedback_lbl.text = "ℹ️ No saved game found for '%s'.\nWould you like to register this email as a new profile?" % email
				cloud_feedback_lbl.visible = true
			btn_cloud_confirm.text = "✉️ Send Verification & Register"
			cloud_action_mode = "SIGNUP_GOOGLE"
			_set_manual_cloud_mode(true)
			if cloud_trainer_input and cloud_trainer_input.text.is_empty():
				cloud_trainer_input.text = email.split("@")[0].capitalize()
	)

func _show_welcome_notification() -> void:
	if not welcome_modal:
		return
	if not GameData.can_claim_welcome_gift():
		welcome_modal.visible = false
		return
	welcome_title.text = "WELCOME, %s!" % GameData.profile_name.to_upper()
	welcome_modal.visible = true

func _on_welcome_go_shop_pressed() -> void:
	GameData.claim_welcome_gift()
	welcome_modal.visible = false
	_on_shop_pressed()

func _on_diamonds_changed(_new_amount: int = 0) -> void:
	_update_lobby_header_badge()
	_update_shop_currencies()
	if campaign_gold_lbl:
		campaign_gold_lbl.text = "💰 %d G  |  💎 %d" % [GameData.campaign_gold, GameData.player_diamonds]
	if stat_diamonds_lbl:
		stat_diamonds_lbl.text = "💎 Diamonds: %d" % GameData.player_diamonds
	var current_cost = BOOSTER_PACK_COST
	if GameData.BOOSTER_PACKS.has(selected_booster_pack_id):
		current_cost = int(GameData.BOOSTER_PACKS[selected_booster_pack_id].get("cost", BOOSTER_PACK_COST))
	if btn_small_cost_pack:
		btn_small_cost_pack.disabled = (GameData.player_diamonds < current_cost)
	if btn_open_pack:
		btn_open_pack.disabled = (GameData.player_diamonds < current_cost)
	if btn_reveal_another:
		btn_reveal_another.disabled = (GameData.player_diamonds < current_cost)

func _on_rare_candies_changed(_new_amount: int = 0) -> void:
	_update_lobby_header_badge()
	_update_shop_currencies()
	if stat_candies_lbl:
		stat_candies_lbl.text = "🍬 Rare Candies: %d" % GameData.player_rare_candies
	if shop_active_tab == "HIDDEN":
		_populate_hidden_shop_view()

func _on_card_stocks_changed() -> void:
	if collection_modal and collection_modal.visible:
		populate_collection_grid()
		if collection_detail_view and collection_detail_view.visible:
			show_collection_card(current_collection_index)
	if shop_modal and shop_modal.visible:
		if shop_active_tab == "RECYCLE":
			_populate_recycle_view()
		elif shop_active_tab == "HIDDEN":
			_populate_hidden_shop_view()

func _update_shop_currencies() -> void:
	if shop_diamonds_lbl:
		shop_diamonds_lbl.text = "💎 Diamonds: %d  |  🍬 Rare Candies: %d" % [GameData.player_diamonds, GameData.player_rare_candies]

func _update_lobby_header_badge() -> void:
	if trainer_status_badge:
		var alias = GameData.profile_name
		if alias.is_empty():
			alias = "Trainer"
		trainer_status_badge.text = "👤 %s  |  💎 %d  |  🍬 %d" % [alias, GameData.player_diamonds, GameData.player_rare_candies]
		if OS.has_feature("web"):
			trainer_status_badge.tooltip_text = "Local Web Trainer\nTrainer ID: %s" % GameData.profile_id
		elif not GameData.profile_email.is_empty():
			trainer_status_badge.tooltip_text = "Google Account: %s\nTrainer ID: %s" % [GameData.profile_email, GameData.profile_id]
		else:
			trainer_status_badge.tooltip_text = "Local / Guest Account\nTrainer ID: %s" % GameData.profile_id
	if btn_daily_missions:
		if GameData.has_any_daily_reward_ready():
			btn_daily_missions.text = "🎁 DAILY MISSIONS 🔔"
		else:
			btn_daily_missions.text = "🎁 DAILY MISSIONS"
	if btn_achievements:
		if GameData.has_pending_achievement_notifications():
			btn_achievements.text = "🏆 ACHIEVEMENTS 🔔"
		else:
			btn_achievements.text = "🏆 ACHIEVEMENTS"
	if btn_leaderboard:
		btn_leaderboard.text = "👑 RANKING" if GameData.is_spanish() else "👑 RANKING"
			
	_check_pending_achievement_notifications()
	_update_avatar_ui()

func _on_avatar_selected(aid: String) -> void:
	GameData.set_profile_avatar(aid)
	_update_avatar_ui()
	if avatar_modal and avatar_modal.visible:
		avatar_modal.visible = false
	_update_lobby_header_badge()

func _update_avatar_ui() -> void:
	var cur_avatar = GameData.profile_avatar
	var tex = GameData.get_avatar_texture(cur_avatar)
	
	if btn_current_avatar:
		btn_current_avatar.icon = tex
		btn_current_avatar.tooltip_text = "Avatar: %s (Click to Change)" % cur_avatar.capitalize()
		var sb = StyleBoxFlat.new()
		sb.bg_color = Color(0.06, 0.10, 0.16, 0.95)
		sb.border_color = Color(1.0, 0.85, 0.35)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(10)
		sb.shadow_color = Color(1.0, 0.85, 0.35, 0.35)
		sb.shadow_size = 5
		sb.content_margin_left = 6
		sb.content_margin_right = 6
		sb.content_margin_top = 6
		sb.content_margin_bottom = 6
		btn_current_avatar.add_theme_stylebox_override("normal", sb)
		
		var hsb = sb.duplicate()
		hsb.border_color = Color(0.45, 0.92, 1.0)
		hsb.shadow_color = Color(0.45, 0.92, 1.0, 0.45)
		hsb.shadow_size = 7
		btn_current_avatar.add_theme_stylebox_override("hover", hsb)
		btn_current_avatar.add_theme_stylebox_override("pressed", hsb)

	if profile_avatar_preview:
		profile_avatar_preview.texture = tex
		var sb_preview = StyleBoxFlat.new()
		sb_preview.bg_color = Color(0.05, 0.08, 0.14, 0.95)
		sb_preview.border_color = Color(0.28, 0.58, 0.78)
		sb_preview.set_border_width_all(2)
		sb_preview.set_corner_radius_all(8)
	if profile_avatar_name:
		var display_name = cur_avatar.capitalize()
		if cur_avatar == "leaf":
			display_name = "Trainer Leaf"
		elif cur_avatar == "red":
			display_name = "Trainer Red"
		profile_avatar_name.text = "Avatar: %s" % display_name

func _open_avatar_modal() -> void:
	if not avatar_modal:
		return
	avatar_modal.visible = true
	_populate_avatar_modal()

func _populate_avatar_modal() -> void:
	if not avatar_grid:
		return
	for c in avatar_grid.get_children():
		c.queue_free()
		
	var avatar_list = [
		# Trainers
		{"id": "leaf", "name": "Trainer Leaf"},
		{"id": "red", "name": "Trainer Red"},
		# Gen 1
		{"id": "pikachu", "name": "Pikachu"},
		{"id": "charizard", "name": "Charizard"},
		{"id": "blastoise", "name": "Blastoise"},
		{"id": "venusaur", "name": "Venusaur"},
		{"id": "eevee", "name": "Eevee"},
		{"id": "gengar", "name": "Gengar"},
		{"id": "snorlax", "name": "Snorlax"},
		{"id": "dragonite", "name": "Dragonite"},
		{"id": "gyarados", "name": "Gyarados"},
		{"id": "mewtwo", "name": "Mewtwo"},
		# Gen 2
		{"id": "umbreon", "name": "Umbreon"},
		{"id": "espeon", "name": "Espeon"},
		{"id": "scizor", "name": "Scizor"},
		{"id": "tyranitar", "name": "Tyranitar"},
		{"id": "lugia", "name": "Lugia"},
		# Gen 3
		{"id": "blaziken", "name": "Blaziken"},
		{"id": "gardevoir", "name": "Gardevoir"},
		{"id": "metagross", "name": "Metagross"},
		{"id": "rayquaza", "name": "Rayquaza"},
		# Gen 4
		{"id": "lucario", "name": "Lucario"},
		{"id": "garchomp", "name": "Garchomp"},
		{"id": "darkrai", "name": "Darkrai"}
	]
	
	for av in avatar_list:
		var av_id = av["id"]
		var av_name = av["name"]
		var is_selected = (GameData.profile_avatar == av_id)
		
		var card = VBoxContainer.new()
		card.custom_minimum_size = Vector2(85, 110)
		card.add_theme_constant_override("separation", 4)
		card.alignment = BoxContainer.ALIGNMENT_CENTER
		
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(80, 80)
		btn.icon = GameData.get_avatar_texture(av_id)
		btn.expand_icon = true
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.tooltip_text = av_name
		
		var sb = StyleBoxFlat.new()
		sb.bg_color = Color(0.08, 0.12, 0.18, 0.95)
		sb.border_color = Color(1.0, 0.85, 0.35) if is_selected else Color(0.25, 0.50, 0.65)
		sb.set_border_width_all(3 if is_selected else 1)
		sb.set_corner_radius_all(8)
		btn.add_theme_stylebox_override("normal", sb)
		
		var hsb = sb.duplicate()
		hsb.border_color = Color(0.45, 0.90, 1.0)
		hsb.set_border_width_all(2)
		btn.add_theme_stylebox_override("hover", hsb)
		
		btn.pressed.connect(func(): _on_avatar_selected(av_id))
		card.add_child(btn)
		
		var lbl = Label.new()
		lbl.text = av_name
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 10)
		lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35) if is_selected else Color(0.8, 0.9, 0.95))
		card.add_child(lbl)
		
		avatar_grid.add_child(card)

func _create_activity_status_button(is_active: bool, tooltip_info: String = "") -> Button:
	var btn = Button.new()
	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = Vector2(68, 24)
	btn.add_theme_font_size_override("font_size", 9)
	
	var sb = StyleBoxFlat.new()
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 4
	sb.content_margin_right = 4
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	
	if is_active:
		btn.text = "🟢 Activo" if GameData.is_spanish() else "🟢 Active"
		sb.bg_color = Color(0.12, 0.35, 0.18, 0.95)
		sb.border_color = Color(0.3, 0.9, 0.45, 0.9)
		btn.add_theme_color_override("font_color", Color(0.6, 1.0, 0.7))
	else:
		btn.text = "⚪ Inactivo" if GameData.is_spanish() else "⚪ Inactive"
		sb.bg_color = Color(0.18, 0.22, 0.26, 0.95)
		sb.border_color = Color(0.45, 0.52, 0.60, 0.8)
		btn.add_theme_color_override("font_color", Color(0.75, 0.82, 0.88))
		
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.add_theme_stylebox_override("disabled", sb)
	if not tooltip_info.is_empty():
		btn.tooltip_text = tooltip_info
	return btn

# --- PERFIL Y REGISTROS DEL ENTRENADOR ---
func _on_profile_pressed() -> void:
	refresh_cards_data_from_catalog()
	_update_avatar_ui()
	if trainer_name_input:
		trainer_name_input.text = GameData.profile_name
	if trainer_email_prompt:
		trainer_email_prompt.text = "🕒 Última Actividad:" if GameData.is_spanish() else "🕒 Last Activity:"
	if trainer_email_value:
		trainer_email_value.text = "Hace un momento" if GameData.is_spanish() else "Just now"
	if trainer_email_row and not trainer_email_row.has_node("BtnTrainerStatus"):
		var status_btn = _create_activity_status_button(true)
		status_btn.name = "BtnTrainerStatus"
		trainer_email_row.add_child(status_btn)
	elif trainer_email_row and trainer_email_row.has_node("BtnTrainerStatus"):
		var status_btn = trainer_email_row.get_node("BtnTrainerStatus") as Button
		status_btn.text = "🟢 Activo" if GameData.is_spanish() else "🟢 Active"
		
	if btn_link_google:
		if GameData.profile_auth_provider.begins_with("Google"):
			btn_link_google.text = "🔄 Switch / Re-sync Google Account"
		else:
			btn_link_google.text = "🌐 Connect with Google Account"
	if account_status_lbl:
		if OS.has_feature("web"):
			account_status_lbl.text = "Status: 🌐 Local Web Play (Browser IndexedDB Storage)"
			account_status_lbl.modulate = Color(0.4, 0.85, 1.0)
		elif GameData.profile_auth_provider.begins_with("Google"):
			account_status_lbl.text = "Status: 🟢 Google Cloud Connected (Firebase)"
			account_status_lbl.modulate = Color(0.35, 1.0, 0.5)
		else:
			account_status_lbl.text = "Status: ⚪ Local Storage Active (%s)" % GameData.profile_auth_provider
			account_status_lbl.modulate = Color(0.7, 0.85, 0.95)
	
	if OS.has_feature("web"):
		if trainer_email_row:
			trainer_email_row.visible = false
		if btn_link_google:
			btn_link_google.visible = false
		if btn_logout:
			btn_logout.visible = false
	else:
		if trainer_email_row:
			trainer_email_row.visible = true
		if btn_link_google:
			btn_link_google.visible = true
		if btn_logout:
			btn_logout.visible = true
	if stat_diamonds_lbl:
		stat_diamonds_lbl.text = "💎 Diamonds: %d" % GameData.player_diamonds
	
	if not stat_candies_lbl:
		var grid = find_child("StatsGrid", true, false)
		if grid:
			stat_candies_lbl = Label.new()
			stat_candies_lbl.name = "StatCandiesLbl"
			stat_candies_lbl.add_theme_font_size_override("font_size", 12)
			grid.add_child(stat_candies_lbl)
	if stat_candies_lbl:
		stat_candies_lbl.text = "🍬 Rare Candies: %d" % GameData.player_rare_candies
		
	if stat_tournaments_lbl:
		stat_tournaments_lbl.text = "🏆 Tournament Wins: %d" % GameData.stats_tournaments_won
	
	var is_es = GameData.is_spanish()
	if not stat_championships_lbl:
		var grid = find_child("StatsGrid", true, false)
		if grid:
			stat_championships_lbl = grid.get_node_or_null("StatChampionshipsLbl") as Label
			if not stat_championships_lbl:
				stat_championships_lbl = Label.new()
				stat_championships_lbl.name = "StatChampionshipsLbl"
				stat_championships_lbl.add_theme_font_size_override("font_size", 12)
				grid.add_child(stat_championships_lbl)
	if stat_championships_lbl:
		stat_championships_lbl.text = ("👑 Campeonatos ganados: %d" if is_es else "👑 Championships Won: %d") % GameData.get_championships_won_count()
		
	if stat_battles_lbl:
		var win_rate = 0.0
		if GameData.stats_battles_total > 0:
			win_rate = (float(GameData.stats_battles_won) / float(GameData.stats_battles_total)) * 100.0
		stat_battles_lbl.text = "⚔️ Battles: %d / %d (%.0f%%)" % [GameData.stats_battles_won, GameData.stats_battles_total, win_rate]
	if stat_collection_lbl:
		var pct = (float(GameData.player_unlocked_ids.size()) / max(1.0, float(GameData.pokemon_catalog.size()))) * 100.0
		stat_collection_lbl.text = "🎴 Cards: %d / %d (%.0f%%)" % [GameData.player_unlocked_ids.size(), GameData.pokemon_catalog.size(), pct]
	if stat_packs_lbl:
		stat_packs_lbl.text = "📦 Packs Opened: %d" % GameData.stats_packs_opened
	if stat_gold_lbl:
		stat_gold_lbl.text = "💰 Campaign Gold: %d G" % GameData.campaign_gold
	if profile_feedback_lbl:
		profile_feedback_lbl.visible = false
	_update_profile_showcase_ui()
	_update_profile_badges_ui()
	profile_modal.visible = true

func _on_save_progress_pressed() -> void:
	if trainer_name_input:
		var new_name = trainer_name_input.text.strip_edges()
		if new_name != "":
			GameData.profile_name = new_name
	var success = GameData.save_profile()
	_update_lobby_header_badge()
	if profile_feedback_lbl:
		if success:
			if GameData.profile_auth_provider.begins_with("Google"):
				profile_feedback_lbl.text = "✅ Progress saved locally & syncing to Google Cloud!"
			else:
				profile_feedback_lbl.text = "✅ Progress saved successfully to local storage!"
		else:
			profile_feedback_lbl.text = "❌ Error saving file."
		profile_feedback_lbl.visible = true

func _on_logout_pressed() -> void:
	if OS.has_feature("web"):
		return
	profile_modal.visible = false
	GameData.session_entered_lobby = false
	_show_login_screen()

func _on_erase_profile_prompt_pressed() -> void:
	erase_confirm_modal.visible = true

func _on_confirm_erase_pressed() -> void:
	erase_confirm_modal.visible = false
	profile_modal.visible = false
	if OS.has_feature("web") and ClassDB.class_exists("JavaScriptBridge"):
		JavaScriptBridge.eval("if (window.clearRememberedCloudUser) { window.clearRememberedCloudUser(); }")
	GameData.erase_profile()
	refresh_cards_data_from_catalog()
	_apply_audio_settings()
	_update_lobby_header_badge()
	if OS.has_feature("web"):
		GameData.create_new_profile("Trainer", "Guest")
		GameData.session_entered_lobby = true
		_update_lobby_header_badge()
	else:
		_show_login_screen()

# --- SHOWCASE DE POKÉMON FAVORITOS Y PERFIL DE AMIGOS ---

func _update_profile_showcase_ui() -> void:
	var p_box = profile_content if profile_content else (get_node_or_null("ProfileModal/ProfileBox/ProfileScroll/ProfileContent") if has_node("ProfileModal/ProfileBox/ProfileScroll/ProfileContent") else get_node_or_null("ProfileModal/ProfileBox"))
	if not p_box:
		return
		
	if profile_showcase_card == null:
		profile_showcase_card = PanelContainer.new()
		profile_showcase_card.name = "FavoriteShowcaseCard"
		var sb_panel = StyleBoxFlat.new()
		sb_panel.bg_color = Color(0.08, 0.12, 0.18, 0.95)
		sb_panel.border_color = Color(0.25, 0.52, 0.60)
		sb_panel.set_border_width_all(2)
		sb_panel.set_corner_radius_all(8)
		profile_showcase_card.add_theme_stylebox_override("panel", sb_panel)
		
		var stats_card = p_box.get_node_or_null("StatsCard")
		if stats_card:
			p_box.add_child(profile_showcase_card)
			p_box.move_child(profile_showcase_card, stats_card.get_index() + 1)
		else:
			p_box.add_child(profile_showcase_card)
			
	for c in profile_showcase_card.get_children():
		c.queue_free()
		
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_bottom", 10)
	profile_showcase_card.add_child(margin)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	margin.add_child(vbox)
	
	var header_hbox = HBoxContainer.new()
	header_hbox.add_theme_constant_override("separation", 8)
	vbox.add_child(header_hbox)
	
	var title_lbl = Label.new()
	title_lbl.text = "⭐ TOP 3 FAVORITE POKÉMON"
	title_lbl.add_theme_font_size_override("font_size", 13)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_hbox.add_child(title_lbl)
	
	var btn_edit_showcase = Button.new()
	btn_edit_showcase.text = "✏️ Edit Showcase"
	btn_edit_showcase.custom_minimum_size = Vector2(130, 28)
	btn_edit_showcase.add_theme_font_size_override("font_size", 11)
	_apply_retro_button_style(btn_edit_showcase, Color(0.2, 0.6, 0.7), Color(0.3, 0.8, 0.9))
	btn_edit_showcase.pressed.connect(func(): _open_showcase_picker_modal())
	header_hbox.add_child(btn_edit_showcase)
	
	var slots_hbox = HBoxContainer.new()
	slots_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	slots_hbox.add_theme_constant_override("separation", 10)
	vbox.add_child(slots_hbox)
	
	var current_showcase = GameData.get_profile_showcase()
	for i in range(3):
		var pid = current_showcase[i] if i < current_showcase.size() else -1
		var card_node = _build_showcase_card_node(pid, i, true, func(_slot_idx: int):
			_open_showcase_picker_modal()
		)
		slots_hbox.add_child(card_node)

func _build_showcase_card_node(pokemon_id: int, slot_idx: int, is_editable: bool = false, on_clicked: Callable = Callable()) -> Control:
	var container = PanelContainer.new()
	container.custom_minimum_size = Vector2(106, 150)
	container.mouse_filter = Control.MOUSE_FILTER_STOP if is_editable else Control.MOUSE_FILTER_IGNORE
	if is_editable:
		container.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		if on_clicked.is_valid():
			container.gui_input.connect(func(event: InputEvent):
				if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
					on_clicked.call(slot_idx)
			)
			
	if pokemon_id < 0 or not GameData.pokemon_catalog.has(pokemon_id):
		var sb_empty = StyleBoxFlat.new()
		sb_empty.bg_color = Color(0.06, 0.09, 0.14, 0.85)
		sb_empty.border_color = Color(0.25, 0.35, 0.50, 0.7)
		sb_empty.set_border_width_all(2)
		sb_empty.set_corner_radius_all(6)
		container.add_theme_stylebox_override("panel", sb_empty)
		
		var empty_center = CenterContainer.new()
		empty_center.set_anchors_preset(Control.PRESET_FULL_RECT)
		container.add_child(empty_center)
		
		var empty_vbox = VBoxContainer.new()
		empty_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		empty_vbox.add_theme_constant_override("separation", 4)
		empty_center.add_child(empty_vbox)
		
		var plus_lbl = Label.new()
		plus_lbl.text = "➕"
		plus_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		plus_lbl.add_theme_font_size_override("font_size", 22)
		empty_vbox.add_child(plus_lbl)
		
		var slot_lbl = Label.new()
		slot_lbl.text = "Slot %d\n(Empty)" % (slot_idx + 1)
		slot_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		slot_lbl.add_theme_font_size_override("font_size", 10)
		slot_lbl.add_theme_color_override("font_color", Color(0.5, 0.65, 0.8))
		empty_vbox.add_child(slot_lbl)
		
		return container

	var card = GameData.pokemon_catalog[pokemon_id]
	var type_key = str(card.get("type", "NORMAL")).to_upper()
	var theme = AssembledCardScript.TYPE_THEMES.get(type_key, AssembledCardScript.TYPE_THEMES["NORMAL"])
	
	var sb = StyleBoxFlat.new()
	sb.bg_color = theme["bg"]
	sb.border_color = theme["border"]
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	container.add_theme_stylebox_override("panel", sb)
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 4)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_right", 4)
	margin.add_theme_constant_override("margin_bottom", 4)
	margin.mouse_filter = Control.MOUSE_FILTER_PASS
	container.add_child(margin)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	margin.add_child(vbox)
	
	# Fila 1: Icono Tipo + Nombre + Estrella
	var top_hbox = HBoxContainer.new()
	top_hbox.add_theme_constant_override("separation", 3)
	top_hbox.mouse_filter = Control.MOUSE_FILTER_PASS
	vbox.add_child(top_hbox)
	
	var type_icon = TextureRect.new()
	type_icon.custom_minimum_size = Vector2(14, 14)
	type_icon.texture = GameData.get_type_icon_texture(type_key)
	type_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	type_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	top_hbox.add_child(type_icon)
	
	var name_lbl = Label.new()
	name_lbl.text = str(card.get("short_name", "PKMN"))
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.add_theme_font_size_override("font_size", 10)
	name_lbl.add_theme_color_override("font_color", Color.WHITE)
	top_hbox.add_child(name_lbl)
	
	var star_lbl = Label.new()
	star_lbl.text = "⭐"
	star_lbl.add_theme_font_size_override("font_size", 9)
	top_hbox.add_child(star_lbl)
	
	# Fila 2: Sprite centrado
	var sprite_box = CenterContainer.new()
	sprite_box.custom_minimum_size = Vector2(0, 94)
	sprite_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sprite_box.mouse_filter = Control.MOUSE_FILTER_PASS
	vbox.add_child(sprite_box)
	
	var sprite = TextureRect.new()
	var tex_file = str(card.get("texture_path", card.get("texture_file", "")))
	sprite.texture = GameData.get_pokemon_texture(tex_file)
	sprite.custom_minimum_size = Vector2(84, 84)
	sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sprite_box.add_child(sprite)
	
	# Fila 3: Tier Badge + Rarity Stars
	var bot_hbox = HBoxContainer.new()
	bot_hbox.add_theme_constant_override("separation", 3)
	bot_hbox.mouse_filter = Control.MOUSE_FILTER_PASS
	vbox.add_child(bot_hbox)
	
	var tier_val = str(card.get("tier", "C")).strip_edges().to_upper()
	if tier_val == "":
		tier_val = "C"
	var t_col = GameData.get_tier_color(tier_val)
	var tier_lbl = Label.new()
	tier_lbl.text = "Tier " + tier_val
	tier_lbl.add_theme_font_size_override("font_size", 9)
	tier_lbl.add_theme_color_override("font_color", t_col)
	tier_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bot_hbox.add_child(tier_lbl)
	
	var r_info = GameData.get_rarity_display_info(str(card.get("rarity", "Common")))
	var stars_lbl = Label.new()
	stars_lbl.text = str(r_info.get("stars", "⭐"))
	stars_lbl.add_theme_font_size_override("font_size", 9)
	stars_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	bot_hbox.add_child(stars_lbl)
	
	# Efecto Foil Holográfico continuo
	var rarity_str = str(card.get("rarity", "Common"))
	if int(card.get("id", -1)) == GameData.CRYSTAL_ONIX_ID or str(card.get("name", "")) == "Crystal Onix" or str(card.get("stage", "")).to_lower() == "boss":
		rarity_str = "Boss"
	var foil_rect = GameData.apply_foil_overlay(container, rarity_str, true)
	if foil_rect:
		container.move_child(foil_rect, container.get_child_count() - 1)
		
	return container

func _update_profile_badges_ui() -> void:
	var p_box = profile_content if profile_content else (get_node_or_null("ProfileModal/ProfileBox/ProfileScroll/ProfileContent") if has_node("ProfileModal/ProfileBox/ProfileScroll/ProfileContent") else get_node_or_null("ProfileModal/ProfileBox"))
	if not p_box:
		return
		
	if profile_badges_card == null:
		profile_badges_card = PanelContainer.new()
		profile_badges_card.name = "ProfileBadgesCard"
		var sb_panel = StyleBoxFlat.new()
		sb_panel.bg_color = Color(0.08, 0.12, 0.18, 0.95)
		sb_panel.border_color = Color(0.25, 0.52, 0.60)
		sb_panel.set_border_width_all(2)
		sb_panel.set_corner_radius_all(8)
		profile_badges_card.add_theme_stylebox_override("panel", sb_panel)
		
		var anchor_node = profile_showcase_card if (profile_showcase_card and profile_showcase_card.get_parent() == p_box) else p_box.get_node_or_null("StatsCard")
		if anchor_node:
			p_box.add_child(profile_badges_card)
			p_box.move_child(profile_badges_card, anchor_node.get_index() + 1)
		else:
			p_box.add_child(profile_badges_card)
			
	for c in profile_badges_card.get_children():
		profile_badges_card.remove_child(c)
		c.queue_free()
		
	var is_es = GameData.is_spanish()
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 6)
	profile_badges_card.add_child(margin)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	margin.add_child(vbox)
	
	var earned_by_region = GameData.get_earned_badges_by_region()
	var total_badges = 0
	var regions_with_badges: Array[String] = []
	for reg in ["Kanto", "Johto", "Hoenn", "Sinnoh"]:
		var b_count = earned_by_region.get(reg, []).size()
		total_badges += b_count
		if b_count > 0:
			regions_with_badges.append(reg)
			
	var title_lbl = Label.new()
	title_lbl.name = "BadgesCardTitle"
	if total_badges > 0:
		title_lbl.text = ("🎖️ MEDALLAS OBTENIDAS (%d/32)" if is_es else "🎖️ EARNED GYM BADGES (%d/32)") % total_badges
	else:
		title_lbl.text = "🎖️ MEDALLAS OBTENIDAS" if is_es else "🎖️ EARNED GYM BADGES"
	title_lbl.add_theme_font_size_override("font_size", 12)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3) if total_badges >= 32 else Color(0.9, 0.85, 0.6))
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title_lbl)
	
	if total_badges == 0:
		var empty_lbl = Label.new()
		empty_lbl.text = "Sin medallas aún. ¡Derrota a Líderes de Gimnasio en el Modo Aventura!" if is_es else "No badges yet. Defeat Gym Leaders in Adventure Mode!"
		empty_lbl.add_theme_font_size_override("font_size", 11)
		empty_lbl.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(empty_lbl)
	else:
		var grid = GridContainer.new()
		grid.columns = 2 if regions_with_badges.size() >= 2 else 1
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 6)
		vbox.add_child(grid)
		
		for reg in regions_with_badges:
			var badges = earned_by_region.get(reg, [])
			var is_complete = badges.size() >= 8
			
			var reg_panel = PanelContainer.new()
			reg_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var sb_reg = StyleBoxFlat.new()
			sb_reg.bg_color = Color(0.05, 0.08, 0.12, 0.85)
			sb_reg.border_color = Color(0.95, 0.75, 0.2, 0.9) if is_complete else Color(0.2, 0.4, 0.55, 0.7)
			sb_reg.set_border_width_all(1)
			sb_reg.set_corner_radius_all(6)
			reg_panel.add_theme_stylebox_override("panel", sb_reg)
			grid.add_child(reg_panel)
			
			var reg_margin = MarginContainer.new()
			reg_margin.add_theme_constant_override("margin_left", 6)
			reg_margin.add_theme_constant_override("margin_top", 4)
			reg_margin.add_theme_constant_override("margin_right", 6)
			reg_margin.add_theme_constant_override("margin_bottom", 4)
			reg_panel.add_child(reg_margin)
			
			var reg_vbox = VBoxContainer.new()
			reg_vbox.add_theme_constant_override("separation", 2)
			reg_margin.add_child(reg_vbox)
			
			var reg_lbl = Label.new()
			reg_lbl.text = "%s: (%d/8)%s" % [reg.to_upper(), badges.size(), " 🌟" if is_complete else ""]
			reg_lbl.add_theme_font_size_override("font_size", 10)
			reg_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3) if is_complete else Color(0.4, 0.85, 1.0))
			reg_vbox.add_child(reg_lbl)
			
			var icons_row = HBoxContainer.new()
			icons_row.add_theme_constant_override("separation", 3)
			icons_row.alignment = BoxContainer.ALIGNMENT_BEGIN
			reg_vbox.add_child(icons_row)
			
			for b in badges:
				var b_tex = b.get("texture")
				if b_tex:
					var icon_rect = TextureRect.new()
					icon_rect.custom_minimum_size = Vector2(20, 20)
					icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					icon_rect.texture = b_tex
					icon_rect.tooltip_text = str(b.get("name_es" if is_es else "name", "Badge"))
					icons_row.add_child(icon_rect)

const CAMPAIGN_EPISODE_ACE_IDS: Dictionary = {
	1: 99, 2: 129, 3: 26, 4: 48, 5: 115, 6: 68, 7: 62, 8: 117,
	101: 18, 102: 132, 103: 246, 104: 98, 105: 65, 106: 100, 107: 230, 108: 125,
	201: 304, 202: 301, 203: 315, 204: 329, 205: 294, 206: 339, 207: 343, 208: 355,
	301: 413, 302: 412, 303: 452, 304: 424, 305: 434, 306: 416, 307: 464, 308: 138
}

var _campaign_preview_tex_cache: Dictionary = {}

func _get_campaign_preview_texture(res_path: String) -> Texture2D:
	if res_path.is_empty():
		return null
	if _campaign_preview_tex_cache.has(res_path):
		return _campaign_preview_tex_cache[res_path]
	var tex: Texture2D = null
	if ResourceLoader.exists(res_path):
		tex = load(res_path) as Texture2D
	_campaign_preview_tex_cache[res_path] = tex
	return tex

func _style_campaign_card_panel(card_panel: Control, accent_color: Color) -> void:
	if not (card_panel is PanelContainer):
		return
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.11, 0.17, 0.94)
	sb.border_color = Color(accent_color.r, accent_color.g, accent_color.b, 0.72)
	sb.set_border_width_all(1)
	sb.border_width_left = 3
	sb.set_corner_radius_all(10)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
	sb.shadow_size = 6
	card_panel.add_theme_stylebox_override("panel", sb)

func _ensure_campaign_preview_banner(card_panel: Control, tex: Texture2D, accent_color: Color, height: float = 76.0, cover: bool = true) -> void:
	if not card_panel:
		return
	_style_campaign_card_panel(card_panel, accent_color)
	var vbox: VBoxContainer = null
	for child in card_panel.find_children("*", "VBoxContainer", true, false):
		if child is VBoxContainer and not (child.name in ["ModesVBox", "RegionsVBox", "EpisodesVBox"]):
			vbox = child
			break
	if not vbox:
		return
	vbox.add_theme_constant_override("separation", 5)
	var banner = vbox.get_node_or_null("CampaignPreviewBanner") as PanelContainer
	if not banner:
		banner = PanelContainer.new()
		banner.name = "CampaignPreviewBanner"
		banner.custom_minimum_size = Vector2(0, height)
		banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		banner.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		var b_sb = StyleBoxFlat.new()
		b_sb.bg_color = Color(0.04, 0.07, 0.12, 1.0)
		b_sb.border_color = Color(accent_color.r, accent_color.g, accent_color.b, 0.55)
		b_sb.set_border_width_all(1)
		b_sb.set_corner_radius_all(8)
		banner.add_theme_stylebox_override("panel", b_sb)
		
		var img = TextureRect.new()
		img.name = "PreviewImg"
		img.set_anchors_preset(Control.PRESET_FULL_RECT)
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		banner.add_child(img)
		
		var shade = ColorRect.new()
		shade.name = "PreviewShade"
		shade.set_anchors_preset(Control.PRESET_FULL_RECT)
		shade.color = Color(0.03, 0.05, 0.10, 0.22)
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		banner.add_child(shade)
		
		vbox.add_child(banner)
		vbox.move_child(banner, 0)
	var img_node = banner.get_node_or_null("PreviewImg") as TextureRect
	if img_node and tex:
		img_node.texture = tex

func _ensure_special_event_preview(card_panel: Control, boss_pkmn_id: int, accent_color: Color) -> void:
	if not card_panel:
		return
	_style_campaign_card_panel(card_panel, accent_color)
	var vbox: VBoxContainer = null
	for child in card_panel.find_children("*", "VBoxContainer", true, false):
		if child is VBoxContainer and not (child.name in ["ModesVBox", "RegionsVBox", "EpisodesVBox"]):
			vbox = child
			break
	if not vbox:
		return
	vbox.add_theme_constant_override("separation", 4)
	var row = vbox.get_node_or_null("EventPreviewRow") as HBoxContainer
	if not row:
		row = HBoxContainer.new()
		row.name = "EventPreviewRow"
		row.add_theme_constant_override("separation", 8)
		row.alignment = BoxContainer.ALIGNMENT_BEGIN
		var frame = PanelContainer.new()
		frame.name = "BossFrame"
		frame.custom_minimum_size = Vector2(54, 54)
		var f_sb = StyleBoxFlat.new()
		f_sb.bg_color = Color(0.05, 0.08, 0.14, 0.95)
		f_sb.border_color = Color(accent_color.r, accent_color.g, accent_color.b, 0.85)
		f_sb.set_border_width_all(1)
		f_sb.set_corner_radius_all(8)
		frame.add_theme_stylebox_override("panel", f_sb)
		var boss_img = TextureRect.new()
		boss_img.name = "BossThumb"
		boss_img.custom_minimum_size = Vector2(48, 48)
		boss_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		boss_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		frame.add_child(boss_img)
		row.add_child(frame)
		var tag_lbl = Label.new()
		tag_lbl.name = "BossTag"
		tag_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tag_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tag_lbl.add_theme_font_size_override("font_size", 11)
		tag_lbl.add_theme_color_override("font_color", Color(0.95, 0.88, 0.65))
		row.add_child(tag_lbl)
		vbox.add_child(row)
		if vbox.get_child_count() > 1:
			vbox.move_child(row, 1)
	var cat = GameData.pokemon_catalog.get(boss_pkmn_id, {})
	var tex = GameData.get_pokemon_texture(str(cat.get("texture_path", "")))
	var thumb = row.find_child("BossThumb", true, false) as TextureRect
	if thumb and tex:
		thumb.texture = tex
	var tag = row.get_node_or_null("BossTag") as Label
	if tag:
		tag.text = "👑 Boss: %s" % str(cat.get("name", "Boss"))

func _ensure_episode_card_badge_icon(card_panel: Control, ep_id: int) -> void:
	if not card_panel:
		return
	var accent = Color(0.30, 0.85, 0.60) if ep_id < 100 else (Color(0.95, 0.72, 0.30) if ep_id < 200 else (Color(0.30, 0.75, 1.0) if ep_id < 300 else Color(0.60, 0.82, 1.0)))
	_style_campaign_card_panel(card_panel, accent)
	var badge_info = GameData.get_badge_info_for_episode(ep_id)
	if badge_info.is_empty() or not badge_info.get("texture"):
		return
		
	var vbox: VBoxContainer = null
	for child in card_panel.find_children("*", "VBoxContainer", true, false):
		if child is VBoxContainer and child.name != "EpisodesVBox" and child.name != "RegionsVBox":
			vbox = child
			break
	if not vbox:
		return
	vbox.add_theme_constant_override("separation", 4)
	# Ocultar descripciones largas para desaturar las tarjetas de episodio
	for child in vbox.get_children():
		if child is Label and child.name.ends_with("Desc"):
			child.visible = false
		
	var is_es = GameData.is_spanish()
	var b_name = str(badge_info.get("name_es" if is_es else "name", "Badge"))
	var is_cleared = GameData.is_adventure_episode_completed(ep_id)
	
	var badge_row = vbox.get_node_or_null("EpBadgeRow") as HBoxContainer
	if not badge_row:
		badge_row = HBoxContainer.new()
		badge_row.name = "EpBadgeRow"
		badge_row.add_theme_constant_override("separation", 8)
		badge_row.alignment = BoxContainer.ALIGNMENT_BEGIN
		vbox.add_child(badge_row)
		if vbox.get_child_count() > 1:
			vbox.move_child(badge_row, 1)
			
		# Mini preview del Pokémon insignia del Líder de Gimnasio
		var ace_frame = PanelContainer.new()
		ace_frame.name = "AcePreviewFrame"
		ace_frame.custom_minimum_size = Vector2(46, 46)
		var af_sb = StyleBoxFlat.new()
		af_sb.bg_color = Color(0.05, 0.08, 0.14, 0.95)
		af_sb.border_color = Color(accent.r, accent.g, accent.b, 0.70)
		af_sb.set_border_width_all(1)
		af_sb.set_corner_radius_all(8)
		ace_frame.add_theme_stylebox_override("panel", af_sb)
		var ace_rect = TextureRect.new()
		ace_rect.name = "AceIcon"
		ace_rect.custom_minimum_size = Vector2(42, 42)
		ace_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ace_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ace_frame.add_child(ace_rect)
		badge_row.add_child(ace_frame)
			
		var icon_rect = TextureRect.new()
		icon_rect.name = "BadgeIcon"
		icon_rect.custom_minimum_size = Vector2(26, 26)
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.texture = badge_info["texture"]
		badge_row.add_child(icon_rect)
		
		var badge_lbl = Label.new()
		badge_lbl.name = "BadgeLbl"
		badge_lbl.add_theme_font_size_override("font_size", 11)
		badge_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		badge_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		badge_row.add_child(badge_lbl)
		
	var ace_node = badge_row.find_child("AceIcon", true, false) as TextureRect
	if ace_node:
		var ace_id = int(CAMPAIGN_EPISODE_ACE_IDS.get(ep_id, -1))
		if ace_id != -1 and GameData.pokemon_catalog.has(ace_id):
			var ace_tex = GameData.get_pokemon_texture(str(GameData.pokemon_catalog[ace_id].get("texture_path", "")))
			if ace_tex:
				ace_node.texture = ace_tex
		
	var icon_node = badge_row.get_node_or_null("BadgeIcon") as TextureRect
	var lbl_node = badge_row.get_node_or_null("BadgeLbl") as Label
	if icon_node:
		icon_node.texture = badge_info["texture"]
		if is_cleared:
			icon_node.modulate = Color(1.0, 1.0, 1.0, 1.0)
			icon_node.tooltip_text = ("🏆 %s" if is_es else "🏆 %s") % b_name
		else:
			icon_node.modulate = Color(1.0, 1.0, 1.0, 0.75)
			icon_node.tooltip_text = ("🎖️ %s" if is_es else "🎖️ %s") % b_name
			
	if lbl_node:
		if is_cleared:
			lbl_node.text = "🏆 %s" % b_name
			lbl_node.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		else:
			lbl_node.text = "🎖️ %s" % b_name
			lbl_node.add_theme_color_override("font_color", Color(0.4, 0.85, 1.0))

func _open_showcase_picker_modal() -> void:
	temp_showcase_selection = GameData.get_profile_showcase().duplicate()
	_build_or_update_showcase_picker_ui()
	if showcase_picker_modal:
		showcase_picker_modal.visible = true

func _build_or_update_showcase_picker_ui() -> void:
	if showcase_picker_modal == null:
		showcase_picker_modal = Control.new()
		showcase_picker_modal.name = "ShowcasePickerModal"
		showcase_picker_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
		showcase_picker_modal.z_index = 95
		add_child(showcase_picker_modal)
		
	for c in showcase_picker_modal.get_children():
		c.queue_free()
		
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.04, 0.06, 0.10, 0.95)
	showcase_picker_modal.add_child(bg)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	showcase_picker_modal.add_child(center)
	
	var card_panel = PanelContainer.new()
	var pick_w: float = minf(450.0, get_viewport_rect().size.x - 24.0)
	var pick_h: float = minf(620.0, get_viewport_rect().size.y - 40.0)
	card_panel.custom_minimum_size = Vector2(pick_w, pick_h)
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.12, 0.18, 0.98)
	sb.border_color = Color(0.25, 0.52, 0.60)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	card_panel.add_theme_stylebox_override("panel", sb)
	center.add_child(card_panel)
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	card_panel.add_child(margin)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)
	
	var title = Label.new()
	title.text = "⭐ CHOOSE SHOWCASE POKÉMON"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	vbox.add_child(title)
	
	var sub_lbl = Label.new()
	sub_lbl.text = "Select up to 3 Pokémon from your collection (%d/3 selected)" % temp_showcase_selection.size()
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.add_theme_font_size_override("font_size", 11)
	sub_lbl.add_theme_color_override("font_color", Color(0.45, 0.75, 0.95))
	vbox.add_child(sub_lbl)
	
	var scroll = ScrollContainer.new()
	scroll.name = "ScrollContainer"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	
	var grid = GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(grid)
	
	# Población de Pokémon desbloqueados
	for cid in GameData.player_unlocked_ids:
		if not GameData.pokemon_catalog.has(cid):
			continue
		var card = GameData.pokemon_catalog[cid]
		var is_selected = cid in temp_showcase_selection
		var sel_idx = temp_showcase_selection.find(cid)
		
		var p_btn = Button.new()
		p_btn.custom_minimum_size = Vector2(98, 126)
		p_btn.focus_mode = Control.FOCUS_NONE
		p_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		
		var type_key = str(card.get("type", "NORMAL")).to_upper()
		var theme = AssembledCardScript.TYPE_THEMES.get(type_key, AssembledCardScript.TYPE_THEMES["NORMAL"])
		
		var btn_sb = StyleBoxFlat.new()
		btn_sb.bg_color = theme["bg"]
		btn_sb.border_color = Color("#FFD700") if is_selected else theme["border"]
		btn_sb.set_border_width_all(3 if is_selected else 1)
		btn_sb.set_corner_radius_all(6)
		p_btn.add_theme_stylebox_override("normal", btn_sb)
		p_btn.add_theme_stylebox_override("hover", btn_sb)
		p_btn.add_theme_stylebox_override("pressed", btn_sb)
		
		var tex_file = str(card.get("texture_path", card.get("texture_file", "")))
		p_btn.icon = GameData.get_pokemon_texture(tex_file)
		p_btn.expand_icon = true
		p_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		p_btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
		
		if is_selected:
			var sel_badge = PanelContainer.new()
			sel_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sel_badge.position = Vector2(4, 4)
			var sb_badge = StyleBoxFlat.new()
			sb_badge.bg_color = Color(0, 0, 0, 0.85)
			sb_badge.border_color = Color("#FFD700")
			sb_badge.set_border_width_all(1)
			sb_badge.set_corner_radius_all(4)
			sel_badge.add_theme_stylebox_override("panel", sb_badge)
			var sel_lbl = Label.new()
			sel_lbl.text = "⭐ #%d" % (sel_idx + 1)
			sel_lbl.add_theme_font_size_override("font_size", 9)
			sel_lbl.add_theme_color_override("font_color", Color("#FFD700"))
			sel_badge.add_child(sel_lbl)
			p_btn.add_child(sel_badge)
			
		var c_id_cap = cid
		p_btn.pressed.connect(func():
			if GameData.is_drag_scrolling():
				return
			if c_id_cap in temp_showcase_selection:
				temp_showcase_selection.erase(c_id_cap)
			elif temp_showcase_selection.size() < 3:
				temp_showcase_selection.append(c_id_cap)
			_build_or_update_showcase_picker_ui()
		)
		grid.add_child(p_btn)
		
	# Barra de botones inferiores
	var bot_hbox = HBoxContainer.new()
	bot_hbox.add_theme_constant_override("separation", 8)
	vbox.add_child(bot_hbox)
	
	var btn_use_favs = Button.new()
	btn_use_favs.text = "⭐ Use Favorites"
	btn_use_favs.custom_minimum_size = Vector2(0, 36)
	btn_use_favs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_use_favs.add_theme_font_size_override("font_size", 11)
	_apply_retro_button_style(btn_use_favs, Color(0.85, 0.7, 0.2), Color(1.0, 0.85, 0.3))
	btn_use_favs.pressed.connect(func():
		temp_showcase_selection.clear()
		for fid in GameData.player_favorites:
			if temp_showcase_selection.size() < 3 and fid not in temp_showcase_selection:
				temp_showcase_selection.append(fid)
		if temp_showcase_selection.is_empty():
			for uid in GameData.player_unlocked_ids:
				if temp_showcase_selection.size() < 3 and uid not in temp_showcase_selection:
					temp_showcase_selection.append(uid)
		_build_or_update_showcase_picker_ui()
	)
	bot_hbox.add_child(btn_use_favs)
	
	var btn_clear = Button.new()
	btn_clear.text = "🗑️ Clear"
	btn_clear.custom_minimum_size = Vector2(65, 36)
	btn_clear.add_theme_font_size_override("font_size", 11)
	_apply_retro_button_style(btn_clear, Color(0.6, 0.3, 0.3), Color(0.8, 0.4, 0.4))
	btn_clear.pressed.connect(func():
		temp_showcase_selection.clear()
		_build_or_update_showcase_picker_ui()
	)
	bot_hbox.add_child(btn_clear)
	
	var btn_save = Button.new()
	btn_save.text = "💾 Save"
	btn_save.custom_minimum_size = Vector2(75, 36)
	btn_save.add_theme_font_size_override("font_size", 11)
	_apply_retro_button_style(btn_save, Color(0.2, 0.7, 0.3), Color(0.3, 0.9, 0.4))
	btn_save.pressed.connect(func():
		GameData.set_profile_showcase(temp_showcase_selection)
		GameData.save_profile(true)
		showcase_picker_modal.visible = false
		_update_profile_showcase_ui()
	)
	bot_hbox.add_child(btn_save)
	
	var btn_cancel = Button.new()
	btn_cancel.text = "Cancel"
	btn_cancel.custom_minimum_size = Vector2(65, 36)
	btn_cancel.add_theme_font_size_override("font_size", 11)
	_apply_retro_button_style(btn_cancel, Color(0.4, 0.4, 0.4), Color(0.6, 0.6, 0.6))
	btn_cancel.pressed.connect(func():
		showcase_picker_modal.visible = false
	)
	bot_hbox.add_child(btn_cancel)

# --- VISOR DEL PERFIL DE AMIGOS ---

func _open_friend_profile_modal(f_data: Dictionary) -> void:
	var f_alias = str(f_data.get("alias", "Trainer"))
	var f_email = str(f_data.get("email", ""))
	var f_id = str(f_data.get("id", ""))
	var query_key = f_email if not f_email.is_empty() else (f_id if not f_id.is_empty() else f_alias)
	
	_show_friend_profile_modal_loading(f_alias, f_email, f_id)
	
	CloudSync.fetch_public_trainer_profile(query_key, func(success: bool, save_data: Dictionary, err: String):
		if not is_instance_valid(self):
			return
		if success and not save_data.is_empty():
			_render_friend_profile_data(save_data, f_data)
		else:
			_show_friend_profile_modal_error(f_alias, err)
	)

func _show_friend_profile_modal_loading(f_alias: String, _f_email: String, _f_id: String) -> void:
	if friend_profile_modal == null:
		friend_profile_modal = Control.new()
		friend_profile_modal.name = "FriendProfileModal"
		friend_profile_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
		friend_profile_modal.z_index = 92
		add_child(friend_profile_modal)
		
	for c in friend_profile_modal.get_children():
		friend_profile_modal.remove_child(c)
		c.queue_free()
		
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.04, 0.06, 0.10, 0.95)
	friend_profile_modal.add_child(bg)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	friend_profile_modal.add_child(center)
	
	var card_panel = PanelContainer.new()
	card_panel.custom_minimum_size = Vector2(440, 300)
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.12, 0.18, 0.98)
	sb.border_color = Color(0.25, 0.52, 0.60)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	card_panel.add_theme_stylebox_override("panel", sb)
	center.add_child(card_panel)
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	card_panel.add_child(margin)
	
	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)
	
	var title = Label.new()
	title.text = "👤 TRAINER PROFILE: %s" % f_alias
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	vbox.add_child(title)
	
	var spinner_lbl = Label.new()
	spinner_lbl.text = "⏳ Loading Trainer profile and cards from Google Cloud..."
	spinner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	spinner_lbl.add_theme_font_size_override("font_size", 12)
	spinner_lbl.add_theme_color_override("font_color", Color(0.45, 0.75, 0.95))
	vbox.add_child(spinner_lbl)
	
	var btn_close = Button.new()
	btn_close.text = "Cancel"
	btn_close.custom_minimum_size = Vector2(100, 32)
	btn_close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_apply_retro_button_style(btn_close, Color(0.4, 0.4, 0.4), Color(0.6, 0.6, 0.6))
	btn_close.pressed.connect(func(): friend_profile_modal.visible = false)
	vbox.add_child(btn_close)
	
	friend_profile_modal.visible = true

func _show_friend_profile_modal_error(f_alias: String, err_msg: String) -> void:
	if not friend_profile_modal:
		return
	for c in friend_profile_modal.get_children():
		friend_profile_modal.remove_child(c)
		c.queue_free()
		
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.04, 0.06, 0.10, 0.95)
	friend_profile_modal.add_child(bg)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	friend_profile_modal.add_child(center)
	
	var card_panel = PanelContainer.new()
	card_panel.custom_minimum_size = Vector2(400, 240)
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.12, 0.18, 0.98)
	sb.border_color = Color(0.8, 0.3, 0.3)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	card_panel.add_theme_stylebox_override("panel", sb)
	center.add_child(card_panel)
	
	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 12)
	card_panel.add_child(vbox)
	
	var title = Label.new()
	title.text = "👤 TRAINER PROFILE: %s" % f_alias
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	vbox.add_child(title)
	
	var err_lbl = Label.new()
	err_lbl.text = "⚠️ Could not load profile from Google Cloud.\n%s" % err_msg
	err_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	err_lbl.add_theme_font_size_override("font_size", 12)
	err_lbl.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45))
	vbox.add_child(err_lbl)
	
	var btn_close = Button.new()
	btn_close.text = "⬅ Back to Friends"
	btn_close.custom_minimum_size = Vector2(140, 36)
	btn_close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_apply_retro_button_style(btn_close, Color(0.4, 0.4, 0.4), Color(0.6, 0.6, 0.6))
	btn_close.pressed.connect(func(): friend_profile_modal.visible = false)
	vbox.add_child(btn_close)

func _render_friend_profile_data(save_data: Dictionary, f_data: Dictionary) -> void:
	if friend_profile_modal == null:
		friend_profile_modal = Control.new()
		friend_profile_modal.name = "FriendProfileModal"
		friend_profile_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
		friend_profile_modal.z_index = 92
		add_child(friend_profile_modal)
	for c in friend_profile_modal.get_children():
		friend_profile_modal.remove_child(c)
		c.queue_free()
		
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.04, 0.06, 0.10, 0.95)
	friend_profile_modal.add_child(bg)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	friend_profile_modal.add_child(center)
	
	var card_panel = PanelContainer.new()
	var prof_w: float = minf(440.0, get_viewport_rect().size.x - 24.0)
	var prof_h: float = minf(600.0, get_viewport_rect().size.y - 40.0)
	card_panel.custom_minimum_size = Vector2(prof_w, prof_h)
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.12, 0.18, 0.98)
	sb.border_color = Color(0.25, 0.52, 0.60)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	card_panel.add_theme_stylebox_override("panel", sb)
	center.add_child(card_panel)
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_bottom", 12)
	card_panel.add_child(margin)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)
	
	# Header
	var prof = save_data.get("profile", {})
	var alias = str(prof.get("trainer_alias", prof.get("name", f_data.get("alias", "Trainer")))).strip_edges()
	var email = str(prof.get("email", f_data.get("email", ""))).strip_edges()
	var p_id = str(prof.get("id", f_data.get("id", ""))).strip_edges()
	var act_val = prof.get("last_activity_at", f_data.get("last_activity_at", prof.get("updated_at", "")))
	var f_avatar_id = str(prof.get("avatar", f_data.get("avatar", "leaf"))).strip_edges().to_lower()
	if f_avatar_id.is_empty():
		f_avatar_id = "leaf"
	
	var title = Label.new()
	title.text = "👤 TRAINER PROFILE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	vbox.add_child(title)
	
	var f_scroll = ScrollContainer.new()
	f_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	f_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	f_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	vbox.add_child(f_scroll)
	
	var f_body = VBoxContainer.new()
	f_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f_body.add_theme_constant_override("separation", 8)
	f_scroll.add_child(f_body)
	
	# Trainer info card
	var info_panel = PanelContainer.new()
	var sb_info = StyleBoxFlat.new()
	sb_info.bg_color = Color(0.06, 0.09, 0.14, 0.9)
	sb_info.border_color = Color(0.2, 0.4, 0.55)
	sb_info.set_border_width_all(1)
	sb_info.set_corner_radius_all(6)
	info_panel.add_theme_stylebox_override("panel", sb_info)
	f_body.add_child(info_panel)
	
	var info_margin = MarginContainer.new()
	info_margin.add_theme_constant_override("margin_left", 10)
	info_margin.add_theme_constant_override("margin_top", 8)
	info_margin.add_theme_constant_override("margin_right", 10)
	info_margin.add_theme_constant_override("margin_bottom", 8)
	info_panel.add_child(info_margin)
	
	var info_row = HBoxContainer.new()
	info_row.add_theme_constant_override("separation", 12)
	info_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	info_margin.add_child(info_row)
	
	# Friend Avatar Portrait
	var avatar_rect = TextureRect.new()
	avatar_rect.name = "FriendAvatarPreview"
	avatar_rect.custom_minimum_size = Vector2(64, 64)
	avatar_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	avatar_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	avatar_rect.texture = GameData.get_avatar_texture(f_avatar_id)
	info_row.add_child(avatar_rect)
	
	var info_vbox = VBoxContainer.new()
	info_vbox.add_theme_constant_override("separation", 3)
	info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_row.add_child(info_vbox)
	
	var name_lbl = Label.new()
	name_lbl.text = "Trainer: %s" % alias
	name_lbl.add_theme_font_size_override("font_size", 15)
	name_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.35))
	info_vbox.add_child(name_lbl)
	
	var rel_act = GameData.format_relative_activity_time(act_val)
	var sub_lbl = Label.new()
	var sub_text = ""
	var f_email_clean = email.strip_edges().to_lower()
	var f_alias_key = "alias:" + alias.strip_edges().to_lower()
	var has_room = (not f_email_clean.is_empty() and active_friend_rooms_map.has(f_email_clean)) or active_friend_rooms_map.has(f_alias_key)
	var is_active = (has_room or GameData.is_trainer_active(act_val))
	if is_active:
		sub_text = "🟢 " + GameData.tr_text("Online now", "En línea ahora")
	elif not rel_act.is_empty() and rel_act != "Desconocido" and rel_act != "Unknown":
		sub_text = "🕒 " + rel_act
	else:
		sub_text = "🕒 " + GameData.tr_text("No recent activity", "Sin actividad reciente")
	sub_lbl.text = sub_text
	sub_lbl.add_theme_font_size_override("font_size", 11)
	sub_lbl.add_theme_color_override("font_color", Color(0.3, 1.0, 0.45) if is_active else Color(0.45, 0.75, 0.95))
	info_vbox.add_child(sub_lbl)
	
	var act_row = HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 8)
	var status_btn = _create_activity_status_button(is_active)
	act_row.add_child(status_btn)
	
	var cloud_status = Label.new()
	cloud_status.text = "Google Cloud Verified Trainer"
	cloud_status.add_theme_font_size_override("font_size", 11)
	cloud_status.add_theme_color_override("font_color", Color(0.4, 0.8, 1.0))
	act_row.add_child(cloud_status)
	info_vbox.add_child(act_row)
	
	# Stats card
	var stats = save_data.get("stats", {})
	var econ = save_data.get("economy", {})
	var col = save_data.get("collection", {})
	var unl_ids = col.get("unlocked_ids", [])
	
	var stats_panel_node = PanelContainer.new()
	var sb_stats = StyleBoxFlat.new()
	sb_stats.bg_color = Color(0.06, 0.09, 0.14, 0.9)
	sb_stats.border_color = Color(0.2, 0.4, 0.55)
	sb_stats.set_border_width_all(1)
	sb_stats.set_corner_radius_all(6)
	stats_panel_node.add_theme_stylebox_override("panel", sb_stats)
	f_body.add_child(stats_panel_node)
	
	var stats_margin = MarginContainer.new()
	stats_margin.add_theme_constant_override("margin_left", 10)
	stats_margin.add_theme_constant_override("margin_top", 8)
	stats_margin.add_theme_constant_override("margin_right", 10)
	stats_margin.add_theme_constant_override("margin_bottom", 8)
	stats_panel_node.add_child(stats_margin)
	
	var stats_grid = GridContainer.new()
	stats_grid.columns = 2
	stats_grid.add_theme_constant_override("h_separation", 16)
	stats_grid.add_theme_constant_override("v_separation", 4)
	stats_margin.add_child(stats_grid)
	
	var diamonds = int(econ.get("diamonds", 0))
	var candies = int(econ.get("rare_candies", 0))
	var tourneys = int(stats.get("tournaments_won", 0))
	var champs = int(stats.get("championships_won", 0))
	var b_won = int(stats.get("battles_won", 0))
	var b_tot = int(stats.get("battles_total", 0))
	var win_rate = (float(b_won) / float(b_tot) * 100.0) if b_tot > 0 else 0.0
	var packs = int(stats.get("packs_opened", 0))
	var total_cards = max(1, GameData.pokemon_catalog.size())
	var col_pct = (float(unl_ids.size()) / float(total_cards)) * 100.0
	
	var stat_items = [
		"💎 Diamonds: %d" % diamonds,
		"🍬 Rare Candies: %d" % candies,
		"🏆 Tournaments Won: %d" % tourneys,
		"👑 Championships Won: %d" % champs,
		"⚔️ Battles: %d/%d (%.0f%%)" % [b_won, b_tot, win_rate],
		"🎴 Cards: %d/%d (%.0f%%)" % [unl_ids.size(), total_cards, col_pct],
		"📦 Packs Opened: %d" % packs
	]
	for s_text in stat_items:
		var s_lbl = Label.new()
		s_lbl.text = s_text
		s_lbl.add_theme_font_size_override("font_size", 11)
		stats_grid.add_child(s_lbl)
		
	# Badges Section (Medallas obtenidas del amigo)
	var f_adv = save_data.get("adventure", {})
	var f_completed_eps = []
	if typeof(f_adv) == TYPE_DICTIONARY and f_adv.has("completed_episodes"):
		f_completed_eps = f_adv.get("completed_episodes", [])
	if typeof(f_completed_eps) != TYPE_ARRAY or f_completed_eps.is_empty():
		if save_data.has("completed_episodes"):
			f_completed_eps = save_data.get("completed_episodes", [])
	if typeof(f_completed_eps) != TYPE_ARRAY or f_completed_eps.is_empty():
		if prof.has("completed_episodes"):
			f_completed_eps = prof.get("completed_episodes", [])
	if typeof(f_completed_eps) != TYPE_ARRAY or f_completed_eps.is_empty():
		if f_data.has("completed_episodes"):
			f_completed_eps = f_data.get("completed_episodes", [])

	var is_current_user = false
	if not GameData.profile_email.is_empty() and (f_email_clean == GameData.profile_email.to_lower() or email.to_lower() == GameData.profile_email.to_lower()):
		is_current_user = true
	elif not GameData.profile_id.is_empty() and (p_id == GameData.profile_id or f_data.get("id", "") == GameData.profile_id):
		is_current_user = true
	elif alias.to_lower() == GameData.profile_name.to_lower() and alias.to_lower() != "trainer":
		is_current_user = true

	if is_current_user and (typeof(f_completed_eps) != TYPE_ARRAY or f_completed_eps.is_empty()):
		f_completed_eps = GameData.adventure_completed_episodes.duplicate()
		
	var f_earned_by_region = GameData.get_earned_badges_by_region(f_completed_eps)
	var f_total_badges = 0
	var f_regions_with_badges: Array[String] = []
	for reg in ["Kanto", "Johto", "Hoenn", "Sinnoh"]:
		var b_count = f_earned_by_region.get(reg, []).size()
		f_total_badges += b_count
		if b_count > 0:
			f_regions_with_badges.append(reg)
		
	var f_badges_panel = PanelContainer.new()
	f_badges_panel.name = "FriendBadgesCard"
	var sb_f_badges = StyleBoxFlat.new()
	sb_f_badges.bg_color = Color(0.06, 0.09, 0.14, 0.9)
	sb_f_badges.border_color = Color(0.2, 0.4, 0.55)
	sb_f_badges.set_border_width_all(1)
	sb_f_badges.set_corner_radius_all(6)
	f_badges_panel.add_theme_stylebox_override("panel", sb_f_badges)
	f_body.add_child(f_badges_panel)
	
	var f_badges_margin = MarginContainer.new()
	f_badges_margin.add_theme_constant_override("margin_left", 10)
	f_badges_margin.add_theme_constant_override("margin_top", 6)
	f_badges_margin.add_theme_constant_override("margin_right", 10)
	f_badges_margin.add_theme_constant_override("margin_bottom", 6)
	f_badges_panel.add_child(f_badges_margin)
	
	var f_badges_vbox = VBoxContainer.new()
	f_badges_vbox.add_theme_constant_override("separation", 6)
	f_badges_margin.add_child(f_badges_vbox)
	
	var is_es = GameData.is_spanish()
	var f_badges_title = Label.new()
	f_badges_title.name = "FriendBadgesTitle"
	if f_total_badges > 0:
		f_badges_title.text = ("🎖️ MEDALLAS OBTENIDAS (%d/32)" if is_es else "🎖️ EARNED GYM BADGES (%d/32)") % f_total_badges
	else:
		f_badges_title.text = "🎖️ MEDALLAS OBTENIDAS" if is_es else "🎖️ EARNED GYM BADGES"
	f_badges_title.add_theme_font_size_override("font_size", 12)
	f_badges_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3) if f_total_badges >= 32 else Color(0.9, 0.85, 0.6))
	f_badges_vbox.add_child(f_badges_title)
	
	if f_total_badges == 0:
		var empty_lbl = Label.new()
		empty_lbl.text = "Sin medallas obtenidas aún" if is_es else "No badges earned yet"
		empty_lbl.add_theme_font_size_override("font_size", 11)
		empty_lbl.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
		f_badges_vbox.add_child(empty_lbl)
	else:
		var f_grid = GridContainer.new()
		f_grid.columns = 2 if f_regions_with_badges.size() >= 2 else 1
		f_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		f_grid.add_theme_constant_override("h_separation", 8)
		f_grid.add_theme_constant_override("v_separation", 6)
		f_badges_vbox.add_child(f_grid)
		
		for reg in f_regions_with_badges:
			var b_list = f_earned_by_region.get(reg, [])
			var is_complete = b_list.size() >= 8
			
			var reg_panel = PanelContainer.new()
			reg_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var sb_reg = StyleBoxFlat.new()
			sb_reg.bg_color = Color(0.05, 0.08, 0.12, 0.85)
			sb_reg.border_color = Color(0.95, 0.75, 0.2, 0.9) if is_complete else Color(0.2, 0.4, 0.55, 0.7)
			sb_reg.set_border_width_all(1)
			sb_reg.set_corner_radius_all(6)
			reg_panel.add_theme_stylebox_override("panel", sb_reg)
			f_grid.add_child(reg_panel)
			
			var reg_margin = MarginContainer.new()
			reg_margin.add_theme_constant_override("margin_left", 6)
			reg_margin.add_theme_constant_override("margin_top", 4)
			reg_margin.add_theme_constant_override("margin_right", 6)
			reg_margin.add_theme_constant_override("margin_bottom", 4)
			reg_panel.add_child(reg_margin)
			
			var reg_vbox = VBoxContainer.new()
			reg_vbox.add_theme_constant_override("separation", 2)
			reg_margin.add_child(reg_vbox)
			
			var reg_lbl = Label.new()
			reg_lbl.text = "%s: (%d/8)%s" % [reg.to_upper(), b_list.size(), " 🌟" if is_complete else ""]
			reg_lbl.add_theme_font_size_override("font_size", 10)
			reg_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3) if is_complete else Color(0.4, 0.85, 1.0))
			reg_vbox.add_child(reg_lbl)
			
			var icons_row = HBoxContainer.new()
			icons_row.add_theme_constant_override("separation", 3)
			icons_row.alignment = BoxContainer.ALIGNMENT_BEGIN
			reg_vbox.add_child(icons_row)
			
			for b in b_list:
				var icon_rect = TextureRect.new()
				icon_rect.custom_minimum_size = Vector2(20, 20)
				icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				icon_rect.texture = b.get("texture", null)
				icon_rect.tooltip_text = str(b.get("name_es" if is_es else "name", "Badge"))
				icons_row.add_child(icon_rect)
		
	# Showcase Section con Foils
	var showcase_box = VBoxContainer.new()
	showcase_box.add_theme_constant_override("separation", 6)
	f_body.add_child(showcase_box)
	
	var sc_title = Label.new()
	sc_title.text = "⭐ TOP 3 FAVORITE POKÉMON"
	sc_title.add_theme_font_size_override("font_size", 13)
	sc_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	showcase_box.add_child(sc_title)
	
	var sc_slots_row = HBoxContainer.new()
	sc_slots_row.alignment = BoxContainer.ALIGNMENT_CENTER
	sc_slots_row.add_theme_constant_override("separation", 10)
	showcase_box.add_child(sc_slots_row)
	
	var f_showcase = save_data.get("favorite_showcase", prof.get("favorite_showcase", []))
	if typeof(f_showcase) != TYPE_ARRAY or f_showcase.is_empty():
		f_showcase = save_data.get("favorites", unl_ids)
		
	for i in range(3):
		var pid = int(f_showcase[i]) if (typeof(f_showcase) == TYPE_ARRAY and i < f_showcase.size()) else -1
		var c_node = _build_showcase_card_node(pid, i, false)
		sc_slots_row.add_child(c_node)
		
	# Botones de Acción
	var act_hbox = HBoxContainer.new()
	act_hbox.add_theme_constant_override("separation", 10)
	vbox.add_child(act_hbox)
	
	var btn_chal = Button.new()
	btn_chal.text = "⚔️ Challenge to Battle"
	btn_chal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_chal.custom_minimum_size = Vector2(0, 38)
	btn_chal.add_theme_font_size_override("font_size", 12)
	_apply_retro_button_style(btn_chal, Color(0.85, 0.65, 0.15), Color(1.0, 0.8, 0.25))
	btn_chal.pressed.connect(func():
		friend_profile_modal.visible = false
		_challenge_friend(f_data)
	)
	act_hbox.add_child(btn_chal)
	
	var btn_close = Button.new()
	btn_close.text = "⬅ Back to Friends"
	btn_close.custom_minimum_size = Vector2(130, 38)
	btn_close.add_theme_font_size_override("font_size", 12)
	_apply_retro_button_style(btn_close, Color(0.4, 0.4, 0.4), Color(0.6, 0.6, 0.6))
	btn_close.pressed.connect(func():
		friend_profile_modal.visible = false
	)
	act_hbox.add_child(btn_close)

# --- MODAL DE ACHIEVEMENTS / LOGROS ---
func _open_achievements_modal() -> void:
	if not GameData.tutorial_completed and GameData.tutorial_step == 1:
		_start_tutorial_flow_or_settings()
		return
	_setup_achievements_modal()
	_refresh_achievements_ui()
	achievements_modal.visible = true

func _setup_achievements_modal() -> void:
	if achievements_modal != null:
		return
		
	achievements_modal = Control.new()
	achievements_modal.name = "AchievementsModal"
	achievements_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	achievements_modal.visible = false
	achievements_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(achievements_modal)
	
	# Fondo sólido a pantalla completa (mismo estándar que FriendsModal y SettingsModal)
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.06, 0.08, 0.12, 1.0)
	achievements_modal.add_child(bg)
	
	var box = VBoxContainer.new()
	box.name = "AchievementsBox"
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 20.0
	box.offset_top = 28.0
	box.offset_right = -20.0
	box.offset_bottom = -20.0
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 12)
	achievements_modal.add_child(box)
	
	# Encabezado
	var header_hbox = HBoxContainer.new()
	header_hbox.add_theme_constant_override("separation", 10)
	box.add_child(header_hbox)
	
	var title_lbl = Label.new()
	title_lbl.text = "🏆 " + GameData.tr_text("ACHIEVEMENTS & TROPHIES", "LOGROS Y TROFEOS")
	title_lbl.add_theme_font_size_override("font_size", 17)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_hbox.add_child(title_lbl)
	
	achievements_summary_lbl = Label.new()
	achievements_summary_lbl.add_theme_font_size_override("font_size", 13)
	achievements_summary_lbl.add_theme_color_override("font_color", Color(0.4, 0.9, 1.0))
	achievements_summary_lbl.size_flags_horizontal = Control.SIZE_SHRINK_END
	header_hbox.add_child(achievements_summary_lbl)
	
	var sep = HSeparator.new()
	box.add_child(sep)
	
	# Tip informativo superior
	var tip_lbl = Label.new()
	tip_lbl.text = "💡 " + GameData.tr_text("Complete milestones to unlock exclusive permanent rewards and items!", "¡Completa hitos para desbloquear recompensas y objetos permanentes exclusivos!")
	tip_lbl.add_theme_font_size_override("font_size", 11)
	tip_lbl.add_theme_color_override("font_color", Color(0.7, 0.78, 0.90))
	tip_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(tip_lbl)
	
	# Lista scrollable de logros a pantalla completa
	var scroll = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	
	achievements_list_vbox = VBoxContainer.new()
	achievements_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	achievements_list_vbox.add_theme_constant_override("separation", 10)
	scroll.add_child(achievements_list_vbox)
	
	# Botón Volver al Lobby
	btn_close_achievements = Button.new()
	btn_close_achievements.name = "BtnCloseAchievements"
	btn_close_achievements.custom_minimum_size = Vector2(0, 40)
	btn_close_achievements.text = "⬅ " + GameData.tr_text("Back to Lobby", "Volver al Lobby")
	btn_close_achievements.add_theme_font_size_override("font_size", 13)
	_apply_retro_button_style(btn_close_achievements, Color(0.20, 0.45, 0.55), Color(0.35, 0.75, 0.90), false)
	btn_close_achievements.pressed.connect(func():
		if GameData.is_drag_scrolling():
			return
		achievements_modal.visible = false
	)
	box.add_child(btn_close_achievements)

func _refresh_achievements_ui() -> void:
	if achievements_list_vbox == null:
		return
		
	for child in achievements_list_vbox.get_children():
		child.queue_free()
		
	var ach_list = GameData.get_achievements_list()
	var completed_count = 0
	for a in ach_list:
		if GameData.is_achievement_unlocked(str(a.get("id", ""))):
			completed_count += 1

	# Agrupar por cadena para mostrar exclusivamente el objetivo dinámico activo (siguiente hito no desbloqueado)
	var chains: Dictionary = {}
	for ach in ach_list:
		var c_id = str(ach.get("chain_id", ach.get("id", "")))
		if not chains.has(c_id):
			chains[c_id] = []
		chains[c_id].append(ach)
		
	var visible_achievements: Array[Dictionary] = []
	for c_id in chains.keys():
		var tier_list: Array = chains[c_id]
		var found_next: bool = false
		for ach in tier_list:
			var a_id = str(ach.get("id", ""))
			if not GameData.is_achievement_unlocked(a_id):
				visible_achievements.append(ach)
				found_next = true
				break
		# Si ya completó todos los tiers de la cadena, mostrar el último completado (Tier 100) como condecoración
		if not found_next and not tier_list.is_empty():
			visible_achievements.append(tier_list[-1])
			
	for ach in visible_achievements:
		var ach_id = str(ach.get("id", ""))
		var prog = GameData.get_achievement_progress(ach_id)
		var is_done = bool(prog.get("is_completed", false))
			
		var card = PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sb_card = StyleBoxFlat.new()
		if is_done:
			sb_card.bg_color = Color(0.10, 0.22, 0.16, 0.90)
			sb_card.border_color = Color(0.35, 0.85, 0.45, 0.90)
		else:
			sb_card.bg_color = Color(0.10, 0.13, 0.20, 0.85)
			sb_card.border_color = Color(0.25, 0.35, 0.50, 0.70)
		sb_card.set_border_width_all(1)
		sb_card.set_corner_radius_all(8)
		card.add_theme_stylebox_override("panel", sb_card)
		
		var m = MarginContainer.new()
		m.add_theme_constant_override("margin_left", 10)
		m.add_theme_constant_override("margin_right", 10)
		m.add_theme_constant_override("margin_top", 10)
		m.add_theme_constant_override("margin_bottom", 10)
		card.add_child(m)
		
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		m.add_child(hbox)
		
		# Icono del Logro (Medalla por Tier I - VII descargada)
		var ach_tier = int(ach.get("tier", 1))
		var ach_tex = GameData.get_achievement_texture(ach_tier)
		if ach_tex:
			var icon_rect = TextureRect.new()
			icon_rect.custom_minimum_size = Vector2(44, 44)
			icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			icon_rect.texture = ach_tex
			hbox.add_child(icon_rect)
		else:
			var rew_id = str(ach.get("reward_id", ""))
			var tex = GameData.get_item_texture(rew_id)
			if tex:
				var icon_rect = TextureRect.new()
				icon_rect.custom_minimum_size = Vector2(44, 44)
				icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				icon_rect.texture = tex
				hbox.add_child(icon_rect)
			else:
				var emoji_lbl = Label.new()
				emoji_lbl.custom_minimum_size = Vector2(44, 44)
				emoji_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				emoji_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				emoji_lbl.add_theme_font_size_override("font_size", 22)
				if rew_id == "gold":
					emoji_lbl.text = "🪙"
				elif rew_id == "diamonds":
					emoji_lbl.text = "💎"
				elif rew_id == "rare_candies":
					emoji_lbl.text = "🍬"
				else:
					emoji_lbl.text = "🏆"
				hbox.add_child(emoji_lbl)
		
		# VBox con Información
		var info_vbox = VBoxContainer.new()
		info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vbox.add_theme_constant_override("separation", 3)
		hbox.add_child(info_vbox)
		
		# Fila de Título y Badge
		var title_row = HBoxContainer.new()
		title_row.add_theme_constant_override("separation", 6)
		title_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vbox.add_child(title_row)
		
		var title_text = GameData.tr_text(str(ach.get("title_en", ach.get("title", ""))), str(ach.get("title", "")))
		var ach_title_lbl = Label.new()
		ach_title_lbl.text = title_text
		ach_title_lbl.add_theme_font_size_override("font_size", 12)
		ach_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.9, 0.35) if is_done else Color(1.0, 1.0, 1.0))
		ach_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ach_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title_row.add_child(ach_title_lbl)
		
		var badge_lbl = Label.new()
		if is_done:
			badge_lbl.text = "🏆 " + GameData.tr_text("MASTERED", "CONQUISTADO")
			badge_lbl.add_theme_color_override("font_color", Color(0.4, 0.9, 0.5))
		else:
			badge_lbl.text = "🎯 " + GameData.tr_text("NEXT OBJECTIVE", "SIGUIENTE META")
			badge_lbl.add_theme_color_override("font_color", Color(0.6, 0.75, 0.9))
		badge_lbl.add_theme_font_size_override("font_size", 11)
		badge_lbl.custom_minimum_size = Vector2(115, 0)
		badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		badge_lbl.size_flags_horizontal = Control.SIZE_SHRINK_END
		title_row.add_child(badge_lbl)
		
		# Descripción
		var desc_text = GameData.tr_text(str(ach.get("desc_en", ach.get("desc", ""))), str(ach.get("desc", "")))
		var ach_desc_lbl = Label.new()
		ach_desc_lbl.text = desc_text
		ach_desc_lbl.add_theme_font_size_override("font_size", 11)
		ach_desc_lbl.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		ach_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_vbox.add_child(ach_desc_lbl)
		
		# Recompensa
		var rew_name = GameData.tr_text(str(ach.get("reward_name_en", ach.get("reward_name", ""))), str(ach.get("reward_name", "")))
		var rew_desc = GameData.tr_text(str(ach.get("reward_desc_en", ach.get("reward_desc", ""))), str(ach.get("reward_desc", "")))
		var rew_lbl = Label.new()
		rew_lbl.text = "🎁 " + GameData.tr_text("Reward: ", "Recompensa: ") + rew_name + " (" + rew_desc + ")"
		rew_lbl.add_theme_font_size_override("font_size", 10)
		rew_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.25))
		rew_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_vbox.add_child(rew_lbl)
		
		# Barra de Progreso
		var p_hbox = HBoxContainer.new()
		p_hbox.add_theme_constant_override("separation", 8)
		p_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vbox.add_child(p_hbox)
		
		var p_bar = ProgressBar.new()
		p_bar.custom_minimum_size = Vector2(80, 14)
		p_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		p_bar.show_percentage = false
		p_bar.min_value = 0
		p_bar.max_value = float(prog.get("target", 1))
		p_bar.value = float(prog.get("current", 0))
		p_hbox.add_child(p_bar)
		
		var p_lbl = Label.new()
		p_lbl.text = "%d / %d (%d%%)" % [prog.get("current", 0), prog.get("target", 1), int(prog.get("percent", 0.0) * 100)]
		p_lbl.add_theme_font_size_override("font_size", 10)
		p_lbl.add_theme_color_override("font_color", Color(0.85, 0.9, 1.0))
		p_lbl.size_flags_horizontal = Control.SIZE_SHRINK_END
		p_hbox.add_child(p_lbl)
		
		achievements_list_vbox.add_child(card)
		
	if achievements_summary_lbl:
		achievements_summary_lbl.text = "🏆 " + (GameData.tr_text("Completed: %d / %d", "Completados: %d / %d") % [completed_count, ach_list.size()])

# --- MODAL NOTIFICACIÓN AUTOMÁTICA DE LOGRO DESBLOQUEADO (EN LOBBY) ---
func _check_pending_achievement_notifications() -> void:
	if not GameData.has_pending_achievement_notifications():
		return
	if achievement_notif_modal != null and achievement_notif_modal.visible:
		return
	var ach = GameData.peek_pending_achievement_notification()
	if not ach.is_empty():
		_show_achievement_notification_modal(ach)

func _setup_achievement_notif_modal() -> void:
	if achievement_notif_modal != null:
		return
		
	achievement_notif_modal = Control.new()
	achievement_notif_modal.name = "AchievementNotificationModal"
	achievement_notif_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	achievement_notif_modal.visible = false
	achievement_notif_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(achievement_notif_modal)
	
	var backdrop = ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0, 0, 0, 0.82)
	backdrop.mouse_filter = Control.MOUSE_FILTER_PASS
	achievement_notif_modal.add_child(backdrop)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	achievement_notif_modal.add_child(center)
	
	var box = PanelContainer.new()
	var notif_w: float = minf(460.0, get_viewport_rect().size.x - 24.0)
	box.custom_minimum_size = Vector2(notif_w, 0)
	var sb_box = StyleBoxFlat.new()
	sb_box.bg_color = Color(0.08, 0.12, 0.20, 0.98)
	sb_box.border_color = Color(1.0, 0.84, 0.2, 1.0)
	sb_box.set_border_width_all(3)
	sb_box.set_corner_radius_all(12)
	sb_box.shadow_color = Color(0, 0, 0, 0.85)
	sb_box.shadow_size = 18
	box.add_theme_stylebox_override("panel", sb_box)
	center.add_child(box)
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	box.add_child(margin)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)
	
	# Banner superior
	var header_lbl = Label.new()
	header_lbl.text = "🏆 ¡" + GameData.tr_text("ACHIEVEMENT UNLOCKED!", "LOGRO DESBLOQUEADO!") + " 🏆"
	header_lbl.add_theme_font_size_override("font_size", 16)
	header_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.25))
	header_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(header_lbl)
	
	# Título del logro
	achievement_notif_title_lbl = Label.new()
	achievement_notif_title_lbl.add_theme_font_size_override("font_size", 14)
	achievement_notif_title_lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	achievement_notif_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	achievement_notif_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(achievement_notif_title_lbl)
	
	# Descripción del logro
	achievement_notif_desc_lbl = Label.new()
	achievement_notif_desc_lbl.add_theme_font_size_override("font_size", 11)
	achievement_notif_desc_lbl.add_theme_color_override("font_color", Color(0.75, 0.85, 0.95))
	achievement_notif_desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	achievement_notif_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(achievement_notif_desc_lbl)
	
	var sep = HSeparator.new()
	vbox.add_child(sep)
	
	# Panel de Recompensa
	var rew_panel = PanelContainer.new()
	var sb_rew = StyleBoxFlat.new()
	sb_rew.bg_color = Color(0.12, 0.18, 0.28, 0.9)
	sb_rew.border_color = Color(0.3, 0.6, 0.9, 0.8)
	sb_rew.set_border_width_all(1)
	sb_rew.set_corner_radius_all(8)
	rew_panel.add_theme_stylebox_override("panel", sb_rew)
	vbox.add_child(rew_panel)
	
	var rew_margin = MarginContainer.new()
	rew_margin.add_theme_constant_override("margin_left", 14)
	rew_margin.add_theme_constant_override("margin_right", 14)
	rew_margin.add_theme_constant_override("margin_top", 10)
	rew_margin.add_theme_constant_override("margin_bottom", 10)
	rew_panel.add_child(rew_margin)
	
	var rew_hbox = HBoxContainer.new()
	rew_hbox.add_theme_constant_override("separation", 14)
	rew_margin.add_child(rew_hbox)
	
	achievement_notif_icon_rect = TextureRect.new()
	achievement_notif_icon_rect.custom_minimum_size = Vector2(64, 64)
	achievement_notif_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	achievement_notif_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rew_hbox.add_child(achievement_notif_icon_rect)
	
	var rew_vbox = VBoxContainer.new()
	rew_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rew_vbox.add_theme_constant_override("separation", 3)
	rew_hbox.add_child(rew_vbox)
	
	var rew_tag = Label.new()
	rew_tag.text = "👑 " + GameData.tr_text("EXCLUSIVE REWARD OBTAINED!", "¡RECOMPENSA EXCLUSIVA OBTENIDA!")
	rew_tag.add_theme_font_size_override("font_size", 10)
	rew_tag.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	rew_vbox.add_child(rew_tag)
	
	achievement_notif_reward_name_lbl = Label.new()
	achievement_notif_reward_name_lbl.add_theme_font_size_override("font_size", 13)
	achievement_notif_reward_name_lbl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.7))
	rew_vbox.add_child(achievement_notif_reward_name_lbl)
	
	achievement_notif_reward_desc_lbl = Label.new()
	achievement_notif_reward_desc_lbl.add_theme_font_size_override("font_size", 11)
	achievement_notif_reward_desc_lbl.add_theme_color_override("font_color", Color(0.85, 0.9, 0.95))
	achievement_notif_reward_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rew_vbox.add_child(achievement_notif_reward_desc_lbl)
	
	# Botón Entendido
	btn_claim_achievement_notif = Button.new()
	btn_claim_achievement_notif.custom_minimum_size = Vector2(160, 40)
	btn_claim_achievement_notif.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn_claim_achievement_notif.text = "✨ " + GameData.tr_text("AWESOME!", "¡GENIAL!")
	_apply_retro_button_style(btn_claim_achievement_notif, Color(0.2, 0.5, 0.3), Color(0.4, 0.9, 0.5))
	btn_claim_achievement_notif.pressed.connect(func():
		GameData.pop_pending_achievement_notification()
		achievement_notif_modal.visible = false
		_update_lobby_header_badge()
		_check_pending_achievement_notifications()
	)
	vbox.add_child(btn_claim_achievement_notif)

func _show_achievement_notification_modal(ach: Dictionary) -> void:
	_setup_achievement_notif_modal()
	
	var title_text = GameData.tr_text(str(ach.get("title_en", ach.get("title", ""))), str(ach.get("title", "")))
	var desc_text = GameData.tr_text(str(ach.get("desc_en", ach.get("desc", ""))), str(ach.get("desc", "")))
	var rew_name = GameData.tr_text(str(ach.get("reward_name_en", ach.get("reward_name", ""))), str(ach.get("reward_name", "")))
	var rew_desc = GameData.tr_text(str(ach.get("reward_desc_en", ach.get("reward_desc", ""))), str(ach.get("reward_desc", "")))
	var rew_id = str(ach.get("reward_id", ""))
	
	achievement_notif_title_lbl.text = "✨ %s ✨" % title_text
	achievement_notif_desc_lbl.text = desc_text
	achievement_notif_reward_name_lbl.text = rew_name
	achievement_notif_reward_desc_lbl.text = "🎒 " + rew_desc
	
	var ach_tier = int(ach.get("tier", 1))
	var tex = GameData.get_achievement_texture(ach_tier)
	if not tex:
		tex = GameData.get_item_texture(rew_id)
	if tex:
		achievement_notif_icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		achievement_notif_icon_rect.texture = tex
	elif rew_id in ["gold", "diamonds"]:
		achievement_notif_icon_rect.texture = null
		
	achievement_notif_modal.visible = true

# --- MODAL MISIONES Y RECOMPENSAS DIARIAS ---
func _on_daily_missions_pressed() -> void:
	if not GameData.tutorial_completed and GameData.tutorial_step == 1:
		_start_tutorial_flow_or_settings()
		return
	GameData.check_and_update_daily_system()
	_update_daily_ui()
	daily_modal.visible = true

func _update_daily_ui() -> void:
	if not daily_modal:
		return
	GameData.check_and_update_daily_system()
	
	# 1. Streak badge & Panel Styling
	if daily_streak_badge:
		daily_streak_badge.text = "🔥 Streak: Day %d/7" % GameData.daily_login_streak
		
	var cal_panel = daily_modal.find_child("DailyCalendarPanel", true, false) as PanelContainer
	if cal_panel:
		var cal_sb = StyleBoxFlat.new()
		cal_sb.bg_color = Color(0.08, 0.12, 0.18, 0.95)
		cal_sb.border_color = Color(0.2, 0.35, 0.5, 0.8)
		cal_sb.set_border_width_all(1)
		cal_sb.set_corner_radius_all(8)
		cal_sb.content_margin_left = 6
		cal_sb.content_margin_right = 6
		cal_sb.content_margin_top = 6
		cal_sb.content_margin_bottom = 6
		cal_panel.add_theme_stylebox_override("panel", cal_sb)
		
	var missions_panel = daily_modal.find_child("DailyMissionsPanel", true, false) as PanelContainer
	if missions_panel:
		var mis_sb = StyleBoxFlat.new()
		mis_sb.bg_color = Color(0.06, 0.09, 0.14, 0.95)
		mis_sb.border_color = Color(0.2, 0.3, 0.45, 0.8)
		mis_sb.set_border_width_all(1)
		mis_sb.set_corner_radius_all(8)
		mis_sb.content_margin_left = 6
		mis_sb.content_margin_right = 6
		mis_sb.content_margin_top = 6
		mis_sb.content_margin_bottom = 6
		missions_panel.add_theme_stylebox_override("panel", mis_sb)
		
	var chest_panel = daily_modal.find_child("ChestPanel", true, false) as PanelContainer
	if chest_panel:
		var ch_sb = StyleBoxFlat.new()
		ch_sb.bg_color = Color(0.12, 0.10, 0.05, 0.95)
		ch_sb.border_color = Color(0.6, 0.5, 0.2, 0.8)
		ch_sb.set_border_width_all(1)
		ch_sb.set_corner_radius_all(8)
		ch_sb.content_margin_left = 6
		ch_sb.content_margin_right = 6
		ch_sb.content_margin_top = 6
		ch_sb.content_margin_bottom = 6
		chest_panel.add_theme_stylebox_override("panel", ch_sb)
		
	# 2. Calendario de 7 Días
	if calendar_grid:
		for c in calendar_grid.get_children():
			c.queue_free()
			
		var cur_day = GameData.daily_login_streak
		var claimed_today = GameData.daily_login_claimed_today
		
		for entry in GameData.DAILY_LOGIN_CALENDAR:
			var d_num = int(entry.get("day", 1))
			var d_lbl = str(entry.get("label", ""))
			if entry.get("pack", "") == "special":
				d_lbl = GameData.tr_text("Special\nPack 🎁", "Sobre\nEsp. 🎁")
			
			var card = PanelContainer.new()
			card.custom_minimum_size = Vector2(0, 72)
			card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			
			var card_sb = StyleBoxFlat.new()
			card_sb.set_corner_radius_all(6)
			
			var status_text = ""
			var status_color = Color.WHITE
			
			if d_num < cur_day:
				# Días pasados ya cobrados
				card_sb.bg_color = Color(0.08, 0.16, 0.12, 0.95)
				card_sb.border_color = Color(0.2, 0.7, 0.4, 0.8)
				card_sb.set_border_width_all(1)
				status_text = "✅ Done"
				status_color = Color(0.3, 1.0, 0.5)
			elif d_num == cur_day:
				# Día actual
				if claimed_today:
					card_sb.bg_color = Color(0.08, 0.16, 0.12, 0.95)
					card_sb.border_color = Color(0.2, 0.7, 0.4, 0.9)
					card_sb.set_border_width_all(2)
					status_text = "✅ Claimed"
					status_color = Color(0.3, 1.0, 0.5)
				else:
					card_sb.bg_color = Color(0.20, 0.18, 0.08, 0.98)
					card_sb.border_color = Color(1.0, 0.85, 0.2, 1.0)
					card_sb.set_border_width_all(2)
					status_text = "🎁 READY!"
					status_color = Color(1.0, 0.9, 0.3)
			else:
				# Días futuros bloqueados
				card_sb.bg_color = Color(0.06, 0.08, 0.12, 0.9)
				card_sb.border_color = Color(0.2, 0.28, 0.38, 0.6)
				card_sb.set_border_width_all(1)
				status_text = "🔒 Day %d" % d_num
				status_color = Color(0.5, 0.6, 0.7)
				
			if d_num == 7 and not (d_num < cur_day or (d_num == cur_day and claimed_today)):
				card_sb.border_color = Color("#FFD700")
				card_sb.set_border_width_all(2)
				
			card.add_theme_stylebox_override("panel", card_sb)
			
			var m = MarginContainer.new()
			m.add_theme_constant_override("margin_left", 2)
			m.add_theme_constant_override("margin_top", 4)
			m.add_theme_constant_override("margin_right", 2)
			m.add_theme_constant_override("margin_bottom", 4)
			card.add_child(m)
			
			var vb = VBoxContainer.new()
			vb.alignment = BoxContainer.ALIGNMENT_CENTER
			vb.add_theme_constant_override("separation", 2)
			m.add_child(vb)
			
			var day_title = Label.new()
			day_title.text = "DAY %d%s" % [d_num, "⭐" if d_num == 7 else ""]
			day_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			day_title.add_theme_font_size_override("font_size", 9)
			day_title.add_theme_color_override("font_color", Color(0.7, 0.85, 1.0) if d_num != 7 else Color(1.0, 0.85, 0.3))
			vb.add_child(day_title)
			
			var rew_lbl = Label.new()
			rew_lbl.text = d_lbl
			rew_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			rew_lbl.add_theme_font_size_override("font_size", 9)
			rew_lbl.add_theme_color_override("font_color", Color.WHITE)
			rew_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			vb.add_child(rew_lbl)
			
			var st_lbl = Label.new()
			st_lbl.text = status_text
			st_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			st_lbl.add_theme_font_size_override("font_size", 8)
			st_lbl.add_theme_color_override("font_color", status_color)
			vb.add_child(st_lbl)
			
			calendar_grid.add_child(card)
			
	# Botón reclamar login reward
	if btn_claim_login_reward:
		if GameData.daily_login_claimed_today:
			btn_claim_login_reward.disabled = true
			btn_claim_login_reward.text = "✅ Today's Login Reward Claimed"
			btn_claim_login_reward.add_theme_color_override("font_color", Color(0.6, 0.7, 0.8))
			if calendar_status_lbl:
				calendar_status_lbl.text = "Next reward available tomorrow!"
				calendar_status_lbl.add_theme_color_override("font_color", Color(0.5, 0.7, 0.9))
		else:
			btn_claim_login_reward.disabled = false
			var idx = clampi(GameData.daily_login_streak - 1, 0, GameData.DAILY_LOGIN_CALENDAR.size() - 1)
			var r = GameData.DAILY_LOGIN_CALENDAR[idx]
			var label_text = r.get("label", "")
			if r.get("pack", "") == "special":
				label_text = GameData.tr_text("Special Pack 🎁", "Sobre Especial 🎁")
			btn_claim_login_reward.text = GameData.tr_text(
				"🎁 Claim Day %d Reward (%s)",
				"🎁 Reclamar Recompensa Día %d (%s)"
			) % [GameData.daily_login_streak, label_text]
			btn_claim_login_reward.add_theme_color_override("font_color", Color(0.2, 1.0, 0.5))
			if calendar_status_lbl:
				calendar_status_lbl.text = "🎁 Ready to claim now!"
				calendar_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
				
	# 3. Lista de 3 Misiones Diarias
	var reset_hint = daily_modal.find_child("MissionsResetHint", true, false)
	if reset_hint:
		reset_hint.text = "🗺️ Campaign Mode Only • ⏳ Resets daily"
	if missions_list_vbox:
		for c in missions_list_vbox.get_children():
			c.queue_free()
			
		for i in range(GameData.daily_missions.size()):
			var m = GameData.daily_missions[i]
			var card = _create_mission_row_card(i, m)
			missions_list_vbox.add_child(card)
			
	# 4. Cofre de Bonus Diario (+10 💎)
	var all_claimed = GameData.are_all_daily_missions_claimed()
	if chest_desc_lbl:
		var claimed_count = 0
		for m in GameData.daily_missions:
			if m.get("claimed", false):
				claimed_count += 1
		chest_desc_lbl.text = "Complete all 3 missions (%d/3 completed)" % claimed_count
		
	if btn_claim_chest:
		if GameData.daily_bonus_chest_claimed:
			btn_claim_chest.disabled = true
			btn_claim_chest.text = "✅ Claimed"
			btn_claim_chest.add_theme_color_override("font_color", Color(0.5, 0.6, 0.7))
		elif all_claimed:
			btn_claim_chest.disabled = false
			btn_claim_chest.text = "🏆 Claim +10 💎"
			btn_claim_chest.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
		else:
			btn_claim_chest.disabled = true
			btn_claim_chest.text = "🔒 Locked (+10 💎)"
			btn_claim_chest.add_theme_color_override("font_color", Color(0.5, 0.55, 0.65))
			
	_update_lobby_header_badge()

func _create_mission_row_card(index: int, m: Dictionary) -> PanelContainer:
	var card = PanelContainer.new()
	var card_sb = StyleBoxFlat.new()
	card_sb.bg_color = Color(0.08, 0.12, 0.18, 0.95)
	card_sb.border_color = Color(0.22, 0.38, 0.48, 0.8)
	card_sb.set_border_width_all(1)
	card_sb.set_corner_radius_all(8)
	card.add_theme_stylebox_override("panel", card_sb)
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 8)
	card.add_child(margin)
	
	var main_vbox = VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 4)
	margin.add_child(main_vbox)
	
	# Fila 1: Icono + Título + Recompensa Badge
	var top_row = HBoxContainer.new()
	main_vbox.add_child(top_row)
	
	var title_lbl = Label.new()
	title_lbl.text = "%s %s" % [m.get("icon", "🎯"), m.get("title", "Daily Mission")]
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.add_theme_font_size_override("font_size", 13)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	top_row.add_child(title_lbl)
	
	var rew_badge = Label.new()
	rew_badge.text = "+%d 💎" % int(m.get("reward_diamonds", 5))
	rew_badge.add_theme_font_size_override("font_size", 12)
	rew_badge.add_theme_color_override("font_color", Color(0.2, 0.9, 1.0))
	top_row.add_child(rew_badge)
	
	# Fila 2: Descripción del objetivo
	var desc_lbl = Label.new()
	desc_lbl.text = m.get("desc", "")
	desc_lbl.add_theme_font_size_override("font_size", 11)
	desc_lbl.add_theme_color_override("font_color", Color(0.75, 0.85, 0.95))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	main_vbox.add_child(desc_lbl)
	
	# Fila 3: Barra de Progreso + Botón Swap / Claim
	var bottom_row = HBoxContainer.new()
	bottom_row.add_theme_constant_override("separation", 8)
	main_vbox.add_child(bottom_row)
	
	var cur = int(m.get("current", 0))
	var target = max(1, int(m.get("target", 1)))
	var is_claimed = bool(m.get("claimed", false))
	var is_ready = (cur >= target and not is_claimed)
	
	var prog_vbox = VBoxContainer.new()
	prog_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prog_vbox.add_theme_constant_override("separation", 2)
	bottom_row.add_child(prog_vbox)
	
	var prog_bar = ProgressBar.new()
	prog_bar.custom_minimum_size = Vector2(0, 10)
	prog_bar.max_value = target
	prog_bar.value = cur
	prog_bar.show_percentage = false
	prog_vbox.add_child(prog_bar)
	
	var prog_lbl = Label.new()
	prog_lbl.text = "Progress: %d / %d" % [cur, target]
	prog_lbl.add_theme_font_size_override("font_size", 10)
	prog_lbl.add_theme_color_override("font_color", Color(0.4, 0.9, 0.5) if is_ready or is_claimed else Color(0.6, 0.7, 0.8))
	prog_vbox.add_child(prog_lbl)
	
	if is_claimed:
		var done_btn = Button.new()
		done_btn.text = "✅ Claimed"
		done_btn.disabled = true
		done_btn.custom_minimum_size = Vector2(96, 28)
		done_btn.add_theme_font_size_override("font_size", 11)
		bottom_row.add_child(done_btn)
	elif is_ready:
		var claim_btn = Button.new()
		claim_btn.text = "✨ Claim 💎"
		claim_btn.custom_minimum_size = Vector2(96, 28)
		claim_btn.add_theme_font_size_override("font_size", 11)
		claim_btn.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
		claim_btn.pressed.connect(func():
			GameData.claim_daily_mission_reward(index)
			_update_daily_ui()
		)
		bottom_row.add_child(claim_btn)
	else:
		# Botón de Swap (💎 1)
		var swap_btn = Button.new()
		swap_btn.text = "🔄 Swap (1 💎)"
		swap_btn.custom_minimum_size = Vector2(96, 28)
		swap_btn.add_theme_font_size_override("font_size", 11)
		swap_btn.add_theme_color_override("font_color", Color(1.0, 0.75, 0.3))
		swap_btn.pressed.connect(func():
			var res = GameData.swap_daily_mission(index)
			if res.get("success", false):
				_update_daily_ui()
			else:
				var tw = swap_btn.create_tween()
				swap_btn.modulate = Color(1.0, 0.3, 0.3)
				tw.tween_property(swap_btn, "modulate", Color.WHITE, 0.3)
		)
		bottom_row.add_child(swap_btn)
		
	return card

func _on_claim_login_reward_pressed() -> void:
	var res = GameData.claim_daily_login_reward()
	if res.get("success", false):
		_update_daily_ui()
		var cards = res.get("opened_cards", [])
		if cards.size() > 0:
			if daily_modal:
				daily_modal.visible = false
			selected_booster_pack_id = "special"
			if shop_modal:
				shop_modal.visible = true
			_show_pack_reveal_ui(cards)

func _on_claim_chest_pressed() -> void:
	var res = GameData.claim_daily_bonus_chest()
	if res.get("success", false):
		_update_daily_ui()

# ==============================================================================
# --- SISTEMA DE AMIGOS (FRIENDS SYSTEM & MATCHMAKING DIRECTO) ---
# ==============================================================================

func _open_friends_modal() -> void:
	friends_modal.visible = true
	if friend_search_input:
		friend_search_input.placeholder_text = GameData.tr_text("Search by Alias or Google Email...", "Buscar por Alias o Correo Google...")
	_show_my_friends_tab()
	_refresh_friends_and_rooms()

func _show_my_friends_tab() -> void:
	friends_active_tab = "MY_FRIENDS"
	friends_content_scroll.visible = true
	search_results_scroll.visible = false
	_style_toggle_btn(btn_tab_my_friends, true, Color("#4CAF50"))
	_style_toggle_btn(btn_tab_search_results, false, Color("#2196F3"))
	_update_friends_ui()

func _show_search_results_tab() -> void:
	friends_active_tab = "SEARCH"
	friends_content_scroll.visible = false
	search_results_scroll.visible = true
	_style_toggle_btn(btn_tab_my_friends, false, Color("#4CAF50"))
	_style_toggle_btn(btn_tab_search_results, true, Color("#2196F3"))
	_populate_search_results_ui()

func _refresh_friends_and_rooms() -> void:
	friends_feedback_lbl.text = "⏳ Syncing friends and live matches with Google Cloud..."
	
	# Consultar salas de amigos activas o retos directos
	var my_email = GameData.profile_email if GameData else ""
	CloudSync.fetch_friend_rooms(GameData.player_friends, my_email, func(success: bool, data: Dictionary, _msg: String):
		if success:
			active_friend_rooms_map.clear()
			var d_invites = data.get("direct_invites", [])
			var f_rooms = data.get("friend_rooms", [])
			
			# Mapear salas por email y alias del anfitrión, conservando SIEMPRE la más reciente (mayor room_unix)
			var all_live_rooms: Array = []
			all_live_rooms.append_array(d_invites)
			all_live_rooms.append_array(f_rooms)
			for r in all_live_rooms:
				var r_unix = int(r.get("room_unix", 0))
				var he = str(r.get("host_email", "")).strip_edges().to_lower()
				if not he.is_empty():
					if not active_friend_rooms_map.has(he) or r_unix > int(active_friend_rooms_map[he].get("room_unix", 0)):
						active_friend_rooms_map[he] = r
				var hn = str(r.get("host_name", "")).strip_edges().to_lower()
				if not hn.is_empty() and hn != "trainer":
					var alias_key = "alias:" + hn
					if not active_friend_rooms_map.has(alias_key) or r_unix > int(active_friend_rooms_map[alias_key].get("room_unix", 0)):
						active_friend_rooms_map[alias_key] = r
					
			# Revisar retos directos dirigidos a mí (ya ordenados del más reciente al más antiguo)
			if d_invites.size() > 0:
				active_direct_challenge = d_invites[0]
				challenge_banner.visible = true
				challenge_desc.text = GameData.tr_text(
					"Host: %s  •  Room: %s  •  Click ACCEPT to battle!",
					"Anfitrión: %s  •  Sala: %s  •  ¡Toca ACEPTAR para combatir!"
				) % [
					active_direct_challenge.get("host_name", "Friend"),
					active_direct_challenge.get("room_code", "")
				]
				friends_feedback_lbl.text = GameData.tr_text(
					"🔔 Challenge received from %s! Room: %s",
					"🔔 ¡Reto recibido de %s! Sala: %s"
				) % [
					active_direct_challenge.get("host_name", "Friend"),
					active_direct_challenge.get("room_code", "")
				]
			else:
				challenge_banner.visible = false
				active_direct_challenge.clear()
				friends_feedback_lbl.text = GameData.tr_text(
					"💡 Tip: Click '⚔️ Challenge' on any friend to start an instant online battle!",
					"💡 Consejo: Toca '⚔️' en cualquier amigo para iniciar un combate online al instante."
				)
		else:
			friends_feedback_lbl.text = GameData.tr_text(
				"⚠️ Could not connect to Google Cloud to refresh live rooms.",
				"⚠️ No se pudo conectar con Google Cloud para actualizar salas activas."
			)
			
		_update_friends_ui()
	)
	
	# Consultar si otros entrenadores te han agregado como amigo
	CloudSync.fetch_incoming_friend_additions(func(success: bool, incoming: Array, _msg: String):
		if success:
			_process_incoming_friend_notifications(incoming)
			_update_friends_ui()
	)

func _process_incoming_friend_notifications(incoming: Array) -> void:
	pending_incoming_friends.clear()
	for inc in incoming:
		var k = str(inc.get("email", inc.get("id", inc.get("alias", "")))).to_lower()
		var is_already = GameData.is_friend(inc.get("email", "")) or GameData.is_friend(inc.get("id", "")) or GameData.is_friend(inc.get("alias", ""))
		if not dismissed_friend_notices.has(k) and not is_already:
			pending_incoming_friends.append(inc)
	_update_friend_notice_banner()

func _update_friend_notice_banner() -> void:
	if not friend_notice_banner:
		return
	if pending_incoming_friends.is_empty():
		friend_notice_banner.visible = false
		return
	
	var cur = pending_incoming_friends[0]
	var c_alias = str(cur.get("alias", "Trainer"))
	friend_notice_banner.visible = true
	friend_notice_title.text = "💛 " + GameData.tr_text("FRIEND NOTIFICATION", "NOTIFICACIÓN DE AMISTAD")
	friend_notice_desc.text = GameData.tr_text("¡%s added you as a friend!", "¡%s te agregó como amigo!") % c_alias
	btn_add_back_notice.text = "➕ " + GameData.tr_text("Add Back", "Agregar de vuelta")

func _on_add_back_notice_pressed() -> void:
	if pending_incoming_friends.is_empty():
		if friend_notice_banner:
			friend_notice_banner.visible = false
		return
	var cur = pending_incoming_friends.pop_front()
	var alias = str(cur.get("alias", "Trainer"))
	var email = str(cur.get("email", ""))
	var p_id = str(cur.get("id", ""))
	var act_val = str(cur.get("last_activity_at", ""))
	
	GameData.add_friend(alias, email, p_id, act_val)
	friends_feedback_lbl.text = "✨ " + (GameData.tr_text("'%s' added back to your friends list!", "¡Agregaste a '%s' de vuelta a tus amigos!") % alias)
	_update_friends_ui()
	_update_friend_notice_banner()
	_refresh_notifications_from_local_state(false)
	if friends_active_tab == "SEARCH":
		_populate_search_results_ui()

func _on_dismiss_friend_notice_pressed() -> void:
	if pending_incoming_friends.is_empty():
		if friend_notice_banner:
			friend_notice_banner.visible = false
		return
	var cur = pending_incoming_friends.pop_front()
	var k = str(cur.get("email", cur.get("id", cur.get("alias", "")))).to_lower()
	dismissed_friend_notices[k] = true
	_update_friend_notice_banner()
	_refresh_notifications_from_local_state(false)

func _remove_pending_incoming_friend(email: String, p_id: String, alias: String) -> void:
	var rem_idx = -1
	for i in range(pending_incoming_friends.size()):
		var p = pending_incoming_friends[i]
		if (not email.is_empty() and p.get("email", "") == email) or (not p_id.is_empty() and p.get("id", "") == p_id) or (p.get("alias", "") == alias):
			rem_idx = i
			break
	if rem_idx != -1:
		pending_incoming_friends.remove_at(rem_idx)
		_update_friend_notice_banner()

func _update_friends_ui() -> void:
	var friends = GameData.player_friends
	friends_count_badge.text = "Friends: %d" % friends.size()
	btn_tab_my_friends.text = "👥 My Friends (%d)" % friends.size()
	
	for child in friends_list_vbox.get_children():
		child.queue_free()
		
	if friends.is_empty():
		var empty_panel = PanelContainer.new()
		var ep_sb = StyleBoxFlat.new()
		ep_sb.bg_color = Color(0.08, 0.11, 0.16, 0.9)
		ep_sb.set_border_width_all(1)
		ep_sb.border_color = Color(0.2, 0.3, 0.45)
		ep_sb.set_corner_radius_all(10)
		empty_panel.add_theme_stylebox_override("panel", ep_sb)
		
		var ep_margin = MarginContainer.new()
		ep_margin.add_theme_constant_override("margin_left", 20)
		ep_margin.add_theme_constant_override("margin_top", 24)
		ep_margin.add_theme_constant_override("margin_right", 20)
		ep_margin.add_theme_constant_override("margin_bottom", 24)
		empty_panel.add_child(ep_margin)
		
		var ep_vbox = VBoxContainer.new()
		ep_vbox.add_theme_constant_override("separation", 8)
		ep_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		ep_margin.add_child(ep_vbox)
		
		var ep_icon = Label.new()
		ep_icon.text = "👥"
		ep_icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ep_icon.add_theme_font_size_override("font_size", 28)
		ep_vbox.add_child(ep_icon)
		
		var ep_title = Label.new()
		ep_title.text = "No Friends Added Yet"
		ep_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ep_title.add_theme_font_size_override("font_size", 15)
		ep_title.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
		ep_vbox.add_child(ep_title)
		
		var ep_desc = Label.new()
		ep_desc.text = "Search for other players above by their Google Email or Trainer Alias and add them to challenge them to battles easily!"
		ep_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ep_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ep_desc.add_theme_font_size_override("font_size", 12)
		ep_desc.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
		ep_vbox.add_child(ep_desc)
		
		friends_list_vbox.add_child(empty_panel)
		return
		
	for f in friends:
		var card = _create_friend_card(f)
		friends_list_vbox.add_child(card)

func _create_friend_card(f_data: Dictionary) -> Control:
	var card = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.12, 0.18, 0.95)
	sb.set_border_width_all(1)
	sb.border_color = Color(0.2, 0.4, 0.6)
	sb.set_corner_radius_all(8)
	card.add_theme_stylebox_override("panel", sb)
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 6)
	card.add_child(margin)
	
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 6)
	margin.add_child(hbox)
	
	var f_av_id = str(f_data.get("avatar", "")).strip_edges().to_lower()
	if not f_av_id.is_empty():
		var av_tex = GameData.get_avatar_texture(f_av_id)
		var av_rect = TextureRect.new()
		av_rect.custom_minimum_size = Vector2(28, 28)
		av_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		av_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		av_rect.texture = av_tex
		hbox.add_child(av_rect)
	else:
		var avatar_lbl = Label.new()
		avatar_lbl.text = "👤"
		avatar_lbl.add_theme_font_size_override("font_size", 18)
		avatar_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hbox.add_child(avatar_lbl)
	
	var info_vbox = VBoxContainer.new()
	info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vbox.add_theme_constant_override("separation", 1)
	hbox.add_child(info_vbox)
	
	var alias = str(f_data.get("alias", "Trainer"))
	var email = str(f_data.get("email", ""))
	var act_val = f_data.get("last_activity_at", f_data.get("updated_at", ""))
	
	var name_lbl = Label.new()
	name_lbl.text = alias
	name_lbl.add_theme_font_size_override("font_size", 13)
	name_lbl.add_theme_color_override("font_color", Color(1, 0.88, 0.35))
	name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	info_vbox.add_child(name_lbl)
	
	# ¿Tiene este amigo una sala esperando? (buscar por email o fallback por alias)
	var f_email_clean = email.strip_edges().to_lower()
	var f_alias_key = "alias:" + alias.strip_edges().to_lower()
	var active_room = {}
	if not f_email_clean.is_empty() and active_friend_rooms_map.has(f_email_clean):
		active_room = active_friend_rooms_map[f_email_clean]
	elif active_friend_rooms_map.has(f_alias_key):
		active_room = active_friend_rooms_map[f_alias_key]
	var has_room = not active_room.is_empty()
	var is_active = (has_room or GameData.is_trainer_active(act_val))
	
	var rel_act = GameData.format_relative_activity_time(act_val)
	var sub_lbl = Label.new()
	var sub_text = ""
	if has_room:
		sub_text = "🟢 " + (GameData.tr_text("In Battle Room: %s", "En Sala de Combate: %s") % str(active_room.get("room_code", "")))
	elif is_active:
		sub_text = "🟢 " + GameData.tr_text("Online now", "En línea ahora")
	elif not rel_act.is_empty() and rel_act != "Desconocido" and rel_act != "Unknown":
		sub_text = "🕒 " + rel_act
	else:
		sub_text = "🕒 " + GameData.tr_text("No recent activity", "Sin actividad reciente")
	sub_lbl.text = sub_text
	sub_lbl.add_theme_font_size_override("font_size", 10)
	sub_lbl.add_theme_color_override("font_color", Color(0.3, 1.0, 0.45) if (has_room or is_active) else Color(0.5, 0.75, 0.95))
	sub_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	info_vbox.add_child(sub_lbl)
	
	var status_btn = _create_activity_status_button(is_active)
	status_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(status_btn)
	
	# Botón Ver Perfil (icono compacto con tooltip)
	var profile_btn = Button.new()
	profile_btn.text = "👁️"
	profile_btn.tooltip_text = "View Trainer Profile"
	profile_btn.custom_minimum_size = Vector2(34, 30)
	profile_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	profile_btn.add_theme_font_size_override("font_size", 13)
	_apply_retro_button_style(profile_btn, Color(0.2, 0.6, 0.8), Color(0.3, 0.8, 1.0))
	profile_btn.pressed.connect(func():
		_open_friend_profile_modal(f_data)
	)
	hbox.add_child(profile_btn)
	
	if has_room:
		# Botón para unirse a la sala activa de este amigo (icono rayo con tooltip)
		var join_btn = Button.new()
		join_btn.text = "⚡"
		join_btn.tooltip_text = "Join Room %s" % active_room.get("room_code", "")
		join_btn.custom_minimum_size = Vector2(34, 30)
		join_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		join_btn.add_theme_font_size_override("font_size", 13)
		_apply_retro_button_style(join_btn, Color(0.15, 0.55, 0.3), Color(0.3, 1.0, 0.45))
		join_btn.add_theme_color_override("font_color", Color(0.3, 1.0, 0.45))
		join_btn.pressed.connect(func():
			_join_friend_room(str(active_room.get("room_code", "")))
		)
		hbox.add_child(join_btn)
	else:
		# Botón Desafiar / Crear sala invitando a este amigo (icono espadas con tooltip)
		var challenge_btn = Button.new()
		challenge_btn.text = "⚔️"
		challenge_btn.tooltip_text = "Challenge to Battle"
		challenge_btn.custom_minimum_size = Vector2(34, 30)
		challenge_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		challenge_btn.add_theme_font_size_override("font_size", 13)
		_apply_retro_button_style(challenge_btn, Color(0.65, 0.45, 0.1), Color(1.0, 0.8, 0.25))
		challenge_btn.add_theme_color_override("font_color", Color(1.0, 0.8, 0.25))
		challenge_btn.pressed.connect(func():
			_challenge_friend(f_data)
		)
		hbox.add_child(challenge_btn)
		
	# Botón Eliminar amigo (icono papelera con tooltip)
	var remove_btn = Button.new()
	remove_btn.text = "🗑️"
	remove_btn.tooltip_text = "Remove from Friends"
	remove_btn.custom_minimum_size = Vector2(32, 30)
	remove_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	remove_btn.add_theme_font_size_override("font_size", 12)
	_apply_retro_button_style(remove_btn, Color(0.5, 0.2, 0.2), Color(0.9, 0.3, 0.3))
	remove_btn.pressed.connect(func():
		var rem_id = email if not email.is_empty() else alias
		GameData.remove_friend(rem_id)
		_update_friends_ui()
	)
	hbox.add_child(remove_btn)
	
	return card

func _on_search_friend_pressed() -> void:
	var query = friend_search_input.text.strip_edges()
	friends_feedback_lbl.text = "⏳ Searching trainers in Google Cloud (Firebase)..."
	btn_search_friend.disabled = true
	
	CloudSync.search_trainers(query, func(success: bool, results: Array, msg: String):
		btn_search_friend.disabled = false
		if success:
			last_search_results = results
			btn_tab_search_results.text = "🔍 Results (%d)" % results.size()
			_show_search_results_tab()
			if results.is_empty():
				if query.is_empty():
					friends_feedback_lbl.text = "⚠️ No other trainers registered in Google Cloud yet."
				else:
					friends_feedback_lbl.text = "⚠️ No trainers found matching '%s'." % query
			else:
				if query.is_empty():
					friends_feedback_lbl.text = "✅ Showing all registered trainers (%d total)" % results.size()
				else:
					friends_feedback_lbl.text = "✅ Found %d trainer(s)!" % results.size()
		else:
			friends_feedback_lbl.text = "❌ Search error: %s" % msg
	)

func _on_clear_search_pressed() -> void:
	friend_search_input.text = ""
	last_search_results.clear()
	btn_tab_search_results.text = "🔍 Search Results"
	_show_my_friends_tab()

func _populate_search_results_ui() -> void:
	for child in search_results_vbox.get_children():
		child.queue_free()
		
	if last_search_results.is_empty():
		var empty_lbl = Label.new()
		empty_lbl.text = "No search results to display.\nType a trainer's Google Email or Alias above and click 'Search'!"
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_lbl.add_theme_font_size_override("font_size", 13)
		empty_lbl.add_theme_color_override("font_color", Color(0.6, 0.7, 0.8))
		search_results_vbox.add_child(empty_lbl)
		return
		
	for res in last_search_results:
		var card = _create_search_result_card(res)
		search_results_vbox.add_child(card)

func _create_search_result_card(res_data: Dictionary) -> Control:
	var card = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.13, 0.2, 0.95)
	sb.set_border_width_all(1)
	sb.border_color = Color(0.25, 0.45, 0.65)
	sb.set_corner_radius_all(8)
	card.add_theme_stylebox_override("panel", sb)
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 6)
	card.add_child(margin)
	
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 6)
	margin.add_child(hbox)
	
	var avatar_lbl = Label.new()
	avatar_lbl.text = "🎮"
	avatar_lbl.add_theme_font_size_override("font_size", 18)
	avatar_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hbox.add_child(avatar_lbl)
	
	var info_vbox = VBoxContainer.new()
	info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vbox.add_theme_constant_override("separation", 1)
	hbox.add_child(info_vbox)
	
	var alias = str(res_data.get("alias", "Trainer"))
	var email = str(res_data.get("email", ""))
	var p_id = str(res_data.get("id", ""))
	var act_val = res_data.get("last_activity_at", "")
	var is_self = bool(res_data.get("is_self", false))
	var has_added_you = bool(res_data.get("has_added_you", false))
	var is_already = GameData.is_friend(email) or GameData.is_friend(p_id) or GameData.is_friend(alias)
	var is_active = is_self or GameData.is_trainer_active(act_val)
	
	var name_row = HBoxContainer.new()
	name_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_row.add_theme_constant_override("separation", 6)
	info_vbox.add_child(name_row)
	
	var name_lbl = Label.new()
	if is_self:
		name_lbl.text = "%s 👤(You)" % alias
		name_lbl.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	else:
		name_lbl.text = alias
		name_lbl.add_theme_color_override("font_color", Color(0.4, 0.9, 1))
	name_lbl.add_theme_font_size_override("font_size", 13)
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_row.add_child(name_lbl)
	
	if not is_self:
		if has_added_you and not is_already:
			var added_badge = Label.new()
			added_badge.text = "💛 " + GameData.tr_text("Added You", "Te agregó")
			added_badge.add_theme_font_size_override("font_size", 10)
			added_badge.add_theme_color_override("font_color", Color(1, 0.85, 0.2))
			name_row.add_child(added_badge)
		elif has_added_you and is_already:
			var mutual_badge = Label.new()
			mutual_badge.text = "🤝 " + GameData.tr_text("Mutual", "Mutuo")
			mutual_badge.add_theme_font_size_override("font_size", 10)
			mutual_badge.add_theme_color_override("font_color", Color(0.4, 0.9, 0.6))
			name_row.add_child(mutual_badge)
	
	var rel_act = GameData.format_relative_activity_time(act_val)
	var sub_lbl = Label.new()
	var sub_text = ""
	if is_active:
		sub_text = "🟢 " + GameData.tr_text("Online now", "En línea ahora")
	elif not rel_act.is_empty() and rel_act != "Desconocido" and rel_act != "Unknown":
		sub_text = "🕒 " + rel_act
	else:
		sub_text = "🕒 " + GameData.tr_text("No recent activity", "Sin actividad reciente")
	sub_lbl.text = sub_text
	sub_lbl.add_theme_font_size_override("font_size", 10)
	sub_lbl.add_theme_color_override("font_color", Color(0.3, 1.0, 0.45) if is_active else Color(0.6, 0.7, 0.8))
	sub_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	info_vbox.add_child(sub_lbl)
	
	var status_btn = _create_activity_status_button(is_active)
	status_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(status_btn)
	
	if not is_self:
		var profile_btn = Button.new()
		profile_btn.text = "👁️"
		profile_btn.tooltip_text = "View Trainer Profile"
		profile_btn.custom_minimum_size = Vector2(34, 30)
		profile_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		profile_btn.add_theme_font_size_override("font_size", 13)
		_apply_retro_button_style(profile_btn, Color(0.2, 0.6, 0.8), Color(0.3, 0.8, 1.0))
		profile_btn.pressed.connect(func():
			_open_friend_profile_modal(res_data)
		)
		hbox.add_child(profile_btn)
		
	var add_btn = Button.new()
	add_btn.custom_minimum_size = Vector2(34, 30)
	add_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	add_btn.add_theme_font_size_override("font_size", 14)
	
	if is_self:
		add_btn.text = "👤"
		add_btn.tooltip_text = GameData.tr_text("Your Profile", "Tu Perfil")
		add_btn.disabled = true
		add_btn.add_theme_color_override("font_color", Color(0.65, 0.75, 0.85))
		_apply_retro_button_style(add_btn, Color(0.25, 0.3, 0.38), Color(0.4, 0.45, 0.55))
	elif is_already:
		add_btn.text = "✓"
		add_btn.tooltip_text = GameData.tr_text("Already Friends", "Ya son Amigos")
		add_btn.disabled = true
		add_btn.add_theme_color_override("font_color", Color(0.4, 0.9, 0.5))
		_apply_retro_button_style(add_btn, Color(0.15, 0.45, 0.25), Color(0.3, 0.8, 0.4))
	else:
		add_btn.text = "➕"
		if has_added_you:
			add_btn.tooltip_text = GameData.tr_text("Add Back", "Agregar de vuelta")
			add_btn.add_theme_color_override("font_color", Color(1, 0.9, 0.2))
			_apply_retro_button_style(add_btn, Color(0.45, 0.35, 0.1), Color(1, 0.85, 0.25))
		else:
			add_btn.tooltip_text = GameData.tr_text("Add Friend", "Agregar Amigo")
			add_btn.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
			_apply_retro_button_style(add_btn, Color(0.2, 0.5, 0.7), Color(0.4, 0.8, 1.0))
		add_btn.pressed.connect(func():
			GameData.add_friend(alias, email, p_id, act_val)
			add_btn.text = "✓"
			add_btn.tooltip_text = GameData.tr_text("Friends", "Amigos")
			add_btn.disabled = true
			add_btn.add_theme_color_override("font_color", Color(0.4, 0.9, 0.5))
			_apply_retro_button_style(add_btn, Color(0.15, 0.45, 0.25), Color(0.3, 0.8, 0.4))
			if has_added_you:
				friends_feedback_lbl.text = "✨ " + (GameData.tr_text("'%s' added back to your friends list!", "¡Agregaste a '%s' de vuelta a tus amigos!") % alias)
				_remove_pending_incoming_friend(email, p_id, alias)
			else:
				friends_feedback_lbl.text = "✨ " + (GameData.tr_text("'%s' added to your friends list!", "¡'%s' añadido a tu lista de amigos!") % alias)
			_update_friends_ui()
		)
	hbox.add_child(add_btn)
	
	return card

func _challenge_friend(f_data: Dictionary) -> void:
	# Asegurar que el jugador tenga al menos 1 Pokémon seleccionado
	if selected_player_ids.is_empty():
		for id in GameData.player_unlocked_ids:
			if selected_player_ids.size() < 3:
				selected_player_ids.append(id)
				
	team_select_mode = "ONLINE"
	friends_modal.visible = false
	online_lobby_modal.visible = true
	
	_is_online_match_launching = false
	btn_tab_create_room.button_pressed = true
	btn_tab_join_room.button_pressed = false
	_style_toggle_btn(btn_tab_create_room, true, Color("#4CAF50"))
	_style_toggle_btn(btn_tab_join_room, false, Color("#2196F3"))
	host_panel.visible = true
	join_panel.visible = false
	
	room_code_lbl.text = "...."
	host_status_lbl.text = "⚔️ Challenging %s...\nCreating room in Google Cloud..." % f_data.get("alias", "Friend")
	
	if host_rival_info_lbl:
		host_rival_info_lbl.text = "👤 Rival: %s (Direct Challenge)" % f_data.get("alias", "Friend")
	if host_rival_ready_badge:
		host_rival_ready_badge.text = "🔴 Rival: Waiting to join..."
		host_rival_ready_badge.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45))
	if btn_host_start_battle:
		btn_host_start_battle.disabled = true
		btn_host_start_battle.text = "⚔️ Waiting for rival to be READY..."
		_apply_retro_button_style(btn_host_start_battle, Color(0.3, 0.4, 0.5), Color(0.3, 0.4, 0.5))
		
	_update_lobby_teams_ui()
	
	OnlineManager.create_room(GameData.profile_name, selected_player_ids, func(success: bool, code: String):
		if success:
			room_code_lbl.text = code
			host_status_lbl.text = "⚔️ Challenged %s!\nRoom Code: %s\nWaiting for %s to join..." % [
				f_data.get("alias", "Friend"),
				code,
				f_data.get("alias", "Friend")
			]
			print("[Friends] Room %s created targeting friend %s" % [code, f_data.get("alias")])
		else:
			room_code_lbl.text = "ERR"
			host_status_lbl.text = "❌ Error creating online room."
	, f_data)

func _join_friend_room(r_code: String) -> void:
	if r_code.is_empty():
		return
	if selected_player_ids.is_empty():
		for id in GameData.player_unlocked_ids:
			if selected_player_ids.size() < 3:
				selected_player_ids.append(id)
				
	team_select_mode = "ONLINE"
	friends_modal.visible = false
	online_lobby_modal.visible = true
	_show_online_join_tab()
	join_code_input.text = r_code
	_on_confirm_join_pressed()

func _on_accept_direct_challenge_pressed() -> void:
	var r_code = str(active_direct_challenge.get("room_code", ""))
	if r_code.is_empty():
		return
	challenge_banner.visible = false
	_join_friend_room(r_code)

func _on_decline_direct_challenge_pressed() -> void:
	challenge_banner.visible = false
	active_direct_challenge.clear()
	friends_feedback_lbl.text = "Challenge dismissed."

# ==============================================================================
# --- ONLINE BATTLE HUB (FREE BATTLE & ONLINE TOURNEY 8-PLAYER BRACKET) ---
# ==============================================================================

func _setup_online_mode_hub_modal() -> void:
	if online_mode_hub_modal != null:
		return
	online_mode_hub_modal = Control.new()
	online_mode_hub_modal.name = "OnlineModeHubModal"
	online_mode_hub_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	online_mode_hub_modal.visible = false
	online_mode_hub_modal.z_index = 48
	add_child(online_mode_hub_modal)

	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.03, 0.05, 0.09, 0.88)
	online_mode_hub_modal.add_child(bg)

	var outer_margin = MarginContainer.new()
	outer_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	outer_margin.add_theme_constant_override("margin_left", 16)
	outer_margin.add_theme_constant_override("margin_right", 16)
	outer_margin.add_theme_constant_override("margin_top", 24)
	outer_margin.add_theme_constant_override("margin_bottom", 24)
	online_mode_hub_modal.add_child(outer_margin)

	var v_center = VBoxContainer.new()
	v_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v_center.alignment = BoxContainer.ALIGNMENT_CENTER
	outer_margin.add_child(v_center)

	var card = PanelContainer.new()
	card.name = "OnlineHubCard"
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	GameData.apply_gba_frame(card, "", 14, 14, 0.97)
	v_center.add_child(card)

	var vbox = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 10)
	card.add_child(vbox)

	# Header
	var hdr = HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	vbox.add_child(hdr)

	var title = Label.new()
	title.name = "HubTitle"
	title.text = "🌐 ONLINE BATTLE"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", Color("#38BDF8"))
	hdr.add_child(title)

	online_hub_shiny_lbl = Label.new()
	online_hub_shiny_lbl.add_theme_font_size_override("font_size", 11)
	online_hub_shiny_lbl.add_theme_color_override("font_color", Color("#FFD54F"))
	hdr.add_child(online_hub_shiny_lbl)

	var btn_x = Button.new()
	btn_x.text = "✕"
	btn_x.custom_minimum_size = Vector2(32, 32)
	btn_x.focus_mode = Control.FOCUS_NONE
	_apply_retro_button_style(btn_x, Color(0.45, 0.16, 0.20), Color(0.85, 0.35, 0.40), false)
	btn_x.pressed.connect(func(): online_mode_hub_modal.visible = false)
	hdr.add_child(btn_x)

	var cards_scroll = ScrollContainer.new()
	cards_scroll.name = "ModeCardsScroll"
	cards_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards_scroll.custom_minimum_size = Vector2(0, 420)
	cards_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(cards_scroll)

	var cards_col = VBoxContainer.new()
	cards_col.name = "ModeCardsRow"
	cards_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_col.add_theme_constant_override("separation", 10)
	cards_scroll.add_child(cards_col)

	# Card 1: FREE BATTLE
	var free_card = _build_online_hub_mode_card(
		"res://assets/ui/campaign/preview_stadium.jpg",
		Color("#38BDF8"),
		"FreeBattleCard",
		func():
			online_mode_hub_modal.visible = false
			GameData.is_online_tourney_mode = false
			GameData.is_online_coop_mode = false
			_open_online_lobby()
	)
	cards_col.add_child(free_card)

	# Card 2: ONLINE TOURNEY
	var tourney_card = _build_online_hub_mode_card(
		"res://assets/ui/campaign/preview_league.jpg",
		Color("#FBBF24"),
		"OnlineTourneyCard",
		func():
			online_mode_hub_modal.visible = false
			GameData.is_online_coop_mode = false
			if OnlineManager.is_in_tourney and not OnlineManager.tourney_code.is_empty():
				_open_online_tourney_modal()
			else:
				_open_team_select_for_online_tourney()
	)
	cards_col.add_child(tourney_card)

	# Card 3: CO-OP 2v2 CAMPAIGNS
	var coop_card = _build_online_hub_mode_card(
		"res://assets/ui/campaign/preview_adventure.jpg",
		Color("#4ADE80"),
		"CoopCampaignCard",
		func():
			online_mode_hub_modal.visible = false
			GameData.is_online_tourney_mode = false
			if OnlineManager.is_in_coop and not OnlineManager.coop_code.is_empty():
				_open_online_coop_modal()
			elif GameData.coop_my_team_state.size() == 3:
				_open_online_coop_modal()
			else:
				_open_team_select_for_online_coop()
	)
	cards_col.add_child(coop_card)

	# Bottom Row: Friends + Back
	var bot_row = HBoxContainer.new()
	bot_row.add_theme_constant_override("separation", 10)
	vbox.add_child(bot_row)

	var btn_fr = Button.new()
	btn_fr.name = "BtnHubFriends"
	btn_fr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_fr.custom_minimum_size = Vector2(0, 38)
	btn_fr.add_theme_font_size_override("font_size", 12)
	_apply_retro_button_style(btn_fr, Color(0.14, 0.36, 0.56), Color(0.30, 0.68, 0.95), false)
	btn_fr.pressed.connect(func():
		online_mode_hub_modal.visible = false
		_open_friends_modal()
	)
	bot_row.add_child(btn_fr)

	var btn_back = Button.new()
	btn_back.name = "BtnHubBack"
	btn_back.custom_minimum_size = Vector2(120, 38)
	btn_back.add_theme_font_size_override("font_size", 12)
	_apply_retro_button_style(btn_back, Color(0.22, 0.28, 0.36), Color(0.45, 0.55, 0.68), false)
	btn_back.pressed.connect(func(): online_mode_hub_modal.visible = false)
	bot_row.add_child(btn_back)

func _build_online_hub_mode_card(img_path: String, accent: Color, node_name: String, on_click: Callable) -> PanelContainer:
	var pc = PanelContainer.new()
	pc.name = node_name
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.13, 0.20, 0.96)
	sb.border_color = accent
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	pc.add_theme_stylebox_override("panel", sb)

	var vb = VBoxContainer.new()
	vb.name = "VBox"
	vb.add_theme_constant_override("separation", 8)
	pc.add_child(vb)

	var banner = PanelContainer.new()
	banner.custom_minimum_size = Vector2(0, 86)
	var b_sb = StyleBoxFlat.new()
	b_sb.bg_color = Color(0.04, 0.06, 0.10, 1.0)
	b_sb.border_color = Color(accent.r, accent.g, accent.b, 0.65)
	b_sb.set_border_width_all(1)
	b_sb.set_corner_radius_all(8)
	banner.add_theme_stylebox_override("panel", b_sb)
	banner.clip_contents = true
	var trect = TextureRect.new()
	trect.set_anchors_preset(Control.PRESET_FULL_RECT)
	trect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	trect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists(img_path):
		trect.texture = load(img_path)
	banner.add_child(trect)
	vb.add_child(banner)

	var t_lbl = Label.new()
	t_lbl.name = "CardTitle"
	t_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t_lbl.add_theme_font_size_override("font_size", 15)
	t_lbl.add_theme_color_override("font_color", accent)
	vb.add_child(t_lbl)

	var s_lbl = Label.new()
	s_lbl.name = "CardSub"
	s_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	s_lbl.custom_minimum_size = Vector2(0, 38)
	s_lbl.add_theme_font_size_override("font_size", 11)
	s_lbl.add_theme_color_override("font_color", Color("#CBD5E1"))
	vb.add_child(s_lbl)

	var btn = Button.new()
	btn.name = "CardBtn"
	btn.custom_minimum_size = Vector2(0, 42)
	btn.add_theme_font_size_override("font_size", 13)
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_retro_button_style(btn, Color(accent.r * 0.45, accent.g * 0.45, accent.b * 0.45), accent, false)
	btn.pressed.connect(on_click)
	vb.add_child(btn)
	return pc

func _open_online_mode_hub() -> void:
	if not GameData.tutorial_completed and GameData.tutorial_step == 1:
		_start_tutorial_flow_or_settings()
		return
	if online_mode_hub_modal == null:
		_setup_online_mode_hub_modal()
	if online_hub_shiny_lbl:
		online_hub_shiny_lbl.text = "✨ %s: %d" % [GameData.tr_text("Shiny Tokens", "Tokens Shiny"), GameData.player_shiny_tokens]

	var free_card = online_mode_hub_modal.find_child("FreeBattleCard", true, false)
	if free_card:
		(free_card.find_child("CardTitle", true, false) as Label).text = "⚔️ FREE BATTLE"
		(free_card.find_child("CardSub", true, false) as Label).text = GameData.tr_text(
			"Classic 1v1 online battle by room code or direct friend invite.",
			"Combate online 1v1 clásico por código de sala o reto directo a amigos."
		)
		(free_card.find_child("CardBtn", true, false) as Button).text = GameData.tr_text("⚔️ ENTER FREE BATTLE", "⚔️ ENTRAR A FREE BATTLE")

	var trn_card = online_mode_hub_modal.find_child("OnlineTourneyCard", true, false)
	if trn_card:
		(trn_card.find_child("CardTitle", true, false) as Label).text = "🏆 ONLINE TOURNEY"
		(trn_card.find_child("CardSub", true, false) as Label).text = GameData.tr_text(
			"8-player bracket (auto-bots), evolve in camp, up to 25💎 + ✨ Shiny Token!",
			"Torneo de 8 jugadores (bots auto), evoluciona en campamento, ¡hasta 25💎 + ✨ Token Shiny!"
		)
		var in_active = (OnlineManager.is_in_tourney and not OnlineManager.tourney_code.is_empty())
		(trn_card.find_child("CardBtn", true, false) as Button).text = (
			GameData.tr_text("🏆 RESUME TOURNEY (%s)", "🏆 VOLVER AL TORNEO (%s)") % OnlineManager.tourney_code
			if in_active else GameData.tr_text("🏆 ENTER ONLINE TOURNEY", "🏆 ENTRAR A ONLINE TOURNEY")
		)

	var coop_card = online_mode_hub_modal.find_child("CoopCampaignCard", true, false)
	if coop_card:
		(coop_card.find_child("CardTitle", true, false) as Label).text = GameData.tr_text("🤝 CO-OP 2v2 CAMPAIGNS", "🤝 CAMPAÑAS CO-OP 2v2")
		(coop_card.find_child("CardSub", true, false) as Label).text = GameData.tr_text(
			"Team up with a friend vs AI! Team Rocket Raid (6 battles + Lv.10 Legendary Boss) or Duo League (9 Stadium battles with Gym Aces). Max 3 bag items.",
			"¡Haz equipo con un amigo vs IA! Asalto Team Rocket (6 combates + Jefe Legendario Nv.10) o Liga de Dúos (9 combates Stadium con Ases de Gym). Mochila máx. 3."
		)
		var in_coop = (OnlineManager.is_in_coop and not OnlineManager.coop_code.is_empty())
		(coop_card.find_child("CardBtn", true, false) as Button).text = (
			GameData.tr_text("🤝 RESUME CO-OP (%s)", "🤝 VOLVER AL CO-OP (%s)") % OnlineManager.coop_code
			if in_coop else GameData.tr_text("🤝 ENTER CO-OP 2v2", "🤝 ENTRAR A CO-OP 2v2")
		)

	var btn_fr = online_mode_hub_modal.find_child("BtnHubFriends", true, false) as Button
	if btn_fr:
		btn_fr.text = GameData.tr_text("👥 Friends & Invites", "👥 Amigos e Invitaciones")
	var btn_bk = online_mode_hub_modal.find_child("BtnHubBack", true, false) as Button
	if btn_bk:
		btn_bk.text = GameData.tr_text("⬅ Back", "⬅ Volver")

	online_mode_hub_modal.visible = true

func _open_team_select_for_online_coop() -> void:
	team_select_mode = "ONLINE_COOP"
	current_team_tab = "PLAYER"
	selected_player_ids.clear()
	if not GameData.coop_my_team_state.is_empty():
		var cur_ids: Array[int] = []
		for p in GameData.coop_my_team_state:
			cur_ids.append(int(p.get("id", 0)))
		if bool(GameData.validate_coop_team(cur_ids)["ok"]):
			selected_player_ids.assign(cur_ids)
	btn_tab_player.button_pressed = true
	btn_tab_enemy.button_pressed = false
	btn_tab_enemy.visible = false
	btn_random_enemy.visible = false
	if qb_mode_row:
		qb_mode_row.visible = false
	update_team_sort_buttons_ui()
	build_team_select_cards_grid()
	update_team_select_ui()
	team_select_modal.visible = true

func _open_online_coop_modal() -> void:
	if online_coop_modal == null or not is_instance_valid(online_coop_modal):
		online_coop_modal = CoopCampUIScript.new()
		add_child(online_coop_modal)
		online_coop_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		online_coop_modal.request_team_edit.connect(func():
			online_coop_modal.visible = false
			_open_team_select_for_online_coop()
		)
		online_coop_modal.request_close.connect(func():
			_open_online_mode_hub()
		)
	online_coop_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	online_coop_modal.visible = true
	online_coop_modal.refresh_ui()

func _open_team_select_for_online_tourney() -> void:
	team_select_mode = "ONLINE_TOURNEY"
	current_team_tab = "PLAYER"
	selected_player_ids.clear()
	if not GameData.online_tourney_team_state.is_empty():
		var cur_ids = GameData.get_online_tourney_team_ids()
		if bool(GameData.validate_online_tourney_team(cur_ids)["valid"]):
			selected_player_ids.assign(cur_ids)
	btn_tab_player.button_pressed = true
	btn_tab_enemy.button_pressed = false
	btn_tab_enemy.visible = false
	btn_random_enemy.visible = false
	if qb_mode_row:
		qb_mode_row.visible = false
	update_team_sort_buttons_ui()
	build_team_select_cards_grid()
	update_team_select_ui()
	team_select_modal.visible = true

func _setup_online_tourney_modal() -> void:
	if online_tourney_modal != null:
		return
	online_tourney_modal = Control.new()
	online_tourney_modal.name = "OnlineTourneyModal"
	online_tourney_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	online_tourney_modal.visible = false
	online_tourney_modal.z_index = 52
	add_child(online_tourney_modal)

	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.03, 0.05, 0.09, 0.92)
	online_tourney_modal.add_child(bg)

	var margin = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	online_tourney_modal.add_child(margin)

	var card = PanelContainer.new()
	card.name = "OnlineTourneyCardFrame"
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	GameData.apply_gba_frame(card, "", 14, 12, 0.97)
	margin.add_child(card)

	var root_vb = VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 8)
	card.add_child(root_vb)

	# Header
	var hdr = HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	root_vb.add_child(hdr)

	var title_vb = VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.add_theme_constant_override("separation", 2)
	hdr.add_child(title_vb)

	tourney_title_lbl = Label.new()
	tourney_title_lbl.text = "🏆 ONLINE TOURNEY"
	tourney_title_lbl.add_theme_font_size_override("font_size", 17)
	tourney_title_lbl.add_theme_color_override("font_color", Color("#FBBF24"))
	title_vb.add_child(tourney_title_lbl)

	tourney_sub_lbl = Label.new()
	tourney_sub_lbl.text = ""
	tourney_sub_lbl.add_theme_font_size_override("font_size", 11)
	tourney_sub_lbl.add_theme_color_override("font_color", Color("#94A3B8"))
	tourney_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_vb.add_child(tourney_sub_lbl)

	var btn_close = Button.new()
	btn_close.text = "✕"
	btn_close.custom_minimum_size = Vector2(32, 32)
	btn_close.focus_mode = Control.FOCUS_NONE
	_apply_retro_button_style(btn_close, Color(0.45, 0.16, 0.20), Color(0.85, 0.35, 0.40), false)
	btn_close.pressed.connect(func():
		online_tourney_modal.visible = false
		if not OnlineManager.is_in_tourney:
			_open_online_mode_hub()
	)
	hdr.add_child(btn_close)

	tourney_status_lbl = Label.new()
	tourney_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tourney_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tourney_status_lbl.add_theme_font_size_override("font_size", 11)
	tourney_status_lbl.add_theme_color_override("font_color", Color("#7DD3FC"))
	root_vb.add_child(tourney_status_lbl)

	tourney_body_scroll = ScrollContainer.new()
	tourney_body_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tourney_body_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tourney_body_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vb.add_child(tourney_body_scroll)

	tourney_body_vbox = VBoxContainer.new()
	tourney_body_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tourney_body_vbox.add_theme_constant_override("separation", 10)
	tourney_body_scroll.add_child(tourney_body_vbox)

func _open_online_tourney_modal() -> void:
	if online_tourney_modal == null:
		_setup_online_tourney_modal()
	if OnlineManager.is_in_tourney:
		var st = str(OnlineManager.tourney_state.get("status", "TOURNEY_LOBBY"))
		if st == "TOURNEY_LOBBY":
			tourney_view_mode = "QUEUE"
		elif tourney_view_mode != "BRACKET":
			tourney_view_mode = "CAMP"
		OnlineManager.start_tourney_polling()
	else:
		tourney_view_mode = "ENTRY"
	online_tourney_modal.visible = true
	_refresh_online_tourney_ui()

func _open_online_tourney_camp_after_battle() -> void:
	tourney_pvp_connecting_match_idx = -1
	GameData.heal_online_tourney_team_full()
	if online_tourney_modal == null:
		_setup_online_tourney_modal()
	tourney_view_mode = "CAMP"
	online_tourney_modal.visible = true
	if OnlineManager.is_in_tourney:
		OnlineManager.start_tourney_polling()
		OnlineManager._on_tourney_poll_tick()
	_refresh_online_tourney_ui()

func _on_tourney_state_updated(state: Dictionary) -> void:
	var st = str(state.get("status", "TOURNEY_LOBBY"))
	if st == "TOURNEY_ACTIVE" and tourney_view_mode == "QUEUE":
		tourney_view_mode = "CAMP"
		GameData.heal_online_tourney_team_full()
	elif st == "TOURNEY_FINISHED" and tourney_view_mode == "QUEUE":
		tourney_view_mode = "CAMP"
	if online_tourney_modal and online_tourney_modal.visible:
		_refresh_online_tourney_ui()

func _on_tourney_error(msg: String) -> void:
	if tourney_status_lbl:
		tourney_status_lbl.text = "⚠️ " + msg
		tourney_status_lbl.add_theme_color_override("font_color", Color("#F87171"))
	if not OnlineManager.is_in_tourney and online_tourney_modal and online_tourney_modal.visible:
		tourney_view_mode = "ENTRY"
		_refresh_online_tourney_ui()

func _refresh_online_tourney_ui() -> void:
	if not tourney_body_vbox:
		return
	for c in tourney_body_vbox.get_children():
		c.queue_free()

	if tourney_view_mode == "ENTRY":
		_render_tourney_entry_view()
	elif tourney_view_mode == "QUEUE":
		_render_tourney_queue_view()
	elif tourney_view_mode == "BRACKET":
		_render_tourney_bracket_view()
	else:
		_render_tourney_camp_view()

func _render_tourney_entry_view() -> void:
	tourney_title_lbl.text = GameData.tr_text("🏆 ONLINE TOURNEY • REGISTRATION", "🏆 TORNEO ONLINE • REGISTRO")
	tourney_sub_lbl.text = GameData.tr_text(
		"Up to 8 players (auto-bots fill empty slots) • Prizes: 🥇25💎+✨Shiny Token | 🥈15💎 | 🥉8💎",
		"Hasta 8 jugadores (bots llenan cupos libres) • Premios: 🥇25💎+✨Token Shiny | 🥈15💎 | 🥉8💎"
	)

	# Validated Team Preview Strip
	var team_panel = PanelContainer.new()
	var t_sb = StyleBoxFlat.new()
	t_sb.bg_color = Color(0.08, 0.13, 0.20, 0.96)
	t_sb.border_color = Color("#4ADE80")
	t_sb.set_border_width_all(2)
	t_sb.set_corner_radius_all(8)
	t_sb.content_margin_left = 10
	t_sb.content_margin_right = 10
	t_sb.content_margin_top = 8
	t_sb.content_margin_bottom = 8
	team_panel.add_theme_stylebox_override("panel", t_sb)
	tourney_body_vbox.add_child(team_panel)

	var t_vb = VBoxContainer.new()
	t_vb.add_theme_constant_override("separation", 6)
	team_panel.add_child(t_vb)

	var badges_hb = HBoxContainer.new()
	badges_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	badges_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	badges_hb.add_theme_constant_override("separation", 6)
	_render_pokemon_team_badges(badges_hb, GameData.get_online_tourney_team_ids())
	t_vb.add_child(badges_hb)

	var btn_edit = Button.new()
	btn_edit.text = GameData.tr_text("✏️ Change Team", "✏️ Cambiar Equipo")
	btn_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_edit.custom_minimum_size = Vector2(0, 32)
	btn_edit.add_theme_font_size_override("font_size", 11)
	_apply_retro_button_style(btn_edit, Color(0.20, 0.35, 0.55), Color(0.38, 0.68, 0.95), false)
	btn_edit.pressed.connect(func():
		online_tourney_modal.visible = false
		_open_team_select_for_online_tourney()
	)
	t_vb.add_child(btn_edit)

	# Action Row: Create Tourney + Join by Code
	var act_hb = HBoxContainer.new()
	act_hb.add_theme_constant_override("separation", 10)
	tourney_body_vbox.add_child(act_hb)

	var btn_create = Button.new()
	btn_create.text = GameData.tr_text("➕ CREATE TOURNEY ROOM", "➕ CREAR SALA DE TORNEO")
	btn_create.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_create.custom_minimum_size = Vector2(0, 44)
	btn_create.add_theme_font_size_override("font_size", 13)
	_apply_retro_button_style(btn_create, Color(0.15, 0.52, 0.28), Color(0.30, 0.90, 0.50), false)
	btn_create.pressed.connect(func():
		var ids = GameData.get_online_tourney_team_ids()
		var val = GameData.validate_online_tourney_team(ids)
		if not bool(val["valid"]):
			tourney_status_lbl.text = "❌ " + str(val["errors"][0])
			return
		btn_create.disabled = true
		tourney_status_lbl.text = GameData.tr_text("⏳ Creating Online Tourney room...", "⏳ Creando sala de Torneo Online...")
		OnlineManager.create_tourney(GameData.profile_name, ids, func(ok: bool, info: String):
			btn_create.disabled = false
			if ok:
				tourney_status_lbl.text = GameData.tr_text("✅ Tourney created! Share code: %s", "✅ ¡Torneo creado! Comparte código: %s") % info
				tourney_view_mode = "QUEUE"
				_refresh_online_tourney_ui()
			else:
				tourney_status_lbl.text = "❌ " + info
		)
	)
	act_hb.add_child(btn_create)

	var join_box = HBoxContainer.new()
	join_box.add_theme_constant_override("separation", 6)
	tourney_body_vbox.add_child(join_box)

	tourney_join_code_input = LineEdit.new()
	tourney_join_code_input.placeholder_text = GameData.tr_text("Enter 4-char Tourney Code (e.g. K7M2)", "Ingresa código de 4 letras (ej. K7M2)")
	tourney_join_code_input.max_length = 6
	tourney_join_code_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tourney_join_code_input.custom_minimum_size = Vector2(0, 38)
	join_box.add_child(tourney_join_code_input)

	var btn_join = Button.new()
	btn_join.text = GameData.tr_text("🔑 JOIN CODE", "🔑 UNIRSE")
	btn_join.custom_minimum_size = Vector2(120, 38)
	btn_join.add_theme_font_size_override("font_size", 12)
	_apply_retro_button_style(btn_join, Color(0.18, 0.42, 0.72), Color(0.38, 0.78, 1.0), false)
	btn_join.pressed.connect(func():
		var rcode = tourney_join_code_input.text.strip_edges().to_upper()
		_join_online_tourney_by_code(rcode)
	)
	join_box.add_child(btn_join)

	# Open Live Tourneys Section
	var open_hdr = HBoxContainer.new()
	tourney_body_vbox.add_child(open_hdr)
	var open_lbl = Label.new()
	open_lbl.text = GameData.tr_text("📡 OPEN ONLINE TOURNEYS (LIVE QUEUES)", "📡 TORNEOS ONLINE ABIERTOS (COLAS EN VIVO)")
	open_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	open_lbl.add_theme_font_size_override("font_size", 12)
	open_lbl.add_theme_color_override("font_color", Color("#FBBF24"))
	open_hdr.add_child(open_lbl)

	var btn_ref = Button.new()
	btn_ref.text = GameData.tr_text("🔄 Refresh", "🔄 Actualizar")
	btn_ref.custom_minimum_size = Vector2(96, 28)
	btn_ref.add_theme_font_size_override("font_size", 10)
	_apply_retro_button_style(btn_ref, Color(0.20, 0.28, 0.38), Color(0.40, 0.55, 0.70), false)
	btn_ref.pressed.connect(_refresh_open_tourneys_list)
	open_hdr.add_child(btn_ref)

	tourney_open_list_box = VBoxContainer.new()
	tourney_open_list_box.add_theme_constant_override("separation", 6)
	tourney_body_vbox.add_child(tourney_open_list_box)
	_refresh_open_tourneys_list()

func _refresh_open_tourneys_list() -> void:
	if not tourney_open_list_box:
		return
	for c in tourney_open_list_box.get_children():
		c.queue_free()
	var loading = Label.new()
	loading.text = GameData.tr_text("⏳ Searching open tourneys...", "⏳ Buscando torneos abiertos...")
	loading.add_theme_font_size_override("font_size", 11)
	loading.add_theme_color_override("font_color", Color("#94A3B8"))
	tourney_open_list_box.add_child(loading)

	OnlineManager.fetch_open_tourneys(func(ok: bool, list: Array):
		if not is_instance_valid(tourney_open_list_box):
			return
		for c in tourney_open_list_box.get_children():
			c.queue_free()
		if not ok or list.is_empty():
			var empty_l = Label.new()
			empty_l.text = GameData.tr_text("No open tourneys right now. Create one and invite friends or play vs bots!", "No hay torneos abiertos ahora. ¡Crea uno e invita amigos o juega con bots!")
			empty_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			empty_l.add_theme_font_size_override("font_size", 11)
			empty_l.add_theme_color_override("font_color", Color("#94A3B8"))
			tourney_open_list_box.add_child(empty_l)
			return
		for trn in list:
			var row_p = PanelContainer.new()
			var r_sb = StyleBoxFlat.new()
			r_sb.bg_color = Color(0.08, 0.12, 0.19, 0.95)
			r_sb.border_color = Color(0.30, 0.50, 0.72, 0.8)
			r_sb.set_border_width_all(1)
			r_sb.set_corner_radius_all(6)
			r_sb.content_margin_left = 10
			r_sb.content_margin_right = 10
			r_sb.content_margin_top = 6
			r_sb.content_margin_bottom = 6
			row_p.add_theme_stylebox_override("panel", r_sb)

			var hb = HBoxContainer.new()
			hb.add_theme_constant_override("separation", 8)
			row_p.add_child(hb)

			var t_code = str(trn.get("tourney_code", ""))
			var h_name = str(trn.get("owner_name", "Host"))
			var p_cnt = (trn.get("players", []) as Array).size()
			var info_l = Label.new()
			info_l.text = "🏆 [%s]  %s  •  👤 %d/8" % [t_code, h_name, p_cnt]
			info_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			info_l.add_theme_font_size_override("font_size", 12)
			info_l.add_theme_color_override("font_color", Color.WHITE)
			hb.add_child(info_l)

			var j_btn = Button.new()
			j_btn.text = GameData.tr_text("⚡ Join", "⚡ Unirse")
			j_btn.custom_minimum_size = Vector2(88, 30)
			j_btn.add_theme_font_size_override("font_size", 11)
			_apply_retro_button_style(j_btn, Color(0.16, 0.52, 0.30), Color(0.32, 0.90, 0.52), false)
			var snap_code = t_code
			j_btn.pressed.connect(func(): _join_online_tourney_by_code(snap_code))
			hb.add_child(j_btn)
			tourney_open_list_box.add_child(row_p)
	)

func _join_online_tourney_by_code(rcode: String) -> void:
	var ids = GameData.get_online_tourney_team_ids()
	var val = GameData.validate_online_tourney_team(ids)
	if not bool(val["valid"]):
		tourney_status_lbl.text = "❌ " + str(val["errors"][0])
		return
	tourney_status_lbl.text = GameData.tr_text("🔄 Joining Tourney %s...", "🔄 Uniéndose al Torneo %s...") % rcode
	OnlineManager.join_tourney(rcode, GameData.profile_name, ids, func(ok: bool, info: String):
		if ok:
			tourney_status_lbl.text = GameData.tr_text("✅ Joined Tourney %s!", "✅ ¡Te uniste al Torneo %s!") % rcode
			var st = str(OnlineManager.tourney_state.get("status", "TOURNEY_LOBBY"))
			tourney_view_mode = "QUEUE" if st == "TOURNEY_LOBBY" else "CAMP"
			_refresh_online_tourney_ui()
		else:
			tourney_status_lbl.text = "❌ " + info
	)

func _render_tourney_queue_view() -> void:
	var st = OnlineManager.tourney_state
	var t_code = str(st.get("tourney_code", OnlineManager.tourney_code))
	var players: Array = st.get("players", [])
	tourney_title_lbl.text = "🏆 ONLINE TOURNEY • %s: %s" % [GameData.tr_text("CODE", "CÓDIGO"), t_code]
	tourney_sub_lbl.text = GameData.tr_text(
		"Waiting Room (%d/8 Humans) • Remaining slots auto-fill with Predefined Bots on Start",
		"Sala de Espera (%d/8 Humanos) • Los espacios vacíos se llenan con Bots Predefinidos al iniciar"
	) % players.size()

	# 8-Slot Queue Grid
	var all_humans_ready = true
	var my_ready = false
	for i in range(8):
		var slot_p = PanelContainer.new()
		var s_sb = StyleBoxFlat.new()
		var is_filled = (i < players.size())
		s_sb.bg_color = Color(0.09, 0.15, 0.22, 0.96) if is_filled else Color(0.06, 0.08, 0.13, 0.78)
		s_sb.border_color = Color("#4ADE80") if is_filled else Color(0.28, 0.35, 0.45, 0.6)
		s_sb.set_border_width_all(1)
		s_sb.set_corner_radius_all(6)
		s_sb.content_margin_left = 10
		s_sb.content_margin_right = 10
		s_sb.content_margin_top = 5
		s_sb.content_margin_bottom = 5
		slot_p.add_theme_stylebox_override("panel", s_sb)

		var hb = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		slot_p.add_child(hb)

		var idx_l = Label.new()
		idx_l.text = "#%d" % (i + 1)
		idx_l.custom_minimum_size = Vector2(26, 0)
		idx_l.add_theme_font_size_override("font_size", 11)
		idx_l.add_theme_color_override("font_color", Color("#FBBF24"))
		hb.add_child(idx_l)

		if is_filled:
			var p: Dictionary = players[i]
			var p_uid = str(p.get("uid", ""))
			var p_name = str(p.get("name", "Trainer"))
			var p_ready = bool(p.get("ready", false))
			var is_owner_p = (p_uid == str(st.get("owner_uid", "")))
			if p_uid == OnlineManager.tourney_my_uid:
				my_ready = p_ready
			if not p_ready:
				all_humans_ready = false
			var n_l = Label.new()
			n_l.text = ("%s " % ("👑" if is_owner_p else "👤")) + p_name
			n_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			n_l.add_theme_font_size_override("font_size", 12)
			n_l.add_theme_color_override("font_color", Color.WHITE)
			hb.add_child(n_l)

			var st_l = Label.new()
			st_l.text = GameData.tr_text("🟢 READY", "🟢 LISTO") if p_ready else GameData.tr_text("🟡 NOT READY", "🟡 ESPERANDO")
			st_l.add_theme_font_size_override("font_size", 11)
			st_l.add_theme_color_override("font_color", Color("#4ADE80") if p_ready else Color("#FBBF24"))
			hb.add_child(st_l)
		else:
			var bot_l = Label.new()
			bot_l.text = GameData.tr_text("🤖 Empty Slot (Auto-Bot Predefined Team on Start)", "🤖 Espacio Libre (Bot Predefinido al Iniciar)")
			bot_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bot_l.add_theme_font_size_override("font_size", 11)
			bot_l.add_theme_color_override("font_color", Color("#64748B"))
			hb.add_child(bot_l)

		tourney_body_vbox.add_child(slot_p)

	# Controls Row
	var ctrl_hb = HBoxContainer.new()
	ctrl_hb.add_theme_constant_override("separation", 8)
	tourney_body_vbox.add_child(ctrl_hb)

	var btn_ready = Button.new()
	btn_ready.text = GameData.tr_text("↩️ Unready", "↩️ Cancelar Listo") if my_ready else GameData.tr_text("✅ READY", "✅ ESTOY LISTO")
	btn_ready.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_ready.custom_minimum_size = Vector2(0, 40)
	btn_ready.add_theme_font_size_override("font_size", 12)
	_apply_retro_button_style(btn_ready, Color(0.60, 0.38, 0.12) if my_ready else Color(0.16, 0.55, 0.30), Color(0.95, 0.65, 0.25) if my_ready else Color(0.32, 0.92, 0.52), false)
	btn_ready.pressed.connect(func():
		OnlineManager.set_tourney_lobby_ready(not my_ready, GameData.get_online_tourney_team_ids())
	)
	ctrl_hb.add_child(btn_ready)

	if OnlineManager.tourney_is_owner:
		var btn_start = Button.new()
		btn_start.text = GameData.tr_text("🚀 START TOURNEY (8/8)", "🚀 INICIAR TORNEO (8/8)")
		btn_start.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_start.custom_minimum_size = Vector2(0, 40)
		btn_start.add_theme_font_size_override("font_size", 12)
		btn_start.disabled = not all_humans_ready
		_apply_retro_button_style(btn_start, Color(0.70, 0.48, 0.10), Color("#FBBF24"), false)
		btn_start.pressed.connect(func():
			btn_start.disabled = true
			tourney_status_lbl.text = GameData.tr_text("🚀 Generating 8-player bracket with bots...", "🚀 Generando llave de 8 jugadores con bots...")
			OnlineManager.start_tourney_as_owner(func(ok: bool, msg: String):
				if not ok:
					btn_start.disabled = false
					tourney_status_lbl.text = "⚠️ " + msg
				else:
					tourney_status_lbl.text = ""
					tourney_view_mode = "CAMP"
					_refresh_online_tourney_ui()
			)
		)
		ctrl_hb.add_child(btn_start)

	var btn_leave = Button.new()
	btn_leave.text = GameData.tr_text("🚪 Leave Queue", "🚪 Salir de la Cola")
	btn_leave.custom_minimum_size = Vector2(0, 34)
	btn_leave.add_theme_font_size_override("font_size", 11)
	_apply_retro_button_style(btn_leave, Color(0.45, 0.16, 0.20), Color(0.85, 0.35, 0.40), false)
	btn_leave.pressed.connect(func():
		OnlineManager.leave_tourney()
		GameData.reset_online_tourney_runtime()
		tourney_view_mode = "ENTRY"
		online_tourney_modal.visible = false
		_open_online_mode_hub()
	)
	tourney_body_vbox.add_child(btn_leave)

func _get_tourney_round_label(m_idx: int) -> String:
	if m_idx < 4:
		return GameData.tr_text("Quarterfinals", "Cuartos de Final")
	elif m_idx < 6:
		return GameData.tr_text("Semifinals", "Semifinales")
	return GameData.tr_text("🏆 Grand Final", "🏆 Gran Final")

func _render_tourney_camp_view() -> void:
	GameData.heal_online_tourney_team_full()
	var st = OnlineManager.tourney_state
	var players: Array = st.get("players", [])
	var my_uid = OnlineManager.tourney_my_uid
	var my_p = OnlineManager._find_tourney_player(players, my_uid)
	var my_placement = int(my_p.get("placement", 0))
	var eff_placement = my_placement if my_placement > 0 else OnlineManager.tourney_local_placement
	var my_eliminated = OnlineManager.is_me_eliminated_or_finished(st)
	var my_match = OnlineManager.get_my_active_tourney_match(st)

	tourney_title_lbl.text = GameData.tr_text("⛺ TOURNEY CAMP • CODE %s", "⛺ CAMPAMENTO DEL TORNEO • CÓDIGO %s") % str(st.get("tourney_code", OnlineManager.tourney_code))
	tourney_sub_lbl.text = GameData.tr_text(
		"💚 Team 100%% Healed • No Shop (Evolve & Reorder Only) • KO Loot: 💰 +%d G  |  💎 +%d",
		"💚 Equipo Curado 100%% • Sin Tienda (Solo Evolución y Orden) • Botín KO: 💰 +%d G  |  💎 +%d"
	) % [GameData.online_tourney_earned_gold, GameData.online_tourney_earned_diamonds]

	# Top Bar: View Bracket Button + Match Status Banner
	var top_hb = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 8)
	tourney_body_vbox.add_child(top_hb)

	var btn_bracket = Button.new()
	btn_bracket.text = GameData.tr_text("🏆 View Bracket & Status", "🏆 Ver Bracket del Torneo")
	btn_bracket.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_bracket.custom_minimum_size = Vector2(0, 38)
	btn_bracket.add_theme_font_size_override("font_size", 12)
	_apply_retro_button_style(btn_bracket, Color(0.18, 0.36, 0.62), Color("#38BDF8"), false)
	btn_bracket.pressed.connect(func():
		tourney_view_mode = "BRACKET"
		_refresh_online_tourney_ui()
	)
	top_hb.add_child(btn_bracket)

	# Podium / Eliminated Banner — once defeated or finished, lock out all matches (only View Bracket or Exit!)
	if my_eliminated or eff_placement > 0:
		var is_podium = (eff_placement >= 1 and eff_placement <= 3)
		var pod_panel = PanelContainer.new()
		var p_sb = StyleBoxFlat.new()
		p_sb.bg_color = Color(0.14, 0.11, 0.04, 0.96) if is_podium else Color(0.14, 0.06, 0.08, 0.96)
		p_sb.border_color = Color("#FBBF24") if is_podium else Color("#EF4444")
		p_sb.set_border_width_all(2)
		p_sb.set_corner_radius_all(10)
		p_sb.content_margin_left = 12
		p_sb.content_margin_right = 12
		p_sb.content_margin_top = 10
		p_sb.content_margin_bottom = 10
		pod_panel.add_theme_stylebox_override("panel", p_sb)
		tourney_body_vbox.add_child(pod_panel)

		var pod_vb = VBoxContainer.new()
		pod_vb.add_theme_constant_override("separation", 6)
		pod_panel.add_child(pod_vb)

		if is_podium and not GameData.online_tourney_prize_claimed:
			GameData.claim_online_tourney_podium_reward(eff_placement)

		var place_title = ""
		var podium_diamonds = 0
		if eff_placement == 1:
			place_title = GameData.tr_text("🥇 1ST PLACE CHAMPION!", "🥇 ¡CAMPEÓN DE 1ER LUGAR!")
			podium_diamonds = GameData.ONLINE_TOURNEY_PRIZE_1ST_DIAMONDS
		elif eff_placement == 2:
			place_title = GameData.tr_text("🥈 2ND PLACE RUNNER-UP!", "🥈 ¡2DO LUGAR SUBCAMPEÓN!")
			podium_diamonds = GameData.ONLINE_TOURNEY_PRIZE_2ND_DIAMONDS
		elif eff_placement == 3:
			place_title = GameData.tr_text("🥉 3RD PLACE SEMIFINALIST!", "🥉 ¡3ER LUGAR SEMIFINALISTA!")
			podium_diamonds = GameData.ONLINE_TOURNEY_PRIZE_3RD_DIAMONDS
		else:
			place_title = GameData.tr_text("❌ ELIMINATED FROM TOURNAMENT", "❌ ELIMINADO DEL TORNEO")

		var pt_lbl = Label.new()
		pt_lbl.text = place_title
		pt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pt_lbl.add_theme_font_size_override("font_size", 16)
		pt_lbl.add_theme_color_override("font_color", Color("#FBBF24") if is_podium else Color("#FCA5A5"))
		pod_vb.add_child(pt_lbl)

		var prize_lines: Array[String] = []
		if eff_placement != 1:
			prize_lines.append(GameData.tr_text(
				"Your run in this tournament has ended. You can spectate the live Bracket or exit.",
				"Tu participación en este torneo ha terminado. Puedes ver el Bracket en vivo o salir."
			))
		prize_lines.append(GameData.tr_text(
			"Battle KO Loot: 💰 +%d G  |  💎 +%d Diamonds",
			"Botín por KOs: 💰 +%d G  |  💎 +%d Diamantes"
		) % [GameData.online_tourney_earned_gold, GameData.online_tourney_earned_diamonds])
		if podium_diamonds > 0:
			prize_lines.append(GameData.tr_text(
				"🏆 Final Podium Reward: 💎 +%d Diamonds",
				"🏆 Recompensa Final de Podio: 💎 +%d Diamantes"
			) % podium_diamonds)
		if eff_placement == 1:
			prize_lines.append(GameData.tr_text(
				"✨ SPECIAL REWARD: +1 SHINY TOKEN! (Total: %d)",
				"✨ RECOMPENSA ESPECIAL: ¡+1 TOKEN SHINY! (Total: %d)"
			) % GameData.player_shiny_tokens)

		var pd_lbl = Label.new()
		pd_lbl.text = "\n".join(prize_lines)
		pd_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pd_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pd_lbl.add_theme_font_size_override("font_size", 12)
		pd_lbl.add_theme_color_override("font_color", Color("#E2E8F0"))
		pod_vb.add_child(pd_lbl)

		var btn_exit = Button.new()
		btn_exit.text = GameData.tr_text("🚪 Exit Tournament", "🚪 Salir del Torneo")
		btn_exit.custom_minimum_size = Vector2(0, 40)
		btn_exit.add_theme_font_size_override("font_size", 13)
		_apply_retro_button_style(btn_exit, Color(0.20, 0.45, 0.30), Color("#4ADE80"), false)
		btn_exit.pressed.connect(func():
			OnlineManager.leave_tourney()
			GameData.reset_online_tourney_runtime()
			online_tourney_modal.visible = false
			_open_online_mode_hub()
		)
		pod_vb.add_child(btn_exit)
		return

	# Your 3-Pokémon Evolution & Reorder Cards
	var team_state = GameData.online_tourney_team_state
	for i in range(team_state.size()):
		var p = team_state[i]
		var cid = int(p.get("id", 0))
		var cur_exp = int(p.get("current_exp", 0))
		var max_exp = int(p.get("max_exp", 0))
		var next_evos = GameData.get_tourney_next_evo_options(cid)
		var can_evolve = (max_exp > 0 and cur_exp >= max_exp and not next_evos.is_empty())

		var pc = PanelContainer.new()
		var c_sb = StyleBoxFlat.new()
		c_sb.bg_color = Color(0.08, 0.13, 0.20, 0.96)
		c_sb.border_color = Color("#FBBF24") if i == 0 else Color(0.28, 0.48, 0.68, 0.85)
		c_sb.set_border_width_all(2 if i == 0 else 1)
		c_sb.set_corner_radius_all(8)
		c_sb.content_margin_left = 10
		c_sb.content_margin_right = 10
		c_sb.content_margin_top = 8
		c_sb.content_margin_bottom = 8
		pc.add_theme_stylebox_override("panel", c_sb)
		tourney_body_vbox.add_child(pc)

		var hb = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 10)
		pc.add_child(hb)

		var spr = TextureRect.new()
		spr.custom_minimum_size = Vector2(54, 54)
		spr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		spr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var tex = GameData.get_pokemon_texture(str(p.get("texture_path", "")))
		if tex: spr.texture = tex
		hb.add_child(spr)

		var ivb = VBoxContainer.new()
		ivb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ivb.add_theme_constant_override("separation", 2)
		hb.add_child(ivb)

		var role_txt = GameData.tr_text("👑 LEADER", "👑 LÍDER") if i == 0 else (GameData.tr_text("🔄 BENCH %d", "🔄 BANCA %d") % i)
		var nl = Label.new()
		nl.text = "%s  •  %s (%s)" % [str(p.get("name", "PKMN")), role_txt, str(p.get("stage", "Basic"))]
		nl.add_theme_font_size_override("font_size", 13)
		nl.add_theme_color_override("font_color", Color("#FBBF24") if i == 0 else Color.WHITE)
		ivb.add_child(nl)

		var hp_l = Label.new()
		var exp_txt = ("MAX" if max_exp <= 0 else "%d/%d" % [cur_exp, max_exp])
		hp_l.text = "💚 HP: %d/%d  |  ⭐ EXP: %s" % [int(p.get("current_hp", 0)), int(p.get("max_hp", 0)), exp_txt]
		hp_l.add_theme_font_size_override("font_size", 11)
		hp_l.add_theme_color_override("font_color", Color("#86EFAC"))
		ivb.add_child(hp_l)

		var btn_col = HBoxContainer.new()
		btn_col.add_theme_constant_override("separation", 6)
		ivb.add_child(btn_col)

		if i > 0:
			var btn_lead = Button.new()
			btn_lead.text = "👑"
			btn_lead.tooltip_text = GameData.tr_text("Make Leader", "Hacer Líder")
			btn_lead.custom_minimum_size = Vector2(34, 34)
			_apply_retro_button_style(btn_lead, Color(0.45, 0.32, 0.10), Color("#FBBF24"), false)
			var swap_i = i
			btn_lead.pressed.connect(func():
				var tmp = GameData.online_tourney_team_state[0]
				GameData.online_tourney_team_state[0] = GameData.online_tourney_team_state[swap_i]
				GameData.online_tourney_team_state[swap_i] = tmp
				if not my_match.is_empty():
					var m_i_sync = int(my_match.get("idx", -1))
					var i_p1_sync = (str(my_match.get("p1_uid", "")) == my_uid)
					var already_r = bool(my_match.get("p1_ready", false)) if i_p1_sync else bool(my_match.get("p2_ready", false))
					if already_r and m_i_sync >= 0:
						OnlineManager.set_tourney_match_ready(m_i_sync, true, GameData.get_online_tourney_team_ids())
				_refresh_online_tourney_ui()
			)
			btn_col.add_child(btn_lead)

		var btn_insp = Button.new()
		btn_insp.text = "🔍"
		btn_insp.custom_minimum_size = Vector2(34, 34)
		_apply_retro_button_style(btn_insp, Color(0.18, 0.30, 0.46), Color("#38BDF8"), false)
		var p_snap = p.duplicate(true)
		btn_insp.pressed.connect(func(): open_pokemon_inspector(p_snap, false))
		btn_col.add_child(btn_insp)

		if can_evolve:
			var btn_evo = Button.new()
			btn_evo.text = GameData.tr_text("✨ EVOLVE!", "✨ ¡EVOLUCIONAR!")
			btn_evo.custom_minimum_size = Vector2(115, 34)
			btn_evo.add_theme_font_size_override("font_size", 11)
			_apply_retro_button_style(btn_evo, Color(0.55, 0.22, 0.72), Color("#E879F9"), false)
			var evo_idx = i
			var ev_opts = next_evos
			btn_evo.pressed.connect(func():
				if ev_opts.size() == 1:
					GameData.evolve_online_tourney_member(evo_idx, int(ev_opts[0]["id"]))
					GameData.play_combat_sfx("power up.wav")
					if not my_match.is_empty():
						var m_i_sync = int(my_match.get("idx", -1))
						var i_p1_sync = (str(my_match.get("p1_uid", "")) == my_uid)
						var already_r = bool(my_match.get("p1_ready", false)) if i_p1_sync else bool(my_match.get("p2_ready", false))
						if already_r and m_i_sync >= 0:
							OnlineManager.set_tourney_match_ready(m_i_sync, true, GameData.get_online_tourney_team_ids())
					_refresh_online_tourney_ui()
				else:
					_open_tourney_evo_picker(evo_idx, ev_opts)
			)
			btn_col.add_child(btn_evo)

	# Next Match Ready / Waiting Footer
	var match_panel = PanelContainer.new()
	var m_sb = StyleBoxFlat.new()
	m_sb.bg_color = Color(0.08, 0.14, 0.12, 0.96)
	m_sb.border_color = Color("#4ADE80")
	m_sb.set_border_width_all(2)
	m_sb.set_corner_radius_all(8)
	m_sb.content_margin_left = 12
	m_sb.content_margin_right = 12
	m_sb.content_margin_top = 10
	m_sb.content_margin_bottom = 10
	match_panel.add_theme_stylebox_override("panel", m_sb)
	tourney_body_vbox.add_child(match_panel)

	var m_vb = VBoxContainer.new()
	m_vb.add_theme_constant_override("separation", 6)
	match_panel.add_child(m_vb)

	if my_match.is_empty():
		var w_l = Label.new()
		w_l.text = GameData.tr_text("⏳ Waiting for other matches to complete...", "⏳ Esperando a que terminen los demás combates...")
		w_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		w_l.add_theme_font_size_override("font_size", 12)
		w_l.add_theme_color_override("font_color", Color("#FBBF24"))
		m_vb.add_child(w_l)
	else:
		var m_idx = int(my_match.get("idx", 0))
		var p1_u = str(my_match.get("p1_uid", ""))
		var p2_u = str(my_match.get("p2_uid", ""))
		var i_am_p1 = (p1_u == my_uid)
		var opp_u = p2_u if i_am_p1 else p1_u
		var my_m_ready = bool(my_match.get("p1_ready", false)) if i_am_p1 else bool(my_match.get("p2_ready", false))
		var opp_m_ready = bool(my_match.get("p2_ready", false)) if i_am_p1 else bool(my_match.get("p1_ready", false))
		var r_label = _get_tourney_round_label(m_idx)

		if opp_u.is_empty():
			var wait_opp = Label.new()
			wait_opp.text = "⏳ %s — %s" % [r_label, GameData.tr_text("Waiting for your next opponent to advance...", "Esperando a que tu próximo rival avance...")]
			wait_opp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			wait_opp.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			wait_opp.add_theme_font_size_override("font_size", 12)
			wait_opp.add_theme_color_override("font_color", Color("#FBBF24"))
			m_vb.add_child(wait_opp)
		else:
			var opp_p = OnlineManager._find_tourney_player(players, opp_u)
			var opp_name = str(opp_p.get("name", "Rival"))
			var opp_is_bot = bool(opp_p.get("is_bot", false))

			var info_l = Label.new()
			info_l.text = "⚔️ %s:  vs %s %s" % [r_label, "🤖" if opp_is_bot else "👤", opp_name]
			info_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			info_l.add_theme_font_size_override("font_size", 14)
			info_l.add_theme_color_override("font_color", Color("#FBBF24"))
			m_vb.add_child(info_l)

			var ready_info = Label.new()
			if opp_is_bot:
				ready_info.text = GameData.tr_text("🤖 Bot is ready! Evolve/reorder above, then tap READY to battle.", "🤖 ¡El Bot está listo! Evoluciona u ordena tu equipo y pulsa LISTO para combatir.")
			elif my_m_ready and not opp_m_ready:
				ready_info.text = GameData.tr_text("⏳ You are READY! Waiting for %s to tap READY...", "⏳ ¡Estás LISTO! Esperando a que %s pulse LISTO...") % opp_name
			elif not my_m_ready and opp_m_ready:
				ready_info.text = GameData.tr_text("⚡ %s is READY and waiting for you!", "⚡ ¡%s ya está LISTO y te espera!") % opp_name
			else:
				ready_info.text = GameData.tr_text("Prepare your evolutions and tap READY when set.", "Prepara tus evoluciones y pulsa LISTO cuando quieras combatir.")
			ready_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			ready_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ready_info.add_theme_font_size_override("font_size", 11)
			ready_info.add_theme_color_override("font_color", Color("#CBD5E1"))
			m_vb.add_child(ready_info)

			var btn_m_ready = Button.new()
			btn_m_ready.custom_minimum_size = Vector2(0, 44)
			btn_m_ready.add_theme_font_size_override("font_size", 13)
			if my_m_ready:
				btn_m_ready.text = GameData.tr_text("⏳ READY (Waiting for Opponent...)", "⏳ LISTO (Esperando al Rival...)")
				btn_m_ready.disabled = (tourney_pvp_connecting_match_idx == m_idx)
				_apply_retro_button_style(btn_m_ready, Color(0.55, 0.38, 0.12), Color("#FBBF24"), false)
				btn_m_ready.pressed.connect(func():
					OnlineManager.set_tourney_match_ready(m_idx, false, GameData.get_online_tourney_team_ids())
				)
			else:
				btn_m_ready.text = GameData.tr_text("✅ READY FOR NEXT MATCH!", "✅ ¡LISTO PARA EL COMBATE!")
				_apply_retro_button_style(btn_m_ready, Color(0.15, 0.56, 0.30), Color("#4ADE80"), false)
				btn_m_ready.pressed.connect(func():
					btn_m_ready.disabled = true
					OnlineManager.set_tourney_match_ready(m_idx, true, GameData.get_online_tourney_team_ids())
				)
			m_vb.add_child(btn_m_ready)

	var btn_abandon = Button.new()
	btn_abandon.text = GameData.tr_text("🚪 Leave Tournament", "🚪 Abandonar Torneo")
	btn_abandon.custom_minimum_size = Vector2(0, 32)
	btn_abandon.add_theme_font_size_override("font_size", 11)
	_apply_retro_button_style(btn_abandon, Color(0.40, 0.14, 0.18), Color(0.78, 0.30, 0.36), false)
	btn_abandon.pressed.connect(func():
		if not my_match.is_empty():
			var m_idx_ab = int(my_match.get("idx", -1))
			var p1_ab = str(my_match.get("p1_uid", ""))
			var p2_ab = str(my_match.get("p2_uid", ""))
			var opp_ab = p2_ab if p1_ab == my_uid else p1_ab
			if m_idx_ab >= 0 and not opp_ab.is_empty():
				OnlineManager.report_tourney_match_result(m_idx_ab, opp_ab, my_uid, GameData.get_online_tourney_team_ids())
		OnlineManager.leave_tourney()
		GameData.reset_online_tourney_runtime()
		tourney_pvp_connecting_match_idx = -1
		online_tourney_modal.visible = false
		_open_online_mode_hub()
	)
	tourney_body_vbox.add_child(btn_abandon)

func _open_tourney_evo_picker(team_idx: int, evo_options: Array[Dictionary]) -> void:
	if tourney_evo_picker_modal and is_instance_valid(tourney_evo_picker_modal):
		tourney_evo_picker_modal.queue_free()
	tourney_evo_picker_modal = Control.new()
	tourney_evo_picker_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	tourney_evo_picker_modal.z_index = 70
	add_child(tourney_evo_picker_modal)

	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0, 0, 0, 0.80)
	tourney_evo_picker_modal.add_child(bg)

	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	tourney_evo_picker_modal.add_child(center)

	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(360, 0)
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.11, 0.18, 0.98)
	sb.border_color = Color("#E879F9")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)

	var vb = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	panel.add_child(vb)

	var title = Label.new()
	title.text = GameData.tr_text("✨ Choose Evolution", "✨ Elige Evolución")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", Color("#F0ABFC"))
	vb.add_child(title)

	for opt in evo_options:
		var oid = int(opt.get("id", -1))
		var oname = str(opt.get("name", "Evolution"))
		var otype = str(opt.get("type", "NORMAL"))
		var obtn = Button.new()
		obtn.text = "✨ %s [%s]" % [oname, otype]
		obtn.custom_minimum_size = Vector2(0, 36)
		_apply_retro_button_style(obtn, Color(0.28, 0.16, 0.45), Color("#E879F9"), false)
		obtn.pressed.connect(func():
			GameData.evolve_online_tourney_member(team_idx, oid)
			GameData.play_combat_sfx("power up.wav")
			if tourney_evo_picker_modal and is_instance_valid(tourney_evo_picker_modal):
				tourney_evo_picker_modal.queue_free()
				tourney_evo_picker_modal = null
			_refresh_online_tourney_ui()
		)
		vb.add_child(obtn)

	var cancel_btn = Button.new()
	cancel_btn.text = GameData.tr_text("Cancel", "Cancelar")
	cancel_btn.custom_minimum_size = Vector2(0, 32)
	cancel_btn.pressed.connect(func():
		if tourney_evo_picker_modal and is_instance_valid(tourney_evo_picker_modal):
			tourney_evo_picker_modal.queue_free()
			tourney_evo_picker_modal = null
	)
	vb.add_child(cancel_btn)

func _render_tourney_bracket_view() -> void:
	var st = OnlineManager.tourney_state
	var players: Array = st.get("players", [])
	var matches: Array = st.get("matches", [])
	var my_uid = OnlineManager.tourney_my_uid

	tourney_title_lbl.text = GameData.tr_text("🏆 TOURNAMENT BRACKET • CODE %s", "🏆 BRACKET DEL TORNEO • CÓDIGO %s") % str(st.get("tourney_code", OnlineManager.tourney_code))
	tourney_sub_lbl.text = GameData.tr_text("Live 8-player progression • Updates automatically", "Progreso en vivo de 8 jugadores • Se actualiza automáticamente")

	var my_eliminated_b = OnlineManager.is_me_eliminated_or_finished(st)
	var nav_hb = HBoxContainer.new()
	nav_hb.add_theme_constant_override("separation", 8)
	tourney_body_vbox.add_child(nav_hb)

	var btn_back = Button.new()
	btn_back.text = GameData.tr_text("⬅ View Results", "⬅ Ver Resultado") if my_eliminated_b else GameData.tr_text("⬅ Back to Tourney Camp", "⬅ Volver al Campamento")
	btn_back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_back.custom_minimum_size = Vector2(0, 36)
	btn_back.add_theme_font_size_override("font_size", 12)
	_apply_retro_button_style(btn_back, Color(0.18, 0.36, 0.56), Color("#38BDF8"), false)
	btn_back.pressed.connect(func():
		tourney_view_mode = "CAMP"
		_refresh_online_tourney_ui()
	)
	nav_hb.add_child(btn_back)

	if my_eliminated_b:
		var btn_exit_b = Button.new()
		btn_exit_b.text = GameData.tr_text("🚪 Exit Tournament", "🚪 Salir del Torneo")
		btn_exit_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_exit_b.custom_minimum_size = Vector2(0, 36)
		btn_exit_b.add_theme_font_size_override("font_size", 12)
		_apply_retro_button_style(btn_exit_b, Color(0.45, 0.16, 0.20), Color("#F87171"), false)
		btn_exit_b.pressed.connect(func():
			OnlineManager.leave_tourney()
			GameData.reset_online_tourney_runtime()
			online_tourney_modal.visible = false
			_open_online_mode_hub()
		)
		nav_hb.add_child(btn_exit_b)

	var final_idx_b = 6 if matches.size() == 7 else 7
	var sections = [
		{"title": GameData.tr_text("⚔️ QUARTERFINALS (ROUND 1)", "⚔️ CUARTOS DE FINAL (RONDA 1)"), "indices": [0, 1, 2, 3]},
		{"title": GameData.tr_text("🔥 SEMIFINALS (ROUND 2 • 🥉 3rd Place to Semifinalists)", "🔥 SEMIFINALES (RONDA 2 • 🥉 3er Lugar a Semifinalistas)"), "indices": [4, 5]},
		{"title": GameData.tr_text("🏆 GRAND FINAL", "🏆 GRAN FINAL"), "indices": [final_idx_b]}
	]

	for sec in sections:
		var sh = Label.new()
		sh.text = sec["title"]
		sh.add_theme_font_size_override("font_size", 12)
		sh.add_theme_color_override("font_color", Color("#FBBF24"))
		tourney_body_vbox.add_child(sh)

		for m_i in sec["indices"]:
			if m_i >= matches.size():
				continue
			var m: Dictionary = matches[m_i]
			var p1_u = str(m.get("p1_uid", ""))
			var p2_u = str(m.get("p2_uid", ""))
			var p1 = OnlineManager._find_tourney_player(players, p1_u)
			var p2 = OnlineManager._find_tourney_player(players, p2_u)
			var p1_n = ("🤖 " if bool(p1.get("is_bot", false)) else "👤 ") + str(p1.get("name", "TBD")) if not p1.is_empty() else "TBD"
			var p2_n = ("🤖 " if bool(p2.get("is_bot", false)) else "👤 ") + str(p2.get("name", "TBD")) if not p2.is_empty() else "TBD"
			var win_u = str(m.get("winner_uid", ""))
			var m_st = str(m.get("status", "PENDING"))
			var involves_me = (p1_u == my_uid or p2_u == my_uid)

			var mp = PanelContainer.new()
			var msb = StyleBoxFlat.new()
			msb.bg_color = Color(0.11, 0.18, 0.14, 0.96) if involves_me else Color(0.08, 0.11, 0.18, 0.94)
			msb.border_color = Color("#4ADE80") if involves_me else Color(0.26, 0.36, 0.50, 0.8)
			msb.set_border_width_all(2 if involves_me else 1)
			msb.set_corner_radius_all(6)
			msb.content_margin_left = 10
			msb.content_margin_right = 10
			msb.content_margin_top = 6
			msb.content_margin_bottom = 6
			mp.add_theme_stylebox_override("panel", msb)

			var hb = HBoxContainer.new()
			hb.add_theme_constant_override("separation", 8)
			mp.add_child(hb)

			var p1_mark = "👑 " if (not win_u.is_empty() and win_u == p1_u) else ""
			var p2_mark = "👑 " if (not win_u.is_empty() and win_u == p2_u) else ""
			var vs_l = Label.new()
			vs_l.text = "%s%s   vs   %s%s" % [p1_mark, p1_n, p2_mark, p2_n]
			vs_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			vs_l.add_theme_font_size_override("font_size", 11)
			vs_l.add_theme_color_override("font_color", Color("#86EFAC") if involves_me else Color.WHITE)
			hb.add_child(vs_l)

			var st_badge = Label.new()
			if m_st == "DONE":
				st_badge.text = GameData.tr_text("DONE", "LISTO")
				st_badge.add_theme_color_override("font_color", Color("#4ADE80"))
			elif m_st == "IN_BATTLE":
				st_badge.text = GameData.tr_text("⚔️ LIVE", "⚔️ EN VIVO")
				st_badge.add_theme_color_override("font_color", Color("#F87171"))
			elif m_st == "WAITING_READY":
				st_badge.text = GameData.tr_text("⏳ READY?", "⏳ ESPERA")
				st_badge.add_theme_color_override("font_color", Color("#FBBF24"))
			else:
				st_badge.text = "—"
				st_badge.add_theme_color_override("font_color", Color("#64748B"))
			st_badge.add_theme_font_size_override("font_size", 10)
			hb.add_child(st_badge)

			tourney_body_vbox.add_child(mp)

func _on_tourney_match_launch_ready(m: Dictionary) -> void:
	if OnlineManager.is_me_eliminated_or_finished():
		print("[Main] ⛔ Ignored _on_tourney_match_launch_ready: player already eliminated/finished.")
		return
	var st = OnlineManager.tourney_state
	var players: Array = st.get("players", [])
	var m_idx = int(m.get("idx", -1))
	var round_num = int(m.get("round", 1))
	var p1_u = str(m.get("p1_uid", ""))
	var p2_u = str(m.get("p2_uid", ""))
	var my_uid = OnlineManager.tourney_my_uid
	var i_am_p1 = (p1_u == my_uid)
	var opp_u = p2_u if i_am_p1 else p1_u
	var opp_p = OnlineManager._find_tourney_player(players, opp_u)
	var opp_name = str(opp_p.get("name", "Rival"))
	var opp_is_bot = bool(opp_p.get("is_bot", false))
	var opp_team_raw: Array = opp_p.get("team", [])

	GameData.heal_online_tourney_team_full()
	GameData.is_online_tourney_mode = true
	GameData.is_campaign_mode = false
	GameData.is_pvp_mode = false
	GameData.online_tourney_match_index = m_idx
	GameData.online_tourney_opponent_uid = opp_u
	GameData.online_tourney_opponent_name = opp_name
	GameData.online_tourney_opponent_is_bot = opp_is_bot
	GameData.online_rival_name = opp_name
	var my_team_ids = GameData.get_online_tourney_team_ids()
	GameData.player_team_ids = my_team_ids.duplicate()

	if opp_is_bot:
		GameData.is_online_pvp = false
		var bot_evolved = GameData.evolve_bot_team_for_round(opp_team_raw, round_num)
		GameData.enemy_team_ids = bot_evolved
		if online_tourney_modal:
			online_tourney_modal.visible = false
		if bgm_player and bgm_player.playing:
			bgm_player.stop()
		get_tree().change_scene_to_file("res://scenes/battle.tscn")
	else:
		# Human vs Human match via dedicated battle room code!
		tourney_pvp_connecting_match_idx = m_idx
		_is_online_match_launching = false
		var bcode = str(m.get("battle_room_code", ""))
		if tourney_status_lbl:
			tourney_status_lbl.text = GameData.tr_text("⚔️ Connecting live match vs %s (Room %s)...", "⚔️ Conectando combate en vivo vs %s (Sala %s)...") % [opp_name, bcode]
		if i_am_p1:
			OnlineManager.create_room(GameData.profile_name, my_team_ids, func(ok: bool, _c: String):
				if not ok and tourney_status_lbl:
					tourney_status_lbl.text = "❌ Error creating match room."
			, {}, bcode)
		else:
			var t = get_tree().create_timer(1.2)
			t.timeout.connect(func(): _connect_tourney_pvp_guest_retry(bcode, my_team_ids, 0))

func _connect_tourney_pvp_guest_retry(bcode: String, my_team_ids: Array, attempt: int) -> void:
	if not GameData.is_online_tourney_mode:
		return
	OnlineManager.join_room(bcode, GameData.profile_name, my_team_ids, func(ok: bool, _msg: String):
		if ok:
			OnlineManager.set_guest_ready(true)
		elif attempt < 15 and GameData.is_online_tourney_mode:
			var t = get_tree().create_timer(1.2)
			t.timeout.connect(func(): _connect_tourney_pvp_guest_retry(bcode, my_team_ids, attempt + 1))
		elif tourney_status_lbl:
			tourney_pvp_connecting_match_idx = -1
			tourney_status_lbl.text = GameData.tr_text("⚠️ Could not connect to match room %s. Tap READY to retry.", "⚠️ No se pudo conectar a la sala %s. Pulsa LISTO para reintentar.") % bcode
	)

# ==============================================================================
# --- SISTEMA DE NOTIFICACIONES GBA (TOAST + CAMPANA + BADGES + BANDEJA + AJUSTES) ---
# ==============================================================================

var btn_notifications: Button = null
var _notif_bell_badge: PanelContainer = null
var _notif_bell_badge_lbl: Label = null
var _lobby_btn_badges: Dictionary = {} # key -> {"panel": PanelContainer, "label": Label}

var _notif_center_modal: Control = null
var _notif_center_card: PanelContainer = null
var _notif_center_title_lbl: Label = null
var _notif_center_list_vbox: VBoxContainer = null
var _notif_center_empty_lbl: Label = null
var _notif_center_mark_all_btn: Button = null
var _notif_filter_btns: Dictionary = {}
var _notif_active_filter: String = "ALL"

var _notif_toast_panel: PanelContainer = null
var _notif_toast_title_lbl: Label = null
var _notif_toast_desc_lbl: Label = null
var _notif_toast_action_btn: Button = null
var _notif_toast_close_btn: Button = null
var _notif_toast_frame_key: String = ""
var _notif_toast_timer: Timer = null
var _notif_toast_tween: Tween = null
var _notif_toast_current: Dictionary = {}
var _notif_toast_queue: Array[Dictionary] = []

var _notif_settings_panel: PanelContainer = null
var _notif_settings_header_lbl: Label = null
var _notif_settings_toggles: Dictionary = {} # pref_key -> {"btn": Button, "title": Label, "desc": Label}

var _notif_poll_timer: Timer = null
var _notif_chime_player: AudioStreamPlayer = null
var _notif_chime_stream: AudioStreamWAV = null

var _notif_items: Array[Dictionary] = []
var _notif_read_ids: Dictionary = {}
var _notif_toasted_ids: Dictionary = {}
var _notif_dismissed_shop_session: bool = false
var _notif_cloud_invites: Array = []
var _notif_cloud_friend_rooms: Array = []
var _notif_cloud_incoming_friends: Array = []
var _notif_update_release_data: Dictionary = {}
var _notif_silent_update_checked: bool = false
var _notif_cloud_poll_in_flight: bool = false
var btn_leaderboard: Button = null
var _leaderboard_modal: Control = null
const _LeaderboardScript = preload("res://scripts/leaderboard_ui.gd")

func _open_leaderboard_modal() -> void:
	if _leaderboard_modal == null or not is_instance_valid(_leaderboard_modal):
		_leaderboard_modal = _LeaderboardScript.new()
		_leaderboard_modal.name = "LeaderboardModal"
		_leaderboard_modal.z_index = 45
		add_child(_leaderboard_modal)
	_leaderboard_modal.open_modal(false)

func _setup_notification_system() -> void:
	if btn_notifications != null:
		return

	# 0. Botón de Ranking / Leaderboard 👑 en ProgressRow (junto a Logros y Misiones)
	var prog_row = get_node_or_null("ContentContainer/HeaderHBox/HeaderRightVBox/ProgressRow")
	if prog_row and prog_row.get_node_or_null("BtnLeaderboard") == null:
		btn_leaderboard = Button.new()
		btn_leaderboard.name = "BtnLeaderboard"
		btn_leaderboard.custom_minimum_size = Vector2(0, 30)
		btn_leaderboard.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_leaderboard.add_theme_font_size_override("font_size", 10)
		btn_leaderboard.text = "👑 RANKING"
		btn_leaderboard.focus_mode = Control.FOCUS_NONE
		GameData.apply_gba_button_style(btn_leaderboard, Color("#6D28D9"), Color("#C4B5FD"))
		btn_leaderboard.pressed.connect(_open_leaderboard_modal)
		prog_row.add_child(btn_leaderboard)
		if btn_daily_missions and btn_daily_missions.get_parent() == prog_row:
			prog_row.move_child(btn_leaderboard, btn_daily_missions.get_index())

	# 1. Botón de Campana 🔔 junto a Settings en AuxButtonsRow
	var aux_row = get_node_or_null("ContentContainer/HeaderHBox/HeaderRightVBox/AuxButtonsRow")
	if aux_row and aux_row.get_node_or_null("BtnNotifications") == null:
		btn_notifications = Button.new()
		btn_notifications.name = "BtnNotifications"
		btn_notifications.custom_minimum_size = Vector2(38, 30)
		btn_notifications.size_flags_horizontal = Control.SIZE_SHRINK_END
		btn_notifications.add_theme_font_size_override("font_size", 13)
		btn_notifications.text = "🔔"
		btn_notifications.tooltip_text = GameData.tr_text("Notifications", "Notificaciones")
		btn_notifications.focus_mode = Control.FOCUS_NONE
		GameData.apply_gba_button_style(btn_notifications, Color("#8A3A1E"), Color("#FFB84D"))
		btn_notifications.pressed.connect(_open_notification_center)
		aux_row.add_child(btn_notifications)
		if btn_settings and btn_settings.get_parent() == aux_row:
			aux_row.move_child(btn_notifications, btn_settings.get_index())
		var bell_badge = _create_red_badge_node("NotifBellBadge", btn_notifications, Vector2(-4, -5))
		_notif_bell_badge = bell_badge["panel"]
		_notif_bell_badge_lbl = bell_badge["label"]

	# 2. Badges rojos (!) / contador en los botones clave del Lobby
	if btn_daily_missions:
		_lobby_btn_badges["daily"] = _create_red_badge_node("DailyNotifBadge", btn_daily_missions, Vector2(-4, -5))
	if btn_friends:
		_lobby_btn_badges["friends"] = _create_red_badge_node("FriendsNotifBadge", btn_friends, Vector2(-4, -5))
	if btn_online_multiplayer:
		_lobby_btn_badges["online"] = _create_red_badge_node("OnlineNotifBadge", btn_online_multiplayer, Vector2(-4, -4))
	if btn_achievements:
		_lobby_btn_badges["achievements"] = _create_red_badge_node("AchNotifBadge", btn_achievements, Vector2(-4, -5))
	if btn_shop:
		_lobby_btn_badges["shop"] = _create_red_badge_node("ShopNotifBadge", btn_shop, Vector2(-2, -2))

	# 3. Construir Toast deslizable GBA, Centro de Notificaciones y Panel en Ajustes
	_build_notif_toast_ui()
	_build_notif_center_modal()
	_setup_settings_scroll_and_notif_panel()
	_init_notif_chime_audio()

	# 4. Conectar eventos locales para refrescar badges al instante
	if not GameData.daily_rewards_changed.is_connected(_on_notif_local_trigger):
		GameData.daily_rewards_changed.connect(_on_notif_local_trigger)
	if daily_modal:
		daily_modal.visibility_changed.connect(func():
			if is_instance_valid(self) and not daily_modal.visible:
				_refresh_notifications_from_local_state(false)
		)
	if shop_modal:
		shop_modal.visibility_changed.connect(func():
			if is_instance_valid(self) and not shop_modal.visible:
				_refresh_notifications_from_local_state(false)
		)
	if login_modal:
		login_modal.visibility_changed.connect(func():
			if is_instance_valid(self) and not login_modal.visible:
				_refresh_notifications_from_local_state(true)
				_poll_cloud_notifications(true)
		)
	for m_block in [settings_modal, collection_modal, shop_modal, daily_modal, friends_modal, team_select_modal, campaign_hub_modal, campaign_modal, online_lobby_modal, profile_modal, achievements_modal]:
		if m_block and is_instance_valid(m_block):
			m_block.visibility_changed.connect(func():
				if is_instance_valid(self) and m_block.visible:
					_hide_notif_toast(false)
			)

	# 5. Timer de polling ligero en segundo plano (15s en Lobby)
	_notif_poll_timer = Timer.new()
	_notif_poll_timer.name = "NotifPollTimer"
	_notif_poll_timer.wait_time = 15.0
	_notif_poll_timer.autostart = true
	_notif_poll_timer.one_shot = false
	_notif_poll_timer.timeout.connect(_on_notif_poll_timeout)
	add_child(_notif_poll_timer)

	# Evaluación inicial local + primer chequeo cloud suave a los 2.2s
	_refresh_notifications_from_local_state(false)
	var init_timer = get_tree().create_timer(2.2)
	init_timer.timeout.connect(func():
		if not is_instance_valid(self) or not is_inside_tree():
			return
		_refresh_notifications_from_local_state(true)
		_poll_cloud_notifications(true)
		_check_update_silently_for_notifications()
	)

func _on_notif_local_trigger() -> void:
	_refresh_notifications_from_local_state(false)

func _create_red_badge_node(badge_name: String, parent_ctrl: Control, corner_offset: Vector2 = Vector2(-4, -4)) -> Dictionary:
	var existing = parent_ctrl.get_node_or_null(badge_name)
	if existing and existing is PanelContainer:
		var lbl_ex = existing.get_node_or_null("BadgeLbl") as Label
		return {"panel": existing, "label": lbl_ex}

	var badge = PanelContainer.new()
	badge.name = badge_name
	badge.visible = false
	badge.z_index = 0
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.custom_minimum_size = Vector2(18, 18)
	badge.anchor_left = 1.0
	badge.anchor_right = 1.0
	badge.anchor_top = 0.0
	badge.anchor_bottom = 0.0
	badge.offset_left = -14.0 + corner_offset.x
	badge.offset_right = 4.0 + corner_offset.x
	badge.offset_top = corner_offset.y
	badge.offset_bottom = 18.0 + corner_offset.y

	var sb = StyleBoxFlat.new()
	sb.bg_color = Color("#E52530")
	sb.border_color = Color("#FFF0B0")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(9)
	sb.content_margin_left = 4
	sb.content_margin_right = 4
	sb.content_margin_top = 0
	sb.content_margin_bottom = 0
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	sb.shadow_size = 2
	badge.add_theme_stylebox_override("panel", sb)

	var lbl = Label.new()
	lbl.name = "BadgeLbl"
	lbl.text = "!"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 10)
	lbl.add_theme_color_override("font_color", Color.WHITE)
	lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.02, 0.95))
	lbl.add_theme_constant_override("outline_size", 3)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(lbl)

	parent_ctrl.add_child(badge)
	return {"panel": badge, "label": lbl}

func _set_badge_value(badge_dict: Dictionary, count: int, use_exclamation: bool = false) -> void:
	if badge_dict.is_empty():
		return
	var p: PanelContainer = badge_dict.get("panel", null)
	var l: Label = badge_dict.get("label", null)
	if not p or not is_instance_valid(p):
		return
	if count <= 0:
		p.visible = false
		return
	p.visible = true
	if l and is_instance_valid(l):
		if use_exclamation and count == 1:
			l.text = "!"
		else:
			l.text = "9+" if count > 9 else str(count)

func _init_notif_chime_audio() -> void:
	if _notif_chime_player != null:
		return
	_notif_chime_player = AudioStreamPlayer.new()
	_notif_chime_player.name = "NotifChimePlayer"
	add_child(_notif_chime_player)

	# Sintetizar un tono retro 8-bit GBA corto de 2 notas (C6 -> E6, 0.14s) en memoria
	var sample_rate = 22050
	var dur_sec = 0.14
	var total_samples = int(sample_rate * dur_sec)
	var data = PackedByteArray()
	data.resize(total_samples * 2)
	var half = total_samples / 2
	for i in range(total_samples):
		var t = float(i) / float(sample_rate)
		var freq = 1046.5 if i < half else 1318.5
		var local_i = i if i < half else (i - half)
		var local_len = float(half)
		var env = 1.0 - (float(local_i) / local_len)
		env = clampf(env, 0.0, 1.0)
		# Onda cuadrada suavizada estilo Game Boy Advance
		var phase = fmod(t * freq, 1.0)
		var sq = 1.0 if phase < 0.35 else -1.0
		var sample_f = sq * env * 0.22
		var sample_i = clampi(int(sample_f * 32767.0), -32767, 32767)
		data[i * 2] = sample_i & 0xFF
		data[i * 2 + 1] = (sample_i >> 8) & 0xFF

	_notif_chime_stream = AudioStreamWAV.new()
	_notif_chime_stream.format = AudioStreamWAV.FORMAT_16_BITS
	_notif_chime_stream.mix_rate = sample_rate
	_notif_chime_stream.stereo = false
	_notif_chime_stream.data = data
	_notif_chime_player.stream = _notif_chime_stream

func _play_notif_chime() -> void:
	if not GameData.settings_notif_sound or GameData.settings_sfx_muted:
		return
	if _notif_chime_player and is_instance_valid(_notif_chime_player):
		_notif_chime_player.volume_db = GameData.get_sfx_db() - 4.0
		_notif_chime_player.play()

func _build_notif_toast_ui() -> void:
	if _notif_toast_panel != null:
		return
	_notif_toast_panel = PanelContainer.new()
	_notif_toast_panel.name = "NotifToastOverlay"
	_notif_toast_panel.visible = false
	_notif_toast_panel.z_index = 120
	_notif_toast_panel.anchor_left = 0.0
	_notif_toast_panel.anchor_right = 1.0
	_notif_toast_panel.anchor_top = 0.0
	_notif_toast_panel.anchor_bottom = 0.0
	_notif_toast_panel.offset_left = 12.0
	_notif_toast_panel.offset_right = -12.0
	_notif_toast_panel.offset_top = -90.0
	_notif_toast_panel.offset_bottom = -16.0
	GameData.apply_gba_frame(_notif_toast_panel, "", 10, 8, 0.98)
	add_child(_notif_toast_panel)

	var hb = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 8)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	_notif_toast_panel.add_child(hb)

	var ball = TextureRect.new()
	ball.name = "ToastBallIcon"
	ball.texture = preload("res://assets/ui/menu_pokeball.png")
	ball.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ball.custom_minimum_size = Vector2(24, 24)
	ball.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ball.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ball.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(ball)

	var text_vb = VBoxContainer.new()
	text_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_vb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	text_vb.add_theme_constant_override("separation", 2)
	hb.add_child(text_vb)

	_notif_toast_title_lbl = Label.new()
	_notif_toast_title_lbl.add_theme_font_size_override("font_size", 12)
	_notif_toast_title_lbl.add_theme_color_override("font_color", Color("#FFE066"))
	_notif_toast_title_lbl.clip_text = true
	_notif_toast_title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	text_vb.add_child(_notif_toast_title_lbl)

	_notif_toast_desc_lbl = Label.new()
	_notif_toast_desc_lbl.add_theme_font_size_override("font_size", 11)
	_notif_toast_desc_lbl.add_theme_color_override("font_color", Color(0.94, 0.96, 1.0))
	_notif_toast_desc_lbl.clip_text = true
	_notif_toast_desc_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	text_vb.add_child(_notif_toast_desc_lbl)

	_notif_toast_action_btn = Button.new()
	_notif_toast_action_btn.custom_minimum_size = Vector2(76, 32)
	_notif_toast_action_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_notif_toast_action_btn.add_theme_font_size_override("font_size", 10)
	_notif_toast_action_btn.focus_mode = Control.FOCUS_NONE
	GameData.apply_gba_button_style(_notif_toast_action_btn, Color("#1E8855"), Color("#5EF2A5"))
	_notif_toast_action_btn.pressed.connect(func():
		var cur = _notif_toast_current.duplicate(true)
		_hide_notif_toast(true)
		if not cur.is_empty():
			_execute_notification_action(cur)
	)
	hb.add_child(_notif_toast_action_btn)

	_notif_toast_close_btn = Button.new()
	_notif_toast_close_btn.custom_minimum_size = Vector2(28, 32)
	_notif_toast_close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_notif_toast_close_btn.add_theme_font_size_override("font_size", 11)
	_notif_toast_close_btn.text = "✕"
	_notif_toast_close_btn.focus_mode = Control.FOCUS_NONE
	GameData.apply_gba_button_style(_notif_toast_close_btn, Color("#88262A"), Color("#F26868"))
	_notif_toast_close_btn.pressed.connect(func():
		_hide_notif_toast(false)
	)
	hb.add_child(_notif_toast_close_btn)

	_notif_toast_timer = Timer.new()
	_notif_toast_timer.name = "NotifToastTimer"
	_notif_toast_timer.wait_time = 4.8
	_notif_toast_timer.one_shot = true
	_notif_toast_timer.timeout.connect(func(): _hide_notif_toast(false))
	add_child(_notif_toast_timer)

func _can_show_notif_toast_now() -> bool:
	if not GameData.tutorial_completed and GameData.tutorial_step == 1:
		return false
	var blocking_modals = [
		login_modal,
		_notif_center_modal,
		settings_modal,
		online_lobby_modal,
		online_tourney_modal,
		online_coop_modal,
		online_mode_hub_modal,
		collection_modal,
		shop_modal,
		daily_modal,
		friends_modal,
		team_select_modal,
		campaign_hub_modal,
		campaign_modal,
		profile_modal,
		achievements_modal
	]
	for m in blocking_modals:
		if m and is_instance_valid(m) and m.visible:
			return false
	return true

func _enqueue_notif_toast(item: Dictionary) -> void:
	var nid = str(item.get("id", ""))
	if nid.is_empty() or _notif_toasted_ids.has(nid):
		return
	if not _can_show_notif_toast_now():
		return
	_notif_toasted_ids[nid] = true
	# Limitar cola a 3 avisos para no abrumar
	if _notif_toast_queue.size() >= 3:
		return
	_notif_toast_queue.append(item)
	if not _notif_toast_panel.visible:
		_show_next_notif_toast()

func _show_next_notif_toast() -> void:
	if _notif_toast_queue.is_empty() or not _notif_toast_panel:
		return
	if not _can_show_notif_toast_now():
		_notif_toast_queue.clear()
		return
	_notif_toast_current = _notif_toast_queue.pop_front()
	var urgent = bool(_notif_toast_current.get("urgent", false))
	_notif_toast_frame_key = "gold" if urgent else ""
	GameData.apply_gba_frame(_notif_toast_panel, _notif_toast_frame_key, 10, 8, 0.98)

	_notif_toast_title_lbl.text = str(_notif_toast_current.get("title", "Notification"))
	_notif_toast_desc_lbl.text = str(_notif_toast_current.get("desc", ""))
	var act_lbl = str(_notif_toast_current.get("action_label", ""))
	_notif_toast_action_btn.visible = not act_lbl.is_empty()
	_notif_toast_action_btn.text = act_lbl
	var act_col: Color = _notif_toast_current.get("accent", Color("#22A060"))
	GameData.apply_gba_button_style(_notif_toast_action_btn, act_col, act_col.lightened(0.32))

	_notif_toast_panel.visible = true
	_notif_toast_panel.offset_top = -90.0
	_notif_toast_panel.offset_bottom = -16.0
	if _notif_toast_tween and _notif_toast_tween.is_valid():
		_notif_toast_tween.kill()
	_notif_toast_tween = create_tween().set_parallel(true)
	_notif_toast_tween.tween_property(_notif_toast_panel, "offset_top", 10.0, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_notif_toast_tween.tween_property(_notif_toast_panel, "offset_bottom", 84.0, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_play_notif_chime()
	_notif_toast_timer.start(4.8)

func _hide_notif_toast(clear_queue: bool = false) -> void:
	if _notif_toast_timer:
		_notif_toast_timer.stop()
	if clear_queue:
		_notif_toast_queue.clear()
	if not _notif_toast_panel or not _notif_toast_panel.visible:
		return
	if _notif_toast_tween and _notif_toast_tween.is_valid():
		_notif_toast_tween.kill()
	_notif_toast_tween = create_tween().set_parallel(true)
	_notif_toast_tween.tween_property(_notif_toast_panel, "offset_top", -92.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_notif_toast_tween.tween_property(_notif_toast_panel, "offset_bottom", -18.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_notif_toast_tween.chain().tween_callback(func():
		if is_instance_valid(_notif_toast_panel):
			_notif_toast_panel.visible = false
		_notif_toast_current.clear()
		if not _notif_toast_queue.is_empty():
			_show_next_notif_toast()
	)

func _build_notif_center_modal() -> void:
	if _notif_center_modal != null:
		return
	_notif_center_modal = Control.new()
	_notif_center_modal.name = "NotificationCenterModal"
	_notif_center_modal.visible = false
	_notif_center_modal.z_index = 95
	_notif_center_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_notif_center_modal)

	var dimmer = ColorRect.new()
	dimmer.color = Color(0.03, 0.05, 0.09, 0.80)
	dimmer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_notif_center_modal.add_child(dimmer)

	var margin = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 30)
	margin.add_theme_constant_override("margin_bottom", 30)
	_notif_center_modal.add_child(margin)

	_notif_center_card = PanelContainer.new()
	_notif_center_card.name = "NotifCenterCard"
	_notif_center_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_notif_center_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	GameData.apply_gba_frame(_notif_center_card, "", 12, 10, 0.97)
	margin.add_child(_notif_center_card)

	var root_vb = VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 10)
	_notif_center_card.add_child(root_vb)

	# Header
	var hdr = HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	root_vb.add_child(hdr)

	_notif_center_title_lbl = Label.new()
	_notif_center_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_notif_center_title_lbl.add_theme_font_size_override("font_size", 18)
	_notif_center_title_lbl.add_theme_color_override("font_color", Color("#FFE066"))
	_notif_center_title_lbl.text = "🔔 NOTIFICATIONS"
	hdr.add_child(_notif_center_title_lbl)

	var btn_refresh = Button.new()
	btn_refresh.custom_minimum_size = Vector2(36, 32)
	btn_refresh.text = "🔄"
	btn_refresh.tooltip_text = GameData.tr_text("Refresh", "Actualizar")
	btn_refresh.focus_mode = Control.FOCUS_NONE
	GameData.apply_gba_button_style(btn_refresh, Color("#1E5A8A"), Color("#58B4F8"))
	btn_refresh.pressed.connect(func():
		_refresh_notifications_from_local_state(false)
		_poll_cloud_notifications(false)
	)
	hdr.add_child(btn_refresh)

	var btn_close = Button.new()
	btn_close.custom_minimum_size = Vector2(36, 32)
	btn_close.text = "✕"
	btn_close.focus_mode = Control.FOCUS_NONE
	GameData.apply_gba_button_style(btn_close, Color("#8A262A"), Color("#F26868"))
	btn_close.pressed.connect(func(): _notif_center_modal.visible = false)
	hdr.add_child(btn_close)

	# Filtros
	var filter_row = HBoxContainer.new()
	filter_row.add_theme_constant_override("separation", 6)
	root_vb.add_child(filter_row)
	_notif_filter_btns.clear()
	for f_key in ["ALL", "ONLINE", "SOCIAL", "REWARDS"]:
		var fb = Button.new()
		fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fb.custom_minimum_size = Vector2(0, 28)
		fb.add_theme_font_size_override("font_size", 10)
		fb.focus_mode = Control.FOCUS_NONE
		fb.pressed.connect(func():
			_notif_active_filter = f_key
			_render_notification_center()
		)
		filter_row.add_child(fb)
		_notif_filter_btns[f_key] = fb

	# Lista scrollable
	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vb.add_child(scroll)

	_notif_center_list_vbox = VBoxContainer.new()
	_notif_center_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_notif_center_list_vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(_notif_center_list_vbox)

	_notif_center_empty_lbl = Label.new()
	_notif_center_empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notif_center_empty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_notif_center_empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_notif_center_empty_lbl.add_theme_font_size_override("font_size", 13)
	_notif_center_empty_lbl.add_theme_color_override("font_color", Color(0.72, 0.82, 0.92))
	_notif_center_empty_lbl.custom_minimum_size = Vector2(0, 120)
	_notif_center_list_vbox.add_child(_notif_center_empty_lbl)

	# Footer: Marcar todo como leído
	_notif_center_mark_all_btn = Button.new()
	_notif_center_mark_all_btn.custom_minimum_size = Vector2(0, 38)
	_notif_center_mark_all_btn.add_theme_font_size_override("font_size", 12)
	_notif_center_mark_all_btn.focus_mode = Control.FOCUS_NONE
	GameData.apply_gba_button_style(_notif_center_mark_all_btn, Color("#2E4464"), Color("#78A8D8"))
	_notif_center_mark_all_btn.pressed.connect(_on_mark_all_notifications_read)
	root_vb.add_child(_notif_center_mark_all_btn)

func _open_notification_center() -> void:
	_hide_notif_toast(false)
	_refresh_notifications_from_local_state(false)
	_poll_cloud_notifications(false)
	_render_notification_center()
	if _notif_center_modal:
		_notif_center_modal.visible = true

func _on_mark_all_notifications_read() -> void:
	for it in _notif_items:
		var nid = str(it.get("id", ""))
		if not nid.is_empty():
			_notif_read_ids[nid] = true
			if str(it.get("type", "")) == "shop_pack":
				_notif_dismissed_shop_session = true
	_update_all_notification_badges()
	_render_notification_center()

func _render_notification_center() -> void:
	if not _notif_center_list_vbox:
		return
	var is_es = GameData.is_spanish()
	var unread_total = _get_unread_notifications_count()
	if _notif_center_title_lbl:
		_notif_center_title_lbl.text = ("🔔 NOTIFICACIONES (%d)" if is_es else "🔔 NOTIFICATIONS (%d)") % _notif_items.size()
	if _notif_center_mark_all_btn:
		_notif_center_mark_all_btn.text = "✓ MARCAR TODO COMO LEÍDO" if is_es else "✓ MARK ALL AS READ"
		_notif_center_mark_all_btn.disabled = (unread_total == 0)

	var filter_meta = {
		"ALL":     {"en": "ALL",     "es": "TODAS",   "col": Color("#8A3428")},
		"ONLINE":  {"en": "ONLINE",  "es": "ONLINE",  "col": Color("#1E5A8A")},
		"SOCIAL":  {"en": "SOCIAL",  "es": "SOCIAL",  "col": Color("#1E7854")},
		"REWARDS": {"en": "REWARDS", "es": "PREMIOS", "col": Color("#8A621A")}
	}
	for f_key in filter_meta.keys():
		var fb: Button = _notif_filter_btns.get(f_key, null)
		if not fb:
			continue
		var meta = filter_meta[f_key]
		var cnt = 0
		for it in _notif_items:
			if f_key == "ALL" or str(it.get("category", "")) == f_key:
				cnt += 1
		var base_lbl = str(meta["es" if is_es else "en"])
		fb.text = ("%s (%d)" % [base_lbl, cnt]) if cnt > 0 else base_lbl
		var is_act = (_notif_active_filter == f_key)
		var col: Color = meta["col"] if is_act else Color("#243248")
		GameData.apply_gba_button_style(fb, col, col.lightened(0.38 if is_act else 0.16))

	# Limpiar tarjetas previas (conservando _notif_center_empty_lbl)
	for child in _notif_center_list_vbox.get_children():
		if child != _notif_center_empty_lbl:
			child.queue_free()

	var filtered: Array[Dictionary] = []
	for it in _notif_items:
		if _notif_active_filter == "ALL" or str(it.get("category", "")) == _notif_active_filter:
			filtered.append(it)

	if filtered.is_empty():
		_notif_center_empty_lbl.visible = true
		_notif_center_empty_lbl.text = (
			"✨ ¡Todo al día!\nNo tienes notificaciones pendientes en esta categoría." if is_es
			else "✨ You're all caught up!\nNo pending notifications in this category."
		)
		return

	_notif_center_empty_lbl.visible = false
	for it in filtered:
		var nid = str(it.get("id", ""))
		var is_read = _notif_read_ids.has(nid)
		var accent: Color = it.get("accent", Color("#58B4F8"))

		var card = PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var csb = StyleBoxFlat.new()
		csb.bg_color = accent.darkened(0.76).lerp(Color(0.08, 0.12, 0.18), 0.35)
		csb.bg_color.a = 0.72 if is_read else 0.96
		csb.border_color = accent.darkened(0.35) if is_read else accent
		csb.set_border_width_all(2)
		csb.set_corner_radius_all(6)
		csb.content_margin_left = 10
		csb.content_margin_right = 10
		csb.content_margin_top = 8
		csb.content_margin_bottom = 8
		card.add_theme_stylebox_override("panel", csb)

		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		card.add_child(row)

		var left_vb = VBoxContainer.new()
		left_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		left_vb.add_theme_constant_override("separation", 3)
		row.add_child(left_vb)

		var title_row = HBoxContainer.new()
		title_row.add_theme_constant_override("separation", 6)
		left_vb.add_child(title_row)

		if not is_read:
			var dot = Label.new()
			dot.text = "●"
			dot.add_theme_font_size_override("font_size", 10)
			dot.add_theme_color_override("font_color", Color("#FF4048"))
			title_row.add_child(dot)

		var t_lbl = Label.new()
		t_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t_lbl.add_theme_font_size_override("font_size", 12)
		t_lbl.add_theme_color_override("font_color", accent.lightened(0.28) if not is_read else Color(0.72, 0.78, 0.86))
		t_lbl.text = "[%s] %s" % [str(it.get("tag", "INFO")), str(it.get("title", ""))]
		t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title_row.add_child(t_lbl)

		var d_lbl = Label.new()
		d_lbl.add_theme_font_size_override("font_size", 11)
		d_lbl.add_theme_color_override("font_color", Color(0.90, 0.94, 0.98) if not is_read else Color(0.68, 0.74, 0.82))
		d_lbl.text = str(it.get("desc", ""))
		d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		left_vb.add_child(d_lbl)

		var act_text = str(it.get("action_label", ""))
		if not act_text.is_empty():
			var act_btn = Button.new()
			act_btn.custom_minimum_size = Vector2(84, 34)
			act_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			act_btn.add_theme_font_size_override("font_size", 10)
			act_btn.text = act_text
			act_btn.focus_mode = Control.FOCUS_NONE
			GameData.apply_gba_button_style(act_btn, accent, accent.lightened(0.32))
			var item_copy = it.duplicate(true)
			act_btn.pressed.connect(func():
				_execute_notification_action(item_copy)
			)
			row.add_child(act_btn)

		_notif_center_list_vbox.add_child(card)

func _setup_settings_scroll_and_notif_panel() -> void:
	var settings_box = get_node_or_null("SettingsModal/SettingsBox")
	if not settings_box or settings_box.get_node_or_null("SettingsScroll") != null:
		return

	# Envolver los paneles centrales en un ScrollContainer para que nunca se recorte en pantallas portrait
	var scroll = ScrollContainer.new()
	scroll.name = "SettingsScroll"
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	var scroll_vb = VBoxContainer.new()
	scroll_vb.name = "SettingsScrollVBox"
	scroll_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_vb.add_theme_constant_override("separation", 10)
	scroll.add_child(scroll_vb)

	var title_node = settings_box.get_node_or_null("SettingsTitle")
	var close_node = settings_box.get_node_or_null("BtnCloseSettings")
	var panels_to_move: Array[Node] = []
	for child in settings_box.get_children():
		if child != title_node and child != close_node:
			panels_to_move.append(child)

	settings_box.add_child(scroll)
	if title_node:
		settings_box.move_child(scroll, title_node.get_index() + 1)
	for p in panels_to_move:
		p.reparent(scroll_vb, false)

	# Crear el panel de Preferencias de Notificaciones debajo de GbaFramePanel
	_notif_settings_panel = PanelContainer.new()
	_notif_settings_panel.name = "NotifSettingsPanel"
	GameData.apply_gba_frame(_notif_settings_panel, "", 12, 8, 0.97)

	var n_vb = VBoxContainer.new()
	n_vb.add_theme_constant_override("separation", 6)
	_notif_settings_panel.add_child(n_vb)

	_notif_settings_header_lbl = Label.new()
	_notif_settings_header_lbl.add_theme_font_size_override("font_size", 12)
	_notif_settings_header_lbl.add_theme_color_override("font_color", Color(1, 0.85, 0.3, 1))
	n_vb.add_child(_notif_settings_header_lbl)

	var toggle_specs = [
		{"key": "invites", "en": "⚔️ Battle Invites", "es": "⚔️ Invitaciones a Combate"},
		{"key": "friends", "en": "🤝 Friend Requests", "es": "🤝 Solicitudes de Amigos"},
		{"key": "daily",   "en": "🎁 Daily & Missions", "es": "🎁 Diarias y Misiones"},
		{"key": "events",  "en": "🏆 Tourney, Achievements & Shop", "es": "🏆 Torneos, Logros y Tienda"},
		{"key": "sound",   "en": "🔊 GBA Alert Sound", "es": "🔊 Sonido de Alerta GBA"}
	]
	_notif_settings_toggles.clear()
	for spec in toggle_specs:
		var t_key = str(spec["key"])
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		n_vb.add_child(row)

		var lbl = Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", Color(0.92, 0.95, 0.99))
		row.add_child(lbl)

		var t_btn = Button.new()
		t_btn.custom_minimum_size = Vector2(60, 26)
		t_btn.add_theme_font_size_override("font_size", 10)
		t_btn.focus_mode = Control.FOCUS_NONE
		t_btn.pressed.connect(func():
			_toggle_notif_pref(t_key)
		)
		row.add_child(t_btn)
		_notif_settings_toggles[t_key] = {"btn": t_btn, "lbl": lbl, "en": spec["en"], "es": spec["es"]}

	scroll_vb.add_child(_notif_settings_panel)
	var gba_p = scroll_vb.get_node_or_null("GbaFramePanel")
	if gba_p:
		scroll_vb.move_child(_notif_settings_panel, gba_p.get_index() + 1)
	_refresh_notif_settings_ui()

func _get_notif_pref(pref_key: String) -> bool:
	match pref_key:
		"invites": return GameData.settings_notif_invites
		"friends": return GameData.settings_notif_friends
		"daily":   return GameData.settings_notif_daily
		"events":  return GameData.settings_notif_events
		"sound":   return GameData.settings_notif_sound
	return true

func _toggle_notif_pref(pref_key: String) -> void:
	match pref_key:
		"invites": GameData.settings_notif_invites = not GameData.settings_notif_invites
		"friends": GameData.settings_notif_friends = not GameData.settings_notif_friends
		"daily":   GameData.settings_notif_daily = not GameData.settings_notif_daily
		"events":  GameData.settings_notif_events = not GameData.settings_notif_events
		"sound":
			GameData.settings_notif_sound = not GameData.settings_notif_sound
			if GameData.settings_notif_sound:
				_play_notif_chime()
	GameData.save_profile(true, false)
	_refresh_notif_settings_ui()
	_refresh_notifications_from_local_state(false)

func _refresh_notif_settings_ui() -> void:
	var is_es = GameData.is_spanish()
	if _notif_settings_header_lbl and is_instance_valid(_notif_settings_header_lbl):
		_notif_settings_header_lbl.text = "🔔 NOTIFICACIONES" if is_es else "🔔 NOTIFICATIONS"
	if btn_notifications and is_instance_valid(btn_notifications):
		btn_notifications.tooltip_text = "Notificaciones" if is_es else "Notifications"
	for t_key in _notif_settings_toggles.keys():
		var info = _notif_settings_toggles[t_key]
		var lbl: Label = info["lbl"]
		var btn: Button = info["btn"]
		if lbl and is_instance_valid(lbl):
			lbl.text = str(info["es" if is_es else "en"])
		if btn and is_instance_valid(btn):
			var is_on = _get_notif_pref(t_key)
			btn.text = "ON" if is_on else "OFF"
			if is_on:
				GameData.apply_gba_button_style(btn, Color("#1E8855"), Color("#5EF2A5"))
			else:
				GameData.apply_gba_button_style(btn, Color("#5A2C34"), Color("#B86872"))

func _on_notif_poll_timeout() -> void:
	if not is_inside_tree():
		return
	if login_modal and login_modal.visible:
		return
	_refresh_notifications_from_local_state(true)
	_poll_cloud_notifications(true)

func _poll_cloud_notifications(allow_toast: bool = true) -> void:
	if _notif_cloud_poll_in_flight:
		return
	if not GameData.profile_is_logged_in and GameData.profile_email.strip_edges().is_empty():
		return
	if not GameData.settings_notif_invites and not GameData.settings_notif_friends:
		return
	_notif_cloud_poll_in_flight = true
	var my_email = GameData.profile_email if GameData else ""

	# 1. Consultar salas de amigos / retos directos
	if GameData.settings_notif_invites:
		CloudSync.fetch_friend_rooms(GameData.player_friends, my_email, func(success: bool, data: Dictionary, _msg: String):
			_notif_cloud_poll_in_flight = false
			if not is_instance_valid(self) or not is_inside_tree():
				return
			if success:
				_notif_cloud_invites = data.get("direct_invites", [])
				_notif_cloud_friend_rooms = data.get("friend_rooms", [])
				_refresh_notifications_from_local_state(allow_toast)
		)
	else:
		_notif_cloud_poll_in_flight = false

	# 2. Consultar nuevos entrenadores que te agregaron como amigo
	if GameData.settings_notif_friends:
		CloudSync.fetch_incoming_friend_additions(func(success: bool, incoming: Array, _msg: String):
			if not is_instance_valid(self) or not is_inside_tree():
				return
			if success:
				_notif_cloud_incoming_friends.clear()
				for inc in incoming:
					var k = str(inc.get("email", inc.get("id", inc.get("alias", "")))).to_lower()
					var is_already = GameData.is_friend(inc.get("email", "")) or GameData.is_friend(inc.get("id", "")) or GameData.is_friend(inc.get("alias", ""))
					if not dismissed_friend_notices.has(k) and not is_already:
						_notif_cloud_incoming_friends.append(inc)
				_refresh_notifications_from_local_state(allow_toast)
		)

func _check_update_silently_for_notifications() -> void:
	if _notif_silent_update_checked or not GameData.settings_notif_events:
		return
	_notif_silent_update_checked = true
	var http = HTTPRequest.new()
	http.name = "SilentUpdateNotifHTTP"
	add_child(http)
	http.request_completed.connect(func(result: int, response_code: int, _h: PackedStringArray, body: PackedByteArray):
		if is_instance_valid(http):
			http.queue_free()
		if not is_instance_valid(self) or not is_inside_tree():
			return
		if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
			return
		var json = JSON.new()
		if json.parse(body.get_string_from_utf8()) != OK or not (json.data is Dictionary):
			return
		var rel: Dictionary = json.data
		var tag_name = str(rel.get("tag_name", "")).strip_edges()
		if not tag_name.is_empty() and _compare_versions(tag_name, GameData.GAME_VERSION) > 0:
			_notif_update_release_data = rel
			_refresh_notifications_from_local_state(true)
	)
	var url = "https://api.github.com/repos/yodef/PKMN-Battle-Frontier/releases/latest"
	var headers = ["User-Agent: PKMN-Battle-Frontier-App", "Accept: application/vnd.github.v3+json"]
	if http.request(url, headers) != OK:
		http.queue_free()

func _refresh_notifications_from_local_state(allow_toast: bool = false) -> void:
	var is_es = GameData.is_spanish()
	var next_items: Array[Dictionary] = []

	# 1. INVITACIONES DIRECTAS A COMBATE (Prioridad máxima)
	if GameData.settings_notif_invites:
		for inv in _notif_cloud_invites:
			var r_code = str(inv.get("room_code", ""))
			var h_name = str(inv.get("host_name", "Friend"))
			if r_code.is_empty():
				continue
			next_items.append({
				"id": "invite_" + r_code,
				"type": "battle_invite",
				"category": "ONLINE",
				"tag": "COMBATE" if is_es else "BATTLE",
				"title": ("¡Invitación de %s!" if is_es else "Battle Invite from %s!") % h_name,
				"desc": ("Te reta en sala privada #%s" if is_es else "Challenges you in Room #%s") % r_code,
				"action_label": "UNIRSE" if is_es else "JOIN",
				"accent": Color("#38B6FF"),
				"urgent": true,
				"payload": {"room_code": r_code}
			})

		for room in _notif_cloud_friend_rooms:
			var r_code = str(room.get("room_code", ""))
			var h_name = str(room.get("host_name", "Friend"))
			if r_code.is_empty():
				continue
			# Evitar duplicar si ya está como invitación directa
			var dup = false
			for existing in next_items:
				if str(existing.get("id", "")) == "invite_" + r_code:
					dup = true
					break
			if dup:
				continue
			next_items.append({
				"id": "friend_room_" + r_code,
				"type": "friend_room",
				"category": "ONLINE",
				"tag": "SALA" if is_es else "ROOM",
				"title": ("%s abrió una sala" if is_es else "%s opened a room") % h_name,
				"desc": ("Sala #%s esperando rival" if is_es else "Room #%s waiting for rival") % r_code,
				"action_label": "UNIRSE" if is_es else "JOIN",
				"accent": Color("#3898E8"),
				"urgent": false,
				"payload": {"room_code": r_code}
			})

	# 2. TORNEO ONLINE ACTIVO / RONDA LISTA
	if GameData.settings_notif_events and not OnlineManager.tourney_code.is_empty():
		var t_code = OnlineManager.tourney_code
		next_items.append({
			"id": "tourney_active_" + t_code,
			"type": "tourney_ready",
			"category": "ONLINE",
			"tag": "TORNEO" if is_es else "TOURNEY",
			"title": "Torneo Online activo" if is_es else "Online Tourney Active",
			"desc": ("Sala #%s en curso — revisa tu ronda" if is_es else "Room #%s live — check your bracket") % t_code,
			"action_label": "IR A SALA" if is_es else "OPEN",
			"accent": Color("#B678F5"),
			"urgent": true,
			"payload": {"tourney_code": t_code}
		})

	# 3. SOLICITUDES / TE AGREGARON A AMIGOS
	if GameData.settings_notif_friends:
		var merged_friends: Array = []
		var seen_f: Dictionary = {}
		for inc in _notif_cloud_incoming_friends:
			var fk = str(inc.get("email", inc.get("id", inc.get("alias", "")))).to_lower()
			if not fk.is_empty() and not seen_f.has(fk) and not dismissed_friend_notices.has(fk):
				seen_f[fk] = true
				merged_friends.append(inc)
		for inc in pending_incoming_friends:
			var fk = str(inc.get("email", inc.get("id", inc.get("alias", "")))).to_lower()
			if not fk.is_empty() and not seen_f.has(fk) and not dismissed_friend_notices.has(fk):
				seen_f[fk] = true
				merged_friends.append(inc)
		for inc in merged_friends:
			var alias = str(inc.get("alias", "Trainer"))
			var fk = str(inc.get("email", inc.get("id", alias))).to_lower()
			next_items.append({
				"id": "friend_add_" + fk,
				"type": "friend_added",
				"category": "SOCIAL",
				"tag": "AMIGO" if is_es else "FRIEND",
				"title": ("%s te agregó" if is_es else "%s added you") % alias,
				"desc": "¿Quieres agregarlo de vuelta a tus amigos?" if is_es else "Add them back to challenge anytime!",
				"action_label": "AGREGAR" if is_es else "ADD BACK",
				"accent": Color("#38C878"),
				"urgent": false,
				"payload": inc.duplicate(true)
			})

	# 4. RECOMPENSA DIARIA, MISIONES Y COFRE BONUS
	if GameData.settings_notif_daily:
		GameData.check_and_update_daily_system()
		if not GameData.daily_login_claimed_today:
			var streak_day = GameData.daily_login_streak
			var rew_lbl = "🎁"
			for entry in GameData.DAILY_LOGIN_CALENDAR:
				if int(entry.get("day", 0)) == streak_day:
					rew_lbl = str(entry.get("label", "🎁"))
					break
			next_items.append({
				"id": "daily_login_" + Time.get_date_string_from_system(),
				"type": "daily_login",
				"category": "REWARDS",
				"tag": "DIARIA" if is_es else "DAILY",
				"title": ("¡Recompensa Día %d lista!" if is_es else "Day %d Login Reward Ready!") % streak_day,
				"desc": ("Reclama hoy: %s" if is_es else "Claim today: %s") % rew_lbl,
				"action_label": "RECLAMAR" if is_es else "CLAIM",
				"accent": Color("#F5C238"),
				"urgent": false,
				"payload": {}
			})

		var uncl_m = GameData.get_unclaimed_daily_missions_count()
		if uncl_m > 0:
			next_items.append({
				"id": "daily_missions_%s_%d" % [GameData.daily_missions_date, uncl_m],
				"type": "daily_mission",
				"category": "REWARDS",
				"tag": "MISIÓN" if is_es else "MISSION",
				"title": ("¡%d misión(es) completada(s)!" if is_es else "%d Mission(s) Completed!") % uncl_m,
				"desc": "Cobra tus diamantes en Misiones Diarias." if is_es else "Collect your Diamonds in Daily Missions.",
				"action_label": "COBRAR" if is_es else "COLLECT",
				"accent": Color("#F08838"),
				"urgent": false,
				"payload": {}
			})

		if GameData.is_daily_bonus_chest_ready():
			next_items.append({
				"id": "daily_chest_" + GameData.daily_missions_date,
				"type": "daily_chest",
				"category": "REWARDS",
				"tag": "COFRE" if is_es else "CHEST",
				"title": "¡Cofre Bonus Diario listo!" if is_es else "Daily Bonus Chest Ready!",
				"desc": "Completaste las 3 misiones — abre tu cofre." if is_es else "All 3 missions done — open your bonus chest.",
				"action_label": "ABRIR" if is_es else "OPEN",
				"accent": Color("#FFD040"),
				"urgent": false,
				"payload": {}
			})

	# 5. LOGROS DESBLOQUEADOS SIN VER / RECLAMAR
	if GameData.settings_notif_events and GameData.pending_achievement_notifications.size() > 0:
		var ach_cnt = GameData.pending_achievement_notifications.size()
		var first_ach = GameData.get_achievement_def(GameData.pending_achievement_notifications[0])
		var ach_name = str(first_ach.get("title", "Achievement"))
		next_items.append({
			"id": "achievements_pending_%d_%s" % [ach_cnt, GameData.pending_achievement_notifications[0]],
			"type": "achievement",
			"category": "REWARDS",
			"tag": "LOGRO" if is_es else "TROPHY",
			"title": ("¡Logro desbloqueado! (%d)" if is_es else "Achievement Unlocked! (%d)") % ach_cnt,
			"desc": ach_name,
			"action_label": "VER" if is_es else "VIEW",
			"accent": Color("#F6C238"),
			"urgent": false,
			"payload": {}
		})

	# 6. SOBRE DISPONIBLE EN POKÉMART (1 aviso suave por sesión)
	if GameData.settings_notif_events and not _notif_dismissed_shop_session and GameData.player_diamonds >= BOOSTER_PACK_COST:
		next_items.append({
			"id": "shop_pack_ready",
			"type": "shop_pack",
			"category": "REWARDS",
			"tag": "TIENDA" if is_es else "SHOP",
			"title": "¡Sobre disponible en PokéMart!" if is_es else "Booster Pack Available!",
			"desc": ("Tienes 💎 %d Diamantes para abrir sobres." if is_es else "You have 💎 %d Diamonds to open packs.") % GameData.player_diamonds,
			"action_label": "TIENDA" if is_es else "SHOP",
			"accent": Color("#40C4FF"),
			"urgent": false,
			"payload": {}
		})

	# 7. NUEVA ACTUALIZACIÓN EN GITHUB
	if GameData.settings_notif_events and not _notif_update_release_data.is_empty():
		var tag_v = str(_notif_update_release_data.get("tag_name", ""))
		next_items.append({
			"id": "update_available_" + tag_v,
			"type": "update_available",
			"category": "ONLINE",
			"tag": "UPDATE",
			"title": ("Nueva versión %s disponible" if is_es else "New Update %s Available") % tag_v,
			"desc": ("Instalada: %s — actualiza para novedades." if is_es else "Installed: %s — tap to view changelog.") % GameData.GAME_VERSION,
			"action_label": "ACTUALIZAR" if is_es else "UPDATE",
			"accent": Color("#60D8FF"),
			"urgent": false,
			"payload": _notif_update_release_data.duplicate(true)
		})

	_notif_items = next_items
	_update_all_notification_badges()
	if _notif_center_modal and _notif_center_modal.visible:
		_render_notification_center()

	# Lanzar toasts para avisos nuevos no leídos (priorizando invitaciones y amigos)
	if allow_toast:
		for it in _notif_items:
			var nid = str(it.get("id", ""))
			if _notif_read_ids.has(nid):
				continue
			var it_type = str(it.get("type", ""))
			# Evitar lanzar toast invasivo por tienda (se queda discreto en bandeja y badge)
			if it_type == "shop_pack":
				continue
			_enqueue_notif_toast(it)

func _get_unread_notifications_count() -> int:
	var c = 0
	for it in _notif_items:
		if not _notif_read_ids.has(str(it.get("id", ""))):
			c += 1
	return c

func _update_all_notification_badges() -> void:
	var unread = _get_unread_notifications_count()
	_set_badge_value({"panel": _notif_bell_badge, "label": _notif_bell_badge_lbl}, unread, false)

	var daily_cnt = GameData.get_daily_pending_count() if GameData.settings_notif_daily else 0
	_set_badge_value(_lobby_btn_badges.get("daily", {}), daily_cnt, true)

	var friends_cnt = 0
	if GameData.settings_notif_friends:
		for it in _notif_items:
			if str(it.get("type", "")) == "friend_added" and not _notif_read_ids.has(str(it.get("id", ""))):
				friends_cnt += 1
	_set_badge_value(_lobby_btn_badges.get("friends", {}), friends_cnt, false)

	var online_cnt = 0
	for it in _notif_items:
		var t = str(it.get("type", ""))
		if t in ["battle_invite", "friend_room", "tourney_ready"] and not _notif_read_ids.has(str(it.get("id", ""))):
			online_cnt += 1
	_set_badge_value(_lobby_btn_badges.get("online", {}), online_cnt, false)

	var ach_cnt = GameData.pending_achievement_notifications.size() if GameData.settings_notif_events else 0
	_set_badge_value(_lobby_btn_badges.get("achievements", {}), ach_cnt, false)

	var shop_ready = 1 if (GameData.settings_notif_events and not _notif_dismissed_shop_session and GameData.player_diamonds >= BOOSTER_PACK_COST and not _notif_read_ids.has("shop_pack_ready")) else 0
	_set_badge_value(_lobby_btn_badges.get("shop", {}), shop_ready, true)

func _execute_notification_action(item: Dictionary) -> void:
	var nid = str(item.get("id", ""))
	if not nid.is_empty():
		_notif_read_ids[nid] = true
	if _notif_center_modal:
		_notif_center_modal.visible = false

	var it_type = str(item.get("type", ""))
	var payload: Dictionary = item.get("payload", {})
	match it_type:
		"battle_invite", "friend_room":
			var r_code = str(payload.get("room_code", ""))
			if not r_code.is_empty():
				_join_friend_room(r_code)
		"tourney_ready":
			_open_online_tourney_modal()
		"friend_added":
			var alias = str(payload.get("alias", "Trainer"))
			var email = str(payload.get("email", ""))
			var p_id = str(payload.get("id", ""))
			var act_val = str(payload.get("last_activity_at", ""))
			GameData.add_friend(alias, email, p_id, act_val)
			_remove_pending_incoming_friend(email, p_id, alias)
			var fk = str(payload.get("email", payload.get("id", alias))).to_lower()
			dismissed_friend_notices[fk] = true
			_open_friends_modal()
		"daily_login", "daily_mission", "daily_chest":
			_on_daily_missions_pressed()
		"achievement":
			_open_achievements_modal()
		"shop_pack":
			_notif_dismissed_shop_session = true
			_on_shop_pressed()
		"update_available":
			if not payload.is_empty():
				_show_update_modal(payload)
	_refresh_notifications_from_local_state(false)
