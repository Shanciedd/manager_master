extends Node

const TRANSPORT := preload("res://scripts/ai/zhipu_failover_request.gd")
const GATEWAY := preload("res://scripts/phase_02/phase_02_task_02_ai_gateway.gd")
const URL := "https://open.bigmodel.cn/api/paas/v4/chat/completions"
var failures: Array[String] = []

class FakeRequest extends TRANSPORT:
	func _routes() -> Array:
		var mocks := ROUTES.duplicate(true)
		for route in mocks:
			route.key = route.account
		return mocks
	var answers: Array = []
	var sent: Array = []
	var signal_count := 0
	func _ready() -> void:
		request_completed.connect(func(_r, _c, _h, _b): signal_count += 1)
	func _send_attempt(_url: String, headers: PackedStringArray, payload: Dictionary) -> Array:
		var account := "dsy" if headers.has("Authorization: Bearer dsy") else "cyj"
		sent.append({"account": account, "payload": payload.duplicate(true)})
		var answer: Array = answers.pop_front()
		await get_tree().process_frame
		return answer

class FakeGateway extends GATEWAY:
	var answers: Array = []
	func _request_once(_payload: Dictionary, _timeout: float) -> Dictionary:
		await get_tree().process_frame
		return answers.pop_front()

class ForcedLiveRequest extends TRANSPORT:
	var attempts := 0
	func _send_attempt(url: String, headers: PackedStringArray, payload: Dictionary) -> Array:
		attempts += 1
		if attempts < 4:
			await get_tree().process_frame
			return [HTTPRequest.RESULT_SUCCESS, 429, PackedStringArray(), '{"error":{"code":"1113"}}'.to_utf8_buffer()]
		return await super(url, headers, payload)


func _ready() -> void:
	await _test_order_and_context()
	await _test_cooldowns_and_recovery()
	await _test_response_boundaries()
	await _test_cancel_and_concurrency()
	await _test_atomic_display()
	if OS.get_cmdline_user_args().has("--live-routes"):
		await _test_live_routes()
		await _test_forced_live_fallback()
	TRANSPORT._cooldowns.clear()
	for failure in failures:
		push_error(failure)
	print("Failover checks: %s" % ("PASS" if failures.is_empty() else "FAIL"))
	get_tree().quit(0 if failures.is_empty() else 1)


func _expect(condition: bool, description: String) -> void:
	if not condition:
		failures.append(description)


func _body(text := "完整回复。", reason := "stop") -> Array:
	return [HTTPRequest.RESULT_SUCCESS, 200, PackedStringArray(), JSON.stringify({"choices": [{"finish_reason": reason, "message": {"content": text}}]}).to_utf8_buffer()]


func _error(status: int, code: String) -> Array:
	return [HTTPRequest.RESULT_SUCCESS, status, PackedStringArray(), JSON.stringify({"error": {"code": code, "message": "fixture"}}).to_utf8_buffer()]


func _payload() -> Dictionary:
	return {"model": "old-model", "messages": [{"role": "system", "content": "保持人物设定"}, {"role": "user", "content": "原始上下文"}], "max_tokens": 512, "temperature": 0.72, "stream": true}


func _start(request_node: Node, payload := {}) -> int:
	return request_node.request(URL, PackedStringArray(["Content-Type: application/json", "Authorization: Bearer old"]), HTTPClient.METHOD_POST, JSON.stringify(_payload() if payload.is_empty() else payload))


func _test_order_and_context() -> void:
	for success_index in range(4):
		TRANSPORT._cooldowns.clear()
		var request_node := FakeRequest.new()
		add_child(request_node)
		for _index in range(success_index):
			request_node.answers.append(_error(429, "1113"))
		request_node.answers.append(_body())
		_expect(_start(request_node) == OK, "Request did not start.")
		_expect(_start(request_node) == ERR_BUSY, "Duplicate submission was accepted.")
		var response: Array = await request_node.request_completed
		_expect(int(response[1]) == 200 and request_node.signal_count == 1, "Intermediate failure escaped or duplicate completion.")
		_expect(request_node.sent.size() == success_index + 1, "Wrong number of fallback attempts.")
		for index in range(request_node.sent.size()):
			var actual: Dictionary = request_node.sent[index]
			var expected: Dictionary = TRANSPORT.ROUTES[index]
			_expect(actual.account == expected.account and actual.payload.model == expected.model, "Fallback order changed.")
			_expect(actual.payload.messages == _payload().messages, "Fallback changed conversation context.")
			_expect(actual.payload.max_tokens == 512 and actual.payload.temperature == 0.72 and not actual.payload.stream, "Fallback changed generation budget/style or leaked a stream.")
			_expect(actual.payload.thinking.type == "disabled", "Thinking was enabled during failover.")
		request_node.queue_free()


func _test_cooldowns_and_recovery() -> void:
	TRANSPORT._cooldowns.clear()
	var first := FakeRequest.new()
	add_child(first)
	first.answers = [_error(429, "1113"), _error(403, "1220"), _body()]
	_start(first)
	await first.request_completed
	first.queue_free()
	var second := FakeRequest.new()
	add_child(second)
	second.answers = [_body()]
	_start(second)
	await second.request_completed
	_expect(second.sent.size() == 1 and second.sent[0].account == "dsy" and second.sent[0].payload.model == "glm-4.5-air", "Cooldown was not shared across scenes or disabled Air with 5.2.")
	for route_id in TRANSPORT._cooldowns:
		TRANSPORT._cooldowns[route_id] = 0
	second.answers = [_body()]
	_start(second)
	await second.request_completed
	_expect(second.sent[-1].account == "dsy" and second.sent[-1].payload.model == "glm-5.2", "Primary route did not recover after cooldown.")
	second.queue_free()


