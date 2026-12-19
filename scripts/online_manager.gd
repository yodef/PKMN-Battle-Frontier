extends Node

# Gestor de salas y sincronización multijugador en línea usando Google Cloud Firestore
# Pokemon Battle Frontier

signal room_created(room_code: String)
signal room_joined(success: bool, message: String)
signal guest_connected(guest_name: String, guest_team: Array)
signal guest_ready_changed(is_ready: bool)
signal opponent_team_updated(new_team: Array)
signal match_ready_to_start()
signal opponent_action_received(action: Dictionary)
signal opponent_left_or_surrendered()
signal guest_disconnected_from_lobby()
signal rematch_room_ready()
signal sync_error(message: String)
signal tourney_state_updated(state: Dictionary)
signal tourney_error(message: String)
signal tourney_match_launch_ready(match_info: Dictionary)

# Señales del Modo Co-op 2v2
signal coop_state_updated(state: Dictionary)
signal coop_battle_launch(state: Dictionary)
signal coop_action_received(action: Dictionary)
signal coop_partner_left()
signal coop_error(message: String)

# Señales unificadas de Chat en Sala, Moderación (Kick/Mute) y Privacidad
signal room_chat_updated(room_kind: String, messages: Array)
signal room_moderation_updated(room_kind: String, mod_state: Dictionary)
signal kicked_from_room(room_kind: String, reason: String)

const BASE_ROOMS_URL: String = "https://firestore.googleapis.com/v1/projects/" + CloudSync.PROJECT_ID + "/databases/(default)/documents/rooms"
const MAX_ROOM_CHAT_MESSAGES: int = 25
const MAX_ROOM_CHAT_LEN: int = 140

var is_online_match: bool = false
var is_host: bool = false
var room_code: String = ""
var my_role: String = "" # "HOST" o "GUEST"
var opponent_name: String = ""
var opponent_team_ids: Array = []

# Privacidad, Chat y Moderación PvP 1v1
var room_is_private: bool = false
var room_guest_email: String = ""
var room_chat_messages: Array = []
var room_muted_users: Array = []
var room_kicked_users: Array = []
var room_invited_emails: Array = []
var room_invited_aliases: Array = []
var _last_pvp_chat_hash: String = ""
var _last_pvp_mod_hash: String = ""
var _last_coop_chat_hash: String = ""
var _last_coop_mod_hash: String = ""
var _last_tourney_chat_hash: String = ""
var _last_tourney_mod_hash: String = ""
var _coop_last_hb_msec: int = 0

var is_guest_ready: bool = false
var is_starting_match: bool = false
var is_guest_connected_emitted: bool = false
var is_waiting_rematch_reset: bool = false

var _session_gen: int = 0
var current_match_gen: int = 1
var last_launched_match_gen: int = 0
var last_processed_seq: int = 0
var current_turn_role: String = "HOST"
var is_polling: bool = false
var poll_timer: Timer = null
var current_http_req: HTTPRequest = null
var _last_host_heartbeat_msec: int = 0

# --- ONLINE TOURNEY (8-PLAYER BRACKET) STATE ---
var is_in_tourney: bool = false
var tourney_code: String = ""
var tourney_is_owner: bool = false
var tourney_my_uid: String = ""
var tourney_state: Dictionary = {}
var tourney_poll_timer: Timer = null
var _tourney_poll_http: HTTPRequest = null
var _tourney_poll_start_msec: int = 0
var _tourney_launched_match_idx: int = -1
var _tourney_last_hb_msec: int = 0
var tourney_local_eliminated: bool = false
var tourney_local_placement: int = 0
var _tourney_local_results: Dictionary = {}

func _now_unix() -> int:
	return int(Time.get_unix_time_from_system())

func _cleanup_previous_host_waiting_rooms(host_email: String, keep_code: String) -> void:
	var clean_email = host_email.strip_edges().to_lower()
	if clean_email.is_empty():
		return
	var list_url = "%s?key=%s&pageSize=100" % [BASE_ROOMS_URL, CloudSync.API_KEY]
	var http = HTTPRequest.new()
	http.timeout = 8.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, b: PackedByteArray):
		http.queue_free()
		if code < 200 or code >= 300:
			return
		var parsed = JSON.parse_string(b.get_string_from_utf8())
		if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("documents"):
			return
		for doc in parsed.get("documents", []):
			if typeof(doc) != TYPE_DICTIONARY or not doc.has("fields"):
				continue
			var f = doc["fields"]
			var status = str(f.get("status", {}).get("stringValue", ""))
			var h_em = str(f.get("host_email", {}).get("stringValue", "")).strip_edges().to_lower()
			var r_code = str(f.get("room_code", {}).get("stringValue", "")).strip_edges().to_upper()
			if status == "WAITING" and h_em == clean_email and not r_code.is_empty() and r_code != keep_code:
				var del_http = HTTPRequest.new()
				del_http.timeout = 5.0
				add_child(del_http)
				del_http.request_completed.connect(func(_r2, _c2, _h2, _b2): del_http.queue_free())
				var del_url = "%s/%s?key=%s" % [BASE_ROOMS_URL, r_code, CloudSync.API_KEY]
				del_http.request(del_url, _get_nocache_headers(), HTTPClient.METHOD_DELETE)
	)
	var err = http.request(list_url, _get_nocache_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()

func _ready() -> void:
	poll_timer = Timer.new()
	poll_timer.one_shot = false
	poll_timer.wait_time = 1.0
	poll_timer.timeout.connect(_on_poll_tick)
	add_child(poll_timer)

	tourney_poll_timer = Timer.new()
	tourney_poll_timer.one_shot = false
	tourney_poll_timer.wait_time = 1.8
	tourney_poll_timer.timeout.connect(_on_tourney_poll_tick)
	add_child(tourney_poll_timer)

# Genera un código de sala aleatorio y legible de 4 letras/dígitos (sin caracteres ambiguos como O, 0, I, 1)
func generate_room_code() -> String:
	var chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
	var code = ""
	for i in range(4):
		code += chars[randi() % chars.length()]
	return code

# Convierte un diccionario simple a formato de campos de Firestore
func _dict_to_firestore_fields(data: Dictionary) -> Dictionary:
	var fields = {}
	for k in data.keys():
		var val = data[k]
		if typeof(val) == TYPE_STRING:
			fields[k] = { "stringValue": val }
		elif typeof(val) == TYPE_INT:
			fields[k] = { "integerValue": val }
		elif typeof(val) == TYPE_FLOAT:
			fields[k] = { "doubleValue": val }
		elif typeof(val) == TYPE_BOOL:
			fields[k] = { "booleanValue": val }
		elif typeof(val) == TYPE_ARRAY or typeof(val) == TYPE_DICTIONARY:
			fields[k] = { "stringValue": JSON.stringify(val) }
		else:
			fields[k] = { "stringValue": str(val) }
	return fields

# Convierte los campos de un documento de Firestore a un diccionario simple de GDScript
func _firestore_fields_to_dict(fields: Dictionary) -> Dictionary:
	var result = {}
	for k in fields.keys():
		var field_obj = fields[k]
		if not field_obj is Dictionary:
			continue
		if field_obj.has("stringValue"):
			result[k] = field_obj["stringValue"]
		elif field_obj.has("integerValue"):
			result[k] = int(field_obj["integerValue"])
		elif field_obj.has("booleanValue"):
			result[k] = bool(field_obj["booleanValue"])
		elif field_obj.has("doubleValue"):
			result[k] = float(field_obj["doubleValue"])
		elif field_obj.has("arrayValue"):
			var arr = []
			var values = field_obj["arrayValue"].get("values", [])
			for item in values:
				if not item is Dictionary:
					continue
				if item.has("integerValue"):
					arr.append(int(item["integerValue"]))
				elif item.has("stringValue"):
					var s = str(item["stringValue"])
					if s.is_valid_int():
						arr.append(s.to_int())
					else:
						arr.append(s)
				elif item.has("doubleValue"):
					arr.append(float(item["doubleValue"]))
				elif item.has("booleanValue"):
					arr.append(bool(item["booleanValue"]))
			result[k] = arr
	return result

func _get_nocache_headers(content_type_json: bool = false) -> PackedStringArray:
	var hdrs = [
		"Cache-Control: no-cache, no-store, must-revalidate",
		"Pragma: no-cache"
	]
	if content_type_json:
		hdrs.append("Content-Type: application/json")
	return PackedStringArray(hdrs)

# Construye la URL de PATCH con updateMask para que Firestore NO borre los otros campos del documento
func _build_patch_url(target_code: String, fields_dict: Dictionary) -> String:
	var mask_parts = PackedStringArray()
	for k in fields_dict.keys():
		mask_parts.append("updateMask.fieldPaths=%s" % str(k))
	var query_mask = "&".join(mask_parts)
	if query_mask.is_empty():
		return "%s/%s?key=%s" % [BASE_ROOMS_URL, target_code, CloudSync.API_KEY]
	return "%s/%s?key=%s&%s" % [BASE_ROOMS_URL, target_code, CloudSync.API_KEY, query_mask]

# --- CREAR SALA (HOST) ---
func create_room(host_name: String, host_team: Array, callback: Callable = Callable(), target_friend: Dictionary = {}, fixed_code: String = "", is_private: bool = false) -> void:
	reset_session()
	var my_gen = _session_gen
	var target_code = fixed_code.strip_edges().to_upper() if not fixed_code.strip_edges().is_empty() else generate_room_code()
	room_code = target_code
	is_online_match = true
	is_host = true
	my_role = "HOST"
	last_processed_seq = 0
	current_match_gen = 1
	last_launched_match_gen = 0
	current_turn_role = "HOST"
	is_guest_ready = false
	is_starting_match = false
	is_waiting_rematch_reset = false
	
	var url = "%s/%s?key=%s" % [BASE_ROOMS_URL, target_code, CloudSync.API_KEY]
	var h_email = GameData.profile_email if GameData else ""
	var t_email = str(target_friend.get("email", "")).strip_edges()
	var t_alias = str(target_friend.get("alias", "")).strip_edges()
	var effective_private: bool = is_private or (not t_email.is_empty()) or (not t_alias.is_empty())
	var inv_emails: Array = []
	var inv_aliases: Array = []
	if not t_email.is_empty():
		inv_emails.append(t_email.to_lower())
	if not t_alias.is_empty():
		inv_aliases.append(t_alias)
	room_is_private = effective_private
	room_invited_emails = inv_emails.duplicate()
	room_invited_aliases = inv_aliases.duplicate()
	var is_trn_sub: bool = (not fixed_code.strip_edges().is_empty()) and (GameData != null and GameData.is_online_tourney_mode)
	
	var now_u = _now_unix()
	_last_host_heartbeat_msec = Time.get_ticks_msec()
	var room_data = {
		"room_code": target_code,
		"room_type": "PVP",
		"is_tourney_submatch": is_trn_sub,
		"is_private": effective_private,
		"status": "WAITING",
		"match_gen": 1,
		"host_name": host_name,
		"host_email": h_email,
		"host_team": host_team,
		"target_friend_email": t_email,
		"target_friend_alias": t_alias,
		"invited_emails_json": JSON.stringify(inv_emails),
		"invited_aliases_json": JSON.stringify(inv_aliases),
		"guest_name": "",
		"guest_email": "",
		"guest_team": [],
		"guest_ready": false,
		"chat_json": "[]",
		"muted_users_json": "[]",
		"kicked_users_json": "[]",
		"current_turn": "HOST",
		"action_seq": 0,
		"last_action_json": "{}",
		"created_unix": now_u,
		"updated_unix": now_u,
		"updated_at": Time.get_datetime_string_from_system(true)
	}
	_cleanup_previous_host_waiting_rooms(h_email, target_code)
	
	var payload = { "fields": _dict_to_firestore_fields(room_data) }
	var body = JSON.stringify(payload)
	var headers = _get_nocache_headers(true)
	
	var http = HTTPRequest.new()
	http.timeout = 8.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, _b: PackedByteArray):
		http.queue_free()
		if my_gen != _session_gen or not is_host or room_code != target_code:
			print("[OnlineManager] ⚠️ create_room callback ignorado: sesión reiniciada o cancelada.")
			return
		if code >= 200 and code < 300:
			print("[OnlineManager] 🏠 Sala creada con código: ", target_code)
			start_polling()
			room_created.emit(target_code)
			if callback.is_valid():
				callback.call(true, target_code)
		else:
			print("[OnlineManager] ❌ Error creando sala en Firestore: ", code)
			is_online_match = false
			sync_error.emit("No se pudo crear la sala en Google Cloud.")
			if callback.is_valid():
				callback.call(false, "Error %d" % code)
	)
	var err = http.request(url, headers, HTTPClient.METHOD_PATCH, body)
	if err != OK:
		http.queue_free()
		is_online_match = false
		if callback.is_valid():
			callback.call(false, "Error de red %d" % err)

# --- UNIRSE A SALA (GUEST) ---
func join_room(target_code: String, guest_name: String, guest_team: Array, callback: Callable = Callable()) -> void:
	reset_session()
	var my_gen = _session_gen
	
	var clean_code = target_code.strip_edges().to_upper()
	var regex = RegEx.new()
	if regex.compile("[^A-Z0-9]") == OK:
		clean_code = regex.sub(clean_code, "", true)
		
	if clean_code.length() != 4:
		var err_msg = "Invalid room code (must be exactly 4 letters or digits)."
		room_joined.emit(false, err_msg)
		if callback.is_valid():
			callback.call(false, err_msg)
		return
		
	var url = "%s/%s?key=%s" % [BASE_ROOMS_URL, clean_code, CloudSync.API_KEY]
	
	var http = HTTPRequest.new()
	http.timeout = 8.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, b: PackedByteArray):
		http.queue_free()
		if my_gen != _session_gen:
			print("[OnlineManager] ⚠️ join_room response ignored (session changed).")
			return
			
		if code == 200:
			var resp_text = b.get_string_from_utf8()
			var parsed = JSON.parse_string(resp_text)
			if typeof(parsed) == TYPE_DICTIONARY and parsed.has("fields"):
				var dict = _firestore_fields_to_dict(parsed["fields"])
				var status = str(dict.get("status", ""))
				if status == "CLOSED":
					var msg = "Room '%s' was closed or is no longer available." % clean_code
					room_joined.emit(false, msg)
					if callback.is_valid():
						callback.call(false, msg)
					return
				elif status == "IN_BATTLE":
					var msg = "Room '%s' is already in an active battle." % clean_code
					room_joined.emit(false, msg)
					if callback.is_valid():
						callback.call(false, msg)
					return

				# Check privacy & kick moderation before joining
				var r_priv = bool(dict.get("is_private", false))
				var r_inv_emails = _parse_string_array_json(dict.get("invited_emails_json", "[]"))
				var r_inv_aliases = _parse_string_array_json(dict.get("invited_aliases_json", "[]"))
				var r_kicked = _parse_string_array_json(dict.get("kicked_users_json", "[]"))
				var my_em = GameData.profile_email if GameData else ""
				var jcheck = can_user_join_room(
					r_priv,
					str(dict.get("host_email", "")),
					str(dict.get("host_name", "")),
					r_inv_emails,
					r_inv_aliases,
					str(dict.get("target_friend_email", "")),
					str(dict.get("target_friend_alias", "")),
					r_kicked,
					guest_name,
					my_em
				)
				if not bool(jcheck.get("allowed", true)):
					var deny_msg = GameData.tr_text(str(jcheck.get("reason_en", "")), str(jcheck.get("reason_es", "")))
					room_joined.emit(false, deny_msg)
					if callback.is_valid():
						callback.call(false, deny_msg)
					return
					
				# Read Host data
				room_code = clean_code
				is_online_match = true
				is_host = false
				my_role = "GUEST"
				room_is_private = r_priv
				room_invited_emails = r_inv_emails
				room_invited_aliases = r_inv_aliases
				room_kicked_users = r_kicked
				room_muted_users = _parse_string_array_json(dict.get("muted_users_json", "[]"))
				room_chat_messages = _parse_chat_json(dict.get("chat_json", "[]"))
				is_guest_ready = false
				is_starting_match = false
				is_waiting_rematch_reset = false
				current_match_gen = max(1, int(dict.get("match_gen", 1)))
				last_launched_match_gen = current_match_gen - 1
				opponent_name = str(dict.get("host_name", "Host"))
				var raw_h_team = str(dict.get("host_team", "[]"))
				var parsed_h_team = JSON.parse_string(raw_h_team)
				if typeof(parsed_h_team) == TYPE_ARRAY:
					opponent_team_ids = parsed_h_team
				else:
					opponent_team_ids = []
					
				# Update room with Guest data and set GUEST_JOINED
				_confirm_guest_join(clean_code, guest_name, guest_team, callback, my_gen)
				return
				
			var msg = "Room '%s' does not contain valid data." % clean_code
			room_joined.emit(false, msg)
			if callback.is_valid():
				callback.call(false, msg)
		elif code == 404:
			var msg = "Room '%s' not found. Make sure the host has created the room." % clean_code
			room_joined.emit(false, msg)
			if callback.is_valid():
				callback.call(false, msg)
		else:
			var msg = "Error connecting to room (%d)." % code
			room_joined.emit(false, msg)
			if callback.is_valid():
				callback.call(false, msg)
	)
	var err = http.request(url, _get_nocache_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()
		var msg = "Error initiating HTTP connection (%d)." % err
		room_joined.emit(false, msg)
		if callback.is_valid():
			callback.call(false, msg)

func _confirm_guest_join(code: String, guest_name: String, guest_team: Array, callback: Callable, expected_gen: int = -1) -> void:
	var g_email = GameData.profile_email if GameData else ""
	var update_data = {
		"status": "GUEST_JOINED",
		"guest_name": guest_name,
		"guest_email": g_email,
		"guest_team": guest_team,
		"guest_ready": false,
		"updated_unix": _now_unix(),
		"updated_at": Time.get_datetime_string_from_system()
	}
	var url = _build_patch_url(code, update_data)
	var payload = { "fields": _dict_to_firestore_fields(update_data) }
	var body = JSON.stringify(payload)
	var headers = _get_nocache_headers(true)
	
	var http = HTTPRequest.new()
	http.timeout = 8.0
	add_child(http)
	http.request_completed.connect(func(_res: int, resp_code: int, _h: PackedStringArray, _b: PackedByteArray):
		http.queue_free()
		if expected_gen != -1 and expected_gen != _session_gen:
			print("[OnlineManager] ⚠️ _confirm_guest_join ignored: obsolete session.")
			return
		if resp_code >= 200 and resp_code < 300:
			print("[OnlineManager] 🎮 Successfully joined room: ", code)
			start_polling()
			room_joined.emit(true, "Connected successfully")
			if callback.is_valid():
				callback.call(true, "Connected")
		else:
			var msg = "Error updating room as guest (%d)." % resp_code
			room_joined.emit(false, msg)
			if callback.is_valid():
				callback.call(false, msg)
	)
	var err = http.request(url, headers, HTTPClient.METHOD_PATCH, body)
	if err != OK:
		http.queue_free()
		var msg = "Error sending confirmation (%d)." % err
		room_joined.emit(false, msg)
		if callback.is_valid():
			callback.call(false, msg)

# Marca el estado de preparación (Ready / Listo) del invitado en Firestore
func set_guest_ready(ready: bool, callback: Callable = Callable()) -> void:
	if is_host or room_code.is_empty():
		return
	is_guest_ready = ready
	var new_status = "READY" if ready else "GUEST_JOINED"
	var update_data = {
		"status": new_status,
		"guest_ready": ready,
		"updated_at": Time.get_datetime_string_from_system()
	}
	var url = _build_patch_url(room_code, update_data)
	var payload = { "fields": _dict_to_firestore_fields(update_data) }
	var body = JSON.stringify(payload)
	var headers = _get_nocache_headers(true)
	
	var http = HTTPRequest.new()
	http.timeout = 8.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, _b: PackedByteArray):
		http.queue_free()
		var success = (code >= 200 and code < 300)
		if success:
			print("[OnlineManager] 🟢 Estado Listo del invitado actualizado: ", ready)
			call_deferred("_on_poll_tick")
		if callback.is_valid():
			callback.call(success)
	)
	var err = http.request(url, headers, HTTPClient.METHOD_PATCH, body)
	if err != OK:
		http.queue_free()
		if callback.is_valid():
			callback.call(false)

