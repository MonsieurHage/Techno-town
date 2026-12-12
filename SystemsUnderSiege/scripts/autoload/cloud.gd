extends Node
## Optional Supabase authentication and cloud saves over HTTPS.
## Only the public anon key is used. No service-role secret exists in this client.
## All network calls are asynchronous; gameplay is never blocked.

signal auth_changed(signed_in: bool, display_name: String)
signal status_changed(message: String, is_error: bool)
signal sync_done()
signal cloud_error(message: String)

const CONFIG_PATH := "res://data/supabase_config.json"
const REQUEST_TIMEOUT := 20.0

var configured: bool = false
var url: String = ""
var anon_key: String = ""

var signed_in: bool = false
var user_id: String = ""
var email: String = ""
var display_name: String = ""
var access_token: String = ""
var refresh_token: String = ""

var last_message: String = ""
var _sync_dirty: bool = false
var _sync_timer: float = 0.0
var _syncing: bool = false


func _ready() -> void:
	reload_config()


func reload_config() -> void:
	var file: Dictionary = _load_json(CONFIG_PATH)
	url = String(file.get("url", "")).strip_edges().trim_suffix("/")
	anon_key = String(file.get("anon_key", "")).strip_edges()
	configured = url.begins_with("https://") and anon_key.length() >= 20
	if configured:
		last_message = "Cloud saving is ready. Sign in to sync your progress."
	else:
		last_message = setup_instructions()
	status_changed.emit(last_message, false)


func setup_instructions() -> String:
	return ("Cloud accounts are not configured. To enable them: create a Supabase project, "
		+ "run backend/supabase_schema.sql, then copy your project URL and public anon key "
		+ "into data/supabase_config.json. Guest mode works without this setup.")


func _load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK:
		return {}
	return parser.data if parser.data is Dictionary else {}


func _process(delta: float) -> void:
	if not _sync_dirty or not signed_in or _syncing:
		return
	_sync_timer += delta
	if _sync_timer >= 4.0:
		_sync_timer = 0.0
		_sync_dirty = false
		save_progress()


func queue_sync() -> void:
	if signed_in:
		_sync_dirty = true
		_sync_timer = 0.0


func _new_request() -> HTTPRequest:
	var request := HTTPRequest.new()
	request.timeout = REQUEST_TIMEOUT
	add_child(request)
	return request


func _request(method: int, path: String, body: Variant = null, authenticated: bool = false, extra: Dictionary = {}) -> Dictionary:
	var headers: Array[String] = []
	headers.append("apikey: " + anon_key)
	headers.append("Accept: application/json")
	headers.append("Content-Type: application/json")
	headers.append("User-Agent: SystemsUnderSiege/1.0")
	if authenticated and not access_token.is_empty():
		headers.append("Authorization: Bearer " + access_token)
	for key in extra.keys():
		headers.append(String(key) + ": " + String(extra[key]))
	var payload := ""
	if body != null:
		payload = JSON.stringify(body)
	var request := _new_request()
	var error := request.request(url + path, headers, method, payload)
	if error != OK:
		request.queue_free()
		return _fail(0, "The request could not be started (Godot error %d)." % error)
	var result: Array = await request.request_completed
	request.queue_free()
	if int(result[0]) != HTTPRequest.RESULT_SUCCESS:
		return _fail(int(result[0]), "No connection to the cloud service. Check your internet connection and try again.")
	var code := int(result[1])
	var text := ""
	if result[3] is PackedByteArray:
		text = (result[3] as PackedByteArray).get_string_from_utf8()
	var parsed: Variant = null
	if not text.is_empty():
		parsed = JSON.parse_string(text)
	if code < 200 or code >= 300:
		return _fail(code, _friendly_error(code, parsed), parsed)
	return {"ok": true, "code": code, "data": parsed}


func _fail(code: int, message: String, data: Variant = null) -> Dictionary:
	last_message = message
	status_changed.emit(message, true)
	cloud_error.emit(message)
	return {"ok": false, "code": code, "error": message, "data": data}


