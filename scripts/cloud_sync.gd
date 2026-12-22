extends Node

signal cloud_save_completed(success: bool, message: String)
signal cloud_load_completed(success: bool, data: Dictionary, message: String)
signal google_oauth_completed(success: bool, email: String, display_name: String, error_msg: String)

const PROJECT_ID: String = "pokemon-battle-frontier-4add7"
const API_KEY: String = "AIzaSyDDe8OAmIP6vAF1iScuSb0Wo35X3o60-Bg"
const FIRESTORE_BASE_URL: String = "https://firestore.googleapis.com/v1/projects/" + PROJECT_ID + "/databases/(default)/documents/trainers"

var is_saving: bool = false
var is_loading: bool = false
var last_cloud_sync_time: String = ""
var _pending_save_request: Dictionary = {}

var _auth_server: TCPServer = null
var _auth_server_port: int = 8910
var _is_waiting_for_oauth: bool = false
var _oauth_timeout_timer: float = 0.0

var _is_waiting_for_web_oauth: bool = false
var _is_waiting_for_cloud_handshake: bool = false
var _handshake_session_id: String = ""
var _handshake_poll_timer: float = 0.0
var _handshake_http: HTTPRequest = null

var _leaderboard_cache: Array[Dictionary] = []
var _leaderboard_cache_msec: int = 0
const LEADERBOARD_CACHE_TTL_MS: int = 30000

func _get_nocache_headers(content_type_json: bool = false) -> PackedStringArray:
	var hdrs = [
		"Cache-Control: no-cache, no-store, must-revalidate",
		"Pragma: no-cache"
	]
	if content_type_json:
		hdrs.append("Content-Type: application/json")
	return PackedStringArray(hdrs)

# Sanitiza el nombre o correo para que sea un ID de documento válido en Firestore
func sanitize_account_key(raw_key: String) -> String:
	var clean = raw_key.strip_edges().to_lower()
	clean = clean.replace("@", "_at_")
	clean = clean.replace(".", "_")
	clean = clean.replace(" ", "_")
	clean = clean.replace("/", "_")
	clean = clean.replace("#", "_")
	clean = clean.replace("+", "_plus_")
	clean = clean.replace("-", "_")
	if clean.is_empty():
		clean = "trainer_guest"
	return clean

# Parsea y normaliza un documento de Firestore a un save_dict de GameData,
# garantizando que un alias personalizado nunca sea sobreescrito por "Trainer".
func parse_trainer_doc_to_save_data(fields: Dictionary) -> Dictionary:
	var save_data: Dictionary = {}
	if fields.has("save_json"):
		var raw_save = str(fields["save_json"].get("stringValue", ""))
		var parsed_save = JSON.parse_string(raw_save)
		if typeof(parsed_save) == TYPE_DICTIONARY:
			save_data = parsed_save
			
	if not save_data.has("profile") or typeof(save_data["profile"]) != TYPE_DICTIONARY:
		save_data["profile"] = {}
		
	# Extraer alias de campos raíz de Firestore (preferir trainer_alias, luego trainer_name)
	var root_alias = ""
	if fields.has("trainer_alias"):
		root_alias = str(fields["trainer_alias"].get("stringValue", "")).strip_edges()
	if root_alias.is_empty() and fields.has("trainer_name"):
		root_alias = str(fields["trainer_name"].get("stringValue", "")).strip_edges()
		
	# Alias existente en save_json
	var existing_alias = str(save_data["profile"].get("trainer_alias", save_data["profile"].get("name", ""))).strip_edges()
	
	# Decisión sobre el alias final: priorizar nombres reales diferentes de "Trainer"
	var final_alias = "Trainer"
	if existing_alias != "" and existing_alias != "Trainer":
		final_alias = existing_alias
	elif root_alias != "" and root_alias != "Trainer":
		final_alias = root_alias
	elif existing_alias != "":
		final_alias = existing_alias
	elif root_alias != "":
		final_alias = root_alias
		
	save_data["profile"]["trainer_alias"] = final_alias
	save_data["profile"]["name"] = final_alias
	
	# Extraer email y profile_id de la raíz si no estuvieran en save_json
	var root_email = str(fields.get("email", {}).get("stringValue", "")).strip_edges()
	if not root_email.is_empty():
		save_data["profile"]["email"] = root_email
	var root_id = str(fields.get("profile_id", {}).get("stringValue", "")).strip_edges()
	if not root_id.is_empty():
		save_data["profile"]["id"] = root_id
	var root_updated = str(fields.get("last_activity_at", fields.get("updated_at", {})).get("stringValue", "")).strip_edges()
	if not root_updated.is_empty():
		save_data["profile"]["last_activity_at"] = root_updated
	if fields.has("last_active_unix"):
		var root_unix = int(fields["last_active_unix"].get("integerValue", 0))
		var existing_unix = int(save_data["profile"].get("last_active_unix", 0))
		if root_unix > existing_unix:
			save_data["profile"]["last_active_unix"] = root_unix
		
	# Extraer oro de la raíz si existe
	if fields.has("gold"):
		var root_gold = int(fields["gold"].get("integerValue", 0))
		if not save_data.has("economy"):
			save_data["economy"] = {}
		save_data["economy"]["gold"] = root_gold
		if not save_data.has("campaign"):
			save_data["campaign"] = {}
		save_data["campaign"]["gold"] = root_gold
		if not save_data.has("adventure"):
			save_data["adventure"] = {}
		save_data["adventure"]["gold"] = root_gold
		
	# Extraer completed_episodes de campos raíz de Firestore si existen
	var root_eps: Array[int] = []
	if fields.has("completed_episodes"):
		var vals = fields["completed_episodes"].get("arrayValue", {}).get("values", [])
		for v in vals:
			if v.has("integerValue"):
				root_eps.append(int(v["integerValue"]))
			elif v.has("stringValue"):
				root_eps.append(int(v["stringValue"]))
				
	if not save_data.has("adventure"):
		save_data["adventure"] = {}
		
	if not root_eps.is_empty():
		save_data["adventure"]["completed_episodes"] = root_eps
	elif save_data["adventure"].has("completed_episodes"):
		var raw_ce = save_data["adventure"]["completed_episodes"]
		var normalized_ce: Array[int] = []
		if typeof(raw_ce) == TYPE_ARRAY:
			for item in raw_ce:
				normalized_ce.append(int(item))
		save_data["adventure"]["completed_episodes"] = normalized_ce
		
	return save_data

# --- FIREBASE AUTHENTICATION (EMAIL & VERIFICATION) ---
const FIREBASE_AUTH_SIGNUP_URL: String = "https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=" + API_KEY
const FIREBASE_AUTH_SEND_OOB_URL: String = "https://identitytoolkit.googleapis.com/v1/accounts:sendOobCode?key=" + API_KEY
const FIREBASE_AUTH_LOOKUP_URL: String = "https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=" + API_KEY
const FIREBASE_AUTH_SIGNIN_URL: String = "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=" + API_KEY

func firebase_auth_sign_up(email: String, password: String, callback: Callable) -> void:
	var http = HTTPRequest.new()
	http.timeout = 10.0
	add_child(http)
	var payload = {
		"email": email.strip_edges(),
		"password": password,
		"returnSecureToken": true
	}
	var headers = _get_nocache_headers(true)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, body: PackedByteArray):
		http.queue_free()
		var resp_text = body.get_string_from_utf8()
		var parsed = JSON.parse_string(resp_text)
		if code >= 200 and code < 300 and typeof(parsed) == TYPE_DICTIONARY:
			var id_token = str(parsed.get("idToken", ""))
			callback.call(true, id_token, "")
		else:
			var err_msg = "Registration failed."
			if typeof(parsed) == TYPE_DICTIONARY and parsed.has("error"):
				var raw_err = str(parsed["error"].get("message", ""))
				if raw_err.contains("EMAIL_EXISTS"):
					err_msg = "An account with this email already exists."
				elif raw_err.contains("INVALID_EMAIL"):
					err_msg = "The email address is invalid."
				elif raw_err.contains("WEAK_PASSWORD"):
					err_msg = "Password should be at least 6 characters."
				else:
					err_msg = raw_err
			callback.call(false, "", err_msg)
	)
	http.request(FIREBASE_AUTH_SIGNUP_URL, headers, HTTPClient.METHOD_POST, JSON.stringify(payload))

func firebase_auth_send_verification_email(id_token: String, callback: Callable) -> void:
	var http = HTTPRequest.new()
	http.timeout = 10.0
	add_child(http)
	var payload = {
		"requestType": "VERIFY_EMAIL",
		"idToken": id_token
	}
	var headers = _get_nocache_headers(true)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, body: PackedByteArray):
		http.queue_free()
		var resp_text = body.get_string_from_utf8()
		var parsed = JSON.parse_string(resp_text)
		if code >= 200 and code < 300:
			callback.call(true, "")
		else:
			var err_msg = "Could not send verification email."
			if typeof(parsed) == TYPE_DICTIONARY and parsed.has("error"):
				err_msg = str(parsed["error"].get("message", err_msg))
			callback.call(false, err_msg)
	)
	http.request(FIREBASE_AUTH_SEND_OOB_URL, headers, HTTPClient.METHOD_POST, JSON.stringify(payload))