# El Anfitrión inicia la partida cuando el rival está listo
func start_online_match(callback: Callable = Callable()) -> void:
	if not is_host or room_code.is_empty():
		return
	is_starting_match = true
	var launch_gen = max(1, current_match_gen)
	var update_data = {
		"status": "IN_BATTLE",
		"match_gen": launch_gen,
		"updated_unix": _now_unix(),
		"updated_at": Time.get_datetime_string_from_system(true)
	}
	var url = _build_patch_url(room_code, update_data)
	var payload = { "fields": _dict_to_firestore_fields(update_data) }
	var body = JSON.stringify(payload)
	var headers = _get_nocache_headers(true)
	
	var http = HTTPRequest.new()
	http.timeout = 8.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, _b: PackedByteArray):
		http.queue_free()
		var success = (code >= 200 and code < 300)
		if success:
			last_launched_match_gen = launch_gen
			print("[OnlineManager] 🚀 Combate iniciado por el Host! (match_gen=%d)" % launch_gen)
			match_ready_to_start.emit()
		else:
			is_starting_match = false
		if callback.is_valid():
			callback.call(success)
	)
	var err = http.request(url, headers, HTTPClient.METHOD_PATCH, body)
	if err != OK:
		http.queue_free()
		is_starting_match = false
		if callback.is_valid():
			callback.call(false)

# Actualiza el equipo del jugador en Firestore (Host o Guest) mientras está en el lobby
func update_my_team(new_team: Array, callback: Callable = Callable()) -> void:
	if room_code.is_empty():
		return
	var field_key = "host_team" if is_host else "guest_team"
	var update_data = {
		field_key: new_team,
		"updated_at": Time.get_datetime_string_from_system()
	}
	if not is_host and is_guest_ready:
		is_guest_ready = false
		update_data["guest_ready"] = false
		update_data["status"] = "GUEST_JOINED"
		
	var url = _build_patch_url(room_code, update_data)
	var payload = { "fields": _dict_to_firestore_fields(update_data) }
	var body = JSON.stringify(payload)
	var headers = _get_nocache_headers(true)
	
	var http = HTTPRequest.new()
	http.timeout = 8.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, _b: PackedByteArray):
		http.queue_free()
		var success = (code >= 200 and code < 300)
		if success:
			print("[OnlineManager] 🎒 Equipo actualizado en la sala: ", new_team)
		if callback.is_valid():
			callback.call(success)
	)
	var err = http.request(url, headers, HTTPClient.METHOD_PATCH, body)
	if err != OK:
		http.queue_free()
		if callback.is_valid():
			callback.call(false)

# --- POLLING Y SINCRONIZACIÓN ---
var poll_request_start_msec: int = 0

func start_polling(interval: float = 1.0) -> void:
	poll_timer.wait_time = interval
	is_polling = true
	poll_timer.start()

func stop_polling() -> void:
	is_polling = false
	if poll_timer:
		poll_timer.stop()
	if current_http_req != null and is_instance_valid(current_http_req):
		current_http_req.cancel_request()
		current_http_req.queue_free()
		current_http_req = null

func _on_poll_tick() -> void:
	if not is_online_match or room_code.is_empty():
		stop_polling()
		return
	if current_http_req != null and is_instance_valid(current_http_req):
		# Watchdog: si la petición lleva más de 4.0 segundos sin responder, liberarla
		if (Time.get_ticks_msec() - poll_request_start_msec) > 4000:
			print("[OnlineManager] ⚠️ Watchdog: polling request timed out, resetting...")
			current_http_req.cancel_request()
			current_http_req.queue_free()
			current_http_req = null
		else:
			print("[OnlineManager] ⏳ Poll in progress, skipping tick...")
			return # Petición en curso
		
	var poll_gen = _session_gen
	var poll_code = room_code
	var url = "%s/%s?key=%s" % [BASE_ROOMS_URL, poll_code, CloudSync.API_KEY]
	poll_request_start_msec = Time.get_ticks_msec()
	var req_node = HTTPRequest.new()
	req_node.timeout = 3.5
	add_child(req_node)
	current_http_req = req_node
	
	req_node.request_completed.connect(func(res: int, code: int, _h: PackedStringArray, b: PackedByteArray):
		if current_http_req == req_node:
			current_http_req = null
		if is_instance_valid(req_node):
			req_node.queue_free()
		if poll_gen != _session_gen or not is_online_match or room_code != poll_code:
			print("[OnlineManager] ⚠️ Stale poll response discarded (session changed).")
			return
			
		print("[OnlineManager] 📡 Poll response code=%d, res=%d" % [code, res])
		if code == 200:
			var resp_text = b.get_string_from_utf8()
			var parsed = JSON.parse_string(resp_text)
			if typeof(parsed) == TYPE_DICTIONARY and parsed.has("fields"):
				_process_room_state(parsed["fields"])
		elif code == 404:
			print("[OnlineManager] ⚠️ La sala ya no existe.")
			stop_polling()
			opponent_left_or_surrendered.emit()
		else:
			print("[OnlineManager] ⚠️ Poll response error HTTP %d" % code)
	)
	var err = req_node.request(url, _get_nocache_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		print("[OnlineManager] ⚠️ Error iniciando poll request: ", err)
		if current_http_req == req_node:
			current_http_req = null
		if is_instance_valid(req_node):
			req_node.queue_free()
		current_http_req = null

func _process_room_state(fields: Dictionary) -> void:
	var dict = _firestore_fields_to_dict(fields)
	var status = str(dict.get("status", ""))

	# Sync room chat, privacy & moderation (Kick / Mute / Invites)
	var raw_chat_str = str(dict.get("chat_json", "[]"))
	var raw_muted_str = str(dict.get("muted_users_json", "[]"))
	var raw_kicked_str = str(dict.get("kicked_users_json", "[]"))
	var raw_inv_em_str = str(dict.get("invited_emails_json", "[]"))
	var raw_inv_al_str = str(dict.get("invited_aliases_json", "[]"))
	room_is_private = bool(dict.get("is_private", false))
	room_guest_email = str(dict.get("guest_email", ""))
	room_muted_users = _parse_string_array_json(raw_muted_str)
	room_kicked_users = _parse_string_array_json(raw_kicked_str)
	room_invited_emails = _parse_string_array_json(raw_inv_em_str)
	room_invited_aliases = _parse_string_array_json(raw_inv_al_str)

	if not is_host:
		var my_al = GameData.profile_name if GameData else ""
		var my_em = GameData.profile_email if GameData else ""
		if is_user_in_list(my_al, my_em, room_kicked_users):
			reset_session()
			kicked_from_room.emit("PVP", GameData.tr_text("You were kicked from the room by the host.", "Fuiste expulsado de la sala por el anfitrión."))
			return

	if raw_chat_str != _last_pvp_chat_hash:
		_last_pvp_chat_hash = raw_chat_str
		room_chat_messages = _parse_chat_json(raw_chat_str)
		room_chat_updated.emit("PVP", room_chat_messages)

	var mod_sig = "%s|%s|%s|%s|%s|%s" % [str(room_is_private), raw_muted_str, raw_kicked_str, raw_inv_em_str, raw_inv_al_str, str(dict.get("guest_name", ""))]
	if mod_sig != _last_pvp_mod_hash:
		_last_pvp_mod_hash = mod_sig
		room_moderation_updated.emit("PVP", get_room_moderation_state("PVP"))
	
	# Sincronizar nombre y equipo del rival si se actualizan en el lobby
	var raw_opp_team = dict.get("guest_team" if is_host else "host_team", null)
	var parsed_team: Array[int] = []
	if raw_opp_team is Array:
		for id in raw_opp_team:
			parsed_team.append(int(id))
	elif raw_opp_team is String:
		var p = JSON.parse_string(raw_opp_team)
		if p is Array:
			for id in p:
				parsed_team.append(int(id))

	if is_host:
		var g_name = str(dict.get("guest_name", ""))
		if not g_name.is_empty() and opponent_name != g_name:
			opponent_name = g_name
		if parsed_team != opponent_team_ids:
			opponent_team_ids = parsed_team
			print("[OnlineManager] 🎒 Rival guest team updated: ", opponent_team_ids)
			opponent_team_updated.emit(opponent_team_ids)
	else:
		var h_name = str(dict.get("host_name", ""))
		if not h_name.is_empty() and opponent_name != h_name:
			opponent_name = h_name
		if parsed_team != opponent_team_ids:
			opponent_team_ids = parsed_team
			print("[OnlineManager] 🎒 Rival host team updated: ", opponent_team_ids)
			opponent_team_updated.emit(opponent_team_ids)

	var room_match_gen = max(1, int(dict.get("match_gen", 1)))

	# Gestión de estados de sala (Lobby)
	if is_host:
		if status == "GUEST_JOINED":
			if not opponent_name.is_empty() and not is_guest_connected_emitted:
				is_guest_connected_emitted = true
				guest_connected.emit(opponent_name, opponent_team_ids)
			if is_guest_ready:
				is_guest_ready = false
				guest_ready_changed.emit(false)
		elif status == "READY":
			if not opponent_name.is_empty() and not is_guest_connected_emitted:
				is_guest_connected_emitted = true
				guest_connected.emit(opponent_name, opponent_team_ids)
			if not is_guest_ready:
				is_guest_ready = true
				guest_ready_changed.emit(true)
		elif status == "WAITING":
			if is_guest_connected_emitted:
				is_guest_connected_emitted = false
				is_guest_ready = false
				opponent_name = ""
				opponent_team_ids = []
				guest_disconnected_from_lobby.emit()
			if (Time.get_ticks_msec() - _last_host_heartbeat_msec) >= 25000:
				_last_host_heartbeat_msec = Time.get_ticks_msec()
				var hb_data = {
					"updated_unix": _now_unix(),
					"updated_at": Time.get_datetime_string_from_system(true)
				}
				var hb_url = _build_patch_url(room_code, hb_data)
				var hb_http = HTTPRequest.new()
				hb_http.timeout = 5.0
				add_child(hb_http)
				hb_http.request_completed.connect(func(_r, _c, _h, _b): hb_http.queue_free())
				var hb_err = hb_http.request(hb_url, _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({ "fields": _dict_to_firestore_fields(hb_data) }))
				if hb_err != OK:
					hb_http.queue_free()
		elif status == "IN_BATTLE":
			if not is_starting_match and room_match_gen > last_launched_match_gen:
				is_starting_match = true
				current_match_gen = room_match_gen
				last_launched_match_gen = room_match_gen
				print("[OnlineManager] 🚀 [HOST] Sala en IN_BATTLE (gen %d). Emitiendo match_ready_to_start..." % room_match_gen)
				match_ready_to_start.emit()
				return
	else:
		# Lado del Guest
		if status == "GUEST_JOINED" or status == "READY":
			if is_waiting_rematch_reset and room_match_gen > last_launched_match_gen:
				is_waiting_rematch_reset = false
				current_match_gen = room_match_gen
				last_processed_seq = 0
				current_turn_role = "HOST"
				is_starting_match = false
				is_guest_ready = (status == "READY")
				print("[OnlineManager] 🔄 [GUEST] Sala lista para revancha (gen %d)!" % room_match_gen)
				rematch_room_ready.emit()
		elif status == "WAITING":
			# Host reset room without us (or we were removed)
			if not is_starting_match:
				stop_polling()
				opponent_left_or_surrendered.emit()
				return
		elif status == "IN_BATTLE":
			if not is_starting_match and not is_waiting_rematch_reset and room_match_gen > last_launched_match_gen:
				is_starting_match = true
				current_match_gen = room_match_gen
				last_launched_match_gen = room_match_gen
				print("[OnlineManager] 🚀 [GUEST] Sala en IN_BATTLE detectada (gen %d)! Emitiendo match_ready_to_start..." % room_match_gen)
				match_ready_to_start.emit()
				return
		
	# Caso 3: Rival cerró la sala o se rindió
	if status == "CLOSED" or status == "FINISHED":
		opponent_left_or_surrendered.emit()
		return
		
	# Caso 4: Sincronización de acción de combate por turnos
	var max_seq = int(dict.get("action_seq", 0))
	if max_seq > last_processed_seq:
		for s in range(last_processed_seq + 1, max_seq + 1):
			var act_key = "action_" + str(s)
			var raw_action = ""
			if dict.has(act_key):
				raw_action = str(dict.get(act_key, "{}"))
			elif s == max_seq and dict.has("last_action_json"):
				raw_action = str(dict.get("last_action_json", "{}"))
				
			if not raw_action.is_empty() and raw_action != "{}":
				var action_data = JSON.parse_string(raw_action)
				if typeof(action_data) == TYPE_DICTIONARY:
					var action_by = str(action_data.get("by", ""))
					# Solo procesar acciones realizadas por el rival
					if action_by != my_role:
						current_turn_role = str(dict.get("current_turn", "HOST"))
						print("[OnlineManager] ⚡ Opponent action received (seq %d): %s" % [s, action_data.get("type", "")])
						opponent_action_received.emit(action_data)
			last_processed_seq = s

func _set_room_status(new_status: String) -> void:
	if room_code.is_empty():
		return
	var update_data = {
		"status": new_status,
		"updated_at": Time.get_datetime_string_from_system()
	}
	var url = _build_patch_url(room_code, update_data)
	var payload = { "fields": _dict_to_firestore_fields(update_data) }
	var body = JSON.stringify(payload)
	var headers = _get_nocache_headers(true)
	
	var http = HTTPRequest.new()
	http.timeout = 8.0
	add_child(http)
	http.request_completed.connect(func(_res: int, _code: int, _h: PackedStringArray, _b: PackedByteArray):
		http.queue_free()
	)
	http.request(url, headers, HTTPClient.METHOD_PATCH, body)

# Envía una acción de combate realizada por el jugador local al documento de la sala (con reintentos automáticos)
func send_battle_action(action_dict: Dictionary, callback: Callable = Callable()) -> void:
	if not is_online_match or room_code.is_empty():
		return
		
	last_processed_seq += 1
	action_dict["seq"] = last_processed_seq
	action_dict["by"] = my_role
	action_dict["timestamp"] = Time.get_unix_time_from_system()
	
	var next_turn = "GUEST" if my_role == "HOST" else "HOST"
	current_turn_role = next_turn
	
	var update_data = {
		"action_seq": last_processed_seq,
		"current_turn": next_turn,
		"last_action_json": JSON.stringify(action_dict),
		"action_" + str(last_processed_seq): JSON.stringify(action_dict),
		"updated_at": Time.get_datetime_string_from_system()
	}
	var url = _build_patch_url(room_code, update_data)
	var payload = { "fields": _dict_to_firestore_fields(update_data) }
	var body = JSON.stringify(payload)
	var headers = _get_nocache_headers(true)
	
	_dispatch_battle_action_http(url, headers, body, last_processed_seq, 0, callback)

func _dispatch_battle_action_http(url: String, headers: PackedStringArray, body: String, seq: int, attempt: int, callback: Callable) -> void:
	var http = HTTPRequest.new()
	http.timeout = 5.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, _b: PackedByteArray):
		http.queue_free()
		var success = (code >= 200 and code < 300)
		if success:
			print("[OnlineManager] 📤 Acción enviada a la sala (seq %d, intento %d)" % [seq, attempt + 1])
			if callback.is_valid():
				callback.call(true)
		else:
			print("[OnlineManager] ⚠️ Error enviando acción (seq %d, code %d, intento %d)" % [seq, code, attempt + 1])
			if attempt < 3 and is_online_match:
				var retry_delay = 0.35 * (attempt + 1)
				var t = get_tree().create_timer(retry_delay)
				t.timeout.connect(func():
					_dispatch_battle_action_http(url, headers, body, seq, attempt + 1, callback)
				)
			else:
				print("[OnlineManager] ❌ Falló definitivamente el envío de la acción seq %d tras reintentos." % seq)
				if callback.is_valid():
					callback.call(false)
	)
	var err = http.request(url, headers, HTTPClient.METHOD_PATCH, body)
	if err != OK:
		print("[OnlineManager] ⚠️ Error inmediato en request HTTP PATCH: ", err)
		http.queue_free()
		if attempt < 3 and is_online_match:
			var t = get_tree().create_timer(0.35)
			t.timeout.connect(func():
				_dispatch_battle_action_http(url, headers, body, seq, attempt + 1, callback)
			)
		elif callback.is_valid():
			callback.call(false)