func _friendly_error(code: int, parsed: Variant) -> String:
	var detail := ""
	if parsed is Dictionary:
		var data: Dictionary = parsed
		for key in ["msg", "message", "error_description", "error"]:
			if data.has(key) and String(data[key]) != "":
				detail = String(data[key])
				break
	match code:
		0:
			return "No connection to the cloud service. Check your internet connection and try again."
		400:
			return "The cloud service rejected the request." + (" Details: " + detail if detail != "" else "")
		401, 403:
			return "Your session has expired or you do not have access. Please sign in again."
		422:
			if detail.contains("already registered"):
				return "An account with this email address already exists. Sign in instead."
			return "Please check the information you entered." + (" Details: " + detail if detail != "" else "")
		429:
			return "Too many requests. Wait a moment and try again."
		_:
			if code >= 500:
				return "The cloud service is temporarily unavailable. Your local progress is safe."
			return "Cloud request failed (HTTP %d). %s" % [code, detail]


func sign_up(email_address: String, password: String, name: String) -> Dictionary:
	if not configured:
		return _fail(0, setup_instructions())
	var safe_email := email_address.strip_edges().to_lower()
	var safe_name := name.strip_edges()
	if not safe_email.contains("@") or not safe_email.contains("."):
		return _fail(0, "Enter a valid email address.")
	if password.length() < 8:
		return _fail(0, "Use a password with at least 8 characters.")
	if safe_name.length() < 2 or safe_name.length() > 30:
		return _fail(0, "Display name must be between 2 and 30 characters.")
	var response := await _request(HTTPClient.METHOD_POST, "/auth/v1/signup", {
		"email": safe_email,
		"password": password,
		"data": {"display_name": safe_name}
	})
	if not bool(response.get("ok", false)):
		return response
	var session: Dictionary = {}
	if response.get("data") is Dictionary:
		session = (response["data"] as Dictionary).get("session", {})
	if session.is_empty():
		last_message = "Account created. Check your email to confirm it, then sign in."
		status_changed.emit(last_message, false)
		return {"ok": true, "need_confirmation": true}
	_apply_session(session, safe_email)
	await ensure_profile(safe_name)
	return {"ok": true, "need_confirmation": false}


func sign_in(email_address: String, password: String) -> Dictionary:
	if not configured:
		return _fail(0, setup_instructions())
	var safe_email := email_address.strip_edges().to_lower()
	if safe_email.is_empty() or password.is_empty():
		return _fail(0, "Enter both your email address and password.")
	var response := await _request(HTTPClient.METHOD_POST, "/auth/v1/token?grant_type=password", {
		"email": safe_email, "password": password
	})
	if not bool(response.get("ok", false)):
		return response
	_apply_session(response["data"], safe_email)
	await ensure_profile("")
	return {"ok": true}


func _apply_session(session: Dictionary, fallback_email: String) -> void:
	access_token = String(session.get("access_token", ""))
	refresh_token = String(session.get("refresh_token", ""))
	var user: Dictionary = session.get("user", {})
	user_id = String(user.get("id", ""))
	email = String(user.get("email", fallback_email))
	var metadata: Dictionary = user.get("user_metadata", {})
	display_name = String(metadata.get("display_name", ""))
	if display_name.is_empty():
		display_name = email.split("@")[0]
	signed_in = not access_token.is_empty() and not user_id.is_empty()
	if signed_in:
		Progress.set_mode("account")
		Progress.display_name = display_name
		last_message = "Signed in as %s. Cloud saving is active." % display_name
		status_changed.emit(last_message, false)
	auth_changed.emit(signed_in, display_name)


func _handle_unauthorized() -> void:
	if refresh_token.is_empty():
		sign_out_with_message("Your session expired. Please sign in again.")
		return
	var response := await _request(HTTPClient.METHOD_POST, "/auth/v1/token?grant_type=refresh_token", {
		"refresh_token": refresh_token
	})
	if not bool(response.get("ok", false)):
		sign_out_with_message("Your session expired. Please sign in again.")
		return
	_apply_session(response["data"], email)


func ensure_profile(preferred_name: String) -> void:
	if not signed_in:
		return
	var name_to_use := preferred_name if not preferred_name.is_empty() else display_name
	var profile := await fetch_profile()
	if not profile.is_empty():
		return
	var response := await _request(HTTPClient.METHOD_POST, "/rest/v1/profiles?on_conflict=id", {
		"id": user_id,
		"display_name": name_to_use,
		"xp": Progress.xp,
		"level": Progress.level,
		"score": Progress.score,
		"save_data": Progress.build_save_data()
	}, true, {"Prefer": "resolution=merge-duplicates,return=minimal"})
	if bool(response.get("ok", false)):
		last_message = "Cloud profile created."
		status_changed.emit(last_message, false)


