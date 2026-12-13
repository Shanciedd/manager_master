class_name Phase02Glossary
extends RefCounted

## 任务一与任务二共用同一份词条收录状态。显示文案与排版全部在
## res://scenes/剧情/phase_02_glossary_view.tscn 中，可直接在场景树调整。

const SEEN_KEY := "phase_02_glossary_seen"
const UNREAD_KEY := "phase_02_glossary_unread"

const ORDER: Array[String] = [
	"mimeowwork",
	"ar",
	"demo",
	"guide",
	"vocal_training",
	"target_note",
	"booth",
	"jayden",
	"eleven",
	"culture"
]

const ENTRIES := {
	"mimeowwork": {"tab": "MimeowWork"},
	"ar": {"tab": "A&R"},
	"demo": {"tab": "demo"},
	"guide": {"tab": "Guide Vocal"},
	"vocal_training": {"tab": "1:1 Vocal Training"},
	"target_note": {"tab": "Target note"},
	"booth": {"tab": "Booth"},
	"jayden": {"tab": "JAYDEN"},
	"eleven": {"tab": "ELEVEN"},
	"culture": {"tab": "职场文化"}
}


static func has_entry(entry_id: String) -> bool:
	return ENTRIES.has(entry_id)


static func get_entry(entry_id: String) -> Dictionary:
	return (ENTRIES.get(entry_id, {}) as Dictionary).duplicate(true)


static func get_seen() -> Array[String]:
	var result: Array[String] = []
	var stored: Variant = GameState.variables.get(SEEN_KEY, [])
	if typeof(stored) == TYPE_ARRAY:
		for raw_id in stored:
			var entry_id := String(raw_id)
			if ENTRIES.has(entry_id) and not result.has(entry_id):
				result.append(entry_id)
	return result


static func unlock(entry_id: String) -> bool:
	if not ENTRIES.has(entry_id):
		return false
	var seen := get_seen()
	if seen.has(entry_id):
		return false
	seen.append(entry_id)
	GameState.variables[SEEN_KEY] = seen
	GameState.variables[UNREAD_KEY] = true
	return true


static func has_unread() -> bool:
	return bool(GameState.variables.get(UNREAD_KEY, false))


static func mark_read() -> void:
	GameState.variables[UNREAD_KEY] = false

