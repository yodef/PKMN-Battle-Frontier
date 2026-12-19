class_name StaticContentData
extends RefCounted

## Static content tables extracted from game_data.gd to keep core logic lean and maintainable.

const ACHIEVEMENTS_DEF: Array[Dictionary] = [
	{
		"id": "start_adventure",
		"category": "milestone",
		"chain_id": "start_adventure",
		"tier": 1,
		"title": "Iniciar Aventura",
		"title_en": "Start Adventure",
		"desc": "¡Bienvenido al Battle Frontier! Comienza tu viaje como Entrenador Pokémon.",
		"desc_en": "Welcome to the Battle Frontier! Begin your journey as a Pokémon Trainer.",
		"type": "start_adventure",
		"target": 1,
		"reward_type": "starter_pack",
		"reward_id": "diamonds",
		"reward_amount": 25,
		"reward_gold": 20,
		"reward_name": "💎 25 Diamantes + 💰 20 Oro",
		"reward_name_en": "💎 25 Diamonds + 💰 20 Gold",
		"reward_desc": "Regalo de inicio para abrir tus primeros sobres y probar el minijuego de captura.",
		"reward_desc_en": "Starter gift to open your first Booster Packs and try the Capture minigame."
	},
	{
		"id": "pioneer_v1",
		"category": "milestone",
		"chain_id": "pioneer_v1",
		"tier": 7,
		"title": "Pionero",
		"title_en": "Pioneer",
		"desc": "Exclusivo por jugar antes del lanzamiento oficial v1.0. ¡Gracias por formar parte del inicio de Battle Frontier!",
		"desc_en": "Exclusive for playing before the official v1.0 launch. Thank you for being part of Battle Frontier's beginning!",
		"type": "pioneer",
		"target": 1,
		"reward_type": "diamonds",
		"reward_id": "diamonds",
		"reward_amount": 250,
		"reward_name": "💎 250 Diamantes Exclusivos",
		"reward_name_en": "💎 250 Exclusive Diamonds",
		"reward_desc": "Bono conmemorativo de lanzamiento v1.0 para abrir 25 sobres adicionales.",
		"reward_desc_en": "Commemorative v1.0 launch bonus to open 25 extra Booster Packs."
	},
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

const ELITE_FOUR_ROSTER: Dictionary = {
	"lorelei": {
		"region": "Kanto",
		"gen": 1,
		"trainer_title": "Elite Four",
		"trainer_title_es": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Lorelei",
		"trainer_name_es": "Lorelei",
		"intro": "¡Nadie puede superar mis Pokémon de hielo! ¡Congelaremos tu avance!",
		"intro_en": "No one can withstand my ice Pokémon! We will freeze your advance!",
		"team_pokemon_names": ["Dewgong", "Cloyster", "Lapras"]
	},
	"bruno_kanto": {
		"region": "Kanto",
		"gen": 1,
		"trainer_title": "Elite Four",
		"trainer_title_es": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Bruno",
		"trainer_name_es": "Bruno",
		"intro": "¡A través del entrenamiento riguroso, mis Pokémon de lucha son invencibles!",
		"intro_en": "Through rigorous training, my fighting Pokémon have become invincible!",
		"team_pokemon_names": ["Hitmonlee", "Hitmonchan", "Machamp"]
	},
	"agatha": {
		"region": "Kanto",
		"gen": 1,
		"trainer_title": "Elite Four",
		"trainer_title_es": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Agatha",
		"trainer_name_es": "Agatha",
		"intro": "¡Soy Agatha del Alto Mando! ¡Te mostraré cómo luchan los verdaderos maestros!",
		"intro_en": "I am Agatha of the Elite Four! I'll show you how true masters battle!",
		"team_pokemon_names": ["Golbat", "Arbok", "Gengar"]
	},
	"lance_kanto": {
		"region": "Kanto",
		"gen": 1,
		"trainer_title": "Elite Four",
		"trainer_title_es": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Lance",
		"trainer_name_es": "Lance",
		"intro": "¡Rugen los dragones! ¡Demuestra si tienes el temple para soportar su furia!",
		"intro_en": "The dragons roar! Let's see if you have the grit to withstand their fury!",
		"team_pokemon_names": ["Gyarados", "Aerodactyl", "Dragonite"]
	},
	"will": {
		"region": "Johto",
		"gen": 2,
		"trainer_title": "Elite Four",
		"trainer_title_es": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Will",
		"trainer_name_es": "Mento",
		"trainer_name_en": "Will",
		"intro": "¡He entrenado por todo el mundo para dominar los poderes psíquicos!",
		"intro_en": "I have trained all over the world to master psychic powers!",
		"team_pokemon_names": ["Xatu", "Jynx", "Slowbro"]
	},
	"koga": {
		"region": "Johto",
		"gen": 2,
		"trainer_title": "Elite Four",
		"trainer_title_es": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Koga",
		"trainer_name_es": "Koga",
		"intro": "¡Jajaja! ¡Los secretos ninja y el veneno del Alto Mando te confundirán!",
		"intro_en": "Fwahahaha! Ninja secrets and lethal toxins will bewilder you!",
		"team_pokemon_names": ["Ariados", "Venomoth", "Crobat"]
	},
	"bruno_johto": {
		"region": "Johto",
		"gen": 2,
		"trainer_title": "Elite Four",
		"trainer_title_es": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Bruno",
		"trainer_name_es": "Bruno",
		"intro": "¡El poder absoluto no conoce fronteras! ¡Siente la fuerza del combate!",
		"intro_en": "Absolute power knows no boundaries! Feel the martial might!",
		"team_pokemon_names": ["Hitmonchan", "Hitmontop", "Machamp"]
	},
	"karen": {
		"region": "Johto",
		"gen": 2,
		"trainer_title": "Elite Four",
		"trainer_title_es": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Karen",
		"trainer_name_es": "Karen",
		"intro": "Los Pokémon fuertes, los débiles... Esa es la visión egoísta de la gente. ¡Gana con tus favoritos!",
		"intro_en": "Strong Pokémon. Weak Pokémon. That is only the selfish perception of people. Win with your favorites!",
		"team_pokemon_names": ["Umbreon", "Gengar", "Houndoom"]
	},
	"sidney": {
		"region": "Hoenn",
		"gen": 3,
		"trainer_title": "Elite Four",
		"trainer_title_es": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Sidney",
		"trainer_name_es": "Sixto",
		"trainer_name_en": "Sidney",
		"intro": "¡Bienvenido a la Liga! ¡Divirtámonos al máximo con un combate deslumbrante!",
		"intro_en": "Welcome to the League! Let's have a blast with an exhilarating clash!",
		"team_pokemon_names": ["Mightyena", "Shiftry", "Absol"]
	},
	"phoebe": {
		"region": "Hoenn",
		"gen": 3,
		"trainer_title": "Elite Four",
		"trainer_title_es": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Phoebe",
		"trainer_name_es": "Fátima",
		"trainer_name_en": "Phoebe",
		"intro": "Mi vínculo con los espíritus es inquebrantable. ¿Podrás asustar a mis fantasmas?",
		"intro_en": "My bond with the spirits is unbreakable. Can you frighten my ghosts!",
		"team_pokemon_names": ["Dusclops", "Banette", "Sableye"]
	},
	"glacia": {
		"region": "Hoenn",
		"gen": 3,
		"trainer_title": "Elite Four",
		"trainer_title_es": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Glacia",
		"trainer_name_es": "Nívea",
		"trainer_name_en": "Glacia",
		"intro": "He venido de tierras lejanas para templar mi corazón en el frío del combate.",
		"intro_en": "I traveled from afar to temper my heart in the piercing frost of battle.",
		"team_pokemon_names": ["Glalie", "Sealeo", "Walrein"]
	},
	"drake": {
		"region": "Hoenn",
		"gen": 3,
		"trainer_title": "Elite Four",
		"trainer_title_es": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Drake",
		"trainer_name_es": "Dracón",
		"trainer_name_en": "Drake",
		"intro": "En combate, lo que cuenta es un corazón puro y valiente. ¡Desata tu fuerza ante mis dragones!",
		"intro_en": "In battle, a pure and courageous heart is everything. Face my dragons!",
		"team_pokemon_names": ["Altaria", "Flygon", "Salamence"]
	},
	"aaron": {
		"region": "Sinnoh",
		"gen": 4,
		"trainer_title": "Elite Four",
		"trainer_title_es": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Aaron",
		"trainer_name_es": "Alecrán",
		"trainer_name_en": "Aaron",
		"intro": "¿Sabías que los Pokémon bicho son maravillosos y perfectos? ¡Te lo demostraré!",
		"intro_en": "Did you know bug Pokémon are wonderful and perfected? Let me prove it!",
		"team_pokemon_names": ["Vespiquen", "Heracross", "Drapion"]
	},
	"bertha": {
		"region": "Sinnoh",
		"gen": 4,
		"trainer_title": "Elite Four",
		"trainer_title_es": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Bertha",
		"trainer_name_es": "Gaia",
		"trainer_name_en": "Bertha",
		"intro": "¡Jijiji! La tierra firme sobre la que pisas es sólida y paciente. ¡Muéstrame tu convicción!",
		"intro_en": "Hehehe! The firm earth beneath you is resilient and patient. Show me your conviction!",
		"team_pokemon_names": ["Sudowoodo", "Golem", "Hippowdon"]
	},
	"flint": {
		"region": "Sinnoh",
		"gen": 4,
		"trainer_title": "Elite Four",
		"trainer_title_es": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Flint",
		"trainer_name_es": "Fausto",
		"trainer_name_en": "Flint",
		"intro": "¡Quiero ver arder tu pasión! ¡Un combate que consuma todo con sus llamas!",
		"intro_en": "I want to see your passion ablaze! A battle that burns with supreme intensity!",
		"team_pokemon_names": ["Rapidash", "Magmortar", "Infernape"]
	},
	"lucian": {
		"region": "Sinnoh",
		"gen": 4,
		"trainer_title": "Elite Four",
		"trainer_title_es": "Alto Mando",
		"trainer_title_en": "Elite Four",
		"trainer_name": "Lucian",
		"trainer_name_es": "Del Risco",
		"trainer_name_en": "Lucian",
		"intro": "Leer libros expande la mente; combatir expande los horizontes del alma.",
		"intro_en": "Reading books broadens the mind; battling expands the soul's horizons.",
		"team_pokemon_names": ["Bronzong", "Alakazam", "Gallade"]
	}
}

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
				"trainer_title_es": "Cazabichos",
				"trainer_name": "Bug Catcher Sammy",
				"trainer_name_es": "Cazabichos Sammy",
				"intro": "Go, my bug Pokémon! String Shot won't let you escape!",
				"outro": "My bug Pokémon couldn't hold on...",
				"team_pokemon_names": ["Caterpie", "Weedle"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Fisherman",
				"trainer_title_es": "Pescador",
				"trainer_name": "Fisherman Barny",
				"trainer_name_es": "Pescador Barny",
				"intro": "Splash all you want, but my water Pokémon fight hard!",
				"outro": "Hook, line, and sinker... I lost!",
				"team_pokemon_names": ["Magikarp", "Magikarp", "Goldeen"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Beauty",
				"trainer_title_es": "Belleza",
				"trainer_name": "Beauty Haley",
				"trainer_name_es": "Belleza Haley",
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
				"trainer_title_es": "Líder Brock",
				"trainer_name": "Gym Leader Brock",
				"trainer_name_es": "Líder Brock",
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
				"trainer_title_es": "Ornitólogo",
				"trainer_name": "Bird Keeper Perry",
				"trainer_name_es": "Ornitólogo Perry",
				"intro": "The sky belongs to my bird Pokémon! Spearow and Pidgey, dive in!",
				"outro": "Grounded already? What a fierce flight!",
				"team_pokemon_names": ["Spearow", "Pidgey"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Lass",
				"trainer_title_es": "Chica",
				"trainer_name": "Lass Iris",
				"trainer_name_es": "Chica Iris",
				"intro": "Listen closely to my Jigglypuff's soothing melody... sleep tight!",
				"outro": "My lullaby wasn't enough to stop you!",
				"team_pokemon_names": ["Jigglypuff"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Team Rocket Grunt",
				"trainer_title_es": "Recluta Rocket",
				"trainer_name": "Rocket Grunt",
				"trainer_name_es": "Recluta Rocket",
				"intro": "Hand over your rare cards! Ekans and Zubat, strike from the shadows!",
				"outro": "Team Rocket is blasting off again?!",
				"team_pokemon_names": ["Ekans", "Zubat"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Hiker",
				"trainer_title_es": "Montañista",
				"trainer_name": "Hiker Marcos",
				"trainer_name_es": "Montañista Marcos",
				"intro": "Mt. Moon's boulders are tough, but my rock crew is tougher!",
				"outro": "Crumbled to dust! You've got sheer power!",
				"team_pokemon_names": ["Geodude", "Rhyhorn"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Gym Leader Misty",
				"trainer_title_es": "Líder Misty",
				"trainer_name": "Gym Leader Misty",
				"trainer_name_es": "Líder Misty",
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
				"trainer_title_es": "Campista",
				"trainer_name": "Camper Drew",
				"trainer_name_es": "Campista Drew",
				"intro": "Watch your step! Sandshrew digs into battle with sandstorms and sharp claws!",
				"outro": "Buried in defeat... you saw right through my defense!",
				"team_pokemon_names": ["Sandshrew"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Picnicker",
				"trainer_title_es": "Dominguera",
				"trainer_name": "Picnicker Diana",
				"trainer_name_es": "Dominguera Diana",
				"intro": "Aren't Clefairy and Pikachu the cutest? But don't underestimate their spark!",
				"outro": "Oh no, our spark fizzled out!",
				"team_pokemon_names": ["Clefairy", "Pikachu"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Sailor",
				"trainer_title_es": "Marinero",
				"trainer_name": "Sailor Dwayne",
				"trainer_name_es": "Marinero Dwayne",
				"intro": "Ahoy! The S.S. Anne is full of tough sailors. Poliwhirl, deliver a tidal punch!",
				"outro": "Washed overboard! What a solid fighter you are!",
				"team_pokemon_names": ["Poliwhirl"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Black Belt",
				"trainer_title_es": "Karateka",
				"trainer_name": "Black Belt Toru",
				"trainer_name_es": "Karateka Toru",
				"intro": "Martial arts focus! Mankey and Machop, show them our rigorous training!",
				"outro": "Hoo-hah! Your combat technique was superior!",
				"team_pokemon_names": ["Mankey", "Machop"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Rival",
				"trainer_title_es": "Rival",
				"trainer_name": "Rival Blue",
				"trainer_name_es": "Rival Azul",
				"intro": "Hey! Still trailing behind me? Charmeleon and Ivysaur will show you true power!",
				"outro": "What?! How did you get this strong already? Smell ya later!",
				"team_pokemon_names": ["Charmeleon", "Ivysaur"]
			},
			{
				"stage_num": 6,
				"trainer_title": "Team Rocket Grunt",
				"trainer_title_es": "Recluta Rocket",
				"trainer_name": "Rocket Grunt Jax",
				"trainer_name_es": "Recluta Rocket Jax",
				"intro": "Team Rocket's shadows lurk everywhere! Arbok and Persian, take their Pokémon!",
				"outro": "Blast! Boss Giovanni won't be happy with this failure!",
				"team_pokemon_names": ["Arbok", "Persian"]
			},
			{
				"stage_num": 7,
				"trainer_title": "Gym Leader Lt. Surge",
				"trainer_title_es": "Líder Lt. Surge",
				"trainer_name": "Gym Leader Lt. Surge",
				"trainer_name_es": "Líder Lt. Surge",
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
				"trainer_title_es": "Joven",
				"trainer_name": "Youngster Joey",
				"trainer_name_es": "Joven Joey",
				"intro": "My Sandshrew and Rattata are full of energy! Think you can keep up?",
				"outro": "Whoa, you're pretty tough! Good match!",
				"team_pokemon_names": ["Sandshrew", "Rattata"]
			},
			{
				"stage_num": 2,
				"trainer_title": "PokéManiac",
				"trainer_title_es": "Pokémaníaco",
				"trainer_name": "PokéManiac Miguel",
				"trainer_name_es": "Pokémaníaco Miguel",
				"intro": "Electricity, magnets, and static spheres! My electric trio will shock you!",
				"outro": "My circuit breaker tripped! What overwhelming power!",
				"team_pokemon_names": ["Voltorb", "Magnemite", "Pikachu"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Hiker",
				"trainer_title_es": "Montañista",
				"trainer_name": "Hiker Clark",
				"trainer_name_es": "Montañista Clark",
				"intro": "Rock-solid determination! Rhyhorn and Graveler, crush their spirit with sheer force!",
				"outro": "Even the toughest boulders crumble against your power!",
				"team_pokemon_names": ["Rhyhorn", "Graveler"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Bird Keeper",
				"trainer_title_es": "Ornitólogo",
				"trainer_name": "Bird Keeper Donald",
				"trainer_name_es": "Ornitólogo Donald",
				"intro": "Look up to the sky! Pidgeotto and Fearow rule the winds with razor-sharp talons!",
				"outro": "Shot down from the sky! What remarkable speed you have!",
				"team_pokemon_names": ["Pidgeotto", "Fearow"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Rich Girl",
				"trainer_title_es": "Chica Rica",
				"trainer_name": "Rich Girl Chloe",
				"trainer_name_es": "Chica Rica Chloe",
				"intro": "Only the most elegant and pampered Pokémon belong on my team! Clefairy and Jigglypuff, show them true class!",
				"outro": "Unbelievable! My precious darlings were defeated?!",
				"team_pokemon_names": ["Clefairy", "Jigglypuff"]
			},
			{
				"stage_num": 6,
				"trainer_title": "Rival",
				"trainer_title_es": "Rival",
				"trainer_name": "Rival Blue",
				"trainer_name_es": "Rival Azul",
				"intro": "You made it all the way to Celadon? Alakazam's intellect and Blastoise's hydro cannons will blast you back to Pallet Town!",
				"outro": "What?! No way! You got lucky again... but don't think you're ahead of me! Smell ya later!",
				"team_pokemon_names": ["Alakazam", "Blastoise"]
			},
			{
				"stage_num": 7,
				"trainer_title": "Tunnel Explorer",
				"trainer_title_es": "Explorador de Túneles",
				"trainer_name": "Spelunker Gordon",
				"trainer_name_es": "Espeleólogo Gordon",
				"intro": "Deep beneath the dark Rock Tunnel, the ground trembles! Digglet and Dugtrio, strike from underground!",
				"outro": "Dug right into defeat... You conquered the darkness of Rock Tunnel!",
				"team_pokemon_names": ["Digglet", "Dugtrio"]
			},
			{
				"stage_num": 8,
				"trainer_title": "Gym Leader Erika",
				"trainer_title_es": "Líder Erika",
				"trainer_name": "Gym Leader Erika",
				"trainer_name_es": "Líder Erika",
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
						"trainer_title_es": "Recluta Rocket",
						"trainer_name": "Rocket Grunt",
						"trainer_name_es": "Recluta Rocket",
						"intro": "Hey you! You're snooping around Team Rocket's secret hideout! Zubat, Rattata, Ekans, attack!",
						"outro": "Ugh... Don't think Boss Giovanni won't hear about this!",
						"team_pokemon_names": ["Zubat", "Rattata", "Ekans"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Rocket Scientist",
						"trainer_title_es": "Científico Rocket",
						"trainer_name": "Rocket Scientist",
						"trainer_name_es": "Científico Rocket",
						"intro": "Our scientific experiments on Pokémon are top secret! Elekid, Magnemite, Voltorb, overload!",
						"outro": "My scientific calculations failed... what tremendous energy!",
						"team_pokemon_names": ["Elekid", "Magnemite", "Voltorb"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Rocket Commander",
						"trainer_title_es": "Comandante Rocket",
						"trainer_name": "Rocket Commander",
						"trainer_name_es": "Comandante Rocket",
						"intro": "I am a Team Rocket Commander! Raticate's sharp fangs and Arbok's poison will finish you!",
						"outro": "Inconceivable! Beaten by an ordinary trainer?!",
						"team_pokemon_names": ["Raticate", "Arbok"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Rocket Commander",
						"trainer_title_es": "Comandante Rocket",
						"trainer_name": "Rocket Commander",
						"trainer_name_es": "Comandante Rocket",
						"intro": "You won't reach the Boss! Golbat, screech from the darkness! Electabuzz, shock them to pieces!",
						"outro": "No... Boss Giovanni, forgive my failure!",
						"team_pokemon_names": ["Golbat", "Electabuzz"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Boss Giovanni",
						"trainer_title_es": "Líder Giovanni",
						"trainer_name": "Boss Giovanni",
						"trainer_name_es": "Líder Giovanni",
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
						"trainer_title": "Novice Channeler",
						"trainer_title_es": "Exorcista Novato",
						"trainer_name": "Novice Channeler",
						"trainer_name_es": "Exorcista Novato",
						"intro": "Be gone, intruder! The spirits of Pokémon Tower are restless! Ghastly, emerge!",
						"outro": "The spirits have been calmed...",
						"team_pokemon_names": ["Ghastly", "Ghastly"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Apprentice Channeler",
						"trainer_title_es": "Exorcista Aprendiz",
						"trainer_name": "Apprentice Channeler",
						"trainer_name_es": "Exorcista Aprendiz",
						"intro": "Cold chills echo through the tower stairs... Ghastly and Cubone, keep intruders away!",
						"intro_es": "Un escalofrío recorre las escaleras de la torre... ¡Ghastly y Cubone, ahuyenten al intruso!",
						"outro": "The weeping echoes fade into silence...",
						"outro_es": "Los ecos del llanto se apagan en silencio...",
						"team_pokemon_names": ["Ghastly", "Cubone"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Veteran Channeler",
						"trainer_title_es": "Exorcista Veterano",
						"trainer_name": "Veteran Channeler",
						"trainer_name_es": "Exorcista Veterano",
						"intro": "You cannot hide from the paranormal! Ghastly and Haunter, envelop them in spectral mist!",
						"outro": "Such fearless conviction!",
						"team_pokemon_names": ["Ghastly", "Haunter"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Shaman Channeler",
						"trainer_title_es": "Exorcista Chamán",
						"trainer_name": "Shaman Channeler",
						"trainer_name_es": "Exorcista Chamán",
						"intro": "Hehehe... Two shadows approach from the spirit realm! Haunter, curse them!",
						"outro": "The spectral veil has lifted!",
						"team_pokemon_names": ["Haunter", "Haunter"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Possessed Trainer",
						"trainer_title_es": "Entrenador Poseído",
						"trainer_name": "Possessed Trainer",
						"trainer_name_es": "Entrenador Poseído",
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
						"trainer_title": "Tamer",
						"trainer_title_es": "Domador",
						"trainer_name": "Tamer",
						"trainer_name_es": "Domador",
						"intro": "My beasts strike with blinding poison speed! Ekans, Venonat, Zubat, attack!",
						"outro": "My poisonous beasts were outmatched!",
						"team_pokemon_names": ["Ekans", "Venonat", "Zubat"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Juggler",
						"trainer_title_es": "Malabarista",
						"trainer_name": "Juggler",
						"trainer_name_es": "Malabarista",
						"intro": "Step right up! Toxic gas and psychic tricks! Koffing, Drowzee, Hypno, confuse them!",
						"outro": "My juggling balls dropped! You saw right through our tricks!",
						"team_pokemon_names": ["Koffing", "Drowzee", "Hypno"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Gym Leader Koga",
						"trainer_title_es": "Líder Koga",
						"trainer_name": "Gym Leader Koga",
						"trainer_name_es": "Líder Koga",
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
						"trainer_title_es": "Recluta Rocket",
						"trainer_name": "Rocket Grunt",
						"trainer_name_es": "Recluta Rocket",
						"intro": "The entire Silph Co. building is under Team Rocket's command! Ekans and Zubat, take down this trespasser!",
						"outro": "How did you push through our perimeter?!",
						"team_pokemon_names": ["Ekans", "Zubat"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Rocket Grunt",
						"trainer_title_es": "Recluta Rocket",
						"trainer_name": "Rocket Grunt",
						"trainer_name_es": "Recluta Rocket",
						"intro": "You won't make it to the upper executive floors! Koffing, choke them with smoke! Arbok, strike!",
						"outro": "Our defensive barricade was shattered!",
						"team_pokemon_names": ["Koffing", "Arbok"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Rocket Grunt",
						"trainer_title_es": "Recluta Rocket",
						"trainer_name": "Rocket Grunt",
						"trainer_name_es": "Recluta Rocket",
						"intro": "Sludge and hardened shells! Grimer and Kakuna, block this staircase!",
						"outro": "Even Kakuna's Iron Defense couldn't stop you...",
						"team_pokemon_names": ["Grimer", "Kakuna"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Rocket Scientist",
						"trainer_title_es": "Científico Rocket",
						"trainer_name": "Rocket Scientist",
						"trainer_name_es": "Científico Rocket",
						"intro": "Silph Co.'s Master Ball technology belongs to us! Magmar's intense heat and Electivire's high voltage will fry you!",
						"outro": "My electrical calculations failed completely!",
						"team_pokemon_names": ["Magmar", "Electivire"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Rocket Commander",
						"trainer_title_es": "Comandante Rocket",
						"trainer_name": "Rocket Commander",
						"trainer_name_es": "Comandante Rocket",
						"intro": "You've caused enough trouble in this corporate tower! Raticate, Arbok, and Weezing, wipe out this meddler!",
						"outro": "Impossible! To think our elite squad was overcome!",
						"team_pokemon_names": ["Raticate", "Arbok", "Weezing"]
					},
					{
						"stage_num": 6,
						"trainer_title": "Boss Giovanni",
						"trainer_title_es": "Líder Giovanni",
						"trainer_name": "Boss Giovanni",
						"trainer_name_es": "Líder Giovanni",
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
						"trainer_title": "Novice Psychic",
						"trainer_title_es": "Psíquico Novato",
						"trainer_name": "Novice Psychic",
						"trainer_name_es": "Psíquico Novato",
						"intro": "I sensed your thoughts as soon as you stepped through the warp panel! Abra, Slowpoke, Drowzee, confound them!",
						"outro": "My telepathic vision was blurred by your willpower!",
						"team_pokemon_names": ["Abra", "Slowpoke", "Drowzee"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Veteran Psychic",
						"trainer_title_es": "Psíquico Veterano",
						"trainer_name": "Veteran Psychic",
						"trainer_name_es": "Psíquico Veterano",
						"intro": "Mime Jr. and Smoochum will enchant your senses, while Kadabra bends reality! Can you comprehend our psychic waves?",
						"outro": "Such clarity and sharp focus!",
						"team_pokemon_names": ["Mime Jr.", "Smoochum", "Kadabra"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Veteran Psychic",
						"trainer_title_es": "Psíquico Veterano",
						"trainer_name": "Veteran Psychic",
						"trainer_name_es": "Psíquico Veterano",
						"intro": "Frosty psychic illusions and pendulum hypnoses! Jynx and Hypno, induce them into an endless trance!",
						"outro": "Your mental resolve snapped our hypnosis!",
						"team_pokemon_names": ["Jynx", "Hypno"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Gym Leader Sabrina",
						"trainer_title_es": "Líder Sabrina",
						"trainer_name": "Gym Leader Sabrina",
						"trainer_name_es": "Líder Sabrina",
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
						"trainer_title": "Black Belt",
						"trainer_title_es": "Luchador",
						"trainer_name": "Black Belt Ken",
						"trainer_name_es": "Luchador Ken",
						"intro": "Hiyah! We blend martial discipline with sheer power! Machop, Mankey, and Abra, engage!",
						"outro": "Your fighting spirit was truly remarkable!",
						"team_pokemon_names": ["Machop", "Mankey", "Abra"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Black Belt",
						"trainer_title_es": "Luchador",
						"trainer_name": "Black Belt Hiro",
						"trainer_name_es": "Luchador Hiro",
						"intro": "A true martial artist never skips the basics! Mankey and Machop, sharpen your stance!",
						"intro_es": "¡Un verdadero artista marcial nunca descuida las bases! ¡Mankey y Machop, en guardia!",
						"outro": "Solid footwork! You are ready for our senior disciples.",
						"outro_es": "¡Excelente postura! Estás listo para nuestros discípulos veteranos.",
						"team_pokemon_names": ["Mankey", "Machop"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Black Belt",
						"trainer_title_es": "Luchador",
						"trainer_name": "Black Belt Ryu",
						"trainer_name_es": "Luchador Ryu",
						"intro": "Fists of iron and relentless rage! Machoke and Primeape, show them real muscle!",
						"outro": "Down for the count! What explosive impact!",
						"team_pokemon_names": ["Machoke", "Primeape"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Black Belt",
						"trainer_title_es": "Luchador",
						"trainer_name": "Black Belt Mike",
						"trainer_name_es": "Luchador Mike",
						"intro": "Legs as sharp as blades, punches as swift as lightning! Hitmonlee and Hitmonchan, strike with perfection!",
						"outro": "Our signature forms were countered with absolute precision!",
						"team_pokemon_names": ["Hitmonlee", "Hitmonchan"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Dojo Master",
						"trainer_title_es": "Campeón del Dojo",
						"trainer_name": "Karate Master Koichi",
						"trainer_name_es": "Campeón Koichi",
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
						"trainer_title": "Tamer",
						"trainer_title_es": "Domador",
						"trainer_name": "Tamer Cole",
						"trainer_name_es": "Domador Cole",
						"intro": "Watch your step in this burnt mansion! Ekans and Vulpix, strike from the shadows!",
						"outro": "My flames and fangs couldn't stop your team!",
						"team_pokemon_names": ["Ekans", "Vulpix"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Super Nerd",
						"trainer_title_es": "Pokénerd",
						"trainer_name": "Super Nerd Leo",
						"trainer_name_es": "Pokénerd Leo",
						"intro": "Electricity sparks in the rubble! Pikachu and Jolteon, discharge maximum voltage!",
						"outro": "Our circuits blew! Super high voltage!",
						"team_pokemon_names": ["Pikachu", "Jolteon"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Team Rocket Grunt",
						"trainer_title_es": "Recluta del Equipo Rocket",
						"trainer_name": "Team Rocket Grunt",
						"trainer_name_es": "Recluta del Equipo Rocket",
						"intro": "Team Rocket searches for the secret cloning diary! Growlithe, burn them! Muk, swallow them in sludge!",
						"outro": "Boss Giovanni won't like this...",
						"team_pokemon_names": ["Growlithe", "Muk"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Poké Fan",
						"trainer_title_es": "Pokéfán",
						"trainer_name": "Poké Fan Nora",
						"trainer_name_es": "Pokéfán Nora",
						"intro": "Aren't fairy Pokémon so adorable yet fiercely strong? Wigglytuff and Clefable, show your charm!",
						"outro": "My darlings lost! You have immense fortitude!",
						"team_pokemon_names": ["Wigglytuff", "Clefable"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Hiker",
						"trainer_title_es": "Montañista",
						"trainer_name": "Hiker Bronson",
						"trainer_name_es": "Montañista Bronson",
						"intro": "Heavy rocks and tough muscle! Machop, Nidorino, and Golem, roll right over them!",
						"outro": "My rock-hard wall was shattered!",
						"team_pokemon_names": ["Machop", "Nidorino", "Golem"]
					},
					{
						"stage_num": 6,
						"trainer_title": "Rival",
						"trainer_title_es": "Rival",
						"trainer_name": "Rival Blue",
						"trainer_name_es": "Rival Azul",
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
						"trainer_title": "Tamer",
						"trainer_title_es": "Domador",
						"trainer_name": "Tamer Vince",
						"trainer_name_es": "Domador Vince",
						"intro": "Fiery sparks and feral fangs! Ponyta, Ekans, and Rattata, rush in!",
						"outro": "Burned out in seconds!",
						"team_pokemon_names": ["Ponyta", "Ekans", "Rattata"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Hiker",
						"trainer_title_es": "Montañista",
						"trainer_name": "Hiker Dusty",
						"trainer_name_es": "Montañista Dusty",
						"intro": "Volcanic magma creates the hardest minerals! Geodude, Nidorina, and Graveler, endure and strike!",
						"outro": "Cooled down and cracked open!",
						"team_pokemon_names": ["Geodude", "Nidorina", "Graveler"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Ace Trainer",
						"trainer_title_es": "Pokéexperto",
						"trainer_name": "Ace Trainer Derek",
						"trainer_name_es": "Pokéexperto Derek",
						"intro": "A single titan with colossal endurance and crushing power! Snorlax, awaken and dominate!",
						"outro": "Snorlax was toppled! Extraordinary tactics!",
						"team_pokemon_names": ["Snorlax"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Black Belt",
						"trainer_title_es": "Luchador",
						"trainer_name": "Black Belt Bruno",
						"trainer_name_es": "Luchador Bruno",
						"intro": "Blazing fists and relentless aggression! Machoke and Primeape, unleash cross chops!",
						"outro": "Knocked out! Your strength is undisputed!",
						"team_pokemon_names": ["Machoke", "Primeape"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Gym Leader Blaine",
						"trainer_title_es": "Líder Blaine",
						"trainer_name": "Gym Leader Blaine",
						"trainer_name_es": "Líder Blaine",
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
				"trainer_title": "Youngster Joey",
				"trainer_title_es": "Joven Chano",
				"trainer_name": "Youngster Joey",
				"trainer_name_es": "Joven Chano",
				"intro": "¡Mi Rattata es el mejor de todos! ¡Está en el 1% superior de los Rattata! ¡Observa!",
				"outro": "¿Qué?! ¡Pero si mi Rattata nunca había perdido!",
				"team_pokemon_names": ["Rattata", "Sentret"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Tower Sage",
				"trainer_title_es": "Sabio de la Torre",
				"trainer_name": "Sage Nico",
				"trainer_name_es": "Sabio Nico",
				"intro": "La torre se mece como un Bellsprout ante la tormenta... ¡Siente nuestra calma!",
				"outro": "Tu espíritu se mantiene firme como los cimientos de la torre.",
				"team_pokemon_names": ["Bellsprout", "Hoothoot"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Bird Keeper",
				"trainer_title_es": "Ornitólogo",
				"trainer_name": "Bird Keeper Abe",
				"trainer_name_es": "Ornitólogo Abe",
				"intro": "¡Antes de retar a Pegaso debes enfrentar a las aves del Gimnasio Malvalona! ¡Pidgey y Spearow, ataque ala!",
				"intro_es": "¡Antes de retar a Pegaso debes enfrentar a las aves del Gimnasio Malvalona! ¡Pidgey y Spearow, ataque ala!",
				"outro": "¡Qué vuelo tan feroz! Pegaso te espera más adelante.",
				"outro_es": "¡Qué vuelo tan feroz! Pegaso te espera más adelante.",
				"team_pokemon_names": ["Pidgey", "Spearow"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Elder Sage",
				"trainer_title_es": "Líder de los Sabios",
				"trainer_name": "Elder Li",
				"trainer_name_es": "Líder Li",
				"intro": "Solo los dignos alcanzan la cima. ¡Demuestra tu comunión con los espíritus!",
				"outro": "Tienes la bendición de la torre. Ve y desafía los cielos.",
				"team_pokemon_names": ["Bellsprout", "Ghastly"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Gym Leader Falkner",
				"trainer_title_es": "Líder Pegaso",
				"trainer_name": "Gym Leader Falkner",
				"trainer_name_es": "Líder Pegaso",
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
				"trainer_title": "Bug Catcher",
				"trainer_title_es": "Cazabichos",
				"trainer_name": "Bug Catcher Josh",
				"trainer_name_es": "Cazabichos Josh",
				"intro": "¡Los bichos de Azalea son los más rápidos del bosque! ¡Ledyba y Spinarak, piquen!",
				"outro": "¡Auch! ¡Nuestras redes no pudieron atraparte!",
				"team_pokemon_names": ["Ledyba", "Spinarak"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Rocket Grunt",
				"trainer_title_es": "Recluta Rocket",
				"trainer_name": "Rocket Grunt",
				"trainer_name_es": "Recluta Rocket",
				"intro": "¡Llegas tarde, mocoso! ¡Las colas de Slowpoke se venden por una fortuna en el mercado negro!",
				"outro": "¡Maldita sea! ¡El jefe Protón no estará contento!",
				"team_pokemon_names": ["Ekans", "Koffing"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Rocket Executive Proton",
				"trainer_title_es": "Ejecutivo Rocket Protón",
				"trainer_name": "Executive Proton",
				"trainer_name_es": "Ejecutivo Protón",
				"intro": "¡Soy Protón, el ejecutivo más despiadado del Team Rocket! ¿Te atreves a meterte en nuestros negocios?",
				"outro": "Grr... ¡No cantes victoria! ¡El Team Rocket renacerá de las sombras!",
				"team_pokemon_names": ["Zubat", "Koffing"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Ilex Forest Twins",
				"trainer_title_es": "Gemelos del Bosque Ilex",
				"trainer_name": "Twins Amy & May",
				"trainer_name_es": "Gemelos Amy & May",
				"intro": "¡Cuidamos el santuario del guardián del bosque! ¡Combate con nosotras!",
				"outro": "¡Vaya! ¡Eres muy fuerte!",
				"team_pokemon_names": ["Hoppip", "Paras"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Gym Leader Bugsy",
				"trainer_title_es": "Líder Antón",
				"trainer_name": "Gym Leader Bugsy",
				"trainer_name_es": "Líder Antón",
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
				"trainer_title": "Mysterious Tree",
				"trainer_title_es": "Árbol Misterioso",
				"trainer_name": "Wild Sudowoodo",
				"trainer_name_es": "Sudowoodo Silvestre",
				"intro": "¡El árbol misterioso de la Ruta 36 cobra vida al regarlo! ¡Es un Sudowoodo enfurecido!",
				"outro": "¡Sudowoodo se calma y huye hacia el follaje!",
				"team_pokemon_names": ["Sudowoodo"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Park Trainer",
				"trainer_title_es": "Entrenador del Parque",
				"trainer_name": "Trainer Nick",
				"trainer_name_es": "Entrenador Nick",
				"intro": "¡Bienvenido al Concurso de Captura de Bichos del Parque Nacional! ¡Yanma y Spinarak van por el primer puesto!",
				"outro": "¡Vaya puntuación de combate! Mereces el premio mayor.",
				"team_pokemon_names": ["Yanma", "Spinarak"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Beauty",
				"trainer_title_es": "Chica Bonita",
				"trainer_name": "Beauty Victoria",
				"trainer_name_es": "Chica Bonita Victoria",
				"intro": "¿Te gustan los trucos impredecibles? ¡El Metrónomo de mi Clefairy te dejará boquiabierto!",
				"outro": "¡Ay no! ¡Salió el movimiento equivocado!",
				"team_pokemon_names": ["Clefairy"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Gym Lass",
				"trainer_title_es": "Animadora del Gimnasio",
				"trainer_name": "Lass Bridget",
				"trainer_name_es": "Animadora Bridget",
				"intro": "¡Ciudad Trigal tiene el gimnasio más dulce y tierno! ¡Snubbull y Jigglypuff, a la carga!",
				"outro": "¡Blanca te va a dar una lección que no olvidarás!",
				"team_pokemon_names": ["Snubbull", "Jigglypuff"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Gym Leader Whitney",
				"trainer_title_es": "Líder Blanca",
				"trainer_name": "Gym Leader Whitney",
				"trainer_name_es": "Líder Blanca",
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
				"trainer_title": "Medium",
				"trainer_title_es": "Médium",
				"trainer_name": "Medium Martha",
				"trainer_name_es": "Médium Martha",
				"intro": "Los espíritus susurran historias del fuego y la torre... ¡Escucha su mensaje espectral!",
				"outro": "Tu aura disipa las sombras de este santuario.",
				"team_pokemon_names": ["Drowzee", "Ghastly"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Mystic Seeker Eusine",
				"trainer_title_es": "Investigador Eusine",
				"trainer_name": "Mystic Seeker Eusine",
				"trainer_name_es": "Investigador Eusine",
				"intro": "¡He seguido el rastro de Suicune por todo Johto! ¿Eres tú quien despertó a las tres bestias legendarias?",
				"outro": "¡Un talento digno de un maestro! Seguiré buscando a Suicune en el norte.",
				"team_pokemon_names": ["Drowzee", "Electrode"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Tower Shadow",
				"trainer_title_es": "Sombra de la Torre",
				"trainer_name": "Spectral Spirit",
				"trainer_name_es": "Espíritu Espectral",
				"intro": "¡Las cenizas de la torre aún arden con rencor! ¡Gastly y Misdreavus atacarán desde la oscuridad!",
				"outro": "Las llamas se apagan en paz...",
				"team_pokemon_names": ["Ghastly", "Misdreavus"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Kimono Girl Sayo",
				"trainer_title_es": "Chica Kimono Sayo",
				"trainer_name": "Kimono Girl Sayo",
				"trainer_name_es": "Chica Kimono Sayo",
				"intro": "Danzamos en el Teatro de Danza de Ciudad Iris. ¡Admira el equilibrio entre la luz de Espeon y la noche de Umbreon!",
				"outro": "Una danza de combate exquisita.",
				"team_pokemon_names": ["Espeon", "Umbreon"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Gym Leader Morty",
				"trainer_title_es": "Líder Morti",
				"trainer_name": "Gym Leader Morty",
				"trainer_name_es": "Líder Morti",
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
				"trainer_title": "Lighthouse Sailor",
				"trainer_title_es": "Marinero del Faro",
				"trainer_name": "Sailor Ernest",
				"trainer_name_es": "Marinero Ernest",
				"intro": "¡El faro está a oscuras y Amphy está débil! ¡Poliwag y Machop, mantengan despejadas las escaleras!",
				"outro": "¡Mis músculos no aguantaron el viaje!",
				"team_pokemon_names": ["Poliwag", "Machop"]
			},
			{
				"stage_num": 2,
				"trainer_title": "Lighthouse Gentleman",
				"trainer_title_es": "Caballero del Faro",
				"trainer_name": "Gentleman Alfred",
				"trainer_name_es": "Caballero Alfred",
				"intro": "Subir hasta la cima requiere elegancia y compostura. ¡Growlithe y Ponyta, al rescate!",
				"outro": "Un combate sumamente caballeroso.",
				"team_pokemon_names": ["Growlithe", "Ponyta"]
			},
			{
				"stage_num": 3,
				"trainer_title": "Fisherman Tully",
				"trainer_title_es": "Pescador Tully",
				"trainer_name": "Fisherman Tully",
				"trainer_name_es": "Pescador Tully",
				"intro": "¡Los remolinos submarinos ocultan criaturas formidables! ¡Tentacool y Corsola, salpiquen!",
				"outro": "¡Me diste vuelta el barco con esa potencia!",
				"team_pokemon_names": ["Tentacool", "Corsola"]
			},
			{
				"stage_num": 4,
				"trainer_title": "Swimmer Katie",
				"trainer_title_es": "Buceadora Katie",
				"trainer_name": "Swimmer Katie",
				"trainer_name_es": "Buceadora Katie",
				"intro": "Las corrientes de Orquídea son veloces como el agua. ¡Mareep y Seadra, adelante!",
				"outro": "¡Qué brazada más fuerte tienes!",
				"team_pokemon_names": ["Mareep", "Seadra"]
			},
			{
				"stage_num": 5,
				"trainer_title": "Dojo Black Belt",
				"trainer_title_es": "Karateka del Dojo",
				"trainer_name": "Black Belt Yoshi",
				"trainer_name_es": "Karateka Yoshi",
				"intro": "¡En Ciudad Orquídea rompemos rocas con las manos vacías! ¡Hitmonlee y Machop, golpe certero!",
				"outro": "¡Osu! ¡Tu disciplina supera a la mía!",
				"team_pokemon_names": ["Machop", "Hitmonlee"]
			},
			{
				"stage_num": 6,
				"trainer_title": "Gym Leader Chuck",
				"trainer_title_es": "Líder Aníbal",
				"trainer_name": "Gym Leader Chuck",
				"trainer_name_es": "Líder Aníbal",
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
						"trainer_title": "Rocket Grunt",
						"trainer_title_es": "Recluta Rocket",
						"trainer_name": "Rocket Grunt",
						"trainer_name_es": "Recluta Rocket",
						"intro": "¡Alto ahí! ¡Los pasadizos bajo Ciudad Trigal pertenecen ahora al Team Rocket! ¡Rattata y Zubat, ataquen!",
						"intro_es": "¡Alto ahí! ¡Los pasadizos bajo Ciudad Trigal pertenecen ahora al Team Rocket! ¡Rattata y Zubat, ataquen!",
						"outro": "¡Maldición, logró pasar la primera compuerta!",
						"outro_es": "¡Maldición, logró pasar la primera compuerta!",
						"team_pokemon_names": ["Rattata", "Zubat"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Rocket Scientist",
						"trainer_title_es": "Científico Rocket",
						"trainer_name": "Scientist Mitch",
						"trainer_name_es": "Científico Mitch",
						"intro": "¡Nuestros experimentos sónicos enloquecerán a los Pokémon! ¡Magnemite y Grimer, ataquen!",
						"outro": "¡Nuestra tecnología de ondas falló!",
						"team_pokemon_names": ["Magnemite", "Grimer"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Tunnel Burglar",
						"trainer_title_es": "Ladrón del Túnel",
						"trainer_name": "Burglar Duncan",
						"trainer_name_es": "Ladrón Duncan",
						"intro": "¡Jejeje! ¡Los interruptores del almacén están cerrados bajo llave! ¡Koffing, Ekans y Zubat, a la carga!",
						"intro_es": "¡Jejeje! ¡Los interruptores del almacén están cerrados bajo llave! ¡Koffing, Ekans y Zubat, a la carga!",
						"outro": "¡Argh! ¡Toma el código de las puertas, pero no llegarás al Director!",
						"outro_es": "¡Argh! ¡Toma el código de las puertas, pero no llegarás al Director!",
						"team_pokemon_names": ["Koffing", "Ekans", "Zubat"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Elite Rocket Grunt",
						"trainer_title_es": "Recluta Élite Rocket",
						"trainer_name": "Elite Rocket Grunt",
						"trainer_name_es": "Recluta Élite Rocket",
						"intro": "¡Nadie se acerca a la oficina del falso Director! ¡Raticate y Golbat, acaben con este intruso!",
						"intro_es": "¡Nadie se acerca a la oficina del falso Director! ¡Raticate y Golbat, acaben con este intruso!",
						"outro": "¡Ejecutivo Petrel, el intruso está justo afuera!",
						"outro_es": "¡Ejecutivo Petrel, el intruso está justo afuera!",
						"team_pokemon_names": ["Raticate", "Golbat"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Fake Director",
						"trainer_title_es": "Falso Director",
						"trainer_name": "Executive Petrel (Disguise)",
						"trainer_name_es": "Ejecutivo Petrel (Disfraz)",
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
						"trainer_title": "Rocket Grunt",
						"trainer_title_es": "Recluta Rocket",
						"trainer_name": "Rocket Grunt",
						"trainer_name_es": "Recluta Rocket",
						"intro": "¡La planta baja de la Torre Radio está bloqueada! ¡Rattata y Zubat, detengan al entrometido!",
						"intro_es": "¡La planta baja de la Torre Radio está bloqueada! ¡Rattata y Zubat, detengan al entrometido!",
						"outro": "¡Subió por las escaleras hacia el segundo piso!",
						"outro_es": "¡Subió por las escaleras hacia el segundo piso!",
						"team_pokemon_names": ["Rattata", "Zubat"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Rocket Guard",
						"trainer_title_es": "Guardia Rocket",
						"trainer_name": "Rocket Guard",
						"trainer_name_es": "Guardia Rocket",
						"intro": "¡Nadie interrumpe nuestra transmisión especial! ¡Ekans y Grimer, bloqueen el estudio!",
						"intro_es": "¡Nadie interrumpe nuestra transmisión especial! ¡Ekans y Grimer, bloqueen el estudio!",
						"outro": "¡El estudio de transmisión quedó despejado!",
						"outro_es": "¡El estudio de transmisión quedó despejado!",
						"team_pokemon_names": ["Ekans", "Grimer"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Rocket Scientist",
						"trainer_title_es": "Científico Rocket",
						"trainer_name": "Scientist Rich",
						"trainer_name_es": "Científico Rich",
						"intro": "¡Estamos amplificando la antena al máximo voltaje! ¡Magnemite y Voltorb, sobrecarga!",
						"intro_es": "¡Estamos amplificando la antena al máximo voltaje! ¡Magnemite y Voltorb, sobrecarga!",
						"outro": "¡Mis circuitos se fundieron! ¡Cuidado con los ejecutivos arriba!",
						"outro_es": "¡Mis circuitos se fundieron! ¡Cuidado con los ejecutivos arriba!",
						"team_pokemon_names": ["Magnemite", "Voltorb"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Executive Petrel",
						"trainer_title_es": "Ejecutivo Petrel",
						"trainer_name": "Executive Petrel",
						"trainer_name_es": "Ejecutivo Petrel",
						"intro": "¡No permitiremos que nadie interrumpa nuestra llamada a Giovanni! ¡Houndour y Koffing, elimínenlo!",
						"outro": "¡El jefe Archer en el mirador se encargará de ti!",
						"team_pokemon_names": ["Houndour", "Koffing"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Executive Archer",
						"trainer_title_es": "Comandante Archer",
						"trainer_name": "Executive Archer",
						"trainer_name_es": "Comandante Archer",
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
						"trainer_title": "Gym Apprentice",
						"trainer_title_es": "Aprendiz del Gimnasio",
						"trainer_name": "Sailor Owen",
						"trainer_name_es": "Marinero Owen",
						"intro": "¡Antes de enfrentar a la Líder Yasmina tendrás que superar nuestra guardia de acero y electricidad!",
						"outro": "¡Tu equipo está listo para enfrentar a Steelix!",
						"team_pokemon_names": ["Magnemite", "Voltorb"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Gym Leader Jasmine",
						"trainer_title_es": "Líder Yasmina",
						"trainer_name": "Gym Leader Jasmine",
						"trainer_name_es": "Líder Yasmina",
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
						"trainer_title": "Rocket Guard",
						"trainer_title_es": "Guardia Rocket",
						"trainer_name": "Rocket Guard",
						"trainer_name_es": "Guardia Rocket",
						"intro": "¡La contraseña no te servirá de nada! ¡Zubat y Grimer, custodia de perímetro!",
						"outro": "¡Lance y este entrenador rompieron la puerta!",
						"team_pokemon_names": ["Zubat", "Grimer"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Rocket Grunt",
						"trainer_title_es": "Recluta Rocket",
						"trainer_name": "Rocket Grunt",
						"trainer_name_es": "Recluta Rocket",
						"intro": "¡Activaron las alarmas de las estatuas Persian! ¡Rattata y Koffing, cierren el pasillo!",
						"intro_es": "¡Activaron las alarmas de las estatuas Persian! ¡Rattata y Koffing, cierren el pasillo!",
						"outro": "¡No pude detener el avance hacia la sala de máquinas!",
						"outro_es": "¡No pude detener el avance hacia la sala de máquinas!",
						"team_pokemon_names": ["Rattata", "Koffing"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Rocket Scientist",
						"trainer_title_es": "Científico Rocket",
						"trainer_name": "Scientist Ross",
						"trainer_name_es": "Científico Ross",
						"intro": "¡Nuestras ondas de radio fuerzan la evolución de los Pokémon del Lago! ¡Magnemite, Voltorb y Grimer, defiendan la consola!",
						"intro_es": "¡Nuestras ondas de radio fuerzan la evolución de los Pokémon del Lago! ¡Magnemite, Voltorb y Grimer, defiendan la consola!",
						"outro": "¡El panel de control quedó dañado!",
						"outro_es": "¡El panel de control quedó dañado!",
						"team_pokemon_names": ["Magnemite", "Voltorb", "Grimer"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Rocket Executive",
						"trainer_title_es": "Comandante Rocket",
						"trainer_name": "Rocket Executive",
						"trainer_name_es": "Comandante Rocket",
						"intro": "¡No dejaré que tú ni Lance lleguen al generador principal! ¡Golbat y Raticate, ataque total!",
						"intro_es": "¡No dejaré que tú ni Lance lleguen al generador principal! ¡Golbat y Raticate, ataque total!",
						"outro": "¡Ejecutiva Ariana, necesitamos refuerzos inmediatos!",
						"outro_es": "¡Ejecutiva Ariana, necesitamos refuerzos inmediatos!",
						"team_pokemon_names": ["Golbat", "Raticate"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Executive Ariana",
						"trainer_title_es": "Ejecutiva Ariana",
						"trainer_name": "Executive Ariana",
						"trainer_name_es": "Ejecutiva Ariana",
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
						"trainer_title": "Skier",
						"trainer_title_es": "Esquiadora",
						"trainer_name": "Skier Roxanne",
						"trainer_name_es": "Esquiadora Roxanne",
						"intro": "¡El hielo de Caoba no perdona ningún resbalón! ¡Swinub y Delibird, ventisca!",
						"outro": "¡Qué cálido combate a pesar del frío!",
						"team_pokemon_names": ["Swinub", "Delibird"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Gym Leader Pryce",
						"trainer_title_es": "Líder Fredo",
						"trainer_name": "Gym Leader Pryce",
						"trainer_name_es": "Líder Fredo",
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
						"trainer_title": "Hiker",
						"trainer_title_es": "Montañero",
						"trainer_name": "Hiker Devin",
						"trainer_name_es": "Montañero Devin",
						"intro": "¡Ten cuidado con los carámbanos! ¡Smoochum y Swinub, viento helado!",
						"outro": "¡Vaya paso firme tienes!",
						"team_pokemon_names": ["Smoochum", "Swinub"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Skier",
						"trainer_title_es": "Esquiadora",
						"trainer_name": "Skier Clara",
						"trainer_name_es": "Esquiadora Clara",
						"intro": "¡Si te deslizas sin rumbo quedarás atrapado en la escarcha! ¡Seel y Swinub, nieve polvo!",
						"intro_es": "¡Si te deslizas sin rumbo quedarás atrapado en la escarcha! ¡Seel y Swinub, nieve polvo!",
						"outro": "¡Qué equilibrio tan envidiable sobre el hielo!",
						"outro_es": "¡Qué equilibrio tan envidiable sobre el hielo!",
						"team_pokemon_names": ["Seel", "Swinub"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Hiker",
						"trainer_title_es": "Montañero",
						"trainer_name": "Hiker Hugo",
						"trainer_name_es": "Montañero Hugo",
						"intro": "¡Las rocas congeladas de este túnel esconden grandes desafíos! ¡Zubat y Delibird, adelante!",
						"intro_es": "¡Las rocas congeladas de este túnel esconden grandes desafíos! ¡Zubat y Delibird, adelante!",
						"outro": "¡Abriste el paso hacia los niveles inferiores!",
						"outro_es": "¡Abriste el paso hacia los niveles inferiores!",
						"team_pokemon_names": ["Zubat", "Delibird"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Arctic Explorer",
						"trainer_title_es": "Explorador Ártico",
						"trainer_name": "Explorer Erik",
						"trainer_name_es": "Explorador Erik",
						"intro": "¡El frío del fondo de la Ruta Helada congela hasta el acero! ¡Golbat y Delibird, ráfaga polar!",
						"intro_es": "¡El frío del fondo de la Ruta Helada congela hasta el acero! ¡Golbat y Delibird, ráfaga polar!",
						"outro": "¡Tu equipo resiste incluso la tormenta más helada!",
						"outro_es": "¡Tu equipo resiste incluso la tormenta más helada!",
						"team_pokemon_names": ["Golbat", "Delibird"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Ace Explorer",
						"trainer_title_es": "Explorador de Élite",
						"trainer_name": "Ace Trainer Paul",
						"trainer_name_es": "Entrenador Paul",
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
						"trainer_title": "Dragon Tamer",
						"trainer_title_es": "Domador de Dragones",
						"trainer_name": "Dragon Tamer Cody",
						"trainer_name_es": "Domador Cody",
						"intro": "¡Descendemos del clan de dragones de Lance! ¡Dratini y Horsea, ráfaga de dragón!",
						"outro": "¡Débora no tendrá piedad contigo!",
						"team_pokemon_names": ["Dratini", "Horsea"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Gym Leader Clair",
						"trainer_title_es": "Líder Débora",
						"trainer_name": "Gym Leader Clair",
						"trainer_name_es": "Líder Débora",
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
						"trainer_title": "Shrine Apprentice",
						"trainer_title_es": "Aprendiz del Santuario",
						"trainer_name": "Dragon Clan Apprentice",
						"trainer_name_es": "Aprendiz del Clan Dragón",
						"intro": "Solo quienes respetan a los dragones pueden acceder al altar. ¡Dratini y Horsea, pongan a prueba su espíritu!",
						"outro": "Tu vínculo es digno. Avanza por las aguas sagradas.",
						"team_pokemon_names": ["Dratini", "Horsea"]
					},
					{
						"stage_num": 2,
						"trainer_title": "Shrine Disciple",
						"trainer_title_es": "Discípulo del Santuario",
						"trainer_name": "Disciple Dario",
						"trainer_name_es": "Discípulo Darío",
						"intro": "¡Incluso el más humilde Magikarp sueña con remontar la cascada! ¡Magikarp y Dratini, adelante!",
						"intro_es": "¡Incluso el más humilde Magikarp sueña con remontar la cascada! ¡Magikarp y Dratini, adelante!",
						"outro": "Comprendes la paciencia que forja a un verdadero dragón.",
						"outro_es": "Comprendes la paciencia que forja a un verdadero dragón.",
						"team_pokemon_names": ["Magikarp", "Dratini"]
					},
					{
						"stage_num": 3,
						"trainer_title": "Dragon Tamer",
						"trainer_title_es": "Domadragones",
						"trainer_name": "Dragon Tamer Kenji",
						"trainer_name_es": "Domadragones Kenji",
						"intro": "¡Dos crías de dragón unidas en perfecta armonía! ¡Dratini, muestren su fuerza ancestral!",
						"intro_es": "¡Dos crías de dragón unidas en perfecta armonía! ¡Dratini, muestren su fuerza ancestral!",
						"outro": "Tu temple refleja el respeto que exige el Clan Dragón.",
						"outro_es": "Tu temple refleja el respeto que exige el Clan Dragón.",
						"team_pokemon_names": ["Dratini", "Dratini"]
					},
					{
						"stage_num": 4,
						"trainer_title": "Altar Guardian",
						"trainer_title_es": "Guardiana del Altar",
						"trainer_name": "Guardian Elena",
						"trainer_name_es": "Guardiana Elena",
						"intro": "Las corrientes del santuario protegen la entrada al altar mayor. ¡Seadra y Dratini, furia del remolino!",
						"intro_es": "Las corrientes del santuario protegen la entrada al altar mayor. ¡Seadra y Dratini, furia del remolino!",
						"outro": "Las puertas del santuario se abren ante ti. El Venerable te aguarda.",
						"outro_es": "Las puertas del santuario se abren ante ti. El Venerable te aguarda.",
						"team_pokemon_names": ["Seadra", "Dratini"]
					},
					{
						"stage_num": 5,
						"trainer_title": "Shrine Elder",
						"trainer_title_es": "Venerable del Santuario",
						"trainer_name": "Dragon Clan Elder",
						"trainer_name_es": "Venerable del Clan Dragón",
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