func fetch_profile() -> Dictionary:
	if not signed_in:
		return {}
	var response := await _request(HTTPClient.METHOD_GET,
		"/rest/v1/profiles?select=display_name,xp,level,score,save_data&id=eq." + user_id,
		null, true)
	if not bool(response.get("ok", false)):
		if int(response.get("code", 0)) in [401, 403]:
			await _handle_unauthorized()
		return {}
	if response.get("data") is Array and not (response["data"] as Array).is_empty():
		var profile: Dictionary = (response["data"] as Array)[0]
		Progress.apply_cloud_profile(profile)
		display_name = String(profile.get("display_name", display_name))
		auth_changed.emit(true, display_name)
		return profile
	return {}


func save_progress() -> void:
	if not signed_in or user_id.is_empty():
		return
	if _syncing:
		_sync_dirty = true
		return
	_syncing = true
	status_changed.emit("Saving progress to the cloud...", false)
	var response := await _request(HTTPClient.METHOD_PATCH, "/rest/v1/profiles?id=eq." + user_id, {
		"display_name": Progress.display_name,
		"xp": Progress.xp,
		"level": Progress.level,
		"score": Progress.score,
		"save_data": Progress.build_save_data()
	}, true, {"Prefer": "return=minimal"})
	_syncing = false
	if bool(response.get("ok", false)):
		last_message = "Progress saved to the cloud."
		status_changed.emit(last_message, false)
		sync_done.emit()
		var history := _history_rows()
		if not history.is_empty():
			var pushed := await _request(HTTPClient.METHOD_POST, "/rest/v1/assessment_history", history,
				true, {"Prefer": "resolution=ignore-duplicates,return=minimal"})
			if not bool(pushed.get("ok", false)):
				status_changed.emit("Progress saved. Assessment history will retry later.", false)
	else:
		if int(response.get("code", 0)) in [401, 403]:
			await _handle_unauthorized()


func set_leaderboard(opt_in: bool, pseudonym: String) -> Dictionary:
	if not signed_in:
		return _fail(0, "Sign in before changing leaderboard visibility.")
	var name := pseudonym.strip_edges()
	if opt_in:
		if name.length() < 2 or name.length() > 20:
			return _fail(0, "Choose a pseudonym between 2 and 20 characters.")
		if name.contains("@") or name.contains(".") :
			return _fail(0, "Do not use an email address or a real name as your pseudonym.")
	last_message = "Saving leaderboard choice..."
	status_changed.emit(last_message, false)
	var response := await _request(HTTPClient.METHOD_PATCH, "/rest/v1/profiles?id=eq." + user_id, {
		"leaderboard_opt_in": opt_in,
		"leaderboard_name": name if opt_in else ""
	}, true, {"Prefer": "return=minimal"})
	if bool(response.get("ok", false)):
		last_message = "Leaderboard visibility saved." if opt_in else "You are hidden from the public leaderboard."
		status_changed.emit(last_message, false)
	return response


func fetch_leaderboard() -> Array[Dictionary]:
	var response := await _request(HTTPClient.METHOD_GET,
		"/rest/v1/public_leaderboard?select=display_name,score,level&order=score.desc&limit=20",
		null, false)
	if not bool(response.get("ok", false)):
		return []
	var rows: Array[Dictionary] = []
	if response.get("data") is Array:
		for item in response["data"]:
			if item is Dictionary:
				rows.append(item)
	return rows


func _history_rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var recent: Array = Progress.assessment_history.slice(-20)
	for item in recent:
		if not (item is Dictionary):
			continue
		var record: Dictionary = item
		rows.append({
			"user_id": user_id,
			"question_id": String(record.get("question_id", "")),
			"topic": String(record.get("topic", "")),
			"objective": String(record.get("objective", "")),
			"correct": bool(record.get("correct", false)),
			"attempts": int(record.get("attempts", 1)),
			"recorded_at": String(record.get("at", ""))
		})
	return rows


func sign_out() -> void:
	_clear_session()
	Progress.set_mode("guest")
	last_message = "Signed out. Guest progress is stored only on this device."
	status_changed.emit(last_message, false)
	auth_changed.emit(false, "")


func sign_out_with_message(message: String) -> void:
	_clear_session()
	Progress.set_mode("guest")
	last_message = message
	status_changed.emit(message, true)
	cloud_error.emit(message)
	auth_changed.emit(false, "")


func _clear_session() -> void:
	access_token = ""
	refresh_token = ""
	user_id = ""
	email = ""
	display_name = ""
	signed_in = false
	_sync_dirty = false
	_syncing = false
