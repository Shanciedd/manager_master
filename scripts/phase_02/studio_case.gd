extends RefCounted

## 两段参考音共享开头。最后两音在节奏和音高上不同。
const NOTES := [[60, 64, 67, 69, 67, 64], [60, 64, 67, 69, 72, 76]]
const ONSETS := [[0, 2, 4, 6, 8, 10], [0, 2, 4, 6, 7, 9]]
const FILES := [
	["转发记录", "群聊原附件，保留了 A&R 的发送时间。"],
	["母带清单", "制作人签字的版本号与音频指纹。"],
	["练习录像", "三天跟拍，能听清成员耳机里的伴奏。"],
	["当日通告", "18:30 发车，19:30 到棚拍封面。"],
]
const POLICIES := ["让赵幼琳和我一起核对，再向全组说明", "先请成员重唱副歌，争取保留试音", "当场点名，让 A&R 单独解释失误"]
const REACTIONS := {
	"A": "“那张核对表，能发我一份吗？下次我想先自己看一眼。”",
	"B": "“原来我们没听错。”他终于松开攥皱的歌词纸。",
	"C": "“能再听一遍吗？这回我知道，吉他得在哪一拍停了。”",
	"D": "“等会儿拍封面，我站左边吧。右边留给刚才哭鼻子的家伙。”",
	"E": "“我把新拍子写在歌词背面了。你要不要也留一张？”",
}

static func resolve(answer: int, evidence: Array, policy: int, asked: bool) -> Dictionary:
	var matched := answer == 1
	var traced := evidence.has(0) and evidence.has(1)
	var rehearsed := evidence.has(2)
	var buffer := evidence.has(3)
	var minutes := 72 - (0 if matched else 8) - (0 if traced else 6) + (3 if asked else 0)
	var title: String
	var scene: String
	var follow: String
	var bonus := false
	var rapport := 0
	match policy:
		0:
			rapport = 2
			if traced and matched:
				title = "双人署名"
				scene = "两条音频指纹并排亮起。赵幼琳指着群聊附件，第一次抬起头。“V5 是我发的。V7 在这里。”你把自己的名字签在复核栏里。"
				follow = "赵幼琳发来一张空白交接单。复核人一栏，已经替你画好了签名线。"
				bonus = true
			else:
				title = "补签的回执"
				scene = "“先别急着认错。”你把空着的核对栏推过去。赵幼琳跑回工位，翻出了 V5 的发送记录。AM00 让三个人先开嗓，等她把 V7 送来。"
				follow = "赵幼琳发来两张截图。“前辈，今天欠你的那几分钟，我会记得。”"
		1:
			rapport = 1
			minutes -= 4
			if matched and rehearsed:
				title = "抢回半拍"
				scene = "你按下练习录像的暂停键。耳返里的旧旋律还没散，三个人已经跟着 V7 提前半拍进来。AM00 放下外套，把刚才划掉的名字又写了回去。"
				follow = "后座有人用空水瓶敲出那两拍。另两个人听见了，悄悄跟上。"
				bonus = true
			else:
				title = "第二次试音"
				scene = "第一次重唱，三个人各进各的拍子。你把节拍器调慢，陪他们一句句对。等 A&R 送来版本记录，AM00 终于按亮了录音灯。"
				follow = "你打开车门时，听见后座有人还在小声数拍。"
		_:
			rapport = -2
			title = "被撤回的消息"
			scene = "赵幼琳站在所有人面前承认错发了 V5。制作人要到了 V7，重新推起监听。散场后，你看见她在工作群里输入了很久，最后只发了一个“收到”。"
			follow = "工作群弹出一条撤回提醒。你等到车子开出地库，也没等来下一条。"
			minutes += 2 if traced else -4
	if buffer:
		minutes += 3
	var feedback := "尾音上行，提前半拍。" if matched else "漏听了上行与抢拍，返工 8 分钟。"
	feedback += "原件和清单吻合。" if traced else "补查版本用了 6 分钟。"
	if buffer:
		feedback += "提前叫车省下 3 分钟。"
	if asked:
		feedback += "提前问过版本，省下 3 分钟。"
	return {"title": title, "scene": scene, "follow": follow, "bonus": bonus, "rapport": rapport,
		"minutes": minutes, "feedback": feedback, "answer": answer, "policy": policy, "evidence": evidence.duplicate()}

## 原创合成器短句。可用可视音符完成相同判断，不依赖声音。
static func guide(track: int) -> AudioStreamWAV:
	var audio := AudioStreamWAV.new()
	audio.format = AudioStreamWAV.FORMAT_16_BITS
	audio.mix_rate = 22050
	var data := PackedByteArray()
	var tick := 0.215
	data.resize(2 * int(12 * tick * audio.mix_rate))
	for i in 6:
		var start := int(ONSETS[track][i] * tick * audio.mix_rate)
		var end_tick: int = ONSETS[track][i+1] if i < 5 else 12
		var count := int(end_tick * tick * audio.mix_rate) - start
		var frequency := 440. * pow(2., (NOTES[track][i] - 69) / 12.)
		for k in count:
			var t := float(k) / audio.mix_rate
			var phase := TAU * frequency * t
			var env := minf(1., 160.*t) * minf(1., (count-k)/480.) * exp(-4.*t)
			data.encode_s16(2 * (start + k), int(11800. * env * (sin(phase) + .22*sin(phase*2.) + .1*sin(phase*3.))))
	audio.data = data
	return audio