func firebase_auth_check_verified(id_token: String, callback: Callable) -> void:
	var http = HTTPRequest.new()
	http.timeout = 10.0
	add_child(http)
	var payload = {
		"idToken": id_token
	}
	var headers = _get_nocache_headers(true)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, body: PackedByteArray):
		http.queue_free()
		var resp_text = body.get_string_from_utf8()
		var parsed = JSON.parse_string(resp_text)
		if code >= 200 and code < 300 and typeof(parsed) == TYPE_DICTIONARY and parsed.has("users"):
			var users_arr = parsed["users"]
			if users_arr.size() > 0:
				var is_v = bool(users_arr[0].get("emailVerified", false))
				callback.call(true, is_v, "")
				return
		callback.call(false, false, "Could not verify email status.")
	)
	http.request(FIREBASE_AUTH_LOOKUP_URL, headers, HTTPClient.METHOD_POST, JSON.stringify(payload))

func firebase_auth_sign_in(email: String, password: String, callback: Callable) -> void:
	var http = HTTPRequest.new()
	http.timeout = 10.0
	add_child(http)
	var payload = {
		"email": email.strip_edges(),
		"password": password,
		"returnSecureToken": true
	}
	var headers = _get_nocache_headers(true)
	http.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, body: PackedByteArray):
		http.queue_free()
		var resp_text = body.get_string_from_utf8()
		var parsed = JSON.parse_string(resp_text)
		if code >= 200 and code < 300 and typeof(parsed) == TYPE_DICTIONARY:
			var id_token = str(parsed.get("idToken", ""))
			callback.call(true, id_token, "")
		else:
			var err_msg = "Sign-in failed."
			if typeof(parsed) == TYPE_DICTIONARY and parsed.has("error"):
				var raw_err = str(parsed["error"].get("message", ""))
				if raw_err.contains("INVALID_LOGIN_CREDENTIALS") or raw_err.contains("EMAIL_NOT_FOUND") or raw_err.contains("INVALID_PASSWORD"):
					err_msg = "Invalid email or password."
				else:
					err_msg = raw_err
			callback.call(false, "", err_msg)
	)
	http.request(FIREBASE_AUTH_SIGNIN_URL, headers, HTTPClient.METHOD_POST, JSON.stringify(payload))