# Cierra o elimina la sala al terminar
func leave_or_delete_room() -> void:
	stop_polling()
	if not room_code.is_empty():
		var code = room_code
		var was_host = is_host
		room_code = ""
		var url = "%s/%s?key=%s" % [BASE_ROOMS_URL, code, CloudSync.API_KEY]
		var http = HTTPRequest.new()
		add_child(http)
		http.request_completed.connect(func(_res: int, _code: int, _h: PackedStringArray, _b: PackedByteArray):
			http.queue_free()
		)
		if was_host:
			var err = http.request(url, _get_nocache_headers(), HTTPClient.METHOD_DELETE)
			if err != OK:
				http.queue_free()
		else:
			# Si es el invitado quien sale:
			# Si estaba en combate, marcar FINISHED para que el host reciba la victoria por forfeit
			# Si estaba en el lobby, volver a WAITING para permitir que se una otro invitado
			var guest_exit_status = "FINISHED" if is_starting_match else "WAITING"
			var update_data = {
				"status": guest_exit_status,
				"guest_name": "",
				"guest_team": [],
				"guest_ready": false,
				"updated_at": Time.get_datetime_string_from_system()
			}
			var patch_url = _build_patch_url(code, update_data)
			var payload = { "fields": _dict_to_firestore_fields(update_data) }
			var headers = _get_nocache_headers(true)
			var err = http.request(patch_url, headers, HTTPClient.METHOD_PATCH, JSON.stringify(payload))
			if err != OK:
				http.queue_free()
			
	reset_session()

# --- REVANCHA / REGRESO A SALA DE EDICIÓN DE EQUIPO ---
func reset_room_for_rematch(host_name: String, host_team: Array, callback: Callable = Callable()) -> void:
	if not is_host or room_code.is_empty():
		if callback.is_valid():
			callback.call(false)
		return
	_session_gen += 1
	var my_gen = _session_gen
	var target_code = room_code
	stop_polling()
	is_online_match = true
	is_starting_match = false
	is_guest_ready = false
	is_waiting_rematch_reset = false
	last_processed_seq = 0
	current_turn_role = "HOST"
	current_match_gen = max(current_match_gen, last_launched_match_gen) + 1
	var next_gen = current_match_gen

	# Consultar primero el documento actual para conservar cambios recientes del equipo invitado (o detectar si ya salió)
	var get_url = "%s/%s?key=%s" % [BASE_ROOMS_URL, target_code, CloudSync.API_KEY]
	var get_http = HTTPRequest.new()
	get_http.timeout = 8.0
	add_child(get_http)
	get_http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, b: PackedByteArray):
		get_http.queue_free()
		if my_gen != _session_gen or not is_host or room_code != target_code:
			return
		var g_name = opponent_name
		var g_team = opponent_team_ids.duplicate()
		var guest_present = not g_name.is_empty()
		if code == 200:
			var parsed = JSON.parse_string(b.get_string_from_utf8())
			if typeof(parsed) == TYPE_DICTIONARY and parsed.has("fields"):
				var dict = _firestore_fields_to_dict(parsed["fields"])
				var st = str(dict.get("status", ""))
				var doc_g_name = str(dict.get("guest_name", ""))
				if st == "WAITING" or doc_g_name.is_empty():
					guest_present = false
					g_name = ""
					g_team = []
					opponent_name = ""
					opponent_team_ids = []
					is_guest_connected_emitted = false
				else:
					guest_present = true
					g_name = doc_g_name
					opponent_name = doc_g_name
					var raw_gt = dict.get("guest_team", null)
					var parsed_gt: Array[int] = []
					if raw_gt is Array:
						for id in raw_gt: parsed_gt.append(int(id))
					elif raw_gt is String:
						var p_gt = JSON.parse_string(raw_gt)
						if p_gt is Array:
							for id in p_gt: parsed_gt.append(int(id))
					if not parsed_gt.is_empty():
						g_team = parsed_gt
						opponent_team_ids = parsed_gt
					is_guest_connected_emitted = true
		var now_u = _now_unix()
		_last_host_heartbeat_msec = Time.get_ticks_msec()
		var h_email = GameData.profile_email if GameData else ""
		var room_data = {
			"room_code": target_code,
			"status": "GUEST_JOINED" if guest_present else "WAITING",
			"match_gen": next_gen,
			"host_name": host_name,
			"host_email": h_email,
			"host_team": host_team,
			"target_friend_email": "",
			"target_friend_alias": "",
			"guest_name": g_name if guest_present else "",
			"guest_team": g_team if guest_present else [],
			"guest_ready": false,
			"current_turn": "HOST",
			"action_seq": 0,
			"last_action_json": "{}",
			"created_unix": now_u,
			"updated_unix": now_u,
			"updated_at": Time.get_datetime_string_from_system(true)
		}
		# Full PATCH sin updateMask para limpiar todos los campos action_1..N del combate anterior
		var patch_url = "%s/%s?key=%s" % [BASE_ROOMS_URL, target_code, CloudSync.API_KEY]
		var patch_http = HTTPRequest.new()
		patch_http.timeout = 8.0
		add_child(patch_http)
		patch_http.request_completed.connect(func(_r2: int, c2: int, _h2: PackedStringArray, _b2: PackedByteArray):
			patch_http.queue_free()
			if my_gen != _session_gen or not is_host or room_code != target_code:
				return
			var ok = (c2 >= 200 and c2 < 300)
			if ok:
				print("[OnlineManager] 🔄 Sala %s reiniciada para revancha (match_gen=%d, guest=%s)" % [target_code, next_gen, g_name])
				start_polling(1.0)
				if not guest_present:
					guest_disconnected_from_lobby.emit()
				else:
					opponent_team_updated.emit(opponent_team_ids)
			if callback.is_valid():
				callback.call(ok)
		)
		var perr = patch_http.request(patch_url, _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({ "fields": _dict_to_firestore_fields(room_data) }))
		if perr != OK:
			patch_http.queue_free()
			if callback.is_valid():
				callback.call(false)
	)
	var gerr = get_http.request(get_url, _get_nocache_headers(), HTTPClient.METHOD_GET)
	if gerr != OK:
		get_http.queue_free()
		if callback.is_valid():
			callback.call(false)

func prepare_guest_for_rematch() -> void:
	if is_host or room_code.is_empty():
		return
	_session_gen += 1
	stop_polling()
	is_online_match = true
	is_starting_match = false
	is_guest_ready = false
	is_waiting_rematch_reset = true
	last_processed_seq = 0
	current_turn_role = "HOST"
	start_polling(1.0)
	call_deferred("_on_poll_tick")

func reset_session() -> void:
	_session_gen += 1
	stop_polling()
	is_online_match = false
	is_host = false
	room_code = ""
	my_role = ""
	opponent_name = ""
	opponent_team_ids = []
	room_is_private = false
	room_guest_email = ""
	room_chat_messages = []
	room_muted_users = []
	room_kicked_users = []
	room_invited_emails = []
	room_invited_aliases = []
	_last_pvp_chat_hash = ""
	_last_pvp_mod_hash = ""
	is_guest_ready = false
	is_starting_match = false
	is_guest_connected_emitted = false
	is_waiting_rematch_reset = false
	current_match_gen = 1
	last_launched_match_gen = 0
	last_processed_seq = 0
	current_turn_role = "HOST"

# ==============================================================================
# --- ONLINE TOURNEY (8-PLAYER BRACKET) FIRESTORE SYNC ENGINE ---
# ==============================================================================

func _get_tourney_doc_id(code: String) -> String:
	return "TRN_" + code.strip_edges().to_upper()

func _get_tourney_url(code: String) -> String:
	return "%s/%s?key=%s" % [BASE_ROOMS_URL, _get_tourney_doc_id(code), CloudSync.API_KEY]

func _build_tourney_patch_url(code: String, fields_dict: Dictionary) -> String:
	var mask_parts = PackedStringArray()
	for k in fields_dict.keys():
		mask_parts.append("updateMask.fieldPaths=%s" % str(k))
	var query_mask = "&".join(mask_parts)
	if query_mask.is_empty():
		return _get_tourney_url(code)
	return "%s/%s?key=%s&%s" % [BASE_ROOMS_URL, _get_tourney_doc_id(code), CloudSync.API_KEY, query_mask]

func start_tourney_polling() -> void:
	if tourney_poll_timer and is_in_tourney and not tourney_code.is_empty():
		tourney_poll_timer.start()

func stop_tourney_polling() -> void:
	if tourney_poll_timer:
		tourney_poll_timer.stop()
	if _tourney_poll_http and is_instance_valid(_tourney_poll_http):
		_tourney_poll_http.cancel_request()
		_tourney_poll_http.queue_free()
		_tourney_poll_http = null

func reset_tourney_session() -> void:
	stop_tourney_polling()
	is_in_tourney = false
	tourney_code = ""
	tourney_is_owner = false
	tourney_my_uid = ""
	tourney_state.clear()
	_tourney_launched_match_idx = -1
	tourney_local_eliminated = false
	tourney_local_placement = 0
	_tourney_local_results.clear()
	_last_tourney_chat_hash = ""
	_last_tourney_mod_hash = ""

func _parse_tourney_doc(fields: Dictionary) -> Dictionary:
	var d = _firestore_fields_to_dict(fields)
	var players: Array = []
	var matches: Array = []
	var raw_p = JSON.parse_string(str(d.get("players_json", "[]")))
	if typeof(raw_p) == TYPE_ARRAY:
		players = raw_p
	var raw_m = JSON.parse_string(str(d.get("matches_json", "[]")))
	if typeof(raw_m) == TYPE_ARRAY:
		matches = raw_m
	var t_code = str(d.get("tourney_code", ""))
	var st = str(d.get("status", "TOURNEY_LOBBY"))

	# Merge atomic per-player evolved teams (immune to concurrent PATCH overwrites)
	for p in players:
		var p_uid = str(p.get("uid", ""))
		if p_uid.is_empty():
			continue
		var tk = "pteam_" + CloudSync.sanitize_account_key(p_uid)
		if d.has(tk):
			var pt = JSON.parse_string(str(d[tk]))
			if typeof(pt) == TYPE_ARRAY and not pt.is_empty():
				p["team"] = pt

	# Merge atomic per-match ready flags & results (immune to simultaneous match finish overwrites!)
	for m_i in range(matches.size()):
		var m: Dictionary = matches[m_i]
		var rk1 = "mready_%d_p1" % m_i
		var rk2 = "mready_%d_p2" % m_i
		if d.has(rk1):
			m["p1_ready"] = bool(d[rk1])
		if d.has(rk2):
			m["p2_ready"] = bool(d[rk2])
		var res_k = "mres_%d" % m_i
		if d.has(res_k):
			var parsed_res = JSON.parse_string(str(d[res_k]))
			if typeof(parsed_res) == TYPE_DICTIONARY and not str(parsed_res.get("winner_uid", "")).is_empty():
				m["winner_uid"] = str(parsed_res.get("winner_uid", ""))
				m["loser_uid"] = str(parsed_res.get("loser_uid", ""))
				m["status"] = "DONE"
				m["p1_ready"] = true
				m["p2_ready"] = true
		# Merge locally confirmed result if Firestore PATCH is still propagating
		if not t_code.is_empty() and t_code == tourney_code and _tourney_local_results.has(m_i) and str(m.get("status", "")) != "DONE":
			var loc_r: Dictionary = _tourney_local_results[m_i]
			m["winner_uid"] = str(loc_r.get("winner_uid", ""))
			m["loser_uid"] = str(loc_r.get("loser_uid", ""))
			m["status"] = "DONE"
			m["p1_ready"] = true
			m["p2_ready"] = true

	if st == "TOURNEY_ACTIVE" and matches.size() >= 7:
		_advance_tourney_bracket(t_code, players, matches)
		for m in matches:
			if str(m.get("status", "")) == "WAITING_READY" and bool(m.get("p1_ready", false)) and bool(m.get("p2_ready", false)):
				m["status"] = "IN_BATTLE"
		var final_idx = 6 if matches.size() == 7 else 7
		if str(matches[final_idx].get("status", "")) == "DONE":
			st = "TOURNEY_FINISHED"

	if not t_code.is_empty() and t_code == tourney_code and not tourney_my_uid.is_empty():
		var me_p = _find_tourney_player(players, tourney_my_uid)
		if not me_p.is_empty():
			if bool(me_p.get("eliminated", false)):
				tourney_local_eliminated = true
			var me_pl = int(me_p.get("placement", 0))
			if me_pl > 0:
				tourney_local_placement = me_pl
			elif tourney_local_eliminated:
				me_p["eliminated"] = true
				if tourney_local_placement > 0:
					me_p["placement"] = tourney_local_placement

	return {
		"tourney_code": t_code,
		"status": st,
		"owner_uid": str(d.get("owner_uid", "")),
		"owner_name": str(d.get("owner_name", "Host")),
		"host_email": str(d.get("host_email", "")),
		"is_private": bool(d.get("is_private", false)),
		"target_friend_email": str(d.get("target_friend_email", "")),
		"target_friend_alias": str(d.get("target_friend_alias", "")),
		"invited_emails": _parse_string_array_json(d.get("invited_emails_json", "[]")),
		"invited_aliases": _parse_string_array_json(d.get("invited_aliases_json", "[]")),
		"chat": _parse_chat_json(d.get("chat_json", "[]")),
		"chat_json": str(d.get("chat_json", "[]")),
		"muted_users": _parse_string_array_json(d.get("muted_users_json", "[]")),
		"muted_users_json": str(d.get("muted_users_json", "[]")),
		"kicked_users": _parse_string_array_json(d.get("kicked_users_json", "[]")),
		"kicked_users_json": str(d.get("kicked_users_json", "[]")),
		"players": players,
		"matches": matches,
		"created_unix": int(d.get("created_unix", 0)),
		"updated_unix": int(d.get("updated_unix", 0))
	}

func create_tourney(owner_name: String, team_ids: Array, callback: Callable = Callable(), is_private: bool = false) -> void:
	reset_tourney_session()
	var code = generate_room_code()
	var uid = GameData.get_online_tourney_player_uid()
	var h_email = GameData.profile_email if GameData else ""
	var now_u = _now_unix()
	var clean_team: Array = []
	for tid in team_ids:
		clean_team.append(int(tid))

	var players: Array = [{
		"uid": uid,
		"name": owner_name,
		"email": h_email,
		"is_bot": false,
		"ready": true,
		"team": clean_team,
		"eliminated": false,
		"placement": 0
	}]

	var doc_data = {
		"room_type": "TOURNEY",
		"tourney_code": code,
		"status": "TOURNEY_LOBBY",
		"is_private": is_private,
		"owner_uid": uid,
		"owner_name": owner_name,
		"host_name": owner_name,
		"host_email": h_email,
		"target_friend_email": "",
		"target_friend_alias": "",
		"invited_emails_json": "[]",
		"invited_aliases_json": "[]",
		"chat_json": "[]",
		"muted_users_json": "[]",
		"kicked_users_json": "[]",
		"players_json": JSON.stringify(players),
		"matches_json": "[]",
		"created_unix": now_u,
		"updated_unix": now_u,
		"updated_at": Time.get_datetime_string_from_system(true)
	}

	var http = HTTPRequest.new()
	http.timeout = 8.0
	add_child(http)
	http.request_completed.connect(func(_res: int, resp_code: int, _h: PackedStringArray, _b: PackedByteArray):
		http.queue_free()
		if resp_code >= 200 and resp_code < 300:
			is_in_tourney = true
			tourney_code = code
			tourney_is_owner = true
			tourney_my_uid = uid
			_tourney_launched_match_idx = -1
			_tourney_last_hb_msec = Time.get_ticks_msec()
			tourney_state = {
				"tourney_code": code,
				"status": "TOURNEY_LOBBY",
				"owner_uid": uid,
				"owner_name": owner_name,
				"host_email": h_email,
				"is_private": is_private,
				"invited_emails": [],
				"invited_aliases": [],
				"chat": [],
				"chat_json": "[]",
				"muted_users": [],
				"muted_users_json": "[]",
				"kicked_users": [],
				"kicked_users_json": "[]",
				"players": players,
				"matches": [],
				"created_unix": now_u,
				"updated_unix": now_u
			}
			GameData.online_tourney_code = code
			start_tourney_polling()
			tourney_state_updated.emit(tourney_state)
			if callback.is_valid():
				callback.call(true, code)
		else:
			var msg = "Error creating tourney (HTTP %d)." % resp_code
			tourney_error.emit(msg)
			if callback.is_valid():
				callback.call(false, msg)
	)
	var err = http.request(_get_tourney_url(code), _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({ "fields": _dict_to_firestore_fields(doc_data) }))
	if err != OK:
		http.queue_free()
		if callback.is_valid():
			callback.call(false, "Network error %d" % err)

