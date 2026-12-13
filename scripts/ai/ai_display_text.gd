extends RefCounted

## Only use on decoded, player-visible AI prose, never on JSON or player input.
static func without_quotes(value: String) -> String:
	var text := value
	for mark in ["“", "”", "„", "‟", "\"", "＂", "「", "」", "『", "』", "«", "»", "‹", "›"]:
		text = text.replace(mark, "")
	# Apostrophes within English words/names are not quotation marks (don't, O’Connor).
	var single_quotes := RegEx.new()
	single_quotes.compile("(?<![A-Za-z])['‘’＇]|['‘’＇](?![A-Za-z])")
	return single_quotes.sub(text, "", true)
