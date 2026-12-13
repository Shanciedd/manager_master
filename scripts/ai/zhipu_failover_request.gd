extends Node
class_name ZhipuFailoverRequest

## One logical request, one completion signal. Failed attempts never reach the UI.
signal request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray)

const POLICY := preload("res://scripts/ai/zhipu_request_policy.gd")
static var CYJ_KEY := OS.get_environment("ZHIPU_API_KEY_BACKUP").strip_edges()
static var DSY_KEY := OS.get_environment("ZHIPU_API_KEY").strip_edges()
static var ROUTES := [
	{"account": "dsy", "key": DSY_KEY, "model": "glm-5.2"},
	{"account": "cyj", "key": CYJ_KEY, "model": "glm-5.2"},
	{"account": "dsy", "key": DSY_KEY, "model": "glm-4.5-air"},
	{"account": "cyj", "key": CYJ_KEY, "model": "glm-4.5-air"},
]
# Cooldowns are shared across scenes, but scoped to account + model + endpoint.
# An exhausted 5.2 resource package must not disable that account's Air package.
static var _cooldowns: Dictionary = {}
var timeout := 20.0
var _busy := false
var _generation := 0
var _active_http: HTTPRequest


static func create(parent: Node) -> ZhipuFailoverRequest:
	var instance := ZhipuFailoverRequest.new()
	parent.add_child(instance)
	return instance


func request(url: String, headers: PackedStringArray, method: int, request_data: String) -> Error:
	if _busy:
		return ERR_BUSY
	var parsed: Variant = _parse_json(request_data)
	if not is_inside_tree() or method != HTTPClient.METHOD_POST or not parsed is Dictionary:
		return ERR_INVALID_PARAMETER
	_busy = true
	_generation += 1
	_run.call_deferred(url, headers, parsed.duplicate(true), _generation)
	return OK


func cancel_request() -> void:
	_generation += 1
	_busy = false
	if is_instance_valid(_active_http):
		_active_http.cancel_request()
		_active_http.queue_free()
	_active_http = null


func _exit_tree() -> void:
	cancel_request()


func _routes() -> Array:
	return ROUTES


func _run(url: String, original_headers: PackedStringArray, original: Dictionary, ticket: int) -> void:
	var last_response: Array = [HTTPRequest.RESULT_CANT_CONNECT, 0, PackedStringArray(), PackedByteArray()]
	for route in _routes():
		if String(route.key).is_empty():
			continue
		if ticket != _generation or not is_inside_tree():
			return
		var route_id := "%s|%s|%s" % [url, route.account, route.model]
		if int(_cooldowns.get(route_id, 0)) > Time.get_ticks_msec():
			continue
		var payload := POLICY.apply(original.duplicate(true), String(route.model))
		# Commit only a complete reply. Local typewriter/phone animations stay intact.
		payload["stream"] = false
		payload.erase("stream_options")
		if String(route.model) == "glm-4.5-air":
			payload.erase("reasoning_effort")
		var headers := PackedStringArray()
		for header in original_headers:
			if not header.to_lower().begins_with("authorization:") and not header.to_lower().begins_with("accept:"):
				headers.append(header)
		headers.append("Authorization: Bearer " + String(route.key))
		var response: Array = await _send_attempt(url, headers, payload)
		if ticket != _generation or not is_inside_tree():
			return
		last_response = response
		if _is_usable(response, payload):
			_cooldowns.erase(route_id)
			_finish(response)
			return
		# Invalid input/content-policy failures do not improve by changing accounts.
		if not _should_failover(response):
			if int(response[1]) >= 200 and int(response[1]) < 300:
				response[0] = HTTPRequest.RESULT_REQUEST_FAILED
			_finish(response)
			return
		var delay_ms := _cooldown_msec(response)
		if delay_ms > 0:
			_cooldowns[route_id] = Time.get_ticks_msec() + delay_ms
	# Never deliver an invalid HTTP-200 completion as a successful game reply.
	if int(last_response[1]) >= 200 and int(last_response[1]) < 300:
		last_response[0] = HTTPRequest.RESULT_REQUEST_FAILED
	_finish(last_response)


func _send_attempt(url: String, headers: PackedStringArray, payload: Dictionary) -> Array:
	var http := HTTPRequest.new()
	# A timeout belongs to one route; failed quota/auth responses switch immediately.
	http.timeout = maxf(timeout, 0.1)
	add_child(http)
	_active_http = http
	var error := http.request(url, headers, HTTPClient.METHOD_POST, JSON.stringify(payload))
	if error != OK:
		http.queue_free()
		_active_http = null
		return [HTTPRequest.RESULT_CANT_CONNECT, 0, PackedStringArray(), PackedByteArray()]
	var response: Array = await http.request_completed
	http.queue_free()
	_active_http = null
	return response


func _finish(response: Array) -> void:
	_busy = false
	request_completed.emit(int(response[0]), int(response[1]), response[2], response[3])


static func _is_usable(response: Array, payload: Dictionary) -> bool:
	if int(response[0]) != HTTPRequest.RESULT_SUCCESS or int(response[1]) < 200 or int(response[1]) >= 300:
		return false
	var parsed: Variant = _parse_json(PackedByteArray(response[3]).get_string_from_utf8())
	if parsed is Dictionary and parsed.has("error"):
		return false
	var completion := POLICY.completion_from_data(parsed)
	if not bool(completion.get("ok", false)):
		return false
	if String(completion.get("finish_reason", "")) not in ["", "stop"]:
		return false
	if payload.get("response_format", {}).get("type", "") == "json_object":
		var text := String(completion.text).strip_edges().trim_prefix("```json").trim_prefix("```").trim_suffix("```").strip_edges()
		if not _parse_json(text) is Dictionary:
			return false
	return true


static func _error_code(response: Array) -> String:
	var parsed: Variant = _parse_json(PackedByteArray(response[3]).get_string_from_utf8())
	if parsed is Dictionary and parsed.get("error") is Dictionary:
		return str(parsed.error.get("code", ""))
	return ""


static func _parse_json(text: String) -> Variant:
	var parser := JSON.new()
	return parser.data if parser.parse(text) == OK else null


static func _should_failover(response: Array) -> bool:
	var code := _error_code(response)
	if code in ["1210", "1213", "1214", "1215", "1261", "1301"]:
		return false
	var completion := POLICY.completion_from_data(_parse_json(PackedByteArray(response[3]).get_string_from_utf8()))
	if String(completion.get("finish_reason", "")) in ["content_filter", "sensitive"]:
		return false
	if int(response[0]) != HTTPRequest.RESULT_SUCCESS:
		return true
	var status := int(response[1])
	return status in [0, 401, 403, 404, 408, 425, 429] or status >= 500 or (status >= 200 and status < 300) or code in ["1211", "1212", "1220", "1221", "1222"]


static func _cooldown_msec(response: Array) -> int:
	if _error_code(response) in ["1113", "1211", "1220", "1308", "1309", "1310", "1311"] or int(response[1]) in [401, 403, 404]:
		return 300000
	if int(response[0]) != HTTPRequest.RESULT_SUCCESS or int(response[1]) == 429 or int(response[1]) >= 500:
		return 30000
	return 0


static func offline() -> bool:
	return DSY_KEY.is_empty() and CYJ_KEY.is_empty()
