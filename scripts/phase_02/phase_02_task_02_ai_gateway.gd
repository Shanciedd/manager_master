extends Node

## Task02 的模型传输层：独立请求节点、JSON 契约重试、统一错误边界。

const DEFAULT_API_URL := "https://open.bigmodel.cn/api/paas/v4/chat/completions"
const ZHIPU_REQUEST_POLICY := preload("res://scripts/ai/zhipu_request_policy.gd")
const ZHIPU_FAILOVER := preload("res://scripts/ai/zhipu_failover_request.gd")
const MAX_ATTEMPTS := 3
const RETRYABLE_HTTP_CODES := [408, 425, 429, 500, 502, 503, 504]

var api_url := DEFAULT_API_URL
var api_key := ""
var default_model := "glm-5.2"
var ending_model := "glm-5.2"


func configure(
	key: String,
	url := DEFAULT_API_URL,
	fast_model := "glm-5.2",
	prose_model := "glm-5.2"
) -> void:
	api_key = key
	api_url = url
	default_model = fast_model
	ending_model = prose_model


func request_plain(messages: Array, options := {}) -> Dictionary:
	var max_attempts := clampi(int(options.get("max_attempts", MAX_ATTEMPTS)), 1, MAX_ATTEMPTS)
	var last_error := ""
	for attempt in range(max_attempts):
		var payload := _payload(messages, options, false)
		var response := await _request_once(payload, float(options.get("timeout", 30.0)))
		var text := String(response.get("text", "")).strip_edges()
		if bool(response.get("ok", false)) and not text.is_empty():
			return {"ok": true, "text": text, "attempts": attempt + 1, "error": ""}
		last_error = String(response.get("error", "模型没有返回文本。"))
		if attempt + 1 < max_attempts:
			await get_tree().create_timer(0.45 * float(attempt + 1)).timeout
	return {"ok": false, "text": "", "attempts": max_attempts, "error": last_error}


func request_json(
	messages: Array, options := {}, required_top_level: Array = []
) -> Dictionary:
	var working_messages: Array = messages.duplicate(true)
	var required_fields: Array[String] = []
	for field in required_top_level:
		required_fields.append(String(field))
	var last_error := ""
	var last_raw := ""
	var max_attempts := clampi(int(options.get("max_attempts", MAX_ATTEMPTS)), 1, MAX_ATTEMPTS)
	for attempt in range(max_attempts):
		var payload := _payload(working_messages, options, bool(options.get("json_mode", true)))
		var response := await _request_once(payload, float(options.get("timeout", 30.0)))
		last_raw = String(response.get("text", ""))
		if bool(response.get("ok", false)):
			var parsed := parse_json_object(last_raw)
			if _has_contract(parsed, required_fields):
				return {
					"ok": true,
					"data": parsed,
					"raw": last_raw,
					"attempts": attempt + 1,
					"error": ""
				}
			last_error = "返回内容不是约定的 JSON 对象。"
		else:
			last_error = String(response.get("error", "模型请求失败。"))
		if attempt + 1 < max_attempts:
			working_messages = _messages_with_repair_instruction(messages)
			await get_tree().create_timer(0.45 * float(attempt + 1)).timeout
	return {"ok": false, "data": {}, "raw": last_raw, "attempts": max_attempts, "error": last_error}


func request_json_stream(
	messages: Array,
	options := {},
	required_top_level: Array = [],
	on_text_changed: Callable = Callable()
) -> Dictionary:
	# Hold all attempts until the final JSON contract passes. Never preview/reset
	# a failed model reply; callers keep their existing loading/typewriter state.
	var response := await request_json(messages, options, required_top_level)
	if bool(response.get("ok", false)) and on_text_changed.is_valid():
		on_text_changed.call(String(response.get("raw", "")))
	return response


func parse_json_object(raw: String) -> Dictionary:
	var text := raw.strip_edges().trim_prefix("\ufeff")
	if text.begins_with("{") and text.ends_with("}"):
		var direct := _parse_dictionary(text)
		if not direct.is_empty():
			return direct
	var last_brace := text.rfind("}")
	if last_brace < 0:
		return {}
	# 兼容服务端偶尔在 JSON 前后附加说明文字，取最外层完整对象解析。
	var first_brace := text.find("{")
	if first_brace < 0 or first_brace >= last_brace:
		return {}
	return _parse_dictionary(text.substr(first_brace, last_brace - first_brace + 1))