func join_tourney(raw_code: String, player_name: String, team_ids: Array, callback: Callable = Callable()) -> void:
	reset_tourney_session()
	var clean_code = raw_code.strip_edges().to_upper()
	var regex = RegEx.new()
	if regex.compile("[^A-Z0-9]") == OK:
		clean_code = regex.sub(clean_code, "", true)
	if clean_code.length() != 4:
		var err_msg = GameData.tr_text("Invalid tourney code (4 chars required).", "Código inválido (debe tener 4 caracteres).")
		if callback.is_valid():
			callback.call(false, err_msg)
		return

	var uid = GameData.get_online_tourney_player_uid()
	var clean_team: Array = []
	for tid in team_ids:
		clean_team.append(int(tid))

	var http = HTTPRequest.new()
	http.timeout = 8.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, b: PackedByteArray):
		http.queue_free()
		if code != 200:
			var msg = GameData.tr_text("Tourney '%s' not found.", "No se encontró el torneo '%s'.") % clean_code if code == 404 else "HTTP %d" % code
			if callback.is_valid():
				callback.call(false, msg)
			return
		var parsed = JSON.parse_string(b.get_string_from_utf8())
		if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("fields"):
			if callback.is_valid():
				callback.call(false, "Invalid tourney data.")
			return
		var state = _parse_tourney_doc(parsed["fields"])
		var st = str(state.get("status", ""))
		var players: Array = state.get("players", [])
		var existing_idx = -1
		for i in range(players.size()):
			if str(players[i].get("uid", "")) == uid:
				existing_idx = i
				break

		if st != "TOURNEY_LOBBY":
			if existing_idx != -1 and st in ["TOURNEY_ACTIVE", "TOURNEY_FINISHED"]:
				# Rejoin ongoing/finished tournament (preserving eliminated/placement lock)
				is_in_tourney = true
				tourney_code = clean_code
				tourney_is_owner = (str(state.get("owner_uid", "")) == uid)
				tourney_my_uid = uid
				tourney_local_eliminated = bool(players[existing_idx].get("eliminated", false))
				tourney_local_placement = int(players[existing_idx].get("placement", 0))
				tourney_state = state
				GameData.online_tourney_code = clean_code
				start_tourney_polling()
				tourney_state_updated.emit(tourney_state)
				if callback.is_valid():
					callback.call(true, "Reconnected")
				return
			var msg = GameData.tr_text("This tournament already started or ended.", "Este torneo ya comenzó o finalizó.")
			if callback.is_valid():
				callback.call(false, msg)
			return

		if existing_idx == -1:
			var my_em = GameData.profile_email if GameData else ""
			var t_check = can_user_join_room(
				bool(state.get("is_private", false)),
				str(state.get("host_email", "")),
				str(state.get("owner_name", "")),
				state.get("invited_emails", []),
				state.get("invited_aliases", []),
				str(state.get("target_friend_email", "")),
				str(state.get("target_friend_alias", "")),
				state.get("kicked_users", []),
				player_name,
				my_em
			)
			if not bool(t_check.get("allowed", true)):
				var deny_msg = GameData.tr_text(str(t_check.get("reason_en", "")), str(t_check.get("reason_es", "")))
				if callback.is_valid():
					callback.call(false, deny_msg)
				return
			if players.size() >= GameData.ONLINE_TOURNEY_MAX_PLAYERS:
				var msg = GameData.tr_text("Tournament is full (8/8 players).", "El torneo está lleno (8/8 jugadores).")
				if callback.is_valid():
					callback.call(false, msg)
				return
			players.append({
				"uid": uid,
				"name": player_name,
				"email": my_em,
				"is_bot": false,
				"ready": true,
				"team": clean_team,
				"eliminated": false,
				"placement": 0
			})
		else:
			players[existing_idx]["name"] = player_name
			players[existing_idx]["email"] = GameData.profile_email if GameData else ""
			players[existing_idx]["team"] = clean_team
			players[existing_idx]["ready"] = true

		var upd = {
			"players_json": JSON.stringify(players),
			"updated_unix": _now_unix(),
			"updated_at": Time.get_datetime_string_from_system(true)
		}
		var patch_http = HTTPRequest.new()
		patch_http.timeout = 8.0
		add_child(patch_http)
		patch_http.request_completed.connect(func(_r2: int, c2: int, _h2: PackedStringArray, _b2: PackedByteArray):
			patch_http.queue_free()
			if c2 >= 200 and c2 < 300:
				is_in_tourney = true
				tourney_code = clean_code
				tourney_is_owner = (str(state.get("owner_uid", "")) == uid)
				tourney_my_uid = uid
				_tourney_launched_match_idx = -1
				state["players"] = players
				tourney_state = state
				GameData.online_tourney_code = clean_code
				start_tourney_polling()
				tourney_state_updated.emit(tourney_state)
				if callback.is_valid():
					callback.call(true, clean_code)
			else:
				if callback.is_valid():
					callback.call(false, "Join failed (HTTP %d)." % c2)
		)
		var perr = patch_http.request(_build_tourney_patch_url(clean_code, upd), _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({ "fields": _dict_to_firestore_fields(upd) }))
		if perr != OK:
			patch_http.queue_free()
			if callback.is_valid():
				callback.call(false, "Network error %d" % perr)
	)
	var err = http.request(_get_tourney_url(clean_code), _get_nocache_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()
		if callback.is_valid():
			callback.call(false, "Network error %d" % err)

func fetch_open_tourneys(callback: Callable) -> void:
	var list_url = "%s?key=%s&pageSize=100" % [BASE_ROOMS_URL, CloudSync.API_KEY]
	var http = HTTPRequest.new()
	http.timeout = 8.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, b: PackedByteArray):
		http.queue_free()
		var out: Array = []
		if code >= 200 and code < 300:
			var parsed = JSON.parse_string(b.get_string_from_utf8())
			var now_u = _now_unix()
			if typeof(parsed) == TYPE_DICTIONARY and parsed.has("documents"):
				for doc in parsed.get("documents", []):
					if typeof(doc) != TYPE_DICTIONARY or not doc.has("fields"):
						continue
					var f = doc["fields"]
					var st = str(f.get("status", {}).get("stringValue", ""))
					if st != "TOURNEY_LOBBY":
						continue
					var state = _parse_tourney_doc(f)
					var u_time = int(state.get("updated_unix", 0))
					if u_time <= 0 or (now_u - u_time) > 900:
						continue
					if state["tourney_code"].length() == 4:
						out.append(state)
			out.sort_custom(func(a, b2): return int(a.get("updated_unix", 0)) > int(b2.get("updated_unix", 0)))
		if callback.is_valid():
			callback.call(code >= 200 and code < 300, out)
	)
	var err = http.request(list_url, _get_nocache_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()
		if callback.is_valid():
			callback.call(false, [])

func set_tourney_lobby_ready(ready: bool, team_ids: Array, callback: Callable = Callable()) -> void:
	if not is_in_tourney or tourney_code.is_empty():
		return
	var code_snap = tourney_code
	var uid_snap = tourney_my_uid
	var clean_team: Array = []
	for tid in team_ids:
		clean_team.append(int(tid))

	var http = HTTPRequest.new()
	http.timeout = 8.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, b: PackedByteArray):
		http.queue_free()
		if code != 200:
			if callback.is_valid(): callback.call(false)
			return
		var parsed = JSON.parse_string(b.get_string_from_utf8())
		if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("fields"):
			if callback.is_valid(): callback.call(false)
			return
		var state = _parse_tourney_doc(parsed["fields"])
		var players: Array = state.get("players", [])
		for p in players:
			if str(p.get("uid", "")) == uid_snap:
				p["ready"] = ready
				if not clean_team.is_empty():
					p["team"] = clean_team
				break
		var upd = {
			"players_json": JSON.stringify(players),
			"updated_unix": _now_unix(),
			"updated_at": Time.get_datetime_string_from_system(true)
		}
		var p_http = HTTPRequest.new()
		p_http.timeout = 8.0
		add_child(p_http)
		p_http.request_completed.connect(func(_r2: int, c2: int, _h2: PackedStringArray, _b2: PackedByteArray):
			p_http.queue_free()
			var ok = (c2 >= 200 and c2 < 300)
			if ok:
				state["players"] = players
				tourney_state = state
				tourney_state_updated.emit(tourney_state)
			if callback.is_valid(): callback.call(ok)
		)
		var perr = p_http.request(_build_tourney_patch_url(code_snap, upd), _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({ "fields": _dict_to_firestore_fields(upd) }))
		if perr != OK:
			p_http.queue_free()
			if callback.is_valid(): callback.call(false)
	)
	var err = http.request(_get_tourney_url(code_snap), _get_nocache_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()
		if callback.is_valid(): callback.call(false)

func _find_tourney_player(players: Array, uid: String) -> Dictionary:
	for p in players:
		if str(p.get("uid", "")) == uid:
			return p
	return {}

func _simulate_bot_vs_bot_winner(code: String, m_idx: int, p1: Dictionary, p2: Dictionary) -> String:
	var h = abs(hash("%s|%d|%s|%s" % [code, m_idx, str(p1.get("uid", "")), str(p2.get("uid", ""))]))
	return str(p1.get("uid", "")) if (h % 2 == 0) else str(p2.get("uid", ""))

func _advance_tourney_bracket(code: String, players: Array, matches: Array) -> bool:
	var changed = false
	var loop_guard = 0
	var final_idx = 6 if matches.size() == 7 else 7
	while loop_guard < 12:
		loop_guard += 1
		var step_changed = false
		# 1. Propagate completed matches into next round slots (pure single-elimination: lose once = eliminated)
		if matches.size() >= 7:
			var wire_rules = [
				[0, "winner_uid", 4, "p1_uid"],
				[1, "winner_uid", 4, "p2_uid"],
				[2, "winner_uid", 5, "p1_uid"],
				[3, "winner_uid", 5, "p2_uid"],
				[4, "winner_uid", final_idx, "p1_uid"],
				[5, "winner_uid", final_idx, "p2_uid"]
			]
			for wr in wire_rules:
				var src_m = matches[wr[0]]
				var dst_m = matches[wr[2]]
				if str(src_m.get("status", "")) == "DONE":
					var uid_val = str(src_m.get(wr[1], ""))
					if not uid_val.is_empty() and str(dst_m.get(wr[3], "")) != uid_val:
						dst_m[wr[3]] = uid_val
						step_changed = true

			# Update placements & eliminated flags immediately for every completed match
			for qf_i in range(4):
				if str(matches[qf_i].get("status", "")) == "DONE":
					var l_uid = str(matches[qf_i].get("loser_uid", ""))
					for p in players:
						if str(p.get("uid", "")) == l_uid:
							if int(p.get("placement", 0)) == 0 or not bool(p.get("eliminated", false)):
								p["placement"] = 5
								p["eliminated"] = true
								step_changed = true
			for sf_i in [4, 5]:
				if str(matches[sf_i].get("status", "")) == "DONE":
					var sf_loser = str(matches[sf_i].get("loser_uid", ""))
					for p in players:
						if str(p.get("uid", "")) == sf_loser:
							if int(p.get("placement", 0)) != 3 or not bool(p.get("eliminated", false)):
								p["placement"] = 3
								p["eliminated"] = true
								step_changed = true
			if str(matches[final_idx].get("status", "")) == "DONE":
				var w1 = str(matches[final_idx].get("winner_uid", ""))
				var l2 = str(matches[final_idx].get("loser_uid", ""))
				for p in players:
					if str(p.get("uid", "")) == w1 and int(p.get("placement", 0)) != 1:
						p["placement"] = 1
						step_changed = true
					elif str(p.get("uid", "")) == l2 and (int(p.get("placement", 0)) != 2 or not bool(p.get("eliminated", false))):
						p["placement"] = 2
						p["eliminated"] = true
						step_changed = true

		# 2. Activate ready matches & auto-simulate Bot-vs-Bot matches
		for m in matches:
			var p1_u = str(m.get("p1_uid", ""))
			var p2_u = str(m.get("p2_uid", ""))
			var st = str(m.get("status", "PENDING"))
			if p1_u.is_empty() or p2_u.is_empty() or st == "DONE":
				continue
			var p1 = _find_tourney_player(players, p1_u)
			var p2 = _find_tourney_player(players, p2_u)
			var p1_bot = bool(p1.get("is_bot", false))
			var p2_bot = bool(p2.get("is_bot", false))
			if st == "PENDING":
				m["status"] = "WAITING_READY"
				if p1_bot:
					m["p1_ready"] = true
				if p2_bot:
					m["p2_ready"] = true
				step_changed = true
			if p1_bot and p2_bot and str(m.get("status", "")) != "DONE":
				var win_u = _simulate_bot_vs_bot_winner(code, int(m.get("idx", 0)), p1, p2)
				var lose_u = p2_u if win_u == p1_u else p1_u
				m["winner_uid"] = win_u
				m["loser_uid"] = lose_u
				m["status"] = "DONE"
				m["p1_ready"] = true
				m["p2_ready"] = true
				step_changed = true
		if step_changed:
			changed = true
		else:
			break
	return changed

func start_tourney_as_owner(callback: Callable = Callable()) -> void:
	if not is_in_tourney or not tourney_is_owner or tourney_code.is_empty():
		return
	var code_snap = tourney_code
	var http = HTTPRequest.new()
	http.timeout = 8.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, b: PackedByteArray):
		http.queue_free()
		if code != 200:
			if callback.is_valid(): callback.call(false, "HTTP %d" % code)
			return
		var parsed = JSON.parse_string(b.get_string_from_utf8())
		if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("fields"):
			if callback.is_valid(): callback.call(false, "Invalid data")
			return
		var state = _parse_tourney_doc(parsed["fields"])
		var players: Array = state.get("players", [])
		for p in players:
			if not bool(p.get("is_bot", false)) and not bool(p.get("ready", false)):
				var msg = GameData.tr_text("All players must be READY before starting!", "¡Todos los jugadores deben estar LISTOS para iniciar!")
				if callback.is_valid(): callback.call(false, msg)
				return

		# Fill empty slots up to 8 with distinct predefined bot teams
		var bot_pool: Array = GameData.ONLINE_TOURNEY_BOT_TEAMS.duplicate(true)
		bot_pool.shuffle()
		var bot_idx = 0
		while players.size() < GameData.ONLINE_TOURNEY_MAX_PLAYERS and bot_idx < bot_pool.size():
			var b_def = bot_pool[bot_idx]
			bot_idx += 1
			var b_team: Array = []
			for tid in b_def["team"]:
				b_team.append(int(tid))
			players.append({
				"uid": "bot_%d_%s" % [bot_idx, code_snap],
				"name": str(b_def["name"]),
				"is_bot": true,
				"ready": true,
				"team": b_team,
				"eliminated": false,
				"placement": 0
			})

		# Spread human players across bracket seats so humans don't all eliminate each other in R1 if bots exist
		var humans: Array = []
		var bots: Array = []
		for p in players:
			if bool(p.get("is_bot", false)):
				bots.append(p)
			else:
				humans.append(p)
		humans.shuffle()
		bots.shuffle()
		var seeded: Array = []
		seeded.resize(8)
		var seat_order = [0, 4, 2, 6, 1, 5, 3, 7]
		var s_ptr = 0
		for h_p in humans:
			seeded[seat_order[s_ptr]] = h_p
			s_ptr += 1
		for b_p in bots:
			seeded[seat_order[s_ptr]] = b_p
			s_ptr += 1
		players = seeded

		# Create 7 single-elimination bracket matches (4 QF, 2 SF, 1 Grand Final; SF losers tie for 3rd)
		var matches: Array = []
		var used_codes: Dictionary = {code_snap: true}
		for m_i in range(7):
			var bcode = generate_room_code()
			while used_codes.has(bcode):
				bcode = generate_room_code()
			used_codes[bcode] = true
			var r_num = 1 if m_i < 4 else (2 if m_i < 6 else 3)
			var p1_u = str(players[m_i * 2].get("uid", "")) if m_i < 4 else ""
			var p2_u = str(players[m_i * 2 + 1].get("uid", "")) if m_i < 4 else ""
			matches.append({
				"idx": m_i,
				"round": r_num,
				"p1_uid": p1_u,
				"p2_uid": p2_u,
				"p1_ready": false,
				"p2_ready": false,
				"status": "PENDING",
				"winner_uid": "",
				"loser_uid": "",
				"battle_room_code": bcode
			})

		_advance_tourney_bracket(code_snap, players, matches)

		var upd = {
			"status": "TOURNEY_ACTIVE",
			"players_json": JSON.stringify(players),
			"matches_json": JSON.stringify(matches),
			"updated_unix": _now_unix(),
			"updated_at": Time.get_datetime_string_from_system(true)
		}
		var p_http = HTTPRequest.new()
		p_http.timeout = 8.0
		add_child(p_http)
		p_http.request_completed.connect(func(_r2: int, c2: int, _h2: PackedStringArray, _b2: PackedByteArray):
			p_http.queue_free()
			if c2 >= 200 and c2 < 300:
				state["status"] = "TOURNEY_ACTIVE"
				state["players"] = players
				state["matches"] = matches
				tourney_state = state
				tourney_state_updated.emit(tourney_state)
				if callback.is_valid(): callback.call(true, "Started")
			else:
				if callback.is_valid(): callback.call(false, "HTTP %d" % c2)
		)
		var perr = p_http.request(_build_tourney_patch_url(code_snap, upd), _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({ "fields": _dict_to_firestore_fields(upd) }))
		if perr != OK:
			p_http.queue_free()
			if callback.is_valid(): callback.call(false, "Network error %d" % perr)
	)
	var err = http.request(_get_tourney_url(code_snap), _get_nocache_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()
		if callback.is_valid(): callback.call(false, "Network error %d" % err)

func is_me_eliminated_or_finished(state: Dictionary = {}) -> bool:
	if tourney_local_eliminated or tourney_local_placement > 0:
		return true
	var st = state if not state.is_empty() else tourney_state
	var players: Array = st.get("players", [])
	var my_p = _find_tourney_player(players, tourney_my_uid)
	if not my_p.is_empty():
		if bool(my_p.get("eliminated", false)) or int(my_p.get("placement", 0)) > 0:
			return true
	# Also verify directly against completed matches in case placement wasn't written yet
	for m in st.get("matches", []):
		if str(m.get("status", "")) == "DONE" and str(m.get("loser_uid", "")) == tourney_my_uid:
			return true
	return false

func get_my_active_tourney_match(state: Dictionary = {}) -> Dictionary:
	var st = state if not state.is_empty() else tourney_state
	if is_me_eliminated_or_finished(st):
		return {}
	var matches: Array = st.get("matches", [])
	for m in matches:
		var m_idx = int(m.get("idx", -1))
		if str(m.get("status", "")) == "DONE" or _tourney_local_results.has(m_idx):
			continue
		if str(m.get("p1_uid", "")) == tourney_my_uid or str(m.get("p2_uid", "")) == tourney_my_uid:
			return m
	return {}

func set_tourney_match_ready(match_idx: int, ready: bool, current_team_ids: Array, callback: Callable = Callable()) -> void:
	if not is_in_tourney or tourney_code.is_empty():
		return
	if is_me_eliminated_or_finished() or _tourney_local_results.has(match_idx):
		print("[OnlineManager] ⛔ Ignored set_tourney_match_ready: player already eliminated/finished.")
		if callback.is_valid(): callback.call(false)
		return
	var code_snap = tourney_code
	var uid_snap = tourney_my_uid
	var clean_team: Array = []
	for tid in current_team_ids:
		clean_team.append(int(tid))

	var http = HTTPRequest.new()
	http.timeout = 8.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, b: PackedByteArray):
		http.queue_free()
		if code != 200:
			if callback.is_valid(): callback.call(false)
			return
		var parsed = JSON.parse_string(b.get_string_from_utf8())
		if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("fields"):
			if callback.is_valid(): callback.call(false)
			return
		var state = _parse_tourney_doc(parsed["fields"])
		var players: Array = state.get("players", [])
		var matches: Array = state.get("matches", [])
		if match_idx < 0 or match_idx >= matches.size():
			if callback.is_valid(): callback.call(false)
			return

		for p in players:
			if str(p.get("uid", "")) == uid_snap and not clean_team.is_empty():
				p["team"] = clean_team
				break

		var m: Dictionary = matches[match_idx]
		var p1_u = str(m.get("p1_uid", ""))
		var p2_u = str(m.get("p2_uid", ""))
		var p1 = _find_tourney_player(players, p1_u)
		var p2 = _find_tourney_player(players, p2_u)

		if p1_u == uid_snap:
			m["p1_ready"] = ready
			if bool(p2.get("is_bot", false)):
				m["p2_ready"] = true
		elif p2_u == uid_snap:
			m["p2_ready"] = ready
			if bool(p1.get("is_bot", false)):
				m["p1_ready"] = true

		if bool(m.get("p1_ready", false)) and bool(m.get("p2_ready", false)) and str(m.get("status", "")) == "WAITING_READY":
			m["status"] = "IN_BATTLE"

		var upd: Dictionary = {
			"updated_unix": _now_unix(),
			"updated_at": Time.get_datetime_string_from_system(true)
		}
		if not clean_team.is_empty():
			upd["pteam_" + CloudSync.sanitize_account_key(uid_snap)] = JSON.stringify(clean_team)
		if p1_u == uid_snap:
			upd["mready_%d_p1" % match_idx] = ready
			if bool(p2.get("is_bot", false)):
				upd["mready_%d_p2" % match_idx] = true
		elif p2_u == uid_snap:
			upd["mready_%d_p2" % match_idx] = ready
			if bool(p1.get("is_bot", false)):
				upd["mready_%d_p1" % match_idx] = true
		var p_http = HTTPRequest.new()
		p_http.timeout = 8.0
		add_child(p_http)
		p_http.request_completed.connect(func(_r2: int, c2: int, _h2: PackedStringArray, _b2: PackedByteArray):
			p_http.queue_free()
			var ok = (c2 >= 200 and c2 < 300)
			if ok:
				state["players"] = players
				state["matches"] = matches
				tourney_state = state
				if not tourney_is_owner:
					var my_al_t = GameData.profile_name if GameData else ""
					var my_em_t = GameData.profile_email if GameData else ""
					if is_user_in_list(my_al_t, my_em_t, state.get("kicked_users", [])):
						reset_tourney_session()
						kicked_from_room.emit("TOURNEY", GameData.tr_text("You were kicked from the tournament by the host.", "Fuiste expulsado del torneo por el anfitrión."))
						return
				var t_chat_raw = str(state.get("chat_json", "[]"))
				if t_chat_raw != _last_tourney_chat_hash:
					_last_tourney_chat_hash = t_chat_raw
					room_chat_updated.emit("TOURNEY", state.get("chat", []))
				var t_mod_sig = "%s|%s|%s|%d" % [str(state.get("is_private", false)), str(state.get("muted_users_json", "[]")), str(state.get("kicked_users_json", "[]")), (state.get("players", []) as Array).size()]
				if t_mod_sig != _last_tourney_mod_hash:
					_last_tourney_mod_hash = t_mod_sig
					room_moderation_updated.emit("TOURNEY", get_room_moderation_state("TOURNEY"))
				tourney_state_updated.emit(tourney_state)
				_check_if_my_tourney_match_should_launch(state)
			if callback.is_valid(): callback.call(ok)
		)
		var perr = p_http.request(_build_tourney_patch_url(code_snap, upd), _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({ "fields": _dict_to_firestore_fields(upd) }))
		if perr != OK:
			p_http.queue_free()
			if callback.is_valid(): callback.call(false)
	)
	var err = http.request(_get_tourney_url(code_snap), _get_nocache_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()
		if callback.is_valid(): callback.call(false)

func report_tourney_match_result(match_idx: int, winner_uid: String, loser_uid: String, current_team_ids: Array, callback: Callable = Callable(), attempt: int = 0, forced_code: String = "") -> void:
	var code_snap = forced_code if not forced_code.is_empty() else (tourney_code if not tourney_code.is_empty() else GameData.online_tourney_code)
	if code_snap.is_empty():
		if callback.is_valid(): callback.call(false)
		return
	var uid_snap = tourney_my_uid if not tourney_my_uid.is_empty() else GameData.get_online_tourney_player_uid()
	var clean_team: Array = []
	for tid in current_team_ids:
		clean_team.append(int(tid))

	# 1. Aplicar resultado localmente de forma optimista e inmediata para impedir cualquier combate extra si perdimos
	if attempt == 0 and match_idx >= 0 and is_in_tourney and tourney_code == code_snap:
		_tourney_local_results[match_idx] = {"winner_uid": winner_uid, "loser_uid": loser_uid}
		if loser_uid == uid_snap:
			tourney_local_eliminated = true
			if match_idx < 4:
				tourney_local_placement = 5
			elif match_idx < 6:
				tourney_local_placement = 3
			else:
				tourney_local_placement = 2
		elif winner_uid == uid_snap and match_idx >= 6:
			tourney_local_placement = 1
		if not tourney_state.is_empty():
			var loc_players: Array = tourney_state.get("players", [])
			var loc_matches: Array = tourney_state.get("matches", [])
			if match_idx < loc_matches.size():
				var lm = loc_matches[match_idx]
				lm["status"] = "DONE"
				lm["winner_uid"] = winner_uid
				lm["loser_uid"] = loser_uid
				lm["p1_ready"] = true
				lm["p2_ready"] = true
			_advance_tourney_bracket(code_snap, loc_players, loc_matches)
			var loc_final_idx = 6 if loc_matches.size() == 7 else 7
			if loc_matches.size() > loc_final_idx and str(loc_matches[loc_final_idx].get("status", "")) == "DONE":
				tourney_state["status"] = "TOURNEY_FINISHED"
			tourney_state["players"] = loc_players
			tourney_state["matches"] = loc_matches
			tourney_state_updated.emit(tourney_state)

	var http = HTTPRequest.new()
	http.timeout = 8.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, b: PackedByteArray):
		http.queue_free()
		if code != 200:
			if attempt < 3:
				var rt = get_tree().create_timer(0.8 * (attempt + 1))
				rt.timeout.connect(func(): report_tourney_match_result(match_idx, winner_uid, loser_uid, clean_team, callback, attempt + 1, code_snap))
				return
			if callback.is_valid(): callback.call(false)
			return
		var parsed = JSON.parse_string(b.get_string_from_utf8())
		if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("fields"):
			if callback.is_valid(): callback.call(false)
			return
		var state = _parse_tourney_doc(parsed["fields"])
		var players: Array = state.get("players", [])
		var matches: Array = state.get("matches", [])

		for p in players:
			if str(p.get("uid", "")) == uid_snap and not clean_team.is_empty():
				p["team"] = clean_team
				break

		if match_idx >= 0 and match_idx < matches.size():
			var m = matches[match_idx]
			if str(m.get("status", "")) != "DONE":
				m["status"] = "DONE"
				m["winner_uid"] = winner_uid
				m["loser_uid"] = loser_uid
				m["p1_ready"] = true
				m["p2_ready"] = true

		_advance_tourney_bracket(code_snap, players, matches)

		var new_status = str(state.get("status", "TOURNEY_ACTIVE"))
		var final_idx = 6 if matches.size() == 7 else 7
		if matches.size() > final_idx and str(matches[final_idx].get("status", "")) == "DONE":
			new_status = "TOURNEY_FINISHED"

		var upd: Dictionary = {
			"status": new_status,
			"updated_unix": _now_unix(),
			"updated_at": Time.get_datetime_string_from_system(true)
		}
		if match_idx >= 0 and match_idx < matches.size():
			upd["mres_%d" % match_idx] = JSON.stringify({
				"winner_uid": winner_uid,
				"loser_uid": loser_uid
			})
		if not clean_team.is_empty():
			upd["pteam_" + CloudSync.sanitize_account_key(uid_snap)] = JSON.stringify(clean_team)
		var p_http = HTTPRequest.new()
		p_http.timeout = 8.0
		add_child(p_http)
		p_http.request_completed.connect(func(_r2: int, c2: int, _h2: PackedStringArray, _b2: PackedByteArray):
			p_http.queue_free()
			var ok = (c2 >= 200 and c2 < 300)
			if ok:
				if is_in_tourney and tourney_code == code_snap:
					state["status"] = new_status
					state["players"] = players
					state["matches"] = matches
					tourney_state = state
					tourney_state_updated.emit(tourney_state)
			elif attempt < 3:
				var rt2 = get_tree().create_timer(0.8 * (attempt + 1))
				rt2.timeout.connect(func(): report_tourney_match_result(match_idx, winner_uid, loser_uid, clean_team, callback, attempt + 1, code_snap))
				return
			if callback.is_valid(): callback.call(ok)
		)
		var perr = p_http.request(_build_tourney_patch_url(code_snap, upd), _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({ "fields": _dict_to_firestore_fields(upd) }))
		if perr != OK:
			p_http.queue_free()
			if attempt < 3:
				var rt3 = get_tree().create_timer(0.8 * (attempt + 1))
				rt3.timeout.connect(func(): report_tourney_match_result(match_idx, winner_uid, loser_uid, clean_team, callback, attempt + 1, code_snap))
				return
			if callback.is_valid(): callback.call(false)
	)
	var err = http.request(_get_tourney_url(code_snap), _get_nocache_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()
		if attempt < 3:
			var rt4 = get_tree().create_timer(0.8 * (attempt + 1))
			rt4.timeout.connect(func(): report_tourney_match_result(match_idx, winner_uid, loser_uid, clean_team, callback, attempt + 1, code_snap))
			return
		if callback.is_valid(): callback.call(false)

func _check_if_my_tourney_match_should_launch(state: Dictionary) -> void:
	if str(state.get("status", "")) != "TOURNEY_ACTIVE":
		return
	if is_me_eliminated_or_finished(state):
		return
	var my_m = get_my_active_tourney_match(state)
	if my_m.is_empty():
		return
	var m_idx = int(my_m.get("idx", -1))
	if m_idx < 0 or m_idx == _tourney_launched_match_idx or _tourney_local_results.has(m_idx):
		return
	if str(my_m.get("status", "")) == "IN_BATTLE" and bool(my_m.get("p1_ready", false)) and bool(my_m.get("p2_ready", false)):
		_tourney_launched_match_idx = m_idx
		stop_tourney_polling()
		tourney_match_launch_ready.emit(my_m)

func _on_tourney_poll_tick() -> void:
	if not is_in_tourney or tourney_code.is_empty():
		stop_tourney_polling()
		return
	if _tourney_poll_http != null and is_instance_valid(_tourney_poll_http):
		if (Time.get_ticks_msec() - _tourney_poll_start_msec) > 5000:
			_tourney_poll_http.cancel_request()
			_tourney_poll_http.queue_free()
			_tourney_poll_http = null
		else:
			return

	var code_snap = tourney_code
	_tourney_poll_start_msec = Time.get_ticks_msec()
	var req = HTTPRequest.new()
	req.timeout = 4.5
	add_child(req)
	_tourney_poll_http = req
	req.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, b: PackedByteArray):
		if _tourney_poll_http == req:
			_tourney_poll_http = null
		if is_instance_valid(req):
			req.queue_free()
		if not is_in_tourney or tourney_code != code_snap:
			return
		if code == 200:
			var parsed = JSON.parse_string(b.get_string_from_utf8())
			if typeof(parsed) == TYPE_DICTIONARY and parsed.has("fields"):
				var state = _parse_tourney_doc(parsed["fields"])
				# Heartbeat by owner in lobby so lobby stays fresh
				if tourney_is_owner and str(state.get("status", "")) == "TOURNEY_LOBBY" and (Time.get_ticks_msec() - _tourney_last_hb_msec) >= 25000:
					_tourney_last_hb_msec = Time.get_ticks_msec()
					var hb = {"updated_unix": _now_unix(), "updated_at": Time.get_datetime_string_from_system(true)}
					var hb_req = HTTPRequest.new()
					hb_req.timeout = 5.0
					add_child(hb_req)
					hb_req.request_completed.connect(func(_r, _c, _hh, _bb): hb_req.queue_free())
					if hb_req.request(_build_tourney_patch_url(code_snap, hb), _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({ "fields": _dict_to_firestore_fields(hb) })) != OK:
						hb_req.queue_free()
				tourney_state = state
				if not tourney_is_owner:
					var my_al_t = GameData.profile_name if GameData else ""
					var my_em_t = GameData.profile_email if GameData else ""
					if is_user_in_list(my_al_t, my_em_t, state.get("kicked_users", [])):
						reset_tourney_session()
						kicked_from_room.emit("TOURNEY", GameData.tr_text("You were kicked from the tournament by the host.", "Fuiste expulsado del torneo por el anfitrión."))
						return
				var t_chat_raw = str(state.get("chat_json", "[]"))
				if t_chat_raw != _last_tourney_chat_hash:
					_last_tourney_chat_hash = t_chat_raw
					room_chat_updated.emit("TOURNEY", state.get("chat", []))
				var t_mod_sig = "%s|%s|%s|%d" % [str(state.get("is_private", false)), str(state.get("muted_users_json", "[]")), str(state.get("kicked_users_json", "[]")), (state.get("players", []) as Array).size()]
				if t_mod_sig != _last_tourney_mod_hash:
					_last_tourney_mod_hash = t_mod_sig
					room_moderation_updated.emit("TOURNEY", get_room_moderation_state("TOURNEY"))
				tourney_state_updated.emit(tourney_state)
				_check_if_my_tourney_match_should_launch(state)
		elif code == 404:
			reset_tourney_session()
			tourney_error.emit(GameData.tr_text("Tournament room was closed by the host.", "La sala del torneo fue cerrada por el anfitrión."))
	)
	var err = req.request(_get_tourney_url(code_snap), _get_nocache_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		if _tourney_poll_http == req:
			_tourney_poll_http = null
		req.queue_free()

func leave_tourney() -> void:
	if not is_in_tourney or tourney_code.is_empty():
		reset_tourney_session()
		return
	var code_snap = tourney_code
	var was_owner = tourney_is_owner
	var uid_snap = tourney_my_uid
	var status_snap = str(tourney_state.get("status", ""))
	reset_tourney_session()

	if status_snap == "TOURNEY_LOBBY":
		if was_owner:
			var del_http = HTTPRequest.new()
			del_http.timeout = 5.0
			add_child(del_http)
			del_http.request_completed.connect(func(_r, _c, _h, _b): del_http.queue_free())
			if del_http.request(_get_tourney_url(code_snap), _get_nocache_headers(), HTTPClient.METHOD_DELETE) != OK:
				del_http.queue_free()
		else:
			var get_http = HTTPRequest.new()
			get_http.timeout = 5.0
			add_child(get_http)
			get_http.request_completed.connect(func(_r: int, c: int, _h: PackedStringArray, b: PackedByteArray):
				get_http.queue_free()
				if c != 200: return
				var parsed = JSON.parse_string(b.get_string_from_utf8())
				if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("fields"): return
				var st = _parse_tourney_doc(parsed["fields"])
				var players: Array = []
				for p in st.get("players", []):
					if str(p.get("uid", "")) != uid_snap:
						players.append(p)
				var upd = {"players_json": JSON.stringify(players), "updated_unix": _now_unix()}
				var p_http = HTTPRequest.new()
				p_http.timeout = 5.0
				add_child(p_http)
				p_http.request_completed.connect(func(_r2, _c2, _h2, _b2): p_http.queue_free())
				if p_http.request(_build_tourney_patch_url(code_snap, upd), _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({ "fields": _dict_to_firestore_fields(upd) })) != OK:
					p_http.queue_free()
			)
			if get_http.request(_get_tourney_url(code_snap), _get_nocache_headers(), HTTPClient.METHOD_GET) != OK:
				get_http.queue_free()

# ==============================================================================
# MODO ONLINE CO-OP 2v2 (CAMPAMENTO COMPARTIDO + COMBATE COOPERATIVO VS IA)
# Usa documentos "COOP-XXXX" dentro de la colección autorizada BASE_ROOMS_URL.
# ==============================================================================

var is_in_coop: bool = false
var coop_code: String = ""
var coop_is_host: bool = false
var coop_my_role: String = "" # "HOST" o "GUEST"
var coop_state: Dictionary = {}
var coop_last_launched_gen: int = 0
var coop_last_seq: int = 0
var _coop_poll_timer: Timer = null
var _coop_poll_http: HTTPRequest = null
var _coop_poll_start_msec: int = 0
var _coop_launching_guard: bool = false

func _get_coop_doc_id(code: String) -> String:
	var c = code.strip_edges().to_upper()
	if c.begins_with("COOP-"):
		return c
	return "COOP-" + c

func _get_coop_url(code: String) -> String:
	return "%s/%s?key=%s" % [BASE_ROOMS_URL, _get_coop_doc_id(code), CloudSync.API_KEY]

func _build_coop_patch_url(code: String, fields_dict: Dictionary) -> String:
	var doc_id = _get_coop_doc_id(code)
	var mask_parts: Array[String] = []
	for k in fields_dict.keys():
		mask_parts.append("updateMask.fieldPaths=" + str(k))
	return "%s/%s?%s&key=%s" % [BASE_ROOMS_URL, doc_id, "&".join(mask_parts), CloudSync.API_KEY]

func reset_coop_session() -> void:
	stop_coop_polling()
	is_in_coop = false
	coop_code = ""
	coop_is_host = false
	coop_my_role = ""
	coop_state.clear()
	coop_last_launched_gen = 0
	coop_last_seq = 0
	_coop_launching_guard = false
	_last_coop_chat_hash = ""
	_last_coop_mod_hash = ""
	_coop_last_hb_msec = 0

func start_coop_polling(interval: float = 1.0) -> void:
	if _coop_poll_timer == null:
		_coop_poll_timer = Timer.new()
		_coop_poll_timer.one_shot = false
		_coop_poll_timer.timeout.connect(_on_coop_poll_tick)
		add_child(_coop_poll_timer)
	_coop_poll_timer.wait_time = interval
	if _coop_poll_timer.is_stopped():
		_coop_poll_timer.start()

func stop_coop_polling() -> void:
	if _coop_poll_timer and not _coop_poll_timer.is_stopped():
		_coop_poll_timer.stop()
	if _coop_poll_http and is_instance_valid(_coop_poll_http):
		_coop_poll_http.queue_free()
		_coop_poll_http = null

func create_coop_room(adv_id: String, host_name: String, host_team_state: Array, callback: Callable = Callable(), is_private: bool = false) -> void:
	reset_coop_session()
	var short_code = generate_room_code()
	var doc_id = _get_coop_doc_id(short_code)
	var seed_val = GameData.coop_room_seed if GameData.coop_room_seed != 0 else randi_range(1000, 999999)
	GameData.coop_room_seed = seed_val
	var h_email = GameData.profile_email if GameData else ""
	_coop_last_hb_msec = Time.get_ticks_msec()

	var init_data := {
		"room_type": "COOP",
		"code": short_code,
		"adventure_id": adv_id,
		"status": "COOP_CAMP",
		"is_private": is_private,
		"match_num": 1,
		"match_gen": 0,
		"room_seed": seed_val,
		"boss_legendary_id": GameData.coop_boss_legendary_id,
		"duo_champion_key": GameData.coop_duo_champion_key,
		"ace_nature": GameData.coop_ace_nature,
		"difficulty": GameData.active_run_difficulty,
		"host_name": host_name,
		"host_email": h_email,
		"target_friend_email": "",
		"target_friend_alias": "",
		"invited_emails_json": "[]",
		"invited_aliases_json": "[]",
		"chat_json": "[]",
		"muted_users_json": "[]",
		"kicked_users_json": "[]",
		"shared_inventory_json": JSON.stringify(GameData.coop_inventory),
		"host_team_json": JSON.stringify(host_team_state),
		"host_ready": false,
		"guest_name": "",
		"guest_email": "",
		"guest_team_json": "[]",
		"guest_ready": false,
		"action_seq": 0,
		"created_unix": _now_unix(),
		"updated_unix": _now_unix()
	}
	var url = "%s?documentId=%s&key=%s" % [BASE_ROOMS_URL, doc_id, CloudSync.API_KEY]
	var payload = { "fields": _dict_to_firestore_fields(init_data) }
	var http = HTTPRequest.new()
	http.timeout = 8.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, body: PackedByteArray):
		http.queue_free()
		if code >= 200 and code < 300:
			is_in_coop = true
			coop_code = short_code
			coop_is_host = true
			coop_my_role = "HOST"
			coop_state = init_data.duplicate(true)
			coop_state["host_team"] = host_team_state.duplicate(true)
			coop_state["guest_team"] = []
			coop_state["chat"] = []
			coop_state["muted_users"] = []
			coop_state["kicked_users"] = []
			coop_state["invited_emails"] = []
			coop_state["invited_aliases"] = []
			start_coop_polling(1.0)
			coop_state_updated.emit(coop_state)
			if callback.is_valid():
				callback.call(true, short_code)
		else:
			var err_msg = "Failed to create Co-op room (HTTP %d)" % code
			coop_error.emit(err_msg)
			if callback.is_valid():
				callback.call(false, err_msg)
	)
	if http.request(url, _get_nocache_headers(true), HTTPClient.METHOD_POST, JSON.stringify(payload)) != OK:
		http.queue_free()
		if callback.is_valid():
			callback.call(false, "HTTP error")

