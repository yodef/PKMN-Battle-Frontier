extends Control
class_name TrainerGuideUI

# ==============================================================================
#  BILINGUAL (EN/ES) TRAINER'S GUIDE MODAL (GBA THEME — 5 REFERENCE TABS)
#  Accessible anytime from Settings so players can review all systems cleanly.
# ==============================================================================

signal request_replay_tutorial

const _UIStyle = preload("res://scripts/ui_style.gd")

const TABS: Array[Dictionary] = [
	{"id": "combat",   "icon": "⚔️", "en": "Combat",    "es": "Combate"},
	{"id": "economy",  "icon": "💰", "en": "Economy",   "es": "Monedas"},
	{"id": "upgrades", "icon": "⏫", "en": "Upgrades",  "es": "Mejoras"},
	{"id": "camp",     "icon": "⛺", "en": "Campaigns", "es": "Campañas"},
	{"id": "online",   "icon": "🌐", "en": "Online 2v2","es": "Online 2v2"}
]

var _panel: PanelContainer
var _title_lbl: Label
var _tab_btns: Dictionary = {}
var _body_rtl: RichTextLabel
var _btn_replay: Button
var _btn_close: Button
var _active_tab: String = "combat"

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	_refresh_ui()

func open_guide(initial_tab: String = "combat") -> void:
	_active_tab = initial_tab
	visible = true
	_refresh_ui()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.04, 0.08, 0.88)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	add_child(margin)

	_panel = PanelContainer.new()
	_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	GameData.apply_gba_frame(_panel, "", 14, 12, 0.97)
	margin.add_child(_panel)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 8)
	_panel.add_child(vb)

	# Header
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 6)
	vb.add_child(hdr)

	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.add_theme_font_size_override("font_size", 15)
	_title_lbl.add_theme_color_override("font_color", Color("#FACC15"))
	hdr.add_child(_title_lbl)

	var x_btn := Button.new()
	x_btn.text = "✕"
	x_btn.custom_minimum_size = Vector2(36, 30)
	GameData.apply_gba_button_style(x_btn, Color("#882828"), Color("#F47878"))
	x_btn.pressed.connect(func(): visible = false)
	hdr.add_child(x_btn)

	# 5 Tabs (2 clean rows: 3 + 2)
	var row1 := HBoxContainer.new()
	row1.add_theme_constant_override("separation", 4)
	vb.add_child(row1)
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 4)
	vb.add_child(row2)

	for i in range(TABS.size()):
		var t: Dictionary = TABS[i]
		var tid: String = t["id"]
		var tb := Button.new()
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size = Vector2(0, 30)
		tb.add_theme_font_size_override("font_size", 10)
		tb.pressed.connect(func():
			_active_tab = tid
			_refresh_ui()
		)
		_tab_btns[tid] = tb
		if i < 3:
			row1.add_child(tb)
		else:
			row2.add_child(tb)

	# Scrollable RichText Body
	var content_panel := PanelContainer.new()
	content_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_panel.add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.06, 0.09, 0.15, 0.96), Color("#334155"), 8, 1, 10, 10))
	vb.add_child(content_panel)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 260)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content_panel.add_child(scroll)

	_body_rtl = RichTextLabel.new()
	_body_rtl.bbcode_enabled = true
	_body_rtl.fit_content = true
	_body_rtl.scroll_active = false
	_body_rtl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body_rtl.add_theme_font_size_override("normal_font_size", 12)
	_body_rtl.add_theme_color_override("default_color", Color("#E2E8F0"))
	scroll.add_child(_body_rtl)

	# Bottom Actions (Replay Tutorial + Close)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	vb.add_child(foot)

	_btn_replay = Button.new()
	_btn_replay.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_replay.custom_minimum_size = Vector2(0, 36)
	_btn_replay.add_theme_font_size_override("font_size", 11)
	GameData.apply_gba_button_style(_btn_replay, Color("#245E8A"), Color("#60B8F8"))
	_btn_replay.pressed.connect(func():
		visible = false
		request_replay_tutorial.emit()
	)
	foot.add_child(_btn_replay)

	_btn_close = Button.new()
	_btn_close.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_close.custom_minimum_size = Vector2(0, 36)
	_btn_close.add_theme_font_size_override("font_size", 11)
	GameData.apply_gba_button_style(_btn_close, Color("#24884E"), Color("#78F0A8"))
	_btn_close.pressed.connect(func(): visible = false)
	foot.add_child(_btn_close)

