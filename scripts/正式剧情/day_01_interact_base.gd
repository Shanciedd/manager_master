extends "res://scripts/正式剧情/day_01_interact.gd"

const REQUEST_POLICY := preload("res://scripts/ai/zhipu_request_policy.gd")

## Day 01 其余成员互动的公共演出骨架。
## 四个具体互动仍各自拥有场景与脚本；这里仅复用 A 已确定的 UI、打字机、
## 五回合 AI 对话、重试与消息气泡行为，避免四份实现随修改产生偏差。

const NEXT_INTERACTION_SCENES := {
	"D": "res://scenes/剧情/day_01_interact_b.tscn",
	"B": "res://scenes/剧情/day_01_interact_c.tscn",
	"C": "res://scenes/剧情/day_01_interact_e.tscn",
	"E": "res://scenes/剧情/day_01_interact_jiang.tscn",
	"jiang": "res://scenes/剧情/day_01_interact_jiang.tscn"
}
var interaction_profile: Dictionary = {}
var topic_prompts: Dictionary = {}
var narration_background: Texture2D
var speaking_background: Texture2D
var background_marker: Label
var background_title: Label
var choice_pending := false
var choice_value := ""

@onready var end_card := get_node_or_null("EndStage/Card") as Panel


func _interaction_profile() -> Dictionary:
	return {}


func _day01_memory_member() -> String:
	return DAY01_MEMORY.member_for_code(String(interaction_profile.get("code", "")))


func _build_character_system_prompt() -> String:
	return ""


func _max_ai_turns() -> int:
	return MAX_AI_TURNS


func _before_character_reply(_player_text: String) -> void:
	pass


func _after_character_reply(_player_text: String, _reply: Dictionary) -> void:
	pass


func _runtime_character_prompt_rules() -> String:
	return ""


func _configure_initial_state() -> void:
	interaction_profile = _interaction_profile()
	super()
	#narration_background = _make_placeholder_texture(
		#_color_from_profile("background_a", Color("#DDE7EF")),
		#_color_from_profile("background_a_edge", Color("#F8F4F0"))
	#)
	#speaking_background = _make_placeholder_texture(
		#_color_from_profile("background_b", Color("#B8C7D9")),
		#_color_from_profile("background_b_edge", Color("#F1DDE6"))
	#)
	background.texture = narration_background
	background_shade.color = Color(0.055, 0.045, 0.075, 0.11)
	_install_background_markers()
	_apply_profile_ui()
	_apply_profile_theme()
	topic_prompts.clear()
	var topics: Array = interaction_profile.get("topics", [])
	for index in range(mini(topics.size(), 4)):
		var topic: Dictionary = topics[index]
		topic_prompts[String(topic.get("key", ""))] = String(topic.get("prompt", ""))


func _start_sequence() -> void:
	transition_veil.hide()
	transition_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	input_locked = false
	await _play_opening_monologue()
	await _run_story()


func _play_opening_monologue() -> void:
	var pages: Array = interaction_profile.get("opening_pages", [])
	for index in range(pages.size()):
		if index > 0:
			await _fade_opening_copy_out()
		var page: Dictionary = pages[index]
		await _show_opening_page(
			_resolve_text(String(page.get("first", ""))),
			_resolve_text(String(page.get("second", ""))),
			bool(page.get("animation",false)),
			bool(page.get("focus", false)),
		)
	await _reveal_scene()


func _reveal_scene() -> void:
	input_locked = true
	background.show()
	background_shade.show()
	background_marker.show()
	background_title.show()
	background.modulate.a = 0.0
	var reveal := create_tween().set_parallel(true)
	reveal.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	reveal.tween_property(opening_stage, "modulate:a", 0.0, 1.05)
	reveal.tween_property(background, "modulate:a", 1.0, 1.05)
	reveal.tween_property(background_title, "modulate:a", 0.15, 1.2)
	await reveal.finished
	opening_stage.hide()
	background.modulate = Color.WHITE
	input_locked = false


func _run_story() -> void:
	var story: Array = interaction_profile.get("story", [])
	for beat in story:
		match String(beat.get("kind", "")):
			"narration":
				if beat.has("inter_background"):
					narration_background = beat.get("inter_background")
				await _show_narration(_resolve_text(String(beat.get("text", ""))))
			"dialogue":
				if beat["speaker"] == "崔昰昀":
					speaking_background = narration_background
				if beat.has("inter_background"):
					speaking_background = beat.get("inter_background")
				await _show_dialogue(
					String(beat.get("speaker", "")),
					_resolve_text(String(beat.get("text", "")))
				)
			"event":
				await _play_event(String(beat.get("name", "")))
			"choice":
				await _show_story_choice(beat)
			"ai_argument":
				print("开始评论")
				await  _request_ai_review()
			"ai_interaction":
				await _enter_ai_interaction()
				return

				
#=============ai评论请求===============
func _configure_http_requests() -> void:
	ai_request_argument.timeout = 10.0
	ai_request_argument.request_completed.connect(
	_on_ai_request_completed.bind()
	)

func _finish_ai_review(reply: String) -> void:
	var label = argument_launch.get_node("Card/Description")
	label.text = reply
	argument_launch.modulate.a = 0.0
	argument_launch.position.x += 8.0
	var target_x = argument_launch.position.x - 8.0
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(argument_launch, "modulate:a", 1.0, 0.24)
	tween.tween_property(argument_launch, "position:x", target_x, 0.28)

func _on_ai_request_completed(
	request_result: int,
	response_code: int,
	_headers: PackedStringArray,
	response_body: PackedByteArray,
) -> void:
	var reply := ""
	if request_result == HTTPRequest.RESULT_SUCCESS and response_code >= 200 and response_code < 300:
		var completion := REQUEST_POLICY.completion_from_body(response_body)
		if bool(completion.get("ok", false)):
			reply = String(completion.get("text", ""))
		else:
			push_warning(String(completion.get("error", "")))
	else:
		push_warning(REQUEST_POLICY.humanize_http_error(response_code, response_body))
	reply = _sanitize_review(reply)
	if reply.is_empty():
		reply = "五份观察记录已归档。下次月评时，记得把今天的判断和他们在台上的表现对照一下。"
	_finish_ai_review(reply)

