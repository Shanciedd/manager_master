extends RefCounted

## 智谱文本模型的统一请求策略与响应边界。

const MAX_COMPLETION_TOKENS := 6000
const THINKING_BUDGET_MESSAGE := "模型把 token 预算全花在思考上，已自动关闭思考模式，请重 roll"
const TRUNCATED_COMPLETION_MESSAGE := "模型回复未完整生成，请重 roll。"


static func apply(payload: Dictionary, model: String) -> Dictionary:
	payload["model"] = model
	# 各业务请求按自身输出契约设置预算；这里只负责兜底和限制上界。
	# 旧实现无条件覆盖为 6000，导致一句 NPC 对话也按长文预算请求。
	var requested_tokens := int(payload.get("max_tokens", MAX_COMPLETION_TOKENS))
	payload["max_tokens"] = clampi(requested_tokens, 1, MAX_COMPLETION_TOKENS)
	if requires_disabled_thinking(model):
		payload["thinking"] = {"type": "disabled"}
	else:
		payload.erase("thinking")
	return payload


static func requires_disabled_thinking(model: String) -> bool:
	var normalized := model.strip_edges().to_lower()
	if not normalized.begins_with("glm-"):
		return false
	var version_text := normalized.trim_prefix("glm-").split("-", false, 1)[0]
	var version_parts := version_text.split(".", false, 1)
	if version_parts.is_empty() or not String(version_parts[0]).is_valid_int():
		return false
	var major := int(version_parts[0])
	var minor := 0
	if version_parts.size() > 1 and String(version_parts[1]).is_valid_int():
		minor = int(version_parts[1])
	return major > 4 or (major == 4 and minor >= 5)


static func completion_from_body(body: PackedByteArray) -> Dictionary:
	return completion_from_data(JSON.parse_string(body.get_string_from_utf8()))


static func completion_from_data(value: Variant) -> Dictionary:
	if typeof(value) != TYPE_DICTIONARY:
		return {"ok": false, "text": "", "error": "模型返回内容无法解析，请重 roll。"}
	var data: Dictionary = value
	var choices_value: Variant = data.get("choices", [])
	if typeof(choices_value) != TYPE_ARRAY or choices_value.is_empty():
		return {"ok": false, "text": "", "error": "模型没有返回正文，请重 roll。"}
	var choice_value: Variant = choices_value[0]
	if typeof(choice_value) != TYPE_DICTIONARY:
		return {"ok": false, "text": "", "error": "模型没有返回正文，请重 roll。"}
	var choice: Dictionary = choice_value
	var message_value: Variant = choice.get("message", {})
	if typeof(message_value) != TYPE_DICTIONARY:
		return {"ok": false, "text": "", "error": "模型没有返回正文，请重 roll。"}
	var message: Dictionary = message_value
	var content_value: Variant = message.get("content", "")
	var content := "" if content_value == null else String(content_value).strip_edges()
	var finish_reason := String(choice.get("finish_reason", "")).strip_edges().to_lower()
	var reasoning_value: Variant = message.get("reasoning_content", "")
	var reasoning := "" if reasoning_value == null else String(reasoning_value).strip_edges()
	if content.is_empty() and not reasoning.is_empty():
		return {"ok": false, "text": "", "error": THINKING_BUDGET_MESSAGE}
	# HTTP 200 只表示接口调用成功，不代表正文生成完整。服务端已经明确标记
	# 达到输出上限时，即使 content 非空也不能把半句话交给上层显示。
	if finish_reason in ["length", "max_tokens"]:
		return {
			"ok": false,
			"text": content,
			"finish_reason": finish_reason,
			"error": TRUNCATED_COMPLETION_MESSAGE,
		}
	if content.is_empty():
		return {"ok": false, "text": "", "error": "模型没有返回正文，请重 roll。"}
	return {"ok": true, "text": content, "finish_reason": finish_reason, "error": ""}


static func is_complete_dialogue(value: Variant, minimum_characters: int = 18) -> bool:
	var dialogue := String(value).strip_edges()
	if dialogue.length() < minimum_characters:
		return false
	# 这些结尾通常意味着模型停在了从句、列举或转折中间。
	for incomplete_ending in ["——", "--", "，", ",", "、", "：", ":", "；", ";"]:
		if dialogue.ends_with(incomplete_ending):
			return false
	# 忽略成对引号/括号后再检查真正的句末标点。
	while not dialogue.is_empty() and dialogue.right(1) in ["”", "’", "」", "』", "）", ")", "】", "]"]:
		dialogue = dialogue.substr(0, dialogue.length() - 1).strip_edges()
	for complete_ending in ["。", ".", "！", "!", "？", "?", "…", "～", "~"]:
		if dialogue.ends_with(complete_ending):
			return true
	return false


static func humanize_http_error(response_code: int, body: PackedByteArray) -> String:
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if typeof(parsed) == TYPE_DICTIONARY:
		var completion := completion_from_data(parsed)
		if String(completion.get("error", "")) == THINKING_BUDGET_MESSAGE:
			return THINKING_BUDGET_MESSAGE
		var error_value: Variant = parsed.get("error", {})
		var error_text := ""
		if typeof(error_value) == TYPE_DICTIONARY:
			error_text = String(error_value.get("message", ""))
		else:
			error_text = String(error_value)
		var normalized := error_text.to_lower()
		if (
			(normalized.contains("thinking") or normalized.contains("reasoning"))
			and (
				normalized.contains("token")
				or normalized.contains("length")
				or normalized.contains("budget")
			)
		):
			return THINKING_BUDGET_MESSAGE
	return "模型请求失败（HTTP %d），请重 roll。" % response_code