func join_coop_room(target_code: String, guest_name: String, guest_team_state: Array, callback: Callable = Callable()) -> void:
	reset_coop_session()
	var clean_code = target_code.strip_edges().to_upper().replace("COOP-", "")
	if clean_code.length() < 3:
		if callback.is_valid():
			callback.call(false, GameData.tr_text("Invalid Co-op room code.", "Código de sala Co-op inválido."))
		return
	var url = _get_coop_url(clean_code)
	var http = HTTPRequest.new()
	http.timeout = 8.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, body: PackedByteArray):
		http.queue_free()
		if code != 200:
			var msg = GameData.tr_text("Co-op room '%s' not found.", "Sala Co-op '%s' no encontrada.") % clean_code
			coop_error.emit(msg)
			if callback.is_valid():
				callback.call(false, msg)
			return
		var parsed = JSON.parse_string(body.get_string_from_utf8())
		if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("fields"):
			if callback.is_valid():
				callback.call(false, "Invalid room data.")
			return
		var st = _parse_coop_doc(parsed["fields"])
		if str(st.get("room_type", "")) != "COOP":
			if callback.is_valid():
				callback.call(false, GameData.tr_text("That code is not a Co-op room.", "Ese código no corresponde a una sala Co-op."))
			return
		if str(st.get("status", "")) == "CLOSED" or bool(st.get("host_left", false)):
			if callback.is_valid():
				callback.call(false, GameData.tr_text("That Co-op room is already closed.", "Esa sala Co-op ya fue cerrada."))
			return
		var existing_guest = str(st.get("guest_name", ""))
		if existing_guest != "" and existing_guest != guest_name:
			if callback.is_valid():
				callback.call(false, GameData.tr_text("Co-op room is already full.", "La sala Co-op ya está llena."))
			return

		var my_em_c = GameData.profile_email if GameData else ""
		var c_check = can_user_join_room(
			bool(st.get("is_private", false)),
			str(st.get("host_email", "")),
			str(st.get("host_name", "")),
			st.get("invited_emails", []),
			st.get("invited_aliases", []),
			str(st.get("target_friend_email", "")),
			str(st.get("target_friend_alias", "")),
			st.get("kicked_users", []),
			guest_name,
			my_em_c
		)
		if not bool(c_check.get("allowed", true)):
			var deny_c = GameData.tr_text(str(c_check.get("reason_en", "")), str(c_check.get("reason_es", "")))
			coop_error.emit(deny_c)
			if callback.is_valid():
				callback.call(false, deny_c)
			return

		# Adopt Host's adventure, seed, boss & duo champion!
		GameData.coop_adventure_id = str(st.get("adventure_id", "team_rocket"))
		GameData.coop_match_number = int(st.get("match_num", 1))
		GameData.coop_room_seed = int(st.get("room_seed", 1001))
		GameData.coop_boss_legendary_id = int(st.get("boss_legendary_id", 165))
		GameData.coop_duo_champion_key = str(st.get("duo_champion_key", "kanto_legends"))
		GameData.coop_ace_nature = str(st.get("ace_nature", "neutral"))
		GameData.coop_partner_name = str(st.get("host_name", "Host"))
		GameData.coop_partner_team_state = st.get("host_team", []).duplicate(true)
		var sh_inv = st.get("shared_inventory", {})
		if typeof(sh_inv) == TYPE_DICTIONARY and not sh_inv.is_empty():
			GameData.apply_shared_coop_inventory(sh_inv)

		var patch_data := {
			"guest_name": guest_name,
			"guest_email": my_em_c,
			"guest_team_json": JSON.stringify(guest_team_state),
			"guest_ready": false,
			"guest_left": false,
			"guest_left_name": "",
			"updated_unix": _now_unix()
		}
		var p_http = HTTPRequest.new()
		p_http.timeout = 8.0
		add_child(p_http)
		p_http.request_completed.connect(func(_r2: int, c2: int, _h2: PackedStringArray, _b2: PackedByteArray):
			p_http.queue_free()
			if c2 >= 200 and c2 < 300:
				is_in_coop = true
				coop_code = clean_code
				coop_is_host = false
				coop_my_role = "GUEST"
				coop_last_launched_gen = int(st.get("match_gen", 0))
				st["guest_name"] = guest_name
				st["guest_team"] = guest_team_state.duplicate(true)
				st["guest_ready"] = false
				coop_state = st
				start_coop_polling(1.0)
				coop_state_updated.emit(coop_state)
				if callback.is_valid():
					callback.call(true, clean_code)
			else:
				if callback.is_valid():
					callback.call(false, "Failed to join Co-op room (HTTP %d)" % c2)
		)
		if p_http.request(_build_coop_patch_url(clean_code, patch_data), _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({"fields": _dict_to_firestore_fields(patch_data)})) != OK:
			p_http.queue_free()
			if callback.is_valid():
				callback.call(false, "HTTP error")
	)
	if http.request(url, _get_nocache_headers(), HTTPClient.METHOD_GET) != OK:
		http.queue_free()
		if callback.is_valid():
			callback.call(false, "HTTP error")