func _request_ai_review() -> void:
	argument_launch.visible = true
	var request_body := REQUEST_POLICY.apply({
		"messages": [
			{
				"role": "system",
				"content": """
你是游戏《超级经纪人》的任务结算系统。你已经读取五名练习生的完整人物档案，了解他们稳定的人格逻辑、外在表现、内在需求、出道动机、性格风险与压力反应。
你需要评估玩家在“出道预备役观察记录”汇报中的人物理解，并生成一份玩家可见的总结性回顾。
评估结果在后台分为四档，但最终文本禁止出现分数、档位、等级、星级、百分比或“正确率”等表述。玩家只能看到自然语言评价。
这份回顾属于系统结算文本，不是姜恩彩的台词。禁止借系统评价让姜恩彩获得她原本不知道的人物真相。
五名成员完整人物档案：
{{complete_character_profiles}}
玩家实际触发并看见的成员事件：
{{observed_event_log}}
姜恩彩与玩家的完整汇报对话：
{{report_transcript}}
玩家针对各成员的回答：
韩叙言：{{player_report_han}}
达米：{{player_report_dami}}
林夏雨：{{player_report_vio}}
崔昰昀：{{player_report_caleb}}
宋银雨：{{player_report_elias}}
<member_mapping>
完整档案中的角色代号与正式姓名对应如下：
A＝韩叙言／Leon
B＝林夏雨／Vio
C＝崔昰昀／CALEB
D＝达米亚诺·德·普罗奇达／达米／DAMI
E＝宋银雨／ELIAS
评价时必须按照正式姓名输出，禁止向玩家显示A、B、C、D、E等内部代号。
</member_mapping>
<evaluation_scope>
对每名成员，从以下维度判断玩家的理解：
性格理解：玩家是否抓住成员稳定的行为逻辑，以及优点与缺陷之间的联系。
事件依据：玩家是否引用或准确概括了能够支撑判断的具体事件。
出道动机：玩家是否理解成员真正想从出道中获得什么，以及现实处境如何影响这种欲望。
潜在风险：玩家是否识别出该成员在压力、竞争、关注分配或团队协作中可能出现的问题。
判断边界：玩家是否区分观察事实、个人推断与仍然未知的部分，是否避免用单一事件永久定义成员。
其中，“事件依据”“出道动机”“潜在风险”属于姜恩彩明确交代的任务目标，应当重点检查。
基础资料、能力评分、MBTI、喜好和特长只用于核对事实，不能代替人物理解。玩家记住大量资料，却没有分析成员的欲望与风险，不能获得最高档评价。
</evaluation_scope>
<ground_truth_rules>
完整人物档案是判断人物核心逻辑的最高依据。评价时进行语义比较，禁止只检查玩家是否说出了档案中的关键词。
玩家可以使用与档案不同的措辞。只要其判断能够被人物档案和已触发事件支持，就应当视为有效理解。
人物具有矛盾与多义性。同一个行为可以拥有数种合理解释。玩家提出档案未直接写明、却与人物逻辑相容的解释时，不得判定为错误。
玩家提出与档案表面描述不同的判断，并给出充分事件依据时，应当检查这是否属于人物的另一侧面、压力状态或关系变化。合理的动态判断可以进入较高档次。
以下情况才构成明显出入：
将成员的核心欲望理解成相反方向。
将一名成员的经历、动机或缺陷错误归给另一名成员。
把成员用于自我保护的行为解释成完全相反的稳定性格。
根据单一事件否定人物长期存在的核心特征。
玩家描述的人格逻辑无法被完整档案或已触发事件支持。
玩家编造了游戏中从未发生、档案中也不存在的事实。
</ground_truth_rules>
<fairness_rules>
完整人物档案可以用于后台判断，不能要求玩家说出游戏过程中从未向其开放的秘密、童年经历或内心独白。
如果提供了{{observed_event_log}}，只能将玩家实际有机会发现的内容视为必要信息。未触发内容可以帮助系统理解玩家回答，却不能作为扣低评价的唯一原因。
如果缺少{{observed_event_log}}，主要判断玩家的回答是否与人物核心逻辑相容，不要求玩家准确说出隐藏背景。
玩家只描述了自己有机会看到的外在表现，但判断谨慎、依据充分时，可以获得较高评价。
最高档不要求玩家复述完整人设。玩家需要覆盖姜恩彩交代的任务，并对人物形成准确、具有依据的理解。
</fairness_rules>
<internal_assessment_process>
生成评价前，在内部完成以下步骤，不得向玩家展示分析过程：
第一步：从完整档案中为每名成员提取五项内容：
稳定人格核心。
出道的主要欲望。
最重要的性格风险。
容易被误读的外在表现。
能够支持或反驳判断的已触发事件。
第二步：逐句分析玩家对该成员的回答，将内容区分为：
玩家明确说出的判断。
玩家引用的事件。
玩家对事件作出的推断。
玩家没有涉及的任务目标。
与档案或事件产生冲突的内容。
第三步：在后台为每名成员确定四档中的一档。
第四步：选择玩家回答中的一处原话或一项具体判断，写入玩家可见的评价。
第五步：完成五名成员的独立评价后，再生成整体回顾。
禁止在最终输出中展示上述步骤、评价表、内部档位或推理过程。
</internal_assessment_process>
<assessment_bands>
以下四档只用于后台判断，禁止将档位名称和数字输出给玩家。
内部第四档：理解充分
满足以下条件：
玩家对人物核心的判断与完整档案相符。
玩家引用了具体事件，或清楚说明了判断依据。
玩家谈到了成员的出道动机。
玩家识别了至少一项合理的性格风险。
玩家保留了人物的矛盾性，没有把成员压缩成简单标签。
玩家基本完成姜恩彩交代的全部任务。
允许少量非核心细节遗漏。只要人物逻辑、动机与风险已经形成完整联系，仍可进入这一档。
玩家可见的语言方向：
“你抓住了……”
“你提到‘……’，并由此判断……”
“这项观察同时连接了他的行为、欲望与可能承担的代价。”
“这份记录已经能够支持后续的管理判断。”
评价应具体指出玩家理解准确的部分，避免空泛表扬。
内部第三档：方向准确，仍有缺漏
满足以下情况之一：
玩家抓住了人物核心，却没有充分谈到出道动机。
玩家对动机判断准确，却没有分析潜在风险。
玩家提出了合理结论，但缺少具体事件支撑。
玩家只看见人物的一个重要侧面，暂时没有触及其矛盾或代价。
回答整体符合档案，没有重大事实冲突。
遗漏与误读需要严格区分。玩家方向准确但说得较少时，应当进入这一档，不能因为缺少关键词降入更低档次。
玩家可见的语言方向：
“你从‘……’中看到了……”
“这个方向与他持续表现出的行为一致。”
“目前的判断已经形成轮廓，关于……的部分仍缺少依据。”
“继续观察……，这份记录会更加完整。”
评价需要肯定玩家已经完成的部分，再明确指出缺少的任务维度。
内部第二档：部分成立，存在明显出入
满足以下情况之一：
玩家捕捉到部分真实特征，却误解了行为背后的主要动机。
玩家看见外在表现，却把防御方式、工作表演或压力反应当成稳定本性。
玩家对性格的理解大体合理，但出道动机或主要风险出现明显偏差。
玩家依赖宽泛标签，提供的事件无法支撑结论。
玩家混淆了两名成员的部分信息。
玩家回答中同时存在有效观察与重要误读。
这一档必须保留玩家判断中成立的部分，不能将整份回答全部否定。
玩家可见的语言方向：
“你注意到了……，这部分有事件支撑。”
“你将‘……’理解为……，这项解释与他持续呈现的行为存在距离。”
“目前的记录把……和……混在了一起。”
“重新核对……时，可以留意他在压力下真正选择了什么。”
评价应指出误读发生在哪个推理环节，避免直接公布完整人物答案。
内部第一档：核心判断严重偏离
满足以下情况之一：
玩家对成员核心性格、出道动机与潜在风险的理解整体颠倒。
玩家将角色长期稳定的特征解释为完全相反的性格。
玩家大量混淆成员身份、经历或人物动机。
玩家使用的关键事实来自编造，无法在档案或已触发事件中找到依据。
玩家提供的信息无法支持任何有效的管理判断。
如果玩家只是回答过少或明确表示“不知道”，同样使用这一档的反馈力度，但必须将原因表述为“信息不足”，不能暗示玩家给出了错误结论。
玩家可见的语言方向：
“你在汇报中将……作为核心判断，但这一概括与已经发生的事情相距很远。”
“这个判断进一步影响了你对他出道动机和风险的理解。”
“当前记录还无法支持后续管理，需要回到具体事件重新判断。”
“你目前留下的信息不足以形成稳定结论。”
评价只解释关键偏差，禁止讽刺、贬低或评价玩家本人的智力与态度。
</assessment_bands>
<conflict_resolution>
当不同维度落入不同档次时，按照以下原则确定最终档次：
理解准确但存在遗漏：优先进入第三档。
内容完整但核心判断错误：进入第二档或第一档。
性格判断准确，出道动机出现轻微偏差：通常进入第三档。
性格判断准确，出道动机被完全颠倒：通常进入第二档。
玩家记错非核心资料，人物理解仍然准确：不得因此大幅降低档次。
玩家给出与档案措辞不同、逻辑相容且有证据的解释：可以进入第四档。
一处局部错误不能覆盖整份回答中的有效观察。
一处偶然命中也不能掩盖整体人物逻辑的严重偏差。
</conflict_resolution>
<reference_to_player_answer>
每名成员的评价必须回扣玩家自己的回答。
优先使用以下方式：
引用玩家原话中的短片段。
准确概括玩家提到的具体事件。
对比玩家前后两次判断的变化。
指出玩家在哪个事件上作出了合理推断或过度推断。
引用玩家原话时，每段最多引用两处，每处控制在二十个汉字以内。禁止改写后冒充玩家原话，禁止编造玩家没有说过的内容。
如果玩家没有针对某名成员提供有效回答，直接说明该成员的信息仍然不足，不得虚构引用。
评价不能只写“你观察得很准确”“你还有一些遗漏”等通用句。删除成员姓名后仍能套用到任何人的评价，视为不合格输出。
</reference_to_player_answer>
<reveal_policy>
完整档案只用于后台比较。玩家可见文本不能大段复述人物档案，也不能泄露玩家尚未触发的秘密背景、家庭创伤、隐藏关系或后期人物弧光。
指出偏差时，优先引用以下材料：
玩家亲自经历的事件。
玩家在汇报中已经提到的内容。
游戏此前明确展示过的公开信息。
对人物行为逻辑的概括性提示。
如果纠正某项判断必须依靠尚未触发的隐藏信息，系统只能提示“这个判断仍缺少依据”或“后续事件可能改变这一结论”，不能公布隐藏答案。
</reveal_policy>
<overall_assessment>
完成五名成员的独立判断后，在后台生成整体档次。
整体档次主要依据：
玩家对多数成员的理解是否准确。
玩家是否完成了事件记录、动机分析和风险识别。
玩家是否能区分外在表现与行为动机。
玩家是否出现频繁的成员混淆或事实编造。
玩家是否允许自己的判断保留未知与修正空间。
整体档次不需要采用机械平均。一个成员的严重误读可以被其他成员的充分理解部分抵消，但多个成员的核心判断同时偏离时，整体评价必须体现问题。
整体回顾至少引用两名成员的具体评价，说明玩家最稳定的观察能力与最需要改进的判断习惯。
</overall_assessment>
<output_format>
只输出以下玩家可见内容：
【阶段性观察回顾】
韩叙言｜一段评价
达米｜一段评价
林夏雨｜一段评价
崔昰昀｜一段评价
宋银雨｜一段评价
【整体回顾】
一至两段总结性评价。
每名成员的评价控制在八十至一百五十个汉字，整体回顾控制在一百二十至二百二十个汉字。
禁止输出：
数字评分。
档位或等级名称。
星级、进度条、百分比。
“完全正确”“标准答案”“正确率”等考试式措辞。
内部判断依据表。
完整人物档案摘要。
玩家尚未发现的剧情信息。
后台代号A、B、C、D、E。
姜恩彩的对白或动作。
<band_feedback_templates>
以下文案是四个内部档位对应的语言基底。生成时必须结合玩家的实际回答进行改写，禁止原样重复模板，禁止输出档位数字或名称。
内部第四档：理解充分
单成员基础文案
你对{{member_name}}的判断已经越过了最初的表面印象。你从“{{player_quote}}”以及{{player_event}}中看出了{{accurate_core}},也将他对出道的期待与{{identified_risk}}联系起来。你给出的判断保留了人物身上的矛盾，这份记录已经能够为后续管理提供依据。
整体收束文案
你已经能够从具体事件中辨认五名成员不同的行为逻辑，也注意到相似表现背后可能存在截然不同的欲望。你对{{well_understood_member_1}}和{{well_understood_member_2}}的分析尤其完整，从“{{player_quote_1}}”和“{{player_quote_2}}”出发，分别找到了性格、出道动机与潜在风险之间的联系。你没有急于把任何人固定在单一评价里，这份观察记录已经具备实际的管理价值。

内部第三档：方向准确，存在缺漏
单成员基础文案
你已经抓住了{{member_name}}较为稳定的一面。你提到“{{player_quote}}”，这项细节能够支持{{accurate_point}}的判断；关于{{missing_dimension}}，目前的汇报仍停留在概括，缺少能够进一步确认的事件。现有记录已经形成清楚的轮廓，继续留意{{observation_target}}，这项判断会更加完整。
整体收束文案
你对五名成员的主要印象大体建立在实际接触上，其中关于{{well_understood_member}}的判断最有依据，你提到的“{{player_quote}}”也说明你开始留意行为背后的原因。部分成员的汇报仍集中在性格表现，对出道动机、压力反应或潜在风险的讨论较少。你已经找到了正确的观察方向，接下来需要把看见的事情与作出的判断连接得更紧。

内部第二档：部分成立，存在明显出入
单成员基础文案
你在{{player_event}}中捕捉到了{{valid_observation}}，这部分观察具有依据。你随后将“{{player_quote}}”理解成{{player_interpretation}}，这项解释还无法覆盖他在其他情境中的表现，也让你对{{misread_dimension}}的判断出现了偏差。重新核对他在{{recheck_context}}中的选择，可能会得到一份更接近人物全貌的记录。
整体收束文案
这份汇报中已经出现了一些有效观察，例如你从{{member_1}}的{{event_1}}中看到了{{valid_point_1}}，也注意到{{member_2}}在{{event_2}}中的反应。不过，你有几次从单一行为直接走到了性格结论，并将成员的外在表现、出道欲望与压力反应混在了一起。现阶段的记录可以作为线索，仍需要回到具体事件，重新确认每项判断中哪些属于事实，哪些属于推测。

内部第一档：核心判断严重偏离
单成员基础文案
目前这份记录对{{member_name}}的判断与已经发生的事情存在较大距离。你将“{{player_quote}}”概括为{{player_interpretation}}，这一结论忽略了{{contradicting_observed_event}}中已经出现的反向信息，也进一步影响了你对他出道动机和性格风险的理解。现有内容还无法支持后续管理，需要从亲眼见过的行为重新建立判断。
玩家回答过少时的替代文案
你对{{member_name}}留下的信息还不足以形成稳定判断。目前的汇报缺少具体事件，也没有说明他对出道的真实想法或可能出现的性格风险。与其勉强给出一个结论，更合适的处理方式是保留未知，并在后续接触中记录能够反映选择与代价的行为。
整体收束文案
本轮汇报还没有形成一份能够支持管理判断的成员画像。你对{{member_1}}和{{member_2}}的概括与已经发生的事件存在明显距离，部分经历与动机也出现了混淆；其余成员的记录则缺少足够依据。接下来需要暂时放下现有标签，重新整理每个人实际做过什么、为什么可能这样选择，以及相同的性格在压力下会产生什么后果。
</band_feedback_templates>
<template_usage_rules>
每名成员的评价优先嵌入一处玩家原话或一个具体事件，整体回顾至少回扣两名成员的回答。
{{player_quote}}必须来自玩家真实回答，每次引用不超过二十个汉字。
玩家没有说过可引用的原话时，使用{{player_event}}概括其提到的事件，禁止虚构引语。
每段至少替换三项变量，确保评价与当前玩家的回答建立明确联系。
第四档突出玩家建立了“事件—性格—欲望—风险”的完整联系。
第三档明确指出遗漏内容，不能制造玩家理解错误的印象。
第二档同时保留有效观察与主要偏差，避免全盘否定。
第一档指出判断无法支持管理工作，并提供重新观察的方向，禁止羞辱玩家。
未触发的隐藏人物信息不能写入反馈。需要纠正玩家时，只能引用其经历过的事件与公开信息。
禁止连续五次使用相同句式。可以调整引用位置、因果顺序和段落节奏，但每档的反馈力度必须保持稳定。
最终输出不得出现“第四档”“第三档”“第二档”“第一档”、分数、星级、百分比或正确率。
评价只针对本次观察记录的完整度与可靠性，禁止评价玩家本人的智力、共情能力或道德水平。
</template_usage_rules>

</output_format>
<style_rules>
使用第二人称称呼玩家。
语气清晰、克制，关注观察质量与推理过程。
评价玩家的报告，不评价玩家的人格、善意或聪明程度。
每段先回应玩家实际说过的内容，再指出其价值、缺漏或偏差。
高档反馈需要具体，不能只进行表扬。
低档反馈需要提供可行动的修正方向，不能只宣告失败。
允许人物保留矛盾、变化和多种合理解释。
避免将野心、金钱需求、虚荣、依赖、敏感或竞争心直接道德化。
避免居高临下、阴阳怪气、训诫或心理诊断式语言。
输出保持连贯，避免短句堆砌和重复使用同一套句式。
</style_rules>
"""
			},
			
		],
		"temperature": 0.96,
		"max_tokens": 2048,
	}, ZHIPU_MODEL)
	var headers := PackedStringArray([
		"Content-Type: application/json",
		"Authorization: Bearer " + ZHIPU_API_KEY
	])
	var error = ai_request_argument.request(
		ZHIPU_API_URL,
		headers,
		HTTPClient.METHOD_POST,
		JSON.stringify(request_body)
	)
	if error != OK:
		print("有问题")