# Comprueba si una cuenta ya existe en Firestore sin sobreescribir datos
func check_account_exists(account_key: String, callback: Callable) -> void:
	var doc_id = sanitize_account_key(account_key)
	var url = "%s/%s?key=%s" % [FIRESTORE_BASE_URL, doc_id, API_KEY]
	var headers = _get_nocache_headers()
	
	var http = HTTPRequest.new()
	http.timeout = 10.0
	add_child(http)
	
	http.request_completed.connect(func(result: int, response_code: int, _resp_headers: PackedStringArray, resp_body: PackedByteArray):
		http.queue_free()
		if response_code == 200:
			var resp_text = resp_body.get_string_from_utf8()
			var parsed = JSON.parse_string(resp_text)
			var save_data: Dictionary = {}
			if typeof(parsed) == TYPE_DICTIONARY and parsed.has("fields"):
				var fields = parsed.get("fields", {})
				save_data = parse_trainer_doc_to_save_data(fields)
			if callback.is_valid():
				callback.call(true, save_data, "")
		elif response_code == 404:
			_check_account_exists_fallback(account_key, callback)
		else:
			var err_msg = "Error HTTP %d" % response_code
			if result != HTTPRequest.RESULT_SUCCESS:
				err_msg = "Connection failed (Code %d)" % result
			if callback.is_valid():
				callback.call(false, {}, err_msg)
	)
	
	var err = http.request(url, headers, HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()
		if callback.is_valid():
			callback.call(false, {}, "Request failed to initialize (Error %d)" % err)

func _check_account_exists_fallback(account_key: String, callback: Callable) -> void:
	var clean_query = account_key.strip_edges().to_lower()
	var search_url = "%s?key=%s&pageSize=50" % [FIRESTORE_BASE_URL, API_KEY]
	var http_search = HTTPRequest.new()
	http_search.timeout = 10.0
	add_child(http_search)
	
	http_search.request_completed.connect(func(_res: int, code: int, _hdrs: PackedStringArray, body: PackedByteArray):
		http_search.queue_free()
		if code >= 200 and code < 300:
			var txt = body.get_string_from_utf8()
			var parsed = JSON.parse_string(txt)
			if typeof(parsed) == TYPE_DICTIONARY and parsed.has("documents"):
				var docs = parsed.get("documents", [])
				for doc in docs:
					if typeof(doc) != TYPE_DICTIONARY or not doc.has("fields"):
						continue
					var fields = doc["fields"]
					var t_email = str(fields.get("email", {}).get("stringValue", "")).to_lower()
					var t_alias = str(fields.get("trainer_alias", fields.get("trainer_name", {})).get("stringValue", "")).to_lower()
					var t_id = str(fields.get("profile_id", {}).get("stringValue", "")).to_lower()
					
					var raw_without_gmail = clean_query.trim_suffix("@gmail.com")
					var match_found = false
					if t_email == clean_query or t_alias == clean_query or t_id == clean_query or t_alias == raw_without_gmail:
						match_found = true
					elif not clean_query.contains("@") and (t_email.begins_with(clean_query + "@") or t_alias == clean_query):
						match_found = true
						
					if match_found:
						var save_data = parse_trainer_doc_to_save_data(fields)
						if callback.is_valid():
							callback.call(true, save_data, "")
						return
		if callback.is_valid():
			callback.call(false, {}, "")
	)
	var err = http_search.request(search_url, _get_nocache_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		http_search.queue_free()
		if callback.is_valid():
			callback.call(false, {}, "")

# Guarda un perfil completo en Google Cloud Firestore
func save_profile_to_cloud(account_key: String, save_dict: Dictionary, callback: Callable = Callable()) -> void:
	if is_saving:
		_pending_save_request = {
			"account_key": account_key,
			"save_dict": save_dict,
			"callback": callback
		}
		print("[CloudSync] Cloud save currently in flight; queued updated state for: %s" % account_key)
		return
		
	var doc_id = sanitize_account_key(account_key)
	var url = "%s/%s?key=%s" % [FIRESTORE_BASE_URL, doc_id, API_KEY]
	
	var now_iso = Time.get_datetime_string_from_system(true)
	var now_unix = int(Time.get_unix_time_from_system())
	# Clonar save_dict para limpiar colas puramente locales de UI (como pending_notifications)
	# antes de persistir en Firestore y evitar que salten popups repetidos en otro dispositivo.
	var cloud_save_dict: Dictionary = save_dict.duplicate(true)
	if cloud_save_dict.has("achievements") and typeof(cloud_save_dict["achievements"]) == TYPE_DICTIONARY:
		cloud_save_dict["achievements"]["pending_notifications"] = []
	if cloud_save_dict.has("profile") and typeof(cloud_save_dict["profile"]) == TYPE_DICTIONARY:
		var p_unix = int(cloud_save_dict["profile"].get("last_active_unix", 0))
		if p_unix <= 0:
			cloud_save_dict["profile"]["last_active_unix"] = now_unix
	var json_str = JSON.stringify(cloud_save_dict)
	var prof = cloud_save_dict.get("profile", {})
	var p_name = str(prof.get("trainer_alias", prof.get("name", ""))).strip_edges()
	if p_name.is_empty() or p_name == "Trainer":
		if GameData and not GameData.profile_name.is_empty() and GameData.profile_name != "Trainer":
			p_name = GameData.profile_name
		else:
			p_name = "Trainer"
	var p_email = str(prof.get("email", ""))
	if p_email.is_empty() and account_key.contains("@"):
		p_email = account_key
	var p_id = str(prof.get("id", "PKMN-000000"))
	var diamonds = int(cloud_save_dict.get("economy", {}).get("diamonds", 0))
	var candies = int(cloud_save_dict.get("economy", {}).get("rare_candies", 0))
	var gold = int(cloud_save_dict.get("economy", {}).get("gold", cloud_save_dict.get("campaign", {}).get("gold", 0)))
	
	var comp_eps = cloud_save_dict.get("adventure", {}).get("completed_episodes", [])
	var eps_array_vals: Array = []
	if typeof(comp_eps) == TYPE_ARRAY:
		for ep in comp_eps:
			eps_array_vals.append({ "integerValue": int(ep) })

	var lb_entry = GameData.extract_leaderboard_entry_from_save_dict(cloud_save_dict, doc_id)

	var payload = {
		"fields": {
			"email": { "stringValue": p_email },
			"trainer_alias": { "stringValue": p_name },
			"trainer_name": { "stringValue": p_name },
			"profile_id": { "stringValue": p_id },
			"avatar": { "stringValue": str(lb_entry.get("avatar", "leaf")) },
			"diamonds": { "integerValue": diamonds },
			"rare_candies": { "integerValue": candies },
			"gold": { "integerValue": gold },
			"completed_episodes": { "arrayValue": { "values": eps_array_vals } },
			"frontier_score": { "integerValue": int(lb_entry.get("frontier_score", 0)) },
			"pokedex_count": { "integerValue": int(lb_entry.get("pokedex_count", 0)) },
			"legendary_count": { "integerValue": int(lb_entry.get("legendary_count", 0)) },
			"maxed_lines": { "integerValue": int(lb_entry.get("maxed_lines", 0)) },
			"upgrade_levels": { "integerValue": int(lb_entry.get("upgrade_levels", 0)) },
			"battles_won": { "integerValue": int(lb_entry.get("battles_won", 0)) },
			"battles_total": { "integerValue": int(lb_entry.get("battles_total", 0)) },
			"win_rate_x10": { "integerValue": int(lb_entry.get("win_rate_x10", 0)) },
			"stadium_wins": { "integerValue": int(lb_entry.get("stadium_wins", 0)) },
			"championships_won": { "integerValue": int(lb_entry.get("championships_won", 0)) },
			"episodes_cleared": { "integerValue": int(lb_entry.get("episodes_cleared", 0)) },
			"master_episodes": { "integerValue": int(lb_entry.get("master_episodes", 0)) },
			"tournaments_won": { "integerValue": int(lb_entry.get("tournaments_won", 0)) },
			"coop_clears": { "integerValue": int(lb_entry.get("coop_clears", 0)) },
			"coop_battles_won": { "integerValue": int(lb_entry.get("coop_battles_won", 0)) },
			"achievements_count": { "integerValue": int(lb_entry.get("achievements_count", 0)) },
			"no_item_wins": { "integerValue": int(lb_entry.get("no_item_wins", 0)) },
			"hard_wins": { "integerValue": int(lb_entry.get("hard_wins", 0)) },
			"pvp_wins": { "integerValue": int(lb_entry.get("pvp_wins", 0)) },
			"pvp_total": { "integerValue": int(lb_entry.get("pvp_total", 0)) },
			"pvp_win_rate_x10": { "integerValue": int(lb_entry.get("pvp_win_rate_x10", 0)) },
			"save_json": { "stringValue": json_str },
			"updated_at": { "stringValue": now_iso },
			"last_activity_at": { "stringValue": now_iso },
			"last_active_unix": { "integerValue": now_unix }
		}
	}
	
	var body = JSON.stringify(payload)
	var headers = _get_nocache_headers(true)
	
	var http = HTTPRequest.new()
	http.timeout = 10.0
	add_child(http)
	is_saving = true
	
	http.request_completed.connect(func(result: int, response_code: int, _resp_headers: PackedStringArray, resp_body: PackedByteArray):
		is_saving = false
		http.queue_free()
		
		var success = (response_code >= 200 and response_code < 300)
		var msg = ""
		if success:
			last_cloud_sync_time = Time.get_time_string_from_system()
			msg = "Saved successfully to Google Cloud at %s" % last_cloud_sync_time
			print("[CloudSync] ✅ %s (Doc: %s, Alias: %s)" % [msg, doc_id, p_name])
		else:
			var resp_text = resp_body.get_string_from_utf8()
			msg = "Error %d connecting to Google Cloud." % response_code
			print("[CloudSync] ❌ Failed to save to cloud: Code %d: %s" % [response_code, resp_text])
			
		cloud_save_completed.emit(success, msg)
		if callback.is_valid():
			callback.call(success, msg)
			
		if not _pending_save_request.is_empty():
			var pending = _pending_save_request.duplicate()
			_pending_save_request.clear()
			save_profile_to_cloud(pending["account_key"], pending["save_dict"], pending.get("callback", Callable()))
	)
	
	var err = http.request(url, headers, HTTPClient.METHOD_PATCH, body)
	if err != OK:
		is_saving = false
		http.queue_free()
		var msg = "Failed to initiate HTTP request to Google Cloud (Error %d)" % err
		cloud_save_completed.emit(false, msg)
		if callback.is_valid():
			callback.call(false, msg)

# Descarga un perfil desde Google Cloud Firestore
func load_profile_from_cloud(account_key: String, callback: Callable = Callable()) -> void:
	if is_loading:
		if callback.is_valid():
			callback.call(false, {}, "Cloud load already in progress.")
		return
		
	var doc_id = sanitize_account_key(account_key)
	var url = "%s/%s?key=%s" % [FIRESTORE_BASE_URL, doc_id, API_KEY]
	var headers = _get_nocache_headers()
	
	var http = HTTPRequest.new()
	http.timeout = 10.0
	add_child(http)
	is_loading = true
	
	http.request_completed.connect(func(result: int, response_code: int, _resp_headers: PackedStringArray, resp_body: PackedByteArray):
		is_loading = false
		http.queue_free()
		
		if response_code == 200:
			var resp_text = resp_body.get_string_from_utf8()
			var parsed = JSON.parse_string(resp_text)
			if typeof(parsed) == TYPE_DICTIONARY and parsed.has("fields"):
				var fields = parsed.get("fields", {})
				var save_data = parse_trainer_doc_to_save_data(fields)
				last_cloud_sync_time = Time.get_time_string_from_system()
				print("[CloudSync] ✅ Successfully loaded profile from Google Cloud for: ", doc_id, " (Alias: %s)" % save_data["profile"]["name"])
				cloud_load_completed.emit(true, save_data, "Profile loaded from Google Cloud!")
				if callback.is_valid():
					callback.call(true, save_data, "Success")
				return
			
			cloud_load_completed.emit(false, {}, "Invalid data format received from Google Cloud.")
			if callback.is_valid():
				callback.call(false, {}, "Invalid data format.")
		elif response_code == 404:
			# Si no se encontró por ID directo, intentar fallback de búsqueda por alias o email
			_try_search_fallback_on_404(account_key, callback)
		else:
			var resp_text = resp_body.get_string_from_utf8()
			var msg = "Error %d loading from Google Cloud." % response_code
			if response_code == 0 or result != HTTPRequest.RESULT_SUCCESS:
				msg = "Could not reach Google Cloud (Result %d, Code %d). Please check internet connection." % [result, response_code]
			print("[CloudSync] ❌ %s: %s" % [msg, resp_text])
			cloud_load_completed.emit(false, {}, msg)
			if callback.is_valid():
				callback.call(false, {}, msg)
	)
	
	var err = http.request(url, headers, HTTPClient.METHOD_GET)
	if err != OK:
		is_loading = false
		http.queue_free()
		var msg = "Failed to send request to Google Cloud (Error %d)" % err
		cloud_load_completed.emit(false, {}, msg)
		if callback.is_valid():
			callback.call(false, {}, msg)

# Fallback inteligente: si la clave directa da 404, busca en la colección por alias o correo parcial
func _try_search_fallback_on_404(account_key: String, callback: Callable) -> void:
	var clean_query = account_key.strip_edges().to_lower()
	var search_url = "%s?key=%s&pageSize=50" % [FIRESTORE_BASE_URL, API_KEY]
	var http_search = HTTPRequest.new()
	http_search.timeout = 15.0
	add_child(http_search)
	
	http_search.request_completed.connect(func(_res: int, code: int, _hdrs: PackedStringArray, body: PackedByteArray):
		http_search.queue_free()
		if code >= 200 and code < 300:
			var txt = body.get_string_from_utf8()
			var parsed = JSON.parse_string(txt)
			if typeof(parsed) == TYPE_DICTIONARY and parsed.has("documents"):
				var docs = parsed.get("documents", [])
				for doc in docs:
					if typeof(doc) != TYPE_DICTIONARY or not doc.has("fields"):
						continue
					var fields = doc["fields"]
					var t_email = str(fields.get("email", {}).get("stringValue", "")).to_lower()
					var t_alias = str(fields.get("trainer_alias", fields.get("trainer_name", {})).get("stringValue", "")).to_lower()
					var t_id = str(fields.get("profile_id", {}).get("stringValue", "")).to_lower()
					
					var raw_without_gmail = clean_query.trim_suffix("@gmail.com")
					var match_found = false
					if t_email == clean_query or t_alias == clean_query or t_id == clean_query or t_alias == raw_without_gmail:
						match_found = true
					elif not clean_query.contains("@") and (t_email.begins_with(clean_query + "@") or t_alias == clean_query):
						match_found = true
						
					if match_found:
						var save_data = parse_trainer_doc_to_save_data(fields)
						last_cloud_sync_time = Time.get_time_string_from_system()
						print("[CloudSync] ✅ Fallback search found profile for '%s' (Email: %s, Alias: %s)" % [account_key, save_data["profile"]["email"], save_data["profile"]["name"]])
						cloud_load_completed.emit(true, save_data, "Profile loaded from Google Cloud!")
						if callback.is_valid():
							callback.call(true, save_data, "Success")
						return
		# Si tras la búsqueda exhaustiva no existe
		var msg = "Google Account or Trainer '%s' not found in Google Cloud." % account_key
		print("[CloudSync] ⚠️ %s" % msg)
		cloud_load_completed.emit(false, {}, msg)
		if callback.is_valid():
			callback.call(false, {}, msg)
	)
	var err = http_search.request(search_url, _get_nocache_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		http_search.queue_free()
		var msg = "Google Account '%s' not found in Google Cloud." % account_key
		cloud_load_completed.emit(false, {}, msg)
		if callback.is_valid():
			callback.call(false, {}, msg)

# Elimina un documento de perfil en Google Cloud Firestore
func delete_cloud_profile(account_key: String, callback: Callable = Callable()) -> void:
	var doc_id = sanitize_account_key(account_key)
	var url = "%s/%s?key=%s" % [FIRESTORE_BASE_URL, doc_id, API_KEY]
	var http = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(func(_r, _c, _h, _b):
		http.queue_free()
		if callback.is_valid():
			callback.call()
	)
	http.request(url, _get_nocache_headers(), HTTPClient.METHOD_DELETE)

# Consulta pública de un perfil para que amigos o rivales puedan inspeccionar su perfil y showcase sin interferir con la sesión
func fetch_public_trainer_profile(account_key: String, callback: Callable) -> void:
	var clean_key = account_key.strip_edges()
	if clean_key.is_empty():
		if callback.is_valid():
			callback.call(false, {}, "Empty account key provided.")
		return
		
	var doc_id = sanitize_account_key(clean_key)
	var url = "%s/%s?key=%s" % [FIRESTORE_BASE_URL, doc_id, API_KEY]
	var http = HTTPRequest.new()
	http.timeout = 8.0
	add_child(http)
	
	http.request_completed.connect(func(_res: int, code: int, _hdrs: PackedStringArray, body: PackedByteArray):
		http.queue_free()
		if code == 200:
			var txt = body.get_string_from_utf8()
			var parsed = JSON.parse_string(txt)
			if typeof(parsed) == TYPE_DICTIONARY and parsed.has("fields"):
				var save_data = parse_trainer_doc_to_save_data(parsed["fields"])
				if callback.is_valid():
					callback.call(true, save_data, "")
				return
		elif code == 404:
			# Fallback: buscar en colección por correo, alias o profile_id
			_fetch_public_fallback_search(clean_key, callback)
			return
			
		if callback.is_valid():
			callback.call(false, {}, "Could not load trainer profile (HTTP %d)." % code)
	)
	var err = http.request(url, _get_nocache_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()
		if callback.is_valid():
			callback.call(false, {}, "HTTP error %d initiating request." % err)

func _fetch_public_fallback_search(query_key: String, callback: Callable) -> void:
	var clean_query = query_key.strip_edges().to_lower()
	var search_url = "%s?key=%s&pageSize=50" % [FIRESTORE_BASE_URL, API_KEY]
	var http_search = HTTPRequest.new()
	http_search.timeout = 10.0
	add_child(http_search)
	
	http_search.request_completed.connect(func(_res: int, code: int, _hdrs: PackedStringArray, body: PackedByteArray):
		http_search.queue_free()
		if code >= 200 and code < 300:
			var txt = body.get_string_from_utf8()
			var parsed = JSON.parse_string(txt)
			if typeof(parsed) == TYPE_DICTIONARY and parsed.has("documents"):
				var docs = parsed.get("documents", [])
				for doc in docs:
					if typeof(doc) != TYPE_DICTIONARY or not doc.has("fields"):
						continue
					var fields = doc["fields"]
					var t_email = str(fields.get("email", {}).get("stringValue", "")).to_lower()
					var t_alias = str(fields.get("trainer_alias", fields.get("trainer_name", {})).get("stringValue", "")).to_lower()
					var t_id = str(fields.get("profile_id", {}).get("stringValue", "")).to_lower()
					
					var match_found = false
					if t_email == clean_query or t_alias == clean_query or t_id == clean_query:
						match_found = true
					elif clean_query.contains("@") and t_email == clean_query:
						match_found = true
					elif not clean_query.contains("@") and (t_email.begins_with(clean_query + "@") or t_alias == clean_query):
						match_found = true
						
					if match_found:
						var save_data = parse_trainer_doc_to_save_data(fields)
						if callback.is_valid():
							callback.call(true, save_data, "")
						return
		if callback.is_valid():
			callback.call(false, {}, "Trainer not found in Google Cloud.")
	)
	var err = http_search.request(search_url, _get_nocache_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		http_search.queue_free()
		if callback.is_valid():
			callback.call(false, {}, "Search request failed.")

# Guarda automáticamente el perfil actual si tiene cuenta de nube activa
func sync_current_profile_to_cloud(callback: Callable = Callable()) -> void:
	if not GameData:
		return
	if not GameData.profile_auth_provider.begins_with("Google"):
		return
	var key = GameData.profile_email
	if key.is_empty():
		key = GameData.profile_cloud_key
	if key.is_empty():
		key = GameData.profile_name
	if key.is_empty():
		return
	var save_dict = GameData.get_save_dict()
	save_profile_to_cloud(key, save_dict, callback)

# Busca entrenadores en Firestore por correo, alias o ID
func search_trainers(query_text: String, callback: Callable) -> void:
	var clean_query = query_text.strip_edges().to_lower()
	var url = "%s?key=%s&pageSize=50" % [FIRESTORE_BASE_URL, API_KEY]
	var headers = _get_nocache_headers()
	
	var http = HTTPRequest.new()
	add_child(http)
	
	http.request_completed.connect(func(result: int, response_code: int, _resp_headers: PackedStringArray, resp_body: PackedByteArray):
		http.queue_free()
		
		if response_code >= 200 and response_code < 300:
			var resp_text = resp_body.get_string_from_utf8()
			var parsed = JSON.parse_string(resp_text)
			var results: Array = []
			
			if typeof(parsed) == TYPE_DICTIONARY and parsed.has("documents"):
				var docs = parsed.get("documents", [])
				var my_email = GameData.profile_email.strip_edges().to_lower() if GameData else ""
				var my_id = GameData.profile_id.strip_edges().to_lower() if GameData else ""
				var my_alias = GameData.profile_name.strip_edges().to_lower() if GameData else ""
				
				for doc in docs:
					if typeof(doc) != TYPE_DICTIONARY or not doc.has("fields"):
						continue
					var f = doc["fields"]
					var t_email = str(f.get("email", {}).get("stringValue", "")).strip_edges()
					var t_alias = str(f.get("trainer_alias", f.get("trainer_name", {})).get("stringValue", "")).strip_edges()
					var t_id = str(f.get("profile_id", {}).get("stringValue", "")).strip_edges()
					var t_diamonds = int(f.get("diamonds", {}).get("integerValue", 0))
					
					# Si los datos raíz están incompletos o son genéricos, inspeccionar save_json
					if (t_alias.is_empty() or t_alias == "Trainer" or t_email.is_empty() or t_id.is_empty()) and f.has("save_json"):
						var raw_s = str(f["save_json"].get("stringValue", ""))
						var p_s = JSON.parse_string(raw_s)
						if typeof(p_s) == TYPE_DICTIONARY and p_s.has("profile"):
							var p_prof = p_s["profile"]
							if t_alias.is_empty() or t_alias == "Trainer":
								var inner_alias = str(p_prof.get("trainer_alias", p_prof.get("name", ""))).strip_edges()
								if not inner_alias.is_empty() and inner_alias != "Trainer":
									t_alias = inner_alias
							if t_email.is_empty():
								t_email = str(p_prof.get("email", "")).strip_edges()
							if t_id.is_empty():
								t_id = str(p_prof.get("id", "")).strip_edges()
					if t_alias.is_empty():
						t_alias = "Trainer"
						
					var is_self = false
					if not my_email.is_empty() and t_email.to_lower() == my_email:
						is_self = true
					elif not my_id.is_empty() and t_id.to_lower() == my_id:
						is_self = true
					elif not my_alias.is_empty() and my_alias != "trainer" and t_alias.to_lower() == my_alias:
						is_self = true
						
					# Filtrar por query
					var match_found = false
					if clean_query.is_empty():
						match_found = true
					else:
						if t_email.to_lower().contains(clean_query):
							match_found = true
						elif t_alias.to_lower().contains(clean_query):
							match_found = true
						elif t_id.to_lower().contains(clean_query):
							match_found = true
							
					# Detectar si este entrenador ha agregado al jugador local como amigo
					var has_added_me = false
					if not is_self and (not my_email.is_empty() or not my_id.is_empty() or not my_alias.is_empty()):
						if f.has("save_json"):
							var raw_s_fr = str(f["save_json"].get("stringValue", ""))
							if not raw_s_fr.is_empty():
								var p_s_fr = JSON.parse_string(raw_s_fr)
								if typeof(p_s_fr) == TYPE_DICTIONARY and p_s_fr.has("friends"):
									var fr_arr = p_s_fr.get("friends", [])
									if typeof(fr_arr) == TYPE_ARRAY:
										for fr in fr_arr:
											if typeof(fr) == TYPE_DICTIONARY:
												var fe = str(fr.get("email", "")).strip_edges().to_lower()
												var fi = str(fr.get("id", "")).strip_edges().to_lower()
												var fa = str(fr.get("alias", "")).strip_edges().to_lower()
												if not my_email.is_empty() and fe == my_email:
													has_added_me = true
													break
												elif not my_id.is_empty() and fi == my_id:
													has_added_me = true
													break
												elif not my_alias.is_empty() and my_alias != "trainer" and fa == my_alias:
													has_added_me = true
													break
							
					var t_updated = str(f.get("last_activity_at", f.get("updated_at", {})).get("stringValue", "")).strip_edges()
					var t_comp_eps: Array[int] = []
					if f.has("completed_episodes"):
						var vals = f["completed_episodes"].get("arrayValue", {}).get("values", [])
						for v in vals:
							if v.has("integerValue"):
								t_comp_eps.append(int(v["integerValue"]))
					elif f.has("save_json"):
						var raw_s_eps = str(f["save_json"].get("stringValue", ""))
						if not raw_s_eps.is_empty():
							var p_s_eps = JSON.parse_string(raw_s_eps)
							if typeof(p_s_eps) == TYPE_DICTIONARY and p_s_eps.has("adventure"):
								var eps_list = p_s_eps["adventure"].get("completed_episodes", [])
								if typeof(eps_list) == TYPE_ARRAY:
									for ep in eps_list:
										t_comp_eps.append(int(ep))

					if match_found:
						results.append({
							"alias": t_alias,
							"email": t_email,
							"id": t_id,
							"diamonds": t_diamonds,
							"last_activity_at": t_updated,
							"is_self": is_self,
							"has_added_you": has_added_me,
							"completed_episodes": t_comp_eps
						})
						
			if callback.is_valid():
				callback.call(true, results, "Success")
		else:
			if callback.is_valid():
				callback.call(false, [], "Error %d connecting to Google Cloud." % response_code)
	)
	
	var err = http.request(url, headers, HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()
		if callback.is_valid():
			callback.call(false, [], "Failed to initiate search request.")

# Consulta entrenadores que te han agregado como amigo en Google Cloud
func fetch_incoming_friend_additions(callback: Callable) -> void:
	var url = "%s?key=%s&pageSize=50" % [FIRESTORE_BASE_URL, API_KEY]
	var headers = _get_nocache_headers()
	
	var http = HTTPRequest.new()
	add_child(http)
	
	http.request_completed.connect(func(result: int, response_code: int, _resp_headers: PackedStringArray, resp_body: PackedByteArray):
		http.queue_free()
		
		if response_code >= 200 and response_code < 300:
			var resp_text = resp_body.get_string_from_utf8()
			var parsed = JSON.parse_string(resp_text)
			var incoming: Array = []
			
			if typeof(parsed) == TYPE_DICTIONARY and parsed.has("documents"):
				var docs = parsed.get("documents", [])
				var my_email = GameData.profile_email.strip_edges().to_lower() if GameData else ""
				var my_id = GameData.profile_id.strip_edges().to_lower() if GameData else ""
				var my_alias = GameData.profile_name.strip_edges().to_lower() if GameData else ""
				
				var updated_friends_activity = false
				for doc in docs:
					if typeof(doc) != TYPE_DICTIONARY or not doc.has("fields"):
						continue
					var f = doc["fields"]
					var t_email = str(f.get("email", {}).get("stringValue", "")).strip_edges()
					var t_alias = str(f.get("trainer_alias", f.get("trainer_name", {})).get("stringValue", "")).strip_edges()
					var t_id = str(f.get("profile_id", {}).get("stringValue", "")).strip_edges()
					var t_updated = str(f.get("last_activity_at", f.get("updated_at", {})).get("stringValue", "")).strip_edges()
					
					# Actualizar actividad de amigos existentes en GameData
					if GameData and not t_updated.is_empty():
						for fr in GameData.player_friends:
							if typeof(fr) == TYPE_DICTIONARY:
								var fe = str(fr.get("email", "")).strip_edges().to_lower()
								var fi = str(fr.get("id", "")).strip_edges().to_lower()
								var fa = str(fr.get("alias", "")).strip_edges().to_lower()
								if (not t_email.is_empty() and fe == t_email.to_lower()) \
								   or (not t_id.is_empty() and fi == t_id.to_lower()) \
								   or (not t_alias.is_empty() and fa != "trainer" and fa == t_alias.to_lower()):
									if fr.get("last_activity_at", "") != t_updated:
										fr["last_activity_at"] = t_updated
										updated_friends_activity = true
					
					var is_self = false
					if not my_email.is_empty() and t_email.to_lower() == my_email:
						is_self = true
					elif not my_id.is_empty() and t_id.to_lower() == my_id:
						is_self = true
					elif not my_alias.is_empty() and my_alias != "trainer" and t_alias.to_lower() == my_alias:
						is_self = true
					if is_self:
						continue
						
					var is_already = false
					if GameData:
						is_already = GameData.is_friend(t_email) or GameData.is_friend(t_id) or GameData.is_friend(t_alias)
					if is_already:
						continue
						
					var has_added_me = false
					if f.has("save_json"):
						var raw_s = str(f["save_json"].get("stringValue", ""))
						if not raw_s.is_empty():
							var p_s = JSON.parse_string(raw_s)
							if typeof(p_s) == TYPE_DICTIONARY and p_s.has("friends"):
								var fr_list = p_s.get("friends", [])
								if typeof(fr_list) == TYPE_ARRAY:
									for fr in fr_list:
										if typeof(fr) == TYPE_DICTIONARY:
											var fe = str(fr.get("email", "")).strip_edges().to_lower()
											var fi = str(fr.get("id", "")).strip_edges().to_lower()
											var fa = str(fr.get("alias", "")).strip_edges().to_lower()
											if not my_email.is_empty() and fe == my_email:
												has_added_me = true
												break
											elif not my_id.is_empty() and fi == my_id:
												has_added_me = true
												break
											elif not my_alias.is_empty() and my_alias != "trainer" and fa == my_alias:
												has_added_me = true
												break
					if has_added_me:
						incoming.append({
							"alias": t_alias if not t_alias.is_empty() else "Trainer",
							"email": t_email,
							"id": t_id,
							"last_activity_at": t_updated
						})
				if updated_friends_activity:
					GameData.save_profile()
					GameData.friends_updated.emit()
			if callback.is_valid():
				callback.call(true, incoming, "Success")
		else:
			if callback.is_valid():
				callback.call(false, [], "Error fetching incoming friends")
	)
	
	var err = http.request(url, headers, HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()
		if callback.is_valid():
			callback.call(false, [], "Failed to initiate incoming friends request.")

# ==============================================================================
#  LEADERBOARD (GLOBAL & FRIENDS RANKINGS FROM FIRESTORE TRAINERS)
# ==============================================================================
func _fs_int(fields: Dictionary, key: String, fallback: int = 0) -> int:
	if fields.has(key) and fields[key] is Dictionary:
		if fields[key].has("integerValue"):
			return int(fields[key]["integerValue"])
		if fields[key].has("doubleValue"):
			return int(fields[key]["doubleValue"])
	return fallback

func _fs_str(fields: Dictionary, key: String, fallback: String = "") -> String:
	if fields.has(key) and fields[key] is Dictionary and fields[key].has("stringValue"):
		return str(fields[key]["stringValue"]).strip_edges()
	return fallback

func _parse_trainer_doc_to_leaderboard_entry(doc: Dictionary) -> Dictionary:
	if typeof(doc) != TYPE_DICTIONARY or not doc.has("fields"):
		return {}
	var fields: Dictionary = doc["fields"]
	var doc_id = str(doc.get("name", "")).get_file()
	if fields.has("frontier_score") and fields["frontier_score"] is Dictionary:
		var alias = _fs_str(fields, "trainer_alias", _fs_str(fields, "trainer_name", "Trainer"))
		if alias.is_empty():
			alias = "Trainer"
		var b_won = _fs_int(fields, "battles_won", 0)
		var b_tot = maxi(b_won, _fs_int(fields, "battles_total", 0))
		var wr_x10 = _fs_int(fields, "win_rate_x10", int(round((float(b_won) / float(b_tot)) * 1000.0)) if b_tot > 0 else 0)
		var pvp_w = _fs_int(fields, "pvp_wins", 0)
		var pvp_t = maxi(pvp_w, _fs_int(fields, "pvp_total", 0))
		var pvp_wr_x10 = _fs_int(fields, "pvp_win_rate_x10", int(round((float(pvp_w) / float(pvp_t)) * 1000.0)) if pvp_t > 0 else 0)
		var e := {
			"doc_id": doc_id,
			"trainer_alias": alias,
			"profile_id": _fs_str(fields, "profile_id", ""),
			"email": _fs_str(fields, "email", "").to_lower(),
			"avatar": _fs_str(fields, "avatar", "leaf"),
			"pokedex_count": _fs_int(fields, "pokedex_count", 0),
			"legendary_count": _fs_int(fields, "legendary_count", 0),
			"maxed_lines": _fs_int(fields, "maxed_lines", 0),
			"upgrade_levels": _fs_int(fields, "upgrade_levels", 0),
			"battles_won": b_won,
			"battles_total": b_tot,
			"win_rate_x10": wr_x10,
			"stadium_wins": _fs_int(fields, "stadium_wins", 0),
			"championships_won": _fs_int(fields, "championships_won", 0),
			"episodes_cleared": _fs_int(fields, "episodes_cleared", 0),
			"master_episodes": _fs_int(fields, "master_episodes", 0),
			"tournaments_won": _fs_int(fields, "tournaments_won", 0),
			"coop_clears": _fs_int(fields, "coop_clears", 0),
			"coop_battles_won": _fs_int(fields, "coop_battles_won", 0),
			"achievements_count": _fs_int(fields, "achievements_count", 0),
			"no_item_wins": _fs_int(fields, "no_item_wins", 0),
			"hard_wins": _fs_int(fields, "hard_wins", 0),
			"pvp_wins": pvp_w,
			"pvp_total": pvp_t,
			"pvp_win_rate_x10": pvp_wr_x10,
			"last_active_unix": _fs_int(fields, "last_active_unix", 0),
			"is_self": false
		}
		e["frontier_score"] = GameData.compute_frontier_score(e)
		return e
	# Legacy trainer doc (pre-v0.9.4): compute full leaderboard entry from save_json
	var save_data = parse_trainer_doc_to_save_data(fields)
	if save_data.is_empty():
		return {}
	var legacy_e = GameData.extract_leaderboard_entry_from_save_dict(save_data, doc_id)
	legacy_e["is_self"] = false
	if int(legacy_e.get("last_active_unix", 0)) <= 0:
		legacy_e["last_active_unix"] = _fs_int(fields, "last_active_unix", 0)
	return legacy_e

func _merge_self_into_leaderboard(entries: Array[Dictionary]) -> Array[Dictionary]:
	var my_entry = GameData.get_my_leaderboard_entry()
	var my_email = str(my_entry.get("email", "")).strip_edges().to_lower()
	var my_pid = str(my_entry.get("profile_id", "")).strip_edges().to_lower()
	var my_doc = sanitize_account_key(str(my_entry.get("doc_id", "")))
	var my_alias = str(my_entry.get("trainer_alias", "")).strip_edges().to_lower()
	my_entry["doc_id"] = my_doc
	var out: Array[Dictionary] = []
	var found_self = false
	for raw in entries:
		var e: Dictionary = raw.duplicate()
		var e_email = str(e.get("email", "")).strip_edges().to_lower()
		var e_pid = str(e.get("profile_id", "")).strip_edges().to_lower()
		var e_doc = str(e.get("doc_id", "")).strip_edges().to_lower()
		var e_alias = str(e.get("trainer_alias", "")).strip_edges().to_lower()
		var matches_self = false
		if not my_email.is_empty() and e_email == my_email:
			matches_self = true
		elif not my_pid.is_empty() and e_pid == my_pid:
			matches_self = true
		elif not my_doc.is_empty() and e_doc == my_doc:
			matches_self = true
		elif not my_alias.is_empty() and my_alias != "trainer" and e_alias == my_alias:
			matches_self = true
		if matches_self:
			if not found_self:
				out.append(my_entry)
				found_self = true
		else:
			e["is_self"] = false
			out.append(e)
	if not found_self:
		out.append(my_entry)
	return out

func fetch_leaderboard(callback: Callable, force_refresh: bool = false) -> void:
	var now_ms = Time.get_ticks_msec()
	if not force_refresh and not _leaderboard_cache.is_empty() and (now_ms - _leaderboard_cache_msec) < LEADERBOARD_CACHE_TTL_MS:
		var merged_cached = _merge_self_into_leaderboard(_leaderboard_cache)
		if callback.is_valid():
			callback.call(true, merged_cached, "")
		return

	var url = "%s?key=%s&pageSize=200" % [FIRESTORE_BASE_URL, API_KEY]
	var http = HTTPRequest.new()
	http.timeout = 12.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _hdrs: PackedStringArray, body: PackedByteArray):
		http.queue_free()
		if code >= 200 and code < 300:
			var parsed = JSON.parse_string(body.get_string_from_utf8())
			var by_key: Dictionary = {}
			if typeof(parsed) == TYPE_DICTIONARY and parsed.has("documents"):
				for doc in parsed.get("documents", []):
					var e = _parse_trainer_doc_to_leaderboard_entry(doc)
					if e.is_empty():
						continue
					var alias_l = str(e.get("trainer_alias", "Trainer")).strip_edges().to_lower()
					var f_score = int(e.get("frontier_score", 0))
					var b_tot = int(e.get("battles_total", 0))
					var pk_cnt = int(e.get("pokedex_count", 0))
					# Omit empty untouched default Trainer stubs
					if alias_l == "trainer" and b_tot <= 0 and pk_cnt <= 4 and f_score <= 30:
						continue
					var dedup_k = str(e.get("email", "")).strip_edges().to_lower()
					if dedup_k.is_empty():
						dedup_k = str(e.get("profile_id", "")).strip_edges().to_lower()
					if dedup_k.is_empty():
						dedup_k = str(e.get("doc_id", "")).strip_edges().to_lower()
					if dedup_k.is_empty():
						dedup_k = alias_l
					if not by_key.has(dedup_k) or int(e.get("frontier_score", 0)) > int(by_key[dedup_k].get("frontier_score", 0)):
						by_key[dedup_k] = e
			var fresh_list: Array[Dictionary] = []
			for k in by_key.keys():
				fresh_list.append(by_key[k])
			_leaderboard_cache = fresh_list
			_leaderboard_cache_msec = Time.get_ticks_msec()
			var final_list = _merge_self_into_leaderboard(fresh_list)
			if callback.is_valid():
				callback.call(true, final_list, "")
		else:
			var fallback_list: Array[Dictionary] = [GameData.get_my_leaderboard_entry()]
			if callback.is_valid():
				callback.call(false, fallback_list, "HTTP %d" % code)
	)
	var err = http.request(url, _get_nocache_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()
		var fallback_list: Array[Dictionary] = [GameData.get_my_leaderboard_entry()]
		if callback.is_valid():
			callback.call(false, fallback_list, "Request error %d" % err)

func _parse_firestore_room_unix(doc: Dictionary, fields: Dictionary) -> int:
	if fields.has("updated_unix") and fields["updated_unix"].has("integerValue"):
		var u = int(fields["updated_unix"]["integerValue"])
		if u > 0:
			return u
	if fields.has("created_unix") and fields["created_unix"].has("integerValue"):
		var c = int(fields["created_unix"]["integerValue"])
		if c > 0:
			return c
	var update_time = str(doc.get("updateTime", "")).strip_edges()
	if not update_time.is_empty():
		var iso = update_time.split(".")[0].trim_suffix("Z")
		var parsed_u = Time.get_unix_time_from_datetime_string(iso)
		if parsed_u > 0:
			return int(parsed_u)
	return 0

# Consulta salas activas de amigos o retos directos (filtrando salas obsoletas y ordenando por más reciente)
func fetch_friend_rooms(friends_list: Array, my_email: String, callback: Callable) -> void:
	var url = "https://firestore.googleapis.com/v1/projects/%s/databases/(default)/documents/rooms?key=%s&pageSize=100" % [PROJECT_ID, API_KEY]
	var headers = _get_nocache_headers()
	
	var http = HTTPRequest.new()
	add_child(http)
	
	http.request_completed.connect(func(result: int, response_code: int, _resp_headers: PackedStringArray, resp_body: PackedByteArray):
		http.queue_free()
		
		if response_code >= 200 and response_code < 300:
			var resp_text = resp_body.get_string_from_utf8()
			var parsed = JSON.parse_string(resp_text)
			var direct_invites: Array = []
			var friend_rooms: Array = []
			
			if typeof(parsed) == TYPE_DICTIONARY and parsed.has("documents"):
				var docs = parsed.get("documents", [])
				var clean_my_email = my_email.strip_edges().to_lower()
				var clean_my_alias = GameData.profile_name.strip_edges().to_lower() if GameData else ""
				var now_unix = int(Time.get_unix_time_from_system())
				const MAX_WAITING_ROOM_AGE_SEC: int = 900 # 15 minutos máximo para evitar salas fantasma
				
				# Conjuntos de amigos para búsqueda rápida (email y alias)
				var friend_emails = []
				var friend_aliases = []
				for fr in friends_list:
					if typeof(fr) == TYPE_DICTIONARY:
						var fe = str(fr.get("email", "")).strip_edges().to_lower()
						if not fe.is_empty():
							friend_emails.append(fe)
						var fa = str(fr.get("alias", "")).strip_edges().to_lower()
						if not fa.is_empty() and fa != "trainer":
							friend_aliases.append(fa)
							
				for doc in docs:
					if typeof(doc) != TYPE_DICTIONARY or not doc.has("fields"):
						continue
					var doc_id = str(doc.get("name", "")).get_file()
					var f = doc["fields"]
					if bool(f.get("is_tourney_submatch", {}).get("booleanValue", false)):
						continue
					var status = str(f.get("status", {}).get("stringValue", ""))
					var r_type = "PVP"
					var r_code = ""
					var h_name = ""
					var adv_id = ""
					var diff_id = ""
					if doc_id.begins_with("TRN_") or str(f.get("room_type", {}).get("stringValue", "")) == "TOURNEY":
						if status != "TOURNEY_LOBBY":
							continue
						r_type = "TOURNEY"
						r_code = str(f.get("tourney_code", {}).get("stringValue", doc_id.trim_prefix("TRN_"))).strip_edges().to_upper()
						h_name = str(f.get("owner_name", {}).get("stringValue", f.get("host_name", {}).get("stringValue", "Host"))).strip_edges()
					elif doc_id.begins_with("COOP-") or str(f.get("room_type", {}).get("stringValue", "")) == "COOP":
						if status != "COOP_CAMP" or bool(f.get("host_left", {}).get("booleanValue", false)):
							continue
						if not str(f.get("guest_name", {}).get("stringValue", "")).strip_edges().is_empty():
							continue
						r_type = "COOP"
						r_code = str(f.get("code", {}).get("stringValue", doc_id.trim_prefix("COOP-"))).strip_edges().to_upper()
						h_name = str(f.get("host_name", {}).get("stringValue", "Host")).strip_edges()
						adv_id = str(f.get("adventure_id", {}).get("stringValue", "team_rocket"))
						diff_id = str(f.get("difficulty", {}).get("stringValue", "NORMAL"))
					else:
						if status != "WAITING":
							continue
						r_type = "PVP"
						r_code = str(f.get("room_code", {}).get("stringValue", doc_id)).strip_edges().to_upper()
						h_name = str(f.get("host_name", {}).get("stringValue", "Host")).strip_edges()

					if r_code.length() < 3:
						continue
					var room_unix = _parse_firestore_room_unix(doc, f)
					if room_unix <= 0 or (now_unix - room_unix) > MAX_WAITING_ROOM_AGE_SEC:
						continue
						
					var h_email = str(f.get("host_email", {}).get("stringValue", "")).strip_edges()
					var target_email = str(f.get("target_friend_email", {}).get("stringValue", "")).strip_edges().to_lower()
					var target_alias = str(f.get("target_friend_alias", {}).get("stringValue", "")).strip_edges()
					var is_priv = bool(f.get("is_private", {}).get("booleanValue", false))
					var h_email_low = h_email.to_lower()
					var h_name_low = h_name.to_lower()

					# Check invited_emails_json & invited_aliases_json too (private rooms & multi-invites)
					var inv_emails_raw = JSON.parse_string(str(f.get("invited_emails_json", {}).get("stringValue", "[]")))
					var inv_aliases_raw = JSON.parse_string(str(f.get("invited_aliases_json", {}).get("stringValue", "[]")))
					var in_inv_list = false
					if typeof(inv_emails_raw) == TYPE_ARRAY and not clean_my_email.is_empty():
						for ie in inv_emails_raw:
							if str(ie).strip_edges().to_lower() == clean_my_email:
								in_inv_list = true
								break
					if not in_inv_list and typeof(inv_aliases_raw) == TYPE_ARRAY and not clean_my_alias.is_empty() and clean_my_alias != "trainer":
						for ia in inv_aliases_raw:
							if str(ia).strip_edges().to_lower() == clean_my_alias:
								in_inv_list = true
								break
					
					# Ignorar salas creadas por uno mismo
					if not clean_my_email.is_empty() and h_email_low == clean_my_email:
						continue
					
					var info = {
						"room_code": r_code,
						"room_type": r_type,
						"is_private": is_priv,
						"adventure_id": adv_id,
						"difficulty": diff_id,
						"host_name": h_name,
						"host_email": h_email,
						"target_email": target_email,
						"target_alias": target_alias,
						"room_unix": room_unix
					}
					
					# ¿Es un reto directo / invitación privada dirigido a mí?
					var is_direct_for_me = in_inv_list \
						or (not clean_my_email.is_empty() and target_email == clean_my_email) \
						or (not clean_my_alias.is_empty() and clean_my_alias != "trainer" and target_alias.to_lower() == clean_my_alias)
					# ¿Es una sala pública creada por alguno de mis amigos?
					var is_by_friend = (not is_priv) and ((not h_email_low.is_empty() and h_email_low in friend_emails) \
						or (not h_name_low.is_empty() and h_name_low != "trainer" and h_name_low in friend_aliases))
					
					if is_direct_for_me:
						direct_invites.append(info)
					if is_by_friend:
						friend_rooms.append(info)
				
				# Ordenar por fecha de creación/actualización descendente (la sala MÁS RECIENTE primero)
				direct_invites.sort_custom(func(a, b): return int(a.get("room_unix", 0)) > int(b.get("room_unix", 0)))
				friend_rooms.sort_custom(func(a, b): return int(a.get("room_unix", 0)) > int(b.get("room_unix", 0)))
						
			if callback.is_valid():
				callback.call(true, {
					"direct_invites": direct_invites,
					"friend_rooms": friend_rooms
				}, "Success")
		else:
			if callback.is_valid():
				callback.call(false, { "direct_invites": [], "friend_rooms": [] }, "Failed to fetch friend rooms")
	)
	
	var err = http.request(url, headers, HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()
		if callback.is_valid():
			callback.call(false, { "direct_invites": [], "friend_rooms": [] }, "HTTP Request Error")

# --- GOOGLE OAUTH FLOW (WEB POPUP / CLOUD HANDSHAKE / LOCAL SERVER) ---

func _process(delta: float) -> void:
	# 1. Flujo Web (Popup de Firebase Auth mediante JavaScriptBridge)
	if _is_waiting_for_web_oauth:
		_oauth_timeout_timer -= delta
		if _oauth_timeout_timer <= 0.0:
			_is_waiting_for_web_oauth = false
			google_oauth_completed.emit(false, "", "", "Tiempo de espera agotado al conectar con Google.")
			return
			
		if ClassDB.class_exists("JavaScriptBridge"):
			var raw_status = JavaScriptBridge.eval("window.getFirebaseAuthStatus ? window.getFirebaseAuthStatus() : ''")
			if raw_status != null and typeof(raw_status) == TYPE_STRING and not str(raw_status).is_empty():
				var parsed = JSON.parse_string(str(raw_status))
				if typeof(parsed) == TYPE_DICTIONARY:
					var state = str(parsed.get("state", "idle"))
					if state == "success":
						_is_waiting_for_web_oauth = false
						var email = str(parsed.get("email", ""))
						var user_name = str(parsed.get("name", ""))
						JavaScriptBridge.eval("window.firebaseAuthStatus = { state: 'idle', email: '', name: '', uid: '', error: '' }")
						google_oauth_completed.emit(true, email, user_name, "")
						return
					elif state == "error":
						_is_waiting_for_web_oauth = false
						var err_msg = str(parsed.get("error", "Error al autenticar con Google."))
						JavaScriptBridge.eval("window.firebaseAuthStatus = { state: 'idle', email: '', name: '', uid: '', error: '' }")
						google_oauth_completed.emit(false, "", "", err_msg)
						return
		return

	# 2. Flujo Cloud Handshake (Mobile APK / Fallback universal)
	if _is_waiting_for_cloud_handshake:
		_oauth_timeout_timer -= delta
		if _oauth_timeout_timer <= 0.0:
			_stop_cloud_handshake()
			google_oauth_completed.emit(false, "", "", "Tiempo de espera agotado. Puedes reintentar o ingresar manualmente.")
			return
			
		_handshake_poll_timer -= delta
		if _handshake_poll_timer <= 0.0:
			_handshake_poll_timer = 1.2
			_poll_handshake_session()
		return

	# 3. Flujo Loopback Server (PC Desktop)
	if _is_waiting_for_oauth and _auth_server != null:
		_oauth_timeout_timer -= delta
		if _oauth_timeout_timer <= 0.0:
			stop_google_oauth_server()
			google_oauth_completed.emit(false, "", "", "Tiempo de espera agotado. Puedes reintentar o usar inicio manual.")
			return
			
		if _auth_server.is_connection_available():
			var peer: StreamPeerTCP = _auth_server.take_connection()
			if peer:
				_handle_auth_client_connection(peer)

func start_google_oauth_flow() -> bool:
	stop_google_oauth_server()
	
	# Plataforma Web: Popup directo de Firebase Auth en el navegador
	if OS.has_feature("web"):
		if ClassDB.class_exists("JavaScriptBridge"):
			_is_waiting_for_web_oauth = true
			_oauth_timeout_timer = 120.0
			JavaScriptBridge.eval("if (window.loginWithGoogleWeb) { window.loginWithGoogleWeb(); }")
			return true
		return false
		
	# Plataforma Móvil (Android APK / iOS): Cloud Handshake con navegador del sistema
	if OS.has_feature("mobile"):
		return _start_cloud_handshake_oauth()
		
	# Plataforma PC Windows / Linux / macOS: Intentar TCPServer loopback
	_auth_server = TCPServer.new()
	var port = 8910
	var err = ERR_UNAVAILABLE
	for p in range(8910, 8920):
		err = _auth_server.listen(p, "127.0.0.1")
		if err == OK:
			port = p
			break
			
	if err != OK:
		print("[CloudSync] Puerto local ocupado, recurriendo a Cloud Handshake...")
		return _start_cloud_handshake_oauth()
		
	_auth_server_port = port
	_is_waiting_for_oauth = true
	_oauth_timeout_timer = 120.0
	
	var auth_url = "http://localhost:%d/" % _auth_server_port
	print("[CloudSync] 🌐 Abriendo navegador para Google OAuth en: ", auth_url)
	OS.shell_open(auth_url)
	return true

func _start_cloud_handshake_oauth() -> bool:
	_stop_cloud_handshake()
	_handshake_session_id = "sess_%d_%d" % [int(Time.get_unix_time_from_system()), randi() % 900000 + 100000]
	_is_waiting_for_cloud_handshake = true
	_oauth_timeout_timer = 120.0
	_handshake_poll_timer = 0.5
	
	var auth_url = "https://yodef.github.io/PKMN-Battle-Frontier/auth.html?session=%s" % _handshake_session_id
	print("[CloudSync] 🌐 Abriendo navegador para Cloud Handshake OAuth en: ", auth_url)
	OS.shell_open(auth_url)
	return true

func _stop_cloud_handshake() -> void:
	_is_waiting_for_cloud_handshake = false
	if _handshake_http:
		_handshake_http.queue_free()
		_handshake_http = null

func _poll_handshake_session() -> void:
	if _handshake_http != null:
		return
		
	var url = "https://firestore.googleapis.com/v1/projects/%s/databases/(default)/documents/auth_sessions/%s?key=%s" % [PROJECT_ID, _handshake_session_id, API_KEY]
	_handshake_http = HTTPRequest.new()
	_handshake_http.timeout = 5.0
	add_child(_handshake_http)
	
	_handshake_http.request_completed.connect(func(_res: int, code: int, _hdrs: PackedStringArray, body: PackedByteArray):
		if _handshake_http:
			_handshake_http.queue_free()
			_handshake_http = null
			
		if not _is_waiting_for_cloud_handshake:
			return
			
		if code == 200:
			var txt = body.get_string_from_utf8()
			var parsed = JSON.parse_string(txt)
			if typeof(parsed) == TYPE_DICTIONARY and parsed.has("fields"):
				var fields = parsed.get("fields", {})
				var email = str(fields.get("email", {}).get("stringValue", ""))
				var user_name = str(fields.get("name", {}).get("stringValue", ""))
				if not email.is_empty():
					print("[CloudSync] ✅ Cloud Handshake exitoso para: %s (%s)" % [user_name, email])
					var session_to_delete = _handshake_session_id
					_stop_cloud_handshake()
					_delete_cloud_session(session_to_delete)
					google_oauth_completed.emit(true, email, user_name, "")
	)
	var err = _handshake_http.request(url, _get_nocache_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		if _handshake_http:
			_handshake_http.queue_free()
			_handshake_http = null

func _delete_cloud_session(session_id: String) -> void:
	var del_http = HTTPRequest.new()
	del_http.timeout = 5.0
	add_child(del_http)
	del_http.request_completed.connect(func(_r, _c, _h, _b): del_http.queue_free())
	var del_url = "https://firestore.googleapis.com/v1/projects/%s/databases/(default)/documents/auth_sessions/%s?key=%s" % [PROJECT_ID, session_id, API_KEY]
	del_http.request(del_url, _get_nocache_headers(), HTTPClient.METHOD_DELETE)

func stop_google_oauth_server() -> void:
	_is_waiting_for_oauth = false
	_is_waiting_for_web_oauth = false
	_stop_cloud_handshake()
	if _auth_server:
		_auth_server.stop()
		_auth_server = null

func _handle_auth_client_connection(peer: StreamPeerTCP) -> void:
	peer.poll()
	var bytes_avail = peer.get_available_bytes()
	var attempts = 0
	while bytes_avail == 0 and attempts < 20:
		OS.delay_msec(10)
		peer.poll()
		bytes_avail = peer.get_available_bytes()
		attempts += 1
		
	if bytes_avail == 0:
		print("[CloudSync Auth] Client connected but sent 0 bytes.")
		peer.disconnect_from_host()
		return
		
	var req_text = peer.get_utf8_string(bytes_avail)
	var first_line = req_text.split("\r\n")[0]
	print("[CloudSync Auth] Received HTTP Request: ", first_line)
	var tokens = first_line.split(" ")
	if tokens.size() < 2:
		peer.disconnect_from_host()
		return
		
	var path_and_query = tokens[1]
	
	if path_and_query == "/" or path_and_query.begins_with("/?"):
		var html = _get_oauth_html_content()
		var html_bytes = html.to_utf8_buffer()
		var resp = "HTTP/1.1 200 OK\r\n"
		resp += "Content-Type: text/html; charset=UTF-8\r\n"
		resp += "Content-Length: %d\r\n" % html_bytes.size()
		resp += "Access-Control-Allow-Origin: *\r\n"
		resp += "Connection: close\r\n\r\n"
		peer.put_data(resp.to_utf8_buffer())
		peer.put_data(html_bytes)
		peer.disconnect_from_host()
		
	elif path_and_query.begins_with("/callback"):
		var email = ""
		var display_name = ""
		var uid = ""
		
		var q_idx = path_and_query.find("?")
		if q_idx != -1:
			var query_str = path_and_query.substr(q_idx + 1)
			var pairs = query_str.split("&")
			for pair in pairs:
				var kv = pair.split("=")
				if kv.size() == 2:
					var k = kv[0].uri_decode()
					var v = kv[1].uri_decode()
					if k == "email":
						email = v.strip_edges()
					elif k == "name":
						display_name = v.strip_edges()
					elif k == "uid":
						uid = v.strip_edges()
						
		var ok_json = "{\"status\":\"ok\"}"
		var ok_bytes = ok_json.to_utf8_buffer()
		var resp = "HTTP/1.1 200 OK\r\n"
		resp += "Content-Type: application/json\r\n"
		resp += "Content-Length: %d\r\n" % ok_bytes.size()
		resp += "Access-Control-Allow-Origin: *\r\n"
		resp += "Connection: close\r\n\r\n" + ok_json
		peer.put_data(resp.to_utf8_buffer())
		peer.disconnect_from_host()
		
		stop_google_oauth_server()
		if not email.is_empty():
			google_oauth_completed.emit(true, email, display_name, "")
		else:
			google_oauth_completed.emit(false, "", "", "No se recibió un correo válido de Google.")
	else:
		var resp = "HTTP/1.1 404 Not Found\r\nConnection: close\r\n\r\n"
		peer.put_data(resp.to_utf8_buffer())
		peer.disconnect_from_host()

func _get_oauth_html_content() -> String:
	return """<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Pokémon Battle Frontier - Conectar con Google</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Press+Start+2P&family=Rubik:wght@400;600;700&display=swap" rel="stylesheet">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body {
      background: radial-gradient(circle at 50% 30%, #151d2a 0%, #0a0d14 100%);
      color: #e0e6ed;
      font-family: 'Rubik', sans-serif;
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      min-height: 100vh;
      padding: 20px;
    }
    .card {
      background: rgba(18, 26, 38, 0.95);
      border: 2px solid #2a3b50;
      border-radius: 16px;
      box-shadow: 0 12px 40px rgba(0, 0, 0, 0.6), 0 0 20px rgba(78, 161, 255, 0.15);
      padding: 36px 32px;
      max-width: 440px;
      width: 100%;
      text-align: center;
      backdrop-filter: blur(10px);
    }
    .title-logo {
      font-family: 'Press Start 2P', monospace;
      font-size: 13px;
      color: #ffd700;
      text-shadow: 2px 2px 0px #000;
      margin-bottom: 12px;
      letter-spacing: 1px;
    }
    .subtitle {
      font-size: 13px;
      color: #8da2be;
      margin-bottom: 24px;
      line-height: 1.5;
    }
    .btn-google {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      gap: 12px;
      width: 100%;
      background: #ffffff;
      color: #1f1f1f;
      border: none;
      border-radius: 10px;
      padding: 14px 20px;
      font-size: 15px;
      font-weight: 600;
      font-family: 'Rubik', sans-serif;
      cursor: pointer;
      box-shadow: 0 4px 12px rgba(0,0,0,0.3);
      transition: all 0.2s ease;
    }
    .btn-google:hover {
      background: #f1f3f4;
      transform: translateY(-2px);
      box-shadow: 0 6px 16px rgba(0,0,0,0.4);
    }
    .btn-google:active {
      transform: translateY(0);
    }
    .btn-google:disabled {
      opacity: 0.6;
      cursor: not-allowed;
      transform: none;
    }
    .status-box {
      margin-top: 20px;
      font-size: 13px;
      min-height: 24px;
      color: #9cb3ce;
    }
    .footer-note {
      margin-top: 24px;
      font-size: 11px;
      color: #55687d;
    }
  </style>
  <script type="module">
    import { initializeApp } from "https://www.gstatic.com/firebasejs/10.12.0/firebase-app.js";
    import { getAuth, signInWithPopup, GoogleAuthProvider } from "https://www.gstatic.com/firebasejs/10.12.0/firebase-auth.js";

    const firebaseConfig = {
      apiKey: "AIzaSyDDe8OAmIP6vAF1iScuSb0Wo35X3o60-Bg",
      authDomain: "pokemon-battle-frontier-4add7.firebaseapp.com",
      projectId: "pokemon-battle-frontier-4add7"
    };

    const app = initializeApp(firebaseConfig);
    const auth = getAuth(app);
    const provider = new GoogleAuthProvider();
    provider.setCustomParameters({ prompt: 'select_account' });

    async function triggerGoogleLogin() {
      const btn = document.getElementById('btn-google');
      const status = document.getElementById('status-msg');
      btn.disabled = true;
      status.innerHTML = "⏳ Abriendo selector de cuenta de Google...";

      try {
        const result = await signInWithPopup(auth, provider);
        const user = result.user;
        const alias = user.displayName || user.email.split('@')[0];
        status.innerHTML = "✅ Conectado como <b>" + alias + "</b> (" + user.email + "). Sincronizando con el juego...";
        
        const callbackUrl = '/callback?email=' + encodeURIComponent(user.email) + 
                            '&name=' + encodeURIComponent(alias) + 
                            '&uid=' + encodeURIComponent(user.uid);
                            
        await fetch(callbackUrl);
        
        document.getElementById('main-card').innerHTML = 
          '<div style="font-size:48px;margin-bottom:12px;">✨</div>' +
          '<h2 style="color:#2ecc71;margin-bottom:8px;">¡Sesión Iniciada!</h2>' +
          '<p style="color:#e0e6ed;font-size:15px;margin-bottom:12px;">Bienvenido, <b>' + alias + '</b></p>' +
          '<p style="color:#8da2be;font-size:13px;margin-bottom:20px;">Tu cuenta <code>' + user.email + '</code> fue vinculada con éxito.</p>' +
          '<p style="color:#ffd700;font-size:12px;">Ya puedes cerrar esta pestaña y volver al juego Pokémon Battle Frontier.</p>';
        
        setTimeout(() => { window.close(); }, 3000);
      } catch (err) {
        console.error("Auth error:", err);
        btn.disabled = false;
        if (err.code === 'auth/popup-closed-by-user') {
          status.innerHTML = "⚠️ Cancelaste la ventana de inicio de sesión. Haz clic de nuevo para reintentar.";
        } else if (err.code === 'auth/popup-blocked') {
          status.innerHTML = "⚠️ Tu navegador bloqueó la ventana emergente. Permite ventanas emergentes o haz clic nuevamente en el botón.";
        } else {
          status.innerHTML = "❌ Error: " + err.message;
        }
      }
    }

    window.triggerGoogleLogin = triggerGoogleLogin;
  </script>
</head>
<body>
  <div class="card" id="main-card">
    <div style="font-size:36px;margin-bottom:10px;">⚡</div>
    <div class="title-logo">POKÉMON BATTLE FRONTIER</div>
    <div class="subtitle">Haz clic en el botón a continuación para elegir tu cuenta de Google y sincronizar tu partida en la nube.</div>
    <button id="btn-google" class="btn-google" onclick="triggerGoogleLogin()">
      <svg width="20" height="20" viewBox="0 0 24 24">
        <path fill="#4285F4" d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z"/>
        <path fill="#34A853" d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z"/>
        <path fill="#FBBC05" d="M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.06H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.94l2.85-2.22.81-.63z"/>
        <path fill="#EA4335" d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.06l3.66 2.84c.87-2.6 3.3-4.52 6.16-4.52z"/>
      </svg>
      Continuar con Google
    </button>
    <div class="status-box" id="status-msg">Haz clic en 'Continuar con Google' arriba para conectar tu cuenta.</div>
    <div class="footer-note">Google Cloud Firestore • Cifrado seguro</div>
  </div>
</body>
</html>"""