func _parse_coop_doc(fields: Dictionary) -> Dictionary:
	var d = _firestore_fields_to_dict(fields)
	var ht = JSON.parse_string(str(d.get("host_team_json", "[]")))
	var gt = JSON.parse_string(str(d.get("guest_team_json", "[]")))
	var si = JSON.parse_string(str(d.get("shared_inventory_json", "{}")))
	d["host_team"] = ht if typeof(ht) == TYPE_ARRAY else []
	d["guest_team"] = gt if typeof(gt) == TYPE_ARRAY else []
	if d.has("difficulty") and not str(d["difficulty"]).strip_edges().is_empty():
		GameData.active_run_difficulty = GameData.normalize_difficulty(str(d["difficulty"]))
	d["shared_inventory"] = si if typeof(si) == TYPE_DICTIONARY else {}
	d["is_private"] = bool(d.get("is_private", false))
	d["chat"] = _parse_chat_json(d.get("chat_json", "[]"))
	d["muted_users"] = _parse_string_array_json(d.get("muted_users_json", "[]"))
	d["kicked_users"] = _parse_string_array_json(d.get("kicked_users_json", "[]"))
	d["invited_emails"] = _parse_string_array_json(d.get("invited_emails_json", "[]"))
	d["invited_aliases"] = _parse_string_array_json(d.get("invited_aliases_json", "[]"))
	return d

func sync_coop_my_camp(team_state: Array, is_ready: bool, callback: Callable = Callable()) -> void:
	if not is_in_coop or coop_code.is_empty():
		return
	var upd: Dictionary = {
		"updated_unix": _now_unix(),
		"shared_inventory_json": JSON.stringify(GameData.coop_inventory)
	}
	coop_state["shared_inventory"] = GameData.coop_inventory.duplicate()
	if coop_is_host:
		upd["host_team_json"] = JSON.stringify(team_state)
		upd["host_ready"] = is_ready
		coop_state["host_team"] = team_state.duplicate(true)
		coop_state["host_ready"] = is_ready
	else:
		upd["guest_team_json"] = JSON.stringify(team_state)
		upd["guest_ready"] = is_ready
		coop_state["guest_team"] = team_state.duplicate(true)
		coop_state["guest_ready"] = is_ready
	var http = HTTPRequest.new()
	http.timeout = 6.0
	add_child(http)
	http.request_completed.connect(func(_r: int, c: int, _h: PackedStringArray, _b: PackedByteArray):
		http.queue_free()
		if callback.is_valid():
			callback.call(c >= 200 and c < 300)
	)
	if http.request(_build_coop_patch_url(coop_code, upd), _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({"fields": _dict_to_firestore_fields(upd)})) != OK:
		http.queue_free()

func _host_launch_coop_battle(st: Dictionary) -> void:
	if _coop_launching_guard or not coop_is_host or coop_code.is_empty():
		return
	_coop_launching_guard = true
	var next_gen = int(st.get("match_gen", 0)) + 1
	var upd := {
		"status": "COOP_BATTLE",
		"match_gen": next_gen,
		"action_seq": 0,
		"host_ready": false,
		"guest_ready": false,
		"updated_unix": _now_unix()
	}
	var http = HTTPRequest.new()
	http.timeout = 6.0
	add_child(http)
	http.request_completed.connect(func(_r: int, c: int, _h: PackedStringArray, _b: PackedByteArray):
		http.queue_free()
		_coop_launching_guard = false
		if c >= 200 and c < 300:
			coop_state["status"] = "COOP_BATTLE"
			coop_state["match_gen"] = next_gen
			coop_state["host_ready"] = false
			coop_state["guest_ready"] = false
			coop_last_launched_gen = next_gen
			coop_last_seq = 0
			coop_battle_launch.emit(coop_state)
	)
	if http.request(_build_coop_patch_url(coop_code, upd), _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({"fields": _dict_to_firestore_fields(upd)})) != OK:
		http.queue_free()
		_coop_launching_guard = false

func send_coop_action(action_dict: Dictionary, callback: Callable = Callable()) -> void:
	if not is_in_coop or coop_code.is_empty():
		return
	coop_last_seq += 1
	action_dict["seq"] = coop_last_seq
	action_dict["by"] = coop_my_role
	action_dict["gen"] = coop_last_launched_gen
	var upd := {
		"action_seq": coop_last_seq,
		"coop_action_" + str(coop_last_seq): JSON.stringify(action_dict),
		"updated_unix": _now_unix()
	}
	var http = HTTPRequest.new()
	http.timeout = 6.0
	add_child(http)
	http.request_completed.connect(func(_r: int, c: int, _h: PackedStringArray, _b: PackedByteArray):
		http.queue_free()
		if callback.is_valid():
			callback.call(c >= 200 and c < 300)
	)
	if http.request(_build_coop_patch_url(coop_code, upd), _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({"fields": _dict_to_firestore_fields(upd)})) != OK:
		http.queue_free()

func finish_coop_battle_to_camp(won: bool, my_updated_team: Array, total_matches: int) -> void:
	if not is_in_coop or coop_code.is_empty():
		return
	var upd: Dictionary = {
		"updated_unix": _now_unix(),
		"shared_inventory_json": JSON.stringify(GameData.coop_inventory)
	}
	if coop_is_host:
		upd["host_team_json"] = JSON.stringify(my_updated_team)
		upd["host_ready"] = false
		upd["guest_ready"] = false
		if won:
			var next_m = GameData.coop_match_number + 1
			upd["match_num"] = next_m
			upd["status"] = "COOP_VICTORY" if next_m > total_matches else "COOP_CAMP"
		else:
			upd["status"] = "COOP_CAMP"
	else:
		upd["guest_team_json"] = JSON.stringify(my_updated_team)
		upd["guest_ready"] = false
	var http = HTTPRequest.new()
	http.timeout = 6.0
	add_child(http)
	http.request_completed.connect(func(_r: int, _c: int, _h: PackedStringArray, _b: PackedByteArray):
		http.queue_free()
	)
	if http.request(_build_coop_patch_url(coop_code, upd), _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({"fields": _dict_to_firestore_fields(upd)})) != OK:
		http.queue_free()

func _on_coop_poll_tick() -> void:
	if not is_in_coop or coop_code.is_empty():
		return
	if _coop_poll_http != null and is_instance_valid(_coop_poll_http):
		if Time.get_ticks_msec() - _coop_poll_start_msec < 6500:
			return
		_coop_poll_http.queue_free()
		_coop_poll_http = null
	_coop_poll_start_msec = Time.get_ticks_msec()
	_coop_poll_http = HTTPRequest.new()
	_coop_poll_http.timeout = 5.5
	add_child(_coop_poll_http)
	_coop_poll_http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, body: PackedByteArray):
		if _coop_poll_http and is_instance_valid(_coop_poll_http):
			_coop_poll_http.queue_free()
		_coop_poll_http = null
		if code == 404:
			coop_partner_left.emit()
			reset_coop_session()
			return
		if code != 200:
			return
		var parsed = JSON.parse_string(body.get_string_from_utf8())
		if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("fields"):
			return
		var st = _parse_coop_doc(parsed["fields"])
		coop_state = st
		GameData.coop_adventure_id = str(st.get("adventure_id", GameData.coop_adventure_id))
		GameData.coop_match_number = int(st.get("match_num", GameData.coop_match_number))
		GameData.coop_room_seed = int(st.get("room_seed", GameData.coop_room_seed))
		GameData.coop_boss_legendary_id = int(st.get("boss_legendary_id", GameData.coop_boss_legendary_id))
		GameData.coop_duo_champion_key = str(st.get("duo_champion_key", GameData.coop_duo_champion_key))
		GameData.coop_ace_nature = str(st.get("ace_nature", GameData.coop_ace_nature))
		if coop_is_host:
			GameData.coop_partner_name = str(st.get("guest_name", ""))
			GameData.coop_partner_team_state = st.get("guest_team", []).duplicate(true)
		else:
			GameData.coop_partner_name = str(st.get("host_name", ""))
			GameData.coop_partner_team_state = st.get("host_team", []).duplicate(true)

		var status = str(st.get("status", "COOP_CAMP"))
		if status == "COOP_CAMP":
			var sh_inv_poll = st.get("shared_inventory", {})
			if typeof(sh_inv_poll) == TYPE_DICTIONARY and not sh_inv_poll.is_empty():
				GameData.apply_shared_coop_inventory(sh_inv_poll)
		if status == "CLOSED" or (not coop_is_host and bool(st.get("host_left", false))):
			coop_state["host_left"] = true
			coop_state["status"] = "CLOSED"
			stop_coop_polling()
			coop_partner_left.emit()
			coop_state_updated.emit(coop_state)
			return

		# Check if local guest was kicked by host
		if not coop_is_host:
			var my_al_c = GameData.profile_name if GameData else ""
			var my_em_c = GameData.profile_email if GameData else ""
			if is_user_in_list(my_al_c, my_em_c, st.get("kicked_users", [])):
				reset_coop_session()
				kicked_from_room.emit("COOP", GameData.tr_text("You were kicked from the Co-op room by the host.", "Fuiste expulsado de la sala Co-op por el anfitrión."))
				return

		# Host heartbeat while waiting in Co-op camp so Open Rooms stays live
		if coop_is_host and status == "COOP_CAMP" and (Time.get_ticks_msec() - _coop_last_hb_msec) >= 25000:
			_coop_last_hb_msec = Time.get_ticks_msec()
			var hb_c := {"updated_unix": _now_unix()}
			var hb_c_req = HTTPRequest.new()
			hb_c_req.timeout = 5.0
			add_child(hb_c_req)
			hb_c_req.request_completed.connect(func(_r, _c, _hh, _bb): hb_c_req.queue_free())
			if hb_c_req.request(_build_coop_patch_url(coop_code, hb_c), _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({"fields": _dict_to_firestore_fields(hb_c)})) != OK:
				hb_c_req.queue_free()

		var c_chat_raw = str(st.get("chat_json", "[]"))
		if c_chat_raw != _last_coop_chat_hash:
			_last_coop_chat_hash = c_chat_raw
			room_chat_updated.emit("COOP", st.get("chat", []))
		var c_mod_sig = "%s|%s|%s|%s" % [str(st.get("is_private", false)), str(st.get("muted_users_json", "[]")), str(st.get("kicked_users_json", "[]")), str(st.get("guest_name", ""))]
		if c_mod_sig != _last_coop_mod_hash:
			_last_coop_mod_hash = c_mod_sig
			room_moderation_updated.emit("COOP", get_room_moderation_state("COOP"))

		coop_state_updated.emit(st)

		# Auto-launch when both Host & Guest are Ready in Camp
		if coop_is_host and status == "COOP_CAMP" and bool(st.get("host_ready", false)) and bool(st.get("guest_ready", false)) and str(st.get("guest_name", "")) != "":
			_host_launch_coop_battle(st)
			return

		# Guest (or Host reconnect) detects IN_BATTLE launch
		var r_gen = int(st.get("match_gen", 0))
		if status == "COOP_BATTLE" and r_gen > coop_last_launched_gen:
			coop_last_launched_gen = r_gen
			coop_last_seq = 0
			coop_battle_launch.emit(st)
			return

		# Sync battle actions while in battle
		if status == "COOP_BATTLE" and r_gen == coop_last_launched_gen:
			var max_seq = int(st.get("action_seq", 0))
			if max_seq > coop_last_seq:
				for s in range(coop_last_seq + 1, max_seq + 1):
					var raw_act = str(st.get("coop_action_" + str(s), ""))
					if raw_act != "":
						var act = JSON.parse_string(raw_act)
						if typeof(act) == TYPE_DICTIONARY and int(act.get("gen", r_gen)) == r_gen:
							if str(act.get("by", "")) != coop_my_role:
								coop_action_received.emit(act)
					coop_last_seq = s
	)
	if _coop_poll_http.request(_get_coop_url(coop_code), _get_nocache_headers(), HTTPClient.METHOD_GET) != OK:
		_coop_poll_http.queue_free()
		_coop_poll_http = null

