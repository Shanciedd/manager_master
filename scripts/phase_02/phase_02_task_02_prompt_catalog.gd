extends RefCounted

## Task02 v3.1.0 prompt 的只读目录。
##
## Markdown 是可编辑的事实源；导出包同时携带一份经过 SHA-256 校验的内置压缩快照，
## 避免非资源文件被导出器漏掉后让 AI 对话整体失效。本类负责提取代码块和替换占位符。

const SOURCE_PATH := "res://prompts/phase_02_task_02_v3_1_0.md"
const EMBEDDED_SOURCE := preload("res://scripts/phase_02/phase_02_task_02_prompt_embedded.gd")
const EXPECTED_VERSION := "v3.1.0"
const EXPECTED_SHA256 := "984578a8daa867d75039c7ebda44b9da4712f7db7f9079865064569f0d13a96d"

const P1 := "p1"
const P2_SYSTEM := "p2_system"
const P2_NPC_CARDS := "p2_npc_cards"
const MEMBER_A := "member_a"
const MEMBER_B := "member_b"
const MEMBER_C := "member_c"
const P2_USER := "p2_user"
const P3_LI_SYSTEM := "p3_li_system"
const P3_JIANG_SYSTEM := "p3_jiang_system"
const P3_JIANG_USER := "p3_jiang_user"
const P3_LI_USER := "p3_li_user"
const P4_SYSTEM := "p4_system"
const P4_USER := "p4_user"
const P6_SYSTEM := "p6_system"
const P6_USER := "p6_user"

const SECTION_HEADINGS := {
	P1: "### P1 · 心声碎碎念（完整 Prompt，作为单条 user 消息发送，无 system）",
	P2_SYSTEM: "### P2S · 在场对话 System（零真相）",
	P2_NPC_CARDS: '### P2 · NPC 个人风格卡（程序按选中名单抽取整卡——"- 名字："行 + 缩进续行，注入 P2U 的 {npc_cards} 占位符）',
	MEMBER_A: "### 成员卡 · A（两区制：公开区郑多温与三名成员可知；私密区仅 A 被选中扮演时注入。默认内容为占位示例，正式版由角色选定结果替换）",
	MEMBER_B: "### 成员卡 · B（两区制，同上）",
	MEMBER_C: '### 成员卡 · C（两区制；C 的功能位固定为"今晚 21:00 录音的当事人"）',
	P2_USER: "### P2U · 在场对话 User 模板",
	P3_LI_SYSTEM: "### P3S · 李智妍 System（只有她自己的谎）",
	P3_JIANG_SYSTEM: "### P3S · 姜恩彩 System（代接 JAYDEN 电话；只有她自己的处境）",
	P3_JIANG_USER: "### P3U · 姜恩彩电话 User 模板（JAYDEN 手机代接专用）",
	P3_LI_USER: "### P3U · 电话 / 短信 User 模板（李智妍）",
	P4_SYSTEM: "### P4S · 旁白与线索判定 System",
	P4_USER: "### P4U · 行动判定 User 模板",
	P6_SYSTEM: "### P6S · 结局写作 System",
	P6_USER: "### P6U · 结局生成 User 模板",
}

var error_message := ""
var _blocks: Dictionary = {}
var _source_text := ""
var _source_mode := ""


func _init() -> void:
	_load_source()


func is_ready() -> bool:
	return error_message.is_empty() and _blocks.size() == SECTION_HEADINGS.size()


func prompt(key: String) -> String:
	return String(_blocks.get(key, ""))


func render(key: String, values: Dictionary) -> String:
	var result := prompt(key)
	for raw_key in values:
		result = result.replace("{%s}" % String(raw_key), str(values[raw_key]))
	return result


func npc_style_card(display_name: String) -> String:
	var source := prompt(P2_NPC_CARDS)
	var marker := "- %s：" % display_name
	var start := source.find(marker)
	if start < 0:
		return ""
	var next_card := source.find("\n- ", start + marker.length())
	if next_card < 0:
		return source.substr(start).strip_edges()
	return source.substr(start, next_card - start).strip_edges()


func member_card(slot: String, include_private: bool) -> String:
	var key := String({"A": MEMBER_A, "B": MEMBER_B, "C": MEMBER_C}.get(slot, ""))
	var card := prompt(key)
	if include_private:
		return card
	var private_start := card.find("\n【私密")
	return card if private_start < 0 else card.substr(0, private_start).strip_edges()


func diagnostics() -> Dictionary:
	return {
		"source": SOURCE_PATH,
		"source_mode": _source_mode,
		"version": EXPECTED_VERSION,
		"sha256": EXPECTED_SHA256,
		"block_count": _blocks.size(),
		"ready": is_ready(),
		"error": error_message,
	}


func _load_source() -> void:
	if FileAccess.file_exists(SOURCE_PATH):
		_source_text = FileAccess.get_file_as_string(SOURCE_PATH)
		_source_mode = "markdown"
	else:
		_source_text = EMBEDDED_SOURCE.source_text()
		_source_mode = "embedded"
		if _source_text.is_empty():
			error_message = "Task02 内置 prompt 解压失败。"
			return
	if not _source_text.contains("AI Prompt 最新版（%s）" % EXPECTED_VERSION):
		error_message = "Task02 prompt 版本不匹配，期望 %s。" % EXPECTED_VERSION
		return
	var hashing := HashingContext.new()
	var hash_error := hashing.start(HashingContext.HASH_SHA256)
	if hash_error != OK:
		error_message = "Task02 prompt 无法初始化 SHA-256 校验。"
		return
	hashing.update(_source_text.to_utf8_buffer())
	var actual_sha := hashing.finish().hex_encode()
	if actual_sha != EXPECTED_SHA256:
		error_message = "Task02 prompt 内容已变化（SHA-256 不匹配），拒绝静默使用未验收版本。"
		return
	for key in SECTION_HEADINGS:
		var block := _extract_first_code_block(_source_text, String(SECTION_HEADINGS[key]))
		if block.is_empty():
			error_message = "Task02 prompt 缺少代码块：%s" % String(SECTION_HEADINGS[key])
			_blocks.clear()
			return
		_blocks[key] = block


func _extract_first_code_block(source: String, heading: String) -> String:
	var heading_start := source.find(heading)
	if heading_start < 0:
		return ""
	var fence_start := source.find("```", heading_start + heading.length())
	if fence_start < 0:
		return ""
	var content_start := source.find("\n", fence_start)
	if content_start < 0:
		return ""
	content_start += 1
	var fence_end := source.find("\n```", content_start)
	if fence_end < 0:
		return ""
	return source.substr(content_start, fence_end - content_start)