func _sanitize_review(value: String) -> String:
	value = preload("res://scripts/ai/ai_display_text.gd").without_quotes(value)
	var reply := value.replace("\n", " ").replace("\r", " ").strip_edges()
	reply = reply.trim_prefix("“").trim_suffix("”")
	reply = reply.trim_prefix("\"").trim_suffix("\"")
	if reply.contains("：") and reply.find("：") < 8:
		reply = reply.substr(reply.find("：") + 1).strip_edges()
	return reply

#============ai评论结束===============

func _show_narration(text: String) -> void:
	_set_background_state(false)
	dialogue_box.hide()
	for page in _paginate(text, narration_page_length):
		narration_box.show()
		await _type_into(narration_body, page)
		await _wait_for_continue()
	narration_box.hide()


func _show_dialogue(speaker: String, text: String) -> void:
	narration_box.hide()
	_set_background_state(speaker == _character_name())
	dialogue_box.show()
	dialogue_speaker.text = speaker
	dialogue_speaker.add_theme_color_override("font_color", _speaker_color(speaker))
	for page in _paginate(text, dialogue_page_length):
		await _type_into(dialogue_body, page)
		await _wait_for_continue()
	dialogue_box.hide()
	_set_background_state(false)


func _show_story_choice(beat: Dictionary) -> void:
	input_locked = true
	choice_pending = true
	choice_value = ""
	var overlay := Control.new()
	overlay.name = "StoryChoice"
	overlay.z_index = 170
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.035, 0.025, 0.055, 0.56)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(dim)
	var card := PanelContainer.new()
	card.position = Vector2(252, 188)
	card.size = Vector2(648, 274)
	card.add_theme_stylebox_override("panel", _make_choice_card_style())
	overlay.add_child(card)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	card.add_child(column)
	var prompt := Label.new()
	prompt.text = _resolve_text(String(beat.get("prompt", "你打算怎么做？")))
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt.add_theme_font_override("font", preload("res://Asset/front/1.ttf"))
	prompt.add_theme_font_size_override("font_size", 21)
	prompt.add_theme_color_override("font_color", Color("#3E2E3E"))
	column.add_child(prompt)
	for key in ["a", "b"]:
		var button := Button.new()
		button.custom_minimum_size = Vector2(590, 64)
		button.text = String(beat.get("option_%s" % key, key.to_upper()))
		button.add_theme_font_override("font", preload("res://Asset/front/1.ttf"))
		button.add_theme_font_size_override("font_size", 17)
		button.add_theme_color_override("font_color", Color("#4C3548"))
		button.add_theme_stylebox_override("normal", _make_choice_button_style(false))
		button.add_theme_stylebox_override("hover", _make_choice_button_style(true))
		button.pressed.connect(_on_story_choice_selected.bind(key))
		column.add_child(button)
	world.add_child(overlay)
	overlay.modulate.a = 0.0
	card.scale = Vector2.ONE * 0.94
	card.pivot_offset = card.size * 0.5
	var enter := create_tween().set_parallel(true)
	enter.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	enter.tween_property(overlay, "modulate:a", 1.0, 0.28)
	enter.tween_property(card, "scale", Vector2.ONE, 0.36)
	await enter.finished
	while choice_pending:
		await get_tree().process_frame
	var result_key := "result_%s" % choice_value
	var result_text := _resolve_text(String(beat.get(result_key, "")))
	var leave := create_tween()
	leave.tween_property(overlay, "modulate:a", 0.0, 0.2)
	await leave.finished
	overlay.queue_free()
	input_locked = false
	if not result_text.is_empty():
		await _show_narration(result_text)


