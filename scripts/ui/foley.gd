extends RefCounted

## 以秒为单位的短音轨。每个音符依次为起点、时长、频率、末频、峰值、噪声比。
const SCORES := {
	"send":[[0,.11,420,650,.23,0],[.054,.14,685,822,.12,0]],
	"reply":[[0,.17,742,652,.20,0],[.08,.20,493,492,.10,0]],
	"pickup":[[0,.13,408,603,.22,0],[.085,.16,784,784,.18,0]],
	"stamp":[[0,.08,186,58,.55,.23],[.058,.05,310,124,.28,.32],[.07,.22,987,986,.11,0]],
	"paper":[[0,.16,300,110,.14,.94],[.12,.21,165,500,.1,.94]],
	"can":[[0,.08,516,224,.32,.39],[.09,.43,310,154,.09,.97],[.1,.18,1240,1238,.08,0]],
	"knock":[[0,.13,161,102,.38,.1],[.17,.12,182,112,.35,.08]],
	"coin":[[0,.15,1640,1640,.15,0],[.042,.14,2120,2117,.10,0],[.12,.26,1659,1659,.16,0],[.205,.21,1320,1320,.12,0]],
	"shutter":[[0,.06,520,181,.28,.54],[.08,.12,380,120,.25,.65]],
	"buzz":[[0,.22,118,125,.27,.03],[.31,.21,118,125,.26,.03]],
	"beat":[[0,.32,143,52,.46,0],[.4,.14,181,115,.26,.58],[.61,.18,99,47,.4,0],[.81,.18,828,828,.15,0],[1,.25,985,985,.17,0],[1.21,.45,1243,1243,.15,0]],
	"out":[[0,.17,492,440,.25,0],[.16,.35,369,329,.23,0]],
	"mark":[[0,.45,659,659,.15,0],[.08,.55,988,988,.12,0],[.17,.72,1318,1318,.084,0]],
	"take":[[0,1.9,164.81,164.81,.15,0],[0,1.75,329.63,329.63,.20,0],[.28,1.72,493.88,493.88,.17,0],[.61,2.2,587.33,587.33,.16,0],[1.55,2.5,146.83,146.83,.17,0],[1.6,2.2,440,440,.17,0],[2.1,2.1,554.36,554.36,.13,0]]
}
const RATE := 22050
static var cache := {}

static func sound(id: String) -> AudioStreamWAV:
	if cache.has(id): return cache[id]
	var notes: Array = SCORES[id]
	var duration := 0.
	for n in notes:
		duration=maxf(duration,n[0]+n[1])
	var samples := PackedFloat32Array()
	samples.resize(ceili(duration*RATE)+2)
	var rng := RandomNumberGenerator.new()
	rng.seed=718
	for n in notes:
		var smooth := 0.
		for i in int(n[1]*RATE):
			var t := float(i)/RATE
			var u: float=t/n[1]
			var phase: float=TAU*t*(n[2]+.5*u*(n[3]-n[2]))
			var attack := minf(1.,t/(.021 if id=="take" else .004))
			var env: float=attack*pow(1.-u,2.2)*n[4]
			smooth=lerpf(smooth,rng.randf_range(-1.,1.),.52)
			var wave := sin(phase)+.21*sin(phase*2.001)+.09*sin(phase*3.01)
			samples[int(n[0]*RATE)+i]+=env*lerpf(wave,smooth,n[5])
	var data := PackedByteArray()
	data.resize(samples.size()*2)
	for i in samples.size():
		data.encode_s16(i*2,int(32000*clampf(samples[i],-1.,1.)))
	var audio := AudioStreamWAV.new()
	audio.format=AudioStreamWAV.FORMAT_16_BITS
	audio.mix_rate=RATE
	audio.data=data
	cache[id]=audio
	return audio
