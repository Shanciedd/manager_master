extends Node

const Beats:=preload("res://scripts/onbroading/close_up.gd")
const Memory:=preload("res://scripts/onbroading/day01_interaction_memory.gd")
const Foley:=preload("res://scripts/ui/foley.gd")
const Failover:=preload("res://scripts/ai/zhipu_failover_request.gd")
var failures:Array[String]=[]

func check(ok:bool, message:String)->void:
	if not ok: failures.append(message)

func _ready()->void:
	var snapshot:=Memory.snapshot()
	var stories:=0
	for who in Beats.TABLE:
		var prompts:={"persona":"a","styling":"b","future":"c","music":"d"}
		var openings:={}
		for prompt in prompts.values():
			var initial:=Beats.answer(who,1,[{"content":prompt}],prompts)
			openings[initial.dialogue]=true
			for variant in 16:
				var history: Array[Dictionary]=[{"role":"user","content":prompt}]
				for i in 4:
					var words:=Beats.options(who,i+1)
					check(words.size()==2 and words[0]!=words[1],"Missing choice "+who)
					var text:String=words[(variant >> i)&1]
					history.append({"role":"user","content":text})
					var answer:=Beats.answer(who,i+2,history,prompts)
					check(not str(answer.get("dialogue","")).is_empty(),"Missing reply "+who)
					if answer.get("cue","")!="":
						check(Foley.SCORES.has(answer.cue),"Missing cue "+who)
					history.append({"role":"assistant","content":JSON.stringify(answer)})
				Memory.record(who,history,true)
				var evidence:=Beats.report(who,Memory.snapshot())
				check(str(evidence[2]).contains(history[1].content),"Recall does not match "+who)
				stories+=1
		check(openings.size()==4,"Identical opening for "+who)
		check(str(Beats.report(who,{})[2]).is_empty(),"Invented observation "+who)
	Memory.restore(snapshot)
	for key in Foley.SCORES:
		var audio:=Foley.sound(key)
		var pcm:=audio.data
		var peak:=0
		for j in range(0,pcm.size(),2):
			peak=maxi(peak,absi(pcm.decode_s16(j)))
		check(peak>1000 and peak<32000,"Empty/clipped audio "+key)
		check(audio.get_length()>.1,"Truncated cue "+key)
	if Failover.offline():
		Engine.time_scale=7.
		var s:=preload("res://scenes/剧情/day_01_interact.tscn").instantiate()
		add_child(s)
		await get_tree().create_timer(1.).timeout
		s.opening_stage.hide()
		s.transition_veil.hide()
		await s._enter_ai_interaction()
		check(s.ai_mode and not s.ai_busy,"Chat not ready")
		check(not s.get_node("AIInteraction/PortraitCaption").is_visible_in_tree(),"Portrait obscured")
		var header: Control=s.ai_panel.get_node("Header")
		var profile: Button=header.get_node("Profile")
		var status: Label=header.get_node("Status")
		var before:=status.text
		profile.button_pressed=true
		check(status.text.contains("21岁") and status.text.contains("ISFJ"),"Wrong profile")
		profile.button_pressed=false
		check(status.text==before and s.ai_turns==0 and not s.ai_busy,"Profile affected chat")
		for i in 5:
			var old:int=s.ai_turns
			s.topic_persona.pressed.emit()
			s.topic_styling.pressed.emit()
			check(s.ai_turns==old+1,"Double submission")
			for frame in 450:
				await get_tree().process_frame
				if not s.ai_busy: break
			check(not s.ai_busy,"Chat stalled")
			check(s.energy_label.text=="%d/5"%(4-i),"Wrong counter")
		check(s.conversation_concluded and not s.end_button.disabled,"No exit")
		s.queue_free()
		Memory.restore(snapshot)
		await get_tree().process_frame
		Engine.time_scale=1.
	for issue in failures: push_error(issue)
	print("Close up: ",stories," paths, ",Foley.SCORES.size()," sounds, ",failures.size()," failures")
	get_tree().quit(0 if failures.is_empty() else 1)
