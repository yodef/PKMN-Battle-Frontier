class_name RoomChatUI
extends PanelContainer

## Reusable GBA-styled In-Room Text Chat + Host Moderation (Kick / Mute / Privacy / Friend Invites).
## Works across PvP 1v1 ("PVP"), Co-op 2v2 ("COOP"), and 8-Player Online Tourney ("TOURNEY").

const _UIStyle = preload("res://scripts/ui_style.gd")

var room_kind: String = "PVP" # "PVP", "COOP", "TOURNEY"

var _hdr_lbl: Label
var _privacy_btn: Button
var _invite_btn: Button
var _mod_box: VBoxContainer
var _invite_picker_panel: PanelContainer
var _invite_friends_vbox: VBoxContainer
var _invite_manual_input: LineEdit
var _chat_scroll: ScrollContainer
var _chat_rtl: RichTextLabel
var _mute_notice_lbl: Label
var _input_row: HBoxContainer
var _msg_input: LineEdit
var _send_btn: Button
var _feedback_lbl: Label

var _sending: bool = false
var _last_messages: Array = []
var _last_mod_state: Dictionary = {}

static func build_privacy_selector(initial_private: bool = false, on_changed: Callable = Callable()) -> Dictionary:
	var is_es: bool = GameData.is_spanish() if GameData else false
	var state := {"is_private": initial_private}

	var box := PanelContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.07, 0.10, 0.16, 0.95), Color("#334155"), 8, 1, 8, 6))

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 5)
	box.add_child(vb)

	var top_lbl := Label.new()
	top_lbl.add_theme_font_size_override("font_size", 11)
	top_lbl.add_theme_color_override("font_color", Color("#CBD5E1"))
	top_lbl.text = "🔐 Privacidad de la Sala:" if is_es else "🔐 Room Privacy:"
	vb.add_child(top_lbl)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	vb.add_child(row)

	var btn_pub := Button.new()
	btn_pub.name = "BtnPrivacyPublic"
	btn_pub.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_pub.custom_minimum_size = Vector2(0, 32)
	btn_pub.add_theme_font_size_override("font_size", 11)
	btn_pub.focus_mode = Control.FOCUS_NONE
	btn_pub.text = "🌐 Pública" if is_es else "🌐 Public"
	row.add_child(btn_pub)

	var btn_priv := Button.new()
	btn_priv.name = "BtnPrivacyPrivate"
	btn_priv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_priv.custom_minimum_size = Vector2(0, 32)
	btn_priv.add_theme_font_size_override("font_size", 11)
	btn_priv.focus_mode = Control.FOCUS_NONE
	btn_priv.text = "🔒 Privada" if is_es else "🔒 Private"
	row.add_child(btn_priv)

	var hint_lbl := Label.new()
	hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_lbl.add_theme_font_size_override("font_size", 10)
	hint_lbl.add_theme_color_override("font_color", Color("#94A3B8"))
	vb.add_child(hint_lbl)

	var refresh_fn := func():
		var es_now: bool = GameData.is_spanish() if GameData else false
		var priv_now: bool = bool(state["is_private"])
		top_lbl.text = "🔐 Privacidad de la Sala:" if es_now else "🔐 Room Privacy:"
		btn_pub.text = ("✅ 🌐 Pública" if not priv_now else "🌐 Pública") if es_now else ("✅ 🌐 Public" if not priv_now else "🌐 Public")
		btn_priv.text = ("✅ 🔒 Privada" if priv_now else "🔒 Privada") if es_now else ("✅ 🔒 Private" if priv_now else "🔒 Private")
		if GameData:
			GameData.apply_gba_button_style(btn_pub, Color("#1E7A46") if not priv_now else Color("#1E293B"), Color("#6EE7B7") if not priv_now else Color("#475569"))
			GameData.apply_gba_button_style(btn_priv, Color("#9A4B16") if priv_now else Color("#1E293B"), Color("#FDBA74") if priv_now else Color("#475569"))
		if priv_now:
			hint_lbl.text = "🔒 Aparece con candado en Salas Abiertas. Solo entran jugadores con invitación." if es_now else "🔒 Shown with a lock in Open Rooms. Invite required to join."
			hint_lbl.add_theme_color_override("font_color", Color("#FCD34D"))
		else:
			hint_lbl.text = "🌐 Visible en Salas Abiertas para todos. Como anfitrión podrás mutear o expulsar." if es_now else "🌐 Open to everyone in Open Rooms. As host you can mute or kick guests."
			hint_lbl.add_theme_color_override("font_color", Color("#86EFAC"))

	btn_pub.pressed.connect(func():
		if bool(state["is_private"]):
			state["is_private"] = false
			refresh_fn.call()
			if on_changed.is_valid():
				on_changed.call(false)
	)
	btn_priv.pressed.connect(func():
		if not bool(state["is_private"]):
			state["is_private"] = true
			refresh_fn.call()
			if on_changed.is_valid():
				on_changed.call(true)
	)

	refresh_fn.call()
	return {
		"root": box,
		"state": state,
		"refresh": refresh_fn,
		"set_private": func(v: bool):
			state["is_private"] = v
			refresh_fn.call()
	}