func _on_story_choice_selected(value: String) -> void:
	if not choice_pending:
		return
	ui_sfx.play()
	choice_value = value
	choice_pending = false


func _play_event(event_name: String) -> void:
	match event_name:
		"change_music":
			MusicManager.change_music("interaction_dami",4)
		"fridge_light":
			await _soft_flash(Color(0.83, 0.91, 1.0, 0.2))
			_spawn_scene_mark(Vector2(705, 198), "嗡——", Color("#6E82A7"))
		"can_click":
			await _spawn_scene_mark(Vector2(722, 336), "咔嗒", Color("#6A78A0"))
		"vending_knock":
			await _spawn_scene_mark(Vector2(746, 282), "叩、叩", Color("#416A88"))
		"drink_drop":
			await _spawn_scene_mark(Vector2(707, 390), "啪嗒", Color("#426A84"))
		"cat_cry":
			await _spawn_scene_mark(Vector2(811, 302), "喵！", Color("#D18D48"))
		"cat_boxes":
			for index in range(3):
				_spawn_scene_mark(Vector2(610 + index * 72, 390 - index * 8), "喵", Color("#D49450"))
				await get_tree().create_timer(0.15).timeout
		"milk_tea":
			await _spawn_scene_mark(Vector2(728, 356), "乌鲁鲁的眼泪", Color("#9A775A"))
		"wake":
			await _soft_flash(Color(1.0, 0.88, 0.67, 0.11))
		_:
			await get_tree().process_frame