func _test_response_boundaries() -> void:
	for failed in [_error(401, "1000"), _error(429, "1302"), _error(503, "1200"), [HTTPRequest.RESULT_TIMEOUT, 0, PackedStringArray(), PackedByteArray()], _body("", "stop"), _body("半句话", "length"), _body("not json")]:
		TRANSPORT._cooldowns.clear()
		var request_node := FakeRequest.new()
		add_child(request_node)
		request_node.answers = [failed, _body('{"reply":"完整台词。"}')]
		var payload := _payload()
		payload["response_format"] = {"type": "json_object"}
		_start(request_node, payload)
		await request_node.request_completed
		_expect(request_node.sent.size() == 2 and request_node.signal_count == 1, "Failed response was not hidden and retried.")
		request_node.queue_free()
	TRANSPORT._cooldowns.clear()
	var failed_all := FakeRequest.new()
	add_child(failed_all)
	failed_all.answers = [_error(503, "1200"), _error(503, "1200"), _error(503, "1200"), _error(503, "1200")]
	_start(failed_all)
	await failed_all.request_completed
	_expect(failed_all.sent.size() == 4 and failed_all.signal_count == 1, "Exhausted routes did not stop exactly once.")
	failed_all.queue_free()
	TRANSPORT._cooldowns.clear()
	var invalid := FakeRequest.new()
	add_child(invalid)
	invalid.answers = [_error(400, "1301")]
	_start(invalid)
	await invalid.request_completed
	_expect(invalid.sent.size() == 1, "Non-retryable input was routed through another account.")
	invalid.queue_free()


func _test_cancel_and_concurrency() -> void:
	TRANSPORT._cooldowns.clear()
	var one := FakeRequest.new()
	var two := FakeRequest.new()
	add_child(one)
	add_child(two)
	one.answers = [_body("旧回复。"), _body("新回复。")]
	two.answers = [_body("独立回复。")]
	_start(one)
	await get_tree().process_frame
	one.cancel_request()
	_start(one)
	_start(two)
	for _frame in range(8):
		await get_tree().process_frame
	_expect(one.signal_count == 1 and two.signal_count == 1, "Cancelled request leaked a completion or concurrent requests collided.")
	one.queue_free()
	two.queue_free()


func _test_atomic_display() -> void:
	var gateway := FakeGateway.new()
	add_child(gateway)
	gateway.answers = [{"ok": false, "text": "旧模型半句话", "error": "timeout"}, {"ok": true, "text": '{"reply":"最终完整台词。"}'}]
	var displayed: Array[String] = []
	var response: Dictionary = await gateway.request_json_stream([], {"max_attempts": 2}, ["reply"], func(text): displayed.append(text))
	_expect(bool(response.ok) and displayed == ['{"reply":"最终完整台词。"}'], "Failed preview/reset was visible to the player.")
	gateway.answers = [{"ok": true, "text": '{"wrong":"field"}'}, {"ok": true, "text": '{"reply":"验证通过。"}'}]
	displayed.clear()
	response = await gateway.request_json_stream([], {"max_attempts": 2}, ["reply"], func(text): displayed.append(text))
	_expect(bool(response.ok) and displayed == ['{"reply":"验证通过。"}'], "Invalid JSON contract escaped before validation.")
	gateway.queue_free()


func _test_live_routes() -> void:
	for route in TRANSPORT.ROUTES:
		var http := HTTPRequest.new()
		http.timeout = 30.0
		add_child(http)
		var payload := TRANSPORT.POLICY.apply({"messages": [{"role": "user", "content": "只输出 JSON：{\"reply\":\"收到。\"}"}], "max_tokens": 64, "response_format": {"type": "json_object"}, "stream": false}, String(route.model))
		var start := Time.get_ticks_msec()
		var error := http.request(URL, PackedStringArray(["Content-Type: application/json", "Authorization: Bearer " + String(route.key)]), HTTPClient.METHOD_POST, JSON.stringify(payload))
		if error != OK:
			failures.append("Live request could not start: " + String(route.account))
			http.queue_free()
			continue
		var response: Array = await http.request_completed
		var usable := TRANSPORT._is_usable(response, payload)
		print("LIVE %s + %s: %s HTTP=%s code=%s elapsed_ms=%d" % [route.account, route.model, "PASS" if usable else "FAIL", response[1], TRANSPORT._error_code(response), Time.get_ticks_msec() - start])
		_expect(usable, "Live route unavailable: %s + %s" % [route.account, route.model])
		http.queue_free()


func _test_forced_live_fallback() -> void:
	TRANSPORT._cooldowns.clear()
	var request_node := ForcedLiveRequest.new()
	add_child(request_node)
	var payload := {"messages": [{"role": "user", "content": "只输出 JSON：{\"reply\":\"收到。\"}"}], "max_tokens": 64, "response_format": {"type": "json_object"}}
	_start(request_node, payload)
	var response: Array = await request_node.request_completed
	var usable := TRANSPORT._is_usable(response, payload)
	_expect(usable and request_node.attempts == 4, "Forced failures did not reach a usable real fourth route.")
	print("LIVE forced first-three failures -> cyj + glm-4.5-air: ", "PASS" if usable else "FAIL")
	request_node.queue_free()