func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.06, 0.09, 0.15, 0.96), Color("#38BDF8"), 8, 1, 8, 6))
	_build_ui()
	_connect_signals()
	refresh_from_online_manager()

func _exit_tree() -> void:
	_disconnect_signals()

func configure(kind: String) -> void:
	room_kind = kind.to_upper()
	refresh_from_online_manager()

func _connect_signals() -> void:
	if OnlineManager == null:
		return
	if not OnlineManager.room_chat_updated.is_connected(_on_room_chat_updated):
		OnlineManager.room_chat_updated.connect(_on_room_chat_updated)
	if not OnlineManager.room_moderation_updated.is_connected(_on_room_moderation_updated):
		OnlineManager.room_moderation_updated.connect(_on_room_moderation_updated)

func _disconnect_signals() -> void:
	if OnlineManager == null:
		return
	if OnlineManager.room_chat_updated.is_connected(_on_room_chat_updated):
		OnlineManager.room_chat_updated.disconnect(_on_room_chat_updated)
	if OnlineManager.room_moderation_updated.is_connected(_on_room_moderation_updated):
		OnlineManager.room_moderation_updated.disconnect(_on_room_moderation_updated)

func _build_ui() -> void:
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 5)
	add_child(vb)

	# Header Row: Chat title + Privacy badge/toggle + Invite friend button
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 6)
	vb.add_child(hdr)

	_hdr_lbl = Label.new()
	_hdr_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hdr_lbl.add_theme_font_size_override("font_size", 11)
	_hdr_lbl.add_theme_color_override("font_color", Color("#7DD3FC"))
	_hdr_lbl.clip_text = true
	hdr.add_child(_hdr_lbl)

	_privacy_btn = Button.new()
	_privacy_btn.name = "BtnRoomPrivacyBadge"
	_privacy_btn.custom_minimum_size = Vector2(0, 24)
	_privacy_btn.add_theme_font_size_override("font_size", 10)
	_privacy_btn.focus_mode = Control.FOCUS_NONE
	_privacy_btn.pressed.connect(_on_toggle_privacy_pressed)
	hdr.add_child(_privacy_btn)

	_invite_btn = Button.new()
	_invite_btn.name = "BtnRoomInviteFriend"
	_invite_btn.custom_minimum_size = Vector2(0, 24)
	_invite_btn.add_theme_font_size_override("font_size", 10)
	_invite_btn.focus_mode = Control.FOCUS_NONE
	_invite_btn.visible = false
	_invite_btn.pressed.connect(_on_toggle_invite_picker)
	hdr.add_child(_invite_btn)

	# Inline Invite Picker (collapsible, Host-only)
	_invite_picker_panel = PanelContainer.new()
	_invite_picker_panel.visible = false
	_invite_picker_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_invite_picker_panel.add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.08, 0.12, 0.20, 0.98), Color("#FBBF24"), 6, 1, 6, 6))
	vb.add_child(_invite_picker_panel)

	var inv_vb := VBoxContainer.new()
	inv_vb.add_theme_constant_override("separation", 5)
	_invite_picker_panel.add_child(inv_vb)

	var manual_row := HBoxContainer.new()
	manual_row.add_theme_constant_override("separation", 5)
	inv_vb.add_child(manual_row)

	_invite_manual_input = LineEdit.new()
	_invite_manual_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_invite_manual_input.custom_minimum_size = Vector2(0, 28)
	_invite_manual_input.add_theme_font_size_override("font_size", 10)
	manual_row.add_child(_invite_manual_input)

	var btn_manual_send := Button.new()
	btn_manual_send.name = "BtnManualInviteSend"
	btn_manual_send.custom_minimum_size = Vector2(72, 28)
	btn_manual_send.add_theme_font_size_override("font_size", 10)
	btn_manual_send.focus_mode = Control.FOCUS_NONE
	btn_manual_send.text = "📩 OK"
	if GameData:
		GameData.apply_gba_button_style(btn_manual_send, Color("#1E6B42"), Color("#6EE7B7"))
	btn_manual_send.pressed.connect(_on_manual_invite_pressed)
	manual_row.add_child(btn_manual_send)

	_invite_friends_vbox = VBoxContainer.new()
	_invite_friends_vbox.add_theme_constant_override("separation", 4)
	inv_vb.add_child(_invite_friends_vbox)

	# Host Moderation Bar (connected guests with Mute / Kick buttons)
	_mod_box = VBoxContainer.new()
	_mod_box.add_theme_constant_override("separation", 4)
	_mod_box.visible = false
	vb.add_child(_mod_box)

	# Chat Messages Scroll Area
	var chat_frame := PanelContainer.new()
	chat_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chat_frame.add_theme_stylebox_override("panel", _UIStyle.flat(Color(0.03, 0.05, 0.09, 0.96), Color("#1E293B"), 6, 1, 6, 4))
	vb.add_child(chat_frame)

	_chat_scroll = ScrollContainer.new()
	_chat_scroll.custom_minimum_size = Vector2(0, 122)
	_chat_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chat_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	chat_frame.add_child(_chat_scroll)

	_chat_rtl = RichTextLabel.new()
	_chat_rtl.bbcode_enabled = true
	_chat_rtl.fit_content = true
	_chat_rtl.scroll_active = false
	_chat_rtl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chat_rtl.add_theme_font_size_override("normal_font_size", 13)
	_chat_rtl.add_theme_font_size_override("bold_font_size", 13)
	_chat_rtl.add_theme_constant_override("line_separation", 2)
	_chat_scroll.add_child(_chat_rtl)

	# Muted Notice (Guest-only when muted)
	_mute_notice_lbl = Label.new()
	_mute_notice_lbl.visible = false
	_mute_notice_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mute_notice_lbl.add_theme_font_size_override("font_size", 10)
	_mute_notice_lbl.add_theme_color_override("font_color", Color("#FCA5A5"))
	vb.add_child(_mute_notice_lbl)

	# Input Row
	_input_row = HBoxContainer.new()
	_input_row.add_theme_constant_override("separation", 6)
	vb.add_child(_input_row)

	_msg_input = LineEdit.new()
	_msg_input.name = "RoomChatInput"
	_msg_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_msg_input.custom_minimum_size = Vector2(0, 32)
	_msg_input.max_length = OnlineManager.MAX_ROOM_CHAT_LEN if OnlineManager else 140
	_msg_input.add_theme_font_size_override("font_size", 11)
	_msg_input.text_submitted.connect(func(_t: String): _on_send_pressed())
	_input_row.add_child(_msg_input)

	_send_btn = Button.new()
	_send_btn.name = "RoomChatSendBtn"
	_send_btn.custom_minimum_size = Vector2(58, 32)
	_send_btn.add_theme_font_size_override("font_size", 11)
	_send_btn.text = "➤"
	_send_btn.focus_mode = Control.FOCUS_NONE
	if GameData:
		GameData.apply_gba_button_style(_send_btn, Color("#1D5E8A"), Color("#60B8F8"))
	_send_btn.pressed.connect(_on_send_pressed)
	_input_row.add_child(_send_btn)

	_feedback_lbl = Label.new()
	_feedback_lbl.visible = false
	_feedback_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback_lbl.add_theme_font_size_override("font_size", 10)
	_feedback_lbl.add_theme_color_override("font_color", Color("#FDE047"))
	vb.add_child(_feedback_lbl)