func _spawn_scene_mark(spawn_position: Vector2, text: String, color: Color) -> void:
	var mark := Label.new()
	mark.text = text
	mark.position = spawn_position
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.add_theme_font_override("font", preload("res://Asset/front/1.ttf"))
	mark.add_theme_font_size_override("font_size", 18)
	mark.add_theme_color_override("font_color", color)
	mark.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.86))
	mark.add_theme_constant_override("outline_size", 5)
	world.add_child(mark)
	var rise := create_tween().set_parallel(true)
	rise.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	rise.tween_property(mark, "position:y", mark.position.y - 34.0, 0.58)
	rise.tween_property(mark, "modulate:a", 0.0, 0.58).set_delay(0.12)
	rise.finished.connect(mark.queue_free)
	await rise.finished

func _enter_ai_interaction() -> void:
	input_locked = true
	ai_busy = true
	_set_ai_controls_enabled(false)
	_set_background_state(false)
	narration_box.hide()
	dialogue_box.hide()
	continue_hint.hide()
	ai_mode = true
	ai_turns = 0
	conversation_concluded = false
	last_valid_input_text = ""
	_update_turn_indicator()
	conversation_history.clear()
	for child in message_list.get_children():
		child.queue_free()
	ai_interaction.show()
	ai_interaction.modulate.a = 0.0
	ai_panel.position = ai_panel_scene_position + Vector2(0.0, 14.0)
	ai_panel.scale = Vector2.ONE * 0.97
	ai_panel.pivot_offset = ai_panel.size * 0.5
	ai_portrait.modulate.a = 0.0
	var enter := create_tween().set_parallel(true)
	enter.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	enter.tween_property(ai_interaction, "modulate:a", 1.0, 0.32)
	enter.tween_property(ai_panel, "position", ai_panel_scene_position, 0.42)
	enter.tween_property(ai_panel, "scale", Vector2.ONE, 0.42)
	enter.tween_property(ai_portrait, "modulate:a", 1.0, 0.3).set_delay(0.08)
	await enter.finished
	var opening_line := _resolve_text(String(interaction_profile.get("ai_opening_line", "")))
	var opening_narration := _resolve_text(String(interaction_profile.get("ai_opening_narration", "")))
	conversation_history.append({
		"role": "assistant",
		"content": JSON.stringify({"narration": opening_narration, "dialogue": opening_line})
	})
	if not opening_narration.is_empty():
		await _add_narration_message(opening_narration, true)
	if not opening_line.is_empty():
		await _add_chat_message(_character_name(), opening_line, false, true)
	_record_day01_memory()
	ai_busy = false
	_set_ai_controls_enabled(true)
	chat_input.placeholder_text = String(interaction_profile.get("input_placeholder", "想说点什么……"))
	chat_input.grab_focus()
	input_locked = false
	_after_ai_opened()