func _parse_dictionary(text: String) -> Dictionary:
	var parser := JSON.new()
	if parser.parse(text) != OK:
		return {}
	var data: Variant = parser.data
	return data if typeof(data) == TYPE_DICTIONARY else {}


func _payload(messages: Array, options: Dictionary, json_mode: bool) -> Dictionary:
	var model := String(options.get("model", default_model))
	var payload := ZHIPU_REQUEST_POLICY.apply({
		"messages": messages,
		"temperature": float(options.get("temperature", 0.72)),
		"max_tokens": int(options.get("max_tokens", 2048)),
		"stream": false,
	}, model)
	if json_mode:
		payload["response_format"] = {"type": "json_object"}
	return payload


func _request_once(payload: Dictionary, timeout: float) -> Dictionary:
	if api_key.strip_edges().is_empty():
		return {"ok": false, "text": "", "error": "未配置智谱 API Key。"}
	var request := ZHIPU_FAILOVER.new()
	request.timeout = timeout
	add_child(request)
	var headers := PackedStringArray(
		[
			"Content-Type: application/json",
			"Authorization: Bearer " + api_key,
		]
	)
	var start_error := request.request(
		api_url, headers, HTTPClient.METHOD_POST, JSON.stringify(payload)
	)
	if start_error != OK:
		request.queue_free()
		return {"ok": false, "text": "", "error": "HTTP 请求未能启动（%d）。" % start_error}
	var response: Array = await request.request_completed
	request.queue_free()
	var request_result := int(response[0])
	var response_code := int(response[1])
	var body: PackedByteArray = response[3]
	if request_result != HTTPRequest.RESULT_SUCCESS:
		return {"ok": false, "text": "", "error": "HTTP 请求失败（result=%d）。" % request_result}
	if response_code < 200 or response_code >= 300:
		return {
			"ok": false,
			"text": "",
			"error": ZHIPU_REQUEST_POLICY.humanize_http_error(response_code, body)
		}
	return _extract_message(body)


func _extract_message(body: PackedByteArray) -> Dictionary:
	return ZHIPU_REQUEST_POLICY.completion_from_body(body)


func _messages_with_repair_instruction(messages: Array) -> Array:
	var result: Array = messages.duplicate(true)
	if result.is_empty():
		return result
	var last: Dictionary = result[result.size() - 1]
	last["content"] = (
		String(last.get("content", "")) + "\n\n【格式修复】上一次输出无法解析。不要解释，" + "只输出一个符合上方字段约束的 JSON 对象。"
	)
	result[result.size() - 1] = last
	return result


func _has_contract(data: Dictionary, required: Array[String]) -> bool:
	if data.is_empty():
		return false
	for key in required:
		if not data.has(key):
			return false
	for key in ["answered", "unlock_jayden", "move_intent", "witnessed", "identified", "pressing", "asked_dating", "hang_up", "agreed", "granted", "eligible"]:
		if data.has(key) and typeof(data[key]) != TYPE_BOOL:
			return false
	for key in ["reply", "narration"]:
		if data.has(key) and (typeof(data[key]) != TYPE_STRING or String(data[key]).strip_edges().is_empty()):
			return false
	for key in ["replies", "clue_ids", "ending"]:
		if data.has(key) and typeof(data[key]) != TYPE_ARRAY:
			return false
	if data.has("time_cost") and typeof(data["time_cost"]) not in [TYPE_INT, TYPE_FLOAT]:
		return false
	if data.has("replies"):
		if data["replies"].is_empty():
			return false
		for item in data["replies"]:
			if typeof(item) != TYPE_DICTIONARY or typeof(item.get("speaker")) != TYPE_STRING or typeof(item.get("text")) != TYPE_STRING:
				return false
	if data.has("ending"):
		if data["ending"].size() < 5 or data["ending"].size() > 8:
			return false
		for paragraph in data["ending"]:
			if typeof(paragraph) != TYPE_STRING or String(paragraph).strip_edges().is_empty():
				return false
		if typeof(data.get("favor")) != TYPE_DICTIONARY:
			return false
		for actor in ["郑多温", "李智妍", "姜恩彩"]:
			var favor: Variant = data["favor"].get(actor)
			if typeof(favor) != TYPE_DICTIONARY or typeof(favor.get("change")) not in [TYPE_INT, TYPE_FLOAT] or typeof(favor.get("comment")) != TYPE_STRING:
				return false
	return true