func leave_coop_room() -> void:
	if not is_in_coop or coop_code.is_empty():
		reset_coop_session()
		return
	var code_snap = coop_code
	var was_host = coop_is_host
	var my_g_name = str(coop_state.get("guest_name", GameData.profile_name))
	reset_coop_session()
	var http = HTTPRequest.new()
	http.timeout = 5.0
	add_child(http)
	http.request_completed.connect(func(_r, _c, _h, _b): http.queue_free())
	if was_host:
		var upd_h = {"status": "CLOSED", "host_left": true, "host_ready": false, "updated_unix": _now_unix()}
		if http.request(_build_coop_patch_url(code_snap, upd_h), _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({"fields": _dict_to_firestore_fields(upd_h)})) != OK:
			http.queue_free()
	else:
		var upd = {"guest_name": "", "guest_email": "", "guest_left_name": my_g_name, "guest_left": true, "guest_team_json": "[]", "guest_ready": false, "updated_unix": _now_unix()}
		if http.request(_build_coop_patch_url(code_snap, upd), _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({"fields": _dict_to_firestore_fields(upd)})) != OK:
			http.queue_free()

# ==============================================================================
# VISUALIZADOR DE SALAS ACTIVAS, PRIVACIDAD, CHAT EN SALA, KICK/MUTE E INVITES
# ==============================================================================

static func _normalize_user_key(val: String) -> String:
	return val.strip_edges().to_lower()

static func _parse_string_array_json(raw) -> Array:
	var out: Array = []
	var src = raw
	if typeof(raw) == TYPE_STRING:
		var s = str(raw).strip_edges()
		if s.is_empty():
			return out
		src = JSON.parse_string(s)
	if typeof(src) == TYPE_ARRAY:
		for item in src:
			var clean = str(item).strip_edges()
			if not clean.is_empty():
				out.append(clean)
	return out

static func _parse_chat_json(raw) -> Array:
	var out: Array = []
	var src = raw
	if typeof(raw) == TYPE_STRING:
		var s = str(raw).strip_edges()
		if s.is_empty():
			return out
		src = JSON.parse_string(s)
	if typeof(src) == TYPE_ARRAY:
		for item in src:
			if typeof(item) == TYPE_DICTIONARY:
				out.append({
					"id": str(item.get("id", "")),
					"sender": str(item.get("sender", "Trainer")),
					"role": str(item.get("role", "GUEST")),
					"text": str(item.get("text", "")),
					"ts": int(item.get("ts", 0))
				})
	return out

func is_user_in_list(user_alias: String, user_email: String, list_arr: Array) -> bool:
	var clean_em = _normalize_user_key(user_email)
	var clean_al = _normalize_user_key(user_alias)
	for entry in list_arr:
		var k = _normalize_user_key(str(entry))
		if k.is_empty():
			continue
		if not clean_em.is_empty() and k == clean_em:
			return true
		if not clean_al.is_empty() and clean_al != "trainer" and k == clean_al:
			return true
	return false

func can_user_join_room(
	is_private: bool,
	host_email: String,
	host_name: String,
	invited_emails: Array,
	invited_aliases: Array,
	target_friend_email: String,
	target_friend_alias: String,
	kicked_users: Array,
	my_alias: String,
	my_email: String
) -> Dictionary:
	var clean_my_em = _normalize_user_key(my_email)
	var clean_my_al = _normalize_user_key(my_alias)
	var clean_h_em = _normalize_user_key(host_email)
	var clean_h_al = _normalize_user_key(host_name)
	var is_same_host: bool = (not clean_my_em.is_empty() and clean_my_em == clean_h_em) \
		or (clean_my_em.is_empty() and clean_h_em.is_empty() and not clean_my_al.is_empty() and clean_my_al != "trainer" and clean_my_al == clean_h_al)

	if not is_same_host and is_user_in_list(my_alias, my_email, kicked_users):
		return {
			"allowed": false,
			"reason_code": "KICKED",
			"reason_en": "You were kicked from this room by the host.",
			"reason_es": "Fuiste expulsado de esta sala por el anfitrión."
		}

	if is_private and not is_same_host:
		var invited_ok: bool = false
		var t_em = _normalize_user_key(target_friend_email)
		var t_al = _normalize_user_key(target_friend_alias)
		if not clean_my_em.is_empty() and (clean_my_em == t_em or is_user_in_list("", clean_my_em, invited_emails)):
			invited_ok = true
		if not invited_ok and not clean_my_al.is_empty() and clean_my_al != "trainer":
			if clean_my_al == t_al or is_user_in_list(clean_my_al, "", invited_aliases) or is_user_in_list(clean_my_al, "", invited_emails):
				invited_ok = true
		if not invited_ok:
			return {
				"allowed": false,
				"reason_code": "PRIVATE",
				"reason_en": "🔒 This room is private. Invite required to join.",
				"reason_es": "🔒 Esta sala es privada. Solo puedes entrar con invitación."
			}

	return {
		"allowed": true,
		"reason_code": "OK",
		"reason_en": "",
		"reason_es": ""
	}

func _get_active_room_doc_info(room_kind: String) -> Dictionary:
	var kind = room_kind.to_upper()
	if kind == "PVP":
		if not is_online_match or room_code.is_empty():
			return {}
		return {
			"kind": "PVP",
			"code": room_code,
			"doc_id": room_code,
			"url": "%s/%s?key=%s" % [BASE_ROOMS_URL, room_code, CloudSync.API_KEY],
			"is_host": is_host
		}
	elif kind == "COOP":
		if not is_in_coop or coop_code.is_empty():
			return {}
		return {
			"kind": "COOP",
			"code": coop_code,
			"doc_id": _get_coop_doc_id(coop_code),
			"url": _get_coop_url(coop_code),
			"is_host": coop_is_host
		}
	elif kind == "TOURNEY":
		if not is_in_tourney or tourney_code.is_empty():
			return {}
		return {
			"kind": "TOURNEY",
			"code": tourney_code,
			"doc_id": _get_tourney_doc_id(tourney_code),
			"url": _get_tourney_url(tourney_code),
			"is_host": tourney_is_owner
		}
	return {}

func _build_doc_patch_url(doc_id: String, fields_dict: Dictionary) -> String:
	var mask_parts = PackedStringArray()
	for k in fields_dict.keys():
		mask_parts.append("updateMask.fieldPaths=%s" % str(k))
	var query_mask = "&".join(mask_parts)
	if query_mask.is_empty():
		return "%s/%s?key=%s" % [BASE_ROOMS_URL, doc_id, CloudSync.API_KEY]
	return "%s/%s?key=%s&%s" % [BASE_ROOMS_URL, doc_id, CloudSync.API_KEY, query_mask]

func is_local_user_muted(room_kind: String) -> bool:
	var mod = get_room_moderation_state(room_kind)
	if bool(mod.get("is_host", false)):
		return false
	var my_al = GameData.profile_name if GameData else ""
	var my_em = GameData.profile_email if GameData else ""
	return is_user_in_list(my_al, my_em, mod.get("muted_users", []))

func get_room_chat_messages(room_kind: String) -> Array:
	var kind = room_kind.to_upper()
	if kind == "PVP":
		return room_chat_messages.duplicate(true)
	elif kind == "COOP":
		return (coop_state.get("chat", []) as Array).duplicate(true)
	elif kind == "TOURNEY":
		return (tourney_state.get("chat", []) as Array).duplicate(true)
	return []

func get_room_moderation_state(room_kind: String) -> Dictionary:
	var kind = room_kind.to_upper()
	var participants: Array = []
	if kind == "PVP":
		if is_host and not opponent_name.is_empty():
			participants.append({
				"alias": opponent_name,
				"email": room_guest_email,
				"uid": ""
			})
		return {
			"room_kind": "PVP",
			"room_code": room_code,
			"is_host": is_host,
			"is_private": room_is_private,
			"muted_users": room_muted_users.duplicate(),
			"kicked_users": room_kicked_users.duplicate(),
			"invited_emails": room_invited_emails.duplicate(),
			"invited_aliases": room_invited_aliases.duplicate(),
			"participants": participants
		}
	elif kind == "COOP":
		var g_n = str(coop_state.get("guest_name", "")).strip_edges()
		if coop_is_host and not g_n.is_empty():
			participants.append({
				"alias": g_n,
				"email": str(coop_state.get("guest_email", "")),
				"uid": ""
			})
		return {
			"room_kind": "COOP",
			"room_code": coop_code,
			"is_host": coop_is_host,
			"is_private": bool(coop_state.get("is_private", false)),
			"muted_users": (coop_state.get("muted_users", []) as Array).duplicate(),
			"kicked_users": (coop_state.get("kicked_users", []) as Array).duplicate(),
			"invited_emails": (coop_state.get("invited_emails", []) as Array).duplicate(),
			"invited_aliases": (coop_state.get("invited_aliases", []) as Array).duplicate(),
			"participants": participants
		}
	elif kind == "TOURNEY":
		var own_uid = str(tourney_state.get("owner_uid", ""))
		if tourney_is_owner:
			for p in tourney_state.get("players", []):
				if typeof(p) == TYPE_DICTIONARY and not bool(p.get("is_bot", false)) and str(p.get("uid", "")) != own_uid:
					participants.append({
						"alias": str(p.get("name", "Trainer")),
						"email": str(p.get("email", "")),
						"uid": str(p.get("uid", ""))
					})
		return {
			"room_kind": "TOURNEY",
			"room_code": tourney_code,
			"is_host": tourney_is_owner,
			"is_private": bool(tourney_state.get("is_private", false)),
			"muted_users": (tourney_state.get("muted_users", []) as Array).duplicate(),
			"kicked_users": (tourney_state.get("kicked_users", []) as Array).duplicate(),
			"invited_emails": (tourney_state.get("invited_emails", []) as Array).duplicate(),
			"invited_aliases": (tourney_state.get("invited_aliases", []) as Array).duplicate(),
			"participants": participants
		}
	return {
		"room_kind": kind,
		"room_code": "",
		"is_host": false,
		"is_private": false,
		"muted_users": [],
		"kicked_users": [],
		"invited_emails": [],
		"invited_aliases": [],
		"participants": []
	}

func send_room_chat_message(room_kind: String, raw_text: String, callback: Callable = Callable()) -> void:
	var info = _get_active_room_doc_info(room_kind)
	if info.is_empty():
		if callback.is_valid():
			callback.call(false, GameData.tr_text("Not connected to a room.", "No estás conectado a una sala."))
		return
	var clean_txt = raw_text.strip_edges().replace("\n", " ").replace("\r", " ")
	if clean_txt.is_empty():
		if callback.is_valid():
			callback.call(false, "")
		return
	if clean_txt.length() > MAX_ROOM_CHAT_LEN:
		clean_txt = clean_txt.substr(0, MAX_ROOM_CHAT_LEN)
	if is_local_user_muted(room_kind):
		var m_err = GameData.tr_text("🔇 You have been muted by the host.", "🔇 Fuiste silenciado por el anfitrión.")
		if callback.is_valid():
			callback.call(false, m_err)
		return

	var kind: String = info["kind"]
	var doc_id: String = info["doc_id"]
	var doc_url: String = info["url"]
	var am_host: bool = bool(info["is_host"])
	var sender_name = GameData.profile_name if GameData and not GameData.profile_name.strip_edges().is_empty() else "Trainer"
	var sender_email = GameData.profile_email if GameData else ""

	var http = HTTPRequest.new()
	http.timeout = 6.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, b: PackedByteArray):
		http.queue_free()
		if code != 200:
			if callback.is_valid():
				callback.call(false, GameData.tr_text("Could not send message.", "No se pudo enviar el mensaje."))
			return
		var parsed = JSON.parse_string(b.get_string_from_utf8())
		if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("fields"):
			if callback.is_valid():
				callback.call(false, "Invalid doc.")
			return
		var d = _firestore_fields_to_dict(parsed["fields"])
		var muted_now = _parse_string_array_json(d.get("muted_users_json", "[]"))
		if not am_host and is_user_in_list(sender_name, sender_email, muted_now):
			var m_err2 = GameData.tr_text("🔇 You have been muted by the host.", "🔇 Fuiste silenciado por el anfitrión.")
			if callback.is_valid():
				callback.call(false, m_err2)
			return
		var msgs = _parse_chat_json(d.get("chat_json", "[]"))
		var now_u = _now_unix()
		msgs.append({
			"id": "%d_%d" % [now_u, randi() % 9999],
			"sender": sender_name,
			"role": "HOST" if am_host else "GUEST",
			"text": clean_txt,
			"ts": now_u
		})
		while msgs.size() > MAX_ROOM_CHAT_MESSAGES:
			msgs.pop_front()
		var chat_str = JSON.stringify(msgs)
		var upd = {
			"chat_json": chat_str,
			"updated_unix": now_u
		}
		var p_http = HTTPRequest.new()
		p_http.timeout = 6.0
		add_child(p_http)
		p_http.request_completed.connect(func(_r2: int, c2: int, _h2: PackedStringArray, _b2: PackedByteArray):
			p_http.queue_free()
			var ok = (c2 >= 200 and c2 < 300)
			if ok:
				if kind == "PVP":
					room_chat_messages = msgs
					_last_pvp_chat_hash = chat_str
				elif kind == "COOP":
					coop_state["chat"] = msgs
					coop_state["chat_json"] = chat_str
					_last_coop_chat_hash = chat_str
				elif kind == "TOURNEY":
					tourney_state["chat"] = msgs
					tourney_state["chat_json"] = chat_str
					_last_tourney_chat_hash = chat_str
				room_chat_updated.emit(kind, msgs)
			if callback.is_valid():
				callback.call(ok, "" if ok else GameData.tr_text("Message failed.", "Error al enviar."))
		)
		if p_http.request(_build_doc_patch_url(doc_id, upd), _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({"fields": _dict_to_firestore_fields(upd)})) != OK:
			p_http.queue_free()
			if callback.is_valid():
				callback.call(false, "Network error")
	)
	if http.request(doc_url, _get_nocache_headers(), HTTPClient.METHOD_GET) != OK:
		http.queue_free()
		if callback.is_valid():
			callback.call(false, "Network error")

func host_toggle_mute_user(room_kind: String, target_alias: String, target_email: String = "", callback: Callable = Callable()) -> void:
	var info = _get_active_room_doc_info(room_kind)
	if info.is_empty() or not bool(info.get("is_host", false)):
		if callback.is_valid():
			callback.call(false, false)
		return
	var kind: String = info["kind"]
	var doc_id: String = info["doc_id"]
	var doc_url: String = info["url"]
	var clean_al = _normalize_user_key(target_alias)
	var clean_em = _normalize_user_key(target_email)

	var http = HTTPRequest.new()
	http.timeout = 6.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, b: PackedByteArray):
		http.queue_free()
		if code != 200:
			if callback.is_valid(): callback.call(false, false)
			return
		var parsed = JSON.parse_string(b.get_string_from_utf8())
		if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("fields"):
			if callback.is_valid(): callback.call(false, false)
			return
		var d = _firestore_fields_to_dict(parsed["fields"])
		var muted = _parse_string_array_json(d.get("muted_users_json", "[]"))
		var was_muted = is_user_in_list(target_alias, target_email, muted)
		var next_muted: Array = []
		if was_muted:
			for m in muted:
				var mk = _normalize_user_key(str(m))
				if mk != clean_em and mk != clean_al:
					next_muted.append(m)
		else:
			next_muted = muted.duplicate()
			if not clean_em.is_empty() and not (clean_em in next_muted):
				next_muted.append(clean_em)
			if not clean_al.is_empty() and clean_al != "trainer" and not (clean_al in next_muted):
				next_muted.append(clean_al)
		var now_muted = not was_muted
		var msgs = _parse_chat_json(d.get("chat_json", "[]"))
		var now_u = _now_unix()
		msgs.append({
			"id": "sys_%d_%d" % [now_u, randi() % 999],
			"sender": "SYSTEM",
			"role": "SYSTEM",
			"text": ("🔇 %s muted" % target_alias) if now_muted else ("🔊 %s unmuted" % target_alias),
			"ts": now_u
		})
		while msgs.size() > MAX_ROOM_CHAT_MESSAGES:
			msgs.pop_front()
		var muted_str = JSON.stringify(next_muted)
		var chat_str = JSON.stringify(msgs)
		var upd = {
			"muted_users_json": muted_str,
			"chat_json": chat_str,
			"updated_unix": now_u
		}
		var p_http = HTTPRequest.new()
		p_http.timeout = 6.0
		add_child(p_http)
		p_http.request_completed.connect(func(_r2: int, c2: int, _h2: PackedStringArray, _b2: PackedByteArray):
			p_http.queue_free()
			var ok = (c2 >= 200 and c2 < 300)
			if ok:
				if kind == "PVP":
					room_muted_users = next_muted
					room_chat_messages = msgs
					_last_pvp_chat_hash = chat_str
				elif kind == "COOP":
					coop_state["muted_users"] = next_muted
					coop_state["muted_users_json"] = muted_str
					coop_state["chat"] = msgs
					coop_state["chat_json"] = chat_str
					_last_coop_chat_hash = chat_str
				elif kind == "TOURNEY":
					tourney_state["muted_users"] = next_muted
					tourney_state["muted_users_json"] = muted_str
					tourney_state["chat"] = msgs
					tourney_state["chat_json"] = chat_str
					_last_tourney_chat_hash = chat_str
				room_chat_updated.emit(kind, msgs)
				room_moderation_updated.emit(kind, get_room_moderation_state(kind))
			if callback.is_valid():
				callback.call(ok, now_muted)
		)
		if p_http.request(_build_doc_patch_url(doc_id, upd), _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({"fields": _dict_to_firestore_fields(upd)})) != OK:
			p_http.queue_free()
			if callback.is_valid(): callback.call(false, false)
	)
	if http.request(doc_url, _get_nocache_headers(), HTTPClient.METHOD_GET) != OK:
		http.queue_free()
		if callback.is_valid(): callback.call(false, false)