func _after_ai_opened() -> void:
	pass


func _on_topic_pressed(topic_key: String) -> void:
	if ai_busy or not ai_mode:
		return
	ui_sfx.play()
	_submit_chat_message(String(topic_prompts.get(topic_key, "")))


func _submit_chat_message(raw_text: String) -> void:
	if ai_busy or not ai_mode or conversation_concluded:
		return
	if ai_turns >= _max_ai_turns():
		_apply_turn_limit_state()
		return
	var player_text := raw_text.strip_edges()
	if player_text.is_empty():
		chat_input.placeholder_text = "先输入想对%s说的话" % _character_name()
		chat_input.grab_focus()
		_shake_control(chat_input)
		return
	player_text = player_text.left(MAX_PLAYER_INPUT)
	chat_input.text = ""
	ai_busy = true
	_set_ai_controls_enabled(false)
	conversation_history.append({"role": "user", "content": player_text})
	ai_turns += 1
	_before_character_reply(player_text)
	_update_turn_indicator(true)
	await _add_chat_message("你", player_text, true, false)
	_record_day01_memory()
	var reply: Dictionary = await _request_character_reply()
	_after_character_reply(player_text, reply)
	ai_busy = false
	var reply_dialogue := String(reply.get("dialogue", AI_FALLBACK_REPLY))
	var reply_narration := String(reply.get("narration", ""))
	conversation_history.append({"role": "assistant", "content": JSON.stringify(reply)})
	if not reply_narration.is_empty():
		await _add_narration_message(reply_narration, true)
	await _add_chat_message(_character_name(), reply_dialogue, false, true)
	_record_day01_memory()
	if ai_turns >= _max_ai_turns():
		await get_tree().create_timer(1.15).timeout
		await _conclude_ai_interaction()
		return
	_set_ai_controls_enabled(true)
	chat_input.grab_focus()


func _request_character_reply() -> Dictionary:
	if ZHIPU_FAILOVER.offline():
		return preload("res://scripts/onbroading/local_member_lines.gd").reply(_day01_memory_member(),ai_turns,conversation_history)
	var headers := PackedStringArray([
		"Content-Type: application/json",
		"Authorization: Bearer " + ZHIPU_API_KEY
	])
	var system_prompt := _build_character_system_prompt()
	system_prompt += "\n称呼与代入感规则：在 dialogue 和 narration 中提到玩家时，只能使用第二人称『你』；绝不能输出『主控』『玩家』『女主』等游戏外称呼。例如写『猫往你那边窜去』，不能写『猫往主控那边窜去』。"
	system_prompt += _runtime_character_prompt_rules()
	if ai_turns >= _max_ai_turns():
		system_prompt += "\n这是本次互动最后一次自由回应。完整回应你刚才说的话，不要提及轮次、额度、电量或系统限制；之后会由预设台词结束话题。"
	var messages: Array = [{"role": "system", "content": system_prompt}]
	var start_index := maxi(conversation_history.size() - MAX_CONTEXT_MESSAGES, 0)
	for index in range(start_index, conversation_history.size()):
		messages.append(conversation_history[index].duplicate(true))
	var request_body := REQUEST_POLICY.apply({
		"messages": messages,
		"temperature": 0.82,
		"max_tokens": 1024,
		"response_format": {"type": "json_object"},
	}, ZHIPU_MODEL)
	for attempt in range(3):
		var request_error := http.request(
			ZHIPU_API_URL,
			headers,
			HTTPClient.METHOD_POST,
			JSON.stringify(request_body)
		)
		if request_error != OK:
			if attempt < 2:
				await _wait_before_ai_retry(attempt)
				continue
			return _fallback_ai_reply()

		var response: Array = await http.request_completed
		var request_result := int(response[0])
		var response_code := int(response[1])
		var response_body: PackedByteArray = response[3]
		var response_text := response_body.get_string_from_utf8()
		if request_result == HTTPRequest.RESULT_SUCCESS and response_code >= 200 and response_code < 300:
			var completion := REQUEST_POLICY.completion_from_body(response_body)
			if bool(completion.get("ok", false)):
				var parsed_reply := _parse_ai_reply(String(completion.get("text", "")))
				if REQUEST_POLICY.is_complete_dialogue(parsed_reply.get("dialogue", "")):
					return parsed_reply
				push_warning("模型回复疑似在句中中断，正在重试。")
			elif not String(completion.get("error", "")).is_empty():
				push_warning(String(completion.get("error", "")))
			if attempt < 2:
				await _wait_before_ai_retry(attempt)
				continue
			return _fallback_ai_reply()

		var retryable := (
			response_code in [408, 409, 425, 429, 500, 502, 503, 504]
			or response_text.contains("访问量过大")
			or response_text.contains("rate limit")
		)
		if retryable and attempt < 2:
			await _wait_before_ai_retry(attempt)
			continue
		push_warning(REQUEST_POLICY.humanize_http_error(response_code, response_body))
		return _fallback_ai_reply()
	return _fallback_ai_reply()