func refresh_from_online_manager() -> void:
	if OnlineManager == null:
		return
	var msgs = OnlineManager.get_room_chat_messages(room_kind)
	var mod = OnlineManager.get_room_moderation_state(room_kind)
	apply_state(msgs, mod)

func apply_state(messages: Array, mod_state: Dictionary) -> void:
	_last_messages = messages.duplicate(true)
	_last_mod_state = mod_state.duplicate(true)
	var is_es: bool = GameData.is_spanish() if GameData else false
	var is_host: bool = bool(mod_state.get("is_host", false))
	var is_priv: bool = bool(mod_state.get("is_private", false))
	var r_code: String = str(mod_state.get("room_code", ""))

	_hdr_lbl.text = ("💬 CHAT DE SALA" if is_es else "💬 ROOM CHAT") + ("" if r_code.is_empty() else (" #%s" % r_code))
	_msg_input.placeholder_text = "Escribe un mensaje..." if is_es else "Type a message..."
	_invite_manual_input.placeholder_text = "Alias o correo a invitar..." if is_es else "Alias or email to invite..."

	# Privacy pill (Host can toggle live; Guest sees read-only badge)
	_privacy_btn.text = ("🔒 Privada" if is_priv else "🌐 Pública") if is_es else ("🔒 Private" if is_priv else "🌐 Public")
	_privacy_btn.disabled = (not is_host) or r_code.is_empty()
	if GameData:
		GameData.apply_gba_button_style(_privacy_btn, Color("#9A4B16") if is_priv else Color("#1E6B42"), Color("#FDBA74") if is_priv else Color("#6EE7B7"))

	# Invite friend button (Host-only when room exists)
	_invite_btn.visible = is_host and (not r_code.is_empty())
	_invite_btn.text = "📩 Invitar" if is_es else "📩 Invite"
	if GameData:
		GameData.apply_gba_button_style(_invite_btn, Color("#6D28D9") if is_priv else Color("#1E3A5F"), Color("#C4B5FD") if is_priv else Color("#60B8F8"))
	if not _invite_btn.visible:
		_invite_picker_panel.visible = false

	# Render Chat Messages
	if messages.is_empty():
		_chat_rtl.text = "[color=#64748B][i]%s[/i][/color]" % ("Aún no hay mensajes. ¡Saluda a la sala!" if is_es else "No messages yet. Say hello!")
	else:
		var lines: Array[String] = []
		for m in messages:
			if typeof(m) != TYPE_DICTIONARY:
				continue
			var role = str(m.get("role", "GUEST"))
			var sender = str(m.get("sender", "Trainer")).replace("[", "(").replace("]", ")")
			var txt = str(m.get("text", "")).replace("[", "(").replace("]", ")")
			if role == "SYSTEM":
				lines.append("[color=#FBBF24][i]%s[/i][/color]" % txt)
			elif role == "HOST":
				lines.append("[color=#FACC15][b]👑 %s:[/b][/color] [color=#F8FAFC]%s[/color]" % [sender, txt])
			else:
				lines.append("[color=#38BDF8][b]👤 %s:[/b][/color] [color=#E2E8F0]%s[/color]" % [sender, txt])
		_chat_rtl.text = "\n".join(lines)
	if is_inside_tree():
		call_deferred("_scroll_chat_to_bottom")

	# Render Host Moderation Controls (Kick / Mute) for connected guests
	for c in _mod_box.get_children():
		c.queue_free()
	var participants: Array = mod_state.get("participants", [])
	var muted_list: Array = mod_state.get("muted_users", [])
	if is_host and not participants.is_empty():
		_mod_box.visible = true
		var m_title := Label.new()
		m_title.text = "🛡️ Moderación del Anfitrión:" if is_es else "🛡️ Host Moderation:"
		m_title.add_theme_font_size_override("font_size", 10)
		m_title.add_theme_color_override("font_color", Color("#FCD34D"))
		_mod_box.add_child(m_title)

		for p in participants:
			if typeof(p) != TYPE_DICTIONARY:
				continue
			var p_alias: String = str(p.get("alias", "Guest"))
			var p_email: String = str(p.get("email", ""))
			var p_uid: String = str(p.get("uid", ""))
			var is_m: bool = OnlineManager.is_user_in_list(p_alias, p_email, muted_list) if OnlineManager else false

			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 6)
			_mod_box.add_child(row)

			var n_lbl := Label.new()
			n_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			n_lbl.clip_text = true
			n_lbl.text = ("🔇 " if is_m else "👤 ") + p_alias
			n_lbl.add_theme_font_size_override("font_size", 11)
			n_lbl.add_theme_color_override("font_color", Color("#FCA5A5") if is_m else Color("#E2E8F0"))
			row.add_child(n_lbl)

			var btn_mute := Button.new()
			btn_mute.name = "BtnMute_" + p_alias
			btn_mute.custom_minimum_size = Vector2(78, 24)
			btn_mute.add_theme_font_size_override("font_size", 10)
			btn_mute.focus_mode = Control.FOCUS_NONE
			btn_mute.text = ("🔊 Desmutear" if is_m else "🔇 Mutear") if is_es else ("🔊 Unmute" if is_m else "🔇 Mute")
			if GameData:
				GameData.apply_gba_button_style(btn_mute, Color("#1E6B42") if is_m else Color("#8A5414"), Color("#6EE7B7") if is_m else Color("#FBBF24"))
			var al_snap = p_alias
			var em_snap = p_email
			btn_mute.pressed.connect(func():
				btn_mute.disabled = true
				OnlineManager.host_toggle_mute_user(room_kind, al_snap, em_snap, func(ok: bool, now_m: bool):
					if is_instance_valid(btn_mute):
						btn_mute.disabled = false
					if ok:
						_show_feedback(("🔇 %s silenciado" if now_m else "🔊 %s desmuteado") % al_snap if GameData.is_spanish() else ("🔇 %s muted" if now_m else "🔊 %s unmuted") % al_snap)
				)
			)
			row.add_child(btn_mute)

			var btn_kick := Button.new()
			btn_kick.name = "BtnKick_" + p_alias
			btn_kick.custom_minimum_size = Vector2(68, 24)
			btn_kick.add_theme_font_size_override("font_size", 10)
			btn_kick.focus_mode = Control.FOCUS_NONE
			btn_kick.text = "👢 Kick"
			if GameData:
				GameData.apply_gba_button_style(btn_kick, Color("#882424"), Color("#F87171"))
			var uid_snap = p_uid
			btn_kick.pressed.connect(func():
				btn_kick.disabled = true
				OnlineManager.host_kick_user(room_kind, al_snap, em_snap, uid_snap, func(ok: bool):
					if ok:
						_show_feedback(("👢 %s fue expulsado de la sala." if GameData.is_spanish() else "👢 %s was kicked from the room.") % al_snap)
				)
			)
			row.add_child(btn_kick)
	else:
		_mod_box.visible = false

	# Check local mute state for guests
	var my_al: String = GameData.profile_name if GameData else ""
	var my_em: String = GameData.profile_email if GameData else ""
	var am_muted: bool = (not is_host) and (OnlineManager.is_user_in_list(my_al, my_em, muted_list) if OnlineManager else false)
	_mute_notice_lbl.visible = am_muted
	_mute_notice_lbl.text = "🔇 Fuiste silenciado por el anfitrión. No puedes enviar mensajes." if is_es else "🔇 You have been muted by the host. Chat is disabled."
	_msg_input.editable = (not am_muted) and (not r_code.is_empty())
	_send_btn.disabled = am_muted or _sending or r_code.is_empty()

	if _invite_picker_panel.visible:
		_rebuild_invite_friends_list()
	_UIStyle.enforce_modal_readability(self, 13, 12)

