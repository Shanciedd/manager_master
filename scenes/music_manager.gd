extends Node2D

@onready var background_music = $AudioStreamPlayer2D
@onready var short_music = $ShortMusic

const SILENT_DB := -80.0
var _fade_tween: Tween
var default_db := -9.0
var levels := {"Music": .8, "Effects": .85}
const MIX := "user://sound.cfg"
const FOLEY := preload("res://scripts/ui/foley.gd")
var cue_times := {}

func _ready() -> void:
	var config := ConfigFile.new()
	config.load(MIX)
	for key in levels:
		if AudioServer.get_bus_index(key)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,key)
		level(key,float(config.get_value("mix",key,levels[key])))
	background_music.bus="Music"
	short_music.bus="Effects"
	background_music.finished.connect(background_music.play)
	get_tree().node_added.connect(_route)

func _route(node: Node) -> void:
	if node is AudioStreamPlayer or node is AudioStreamPlayer2D:
		if node.bus=="Master": node.bus="Effects"

func level(key: String, amount: float) -> void:
	levels[key]=clampf(amount,0.,1.)
	var channel:=AudioServer.get_bus_index(key)
	AudioServer.set_bus_mute(channel,levels[key]<=0.)
	AudioServer.set_bus_volume_db(channel,linear_to_db(maxf(levels[key],.0001)))

func save_mix() -> void:
	var config:=ConfigFile.new()
	for key in levels: config.set_value("mix",key,levels[key])
	config.save(MIX)

func cue(id: String) -> void:
	var now:=Time.get_ticks_msec()
	if now-int(cue_times.get(id,-1000))<65: return
	cue_times[id]=now
	var voice:=AudioStreamPlayer.new()
	voice.stream=FOLEY.sound(id)
	voice.bus="Music" if id=="take" else "Effects"
	voice.finished.connect(voice.queue_free)
	add_child(voice)
	voice.play()


var musics = {
	"daytime": preload("res://Asset/audio/Go! Baby Golden Retreiver.mp3"),
	"evening": preload("res://Asset/audio/First Moon.mp3"),
	"game_initial": preload("res://Asset/audio/It's Easter, hop!.mp3"),
	"game_start": preload("res://Asset/audio/Morning.mp3"),
	"interaction": preload("res://Asset/audio/Sunday.mp3"),
	"interaction_dami": preload("res://Asset/audio/Flustered and Frantic.mp3")
}

#播放音乐
func _play(music_bgm: String):
	if _fade_tween and _fade_tween.is_valid(): _fade_tween.kill()
	background_music.stream = musics[music_bgm]
	background_music.volume_db = default_db
	background_music.play()

#继续播放音乐
func _continue():
	background_music.volume_db = default_db
	background_music.play()

#改变背景音量
#func change_db(time, dB):
	#var tween = create_tween()
	#tween.tween_property(background_music, "volume_db", dB, time)
	#await tween.finished

#渐变到指定 dB。time 为渐变时长（秒）。
#from_silent 为 true 时，先把音量归零再渐变（用于渐入）。
func fade_to_db(time: float, target_db: float, from_silent: bool = false) -> void:
	# 打断上一次未完成的渐变，避免两个 tween 同时改音量
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()

	if from_silent:
		background_music.volume_linear = 0.0

	# -80dB 及以下视为静音，直接归零；否则转成线性值
	var target_linear: float = 0.0 if target_db <= SILENT_DB else db_to_linear(target_db)

	_fade_tween = create_tween()
	_fade_tween.tween_property(background_music, "volume_linear", target_linear, time)
	await _fade_tween.finished

#切换bgm
func change_music(music, time):
	if background_music.playing and background_music.stream==musics[music]:
		await fade_to_db(time*.5,default_db)
		return
	if not background_music.playing:
		_play(music)
		await fade_to_db(time*.5,default_db,true)
		return
	# 淡出当前音乐至无声
	await fade_to_db(time*.5, -80)
	# 停止并切换
	background_music.stop()
	background_music.stream = musics[music]
	background_music.play()
	await fade_to_db(time*.5, default_db,true)
	

#播放切换音效
func change_short_music(music):
	short_music.stream = music
	short_music.volume_db = -7.0 # 恢复音量
	short_music.play()