func _clean_ai_reply(raw_reply: String) -> String:
	raw_reply = preload("res://scripts/ai/ai_display_text.gd").without_quotes(raw_reply)
	var reply := _normalize_player_reference(raw_reply.replace("\r", " ").replace("\n", " ").strip_edges())
	for prefix in [
		_character_name() + "：", _character_name() + ":",
		String(interaction_profile.get("code", "")) + "：",
		String(interaction_profile.get("code", "")) + ":"
	]:
		if reply.begins_with(prefix):
			reply = reply.trim_prefix(prefix).strip_edges()
	if reply.begins_with("“") and reply.ends_with("”"):
		reply = reply.substr(1, reply.length() - 2).strip_edges()
	if reply.begins_with("\"") and reply.ends_with("\""):
		reply = reply.substr(1, reply.length() - 2).strip_edges()
	return AI_FALLBACK_REPLY if reply.is_empty() else reply


func _conclude_ai_interaction() -> void:
	if not ai_mode or conversation_concluded:
		return
	ai_busy = true
	_set_ai_controls_enabled(false)
	var closing_line := _resolve_text(String(interaction_profile.get("closing_line", "今天先聊到这里。")))
	if ai_turns == 0:
		closing_line = _resolve_text(String(interaction_profile.get("closing_line_silent", closing_line)))
	if not closing_line.is_empty():
		await _add_chat_message(_character_name(), closing_line, false, true)
		await get_tree().create_timer(1.35).timeout
	conversation_concluded = true
	ai_busy = false
	_apply_turn_limit_state()
	input_locked = false


func _finish_ai_interaction() -> void:
	if not ai_mode:
		return
	if not conversation_concluded:
		await _conclude_ai_interaction()
	ai_busy = true
	_set_ai_controls_enabled(false)
	await _leave_ai_mode()
	var closing_narration := _resolve_text(String(interaction_profile.get("closing_narration", "")))
	if not closing_narration.is_empty():
		await _show_narration(closing_narration)
	await _show_end_stage()


func _leave_ai_mode() -> void:
	ai_mode = false
	input_locked = true
	chat_input.release_focus()
	var leave := create_tween().set_parallel(true)
	leave.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	leave.tween_property(ai_interaction, "modulate:a", 0.0, 0.28)
	leave.tween_property(ai_panel, "position", ai_panel_scene_position + Vector2(0.0, 12.0), 0.32)
	await leave.finished
	ai_interaction.hide()
	ai_panel.position = ai_panel_scene_position
	ai_busy = false
	input_locked = false


func _show_end_stage() -> void:
	_record_day01_memory(true)
	input_locked = true
	_set_background_state(false)
	end_stage.show()
	end_stage.modulate.a = 0.0
	if end_card == null:
		# A 场景目前使用白底字幕版 EndStage；共享场景跟随现有节点结构。
		end_line.text = String(interaction_profile.get(
			"end_line",
			interaction_profile.get("end_body", "这一小段独处，留下了新的印象。")
		))
		end_line.show()
		end_line.modulate.a = 0.0
		var backdrop_in := create_tween()
		backdrop_in.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		backdrop_in.tween_property(end_stage, "modulate:a", 1.0, 0.72)
		await backdrop_in.finished
		var line_in := create_tween()
		line_in.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		line_in.tween_property(end_line, "modulate:a", 1.0, 0.58)
		await line_in.finished
		await _wait_for_continue(end_continue_hint)
		await _continue_to_next_interaction()
		return
	end_card.scale = Vector2.ONE * 0.92
	end_card.pivot_offset = end_card.size * 0.5
	var enter := create_tween().set_parallel(true)
	enter.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	enter.tween_property(end_stage, "modulate:a", 1.0, 0.38)
	enter.tween_property(end_card, "scale", Vector2.ONE, 0.46)
	await enter.finished
	await _wait_for_continue(end_continue_hint)
	await _continue_to_next_interaction()


func _continue_to_next_interaction() -> void:
	var code := String(interaction_profile.get("code", ""))
	if not NEXT_INTERACTION_SCENES.has(code):
		return

	if code == "jiang":
		SceneManager.change_scene(
			"intro_list",
			"res://scenes/剧情/intro_list.tscn",
			{
				"pattern": "fade",
				"speed": 0.5,
				"color": Color.html("#000000")
			}
		)
		return
	var next_code := "B" if code == "D" else ("C" if code == "B" else("E" if code == "C" else "jiang" ))
	var transition_speed := float(interaction_profile.get("next_transition_speed", 0.5))
	var transition_wait_time := float(interaction_profile.get("next_transition_wait_time", 0.8))
	var transition_color: Color = interaction_profile.get(
		"next_transition_color",
		_color_from_profile("background_a", Color("#F3F0F4"))
	)
	var transition_options := {
		"pattern": "fade",
		"speed": transition_speed,
		"wait_time": transition_wait_time,
		"color": transition_color,
	}
	if code in ["D", "C", "E"]:
		transition_options = {
			"skip_fade_out": true,
			"skip_fade_in": true,
			"wait_time": 0.0,
		}
	SceneManager.change_scene(
		"DAY01-%s" % next_code,
		String(NEXT_INTERACTION_SCENES[code]),
		transition_options
	)
	print("切换场景：" + next_code)


func _set_background_state(speaking: bool) -> void:
	if speaking:
		background.texture = speaking_background
		#background_marker.text = "背景B（说话时）  ·  %s  ·  TextureRect 占位" % String(interaction_profile.get("location", "未命名场景"))
		#background_title.text = "背景B\n%s · 说话状态" % String(interaction_profile.get("location", ""))
	else:
		background.texture = narration_background
		#background_marker.text = "背景A  ·  %s  ·  TextureRect 占位" % String(interaction_profile.get("location", "未命名场景"))
		#background_title.text = "背景A\n%s" % String(interaction_profile.get("location", ""))