func _get_tab_text(tab_id: String, is_es: bool) -> String:
	match tab_id:
		"economy":
			if is_es:
				return (
					"[color=gold][b]💰 Las 3 Monedas del Juego[/b][/color]\n" +
					"• [b]💎 Diamantes:[/b] Abren Sobres de Cartas regionales/generales y permiten comprar paquetes de Oro en la Tienda (230 G / 1,200 G / 2,500 G).\n" +
					"• [b]💰 Oro (G):[/b] Moneda unificada para objetos de campaña, Piedras Evolutivas, Mejoras de Carta, Mentas y Pokébolas de captura.\n" +
					"• [b]🍬 Rare Candies:[/b] Se obtienen reciclando copias repetidas y fabrican cartas Common–Epic en la [b]🔮 Tienda Oculta[/b]. También puedes canjear [b]400 🍬 → 1 🍃 Menta[/b] o [b]500 🍬 → 1 ✨ Sobre Especial[/b] (última carta garantizada 85% Epic / 15% Legendary).\n\n" +
					"[color=#38BDF8][b]📦 Sobres, Legendarios (1%) y Captura Extra[/b][/color]\n" +
					"• Todos los sobres usan tasas exactas por rareza: [b]Common 43% · Uncommon 30% · Rare 18% · Epic 8% · Legendary 1.0%[/b].\n" +
					"• [b]✨ Protección Legendaria:[/b] Si abres 35 sobres sin Legendario, el [b]sobre #36 garantiza 1 Legendario[/b]. Además, si sale un Legendario del que ya tienes [b]≥2 copias[/b], hay [b]65% de probabilidad[/b] de cambiarlo por uno aún no desbloqueado de esa región.\n" +
					"• Los [b]Legendarios[/b] y cartas de [b]Jefe/Evento[/b] no se fabrican en la Tienda Oculta: se consiguen en Sobres o Eventos.\n" +
					"• [b]🔴 Captura de Copia Extra:[/b] Cada vez que te sale un Pokémon NUEVO en un sobre, puedes lanzar Pokébolas ([b]3 / 7 / 15 G[/b]) con aro de precisión (+5%/+15%/+25%) para ganar [b]+1 copia extra[/b] sin arriesgar tu carta original."
				)
			return (
				"[color=gold][b]💰 The 3 Game Currencies[/b][/color]\n" +
				"• [b]💎 Diamonds:[/b] Open regional/overall Booster Packs or exchange for Gold packs in the Shop (230 G / 1,200 G / 2,500 G).\n" +
				"• [b]💰 Gold (G):[/b] Unified currency for campaign items, Evolution Stones, Card Upgrades, Mints, and Capture Poké Balls.\n" +
				"• [b]🍬 Rare Candies:[/b] Earned by recycling duplicate copies → craft Common–Epic cards in the [b]🔮 Hidden Shop[/b], or exchange [b]400 🍬 → 1 🍃 Mint[/b] and [b]500 🍬 → 1 ✨ Special Pack[/b] (final card guaranteed 85% Epic / 15% Legendary).\n\n" +
				"[color=#38BDF8][b]📦 Booster Packs, Legendaries (1%) & Bonus Capture[/b][/color]\n" +
				"• Every Booster Pack uses exact tier odds: [b]Common 43% · Uncommon 30% · Rare 18% · Epic 8% · Legendary 1.0%[/b].\n" +
				"• [b]✨ Legendary Protection:[/b] After 35 packs without a Legendary, [b]pack #36 guarantees 1 Legendary[/b]. Also, pulling a Legendary you already own [b]≥2 copies[/b] of has a [b]65% chance[/b] to reroll into an unowned Legendary from that region.\n" +
				"• [b]Legendaries[/b] and [b]Boss/Event cards[/b] cannot be crafted in the Hidden Shop — earn them from Booster Packs or Events.\n" +
				"• [b]🔴 Bonus Extra Copy Capture:[/b] Pulling any NEW Pokémon from a pack triggers an optional capture minigame ([b]3 / 7 / 15 G[/b] Poké Balls + timing ring bonus up to +25%) to earn [b]+1 extra copy[/b] while always keeping your original pull."
			)
		"upgrades":
			if is_es:
				return (
					"[color=gold][b]⏫ Mejoras de Carta y Copias Repetidas[/b][/color]\n" +
					"• Abre cualquier carta desbloqueada en tu [b]📖 Pokédex[/b] para subir su nivel con Oro (G). ¡La mejora se comparte con [b]toda su línea evolutiva[/b]!\n" +
					"• [b]Cartas Normales (Lv. 1–10):[/b] los saltos [b]Lv. 3→4, Lv. 6→7 y Lv. 9→10[/b] piden copias repetidas de cada fase de la cadena ([b]Básico → Fase 1 → Fase 2[/b]; en líneas de 2 fases, Fase 1 se repite en Lv. 7 y 10). La cantidad depende de la rareza de esa fase: [b]Common 3× · Uncommon 2× · Rare 2× (Básico) / 1× (Evol.) · Epic/Legendary 1×[/b].\n" +
					"• [b]Cartas Legendarias (Lv. 1–5):[/b] tienen tope en Lv. 5, así que solo requieren [b]1 copia repetida en Lv. 3→4[/b] (eventos únicos como Red Gyarados no requieren copias).\n" +
					"• [b]Stock seguro:[/b] mejorar o reciclar nunca baja tu carta por debajo de [b]x1[/b].\n\n" +
					"[color=#4ADE80][b]🍃 Naturalezas y Mentas (500 G)[/b][/color]\n" +
					"• Personaliza la Naturaleza de una línea evolutiva para potenciar una estadística [b]+10%[/b] (y su crecimiento por nivel) a cambio de [b]-10%[/b] en otra.\n" +
					"• 💡 [i]Consejo:[/i] Antes de pulsar 'Reciclar todos' en la Tienda, guarda copias de tus líneas favoritas para subirlas a Lv. 4 / 7 / 10."
				)
			return (
				"[color=gold][b]⏫ Card Upgrades & Duplicate Copies[/b][/color]\n" +
				"• Open any unlocked card in your [b]📖 Pokédex[/b] to level it up with Gold (G). Upgrades are shared across the [b]entire evolution line[/b]!\n" +
				"• [b]Normal Cards (Lv. 1–10):[/b] breakthroughs at [b]Lv. 3→4, Lv. 6→7, and Lv. 9→10[/b] require duplicate copies from each stage in the chain ([b]Basic → Stage 1 → Stage 2[/b]; on 2-stage lines, Stage 1 is used for Lv. 7 & 10). Quantity scales by that stage's rarity: [b]Common 3× · Uncommon 2× · Rare 2× (Basic) / 1× (Evo) · Epic/Legendary 1×[/b].\n" +
				"• [b]Legendary Cards (Lv. 1–5):[/b] cap at Lv. 5, so they only require [b]1 extra copy at Lv. 3→4[/b] (unique event rewards like Red Gyarados need 0 extra copies).\n" +
				"• [b]Safe Stock:[/b] Upgrading or recycling never drops any card below [b]x1[/b].\n\n" +
				"[color=#4ADE80][b]🍃 Natures & Mints (500 G)[/b][/color]\n" +
				"• Use a Mint to choose a line's Nature: boosts one stat by [b]+10%[/b] (and level-up growth) while lowering another by [b]-10%[/b].\n" +
				"• 💡 [i]Tip:[/i] Before bulk-recycling duplicates in the Shop, keep spare copies of your favorite lines for Lv. 4 / 7 / 10 breakthroughs!"
			)
		"camp":
			if is_es:
				return (
					"[color=gold][b]⛺ Campamentos y Tienda en 3 Paradas[/b][/color]\n" +
					"• En Aventura, Stadium, Campeonato y Co-op 2v2, la [b]🏪 Tienda de Objetos[/b] abre únicamente en 3 puntos clave:\n" +
					"  1. [b]Inicio de la run[/b] (Combate 1) para preparar tu mochila.\n" +
					"  2. [b]Mitad de Ruta[/b] (en campañas de 4+ combates) para reabastecerte.\n" +
					"  3. [b]Pre-Final[/b] (antes del Jefe o Campeón final).\n" +
					"• En campamentos intermedios puedes [b]curar, revivir, reorganizar equipo y evolucionar[/b] — las [b]🪨 Piedras Evolutivas[/b] siempre están disponibles al evolucionar.\n" +
					"• [b]🥚 Selección por Fase Máxima:[/b] Al armar tu equipo en modos con evolución (Aventura, Stadium, Co-op 2v2 y Torneo Online), eliges la [b]fase más alta desbloqueada[/b] (ej. Charizard, Vaporeon o Jolteon). Tu Pokémon inicia en forma Básica y evoluciona únicamente hacia esa forma elegida — ¡así puedes llevar varias evoluciones ramificadas de la misma línea (como Vaporeon + Jolteon) en el mismo equipo!\n\n" +
					"[color=#38BDF8][b]🎒 Topes Individuales de Mochila[/b][/color]\n" +
					"• Cada consumible tiene su propio máximo por run:\n" +
					"  🧪 [b]10 Pociones[/b] · 🧴 [b]5 Súper Pociones[/b] · 💖 [b]3 Híper Pociones[/b]\n" +
					"  💛 [b]5 Revivir[/b] · 💊 [b]5 Remedios[/b] · ⚡ [b]5 Éteres[/b]\n" +
					"• Los [b]Objetos Clave equipables[/b] (Restos, Garra Rápida, Repartir EXP, etc.) se conservan permanentemente.\n\n" +
					"[color=#F87171][b]🎚️ Niveles de Dificultad IA (Bloqueo por Run)[/b][/color]\n" +
					"• Elige dificultad antes de iniciar cualquier modo contra IA (Aventura, Stadium, Campeonato, Eventos, Duelo Rápido o Co-op 2v2):\n" +
					"• [b]🟢 Fácil (50% Recompensas):[/b] IA más relajada sin Súper Pociones, rivales Lv.1 con Naturaleza Neutra. Sin 💎 extra por KO ni ranking competitivo.\n" +
					"• [b]🟡 Normal (100% Recompensas):[/b] Experiencia clásica y competitiva con Naturalezas al azar y recompensas completas.\n" +
					"• [b]🔴 Difícil / Master (150% Recompensas):[/b] IA táctica máxima, equipos rivales con [b]Naturaleza Óptima[/b], niveles de mejora visibles en combate ([b]Lv.X[/b]) y objetos equipados en Ases/Jefes. Otorga [b]+25% EXP[/b], bono de [b]👑 Master Clear[/b] en episodios y [b]+15 pts[/b] de Frontier por victoria."
				)
			return (
				"[color=gold][b]⛺ Camps & 3-Stop Item Shop[/b][/color]\n" +
				"• Across Adventure, Stadium, Championship, and Co-op 2v2, the [b]🏪 Item Shop[/b] opens at 3 strategic stops:\n" +
				"  1. [b]Start of Run[/b] (Battle 1) to pack your expedition kit.\n" +
				"  2. [b]Mid-Run Stop[/b] (on 4+ battle runs) to restock.\n" +
				"  3. [b]Pre-Final Stop[/b] right before the final Boss or Champion.\n" +
				"• Intermediate camps let you [b]heal, revive, reorder your team, and evolve[/b] — [b]🪨 Evolution Stones[/b] are always available when evolving.\n" +
				"• [b]🥚 Highest-Form Selection:[/b] When picking your team in evolution modes (Adventure, Stadium, Co-op 2v2 & Online Tourney), choose the [b]highest unlocked form[/b] (e.g. Charizard, Vaporeon, or Jolteon). Each Pokémon starts Basic and evolves exclusively along that locked path — letting you run multiple branched evolutions (like Vaporeon + Jolteon) on the same team!\n\n" +
				"[color=#38BDF8][b]🎒 Per-Item Bag Limits[/b][/color]\n" +
				"• Each consumable has its own cap per run:\n" +
				"  🧪 [b]10 Potions[/b] · 🧴 [b]5 Super Potions[/b] · 💖 [b]3 Hyper Potions[/b]\n" +
				"  💛 [b]5 Revives[/b] · 💊 [b]5 Remedies[/b] · ⚡ [b]5 Ethers[/b]\n" +
				"• Permanent [b]Held Key Items[/b] (Leftovers, Quick Claw, Exp. Share, etc.) stay unlocked forever.\n\n" +
				"[color=#F87171][b]🎚️ AI Difficulty Tiers (Locked Per Run)[/b][/color]\n" +
				"• Pick a difficulty before starting any AI mode (Adventure, Stadium, Championship, Special Events, Quick Battle VS AI, or Co-op 2v2):\n" +
				"• [b]🟢 Easy (50% Rewards):[/b] Relaxed AI without Super Potions, Lv.1 Neutral-Nature rivals. No KO bonus 💎 and unranked.\n" +
				"• [b]🟡 Normal (100% Rewards):[/b] Classic competitive balance with random AI Natures and full ranked rewards.\n" +
				"• [b]🔴 Hard / Master (150% Rewards):[/b] Peak tactical AI, [b]Optimal Competitive Natures[/b], upgraded enemy levels shown in battle ([b]Lv.X[/b]), and held items on Aces/Bosses. Grants [b]+25% EXP[/b], [b]👑 Master Clear[/b] episode bonuses, and [b]+15[/b] Frontier Score per win."
			)
		"online":
			if is_es:
				return (
					"[color=gold][b]🤝 Campañas Co-op 2v2 Dobles[/b][/color]\n" +
					"• [b]2 jugadores humanos[/b] (3 Pokémon básicos sin Legendarios cada uno) contra [b]2 entrenadores IA[/b] — [b]4 Pokémon activos simultáneamente[/b].\n" +
					"• Selecciona a qué rival atacar con los botones [b]🎯 Objetivo[/b] arriba de la arena.\n" +
					"• [b]🎒 Mochila Compartida:[/b] ambos jugadores comparten el mismo pool y topes de objetos (lo que compra uno puede usarlo cualquiera para curar/revivir a cualquiera de los 6 aliados).\n" +
					"• Incluye [b]Invasión Team Rocket (6 combates + Jefe Legendario Lv.10)[/b] y [b]Liga de Dúos (9 combates)[/b], con recompensas completas para ambos.\n\n" +
					"[color=#38BDF8][b]🌐 Salas Abiertas, Privacidad, Chat y Comunidad[/b][/color]\n" +
					"• [b]📡 Salas Abiertas:[/b] desde el Lobby explora todas las salas activas (PvP 1v1, Co-op 2v2 y Torneos 8J) con código, anfitrión y modo. Las salas privadas aparecen con candado [b]🔒[/b].\n" +
					"• [b]🌐 Pública vs 🔒 Privada:[/b] elige privacidad al crear cualquier sala. En públicas cualquiera se une y el anfitrión puede [b]🔇 Mutear[/b] o [b]👢 Kickear[/b]; en privadas solo entran invitados (reciben notificación en la campana [b]🔔[/b]).\n" +
					"• [b]💬 Chat en Sala:[/b] coordina equipos y estrategia en vivo dentro de cada sala PvP, Co-op o Torneo.\n" +
					"• [b]👑 Ranking (Leaderboard):[/b] compite Global o Solo Amigos — Histórico o Activos (30 días) — en [b]8 categorías[/b] (Frontier, Maestría Difícil, PvP, Combates, Stadium, Mejoras, Pokédex y Co-op 2v2).\n" +
					"• [b]💬 Discord:[/b] usa el botón de Discord en el Lobby para organizar duelos, dúos Co-op y compartir equipos."
				)
			return (
				"[color=gold][b]🤝 Co-op 2v2 Doubles Campaigns[/b][/color]\n" +
				"• [b]2 human players[/b] (3 Basic non-Legendary Pokémon each) vs [b]2 AI trainers[/b] — [b]4 active Pokémon on the field simultaneously[/b].\n" +
				"• Pick which rival to strike using the [b]🎯 Target[/b] bar at the top of the arena.\n" +
				"• [b]🎒 Shared Team Bag:[/b] both players share one synchronized item pool and caps (anything bought by either player can heal/revive any of the 6 allied Pokémon!).\n" +
				"• Play [b]Team Rocket Raid (6 battles + Lv.10 Legendary Boss)[/b] or [b]Duo League (9 battles)[/b] with full rewards for both players.\n\n" +
				"[color=#38BDF8][b]🌐 Open Rooms, Privacy, In-Room Chat & Community[/b][/color]\n" +
				"• [b]📡 Open Rooms:[/b] browse all live PvP 1v1, Co-op 2v2, and 8-Player Tourney rooms right from the Lobby with room code, host alias, and mode. Private rooms show a [b]🔒[/b] lock.\n" +
				"• [b]🌐 Public vs 🔒 Private:[/b] pick room privacy on creation. In public rooms anyone can join and the host can [b]🔇 Mute[/b] or [b]👢 Kick[/b] guests; private rooms are invite-only (invited players get a [b]🔔[/b] notification).\n" +
				"• [b]💬 In-Room Text Chat:[/b] chat live inside PvP, Co-op, and Tourney lobbies.\n" +
				"• [b]👑 Leaderboard:[/b] compete Global or Friends-Only — All-Time or Active (30d) — across [b]8 categories[/b] (Frontier, Hard Mastery, PvP, Battles, Stadium, Power, Pokédex & Co-op 2v2).\n" +
				"• [b]💬 Discord:[/b] tap the Discord button in the Lobby to find teammates, tournaments, and share strategies."
			)
		_: # combat
			if is_es:
				return (
					"[color=gold][b]⚔️ Reglas Esenciales de Combate[/b][/color]\n" +
					"• [b]Iniciativa (SPD):[/b] El Pokémon más rápido actúa primero cada ronda (en empate decide moneda). Los bufos/debufos de Velocidad escalan de forma [b]proporcional (%)[/b].\n" +
					"• [b]⚖️ Tabla de 18 Tipos:[/b] Toca [b]⚖️ Tipos[/b] en combate para ver el duelo actual. Debilidad máxima [b]x2[/b] y resistencia máxima [b]x0.5[/b] (sin acumulación ni inmunidades x0; Lucha/Fantasma/Dragón son débiles contra sí mismos).\n" +
					"• [b]⚡ Energía Variable y MISS!:[/b] Muchos ataques permiten elegir cuánta energía gastar con los chips debajo del botón. Si un ataque falla ([b]MISS![/b]), recuperas la mitad de la energía gastada (redondeado arriba, mín. 1⚡).\n" +
					"• [b]🔍 Lupa y Pasivas:[/b] Toca la lupa en cualquier carta (propia o rival) para consultar su [b]Habilidad Pasiva[/b] y efectos detallados.\n" +
					"• [b]🔄 Banca:[/b] Cambiar de Pokémon te permite esquivar malas debilidades mientras tus aliados en banca recargan energía.\n\n" +
					"[color=#38BDF8][b]🧪 Estados Negativos e Inmunidades[/b][/color]\n" +
					"• [b]1 Estado Principal a la vez:[/b] 🔥 Quemadura (3t, -6%/-8% HP y -30% ATK), ☠️ Veneno (4t, -8% HP; Tóxico 6%→10%→14%), ⚡ Parálisis (3t, -50% VEL y 25% bloqueo), 💤 Sueño (2t) y ❄️ Congelación (máx. 2t o golpe Fuego). Todos otorgan [b]1 ronda de inmunidad[/b] al vencer y se limpian al terminar el combate.\n" +
					"• [b]Inmunidades Elementales:[/b] Fuego→Quemadura · Eléctrico→Parálisis · Hielo→Congelación · Veneno/Acero→Veneno/Tóxico · Planta→Drenadoras.\n" +
					"• [b]Volátiles (combinables, se limpian en banca):[/b] 🌀 Confusión (máx. 3t, 35% autodaño / 65% ataca + 1 ronda inmune al salir), 🌱 Drenadoras (8% HP x3t), 🪢 Constricción (7–8% HP x2r), 💫 Retroceso (1 ronda inmune)."
				)
			return (
				"[color=gold][b]⚔️ Core Combat Rules[/b][/color]\n" +
				"• [b]Initiative (SPD):[/b] The faster Pokémon acts first each round (coin toss on ties). Speed buffs/debuffs scale [b]proportionally (%)[/b].\n" +
				"• [b]⚖️ 18-Type Chart:[/b] Tap [b]⚖️ Types[/b] in battle to inspect live matchups. Max weakness is [b]x2[/b] and max resistance is [b]x0.5[/b] (no stacking, no x0 immunities; Fighting/Ghost/Dragon are weak to themselves).\n" +
				"• [b]⚡ Variable Energy & MISS!:[/b] Many moves let you choose how much Energy to spend via the chips below them. Landing a [b]MISS![/b] refunds half the Energy spent (rounded up, min. 1⚡).\n" +
				"• [b]🔍 Inspector & Passives:[/b] Tap the magnifying glass on any card (yours or rival's) to inspect its [b]Passive Ability[/b] and full move text.\n" +
				"• [b]🔄 Bench Switching:[/b] Swap out of bad type matchups while benched teammates passively recharge Energy.\n\n" +
				"[color=#38BDF8][b]🧪 Status Conditions & Immunities[/b][/color]\n" +
				"• [b]1 Major Status at a time:[/b] 🔥 Burn (3t, -6%/-8% HP & -30% ATK), ☠️ Poison (4t, -8% HP; Toxic 6%→10%→14%), ⚡ Paralysis (3t, -50% SPD & 25% skip), 💤 Sleep (2t), and ❄️ Freeze (max 2t or Fire hit). All grant [b]1 round of immunity[/b] on expiry and clear after battle.\n" +
				"• [b]Type Immunities:[/b] Fire→Burn · Electric→Paralysis · Ice→Freeze · Poison/Steel→Poison/Toxic · Grass→Leech Seed.\n" +
				"• [b]Volatiles (stackable, clear on switch):[/b] 🌀 Confusion (max 3t, 35% self-hit / 65% attacks + 1 rd immunity on snap-out), 🌱 Leech Seed (8% HP x3t), 🪢 Constrict (7–8% HP x2r), 💫 Flinch (1 rd immunity)."
			)

func _refresh_ui() -> void:
	var is_es = GameData.is_spanish()
	_title_lbl.text = "📖 GUÍA DEL ENTRENADOR" if is_es else "📖 TRAINER'S GUIDE"
	_btn_replay.text = "🎓 Repetir Tutorial" if is_es else "🎓 Replay Tutorial"
	_btn_close.text = "✅ Cerrar Guía" if is_es else "✅ Close Guide"
	for t in TABS:
		var tid: String = t["id"]
		var tb: Button = _tab_btns.get(tid)
		if tb:
			tb.text = "%s %s" % [t["icon"], t["es" if is_es else "en"]]
			if tid == _active_tab:
				GameData.apply_gba_button_style(tb, Color("#B47A14"), Color("#FFE066"))
			else:
				GameData.apply_gba_button_style(tb, Color("#1E293B"), Color("#475569"))
	_body_rtl.text = _get_tab_text(_active_tab, is_es)