func _scroll_chat_to_bottom() -> void:
	if is_instance_valid(_chat_scroll):
		_chat_scroll.scroll_vertical = int(_chat_scroll.get_v_scroll_bar().max_value)

func _show_feedback(msg: String) -> void:
	if not is_instance_valid(_feedback_lbl):
		return
	_feedback_lbl.text = msg
	_feedback_lbl.visible = not msg.is_empty()

func _on_send_pressed() -> void:
	if _sending or OnlineManager == null:
		return
	var txt = _msg_input.text.strip_edges()
	if txt.is_empty():
		return
	_sending = true
	_send_btn.disabled = true
	_msg_input.text = ""
	OnlineManager.send_room_chat_message(room_kind, txt, func(ok: bool, err_msg: String):
		_sending = false
		if is_instance_valid(_send_btn):
			_send_btn.disabled = OnlineManager.is_local_user_muted(room_kind)
		if not ok and not err_msg.is_empty():
			_show_feedback(err_msg)
		else:
			_show_feedback("")
	)

func _on_toggle_privacy_pressed() -> void:
	if OnlineManager == null:
		return
	var next_priv = not bool(_last_mod_state.get("is_private", false))
	_privacy_btn.disabled = true
	OnlineManager.host_set_room_privacy(room_kind, next_priv, func(ok: bool):
		if is_instance_valid(_privacy_btn):
			_privacy_btn.disabled = false
		if ok:
			var is_es = GameData.is_spanish() if GameData else false
			_show_feedback(("🔒 Sala cambiada a PRIVADA (solo con invitación)." if next_priv else "🌐 Sala cambiada a PÚBLICA.") if is_es else ("🔒 Room set to PRIVATE (invite only)." if next_priv else "🌐 Room set to PUBLIC."))
	)