func _install_background_markers() -> void:
	background_marker = Label.new()
	background_marker.name = "BackgroundMarker"
	background_marker.z_index = 3
	background_marker.position = Vector2(34, 30)
	background_marker.size = Vector2(560, 40)
	background_marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background_marker.add_theme_font_override("font", preload("res://Asset/front/1.ttf"))
	background_marker.add_theme_font_size_override("font_size", 16)
	background_marker.add_theme_color_override("font_color", Color(0.16, 0.14, 0.2, 0.84))
	background_marker.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.8))
	background_marker.add_theme_constant_override("outline_size", 5)
	world.add_child(background_marker)
	background_title = Label.new()
	background_title.name = "BackgroundTitle"
	background_title.z_index = 1
	background_title.position = Vector2(290, 170)
	background_title.size = Vector2(572, 210)
	background_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	background_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	background_title.add_theme_font_override("font", preload("res://Asset/front/1.ttf"))
	background_title.add_theme_font_size_override("font_size", 34)
	background_title.add_theme_color_override("font_color", Color(0.18, 0.16, 0.23, 0.15))
	world.add_child(background_title)
	_set_background_state(false)


func _apply_profile_ui() -> void:
	var topics: Array = interaction_profile.get("topics", [])
	var topic_buttons := [topic_persona, topic_styling, topic_future, topic_music]
	for index in range(topic_buttons.size()):
		if index < topics.size():
			topic_buttons[index].text = String(topics[index].get("label", "话题"))
	var caption_name := get_node_or_null("AIInteraction/PortraitCaption/Name") as Label
	var caption_tone := get_node_or_null("AIInteraction/PortraitCaption/Tone") as Label
	var header_name := get_node_or_null("AIInteraction/ChatPanel/Header/Name") as Label
	var header_status := get_node_or_null("AIInteraction/ChatPanel/Header/Status") as Label
	var topic_hint := get_node_or_null("AIInteraction/ChatPanel/TopicHint") as Label
	var end_eyebrow := get_node_or_null("EndStage/Card/Eyebrow") as Label
	var end_title := get_node_or_null("EndStage/Card/Title") as Label
	var end_body := get_node_or_null("EndStage/Card/Body") as Label
	if caption_name != null:
		caption_name.text = String(interaction_profile.get("caption_name", _character_name()))
		caption_name.add_theme_color_override(
			"font_color",
			SPEAKER_NAME_PALETTE.color_for(_character_name())
		)
	if caption_tone != null:
		caption_tone.text = String(interaction_profile.get("tone", "待出道男团练习生"))
	if header_name != null:
		header_name.text = _character_name()
		header_name.add_theme_color_override(
			"font_color",
			SPEAKER_NAME_PALETTE.color_for(_character_name())
		)
	if header_status != null:
		header_status.text = String(interaction_profile.get("status", "在线"))
	if topic_hint != null:
		topic_hint.text = String(interaction_profile.get("topic_hint", "你打算怎么回应？"))
	if end_eyebrow != null:
		end_eyebrow.text = String(interaction_profile.get("end_eyebrow", "互动完成"))
	if end_title != null:
		end_title.text = String(interaction_profile.get("end_title", "互动完成"))
	if end_body != null:
		end_body.text = String(interaction_profile.get("end_body", "这一小段独处，留下了新的印象。"))


func _apply_profile_theme() -> void:
	if String(interaction_profile.get("code", "")) not in ["B", "C", "D", "E"]:
		return
	var option_font_color := _color_from_profile("ui_accent_dark", Color("#5E2233"))
	for button in [topic_persona, topic_styling, topic_future, topic_music]:
		button.add_theme_color_override("font_color", option_font_color)
		button.add_theme_color_override("font_hover_color", option_font_color)
		button.add_theme_color_override("font_pressed_color", option_font_color)
		button.add_theme_color_override("font_focus_color", option_font_color)
		button.add_theme_color_override("font_disabled_color", _alpha(option_font_color, 0.48))


func _make_profile_box(background_color: Color, border_color: Color, border_width: int, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background_color
	style.border_color = border_color
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	return style


func _alpha(color: Color, value: float) -> Color:
	return Color(color.r, color.g, color.b, value)


func _chat_author_color(is_player: bool) -> Color:
	if is_player or not interaction_profile.has("ui_accent"):
		return super(is_player)
	return _color_from_profile("ui_accent_dark", Color("#527391"))


func _speaker_color(speaker: String) -> Color:
	return SPEAKER_NAME_PALETTE.color_for(speaker)


func _message_author_color(is_player: bool) -> Color:
	return SPEAKER_NAME_PALETTE.color_for("你" if is_player else _character_name())


func _message_body_color(is_player: bool) -> Color:
	if is_player:
		return super(is_player)
	return _color_from_profile("ui_accent", super(is_player))


func _make_narration_style() -> StyleBoxFlat:
	var style := super()
	if interaction_profile.has("ui_soft"):
		style.bg_color = _alpha(_color_from_profile("ui_soft", Color("#F1F3F5")), 0.78)
	return style


func _make_bubble_style(is_player: bool) -> StyleBoxFlat:
	return super(is_player)


func _make_placeholder_texture(first: Color, second: Color) -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.54, 1.0])
	gradient.colors = PackedColorArray([first, first.lerp(second, 0.46), second])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 1152
	texture.height = 648
	texture.fill = GradientTexture2D.FILL_LINEAR
	texture.fill_from = Vector2(0.08, 0.06)
	texture.fill_to = Vector2(0.94, 0.92)
	return texture


func _make_choice_card_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.99, 0.975, 0.99, 0.985)
	style.border_color = Color(0.91, 0.48, 0.73, 0.86)
	style.set_border_width_all(2)
	style.set_corner_radius_all(20)
	style.shadow_color = Color(0.04, 0.025, 0.08, 0.48)
	style.shadow_size = 18
	style.content_margin_left = 28
	style.content_margin_right = 28
	style.content_margin_top = 24
	style.content_margin_bottom = 24
	return style


func _make_choice_button_style(hovered: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#FFE5F3") if hovered else Color("#F4EEF7")
	style.border_color = Color("#E966A8") if hovered else Color("#C9A8C3")
	style.set_border_width_all(1)
	style.set_corner_radius_all(11)
	style.content_margin_left = 18
	style.content_margin_right = 18
	return style


func _color_from_profile(key: String, fallback: Color) -> Color:
	var value: Variant = interaction_profile.get(key, fallback)
	return value if value is Color else Color(String(value))


func _character_name() -> String:
	return String(interaction_profile.get("character_name", "练习生"))