func host_kick_user(room_kind: String, target_alias: String, target_email: String = "", target_uid: String = "", callback: Callable = Callable()) -> void:
	var info = _get_active_room_doc_info(room_kind)
	if info.is_empty() or not bool(info.get("is_host", false)):
		if callback.is_valid():
			callback.call(false)
		return
	var kind: String = info["kind"]
	var doc_id: String = info["doc_id"]
	var doc_url: String = info["url"]
	var clean_al = _normalize_user_key(target_alias)
	var clean_em = _normalize_user_key(target_email)

	var http = HTTPRequest.new()
	http.timeout = 6.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, b: PackedByteArray):
		http.queue_free()
		if code != 200:
			if callback.is_valid(): callback.call(false)
			return
		var parsed = JSON.parse_string(b.get_string_from_utf8())
		if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("fields"):
			if callback.is_valid(): callback.call(false)
			return
		var d = _firestore_fields_to_dict(parsed["fields"])
		var kicked = _parse_string_array_json(d.get("kicked_users_json", "[]"))
		if not clean_em.is_empty() and not (clean_em in kicked):
			kicked.append(clean_em)
		if not clean_al.is_empty() and clean_al != "trainer" and not (clean_al in kicked):
			kicked.append(clean_al)
		var msgs = _parse_chat_json(d.get("chat_json", "[]"))
		var now_u = _now_unix()
		msgs.append({
			"id": "sys_%d_%d" % [now_u, randi() % 999],
			"sender": "SYSTEM",
			"role": "SYSTEM",
			"text": "👢 %s kicked by host" % target_alias,
			"ts": now_u
		})
		while msgs.size() > MAX_ROOM_CHAT_MESSAGES:
			msgs.pop_front()
		var kicked_str = JSON.stringify(kicked)
		var chat_str = JSON.stringify(msgs)
		var upd: Dictionary = {
			"kicked_users_json": kicked_str,
			"chat_json": chat_str,
			"updated_unix": now_u
		}
		if kind == "PVP":
			upd["status"] = "WAITING"
			upd["guest_name"] = ""
			upd["guest_email"] = ""
			upd["guest_team"] = []
			upd["guest_ready"] = false
		elif kind == "COOP":
			upd["guest_name"] = ""
			upd["guest_email"] = ""
			upd["guest_team_json"] = "[]"
			upd["guest_ready"] = false
			upd["guest_left"] = false
			upd["guest_left_name"] = ""
		elif kind == "TOURNEY":
			var raw_pl = JSON.parse_string(str(d.get("players_json", "[]")))
			var kept_pl: Array = []
			if typeof(raw_pl) == TYPE_ARRAY:
				for p in raw_pl:
					if typeof(p) != TYPE_DICTIONARY:
						continue
					var p_u = str(p.get("uid", ""))
					var p_n = _normalize_user_key(str(p.get("name", "")))
					var p_e = _normalize_user_key(str(p.get("email", "")))
					var is_target = (not target_uid.is_empty() and p_u == target_uid) \
						or (not clean_em.is_empty() and p_e == clean_em) \
						or (not clean_al.is_empty() and clean_al != "trainer" and p_n == clean_al)
					if not is_target:
						kept_pl.append(p)
			upd["players_json"] = JSON.stringify(kept_pl)

		var p_http = HTTPRequest.new()
		p_http.timeout = 6.0
		add_child(p_http)
		p_http.request_completed.connect(func(_r2: int, c2: int, _h2: PackedStringArray, _b2: PackedByteArray):
			p_http.queue_free()
			var ok = (c2 >= 200 and c2 < 300)
			if ok:
				if kind == "PVP":
					room_kicked_users = kicked
					room_chat_messages = msgs
					_last_pvp_chat_hash = chat_str
					is_guest_connected_emitted = false
					is_guest_ready = false
					opponent_name = ""
					room_guest_email = ""
					opponent_team_ids = []
					guest_disconnected_from_lobby.emit()
				elif kind == "COOP":
					coop_state["kicked_users"] = kicked
					coop_state["kicked_users_json"] = kicked_str
					coop_state["guest_name"] = ""
					coop_state["guest_email"] = ""
					coop_state["guest_team"] = []
					coop_state["guest_ready"] = false
					coop_state["chat"] = msgs
					coop_state["chat_json"] = chat_str
					_last_coop_chat_hash = chat_str
					GameData.coop_partner_name = ""
					GameData.coop_partner_team_state = []
					coop_state_updated.emit(coop_state)
				elif kind == "TOURNEY":
					tourney_state["kicked_users"] = kicked
					tourney_state["kicked_users_json"] = kicked_str
					tourney_state["chat"] = msgs
					tourney_state["chat_json"] = chat_str
					_last_tourney_chat_hash = chat_str
					var parsed_kept = JSON.parse_string(str(upd.get("players_json", "[]")))
					if typeof(parsed_kept) == TYPE_ARRAY:
						tourney_state["players"] = parsed_kept
					tourney_state_updated.emit(tourney_state)
				room_chat_updated.emit(kind, msgs)
				room_moderation_updated.emit(kind, get_room_moderation_state(kind))
			if callback.is_valid():
				callback.call(ok)
		)
		if p_http.request(_build_doc_patch_url(doc_id, upd), _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({"fields": _dict_to_firestore_fields(upd)})) != OK:
			p_http.queue_free()
			if callback.is_valid(): callback.call(false)
	)
	if http.request(doc_url, _get_nocache_headers(), HTTPClient.METHOD_GET) != OK:
		http.queue_free()
		if callback.is_valid(): callback.call(false)

func host_invite_friend_to_room(room_kind: String, friend_dict: Dictionary, callback: Callable = Callable()) -> void:
	var info = _get_active_room_doc_info(room_kind)
	if info.is_empty() or not bool(info.get("is_host", false)):
		if callback.is_valid():
			callback.call(false, GameData.tr_text("Only the host can invite.", "Solo el anfitrión puede invitar."))
		return
	var kind: String = info["kind"]
	var doc_id: String = info["doc_id"]
	var doc_url: String = info["url"]
	var f_email = str(friend_dict.get("email", "")).strip_edges()
	var f_alias = str(friend_dict.get("alias", "")).strip_edges()
	if f_email.is_empty() and f_alias.is_empty():
		if callback.is_valid():
			callback.call(false, "Invalid friend")
		return

	var http = HTTPRequest.new()
	http.timeout = 6.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, b: PackedByteArray):
		http.queue_free()
		if code != 200:
			if callback.is_valid(): callback.call(false, "HTTP %d" % code)
			return
		var parsed = JSON.parse_string(b.get_string_from_utf8())
		if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("fields"):
			if callback.is_valid(): callback.call(false, "Invalid doc")
			return
		var d = _firestore_fields_to_dict(parsed["fields"])
		var inv_em = _parse_string_array_json(d.get("invited_emails_json", "[]"))
		var inv_al = _parse_string_array_json(d.get("invited_aliases_json", "[]"))
		var kicked = _parse_string_array_json(d.get("kicked_users_json", "[]"))
		if not f_email.is_empty() and not is_user_in_list("", f_email, inv_em):
			inv_em.append(f_email.to_lower())
		if not f_alias.is_empty() and not is_user_in_list(f_alias, "", inv_al):
			inv_al.append(f_alias)
		# If re-inviting a previously kicked friend, remove them from kicked_users
		var next_kicked: Array = []
		for k in kicked:
			var kl = _normalize_user_key(str(k))
			if kl != _normalize_user_key(f_email) and kl != _normalize_user_key(f_alias):
				next_kicked.append(k)
		var now_u = _now_unix()
		var upd = {
			"invited_emails_json": JSON.stringify(inv_em),
			"invited_aliases_json": JSON.stringify(inv_al),
			"kicked_users_json": JSON.stringify(next_kicked),
			"target_friend_email": f_email,
			"target_friend_alias": f_alias,
			"updated_unix": now_u
		}
		var p_http = HTTPRequest.new()
		p_http.timeout = 6.0
		add_child(p_http)
		p_http.request_completed.connect(func(_r2: int, c2: int, _h2: PackedStringArray, _b2: PackedByteArray):
			p_http.queue_free()
			var ok = (c2 >= 200 and c2 < 300)
			if ok:
				if kind == "PVP":
					room_invited_emails = inv_em
					room_invited_aliases = inv_al
					room_kicked_users = next_kicked
				elif kind == "COOP":
					coop_state["invited_emails"] = inv_em
					coop_state["invited_aliases"] = inv_al
					coop_state["kicked_users"] = next_kicked
				elif kind == "TOURNEY":
					tourney_state["invited_emails"] = inv_em
					tourney_state["invited_aliases"] = inv_al
					tourney_state["kicked_users"] = next_kicked
				room_moderation_updated.emit(kind, get_room_moderation_state(kind))
			if callback.is_valid():
				var lbl_n = f_alias if not f_alias.is_empty() else f_email
				callback.call(ok, (GameData.tr_text("📩 Invite sent to %s!", "📩 ¡Invitación enviada a %s!") % lbl_n) if ok else "Error")
		)
		if p_http.request(_build_doc_patch_url(doc_id, upd), _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({"fields": _dict_to_firestore_fields(upd)})) != OK:
			p_http.queue_free()
			if callback.is_valid(): callback.call(false, "Network error")
	)
	if http.request(doc_url, _get_nocache_headers(), HTTPClient.METHOD_GET) != OK:
		http.queue_free()
		if callback.is_valid(): callback.call(false, "Network error")

func host_set_room_privacy(room_kind: String, make_private: bool, callback: Callable = Callable()) -> void:
	var info = _get_active_room_doc_info(room_kind)
	if info.is_empty() or not bool(info.get("is_host", false)):
		if callback.is_valid():
			callback.call(false)
		return
	var kind: String = info["kind"]
	var doc_id: String = info["doc_id"]
	var upd = {
		"is_private": make_private,
		"updated_unix": _now_unix()
	}
	var p_http = HTTPRequest.new()
	p_http.timeout = 6.0
	add_child(p_http)
	p_http.request_completed.connect(func(_r2: int, c2: int, _h2: PackedStringArray, _b2: PackedByteArray):
		p_http.queue_free()
		var ok = (c2 >= 200 and c2 < 300)
		if ok:
			if kind == "PVP":
				room_is_private = make_private
			elif kind == "COOP":
				coop_state["is_private"] = make_private
			elif kind == "TOURNEY":
				tourney_state["is_private"] = make_private
			room_moderation_updated.emit(kind, get_room_moderation_state(kind))
		if callback.is_valid():
			callback.call(ok)
	)
	if p_http.request(_build_doc_patch_url(doc_id, upd), _get_nocache_headers(true), HTTPClient.METHOD_PATCH, JSON.stringify({"fields": _dict_to_firestore_fields(upd)})) != OK:
		p_http.queue_free()
		if callback.is_valid():
			callback.call(false)

func _extract_room_unix(doc: Dictionary, d: Dictionary) -> int:
	var u = int(d.get("updated_unix", 0))
	if u > 0:
		return u
	var c = int(d.get("created_unix", 0))
	if c > 0:
		return c
	var update_time = str(doc.get("updateTime", "")).strip_edges()
	if not update_time.is_empty():
		var iso = update_time.split(".")[0].trim_suffix("Z")
		var pu = Time.get_unix_time_from_datetime_string(iso)
		if pu > 0:
			return int(pu)
	return 0

func fetch_all_active_rooms(callback: Callable) -> void:
	var list_url = "%s?key=%s&pageSize=100" % [BASE_ROOMS_URL, CloudSync.API_KEY]
	var http = HTTPRequest.new()
	http.timeout = 8.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, b: PackedByteArray):
		http.queue_free()
		var rooms: Array = []
		var ok = (code >= 200 and code < 300)
		if ok:
			var parsed = JSON.parse_string(b.get_string_from_utf8())
			var now_u = _now_unix()
			var my_al = GameData.profile_name if GameData else ""
			var my_em = GameData.profile_email if GameData else ""
			const MAX_ROOM_AGE_SEC: int = 1200
			if typeof(parsed) == TYPE_DICTIONARY and parsed.has("documents"):
				for doc in parsed.get("documents", []):
					if typeof(doc) != TYPE_DICTIONARY or not doc.has("fields"):
						continue
					var doc_name = str(doc.get("name", ""))
					var doc_id = doc_name.get_file()
					var d = _firestore_fields_to_dict(doc["fields"])
					if bool(d.get("is_tourney_submatch", false)):
						continue
					var u_time = _extract_room_unix(doc, d)
					if u_time <= 0 or (now_u - u_time) > MAX_ROOM_AGE_SEC:
						continue
					var st = str(d.get("status", ""))
					var is_priv = bool(d.get("is_private", false))
					var inv_em = _parse_string_array_json(d.get("invited_emails_json", "[]"))
					var inv_al = _parse_string_array_json(d.get("invited_aliases_json", "[]"))
					var kicked = _parse_string_array_json(d.get("kicked_users_json", "[]"))
					var t_em = str(d.get("target_friend_email", ""))
					var t_al = str(d.get("target_friend_alias", ""))

					var entry: Dictionary = {}
					if doc_id.begins_with("TRN_") or str(d.get("room_type", "")) == "TOURNEY":
						if not (st in ["TOURNEY_LOBBY", "TOURNEY_ACTIVE"]):
							continue
						var t_code = str(d.get("tourney_code", doc_id.trim_prefix("TRN_"))).strip_edges().to_upper()
						if t_code.length() != 4:
							continue
						var raw_pl = JSON.parse_string(str(d.get("players_json", "[]")))
						var p_cnt = raw_pl.size() if typeof(raw_pl) == TYPE_ARRAY else 1
						var h_name = str(d.get("owner_name", d.get("host_name", "Host")))
						var h_email = str(d.get("host_email", ""))
						var open_slot = (st == "TOURNEY_LOBBY" and p_cnt < GameData.ONLINE_TOURNEY_MAX_PLAYERS)
						entry = {
							"doc_id": doc_id,
							"code": t_code,
							"room_type": "TOURNEY",
							"mode_label_en": "🏆 Online Tourney (8P)",
							"mode_label_es": "🏆 Torneo Online (8J)",
							"host_name": h_name,
							"host_email": h_email,
							"is_private": is_priv,
							"status": st,
							"players_count": p_cnt,
							"max_players": GameData.ONLINE_TOURNEY_MAX_PLAYERS,
							"has_open_slot": open_slot,
							"adventure_id": "",
							"difficulty": "",
							"updated_unix": u_time
						}
					elif doc_id.begins_with("COOP-") or str(d.get("room_type", "")) == "COOP":
						if st in ["CLOSED", "COOP_VICTORY"] or bool(d.get("host_left", false)):
							continue
						if not (st in ["COOP_CAMP", "COOP_BATTLE"]):
							continue
						var c_code = str(d.get("code", doc_id.trim_prefix("COOP-"))).strip_edges().to_upper()
						if c_code.length() < 3:
							continue
						var g_name = str(d.get("guest_name", "")).strip_edges()
						var p_cnt = 1 + (0 if g_name.is_empty() else 1)
						var adv_id = str(d.get("adventure_id", "team_rocket"))
						var diff_id = GameData.normalize_difficulty(str(d.get("difficulty", "NORMAL")))
						var adv_en = "Team Rocket Raid" if adv_id == "team_rocket" else "Duo League"
						var adv_es = "Asalto Team Rocket" if adv_id == "team_rocket" else "Liga de Dúos"
						var d_en = GameData.get_difficulty_label(diff_id, false)
						var d_es = GameData.get_difficulty_label(diff_id, true)
						var h_name = str(d.get("host_name", "Host"))
						var h_email = str(d.get("host_email", ""))
						var open_slot = (st == "COOP_CAMP" and g_name.is_empty())
						entry = {
							"doc_id": doc_id,
							"code": c_code,
							"room_type": "COOP",
							"mode_label_en": "🤝 Co-op 2v2 • %s (%s)" % [adv_en, d_en],
							"mode_label_es": "🤝 Co-op 2v2 • %s (%s)" % [adv_es, d_es],
							"host_name": h_name,
							"host_email": h_email,
							"is_private": is_priv,
							"status": st,
							"players_count": p_cnt,
							"max_players": 2,
							"has_open_slot": open_slot,
							"adventure_id": adv_id,
							"difficulty": diff_id,
							"updated_unix": u_time
						}
					else:
						if not (st in ["WAITING", "GUEST_JOINED", "READY", "IN_BATTLE"]):
							continue
						var r_code = str(d.get("room_code", doc_id)).strip_edges().to_upper()
						if r_code.length() != 4:
							continue
						var g_name = str(d.get("guest_name", "")).strip_edges()
						var p_cnt = 1 + (0 if g_name.is_empty() else 1)
						var h_name = str(d.get("host_name", "Host"))
						var h_email = str(d.get("host_email", ""))
						var open_slot = (st == "WAITING" and g_name.is_empty())
						entry = {
							"doc_id": doc_id,
							"code": r_code,
							"room_type": "PVP",
							"mode_label_en": "⚔️ PvP 1v1 Duel",
							"mode_label_es": "⚔️ Duelo PvP 1v1",
							"host_name": h_name,
							"host_email": h_email,
							"is_private": is_priv,
							"status": st,
							"players_count": p_cnt,
							"max_players": 2,
							"has_open_slot": open_slot,
							"adventure_id": "",
							"difficulty": "",
							"updated_unix": u_time
						}

					if entry.is_empty():
						continue
					var jcheck = can_user_join_room(
						is_priv,
						str(entry["host_email"]),
						str(entry["host_name"]),
						inv_em,
						inv_al,
						t_em,
						t_al,
						kicked,
						my_al,
						my_em
					)
					var my_em_l = _normalize_user_key(my_em)
					var my_al_l = _normalize_user_key(my_al)
					var h_em_l = _normalize_user_key(str(entry["host_email"]))
					var h_al_l = _normalize_user_key(str(entry["host_name"]))
					var is_mine = (not my_em_l.is_empty() and my_em_l == h_em_l) \
						or (my_em_l.is_empty() and h_em_l.is_empty() and not my_al_l.is_empty() and my_al_l != "trainer" and my_al_l == h_al_l)
					var is_invited_me = is_priv and (not is_mine) and bool(jcheck.get("allowed", false))
					entry["is_mine"] = is_mine
					entry["is_invited_me"] = is_invited_me
					entry["is_kicked_me"] = (str(jcheck.get("reason_code", "")) == "KICKED")
					entry["can_join"] = bool(entry["has_open_slot"]) and bool(jcheck.get("allowed", false)) and (not is_mine)
					entry["join_reason_en"] = str(jcheck.get("reason_en", ""))
					entry["join_reason_es"] = str(jcheck.get("reason_es", ""))
					rooms.append(entry)

			rooms.sort_custom(func(a: Dictionary, b2: Dictionary):
				var a_pri = (3 if bool(a.get("is_invited_me", false)) else (2 if bool(a.get("can_join", false)) else 1))
				var b_pri = (3 if bool(b2.get("is_invited_me", false)) else (2 if bool(b2.get("can_join", false)) else 1))
				if a_pri != b_pri:
					return a_pri > b_pri
				return int(a.get("updated_unix", 0)) > int(b2.get("updated_unix", 0))
			)
		if callback.is_valid():
			callback.call(ok, rooms)
	)
	var err = http.request(list_url, _get_nocache_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()
		if callback.is_valid():
			callback.call(false, [])