func _on_toggle_invite_picker() -> void:
	_invite_picker_panel.visible = not _invite_picker_panel.visible
	if _invite_picker_panel.visible:
		_rebuild_invite_friends_list()
	_UIStyle.enforce_modal_readability(self, 13, 12)

func _rebuild_invite_friends_list() -> void:
	for c in _invite_friends_vbox.get_children():
		c.queue_free()
	var is_es: bool = GameData.is_spanish() if GameData else false
	var friends: Array = GameData.player_friends if GameData else []
	if friends.is_empty():
		var empty_l := Label.new()
		empty_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_l.add_theme_font_size_override("font_size", 10)
		empty_l.add_theme_color_override("font_color", Color("#94A3B8"))
		empty_l.text = "No tienes amigos agregados aún. Escribe su alias o correo arriba." if is_es else "No friends added yet. Enter an alias or email above."
		_invite_friends_vbox.add_child(empty_l)
		return

	var inv_em: Array = _last_mod_state.get("invited_emails", [])
	var inv_al: Array = _last_mod_state.get("invited_aliases", [])
	var shown := 0
	for fr in friends:
		if typeof(fr) != TYPE_DICTIONARY:
			continue
		var fa = str(fr.get("alias", "Friend")).strip_edges()
		var fe = str(fr.get("email", "")).strip_edges()
		var already = (OnlineManager.is_user_in_list(fa, fe, inv_em) or OnlineManager.is_user_in_list(fa, fe, inv_al)) if OnlineManager else false

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		_invite_friends_vbox.add_child(row)

		var fl := Label.new()
		fl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fl.clip_text = true
		fl.text = "👤 " + fa
		fl.add_theme_font_size_override("font_size", 11)
		fl.add_theme_color_override("font_color", Color.WHITE)
		row.add_child(fl)

		var b_inv := Button.new()
		b_inv.custom_minimum_size = Vector2(90, 24)
		b_inv.add_theme_font_size_override("font_size", 10)
		b_inv.focus_mode = Control.FOCUS_NONE
		b_inv.disabled = already
		b_inv.text = ("✅ Invitado" if already else "📩 Invitar") if is_es else ("✅ Invited" if already else "📩 Invite")
		if GameData:
			GameData.apply_gba_button_style(b_inv, Color("#334155") if already else Color("#1E6B42"), Color("#64748B") if already else Color("#6EE7B7"))
		var fr_copy = fr.duplicate(true)
		b_inv.pressed.connect(func():
			b_inv.disabled = true
			OnlineManager.host_invite_friend_to_room(room_kind, fr_copy, func(ok: bool, msg: String):
				_show_feedback(msg)
				if ok and is_instance_valid(b_inv):
					b_inv.text = "✅ Invitado" if GameData.is_spanish() else "✅ Invited"
				elif is_instance_valid(b_inv):
					b_inv.disabled = false
			)
		)
		row.add_child(b_inv)
		shown += 1
		if shown >= 6:
			break

func _on_manual_invite_pressed() -> void:
	if OnlineManager == null:
		return
	var raw = _invite_manual_input.text.strip_edges()
	if raw.is_empty():
		return
	var target := {"email": raw if raw.contains("@") else "", "alias": "" if raw.contains("@") else raw}
	_invite_manual_input.text = ""
	OnlineManager.host_invite_friend_to_room(room_kind, target, func(_ok: bool, msg: String):
		_show_feedback(msg)
	)

func _on_room_chat_updated(kind: String, messages: Array) -> void:
	if kind.to_upper() == room_kind:
		apply_state(messages, OnlineManager.get_room_moderation_state(room_kind))

func _on_room_moderation_updated(kind: String, mod_state: Dictionary) -> void:
	if kind.to_upper() == room_kind:
		apply_state(OnlineManager.get_room_chat_messages(room_kind), mod_state)
